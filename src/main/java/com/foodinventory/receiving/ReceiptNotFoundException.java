package com.foodinventory.receiving;

public class ReceiptNotFoundException extends RuntimeException {

	public ReceiptNotFoundException() {
		super("Goods receipt not found.");
	}
}
