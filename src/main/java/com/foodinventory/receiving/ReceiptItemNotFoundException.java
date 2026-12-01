package com.foodinventory.receiving;

public class ReceiptItemNotFoundException extends RuntimeException {

	public ReceiptItemNotFoundException() {
		super("Receipt item not found.");
	}
}
