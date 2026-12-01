package com.foodinventory.supplier;

import com.foodinventory.audit.AuditLogService;
import com.foodinventory.catalog.CatalogConflictException;
import com.foodinventory.catalog.InvalidCatalogQueryException;
import com.foodinventory.common.api.PageResponse;
import com.foodinventory.receiving.GoodsReceiptRepository;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Set;
import java.util.Map;
import java.util.LinkedHashMap;
import java.util.UUID;

@Service
public class SupplierService {

	private static final Set<String> SORT_FIELDS = Set.of(
			"name", "phone", "address", "email", "active", "createdAt", "updatedAt");

	private final SupplierRepository supplierRepository;
	private final GoodsReceiptRepository goodsReceiptRepository;
	private final SupplierMapper supplierMapper;
	private final AuditLogService auditLogService;

	public SupplierService(
			SupplierRepository supplierRepository,
			GoodsReceiptRepository goodsReceiptRepository,
			SupplierMapper supplierMapper,
			AuditLogService auditLogService) {
		this.supplierRepository = supplierRepository;
		this.goodsReceiptRepository = goodsReceiptRepository;
		this.supplierMapper = supplierMapper;
		this.auditLogService = auditLogService;
	}

	@Transactional
	public SupplierResponse create(SupplierRequest request, UUID actorId) {
		Supplier supplier = new Supplier();
		supplierMapper.update(supplier, request);
		supplier = supplierRepository.saveAndFlush(supplier);
		auditLogService.record(actorId, "SUPPLIER_CREATED", "Supplier", supplier.getId(),
				null, auditValue(supplier), null);
		return supplierMapper.toResponse(supplier);
	}

	@Transactional(readOnly = true)
	public PageResponse<SupplierResponse> search(String search, Boolean active, Pageable pageable) {
		validatePageable(pageable);
		Page<SupplierResponse> suppliers = supplierRepository
				.findAll(SupplierSpecifications.filters(search, active), pageable)
				.map(supplierMapper::toResponse);
		return PageResponse.from(suppliers);
	}

	@Transactional(readOnly = true)
	public SupplierResponse get(UUID id) {
		return supplierRepository.findById(id)
				.map(supplierMapper::toResponse)
				.orElseThrow(SupplierNotFoundException::new);
	}

	@Transactional
	public SupplierResponse update(UUID id, SupplierRequest request, UUID actorId) {
		Supplier supplier = supplierRepository.findById(id).orElseThrow(SupplierNotFoundException::new);
		Map<String, Object> previous = auditValue(supplier);
		supplierMapper.update(supplier, request);
		supplierRepository.saveAndFlush(supplier);
		Map<String, Object> updated = auditValue(supplier);
		if (!previous.equals(updated)) {
			auditLogService.record(actorId, "SUPPLIER_UPDATED", "Supplier", supplier.getId(),
					previous, updated, null);
		}
		return supplierMapper.toResponse(supplier);
	}

	@Transactional
	public SupplierResponse setActive(UUID id, boolean active, UUID actorId) {
		Supplier supplier = supplierRepository.findById(id).orElseThrow(SupplierNotFoundException::new);
		boolean previous = supplier.isActive();
		supplier.setActive(active);
		supplierRepository.save(supplier);
		if (previous != active) {
			auditLogService.record(actorId, active ? "SUPPLIER_ACTIVATED" : "SUPPLIER_DEACTIVATED",
					"Supplier", supplier.getId(), Map.of("active", previous), Map.of("active", active), null);
		}
		return supplierMapper.toResponse(supplier);
	}

	@Transactional
	public void delete(UUID id, UUID actorId) {
		Supplier supplier = supplierRepository.findById(id).orElseThrow(SupplierNotFoundException::new);
		if (goodsReceiptRepository.existsBySupplierId(id)) {
			throw new CatalogConflictException("Supplier is referenced by receipt history and cannot be deleted.");
		}
		try {
			auditLogService.record(actorId, "SUPPLIER_DELETED", "Supplier", id, auditValue(supplier), null, null);
			supplierRepository.delete(supplier);
			supplierRepository.flush();
		} catch (DataIntegrityViolationException exception) {
			throw new CatalogConflictException("Supplier is referenced by historical data and cannot be deleted.");
		}
	}

	private Map<String, Object> auditValue(Supplier supplier) {
		Map<String, Object> value = new LinkedHashMap<>();
		value.put("name", supplier.getName());
		value.put("contactName", supplier.getContactName());
		value.put("email", supplier.getEmail());
		value.put("phone", supplier.getPhone());
		value.put("address", supplier.getAddress());
		value.put("active", supplier.isActive());
		return value;
	}

	private void validatePageable(Pageable pageable) {
		if (pageable.getPageSize() > 100) {
			throw new InvalidCatalogQueryException("Page size cannot exceed 100.");
		}
		boolean invalidSort = pageable.getSort().stream()
				.anyMatch(order -> !SORT_FIELDS.contains(order.getProperty()));
		if (invalidSort) {
			throw new InvalidCatalogQueryException("Unsupported supplier sort field.");
		}
	}
}
