import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/navigation/app_navigation.dart';
import '../../../core/theme/app_shape_tokens.dart';
import '../../../core/widgets/navigation/app_bottom_navigation_bar.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/entities/tariff_management_data.dart';
import 'controllers/tariff_management_controller.dart';
import 'widgets/tariff_date_range_bill_card.dart';
import 'widgets/tariff_management_disclaimer.dart';
import 'widgets/tariff_management_header.dart';
import 'widgets/tariff_management_model_card.dart';
import 'widgets/tariff_management_tier_section.dart';
import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class TariffManagementScreen extends StatelessWidget {
  const TariffManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = AppColorPalette.of(context);
    final controller = Get.isRegistered<TariffManagementController>()
        ? Get.find<TariffManagementController>()
        : Get.put<TariffManagementController>(TariffManagementController());

    return Scaffold(
      key: const ValueKey('tariff-management-screen'),
      backgroundColor: palette.background,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) => Center(
            child: SizedBox(
              width: constraints.maxWidth > 480 ? 480 : constraints.maxWidth,
              child: Column(
                children: [
                  Obx(
                    () => TariffManagementHeader(
                      l10n: l10n,
                      activeMeterName: controller.activeMeterName.value,
                      isDigitalPrepaid: controller.isDigitalPrepaid.value,
                      onBackPressed: () =>
                          AppNavigation.popOrGo(context, '/settings'),
                    ),
                  ),
                  Expanded(
                    child: Obx(() {
                      final data = controller.data.value;
                      if (controller.isLoading.value && data == null) {
                        return Center(
                          child: CircularProgressIndicator(
                            color: palette.primary,
                          ),
                        );
                      }
                      if (controller.hasError.value && data == null) {
                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.error_outline, color: palette.error, size: 40),
                              const SizedBox(height: AppSpacing.small),
                              FilledButton(
                                onPressed: controller.loadTariffData,
                                child: Text(l10n.retry),
                              ),
                            ],
                          ),
                        );
                      }
                      if (data == null) {
                        return const SizedBox.shrink();
                      }
                      return _TariffManagementContent(
                        l10n: l10n,
                        data: data,
                        isDigitalPrepaid: controller.isDigitalPrepaid.value,
                      );
                    }),
                  ),
                  AppBottomNavigationBar.primary(context, currentIndex: 4),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TariffManagementContent extends StatelessWidget {
  const _TariffManagementContent({
    required this.l10n,
    required this.data,
    required this.isDigitalPrepaid,
  });

  final AppLocalizations l10n;
  final TariffManagementData data;
  final bool isDigitalPrepaid;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    key: const ValueKey('tariff-management-scroll'),
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.gutter,
      AppSpacing.medium,
      AppSpacing.gutter,
      AppSpacing.large,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TariffManagementDisclaimer(l10n: l10n),
        const SizedBox(height: AppSpacing.medium),
        TariffManagementModelCard(l10n: l10n, data: data),
        if (!isDigitalPrepaid) ...[
          const SizedBox(height: AppSpacing.medium),
          const TariffDateRangeBillCard(),
        ],
        const SizedBox(height: AppSpacing.medium),
        TariffManagementTierSection(
          l10n: l10n,
          tierCount: data.totalTierCount,
          tiers: data.tiers,
        ),
      ],
    ),
  );
}
