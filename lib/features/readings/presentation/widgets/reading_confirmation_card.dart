import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/inputs/app_text_field.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../controllers/reading_confirmation_controller.dart';
import 'reading_comparison_summary.dart';
import 'reading_date_time_field.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class ReadingConfirmationCard extends StatelessWidget {
  const ReadingConfirmationCard({
    required this.l10n,
    required this.initialReading,
    required this.previousReading,
    required this.consumptionDifference,
    required this.consumptionTier,
    required this.previousReadingDate,
    required this.initialRecordedAt,
    required this.initialNotes,
    this.onReadingChanged,
    super.key,
  });

  final AppLocalizations l10n;
  final String initialReading;
  final String previousReading;
  final String consumptionDifference;
  final String consumptionTier;
  final DateTime previousReadingDate;
  final DateTime initialRecordedAt;
  final String initialNotes;
  final ValueChanged<String>? onReadingChanged;

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ReadingConfirmationController>()) {
      ReadingConfirmationBinding(
        initialReading: initialReading,
        initialNotes: initialNotes,
        initialRecordedAt: initialRecordedAt,
      ).dependencies();
    }
    final controller = Get.find<ReadingConfirmationController>()
      ..syncExternalInputs(
        initialReading: initialReading,
        initialNotes: initialNotes,
      );

    return AppSurfaceCard(
      key: const ValueKey('reading-confirmation-card'),
      padding: const EdgeInsets.all(AppSpacing.medium),
      borderRadius: const BorderRadius.all(AppShapeTokens.large),
      elevation: 0.5,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _currentReadingHeader(context, l10n),
          const SizedBox(height: AppSpacing.micro + 2),
          _currentReadingField(context, l10n, controller.readingController),
          const SizedBox(height: AppSpacing.medium),
          ReadingComparisonSummary(
            l10n: l10n,
            previousReading: previousReading,
            consumptionDifference: consumptionDifference,
            consumptionTier: consumptionTier,
            previousReadingDate: previousReadingDate,
          ),
          const SizedBox(height: AppSpacing.medium),
          _verificationBadge(context, l10n),
          const SizedBox(height: AppSpacing.medium),
          Obx(
            () => ReadingDateTimeField(
              l10n: l10n,
              value: controller.recordedAt.value,
              onChanged: controller.updateRecordedAt,
            ),
          ),
          const SizedBox(height: AppSpacing.medium),
          _notesField(context, l10n, controller.notesController),
        ],
      ),
    );
  }

  Widget _currentReadingHeader(BuildContext context, AppLocalizations l10n) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AppSpacing.small,
    runSpacing: AppSpacing.micro,
    children: [
      Text(
        l10n.readingsCurrentReading,
        style: AppTypography.textTheme.labelLarge?.copyWith(
          color: AppColorPalette.of(context).primary,
          fontWeight: FontWeight.w700,
        ),
      ),
      Text(
        l10n.readingsEditableManually,
        style: AppTypography.textTheme.labelSmall?.copyWith(
          color: AppColorPalette.of(context).secondary,
        ),
      ),
    ],
  );

  Widget _currentReadingField(
    BuildContext context,
    AppLocalizations l10n,
    TextEditingController readingController,
  ) => TextField(
    key: const ValueKey('reading-current-value'),
    controller: readingController,
    onChanged: onReadingChanged,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    textDirection: TextDirection.ltr,
    textAlign: TextAlign.end,
    style: AppTypography.textTheme.headlineLarge?.copyWith(
      color: AppColorPalette.of(context).primary,
      fontWeight: FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
    decoration: InputDecoration(
      filled: true,
      fillColor: AppColorPalette.of(context).surfaceContainerLow,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.medium,
        vertical: AppSpacing.small + AppSpacing.micro,
      ),
      suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      suffixIcon: Padding(
        padding: const EdgeInsetsDirectional.only(
          start: AppSpacing.small,
          end: AppSpacing.medium,
          top: AppSpacing.small,
          bottom: AppSpacing.small,
        ),
        child: _unitBadge(context, l10n),
      ),
      border: _readingInputBorder(AppColorPalette.of(context).secondary.withValues(alpha: 0.3)),
      enabledBorder: _readingInputBorder(
        AppColorPalette.of(context).secondary.withValues(alpha: 0.3),
      ),
      focusedBorder: _readingInputBorder(AppColorPalette.of(context).secondary, width: 2),
    ),
  );

  Widget _unitBadge(BuildContext context, AppLocalizations l10n) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColorPalette.of(context).surfaceContainerHigh,
      border: Border.all(color: AppColorPalette.of(context).outlineVariant.withValues(alpha: 0.3)),
      borderRadius: const BorderRadius.all(AppShapeTokens.medium),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.small + AppSpacing.micro,
        vertical: AppSpacing.micro,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.homeEnergyUnit,
            style: AppTypography.textTheme.labelLarge?.copyWith(
              color: AppColorPalette.of(context).primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: AppSpacing.micro),
          Text(
            l10n.readingsEnergyUnitParenthetical,
            style: AppTypography.textTheme.labelSmall?.copyWith(
              color: AppColorPalette.of(context).onSurfaceVariant,
            ),
          ),
        ],
      ),
    ),
  );

  OutlineInputBorder _readingInputBorder(Color color, {double width = 1}) => OutlineInputBorder(
    borderRadius: const BorderRadius.all(AppShapeTokens.medium),
    borderSide: BorderSide(color: color, width: width),
  );

  Widget _verificationBadge(BuildContext context, AppLocalizations l10n) => Container(
    padding: const EdgeInsets.all(AppSpacing.small + AppSpacing.micro),
    decoration: BoxDecoration(
      color: AppColorPalette.of(context).secondaryContainer.withValues(alpha: 0.4),
      border: Border.all(color: AppColorPalette.of(context).secondaryFixed),
      borderRadius: const BorderRadius.all(AppShapeTokens.medium),
    ),
    child: Row(
      children: [
        Icon(Icons.verified, size: 20, color: AppColorPalette.of(context).secondary),
        const SizedBox(width: AppSpacing.small),
        Expanded(
          child: Text(
            l10n.readingsVerificationStatus,
            style: AppTypography.textTheme.labelMedium?.copyWith(
              color: AppColorPalette.of(context).primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _notesField(
    BuildContext context,
    AppLocalizations l10n,
    TextEditingController notesController,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.micro),
        child: Text(
          l10n.readingsNotesLabel,
          style: AppTypography.textTheme.labelSmall?.copyWith(
            color: AppColorPalette.of(context).onSurfaceVariant,
          ),
        ),
      ),
      AppTextField(
        key: const ValueKey('reading-notes'),
        controller: notesController,
        hintText: l10n.readingsNotesHint,
        textInputAction: TextInputAction.done,
        suffixIcon: const Icon(Icons.sticky_note_2_outlined),
      ),
    ],
  );
}
