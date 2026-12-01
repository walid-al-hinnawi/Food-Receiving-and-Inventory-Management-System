import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/page_result.dart';
import '../../../core/network/api_client.dart';
import '../../products/data/product.dart';
import '../../products/data/product_repository.dart';
import '../../suppliers/data/supplier.dart';
import '../../suppliers/data/supplier_repository.dart';
import 'report.dart';

final reportRepositoryProvider = Provider<ReportRepository>(
  (ref) => ReportRepository(ref.watch(dioProvider)),
);

final dashboardDataProvider = FutureProvider<DashboardData>(
  (ref) =>
      ref.watch(reportRepositoryProvider).dashboardData(DateTime.now().toUtc()),
);

final reportProductOptionsProvider = FutureProvider<List<Product>>(
  (ref) => _loadProducts(ref.watch(productRepositoryProvider)),
);

final reportSupplierOptionsProvider = FutureProvider<List<Supplier>>(
  (ref) => _loadSuppliers(ref.watch(supplierRepositoryProvider)),
);

final reportEmployeeOptionsProvider = FutureProvider<List<ReportEmployee>>(
  (ref) => ref.watch(reportRepositoryProvider).employees(),
);

final reportSnapshotProvider =
    FutureProvider.family<ReportSnapshot, ReportQuery>(
      (ref, query) => ref.watch(reportRepositoryProvider).snapshot(query),
    );

class ReportSnapshot {
  const ReportSnapshot({
    required this.summary,
    required this.products,
    required this.quality,
    required this.receipts,
  });

  final MonthlyReceiptSummary summary;
  final List<MonthlyProductTotal> products;
  final MonthlyQualityReport quality;
  final PageResult<ReportReceipt> receipts;
}

class ReportQuery {
  const ReportQuery({
    required this.year,
    required this.month,
    this.productId,
    this.supplierId,
    this.employeeId,
    this.status,
    this.page = 0,
  });

  final int year;
  final int month;
  final String? productId;
  final String? supplierId;
  final String? employeeId;
  final String? status;
  final int page;

  @override
  bool operator ==(Object other) =>
      other is ReportQuery &&
      other.year == year &&
      other.month == month &&
      other.productId == productId &&
      other.supplierId == supplierId &&
      other.employeeId == employeeId &&
      other.status == status &&
      other.page == page;

  @override
  int get hashCode =>
      Object.hash(year, month, productId, supplierId, employeeId, status, page);
}

class ReportRepository {
  const ReportRepository(this._dio);

  final Dio _dio;

  Future<DashboardData> dashboardData(DateTime now) async {
    final date = _date(now);
    final monthStart = DateTime(now.year, now.month);
    final yearStart = DateTime(now.year, now.month - 11);
    final results = await Future.wait<Object>([
      _getDashboard(date),
      _trends(from: _date(monthStart), to: date, interval: 'DAY'),
      _trends(
        from: _date(yearStart),
        to: _date(DateTime(now.year, now.month + 1, 0)),
        interval: 'MONTH',
      ),
      _monthlyProducts(now.year, now.month),
      _monthlyQuality(
        now.year,
        now.month,
        filters: _monthlyParametersFor(now.year, now.month),
      ),
    ]);
    return DashboardData(
      report: results[0] as DashboardReport,
      dailyActivity: results[1] as List<ReceivingTrendPoint>,
      monthlyActivity: results[2] as List<ReceivingTrendPoint>,
      products: results[3] as List<MonthlyProductTotal>,
      quality: results[4] as MonthlyQualityReport,
    );
  }

  Future<ReportSnapshot> snapshot(ReportQuery query) async {
    final params = _monthlyParameters(query);
    final from = _date(DateTime(query.year, query.month));
    final to = _date(DateTime(query.year, query.month + 1, 0));
    final filtered = <String, dynamic>{
      ...params,
      if (query.productId != null) 'productId': query.productId,
      if (query.supplierId != null) 'supplierId': query.supplierId,
      if (query.employeeId != null) 'employeeId': query.employeeId,
      if (query.status != null) 'status': query.status,
    };
    final results = await Future.wait<Object>([
      _monthlySummary(filtered),
      _monthlyProducts(query.year, query.month, filters: filtered),
      _monthlyQuality(query.year, query.month, filters: filtered),
      _receiptHistory(from: from, to: to, filters: filtered, page: query.page),
    ]);
    return ReportSnapshot(
      summary: results[0] as MonthlyReceiptSummary,
      products: results[1] as List<MonthlyProductTotal>,
      quality: results[2] as MonthlyQualityReport,
      receipts: results[3] as PageResult<ReportReceipt>,
    );
  }

  Future<List<ReportEmployee>> employees() async {
    final response = await _dio.get<List<dynamic>>('reports/employees');
    return response.data!
        .cast<Map<String, dynamic>>()
        .map(ReportEmployee.fromJson)
        .toList(growable: false);
  }

  Future<DashboardReport> _getDashboard(String date) async {
    final response = await _dio.get<Map<String, dynamic>>(
      'reports/dashboard',
      queryParameters: {'date': date},
    );
    return DashboardReport.fromJson(response.data!);
  }

  Future<List<ReceivingTrendPoint>> _trends({
    required String from,
    required String to,
    required String interval,
  }) async {
    final response = await _dio.get<List<dynamic>>(
      'reports/trends',
      queryParameters: {'from': from, 'to': to, 'interval': interval},
    );
    return response.data!
        .cast<Map<String, dynamic>>()
        .map(ReceivingTrendPoint.fromJson)
        .toList(growable: false);
  }

  Future<MonthlyReceiptSummary> _monthlySummary(
    Map<String, dynamic> filters,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      'reports/monthly',
      queryParameters: filters,
    );
    return MonthlyReceiptSummary.fromJson(response.data!);
  }

  Future<List<MonthlyProductTotal>> _monthlyProducts(
    int year,
    int month, {
    Map<String, dynamic>? filters,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      'reports/monthly/products',
      queryParameters: {..._monthlyParametersFor(year, month), ...?filters},
    );
    return (response.data!['products'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(MonthlyProductTotal.fromJson)
        .toList(growable: false);
  }

  Future<MonthlyQualityReport> _monthlyQuality(
    int year,
    int month, {
    required Map<String, dynamic> filters,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      'reports/monthly/quality',
      queryParameters: {
        ..._monthlyParametersFor(year, month),
        ...filters,
        'page': 0,
        'size': 20,
      },
    );
    return MonthlyQualityReport.fromJson(response.data!);
  }

  Future<PageResult<ReportReceipt>> _receiptHistory({
    required String from,
    required String to,
    required Map<String, dynamic> filters,
    required int page,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      'reports/receipts',
      queryParameters: {
        'from': from,
        'to': to,
        ...filters,
        'page': page,
        'size': 15,
        'sort': 'receivedAt,desc',
      },
    );
    return PageResult.fromJson(response.data!, ReportReceipt.fromJson);
  }

  Map<String, dynamic> _monthlyParameters(ReportQuery query) =>
      _monthlyParametersFor(query.year, query.month);

  Map<String, dynamic> _monthlyParametersFor(int year, int month) => {
    'year': year,
    'month': month,
  };

  String _date(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

Future<List<Product>> _loadProducts(ProductRepository repository) async {
  final products = <Product>[];
  var page = 0;
  while (true) {
    final result = await repository.search(ProductQuery(page: page, size: 100));
    products.addAll(result.content);
    if (result.last) return products;
    page++;
  }
}

Future<List<Supplier>> _loadSuppliers(SupplierRepository repository) async {
  final suppliers = <Supplier>[];
  var page = 0;
  while (true) {
    final result = await repository.search(
      SupplierQuery(page: page, size: 100),
    );
    suppliers.addAll(result.content);
    if (result.last) return suppliers;
    page++;
  }
}
