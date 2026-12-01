package com.foodinventory.receiving;

import com.foodinventory.audit.AuditLogService;
import com.foodinventory.catalog.InvalidCatalogQueryException;
import com.foodinventory.common.api.PageResponse;
import com.foodinventory.inventory.InventoryService;
import com.foodinventory.product.Product;
import com.foodinventory.product.ProductRepository;
import com.foodinventory.supplier.Supplier;
import com.foodinventory.supplier.SupplierRepository;
import com.foodinventory.user.User;
import com.foodinventory.user.UserRepository;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.time.LocalDate;
import java.time.YearMonth;
import java.time.ZoneOffset;
import java.util.Map;
import java.util.Locale;
import java.util.Set;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;

@Service
public class GoodsReceiptService {

	private static final Set<String> SORT_FIELDS = Set.of(
			"receiptReference", "receivedAt", "status", "createdAt", "updatedAt");

	private final GoodsReceiptRepository goodsReceiptRepository;
	private final GoodsReceiptItemRepository goodsReceiptItemRepository;
	private final ReceiptNumberCounterRepository counterRepository;
	private final ProductRepository productRepository;
	private final SupplierRepository supplierRepository;
	private final UserRepository userRepository;
	private final GoodsReceiptMapper mapper;
	private final AuditLogService auditLogService;
	private final InventoryService inventoryService;

	public GoodsReceiptService(
			GoodsReceiptRepository goodsReceiptRepository,
			GoodsReceiptItemRepository goodsReceiptItemRepository,
			ReceiptNumberCounterRepository counterRepository,
			ProductRepository productRepository,
			SupplierRepository supplierRepository,
			UserRepository userRepository,
			GoodsReceiptMapper mapper,
			AuditLogService auditLogService,
			InventoryService inventoryService) {
		this.goodsReceiptRepository = goodsReceiptRepository;
		this.goodsReceiptItemRepository = goodsReceiptItemRepository;
		this.counterRepository = counterRepository;
		this.productRepository = productRepository;
		this.supplierRepository = supplierRepository;
		this.userRepository = userRepository;
		this.mapper = mapper;
		this.auditLogService = auditLogService;
		this.inventoryService = inventoryService;
	}

	@Transactional
	public GoodsReceiptResponse create(GoodsReceiptRequest request, UUID actorId) {
		GoodsReceipt receipt = new GoodsReceipt();
		receipt.setReceiptReference(nextReceiptNumber());
		receipt.setReceivedAt(receivingInstant(request.receivingDate()));
		receipt.setReceivedBy(activeUser(actorId));
		receipt.setSupplier(resolveSupplier(request.supplierId()));
		receipt.setStatus(ReceiptStatus.DRAFT);
		receipt.setNotes(normalizeOptional(request.notes()));
		mapper.updateItems(receipt, request.items(), resolveProducts(request));
		receipt = goodsReceiptRepository.saveAndFlush(receipt);
		auditLogService.record(actorId, "RECEIPT_CREATED", "GoodsReceipt", receipt.getId(),
				null, receiptAuditValue(receipt), null);
		return mapper.toResponse(receipt);
	}

	@Transactional(readOnly = true)
	public PageResponse<GoodsReceiptSummaryResponse> search(
			String receiptNumber,
			LocalDate from,
			LocalDate to,
			YearMonth month,
			UUID productId,
			UUID supplierId,
			UUID employeeId,
			ReceiptStatus status,
			Pageable pageable) {
		validateSearch(from, to, month, pageable);
		Instant fromInclusive = month != null
				? month.atDay(1).atStartOfDay(ZoneOffset.UTC).toInstant()
				: from == null ? null : from.atStartOfDay(ZoneOffset.UTC).toInstant();
		Instant toExclusive = month != null
				? month.plusMonths(1).atDay(1).atStartOfDay(ZoneOffset.UTC).toInstant()
				: to == null ? null : to.plusDays(1).atStartOfDay(ZoneOffset.UTC).toInstant();

		Page<GoodsReceiptSummaryResponse> result = goodsReceiptRepository.findAll(
						ReceiptSpecifications.filters(receiptNumber, fromInclusive, toExclusive,
								productId, supplierId, employeeId, status),
						pageable)
				.map(mapper::toSummary);
		return PageResponse.from(result);
	}

	@Transactional(readOnly = true)
	public GoodsReceiptResponse get(UUID id) {
		return goodsReceiptRepository.findById(id)
				.map(mapper::toResponse)
				.orElseThrow(ReceiptNotFoundException::new);
	}

	@Transactional
	public GoodsReceiptResponse update(UUID id, GoodsReceiptRequest request, UUID actorId, boolean administrator) {
		GoodsReceipt receipt = lockReceipt(id);
		requireOwnerOrAdmin(receipt, actorId, administrator);
		if (receipt.getStatus() != ReceiptStatus.DRAFT) {
			throw new InvalidReceiptTransitionException("Only draft receipts can be edited.");
		}
		Map<String, Object> previous = receiptAuditValue(receipt);
		List<ItemAuditValue> previousItems = itemAuditValues(receipt);
		receipt.setReceivedAt(receivingInstant(request.receivingDate()));
		receipt.setSupplier(resolveSupplier(request.supplierId()));
		receipt.setNotes(normalizeOptional(request.notes()));
		mapper.updateItems(receipt, request.items(), resolveProducts(request));
		receipt = goodsReceiptRepository.saveAndFlush(receipt);
		Map<String, Object> updated = receiptAuditValue(receipt);
		if (!previous.equals(updated)) {
			auditLogService.record(actorId, "RECEIPT_UPDATED", "GoodsReceipt", receipt.getId(),
					previous, updated, null);
		}
		recordItemWeightChanges(actorId, receipt, previousItems);
		return mapper.toResponse(receipt);
	}

	@Transactional
	public GoodsReceiptResponse submit(UUID id, UUID actorId, boolean administrator) {
		GoodsReceipt receipt = lockReceipt(id);
		requireOwnerOrAdmin(receipt, actorId, administrator);
		requireStatus(receipt, ReceiptStatus.DRAFT, "Only draft receipts can be submitted.");
		if (receipt.getItems().isEmpty()) {
			throw new InvalidReceiptTransitionException("A receipt must contain at least one item before submission.");
		}
		receipt.setStatus(ReceiptStatus.PENDING_INSPECTION);
		receipt.getItems().forEach(item -> item.setInspectionStatus(ItemInspectionStatus.PENDING));
		auditLogService.record(actorId, "RECEIPT_SUBMITTED", "GoodsReceipt", receipt.getId(),
				Map.of("status", ReceiptStatus.DRAFT),
				Map.of("status", ReceiptStatus.PENDING_INSPECTION), null);
		return mapper.toResponse(goodsReceiptRepository.saveAndFlush(receipt));
	}

	@Transactional
	public GoodsReceiptResponse approve(UUID id, UUID actorId) {
		GoodsReceipt receipt = lockReceipt(id);
		requireStatus(receipt, ReceiptStatus.PENDING_INSPECTION, "Only receipts pending inspection can be approved.");
		if (receipt.getItems().isEmpty()) {
			throw new InvalidReceiptTransitionException("A receipt without items cannot be approved.");
		}
		boolean incompleteInspections = receipt.getItems().stream()
				.anyMatch(item -> item.getInspectionStatus() == ItemInspectionStatus.PENDING
						|| item.getInspections().isEmpty());
		if (incompleteInspections) {
			throw new InvalidReceiptTransitionException(
					"Every receipt item must have a completed inspection before approval.");
		}
		receipt.setStatus(ReceiptStatus.APPROVED);
		inventoryService.recordApprovedReceipt(receipt, actorId);
		auditLogService.record(actorId, "RECEIPT_APPROVED", "GoodsReceipt", receipt.getId(),
				Map.of("status", ReceiptStatus.PENDING_INSPECTION),
				Map.of("status", ReceiptStatus.APPROVED), null);
		return mapper.toResponse(goodsReceiptRepository.saveAndFlush(receipt));
	}

	@Transactional
	public GoodsReceiptResponse reject(UUID id, UUID actorId, String reason) {
		GoodsReceipt receipt = lockReceipt(id);
		requireStatus(receipt, ReceiptStatus.PENDING_INSPECTION,
				"Only receipts pending inspection can be rejected.");
		boolean allItemsInspected = !receipt.getItems().isEmpty() && receipt.getItems().stream()
				.allMatch(item -> item.getInspectionStatus() != ItemInspectionStatus.PENDING
						&& item.getInspectionStatus() != ItemInspectionStatus.CONDITIONAL
						&& !item.getInspections().isEmpty());
		boolean anyFailed = receipt.getItems().stream()
				.anyMatch(item -> item.getInspectionStatus() == ItemInspectionStatus.FAILED);
		if (!allItemsInspected || !anyFailed) {
			throw new InvalidReceiptTransitionException(
					"Receipt rejection requires completed item inspections and at least one failed item.");
		}
		receipt.setStatus(ReceiptStatus.REJECTED);
		auditLogService.record(actorId, "RECEIPT_REJECTED", "GoodsReceipt", receipt.getId(),
				Map.of("status", ReceiptStatus.PENDING_INSPECTION),
				Map.of("status", ReceiptStatus.REJECTED), reason);
		return mapper.toResponse(goodsReceiptRepository.saveAndFlush(receipt));
	}

	@Transactional
	public GoodsReceiptResponse cancel(UUID id, UUID actorId, boolean administrator) {
		GoodsReceipt receipt = lockReceipt(id);
		requireOwnerOrAdmin(receipt, actorId, administrator);
		if (receipt.getStatus() != ReceiptStatus.DRAFT
				&& receipt.getStatus() != ReceiptStatus.PENDING_INSPECTION) {
			throw new InvalidReceiptTransitionException("Only draft or pending-inspection receipts can be cancelled.");
		}
		ReceiptStatus previousStatus = receipt.getStatus();
		receipt.setStatus(ReceiptStatus.CANCELLED);
		auditLogService.record(actorId, "RECEIPT_CANCELLED", "GoodsReceipt", receipt.getId(),
				Map.of("status", previousStatus),
				Map.of("status", ReceiptStatus.CANCELLED), null);
		return mapper.toResponse(goodsReceiptRepository.saveAndFlush(receipt));
	}

	private Map<String, Object> receiptAuditValue(GoodsReceipt receipt) {
		Map<String, Object> value = new HashMap<>();
		value.put("receiptNumber", receipt.getReceiptReference());
		value.put("receivingDate", receipt.getReceivedAt());
		value.put("supplierId", receipt.getSupplier() == null ? null : receipt.getSupplier().getId());
		value.put("employeeId", receipt.getReceivedBy().getId());
		value.put("status", receipt.getStatus());
		value.put("itemCount", receipt.getItems().size());
		return value;
	}

	private List<ItemAuditValue> itemAuditValues(GoodsReceipt receipt) {
		return receipt.getItems().stream()
				.map(item -> new ItemAuditValue(item.getId(), item.getProduct().getId(),
						item.getWeight(), item.getMeasurementUnit()))
				.toList();
	}

	private void recordItemWeightChanges(
			UUID actorId, GoodsReceipt receipt, List<ItemAuditValue> previousItems) {
		List<ItemAuditValue> updatedItems = itemAuditValues(receipt);
		int maximumSize = Math.max(previousItems.size(), updatedItems.size());
		for (int index = 0; index < maximumSize; index++) {
			ItemAuditValue previous = index < previousItems.size() ? previousItems.get(index) : null;
			ItemAuditValue updated = index < updatedItems.size() ? updatedItems.get(index) : null;
			if (previous == null || updated == null
					|| !previous.weight().equals(updated.weight())
					|| previous.unit() != updated.unit()
					|| !previous.productId().equals(updated.productId())) {
				auditLogService.record(actorId, "RECEIPT_ITEM_WEIGHT_CHANGED", "GoodsReceiptItem",
						previous == null ? updated.itemId() : previous.itemId(),
						previous, updated, null);
			}
		}
	}

	private record ItemAuditValue(
			UUID itemId, UUID productId, java.math.BigDecimal weight, MeasurementUnit unit) {
	}

	private GoodsReceipt lockReceipt(UUID id) {
		return goodsReceiptRepository.findByIdForUpdate(id).orElseThrow(ReceiptNotFoundException::new);
	}

	private void requireOwnerOrAdmin(GoodsReceipt receipt, UUID actorId, boolean administrator) {
		if (!administrator && !receipt.getReceivedBy().getId().equals(actorId)) {
			throw new ReceiptAccessDeniedException();
		}
	}

	private void requireStatus(GoodsReceipt receipt, ReceiptStatus expected, String message) {
		if (receipt.getStatus() != expected) {
			throw new InvalidReceiptTransitionException(message);
		}
	}

	private User activeUser(UUID userId) {
		return userRepository.findWithRolesById(userId)
				.filter(User::isActive)
				.orElseThrow(() -> new InvalidReceiptDataException("Authenticated employee is no longer active."));
	}

	private Supplier resolveSupplier(UUID supplierId) {
		if (supplierId == null) {
			return null;
		}
		return supplierRepository.findById(supplierId)
				.filter(Supplier::isActive)
				.orElseThrow(() -> new InvalidReceiptDataException("Supplier does not exist or is inactive."));
	}

	private Map<UUID, Product> resolveProducts(GoodsReceiptRequest request) {
		Set<UUID> requestedIds = request.items().stream()
				.map(ReceiptItemRequest::productId)
				.collect(Collectors.toSet());
		Map<UUID, Product> products = productRepository.findAllById(requestedIds).stream()
				.collect(Collectors.toMap(Product::getId, Function.identity()));
		if (products.size() != requestedIds.size()) {
			throw new InvalidReceiptDataException("One or more products do not exist.");
		}
		if (products.values().stream().anyMatch(product -> !product.isActive())) {
			throw new InvalidReceiptDataException("Inactive products cannot be added to a receipt.");
		}
		return products;
	}

	private String nextReceiptNumber() {
		ReceiptNumberCounter counter = counterRepository.findCounterForUpdate();
		if (counter == null) {
			throw new IllegalStateException("Receipt number counter has not been initialized by the database migration.");
		}
		int year = LocalDate.now(ZoneOffset.UTC).getYear();
		long value = counter.nextValue(year);
		String receiptNumber = String.format(Locale.ROOT, "GR-%04d-%06d", year, value);
		while (goodsReceiptRepository.existsByReceiptReference(receiptNumber)) {
			value = counter.nextValue(year);
			receiptNumber = String.format(Locale.ROOT, "GR-%04d-%06d", year, value);
		}
		return receiptNumber;
	}

	private Instant receivingInstant(LocalDate date) {
		return date.atStartOfDay(ZoneOffset.UTC).toInstant();
	}

	private String normalizeOptional(String value) {
		return value == null || value.isBlank() ? null : value.trim();
	}

	private void validateSearch(LocalDate from, LocalDate to, YearMonth month, Pageable pageable) {
		if (month != null && (from != null || to != null)) {
			throw new InvalidCatalogQueryException("Use either month or a date range, not both.");
		}
		if (from != null && to != null && from.isAfter(to)) {
			throw new InvalidCatalogQueryException("The from date must be on or before the to date.");
		}
		if (pageable.getPageSize() > 100) {
			throw new InvalidCatalogQueryException("Page size cannot exceed 100.");
		}
		boolean invalidSort = pageable.getSort().stream()
				.anyMatch(order -> !SORT_FIELDS.contains(order.getProperty()));
		if (invalidSort) {
			throw new InvalidCatalogQueryException("Unsupported receipt sort field.");
		}
	}
}
