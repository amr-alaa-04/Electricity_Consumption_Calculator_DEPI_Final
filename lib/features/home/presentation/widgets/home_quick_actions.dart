import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_icon_tile.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class HomeQuickActions extends StatelessWidget {
  const HomeQuickActions({
    required this.l10n,
    required this.onRecordReadingPressed,
    this.onScanMeterPressed,
    this.onVoiceReadingPressed,
    this.onCalculateBillPressed,
    this.isDigitalPrepaid = false,
    this.onAppliancesPressed,
    this.onBudgetPressed,
    this.onTariffPressed,
    super.key,
  });

  final AppLocalizations l10n;
  final VoidCallback onRecordReadingPressed;
  final VoidCallback? onScanMeterPressed;
  final VoidCallback? onVoiceReadingPressed;
  final VoidCallback? onCalculateBillPressed;
  final bool isDigitalPrepaid;
  final VoidCallback? onAppliancesPressed;
  final VoidCallback? onBudgetPressed;
  final VoidCallback? onTariffPressed;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.micro),
        child: Row(
          children: [
            Expanded(
              child: Text(
                l10n.homeQuickActions,
                style: AppTypography.textTheme.titleLarge?.copyWith(
                  color: AppColorPalette.of(context).primary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.small),
            Text(
              l10n.homeMore,
              style: AppTypography.textTheme.labelSmall?.copyWith(
                color: AppColorPalette.of(context).secondary,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.small),
      LayoutBuilder(
        builder: (context, constraints) {
          final tileWidth = (constraints.maxWidth - AppSpacing.small * 3) / 4;
          final isArabic = Localizations.localeOf(context).languageCode == 'ar';
          if (isDigitalPrepaid) {
            return Row(
              children: [
                _QuickAction(
                  tileWidth,
                  Icons.kitchen_outlined,
                  l10n.homeNavAppliances,
                  onPressed: onAppliancesPressed,
                ),
                const SizedBox(width: AppSpacing.small),
                _QuickAction(
                  tileWidth,
                  Icons.account_balance_wallet_outlined,
                  isArabic ? 'الميزانية' : 'Budget',
                  onPressed: onBudgetPressed,
                ),
                const SizedBox(width: AppSpacing.small),
                _QuickAction(
                  tileWidth,
                  Icons.receipt_long_outlined,
                  isArabic ? 'الشرائح' : 'Tariffs',
                  onPressed: onTariffPressed,
                ),
                const SizedBox(width: AppSpacing.small),
                _QuickAction(
                  tileWidth,
                  Icons.calculate_outlined,
                  l10n.homeActionCalculateBill,
                  onPressed: onCalculateBillPressed,
                ),
              ],
            );
          }
          return Row(
            children: [
              _QuickAction(
                tileWidth,
                Icons.edit_note,
                l10n.homeActionRecordReading,
                onPressed: onRecordReadingPressed,
              ),
              const SizedBox(width: AppSpacing.small),
              _QuickAction(
                tileWidth,
                Icons.photo_camera_outlined,
                l10n.homeActionScanMeter,
                onPressed: onScanMeterPressed,
              ),
              const SizedBox(width: AppSpacing.small),
              _QuickAction(
                tileWidth,
                Icons.mic_none,
                l10n.homeActionVoiceEntry,
                onPressed: onVoiceReadingPressed,
              ),
              const SizedBox(width: AppSpacing.small),
              _QuickAction(
                tileWidth,
                Icons.calculate_outlined,
                l10n.homeActionCalculateBill,
                onPressed: onCalculateBillPressed,
              ),
            ],
          );
        },
      ),
    ],
  );
}

class _QuickAction extends StatelessWidget {
  const _QuickAction(
    this.width,
    this.icon,
    this.label, {
    this.onPressed,
  });

  final double width;
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final card = AppSurfaceCard(
      width: width,
      padding: const EdgeInsets.all(AppSpacing.small),
      borderRadius: const BorderRadius.all(AppShapeTokens.extraLarge),
      elevation: 0.5,
      child: Column(
        children: [
          AppIconTile(
            icon: icon,
            size: 48,
            iconSize: 24,
            backgroundColor: AppColorPalette.of(context).surfaceContainer,
            iconColor: AppColorPalette.of(context).primary,
            borderRadius: const BorderRadius.all(AppShapeTokens.large),
          ),
          const SizedBox(height: AppSpacing.small - AppSpacing.micro),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTypography.textTheme.labelSmall?.copyWith(
              color: AppColorPalette.of(context).onSurface,
            ),
          ),
        ],
      ),
    );

    if (onPressed == null) return card;

    return InkWell(
      onTap: onPressed,
      borderRadius: const BorderRadius.all(AppShapeTokens.extraLarge),
      child: card,
    );
  }
}
