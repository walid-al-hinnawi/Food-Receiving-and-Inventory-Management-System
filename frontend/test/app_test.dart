import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:frontend/app/app.dart';
import 'package:frontend/app/router.dart';
import 'package:frontend/core/data/page_result.dart';
import 'package:frontend/core/localization/locale_controller.dart';
import 'package:frontend/core/network/api_client.dart';
import 'package:frontend/core/network/secure_token_store.dart';
import 'package:frontend/core/localization/language_preference_store.dart';
import 'package:frontend/core/widgets/brand_lockup.dart';
import 'package:frontend/features/auth/application/auth_controller.dart';
import 'package:frontend/features/auth/data/auth_repository.dart';
import 'package:frontend/features/auth/data/auth_session.dart';
import 'package:frontend/features/auth/data/auth_user.dart';
import 'package:frontend/features/inventory/data/inventory_repository.dart';
import 'package:frontend/features/products/data/product.dart';
import 'package:frontend/features/receipts/data/receipt.dart';
import 'package:frontend/features/receipts/data/receipt_repository.dart';
import 'package:frontend/features/reports/data/report.dart';
import 'package:frontend/features/reports/data/report_repository.dart';
import 'package:frontend/features/suppliers/data/supplier.dart';
import 'package:frontend/l10n/generated/app_localizations.dart';
import 'package:frontend/features/settings/presentation/settings_screen.dart';

void main() {
  testWidgets('renders responsive authenticated dashboard', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpApp(tester, roles: {'ADMIN'});

    expect(find.byType(BrandLockup), findsOneWidget);
    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('Users'), findsOneWidget);
    expect(find.text('Warehouse overview'), findsOneWidget);
    expect(find.text('Total products'), findsOneWidget);
    expect(find.text('Recent receiving activity'), findsOneWidget);
  });

  testWidgets('admin can open inventory at its standalone route', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer(
      overrides: [
        ..._overrides({'ADMIN'}),
        inventorySnapshotProvider.overrideWith(
          (ref) async => const InventorySnapshot(
            warehouses: [],
            balances: [],
            movements: [],
            products: [],
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    final router = container.read(routerProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: _localizedRouterApp(router),
      ),
    );
    await tester.pumpAndSettle();
    router.go('/inventory');
    await tester.pumpAndSettle();

    expect(find.text('Stock balances'), findsOneWidget);
    expect(find.text('This page could not be found.'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('hides admin navigation and protects user routes', (
    tester,
  ) async {
    final container = _container(roles: {'VIEWER'});
    addTearDown(container.dispose);
    final router = container.read(routerProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: _localizedRouterApp(router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Users'), findsNothing);
    expect(find.text('Quality'), findsNothing);
    router.go('/users');
    await tester.pumpAndSettle();

    expect(find.text('Access denied'), findsOneWidget);
  });

  testWidgets('viewer can open monthly reports and sees empty state', (
    tester,
  ) async {
    final container = _container(roles: {'VIEWER'});
    addTearDown(container.dispose);
    final router = container.read(routerProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: _localizedRouterApp(router),
      ),
    );
    await tester.pumpAndSettle();

    router.go('/reports');
    await tester.pumpAndSettle();

    expect(find.text('Monthly reports'), findsOneWidget);
    expect(find.text('All products'), findsOneWidget);
    expect(find.text('No receipts found'), findsOneWidget);
  });

  testWidgets('session expiration returns the user to sign-in', (tester) async {
    final container = _container();
    addTearDown(container.dispose);
    final router = container.read(routerProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: _localizedRouterApp(router),
      ),
    );
    await tester.pumpAndSettle();

    container.read(sessionExpiryProvider).expire();
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(
      find.text('Your session expired. Please sign in again.'),
      findsOneWidget,
    );
  });

  testWidgets('admin can open the user form and assign roles', (tester) async {
    final container = _container(roles: {'ADMIN'});
    addTearDown(container.dispose);
    final router = container.read(routerProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: _localizedRouterApp(router),
      ),
    );
    await tester.pumpAndSettle();

    router.go('/users/new');
    await tester.pumpAndSettle();
    expect(find.text('Username (email)'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilterChip, 'RECEIVER'));
    await tester.pumpAndSettle();
    final createButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Create user'),
    );
    expect(createButton.onPressed, isNotNull);
  });

  testWidgets('catalog write routes are restricted to administrators', (
    tester,
  ) async {
    final container = _container(roles: {'VIEWER'});
    addTearDown(container.dispose);
    final router = container.read(routerProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: _localizedRouterApp(router),
      ),
    );
    await tester.pumpAndSettle();

    router.go('/products/new');
    await tester.pumpAndSettle();
    expect(find.text('Access denied'), findsOneWidget);

    router.go('/suppliers/123/edit');
    await tester.pumpAndSettle();
    expect(find.text('Access denied'), findsOneWidget);

    router.go('/receipts/new');
    await tester.pumpAndSettle();
    expect(find.text('Access denied'), findsOneWidget);
  });

  testWidgets('administrator can open product and supplier forms', (
    tester,
  ) async {
    final container = _container(roles: {'ADMIN'});
    addTearDown(container.dispose);
    final router = container.read(routerProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: _localizedRouterApp(router),
      ),
    );
    await tester.pumpAndSettle();

    router.go('/products/new');
    await tester.pumpAndSettle();
    expect(find.text('Product code'), findsOneWidget);
    expect(find.text('Default measurement unit'), findsOneWidget);

    router.go('/suppliers/new');
    await tester.pumpAndSettle();
    expect(find.text('Supplier name'), findsOneWidget);
    expect(find.text('Phone'), findsOneWidget);
    expect(find.text('Address'), findsOneWidget);
  });

  testWidgets('receiver can open receipt form and add separate items', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = _container(roles: {'RECEIVER'});
    addTearDown(container.dispose);
    final router = container.read(routerProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: _localizedRouterApp(router),
      ),
    );
    await tester.pumpAndSettle();

    router.go('/receipts/new');
    await tester.pumpAndSettle();
    expect(find.text('New goods receipt'), findsOneWidget);
    expect(find.text('Item 1'), findsOneWidget);
    await tester.tap(find.text('Add product'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Item 2'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Item 2'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Save as draft'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Save as draft'));
    await tester.pumpAndSettle();
    expect(find.text('Save as draft'), findsOneWidget);
    expect(find.text('Submit for inspection'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('receipt-item-0-weight')),
      '0',
    );
    await tester.tap(find.text('Save as draft'));
    await tester.pumpAndSettle();
    expect(find.text('Weight must be greater than zero.'), findsOneWidget);
  });

  testWidgets('only quality inspectors and admins can open inspection routes', (
    tester,
  ) async {
    final viewerContainer = _container(roles: {'VIEWER'});
    addTearDown(viewerContainer.dispose);
    final viewerRouter = viewerContainer.read(routerProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: viewerContainer,
        child: _localizedRouterApp(viewerRouter),
      ),
    );
    await tester.pumpAndSettle();

    viewerRouter.go('/quality/items/item-id?receiptId=receipt-id');
    await tester.pumpAndSettle();
    expect(find.text('Access denied'), findsOneWidget);

    final inspectorContainer = _container(roles: {'QUALITY_INSPECTOR'});
    addTearDown(inspectorContainer.dispose);
    final inspectorRouter = inspectorContainer.read(routerProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: inspectorContainer,
        child: _localizedRouterApp(inspectorRouter),
      ),
    );
    await tester.pumpAndSettle();

    inspectorRouter.go('/quality');
    await tester.pumpAndSettle();
    expect(find.text('Pending inspections'), findsOneWidget);
    expect(find.text('Access denied'), findsNothing);
  });

  testWidgets('uses bottom navigation on narrow layouts', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpApp(tester);

    expect(find.byType(NavigationBar), findsOneWidget);
    await tester.tap(find.text('Receipts').last);
    await tester.pumpAndSettle();
    expect(find.text('Goods receipts'), findsOneWidget);
    expect(find.text('Receipts'), findsWidgets);
  });

  testWidgets('login validates required fields and accepts credentials', (
    tester,
  ) async {
    final container = _container(authenticated: false);
    addTearDown(container.dispose);
    final router = container.read(routerProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: _localizedRouterApp(router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Good food starts\nwith great fire.'), findsOneWidget);
    expect(find.byType(BrandLockup), findsOneWidget);
    await tester.ensureVisible(find.text('Enter your workspace'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enter your workspace'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.byType(BrandLockup), findsOneWidget);
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your username.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Username'),
      'admin@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'valid-password',
    );
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Dashboard'), findsWidgets);
  });

  testWidgets('theme action toggles between light and dark', (tester) async {
    await _pumpApp(tester);

    var app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.system);

    await tester.tap(find.byTooltip('Toggle theme'));
    await tester.pumpAndSettle();

    app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });

  testWidgets('sign-in adapts to mobile and supports Arabic before login', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final preferences = _MemoryLanguagePreferenceStore();
    final container = _container(
      authenticated: false,
      languagePreferenceStore: preferences,
    );
    addTearDown(container.dispose);
    final router = container.read(routerProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const FoodInventoryApp(),
      ),
    );
    await tester.pumpAndSettle();

    router.go('/login?welcome=1');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('login-mobile-layout')), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));

    await tester.tap(find.byTooltip('Language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('العربية').last);
    await tester.pumpAndSettle();

    expect(preferences.languageCode, 'ar');
    expect(find.text('مرحباً بعودتك'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('مرحباً بعودتك'))),
      TextDirection.rtl,
    );

    tester.view.physicalSize = const Size(1440, 1000);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('login-desktop-brand-panel')),
      findsOneWidget,
    );
    expect(find.byType(TextFormField), findsNWidgets(2));
  });

  testWidgets('language changes live and persists without ending the session', (
    tester,
  ) async {
    final preferences = _MemoryLanguagePreferenceStore();
    final container = _container(
      roles: {'ADMIN'},
      languagePreferenceStore: preferences,
    );
    addTearDown(container.dispose);
    final router = container.read(routerProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: FoodInventoryApp(),
      ),
    );
    await tester.pumpAndSettle();

    router.go('/settings');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('العربية').last);
    await tester.pumpAndSettle();

    expect(preferences.languageCode, 'ar');
    expect(find.text('الإعدادات'), findsWidgets);
    expect(
      Directionality.of(tester.element(find.byType(SettingsScreen))),
      TextDirection.rtl,
    );
    expect(container.read(authControllerProvider).valueOrNull, isNotNull);

    final restoredContainer = _container(
      roles: {'ADMIN'},
      languagePreferenceStore: preferences,
    );
    addTearDown(restoredContainer.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: restoredContainer,
        child: const FoodInventoryApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('لوحة التحكم'), findsWidgets);
    expect(find.text('إجمالي المواد'), findsOneWidget);
    expect(find.text('أحدث نشاط للاستلام'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('لوحة التحكم').first)),
      TextDirection.rtl,
    );
  });
}

Future<void> _pumpApp(
  WidgetTester tester, {
  Set<String> roles = const {'RECEIVER'},
  bool authenticated = true,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: _overrides(roles, authenticated: authenticated),
      child: const FoodInventoryApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Widget _localizedRouterApp(GoRouter router) => MaterialApp.router(
  routerConfig: router,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
);

ProviderContainer _container({
  Set<String> roles = const {'RECEIVER'},
  bool authenticated = true,
  LanguagePreferenceStore? languagePreferenceStore,
}) => ProviderContainer(
  overrides: _overrides(
    roles,
    authenticated: authenticated,
    languagePreferenceStore: languagePreferenceStore,
  ),
);

List<Override> _overrides(
  Set<String> roles, {
  bool authenticated = true,
  LanguagePreferenceStore? languagePreferenceStore,
}) => [
  languagePreferenceStoreProvider.overrideWithValue(
    languagePreferenceStore ?? _MemoryLanguagePreferenceStore(),
  ),
  secureTokenStoreProvider.overrideWithValue(
    _MemoryTokenStore(
      accessToken: authenticated ? 'access' : null,
      refreshToken: authenticated ? 'refresh' : null,
    ),
  ),
  authRepositoryProvider.overrideWithValue(_FakeAuthRepository(roles)),
  dashboardDataProvider.overrideWith(
    (ref) async => DashboardData(
      report: DashboardReport(
        date: '2026-11-04',
        totalProducts: 0,
        totalSuppliers: 0,
        totalReceipts: 0,
        rejectedReceipts: 0,
        receiptsToday: 0,
        weightReceivedToday: const [],
        itemsAwaitingInspection: 0,
        approvedReceiptsThisMonth: 0,
        rejectedItemsThisMonth: 0,
        monthlyReceiptCount: 0,
        monthlyWeightTotals: const [],
      ),
      dailyActivity: const [],
      monthlyActivity: const [],
      products: const [],
      quality: MonthlyQualityReport(
        inspectedItems: 0,
        passedItems: 0,
        failedItems: 0,
        conditionalItems: 0,
        pendingItems: 0,
        exceptions: _emptyReportPage(),
      ),
    ),
  ),
  receiptPageProvider.overrideWith(
    (ref, query) async => _emptyReportPage<ReceiptSummary>(),
  ),
  reportProductOptionsProvider.overrideWith((ref) async => <Product>[]),
  reportSupplierOptionsProvider.overrideWith((ref) async => <Supplier>[]),
  reportEmployeeOptionsProvider.overrideWith((ref) async => <ReportEmployee>[]),
  reportSnapshotProvider.overrideWith(
    (ref, query) async => ReportSnapshot(
      summary: MonthlyReceiptSummary(
        year: query.year,
        month: query.month,
        totalReceipts: 0,
        totalReceivedItems: 0,
      ),
      products: const [],
      quality: MonthlyQualityReport(
        inspectedItems: 0,
        passedItems: 0,
        failedItems: 0,
        conditionalItems: 0,
        pendingItems: 0,
        exceptions: _emptyReportPage(),
      ),
      receipts: _emptyReportPage(),
    ),
  ),
];

PageResult<T> _emptyReportPage<T>() => PageResult<T>(
  content: [],
  page: 0,
  size: 20,
  totalElements: 0,
  totalPages: 0,
  first: true,
  last: true,
);

class _MemoryTokenStore extends SecureTokenStore {
  _MemoryTokenStore({this.accessToken, this.refreshToken}) : super();

  String? accessToken;
  String? refreshToken;

  @override
  Future<String?> readAccessToken() async => accessToken;

  @override
  Future<String?> readRefreshToken() async => refreshToken;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
  }

  @override
  Future<void> clearTokens() async {
    accessToken = null;
    refreshToken = null;
  }
}

class _MemoryLanguagePreferenceStore extends LanguagePreferenceStore {
  _MemoryLanguagePreferenceStore();

  String? languageCode;

  @override
  Future<String?> readLanguageCode() async => languageCode;

  @override
  Future<void> saveLanguageCode(String languageCode) async {
    this.languageCode = languageCode;
  }
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository(Set<String> roles)
    : _user = AuthUser(
        id: 'user-id',
        username: 'admin@example.com',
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
        accessToken: 'access',
        refreshToken: 'refresh',
        expiresIn: 900,
        user: _user,
      );

  @override
  Future<void> logout() async {}
}
