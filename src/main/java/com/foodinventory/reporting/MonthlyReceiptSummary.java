package com.foodinventory.reporting;

public record MonthlyReceiptSummary(
		int year,
		int month,
		long totalReceipts,
		long totalReceivedItems) {
}
