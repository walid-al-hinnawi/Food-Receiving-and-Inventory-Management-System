import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/localization/locale_controller.dart';
import '../../../core/widgets/async_state_widgets.dart';
import '../../../core/widgets/brand_lockup.dart';
import '../application/auth_controller.dart';
import '../../../l10n/app_localizations_context.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({this.sessionExpired = false, super.key});

  final bool sessionExpired;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _errorMessage;
  bool _isSubmitting = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await ref
          .read(authControllerProvider.notifier)
          .signIn(_usernameController.text, _passwordController.text);
      if (mounted) context.go('/');
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = localizedErrorMessage(
          context,
          error,
          fallback: context.l10n.signInFailed,
        );
      });
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _changeLanguage(String languageCode) async {
    try {
      await ref.read(localeProvider.notifier).setLocale(Locale(languageCode));
    } on PlatformException {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.languageSaveFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider).valueOrNull ?? const Locale('en');

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop =
                constraints.maxWidth >= 980 && constraints.maxHeight >= 620;
            return isDesktop
                ? _desktopLayout(context, constraints, locale)
                : _mobileLayout(context, constraints, locale);
          },
        ),
      ),
    );
  }

  Widget _desktopLayout(
    BuildContext context,
    BoxConstraints constraints,
    Locale locale,
  ) {
    final theme = Theme.of(context);
    final cardHeight = math.min(constraints.maxHeight - 48, 760.0);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: SizedBox(
            height: cardHeight,
            child: Card(
              margin: EdgeInsets.zero,
              elevation: 3,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
                side: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
              child: Row(
                children: [
                  const Expanded(flex: 5, child: _LoginBrandPanel()),
                  Expanded(
                    flex: 4,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        40,
                        24,
                        40,
                        24,
                      ),
                      child: Column(
                        children: [
                          Align(
                            alignment: AlignmentDirectional.topEnd,
                            child: _LanguageMenu(
                              locale: locale,
                              onSelected: _changeLanguage,
                            ),
                          ),
                          Expanded(
                            child: Center(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                child: _formContent(context),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _mobileLayout(
    BuildContext context,
    BoxConstraints constraints,
    Locale locale,
  ) {
    final minHeight = math.max(0.0, constraints.maxHeight - 48);

    return LayoutBuilder(
      builder: (context, innerConstraints) => SingleChildScrollView(
        key: const ValueKey('login-mobile-layout'),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 520,
              minHeight: math.min(minHeight, innerConstraints.maxHeight),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const BrandLockup(logoHeight: 40),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        context.l10n.loginBrandTitle,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    _LanguageMenu(locale: locale, onSelected: _changeLanguage),
                  ],
                ),
                const SizedBox(height: 32),
                _formContent(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _formContent(BuildContext context) {
    final theme = Theme.of(context);

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.l10n.loginWelcomeBack,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.loginSubtitle,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          if (widget.sessionExpired) ...[
            const SizedBox(height: 20),
            ErrorState(message: context.l10n.sessionExpired),
          ],
          if (_errorMessage != null) ...[
            const SizedBox(height: 20),
            Semantics(
              liveRegion: true,
              child: Text(
                _errorMessage!,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          ],
          const SizedBox(height: 28),
          AutofillGroup(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _usernameController,
                    enabled: !_isSubmitting,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.username],
                    textDirection: TextDirection.ltr,
                    decoration: InputDecoration(
                      labelText: context.l10n.username,
                      prefixIcon: const Icon(Icons.person_outline),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? context.l10n.enterUsername
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordController,
                    enabled: !_isSubmitting,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    textDirection: TextDirection.ltr,
                    onFieldSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      labelText: context.l10n.password,
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        tooltip: _obscurePassword
                            ? context.l10n.showPassword
                            : context.l10n.hidePassword,
                        onPressed: _isSubmitting
                            ? null
                            : () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                    validator: (value) => value == null || value.isEmpty
                        ? context.l10n.enterPassword
                        : null,
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _isSubmitting ? null : _submit,
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(context.l10n.signIn),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginBrandPanel extends StatelessWidget {
  const _LoginBrandPanel();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Stack(
      key: const ValueKey('login-desktop-brand-panel'),
      clipBehavior: Clip.hardEdge,
      children: [
        const PositionedDirectional(
          top: -110,
          end: -80,
          child: _BrandDecoration(size: 300, opacity: 0.08),
        ),
        const PositionedDirectional(
          bottom: -155,
          start: -100,
          child: _BrandDecoration(size: 340, opacity: 0.07),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [
                theme.colorScheme.primary,
                Color.lerp(theme.colorScheme.primary, Colors.black, 0.24)!,
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const BrandLockup(logoHeight: 48),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        context.l10n.loginBrandTitle,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 104,
                      height: 104,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.22),
                        ),
                      ),
                      child: const Icon(
                        Icons.inventory_2_outlined,
                        color: Colors.white,
                        size: 48,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      context.l10n.loginBrandHeadline,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      context.l10n.loginBrandDescription,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: Colors.white.withValues(alpha: 0.84),
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
                Text(
                  context.l10n.loginBrandFooter,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: Colors.white.withValues(alpha: 0.76),
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BrandDecoration extends StatelessWidget {
  const _BrandDecoration({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white.withValues(alpha: opacity)),
    ),
  );
}

class _LanguageMenu extends StatelessWidget {
  const _LanguageMenu({required this.locale, required this.onSelected});

  final Locale locale;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
    tooltip: context.l10n.settingsLanguage,
    icon: const Icon(Icons.language),
    onSelected: onSelected,
    itemBuilder: (context) => [
      _languageItem(context, 'en', context.l10n.english),
      _languageItem(context, 'ar', context.l10n.arabic),
    ],
  );

  PopupMenuItem<String> _languageItem(
    BuildContext context,
    String languageCode,
    String label,
  ) => PopupMenuItem(
    value: languageCode,
    child: Row(
      children: [
        Expanded(child: Text(label)),
        if (locale.languageCode == languageCode)
          Icon(
            Icons.check,
            size: 18,
            color: Theme.of(context).colorScheme.primary,
          ),
      ],
    ),
  );
}
