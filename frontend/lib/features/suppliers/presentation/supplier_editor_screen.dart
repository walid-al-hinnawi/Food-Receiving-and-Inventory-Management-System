import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/widgets/async_state_widgets.dart';
import '../../../core/widgets/responsive_form_section.dart';
import '../data/supplier.dart';
import '../data/supplier_repository.dart';
import '../../../l10n/app_localizations_context.dart';

class SupplierEditorScreen extends ConsumerStatefulWidget {
  const SupplierEditorScreen({this.supplierId, super.key});

  final String? supplierId;

  @override
  ConsumerState<SupplierEditorScreen> createState() =>
      _SupplierEditorScreenState();
}

class _SupplierEditorScreenState extends ConsumerState<SupplierEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _contactNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _emailController = TextEditingController();
  final _notesController = TextEditingController();
  String? _errorMessage;
  bool _isSaving = false;
  bool _initialized = false;

  bool get _isEditing => widget.supplierId != null;

  @override
  void dispose() {
    _nameController.dispose();
    _contactNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _emailController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _initialize(Supplier? supplier) {
    if (_initialized) return;
    _initialized = true;
    if (supplier == null) return;
    _nameController.text = supplier.name;
    _contactNameController.text = supplier.contactName ?? '';
    _phoneController.text = supplier.phone;
    _addressController.text = supplier.address;
    _emailController.text = supplier.email ?? '';
    _notesController.text = supplier.notes ?? '';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final repository = ref.read(supplierRepositoryProvider);
      if (_isEditing) {
        await repository.update(
          id: widget.supplierId!,
          name: _nameController.text,
          contactName: _contactNameController.text,
          phone: _phoneController.text,
          address: _addressController.text,
          email: _emailController.text,
          notes: _notesController.text,
        );
      } else {
        await repository.create(
          name: _nameController.text,
          contactName: _contactNameController.text,
          phone: _phoneController.text,
          address: _addressController.text,
          email: _emailController.text,
          notes: _notesController.text,
        );
      }
      ref.invalidate(supplierPageProvider);
      if (widget.supplierId != null) {
        ref.invalidate(supplierProvider(widget.supplierId!));
      }
      if (mounted) context.go('/suppliers');
    } catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage = localizedErrorMessage(
            context,
            error,
            fallback: context.l10n.supplierSaveFailed,
          );
        });
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<Supplier?> supplierAsync = _isEditing
        ? ref.watch(supplierProvider(widget.supplierId!))
        : const AsyncData<Supplier?>(null);

    return supplierAsync.when(
      loading: () => LoadingState(message: context.l10n.loadingSupplier),
      error: (error, stackTrace) => Scaffold(
        body: ErrorState(
          message: localizedErrorMessage(
            context,
            error,
            fallback: context.l10n.supplierLoadFailed,
          ),
          onRetry: () => ref.invalidate(supplierProvider(widget.supplierId!)),
        ),
      ),
      data: (supplier) {
        _initialize(supplier);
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
                          onPressed: () => context.go('/suppliers'),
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
                                ? context.l10n.editSupplier
                                : context.l10n.createSupplier,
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
                                    controller: _nameController,
                                    enabled: !_isSaving,
                                    maxLength: 200,
                                    decoration: InputDecoration(
                                      labelText: context.l10n.supplierName,
                                    ),
                                    validator: _required(
                                      context.l10n.enterSupplierName,
                                    ),
                                  ),
                                  TextFormField(
                                    controller: _contactNameController,
                                    enabled: !_isSaving,
                                    maxLength: 160,
                                    decoration: InputDecoration(
                                      labelText: context.l10n.contactPerson,
                                    ),
                                  ),
                                  TextFormField(
                                    controller: _phoneController,
                                    enabled: !_isSaving,
                                    keyboardType: TextInputType.phone,
                                    textDirection: TextDirection.ltr,
                                    maxLength: 40,
                                    decoration: InputDecoration(
                                      labelText: context.l10n.phone,
                                    ),
                                    validator: _required(
                                      context.l10n.enterPhoneNumber,
                                    ),
                                  ),
                                  TextFormField(
                                    controller: _emailController,
                                    enabled: !_isSaving,
                                    keyboardType: TextInputType.emailAddress,
                                    textDirection: TextDirection.ltr,
                                    maxLength: 320,
                                    decoration: InputDecoration(
                                      labelText: context.l10n.emailOptional,
                                    ),
                                    validator: (value) {
                                      final email = value?.trim() ?? '';
                                      if (email.isNotEmpty &&
                                          !RegExp(
                                            r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                                          ).hasMatch(email)) {
                                        return context.l10n.enterValidEmail;
                                      }
                                      return null;
                                    },
                                  ),
                                  TextFormField(
                                    controller: _addressController,
                                    enabled: !_isSaving,
                                    maxLength: 500,
                                    decoration: InputDecoration(
                                      labelText: context.l10n.address,
                                    ),
                                    validator: _required(
                                      context.l10n.enterAddress,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _notesController,
                                enabled: !_isSaving,
                                minLines: 2,
                                maxLines: 4,
                                maxLength: 2000,
                                decoration: InputDecoration(
                                  labelText: context.l10n.notesOptional,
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
                                        : context.l10n.createSupplier,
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

  String? Function(String?) _required(String message) =>
      (value) => value == null || value.trim().isEmpty ? message : null;
}
