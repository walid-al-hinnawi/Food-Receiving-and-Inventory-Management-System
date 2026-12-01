package com.foodinventory.product;

import com.foodinventory.receiving.MeasurementUnit;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record ProductRequest(
		@NotBlank @Size(max = 64) String code,
		@NotBlank @Size(max = 160) String name,
		@Size(max = 1000) String description,
		@NotNull MeasurementUnit defaultMeasurementUnit,
		@Size(max = 120) String category) {
}
