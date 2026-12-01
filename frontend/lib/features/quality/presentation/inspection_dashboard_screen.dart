import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' as intl;

import '../../../core/data/page_result.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/widgets/async_state_widgets.dart';
import '../../../core/widgets/catalog_controls.dart';
import '../../receipts/data/receipt_repository.dart';
import '../data/inspection.dart';
import '../data/inspection_repository.dart';
import 'inspection_status.dart';
import '../../../l10n/app_localizations_context.dart';

class InspectionDashboardScreen extends ConsumerStatefulWidget {
  const InspectionDashboardScreen({super.key});

  @override
  ConsumerState<InspectionDashboardScreen> createState() =>
      _InspectionDashboardScreenState();
}

class _InspectionDashboardScreenState
    extends ConsumerState<InspectionDashboardScreen> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final pending = ref.watch(pendingInspectionsProvider(_page));
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.pendingInspections,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              IconButton(
                tooltip: context.l10n.refresh,
                onPressed: () =>
                    ref.invalidate(pendingInspectionsProvider(_page)),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.inspectionInstructions,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          Expanded(
            child: pending.when(
              loading: () =>
                  LoadingState(message: context.l10n.loadingPendingInspections),
              error: (error, stackTrace) => ErrorState(
                message: _errorMessage(context, error),
                onRetry: () =>
                    ref.invalidate(pendingInspectionsProvider(_page)),
              ),
              data: (result) => _InspectionQueue(
                page: result,
                onPageChanged: (value) => setState(() => _page = value),
                onRefresh: () =>
                    ref.invalidate(pendingInspectionsProvider(_page)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InspectionQueue extends StatelessWidget {
  const _InspectionQueue({
    required this.page,
    required this.onPageChanged,
    required this.onRefresh,
  });

  final PageResult<PendingInspection> page;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: page.content.isEmpty
            ? EmptyState(
                title: context.l10n.noPendingInspections,
                message: context.l10n.itemsAwaitingInspection,
                icon: Icons.fact_check_outlined,
              )
            : RefreshIndicator(
                onRefresh: () async => onRefresh(),
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: page.content.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (context, index) =>
                      _InspectionQueueItem(item: page.content[index]),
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

class _InspectionQueueItem extends StatelessWidget {
  const _InspectionQueueItem({required this.item});

  final PendingInspection item;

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
                item.receiptNumber,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              InspectionStatusChip(status: item.inspectionStatus),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            item.productName,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(
            '${item.productCode} · ${_formatWeight(item.weight)} ${item.measurementUnit}',
          ),
          const SizedBox(height: 8),
          _ReceiptContext(receiptId: item.receiptId, item: item),
          const SizedBox(height: 8),
          _ItemPhotographs(itemId: item.itemId),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FilledButton.icon(
              onPressed: () => context.go(
                '/quality/items/${item.itemId}?receiptId=${item.receiptId}',
              ),
              icon: const Icon(Icons.fact_check_outlined),
              label: Text(
                item.inspectionCount > 0
                    ? context.l10n.reviewItem
                    : context.l10n.inspectItem,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _ReceiptContext extends ConsumerWidget {
  const _ReceiptContext({required this.receiptId, required this.item});

  final String receiptId;
  final PendingInspection item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final receiptAsync = ref.watch(receiptProvider(receiptId));
    return receiptAsync.when(
      loading: () => const LinearProgressIndicator(),
      error: (error, stackTrace) => Text(
        _errorMessage(context, error),
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
      data: (receipt) {
        final inspected = receipt.items
            .where(
              (entry) =>
                  entry.inspectionStatus == 'PASSED' ||
                  entry.inspectionStatus == 'FAILED',
            )
            .length;
        final total = receipt.items.length;
        final progress = total == 0 ? 0.0 : inspected / total;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
                _ContextText(
                  context.l10n.supplier,
                  receipt.supplierName ?? '—',
                ),
                _ContextText(
                  context.l10n.receivingDate,
                  intl.DateFormat.yMd(
                    Localizations.localeOf(context).toString(),
                  ).format(item.receivedAt),
                ),
                _ContextText(context.l10n.receiver, receipt.employeeName),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: LinearProgressIndicator(value: progress)),
                const SizedBox(width: 12),
                Text(context.l10n.finalizedProgress(inspected, total)),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _ContextText extends StatelessWidget {
  const _ContextText(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) =>
      Text('$label: $value', style: Theme.of(context).textTheme.bodyMedium);
}

class _ItemPhotographs extends ConsumerWidget {
  const _ItemPhotographs({required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attachments = ref.watch(receiptAttachmentsProvider(itemId));
    return attachments.when(
      loading: () => const LinearProgressIndicator(),
      error: (error, stackTrace) => Text(
        _errorMessage(context, error),
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
      data: (files) {
        if (files.isEmpty) return Text(context.l10n.noPhotographs);
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final file in files)
              OutlinedButton.icon(
                onPressed: () => showAttachmentImage(context, ref, file),
                icon: const Icon(Icons.image_outlined),
                label: Text(
                  file.originalFilename,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.ltr,
                ),
              ),
          ],
        );
      },
    );
  }
}

String _formatWeight(num value) => value.toString();

String _errorMessage(BuildContext context, Object error) =>
    localizedErrorMessage(
      context,
      error,
      fallback: context.l10n.inspectionLoadFailed,
    );
