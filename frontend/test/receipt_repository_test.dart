import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/receipts/data/receipt_repository.dart';

void main() {
  test('receipt search sends the supported filters and paging', () async {
    RequestOptions? request;
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1/'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          request = options;
          handler.resolve(
            Response(
              requestOptions: options,
              data: _page({
                'id': 'receipt-id',
                'receiptNumber': 'GR-2026-000001',
                'receivingDate': '2026-11-04',
                'supplierId': 'supplier-id',
                'supplierName': 'Market Farm',
                'employeeId': 'employee-id',
                'employeeName': 'Receiver One',
                'status': 'DRAFT',
                'itemCount': 2,
              }),
            ),
          );
        },
      ),
    );

    final result = await ReceiptRepository(dio).search(
      const ReceiptQuery(
        receiptNumber: 'GR-2026',
        from: '2026-11-01',
        to: '2026-11-30',
        month: '2026-11',
        supplierId: 'supplier-id',
        status: 'DRAFT',
        page: 1,
        size: 5,
      ),
    );

    expect(request?.queryParameters['receiptNumber'], 'GR-2026');
    expect(request?.queryParameters['from'], '2026-11-01');
    expect(request?.queryParameters['to'], '2026-11-30');
    expect(request?.queryParameters['month'], '2026-11');
    expect(request?.queryParameters['supplierId'], 'supplier-id');
    expect(request?.queryParameters['status'], 'DRAFT');
    expect(request?.queryParameters['page'], 1);
    expect(request?.queryParameters['size'], 5);
    expect(request?.queryParameters['sort'], 'receivedAt,desc');
    expect(result.content.single.receiptNumber, 'GR-2026-000001');
    expect(result.content.single.itemCount, 2);
    dio.close(force: true);
  });

  test(
    'create serializes independent decimal weights, units, and notes',
    () async {
      RequestOptions? request;
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1/'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            request = options;
            handler.resolve(
              Response(
                requestOptions: options,
                data: _receipt({
                  'id': 'receipt-id',
                  'receiptNumber': 'GR-2026-000001',
                  'receivingDate': '2026-11-04',
                  'supplierId': 'supplier-id',
                  'supplierName': 'Market Farm',
                  'employeeId': 'employee-id',
                  'employeeName': 'Receiver One',
                  'status': 'DRAFT',
                  'notes': null,
                  'items': [
                    {
                      'id': 'item-1',
                      'productId': 'product-1',
                      'productCode': 'APL',
                      'productName': 'Apple',
                      'weight': 12.5,
                      'measurementUnit': 'KG',
                      'notes': 'First scale',
                      'inspectionStatus': 'PENDING',
                    },
                    {
                      'id': 'item-2',
                      'productId': 'product-2',
                      'productCode': 'OIL',
                      'productName': 'Oil',
                      'weight': 3.25,
                      'measurementUnit': 'LITER',
                      'notes': null,
                      'inspectionStatus': 'PENDING',
                    },
                  ],
                }),
              ),
            );
          },
        ),
      );

      final receipt = await ReceiptRepository(dio).create(
        receivingDate: DateTime(2026, 11, 4),
        supplierId: 'supplier-id',
        notes: 'Morning delivery',
        items: const [
          ReceiptItemInput(
            productId: 'product-1',
            weight: '12.500',
            measurementUnit: 'KG',
            notes: 'First scale',
          ),
          ReceiptItemInput(
            productId: 'product-2',
            weight: '3.25',
            measurementUnit: 'LITER',
            notes: '',
          ),
        ],
      );

      final payload = request?.data as Map<String, dynamic>;
      expect(payload['receivingDate'], '2026-11-04');
      expect(payload['supplierId'], 'supplier-id');
      expect(payload['notes'], 'Morning delivery');
      final items = payload['items'] as List<dynamic>;
      expect(items[0]['weight'], 12.5);
      expect(items[0]['measurementUnit'], 'KG');
      expect(items[0]['notes'], 'First scale');
      expect(items[1]['weight'], 3.25);
      expect(items[1]['measurementUnit'], 'LITER');
      expect(items[1]['notes'], isNull);
      expect(receipt.items, hasLength(2));
      dio.close(force: true);
    },
  );

  test('submit uses the receipt workflow endpoint', () async {
    RequestOptions? request;
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1/'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          request = options;
          handler.resolve(
            Response(
              requestOptions: options,
              data: _receipt({
                'id': 'receipt-id',
                'receiptNumber': 'GR-2026-000001',
                'receivingDate': '2026-11-04',
                'supplierId': null,
                'supplierName': null,
                'employeeId': 'employee-id',
                'employeeName': 'Receiver One',
                'status': 'PENDING_INSPECTION',
                'notes': null,
                'items': [],
              }),
            ),
          );
        },
      ),
    );

    final receipt = await ReceiptRepository(dio).submit('receipt-id');

    expect(request?.method, 'POST');
    expect(request?.path, 'receipts/receipt-id/submit');
    expect(receipt.status, 'PENDING_INSPECTION');
    dio.close(force: true);
  });

  test(
    'attachment upload is multipart and uses the receipt item endpoint',
    () async {
      RequestOptions? request;
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1/'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            request = options;
            handler.resolve(
              Response(
                requestOptions: options,
                data: {
                  'id': 'attachment-id',
                  'receiptItemId': 'item-id',
                  'originalFilename': 'apple.jpg',
                  'contentType': 'image/jpeg',
                  'sizeBytes': 4,
                  'uploadedById': 'receiver-id',
                  'uploadedByName': 'Receiver One',
                  'uploadedAt': '2026-11-04T10:00:00Z',
                },
              ),
            );
          },
        ),
      );

      final attachment = await ReceiptRepository(dio).uploadAttachment(
        itemId: 'item-id',
        filename: 'apple.jpg',
        contentType: 'image/jpeg',
        bytes: Uint8List.fromList([1, 2, 3, 4]),
        onSendProgress: (sent, total) {},
      );

      expect(request?.method, 'POST');
      expect(request?.path, 'receipt-items/item-id/attachments');
      expect(request?.data, isA<FormData>());
      final form = request!.data as FormData;
      expect(form.files.single.key, 'file');
      expect(form.files.single.value.filename, 'apple.jpg');
      expect(form.files.single.value.contentType.toString(), 'image/jpeg');
      expect(attachment.receiptItemId, 'item-id');
      dio.close(force: true);
    },
  );

  test('attachment deletion uses the protected attachment endpoint', () async {
    RequestOptions? request;
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1/'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          request = options;
          handler.resolve(
            Response<void>(
              requestOptions: options,
              statusCode: 204,
              data: null,
            ),
          );
        },
      ),
    );

    await ReceiptRepository(dio).deleteAttachment('attachment-id');

    expect(request?.method, 'DELETE');
    expect(request?.path, 'attachments/attachment-id');
    dio.close(force: true);
  });
}

Map<String, dynamic> _page(Map<String, dynamic> item) => {
  'content': [item],
  'page': 1,
  'size': 5,
  'totalElements': 11,
  'totalPages': 3,
  'first': false,
  'last': false,
};

Map<String, dynamic> _receipt(Map<String, dynamic> receipt) => receipt;
