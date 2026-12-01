package com.foodinventory.reporting;

import com.foodinventory.catalog.InvalidCatalogQueryException;
import com.foodinventory.common.api.PageResponse;
import com.foodinventory.receiving.ReceiptStatus;
import com.foodinventory.receiving.MeasurementUnit;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.time.DateTimeException;
import java.time.LocalDate;
import java.time.YearMonth;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.math.BigDecimal;
import java.util.stream.Collectors;

@Service
public class ReportService {

	private static final int MAX_PAGE_SIZE = 100;
	private static final Sort HISTORY_DEFAULT_SORT = Sort.by(
			Sort.Order.desc("receivedAt"), Sort.Order.desc("id"));
	private static final Map<String, String> HISTORY_SORT_FIELDS = Map.of(
			"receivedAt", "receivedAt",
			"receiptNumber", "receiptReference",
			"status", "status",
			"createdAt", "createdAt",
			"id", "id");

	private final ReportQueryRepository reportQueryRepository;

	public ReportService(ReportQueryRepository reportQueryRepository) {
		this.reportQueryRepository = reportQueryRepository;
	}

	@Transactional(readOnly = true)
	public DashboardReport dashboard(LocalDate date) {
		if (date == null) {
			throw new InvalidCatalogQueryException("A dashboard date is required.");
		}
		YearMonth month = YearMonth.from(date);
		Instant dayFrom = date.atStartOfDay(ZoneOffset.UTC).toInstant();
		Instant dayTo = date.plusDays(1).atStartOfDay(ZoneOffset.UTC).toInstant();
		Instant monthFrom = month.atDay(1).atStartOfDay(ZoneOffset.UTC).toInstant();
		Instant monthTo = month.plusMonths(1).atDay(1).atStartOfDay(ZoneOffset.UTC).toInstant();
		MonthlyReceiptAggregate today = reportQueryRepository.monthlySummary(
				dayFrom, dayTo, null, null, null, null);
		MonthlyReceiptAggregate thisMonth = reportQueryRepository.monthlySummary(
				monthFrom, monthTo, null, null, null, null);
		return new DashboardReport(
				date,
				reportQueryRepository.totalProducts(),
				reportQueryRepository.totalSuppliers(),
				reportQueryRepository.totalReceipts(),
				reportQueryRepository.receiptsByStatus(ReceiptStatus.REJECTED),
				value(today.getTotalReceipts()),
				weightsByUnit(reportQueryRepository.monthlyProductWeights(
						dayFrom, dayTo, null, null, null, null)),
				reportQueryRepository.itemsAwaitingInspection(),
				reportQueryRepository.approvedReceipts(monthFrom, monthTo),
				reportQueryRepository.rejectedItems(monthFrom, monthTo),
				value(thisMonth.getTotalReceipts()),
				weightsByUnit(reportQueryRepository.monthlyProductWeights(
						monthFrom, monthTo, null, null, null, null)));
	}

	@Transactional(readOnly = true)
	public List<ReceivingTrendPoint> receivingTrends(
			LocalDate from, LocalDate to, TrendInterval interval) {
		if (from == null || to == null || from.isAfter(to)) {
			throw new InvalidCatalogQueryException("A valid from and to date range is required.");
		}
		if (interval == null) {
			throw new InvalidCatalogQueryException("A DAY or MONTH trend interval is required.");
		}
		if (interval == TrendInterval.DAY && to.toEpochDay() - from.toEpochDay() > 366) {
			throw new InvalidCatalogQueryException("Daily trends are limited to 367 days.");
		}
		if (interval == TrendInterval.MONTH && to.toEpochDay() - from.toEpochDay() > 3660) {
			throw new InvalidCatalogQueryException("Monthly trends are limited to 10 years.");
		}
		Instant fromInclusive = from.atStartOfDay(ZoneOffset.UTC).toInstant();
		Instant toExclusive = to.plusDays(1).atStartOfDay(ZoneOffset.UTC).toInstant();
		List<ReceivingTrendAggregate> aggregates = interval == TrendInterval.DAY
				? reportQueryRepository.dailyReceivingTrends(fromInclusive, toExclusive)
				: reportQueryRepository.monthlyReceivingTrends(fromInclusive, toExclusive);
		return aggregates.stream()
				.map(row -> new ReceivingTrendPoint(
						LocalDate.of(row.year(), row.month(), row.day()), row.receipts()))
				.toList();
	}

	@Transactional(readOnly = true)
	public List<EmployeeReportOption> reportEmployees() {
		return reportQueryRepository.reportEmployees();
	}

	@Transactional(readOnly = true)
	public MonthlyReceiptSummary monthly(
			int year, int month, UUID productId, UUID supplierId, UUID employeeId, ReceiptStatus status) {
		MonthlyReceiptFilter filter = monthlyFilter(year, month, productId, supplierId, employeeId, status);
		MonthlyReceiptAggregate aggregate = reportQueryRepository.monthlySummary(
				filter.fromInclusive(), filter.toExclusive(), productId, supplierId, employeeId, statusName(status));
		return new MonthlyReceiptSummary(
				year, month, value(aggregate.getTotalReceipts()), value(aggregate.getTotalReceivedItems()));
	}

	@Transactional(readOnly = true)
	public MonthlyProductReport monthlyProducts(
			int year, int month, UUID productId, UUID supplierId, UUID employeeId, ReceiptStatus status) {
		MonthlyReceiptFilter filter = monthlyFilter(year, month, productId, supplierId, employeeId, status);
		List<ProductWeightRow> weights = reportQueryRepository.monthlyProductWeights(
				filter.fromInclusive(), filter.toExclusive(), productId, supplierId, employeeId, status);
		Map<UUID, Long> receiptCounts = reportQueryRepository.monthlyProductReceiptCounts(
						filter.fromInclusive(), filter.toExclusive(), productId, supplierId, employeeId, status)
				.stream()
				.collect(Collectors.toMap(ProductReceiptCountRow::productId,
						row -> value(row.receiptCount())));

		Map<UUID, List<WeightTotal>> totalsByProduct = new LinkedHashMap<>();
		Map<UUID, ProductWeightRow> products = new LinkedHashMap<>();
		for (ProductWeightRow row : weights) {
			products.putIfAbsent(row.productId(), row);
			totalsByProduct.computeIfAbsent(row.productId(), ignored -> new ArrayList<>())
					.add(new WeightTotal(row.totalUnit(), row.totalWeight()));
		}

		List<MonthlyProductTotal> results = products.entrySet().stream()
				.map(entry -> {
					ProductWeightRow product = entry.getValue();
					return new MonthlyProductTotal(
							entry.getKey(),
							product.productCode(),
							product.productName(),
							receiptCounts.getOrDefault(entry.getKey(), 0L),
							totalsByProduct.get(entry.getKey()));
				})
				.toList();
		return new MonthlyProductReport(year, month, results);
	}

	@Transactional(readOnly = true)
	public MonthlyQualityReport monthlyQuality(
			int year,
			int month,
			UUID productId,
			UUID supplierId,
			UUID employeeId,
			ReceiptStatus status,
			int page,
			int size) {
		MonthlyReceiptFilter filter = monthlyFilter(year, month, productId, supplierId, employeeId, status);
		Pageable pageable = pageRequest(page, size, Sort.unsorted());
		MonthlyQualityAggregate aggregate = reportQueryRepository.monthlyQuality(
				filter.fromInclusive(), filter.toExclusive(), productId, supplierId, employeeId, statusName(status));
		Page<ReportItemResponse> exceptions = reportQueryRepository.failedAndConditionalItems(
						filter.fromInclusive(), filter.toExclusive(), productId, supplierId, employeeId,
						status, pageable);
		return new MonthlyQualityReport(
				year,
				month,
				value(aggregate.getInspectedItems()),
				value(aggregate.getPassedItems()),
				value(aggregate.getFailedItems()),
				value(aggregate.getConditionalItems()),
				value(aggregate.getPendingItems()),
				value(aggregate.getInspectionRecords()),
				value(aggregate.getQuantityCorrectChecks()),
				value(aggregate.getQuantityIncorrectChecks()),
				value(aggregate.getQuantityReviewChecks()),
				value(aggregate.getQualityAcceptableChecks()),
				value(aggregate.getQualityUnacceptableChecks()),
				value(aggregate.getQualityReviewChecks()),
				PageResponse.from(exceptions));
	}

	@Transactional(readOnly = true)
	public PageResponse<ReceiptHistoryResponse> receipts(
			LocalDate from,
			LocalDate to,
			String receiptNumber,
			UUID productId,
			UUID supplierId,
			UUID employeeId,
			ReceiptStatus status,
			int page,
			int size,
			Sort sort) {
		if (from == null && to == null) {
			throw new InvalidCatalogQueryException("At least one receipt date bound (from or to) is required.");
		}
		if (from != null && to != null && from.isAfter(to)) {
			throw new InvalidCatalogQueryException("The from date must be on or before the to date.");
		}
		Instant fromInclusive = from == null ? null : from.atStartOfDay(ZoneOffset.UTC).toInstant();
		Instant toExclusive = to == null ? null : to.plusDays(1).atStartOfDay(ZoneOffset.UTC).toInstant();
		Pageable pageable = pageRequest(page, size, validateHistorySort(sort));
		Page<ReceiptHistoryResponse> result = reportQueryRepository.receiptHistory(
				fromInclusive,
				toExclusive,
				normalizeReceiptNumber(receiptNumber),
				productId,
				supplierId,
				employeeId,
				status,
				pageable);
		return PageResponse.from(result);
	}

	private MonthlyReceiptFilter monthlyFilter(
			int year, int month, UUID productId, UUID supplierId, UUID employeeId, ReceiptStatus status) {
		if (year < 1 || month < 1 || month > 12) {
			throw new InvalidCatalogQueryException("Year and month must identify a valid calendar month.");
		}
		YearMonth yearMonth;
		try {
			yearMonth = YearMonth.of(year, month);
		} catch (DateTimeException exception) {
			throw new InvalidCatalogQueryException("Year and month must identify a valid calendar month.");
		}
		Instant from = yearMonth.atDay(1).atStartOfDay(ZoneOffset.UTC).toInstant();
		Instant to = yearMonth.plusMonths(1).atDay(1).atStartOfDay(ZoneOffset.UTC).toInstant();
		return new MonthlyReceiptFilter(from, to, productId, supplierId, employeeId, status);
	}

	private Sort validateHistorySort(Sort requestedSort) {
		if (requestedSort == null || requestedSort.isUnsorted()) {
			return HISTORY_DEFAULT_SORT;
		}
		for (Sort.Order order : requestedSort) {
			if (!HISTORY_SORT_FIELDS.containsKey(order.getProperty())) {
				throw new InvalidCatalogQueryException("Unsupported receipt-history sort field.");
			}
		}
		List<Sort.Order> orders = new ArrayList<>();
		for (Sort.Order order : requestedSort) {
			orders.add(order.withProperty(HISTORY_SORT_FIELDS.get(order.getProperty())));
		}
		Sort stableSort = Sort.by(orders);
		if (requestedSort.stream().noneMatch(order -> order.getProperty().equals("id"))) {
			stableSort = stableSort.and(Sort.by(Sort.Order.desc("id")));
		}
		return stableSort;
	}

	private Pageable pageRequest(int page, int size, Sort sort) {
		if (page < 0 || size < 1 || size > MAX_PAGE_SIZE) {
			throw new InvalidCatalogQueryException("Page must be non-negative and size must be between 1 and 100.");
		}
		return PageRequest.of(page, size, sort);
	}

	private String normalizeReceiptNumber(String value) {
		return value == null || value.isBlank() ? null : value.trim();
	}

	private List<WeightTotal> weightsByUnit(List<ProductWeightRow> rows) {
		Map<MeasurementUnit, BigDecimal> totals = new LinkedHashMap<>();
		for (ProductWeightRow row : rows) {
			totals.merge(row.totalUnit(), row.totalWeight(), BigDecimal::add);
		}
		return totals.entrySet().stream()
				.map(entry -> new WeightTotal(entry.getKey(), entry.getValue()))
				.toList();
	}

	private String statusName(ReceiptStatus status) {
		return status == null ? null : status.name();
	}

	private long value(Long value) {
		return value == null ? 0 : value;
	}
}
