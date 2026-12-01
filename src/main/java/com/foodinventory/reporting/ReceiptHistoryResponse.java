package com.foodinventory.reporting;

import com.foodinventory.receiving.ReceiptStatus;

import java.time.Instant;
import java.util.UUID;

public record ReceiptHistoryResponse(
		UUID id,
		String receiptNumber,
		Instant receivedAt,
		UUID supplierId,
		String supplierName,
		UUID employeeId,
		String employeeName,
		ReceiptStatus status,
		long itemCount,
		Instant createdAt) {
}
