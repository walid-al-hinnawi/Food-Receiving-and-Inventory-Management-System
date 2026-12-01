import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/locale_controller.dart';
import '../../../l10n/app_localizations_context.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localeState = ref.watch(localeProvider);
    final selectedLanguage = localeState.valueOrNull?.languageCode ?? 'en';

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          context.l10n.settings,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.l10n.settingsLanguage,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedLanguage,
                  decoration: InputDecoration(
                    labelText: context.l10n.settingsLanguage,
                  ),
                  items: [
                    DropdownMenuItem(
                      value: 'en',
                      child: Text(context.l10n.english),
                    ),
                    DropdownMenuItem(
                      value: 'ar',
                      child: Text(context.l10n.arabic),
                    ),
                  ],
                  onChanged: localeState.isLoading
                      ? null
                      : (languageCode) async {
                          if (languageCode == null) return;
                          try {
                            await ref
                                .read(localeProvider.notifier)
                                .setLocale(Locale(languageCode));
                          } on PlatformException {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(context.l10n.languageSaveFailed),
                              ),
                            );
                          }
                        },
                ),
                if (localeState.hasError) ...[
                  const SizedBox(height: 12),
                  Text(
                    context.l10n.languageSaveFailed,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
