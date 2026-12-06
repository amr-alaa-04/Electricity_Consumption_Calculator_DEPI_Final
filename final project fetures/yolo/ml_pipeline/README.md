# Egyptian Mechanical Electricity Meter Digit Detection — ML Pipeline

This directory contains the complete Python pipeline to programmatically generate a realistic synthetic dataset of Egyptian mechanical rotating-drum meters with Eastern Arabic numerals (`٠-٩`), train a lightweight `YOLOv8n` object detection model, and export it to Float16 TFLite (`meter_yolo.tflite`) for offline mobile inference in the Flutter app.

---

## Classes & Labeling Standard

The model detects **10 digit classes (0-9)** corresponding to Eastern Arabic numerals:
| Class ID | Eastern Arabic Glyph | Western Numeral | Notes |
|:---:|:---:|:---:|:---|
| `0` | `٠` | 0 | Rendered in white/off-white on dark drum |
| `1` | `١` | 1 | |
| `2` | `٢` | 2 | |
| `3` | `٣` | 3 | |
| `4` | `٤` | 4 | |
| `5` | `٥` | 5 | |
| `6` | `٦` | 6 | |
| `7` | `٧` | 7 | |
| `8` | `٨` | 8 | |
| `9` | `٩` | 9 | |

> **Crucial Rule on Decimal/Fractions:**
> Egyptian mechanical meters feature 5-6 black drums on the left (integer kWh) and 1 red drum on the far right (decimal fraction).
> In `generate_dataset.py`, the red drum is **intentionally rendered but NEVER annotated with a bounding box**. The model naturally learns to detect only integer reading digits and ignores the fractional drum!

---

## Environmental & Mechanical Realism Features

`generate_dataset.py` reproduces the real-world conditions encountered by utility field agents:
1. **Half-Rolled Drum States (20% probability):** Drums in rotation show two consecutive digits (e.g. 3 rolling into 4). Only the dominant digit with `>60%` visible area is annotated.
2. **3D Cylindrical Shading:** Cosine illumination falloff simulates cylindrical curvature (darker top/bottom horizons, bright diffuse center).
3. **Glass Cover Flashlight Glare:** Flashlight specular reflections, streaks, and drop shadows from the meter casing.
4. **Physical Defects:** Fine plastic scratches, dust speckles, and dark stairwell sensor noise.
5. **Perspective & Blur:** Camera tilt (`-5°` to `+5°`), perspective warping, and motion blur.

---

## Quick Start: Local Execution

### 1. Install Dependencies
```bash
cd ml_pipeline
pip install -r requirements.txt
```

### 2. Generate Synthetic Dataset
Generate 4,000 training images and 800 validation images:
```bash
python generate_dataset.py --train-count 4000 --val-count 800 --output-dir dataset
```
*Tip: Bounding box debug previews are automatically saved in `dataset/previews/`.*

### 3. Train YOLOv8n & Export to Float16 TFLite
```bash
python train_and_export.py --data data.yaml --epochs 60 --batch 32 --imgsz 320
```
This script will:
1. Train `yolov8n.pt` for 60 epochs with `imgsz=320`.
2. Save best weights to `runs/meter_detect/yolov8n_meter/weights/best.pt`.
3. Export directly to Float16 TFLite (`best_float16.tflite`).
4. Automatically copy the output model to `flutter_app/assets/models/meter_yolo.tflite`.

---

## Google Colab Instructions (Free T4 GPU)

For high-speed GPU training (approx. 10–15 minutes on a Colab T4 GPU):

1. Open a new notebook at [colab.research.google.com](https://colab.research.google.com).
2. Change runtime type to **T4 GPU** (`Runtime -> Change runtime type -> T4 GPU`).
3. Paste and run the following single cell:

```python
# ==========================================
# Google Colab Setup, Generation & Training
# ==========================================
!pip install -q ultralytics pillow opencv-python pyyaml tqdm tensorflow

# Clone or upload your ml_pipeline folder
# (If running directly from repo)
# !git clone <YOUR_REPO_URL> && cd <YOUR_REPO_NAME>/ml_pipeline

import os
# Verify GPU availability
import torch
print(f"CUDA Available: {torch.cuda.is_available()} | Device: {torch.cuda.get_device_name(0) if torch.cuda.is_available() else 'CPU'}")

# 1. Generate 4000 train + 800 val images
!python generate_dataset.py --train-count 4000 --val-count 800 --output-dir dataset

# 2. Train YOLOv8n and export to Float16 TFLite
!python train_and_export.py --data data.yaml --epochs 60 --batch 32 --imgsz 320 --device 0

# 3. Download the exported TFLite model directly to your machine
from google.colab import files
import glob
tflite_files = glob.glob("runs/meter_detect/**/weights/*.tflite", recursive=True)
if tflite_files:
    print(f"Downloading: {tflite_files[0]}")
    files.download(tflite_files[0])
else:
    print("Export failed or file not found.")
```
