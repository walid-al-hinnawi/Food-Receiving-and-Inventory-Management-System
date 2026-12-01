import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router.dart';
import '../core/localization/locale_controller.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/application/auth_controller.dart';
import '../l10n/generated/app_localizations.dart';

class FoodInventoryApp extends ConsumerWidget {
  const FoodInventoryApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider).valueOrNull ?? const Locale('en');
    final isArabic = locale.languageCode == 'ar';
    ref.watch(authControllerProvider);

    return MaterialApp.router(
      title: 'SOL & SMOKER',
      debugShowCheckedModeBanner: false,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light.copyWith(
        textTheme: isArabic
            ? AppTheme.light.textTheme.apply(fontFamily: 'NotoSansArabic')
            : AppTheme.light.textTheme,
        primaryTextTheme: isArabic
            ? AppTheme.light.primaryTextTheme.apply(
                fontFamily: 'NotoSansArabic',
              )
            : AppTheme.light.primaryTextTheme,
      ),
      darkTheme: AppTheme.dark.copyWith(
        textTheme: isArabic
            ? AppTheme.dark.textTheme.apply(fontFamily: 'NotoSansArabic')
            : AppTheme.dark.textTheme,
        primaryTextTheme: isArabic
            ? AppTheme.dark.primaryTextTheme.apply(
                fontFamily: 'NotoSansArabic',
              )
            : AppTheme.dark.primaryTextTheme,
      ),
      themeMode: themeMode,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
