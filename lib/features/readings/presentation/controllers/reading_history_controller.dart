import 'dart:async';

import 'package:dartx/dartx.dart';
import 'package:get/get.dart';

import '../../../../core/database/active_meter_controller.dart';
import '../../../../core/database/app_database.dart';
import '../../../analytics/presentation/controllers/analytics_controller.dart';
import '../../../bill_breakdown/presentation/controllers/bill_breakdown_controller.dart';
import '../../../budget/presentation/controllers/budget_management_controller.dart';
import '../../data/datasources/reading_history_demo_data_source.dart';
import '../../data/repositories/demo_reading_history_repository.dart';
import '../../data/repositories/floor_reading_history_repository.dart';
import '../../domain/entities/reading_history_overview.dart';
import '../../domain/entities/reading_record.dart';
import '../../domain/repositories/reading_history_repository.dart';
import '../widgets/reading_history_filters.dart';
import 'readings_controller.dart';

/// Binding that lazily registers [ReadingHistoryController].
class ReadingHistoryBinding extends Bindings {
  ReadingHistoryBinding({
    this.dataSource,
    this.repository,
  });

  final ReadingHistoryDemoDataSource? dataSource;
  final ReadingHistoryRepository? repository;

  @override
  void dependencies() {
    Get.lazyPut<ReadingHistoryController>(
      () => ReadingHistoryController(
        dataSource: dataSource,
        repository: repository,
      ),
    );
  }
}

/// Manages reading history records, filter state, and card expansion state.
class ReadingHistoryController extends GetxController {
  ReadingHistoryController({
    ReadingHistoryDemoDataSource? dataSource,
    ReadingHistoryRepository? repository,
  }) : _demoDataSource = dataSource ?? const ReadingHistoryDemoDataSource(),
       _usesFloorDatabase = repository == null && Get.isRegistered<AppDatabase>(),
       _repository =
           repository ??
           (Get.isRegistered<AppDatabase>()
               ? FloorReadingHistoryRepository(Get.find<AppDatabase>())
               : DemoReadingHistoryRepository(
                   dataSource: dataSource ?? const ReadingHistoryDemoDataSource(),
                 ));

  final ReadingHistoryDemoDataSource _demoDataSource;
  final bool _usesFloorDatabase;
  final ReadingHistoryRepository _repository;
  StreamSubscription<List<ReadingRecord>>? _recordsSubscription;
  Worker? _meterWorker;

  bool get supportsMeterSwitching => _usesFloorDatabase;
  String? get activeMeterName => _usesFloorDatabase &&
          Get.isRegistered<ActiveMeterController>()
      ? Get.find<ActiveMeterController>().activeMeter.value?.label
      : null;

  final isLoading = true.obs;
  final hasError = false.obs;
  final allRecords = <ReadingRecord>[].obs;
  final selectedFilter = ReadingHistoryFilterKind.all.obs;
  final selectedBillingCycle = RxnString();
  final expandedRecordIds = <String>{}.obs;

  ReadingHistoryOverview get overview {
    if (!_usesFloorDatabase) {
      return _demoDataSource.overview;
    }
    final now = DateTime.now();
    final nextMonth = DateTime(now.year, now.month + 1, 1);
    final daysRemaining = nextMonth.difference(now).inDays.clamp(0, 31);
    final activeMeter = Get.isRegistered<ActiveMeterController>()
        ? Get.find<ActiveMeterController>().activeMeter.value?.meterNumber
        : null;
    final resolvedMeterNumber = (activeMeter != null && activeMeter.isNotEmpty)
        ? activeMeter
        : (allRecords.isNotEmpty && allRecords.first.meterId.isNotEmpty
              ? allRecords.first.meterId
              : '--');
    return ReadingHistoryOverview(
      activeMeterNumber: resolvedMeterNumber,
      totalReadingCount: allRecords.length,
      isAutomaticallyUpdated: true,
      recommendedReadingDate: nextMonth,
      daysRemaining: daysRemaining,
    );
  }

  /// Distinct billing cycles computed outside [Obx] builders.
  List<String> get billingCycles =>
      allRecords.map((record) => record.billingCycle).distinct().toList(growable: false);

  /// Filtered records computed in the controller so [Obx] stays lightweight.
  List<ReadingRecord> get visibleRecords {
    final records = allRecords.toList(growable: false);
    return switch (selectedFilter.value) {
      ReadingHistoryFilterKind.all => records,
      ReadingHistoryFilterKind.meter =>
        records
            .where((record) => record.meterId == overview.activeMeterNumber)
            .toList(growable: false),
      ReadingHistoryFilterKind.period =>
        records
            .where((record) => record.billingCycle == selectedBillingCycle.value)
            .toList(growable: false),
    };
  }

  String? get latestRecordId => allRecords.firstOrNull?.id;

  bool isRecordExpanded(String id) => expandedRecordIds.contains(id);

  void toggleRecordExpanded(String id) {
    if (!expandedRecordIds.remove(id)) {
      expandedRecordIds.add(id);
    }
  }

  @override
  void onInit() {
    super.onInit();
    if (_usesFloorDatabase && Get.isRegistered<ActiveMeterController>()) {
      _meterWorker = ever(
        Get.find<ActiveMeterController>().activeMeter,
        (_) => unawaited(refreshForActiveMeter()),
      );
    }
    _subscribeOrLoad();
  }

  Future<void> refreshForActiveMeter() async {
    await _recordsSubscription?.cancel();
    _recordsSubscription = null;
    if (isClosed) return;
    _subscribeOrLoad();
  }

  void _subscribeOrLoad() {
    if (isClosed) return;
    final repo = _repository;
    if (repo is FloorReadingHistoryRepository) {
      isLoading.value = true;
      _recordsSubscription = repo.watchReadingRecords().listen(
        (records) {
          if (isClosed) return;
          allRecords.assignAll(
            records.sortedByDescending((record) => record.readingDate),
          );
          hasError.value = false;
          isLoading.value = false;
        },
        onError: (_) {
          if (isClosed) return;
          hasError.value = true;
          isLoading.value = false;
        },
      );
    } else {
      loadRecords();
    }
  }

  @override
  void onClose() {
    _meterWorker?.dispose();
    _recordsSubscription?.cancel();
    super.onClose();
  }

  Future<void> deleteRecord(String id) async {
    final previous = allRecords.toList(growable: false);
    allRecords.removeWhere((r) => r.id == id);
    try {
      final repo = _repository;
      if (repo is FloorReadingHistoryRepository) {
        await repo.deleteReadingById(id);
      }
      if (Get.isRegistered<AnalyticsController>()) {
        unawaited(Get.find<AnalyticsController>().loadDashboardData());
      }
      if (Get.isRegistered<BudgetManagementController>()) {
        unawaited(Get.find<BudgetManagementController>().loadBudget());
      }
      if (Get.isRegistered<BillBreakdownController>()) {
        unawaited(Get.find<BillBreakdownController>().loadLiveBill());
      }
      if (Get.isRegistered<ReadingsController>()) {
        unawaited(Get.find<ReadingsController>().refreshActiveMeter());
      }
    } catch (_) {
      if (!isClosed) {
        allRecords.assignAll(previous);
      }
    }
  }

  Future<void> loadRecords() async {
    isLoading.value = true;
    hasError.value = false;
    try {
      final records = await _repository.getReadingRecords();
      allRecords.assignAll(
        records.sortedByDescending((record) => record.readingDate),
      );
    } catch (_) {
      hasError.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  void clearFilters() {
    selectedFilter.value = ReadingHistoryFilterKind.all;
    selectedBillingCycle.value = null;
  }

  void selectMeter() {
    selectedFilter.value = ReadingHistoryFilterKind.meter;
    selectedBillingCycle.value = null;
  }

  void selectBillingCycle(String cycle) {
    selectedFilter.value = ReadingHistoryFilterKind.period;
    selectedBillingCycle.value = cycle;
  }
}
