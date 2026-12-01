package com.foodinventory.receiving;

public class AttachmentTooLargeException extends RuntimeException {

	public AttachmentTooLargeException() {
		super("Uploaded image exceeds the configured maximum file size.");
	}
}
