package com.foodinventory.product;

import org.springframework.stereotype.Component;

@Component
public class ProductMapper {

	public ProductResponse toResponse(Product product) {
		return new ProductResponse(
				product.getId(),
				product.getCode(),
				product.getName(),
				product.getDescription(),
				product.getDefaultMeasurementUnit(),
				product.getCategory(),
				product.isActive(),
				product.getCreatedAt(),
				product.getUpdatedAt());
	}

	public void update(Product product, ProductRequest request) {
		product.setCode(request.code().trim().toUpperCase(java.util.Locale.ROOT));
		product.setName(request.name().trim());
		product.setDescription(normalizeOptional(request.description()));
		product.setDefaultMeasurementUnit(request.defaultMeasurementUnit());
		product.setCategory(normalizeOptional(request.category()));
	}

	private String normalizeOptional(String value) {
		if (value == null || value.isBlank()) {
			return null;
		}
		return value.trim();
	}
}
