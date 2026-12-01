package com.foodinventory.product;

public class DuplicateProductCodeException extends RuntimeException {

	public DuplicateProductCodeException() {
		super("A product with this code already exists.");
	}
}
