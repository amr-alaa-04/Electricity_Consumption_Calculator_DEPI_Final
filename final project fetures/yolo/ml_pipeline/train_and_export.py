#!/usr/bin/env python3
"""
train_and_export.py
-------------------
Trains YOLOv8n (Nano) on the synthetic Egyptian Mechanical Meter dataset,
evaluates precision/recall/mAP50-95, exports the best weights to Float16 TFLite,
and copies the mobile model directly to flutter_app/assets/models/meter_yolo.tflite.

Usage:
  python train_and_export.py --epochs 60 --imgsz 320 --batch 32
"""

import argparse
import os
import shutil
import sys
from pathlib import Path

def train_and_export(
    data_yaml: str,
    epochs: int = 60,
    batch_size: int = 32,
    imgsz: int = 320,
    device: str = "",
    project: str = "runs/meter_detect",
    name: str = "yolov8n_meter",
    flutter_assets_dir: str = "../flutter_app/assets/models",
):
    try:
        from ultralytics import YOLO
    except ImportError:
        print("[!] Ultralytics is not installed. Install via: pip install ultralytics")
        sys.exit(1)

    data_path = Path(data_yaml).resolve()
    if not data_path.exists():
        print(f"[!] data.yaml not found at {data_path}")
        sys.exit(1)

    print("=" * 70)
    print("  YOLOv8n Egyptian Mechanical Electricity Meter Training")
    print(f"  Data Config:    {data_path}")
    print(f"  Epochs:         {epochs}")
    print(f"  Image Size:     {imgsz}x{imgsz}")
    print(f"  Batch Size:     {batch_size}")
    print(f"  Device:         {device if device else 'Auto (CUDA/MPS/CPU)'}")
    print("=" * 70)

    # 1. Load pretrained YOLOv8n (Nano for mobile edge inference)
    print("\n[*] Loading pretrained YOLOv8n...")
    model = YOLO("yolov8n.pt")

    # 2. Train the model
    print(f"\n[*] Starting training for {epochs} epochs...")
    train_args = {
        "data": str(data_path),
        "epochs": epochs,
        "batch": batch_size,
        "imgsz": imgsz,
        "project": project,
        "name": name,
        "exist_ok": True,
        "patience": 20,
        "save": True,
        "plots": True,
        "verbose": True,
        # Mobile-optimized augmentations (dataset already has realistic physical shading & glare)
        "hsv_h": 0.015,
        "hsv_s": 0.2,
        "hsv_v": 0.2,
        "degrees": 5.0,
        "translate": 0.05,
        "scale": 0.1,
        "mosaic": 0.5,
    }
    if device:
        train_args["device"] = device

    results = model.train(**train_args)

    # 3. Locate best.pt
    best_pt = Path(project) / name / "weights" / "best.pt"
    if not best_pt.exists():
        best_pt = Path("runs/detect") / name / "weights" / "best.pt"

    print(f"\n[+] Training completed! Best PyTorch weights: {best_pt}")

    # 4. Export directly to Float16 TFLite
    print(f"\n[*] Exporting {best_pt} to Float16 TFLite (imgsz={imgsz})...")
    trained_model = YOLO(str(best_pt))

    try:
        # Ultralytics supports export(format='tflite', half=True, imgsz=imgsz)
        export_output = trained_model.export(
            format="tflite",
            half=True,       # Float16 quantization for edge NPU/GPU mobile acceleration
            imgsz=imgsz,
        )
        print(f"[+] TFLite export returned: {export_output}")
    except Exception as e:
        print(f"[!] Direct TFLite export encountered: {e}")
        print("[*] Attempting fallback export (ONNX or standard)...")
        export_output = None

    # Search for exported .tflite file in weights directory
    weights_dir = best_pt.parent
    tflite_candidates = list(weights_dir.glob("*.tflite"))
    if not tflite_candidates:
        # Also check subdirectories (e.g. best_saved_model/)
        tflite_candidates = list(weights_dir.rglob("*.tflite"))

    if tflite_candidates:
        tflite_file = tflite_candidates[0]
        print(f"\n[+] Found exported TFLite model at: {tflite_file}")

        # 5. Copy to Flutter app assets
        dest_dirs = [
            Path(flutter_assets_dir).resolve(),
            Path("../assets/models").resolve(),
            Path("flutter_app/assets/models").resolve(),
            Path("assets/models").resolve(),
        ]

        for d in dest_dirs:
            try:
                d.mkdir(parents=True, exist_ok=True)
                target_file = d / "meter_yolo.tflite"
                shutil.copy2(str(tflite_file), str(target_file))
                print(f"[+] Successfully copied TFLite model -> {target_file}")
            except Exception as e:
                pass
    else:
        print("\n[!] Note: To complete TFLite export on your machine, ensure tensorflow is installed:")
        print("    pip install tensorflow")
        print("    yolo export model=" + str(best_pt) + " format=tflite half=True imgsz=" + str(imgsz))


def main():
    parser = argparse.ArgumentParser(
        description="YOLOv8n Egyptian Mechanical Meter Training & TFLite Export"
    )
    parser.add_argument(
        "--data",
        type=str,
        default="data.yaml",
        help="Path to data.yaml dataset config (default: data.yaml)",
    )
    parser.add_argument(
        "--epochs",
        type=int,
        default=60,
        help="Number of training epochs (default: 60)",
    )
    parser.add_argument(
        "--batch",
        type=int,
        default=32,
        help="Batch size (default: 32)",
    )
    parser.add_argument(
        "--imgsz",
        type=int,
        default=320,
        help="Input image size for mobile inference (default: 320)",
    )
    parser.add_argument(
        "--device",
        type=str,
        default="",
        help="Device to train on, e.g. '0', 'cpu', 'mps' (default: auto)",
    )
    parser.add_argument(
        "--project",
        type=str,
        default="runs/meter_detect",
        help="Training run project output directory",
    )
    parser.add_argument(
        "--name",
        type=str,
        default="yolov8n_meter",
        help="Experiment name",
    )
    parser.add_argument(
        "--flutter-assets",
        type=str,
        default="../flutter_app/assets/models",
        help="Target flutter assets folder for the exported tflite model",
    )
    args = parser.parse_args()

    train_and_export(
        data_yaml=args.data,
        epochs=args.epochs,
        batch_size=args.batch,
        imgsz=args.imgsz,
        device=args.device,
        project=args.project,
        name=args.name,
        flutter_assets_dir=args.flutter_assets,
    )


if __name__ == "__main__":
    main()
