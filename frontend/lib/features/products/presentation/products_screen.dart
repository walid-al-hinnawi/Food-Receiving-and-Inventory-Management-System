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
import '../data/product.dart';
import '../data/product_repository.dart';
import '../../../l10n/app_localizations_context.dart';

class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key});

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  Timer? _debounce;
  ProductQuery _query = const ProductQuery();
  ActiveFilter _activeFilter = ActiveFilter.all;

  @override
  void dispose() {
    _debounce?.cancel();
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _searchChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      setState(() {
        _query = _query.copyWith(
          name: _nameController.text,
          code: _codeController.text,
          page: 0,
        );
      });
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
    _nameController.clear();
    _codeController.clear();
    setState(() {
      _activeFilter = ActiveFilter.all;
      _query = const ProductQuery();
    });
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(productPageProvider(_query));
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
                context.l10n.products,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              IconButton(
                tooltip: context.l10n.refresh,
                onPressed: () => ref.invalidate(productPageProvider(_query)),
                icon: const Icon(Icons.refresh),
              ),
              if (canManage)
                FilledButton.icon(
                  onPressed: () => context.go('/products/new'),
                  icon: const Icon(Icons.add),
                  label: Text(context.l10n.addProduct),
                ),
            ],
          );
          final filters = CatalogFilterBar(
            searchFields: [
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: context.l10n.searchName,
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (_) => _searchChanged(),
              ),
              TextField(
                controller: _codeController,
                decoration: InputDecoration(
                  labelText: context.l10n.searchCode,
                  prefixIcon: Icon(Icons.tag),
                ),
                onChanged: (_) => _searchChanged(),
              ),
            ],
            activeFilter: _activeFilter,
            onActiveFilterChanged: _setActiveFilter,
            onClear: _clearFilters,
          );
          final results = products.when(
            loading: () => LoadingState(message: context.l10n.loadingProducts),
            error: (error, stackTrace) => ErrorState(
              message: _errorMessage(context, error),
              onRetry: () => ref.invalidate(productPageProvider(_query)),
            ),
            data: (page) => _ProductPageContent(
              page: page,
              query: _query,
              onPageChanged: (value) =>
                  setState(() => _query = _query.copyWith(page: value)),
              canManage: canManage,
              onRefresh: () => ref.invalidate(productPageProvider(_query)),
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

class _ProductPageContent extends StatelessWidget {
  const _ProductPageContent({
    required this.page,
    required this.query,
    required this.onPageChanged,
    required this.canManage,
    required this.onRefresh,
  });

  final PageResult<Product> page;
  final ProductQuery query;
  final ValueChanged<int> onPageChanged;
  final bool canManage;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ResponsiveCollection<Product>(
            items: page.content,
            emptyState: EmptyState(
              title: context.l10n.noProductsFound,
              message: context.l10n.tryAdjustProductFilters,
              icon: Icons.inventory_2_outlined,
            ),
            listItemBuilder: (context, product) => _ProductCard(
              product: product,
              canManage: canManage,
              onChanged: onRefresh,
            ),
            tableBuilder: (context, products) => _ProductTable(
              products: products,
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
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.canManage,
    required this.onChanged,
  });

  final Product product;
  final bool canManage;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    product.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                CatalogStatusLabel(active: product.active),
              ],
            ),
            const SizedBox(height: 8),
            Text(context.l10n.productCode),
            Text(product.code),
            Text(context.l10n.defaultUnit),
            Text(product.defaultMeasurementUnit),
            if (product.category?.isNotEmpty == true)
              Text(context.l10n.category),
            if (product.category?.isNotEmpty == true) Text(product.category!),
            const SizedBox(height: 8),
            _ProductActions(
              product: product,
              canManage: canManage,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductTable extends StatelessWidget {
  const _ProductTable({
    required this.products,
    required this.canManage,
    required this.onChanged,
  });

  final List<Product> products;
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
            DataColumn(label: Text(context.l10n.code)),
            DataColumn(label: Text(context.l10n.productName)),
            DataColumn(label: Text(context.l10n.defaultUnit)),
            DataColumn(label: Text(context.l10n.category)),
            DataColumn(label: Text(context.l10n.status)),
            DataColumn(label: Text(context.l10n.actions)),
          ],
          rows: [
            for (final product in products)
              DataRow(
                cells: [
                  DataCell(Text(product.code)),
                  DataCell(Text(product.name)),
                  DataCell(Text(product.defaultMeasurementUnit)),
                  DataCell(Text(product.category ?? '—')),
                  DataCell(CatalogStatusLabel(active: product.active)),
                  DataCell(
                    _ProductActions(
                      product: product,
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

class _ProductActions extends ConsumerWidget {
  const _ProductActions({
    required this.product,
    required this.canManage,
    required this.onChanged,
  });

  final Product product;
  final bool canManage;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Wrap(
    spacing: 4,
    children: [
      IconButton(
        tooltip: context.l10n.viewNamed(product.name),
        onPressed: () => context.go('/products/${product.id}'),
        icon: const Icon(Icons.visibility_outlined),
      ),
      if (canManage) ...[
        IconButton(
          tooltip: context.l10n.editNamed(product.name),
          onPressed: () => context.go('/products/${product.id}/edit'),
          icon: const Icon(Icons.edit_outlined),
        ),
        IconButton(
          tooltip: product.active
              ? context.l10n.deactivateProduct
              : context.l10n.activateProduct,
          onPressed: () => _toggleStatus(context, ref),
          icon: Icon(
            product.active
                ? Icons.toggle_on_outlined
                : Icons.toggle_off_outlined,
          ),
        ),
      ],
    ],
  );

  Future<void> _toggleStatus(BuildContext context, WidgetRef ref) async {
    final nextStatus = !product.active;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          nextStatus
              ? context.l10n.activateProductConfirm
              : context.l10n.deactivateProductConfirm,
        ),
        content: Text(product.name),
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
          .read(productRepositoryProvider)
          .setActive(product.id, nextStatus);
      ref.invalidate(productPageProvider);
      ref.invalidate(productProvider(product.id));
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
      fallback: context.l10n.productsLoadFailed,
    );
