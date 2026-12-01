package com.foodinventory.receiving;

import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;

public record GoodsReceiptSummaryResponse(
		UUID id,
		String receiptNumber,
		LocalDate receivingDate,
		UUID supplierId,
		String supplierName,
		UUID employeeId,
		String employeeName,
		ReceiptStatus status,
		int itemCount,
		Instant createdAt,
		Instant updatedAt) {
}
