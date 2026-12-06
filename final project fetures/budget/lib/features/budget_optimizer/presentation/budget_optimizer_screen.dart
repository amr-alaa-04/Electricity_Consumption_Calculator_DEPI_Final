import 'package:flutter/material.dart';

import '../data/appliance_repository.dart';
import '../domain/exact_energy_optimizer.dart';
import '../domain/models/appliance.dart';
import '../domain/models/household_baseline.dart';
import '../domain/models/optimization_result.dart';
import 'widgets/add_appliance_sheet.dart';
import 'widgets/baseline_setup_card.dart';
import 'widgets/budget_summary_banner.dart';

/// Main Dashboard Screen for Smart Budget & Appliance Energy Optimizer.
class BudgetOptimizerScreen extends StatefulWidget {
  final double? initialCurrentMeterKwh;
  final ApplianceRepository? repository;

  const BudgetOptimizerScreen({
    super.key,
    this.initialCurrentMeterKwh,
    this.repository,
  });

  @override
  State<BudgetOptimizerScreen> createState() => _BudgetOptimizerScreenState();
}

class _BudgetOptimizerScreenState extends State<BudgetOptimizerScreen> {
  late ApplianceRepository _repository;
  final ExactEnergyOptimizer _optimizer = const ExactEnergyOptimizer();

  bool _isLoading = true;
  double _monthlyBudgetEgp = 400.0;
  double _currentMeterKwh = 0.0;
  bool _isAutoSmartMode = true;

  HouseholdBaseline _baseline = const HouseholdBaseline();
  List<ControllableAppliance> _appliances = [];
  OptimizationResult? _optimizationResult;

  final TextEditingController _budgetController = TextEditingController();
  final TextEditingController _meterController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _currentMeterKwh = widget.initialCurrentMeterKwh ?? 0.0;
    _initData();
  }

  Future<void> _initData() async {
    setState(() => _isLoading = true);

    if (widget.repository != null) {
      _repository = widget.repository!;
    } else {
      _repository = await ApplianceRepository.create();
    }

    // Sync tariff config in background if possible
    _repository.syncTariffConfig().ignore();

    // Load persisted state
    _baseline = await _repository.getHouseholdBaseline();
    _appliances = await _repository.getMyAppliances();
    _monthlyBudgetEgp = _repository.localStore.loadMonthlyBudget(defaultVal: 400.0);
    _isAutoSmartMode = _repository.localStore.loadIsAutoSmart(defaultVal: true);

    if (widget.initialCurrentMeterKwh != null) {
      _currentMeterKwh = widget.initialCurrentMeterKwh!;
    } else {
      _currentMeterKwh = _repository.localStore.loadCurrentMeter(defaultVal: 0.0);
    }

    _budgetController.text = _monthlyBudgetEgp.toStringAsFixed(0);
    _meterController.text = _currentMeterKwh > 0 ? _currentMeterKwh.toStringAsFixed(1) : '';

    _runOptimization();

    setState(() => _isLoading = false);
  }

  void _runOptimization() {
    final result = _optimizer.optimize(
      budgetEgp: _monthlyBudgetEgp,
      currentMeterKwh: _currentMeterKwh,
      baseline: _baseline,
      appliances: _appliances,
      isAutoSmartMode: _isAutoSmartMode,
    );

    setState(() {
      _optimizationResult = result;
    });
  }

  void _onBudgetSubmitted(String val) {
    final parsed = double.tryParse(val.trim());
    if (parsed != null && parsed >= 0) {
      setState(() {
        _monthlyBudgetEgp = parsed;
      });
      _repository.localStore.saveMonthlyBudget(parsed);
      _runOptimization();
    }
  }

  void _onMeterSubmitted(String val) {
    final parsed = double.tryParse(val.trim()) ?? 0.0;
    setState(() {
      _currentMeterKwh = parsed;
    });
    _repository.localStore.saveCurrentMeter(parsed);
    _runOptimization();
  }

  void _onAutoSmartToggled(bool value) {
    setState(() {
      _isAutoSmartMode = value;
    });
    _repository.localStore.saveIsAutoSmart(value);
    _runOptimization();
  }

  void _onBaselineChanged(HouseholdBaseline newBaseline) {
    setState(() {
      _baseline = newBaseline;
    });
    _repository.saveHouseholdBaseline(newBaseline);
    _runOptimization();
  }

  void _onReorderAppliances(int oldIndex, int newIndex) async {
    final current = await _repository.getMyAppliances();
    final item = current.removeAt(oldIndex);
    current.insert(newIndex, item);
    for (int i = 0; i < current.length; i++) {
      current[i] = current[i].copyWith(userRank: i + 1);
    }
    await _repository.saveMyAppliances(current);
    final updated = await _repository.getMyAppliances();
    setState(() {
      _appliances = updated;
    });
    _runOptimization();
  }

  void _onApplianceAdded(ControllableAppliance newApp) async {
    await _repository.addMyAppliance(newApp);
    final updated = await _repository.getMyAppliances();
    setState(() {
      _appliances = updated;
    });
    _runOptimization();
  }

  void _onDeleteAppliance(String id) async {
    await _repository.removeMyAppliance(id);
    final updated = await _repository.getMyAppliances();
    setState(() {
      _appliances = updated;
    });
    _runOptimization();
  }

  @override
  void dispose() {
    _budgetController.dispose();
    _meterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('الميزانية الذكية وتوزيع الطاقة'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'إعادة الحساب',
            onPressed: _runOptimization,
          ),
        ],
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: RefreshIndicator(
          onRefresh: _initData,
          child: CustomScrollView(
            slivers: [
              // 1. Top Summary Banner
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: BudgetSummaryBanner(
                    result: _optimizationResult,
                  ),
                ),
              ),

              // 2. Budget & Meter Reading Input Controls
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: _buildInputsCard(theme),
                ),
              ),

              // 3. Quick House Baseline Setup Card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: BaselineSetupCard(
                    baseline: _baseline,
                    onBaselineChanged: _onBaselineChanged,
                  ),
                ),
              ),

              // 4. Section Header: Smart Auto Toggle & Appliances Heading
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: _buildApplianceSectionHeader(),
                ),
              ),

              // 5. Appliances List (Reorderable if Manual, Locked if Smart Auto)
              _buildAppliancesList(),

              const SliverToBoxAdapter(
                child: SizedBox(height: 80),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.teal.shade700,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('إضافة جهاز'),
        onPressed: () {
          AddApplianceSheet.show(
            context,
            repository: _repository,
            onApplianceAdded: _onApplianceAdded,
          );
        },
      ),
    );
  }

  Widget _buildInputsCard(ThemeData theme) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                // Monthly Budget
                Expanded(
                  child: TextField(
                    controller: _budgetController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'ميزانية الكهرباء الشهرية',
                      suffixText: 'ج.م',
                      prefixIcon: const Icon(Icons.payments_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onSubmitted: _onBudgetSubmitted,
                    onEditingComplete: () =>
                        _onBudgetSubmitted(_budgetController.text),
                  ),
                ),
                const SizedBox(width: 12),
                // Current Meter Reading
                Expanded(
                  child: TextField(
                    controller: _meterController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'قراءة العداد الحالية',
                      suffixText: 'ك.و.س',
                      prefixIcon: const Icon(Icons.speed),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onSubmitted: _onMeterSubmitted,
                    onEditingComplete: () =>
                        _onMeterSubmitted(_meterController.text),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildApplianceSectionHeader() {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        _isAutoSmartMode ? Icons.auto_awesome : Icons.format_list_numbered,
                        color: Colors.teal.shade700,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'التوزيع الذكي التلقائي',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ],
                  ),
                  Text(
                    _isAutoSmartMode
                        ? 'مفعل: موازنة المنفعة الرياضية حسب أهمية الجهاز'
                        : 'معطل: رتّب الأجهزة بالسحب والإفلات لتحديد الأولوية',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            Switch(
              value: _isAutoSmartMode,
              activeTrackColor: Colors.teal.shade300,
              activeThumbColor: Colors.teal.shade800,
              onChanged: _onAutoSmartToggled,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppliancesList() {
    if (_appliances.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Center(
            child: Column(
              children: [
                Icon(Icons.devices_other, size: 48, color: Colors.grey.shade400),
                const SizedBox(height: 12),
                Text(
                  'لم تتم إضافة أي أجهزة بعد',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                ),
                const SizedBox(height: 8),
                const Text(
                  'اضغط على زر "إضافة جهاز" لاختيار أجهزتك من الكتالوج أو مسحها بالكاميرا',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final allocationsMap = {
      for (final a in _optimizationResult?.allocations ?? <AllocatedAppliance>[])
        a.appliance.id: a,
    };

    if (!_isAutoSmartMode) {
      // Manual Priority Mode: Reorderable List
      return SliverReorderableList(
        itemCount: _appliances.length,
        onReorderItem: _onReorderAppliances,
        itemBuilder: (context, index) {
          final app = _appliances[index];
          final alloc = allocationsMap[app.id];
          return ReorderableDelayedDragStartListener(
            key: ValueKey(app.id),
            index: index,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: _buildApplianceCard(app, alloc, isReorderable: true),
            ),
          );
        },
      );
    } else {
      // Smart Auto Mode: Standard List (Order locked)
      return SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final app = _appliances[index];
            final alloc = allocationsMap[app.id];
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: _buildApplianceCard(app, alloc, isReorderable: false),
            );
          },
          childCount: _appliances.length,
        ),
      );
    }
  }

  Widget _buildApplianceCard(
    ControllableAppliance app,
    AllocatedAppliance? alloc, {
    required bool isReorderable,
  }) {
    final allocatedUnits = alloc?.allocatedUnits ?? 0;
    final allocatedKwh = alloc?.allocatedKwh ?? 0.0;
    final percentage = alloc?.percentageOfRequested ?? 0.0;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Row: Category Badge + Priority Rank + Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    if (isReorderable) ...[
                      const Icon(Icons.drag_handle, color: Colors.grey),
                      const SizedBox(width: 6),
                    ],
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: _getCategoryColor(app.category).withAlpha(30),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        app.category.displayNameAr,
                        style: TextStyle(
                          color: _getCategoryColor(app.category),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (!isReorderable)
                      Text(
                        'وزن المنفعة: ${app.category.weight.toStringAsFixed(0)}',
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                      )
                    else
                      Text(
                        'الأولوية #${app.userRank}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal.shade800,
                        ),
                      ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                  visualDensity: VisualDensity.compact,
                  tooltip: 'حذف الجهاز',
                  onPressed: () => _onDeleteAppliance(app.id),
                ),
              ],
            ),

            const SizedBox(height: 6),

            // Middle: Name, Specs & Allocation Display
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        app.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${app.brand ?? ''} • ${app.powerWatt.toStringAsFixed(0)} واط (${app.kwhPerUnit.toStringAsFixed(2)} ك.و.س/${app.behavior.unitNameAr})',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '$allocatedUnits',
                            style: TextStyle(
                              color: allocatedUnits > 0
                                  ? Colors.teal.shade800
                                  : Colors.red.shade700,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextSpan(
                            text: ' / ${app.maxUnits} ${app.behavior.unitNameAr}',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '~${allocatedKwh.toStringAsFixed(1)} ك.و.س',
                      style: TextStyle(fontSize: 12, color: Colors.teal.shade900),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Progress Bar of Allocation
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (percentage / 100.0).clamp(0.0, 1.0),
                backgroundColor: Colors.grey.shade200,
                color: percentage >= 100
                    ? Colors.green.shade600
                    : (percentage >= 50
                        ? Colors.teal.shade600
                        : (percentage > 0 ? Colors.orange.shade700 : Colors.red)),
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  percentage >= 100
                      ? 'مكتمل بالكامل (100%)'
                      : 'تم تلبية ${percentage.toStringAsFixed(0)}% من المطلوب',
                  style: TextStyle(
                    fontSize: 10,
                    color: percentage >= 100
                        ? Colors.green.shade700
                        : Colors.grey.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (app.minUnits > 0)
                  Text(
                    'الحد الأدنى: ${app.minUnits} ${app.behavior.unitNameAr}',
                    style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor(ApplianceCategory cat) {
    switch (cat) {
      case ApplianceCategory.essential:
        return Colors.green.shade700;
      case ApplianceCategory.comfort:
        return Colors.blue.shade700;
      case ApplianceCategory.leisure:
        return Colors.orange.shade800;
    }
  }
}
