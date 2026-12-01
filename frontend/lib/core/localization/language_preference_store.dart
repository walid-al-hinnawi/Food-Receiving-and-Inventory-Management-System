import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LanguagePreferenceStore {
  LanguagePreferenceStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _languageKey = 'app.language';

  final FlutterSecureStorage _storage;

  Future<String?> readLanguageCode() => _storage.read(key: _languageKey);

  Future<void> saveLanguageCode(String languageCode) =>
      _storage.write(key: _languageKey, value: languageCode);
}
