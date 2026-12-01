import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' as intl;

import '../../../core/errors/app_exception.dart';
import '../../../core/widgets/async_state_widgets.dart';
import '../../../core/widgets/catalog_controls.dart';
import '../../../core/data/page_result.dart';
import '../../products/data/product.dart';
import '../../products/data/product_repository.dart';
import '../../suppliers/data/supplier.dart';
import '../../suppliers/data/supplier_repository.dart';
import '../data/receipt_repository.dart';
import '../../../l10n/app_localizations_context.dart';

const _measurementUnits = ['KG', 'TON', 'GRAM', 'PIECE', 'LITER'];

class ReceiptEditorScreen extends ConsumerStatefulWidget {
  const ReceiptEditorScreen({super.key});

  @override
  ConsumerState<ReceiptEditorScreen> createState() =>
      _ReceiptEditorScreenState();
}

class _ReceiptEditorScreenState extends ConsumerState<ReceiptEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  final List<_ReceiptDraftLine> _lines = [_ReceiptDraftLine()];
  DateTime _receivingDate = DateUtils.dateOnly(DateTime.now());
  String? _supplierId;
  bool _isSaving = false;
  bool _showLineErrors = false;
  String? _errorMessage;

  @override
  void dispose() {
    _notesController.dispose();
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _receivingDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (selected != null) {
      setState(() => _receivingDate = DateUtils.dateOnly(selected));
    }
  }

  Future<void> _selectProduct(_ReceiptDraftLine line) async {
    final product = await showDialog<Product>(
      context: context,
      builder: (context) => const _ProductPickerDialog(),
    );
    if (product == null || !mounted) return;
    setState(() {
      line.product = product;
      line.measurementUnit = product.defaultMeasurementUnit;
    });
  }

  void _addLine() => setState(() => _lines.add(_ReceiptDraftLine()));

  void _removeLine(_ReceiptDraftLine line) {
    if (_lines.length == 1) return;
    setState(() {
      _lines.remove(line);
      line.dispose();
    });
  }

  Future<void> _save({required bool submit}) async {
    setState(() {
      _showLineErrors = true;
      _errorMessage = null;
    });
    final formIsValid = _formKey.currentState?.validate() ?? false;
    final productsAreValid = _lines.every((line) => line.product != null);
    if (!formIsValid || !productsAreValid) return;

    setState(() => _isSaving = true);
    try {
      final repository = ref.read(receiptRepositoryProvider);
      final receipt = await repository.create(
        receivingDate: _receivingDate,
        supplierId: _supplierId,
        notes: _notesController.text,
        items: _lines
            .map(
              (line) => ReceiptItemInput(
                productId: line.product!.id,
                weight: line.weightController.text.trim(),
                measurementUnit: line.measurementUnit,
                notes: line.notesController.text,
              ),
            )
            .toList(growable: false),
      );
      ref.invalidate(receiptPageProvider);
      if (submit) {
        try {
          await repository.submit(receipt.id);
          ref.invalidate(receiptProvider(receipt.id));
          ref.invalidate(receiptPageProvider);
        } catch (error) {
          if (mounted) {
            context.go('/receipts/${receipt.id}?submissionFailed=1');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  context.l10n.draftSubmissionFailed(
                    receipt.receiptNumber,
                    _errorMessageFor(context, error),
                  ),
                ),
              ),
            );
          }
          return;
        }
      }
      if (mounted) context.go('/receipts/${receipt.id}');
    } catch (error) {
      if (mounted) {
        setState(() => _errorMessage = _errorMessageFor(context, error));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final suppliers = ref.watch(
      supplierPageProvider(const SupplierQuery(size: 100)),
    );
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: context.l10n.back,
                        onPressed: () => context.go('/receipts'),
                        icon: Icon(
                          Directionality.of(context) == TextDirection.rtl
                              ? Icons.arrow_forward
                              : Icons.arrow_back,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          context.l10n.newGoodsReceipt,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _ReceiptHeader(
                    receivingDate: _receivingDate,
                    onSelectDate: _selectDate,
                    suppliers: suppliers,
                    supplierId: _supplierId,
                    onSupplierChanged: (value) =>
                        setState(() => _supplierId = value),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          context.l10n.receiptItems,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: _isSaving ? null : _addLine,
                        icon: const Icon(Icons.add),
                        label: Text(context.l10n.addProduct),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  for (var index = 0; index < _lines.length; index++) ...[
                    _ReceiptItemEditor(
                      key: ObjectKey(_lines[index]),
                      line: _lines[index],
                      index: index,
                      canRemove: _lines.length > 1,
                      showProductError:
                          _showLineErrors && _lines[index].product == null,
                      enabled: !_isSaving,
                      onChooseProduct: () => _selectProduct(_lines[index]),
                      onRemove: () => _removeLine(_lines[index]),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextFormField(
                    controller: _notesController,
                    minLines: 2,
                    maxLines: 4,
                    maxLength: 2000,
                    decoration: InputDecoration(
                      labelText: context.l10n.receiptNotesOptional,
                      alignLabelWithHint: true,
                    ),
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _errorMessage!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      OutlinedButton(
                        onPressed: _isSaving
                            ? null
                            : () => _save(submit: false),
                        child: Text(context.l10n.saveAsDraft),
                      ),
                      FilledButton.icon(
                        onPressed: _isSaving ? null : () => _save(submit: true),
                        icon: _isSaving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.send_outlined),
                        label: Text(
                          _isSaving
                              ? context.l10n.saving
                              : context.l10n.submitForInspection,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReceiptHeader extends StatelessWidget {
  const _ReceiptHeader({
    required this.receivingDate,
    required this.onSelectDate,
    required this.suppliers,
    required this.supplierId,
    required this.onSupplierChanged,
  });

  final DateTime receivingDate;
  final VoidCallback onSelectDate;
  final AsyncValue<PageResult<Supplier>> suppliers;
  final String? supplierId;
  final ValueChanged<String?> onSupplierChanged;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final dateField = OutlinedButton.icon(
        onPressed: onSelectDate,
        icon: const Icon(Icons.calendar_today_outlined),
        label: Text(
          context.l10n.receivingDateValue(
            intl.DateFormat.yMMMd(
              Localizations.localeOf(context).toString(),
            ).format(receivingDate),
          ),
          textAlign: TextAlign.center,
        ),
      );
      final supplierField = suppliers.when(
        loading: () => const LinearProgressIndicator(),
        error: (error, stackTrace) => Text(
          localizedErrorMessage(
            context,
            error,
            fallback: context.l10n.supplierLoadFailed,
          ),
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
        data: (page) => DropdownButtonFormField<String>(
          key: ValueKey(supplierId),
          initialValue: supplierId ?? '',
          isExpanded: true,
          decoration: InputDecoration(labelText: context.l10n.supplier),
          items: [
            DropdownMenuItem<String>(
              value: '',
              child: Text(context.l10n.noSupplier),
            ),
            for (final supplier in page.content.where(
              (supplier) => supplier.active,
            ))
              DropdownMenuItem<String>(
                value: supplier.id,
                child: Text(supplier.name, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (value) =>
              onSupplierChanged(value?.isEmpty == true ? null : value),
        ),
      );
      if (constraints.maxWidth >= 700) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: dateField),
            const SizedBox(width: 16),
            Expanded(child: supplierField),
          ],
        );
      }
      return Column(
        children: [dateField, const SizedBox(height: 12), supplierField],
      );
    },
  );
}

class _ReceiptItemEditor extends StatelessWidget {
  const _ReceiptItemEditor({
    required this.line,
    required this.index,
    required this.canRemove,
    required this.showProductError,
    required this.enabled,
    required this.onChooseProduct,
    required this.onRemove,
    super.key,
  });

  final _ReceiptDraftLine line;
  final int index;
  final bool canRemove;
  final bool showProductError;
  final bool enabled;
  final VoidCallback onChooseProduct;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final productField = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton.icon(
            onPressed: enabled ? onChooseProduct : null,
            icon: const Icon(Icons.inventory_2_outlined),
            label: Text(
              _productButtonLabel(context, line.product),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (showProductError)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                context.l10n.selectProductForItem,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      );
      final weightField = TextFormField(
        key: ValueKey('receipt-item-$index-weight'),
        controller: line.weightController,
        enabled: enabled,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
        textDirection: TextDirection.ltr,
        decoration: InputDecoration(
          labelText: context.l10n.weight,
          hintText: context.l10n.exampleWeight,
        ),
        validator: (value) {
          final entered = value?.trim() ?? '';
          final number = num.tryParse(entered);
          if (entered.isEmpty) return context.l10n.enterWeight;
          if (number == null || number <= 0) {
            return context.l10n.weightMustBePositive;
          }
          if (!RegExp(r'^\d{1,9}(\.\d{1,3})?$').hasMatch(entered)) {
            return context.l10n.weightPrecision;
          }
          if (number < 0.001) return context.l10n.minimumWeight;
          return null;
        },
      );
      final unitField = DropdownButtonFormField<String>(
        initialValue: line.measurementUnit,
        decoration: InputDecoration(labelText: context.l10n.unit),
        items: [
          for (final unit in _measurementUnits)
            DropdownMenuItem(value: unit, child: Text(unit)),
        ],
        onChanged: enabled
            ? (value) {
                if (value != null) line.measurementUnit = value;
              }
            : null,
      );

      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                runSpacing: 4,
                children: [
                  Text(
                    context.l10n.itemNumber(index + 1),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Chip(
                    label: Text(context.l10n.pendingInspection),
                    visualDensity: VisualDensity.compact,
                  ),
                  if (canRemove && constraints.maxWidth < 700)
                    IconButton(
                      tooltip: context.l10n.removeItem(index + 1),
                      onPressed: enabled ? onRemove : null,
                      icon: const Icon(Icons.delete_outline),
                    ),
                ],
              ),
              if (constraints.maxWidth >= 700)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: productField),
                    const SizedBox(width: 12),
                    Expanded(flex: 2, child: weightField),
                    const SizedBox(width: 12),
                    Expanded(flex: 2, child: unitField),
                    if (canRemove)
                      IconButton(
                        tooltip: context.l10n.removeItem(index + 1),
                        onPressed: enabled ? onRemove : null,
                        icon: const Icon(Icons.delete_outline),
                      ),
                  ],
                )
              else ...[
                productField,
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: weightField),
                    const SizedBox(width: 12),
                    Expanded(child: unitField),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: line.notesController,
                enabled: enabled,
                maxLength: 1000,
                decoration: InputDecoration(
                  labelText: context.l10n.itemNotesOptional,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _ProductPickerDialog extends ConsumerStatefulWidget {
  const _ProductPickerDialog();

  @override
  ConsumerState<_ProductPickerDialog> createState() =>
      _ProductPickerDialogState();
}

class _ProductPickerDialogState extends ConsumerState<_ProductPickerDialog> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  String _search = '';
  int _page = 0;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(
      productPageProvider(
        ProductQuery(name: _search, active: true, page: _page, size: 20),
      ),
    );
    return AlertDialog(
      title: Text(context.l10n.selectActiveProduct),
      content: SizedBox(
        width: 560,
        height: 440,
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: context.l10n.searchProducts,
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                _debounce?.cancel();
                _debounce = Timer(const Duration(milliseconds: 300), () {
                  if (!mounted) return;
                  setState(() {
                    _search = value;
                    _page = 0;
                  });
                });
              },
            ),
            const SizedBox(height: 12),
            Expanded(
              child: products.when(
                loading: () =>
                    LoadingState(message: context.l10n.loadingProducts),
                error: (error, stackTrace) => ErrorState(
                  message: localizedErrorMessage(
                    context,
                    error,
                    fallback: context.l10n.catalogLoadFailed,
                  ),
                  onRetry: () => ref.invalidate(
                    productPageProvider(
                      ProductQuery(
                        name: _search,
                        active: true,
                        page: _page,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                data: (page) => page.content.isEmpty
                    ? EmptyState(title: context.l10n.noActiveProductsFound)
                    : Column(
                        children: [
                          Expanded(
                            child: ListView.builder(
                              itemCount: page.content.length,
                              itemBuilder: (context, index) {
                                final product = page.content[index];
                                return ListTile(
                                  title: Text(product.name),
                                  subtitle: Text(
                                    '${product.code} · ${product.defaultMeasurementUnit}',
                                  ),
                                  onTap: () => Navigator.pop(context, product),
                                );
                              },
                            ),
                          ),
                          CatalogPagination(
                            page: page.page,
                            totalPages: page.totalPages,
                            totalElements: page.totalElements,
                            onPageChanged: (value) =>
                                setState(() => _page = value),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.cancel),
        ),
      ],
    );
  }
}

class _ReceiptDraftLine {
  final weightController = TextEditingController();
  final notesController = TextEditingController();
  Product? product;
  String measurementUnit = _measurementUnits.first;

  void dispose() {
    weightController.dispose();
    notesController.dispose();
  }
}

String _productButtonLabel(BuildContext context, Product? product) =>
    product == null
    ? context.l10n.selectProduct
    : '${product.name} (${product.code})';

String _errorMessageFor(BuildContext context, Object error) =>
    localizedErrorMessage(
      context,
      error,
      fallback: context.l10n.receiptSaveFailed,
    );
