package com.foodinventory.reporting;

import com.foodinventory.receiving.MeasurementUnit;

import java.math.BigDecimal;
import java.util.UUID;

public record ProductWeightRow(
		UUID productId,
		String productCode,
		String productName,
		MeasurementUnit totalUnit,
		BigDecimal totalWeight) {
}
