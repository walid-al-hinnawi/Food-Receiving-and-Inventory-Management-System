package com.foodinventory.inventory;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

public record InventoryMovementResponse(
		UUID id, InventoryMovementType type, UUID warehouseId, String warehouseName,
		UUID counterpartyWarehouseId, String counterpartyWarehouseName,
		UUID productId, String productCode, String productName, String unit,
		BigDecimal quantity, BigDecimal balanceBefore, BigDecimal balanceAfter,
		String reason, UUID receiptId, String performedBy, Instant createdAt) {
	public static InventoryMovementResponse from(InventoryMovement movement) {
		Warehouse counterparty = movement.getCounterpartyWarehouse();
		return new InventoryMovementResponse(movement.getId(), movement.getType(),
				movement.getWarehouse().getId(), movement.getWarehouse().getName(),
				counterparty == null ? null : counterparty.getId(),
				counterparty == null ? null : counterparty.getName(),
				movement.getProduct().getId(), movement.getProduct().getCode(),
				movement.getProduct().getName(), movement.getProduct().getDefaultMeasurementUnit().name(),
				movement.getQuantity(), movement.getBalanceBefore(), movement.getBalanceAfter(),
				movement.getReason(), movement.getReceipt() == null ? null : movement.getReceipt().getId(),
				movement.getPerformedBy() == null ? null : movement.getPerformedBy().getDisplayName(),
				movement.getCreatedAt());
	}
}
