import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class ReadingHistoryBillingPeriodSheet extends StatelessWidget {
  const ReadingHistoryBillingPeriodSheet({
    required this.l10n,
    required this.billingCycles,
    super.key,
  });

  final AppLocalizations l10n;
  final List<String> billingCycles;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.medium,
        0,
        AppSpacing.medium,
        AppSpacing.medium,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.readingHistorySelectBillingPeriod,
            style: AppTypography.textTheme.titleMedium,
          ),
          if (billingCycles.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.large),
              child: Text(
                l10n.readingHistoryNoPeriodsAvailable,
                textAlign: TextAlign.center,
              ),
            )
          else
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: billingCycles.length,
                itemBuilder: (context, index) {
                  final cycle = billingCycles[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.calendar_month_outlined,
                      color: AppColorPalette.of(context).secondary,
                    ),
                    title: Text(cycle),
                    onTap: () => Navigator.of(context).pop(cycle),
                  );
                },
              ),
            ),
        ],
      ),
    ),
  );
}
