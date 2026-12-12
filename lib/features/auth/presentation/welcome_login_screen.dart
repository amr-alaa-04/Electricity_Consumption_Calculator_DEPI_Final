import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/app_shape_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/surfaces/app_icon_tile.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'controllers/auth_controller.dart';
import 'widgets/welcome_login_form_card.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class WelcomeLoginScreen extends StatefulWidget {
  const WelcomeLoginScreen({super.key});

  @override
  State<WelcomeLoginScreen> createState() => _WelcomeLoginScreenState();
}

class _WelcomeLoginScreenState extends State<WelcomeLoginScreen> {
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _rememberMe = true;

  AuthController get _authController => Get.isRegistered<AuthController>()
      ? Get.find<AuthController>()
      : Get.put<AuthController>(AuthController(), permanent: true);

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _navigateAfterAuth() async {
    var hasMeter = false;
    if (Get.isRegistered<AppDatabase>()) {
      final meters = await Get.find<AppDatabase>().meterDao.getAllMeters();
      hasMeter = meters.isNotEmpty;
    }
    if (!mounted) return;
    context.go(hasMeter ? '/meter-selection' : '/meter-setup');
  }

  Future<void> _handleLogin() async {
    final success = await _authController.login(
      identifier: _identifierController.text,
      password: _passwordController.text,
      rememberMe: _rememberMe,
    );
    if (!success || !mounted) return;
    await _navigateAfterAuth();
  }

  Future<void> _handleGuest() async {
    await _authController.enterGuestMode();
    if (!mounted) return;
    await _navigateAfterAuth();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = _authController;

    return Scaffold(
      key: const ValueKey('welcome-login-screen'),
      backgroundColor: AppColorPalette.of(context).background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.marginMobile,
              AppSpacing.large,
              AppSpacing.marginMobile,
              AppSpacing.large,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 448),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - AppSpacing.large * 2,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _header(context, l10n),
                      const SizedBox(height: AppSpacing.large),
                      Obx(
                        () => WelcomeLoginFormCard(
                          l10n: l10n,
                          rememberMe: _rememberMe,
                          identifierController: _identifierController,
                          passwordController: _passwordController,
                          errorText: auth.errorMessage.value,
                          isLoading: auth.isLoading.value,
                          onRememberMeChanged: (value) =>
                              setState(() => _rememberMe = value),
                          onLoginPressed: _handleLogin,
                          onGuestPressed: _handleGuest,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.medium),
                      _registerLink(l10n),
                      const SizedBox(height: AppSpacing.large),
                      _privacyNote(l10n),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, AppLocalizations l10n) => Column(
    children: [
      AppIconTile(
        icon: Icons.bolt,
        size: 80,
        iconSize: 48,
        backgroundColor: AppColorPalette.of(context).surfaceContainerLowest,
        iconColor: AppColorPalette.of(context).primary,
        borderRadius: BorderRadius.all(AppShapeTokens.large),
      ),
      const SizedBox(height: AppSpacing.small),
      Text(
        l10n.appTitle,
        textAlign: TextAlign.center,
        style: AppTypography.headlineLargeMobile.copyWith(
          color: AppColorPalette.of(context).primary,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: AppSpacing.micro),
      Text(
        l10n.welcomeSubtitle,
        textAlign: TextAlign.center,
        style: AppTypography.textTheme.bodyMedium?.copyWith(
          color: AppColorPalette.of(context).onSurfaceVariant,
        ),
      ),
    ],
  );

  Widget _registerLink(AppLocalizations l10n) => Wrap(
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AppSpacing.micro,
    children: [
      Text(
        l10n.welcomeNoAccount,
        style: AppTypography.textTheme.bodyMedium?.copyWith(
          color: AppColorPalette.of(context).onSurfaceVariant,
        ),
      ),
      TextButton(
        key: const ValueKey('welcome-create-account'),
        onPressed: () => context.push('/create-account'),
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.micro),
          foregroundColor: Theme.of(context).brightness == Brightness.dark
              ? AppColorPalette.of(context).buttonOutlinedForeground
              : AppColorPalette.of(context).secondary,
          textStyle: AppTypography.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        child: Text(l10n.welcomeCreateAccount),
      ),
    ],
  );

  Widget _privacyNote(AppLocalizations l10n) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.small,
      vertical: AppSpacing.small,
    ),
    decoration: BoxDecoration(
      color: AppColorPalette.of(context).surfaceContainer.withValues(alpha: 0.6),
      borderRadius: const BorderRadius.all(AppShapeTokens.medium),
      border: Border.all(color: AppColorPalette.of(context).outlineVariant.withValues(alpha: 0.2)),
    ),
    child: Row(
      children: [
        Icon(Icons.verified_user_outlined, size: 18, color: AppColorPalette.of(context).secondary),
        const SizedBox(width: AppSpacing.small),
        Expanded(
          child: Text(
            l10n.welcomePrivacy,
            textAlign: TextAlign.center,
            style: AppTypography.textTheme.labelSmall?.copyWith(
              color: AppColorPalette.of(context).onSurfaceVariant,
            ),
          ),
        ),
      ],
    ),
  );
}
