import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/active_meter_controller.dart';
import '../../../core/navigation/app_navigation.dart';
import '../../../core/theme/app_shape_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/navigation/app_bottom_navigation_bar.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/entities/bill_breakdown_summary.dart';
import '../domain/entities/bill_saving_insight_data.dart';
import '../domain/entities/bill_tariff_tier.dart';
import '../domain/entities/bill_fees_breakdown_data.dart';
import 'controllers/bill_breakdown_controller.dart';
import 'widgets/bill_regulatory_disclaimer.dart';
import 'widgets/bill_saving_insight.dart';
import 'widgets/bill_summary_hero.dart';
import 'widgets/bill_breakdown_header.dart';
import 'widgets/bill_tariff_tier_card.dart';
import 'widgets/bill_fees_breakdown.dart';
import 'widgets/bill_breakdown_actions.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class BillBreakdownScreen extends StatelessWidget {
  const BillBreakdownScreen({
    this.summary,
    this.savingInsight,
    this.tariffTiers,
    this.fees,
    super.key,
  });

  final BillBreakdownSummary? summary;
  final BillSavingInsightData? savingInsight;
  final List<BillTariffTier>? tariffTiers;
  final BillFeesBreakdownData? fees;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    if (!Get.isRegistered<BillBreakdownController>()) {
      BillBreakdownBinding().dependencies();
    }
    final controller = Get.find<BillBreakdownController>();

    return Scaffold(
      key: const ValueKey('bill-breakdown-screen'),
      backgroundColor: AppColorPalette.of(context).background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Column(
              children: [
                BillBreakdownHeader(
                  l10n: l10n,
                  onBackPressed: () => AppNavigation.popOrGo(context, '/analytics'),
                  onPdfPressed: () => _showBillExportDialog(
                    context,
                    controller.buildShareText(isArabic),
                    isArabic: isArabic,
                  ),
                  onSharePressed: () async {
                    final text = controller.buildShareText(isArabic);
                    if (text.isEmpty) return;
                    await Clipboard.setData(ClipboardData(text: text));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            isArabic
                                ? 'تم نسخ ملخص الفاتورة للمشاركة'
                                : 'Bill summary copied for sharing',
                          ),
                        ),
                      );
                  },
                ),
                Expanded(
                  child: Obx(() {
                    final controllerLoading = controller.isLoading.value;
                    final controllerHasError = controller.hasError.value;
                    final controllerSummary = controller.summary.value;
                    final controllerInsight = controller.savingInsight.value;
                    final controllerTiers = controller.tariffTiers.toList();
                    final controllerFees = controller.fees.value;

                    if (summary == null && controllerLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (summary == null && controllerHasError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.large),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.error_outline,
                                size: 44,
                                color: AppColorPalette.of(context).error,
                              ),
                              const SizedBox(height: AppSpacing.small),
                              Text(
                                isArabic
                                    ? 'تعذر تحميل تفاصيل الفاتورة'
                                    : 'Unable to load bill breakdown',
                                textAlign: TextAlign.center,
                                style: AppTypography.textTheme.titleMedium,
                              ),
                              const SizedBox(height: AppSpacing.medium),
                              FilledButton(
                                onPressed: controller.loadLiveBill,
                                child: Text(l10n.retry),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    final activeSummary = summary ?? controllerSummary;
                    final activeInsight = savingInsight ?? controllerInsight;
                    final activeTiers = tariffTiers ?? controllerTiers;
                    final activeFees = fees ?? controllerFees;

                    if (activeSummary == null ||
                        activeInsight == null ||
                        activeFees == null) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.medium,
                        AppSpacing.small + AppSpacing.micro,
                        AppSpacing.medium,
                        AppSpacing.extraLarge,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          BillRegulatoryDisclaimer(l10n: l10n),
                          const SizedBox(height: AppSpacing.medium),
                          BillSummaryHero(l10n: l10n, summary: activeSummary),
                          const SizedBox(height: AppSpacing.medium),
                          BillSavingInsight(l10n: l10n, data: activeInsight),
                          const SizedBox(height: AppSpacing.large),
                          _buildTariffBreakdown(context, l10n, activeTiers),
                          const SizedBox(height: AppSpacing.medium),
                          BillFeesBreakdown(
                            l10n: l10n,
                            data: activeFees,
                            consumptionKwh: activeSummary.usageKwh,
                          ),
                          BillBreakdownActions(
                            l10n: l10n,
                            onEditReading: () {
                              final isDigital =
                                  Get.isRegistered<ActiveMeterController>() &&
                                  Get.find<ActiveMeterController>()
                                      .isDigitalPrepaid;
                              if (isDigital) {
                                context.go('/appliances');
                              } else {
                                context.push('/readings');
                              }
                            },
                            onSaveToHistory: () async {
                              final created = await controller.saveToHistory();
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      created
                                          ? (isArabic
                                                ? 'تم حفظ ملخص الفاتورة في السجل'
                                                : 'Saved bill snapshot to history')
                                          : (isArabic
                                                ? 'أحدث قراءة محفوظة بالفعل في السجل'
                                                : 'Latest reading is already saved in history'),
                                    ),
                                  ),
                                );
                            },
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 448),
          child: AppBottomNavigationBar.primary(context, currentIndex: 3),
        ),
      ),
    );
  }

  Future<void> _showBillExportDialog(
    BuildContext context,
    String billText, {
    required bool isArabic,
  }) async {
    if (billText.isEmpty) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          isArabic
              ? 'جول — تقرير الفاتورة التقديرية'
              : 'Joule — Estimated Bill Report',
        ),
        content: SelectableText(billText),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: billText));
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: Text(isArabic ? 'نسخ' : 'Copy'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(isArabic ? 'إغلاق' : 'Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildTariffBreakdown(
    BuildContext context,
    AppLocalizations l10n,
    List<BillTariffTier> activeTiers,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.micro),
        child: Row(
          children: [
            Icon(Icons.stacked_line_chart, color: AppColorPalette.of(context).secondary),
            const SizedBox(width: AppSpacing.small - AppSpacing.micro),
            Expanded(
              child: Text(
                l10n.billBreakdownTariffSectionTitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.textTheme.headlineMedium?.copyWith(
                  color: AppColorPalette.of(context).primary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.small),
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColorPalette.of(context).surfaceContainer,
                borderRadius: const BorderRadius.all(AppShapeTokens.pill),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.small,
                  vertical: AppSpacing.micro / 2,
                ),
                child: Text(
                  l10n.billBreakdownTariffSimulationLabel,
                  style: AppTypography.textTheme.labelSmall?.copyWith(
                    color: AppColorPalette.of(context).onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.small + AppSpacing.micro),
      for (var index = 0; index < activeTiers.length; index++) ...[
        if (index > 0) const SizedBox(height: AppSpacing.small + AppSpacing.micro),
        BillTariffTierCard(
          l10n: l10n,
          tier: activeTiers[index],
        ),
      ],
    ],
  );
}
