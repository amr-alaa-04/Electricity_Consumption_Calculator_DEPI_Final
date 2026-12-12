import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/navigation/app_navigation.dart';
import '../../../core/theme/app_shape_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/surfaces/app_icon_tile.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'controllers/auth_controller.dart';
import 'widgets/create_account_form_card.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  AuthController get _authController => Get.isRegistered<AuthController>()
      ? Get.find<AuthController>()
      : Get.put<AuthController>(AuthController(), permanent: true);

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp() async {
    final success = await _authController.signUp(
      fullName: _fullNameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      password: _passwordController.text,
      confirmPassword: _confirmPasswordController.text,
    );
    if (!success || !mounted) return;
    var hasMeter = false;
    if (Get.isRegistered<AppDatabase>()) {
      final meters = await Get.find<AppDatabase>().meterDao.getAllMeters();
      hasMeter = meters.isNotEmpty;
    }
    if (!mounted) return;
    context.go(hasMeter ? '/meter-selection' : '/meter-setup');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = _authController;

    return Scaffold(
      key: const ValueKey('create-account-screen'),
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
                      _brandHeader(context, l10n),
                      const SizedBox(height: AppSpacing.large),
                      Obx(
                        () => CreateAccountFormCard(
                          l10n: l10n,
                          fullNameController: _fullNameController,
                          emailController: _emailController,
                          phoneController: _phoneController,
                          passwordController: _passwordController,
                          confirmPasswordController: _confirmPasswordController,
                          errorText: auth.errorMessage.value,
                          isLoading: auth.isLoading.value,
                          onSubmitPressed: _handleSignUp,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.medium),
                      _backToLogin(context, l10n),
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

  Widget _brandHeader(BuildContext context, AppLocalizations l10n) => Column(
    children: [
      AppIconTile(
        icon: Icons.bolt,
        size: 72,
        iconSize: 42,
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

  Widget _backToLogin(BuildContext context, AppLocalizations l10n) => TextButton(
    key: const ValueKey('create-account-back-to-login'),
    onPressed: () => AppNavigation.popOrGo(context, '/welcome-login'),
    style: TextButton.styleFrom(
      minimumSize: const Size(0, 44),
      foregroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColorPalette.of(context).buttonOutlinedForeground
          : AppColorPalette.of(context).secondary,
      textStyle: AppTypography.textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w700,
      ),
    ),
    child: Text(l10n.createAccountBackToLogin),
  );
}
