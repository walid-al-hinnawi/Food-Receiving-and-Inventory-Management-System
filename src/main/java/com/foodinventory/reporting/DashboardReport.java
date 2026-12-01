package com.foodinventory.reporting;

import java.time.LocalDate;
import java.util.List;

public record DashboardReport(
		LocalDate date,
		long totalProducts,
		long totalSuppliers,
		long totalReceipts,
		long rejectedReceipts,
		long receiptsToday,
		List<WeightTotal> weightReceivedToday,
		long itemsAwaitingInspection,
		long approvedReceiptsThisMonth,
		long rejectedItemsThisMonth,
		long monthlyReceiptCount,
		List<WeightTotal> monthlyWeightTotals) {
}
