package com.foodinventory.auth;

public class InvalidRoleException extends RuntimeException {

	public InvalidRoleException() {
		super("One or more requested roles are invalid.");
	}
}
