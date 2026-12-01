package com.foodinventory.supplier;

public class SupplierNotFoundException extends RuntimeException {

	public SupplierNotFoundException() {
		super("Supplier not found.");
	}
}
