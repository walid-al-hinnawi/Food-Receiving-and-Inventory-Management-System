package com.foodinventory.reporting;

import com.foodinventory.receiving.ItemInspectionStatus;
import com.foodinventory.receiving.MeasurementUnit;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

public record ReportItemResponse(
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
		UUID supplierId,
		UUID employeeId) {
}
