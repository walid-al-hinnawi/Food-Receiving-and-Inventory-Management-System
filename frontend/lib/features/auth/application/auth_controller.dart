import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../data/auth_repository.dart';
import '../data/auth_session.dart';

final authControllerProvider =
    AsyncNotifierProvider<AuthController, AuthSession?>(AuthController.new);

class AuthController extends AsyncNotifier<AuthSession?> {
  @override
  Future<AuthSession?> build() async {
    final expirySignal = ref.read(sessionExpiryProvider);
    void onSessionExpired() {
      state = const AsyncData(null);
    }

    expirySignal.addListener(onSessionExpired);
    ref.onDispose(() => expirySignal.removeListener(onSessionExpired));

    final tokenStore = ref.read(secureTokenStoreProvider);
    final accessToken = await tokenStore.readAccessToken();
    final refreshToken = await tokenStore.readRefreshToken();
    if (accessToken == null || refreshToken == null) {
      if (accessToken != null || refreshToken != null) {
        await tokenStore.clearTokens();
      }
      return null;
    }

    try {
      final user = await ref.read(authRepositoryProvider).currentUser();
      return AuthSession(
        accessToken: accessToken,
        refreshToken: refreshToken,
        expiresIn: 0,
        user: user,
      );
    } catch (error) {
      if (AppException.fromObject(error)?.kind == AppErrorKind.unauthorized) {
        await tokenStore.clearTokens();
        return null;
      }
      rethrow;
    }
  }

  Future<void> signIn(String username, String password) async {
    try {
      final session = await ref
          .read(authRepositoryProvider)
          .login(username, password);
      ref.read(sessionExpiryProvider).reset();
      state = AsyncData(session);
    } catch (_) {
      state = const AsyncData(null);
      rethrow;
    }
  }

  Future<void> signOut() async {
    ref.read(sessionExpiryProvider).reset();
    try {
      await ref.read(authRepositoryProvider).logout();
    } catch (_) {
      state = const AsyncData(null);
      rethrow;
    }
    state = const AsyncData(null);
  }

  Future<void> handleSessionExpired() async {
    await ref.read(secureTokenStoreProvider).clearTokens();
    state = const AsyncData(null);
  }

  Future<void> reloadCurrentUser() async {
    final current = state.valueOrNull;
    if (current == null) return;
    final user = await ref.read(authRepositoryProvider).currentUser();
    state = AsyncData(
      AuthSession(
        accessToken: current.accessToken,
        refreshToken: current.refreshToken,
        expiresIn: current.expiresIn,
        user: user,
      ),
    );
  }
}
