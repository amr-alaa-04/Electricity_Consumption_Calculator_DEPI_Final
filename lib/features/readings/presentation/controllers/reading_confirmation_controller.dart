import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Binding that lazily registers [ReadingConfirmationController].
class ReadingConfirmationBinding extends Bindings {
  ReadingConfirmationBinding({
    required this.initialReading,
    required this.initialNotes,
    required this.initialRecordedAt,
  });

  final String initialReading;
  final String initialNotes;
  final DateTime initialRecordedAt;

  @override
  void dependencies() {
    Get.lazyPut<ReadingConfirmationController>(
      () => ReadingConfirmationController(
        initialReading: initialReading,
        initialNotes: initialNotes,
        initialRecordedAt: initialRecordedAt,
      ),
    );
  }
}

/// Manages editable confirmation fields and timestamp for a meter reading.
class ReadingConfirmationController extends GetxController {
  ReadingConfirmationController({
    required String initialReading,
    required String initialNotes,
    required DateTime initialRecordedAt,
  }) : _lastInitialReading = initialReading,
       _lastInitialNotes = initialNotes,
       recordedAt = initialRecordedAt.obs {
    readingController = TextEditingController(text: initialReading);
    notesController = TextEditingController(text: initialNotes);
  }

  late final TextEditingController readingController;
  late final TextEditingController notesController;
  final Rx<DateTime> recordedAt;

  String _lastInitialReading;
  String _lastInitialNotes;

  /// Syncs external updates to initial reading or notes without resetting user edits.
  void syncExternalInputs({
    required String initialReading,
    required String initialNotes,
  }) {
    if (_lastInitialReading != initialReading) {
      _lastInitialReading = initialReading;
      if (readingController.text != initialReading) {
        readingController.value = TextEditingValue(
          text: initialReading,
          selection: TextSelection.collapsed(offset: initialReading.length),
        );
      }
    }
    if (_lastInitialNotes != initialNotes && notesController.text == _lastInitialNotes) {
      _lastInitialNotes = initialNotes;
      notesController.text = initialNotes;
    }
  }

  void updateRecordedAt(DateTime value) {
    recordedAt.value = value;
  }

  @override
  void onClose() {
    readingController.dispose();
    notesController.dispose();
    super.onClose();
  }
}
