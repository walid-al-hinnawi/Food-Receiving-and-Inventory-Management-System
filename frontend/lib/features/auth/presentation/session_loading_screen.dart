import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/async_state_widgets.dart';
import '../../../core/widgets/brand_lockup.dart';
import '../application/auth_controller.dart';
import '../../../l10n/app_localizations_context.dart';

class SessionLoadingScreen extends ConsumerWidget {
  const SessionLoadingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(20),
              child: BrandLockup(logoHeight: 44),
            ),
            Expanded(
              child: Center(
                child: authState.when(
                  loading: () =>
                      LoadingState(message: context.l10n.restoringSession),
                  error: (error, stackTrace) => ErrorState(
                    message: context.l10n.sessionRestoreFailed,
                    onRetry: () => ref.invalidate(authControllerProvider),
                  ),
                  data: (_) =>
                      LoadingState(message: context.l10n.openingWorkspace),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
