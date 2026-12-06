import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_icon_button.dart';
import '../../../../l10n/generated/app_localizations.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class ReadingVoiceInputInvitation extends StatelessWidget {
  const ReadingVoiceInputInvitation({
    required this.l10n,
    required this.onPressed,
    super.key,
  });

  final AppLocalizations l10n;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Container(
    key: const ValueKey('reading-voice-input-invitation'),
    padding: const EdgeInsets.all(AppSpacing.small),
    decoration: BoxDecoration(
      color: AppColorPalette.of(context).surfaceContainerLow,
      border: Border.all(color: AppColorPalette.of(context).secondary.withValues(alpha: 0.2)),
      borderRadius: const BorderRadius.all(AppShapeTokens.large),
    ),
    child: Row(
      children: [
        AppIconButton(
          icon: const Icon(Icons.mic),
          tooltip: l10n.readingsMethodVoice,
          onPressed: onPressed,
          backgroundColor: AppColorPalette.of(context).secondaryFixed,
          foregroundColor: AppColorPalette.of(context).primary,
          iconSize: 20,
        ),
        const SizedBox(width: AppSpacing.small + AppSpacing.micro),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.readingsVoiceInvitation,
                style: AppTypography.textTheme.labelSmall?.copyWith(
                  color: AppColorPalette.of(context).onSurfaceVariant,
                ),
              ),
              Text(
                l10n.readingsVoiceSamplePhrase,
                style: AppTypography.textTheme.labelMedium?.copyWith(
                  color: AppColorPalette.of(context).primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.small),
        Icon(Icons.chevron_left, size: 16, color: AppColorPalette.of(context).secondary),
      ],
    ),
  );
}
