import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/widgets/async_state_widgets.dart';
import '../../../core/widgets/responsive_collection.dart';
import '../data/user_account.dart';
import '../data/user_repository.dart';
import '../../../core/localization/localized_values.dart';
import '../../../l10n/app_localizations_context.dart';

class UsersScreen extends ConsumerWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final users = ref.watch(usersProvider);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 12,
            children: [
              Text(
                context.l10n.userManagement,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              IconButton(
                tooltip: context.l10n.refresh,
                onPressed: () => ref.invalidate(usersProvider),
                icon: const Icon(Icons.refresh),
              ),
              FilledButton.icon(
                onPressed: () => context.go('/users/new'),
                icon: const Icon(Icons.person_add_alt_1),
                label: Text(context.l10n.addUser),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: users.when(
              loading: () => LoadingState(message: context.l10n.loadingUsers),
              error: (error, stackTrace) => ErrorState(
                message: _errorMessage(context, error),
                onRetry: () => ref.invalidate(usersProvider),
              ),
              data: (items) => ResponsiveCollection<UserAccount>(
                items: items,
                emptyState: EmptyState(
                  title: context.l10n.noUsersYet,
                  message: context.l10n.createUserForAccess,
                  icon: Icons.people_outline,
                ),
                listItemBuilder: (context, user) => _UserCard(user: user),
                tableBuilder: (context, items) => _UsersTable(users: items),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UsersTable extends StatelessWidget {
  const _UsersTable({required this.users});

  final List<UserAccount> users;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: [
              DataColumn(label: Text(context.l10n.name)),
              DataColumn(label: Text(context.l10n.username)),
              DataColumn(label: Text(context.l10n.roles)),
              DataColumn(label: Text(context.l10n.status)),
              DataColumn(label: Text(context.l10n.actions)),
            ],
            rows: [
              for (final user in users)
                DataRow(
                  cells: [
                    DataCell(Text(user.displayName)),
                    DataCell(
                      Text(user.username, textDirection: TextDirection.ltr),
                    ),
                    DataCell(
                      Text(
                        user.roles
                            .map((role) => localizedUserRole(context, role))
                            .join(', '),
                      ),
                    ),
                    DataCell(_StatusLabel(active: user.active)),
                    DataCell(_UserActions(user: user)),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({required this.user});

  final UserAccount user;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    user.displayName,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                _UserActions(user: user),
              ],
            ),
            const SizedBox(height: 4),
            Text(user.username, textDirection: TextDirection.ltr),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final role in user.roles)
                  Chip(label: Text(localizedUserRole(context, role))),
                _StatusLabel(active: user.active),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusLabel extends StatelessWidget {
  const _StatusLabel({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = active ? Colors.green : Theme.of(context).colorScheme.error;
    return Text(
      active ? context.l10n.active : context.l10n.inactive,
      style: TextStyle(color: color, fontWeight: FontWeight.w600),
    );
  }
}

class _UserActions extends ConsumerWidget {
  const _UserActions({required this.user});

  final UserAccount user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Wrap(
      spacing: 4,
      children: [
        IconButton(
          tooltip: context.l10n.editNamed(user.displayName),
          onPressed: () => context.go('/users/${user.id}/edit'),
          icon: const Icon(Icons.edit_outlined),
        ),
        IconButton(
          tooltip: user.active
              ? context.l10n.deactivateUser
              : context.l10n.activateUser,
          onPressed: () => _toggleActive(context, ref),
          icon: Icon(
            user.active ? Icons.person_off_outlined : Icons.person_outline,
          ),
        ),
      ],
    );
  }

  Future<void> _toggleActive(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(userRepositoryProvider).setActive(user.id, !user.active);
      ref.invalidate(usersProvider);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(_errorMessage(context, error))));
      }
    }
  }
}

String _errorMessage(BuildContext context, Object error) =>
    localizedErrorMessage(
      context,
      error,
      fallback: context.l10n.usersLoadFailed,
    );
