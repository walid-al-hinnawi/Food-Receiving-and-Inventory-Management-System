package com.foodinventory.inventory;

import java.util.UUID;

public record WarehouseResponse(UUID id, String name, boolean active, boolean defaultWarehouse) {
	public static WarehouseResponse from(Warehouse warehouse) {
		return new WarehouseResponse(warehouse.getId(), warehouse.getName(),
				warehouse.isActive(), warehouse.isDefaultWarehouse());
	}
}
