package com.foodinventory.receiving;

import java.time.Instant;
import java.util.UUID;

public record AttachmentResponse(
		UUID id,
		UUID receiptItemId,
		String originalFilename,
		String contentType,
		long sizeBytes,
		UUID uploadedById,
		String uploadedByName,
		Instant uploadedAt) {
}
