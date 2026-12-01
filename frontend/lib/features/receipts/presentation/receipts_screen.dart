import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' as intl;

import '../../../core/data/page_result.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/widgets/async_state_widgets.dart';
import '../../../core/widgets/catalog_controls.dart';
import '../../../core/widgets/responsive_collection.dart';
import '../../auth/application/auth_controller.dart';
import '../../suppliers/data/supplier_repository.dart';
import '../data/receipt.dart';
import '../data/receipt_repository.dart';
import '../../../core/localization/localized_values.dart';
import '../../../l10n/app_localizations_context.dart';

class ReceiptsScreen extends ConsumerStatefulWidget {
  const ReceiptsScreen({super.key});

  @override
  ConsumerState<ReceiptsScreen> createState() => _ReceiptsScreenState();
}

class _ReceiptsScreenState extends ConsumerState<ReceiptsScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  ReceiptQuery _query = const ReceiptQuery();

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _searchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      setState(() {
        _query = _query.copyWith(receiptNumber: value, page: 0);
      });
    });
  }

  void _clearFilters() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() => _query = const ReceiptQuery());
  }

  @override
  Widget build(BuildContext context) {
    final receipts = ref.watch(receiptPageProvider(_query));
    final roles =
        ref.watch(authControllerProvider).valueOrNull?.user.roles ?? const {};
    final canCreate = roles.contains('ADMIN') || roles.contains('RECEIVER');

    return Padding(
      padding: const EdgeInsets.all(24),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final header = Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 12,
            children: [
              Text(
                context.l10n.goodsReceipts,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              IconButton(
                tooltip: context.l10n.refresh,
                onPressed: () => ref.invalidate(receiptPageProvider(_query)),
                icon: const Icon(Icons.refresh),
              ),
              if (canCreate)
                FilledButton.icon(
                  onPressed: () => context.go('/receipts/new'),
                  icon: const Icon(Icons.add),
                  label: Text(context.l10n.newReceipt),
                ),
            ],
          );
          final filters = _ReceiptFilters(
            controller: _searchController,
            query: _query,
            onSearchChanged: _searchChanged,
            onChanged: (next) =>
                setState(() => _query = next.copyWith(page: 0)),
            onClear: _clearFilters,
          );
          final results = receipts.when(
            loading: () => LoadingState(message: context.l10n.loading),
            error: (error, stackTrace) => ErrorState(
              message: _errorMessage(context, error),
              onRetry: () => ref.invalidate(receiptPageProvider(_query)),
            ),
            data: (page) => _ReceiptPageContent(
              page: page,
              onPageChanged: (value) =>
                  setState(() => _query = _query.copyWith(page: value)),
            ),
          );

          if (constraints.maxHeight < 680) {
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  header,
                  const SizedBox(height: 12),
                  filters,
                  const SizedBox(height: 12),
                  SizedBox(
                    height: constraints.maxHeight.clamp(320.0, 520.0),
                    child: results,
                  ),
                ],
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              const SizedBox(height: 12),
              filters,
              const SizedBox(height: 12),
              Expanded(child: results),
            ],
          );
        },
      ),
    );
  }
}

class _ReceiptFilters extends ConsumerWidget {
  const _ReceiptFilters({
    required this.controller,
    required this.query,
    required this.onSearchChanged,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ReceiptQuery query;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<ReceiptQuery> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final suppliers = ref.watch(
      supplierPageProvider(const SupplierQuery(size: 100)),
    );
    final dates = [
      if (query.from != null || query.to != null)
        context.l10n.datesValue(
          '${_localizedDateValue(context, query.from)} – '
          '${_localizedDateValue(context, query.to)}',
        ),
      if (query.month != null)
        context.l10n.monthValue(_monthLabel(context, query.month!)),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: controller,
              decoration: InputDecoration(
                labelText: context.l10n.searchReceiptNumber,
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: onSearchChanged,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _selectDateRange(context),
                  icon: const Icon(Icons.date_range),
                  label: Text(
                    dates.isEmpty ? context.l10n.dateRange : dates.join(' · '),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => _selectMonth(context),
                  icon: const Icon(Icons.calendar_month),
                  label: Text(
                    query.month == null
                        ? context.l10n.month
                        : _monthLabel(context, query.month!),
                  ),
                ),
                SizedBox(
                  width: 220,
                  child: suppliers.when(
                    loading: () => const LinearProgressIndicator(),
                    error: (error, stack) => Text(
                      _errorMessage(context, error),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                    data: (page) => DropdownButtonFormField<String>(
                      key: ValueKey(query.supplierId),
                      initialValue: query.supplierId ?? '',
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: context.l10n.supplier,
                      ),
                      items: [
                        DropdownMenuItem<String>(
                          value: '',
                          child: Text(context.l10n.allSuppliers),
                        ),
                        for (final supplier in page.content)
                          DropdownMenuItem<String>(
                            value: supplier.id,
                            child: Text(
                              supplier.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (value) => onChanged(
                        query.copyWith(
                          supplierId: value?.isEmpty == true ? null : value,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 200,
                  child: DropdownButtonFormField<String>(
                    key: ValueKey(query.status),
                    initialValue: query.status ?? '',
                    isExpanded: true,
                    decoration: InputDecoration(labelText: context.l10n.status),
                    items: [
                      DropdownMenuItem<String>(
                        value: '',
                        child: Text(context.l10n.allStatuses),
                      ),
                      DropdownMenuItem(
                        value: 'DRAFT',
                        child: Text(context.l10n.draft),
                      ),
                      DropdownMenuItem(
                        value: 'PENDING_INSPECTION',
                        child: Text(
                          context.l10n.pendingInspection,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'APPROVED',
                        child: Text(context.l10n.approved),
                      ),
                      DropdownMenuItem(
                        value: 'REJECTED',
                        child: Text(context.l10n.rejected),
                      ),
                      DropdownMenuItem(
                        value: 'CANCELLED',
                        child: Text(context.l10n.cancelled),
                      ),
                    ],
                    onChanged: (value) => onChanged(
                      query.copyWith(
                        status: value?.isEmpty == true ? null : value,
                      ),
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: onClear,
                  icon: const Icon(Icons.clear_all),
                  label: Text(context.l10n.clearFilters),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final initialStart = _parseDate(query.from) ?? DateTime.now();
    final selected = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
      initialDateRange: DateTimeRange(
        start: initialStart,
        end: _parseDate(query.to) ?? initialStart,
      ),
    );
    if (selected == null) return;
    onChanged(
      query.copyWith(
        from: _dateOnly(selected.start),
        to: _dateOnly(selected.end),
        month: null,
      ),
    );
  }

  Future<void> _selectMonth(BuildContext context) async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: query.month == null
          ? now
          : DateTime.parse('${query.month}-01'),
      firstDate: DateTime(2000),
      lastDate: now.add(const Duration(days: 365 * 5)),
      helpText: context.l10n.chooseDateInMonth,
    );
    if (selected == null) return;
    onChanged(
      query.copyWith(
        month:
            '${selected.year.toString().padLeft(4, '0')}-'
            '${selected.month.toString().padLeft(2, '0')}',
        from: null,
        to: null,
      ),
    );
  }
}

class _ReceiptPageContent extends StatelessWidget {
  const _ReceiptPageContent({required this.page, required this.onPageChanged});

  final PageResult<ReceiptSummary> page;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: ResponsiveCollection<ReceiptSummary>(
          items: page.content,
          emptyState: EmptyState(
            title: context.l10n.noReceiptsFound,
            message: context.l10n.tryAdjustReceiptFilters,
            icon: Icons.receipt_long_outlined,
          ),
          listItemBuilder: (context, receipt) => _ReceiptCard(receipt: receipt),
          tableBuilder: (context, receipts) =>
              _ReceiptTable(receipts: receipts),
        ),
      ),
      const SizedBox(height: 8),
      CatalogPagination(
        page: page.page,
        totalPages: page.totalPages,
        totalElements: page.totalElements,
        onPageChanged: onPageChanged,
      ),
    ],
  );
}

class _ReceiptCard extends StatelessWidget {
  const _ReceiptCard({required this.receipt});

  final ReceiptSummary receipt;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      onTap: () => context.go('/receipts/${receipt.id}'),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    receipt.receiptNumber,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                _ReceiptStatus(status: receipt.status),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.receivingDateValue(
                intl.DateFormat.yMMMd(
                  Localizations.localeOf(context).toString(),
                ).format(receipt.receivingDate),
              ),
            ),
            Text(context.l10n.supplierValue(receipt.supplierName ?? '—')),
            Text(context.l10n.itemsValue(receipt.itemCount)),
            Text(context.l10n.employeeValue(receipt.employeeName)),
          ],
        ),
      ),
    ),
  );
}

class _ReceiptTable extends StatelessWidget {
  const _ReceiptTable({required this.receipts});

  final List<ReceiptSummary> receipts;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Card(
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: [
            DataColumn(label: Text(context.l10n.receiptNumber)),
            DataColumn(label: Text(context.l10n.receivingDate)),
            DataColumn(label: Text(context.l10n.supplier)),
            DataColumn(label: Text(context.l10n.items)),
            DataColumn(label: Text(context.l10n.status)),
            DataColumn(label: Text(context.l10n.employee)),
            DataColumn(label: Text('')),
          ],
          rows: [
            for (final receipt in receipts)
              DataRow(
                cells: [
                  DataCell(
                    Text(
                      receipt.receiptNumber,
                      textDirection: TextDirection.ltr,
                    ),
                  ),
                  DataCell(
                    Text(
                      intl.DateFormat.yMd(
                        Localizations.localeOf(context).toString(),
                      ).format(receipt.receivingDate),
                    ),
                  ),
                  DataCell(Text(receipt.supplierName ?? '—')),
                  DataCell(Text('${receipt.itemCount}')),
                  DataCell(_ReceiptStatus(status: receipt.status)),
                  DataCell(Text(receipt.employeeName)),
                  DataCell(
                    IconButton(
                      tooltip: context.l10n.viewNamed(receipt.receiptNumber),
                      onPressed: () => context.go('/receipts/${receipt.id}'),
                      icon: const Icon(Icons.visibility_outlined),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    ),
  );
}

class _ReceiptStatus extends StatelessWidget {
  const _ReceiptStatus({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) => Chip(
    label: Text(localizedReceiptStatus(context, status)),
    visualDensity: VisualDensity.compact,
  );
}

String _monthLabel(BuildContext context, String value) {
  final date = DateTime.parse('$value-01');
  return intl.DateFormat.yMMMM(
    Localizations.localeOf(context).toString(),
  ).format(date);
}

DateTime? _parseDate(String? value) =>
    value == null ? null : DateTime.tryParse(value);

String _dateOnly(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-'
    '${value.month.toString().padLeft(2, '0')}-'
    '${value.day.toString().padLeft(2, '0')}';

String _localizedDateValue(BuildContext context, String? value) {
  if (value == null) return context.l10n.any;
  final date = DateTime.tryParse(value);
  return date == null
      ? context.l10n.any
      : intl.DateFormat.yMd(
          Localizations.localeOf(context).toString(),
        ).format(date);
}

String _errorMessage(BuildContext context, Object error) =>
    localizedErrorMessage(
      context,
      error,
      fallback: context.l10n.receiptsLoadFailed,
    );
