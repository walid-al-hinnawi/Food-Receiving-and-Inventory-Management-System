import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/widgets/async_state_widgets.dart';
import '../../auth/application/auth_controller.dart';
import '../data/supplier_repository.dart';
import '../../../l10n/app_localizations_context.dart';

class SupplierDetailsScreen extends ConsumerWidget {
  const SupplierDetailsScreen({required this.supplierId, super.key});

  final String supplierId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final supplier = ref.watch(supplierProvider(supplierId));
    final canManage =
        ref.watch(authControllerProvider).valueOrNull?.user.isAdmin == true;

    return supplier.when(
      loading: () => LoadingState(message: context.l10n.loadingSupplier),
      error: (error, stackTrace) => Scaffold(
        body: ErrorState(
          message: _errorMessage(context, error),
          onRetry: () => ref.invalidate(supplierProvider(supplierId)),
        ),
      ),
      data: (value) => Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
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
                          value.name,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                      IconButton(
                        tooltip: context.l10n.refresh,
                        onPressed: () =>
                            ref.invalidate(supplierProvider(supplierId)),
                        icon: const Icon(Icons.refresh),
                      ),
                      if (canManage)
                        FilledButton.icon(
                          onPressed: () =>
                              context.go('/suppliers/$supplierId/edit'),
                          icon: const Icon(Icons.edit_outlined),
                          label: Text(context.l10n.edit),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (value.contactName?.isNotEmpty == true)
                            _DetailRow(
                              context.l10n.contactPerson,
                              value.contactName!,
                            ),
                          _DetailRow(
                            context.l10n.phone,
                            value.phone,
                            textDirection: TextDirection.ltr,
                          ),
                          _DetailRow(context.l10n.address, value.address),
                          _DetailRow(
                            context.l10n.email,
                            value.email ?? '—',
                            textDirection: TextDirection.ltr,
                          ),
                          _DetailRow(context.l10n.notes, value.notes ?? '—'),
                          _DetailRow(
                            context.l10n.status,
                            value.active
                                ? context.l10n.active
                                : context.l10n.inactive,
                          ),
                          if (canManage) ...[
                            const Divider(height: 32),
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: OutlinedButton.icon(
                                onPressed: () =>
                                    _toggleStatus(context, ref, value.active),
                                icon: Icon(
                                  value.active
                                      ? Icons.toggle_off_outlined
                                      : Icons.toggle_on_outlined,
                                ),
                                label: Text(
                                  value.active
                                      ? context.l10n.deactivate
                                      : context.l10n.activate,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _toggleStatus(
    BuildContext context,
    WidgetRef ref,
    bool active,
  ) async {
    try {
      await ref.read(supplierRepositoryProvider).setActive(supplierId, !active);
      ref.invalidate(supplierProvider(supplierId));
      ref.invalidate(supplierPageProvider);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(_errorMessage(context, error))));
      }
    }
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value, {this.textDirection});

  final String label;
  final String value;
  final TextDirection? textDirection;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 4),
        SelectableText(value, textDirection: textDirection),
      ],
    ),
  );
}

String _errorMessage(BuildContext context, Object error) =>
    localizedErrorMessage(
      context,
      error,
      fallback: context.l10n.supplierLoadFailed,
    );
