package com.foodinventory.receiving;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

public record PendingInspectionResponse(
		UUID receiptId,
		String receiptNumber,
		Instant receivedAt,
		UUID itemId,
		UUID productId,
		String productCode,
		String productName,
		BigDecimal weight,
		MeasurementUnit measurementUnit,
		ItemInspectionStatus inspectionStatus,
		long inspectionCount) {
}
