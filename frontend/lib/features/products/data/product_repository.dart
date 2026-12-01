import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/page_result.dart';
import '../../../core/network/api_client.dart';
import 'product.dart';

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => ProductRepository(ref.watch(dioProvider)),
);

final productPageProvider =
    FutureProvider.family<PageResult<Product>, ProductQuery>(
      (ref, query) => ref.watch(productRepositoryProvider).search(query),
    );

final productProvider = FutureProvider.family<Product, String>(
  (ref, id) => ref.watch(productRepositoryProvider).get(id),
);

class ProductQuery {
  const ProductQuery({
    this.name = '',
    this.code = '',
    this.active,
    this.page = 0,
    this.size = 20,
  });

  final String name;
  final String code;
  final bool? active;
  final int page;
  final int size;

  ProductQuery copyWith({
    String? name,
    String? code,
    Object? active = _notProvided,
    int? page,
    int? size,
  }) => ProductQuery(
    name: name ?? this.name,
    code: code ?? this.code,
    active: identical(active, _notProvided) ? this.active : active as bool?,
    page: page ?? this.page,
    size: size ?? this.size,
  );

  @override
  bool operator ==(Object other) =>
      other is ProductQuery &&
      other.name == name &&
      other.code == code &&
      other.active == active &&
      other.page == page &&
      other.size == size;

  @override
  int get hashCode => Object.hash(name, code, active, page, size);
}

const _notProvided = Object();

class ProductRepository {
  const ProductRepository(this._dio);

  final Dio _dio;

  Future<PageResult<Product>> search(ProductQuery query) async {
    final parameters = <String, dynamic>{
      'page': query.page,
      'size': query.size,
      'sort': 'name,asc',
    };
    if (query.name.trim().isNotEmpty) parameters['name'] = query.name.trim();
    if (query.code.trim().isNotEmpty) parameters['code'] = query.code.trim();
    if (query.active != null) parameters['active'] = query.active;
    final response = await _dio.get<Map<String, dynamic>>(
      'products',
      queryParameters: parameters,
    );
    return PageResult.fromJson(response.data!, Product.fromJson);
  }

  Future<Product> get(String id) async {
    final response = await _dio.get<Map<String, dynamic>>('products/$id');
    return Product.fromJson(response.data!);
  }

  Future<Product> create({
    required String code,
    required String name,
    required String unit,
    String? category,
    String? description,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      'products',
      data: {
        'code': code.trim(),
        'name': name.trim(),
        'defaultMeasurementUnit': unit,
        'category': _nullable(category),
        'description': _nullable(description),
      },
    );
    return Product.fromJson(response.data!);
  }

  Future<Product> update({
    required String id,
    required String code,
    required String name,
    required String unit,
    String? category,
    String? description,
  }) async {
    final response = await _dio.put<Map<String, dynamic>>(
      'products/$id',
      data: {
        'code': code.trim(),
        'name': name.trim(),
        'defaultMeasurementUnit': unit,
        'category': _nullable(category),
        'description': _nullable(description),
      },
    );
    return Product.fromJson(response.data!);
  }

  Future<Product> setActive(String id, bool active) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      'products/$id/status',
      data: {'active': active},
    );
    return Product.fromJson(response.data!);
  }

  String? _nullable(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
