import 'package:get/get.dart';

/// Binding that lazily registers [HomeTrendController].
class HomeTrendBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeTrendController>(() => HomeTrendController());
  }
}

/// Manages the selected trend period index on [HomeTrendCard].
class HomeTrendController extends GetxController {
  final selectedTrend = 0.obs;

  void selectTrend(int index) {
    selectedTrend.value = index;
  }
}
