import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/reports/data/report_repository.dart';

void main() {
  test('dashboard uses API-provided aggregates and trend buckets', () async {
    final requests = <RequestOptions>[];
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1/'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          final data = switch (options.path) {
            'reports/dashboard' => {
              'date': '2026-11-04',
              'totalProducts': 24,
              'totalSuppliers': 8,
              'totalReceipts': 30,
              'rejectedReceipts': 3,
              'receiptsToday': 3,
              'weightReceivedToday': [
                {'unit': 'KG', 'totalWeight': 12.5},
                {'unit': 'PIECE', 'totalWeight': 7},
              ],
              'itemsAwaitingInspection': 2,
              'approvedReceiptsThisMonth': 4,
              'rejectedItemsThisMonth': 1,
              'monthlyReceiptCount': 9,
              'monthlyWeightTotals': [
                {'unit': 'KG', 'totalWeight': 40},
              ],
            },
            'reports/trends' => [
              {'period': '2026-11-01', 'receipts': 2},
            ],
            'reports/monthly/products' => {
              'year': 2026,
              'month': 11,
              'products': [],
            },
            'reports/monthly/quality' => {
              'inspectedItems': 0,
              'passedItems': 0,
              'failedItems': 0,
              'conditionalItems': 0,
              'pendingItems': 0,
              'failedAndConditionalItems': _page([]),
            },
            _ => throw StateError('Unexpected endpoint ${options.path}'),
          };
          handler.resolve(Response(requestOptions: options, data: data));
        },
      ),
    );

    final data = await ReportRepository(
      dio,
    ).dashboardData(DateTime(2026, 11, 4));

    expect(data.report.receiptsToday, 3);
    expect(data.report.totalProducts, 24);
    expect(data.report.totalSuppliers, 8);
    expect(data.report.totalReceipts, 30);
    expect(data.report.rejectedReceipts, 3);
    expect(data.report.weightReceivedToday.map((entry) => entry.unit), [
      'KG',
      'PIECE',
    ]);
    expect(data.dailyActivity.single.receipts, 2);
    expect(data.monthlyActivity.single.period, DateTime(2026, 11, 1));
    expect(requests, hasLength(5));
    final dashboard = requests.singleWhere(
      (request) => request.path == 'reports/dashboard',
    );
    expect(dashboard.queryParameters['date'], '2026-11-04');
    final dailyTrend = requests.firstWhere(
      (request) =>
          request.path == 'reports/trends' &&
          request.queryParameters['interval'] == 'DAY',
    );
    expect(dailyTrend.queryParameters['from'], '2026-11-01');
    expect(dailyTrend.queryParameters['to'], '2026-11-04');
    dio.close(force: true);
  });

  test('monthly report sends selected filters to report APIs', () async {
    final requests = <RequestOptions>[];
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1/'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          final data = switch (options.path) {
            'reports/monthly' => {
              'year': 2026,
              'month': 11,
              'totalReceipts': 8,
              'totalReceivedItems': 14,
            },
            'reports/monthly/products' => {
              'year': 2026,
              'month': 11,
              'products': [
                {
                  'productId': 'product-id',
                  'productCode': 'RICE',
                  'productName': 'Rice',
                  'receiptCount': 3,
                  'totalsByUnit': [
                    {'unit': 'KG', 'totalWeight': 25.5},
                  ],
                },
              ],
            },
            'reports/monthly/quality' => {
              'inspectedItems': 2,
              'passedItems': 1,
              'failedItems': 0,
              'conditionalItems': 1,
              'pendingItems': 2,
              'failedAndConditionalItems': _page([]),
            },
            'reports/receipts' => _page([]),
            _ => throw StateError('Unexpected endpoint ${options.path}'),
          };
          handler.resolve(Response(requestOptions: options, data: data));
        },
      ),
    );

    final snapshot = await ReportRepository(dio).snapshot(
      const ReportQuery(
        year: 2026,
        month: 11,
        productId: 'product-id',
        supplierId: 'supplier-id',
        employeeId: 'employee-id',
        status: 'APPROVED',
      ),
    );

    expect(snapshot.summary.totalReceipts, 8);
    expect(snapshot.products.single.totalsByUnit.single.unit, 'KG');
    expect(snapshot.quality.conditionalItems, 1);
    expect(requests, hasLength(4));
    for (final request in requests) {
      expect(request.queryParameters['productId'], 'product-id');
      expect(request.queryParameters['supplierId'], 'supplier-id');
      expect(request.queryParameters['employeeId'], 'employee-id');
      expect(request.queryParameters['status'], 'APPROVED');
    }
    final receipts = requests.singleWhere(
      (request) => request.path == 'reports/receipts',
    );
    expect(receipts.queryParameters['from'], '2026-11-01');
    expect(receipts.queryParameters['to'], '2026-11-30');
    dio.close(force: true);
  });
}

Map<String, dynamic> _page(List<Map<String, dynamic>> content) => {
  'content': content,
  'page': 0,
  'size': 20,
  'totalElements': content.length,
  'totalPages': content.isEmpty ? 0 : 1,
  'first': true,
  'last': true,
};
