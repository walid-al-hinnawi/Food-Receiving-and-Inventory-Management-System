package com.foodinventory.supplier;

import org.springframework.stereotype.Component;

@Component
public class SupplierMapper {

	public SupplierResponse toResponse(Supplier supplier) {
		return new SupplierResponse(
				supplier.getId(),
				supplier.getName(),
				supplier.getContactName(),
				supplier.getPhone(),
				supplier.getAddress(),
				supplier.getEmail(),
				supplier.getNotes(),
				supplier.isActive(),
				supplier.getCreatedAt(),
				supplier.getUpdatedAt());
	}

	public void update(Supplier supplier, SupplierRequest request) {
		supplier.setName(request.name().trim());
		if (request.contactName() != null) {
			supplier.setContactName(normalizeOptional(request.contactName()));
		}
		supplier.setPhone(request.phone().trim());
		supplier.setAddress(request.address().trim());
		supplier.setEmail(normalizeOptional(request.email()));
		supplier.setNotes(normalizeOptional(request.notes()));
	}

	private String normalizeOptional(String value) {
		if (value == null || value.isBlank()) {
			return null;
		}
		return value.trim();
	}
}
