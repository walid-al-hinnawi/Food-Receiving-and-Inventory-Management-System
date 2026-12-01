package com.foodinventory.auth;

public class UserNotFoundException extends RuntimeException {

	public UserNotFoundException() {
		super("User not found.");
	}
}
