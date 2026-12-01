package com.foodinventory.receiving;

import java.time.Instant;
import java.util.UUID;

public record QualityInspectionResponse(
		UUID id,
		UUID receiptItemId,
		ItemInspectionStatus result,
		QuantityVerificationResult quantityVerification,
		QualityVerificationResult qualityVerification,
		UUID inspectorId,
		String inspectorName,
		Instant inspectedAt,
		String notes) {
}
