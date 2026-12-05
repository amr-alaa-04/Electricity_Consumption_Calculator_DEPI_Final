import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class ReadingDateTimeField extends StatelessWidget {
  const ReadingDateTimeField({
    required this.l10n,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final AppLocalizations l10n;
  final DateTime value;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final materialLocalizations = MaterialLocalizations.of(context);
    final date = materialLocalizations.formatMediumDate(value);
    final time = materialLocalizations.formatTimeOfDay(TimeOfDay.fromDateTime(value));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.micro),
          child: Text(
            l10n.readingsDateTimeLabel,
            style: AppTypography.textTheme.labelSmall?.copyWith(
              color: AppColorPalette.of(context).onSurfaceVariant,
            ),
          ),
        ),
        Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.small),
          decoration: BoxDecoration(
            color: AppColorPalette.of(context).surfaceContainerLowest,
            border: Border.all(
              color: AppColorPalette.of(context).outlineVariant.withValues(alpha: 0.4),
            ),
            borderRadius: const BorderRadius.all(AppShapeTokens.medium),
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.small,
            runSpacing: AppSpacing.small,
            children: [
              Semantics(
                button: true,
                label: l10n.readingsSelectDate,
                child: InkWell(
                  key: const ValueKey('reading-date-picker'),
                  onTap: () => _pickDate(context),
                  borderRadius: const BorderRadius.all(AppShapeTokens.small),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.small),
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.small,
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 18,
                          color: AppColorPalette.of(context).primary,
                        ),
                        Text(
                          date,
                          style: AppTypography.textTheme.bodyMedium?.copyWith(
                            color: AppColorPalette.of(context).onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('•', style: TextStyle(color: AppColorPalette.of(context).outlineVariant)),
                  const SizedBox(width: AppSpacing.small),
                  Semantics(
                    button: true,
                    label: l10n.readingsSelectTime,
                    child: InkWell(
                      key: const ValueKey('reading-time-picker'),
                      onTap: () => _pickTime(context),
                      borderRadius: const BorderRadius.all(AppShapeTokens.small),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.small),
                        child: Text(
                          time,
                          style: AppTypography.textTheme.bodyMedium?.copyWith(
                            color: AppColorPalette.of(context).onSurface,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.small),
                  Icon(
                    Icons.edit_calendar,
                    size: 18,
                    color: AppColorPalette.of(context).onSurfaceVariant,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: value,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selected == null || !context.mounted) return;

    onChanged(
      DateTime(selected.year, selected.month, selected.day, value.hour, value.minute),
    );
  }

  Future<void> _pickTime(BuildContext context) async {
    final selected = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(value),
    );
    if (selected == null || !context.mounted) return;

    onChanged(
      DateTime(value.year, value.month, value.day, selected.hour, selected.minute),
    );
  }
}
