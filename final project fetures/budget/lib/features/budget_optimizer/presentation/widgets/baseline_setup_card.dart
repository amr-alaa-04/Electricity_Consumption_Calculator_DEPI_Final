import 'package:flutter/material.dart';
import '../../domain/models/household_baseline.dart';

/// Quick House Baseline Setup Card with stepper counters (+/-) for fridges,
/// rooms/lamps, phones, laptops, routers, and standby vampire load.
class BaselineSetupCard extends StatefulWidget {
  final HouseholdBaseline baseline;
  final ValueChanged<HouseholdBaseline> onBaselineChanged;

  const BaselineSetupCard({
    super.key,
    required this.baseline,
    required this.onBaselineChanged,
  });

  @override
  State<BaselineSetupCard> createState() => _BaselineSetupCardState();
}

class _BaselineSetupCardState extends State<BaselineSetupCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final b = widget.baseline;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header: Title & Total Reserved Badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.teal.shade50,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.home_outlined, color: Colors.teal.shade800, size: 22),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'الأحمال الثابتة والأساسية',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${b.dailyBaselineKwh.toStringAsFixed(2)} ك.و.س/يومياً (~${b.baselineReservedKwh.toStringAsFixed(1)} ك.و.س/شهر)',
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ],
                ),
                IconButton(
                  icon: Icon(_isExpanded ? Icons.expand_less : Icons.tune),
                  tooltip: _isExpanded ? 'إخفاء التفاصيل' : 'تعديل الأحمال الأساسية',
                  onPressed: () {
                    setState(() {
                      _isExpanded = !_isExpanded;
                    });
                  },
                ),
              ],
            ),

            if (_isExpanded) ...[
              const Divider(height: 24),

              // 1. Fridges & Deep Freezers (2.2 kWh/day each)
              _buildStepperRow(
                icon: Icons.kitchen_outlined,
                title: 'الثلاجات والديب فريزر',
                subtitle: '2.2 ك.و.س لكل ثلاجة يومياً (تشغيل مستمر)',
                value: b.fridgesCount,
                min: 0,
                max: 10,
                onChanged: (val) {
                  widget.onBaselineChanged(b.copyWith(fridgesCount: val));
                },
              ),

              const SizedBox(height: 12),

              // 2. Active Lamps / Rooms
              _buildStepperRow(
                icon: Icons.lightbulb_outline,
                title: 'المصابيح النشطة (LED)',
                subtitle: '${b.lampWatt.toInt()} واط × ${b.lampHoursPerDay.toInt()} ساعات يومياً لكل لمبة',
                value: b.activeLampsCount,
                min: 0,
                max: 50,
                onChanged: (val) {
                  widget.onBaselineChanged(b.copyWith(activeLampsCount: val));
                },
              ),

              const SizedBox(height: 12),

              // 3. Wi-Fi Routers (0.25 kWh/day each)
              _buildStepperRow(
                icon: Icons.router_outlined,
                title: 'راوتر الإنترنت المنزلي',
                subtitle: '0.25 ك.و.س يومياً (يعمل 24 ساعة)',
                value: b.routersCount,
                min: 0,
                max: 5,
                onChanged: (val) {
                  widget.onBaselineChanged(b.copyWith(routersCount: val));
                },
              ),

              const SizedBox(height: 12),

              // 4. Smartphone Chargers (0.018 kWh/day each)
              _buildStepperRow(
                icon: Icons.smartphone_outlined,
                title: 'شواحن الهواتف المحمولة',
                subtitle: '0.018 ك.و.س لكل شحنة هاتف يومياً',
                value: b.phonesCount,
                min: 0,
                max: 15,
                onChanged: (val) {
                  widget.onBaselineChanged(b.copyWith(phonesCount: val));
                },
              ),

              const SizedBox(height: 12),

              // 5. Laptops (0.18 kWh/day each)
              _buildStepperRow(
                icon: Icons.laptop_outlined,
                title: 'أجهزة اللابتوب',
                subtitle: '0.18 ك.و.س لكل لابتوب يومياً',
                value: b.laptopsCount,
                min: 0,
                max: 10,
                onChanged: (val) {
                  widget.onBaselineChanged(b.copyWith(laptopsCount: val));
                },
              ),

              const SizedBox(height: 14),

              // 6. Standby Vampire Load Slider (0.1 - 0.5 kWh/day)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'حمل الأجهزة في وضع الاستعداد (Vampire Load):',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '${b.standbyVampireLoadKwhPerDay.toStringAsFixed(2)} ك.و.س/يوم',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal.shade700,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: b.standbyVampireLoadKwhPerDay,
                    min: 0.1,
                    max: 0.5,
                    divisions: 8,
                    label: '${b.standbyVampireLoadKwhPerDay.toStringAsFixed(2)} ك.و.س',
                    onChanged: (val) {
                      widget.onBaselineChanged(
                        b.copyWith(standbyVampireLoadKwhPerDay: val),
                      );
                    },
                  ),
                ],
              ),

              // 7. Days Remaining in Month
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'الأيام المتبقية في دورة الفاتورة:',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  Row(
                    children: [
                      IconButton.filledTonal(
                        iconSize: 18,
                        icon: const Icon(Icons.remove),
                        onPressed: b.remainingDaysInMonth > 1
                            ? () => widget.onBaselineChanged(
                                  b.copyWith(
                                    remainingDaysInMonth: b.remainingDaysInMonth - 1,
                                  ),
                                )
                            : null,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          '${b.remainingDaysInMonth} يوم',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      IconButton.filledTonal(
                        iconSize: 18,
                        icon: const Icon(Icons.add),
                        onPressed: b.remainingDaysInMonth < 31
                            ? () => widget.onBaselineChanged(
                                  b.copyWith(
                                    remainingDaysInMonth: b.remainingDaysInMonth + 1,
                                  ),
                                )
                            : null,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStepperRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required int value,
    required int min,
    required int max,
    required ValueChanged<int> onChanged,
  }) {
    return Row(
      children: [
        Icon(icon, color: Colors.teal.shade600, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              Text(
                subtitle,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton.filledTonal(
              iconSize: 16,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.remove),
              onPressed: value > min ? () => onChanged(value - 1) : null,
            ),
            SizedBox(
              width: 32,
              child: Text(
                '$value',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
            IconButton.filledTonal(
              iconSize: 16,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.add),
              onPressed: value < max ? () => onChanged(value + 1) : null,
            ),
          ],
        ),
      ],
    );
  }
}
