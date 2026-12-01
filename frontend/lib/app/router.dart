import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/network/api_client.dart';
import '../core/widgets/async_state_widgets.dart';
import '../core/widgets/brand_lockup.dart';
import '../features/auth/application/auth_controller.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/session_loading_screen.dart';
import '../features/auth/presentation/welcome_screen.dart';
import '../features/products/presentation/product_details_screen.dart';
import '../features/products/presentation/product_editor_screen.dart';
import '../features/products/presentation/products_screen.dart';
import '../features/inventory/presentation/inventory_screen.dart';
import '../features/reports/presentation/dashboard_screen.dart';
import '../features/reports/presentation/reports_screen.dart';
import '../features/quality/presentation/inspection_dashboard_screen.dart';
import '../features/quality/presentation/inspection_screen.dart';
import '../features/receipts/presentation/receipt_details_screen.dart';
import '../features/receipts/presentation/receipt_editor_screen.dart';
import '../features/receipts/presentation/receipts_screen.dart';
import '../features/suppliers/presentation/supplier_details_screen.dart';
import '../features/suppliers/presentation/supplier_editor_screen.dart';
import '../features/suppliers/presentation/suppliers_screen.dart';
import '../features/users/presentation/user_editor_screen.dart';
import '../features/users/presentation/users_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../l10n/app_localizations_context.dart';
import 'main_layout.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefreshNotifier();
  ref.listen(authControllerProvider, (_, _) => refresh.refresh());

  final router = GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) => _redirect(ref, state),
    errorBuilder: (context, state) => Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(20),
              child: BrandLockup(logoHeight: 44),
            ),
            Expanded(
              child: Center(
                child: ErrorState(message: context.l10n.pageNotFound),
              ),
            ),
          ],
        ),
      ),
    ),
    routes: [
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/session-loading',
        builder: (context, state) => const SessionLoadingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => LoginScreen(
          sessionExpired: state.uri.queryParameters['expired'] == '1',
        ),
      ),
      GoRoute(
        path: '/forbidden',
        builder: (context, state) => const _ForbiddenScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            AppShell(location: state.matchedLocation, child: child),
        routes: [
          GoRoute(
            path: '/',
            name: 'dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/products',
            name: 'products',
            builder: (context, state) => const ProductsScreen(),
            routes: [
              GoRoute(
                path: 'new',
                name: 'product-create',
                builder: (context, state) => const ProductEditorScreen(),
              ),
              GoRoute(
                path: ':productId',
                name: 'product-details',
                builder: (context, state) => ProductDetailsScreen(
                  productId: state.pathParameters['productId']!,
                ),
              ),
              GoRoute(
                path: ':productId/edit',
                name: 'product-edit',
                builder: (context, state) => ProductEditorScreen(
                  productId: state.pathParameters['productId'],
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/inventory',
            name: 'inventory',
            builder: (context, state) => const InventoryScreen(),
          ),
          GoRoute(
            path: '/suppliers',
            name: 'suppliers',
            builder: (context, state) => const SuppliersScreen(),
            routes: [
              GoRoute(
                path: 'new',
                name: 'supplier-create',
                builder: (context, state) => const SupplierEditorScreen(),
              ),
              GoRoute(
                path: ':supplierId',
                name: 'supplier-details',
                builder: (context, state) => SupplierDetailsScreen(
                  supplierId: state.pathParameters['supplierId']!,
                ),
              ),
              GoRoute(
                path: ':supplierId/edit',
                name: 'supplier-edit',
                builder: (context, state) => SupplierEditorScreen(
                  supplierId: state.pathParameters['supplierId'],
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/receipts',
            name: 'receipts',
            builder: (context, state) => const ReceiptsScreen(),
            routes: [
              GoRoute(
                path: 'new',
                name: 'receipt-create',
                builder: (context, state) => const ReceiptEditorScreen(),
              ),
              GoRoute(
                path: ':receiptId',
                name: 'receipt-details',
                builder: (context, state) => ReceiptDetailsScreen(
                  receiptId: state.pathParameters['receiptId']!,
                  submissionFailed:
                      state.uri.queryParameters['submissionFailed'] == '1',
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/quality',
            name: 'quality',
            builder: (context, state) => const InspectionDashboardScreen(),
            routes: [
              GoRoute(
                path: 'items/:itemId',
                name: 'quality-item-inspection',
                builder: (context, state) => InspectionScreen(
                  itemId: state.pathParameters['itemId']!,
                  receiptId: state.uri.queryParameters['receiptId'] ?? '',
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/reports',
            name: 'reports',
            builder: (context, state) => const ReportsScreen(),
          ),
          GoRoute(
            path: '/users',
            name: 'users',
            builder: (context, state) => const UsersScreen(),
            routes: [
              GoRoute(
                path: 'new',
                name: 'user-create',
                builder: (context, state) => const UserEditorScreen(),
              ),
              GoRoute(
                path: ':userId/edit',
                name: 'user-edit',
                builder: (context, state) =>
                    UserEditorScreen(userId: state.pathParameters['userId']),
              ),
            ],
          ),
          GoRoute(
            path: '/settings',
            name: 'settings',
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

String? _redirect(Ref ref, GoRouterState state) {
  final auth = ref.read(authControllerProvider);
  final location = state.matchedLocation;

  if (auth.isLoading) {
    return location == '/session-loading' ? null : '/session-loading';
  }
  if (auth.hasError) {
    return location == '/session-loading' ? null : '/session-loading';
  }

  final session = auth.valueOrNull;
  if (location == '/session-loading') {
    return session == null ? '/welcome' : '/';
  }
  if (location == '/welcome') {
    return session == null ? null : '/';
  }
  if (location == '/login') {
    if (session != null) return '/';
    final expired = state.uri.queryParameters['expired'] == '1';
    final fromWelcome = state.uri.queryParameters['welcome'] == '1';
    return expired || fromWelcome ? null : '/welcome';
  }
  if (session == null) {
    final expired = ref.read(sessionExpiryProvider).generation > 0;
    return expired ? '/login?expired=1' : '/welcome';
  }
  if (location == '/forbidden') {
    return session.user.isAdmin ? '/' : null;
  }
  if (location == '/users' || location.startsWith('/users/')) {
    return session.user.isAdmin ? null : '/forbidden';
  }
  if ((location == '/products/new' ||
          RegExp(r'^/products/[^/]+/edit$').hasMatch(location) ||
          location == '/suppliers/new' ||
          RegExp(r'^/suppliers/[^/]+/edit$').hasMatch(location)) &&
      !session.user.isAdmin) {
    return '/forbidden';
  }
  if (location == '/receipts/new' &&
      !session.user.roles.contains('ADMIN') &&
      !session.user.roles.contains('RECEIVER')) {
    return '/forbidden';
  }
  if (location.startsWith('/quality') &&
      !session.user.roles.contains('ADMIN') &&
      !session.user.roles.contains('QUALITY_INSPECTOR')) {
    return '/forbidden';
  }
  if (location == '/reports' &&
      !session.user.roles.contains('ADMIN') &&
      !session.user.roles.contains('VIEWER')) {
    return '/forbidden';
  }
  return null;
}

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

class _ForbiddenScreen extends StatelessWidget {
  const _ForbiddenScreen();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(20),
            child: BrandLockup(logoHeight: 44),
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.lock_outline,
                        size: 48,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        context.l10n.accessDenied,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        context.l10n.accessDeniedMessage,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      OutlinedButton(
                        onPressed: () => context.go('/'),
                        child: Text(context.l10n.returnToDashboard),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
