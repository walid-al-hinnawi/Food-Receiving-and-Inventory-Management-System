package com.foodinventory.receiving;

import java.math.BigDecimal;
import java.util.UUID;

public record GoodsReceiptItemResponse(
		UUID id,
		UUID productId,
		String productCode,
		String productName,
		BigDecimal weight,
		MeasurementUnit measurementUnit,
		String notes,
		ItemInspectionStatus inspectionStatus) {
}
