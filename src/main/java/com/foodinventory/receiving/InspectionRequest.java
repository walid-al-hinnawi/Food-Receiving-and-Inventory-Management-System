package com.foodinventory.receiving;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record InspectionRequest(
		@NotNull QuantityVerificationResult quantityVerification,
		@NotNull QualityVerificationResult qualityVerification,
		@Size(max = 2000) String notes) {
}
