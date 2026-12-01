import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'language_preference_store.dart';

final languagePreferenceStoreProvider = Provider<LanguagePreferenceStore>(
  (ref) => LanguagePreferenceStore(),
);

final localeProvider = AsyncNotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);

class LocaleController extends AsyncNotifier<Locale> {
  @override
  Future<Locale> build() async {
    final languageCode = await ref
        .read(languagePreferenceStoreProvider)
        .readLanguageCode();
    return languageCode == 'ar' ? const Locale('ar') : const Locale('en');
  }

  Future<void> setLocale(Locale locale) async {
    if (locale.languageCode != 'en' && locale.languageCode != 'ar') {
      throw ArgumentError.value(locale, 'locale', 'Unsupported language');
    }

    await ref
        .read(languagePreferenceStoreProvider)
        .saveLanguageCode(locale.languageCode);
    state = AsyncData(locale);
  }
}
