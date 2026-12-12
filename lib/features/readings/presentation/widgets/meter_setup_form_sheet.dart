import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/database/active_meter_controller.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/entities/meter_entity.dart';
import '../../../../core/theme/app_color_palette.dart';
import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/inputs/app_text_field.dart';

/// Shared 2-field form for creating a new electricity meter (Name + Type).
class MeterSetupForm extends StatefulWidget {
  const MeterSetupForm({
    required this.onMeterCreated,
    this.submitLabel,
    super.key,
  });

  final ValueChanged<MeterEntity> onMeterCreated;
  final String? submitLabel;

  @override
  State<MeterSetupForm> createState() => _MeterSetupFormState();
}

class _MeterSetupFormState extends State<MeterSetupForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String _meterType = 'mechanical';
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() != true || _isSaving) return;
    setState(() => _isSaving = true);
    try {
      final now = DateTime.now();
      final name = _nameController.text.trim();
      final rng = Random.secure();
      final generatedNumber =
          '${now.microsecondsSinceEpoch % 1000000}${100 + rng.nextInt(900)}';

      MeterEntity created = MeterEntity(
        meterNumber: generatedNumber,
        label: name,
        isActive: true,
        meterType: _meterType,
        createdAt: now.millisecondsSinceEpoch,
      );

      if (Get.isRegistered<AppDatabase>()) {
        final db = Get.find<AppDatabase>();
        final meterId = await db.createMeterAndActivateAtomically(
          meterNumber: created.meterNumber,
          label: created.label,
          meterType: created.meterType,
          createdAt: created.createdAt,
        );
        created = MeterEntity(
          id: meterId,
          meterNumber: created.meterNumber,
          label: created.label,
          isActive: true,
          meterType: created.meterType,
          createdAt: created.createdAt,
        );
        if (Get.isRegistered<ActiveMeterController>()) {
          await Get.find<ActiveMeterController>().refreshMeter();
        }
      }

      if (!mounted) return;
      widget.onMeterCreated(created);
    } catch (_) {
      if (mounted) {
        final isArabic = Localizations.localeOf(context).languageCode == 'ar';
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                isArabic
                    ? 'تعذر حفظ العداد، يرجى المحاولة مرة أخرى'
                    : 'Could not save meter. Please try again.',
              ),
            ),
          );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final palette = AppColorPalette.of(context);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppTextField(
            key: const ValueKey('meter-setup-name'),
            controller: _nameController,
            labelText: isArabic ? 'اسم العداد' : 'Meter Name',
            hintText: isArabic ? 'مثال: عداد الشقة' : 'e.g. Main Apartment',
            prefixIcon: const Icon(Icons.home_outlined),
            validator: (v) => v == null || v.trim().isEmpty
                ? (isArabic ? 'مطلوب' : 'Required')
                : null,
          ),
          const SizedBox(height: AppSpacing.medium),
          Text(
            isArabic ? 'نوع العداد' : 'Meter Type',
            style: AppTypography.textTheme.labelLarge?.copyWith(
              color: palette.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.small),
          _MeterTypeOptionCard(
            key: const ValueKey('meter-type-mechanical'),
            selected: _meterType == 'mechanical',
            icon: Icons.speed_outlined,
            title: isArabic ? 'عداد ميكانيكي' : 'Mechanical Meter',
            subtitle: isArabic
                ? 'عداد ميكانيكي: يعتمد على تسجيل قراءات العداد الدورية وحساب الشرائح'
                : 'Tracks cumulative meter readings via camera, voice, or manual entry',
            onTap: () => setState(() => _meterType = 'mechanical'),
          ),
          const SizedBox(height: AppSpacing.small),
          _MeterTypeOptionCard(
            key: const ValueKey('meter-type-digital'),
            selected: _meterType == 'digital',
            icon: Icons.credit_card_outlined,
            title: isArabic
                ? 'عداد ديجيتال (مسبق الدفع)'
                : 'Digital Prepaid Meter',
            subtitle: isArabic
                ? 'عداد ديجيتال (مسبق الدفع): يعمل بالكارت ولا يتطلب تسجيل قراءات بداية'
                : 'Prepaid card meter — skips initial meter reading setup and focuses on appliances & budget',
            onTap: () => setState(() => _meterType = 'digital'),
          ),
          const SizedBox(height: AppSpacing.large),
          AppButton(
            key: const ValueKey('meter-setup-submit'),
            onPressed: _isSaving ? null : _submit,
            expand: true,
            leadingIcon: const Icon(Icons.check_circle_outline),
            child: Text(
              widget.submitLabel ??
                  (isArabic ? 'حفظ العداد والمتابعة' : 'Save Meter & Continue'),
            ),
          ),
        ],
      ),
    );
  }
}

class _MeterTypeOptionCard extends StatelessWidget {
  const _MeterTypeOptionCard({
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    super.key,
  });

  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppColorPalette.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: const BorderRadius.all(AppShapeTokens.large),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(AppSpacing.medium),
        decoration: BoxDecoration(
          color: selected
              ? palette.primaryContainer.withValues(alpha: 0.14)
              : palette.surfaceContainerLow,
          borderRadius: const BorderRadius.all(AppShapeTokens.large),
          border: Border.all(
            color: selected
                ? palette.primary
                : palette.outlineVariant.withValues(alpha: 0.3),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: selected ? palette.primary : palette.onSurfaceVariant,
            ),
            const SizedBox(width: AppSpacing.small),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.textTheme.titleSmall?.copyWith(
                      color: selected ? palette.primary : palette.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTypography.textTheme.bodySmall?.copyWith(
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? palette.primary : palette.onSurfaceVariant,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
