import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';

final inventoryRepositoryProvider = Provider<InventoryRepository>(
  (ref) => InventoryRepository(ref.watch(dioProvider)),
);

final inventorySnapshotProvider = FutureProvider<InventorySnapshot>(
  (ref) => ref.watch(inventoryRepositoryProvider).load(),
);

class InventorySnapshot {
  const InventorySnapshot({
    required this.warehouses,
    required this.balances,
    required this.movements,
    required this.products,
  });

  final List<InventoryWarehouse> warehouses;
  final List<InventoryBalance> balances;
  final List<InventoryMovement> movements;
  final List<InventoryProduct> products;
}

class InventoryWarehouse {
  const InventoryWarehouse({
    required this.id,
    required this.name,
    required this.active,
    required this.isDefault,
  });

  final String id;
  final String name;
  final bool active;
  final bool isDefault;

  factory InventoryWarehouse.fromJson(Map<String, dynamic> json) =>
      InventoryWarehouse(
        id: json['id'] as String,
        name: json['name'] as String,
        active: json['active'] as bool,
        isDefault: json['defaultWarehouse'] as bool,
      );
}

class InventoryProduct {
  const InventoryProduct({
    required this.id,
    required this.code,
    required this.name,
    required this.unit,
  });

  final String id;
  final String code;
  final String name;
  final String unit;

  factory InventoryProduct.fromJson(Map<String, dynamic> json) =>
      InventoryProduct(
        id: json['id'] as String,
        code: json['code'] as String,
        name: json['name'] as String,
        unit: json['defaultMeasurementUnit'] as String,
      );
}

class InventoryBalance {
  const InventoryBalance({
    required this.warehouseId,
    required this.productId,
    required this.productCode,
    required this.productName,
    required this.unit,
    required this.onHand,
  });

  final String warehouseId;
  final String productId;
  final String productCode;
  final String productName;
  final String unit;
  final num onHand;

  factory InventoryBalance.fromJson(Map<String, dynamic> json) =>
      InventoryBalance(
        warehouseId: json['warehouseId'] as String,
        productId: json['productId'] as String,
        productCode: json['productCode'] as String,
        productName: json['productName'] as String,
        unit: json['unit'] as String,
        onHand: json['onHand'] as num,
      );
}

class InventoryMovement {
  const InventoryMovement({
    required this.id,
    required this.type,
    required this.productName,
    required this.unit,
    required this.quantity,
    required this.warehouseId,
    required this.warehouseName,
    required this.counterpartyWarehouseName,
    required this.reason,
    required this.createdAt,
  });

  final String id;
  final String type;
  final String productName;
  final String unit;
  final num quantity;
  final String warehouseId;
  final String warehouseName;
  final String? counterpartyWarehouseName;
  final String? reason;
  final DateTime createdAt;

  factory InventoryMovement.fromJson(Map<String, dynamic> json) =>
      InventoryMovement(
        id: json['id'] as String,
        type: json['type'] as String,
        productName: json['productName'] as String,
        unit: json['unit'] as String,
        quantity: json['quantity'] as num,
        warehouseId: json['warehouseId'] as String,
        warehouseName: json['warehouseName'] as String,
        counterpartyWarehouseName: json['counterpartyWarehouseName'] as String?,
        reason: json['reason'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
      );
}

class InventoryRepository {
  const InventoryRepository(this._dio);

  final Dio _dio;

  Future<InventorySnapshot> load() async {
    final responses = await Future.wait([
      _dio.get<List<dynamic>>('warehouses'),
      _dio.get<List<dynamic>>('inventory/balances'),
      _dio.get<List<dynamic>>('inventory/movements'),
      _dio.get<Map<String, dynamic>>(
        'products',
        queryParameters: {'active': true, 'size': 100, 'sort': 'name,asc'},
      ),
    ]);
    final warehouses = _list(responses[0].data)
        .map((item) => InventoryWarehouse.fromJson(_map(item)))
        .where((warehouse) => warehouse.active)
        .toList();
    final balances = _list(
      responses[1].data,
    ).map((item) => InventoryBalance.fromJson(_map(item))).toList();
    final movements = _list(
      responses[2].data,
    ).map((item) => InventoryMovement.fromJson(_map(item))).toList();
    final products = _list(
      _map(responses[3].data)['content'],
    ).map((item) => InventoryProduct.fromJson(_map(item))).toList();
    return InventorySnapshot(
      warehouses: warehouses,
      balances: balances,
      movements: movements,
      products: products,
    );
  }

  Future<void> createWarehouse(String name) async {
    await _dio.post<void>('warehouses', data: {'name': name.trim()});
  }

  Future<void> issue({
    required String warehouseId,
    required String productId,
    required String quantity,
    required String reason,
  }) async {
    await _dio.post<void>(
      'inventory/issues',
      data: {
        'warehouseId': warehouseId,
        'productId': productId,
        'quantity': quantity,
        'reason': _nullable(reason),
      },
    );
  }

  Future<void> adjust({
    required String warehouseId,
    required String productId,
    required String quantity,
    required String reason,
    required bool increase,
  }) async {
    await _dio.post<void>(
      'inventory/adjustments',
      data: {
        'warehouseId': warehouseId,
        'productId': productId,
        'quantity': quantity,
        'direction': increase ? 'INCREASE' : 'DECREASE',
        'reason': reason.trim(),
      },
    );
  }

  Future<void> transfer({
    required String sourceWarehouseId,
    required String targetWarehouseId,
    required String productId,
    required String quantity,
    required String reason,
  }) async {
    await _dio.post<void>(
      'inventory/transfers',
      data: {
        'sourceWarehouseId': sourceWarehouseId,
        'targetWarehouseId': targetWarehouseId,
        'productId': productId,
        'quantity': quantity,
        'reason': _nullable(reason),
      },
    );
  }

  Map<String, dynamic> _map(Object? value) =>
      Map<String, dynamic>.from(value! as Map);

  List<dynamic> _list(Object? value) => value as List<dynamic>? ?? const [];

  String? _nullable(String value) => value.trim().isEmpty ? null : value.trim();
}
