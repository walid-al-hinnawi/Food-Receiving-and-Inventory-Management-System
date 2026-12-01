package com.foodinventory.reporting;

import java.util.List;
import java.util.UUID;

public record MonthlyProductTotal(
		UUID productId,
		String productCode,
		String productName,
		long receiptCount,
		List<WeightTotal> totalsByUnit) {
}
