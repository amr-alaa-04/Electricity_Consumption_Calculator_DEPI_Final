import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_color_palette.dart';
import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import 'widgets/meter_setup_form_sheet.dart';

/// Post-login onboarding screen when the user has not registered any meter yet.
class MeterSetupScreen extends StatelessWidget {
  const MeterSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppColorPalette.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      key: const ValueKey('meter-setup-screen'),
      backgroundColor: palette.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.large),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: palette.primaryContainer.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.electric_meter_outlined,
                      size: 34,
                      color: palette.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  Text(
                    isArabic ? 'أضف عدادك الأول' : 'Create Your First Meter',
                    style: AppTypography.textTheme.headlineMedium?.copyWith(
                      color: palette.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.small),
                  Text(
                    isArabic
                        ? 'أدخل بيانات عداد الكهرباء لتتبع قراءاتك وفاتورتك بدقة.'
                        : 'Enter your electricity meter details to start tracking readings and bills.',
                    style: AppTypography.textTheme.bodyMedium?.copyWith(
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.large),
                  AppSurfaceCard(
                    padding: const EdgeInsets.all(AppSpacing.medium),
                    borderRadius: const BorderRadius.all(AppShapeTokens.extraLarge),
                    elevation: 1,
                    child: MeterSetupForm(
                      onMeterCreated: (_) {
                        if (context.mounted) {
                          context.go('/main-home');
                        }
                      },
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
}
