package com.foodinventory.reporting;

import com.foodinventory.receiving.MeasurementUnit;
import com.foodinventory.receiving.ReceiptStatus;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.isNull;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

class ReportServiceTests {

	private final ReportQueryRepository repository = mock(ReportQueryRepository.class);
	private final ReportService service = new ReportService(repository);

	@BeforeEach
	void setUp() {
		MonthlyReceiptAggregate today = mock(MonthlyReceiptAggregate.class);
		when(today.getTotalReceipts()).thenReturn(2L);
		when(today.getTotalReceivedItems()).thenReturn(3L);
		MonthlyReceiptAggregate month = mock(MonthlyReceiptAggregate.class);
		when(month.getTotalReceipts()).thenReturn(7L);
		when(month.getTotalReceivedItems()).thenReturn(12L);
		when(repository.monthlySummary(any(), any(), isNull(), isNull(), isNull(), isNull()))
				.thenReturn(today, month);
		when(repository.monthlyProductWeights(any(), any(), isNull(), isNull(), isNull(), isNull()))
				.thenReturn(
						List.of(
								weight(MeasurementUnit.KG, "5.500"),
								weight(MeasurementUnit.PIECE, "4")),
						List.of(
								weight(MeasurementUnit.KG, "15.250"),
								weight(MeasurementUnit.PIECE, "12")));
		when(repository.itemsAwaitingInspection()).thenReturn(4L);
		when(repository.approvedReceipts(any(), any())).thenReturn(3L);
		when(repository.rejectedItems(any(), any())).thenReturn(2L);
		when(repository.totalProducts()).thenReturn(24L);
		when(repository.totalSuppliers()).thenReturn(8L);
		when(repository.totalReceipts()).thenReturn(24L);
		when(repository.receiptsByStatus(ReceiptStatus.REJECTED)).thenReturn(5L);
	}

	@Test
	void dashboardReturnsBackendTotalsGroupedByMeasurementUnit() {
		DashboardReport result = service.dashboard(LocalDate.of(2026, 11, 4));

		assertThat(result.totalProducts()).isEqualTo(24);
		assertThat(result.totalSuppliers()).isEqualTo(8);
		assertThat(result.totalReceipts()).isEqualTo(24);
		assertThat(result.rejectedReceipts()).isEqualTo(5);
		assertThat(result.receiptsToday()).isEqualTo(2);
		assertThat(result.weightReceivedToday())
				.containsExactly(
						new WeightTotal(MeasurementUnit.KG, new BigDecimal("5.500")),
						new WeightTotal(MeasurementUnit.PIECE, new BigDecimal("4")));
		assertThat(result.itemsAwaitingInspection()).isEqualTo(4);
		assertThat(result.approvedReceiptsThisMonth()).isEqualTo(3);
		assertThat(result.rejectedItemsThisMonth()).isEqualTo(2);
		assertThat(result.monthlyReceiptCount()).isEqualTo(7);
		assertThat(result.monthlyWeightTotals())
				.containsExactly(
						new WeightTotal(MeasurementUnit.KG, new BigDecimal("15.250")),
						new WeightTotal(MeasurementUnit.PIECE, new BigDecimal("12")));
	}

	@Test
	void rejectsInvalidTrendRanges() {
		assertThatThrownBy(() -> service.receivingTrends(
				LocalDate.of(2026, 11, 5),
				LocalDate.of(2026, 11, 4),
				TrendInterval.DAY))
				.isInstanceOf(com.foodinventory.catalog.InvalidCatalogQueryException.class);
	}

	private ProductWeightRow weight(MeasurementUnit unit, String amount) {
		return new ProductWeightRow(
				UUID.randomUUID(), "CODE", "Product", unit, new BigDecimal(amount));
	}
}
