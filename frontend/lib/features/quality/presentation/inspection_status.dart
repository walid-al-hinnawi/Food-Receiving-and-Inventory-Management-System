import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/async_state_widgets.dart';
import '../../../core/localization/localized_values.dart';
import '../../receipts/data/receipt.dart';
import '../../receipts/data/receipt_repository.dart';
import '../../../l10n/app_localizations_context.dart';

class InspectionStatusChip extends StatelessWidget {
  const InspectionStatusChip({required this.status, super.key});

  final String status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = switch (status) {
      'PASSED' => Colors.green,
      'FAILED' => theme.colorScheme.error,
      'CONDITIONAL' => Colors.orange.shade800,
      _ => theme.colorScheme.outline,
    };
    final icon = switch (status) {
      'PASSED' => Icons.check_circle_outline,
      'FAILED' => Icons.cancel_outlined,
      'CONDITIONAL' => Icons.pending_outlined,
      _ => Icons.hourglass_empty,
    };
    return Chip(
      avatar: Icon(icon, size: 18, color: color),
      label: Text(localizedInspectionStatus(context, status)),
      visualDensity: VisualDensity.compact,
      side: BorderSide(color: color.withValues(alpha: 0.35)),
      backgroundColor: color.withValues(alpha: 0.08),
    );
  }
}

Future<void> showAttachmentImage(
  BuildContext context,
  WidgetRef ref,
  ReceiptAttachment attachment,
) async {
  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(
        attachment.originalFilename,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      content: SizedBox(
        width: 720,
        height: 480,
        child: FutureBuilder(
          future: ref
              .read(receiptRepositoryProvider)
              .downloadAttachment(attachment.id),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return ErrorState(message: context.l10n.imageUnavailable);
            }
            return InteractiveViewer(
              child: Center(
                child: Image.memory(
                  snapshot.data!,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) =>
                      EmptyState(title: context.l10n.imageDisplayFailed),
                ),
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.close),
        ),
      ],
    ),
  );
}
