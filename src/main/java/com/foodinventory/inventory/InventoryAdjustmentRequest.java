package com.foodinventory.inventory;

import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.math.BigDecimal;
import java.util.UUID;

public record InventoryAdjustmentRequest(
		@NotNull UUID warehouseId,
		@NotNull UUID productId,
		@NotNull AdjustmentDirection direction,
		@NotNull @DecimalMin("0.001") @Digits(integer = 16, fraction = 3) BigDecimal quantity,
		@NotBlank @Size(max = 500) String reason) {
}
