package com.foodinventory.audit;

public class AuditLogNotFoundException extends RuntimeException {

	public AuditLogNotFoundException() {
		super("Audit log not found.");
	}
}
