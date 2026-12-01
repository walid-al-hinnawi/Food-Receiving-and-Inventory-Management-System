package com.foodinventory.receiving;

public class InvalidReceiptDataException extends RuntimeException {

	public InvalidReceiptDataException(String message) {
		super(message);
	}
}
