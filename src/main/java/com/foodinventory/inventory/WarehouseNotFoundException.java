package com.foodinventory.inventory;

public class WarehouseNotFoundException extends RuntimeException {
	public WarehouseNotFoundException() {
		super("Warehouse not found.");
	}
}
