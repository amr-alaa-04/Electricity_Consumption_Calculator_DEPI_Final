# Offline Egyptian Mechanical Electricity Meter Reader (YOLOv8 + Flutter)

An end-to-end, completely offline mobile solution for reading mechanical rotating-drum electricity meters in Egypt with Eastern Arabic numerals (`٠-٩`). The system combines a realistic programmatic **Synthetic Data Generator**, a lightweight **YOLOv8n Float16 TFLite** detector, and a responsive **Flutter (Dart)** application built with **GetX**, **OpenCV**, and **SQLite**.

---

## System Architecture

```
yolo/
├── ml_pipeline/                     # Python ML Training & Generation Pipeline
│   ├── generate_dataset.py          # Programmatic generator (4000 train / 800 val)
│   ├── train_and_export.py          # YOLOv8n training & Float16 TFLite export
│   ├── data.yaml                    # YOLOv8 dataset config (nc: 10, classes 0-9)
│   ├── requirements.txt             # Python dependencies
│   └── README.md                    # Colab setup & local execution guide
│
├── flutter_app/                     # Flutter Mobile Application
│   ├── pubspec.yaml                 # GetX, camera, tflite_flutter, opencv_dart, sqflite
│   ├── assets/
│   │   ├── models/meter_yolo.tflite # Float16 TFLite mobile model
│   │   └── labels.txt               # Class labels (0-9)
│   ├── lib/
│   │   ├── main.dart                # App entrypoint with dark theme
│   │   ├── models/
│   │   │   ├── detection_result.dart# Digit bounding box & Eastern/Western conversion
│   │   │   └── meter_reading.dart   # SQLite entity with kWh delta
│   │   ├── services/
│   │   │   ├── meter_preprocessor.dart # Isolate CLAHE (L channel) + Letterbox 320x320
│   │   │   ├── yolo_meter_detector.dart# Offline TFLite inference + LTR digit sorting
│   │   │   └── database_service.dart# SQLite CRUD & consumption delta tracking
│   │   ├── controllers/
│   │   │   ├── scanner_controller.dart # Camera, torch, ROI cropping, detection trigger
│   │   │   └── history_controller.dart # Reactive SQLite reading list & statistics
│   │   └── views/
│   │       ├── scanner_screen.dart  # 4.5:1 Guided ROI camera scanner & slot guides
│   │       ├── history_screen.dart  # Dark-mode dashboard with consumption timeline
│   │       └── widgets/
│   │           ├── camera_overlay_painter.dart # CustomPainter with drum guides
│   │           └── verification_bottom_sheet.dart # Inspection & manual adjustment
│   └── test/
│       └── meter_reading_test.dart  # Unit tests for LTR sorting, conversion, NMS
└── README.md                        # Project documentation
```

---

## Part 1: Python Synthetic Dataset & YOLOv8 Pipeline (`ml_pipeline/`)

Since no real-world dataset of Egyptian mechanical meters with Eastern Arabic numerals exists, `generate_dataset.py` synthesizes authentic training data:

### Realistic Drum & Environmental Physics
- **Eastern Arabic Glyphs (`٠-٩`):** Automatically maps classes `0` to `9` to authentic Arabic typography rendered in white on dark metallic drums.
- **Physical Drum Layout:** Simulates 5 to 6 black integer drums on the left and 1 red drum on the right. **The red drum is left unlabeled** so the model automatically learns to ignore decimal fractions.
- **Half-Rolled State Simulation:** 20% of drums are shifted vertically between two consecutive digits (e.g., 3 rolling into 4). Only dominant digits with `>60%` visibility are annotated.
- **3D Cylindrical Shading:** Cosine vertical lighting profile creates realistic cylindrical curvature.
- **Glass Glare & Scratches:** Simulates smartphone flashlight reflections, diagonal glare bands, dust specks, and plastic scratches commonly found on Egyptian utility meters.
- **Perspective & Sensor Noise:** Perspective warps, `-5°` to `+5°` rotations, Gaussian and motion blur, and high ISO noise.

### Execution
```bash
cd ml_pipeline
pip install -r requirements.txt

# 1. Generate 4,000 train + 800 val images
python generate_dataset.py --train-count 4000 --val-count 800 --output-dir dataset

# 2. Train YOLOv8n & Export to Float16 TFLite
python train_and_export.py --data data.yaml --epochs 60 --imgsz 320 --batch 32
```
*The script automatically copies the exported model to `flutter_app/assets/models/meter_yolo.tflite`.*

---

## Part 2: Offline Flutter Mobile App (`flutter_app/`)

### Key Mobile Capabilities
1. **Guided ROI Scanner Screen (`4.5:1` Aspect Ratio):**
   - Full-screen camera preview with a centered 4.5:1 horizontal overlay matching mechanical drum proportions.
   - Vertical slot tick guides indicating the positions of the 5-6 integer drums and the red fraction drum.
   - Flashlight / Torch toggle button for dark stairwells.
   - Gallery import option for testing.
   - Strictly crops the camera image to the exact ROI box.
2. **Lightweight OpenCV Preprocessing (`MeterPreprocessor`):**
   - Runs off the main UI thread via `compute()` / background Isolate.
   - Applies subtle **CLAHE** (`clipLimit: 2.0`, `tileGridSize: (8, 8)`) strictly on the luminance `L` channel in LAB color space, suppressing flashlight glare while preserving red vs. black drum color contrast.
   - Letterbox padding to `320x320` matching the YOLOv8 input tensor.
3. **Offline YOLOv8 TFLite Inference & Left-to-Right Sorting (`YoloMeterDetector`):**
   - Loads `assets/models/meter_yolo.tflite` locally via `tflite_flutter` (100% offline).
   - Parses candidates, runs **Non-Maximum Suppression (NMS)** (`iouThreshold: 0.45`, `confThreshold: 0.50`).
   - **Sorts detections strictly from Left to Right** by `xCenter` (`a.xCenter.compareTo(b.xCenter)`).
   - Concatenates detected class IDs into final reading string (e.g. `"045218"` -> `"٠٤٥٢١٨"`).
4. **Verification Bottom Sheet & SQLite History Dashboard:**
   - Displays cropped meter image with drawn green bounding boxes over detected digits.
   - Large Eastern Arabic display (`٠ ٤ ٥ ٢ ١ ٨`) alongside an editable text field for manual correction.
   - Shows consumption delta (`+XX kWh`).
   - Saves confirmed reading to SQLite (`sqflite`).
   - Dark-mode dashboard showing latest reading, delta badges, and historical timeline.

---

## Verification & Testing

Run the automated test suite verifying Eastern Arabic numeral conversion, strict Left-to-Right digit ordering, letterbox coordinate mapping, and SQLite serialization:

```bash
flutter test
```

All 6 test suites pass with 0 errors:
- `✓ Converts Western numeric string to Eastern Arabic string correctly`
- `✓ Converts Eastern Arabic string back to Western string correctly`
- `✓ DetectionResult returns proper eastern numeral for classId`
- `✓ Detections sorted strictly by xCenter produce correct reading string`
- `✓ mapBoxToOriginal accurately inverts letterbox scaling and padding`
- `✓ toMap and fromMap serialize and deserialize accurately`
