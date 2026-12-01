import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/products/data/product_repository.dart';
import 'package:frontend/features/suppliers/data/supplier_repository.dart';

void main() {
  test(
    'product search sends paging, sorting, name, code, and active filters',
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
                data: _page({
                  'id': 'product-id',
                  'code': 'APPLE',
                  'name': 'Apple',
                  'description': null,
                  'defaultMeasurementUnit': 'KG',
                  'category': 'Fruit',
                  'active': true,
                }),
              ),
            );
          },
        ),
      );

      final page = await ProductRepository(dio).search(
        const ProductQuery(
          name: 'Apple',
          code: 'APP',
          active: true,
          page: 2,
          size: 10,
        ),
      );

      expect(request?.queryParameters['page'], 2);
      expect(request?.queryParameters['size'], 10);
      expect(request?.queryParameters['sort'], 'name,asc');
      expect(request?.queryParameters['name'], 'Apple');
      expect(request?.queryParameters['code'], 'APP');
      expect(request?.queryParameters['active'], true);
      expect(page.content.single.defaultMeasurementUnit, 'KG');
      expect(page.totalElements, 1);
      dio.close(force: true);
    },
  );

  test('supplier search sends pagination, search, and status filter', () async {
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
                'id': 'supplier-id',
                'name': 'Farm Supply',
                'contactName': 'Maya Haddad',
                'phone': '123',
                'address': 'Market Road',
                'email': 'farm@example.com',
                'notes': null,
                'active': false,
              }),
            ),
          );
        },
      ),
    );

    final page = await SupplierRepository(dio).search(
      const SupplierQuery(search: 'Farm', active: false, page: 1, size: 5),
    );

    expect(request?.queryParameters['page'], 1);
    expect(request?.queryParameters['size'], 5);
    expect(request?.queryParameters['search'], 'Farm');
    expect(request?.queryParameters['active'], false);
    expect(page.content.single.name, 'Farm Supply');
    expect(page.content.single.contactName, 'Maya Haddad');
    expect(page.content.single.active, isFalse);
    expect(page.totalPages, 1);
    dio.close(force: true);
  });
}

Map<String, dynamic> _page(Map<String, dynamic> item) => {
  'content': [item],
  'page': 0,
  'size': 20,
  'totalElements': 1,
  'totalPages': 1,
  'first': true,
  'last': true,
};
