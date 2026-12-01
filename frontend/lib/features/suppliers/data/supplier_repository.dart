import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/page_result.dart';
import '../../../core/network/api_client.dart';
import 'supplier.dart';

final supplierRepositoryProvider = Provider<SupplierRepository>(
  (ref) => SupplierRepository(ref.watch(dioProvider)),
);

final supplierPageProvider =
    FutureProvider.family<PageResult<Supplier>, SupplierQuery>(
      (ref, query) => ref.watch(supplierRepositoryProvider).search(query),
    );

final supplierProvider = FutureProvider.family<Supplier, String>(
  (ref, id) => ref.watch(supplierRepositoryProvider).get(id),
);

class SupplierQuery {
  const SupplierQuery({
    this.search = '',
    this.active,
    this.page = 0,
    this.size = 20,
  });

  final String search;
  final bool? active;
  final int page;
  final int size;

  SupplierQuery copyWith({
    String? search,
    Object? active = _notProvided,
    int? page,
  }) => SupplierQuery(
    search: search ?? this.search,
    active: identical(active, _notProvided) ? this.active : active as bool?,
    page: page ?? this.page,
    size: size,
  );

  @override
  bool operator ==(Object other) =>
      other is SupplierQuery &&
      other.search == search &&
      other.active == active &&
      other.page == page &&
      other.size == size;

  @override
  int get hashCode => Object.hash(search, active, page, size);
}

const _notProvided = Object();

class SupplierRepository {
  const SupplierRepository(this._dio);

  final Dio _dio;

  Future<PageResult<Supplier>> search(SupplierQuery query) async {
    final parameters = <String, dynamic>{
      'page': query.page,
      'size': query.size,
      'sort': 'name,asc',
    };
    if (query.search.trim().isNotEmpty) {
      parameters['search'] = query.search.trim();
    }
    if (query.active != null) parameters['active'] = query.active;
    final response = await _dio.get<Map<String, dynamic>>(
      'suppliers',
      queryParameters: parameters,
    );
    return PageResult.fromJson(response.data!, Supplier.fromJson);
  }

  Future<Supplier> get(String id) async {
    final response = await _dio.get<Map<String, dynamic>>('suppliers/$id');
    return Supplier.fromJson(response.data!);
  }

  Future<Supplier> create({
    required String name,
    required String phone,
    required String address,
    String? contactName,
    String? email,
    String? notes,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      'suppliers',
      data: {
        'name': name.trim(),
        'contactName': _nullable(contactName),
        'phone': phone.trim(),
        'address': address.trim(),
        'email': _nullable(email),
        'notes': _nullable(notes),
      },
    );
    return Supplier.fromJson(response.data!);
  }

  Future<Supplier> update({
    required String id,
    required String name,
    required String phone,
    required String address,
    String? contactName,
    String? email,
    String? notes,
  }) async {
    final response = await _dio.put<Map<String, dynamic>>(
      'suppliers/$id',
      data: {
        'name': name.trim(),
        'contactName': _nullable(contactName),
        'phone': phone.trim(),
        'address': address.trim(),
        'email': _nullable(email),
        'notes': _nullable(notes),
      },
    );
    return Supplier.fromJson(response.data!);
  }

  Future<Supplier> setActive(String id, bool active) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      'suppliers/$id/status',
      data: {'active': active},
    );
    return Supplier.fromJson(response.data!);
  }

  String? _nullable(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
