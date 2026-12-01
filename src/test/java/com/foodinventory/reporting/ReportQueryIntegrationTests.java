package com.foodinventory.reporting;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

import java.time.LocalDate;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
class ReportQueryIntegrationTests {

	@Autowired
	private ReportService reportService;

	@Test
	void dashboardAndTrendQueriesReturnEmptyAggregatesWithoutInventingRecords() {
		LocalDate emptyDate = LocalDate.of(1900, 11, 4);
		DashboardReport dashboard = reportService.dashboard(emptyDate);

		assertThat(dashboard.receiptsToday()).isZero();
		assertThat(dashboard.weightReceivedToday()).isEmpty();
		assertThat(dashboard.monthlyReceiptCount()).isZero();
		assertThat(dashboard.monthlyWeightTotals()).isEmpty();
		assertThat(reportService.receivingTrends(
				LocalDate.of(1900, 11, 1),
				LocalDate.of(1900, 11, 30),
				TrendInterval.DAY)).isEmpty();
		assertThat(reportService.receivingTrends(
				LocalDate.of(1900, 1, 1),
				LocalDate.of(1900, 12, 31),
				TrendInterval.MONTH)).isEmpty();
		assertThat(reportService.reportEmployees()).isNotNull();
	}
}
