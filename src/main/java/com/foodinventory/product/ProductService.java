package com.foodinventory.product;

import com.foodinventory.audit.AuditLogService;
import com.foodinventory.catalog.CatalogConflictException;
import com.foodinventory.catalog.InvalidCatalogQueryException;
import com.foodinventory.common.api.PageResponse;
import com.foodinventory.inventory.InventoryMovementRepository;
import com.foodinventory.receiving.GoodsReceiptItemRepository;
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
public class ProductService {

	private static final Set<String> SORT_FIELDS = Set.of(
			"code", "name", "category", "defaultMeasurementUnit", "active", "createdAt", "updatedAt");

	private final ProductRepository productRepository;
	private final GoodsReceiptItemRepository receiptItemRepository;
	private final InventoryMovementRepository inventoryMovementRepository;
	private final ProductMapper productMapper;
	private final AuditLogService auditLogService;

	public ProductService(
			ProductRepository productRepository,
			GoodsReceiptItemRepository receiptItemRepository,
			InventoryMovementRepository inventoryMovementRepository,
			ProductMapper productMapper,
			AuditLogService auditLogService) {
		this.productRepository = productRepository;
		this.receiptItemRepository = receiptItemRepository;
		this.inventoryMovementRepository = inventoryMovementRepository;
		this.productMapper = productMapper;
		this.auditLogService = auditLogService;
	}

	@Transactional
	public ProductResponse create(ProductRequest request, UUID actorId) {
		String code = request.code().trim().toUpperCase(java.util.Locale.ROOT);
		if (productRepository.existsByCodeIgnoreCase(code)) {
			throw new CatalogConflictException("A product with this code already exists.");
		}
		Product product = new Product();
		productMapper.update(product, request);
		product.setCode(code);
		try {
			product = productRepository.saveAndFlush(product);
			auditLogService.record(actorId, "PRODUCT_CREATED", "Product", product.getId(),
					null, auditValue(product), null);
			return productMapper.toResponse(product);
		} catch (DataIntegrityViolationException exception) {
			throw new CatalogConflictException("A product with this code already exists.");
		}
	}

	@Transactional(readOnly = true)
	public PageResponse<ProductResponse> search(
			String name, String code, Boolean active, Pageable pageable) {
		validatePageable(pageable);
		Page<ProductResponse> products = productRepository
				.findAll(ProductSpecifications.filters(name, code, active), pageable)
				.map(productMapper::toResponse);
		return PageResponse.from(products);
	}

	@Transactional(readOnly = true)
	public ProductResponse get(UUID id) {
		return productRepository.findById(id)
				.map(productMapper::toResponse)
				.orElseThrow(ProductNotFoundException::new);
	}

	@Transactional
	public ProductResponse update(UUID id, ProductRequest request, UUID actorId) {
		Product product = productRepository.findByIdForUpdate(id).orElseThrow(ProductNotFoundException::new);
		if (product.getDefaultMeasurementUnit() != request.defaultMeasurementUnit()
				&& inventoryMovementRepository.existsByProductId(id)) {
			throw new CatalogConflictException(
					"A product's measurement unit cannot change after inventory movements have been recorded.");
		}
		Map<String, Object> previous = auditValue(product);
		String requestedCode = request.code().trim().toUpperCase(java.util.Locale.ROOT);
		if (!product.getCode().equalsIgnoreCase(requestedCode)
				&& productRepository.existsByCodeIgnoreCase(requestedCode)) {
			throw new CatalogConflictException("A product with this code already exists.");
		}
		productMapper.update(product, request);
		try {
			product = productRepository.saveAndFlush(product);
			Map<String, Object> updated = auditValue(product);
			if (!previous.equals(updated)) {
				auditLogService.record(actorId, "PRODUCT_UPDATED", "Product", product.getId(),
						previous, updated, null);
			}
			return productMapper.toResponse(product);
		} catch (DataIntegrityViolationException exception) {
			throw new CatalogConflictException("A product with this code already exists.");
		}
	}

	@Transactional
	public ProductResponse setActive(UUID id, boolean active, UUID actorId) {
		Product product = productRepository.findByIdForUpdate(id).orElseThrow(ProductNotFoundException::new);
		boolean previous = product.isActive();
		product.setActive(active);
		productRepository.save(product);
		if (previous != active) {
			auditLogService.record(actorId, active ? "PRODUCT_ACTIVATED" : "PRODUCT_DEACTIVATED",
					"Product", product.getId(), Map.of("active", previous), Map.of("active", active), null);
		}
		return productMapper.toResponse(product);
	}

	@Transactional
	public void delete(UUID id, UUID actorId) {
		Product product = productRepository.findById(id).orElseThrow(ProductNotFoundException::new);
		if (receiptItemRepository.existsByProductId(id)) {
			throw new CatalogConflictException("Product is referenced by receipt history and cannot be deleted.");
		}
		try {
			auditLogService.record(actorId, "PRODUCT_DELETED", "Product", id, auditValue(product), null, null);
			productRepository.delete(product);
			productRepository.flush();
		} catch (DataIntegrityViolationException exception) {
			throw new CatalogConflictException("Product is referenced by historical data and cannot be deleted.");
		}
	}

	private Map<String, Object> auditValue(Product product) {
		Map<String, Object> value = new LinkedHashMap<>();
		value.put("code", product.getCode());
		value.put("name", product.getName());
		value.put("description", product.getDescription());
		value.put("defaultMeasurementUnit", product.getDefaultMeasurementUnit());
		value.put("category", product.getCategory());
		value.put("active", product.isActive());
		return value;
	}

	private void validatePageable(Pageable pageable) {
		if (pageable.getPageSize() > 100) {
			throw new InvalidCatalogQueryException("Page size cannot exceed 100.");
		}
		boolean invalidSort = pageable.getSort().stream()
				.anyMatch(order -> !SORT_FIELDS.contains(order.getProperty()));
		if (invalidSort) {
			throw new InvalidCatalogQueryException("Unsupported product sort field.");
		}
	}
}
