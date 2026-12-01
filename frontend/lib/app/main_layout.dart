import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/errors/app_exception.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/brand_lockup.dart';
import '../features/auth/application/auth_controller.dart';
import '../features/auth/data/auth_session.dart';
import '../l10n/app_localizations_context.dart';
import '../l10n/generated/app_localizations.dart';

class AppDestination {
  const AppDestination(this.label, this.path, this.icon);

  final AppDestinationLabel label;
  final String path;
  final IconData icon;

  String localizedLabel(AppLocalizations l10n) => switch (label) {
    AppDestinationLabel.dashboard => l10n.dashboard,
    AppDestinationLabel.products => l10n.products,
    AppDestinationLabel.suppliers => l10n.suppliers,
    AppDestinationLabel.receipts => l10n.receipts,
    AppDestinationLabel.quality => l10n.quality,
    AppDestinationLabel.reports => l10n.reports,
    AppDestinationLabel.users => l10n.users,
    AppDestinationLabel.settings => l10n.settings,
    AppDestinationLabel.inventory => l10n.inventory,
  };
}

enum AppDestinationLabel {
  dashboard,
  products,
  suppliers,
  receipts,
  quality,
  reports,
  users,
  settings,
  inventory,
}

const appDestinations = [
  AppDestination(AppDestinationLabel.dashboard, '/', Icons.dashboard_outlined),
  AppDestination(
    AppDestinationLabel.products,
    '/products',
    Icons.inventory_2_outlined,
  ),
  AppDestination(
    AppDestinationLabel.suppliers,
    '/suppliers',
    Icons.local_shipping_outlined,
  ),
  AppDestination(
    AppDestinationLabel.receipts,
    '/receipts',
    Icons.receipt_long_outlined,
  ),
  AppDestination(
    AppDestinationLabel.quality,
    '/quality',
    Icons.fact_check_outlined,
  ),
  AppDestination(
    AppDestinationLabel.reports,
    '/reports',
    Icons.bar_chart_outlined,
  ),
  AppDestination(AppDestinationLabel.users, '/users', Icons.people_outline),
  AppDestination(
    AppDestinationLabel.inventory,
    '/inventory',
    Icons.warehouse_outlined,
  ),
  AppDestination(
    AppDestinationLabel.settings,
    '/settings',
    Icons.settings_outlined,
  ),
];

class AppShell extends ConsumerWidget {
  const AppShell({required this.location, required this.child, super.key});

  final String location;
  final Widget child;

  int get _selectedIndex {
    final exactIndex = appDestinations.indexWhere(
      (destination) => destination.path == location,
    );
    if (exactIndex >= 0) return exactIndex;

    return appDestinations.lastIndexWhere(
      (destination) =>
          destination.path != '/' && location.startsWith(destination.path),
    );
  }

  void _navigate(BuildContext context, AppDestination destination) {
    if (location != destination.path) context.go(destination.path);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final session = ref.watch(authControllerProvider).valueOrNull;
    final destinations = appDestinations
        .where((destination) => _canOpen(destination, session))
        .toList(growable: false);
    final selectedIndex = _selectedIndex;
    final selectedDestination =
        appDestinations[selectedIndex < 0 ? 0 : selectedIndex];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 900;
        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                if (!isDesktop) ...[
                  const BrandLockup(logoHeight: 30),
                  const SizedBox(width: 12),
                ],
                Flexible(child: Text(selectedDestination.localizedLabel(l10n))),
              ],
            ),
            actions: [
              IconButton(
                tooltip: l10n.toggleTheme,
                onPressed: () => ref
                    .read(themeModeProvider.notifier)
                    .toggle(theme.brightness),
                icon: Icon(
                  theme.brightness == Brightness.dark
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                ),
              ),
              IconButton(
                tooltip: l10n.signOut,
                onPressed: () => _signOut(context, ref),
                icon: const Icon(Icons.logout),
              ),
              const SizedBox(width: 8),
            ],
          ),
          drawer: isDesktop
              ? null
              : _AppDrawer(location: location, destinations: destinations),
          body: Row(
            children: [
              if (isDesktop)
                _DesktopSidebar(
                  location: location,
                  destinations: destinations,
                  onNavigate: (destination) => _navigate(context, destination),
                ),
              Expanded(child: child),
            ],
          ),
          bottomNavigationBar: isDesktop
              ? null
              : NavigationBar(
                  selectedIndex: _mobileSelectedIndex(selectedIndex),
                  onDestinationSelected: (index) => _navigate(
                    context,
                    appDestinations[_mobileDestinationIndexes[index]],
                  ),
                  destinations: [
                    NavigationDestination(
                      icon: Icon(Icons.dashboard_outlined),
                      label: l10n.home,
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.receipt_long_outlined),
                      label: l10n.receipts,
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.inventory_2_outlined),
                      label: l10n.products,
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.local_shipping_outlined),
                      label: l10n.suppliers,
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.warehouse_outlined),
                      label: l10n.inventory,
                    ),
                  ],
                ),
        );
      },
    );
  }

  static const _mobileDestinationIndexes = [0, 3, 1, 2, 7];

  int _mobileSelectedIndex(int selectedIndex) {
    final mobileIndex = _mobileDestinationIndexes.indexOf(selectedIndex);
    return mobileIndex < 0 ? 0 : mobileIndex;
  }
}

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar({
    required this.location,
    required this.destinations,
    required this.onNavigate,
  });

  final String location;
  final List<AppDestination> destinations;
  final ValueChanged<AppDestination> onNavigate;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 248,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          border: BorderDirectional(
            end: BorderSide(color: Theme.of(context).dividerColor),
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 16, 24),
                child: const BrandLockup(logoHeight: 44),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    for (final destination in destinations)
                      _DestinationTile(
                        destination: destination,
                        selected: _isSelected(destination, location),
                        onTap: () => onNavigate(destination),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppDrawer extends StatelessWidget {
  const _AppDrawer({required this.location, required this.destinations});

  final String location;
  final List<AppDestination> destinations;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final destination in destinations)
                    _DestinationTile(
                      destination: destination,
                      selected: _isSelected(destination, location),
                      onTap: () {
                        Navigator.of(context).pop();
                        if (location != destination.path) {
                          context.go(destination.path);
                        }
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DestinationTile extends StatelessWidget {
  const _DestinationTile({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final AppDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          leading: Icon(destination.icon),
          title: Text(destination.localizedLabel(context.l10n)),
          selected: selected,
          selectedTileColor: Theme.of(context).colorScheme.secondaryContainer,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}

bool _isSelected(AppDestination destination, String location) {
  if (destination.path == '/') return location == '/';
  return location == destination.path ||
      location.startsWith('${destination.path}/');
}

bool _canOpen(AppDestination destination, AuthSession? session) {
  final roles = session?.user.roles;
  if (roles == null) return false;
  return switch (destination.path) {
    '/users' => roles.contains('ADMIN'),
    '/inventory' => true,
    '/quality' =>
      roles.contains('ADMIN') || roles.contains('QUALITY_INSPECTOR'),
    '/reports' => roles.contains('ADMIN') || roles.contains('VIEWER'),
    _ => true,
  };
}

Future<void> _signOut(BuildContext context, WidgetRef ref) async {
  try {
    await ref.read(authControllerProvider.notifier).signOut();
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.l10n.signedOutLocally(
              localizedErrorMessage(
                context,
                error,
                fallback: context.l10n.serverLogoutFailed,
              ),
            ),
          ),
        ),
      );
    }
  }
}
