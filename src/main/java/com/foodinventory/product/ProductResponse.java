package com.foodinventory.product;

import com.foodinventory.receiving.MeasurementUnit;

import java.time.Instant;
import java.util.UUID;

public record ProductResponse(
		UUID id,
		String code,
		String name,
		String description,
		MeasurementUnit defaultMeasurementUnit,
		String category,
		boolean active,
		Instant createdAt,
		Instant updatedAt) {
}
