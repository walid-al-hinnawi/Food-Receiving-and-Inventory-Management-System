import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/config/app_config.dart';

void main() {
  test('defaults to the local versioned API base URL', () {
    expect(AppConfig.apiBaseUrl, 'http://localhost:8080/api/v1/');
  });
}
