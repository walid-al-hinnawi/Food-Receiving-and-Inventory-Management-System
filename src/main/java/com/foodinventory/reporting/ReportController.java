package com.foodinventory.reporting;

import com.foodinventory.common.api.PageResponse;
import com.foodinventory.receiving.ReceiptStatus;
import org.springframework.data.domain.Sort;
import org.springframework.data.web.SortDefault;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/reports")
public class ReportController {

	private final ReportService reportService;

	public ReportController(ReportService reportService) {
		this.reportService = reportService;
	}

	@GetMapping("/dashboard")
	public DashboardReport dashboard(
			@RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate date) {
		return reportService.dashboard(date);
	}

	@GetMapping("/trends")
	public List<ReceivingTrendPoint> receivingTrends(
			@RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate from,
			@RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate to,
			@RequestParam TrendInterval interval) {
		return reportService.receivingTrends(from, to, interval);
	}

	@GetMapping("/employees")
	public List<EmployeeReportOption> reportEmployees() {
		return reportService.reportEmployees();
	}

	@GetMapping("/monthly")
	public MonthlyReceiptSummary monthly(
			@RequestParam int year,
			@RequestParam int month,
			@RequestParam(required = false) UUID productId,
			@RequestParam(required = false) UUID supplierId,
			@RequestParam(required = false) UUID employeeId,
			@RequestParam(required = false) ReceiptStatus status) {
		return reportService.monthly(year, month, productId, supplierId, employeeId, status);
	}

	@GetMapping("/monthly/products")
	public MonthlyProductReport monthlyProducts(
			@RequestParam int year,
			@RequestParam int month,
			@RequestParam(required = false) UUID productId,
			@RequestParam(required = false) UUID supplierId,
			@RequestParam(required = false) UUID employeeId,
			@RequestParam(required = false) ReceiptStatus status) {
		return reportService.monthlyProducts(year, month, productId, supplierId, employeeId, status);
	}

	@GetMapping("/monthly/quality")
	public MonthlyQualityReport monthlyQuality(
			@RequestParam int year,
			@RequestParam int month,
			@RequestParam(required = false) UUID productId,
			@RequestParam(required = false) UUID supplierId,
			@RequestParam(required = false) UUID employeeId,
			@RequestParam(required = false) ReceiptStatus status,
			@RequestParam(defaultValue = "0") int page,
			@RequestParam(defaultValue = "20") int size) {
		return reportService.monthlyQuality(year, month, productId, supplierId, employeeId, status, page, size);
	}

	@GetMapping("/receipts")
	public PageResponse<ReceiptHistoryResponse> receiptHistory(
			@RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate from,
			@RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate to,
			@RequestParam(required = false) String receiptNumber,
			@RequestParam(required = false) UUID productId,
			@RequestParam(required = false) UUID supplierId,
			@RequestParam(required = false) UUID employeeId,
			@RequestParam(required = false) ReceiptStatus status,
			@RequestParam(defaultValue = "0") int page,
			@RequestParam(defaultValue = "20") int size,
			@SortDefault.SortDefaults({
					@SortDefault(sort = "receivedAt", direction = Sort.Direction.DESC),
					@SortDefault(sort = "id", direction = Sort.Direction.DESC)
			}) Sort sort) {
		return reportService.receipts(from, to, receiptNumber, productId, supplierId, employeeId, status,
				page, size, sort);
	}
}
