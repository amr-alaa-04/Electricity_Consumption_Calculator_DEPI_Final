import 'dart:async';

import 'package:dartx/dartx.dart';
import 'package:get/get.dart';

import '../../../../core/database/app_database.dart';
import '../../../analytics/presentation/controllers/analytics_controller.dart';
import '../../../budget/presentation/controllers/budget_management_controller.dart';
import '../../data/datasources/reading_history_demo_data_source.dart';
import '../../data/repositories/demo_reading_history_repository.dart';
import '../../data/repositories/floor_reading_history_repository.dart';
import '../../domain/entities/reading_history_overview.dart';
import '../../domain/entities/reading_record.dart';
import '../../domain/repositories/reading_history_repository.dart';
import '../widgets/reading_history_filters.dart';

/// Binding that lazily registers [ReadingHistoryController].
class ReadingHistoryBinding extends Bindings {
  ReadingHistoryBinding({
    ReadingHistoryDemoDataSource? dataSource,
    ReadingHistoryRepository? repository,
  }) : _dataSource = dataSource,
       _repository = repository;

  final ReadingHistoryDemoDataSource? _dataSource;
  final ReadingHistoryRepository? _repository;

  @override
  void dependencies() {
    Get.lazyPut<ReadingHistoryController>(
      () => ReadingHistoryController(
        dataSource: _dataSource,
        repository: _repository,
      ),
    );
  }
}

/// Manages reading history records, filter state, and card expansion state.
class ReadingHistoryController extends GetxController {
  ReadingHistoryController({
    ReadingHistoryDemoDataSource? dataSource,
    ReadingHistoryRepository? repository,
  }) : _repository =
           repository ??
           (Get.isRegistered<AppDatabase>()
               ? FloorReadingHistoryRepository(Get.find<AppDatabase>())
               : DemoReadingHistoryRepository(
                   dataSource: dataSource ?? const ReadingHistoryDemoDataSource(),
                 ));

  final ReadingHistoryRepository _repository;
  StreamSubscription<List<ReadingRecord>>? _recordsSubscription;

  final isLoading = true.obs;
  final hasError = false.obs;
  final allRecords = <ReadingRecord>[].obs;
  final selectedFilter = ReadingHistoryFilterKind.all.obs;
  final selectedBillingCycle = RxnString();
  final expandedRecordIds = <String>{}.obs;

  ReadingHistoryOverview get overview {
    final now = DateTime.now();
    final nextMonth = DateTime(now.year, now.month + 1, 1);
    final daysRemaining = nextMonth.difference(now).inDays.clamp(0, 31);
    return ReadingHistoryOverview(
      activeMeterNumber: '',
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
    _subscribeOrLoad();
  }

  Future<void> refreshForActiveMeter() async {
    await _recordsSubscription?.cancel();
    _recordsSubscription = null;
    _subscribeOrLoad();
  }

  void _subscribeOrLoad() {
    final repo = _repository;
    if (repo is FloorReadingHistoryRepository) {
      isLoading.value = true;
      _recordsSubscription = repo.watchReadingRecords().listen(
        (records) {
          allRecords.assignAll(
            records.sortedByDescending((record) => record.readingDate),
          );
          hasError.value = false;
          isLoading.value = false;
        },
        onError: (_) {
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
    } catch (_) {
      allRecords.assignAll(previous);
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
