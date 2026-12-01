import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' as intl;

import '../../../core/data/page_result.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/localization/localized_values.dart';
import '../../../core/widgets/async_state_widgets.dart';
import '../../receipts/data/receipt.dart';
import '../../receipts/data/receipt_repository.dart';
import '../data/report.dart';
import '../data/report_repository.dart';
import '../../../l10n/app_localizations_context.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(dashboardDataProvider);
    final recentActivity = ref.watch(
      receiptPageProvider(const ReceiptQuery(size: 5)),
    );
    return dashboard.when(
      loading: () => LoadingState(message: context.l10n.loadingDashboard),
      error: (error, stackTrace) => ErrorState(
        message: _errorMessage(context, error),
        onRetry: () => ref.invalidate(dashboardDataProvider),
      ),
      data: (data) => _DashboardContent(
        data: data,
        recentActivity: recentActivity,
        onRefresh: () async {
          ref.invalidate(dashboardDataProvider);
          ref.invalidate(receiptPageProvider(const ReceiptQuery(size: 5)));
        },
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({
    required this.data,
    required this.recentActivity,
    required this.onRefresh,
  });

  final DashboardData data;
  final AsyncValue<PageResult<ReceiptSummary>> recentActivity;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final report = data.report;
    final monthName = intl.DateFormat.MMMM(
      Localizations.localeOf(context).toString(),
    ).format(DateTime.parse(report.date));
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1500),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.warehouseOverview,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(context.l10n.todayMonthReceiving(monthName)),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: context.l10n.refresh,
                      onPressed: onRefresh,
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 1200
                        ? 4
                        : constraints.maxWidth >= 700
                        ? 2
                        : 1;
                    final width =
                        (constraints.maxWidth - (columns - 1) * 12) / columns;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _MetricCard(
                          width: width,
                          title: context.l10n.totalProducts,
                          value: _formatInteger(context, report.totalProducts),
                          icon: Icons.inventory_2_outlined,
                        ),
                        _MetricCard(
                          width: width,
                          title: context.l10n.totalSuppliers,
                          value: _formatInteger(context, report.totalSuppliers),
                          icon: Icons.local_shipping_outlined,
                        ),
                        _MetricCard(
                          width: width,
                          title: context.l10n.totalReceipts,
                          value: _formatInteger(context, report.totalReceipts),
                          icon: Icons.receipt_long_outlined,
                        ),
                        _MetricCard(
                          width: width,
                          title: context.l10n.rejectedReceipts,
                          value: _formatInteger(
                            context,
                            report.rejectedReceipts,
                          ),
                          icon: Icons.assignment_late_outlined,
                        ),
                        _MetricCard(
                          width: width,
                          title: context.l10n.receiptsToday,
                          value: _formatInteger(context, report.receiptsToday),
                          icon: Icons.receipt_long_outlined,
                        ),
                        _MetricCard(
                          width: width,
                          title: context.l10n.weightReceivedToday,
                          value: _formatWeights(
                            context,
                            report.weightReceivedToday,
                          ),
                          icon: Icons.scale_outlined,
                        ),
                        _MetricCard(
                          width: width,
                          title: context.l10n.awaitingInspection,
                          value: _formatInteger(
                            context,
                            report.itemsAwaitingInspection,
                          ),
                          icon: Icons.fact_check_outlined,
                        ),
                        _MetricCard(
                          width: width,
                          title: context.l10n.approvedReceiptsMonth(monthName),
                          value: _formatInteger(
                            context,
                            report.approvedReceiptsThisMonth,
                          ),
                          icon: Icons.verified_outlined,
                        ),
                        _MetricCard(
                          width: width,
                          title: context.l10n.rejectedItemsMonth(monthName),
                          value: _formatInteger(
                            context,
                            report.rejectedItemsThisMonth,
                          ),
                          icon: Icons.report_gmailerrorred_outlined,
                        ),
                        _MetricCard(
                          width: width,
                          title: context.l10n.receiptsMonth(monthName),
                          value: _formatInteger(
                            context,
                            report.monthlyReceiptCount,
                          ),
                          icon: Icons.calendar_month_outlined,
                        ),
                        _MetricCard(
                          width: width,
                          title: context.l10n.weightReceivedMonth(monthName),
                          value: _formatWeights(
                            context,
                            report.monthlyWeightTotals,
                          ),
                          icon: Icons.inventory_outlined,
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 950;
                    final chartWidth = wide
                        ? (constraints.maxWidth - 16) / 2
                        : constraints.maxWidth;
                    return Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        SizedBox(
                          width: chartWidth,
                          child: _ChartCard(
                            title: context.l10n.dailyReceivingActivity,
                            subtitle: context.l10n.receiptCountByDate,
                            child: _TrendChart(
                              points: data.dailyActivity,
                              interval: 'DAY',
                            ),
                          ),
                        ),
                        SizedBox(
                          width: chartWidth,
                          child: _ChartCard(
                            title: context.l10n.monthlyReceivingTrends,
                            subtitle: context.l10n.receiptsPerMonth,
                            child: _TrendChart(
                              points: data.monthlyActivity,
                              interval: 'MONTH',
                            ),
                          ),
                        ),
                        SizedBox(
                          width: chartWidth,
                          child: _ChartCard(
                            title: context.l10n.weightReceivedByProduct,
                            subtitle: context.l10n.unitsStaySeparate,
                            child: _ProductWeightChart(products: data.products),
                          ),
                        ),
                        SizedBox(
                          width: chartWidth,
                          child: _ChartCard(
                            title: context.l10n.mostFrequentlyReceivedProducts,
                            subtitle: context
                                .l10n
                                .mostFrequentlyReceivedProductsSubtitle,
                            child: _MostReceivedProducts(
                              products: data.products,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: chartWidth,
                          child: _ChartCard(
                            title: context.l10n.qualityInspectionResults,
                            subtitle: context.l10n.currentMonthOutcomes,
                            child: _QualityChart(report: data.quality),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                _RecentReceivingActivity(
                  activity: recentActivity,
                  onRetry: onRefresh,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RecentReceivingActivity extends StatelessWidget {
  const _RecentReceivingActivity({
    required this.activity,
    required this.onRetry,
  });

  final AsyncValue<PageResult<ReceiptSummary>> activity;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        context.l10n.recentReceivingActivity,
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: 8),
      activity.when(
        loading: () => SizedBox(
          height: 140,
          child: LoadingState(message: context.l10n.loading),
        ),
        error: (error, stackTrace) => SizedBox(
          height: 180,
          child: ErrorState(
            message: localizedErrorMessage(
              context,
              error,
              fallback: context.l10n.receiptsLoadFailed,
            ),
            onRetry: onRetry,
          ),
        ),
        data: (page) => page.content.isEmpty
            ? EmptyState(
                title: context.l10n.noReceiptsFound,
                message: context.l10n.noReceiptRecords,
                icon: Icons.receipt_long_outlined,
              )
            : Card(
                child: Column(
                  children: [
                    for (
                      var index = 0;
                      index < page.content.length;
                      index++
                    ) ...[
                      _RecentReceiptTile(receipt: page.content[index]),
                      if (index < page.content.length - 1)
                        const Divider(height: 1),
                    ],
                  ],
                ),
              ),
      ),
    ],
  );
}

class _RecentReceiptTile extends StatelessWidget {
  const _RecentReceiptTile({required this.receipt});

  final ReceiptSummary receipt;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: const Icon(Icons.receipt_long_outlined),
    title: Text(receipt.receiptNumber, textDirection: TextDirection.ltr),
    subtitle: Text(
      '${intl.DateFormat.yMMMd(Localizations.localeOf(context).toString()).format(receipt.receivingDate)}'
      ' · ${receipt.supplierName ?? '—'}',
    ),
    trailing: Chip(
      label: Text(localizedReceiptStatus(context, receipt.status)),
    ),
    onTap: () => context.go('/receipts/${receipt.id}'),
  );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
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
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: 8),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 12),
          SizedBox(height: 250, child: child),
        ],
      ),
    ),
  );
}

class _MostReceivedProducts extends StatelessWidget {
  const _MostReceivedProducts({required this.products});

  final List<MonthlyProductTotal> products;

  @override
  Widget build(BuildContext context) {
    final mostReceived = [...products]
      ..sort(
        (first, second) => second.receiptCount.compareTo(first.receiptCount),
      );
    final topProducts = mostReceived.take(5).toList(growable: false);
    if (topProducts.isEmpty) {
      return EmptyState(
        title: context.l10n.noProductTotals,
        message: context.l10n.noProductTotalsThisMonth,
      );
    }

    return ListView.separated(
      itemCount: topProducts.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final product = topProducts[index];
        return ListTile(
          dense: true,
          title: Text(product.productName),
          trailing: Text(
            context.l10n.productReceiptsCount(product.receiptCount),
          ),
        );
      },
    );
  }
}

class _TrendChart extends StatelessWidget {
  const _TrendChart({required this.points, required this.interval});

  final List<ReceivingTrendPoint> points;
  final String interval;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return EmptyState(
        title: context.l10n.noReceivingActivity,
        message: context.l10n.noReceiptRecords,
      );
    }
    final color = Theme.of(context).colorScheme.primary;
    final maximum = points
        .map((point) => point.receipts)
        .reduce(math.max)
        .toDouble();
    return BarChart(
      BarChartData(
        maxY: maximum == 0 ? 1 : maximum * 1.2,
        minY: 0,
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        barGroups: [
          for (var index = 0; index < points.length; index++)
            BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: points[index].receipts.toDouble(),
                  color: color,
                  width: interval == 'DAY' ? 12 : 18,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
        ],
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 36,
              interval: math.max(1, (maximum / 4).ceilToDouble()),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              interval: math.max(1, (points.length / 6).ceilToDouble()),
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= points.length) {
                  return const SizedBox.shrink();
                }
                final date = points[index].period;
                final text = interval == 'DAY'
                    ? intl.DateFormat.d(
                        Localizations.localeOf(context).toString(),
                      ).format(date)
                    : intl.DateFormat.yM(
                        Localizations.localeOf(context).toString(),
                      ).format(date);
                return SideTitleWidget(
                  meta: meta,
                  child: Text(
                    text,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductWeightChart extends StatelessWidget {
  const _ProductWeightChart({required this.products});

  final List<MonthlyProductTotal> products;

  @override
  Widget build(BuildContext context) {
    final rows = [
      for (final product in products)
        for (final total in product.totalsByUnit)
          _ProductWeightRow(
            name: product.productName,
            unit: total.unit,
            weight: total.totalWeight,
          ),
    ];
    if (rows.isEmpty) {
      return EmptyState(
        title: context.l10n.noProductWeights,
        message: context.l10n.noProductTotalsThisMonth,
      );
    }
    final maxima = <String, double>{};
    for (final row in rows) {
      maxima.update(
        row.unit,
        (current) => math.max(current, row.weight),
        ifAbsent: () => row.weight,
      );
    }
    return ListView.separated(
      itemCount: rows.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final row = rows[index];
        final maximum = maxima[row.unit] ?? row.weight;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text('${row.name} · ${row.unit}')),
                Text('${_formatNumber(context, row.weight)} ${row.unit}'),
              ],
            ),
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: maximum == 0 ? 0 : row.weight / maximum,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
            ),
          ],
        );
      },
    );
  }
}

class _ProductWeightRow {
  const _ProductWeightRow({
    required this.name,
    required this.unit,
    required this.weight,
  });

  final String name;
  final String unit;
  final double weight;
}

class _QualityChart extends StatelessWidget {
  const _QualityChart({required this.report});

  final MonthlyQualityReport report;

  @override
  Widget build(BuildContext context) {
    final values = [
      (context.l10n.passed, report.passedItems, Colors.green),
      (
        context.l10n.failed,
        report.failedItems,
        Theme.of(context).colorScheme.error,
      ),
      (context.l10n.conditional, report.conditionalItems, Colors.orange),
      (context.l10n.pending, report.pendingItems, Colors.blueGrey),
    ];
    final total = values.fold<int>(0, (sum, entry) => sum + entry.$2);
    if (total == 0) {
      return EmptyState(
        title: context.l10n.noInspectionResults,
        message: context.l10n.noInspectionRecords,
      );
    }
    return Row(
      children: [
        Expanded(
          child: PieChart(
            PieChartData(
              centerSpaceRadius: 38,
              sectionsSpace: 2,
              sections: [
                for (final entry in values.where((entry) => entry.$2 > 0))
                  PieChartSectionData(
                    value: entry.$2.toDouble(),
                    color: entry.$3,
                    title: '${entry.$2}',
                    radius: 52,
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final entry in values)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(Icons.circle, size: 11, color: entry.$3),
                      const SizedBox(width: 8),
                      Expanded(child: Text(entry.$1)),
                      Text('${entry.$2}'),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

String _formatWeights(BuildContext context, List<WeightTotal> totals) {
  if (totals.isEmpty) return _formatInteger(context, 0);
  return totals
      .map(
        (total) => '${_formatNumber(context, total.totalWeight)} ${total.unit}',
      )
      .join('\n');
}

String _formatNumber(BuildContext context, num value) => intl.NumberFormat(
  '#,##0.###',
  Localizations.localeOf(context).toString(),
).format(value);

String _formatInteger(BuildContext context, int value) =>
    intl.NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    ).format(value);

String _errorMessage(BuildContext context, Object error) =>
    localizedErrorMessage(
      context,
      error,
      fallback: context.l10n.dashboardLoadFailed,
    );
