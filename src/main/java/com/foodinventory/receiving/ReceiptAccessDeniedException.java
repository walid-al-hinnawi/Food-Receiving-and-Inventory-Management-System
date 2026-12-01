package com.foodinventory.receiving;

public class ReceiptAccessDeniedException extends RuntimeException {

	public ReceiptAccessDeniedException() {
		super("You do not have permission to modify this receipt.");
	}
}
