"""
21_audit_quality_gate_poles3b.py
Menyusun papan audit Quality Gate Poles Tahap 3B:
  - Baris 1: Sebelum vs Sesudah Desa Awal 15% (Rumput 3D bergoyang, batu tepi, cahaya matahari sore, tekstur Rev 3)
  - Baris 2: Sebelum vs Sesudah Sungai & Hutan 18% (Bayangan tajam, rumput tepi, Hitbar 3D Ular Berbisa)
  - Baris 3: Bukti Urutan Tempur 3 Tahap: Hitbar Berkurang -> Tumbang Tergeletak -> Memudar Perlahan!

Output: `docs/studi_blender_jalur1/13_audit_quality_gate_poles3b_lingkungan_hitbar_tumbang.png`
Husada Girah · 13 Desember 2026
"""

from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(r"c:\Calon Arang")
BEFORE = ROOT / "docs" / "studi_blender_jalur1" / "sebelum_poles_3b"
AFTER = ROOT / "docs" / "studi_blender_jalur1" / "sesudah_poles_3b"
OUT_PNG = ROOT / "docs" / "studi_blender_jalur1" / "13_audit_quality_gate_poles3b_lingkungan_hitbar_tumbang.png"


def get_font(sz: int):
    for fp in [
        r"C:\Windows\Fonts\segoeuib.ttf",
        r"C:\Windows\Fonts\arialbd.ttf",
        r"C:\Windows\Fonts\segoeui.ttf",
    ]:
        if Path(fp).exists():
            return ImageFont.truetype(fp, sz)
    return ImageFont.load_default()


def luminance_y(arr_rgb: np.ndarray) -> np.ndarray:
    a = arr_rgb.astype(np.float32) / 255.0
    return 0.2126 * a[:, :, 0] + 0.7152 * a[:, :, 1] + 0.0722 * a[:, :, 2]


def main():
    im1 = np.array(Image.open(AFTER / "01_desa_awal_poles3b.png").convert("RGB"))
    im2 = np.array(Image.open(AFTER / "02_sungai_ular_hitbar.png").convert("RGB"))
    y_road_sun = float(np.median(luminance_y(im1[420:490, 820:960])))
    y_road_shadow = float(np.median(luminance_y(im1[515:585, 700:820])))
    y_grass = float(np.median(luminance_y(im1[270:360, 770:940])))
    y_forest = float(np.median(luminance_y(im2[140:230, 160:300])))
    print(
        f"Y' LIVE POLES 3B | Jalan Terang={y_road_sun:.3f} | Jalan Bayangan={y_road_shadow:.3f}"
        f" | Rumput Desa={y_grass:.3f} | Hutan={y_forest:.3f}"
    )

    TW, TH = 720, 405
    PAD = 18
    HDR = 34
    TITLE_H = 74
    W = PAD * 3 + TW * 2
    H = TITLE_H + PAD * 4 + (TH + HDR) * 3

    board = Image.new("RGB", (W, H), (26, 22, 20))
    dr = ImageDraw.Draw(board)
    f_title = get_font(23)
    f_sub = get_font(15)
    f_hdr = get_font(16)
    f_tag = get_font(15)

    dr.rectangle([(0, 0), (W, TITLE_H)], fill=(38, 30, 25))
    dr.text(
        (PAD, 12),
        "QUALITY GATE POLES 3B — RUMPUT 3D, CAHAYA MATAHARI, BAYANGAN, HITBAR & ANIMASI TUMBANG",
        fill=(248, 232, 192),
        font=f_title,
    )
    dr.text(
        (PAD, 44),
        "680+ Rumput 3D Bergoyang · Tekstur Gouache Rev 3 · Bayangan Tajam (44m) · Hitbar 3D + Jejak Emas · Tumbang -> Memudar · 165 FPS Median",
        fill=(198, 212, 178),
        font=f_sub,
    )

    # Baris 1 & 2: Perbandingan Sebelum vs Sesudah
    top_rows = [
        (
            BEFORE / "01_desa_awal_15pct.png",
            "SEBELUM (Dok 24) — Rumput Datar & Cahaya Matahari Netral",
            AFTER / "01_desa_awal_poles3b.png",
            "SESUDAH (Poles 3B) — Rumput 3D Bergoyang, Batu Tepi, Sinar Sore & Tekstur Rev 3",
        ),
        (
            BEFORE / "02_ular_sungai_herbal.png",
            "SEBELUM (Dok 24) — Tanpa Hitbar Musuh & Tepi Jalan Polos",
            AFTER / "02_sungai_ular_hitbar.png",
            "SESUDAH (Poles 3B) — Hitbar 3D Ular, Rumput & Batu Tepi Sungai, Bayangan Tajam",
        ),
    ]

    for row_i, (lp, lt, rp, rt) in enumerate(top_rows):
        y_top = TITLE_H + PAD + row_i * (TH + HDR + PAD)
        for col_i, (p, label) in enumerate([(lp, lt), (rp, rt)]):
            x_left = PAD + col_i * (TW + PAD)
            dr.rectangle([(x_left, y_top), (x_left + TW, y_top + HDR)], fill=(54, 42, 34) if col_i == 0 else (38, 62, 46))
            dr.text((x_left + 10, y_top + 7), label, fill=(246, 236, 210), font=f_hdr)
            im = Image.open(p).convert("RGB").resize((TW, TH), Image.Resampling.LANCZOS)
            board.paste(im, (x_left, y_top + HDR))
            dr.rectangle([(x_left, y_top), (x_left + TW, y_top + HDR + TH)], outline=(125, 108, 86), width=2)

    # Baris 3: Urutan 3 Tahap Tempur & Kematian Musuh (Hitbar -> Tumbang Tergeletak -> Memudar Perlahan!)
    y_row3 = TITLE_H + PAD + 2 * (TH + HDR + PAD)
    # Kiri: Hitbar aktif berkurang + jejak kuning kerusakan
    x_l = PAD
    dr.rectangle([(x_l, y_row3), (x_l + TW, y_row3 + HDR)], fill=(82, 38, 34))
    dr.text((x_l + 10, y_row3 + 7), "TAHAP 1 — Hitbar 3D di Kepala Musuh (Merah + Jejak Kuning Kerusakan)", fill=(252, 236, 200), font=f_hdr)
    im_hit = Image.open(AFTER / "03_babi_hitbar_aktif.png").convert("RGB").resize((TW, TH), Image.Resampling.LANCZOS)
    board.paste(im_hit, (x_l, y_row3 + HDR))
    dr.rectangle([(x_l, y_row3), (x_l + TW, y_row3 + HDR + TH)], outline=(185, 128, 92), width=2)

    # Kanan: Belah 2 Zoom-In Fokus Babi Tumbang Tergeletak (kiri) -> Memudar Perlahan (kanan)!
    x_r = PAD * 2 + TW
    dr.rectangle([(x_r, y_row3), (x_r + TW, y_row3 + HDR)], fill=(48, 52, 68))
    dr.text((x_r + 10, y_row3 + 7), "TAHAP 2 & 3 — State Tumbang Tergeletak (0,8 dtk) -> Memudar Perlahan (2,1 dtk)", fill=(246, 236, 210), font=f_hdr)

    im_down = Image.open(AFTER / "04_babi_tumbang_tergeletak.png").convert("RGB")
    im_fade = Image.open(AFTER / "05_babi_memudar_perlahan.png").convert("RGB")
    # Crop 1:1 (tanpa distorsi rasio) berpusat pada Bahula + Babi Hutan (360x405 tepat = half_w x TH)
    half_w = TW // 2
    crop_box = (450, 225, 450 + half_w, 225 + TH)
    c1 = im_down.crop(crop_box)
    c2 = im_fade.crop(crop_box)
    board.paste(c1, (x_r, y_row3 + HDR))
    board.paste(c2, (x_r + half_w, y_row3 + HDR))
    dr.line([(x_r + half_w, y_row3 + HDR), (x_r + half_w, y_row3 + HDR + TH)], fill=(230, 206, 148), width=3)
    # Label kecil di dasar tiap sub-panel
    for sx, txt in [(x_r + 10, "2. TUMBANG (Tergeletak Menyamping)"), (x_r + half_w + 10, "3. MEMUDAR PERLAHAN (Dissolve)")]:
        dr.rectangle([(sx - 4, y_row3 + HDR + TH - 34), (sx + 330, y_row3 + HDR + TH - 8)], fill=(20, 18, 16), outline=(218, 194, 136), width=1)
        dr.text((sx + 4, y_row3 + HDR + TH - 30), txt, fill=(248, 232, 186), font=f_tag)
    dr.rectangle([(x_r, y_row3), (x_r + TW, y_row3 + HDR + TH)], outline=(125, 108, 86), width=2)

    board.save(OUT_PNG)
    print("SAVED_POLES_3B_BOARD:", OUT_PNG)


if __name__ == "__main__":
    main()
