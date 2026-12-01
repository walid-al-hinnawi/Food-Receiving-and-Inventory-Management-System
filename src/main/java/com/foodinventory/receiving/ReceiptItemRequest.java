package com.foodinventory.receiving;

import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.math.BigDecimal;
import java.util.UUID;

public record ReceiptItemRequest(
		@NotNull UUID productId,
		@NotNull @DecimalMin(value = "0.001") @Digits(integer = 9, fraction = 3) BigDecimal weight,
		@NotNull MeasurementUnit measurementUnit,
		@Size(max = 1000) String notes) {
}
