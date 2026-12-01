package com.foodinventory.auth;

public class EmailAlreadyInUseException extends RuntimeException {

	public EmailAlreadyInUseException() {
		super("A user with this username already exists.");
	}
}
