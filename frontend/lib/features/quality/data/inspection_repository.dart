import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/page_result.dart';
import '../../../core/network/api_client.dart';
import 'inspection.dart';

final inspectionRepositoryProvider = Provider<InspectionRepository>(
  (ref) => InspectionRepository(ref.watch(dioProvider)),
);

final pendingInspectionsProvider =
    FutureProvider.family<PageResult<PendingInspection>, int>(
      (ref, page) =>
          ref.watch(inspectionRepositoryProvider).pending(page: page),
    );

final inspectionHistoryProvider =
    FutureProvider.family<List<QualityInspection>, String>(
      (ref, itemId) => ref.watch(inspectionRepositoryProvider).history(itemId),
    );

class InspectionRepository {
  const InspectionRepository(this._dio);

  final Dio _dio;

  Future<PageResult<PendingInspection>> pending({
    int page = 0,
    int size = 20,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      'inspections/pending',
      queryParameters: {'page': page, 'size': size, 'sort': 'createdAt,asc'},
    );
    return PageResult.fromJson(response.data!, PendingInspection.fromJson);
  }

  Future<List<QualityInspection>> history(String itemId) async {
    final response = await _dio.get<List<dynamic>>(
      'receipt-items/$itemId/inspections',
    );
    return response.data!
        .cast<Map<String, dynamic>>()
        .map(QualityInspection.fromJson)
        .toList(growable: false);
  }

  Future<QualityInspection> record(String itemId, InspectionInput input) async {
    final response = await _dio.post<Map<String, dynamic>>(
      'receipt-items/$itemId/inspections',
      data: {
        'quantityVerification': input.quantityVerification,
        'qualityVerification': input.qualityVerification,
        'notes': _nullable(input.notes),
      },
    );
    return QualityInspection.fromJson(response.data!);
  }

  String? _nullable(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
