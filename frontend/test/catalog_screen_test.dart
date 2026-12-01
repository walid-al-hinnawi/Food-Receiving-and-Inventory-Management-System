import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/app/router.dart';
import 'package:frontend/core/data/page_result.dart';
import 'package:frontend/core/network/api_client.dart';
import 'package:frontend/core/network/secure_token_store.dart';
import 'package:frontend/features/auth/data/auth_repository.dart';
import 'package:frontend/features/auth/data/auth_session.dart';
import 'package:frontend/features/auth/data/auth_user.dart';
import 'package:frontend/features/products/data/product.dart';
import 'package:frontend/features/products/data/product_repository.dart';
import 'package:frontend/features/suppliers/data/supplier.dart';
import 'package:frontend/features/suppliers/data/supplier_repository.dart';
import 'package:frontend/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('product list displays catalog values and opens details', (
    tester,
  ) async {
    final productRepository = _FakeProductRepository();
    await _pumpCatalog(
      tester,
      path: '/products',
      productRepository: productRepository,
    );

    expect(find.text('Apple'), findsOneWidget);
    expect(find.text('APL-01'), findsOneWidget);
    expect(find.text('KG'), findsOneWidget);
    expect(find.text('Fruit'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);

    await tester.tap(find.byTooltip('View Apple'));
    await tester.pumpAndSettle();
    expect(find.text('Product code'), findsOneWidget);
    expect(find.text('APL-01'), findsOneWidget);
  });

  testWidgets('product name search passes filter and restarts pagination', (
    tester,
  ) async {
    final productRepository = _FakeProductRepository();
    await _pumpCatalog(
      tester,
      path: '/products',
      productRepository: productRepository,
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'Search name'),
      'Pear',
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(productRepository.lastQuery.name, 'Pear');
    expect(productRepository.lastQuery.page, 0);
  });

  testWidgets('supplier list displays contact information and opens details', (
    tester,
  ) async {
    await _pumpCatalog(tester, path: '/suppliers');

    expect(find.text('Market Farm'), findsOneWidget);
    expect(find.textContaining('Maya Haddad'), findsOneWidget);
    expect(find.text('555-0100'), findsOneWidget);
    expect(find.text('farm@example.com'), findsOneWidget);
    expect(find.text('Central Market'), findsOneWidget);

    await tester.tap(find.byTooltip('View Market Farm'));
    await tester.pumpAndSettle();
    expect(find.text('Address'), findsOneWidget);
    expect(find.text('Central Market'), findsOneWidget);
    expect(find.textContaining('Maya Haddad'), findsOneWidget);
  });

  testWidgets('catalog controls are hidden for read-only roles', (
    tester,
  ) async {
    await _pumpCatalog(
      tester,
      path: '/products',
      roles: {'VIEWER'},
      productRepository: _FakeProductRepository(),
    );

    expect(find.text('Add product'), findsNothing);
    expect(find.byTooltip('Edit Apple'), findsNothing);
    expect(find.byTooltip('Deactivate product'), findsNothing);
    expect(find.byTooltip('View Apple'), findsOneWidget);
  });
}

Future<void> _pumpCatalog(
  WidgetTester tester, {
  required String path,
  Set<String> roles = const {'ADMIN'},
  _FakeProductRepository? productRepository,
}) async {
  final container = ProviderContainer(
    overrides: [
      secureTokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
      authRepositoryProvider.overrideWithValue(_FakeAuthRepository(roles)),
      if (productRepository != null)
        productRepositoryProvider.overrideWithValue(productRepository),
      supplierRepositoryProvider.overrideWithValue(_FakeSupplierRepository()),
    ],
  );
  addTearDown(container.dispose);
  final router = container.read(routerProvider);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pumpAndSettle();
  router.go(path);
  await tester.pumpAndSettle();
}

class _MemoryTokenStore extends SecureTokenStore {
  _MemoryTokenStore() : super();

  @override
  Future<String?> readAccessToken() async => 'test-access';

  @override
  Future<String?> readRefreshToken() async => 'test-refresh';
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository(Set<String> roles)
    : _user = AuthUser(
        id: 'user-id',
        username: 'test@example.com',
        displayName: 'Test User',
        active: true,
        roles: roles,
      );

  final AuthUser _user;

  @override
  Future<AuthUser> currentUser() async => _user;

  @override
  Future<AuthSession> login(String username, String password) async =>
      AuthSession(
        accessToken: 'test-access',
        refreshToken: 'test-refresh',
        expiresIn: 900,
        user: _user,
      );

  @override
  Future<void> logout() async {}
}

class _FakeProductRepository extends ProductRepository {
  _FakeProductRepository() : super(Dio());

  ProductQuery lastQuery = const ProductQuery();
  final product = const Product(
    id: 'product-id',
    code: 'APL-01',
    name: 'Apple',
    description: 'Fresh apples',
    defaultMeasurementUnit: 'KG',
    category: 'Fruit',
    active: true,
  );

  @override
  Future<PageResult<Product>> search(ProductQuery query) async {
    lastQuery = query;
    return PageResult(
      content: query.name.isEmpty || query.name == 'Apple' ? [product] : [],
      page: query.page,
      size: query.size,
      totalElements: 1,
      totalPages: 1,
      first: true,
      last: true,
    );
  }

  @override
  Future<Product> get(String id) async => product;
}

class _FakeSupplierRepository extends SupplierRepository {
  _FakeSupplierRepository() : super(Dio());

  final supplier = const Supplier(
    id: 'supplier-id',
    name: 'Market Farm',
    contactName: 'Maya Haddad',
    phone: '555-0100',
    address: 'Central Market',
    email: 'farm@example.com',
    notes: 'Produce supplier',
    active: true,
  );

  @override
  Future<PageResult<Supplier>> search(SupplierQuery query) async => PageResult(
    content: [supplier],
    page: query.page,
    size: query.size,
    totalElements: 1,
    totalPages: 1,
    first: true,
    last: true,
  );

  @override
  Future<Supplier> get(String id) async => supplier;
}
