import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/widgets/async_state_widgets.dart';
import '../../../core/widgets/responsive_form_section.dart';
import '../data/product.dart';
import '../data/product_repository.dart';
import '../../../l10n/app_localizations_context.dart';

const productMeasurementUnits = ['KG', 'TON', 'GRAM', 'PIECE', 'LITER'];

class ProductEditorScreen extends ConsumerStatefulWidget {
  const ProductEditorScreen({this.productId, super.key});

  final String? productId;

  @override
  ConsumerState<ProductEditorScreen> createState() =>
      _ProductEditorScreenState();
}

class _ProductEditorScreenState extends ConsumerState<ProductEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  final _categoryController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _unit = productMeasurementUnits.first;
  String? _errorMessage;
  bool _isSaving = false;
  bool _initialized = false;

  bool get _isEditing => widget.productId != null;

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _initialize(Product? product) {
    if (_initialized) return;
    _initialized = true;
    if (product == null) return;
    _codeController.text = product.code;
    _nameController.text = product.name;
    _categoryController.text = product.category ?? '';
    _descriptionController.text = product.description ?? '';
    _unit = product.defaultMeasurementUnit;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final repository = ref.read(productRepositoryProvider);
      if (_isEditing) {
        await repository.update(
          id: widget.productId!,
          code: _codeController.text,
          name: _nameController.text,
          unit: _unit,
          category: _categoryController.text,
          description: _descriptionController.text,
        );
      } else {
        await repository.create(
          code: _codeController.text,
          name: _nameController.text,
          unit: _unit,
          category: _categoryController.text,
          description: _descriptionController.text,
        );
      }
      ref.invalidate(productPageProvider);
      if (widget.productId != null) {
        ref.invalidate(productProvider(widget.productId!));
      }
      if (mounted) context.go('/products');
    } catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage = localizedErrorMessage(
            context,
            error,
            fallback: context.l10n.productSaveFailed,
          );
        });
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<Product?> productAsync = _isEditing
        ? ref.watch(productProvider(widget.productId!))
        : const AsyncData<Product?>(null);

    return productAsync.when(
      loading: () => LoadingState(message: context.l10n.loadingProduct),
      error: (error, stackTrace) => Scaffold(
        body: ErrorState(
          message: localizedErrorMessage(
            context,
            error,
            fallback: context.l10n.productLoadFailed,
          ),
          onRetry: () => ref.invalidate(productProvider(widget.productId!)),
        ),
      ),
      data: (product) {
        _initialize(product);
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    Row(
                      children: [
                        IconButton(
                          tooltip: context.l10n.back,
                          onPressed: () => context.go('/products'),
                          icon: Icon(
                            Directionality.of(context) == TextDirection.rtl
                                ? Icons.arrow_forward
                                : Icons.arrow_back,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _isEditing
                                ? context.l10n.editProduct
                                : context.l10n.createProduct,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ResponsiveFormSection(
                                children: [
                                  TextFormField(
                                    controller: _codeController,
                                    enabled: !_isSaving,
                                    textCapitalization:
                                        TextCapitalization.characters,
                                    textDirection: TextDirection.ltr,
                                    maxLength: 64,
                                    decoration: InputDecoration(
                                      labelText: context.l10n.productCode,
                                    ),
                                    validator: (value) =>
                                        value == null || value.trim().isEmpty
                                        ? context.l10n.enterProductCode
                                        : null,
                                  ),
                                  TextFormField(
                                    controller: _nameController,
                                    enabled: !_isSaving,
                                    maxLength: 160,
                                    decoration: InputDecoration(
                                      labelText: context.l10n.productName,
                                    ),
                                    validator: (value) =>
                                        value == null || value.trim().isEmpty
                                        ? context.l10n.enterProductName
                                        : null,
                                  ),
                                  DropdownButtonFormField<String>(
                                    initialValue: _unit,
                                    decoration: InputDecoration(
                                      labelText:
                                          context.l10n.defaultMeasurementUnit,
                                    ),
                                    items: [
                                      for (final unit
                                          in productMeasurementUnits)
                                        DropdownMenuItem(
                                          value: unit,
                                          child: Text(unit),
                                        ),
                                    ],
                                    onChanged: _isSaving
                                        ? null
                                        : (value) {
                                            if (value != null) {
                                              setState(() => _unit = value);
                                            }
                                          },
                                  ),
                                  TextFormField(
                                    controller: _categoryController,
                                    enabled: !_isSaving,
                                    maxLength: 120,
                                    decoration: InputDecoration(
                                      labelText: context.l10n.categoryOptional,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _descriptionController,
                                enabled: !_isSaving,
                                minLines: 2,
                                maxLines: 4,
                                maxLength: 1000,
                                decoration: InputDecoration(
                                  labelText: context.l10n.descriptionOptional,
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
                              const SizedBox(height: 20),
                              Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: FilledButton.icon(
                                  onPressed: _isSaving ? null : _save,
                                  icon: _isSaving
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(Icons.save_outlined),
                                  label: Text(
                                    _isEditing
                                        ? context.l10n.saveChanges
                                        : context.l10n.createProduct,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
