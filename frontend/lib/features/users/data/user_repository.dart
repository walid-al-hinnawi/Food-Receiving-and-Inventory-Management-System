import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import 'user_account.dart';

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => UserRepository(ref.watch(dioProvider)),
);

final usersProvider = FutureProvider<List<UserAccount>>(
  (ref) => ref.watch(userRepositoryProvider).listUsers(),
);

final userProvider = FutureProvider.family<UserAccount, String>(
  (ref, id) => ref.watch(userRepositoryProvider).getUser(id),
);

const availableRoles = ['ADMIN', 'RECEIVER', 'QUALITY_INSPECTOR', 'VIEWER'];

class UserRepository {
  const UserRepository(this._dio);

  final Dio _dio;

  Future<List<UserAccount>> listUsers() async {
    final response = await _dio.get<List<dynamic>>('users');
    return response.data!
        .cast<Map<String, dynamic>>()
        .map(UserAccount.fromJson)
        .toList(growable: false);
  }

  Future<UserAccount> getUser(String id) async {
    final response = await _dio.get<Map<String, dynamic>>('users/$id');
    return UserAccount.fromJson(response.data!);
  }

  Future<UserAccount> createUser({
    required String username,
    required String displayName,
    required String password,
    required Set<String> roles,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      'users',
      data: {
        'username': username.trim(),
        'displayName': displayName.trim(),
        'password': password,
        'roles': roles.toList(),
      },
    );
    return UserAccount.fromJson(response.data!);
  }

  Future<UserAccount> updateUser({
    required String id,
    required String displayName,
    required Set<String> roles,
  }) async {
    final response = await _dio.put<Map<String, dynamic>>(
      'users/$id',
      data: {'displayName': displayName.trim(), 'roles': roles.toList()},
    );
    return UserAccount.fromJson(response.data!);
  }

  Future<UserAccount> setActive(String id, bool active) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      'users/$id/activation',
      data: {'active': active},
    );
    return UserAccount.fromJson(response.data!);
  }
}
