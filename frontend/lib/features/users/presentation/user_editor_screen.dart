import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/widgets/async_state_widgets.dart';
import '../../../core/widgets/responsive_form_section.dart';
import '../data/user_account.dart';
import '../data/user_repository.dart';
import '../../../core/localization/localized_values.dart';
import '../../../l10n/app_localizations_context.dart';

class UserEditorScreen extends ConsumerStatefulWidget {
  const UserEditorScreen({this.userId, super.key});

  final String? userId;

  @override
  ConsumerState<UserEditorScreen> createState() => _UserEditorScreenState();
}

class _UserEditorScreenState extends ConsumerState<UserEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _displayNameController = TextEditingController();
  final _passwordController = TextEditingController();
  Set<String> _roles = {};
  String? _errorMessage;
  bool _isSaving = false;
  bool _initialized = false;

  bool get _isEditing => widget.userId != null;

  @override
  void dispose() {
    _usernameController.dispose();
    _displayNameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _initialize(UserAccount? user) {
    if (_initialized) return;
    _initialized = true;
    if (user == null) return;
    _usernameController.text = user.username;
    _displayNameController.text = user.displayName;
    _roles = {...user.roles};
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final repository = ref.read(userRepositoryProvider);
      if (_isEditing) {
        await repository.updateUser(
          id: widget.userId!,
          displayName: _displayNameController.text,
          roles: _roles,
        );
      } else {
        await repository.createUser(
          username: _usernameController.text,
          displayName: _displayNameController.text,
          password: _passwordController.text,
          roles: _roles,
        );
      }
      ref.invalidate(usersProvider);
      if (mounted) context.go('/users');
    } catch (error) {
      if (mounted) {
        setState(
          () => _errorMessage = localizedErrorMessage(
            context,
            error,
            fallback: context.l10n.userSaveFailed,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<UserAccount?> userAsync = _isEditing
        ? ref.watch(userProvider(widget.userId!))
        : const AsyncData<UserAccount?>(null);

    return userAsync.when(
      loading: () => LoadingState(message: context.l10n.loadingUsers),
      error: (error, stackTrace) => Scaffold(
        body: ErrorState(
          message: localizedErrorMessage(
            context,
            error,
            fallback: context.l10n.userLoadFailed,
          ),
          onRetry: () => ref.invalidate(userProvider(widget.userId!)),
        ),
      ),
      data: (user) {
        _initialize(user);
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    Row(
                      children: [
                        IconButton(
                          tooltip: context.l10n.back,
                          onPressed: () => context.go('/users'),
                          icon: Icon(
                            Directionality.of(context) == TextDirection.rtl
                                ? Icons.arrow_forward
                                : Icons.arrow_back,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _isEditing
                                ? context.l10n.editUser
                                : context.l10n.createUser,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ResponsiveFormSection(
                                children: [
                                  TextFormField(
                                    controller: _usernameController,
                                    readOnly: _isEditing,
                                    enabled: !_isSaving,
                                    keyboardType: TextInputType.emailAddress,
                                    textDirection: TextDirection.ltr,
                                    decoration: InputDecoration(
                                      labelText: context.l10n.usernameEmail,
                                    ),
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return context
                                            .l10n
                                            .enterUsernameValidation;
                                      }
                                      if (!value.contains('@')) {
                                        return context.l10n.enterValidEmail;
                                      }
                                      return null;
                                    },
                                  ),
                                  TextFormField(
                                    controller: _displayNameController,
                                    enabled: !_isSaving,
                                    decoration: InputDecoration(
                                      labelText: context.l10n.displayName,
                                    ),
                                    validator: (value) =>
                                        value == null || value.trim().isEmpty
                                        ? context.l10n.enterDisplayName
                                        : null,
                                  ),
                                  if (!_isEditing)
                                    TextFormField(
                                      controller: _passwordController,
                                      enabled: !_isSaving,
                                      obscureText: true,
                                      textDirection: TextDirection.ltr,
                                      decoration: InputDecoration(
                                        labelText:
                                            context.l10n.temporaryPassword,
                                        helperText:
                                            context.l10n.passwordMinimumRule,
                                      ),
                                      validator: (value) =>
                                          value == null || value.length < 12
                                          ? context.l10n.passwordMinimumError
                                          : null,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              Text(
                                context.l10n.roles,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: [
                                  for (final role in availableRoles)
                                    FilterChip(
                                      label: Text(
                                        localizedUserRole(context, role),
                                      ),
                                      selected: _roles.contains(role),
                                      onSelected: _isSaving
                                          ? null
                                          : (selected) => setState(() {
                                              if (selected) {
                                                _roles.add(role);
                                              } else {
                                                _roles.remove(role);
                                              }
                                            }),
                                    ),
                                ],
                              ),
                              if (_roles.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    context.l10n.selectRoleError,
                                    style: TextStyle(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.error,
                                    ),
                                  ),
                                ),
                              if (_errorMessage != null) ...[
                                const SizedBox(height: 16),
                                Text(
                                  _errorMessage!,
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 24),
                              Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: FilledButton.icon(
                                  onPressed: _isSaving || _roles.isEmpty
                                      ? null
                                      : _save,
                                  icon: _isSaving
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(Icons.save_outlined),
                                  label: Text(
                                    _isEditing
                                        ? context.l10n.saveChanges
                                        : context.l10n.createUser,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
