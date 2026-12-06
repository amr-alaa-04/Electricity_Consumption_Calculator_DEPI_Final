import 'package:get/get.dart';
import '../models/meter_reading.dart';
import '../services/database_service.dart';

/// GetX controller for reading history, consumption metrics, and SQLite records.
class HistoryController extends GetxController {
  final DatabaseService _db = DatabaseService.instance;

  final RxList<MeterReading> readings = <MeterReading>[].obs;
  final RxBool isLoading = false.obs;
  final RxInt totalConsumption = 0.obs;
  final RxInt latestValue = 0.obs;
  final RxInt lastDelta = 0.obs;

  @override
  void onInit() {
    super.onInit();
    loadReadings();
  }

  /// Loads all historical readings from SQLite and recalculates summary statistics.
  Future<void> loadReadings() async {
    isLoading.value = true;
    try {
      final records = await _db.getAllReadings();
      readings.assignAll(records);
      _recalculateStats();
    } catch (e) {
      Get.snackbar('Error', 'Failed to load reading history: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Adds a new reading to the reactive list and persists to SQLite.
  Future<void> addReading(MeterReading reading) async {
    final inserted = await _db.insertReading(reading);
    readings.insert(0, inserted);
    _recalculateStats();
  }

  /// Deletes a reading by ID.
  Future<void> deleteReading(int id) async {
    await _db.deleteReading(id);
    readings.removeWhere((r) => r.id == id);
    _recalculateStats();
  }

  void _recalculateStats() {
    if (readings.isEmpty) {
      totalConsumption.value = 0;
      latestValue.value = 0;
      lastDelta.value = 0;
      return;
    }

    latestValue.value = readings.first.rawValue;
    lastDelta.value = readings.first.kwhDelta;

    // Total accumulated consumption delta across recorded history
    int sumDelta = 0;
    for (final r in readings) {
      sumDelta += r.kwhDelta;
    }
    totalConsumption.value = sumDelta;
  }
}
