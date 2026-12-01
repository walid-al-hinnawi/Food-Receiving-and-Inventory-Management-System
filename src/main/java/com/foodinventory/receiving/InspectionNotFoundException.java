package com.foodinventory.receiving;

public class InspectionNotFoundException extends RuntimeException {

	public InspectionNotFoundException() {
		super("Quality inspection not found.");
	}
}
