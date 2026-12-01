package com.foodinventory.receiving;

import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

public record GoodsReceiptResponse(
		UUID id,
		String receiptNumber,
		LocalDate receivingDate,
		UUID supplierId,
		String supplierName,
		UUID employeeId,
		String employeeName,
		ReceiptStatus status,
		String notes,
		List<GoodsReceiptItemResponse> items,
		Instant createdAt,
		Instant updatedAt) {
}
