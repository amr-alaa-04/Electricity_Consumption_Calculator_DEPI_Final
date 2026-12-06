#!/usr/bin/env python3
"""
generate_dataset.py
-------------------
Realistic Synthetic Dataset Generator for Egyptian Mechanical Electricity Meters.
Generates photorealistic rotating-drum meter images with Eastern Arabic numerals (٠-٩)
and automatic YOLOv8 bounding box annotations.

Classes (0-9):
  0: ٠, 1: ١, 2: ٢, 3: ٣, 4: ٤, 5: ٥, 6: ٦, 7: ٧, 8: ٨, 9: ٩

Key Features:
- 5 to 6 black integer drums + 1 red decimal drum (fraction is UNLABELED).
- Authentic Eastern Arabic numeral rendering with multi-font fallback.
- Half-rolled drum simulation (20% probability, dominant digit >60% labeled).
- 3D cylindrical curvature & cosine shading.
- Glass cover glare streaks, scratches, dust specks, and bezel drop shadows.
- Perspective warp, camera rotation (-5° to +5°), sensor noise, and blur.
"""

import argparse
import math
import os
import random
import sys
from pathlib import Path
from typing import List, Tuple, Optional, Dict

import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter

# Eastern Arabic numerals mapping: class_id (0-9) -> Unicode glyph
EASTERN_ARABIC_DIGITS = [
    chr(0x0660 + i) for i in range(10)
]  # ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩']

CLASS_NAMES = [str(i) for i in range(10)]

def find_system_arabic_font(font_size: int = 52) -> ImageFont.FreeTypeFont:
    """Finds an available Arabic font on Windows, Linux, macOS, or returns default."""
    candidate_paths = [
        # Windows Fonts
        r"C:\Windows\Fonts\arialbd.ttf",
        r"C:\Windows\Fonts\arial.ttf",
        r"C:\Windows\Fonts\tahomabd.ttf",
        r"C:\Windows\Fonts\tahoma.ttf",
        r"C:\Windows\Fonts\arabtype.ttf",
        r"C:\Windows\Fonts\segoeuib.ttf",
        r"C:\Windows\Fonts\timesbd.ttf",
        # Linux / Colab / Debian / Ubuntu Fonts
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
        "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf",
        "/usr/share/fonts/truetype/freefont/FreeSansBold.ttf",
        "/usr/share/fonts/truetype/noto/NotoSansArabic-Bold.ttf",
        # macOS Fonts
        "/System/Library/Fonts/Supplemental/Arial Bold.ttf",
        "/System/Library/Fonts/Tahoma.ttf",
    ]
    for path in candidate_paths:
        if os.path.exists(path):
            try:
                font = ImageFont.truetype(path, font_size)
                # Verify glyph rendering
                img = Image.new("L", (50, 50), 0)
                d = ImageDraw.Draw(img)
                d.text((5, 5), EASTERN_ARABIC_DIGITS[5], font=font, fill=255)
                return font
            except Exception:
                continue

    # Fallback to PIL default font if no truetype found
    try:
        return ImageFont.load_default()
    except Exception:
        return None


class MechanicalMeterGenerator:
    """Programmatic generator of realistic mechanical electricity meter drum images."""

    def __init__(self, width: int = 640, height: int = 160):
        self.width = width
        self.height = height
        self.font = find_system_arabic_font(font_size=int(height * 0.44))

    def _render_digit_strip(
        self,
        drum_w: int,
        drum_h: int,
        digit: int,
        is_red: bool,
        roll_offset_ratio: float = 0.0,
    ) -> Tuple[np.ndarray, Optional[Tuple[float, float, float, float]]]:
        """
        Renders a single drum slot with cylindrical shading and potential half-roll.
        Returns:
            drum_bgr: np.ndarray (drum_h, drum_w, 3)
            dominant_bbox: (x_min, y_min, x_max, y_max) relative to drum slot, or None
        """
        # 1. Base colors
        if is_red:
            base_color = (
                random.randint(18, 35),   # B
                random.randint(22, 45),   # G
                random.randint(165, 215), # R
            )
            text_color = (245, 245, 245) if random.random() > 0.3 else (25, 25, 25)
        else:
            v = random.randint(18, 38)
            base_color = (v, v + random.randint(-2, 2), v + random.randint(-2, 3))
            # Off-white / cream / aged digits
            c = random.randint(225, 255)
            text_color = (c - random.randint(0, 15), c, c)

        # 2. Render tall canvas to allow rolling between consecutive digits
        extra_h = int(drum_h * 1.5)
        canvas_h = drum_h + 2 * extra_h
        canvas = Image.new("RGB", (drum_w, canvas_h), base_color)
        draw = ImageDraw.Draw(canvas)

        # Center Y for current digit
        center_y = canvas_h // 2 + int(roll_offset_ratio * drum_h)
        next_digit = (digit + 1) % 10
        prev_digit = (digit - 1) % 10

        # Digit pitch on drum
        digit_pitch = int(drum_h * 0.75)

        # Draw digits (current, next below, previous above)
        digits_to_draw = [
            (digit, center_y),
            (next_digit, center_y + digit_pitch),
            (prev_digit, center_y - digit_pitch),
        ]

        boxes = []
        for d_val, cy in digits_to_draw:
            glyph = EASTERN_ARABIC_DIGITS[d_val]
            try:
                bbox = draw.textbbox((0, 0), glyph, font=self.font)
                gw = bbox[2] - bbox[0]
                gh = bbox[3] - bbox[1]
            except Exception:
                gw, gh = drum_w * 0.45, drum_h * 0.45

            gx = (drum_w - gw) // 2 + random.randint(-1, 1)
            gy = cy - gh // 2
            draw.text((gx, gy), glyph, font=self.font, fill=text_color)
            boxes.append((d_val, gx, gy, gx + gw, gy + gh))

        # 3. Crop viewport corresponding to the visible drum window
        crop_top = extra_h
        crop_bottom = extra_h + drum_h
        drum_crop = canvas.crop((0, crop_top, drum_w, crop_bottom))
        drum_bgr = cv2.cvtColor(np.array(drum_crop), cv2.COLOR_RGB2BGR)

        # 4. Calculate dominant digit bounding box inside the visible window
        dominant_box = None
        if not is_red:
            for d_val, bx1, by1, bx2, by2 in boxes:
                # Intersect box with visible window [crop_top, crop_bottom]
                inter_y1 = max(crop_top, by1)
                inter_y2 = min(crop_bottom, by2)
                inter_h = max(0, inter_y2 - inter_y1)
                orig_h = max(1, by2 - by1)

                visibility = inter_h / float(orig_h)
                if visibility >= 0.60:
                    # Visible box relative to drum viewport
                    rel_y1 = inter_y1 - crop_top
                    rel_y2 = inter_y2 - crop_top
                    dominant_box = (float(bx1), float(rel_y1), float(bx2), float(rel_y2))
                    break

        # 5. Apply 3D Cylindrical Curvature & Shading
        # Cosine shading darker at top and bottom, brighter in center
        y_indices = np.linspace(-1.0, 1.0, drum_h)
        # Cosine curve with slight center specular band
        shading = np.cos(y_indices * (np.pi / 2.3)) ** 1.3
        shading = 0.35 + 0.65 * shading  # range [0.35, 1.0]
        shading_mask = np.repeat(shading[:, np.newaxis], drum_w, axis=1)

        drum_bgr = (drum_bgr.astype(np.float32) * shading_mask[:, :, np.newaxis]).clip(0, 255).astype(np.uint8)

        # Slight metallic drum texture noise
        noise = np.random.normal(0, 4, drum_bgr.shape).astype(np.float32)
        drum_bgr = np.clip(drum_bgr.astype(np.float32) + noise, 0, 255).astype(np.uint8)

        return drum_bgr, dominant_box

    def generate_single_image(self) -> Tuple[np.ndarray, List[Tuple[int, float, float, float, float]]]:
        """
        Synthesizes a complete mechanical meter ROI crop with YOLO annotations.
        Returns:
            image: np.ndarray (H, W, 3) BGR
            labels: List of (class_id, x_center, y_center, width, height) normalized [0, 1]
        """
        H, W = self.height, self.width

        # Frame / Bezel background (typical Egyptian meter faceplate: beige, dark gray, or black)
        faceplate_style = random.choice(["dark", "beige", "metallic"])
        if faceplate_style == "dark":
            bg_bgr = (random.randint(25, 45), random.randint(25, 45), random.randint(25, 45))
        elif faceplate_style == "beige":
            bg_bgr = (random.randint(155, 195), random.randint(170, 210), random.randint(180, 220))
        else:
            bg_bgr = (random.randint(70, 95), random.randint(75, 100), random.randint(75, 100))

        image = np.full((H, W, 3), bg_bgr, dtype=np.uint8)

        # Configuration: 5 or 6 black integer drums + 1 red decimal drum
        num_black_drums = random.choice([5, 6])
        total_drums = num_black_drums + 1

        # Window margins
        margin_x = int(W * random.uniform(0.04, 0.08))
        margin_y = int(H * random.uniform(0.12, 0.20))
        window_w = W - 2 * margin_x
        window_h = H - 2 * margin_y

        drum_w = int(window_w / total_drums)
        drum_h = window_h

        # Draw meter window recessed bevel / dark border
        cv2.rectangle(
            image,
            (margin_x - 3, margin_y - 3),
            (margin_x + total_drums * drum_w + 3, margin_y + drum_h + 3),
            (15, 15, 18),
            thickness=-1,
        )

        labels = []  # (class_id, norm_xc, norm_yc, norm_w, norm_h)
        boxes_pixel = []  # absolute boxes for perspective transform

        # Generate reading digits
        digits = [random.randint(0, 9) for _ in range(total_drums)]

        # Rightmost integer drum (index num_black_drums - 1) and red drum (index total_drums - 1)
        # Roll simulation: 20% random drums are half-rolled
        for i in range(total_drums):
            is_red = (i == total_drums - 1)
            digit = digits[i]

            # 20% probability of drum being half-rolled
            roll_offset = 0.0
            if random.random() < 0.20:
                roll_offset = random.uniform(-0.35, 0.35)

            drum_bgr, rel_box = self._render_digit_strip(
                drum_w=drum_w,
                drum_h=drum_h,
                digit=digit,
                is_red=is_red,
                roll_offset_ratio=roll_offset,
            )

            # Placement in full image
            x_start = margin_x + i * drum_w
            y_start = margin_y
            image[y_start : y_start + drum_h, x_start : x_start + drum_w] = drum_bgr

            # Vertical divider line between drums
            if i > 0:
                cv2.line(
                    image,
                    (x_start - 1, y_start),
                    (x_start - 1, y_start + drum_h),
                    (8, 8, 10),
                    1,
                )
                cv2.line(
                    image,
                    (x_start, y_start),
                    (x_start, y_start + drum_h),
                    (55, 55, 65),
                    1,
                )

            # Annotate ONLY black drums with valid dominant box
            if not is_red and rel_box is not None:
                bx1, by1, bx2, by2 = rel_box
                abs_x1 = x_start + bx1
                abs_y1 = y_start + by1
                abs_x2 = x_start + bx2
                abs_y2 = y_start + by2
                boxes_pixel.append((digit, abs_x1, abs_y1, abs_x2, abs_y2))

        # Outer bezel window border line
        cv2.rectangle(
            image,
            (margin_x, margin_y),
            (margin_x + total_drums * drum_w, margin_y + drum_h),
            (100, 100, 110),
            thickness=1,
        )

        # Bezel drop shadow: upper edge of window casts shadow downward
        shadow_h = int(drum_h * random.uniform(0.12, 0.25))
        shadow_strip = image[margin_y : margin_y + shadow_h, margin_x : margin_x + total_drums * drum_w]
        shadow_gradient = np.linspace(0.45, 1.0, shadow_h)[:, np.newaxis, np.newaxis]
        shadowed = (shadow_strip.astype(np.float32) * shadow_gradient).astype(np.uint8)
        image[margin_y : margin_y + shadow_h, margin_x : margin_x + total_drums * drum_w] = shadowed

        # -------------------------------------------------------------
        # Environmental Realism: Glass Cover Glare, Scratches & Shadows
        # -------------------------------------------------------------
        # 1. Flashlight Glare
        if random.random() < 0.85:
            glare_canvas = np.zeros((H, W), dtype=np.float32)
            # Center of mobile phone flashlight reflection
            glare_cx = random.randint(int(W * 0.15), int(W * 0.85))
            glare_cy = random.randint(int(H * 0.1), int(H * 0.9))
            glare_rx = random.randint(int(W * 0.15), int(W * 0.40))
            glare_ry = random.randint(int(H * 0.25), int(H * 0.65))
            angle = random.uniform(-30, 30)

            cv2.ellipse(
                glare_canvas,
                (glare_cx, glare_cy),
                (glare_rx, glare_ry),
                angle,
                0,
                360,
                1.0,
                -1,
            )
            # Soft Gaussian blur on glare
            blur_k = random.choice([41, 55, 71])
            glare_canvas = cv2.GaussianBlur(glare_canvas, (blur_k, blur_k), 0)
            glare_intensity = random.uniform(0.18, 0.45)
            glare_color = np.array([240, 245, 255], dtype=np.float32) # Cool LED flash

            # Blend glare
            img_float = image.astype(np.float32)
            glare_blend = (
                glare_canvas[:, :, np.newaxis]
                * glare_intensity
                * glare_color[np.newaxis, np.newaxis, :]
            )
            image = np.clip(img_float + glare_blend, 0, 255).astype(np.uint8)

        # 2. Glass Scratches
        num_scratches = random.randint(3, 10)
        for _ in range(num_scratches):
            sx1 = random.randint(0, W)
            sy1 = random.randint(0, H)
            length = random.randint(20, int(W * 0.35))
            theta = random.uniform(0, 2 * math.pi)
            sx2 = int(sx1 + length * math.cos(theta))
            sy2 = int(sy1 + length * math.sin(theta))
            scratch_val = random.randint(180, 240)
            thickness = 1
            cv2.line(
                image,
                (sx1, sy1),
                (sx2, sy2),
                (scratch_val, scratch_val, scratch_val),
                thickness,
            )

        # 3. Dust Specks
        num_dust = random.randint(15, 50)
        for _ in range(num_dust):
            dx = random.randint(0, W - 1)
            dy = random.randint(0, H - 1)
            d_val = random.choice([20, 220])
            cv2.circle(image, (dx, dy), random.choice([1, 2]), (d_val, d_val, d_val), -1)

        # -------------------------------------------------------------
        # Augmentations: Perspective Warp, Rotation, Noise & Blur
        # -------------------------------------------------------------
        # Perspective tilt & slight rotation (-5 to +5 degrees)
        rot_deg = random.uniform(-4.5, 4.5)
        scale = random.uniform(0.96, 1.04)

        src_pts = np.float32([[0, 0], [W, 0], [W, H], [0, H]])
        # Random perspective jitter on corners
        pj = int(min(W, H) * 0.04)
        dst_pts = np.float32([
            [random.uniform(0, pj), random.uniform(0, pj)],
            [W - random.uniform(0, pj), random.uniform(0, pj)],
            [W - random.uniform(0, pj), H - random.uniform(0, pj)],
            [random.uniform(0, pj), H - random.uniform(0, pj)],
        ])

        M_persp = cv2.getPerspectiveTransform(src_pts, dst_pts)

        # Combine with rotation around center
        center = (W / 2.0, H / 2.0)
        M_rot = cv2.getRotationMatrix2D(center, rot_deg, scale)
        # Affine to 3x3 for composition
        M_rot_3x3 = np.vstack([M_rot, [0, 0, 1]])
        M_total = np.dot(M_rot_3x3, M_persp)

        # Warp image
        image = cv2.warpPerspective(
            image,
            M_total,
            (W, H),
            flags=cv2.INTER_LINEAR,
            borderMode=cv2.BORDER_REFLECT,
        )

        # Transform bounding boxes
        final_labels = []
        for class_id, x1, y1, x2, y2 in boxes_pixel:
            # 4 box corners
            corners = np.array([
                [[x1, y1]],
                [[x2, y1]],
                [[x2, y2]],
                [[x1, y2]],
            ], dtype=np.float32)

            warped_corners = cv2.perspectiveTransform(corners, M_total)
            wx1 = float(np.min(warped_corners[:, 0, 0]))
            wx2 = float(np.max(warped_corners[:, 0, 0]))
            wy1 = float(np.min(warped_corners[:, 0, 1]))
            wy2 = float(np.max(warped_corners[:, 0, 1]))

            # Clip to image boundaries
            wx1 = max(0.0, min(float(W), wx1))
            wx2 = max(0.0, min(float(W), wx2))
            wy1 = max(0.0, min(float(H), wy1))
            wy2 = max(0.0, min(float(H), wy2))

            bw = wx2 - wx1
            bh = wy2 - wy1
            if bw > 6.0 and bh > 10.0:
                xc = (wx1 + wx2) / 2.0 / W
                yc = (wy1 + wy2) / 2.0 / H
                norm_w = bw / W
                norm_h = bh / H
                # Ensure strictly valid normalized bounds
                xc = max(0.0, min(1.0, xc))
                yc = max(0.0, min(1.0, yc))
                norm_w = max(0.005, min(1.0, norm_w))
                norm_h = max(0.005, min(1.0, norm_h))
                final_labels.append((class_id, xc, yc, norm_w, norm_h))

        # Optical blurs (camera motion / out of focus)
        if random.random() < 0.40:
            k = random.choice([3, 5])
            image = cv2.GaussianBlur(image, (k, k), 0)
        elif random.random() < 0.25:
            # Motion blur
            k = random.choice([3, 5])
            kernel = np.zeros((k, k))
            kernel[int((k - 1) / 2), :] = np.ones(k) / k
            image = cv2.filter2D(image, -1, kernel)

        # Photometric shifts (brightness, contrast)
        alpha = random.uniform(0.80, 1.25)  # Contrast
        beta = random.randint(-25, 25)      # Brightness
        image = np.clip(alpha * image.astype(np.float32) + beta, 0, 255).astype(np.uint8)

        # High ISO sensor noise in dark stairwells
        if random.random() < 0.65:
            sigma = random.uniform(3, 10)
            noise = np.random.normal(0, sigma, image.shape).astype(np.float32)
            image = np.clip(image.astype(np.float32) + noise, 0, 255).astype(np.uint8)

        return image, final_labels


def save_dataset_split(
    generator: MechanicalMeterGenerator,
    output_dir: Path,
    split_name: str,
    count: int,
    save_preview_count: int = 5,
):
    """Generates and saves image files and YOLO txt label files for a split."""
    images_dir = output_dir / "images" / split_name
    labels_dir = output_dir / "labels" / split_name
    preview_dir = output_dir / "previews" / split_name

    images_dir.mkdir(parents=True, exist_ok=True)
    labels_dir.mkdir(parents=True, exist_ok=True)
    if save_preview_count > 0:
        preview_dir.mkdir(parents=True, exist_ok=True)

    print(f"[*] Generating {count} images for split '{split_name}' in {output_dir}...")

    report_interval = max(1, count // 10)
    for idx in range(count):
        image, labels = generator.generate_single_image()
        base_name = f"meter_{split_name}_{idx:05d}"

        # 1. Save Image
        img_path = images_dir / f"{base_name}.jpg"
        cv2.imwrite(str(img_path), image, [cv2.IMWRITE_JPEG_QUALITY, 93])

        # 2. Save YOLO Labels: class_id x_center y_center width height
        lbl_path = labels_dir / f"{base_name}.txt"
        with open(lbl_path, "w", encoding="utf-8") as f:
            for class_id, xc, yc, nw, nh in labels:
                f.write(f"{class_id} {xc:.6f} {yc:.6f} {nw:.6f} {nh:.6f}\n")

        # 3. Optional Debug Preview with Drawn Bounding Boxes
        if idx < save_preview_count:
            preview_img = image.copy()
            H, W, _ = preview_img.shape
            for class_id, xc, yc, nw, nh in labels:
                x1 = int((xc - nw / 2.0) * W)
                y1 = int((yc - nh / 2.0) * H)
                x2 = int((xc + nw / 2.0) * W)
                y2 = int((yc + nh / 2.0) * H)
                cv2.rectangle(preview_img, (x1, y1), (x2, y2), (0, 255, 0), 2)
                cv2.putText(
                    preview_img,
                    f"{class_id}:{EASTERN_ARABIC_DIGITS[class_id]}",
                    (x1, max(14, y1 - 4)),
                    cv2.FONT_HERSHEY_SIMPLEX,
                    0.5,
                    (0, 255, 255),
                    1,
                    cv2.LINE_AA,
                )
            cv2.imwrite(str(preview_dir / f"{base_name}_annotated.jpg"), preview_img)

        if (idx + 1) % report_interval == 0 or idx + 1 == count:
            progress = ((idx + 1) / count) * 100.0
            print(f"    -> [{split_name}] {idx + 1}/{count} ({progress:.1f}%) completed")


def main():
    parser = argparse.ArgumentParser(
        description="Realistic Synthetic Dataset Generator for Egyptian Mechanical Electricity Meters"
    )
    parser.add_argument(
        "--train-count",
        type=int,
        default=4000,
        help="Number of training images to generate (default: 4000)",
    )
    parser.add_argument(
        "--val-count",
        type=int,
        default=800,
        help="Number of validation images to generate (default: 800)",
    )
    parser.add_argument(
        "--width",
        type=int,
        default=640,
        help="ROI crop width in pixels (default: 640)",
    )
    parser.add_argument(
        "--height",
        type=int,
        default=160,
        help="ROI crop height in pixels (default: 160)",
    )
    parser.add_argument(
        "--output-dir",
        type=str,
        default="dataset",
        help="Target output directory for images and labels (default: dataset)",
    )
    parser.add_argument(
        "--seed",
        type=int,
        default=42,
        help="Random seed for reproducibility (default: 42)",
    )
    args = parser.parse_args()

    random.seed(args.seed)
    np.random.seed(args.seed)

    output_path = Path(args.output_dir).resolve()
    print("=" * 70)
    print("  Egyptian Mechanical Meter Synthetic Generator")
    print(f"  Target: {args.train_count} train, {args.val_count} val")
    print(f"  Resolution: {args.width}x{args.height}")
    print(f"  Output Directory: {output_path}")
    print("=" * 70)

    generator = MechanicalMeterGenerator(width=args.width, height=args.height)

    # 1. Generate Training Split
    save_dataset_split(
        generator=generator,
        output_dir=output_path,
        split_name="train",
        count=args.train_count,
        save_preview_count=10,
    )

    # 2. Generate Validation Split
    save_dataset_split(
        generator=generator,
        output_dir=output_path,
        split_name="val",
        count=args.val_count,
        save_preview_count=5,
    )

    print("\n[+] Synthetic dataset generation completed successfully!")
    print(f"    Train images: {output_path / 'images' / 'train'}")
    print(f"    Val images:   {output_path / 'images' / 'val'}")
    print(f"    Previews:     {output_path / 'previews'}")


if __name__ == "__main__":
    main()
