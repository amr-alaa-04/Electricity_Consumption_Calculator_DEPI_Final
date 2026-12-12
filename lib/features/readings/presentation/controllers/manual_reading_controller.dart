import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/widgets/inputs/app_number_field.dart';

/// Binding that lazily registers [ManualReadingController].
class ManualReadingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ManualReadingController>(() => ManualReadingController());
  }
}

/// Manages manual meter reading form state and validation mode.
class ManualReadingController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final readingController = TextEditingController();
  final autovalidateMode = AutovalidateMode.disabled.obs;

  @override
  void onClose() {
    readingController.dispose();
    super.onClose();
  }

  void confirmReading(ValueChanged<String> onReadingConfirmed) {
    if (formKey.currentState?.validate() != true) {
      autovalidateMode.value = AutovalidateMode.onUserInteraction;
      return;
    }

    final reading = AppNumberField.normalize(readingController.text);
    if (reading != null) onReadingConfirmed(reading);
  }
}
