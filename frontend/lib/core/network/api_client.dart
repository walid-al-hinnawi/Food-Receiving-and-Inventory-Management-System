import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../errors/app_exception.dart';
import 'secure_token_store.dart';

final secureTokenStoreProvider = Provider<SecureTokenStore>(
  (ref) => SecureTokenStore(),
);

final sessionExpiryProvider = Provider<SessionExpirySignal>((ref) {
  final signal = SessionExpirySignal();
  ref.onDispose(signal.dispose);
  return signal;
});

final dioProvider = Provider<Dio>((ref) {
  final client = createApiClient(
    baseUrl: AppConfig.apiBaseUrl,
    tokenStore: ref.read(secureTokenStoreProvider),
    expirySignal: ref.read(sessionExpiryProvider),
  );
  ref.onDispose(client.close);
  return client.dio;
});

ApiClient createApiClient({
  required String baseUrl,
  required SecureTokenStore tokenStore,
  required SessionExpirySignal expirySignal,
  HttpClientAdapter? requestAdapter,
  HttpClientAdapter? refreshAdapter,
}) {
  final normalizedBaseUrl = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
  final options = BaseOptions(
    baseUrl: normalizedBaseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 30),
    sendTimeout: const Duration(seconds: 30),
    headers: const {'Accept': 'application/json'},
  );
  final dio = Dio(options);
  final refreshClient = Dio(options);
  if (requestAdapter != null) dio.httpClientAdapter = requestAdapter;
  if (refreshAdapter != null) refreshClient.httpClientAdapter = refreshAdapter;
  final interceptor = _AuthenticationInterceptor(
    dio: dio,
    refreshClient: refreshClient,
    tokenStore: tokenStore,
    expirySignal: expirySignal,
  );
  dio.interceptors.addAll([interceptor, _ApiErrorInterceptor()]);
  return ApiClient._(dio, refreshClient);
}

class ApiClient {
  const ApiClient._(this.dio, this._refreshClient);

  final Dio dio;
  final Dio _refreshClient;

  void close() {
    dio.close(force: true);
    _refreshClient.close(force: true);
  }
}

class SessionExpirySignal extends ChangeNotifier {
  int generation = 0;

  void expire() {
    generation++;
    notifyListeners();
  }

  void reset() {
    generation = 0;
  }
}

class _AuthenticationInterceptor extends Interceptor {
  _AuthenticationInterceptor({
    required Dio dio,
    required Dio refreshClient,
    required SecureTokenStore tokenStore,
    required SessionExpirySignal expirySignal,
  }) : _dio = dio,
       _refreshClient = refreshClient,
       _tokenStore = tokenStore,
       _expirySignal = expirySignal;

  static const _retriedKey = 'auth.retry';
  static const _excludedPaths = ['auth/login', 'auth/refresh', 'auth/logout'];

  final Dio _dio;
  final Dio _refreshClient;
  final SecureTokenStore _tokenStore;
  final SessionExpirySignal _expirySignal;
  Completer<String?>? _refreshCompleter;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final accessToken = await _tokenStore.readAccessToken();
    if (accessToken != null && accessToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final request = error.requestOptions;
    final path = request.path.replaceFirst(RegExp(r'^/+'), '');
    final canRefresh =
        error.response?.statusCode == 401 &&
        request.extra[_retriedKey] != true &&
        !_excludedPaths.any(path.endsWith);
    if (!canRefresh) {
      handler.next(error);
      return;
    }

    try {
      final accessToken = await _refreshAccessToken();
      if (accessToken == null) {
        handler.next(error);
        return;
      }

      request
        ..extra[_retriedKey] = true
        ..headers['Authorization'] = 'Bearer $accessToken';
      handler.resolve(await _dio.fetch<dynamic>(request));
    } on DioException catch (refreshError) {
      handler.next(refreshError);
    } catch (refreshError) {
      handler.next(error.copyWith(error: refreshError));
    }
  }

  Future<String?> _refreshAccessToken() async {
    final activeRefresh = _refreshCompleter;
    if (activeRefresh != null) return activeRefresh.future;

    final completer = Completer<String?>();
    _refreshCompleter = completer;
    try {
      final refreshToken = await _tokenStore.readRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        await _expireSession();
        completer.complete(null);
      } else {
        final response = await _refreshClient.post<Map<String, dynamic>>(
          'auth/refresh',
          data: {'refreshToken': refreshToken},
        );
        final body = response.data!;
        final accessToken = body['accessToken'] as String;
        final nextRefreshToken = body['refreshToken'] as String;
        await _tokenStore.saveTokens(
          accessToken: accessToken,
          refreshToken: nextRefreshToken,
        );
        completer.complete(accessToken);
      }
    } on DioException catch (error) {
      if (error.response?.statusCode == 401 ||
          error.response?.statusCode == 400) {
        await _expireSession();
        completer.complete(null);
      } else {
        completer.completeError(error);
      }
    } catch (error, stackTrace) {
      completer.completeError(error, stackTrace);
    } finally {
      _refreshCompleter = null;
    }
    return completer.future;
  }

  Future<void> _expireSession() async {
    await _tokenStore.clearTokens();
    _expirySignal.expire();
  }
}

class _ApiErrorInterceptor extends Interceptor {
  @override
  void onError(DioException error, ErrorInterceptorHandler handler) {
    handler.reject(error.copyWith(error: AppException.fromDio(error)));
  }
}
