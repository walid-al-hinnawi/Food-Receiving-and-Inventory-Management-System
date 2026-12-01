import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/widgets/async_state_widgets.dart';
import '../../auth/application/auth_controller.dart';
import '../data/product_repository.dart';
import '../../../l10n/app_localizations_context.dart';

class ProductDetailsScreen extends ConsumerWidget {
  const ProductDetailsScreen({required this.productId, super.key});

  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final product = ref.watch(productProvider(productId));
    final canManage =
        ref.watch(authControllerProvider).valueOrNull?.user.isAdmin == true;

    return product.when(
      loading: () => LoadingState(message: context.l10n.loadingProduct),
      error: (error, stackTrace) => Scaffold(
        body: ErrorState(
          message: _errorMessage(context, error),
          onRetry: () => ref.invalidate(productProvider(productId)),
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
                  _DetailHeader(
                    title: value.name,
                    onBack: () => context.go('/products'),
                    onRefresh: () => ref.invalidate(productProvider(productId)),
                    onEdit: canManage
                        ? () => context.go('/products/$productId/edit')
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _DetailRow(context.l10n.productCode, value.code),
                          _DetailRow(
                            context.l10n.defaultUnit,
                            value.defaultMeasurementUnit,
                          ),
                          _DetailRow(
                            context.l10n.category,
                            value.category ?? '—',
                          ),
                          _DetailRow(
                            context.l10n.description,
                            value.description ?? '—',
                          ),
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
      await ref.read(productRepositoryProvider).setActive(productId, !active);
      ref.invalidate(productProvider(productId));
      ref.invalidate(productPageProvider);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(_errorMessage(context, error))));
      }
    }
  }
}

class _DetailHeader extends StatelessWidget {
  const _DetailHeader({
    required this.title,
    required this.onBack,
    required this.onRefresh,
    this.onEdit,
  });

  final String title;
  final VoidCallback onBack;
  final VoidCallback onRefresh;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton(
        tooltip: context.l10n.back,
        onPressed: onBack,
        icon: Icon(
          Directionality.of(context) == TextDirection.rtl
              ? Icons.arrow_forward
              : Icons.arrow_back,
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
      ),
      IconButton(
        tooltip: context.l10n.refresh,
        onPressed: onRefresh,
        icon: const Icon(Icons.refresh),
      ),
      if (onEdit != null)
        FilledButton.icon(
          onPressed: onEdit,
          icon: const Icon(Icons.edit_outlined),
          label: Text(context.l10n.edit),
        ),
    ],
  );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 4),
        SelectableText(value),
      ],
    ),
  );
}

String _errorMessage(BuildContext context, Object error) =>
    localizedErrorMessage(
      context,
      error,
      fallback: context.l10n.productLoadFailed,
    );
