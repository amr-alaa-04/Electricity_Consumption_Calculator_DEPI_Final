import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/database/active_meter_controller.dart';
import '../../../../core/theme/app_color_palette.dart';
import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../readings/presentation/widgets/meter_switcher_sheet.dart';

/// Displays the currently active meter and a Switch / Manage Meters action
/// inside [SettingsScreen].
class SettingsMetersSection extends StatelessWidget {
  const SettingsMetersSection({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ActiveMeterController>()) {
      Get.put<ActiveMeterController>(ActiveMeterController(), permanent: true);
    }
    final meterCtrl = Get.find<ActiveMeterController>();
    final palette = AppColorPalette.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.micro),
          child: Text(
            isArabic ? 'العداد النشط / عداداتي' : 'Active Meter / My Meters',
            style: AppTypography.textTheme.titleSmall?.copyWith(
              color: palette.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.small),
        AppSurfaceCard(
          key: const ValueKey('settings-active-meter-card'),
          padding: const EdgeInsets.all(AppSpacing.medium),
          borderRadius: const BorderRadius.all(AppShapeTokens.extraLarge),
          borderColor: palette.primary.withValues(alpha: 0.12),
          elevation: 1,
          child: Obx(() {
            final active = meterCtrl.activeMeter.value;
            final isDigital = meterCtrl.isDigitalPrepaid;
            final meterName = (active?.label.isNotEmpty ?? false)
                ? active!.label
                : (isArabic ? 'لا يوجد عداد نشط' : 'No active meter');

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: palette.secondaryContainer.withValues(alpha: 0.5),
                        borderRadius: const BorderRadius.all(
                          AppShapeTokens.medium,
                        ),
                      ),
                      child: Icon(
                        isDigital
                            ? Icons.credit_card_outlined
                            : Icons.speed_outlined,
                        color: palette.secondary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.small),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            meterName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.textTheme.titleMedium?.copyWith(
                              color: palette.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (active != null) ...[
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.small,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: palette.surfaceContainerHigh,
                                borderRadius: const BorderRadius.all(
                                  AppShapeTokens.pill,
                                ),
                              ),
                              child: Text(
                                isDigital
                                    ? (isArabic
                                          ? 'عداد ديجيتال مسبق الدفع'
                                          : 'Digital Prepaid Meter')
                                    : (isArabic
                                          ? 'عداد ميكانيكي'
                                          : 'Mechanical Meter'),
                                style: AppTypography.textTheme.labelSmall
                                    ?.copyWith(
                                      color: palette.secondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.medium),
                OutlinedButton.icon(
                  key: const ValueKey('settings-switch-manage-meters'),
                  onPressed: () => MeterSwitcherSheet.show(context),
                  icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                  label: Text(
                    isArabic
                        ? 'تبديل / إدارة العدادات'
                        : 'Switch / Manage Meters',
                  ),
                ),
              ],
            );
          }),
        ),
      ],
    );
  }
}
