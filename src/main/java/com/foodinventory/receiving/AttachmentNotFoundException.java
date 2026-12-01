package com.foodinventory.receiving;

public class AttachmentNotFoundException extends RuntimeException {

	public AttachmentNotFoundException() {
		super("Attachment not found.");
	}
}
