import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_color_palette.dart';
import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../controllers/auth_controller.dart';

/// Guards access to the local-only Budget feature so only signed-in users
/// can open it, prompting Guest users to sign in or create an account.
class BudgetAuthGuard {
  const BudgetAuthGuard._();

  static bool isAuthorized() {
    if (!Get.isRegistered<AuthController>()) return false;
    return Get.find<AuthController>().canAccessBudget;
  }

  /// Navigates to `/budget` if authenticated; otherwise shows a sign-in dialog.
  static Future<void> navigateToBudget(
    BuildContext context, {
    bool push = false,
  }) async {
    if (isAuthorized()) {
      if (push) {
        await context.push('/budget');
      } else {
        context.go('/budget');
      }
      return;
    }

    await showSignInRequiredDialog(context);
  }

  /// Displays a clear prompt explaining that Budget requires an account.
  static Future<void> showSignInRequiredDialog(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final palette = AppColorPalette.of(context);

    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const ValueKey('budget-auth-required-dialog'),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(AppShapeTokens.large),
        ),
        icon: Icon(
          Icons.lock_outline_rounded,
          size: 36,
          color: palette.primary,
        ),
        title: Text(
          isArabic ? 'تسجيل الدخول مطلوب' : 'Sign In Required',
          textAlign: TextAlign.center,
          style: AppTypography.textTheme.headlineSmall?.copyWith(
            color: palette.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          isArabic
              ? 'ميزة الميزانية متاحة فقط للمستخدمين المسجلين. يرجى تسجيل الدخول أو إنشاء حساب للمتابعة.'
              : 'The Budget feature is only available to signed-in users. Please sign in or create an account to use this feature.',
          textAlign: TextAlign.center,
          style: AppTypography.textTheme.bodyMedium?.copyWith(
            color: palette.onSurfaceVariant,
          ),
        ),
        actionsAlignment: MainAxisAlignment.spaceBetween,
        actions: [
          TextButton(
            key: const ValueKey('budget-auth-cancel-button'),
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(isArabic ? 'إلغاء' : 'Cancel'),
          ),
          FilledButton.icon(
            key: const ValueKey('budget-auth-signin-button'),
            onPressed: () {
              Navigator.of(ctx).pop();
              if (context.mounted) {
                context.go('/welcome-login');
              }
            },
            icon: const Icon(Icons.login_rounded, size: 18),
            label: Text(
              isArabic ? 'تسجيل الدخول / إنشاء حساب' : 'Sign In / Sign Up',
            ),
          ),
        ],
      ),
    );
  }
}

/// Fallback gate screen shown if `/budget` is visited directly while unauthenticated.
class BudgetAuthGateScreen extends StatelessWidget {
  const BudgetAuthGateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final palette = AppColorPalette.of(context);

    return Scaffold(
      key: const ValueKey('budget-auth-gate-screen'),
      backgroundColor: palette.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.large),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 56,
                    color: palette.primary,
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  Text(
                    isArabic ? 'تسجيل الدخول مطلوب' : 'Sign In Required',
                    textAlign: TextAlign.center,
                    style: AppTypography.textTheme.headlineMedium?.copyWith(
                      color: palette.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.small),
                  Text(
                    isArabic
                        ? 'ميزة الميزانية متاحة فقط للمستخدمين المسجلين. يرجى تسجيل الدخول أو إنشاء حساب للمتابعة.'
                        : 'The Budget feature is only available to signed-in users. Please sign in or create an account to use this feature.',
                    textAlign: TextAlign.center,
                    style: AppTypography.textTheme.bodyMedium?.copyWith(
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.large),
                  FilledButton.icon(
                    key: const ValueKey('budget-gate-signin-button'),
                    onPressed: () => context.go('/welcome-login'),
                    icon: const Icon(Icons.login_rounded),
                    label: Text(
                      isArabic
                          ? 'تسجيل الدخول / إنشاء حساب'
                          : 'Sign In / Sign Up',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.small),
                  TextButton(
                    key: const ValueKey('budget-gate-back-button'),
                    onPressed: () => context.go('/main-home'),
                    child: Text(isArabic ? 'العودة للرئيسية' : 'Back to Home'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
