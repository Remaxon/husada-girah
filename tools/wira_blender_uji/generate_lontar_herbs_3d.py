"""Generate 4 mipmap-ready, bottom-aligned, zero-halo 3D botanical cutout atlases
directly from the approved Buku Lontar plates (`assets/stage1_3d/ui/lontar_menu/plate_0..3.png`).

Outputs (1600x640 RGBA, 5x2 grid of 320x320 cells):
  - assets/stage1_3d/herbal/lontar_herbs_3d_0.png  (herbs 0..9)
  - assets/stage1_3d/herbal/lontar_herbs_3d_1.png  (herbs 10..19)
  - assets/stage1_3d/herbal/lontar_herbs_3d_2.png  (herbs 20..29)
  - assets/stage1_3d/herbal/lontar_herbs_3d_3.png  (herbs 30..39)
"""

import os
import numpy as np
from PIL import Image, ImageFilter

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SRC_DIR = os.path.join(ROOT, "assets", "stage1_3d", "ui", "lontar_menu")
OUT_DIR = os.path.join(ROOT, "assets", "stage1_3d", "herbal")

# Exact 1-to-1 ordering with scripts/ui/HerbalPlates.gd
IDS = [
    "jahe_merah", "kunyit", "temulawak", "kencur", "lengkuas",
    "temu_kunci", "temu_ireng", "lempuyang", "bangle", "temu_putih",
    "daun_sirih", "sambiloto", "meniran", "daun_jambu_biji", "daun_salam",
    "daun_kelor", "pegagan", "kumis_kucing", "daun_saga", "daun_bidara",
    "akar_alang_alang", "kayu_manis", "kayu_secang", "brotowali", "pasak_bumi",
    "kulit_pule", "kayu_cendana", "serai_wangi", "adas_manis", "ketumbar",
    "cengkeh", "kapulaga", "lada_hitam", "biji_pala", "asam_jawa",
    "jeruk_nipis", "bunga_melati", "bunga_kenanga", "biji_kecubung", "bunga_wijayakusuma",
]

CELL_SIZE = 320
FIT_MAX = 280
BOTTOM_ANCHOR_Y = 310  # 10px safe bottom padding; >=18px top/side padding
RIM_RGB = np.array([30.0, 21.0, 16.0], dtype=np.float32)  # #1E1510 dark sepia ink


def smoothstep(edge0: float, edge1: float, x: np.ndarray) -> np.ndarray:
    t = np.clip((x - edge0) / (edge1 - edge0), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def circular_dilate_alpha(alpha: np.ndarray, radius: float = 2.6) -> np.ndarray:
    """Smooth circular max-dilation of an alpha array [0..1]."""
    h, w = alpha.shape
    r_int = int(np.ceil(radius))
    padded = np.pad(alpha, r_int, mode="constant", constant_values=0.0)
    out = np.zeros_like(alpha, dtype=np.float32)
    for dy in range(-r_int, r_int + 1):
        for dx in range(-r_int, r_int + 1):
            dist = (dx * dx + dy * dy) ** 0.5
            if dist <= radius:
                weight = 1.0 if dist <= radius - 0.8 else max(0.0, (radius - dist) / 0.8)
                shifted = padded[r_int + dy : r_int + dy + h, r_int + dx : r_int + dx + w]
                out = np.maximum(out, shifted * weight)
    rim_img = Image.fromarray(np.clip(out * 255.0, 0, 255).astype(np.uint8), mode="L")
    rim_img = rim_img.filter(ImageFilter.GaussianBlur(radius=0.65))
    return np.asarray(rim_img, dtype=np.float32) / 255.0


def dilate_rgb_into_transparent(rgb: np.ndarray, alpha: np.ndarray, iterations: int = 16) -> np.ndarray:
    """Bleed foreground RGB outward into alpha<=0.05 pixels so bilinear/mipmap filtering has zero fringe."""
    cur_rgb = rgb.copy()
    valid = alpha > 0.05
    h, w = valid.shape

    for _ in range(iterations):
        if valid.all():
            break
        acc = np.zeros((h, w, 3), dtype=np.float32)
        cnt = np.zeros((h, w), dtype=np.float32)
        p_rgb = np.pad(cur_rgb * valid[:, :, None], ((1, 1), (1, 1), (0, 0)), mode="edge")
        p_val = np.pad(valid.astype(np.float32), ((1, 1), (1, 1)), mode="edge")
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                if dx == 0 and dy == 0:
                    continue
                acc += p_rgb[1 + dy : 1 + dy + h, 1 + dx : 1 + dx + w]
                cnt += p_val[1 + dy : 1 + dy + h, 1 + dx : 1 + dx + w]
        fill_mask = (~valid) & (cnt > 0.0)
        if not fill_mask.any():
            break
        cur_rgb[fill_mask] = acc[fill_mask] / cnt[fill_mask, None]
        valid[fill_mask] = True

    return cur_rgb


def process_cell(sheet_arr: np.ndarray, idx: int) -> Image.Image:
    cell = idx % 10
    cx = cell % 5
    cy = cell // 5
    cuts = [0, 393, 790, 1168, 1579, 1983] if idx < 5 else [0, 396, 792, 1189, 1586, 1983]
    split = 382 if idx < 10 else 393
    x0, x1 = cuts[cx], cuts[cx + 1]
    y0, y1 = (0, split) if cy == 0 else (split, 793)

    sub = sheet_arr[y0:y1, x0:x1].astype(np.float32)
    raw_rgb = sub[:, :, :3]
    raw_a = sub[:, :, 3] / 255.0

    # Exact HerbalInk.gdshader coverage curve
    cov = smoothstep(0.83, 0.915, raw_a)

    # Tight bounding box on clean ink pixels (preserve small seeds/wood chips)
    ys, xs = np.where(cov > 0.15)
    if ys.size == 0:
        raise RuntimeError(f"Empty ink mask for herb #{idx} ({IDS[idx]})")

    pad = 2
    iy0 = max(0, int(ys.min()) - pad)
    iy1 = min(sub.shape[0], int(ys.max()) + 1 + pad)
    ix0 = max(0, int(xs.min()) - pad)
    ix1 = min(sub.shape[1], int(xs.max()) + 1 + pad)

    crop_rgb = raw_rgb[iy0:iy1, ix0:ix1]
    crop_a = cov[iy0:iy1, ix0:ix1]

    # Bleed foreground RGB 6 iterations before LANCZOS downscale so parchment background never leaks into edges
    crop_rgb_clean = dilate_rgb_into_transparent(crop_rgb, crop_a, iterations=6)

    ch, cw = crop_a.shape
    scale = min(FIT_MAX / float(cw), FIT_MAX / float(ch))
    new_w = max(1, int(round(cw * scale)))
    new_h = max(1, int(round(ch * scale)))

    img_rgb = Image.fromarray(np.clip(crop_rgb_clean, 0, 255).astype(np.uint8), mode="RGB").resize(
        (new_w, new_h), Image.Resampling.LANCZOS
    )
    img_a = Image.fromarray(np.clip(crop_a * 255.0, 0, 255).astype(np.uint8), mode="L").resize(
        (new_w, new_h), Image.Resampling.LANCZOS
    )

    fg_rgb = np.zeros((CELL_SIZE, CELL_SIZE, 3), dtype=np.float32)
    fg_a = np.zeros((CELL_SIZE, CELL_SIZE), dtype=np.float32)

    paste_x = (CELL_SIZE - new_w) // 2
    paste_y = BOTTOM_ANCHOR_Y - new_h
    if paste_y < 14:
        paste_y = 14

    fg_rgb[paste_y : paste_y + new_h, paste_x : paste_x + new_w] = np.asarray(img_rgb, dtype=np.float32)
    fg_a[paste_y : paste_y + new_h, paste_x : paste_x + new_w] = np.asarray(img_a, dtype=np.float32) / 255.0

    # Subtle dark sepia silhouette rim (#1E1510) behind botanical art
    rim_a = np.clip(circular_dilate_alpha(fg_a, radius=2.6) * 0.92, 0.0, 1.0)
    out_a = fg_a + rim_a * (1.0 - fg_a)
    denom = np.maximum(out_a, 1e-5)
    out_rgb = (fg_rgb * fg_a[:, :, None] + RIM_RGB[None, None, :] * (rim_a * (1.0 - fg_a))[:, :, None]) / denom[:, :, None]

    # Zero-halo RGB edge dilation (16 iterations) into transparent pixels
    out_rgb = dilate_rgb_into_transparent(out_rgb, out_a, iterations=16)

    rgba = np.zeros((CELL_SIZE, CELL_SIZE, 4), dtype=np.uint8)
    rgba[:, :, :3] = np.clip(np.round(out_rgb), 0, 255).astype(np.uint8)
    rgba[:, :, 3] = np.clip(np.round(out_a * 255.0), 0, 255).astype(np.uint8)
    return Image.fromarray(rgba, mode="RGBA")


def main() -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    for sheet_idx in range(4):
        src_path = os.path.join(SRC_DIR, f"plate_{sheet_idx}.png")
        sheet_arr = np.asarray(Image.open(src_path).convert("RGBA"))
        out_sheet = Image.new("RGBA", (CELL_SIZE * 5, CELL_SIZE * 2), (0, 0, 0, 0))
        for local_idx in range(10):
            idx = sheet_idx * 10 + local_idx
            cell_img = process_cell(sheet_arr, idx)
            cx = local_idx % 5
            cy = local_idx // 5
            out_sheet.paste(cell_img, (cx * CELL_SIZE, cy * CELL_SIZE))
            arr = np.asarray(cell_img)
            ys = np.where(arr[:, :, 3] > 100)[0]
            assert ys.size > 500, f"Too few pixels for {IDS[idx]}"
            assert ys.min() >= 8 and ys.max() <= CELL_SIZE - 4, f"Margin violation for {IDS[idx]}: {ys.min()}..{ys.max()}"
        out_path = os.path.join(OUT_DIR, f"lontar_herbs_3d_{sheet_idx}.png")
        out_sheet.save(out_path, optimize=True)
        sz_kb = os.path.getsize(out_path) / 1024.0
        print(f"Wrote {os.path.relpath(out_path, ROOT)} ({out_sheet.size[0]}x{out_sheet.size[1]}, {sz_kb:.1f} KB)")


if __name__ == "__main__":
    main()
