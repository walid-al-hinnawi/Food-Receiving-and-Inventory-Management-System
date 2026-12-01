package com.foodinventory.reporting;

public interface MonthlyQualityAggregate {

	Long getInspectedItems();

	Long getPassedItems();

	Long getFailedItems();

	Long getConditionalItems();

	Long getPendingItems();

	Long getInspectionRecords();

	Long getQuantityCorrectChecks();

	Long getQuantityIncorrectChecks();

	Long getQuantityReviewChecks();

	Long getQualityAcceptableChecks();

	Long getQualityUnacceptableChecks();

	Long getQualityReviewChecks();
}
