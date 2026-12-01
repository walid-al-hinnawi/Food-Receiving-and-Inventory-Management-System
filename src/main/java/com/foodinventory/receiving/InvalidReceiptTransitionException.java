package com.foodinventory.receiving;

public class InvalidReceiptTransitionException extends RuntimeException {

	public InvalidReceiptTransitionException(String message) {
		super(message);
	}
}
