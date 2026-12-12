import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_shape_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/onboarding_demo_data.dart';
import 'inline_icon_label.dart';
import 'onboarding_scanner_corners.dart';
import 'onboarding_status_dot.dart';
import 'onboarding_step_indicator.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class OnboardingTrackElectricityScreen extends StatelessWidget {
  const OnboardingTrackElectricityScreen({super.key});

  static const _contentMaxWidth = 448.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColorPalette.of(context).background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, l10n),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.marginMobile,
                  vertical: AppSpacing.small,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: _contentMaxWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildMeterIllustration(context, l10n),
                        const SizedBox(height: AppSpacing.large),
                        Text(
                          l10n.onboardingTrackTitle,
                          textAlign: TextAlign.start,
                          style: AppTypography.headlineLargeMobile.copyWith(
                            color: AppColorPalette.of(context).primary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.small),
                        Text(
                          l10n.onboardingTrackDescription,
                          textAlign: TextAlign.start,
                          style: AppTypography.textTheme.bodyMedium?.copyWith(
                            color: AppColorPalette.of(context).onSurfaceVariant,
                            height: 1.55,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.medium),
                        _buildFeatureCards(context, l10n),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            _buildFooter(context, l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations l10n) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.marginMobile,
            AppSpacing.medium,
            AppSpacing.marginMobile,
            AppSpacing.small,
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColorPalette.of(context).surfaceContainerHighest,
                  borderRadius: const BorderRadius.all(AppShapeTokens.medium),
                  border: Border.all(
                    color: AppColorPalette.of(context).outlineVariant.withValues(alpha: 0.3),
                  ),
                ),
                child: Icon(
                  Icons.bolt,
                  color: AppColorPalette.of(context).primaryContainer,
                  size: 21,
                ),
              ),
              const SizedBox(width: AppSpacing.small),
              Expanded(
                child: Text(
                  l10n.appTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.textTheme.headlineSmall?.copyWith(
                    color: AppColorPalette.of(context).primary,
                  ),
                ),
              ),
              TextButton(
                key: const ValueKey('onboarding-skip'),
                onPressed: () => context.go('/welcome-login'),
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.medium,
                  ),
                  foregroundColor: AppColorPalette.of(context).primary,
                  disabledForegroundColor: Theme.of(context).brightness == Brightness.dark
                      ? AppColorPalette.of(context).buttonDisabledForeground
                      : null,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(AppShapeTokens.pill),
                  ),
                  textStyle: AppTypography.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.onboardingSkip),
                    const SizedBox(width: AppSpacing.micro),
                    Icon(Icons.chevron_right, size: 18),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMeterIllustration(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    final palette = AppColorPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final meterLabel = Text(
      l10n.onboardingCurrentMeter,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: AppTypography.textTheme.labelMedium?.copyWith(
        color: AppColorPalette.of(context).onSurfaceVariant,
      ),
    );
    final meterReading = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerEnd,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              OnboardingDemoData.meterReading,
              style: AppTypography.currencyDisplayMobile.copyWith(
                color: AppColorPalette.of(context).primary,
              ),
            ),
            const SizedBox(width: AppSpacing.micro),
            Text(
              'kWh',
              style: AppTypography.textTheme.labelSmall?.copyWith(
                color: AppColorPalette.of(context).onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );

    return Container(
      padding: const EdgeInsets.all(AppSpacing.medium),
      decoration: BoxDecoration(
        color: AppColorPalette.of(context).surfaceContainerLowest,
        borderRadius: const BorderRadius.all(AppShapeTokens.large),
        border: Border.all(
          color: AppColorPalette.of(context).outlineVariant.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColorPalette.of(context).primary.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    const OnboardingStatusDot(),
                    const SizedBox(width: AppSpacing.small),
                    Flexible(
                      child: Text(
                        l10n.onboardingOcrStatus,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.textTheme.labelSmall?.copyWith(
                          color: AppColorPalette.of(context).onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.small),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.small,
                  vertical: AppSpacing.micro,
                ),
                decoration: BoxDecoration(
                  color: AppColorPalette.of(context).surfaceContainerLow,
                  borderRadius: const BorderRadius.all(AppShapeTokens.pill),
                  border: Border.all(color: AppColorPalette.of(context).primaryFixed),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.verified,
                      color: AppColorPalette.of(context).secondary,
                      size: 16,
                    ),
                    const SizedBox(width: AppSpacing.micro),
                    Text(
                      l10n.onboardingAccuracy,
                      style: AppTypography.textTheme.labelSmall?.copyWith(
                        color: AppColorPalette.of(context).secondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.small),
            child: Divider(height: 1, color: AppColorPalette.of(context).outlineVariant),
          ),
          Container(
            padding: const EdgeInsets.all(AppSpacing.medium),
            decoration: BoxDecoration(
              color: AppColorPalette.of(context).surfaceContainerLow.withValues(alpha: 0.7),
              borderRadius: const BorderRadius.all(AppShapeTokens.medium),
              border: Border.all(
                color: AppColorPalette.of(context).outlineVariant.withValues(alpha: 0.6),
              ),
            ),
            child: Stack(
              children: [
                const Positioned.fill(child: OnboardingScannerCorners()),
                Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.small,
                        vertical: AppSpacing.medium,
                      ),
                      decoration: BoxDecoration(
                        color: AppColorPalette.of(context).surfaceContainerLowest,
                        borderRadius: const BorderRadius.all(
                          AppShapeTokens.standard,
                        ),
                        border: Border.all(
                          color: AppColorPalette.of(context).outlineVariant.withValues(
                            alpha: 0.4,
                          ),
                        ),
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          if (constraints.maxWidth < 280) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.speed,
                                      color: AppColorPalette.of(context).primary,
                                      size: 22,
                                    ),
                                    const SizedBox(width: AppSpacing.small),
                                    Expanded(child: meterLabel),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.small),
                                Align(
                                  alignment: AlignmentDirectional.centerEnd,
                                  child: meterReading,
                                ),
                              ],
                            );
                          }

                          return Row(
                            children: [
                              Icon(
                                Icons.speed,
                                color: AppColorPalette.of(context).primary,
                                size: 22,
                              ),
                              const SizedBox(width: AppSpacing.small),
                              Expanded(child: meterLabel),
                              const SizedBox(width: AppSpacing.small),
                              meterReading,
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.medium),
                    Row(
                      children: [
                        Expanded(
                          child: InlineIconLabel(
                            icon: Icons.photo_camera_outlined,
                            label: l10n.onboardingAutoRecognition,
                            color: AppColorPalette.of(context).onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.small),
                        InlineIconLabel(
                          icon: Icons.check_circle,
                          label: l10n.onboardingCaptured,
                          color: AppColorPalette.of(context).secondary,
                        ),
                      ],
                    ),
                  ],
                ),
                Positioned(
                  top: AppSpacing.large,
                  left: AppSpacing.micro,
                  right: AppSpacing.micro,
                  child: ExcludeSemantics(
                    child: Container(
                      height: 2,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            AppColorPalette.of(context).secondary,
                            Colors.transparent,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColorPalette.of(context).secondary.withValues(alpha: 0.5),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.small),
          Container(
            padding: const EdgeInsets.all(AppSpacing.small),
            decoration: BoxDecoration(
              color: palette.primaryContainer,
              borderRadius: BorderRadius.all(AppShapeTokens.medium),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColorPalette.of(context).surfaceContainerLowest.withValues(
                      alpha: 0.15,
                    ),
                    borderRadius: const BorderRadius.all(
                      AppShapeTokens.standard,
                    ),
                  ),
                  child: Icon(
                    Icons.equalizer,
                    color: isDark ? palette.primary : palette.secondaryContainer,
                    size: 19,
                  ),
                ),
                const SizedBox(width: AppSpacing.small),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.onboardingTierInstant,
                        style: AppTypography.textTheme.labelSmall?.copyWith(
                          color: AppColorPalette.of(context).onPrimaryContainer,
                        ),
                      ),
                      Text(
                        l10n.onboardingTierExampleTemplate(
                          OnboardingDemoData.exampleTierLimitKwh,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.textTheme.labelMedium?.copyWith(
                          color: isDark ? palette.onPrimaryContainer : palette.onPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.micro),
                      Text(
                        l10n.onboardingSampleTariffDisclaimer,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.textTheme.labelSmall?.copyWith(
                          color: AppColorPalette.of(context).onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.small),
                Icon(
                  Icons.trending_up,
                  color: isDark ? palette.primary : palette.secondaryContainer,
                  size: 22,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCards(BuildContext context, AppLocalizations l10n) {
    final features = [
      (
        Icons.document_scanner_outlined,
        l10n.onboardingCameraFeatureTitle,
        l10n.onboardingCameraFeatureDescription,
      ),
      (
        Icons.mic_none,
        l10n.onboardingVoiceFeatureTitle,
        l10n.onboardingVoiceFeatureDescription,
      ),
      (
        Icons.shield_outlined,
        l10n.onboardingAlertFeatureTitle,
        l10n.onboardingAlertFeatureDescription,
      ),
    ];

    return Column(
      children: [
        for (final (icon, title, description) in features) ...[
          Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.small),
            padding: const EdgeInsets.all(AppSpacing.small),
            decoration: BoxDecoration(
              color: AppColorPalette.of(context).surfaceContainerLowest,
              borderRadius: const BorderRadius.all(AppShapeTokens.medium),
              border: Border.all(
                color: AppColorPalette.of(context).outlineVariant.withValues(alpha: 0.3),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColorPalette.of(context).primary.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColorPalette.of(context).secondaryContainer.withValues(
                      alpha: 0.4,
                    ),
                    borderRadius: const BorderRadius.all(
                      AppShapeTokens.standard,
                    ),
                  ),
                  child: Icon(icon, color: AppColorPalette.of(context).secondary, size: 22),
                ),
                const SizedBox(width: AppSpacing.small),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTypography.textTheme.labelMedium?.copyWith(
                          color: AppColorPalette.of(context).onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.micro),
                      Text(
                        description,
                        style: AppTypography.textTheme.labelSmall?.copyWith(
                          color: AppColorPalette.of(context).onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildFooter(BuildContext context, AppLocalizations l10n) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.marginMobile,
            AppSpacing.small,
            AppSpacing.marginMobile,
            AppSpacing.large,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.onboardingStepCount(1, 4),
                      style: AppTypography.textTheme.labelSmall?.copyWith(
                        color: AppColorPalette.of(context).onSurfaceVariant,
                      ),
                    ),
                  ),
                  ExcludeSemantics(
                    child: Row(
                      children: [
                        for (var index = 0; index < 4; index++) ...[
                          if (index > 0) const SizedBox(width: AppSpacing.small),
                          OnboardingStepIndicator(active: index == 0),
                        ],
                      ],
                    ),
                  ),
                  Expanded(
                    child: Text(
                      l10n.onboardingAccuracyLabel,
                      textAlign: TextAlign.end,
                      style: AppTypography.textTheme.labelSmall?.copyWith(
                        color: AppColorPalette.of(context).secondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.medium),
              AppButton(
                key: const ValueKey('onboarding-next'),
                expand: true,
                onPressed: () => context.push('/onboarding/calculate-your-bill'),
                trailingIcon: Icon(Icons.arrow_forward, size: 22),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 64),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.medium,
                  ),
                  backgroundColor: AppColorPalette.of(context).primaryContainer,
                  foregroundColor: AppColorPalette.of(context).onPrimary,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(AppShapeTokens.large),
                  ),
                  elevation: 4,
                  shadowColor: AppColorPalette.of(context).primary.withValues(alpha: 0.18),
                  textStyle: AppTypography.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: Text(l10n.onboardingNext),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
