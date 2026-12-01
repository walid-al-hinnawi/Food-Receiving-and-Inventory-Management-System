package com.foodinventory.inventory;

import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.math.BigDecimal;
import java.util.UUID;

public record InventoryTransferRequest(
		@NotNull UUID sourceWarehouseId,
		@NotNull UUID targetWarehouseId,
		@NotNull UUID productId,
		@NotNull @DecimalMin("0.001") @Digits(integer = 16, fraction = 3) BigDecimal quantity,
		@Size(max = 500) String reason) {
}
