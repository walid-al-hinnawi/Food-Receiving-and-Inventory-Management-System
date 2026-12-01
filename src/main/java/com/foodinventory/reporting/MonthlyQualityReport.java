package com.foodinventory.reporting;

import com.foodinventory.common.api.PageResponse;

public record MonthlyQualityReport(
		int year,
		int month,
		long inspectedItems,
		long passedItems,
		long failedItems,
		long conditionalItems,
		long pendingItems,
		long inspectionRecords,
		long quantityCorrectChecks,
		long quantityIncorrectChecks,
		long quantityReviewChecks,
		long qualityAcceptableChecks,
		long qualityUnacceptableChecks,
		long qualityReviewChecks,
		PageResponse<ReportItemResponse> failedAndConditionalItems) {
}
