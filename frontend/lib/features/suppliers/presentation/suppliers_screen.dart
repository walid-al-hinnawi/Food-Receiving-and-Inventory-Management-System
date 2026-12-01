import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/page_result.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/widgets/async_state_widgets.dart';
import '../../../core/widgets/catalog_controls.dart';
import '../../../core/widgets/responsive_collection.dart';
import '../../auth/application/auth_controller.dart';
import '../data/supplier.dart';
import '../data/supplier_repository.dart';
import '../../../l10n/app_localizations_context.dart';

class SuppliersScreen extends ConsumerStatefulWidget {
  const SuppliersScreen({super.key});

  @override
  ConsumerState<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends ConsumerState<SuppliersScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  SupplierQuery _query = const SupplierQuery();
  ActiveFilter _activeFilter = ActiveFilter.all;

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
      setState(() => _query = _query.copyWith(search: value, page: 0));
    });
  }

  void _setActiveFilter(ActiveFilter filter) {
    setState(() {
      _activeFilter = filter;
      _query = _query.copyWith(
        active: switch (filter) {
          ActiveFilter.all => null,
          ActiveFilter.active => true,
          ActiveFilter.inactive => false,
        },
        page: 0,
      );
    });
  }

  void _clearFilters() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() {
      _activeFilter = ActiveFilter.all;
      _query = const SupplierQuery();
    });
  }

  @override
  Widget build(BuildContext context) {
    final suppliers = ref.watch(supplierPageProvider(_query));
    final canManage =
        ref.watch(authControllerProvider).valueOrNull?.user.isAdmin == true;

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
                context.l10n.suppliers,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              IconButton(
                tooltip: context.l10n.refresh,
                onPressed: () => ref.invalidate(supplierPageProvider(_query)),
                icon: const Icon(Icons.refresh),
              ),
              if (canManage)
                FilledButton.icon(
                  onPressed: () => context.go('/suppliers/new'),
                  icon: const Icon(Icons.add),
                  label: Text(context.l10n.addSupplier),
                ),
            ],
          );
          final filters = CatalogFilterBar(
            searchFields: [
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  labelText: context.l10n.searchSupplier,
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: _searchChanged,
              ),
            ],
            activeFilter: _activeFilter,
            onActiveFilterChanged: _setActiveFilter,
            onClear: _clearFilters,
          );
          final results = suppliers.when(
            loading: () => LoadingState(message: context.l10n.loadingSuppliers),
            error: (error, stackTrace) => ErrorState(
              message: _errorMessage(context, error),
              onRetry: () => ref.invalidate(supplierPageProvider(_query)),
            ),
            data: (page) => _SupplierPageContent(
              page: page,
              query: _query,
              canManage: canManage,
              onPageChanged: (value) =>
                  setState(() => _query = _query.copyWith(page: value)),
              onRefresh: () => ref.invalidate(supplierPageProvider(_query)),
            ),
          );

          if (constraints.maxHeight < 680) {
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  header,
                  const SizedBox(height: 16),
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
              const SizedBox(height: 16),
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

class _SupplierPageContent extends StatelessWidget {
  const _SupplierPageContent({
    required this.page,
    required this.query,
    required this.canManage,
    required this.onPageChanged,
    required this.onRefresh,
  });

  final PageResult<Supplier> page;
  final SupplierQuery query;
  final bool canManage;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: ResponsiveCollection<Supplier>(
          items: page.content,
          emptyState: EmptyState(
            title: context.l10n.noSuppliersFound,
            message: context.l10n.tryAdjustSupplierFilters,
            icon: Icons.local_shipping_outlined,
          ),
          listItemBuilder: (context, supplier) => _SupplierCard(
            supplier: supplier,
            canManage: canManage,
            onChanged: onRefresh,
          ),
          tableBuilder: (context, suppliers) => _SupplierTable(
            suppliers: suppliers,
            canManage: canManage,
            onChanged: onRefresh,
          ),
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

class _SupplierCard extends StatelessWidget {
  const _SupplierCard({
    required this.supplier,
    required this.canManage,
    required this.onChanged,
  });

  final Supplier supplier;
  final bool canManage;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  supplier.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              CatalogStatusLabel(active: supplier.active),
            ],
          ),
          const SizedBox(height: 8),
          if (supplier.contactName?.isNotEmpty == true)
            Text('${context.l10n.contactPerson}: ${supplier.contactName}'),
          Text(context.l10n.phone),
          Text(supplier.phone, textDirection: TextDirection.ltr),
          if (supplier.email?.isNotEmpty == true) Text(context.l10n.email),
          if (supplier.email?.isNotEmpty == true)
            Text(supplier.email!, textDirection: TextDirection.ltr),
          Text(context.l10n.address),
          Text(supplier.address),
          const SizedBox(height: 8),
          _SupplierActions(
            supplier: supplier,
            canManage: canManage,
            onChanged: onChanged,
          ),
        ],
      ),
    ),
  );
}

class _SupplierTable extends StatelessWidget {
  const _SupplierTable({
    required this.suppliers,
    required this.canManage,
    required this.onChanged,
  });

  final List<Supplier> suppliers;
  final bool canManage;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Card(
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: [
            DataColumn(label: Text(context.l10n.name)),
            DataColumn(label: Text(context.l10n.contactPerson)),
            DataColumn(label: Text(context.l10n.phone)),
            DataColumn(label: Text(context.l10n.email)),
            DataColumn(label: Text(context.l10n.address)),
            DataColumn(label: Text(context.l10n.status)),
            DataColumn(label: Text(context.l10n.actions)),
          ],
          rows: [
            for (final supplier in suppliers)
              DataRow(
                cells: [
                  DataCell(Text(supplier.name)),
                  DataCell(Text(supplier.contactName ?? '—')),
                  DataCell(
                    Text(supplier.phone, textDirection: TextDirection.ltr),
                  ),
                  DataCell(
                    Text(
                      supplier.email ?? '—',
                      textDirection: TextDirection.ltr,
                    ),
                  ),
                  DataCell(
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 250),
                      child: Text(
                        supplier.address,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  DataCell(CatalogStatusLabel(active: supplier.active)),
                  DataCell(
                    _SupplierActions(
                      supplier: supplier,
                      canManage: canManage,
                      onChanged: onChanged,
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

class _SupplierActions extends ConsumerWidget {
  const _SupplierActions({
    required this.supplier,
    required this.canManage,
    required this.onChanged,
  });

  final Supplier supplier;
  final bool canManage;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Wrap(
    spacing: 4,
    children: [
      IconButton(
        tooltip: context.l10n.viewNamed(supplier.name),
        onPressed: () => context.go('/suppliers/${supplier.id}'),
        icon: const Icon(Icons.visibility_outlined),
      ),
      if (canManage) ...[
        IconButton(
          tooltip: context.l10n.editNamed(supplier.name),
          onPressed: () => context.go('/suppliers/${supplier.id}/edit'),
          icon: const Icon(Icons.edit_outlined),
        ),
        IconButton(
          tooltip: supplier.active
              ? context.l10n.deactivateSupplier
              : context.l10n.activateSupplier,
          onPressed: () => _toggleStatus(context, ref),
          icon: Icon(
            supplier.active
                ? Icons.toggle_on_outlined
                : Icons.toggle_off_outlined,
          ),
        ),
      ],
    ],
  );

  Future<void> _toggleStatus(BuildContext context, WidgetRef ref) async {
    final nextStatus = !supplier.active;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          nextStatus
              ? context.l10n.activateSupplierConfirm
              : context.l10n.deactivateSupplierConfirm,
        ),
        content: Text(supplier.name),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              nextStatus ? context.l10n.activate : context.l10n.deactivate,
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await ref
          .read(supplierRepositoryProvider)
          .setActive(supplier.id, nextStatus);
      ref.invalidate(supplierPageProvider);
      ref.invalidate(supplierProvider(supplier.id));
      onChanged();
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(_errorMessage(context, error))));
      }
    }
  }
}

String _errorMessage(BuildContext context, Object error) =>
    localizedErrorMessage(
      context,
      error,
      fallback: context.l10n.suppliersLoadFailed,
    );
