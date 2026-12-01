package com.foodinventory.inventory;

import java.math.BigDecimal;
import java.util.UUID;

public record InventoryBalanceResponse(
		UUID warehouseId, String warehouseName, UUID productId, String productCode,
		String productName, String unit, BigDecimal onHand) {
	public static InventoryBalanceResponse from(WarehouseBalance balance) {
		return new InventoryBalanceResponse(balance.getWarehouse().getId(),
				balance.getWarehouse().getName(), balance.getProduct().getId(),
				balance.getProduct().getCode(), balance.getProduct().getName(),
				balance.getProduct().getDefaultMeasurementUnit().name(), balance.getOnHand());
	}
}
