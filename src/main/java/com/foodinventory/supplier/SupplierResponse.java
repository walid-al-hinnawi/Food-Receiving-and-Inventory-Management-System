package com.foodinventory.supplier;

import java.time.Instant;
import java.util.UUID;

public record SupplierResponse(
		UUID id,
		String name,
		String contactName,
		String phone,
		String address,
		String email,
		String notes,
		boolean active,
		Instant createdAt,
		Instant updatedAt) {
}
