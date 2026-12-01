import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations_context.dart';

String localizedReceiptStatus(BuildContext context, String status) =>
    Localizations.localeOf(context).languageCode == 'en'
    ? status.replaceAll('_', ' ')
    : switch (status) {
        'DRAFT' => context.l10n.draft,
        'PENDING_INSPECTION' => context.l10n.pendingInspection,
        'APPROVED' => context.l10n.approved,
        'REJECTED' => context.l10n.rejected,
        'CANCELLED' => context.l10n.cancelled,
        _ => status.replaceAll('_', ' '),
      };

String localizedInspectionStatus(BuildContext context, String status) =>
    Localizations.localeOf(context).languageCode == 'en'
    ? status.replaceAll('_', ' ')
    : switch (status) {
        'PASSED' => context.l10n.passed,
        'FAILED' => context.l10n.failed,
        'CONDITIONAL' => context.l10n.conditional,
        'PENDING' => context.l10n.pending,
        _ => status.replaceAll('_', ' '),
      };

String localizedUserRole(BuildContext context, String role) =>
    Localizations.localeOf(context).languageCode == 'en'
    ? role
    : switch (role) {
        'ADMIN' => context.l10n.administrator,
        'RECEIVER' => context.l10n.receiver,
        'QUALITY_INSPECTOR' => context.l10n.qualityInspector,
        'VIEWER' => context.l10n.viewer,
        _ => role.replaceAll('_', ' '),
      };

String localizedVerificationValue(BuildContext context, String value) =>
    Localizations.localeOf(context).languageCode == 'en'
    ? value.replaceAll('_', ' ').toLowerCase()
    : switch (value) {
        'CORRECT' => context.l10n.quantityCorrect,
        'INCORRECT' => context.l10n.quantityIncorrect,
        'ACCEPTABLE' => context.l10n.qualityAcceptable,
        'UNACCEPTABLE' => context.l10n.qualityUnacceptable,
        'REQUIRES_REVIEW' => context.l10n.requiresReview,
        _ => value.replaceAll('_', ' '),
      };
