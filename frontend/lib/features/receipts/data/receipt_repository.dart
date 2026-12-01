import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/page_result.dart';
import '../../../core/network/api_client.dart';
import 'receipt.dart';

final receiptRepositoryProvider = Provider<ReceiptRepository>(
  (ref) => ReceiptRepository(ref.watch(dioProvider)),
);

final receiptPageProvider =
    FutureProvider.family<PageResult<ReceiptSummary>, ReceiptQuery>(
      (ref, query) => ref.watch(receiptRepositoryProvider).search(query),
    );

final receiptProvider = FutureProvider.family<Receipt, String>(
  (ref, id) => ref.watch(receiptRepositoryProvider).get(id),
);

final receiptAttachmentsProvider =
    FutureProvider.family<List<ReceiptAttachment>, String>(
      (ref, itemId) => ref.watch(receiptRepositoryProvider).attachments(itemId),
    );

final receiptAuditProvider =
    FutureProvider.family<PageResult<ReceiptAuditEntry>, String>(
      (ref, receiptId) =>
          ref.watch(receiptRepositoryProvider).auditHistory(receiptId),
    );

class ReceiptQuery {
  const ReceiptQuery({
    this.receiptNumber = '',
    this.from,
    this.to,
    this.month,
    this.supplierId,
    this.status,
    this.page = 0,
    this.size = 20,
  });

  final String receiptNumber;
  final String? from;
  final String? to;
  final String? month;
  final String? supplierId;
  final String? status;
  final int page;
  final int size;

  ReceiptQuery copyWith({
    String? receiptNumber,
    Object? from = _notProvided,
    Object? to = _notProvided,
    Object? month = _notProvided,
    Object? supplierId = _notProvided,
    Object? status = _notProvided,
    int? page,
  }) => ReceiptQuery(
    receiptNumber: receiptNumber ?? this.receiptNumber,
    from: identical(from, _notProvided) ? this.from : from as String?,
    to: identical(to, _notProvided) ? this.to : to as String?,
    month: identical(month, _notProvided) ? this.month : month as String?,
    supplierId: identical(supplierId, _notProvided)
        ? this.supplierId
        : supplierId as String?,
    status: identical(status, _notProvided) ? this.status : status as String?,
    page: page ?? this.page,
    size: size,
  );

  @override
  bool operator ==(Object other) =>
      other is ReceiptQuery &&
      other.receiptNumber == receiptNumber &&
      other.from == from &&
      other.to == to &&
      other.month == month &&
      other.supplierId == supplierId &&
      other.status == status &&
      other.page == page &&
      other.size == size;

  @override
  int get hashCode => Object.hash(
    receiptNumber,
    from,
    to,
    month,
    supplierId,
    status,
    page,
    size,
  );
}

const _notProvided = Object();

class ReceiptRepository {
  const ReceiptRepository(this._dio);

  final Dio _dio;

  Future<PageResult<ReceiptSummary>> search(ReceiptQuery query) async {
    final parameters = <String, dynamic>{
      'page': query.page,
      'size': query.size,
      'sort': 'receivedAt,desc',
    };
    if (query.receiptNumber.trim().isNotEmpty) {
      parameters['receiptNumber'] = query.receiptNumber.trim();
    }
    if (query.from != null) parameters['from'] = query.from;
    if (query.to != null) parameters['to'] = query.to;
    if (query.month != null) parameters['month'] = query.month;
    if (query.supplierId != null) parameters['supplierId'] = query.supplierId;
    if (query.status != null) parameters['status'] = query.status;
    final response = await _dio.get<Map<String, dynamic>>(
      'receipts',
      queryParameters: parameters,
    );
    return PageResult.fromJson(response.data!, ReceiptSummary.fromJson);
  }

  Future<Receipt> get(String id) async {
    final response = await _dio.get<Map<String, dynamic>>('receipts/$id');
    return Receipt.fromJson(response.data!);
  }

  Future<Receipt> create({
    required DateTime receivingDate,
    required String? supplierId,
    required String? notes,
    required List<ReceiptItemInput> items,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      'receipts',
      data: {
        'receivingDate': _dateOnly(receivingDate),
        'supplierId': supplierId,
        'notes': _nullable(notes),
        'items': items
            .map(
              (item) => {
                'productId': item.productId,
                'weight': num.parse(item.weight),
                'measurementUnit': item.measurementUnit,
                'notes': _nullable(item.notes),
              },
            )
            .toList(growable: false),
      },
    );
    return Receipt.fromJson(response.data!);
  }

  Future<Receipt> submit(String id) async {
    final response = await _dio.post<Map<String, dynamic>>(
      'receipts/$id/submit',
    );
    return Receipt.fromJson(response.data!);
  }

  Future<List<ReceiptAttachment>> attachments(String itemId) async {
    final response = await _dio.get<List<dynamic>>(
      'receipt-items/$itemId/attachments',
    );
    return response.data!
        .cast<Map<String, dynamic>>()
        .map(ReceiptAttachment.fromJson)
        .toList(growable: false);
  }

  Future<Uint8List> downloadAttachment(String attachmentId) async {
    final response = await _dio.get<List<int>>(
      'attachments/$attachmentId',
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(response.data!);
  }

  Future<ReceiptAttachment> uploadAttachment({
    required String itemId,
    required String filename,
    required String contentType,
    required Uint8List bytes,
    required void Function(int sent, int total) onSendProgress,
  }) async {
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(
        bytes,
        filename: filename,
        contentType: DioMediaType.parse(contentType),
      ),
    });
    final response = await _dio.post<Map<String, dynamic>>(
      'receipt-items/$itemId/attachments',
      data: form,
      onSendProgress: onSendProgress,
    );
    return ReceiptAttachment.fromJson(response.data!);
  }

  Future<void> deleteAttachment(String attachmentId) async {
    await _dio.delete<void>('attachments/$attachmentId');
  }

  Future<PageResult<ReceiptAuditEntry>> auditHistory(String receiptId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      'audit-logs',
      queryParameters: {
        'entityType': 'GoodsReceipt',
        'entityId': receiptId,
        'page': 0,
        'size': 100,
        'sort': 'createdAt,desc',
      },
    );
    return PageResult.fromJson(response.data!, ReceiptAuditEntry.fromJson);
  }

  String _dateOnly(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';

  String? _nullable(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}

class ReceiptItemInput {
  const ReceiptItemInput({
    required this.productId,
    required this.weight,
    required this.measurementUnit,
    required this.notes,
  });

  final String productId;
  final String weight;
  final String measurementUnit;
  final String notes;
}
