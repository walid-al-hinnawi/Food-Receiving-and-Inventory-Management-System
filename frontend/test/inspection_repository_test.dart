import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/quality/data/inspection.dart';
import 'package:frontend/features/quality/data/inspection_repository.dart';

void main() {
  test('pending query maps the item inspection queue and pagination', () async {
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
                'content': [
                  {
                    'receiptId': 'receipt-id',
                    'receiptNumber': 'GR-2026-000001',
                    'receivedAt': '2026-11-04T10:00:00Z',
                    'itemId': 'item-id',
                    'productId': 'product-id',
                    'productCode': 'APL',
                    'productName': 'Apple',
                    'weight': 12.5,
                    'measurementUnit': 'KG',
                    'inspectionStatus': 'PENDING',
                    'inspectionCount': 0,
                  },
                ],
                'page': 2,
                'size': 20,
                'totalElements': 41,
                'totalPages': 3,
                'first': false,
                'last': true,
              },
            ),
          );
        },
      ),
    );

    final result = await InspectionRepository(dio).pending(page: 2);

    expect(request?.path, 'inspections/pending');
    expect(request?.queryParameters['page'], 2);
    expect(request?.queryParameters['size'], 20);
    expect(request?.queryParameters['sort'], 'createdAt,asc');
    expect(result.content.single.receiptNumber, 'GR-2026-000001');
    expect(result.content.single.weight, 12.5);
    expect(result.content.single.inspectionCount, 0);
    expect(result.totalPages, 3);
    dio.close(force: true);
  });

  test('inspection submits separate quantity and quality decisions', () async {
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
                'id': 'inspection-id',
                'receiptItemId': 'item-id',
                'result': 'CONDITIONAL',
                'quantityVerification': 'REQUIRES_REVIEW',
                'qualityVerification': 'ACCEPTABLE',
                'inspectorId': 'inspector-id',
                'inspectorName': 'Inspector One',
                'inspectedAt': '2026-11-04T10:20:00Z',
                'notes': 'Check scale calibration.',
              },
            ),
          );
        },
      ),
    );

    final inspection = await InspectionRepository(dio).record(
      'item-id',
      const InspectionInput(
        quantityVerification: 'REQUIRES_REVIEW',
        qualityVerification: 'ACCEPTABLE',
        notes: 'Check scale calibration.',
      ),
    );

    expect(request?.method, 'POST');
    expect(request?.path, 'receipt-items/item-id/inspections');
    expect(request?.data, {
      'quantityVerification': 'REQUIRES_REVIEW',
      'qualityVerification': 'ACCEPTABLE',
      'notes': 'Check scale calibration.',
    });
    expect(inspection.result, 'CONDITIONAL');
    expect(inspection.inspectorName, 'Inspector One');
    dio.close(force: true);
  });

  test('preview result follows backend inspection decision rules', () {
    expect(
      const InspectionInput(
        quantityVerification: 'CORRECT',
        qualityVerification: 'ACCEPTABLE',
        notes: '',
      ).expectedResult,
      'PASSED',
    );
    expect(
      const InspectionInput(
        quantityVerification: 'INCORRECT',
        qualityVerification: 'ACCEPTABLE',
        notes: '',
      ).expectedResult,
      'FAILED',
    );
    expect(
      const InspectionInput(
        quantityVerification: 'CORRECT',
        qualityVerification: 'UNACCEPTABLE',
        notes: '',
      ).expectedResult,
      'FAILED',
    );
    expect(
      const InspectionInput(
        quantityVerification: 'REQUIRES_REVIEW',
        qualityVerification: 'ACCEPTABLE',
        notes: '',
      ).expectedResult,
      'CONDITIONAL',
    );
    expect(
      const InspectionInput(
        quantityVerification: 'CORRECT',
        qualityVerification: 'REQUIRES_REVIEW',
        notes: '',
      ).expectedResult,
      'CONDITIONAL',
    );
  });
}
