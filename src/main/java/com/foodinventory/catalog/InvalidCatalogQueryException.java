package com.foodinventory.catalog;

public class InvalidCatalogQueryException extends RuntimeException {

	public InvalidCatalogQueryException(String message) {
		super(message);
	}
}
