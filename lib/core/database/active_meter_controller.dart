import 'dart:async';

import 'package:get/get.dart';

import 'app_database.dart';
import 'entities/meter_entity.dart';

/// Reactive singleton tracking the currently active [MeterEntity] from Floor.
class ActiveMeterController extends GetxController {
  StreamSubscription<MeterEntity?>? _sub;

  final activeMeter = Rxn<MeterEntity>();

  bool get isDigitalPrepaid =>
      activeMeter.value?.meterType.toLowerCase() == 'digital';

  String get activeMeterName => activeMeter.value?.label ?? '';

  @override
  void onInit() {
    super.onInit();
    if (!Get.isRegistered<AppDatabase>()) return;
    _sub = Get.find<AppDatabase>().meterDao.watchActiveMeter().listen(
      (meter) {
        activeMeter.value = meter;
      },
      onError: (_) {},
    );
  }

  Future<void> refreshMeter() async {
    if (!Get.isRegistered<AppDatabase>()) return;
    activeMeter.value =
        await Get.find<AppDatabase>().meterDao.getActiveMeter();
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
