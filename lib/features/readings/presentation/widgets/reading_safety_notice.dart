import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class ReadingSafetyNotice extends StatelessWidget {
  const ReadingSafetyNotice({required this.l10n, super.key});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.micro),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.micro - 2),
          child: Icon(Icons.info_outline, size: 16, color: AppColorPalette.of(context).secondary),
        ),
        const SizedBox(width: AppSpacing.small),
        Expanded(
          child: Text(
            l10n.readingsSafetyWarning,
            style: AppTypography.textTheme.bodySmall?.copyWith(
              color: AppColorPalette.of(context).onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ),
      ],
    ),
  );
}
