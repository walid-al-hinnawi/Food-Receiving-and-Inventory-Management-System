import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' as intl;

import '../../../core/errors/app_exception.dart';
import '../../../core/localization/localized_values.dart';
import '../../../core/widgets/async_state_widgets.dart';
import '../../auth/application/auth_controller.dart';
import '../data/receipt.dart';
import '../data/receipt_repository.dart';
import 'attachment_gallery.dart';
import '../../../l10n/app_localizations_context.dart';

class ReceiptDetailsScreen extends ConsumerWidget {
  const ReceiptDetailsScreen({
    required this.receiptId,
    this.submissionFailed = false,
    super.key,
  });

  final String receiptId;
  final bool submissionFailed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final receipt = ref.watch(receiptProvider(receiptId));
    final roles =
        ref.watch(authControllerProvider).valueOrNull?.user.roles ?? const {};
    final canSubmit = roles.contains('ADMIN') || roles.contains('RECEIVER');
    final canViewAudit = roles.contains('ADMIN');
    return receipt.when(
      loading: () => LoadingState(message: context.l10n.loading),
      error: (error, stackTrace) => Scaffold(
        body: ErrorState(
          message: _errorMessage(context, error),
          onRetry: () => ref.invalidate(receiptProvider(receiptId)),
        ),
      ),
      data: (value) => Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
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
                          value.receiptNumber,
                          style: Theme.of(context).textTheme.headlineSmall,
                          textDirection: TextDirection.ltr,
                        ),
                      ),
                      IconButton(
                        tooltip: context.l10n.refresh,
                        onPressed: () {
                          ref.invalidate(receiptProvider(receiptId));
                          ref.invalidate(receiptAuditProvider(receiptId));
                        },
                        icon: const Icon(Icons.refresh),
                      ),
                      _ReceiptStatus(status: value.status),
                    ],
                  ),
                  if (submissionFailed) ...[
                    const SizedBox(height: 8),
                    _Notice(
                      icon: Icons.warning_amber_outlined,
                      message: context.l10n.draftSubmissionNotice,
                    ),
                  ],
                  const SizedBox(height: 16),
                  _ReceiptInformation(receipt: value),
                  if (canSubmit && value.status == 'DRAFT') ...[
                    const SizedBox(height: 12),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: FilledButton.icon(
                        onPressed: () => _submit(context, ref, value),
                        icon: const Icon(Icons.send_outlined),
                        label: Text(context.l10n.submitForInspection),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Text(
                    context.l10n.receiptItems,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  for (final item in value.items)
                    _ReceiptItemCard(
                      item: item,
                      receiptOwnerId: value.employeeId,
                      canUpload:
                          roles.contains('ADMIN') ||
                          (roles.contains('RECEIVER') &&
                              (value.status == 'DRAFT' ||
                                  value.status == 'PENDING_INSPECTION')) ||
                          (roles.contains('QUALITY_INSPECTOR') &&
                              value.status == 'PENDING_INSPECTION'),
                      canDelete:
                          roles.contains('ADMIN') ||
                          (roles.contains('RECEIVER') &&
                              (value.status == 'DRAFT' ||
                                  value.status == 'PENDING_INSPECTION')),
                    ),
                  if (canViewAudit) ...[
                    const SizedBox(height: 24),
                    Text(
                      context.l10n.auditHistory,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    _ReceiptAuditHistory(receiptId: value.id),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit(
    BuildContext context,
    WidgetRef ref,
    Receipt receipt,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.submitReceiptConfirm),
        content: Text(context.l10n.receiptLockWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.keepAsDraft),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.submit),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(receiptRepositoryProvider).submit(receipt.id);
      ref.invalidate(receiptProvider(receipt.id));
      ref.invalidate(receiptPageProvider);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(_errorMessage(context, error))));
      }
    }
  }
}

class _ReceiptInformation extends StatelessWidget {
  const _ReceiptInformation({required this.receipt});

  final Receipt receipt;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Wrap(
        spacing: 40,
        runSpacing: 12,
        children: [
          _InformationField(
            context.l10n.receiptNumber,
            receipt.receiptNumber,
            textDirection: TextDirection.ltr,
          ),
          _InformationField(
            context.l10n.receivingDate,
            intl.DateFormat.yMd(
              Localizations.localeOf(context).toString(),
            ).format(receipt.receivingDate),
          ),
          _InformationField(context.l10n.supplier, receipt.supplierName ?? '—'),
          _InformationField(context.l10n.employee, receipt.employeeName),
          _InformationField(
            context.l10n.status,
            localizedReceiptStatus(context, receipt.status),
          ),
          _InformationField(context.l10n.notes, receipt.notes ?? '—'),
        ],
      ),
    ),
  );
}

class _InformationField extends StatelessWidget {
  const _InformationField(this.label, this.value, {this.textDirection});

  final String label;
  final String value;
  final TextDirection? textDirection;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 280,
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

class _ReceiptItemCard extends StatelessWidget {
  const _ReceiptItemCard({
    required this.item,
    required this.receiptOwnerId,
    required this.canUpload,
    required this.canDelete,
  });

  final ReceiptItem item;
  final String receiptOwnerId;
  final bool canUpload;
  final bool canDelete;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 8,
            children: [
              Text(
                item.productName,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              _InspectionStatus(status: item.inspectionStatus),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 28,
            runSpacing: 8,
            children: [
              _InformationField(
                context.l10n.productCode,
                item.productCode,
                textDirection: TextDirection.ltr,
              ),
              _InformationField(
                'Weight',
                '${_formatWeight(item.weight)} ${item.measurementUnit}',
              ),
            ],
          ),
          if (item.notes?.isNotEmpty == true) ...[
            const SizedBox(height: 8),
            _InformationField(context.l10n.itemNotes, item.notes!),
          ],
          const Divider(height: 24),
          Text(
            context.l10n.attachedImages,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          AttachmentGallery(
            itemId: item.id,
            receiptOwnerId: receiptOwnerId,
            canUpload: canUpload,
            canDelete: canDelete,
          ),
        ],
      ),
    ),
  );
}

class _ReceiptAuditHistory extends ConsumerWidget {
  const _ReceiptAuditHistory({required this.receiptId});

  final String receiptId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(receiptAuditProvider(receiptId));
    return history.when(
      loading: () => LoadingState(message: context.l10n.loadingAuditHistory),
      error: (error, stackTrace) => ErrorState(
        message: _errorMessage(context, error),
        onRetry: () => ref.invalidate(receiptAuditProvider(receiptId)),
      ),
      data: (page) => page.content.isEmpty
          ? EmptyState(title: context.l10n.noAuditEvents)
          : Card(
              child: Column(
                children: [
                  for (final entry in page.content)
                    ListTile(
                      leading: const Icon(Icons.history),
                      title: Text(entry.action.replaceAll('_', ' ')),
                      subtitle: Text(
                        '${entry.userDisplayName} · ${_dateTime(context, entry.timestamp)}'
                        '${entry.reason == null ? '' : '\n${entry.reason}'}',
                      ),
                    ),
                ],
              ),
            ),
    );
  }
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

class _InspectionStatus extends StatelessWidget {
  const _InspectionStatus({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) => Chip(
    avatar: const Icon(Icons.fact_check_outlined, size: 18),
    label: Text(localizedInspectionStatus(context, status)),
    visualDensity: VisualDensity.compact,
  );
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) => Card(
    color: Theme.of(context).colorScheme.errorContainer,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.onErrorContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onErrorContainer,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

String _formatWeight(num value) => value.toString();

String _dateTime(BuildContext context, DateTime value) => intl.DateFormat.yMd(
  Localizations.localeOf(context).toString(),
).add_jm().format(value.toLocal());

String _errorMessage(BuildContext context, Object error) =>
    localizedErrorMessage(
      context,
      error,
      fallback: context.l10n.receiptLoadFailed,
    );
