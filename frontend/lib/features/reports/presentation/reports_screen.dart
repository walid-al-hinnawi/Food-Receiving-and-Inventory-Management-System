import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' as intl;

import '../../../core/errors/app_exception.dart';
import '../../../core/localization/localized_values.dart';
import '../../../core/widgets/async_state_widgets.dart';
import '../../products/data/product.dart';
import '../../suppliers/data/supplier.dart';
import '../data/report.dart';
import '../data/report_repository.dart';
import '../../../l10n/app_localizations_context.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  late ReportQuery _query;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now().toUtc();
    _query = ReportQuery(year: now.year, month: now.month);
  }

  void _update({
    int? year,
    int? month,
    Object? productId = _unchanged,
    Object? supplierId = _unchanged,
    Object? employeeId = _unchanged,
    Object? status = _unchanged,
    int? page,
  }) {
    setState(() {
      _query = ReportQuery(
        year: year ?? _query.year,
        month: month ?? _query.month,
        productId: identical(productId, _unchanged)
            ? _query.productId
            : productId as String?,
        supplierId: identical(supplierId, _unchanged)
            ? _query.supplierId
            : supplierId as String?,
        employeeId: identical(employeeId, _unchanged)
            ? _query.employeeId
            : employeeId as String?,
        status: identical(status, _unchanged)
            ? _query.status
            : status as String?,
        page: page ?? 0,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(reportProductOptionsProvider);
    final suppliers = ref.watch(reportSupplierOptionsProvider);
    final employees = ref.watch(reportEmployeeOptionsProvider);
    if (products.isLoading || suppliers.isLoading || employees.isLoading) {
      return LoadingState(message: context.l10n.loadingReportFilters);
    }
    final optionError = products.error ?? suppliers.error ?? employees.error;
    if (optionError != null) {
      return ErrorState(
        message: _errorMessage(context, optionError),
        onRetry: () {
          ref.invalidate(reportProductOptionsProvider);
          ref.invalidate(reportSupplierOptionsProvider);
          ref.invalidate(reportEmployeeOptionsProvider);
        },
      );
    }
    final productOptions = products.requireValue;
    final supplierOptions = suppliers.requireValue;
    final employeeOptions = employees.requireValue;
    final snapshot = ref.watch(reportSnapshotProvider(_query));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1500),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    context.l10n.reportsMonthly,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  IconButton(
                    tooltip: context.l10n.refresh,
                    onPressed: () {
                      ref.invalidate(reportProductOptionsProvider);
                      ref.invalidate(reportSupplierOptionsProvider);
                      ref.invalidate(reportEmployeeOptionsProvider);
                      ref.invalidate(reportSnapshotProvider(_query));
                    },
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _ReportFilters(
                query: _query,
                products: productOptions,
                suppliers: supplierOptions,
                employees: employeeOptions,
                onChanged: _update,
              ),
              const SizedBox(height: 16),
              snapshot.when(
                loading: () => Padding(
                  padding: const EdgeInsets.all(48),
                  child: LoadingState(message: context.l10n.loadingReports),
                ),
                error: (error, stackTrace) => SizedBox(
                  height: 300,
                  child: ErrorState(
                    message: _errorMessage(context, error),
                    onRetry: () =>
                        ref.invalidate(reportSnapshotProvider(_query)),
                  ),
                ),
                data: (data) => _ReportContent(
                  query: _query,
                  snapshot: data,
                  onPageChanged: (page) => _update(page: page),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReportFilters extends StatelessWidget {
  const _ReportFilters({
    required this.query,
    required this.products,
    required this.suppliers,
    required this.employees,
    required this.onChanged,
  });

  final ReportQuery query;
  final List<Product> products;
  final List<Supplier> suppliers;
  final List<ReportEmployee> employees;
  final void Function({
    int? year,
    int? month,
    Object? productId,
    Object? supplierId,
    Object? employeeId,
    Object? status,
  })
  onChanged;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now().toUtc();
    final years = List.generate(11, (index) => now.year - index);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 1000
                ? 4
                : constraints.maxWidth >= 560
                ? 2
                : 1;
            final width = (constraints.maxWidth - (columns - 1) * 12) / columns;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: width,
                  child: DropdownButtonFormField<int>(
                    initialValue: query.year,
                    decoration: InputDecoration(labelText: context.l10n.year),
                    items: [
                      for (final year in years)
                        DropdownMenuItem(value: year, child: Text('$year')),
                    ],
                    onChanged: (value) {
                      if (value != null) onChanged(year: value);
                    },
                  ),
                ),
                SizedBox(
                  width: width,
                  child: DropdownButtonFormField<int>(
                    initialValue: query.month,
                    decoration: InputDecoration(labelText: context.l10n.month),
                    items: [
                      for (var month = 1; month <= 12; month++)
                        DropdownMenuItem(
                          value: month,
                          child: Text(_monthName(context, month)),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) onChanged(month: value);
                    },
                  ),
                ),
                SizedBox(
                  width: width,
                  child: DropdownButtonFormField<String?>(
                    initialValue: query.productId,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: context.l10n.product,
                    ),
                    items: [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(context.l10n.allProducts),
                      ),
                      for (final product in products)
                        DropdownMenuItem<String?>(
                          value: product.id,
                          child: Text(
                            '${product.code} · ${product.name}',
                            textDirection: TextDirection.ltr,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (value) => onChanged(productId: value),
                  ),
                ),
                SizedBox(
                  width: width,
                  child: DropdownButtonFormField<String?>(
                    initialValue: query.supplierId,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: context.l10n.supplier,
                    ),
                    items: [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(context.l10n.allSuppliers),
                      ),
                      for (final supplier in suppliers)
                        DropdownMenuItem<String?>(
                          value: supplier.id,
                          child: Text(
                            supplier.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (value) => onChanged(supplierId: value),
                  ),
                ),
                SizedBox(
                  width: width,
                  child: DropdownButtonFormField<String?>(
                    initialValue: query.employeeId,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: context.l10n.employee,
                    ),
                    items: [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(context.l10n.allEmployees),
                      ),
                      for (final employee in employees)
                        DropdownMenuItem<String?>(
                          value: employee.id,
                          child: Text(
                            employee.displayName,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (value) => onChanged(employeeId: value),
                  ),
                ),
                SizedBox(
                  width: width,
                  child: DropdownButtonFormField<String?>(
                    initialValue: query.status,
                    decoration: InputDecoration(
                      labelText: context.l10n.receiptStatus,
                    ),
                    items: [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(context.l10n.allStatuses),
                      ),
                      for (final status in _receiptStatuses)
                        DropdownMenuItem<String?>(
                          value: status,
                          child: Text(localizedReceiptStatus(context, status)),
                        ),
                    ],
                    onChanged: (value) => onChanged(status: value),
                  ),
                ),
                SizedBox(
                  width: width,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: () => onChanged(
                        productId: null,
                        supplierId: null,
                        employeeId: null,
                        status: null,
                      ),
                      icon: const Icon(Icons.filter_alt_off_outlined),
                      label: Text(context.l10n.clearFilters),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ReportContent extends StatelessWidget {
  const _ReportContent({
    required this.query,
    required this.snapshot,
    required this.onPageChanged,
  });

  final ReportQuery query;
  final ReportSnapshot snapshot;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 700 ? 2 : 1;
            final width = (constraints.maxWidth - (columns - 1) * 12) / columns;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _SummaryCard(
                  width: width,
                  title: context.l10n.totalReceipts,
                  value: '${snapshot.summary.totalReceipts}',
                  icon: Icons.receipt_long_outlined,
                ),
                _SummaryCard(
                  width: width,
                  title: context.l10n.receivedItems,
                  value: '${snapshot.summary.totalReceivedItems}',
                  icon: Icons.inventory_2_outlined,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        _ReportSection(
          title: query.productId == null
              ? context.l10n.productReceivingTotals
              : context.l10n.selectedProductHistory,
          child: snapshot.products.isEmpty
              ? EmptyState(
                  title: context.l10n.noProductTotals,
                  message: context.l10n.noProductTotalsMatch,
                )
              : _ProductReportTable(products: snapshot.products),
        ),
        const SizedBox(height: 16),
        _ReportSection(
          title: context.l10n.qualityInspectionSummary,
          child: _QualitySummary(report: snapshot.quality),
        ),
        const SizedBox(height: 16),
        _ReportSection(
          title: context.l10n.rejectedConditionalItems,
          child: snapshot.quality.exceptions.content.isEmpty
              ? EmptyState(
                  title: context.l10n.noExceptionItems,
                  message: context.l10n.noExceptionItemsMatch,
                )
              : _ExceptionItems(items: snapshot.quality.exceptions.content),
        ),
        const SizedBox(height: 16),
        _ReportSection(
          title: context.l10n.receiptHistory,
          child: snapshot.receipts.content.isEmpty
              ? EmptyState(
                  title: context.l10n.noReceiptsFound,
                  message: context.l10n.noReceiptHistoryMatch,
                )
              : _ReceiptHistory(
                  receipts: snapshot.receipts.content,
                  page: query.page,
                  totalPages: snapshot.receipts.totalPages,
                  onPageChanged: onPageChanged,
                ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.width,
    required this.title,
    required this.value,
    required this.icon,
  });

  final double width;
  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Card(
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title),
        subtitle: Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
    ),
  );
}

class _ReportSection extends StatelessWidget {
  const _ReportSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          child,
        ],
      ),
    ),
  );
}

class _ProductReportTable extends StatelessWidget {
  const _ProductReportTable({required this.products});

  final List<MonthlyProductTotal> products;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 720) {
          return Column(
            children: [
              for (final product in products)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(product.productName),
                  subtitle: Text(
                    '${product.productCode} · '
                    '${context.l10n.productReceiptsCount(product.receiptCount)}',
                  ),
                  trailing: Text(
                    product.totalsByUnit
                        .map(
                          (total) =>
                              '${_formatNumber(context, total.totalWeight)} ${total.unit}',
                        )
                        .join('\n'),
                    textAlign: TextAlign.end,
                  ),
                ),
            ],
          );
        }
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: [
              DataColumn(label: Text(context.l10n.product)),
              DataColumn(label: Text(context.l10n.code)),
              DataColumn(label: Text(context.l10n.receiptsCount)),
              DataColumn(label: Text(context.l10n.weightByUnit)),
            ],
            rows: [
              for (final product in products)
                DataRow(
                  cells: [
                    DataCell(Text(product.productName)),
                    DataCell(Text(product.productCode)),
                    DataCell(Text('${product.receiptCount}')),
                    DataCell(
                      Text(
                        product.totalsByUnit
                            .map(
                              (total) =>
                                  '${_formatNumber(context, total.totalWeight)} ${total.unit}',
                            )
                            .join(', '),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

class _QualitySummary extends StatelessWidget {
  const _QualitySummary({required this.report});

  final MonthlyQualityReport report;

  @override
  Widget build(BuildContext context) {
    final outcomes = [
      (context.l10n.passed, report.passedItems, Colors.green),
      (
        context.l10n.failed,
        report.failedItems,
        Theme.of(context).colorScheme.error,
      ),
      (context.l10n.conditional, report.conditionalItems, Colors.orange),
      (context.l10n.pending, report.pendingItems, Colors.blueGrey),
    ];
    final total = outcomes.fold<int>(0, (sum, entry) => sum + entry.$2);
    if (total == 0) {
      return EmptyState(
        title: context.l10n.noInspectionResults,
        message: context.l10n.noInspectionResultsMatch,
      );
    }
    return SizedBox(
      height: 250,
      child: Row(
        children: [
          Expanded(
            child: PieChart(
              PieChartData(
                centerSpaceRadius: 42,
                sectionsSpace: 2,
                sections: [
                  for (final outcome in outcomes.where(
                    (outcome) => outcome.$2 > 0,
                  ))
                    PieChartSectionData(
                      value: outcome.$2.toDouble(),
                      color: outcome.$3,
                      title: '${outcome.$2}',
                      radius: 56,
                      titleStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final outcome in outcomes)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        Icon(Icons.circle, size: 12, color: outcome.$3),
                        const SizedBox(width: 8),
                        Expanded(child: Text(outcome.$1)),
                        Text('${outcome.$2}'),
                      ],
                    ),
                  ),
                const Divider(),
                Text(context.l10n.inspectedItemsValue(report.inspectedItems)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExceptionItems extends StatelessWidget {
  const _ExceptionItems({required this.items});

  final List<ReportItem> items;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final item in items)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            item.inspectionStatus == 'FAILED'
                ? Icons.cancel_outlined
                : Icons.warning_amber_outlined,
            color: item.inspectionStatus == 'FAILED'
                ? Theme.of(context).colorScheme.error
                : Colors.orange,
          ),
          title: Text(item.productName),
          subtitle: Text(
            '${item.receiptNumber} · '
            '${intl.DateFormat.yMd(Localizations.localeOf(context).toString()).format(item.receivedAt)}',
            textDirection: TextDirection.ltr,
          ),
          trailing: Text(
            '${localizedInspectionStatus(context, item.inspectionStatus)}\n'
            '${_formatNumber(context, item.weight)} ${item.measurementUnit}',
            textAlign: TextAlign.end,
          ),
        ),
    ],
  );
}

class _ReceiptHistory extends StatelessWidget {
  const _ReceiptHistory({
    required this.receipts,
    required this.page,
    required this.totalPages,
    required this.onPageChanged,
  });

  final List<ReportReceipt> receipts;
  final int page;
  final int totalPages;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 800) {
            return Column(
              children: [
                for (final receipt in receipts)
                  Card(
                    child: ListTile(
                      onTap: () => context.go('/receipts/${receipt.id}'),
                      title: Text(receipt.receiptNumber),
                      subtitle: Text(
                        '${_dateText(context, receipt.receivedAt)} · '
                        '${_supplierName(context, receipt.supplierName)} · '
                        '${receipt.employeeName}',
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(localizedReceiptStatus(context, receipt.status)),
                          Text(context.l10n.itemsCount(receipt.itemCount)),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          }
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: [
                DataColumn(label: Text(context.l10n.receipt)),
                DataColumn(label: Text(context.l10n.date)),
                DataColumn(label: Text(context.l10n.supplier)),
                DataColumn(label: Text(context.l10n.employee)),
                DataColumn(label: Text(context.l10n.items)),
                DataColumn(label: Text(context.l10n.status)),
              ],
              rows: [
                for (final receipt in receipts)
                  DataRow(
                    onSelectChanged: (_) =>
                        context.go('/receipts/${receipt.id}'),
                    cells: [
                      DataCell(Text(receipt.receiptNumber)),
                      DataCell(Text(_dateText(context, receipt.receivedAt))),
                      DataCell(
                        Text(_supplierName(context, receipt.supplierName)),
                      ),
                      DataCell(Text(receipt.employeeName)),
                      DataCell(Text('${receipt.itemCount}')),
                      DataCell(
                        Text(localizedReceiptStatus(context, receipt.status)),
                      ),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
      if (totalPages > 1)
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(context.l10n.pageOf(page + 1, totalPages)),
            IconButton(
              tooltip: context.l10n.previousPage,
              onPressed: page > 0 ? () => onPageChanged(page - 1) : null,
              icon: Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.chevron_right
                    : Icons.chevron_left,
              ),
            ),
            IconButton(
              tooltip: context.l10n.nextPage,
              onPressed: page + 1 < totalPages
                  ? () => onPageChanged(page + 1)
                  : null,
              icon: Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.chevron_left
                    : Icons.chevron_right,
              ),
            ),
          ],
        ),
    ],
  );
}

const _receiptStatuses = [
  'DRAFT',
  'PENDING_INSPECTION',
  'APPROVED',
  'REJECTED',
  'CANCELLED',
];
const _unchanged = Object();

String _monthName(BuildContext context, int month) => intl.DateFormat.MMMM(
  Localizations.localeOf(context).toString(),
).format(DateTime(2020, month));

String _dateText(BuildContext context, DateTime date) => intl.DateFormat.yMd(
  Localizations.localeOf(context).toString(),
).format(date);

String _formatNumber(BuildContext context, num value) => intl.NumberFormat(
  '#,##0.###',
  Localizations.localeOf(context).toString(),
).format(value);

String _supplierName(BuildContext context, String supplierName) =>
    supplierName.isEmpty ? context.l10n.noSupplier : supplierName;

String _errorMessage(BuildContext context, Object error) =>
    localizedErrorMessage(
      context,
      error,
      fallback: context.l10n.reportsLoadFailed,
    );
