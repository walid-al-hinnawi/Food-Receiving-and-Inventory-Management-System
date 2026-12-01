import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/errors/app_exception.dart';

void main() {
  test('maps API validation errors and field messages', () {
    final request = RequestOptions(path: '/products');
    final exception = AppException.fromDio(
      DioException(
        requestOptions: request,
        response: Response(
          requestOptions: request,
          statusCode: 422,
          data: {
            'message': 'Request validation failed.',
            'fieldErrors': {'productCode': 'Required.'},
          },
        ),
      ),
    );

    expect(exception.kind, AppErrorKind.validation);
    expect(exception.message, 'Request validation failed.');
    expect(exception.fieldErrors['productCode'], 'Required.');
  });

  test('maps unauthorized responses to a safe session message', () {
    final request = RequestOptions(path: '/auth/me');
    final exception = AppException.fromDio(
      DioException(
        requestOptions: request,
        response: Response(requestOptions: request, statusCode: 401),
      ),
    );

    expect(exception.kind, AppErrorKind.unauthorized);
    expect(exception.message, 'Your session is invalid or has expired.');
  });
}
