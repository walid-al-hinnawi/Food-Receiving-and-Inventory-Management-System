import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/network/api_client.dart';
import 'package:frontend/core/network/secure_token_store.dart';

void main() {
  test(
    'refreshes an expired access token and retries the original request',
    () async {
      final tokenStore = _MemoryTokenStore();
      final signal = SessionExpirySignal();
      final apiAdapter = _TestAdapter((options) {
        if (options.path == 'protected') {
          if (options.headers['Authorization'] == 'Bearer new-access') {
            return _jsonResponse(200, '{"ok":true}');
          }
          return _jsonResponse(401, '{"message":"expired"}');
        }
        throw StateError('Unexpected API request: ${options.path}');
      });
      final refreshAdapter = _TestAdapter((options) {
        expect(options.path, 'auth/refresh');
        return _jsonResponse(
          200,
          '{"accessToken":"new-access","refreshToken":"new-refresh"}',
        );
      });
      final api = createApiClient(
        baseUrl: 'https://example.test/api/v1/',
        tokenStore: tokenStore,
        expirySignal: signal,
        requestAdapter: apiAdapter,
        refreshAdapter: refreshAdapter,
      );
      addTearDown(() {
        api.close();
        signal.dispose();
      });

      final response = await api.dio.get<Map<String, dynamic>>('protected');

      expect(response.data?['ok'], isTrue);
      expect(apiAdapter.requests, 2);
      expect(refreshAdapter.requests, 1);
      expect(tokenStore.accessToken, 'new-access');
      expect(tokenStore.refreshToken, 'new-refresh');
    },
  );

  test(
    'invalid refresh token clears local credentials and expires session',
    () async {
      final tokenStore = _MemoryTokenStore();
      final signal = SessionExpirySignal();
      var expiryEvents = 0;
      signal.addListener(() => expiryEvents++);
      final api = createApiClient(
        baseUrl: 'https://example.test/api/v1/',
        tokenStore: tokenStore,
        expirySignal: signal,
        requestAdapter: _TestAdapter(
          (options) => _jsonResponse(401, '{"message":"expired"}'),
        ),
        refreshAdapter: _TestAdapter(
          (options) => _jsonResponse(401, '{"message":"invalid refresh"}'),
        ),
      );
      addTearDown(() {
        api.close();
        signal.dispose();
      });

      await expectLater(
        api.dio.get<void>('protected'),
        throwsA(isA<DioException>()),
      );

      expect(tokenStore.accessToken, isNull);
      expect(tokenStore.refreshToken, isNull);
      expect(expiryEvents, 1);
    },
  );
}

ResponseBody _jsonResponse(int statusCode, String body) =>
    ResponseBody.fromString(
      body,
      statusCode,
      headers: {
        Headers.contentTypeHeader: ['application/json; charset=utf-8'],
      },
    );

class _MemoryTokenStore extends SecureTokenStore {
  _MemoryTokenStore()
    : accessToken = 'old-access',
      refreshToken = 'old-refresh',
      super();

  String? accessToken;
  String? refreshToken;

  @override
  Future<String?> readAccessToken() async => accessToken;

  @override
  Future<String?> readRefreshToken() async => refreshToken;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
  }

  @override
  Future<void> clearTokens() async {
    accessToken = null;
    refreshToken = null;
  }
}

class _TestAdapter implements HttpClientAdapter {
  _TestAdapter(this.respond);

  final ResponseBody Function(RequestOptions) respond;
  int requests = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests++;
    return respond(options);
  }

  @override
  void close({bool force = false}) {}
}
