import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/inputs/app_number_field.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../controllers/manual_reading_controller.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class ManualReadingInput extends StatelessWidget {
  const ManualReadingInput({
    required this.l10n,
    required this.onReadingConfirmed,
    super.key,
  });

  final AppLocalizations l10n;
  final ValueChanged<String> onReadingConfirmed;

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ManualReadingController>()) {
      ManualReadingBinding().dependencies();
    }
    final controller = Get.find<ManualReadingController>();

    return AppSurfaceCard(
      key: const ValueKey('manual-reading-card'),
      padding: const EdgeInsets.all(AppSpacing.medium),
      borderRadius: const BorderRadius.all(AppShapeTokens.large),
      child: Obx(
        () => Form(
          key: controller.formKey,
          autovalidateMode: controller.autovalidateMode.value,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppNumberField(
                key: const ValueKey('manual-reading-value'),
                controller: controller.readingController,
                labelText: l10n.readingsManualInputLabel,
                hintText: l10n.readingsManualInputHint,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.readingsManualInputRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.medium),
              AppButton(
                key: const ValueKey('manual-reading-confirm'),
                expand: true,
                onPressed: () => controller.confirmReading(onReadingConfirmed),
                leadingIcon: const Icon(Icons.check, size: 20),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 52),
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.medium),
                  backgroundColor: AppColorPalette.of(context).primaryContainer,
                  foregroundColor: AppColorPalette.of(context).onPrimary,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(AppShapeTokens.large),
                  ),
                  textStyle: AppTypography.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: Text(l10n.readingsManualInputConfirm),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
