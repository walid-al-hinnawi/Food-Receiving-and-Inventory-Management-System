import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' as intl;

import '../../../core/errors/app_exception.dart';
import '../../../core/localization/localized_values.dart';
import '../../../core/widgets/async_state_widgets.dart';
import '../../receipts/data/receipt.dart';
import '../../receipts/data/receipt_repository.dart';
import '../data/inspection.dart';
import '../data/inspection_repository.dart';
import 'inspection_status.dart';
import '../../receipts/presentation/attachment_gallery.dart';
import '../../../l10n/app_localizations_context.dart';

class InspectionScreen extends ConsumerStatefulWidget {
  const InspectionScreen({
    required this.receiptId,
    required this.itemId,
    super.key,
  });

  final String receiptId;
  final String itemId;

  @override
  ConsumerState<InspectionScreen> createState() => _InspectionScreenState();
}

class _InspectionScreenState extends ConsumerState<InspectionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  String _quantityVerification = '';
  String _qualityVerification = '';
  bool _isSubmitting = false;
  bool _showValidation = false;
  String? _submitError;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit(Receipt receipt, ReceiptItem item) async {
    setState(() {
      _showValidation = true;
      _submitError = null;
    });
    if (!_formKey.currentState!.validate()) return;

    final input = InspectionInput(
      quantityVerification: _quantityVerification,
      qualityVerification: _qualityVerification,
      notes: _notesController.text,
    );
    setState(() => _isSubmitting = true);
    try {
      final response = await ref
          .read(inspectionRepositoryProvider)
          .record(item.id, input);
      ref.invalidate(inspectionHistoryProvider(item.id));
      ref.invalidate(pendingInspectionsProvider);
      ref.invalidate(receiptProvider(receipt.id));
      ref.invalidate(receiptPageProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.l10n.inspectionRecorded(
                item.productName,
                localizedInspectionStatus(context, response.result),
              ),
            ),
          ),
        );
        context.go('/quality');
      }
    } catch (error) {
      if (mounted) {
        setState(() => _submitError = _errorMessage(context, error));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final receiptAsync = ref.watch(receiptProvider(widget.receiptId));
    return receiptAsync.when(
      loading: () => LoadingState(message: context.l10n.loadingReceiptItem),
      error: (error, stackTrace) => Scaffold(
        body: ErrorState(
          message: _errorMessage(context, error),
          onRetry: () => ref.invalidate(receiptProvider(widget.receiptId)),
        ),
      ),
      data: (receipt) {
        final item = receipt.items
            .where((entry) => entry.id == widget.itemId)
            .firstOrNull;
        if (item == null) {
          return Scaffold(
            body: ErrorState(message: context.l10n.itemNotInReceipt),
          );
        }
        final isReviewable =
            receipt.status == 'PENDING_INSPECTION' &&
            (item.inspectionStatus == 'PENDING' ||
                item.inspectionStatus == 'CONDITIONAL');
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Row(
                      children: [
                        IconButton(
                          tooltip: context.l10n.back,
                          onPressed: () => context.go('/quality'),
                          icon: Icon(
                            Directionality.of(context) == TextDirection.rtl
                                ? Icons.arrow_forward
                                : Icons.arrow_back,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            context.l10n.inspectItem,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),
                        IconButton(
                          tooltip: context.l10n.refresh,
                          onPressed: () =>
                              ref.invalidate(receiptProvider(widget.receiptId)),
                          icon: const Icon(Icons.refresh),
                        ),
                        InspectionStatusChip(status: item.inspectionStatus),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.l10n.receiptNumberValue(receipt.receiptNumber),
                      style: Theme.of(context).textTheme.titleMedium,
                      textDirection: TextDirection.ltr,
                    ),
                    const SizedBox(height: 12),
                    _ReceiptProgress(receipt: receipt),
                    const SizedBox(height: 12),
                    _ItemSummary(item: item, receipt: receipt),
                    const SizedBox(height: 12),
                    AttachmentGallery(
                      itemId: item.id,
                      receiptOwnerId: receipt.employeeId,
                      canUpload: isReviewable,
                      canDelete: false,
                    ),
                    const SizedBox(height: 12),
                    _InspectionHistory(itemId: item.id),
                    if (isReviewable) ...[
                      const SizedBox(height: 12),
                      _inspectionForm(receipt, item),
                    ] else ...[
                      const SizedBox(height: 12),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(context.l10n.inspectionUnavailable),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _inspectionForm(Receipt receipt, ReceiptItem item) => Form(
    key: _formKey,
    autovalidateMode: _showValidation
        ? AutovalidateMode.onUserInteraction
        : AutovalidateMode.disabled,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.inspectionResult,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: ValueKey('quantity-$_quantityVerification'),
              initialValue: _quantityVerification,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: context.l10n.quantityVerification,
                helperText: context.l10n.quantityVerificationHelp,
              ),
              items: [
                DropdownMenuItem(
                  value: '',
                  child: Text(context.l10n.selectQuantityResult),
                ),
                DropdownMenuItem(
                  value: 'CORRECT',
                  child: Text(context.l10n.quantityCorrect),
                ),
                DropdownMenuItem(
                  value: 'INCORRECT',
                  child: Text(context.l10n.quantityIncorrect),
                ),
                DropdownMenuItem(
                  value: 'REQUIRES_REVIEW',
                  child: Text(context.l10n.quantityReview),
                ),
              ],
              validator: (value) => value == null || value.isEmpty
                  ? context.l10n.confirmQuantity
                  : null,
              onChanged: _isSubmitting
                  ? null
                  : (value) =>
                        setState(() => _quantityVerification = value ?? ''),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: ValueKey('quality-$_qualityVerification'),
              initialValue: _qualityVerification,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: context.l10n.productQuality,
                helperText: context.l10n.productQualityHelp,
              ),
              items: [
                DropdownMenuItem(
                  value: '',
                  child: Text(context.l10n.selectQualityResult),
                ),
                DropdownMenuItem(
                  value: 'ACCEPTABLE',
                  child: Text(context.l10n.qualityAcceptable),
                ),
                DropdownMenuItem(
                  value: 'UNACCEPTABLE',
                  child: Text(context.l10n.qualityUnacceptable),
                ),
                DropdownMenuItem(
                  value: 'REQUIRES_REVIEW',
                  child: Text(context.l10n.qualityReview),
                ),
              ],
              validator: (value) => value == null || value.isEmpty
                  ? context.l10n.recordQuality
                  : null,
              onChanged: _isSubmitting
                  ? null
                  : (value) =>
                        setState(() => _qualityVerification = value ?? ''),
            ),
            const SizedBox(height: 12),
            if (_quantityVerification.isNotEmpty &&
                _qualityVerification.isNotEmpty)
              _ResultPreview(
                result: InspectionInput(
                  quantityVerification: _quantityVerification,
                  qualityVerification: _qualityVerification,
                  notes: '',
                ).expectedResult,
              ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesController,
              enabled: !_isSubmitting,
              minLines: 3,
              maxLines: 6,
              maxLength: 2000,
              decoration: InputDecoration(
                labelText: context.l10n.inspectionNotesOptional,
                alignLabelWithHint: true,
              ),
            ),
            if (_submitError != null) ...[
              const SizedBox(height: 8),
              Text(
                _submitError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _isSubmitting ? null : () => _submit(receipt, item),
              icon: _isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check),
              label: Text(
                _isSubmitting
                    ? context.l10n.submitting
                    : context.l10n.submitInspection,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ReceiptProgress extends StatelessWidget {
  const _ReceiptProgress({required this.receipt});

  final Receipt receipt;

  @override
  Widget build(BuildContext context) {
    final counts = <String, int>{
      'PENDING': 0,
      'PASSED': 0,
      'FAILED': 0,
      'CONDITIONAL': 0,
    };
    for (final item in receipt.items) {
      counts.update(
        item.inspectionStatus,
        (value) => value + 1,
        ifAbsent: () => 1,
      );
    }
    final inspected = receipt.items
        .where(
          (item) =>
              item.inspectionStatus == 'PASSED' ||
              item.inspectionStatus == 'FAILED',
        )
        .length;
    final progress = receipt.items.isEmpty
        ? 0.0
        : inspected / receipt.items.length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.receiptInspectionProgress,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: LinearProgressIndicator(value: progress)),
                const SizedBox(width: 12),
                Text(
                  context.l10n.finalizedProgress(
                    inspected,
                    receipt.items.length,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final status in counts.entries)
                  _ProgressCount(status: status.key, count: status.value),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressCount extends StatelessWidget {
  const _ProgressCount({required this.status, required this.count});

  final String status;
  final int count;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      InspectionStatusChip(status: status),
      const SizedBox(width: 4),
      Text('$count'),
    ],
  );
}

class _ItemSummary extends StatelessWidget {
  const _ItemSummary({required this.item, required this.receipt});

  final ReceiptItem item;
  final Receipt receipt;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Wrap(
        spacing: 24,
        runSpacing: 12,
        children: [
          _SummaryField(context.l10n.product, item.productName),
          _SummaryField(context.l10n.productCode, item.productCode),
          _SummaryField(
            context.l10n.receivedWeight,
            '${item.weight} ${item.measurementUnit}',
          ),
          _SummaryField(context.l10n.supplier, receipt.supplierName ?? '—'),
          _SummaryField(
            context.l10n.receivingDate,
            intl.DateFormat.yMd(
              Localizations.localeOf(context).toString(),
            ).format(receipt.receivingDate),
          ),
          _SummaryField(context.l10n.receiver, receipt.employeeName),
          if (item.notes?.isNotEmpty == true)
            _SummaryField(context.l10n.receiverNotes, item.notes!),
        ],
      ),
    ),
  );
}

class _SummaryField extends StatelessWidget {
  const _SummaryField(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 250,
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

class _InspectionHistory extends ConsumerWidget {
  const _InspectionHistory({required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(inspectionHistoryProvider(itemId));
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.inspectionHistory,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            history.when(
              loading: () => const LinearProgressIndicator(),
              error: (error, stackTrace) => ErrorState(
                message: _errorMessage(context, error),
                onRetry: () =>
                    ref.invalidate(inspectionHistoryProvider(itemId)),
              ),
              data: (entries) => entries.isEmpty
                  ? Text(context.l10n.noInspectionHistory)
                  : Column(
                      children: [
                        for (final entry in entries.reversed)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: InspectionStatusChip(status: entry.result),
                            title: Text(entry.inspectorName),
                            subtitle: Text(
                              '${_dateTime(context, entry.inspectedAt)} · '
                              '${context.l10n.quantityShort} ${localizedVerificationValue(context, entry.quantityVerification)} · '
                              '${context.l10n.productQuality} ${localizedVerificationValue(context, entry.qualityVerification)}'
                              '${entry.notes == null ? '' : '\n${entry.notes}'}',
                            ),
                            isThreeLine: entry.notes != null,
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultPreview extends StatelessWidget {
  const _ResultPreview({required this.result});

  final String result;

  @override
  Widget build(BuildContext context) => Card(
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          const Icon(Icons.info_outline),
          const SizedBox(width: 8),
          Expanded(child: Text(context.l10n.resultDetermined)),
          InspectionStatusChip(status: result),
        ],
      ),
    ),
  );
}

String _dateTime(BuildContext context, DateTime value) => intl.DateFormat.yMd(
  Localizations.localeOf(context).toString(),
).add_jm().format(value.toLocal());

String _errorMessage(BuildContext context, Object error) =>
    localizedErrorMessage(
      context,
      error,
      fallback: context.l10n.inspectionActionFailed,
    );
