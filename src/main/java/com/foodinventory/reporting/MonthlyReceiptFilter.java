package com.foodinventory.reporting;

import com.foodinventory.receiving.ReceiptStatus;

import java.time.Instant;
import java.util.UUID;

public record MonthlyReceiptFilter(
		Instant fromInclusive,
		Instant toExclusive,
		UUID productId,
		UUID supplierId,
		UUID employeeId,
		ReceiptStatus status) {
}
