import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/savings_simulator_teaser.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class AnalyticsSavingsTeaser extends StatelessWidget {
  const AnalyticsSavingsTeaser({
    required this.l10n,
    required this.data,
    required this.onTrySimulatorPressed,
    super.key,
  });

  final AppLocalizations l10n;
  final SavingsSimulatorTeaser data;
  final VoidCallback onTrySimulatorPressed;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: const BorderRadius.all(AppShapeTokens.large),
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.centerStart,
          end: AlignmentDirectional.centerEnd,
          colors: [
            AppColorPalette.of(context).primaryContainer,
            AppColorPalette.of(context).secondary,
          ],
        ),
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            end: -32,
            top: -32,
            child: IgnorePointer(
              child: Container(
                width: 128,
                height: 128,
                decoration: BoxDecoration(
                  color: AppColorPalette.of(context).onPrimary.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.medium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.tune,
                      color: AppColorPalette.of(context).secondaryFixed,
                      size: 22,
                    ),
                    const SizedBox(width: AppSpacing.small),
                    Expanded(
                      child: Text(
                        l10n.analyticsSavingsTeaserTitle,
                        style: AppTypography.textTheme.titleLarge?.copyWith(
                          color: AppColorPalette.of(context).secondaryFixed,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.medium),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: l10n.analyticsSavingsTeaserPrefix(
                          _formatDemoNumber(
                            data.suggestedAirConditionerReductionHoursPerDay,
                          ),
                        ),
                      ),
                      TextSpan(
                        text:
                            '${_formatDemoNumber(data.potentialMonthlySavingsEgp)} ${l10n.analyticsCurrencyUnit}',
                        style: TextStyle(
                          color: AppColorPalette.of(context).secondaryFixed,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(text: l10n.analyticsSavingsTeaserSuffix),
                    ],
                  ),
                  style: AppTypography.textTheme.bodyMedium?.copyWith(
                    color: AppColorPalette.of(context).onPrimary.withValues(alpha: 0.95),
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: AppSpacing.medium),
                AppButton(
                  key: const ValueKey('analytics-savings-teaser-cta'),
                  onPressed: onTrySimulatorPressed,
                  variant: AppButtonVariant.outlined,
                  expand: true,
                  trailingIcon: const Icon(Icons.arrow_forward, size: 18),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 52),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.medium,
                    ),
                    backgroundColor: AppColorPalette.of(context).surfaceContainerLowest,
                    foregroundColor: AppColorPalette.of(context).primary,
                    side: BorderSide.none,
                    elevation: 2,
                    shadowColor: AppColorPalette.of(context).onSurface.withValues(alpha: 0.12),
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(AppShapeTokens.medium),
                    ),
                    textStyle: AppTypography.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: Flexible(
                    child: Text(
                      l10n.analyticsSavingsTeaserCta,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  String _formatDemoNumber(double value) =>
      value == value.roundToDouble() ? value.toStringAsFixed(0) : value.toStringAsFixed(1);
}
