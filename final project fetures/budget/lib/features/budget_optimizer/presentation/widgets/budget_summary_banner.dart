import 'package:flutter/material.dart';
import '../../domain/models/optimization_result.dart';

/// Top summary banner visualizing Total Budget kWh, Baseline Reserved kWh,
/// Remaining kWh, and Deficit Warnings.
class BudgetSummaryBanner extends StatelessWidget {
  final OptimizationResult? result;
  final VoidCallback? onAdjustBaseline;

  const BudgetSummaryBanner({
    super.key,
    required this.result,
    this.onAdjustBaseline,
  });

  @override
  Widget build(BuildContext context) {
    final isDeficit = result?.isDeficit ?? false;

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDeficit
                ? [Colors.red.shade700, Colors.red.shade900]
                : [Colors.teal.shade700, Colors.teal.shade900],
          ),
        ),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Row: Title + Status Badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      isDeficit ? Icons.warning_amber_rounded : Icons.bolt_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isDeficit ? 'تنبيه: عجز في الميزانية!' : 'ملخص رصيد الطاقة الذكي',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(51),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    result?.isAutoSmartMode ?? true ? 'توزيع ذكي متزن' : 'أولوية يدوية',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            if (isDeficit) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha(64),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: Colors.amberAccent, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'الميزانية المحددة (${result?.budgetEgp.toStringAsFixed(0)} ج.م) لا تكفي لتشغيل الأحمال الأساسية الثابتة. العجز المتوقع: ${result?.deficitKwh.toStringAsFixed(1)} ك.و.س.',
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 16),

            // 3-Metric Metric Row
            Row(
              children: [
                _buildMetricItem(
                  title: 'إجمالي الميزانية',
                  value: result?.maxBudgetKwh.toStringAsFixed(1) ?? '0.0',
                  unit: 'ك.و.س',
                  subtext: '${result?.budgetEgp.toStringAsFixed(0) ?? '0'} ج.م',
                  icon: Icons.account_balance_wallet_outlined,
                ),
                _buildDivider(),
                _buildMetricItem(
                  title: 'محجوز للأساسيات',
                  value: result?.baselineReservedKwh.toStringAsFixed(1) ?? '0.0',
                  unit: 'ك.و.س',
                  subtext: 'ثلاجات وإنارة وراوتر',
                  icon: Icons.shield_outlined,
                  onTap: onAdjustBaseline,
                ),
                _buildDivider(),
                _buildMetricItem(
                  title: 'المتاح للأجهزة',
                  value: result?.availableKwhForAppliances.toStringAsFixed(1) ?? '0.0',
                  unit: 'ك.و.س',
                  subtext: 'للأجهزة المتحكم بها',
                  icon: Icons.tune_rounded,
                  highlight: true,
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Bottom Progress Bar: Usage Breakdown
            _buildConsumptionProgressBar(context),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricItem({
    required String title,
    required String value,
    required String unit,
    required String subtext,
    required IconData icon,
    bool highlight = false,
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: Colors.white70, size: 14),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      title,
                      style: const TextStyle(color: Colors.white70, fontSize: 11),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: value,
                      style: TextStyle(
                        color: highlight ? Colors.amberAccent : Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextSpan(
                      text: ' $unit',
                      style: const TextStyle(color: Colors.white70, fontSize: 10),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtext,
                style: TextStyle(
                  color: highlight ? Colors.amber.shade200 : Colors.white60,
                  fontSize: 10,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 44,
      width: 1,
      color: Colors.white.withAlpha(51),
    );
  }

  Widget _buildConsumptionProgressBar(BuildContext context) {
    final maxKwh = result?.maxBudgetKwh ?? 1.0;
    final baseline = result?.baselineReservedKwh ?? 0.0;
    final allocated = result?.totalAllocatedAppliancesKwh ?? 0.0;
    final meter = result?.currentMeterKwh ?? 0.0;

    final baselinePercent = maxKwh > 0 ? (baseline / maxKwh).clamp(0.0, 1.0) : 0.0;
    final allocatedPercent =
        maxKwh > 0 ? (allocated / maxKwh).clamp(0.0, 1.0 - baselinePercent) : 0.0;
    final meterPercent =
        maxKwh > 0 ? (meter / maxKwh).clamp(0.0, 1.0) : 0.0;

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Container(
            height: 10,
            color: Colors.white.withAlpha(64),
            child: Row(
              children: [
                if (meterPercent > 0)
                  Expanded(
                    flex: (meterPercent * 100).round(),
                    child: Container(color: Colors.deepPurpleAccent),
                  ),
                if (baselinePercent > 0)
                  Expanded(
                    flex: (baselinePercent * 100).round(),
                    child: Container(color: Colors.cyanAccent),
                  ),
                if (allocatedPercent > 0)
                  Expanded(
                    flex: (allocatedPercent * 100).round(),
                    child: Container(color: Colors.amberAccent),
                  ),
                Expanded(
                  flex: ((1.0 - (meterPercent + baselinePercent + allocatedPercent))
                              .clamp(0.0, 1.0) *
                          100)
                      .round(),
                  child: Container(color: Colors.transparent),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                _buildDot(Colors.cyanAccent),
                const SizedBox(width: 4),
                const Text('أساسيات', style: TextStyle(color: Colors.white70, fontSize: 10)),
                const SizedBox(width: 10),
                _buildDot(Colors.amberAccent),
                const SizedBox(width: 4),
                const Text('أجهزة', style: TextStyle(color: Colors.white70, fontSize: 10)),
                if (meter > 0) ...[
                  const SizedBox(width: 10),
                  _buildDot(Colors.deepPurpleAccent),
                  const SizedBox(width: 4),
                  const Text('مستهلك حالي', style: TextStyle(color: Colors.white70, fontSize: 10)),
                ],
              ],
            ),
            Text(
              'متبقي: ${(result?.leftoverKwh ?? 0).toStringAsFixed(1)} ك.و.س',
              style: const TextStyle(color: Colors.white70, fontSize: 10),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDot(Color color) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
