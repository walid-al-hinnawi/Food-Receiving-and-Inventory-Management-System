import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/secure_token_store.dart';
import 'auth_session.dart';
import 'auth_user.dart';

abstract interface class AuthRepository {
  Future<AuthSession> login(String username, String password);
  Future<AuthUser> currentUser();
  Future<void> logout();
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => ApiAuthRepository(
    ref.watch(dioProvider),
    ref.watch(secureTokenStoreProvider),
  ),
);

class ApiAuthRepository implements AuthRepository {
  const ApiAuthRepository(this._dio, this._tokenStore);

  final Dio _dio;
  final SecureTokenStore _tokenStore;

  @override
  Future<AuthSession> login(String username, String password) async {
    final response = await _dio.post<Map<String, dynamic>>(
      'auth/login',
      data: {'username': username.trim(), 'password': password},
    );
    final session = AuthSession.fromJson(response.data!);
    await _tokenStore.saveTokens(
      accessToken: session.accessToken,
      refreshToken: session.refreshToken,
    );
    return session;
  }

  @override
  Future<AuthUser> currentUser() async {
    final response = await _dio.get<Map<String, dynamic>>('auth/me');
    return AuthUser.fromJson(response.data!);
  }

  @override
  Future<void> logout() async {
    final refreshToken = await _tokenStore.readRefreshToken();
    try {
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await _dio.post<void>(
          'auth/logout',
          data: {'refreshToken': refreshToken},
        );
      }
    } finally {
      await _tokenStore.clearTokens();
    }
  }
}
