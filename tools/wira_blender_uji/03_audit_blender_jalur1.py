"""
03_audit_blender_jalur1.py
Membuat 4 papan audit ilmiah & perbandingan langsung di `docs/studi_blender_jalur1/`:
1. 01_uji_elevasi_35_45_55.png — Verifikasi rasio elips lantai (sin 35/45/55° = 0,57/0,71/0,82) + tampak bahu/pintu/sumur pada 12% (86 px)
2. 02_uji_ukuran_10_12_14_persen.png — Perbandingan 10% (72/54 px), 12% (86/65 px), 14% (101/76 px) pada 45° terkunci
3. 03_grid_8arah_3pose_45deg.png — 8 arah penuh (tanpa flip) × 3 pose (Diam/Melangkah/Periksa) pada 86 px & 65 px (Warna, Abu-abu, Siluet)
4. 04_banding_blender_vs_2d_stage1.png — Pembanding langsung Prarender Blender EEVEE vs 2D Jalur 1 di Rumah Mbok Sari, Jembatan Utara & Hutan Bambu (86 px)
5. 05_layar_utuh_blender_mboksari_720p_86px.png — Layar utuh 1280×720 Stage 1 memakai sprite prarender Blender (86 px)

Husada Girah · 13 Desember 2026
"""

from pathlib import Path
import sys
import math
import numpy as np
from PIL import Image, ImageDraw, ImageFont

TOOL_ROOT = Path(r"c:\Calon Arang\tools\wira_blender_uji")
CAM_DIR = TOOL_ROOT / "uji_kamera"
DIR8 = TOOL_ROOT / "render_8arah"
OUT_DIR = Path(r"c:\Calon Arang\docs\studi_blender_jalur1")
OUT_DIR.mkdir(parents=True, exist_ok=True)

sys.path.insert(0, str(Path(r"c:\Calon Arang\docs\studi_opsi_a")))
sys.path.insert(0, str(Path(r"c:\Calon Arang\docs\studi_stage1")))
sys.path.insert(0, str(Path(r"c:\Calon Arang\docs\studi_gaya_jalur")))
from buat_papan_uji import extract_figures, resize_to_height, to_grayscale_rgba, to_silhouette_rgba
from uji_stage1 import patch_out_wira06, to_grayscale_rgb
from buat_banding_jalur import paste_wira_j1

D720_06 = Path(r"c:\Calon Arang\.godot\wira06-1280x720-2269")
J1_2D_STAGE1 = Path(r"c:\Calon Arang\docs\studi_gaya_jalur")
J1_TRIO_DIR = Path(r"c:\Calon Arang\docs\studi_jalur1")

BG_DARK = (26, 28, 32)
CARD_BG = (38, 41, 46)
PANEL_LIGHT = (228, 224, 216)
TXT_MAIN = (240, 236, 226)
TXT_MUTED = (182, 178, 168)
COL_OK = (135, 210, 160)
COL_WARN = (238, 196, 120)
INK_DARK = (32, 28, 26)


def load_font(size: int):
    for name in ["segoeui.ttf", "arial.ttf", "DejaVuSans.ttf"]:
        try:
            return ImageFont.truetype(name, size)
        except OSError:
            continue
    return ImageFont.load_default()


def crop_tight_rgba(png_path: Path) -> Image.Image:
    im = Image.open(png_path).convert("RGBA")
    bb = im.getbbox()
    return im.crop(bb) if bb else im


def measure_red_circle_ellipse(png_path: Path):
    """Ukur sumbu pendek/panjang (tinggi/lebar) piringan kalibrasi merah #D93829 di tanah."""
    im = Image.open(png_path).convert("RGB")
    arr = np.array(im, dtype=np.int16)
    # Masker merah terang (R > 180, G < 90, B < 80)
    mask = (arr[:, :, 0] > 180) & (arr[:, :, 1] < 95) & (arr[:, :, 2] < 85)
    ys, xs = np.where(mask)
    if len(xs) == 0:
        return 0, 0, 0.0
    w = int(xs.max() - xs.min() + 1)
    h = int(ys.max() - ys.min() + 1)
    return w, h, round(h / float(w), 3)


def build_elevation_board():
    """Papan 01: Uji Elevasi 35° / 45° / 55° pada tinggi tokoh tetap 12% (86 px di 720p)."""
    W, H = 1520, 720
    b = Image.new("RGB", (W, H), BG_DARK)
    d = ImageDraw.Draw(b)
    f_t = load_font(21)
    f_s = load_font(14)
    f_c = load_font(14)
    f_sm = load_font(12)

    d.text((20, 14), "Uji Elevasi Kamera Terkontrol (Blender 5.3 EEVEE) — 35° vs 45° vs 55° · Tinggi Wira Tetap 12% (86 px di 720p)", fill=TXT_MAIN, font=f_t)
    d.text((20, 44), "Verifikasi kemiringan nyata dari rasio elips piringan merah datar di lantai: sin(35°)=0,574 | sin(45°)=0,707 | sin(55°)=0,819.", fill=TXT_MUTED, font=f_s)

    col_w = 480
    pad = 20
    results = {}
    for idx, elev in enumerate((35, 45, 55)):
        p = CAM_DIR / f"elev_{elev}deg_12pct_720p.png"
        ew, eh, ratio = measure_red_circle_ellipse(p)
        theo = round(math.sin(math.radians(elev)), 3)
        results[elev] = {"w": ew, "h": eh, "ratio": ratio, "sin_theo": theo}
        print(f"ELLIPSE elev={elev}°: {ew}x{eh} px -> ratio={ratio:.3f} (teori sin={theo:.3f}, selisih={abs(ratio-theo):.3f})")

        im = Image.open(p).convert("RGB")
        # Crop tengah 1:1 (480×360) menampilkan pintu rumah, Wira 86 px, piringan kalibrasi merah, dan sumur!
        crop_ctx = im.crop((400, 180, 400 + col_w, 180 + 360))
        # Zoom 2× khusus Wira (240×210 dari 120×105 seputar pusat 640,360) agar tampak bahu & wajah terlihat jelas
        zoom_wira = im.crop((575, 300, 705, 415)).resize((230, 204), Image.Resampling.NEAREST)
        crop_gray = to_grayscale_rgb(im.crop((520, 260, 760, 464)))

        cx = pad + idx * (col_w + pad)
        # Baris 1: Konteks 1:1 720p (pintu + Wira + piringan + sumur)
        d.rectangle([(cx, 80), (cx + col_w, 108)], fill=CARD_BG)
        d.text((cx + 8, 86), f"Elevasi {elev}° · Elips={ratio:.2f} (sin={theo:.2f}) · Wira=12% (~86px)", fill=COL_OK if elev == 45 else COL_WARN, font=f_c)
        b.paste(crop_ctx, (cx, 108))
        d.rectangle([(cx, 80), (cx + col_w, 468)], outline=(82, 86, 92), width=1)

        # Baris 2: Kiri = Zoom 2× Piksel Wira (tampak bahu/wajah), Kanan = Abu-abu 1:1
        y2 = 484
        d.rectangle([(cx, y2), (cx + 230, y2 + 22)], fill=CARD_BG)
        d.text((cx + 6, y2 + 4), f"Zoom 2× Wira ({elev}°)", fill=TXT_MAIN, font=f_sm)
        b.paste(zoom_wira, (cx, y2 + 22))

        d.rectangle([(cx + 240, y2), (cx + 480, y2 + 22)], fill=CARD_BG)
        d.text((cx + 246, y2 + 4), f"Abu-abu 1:1 ({elev}°)", fill=TXT_MUTED, font=f_sm)
        b.paste(crop_gray, (cx + 240, y2 + 22))

    out = OUT_DIR / "01_uji_elevasi_35_45_55.png"
    b.save(out)
    print(f"Saved {out}")
    return results


def build_size_board():
    """Papan 02: Uji Ukuran Layar 10% / 12% / 14% pada elevasi 45° terkunci (720p & 540p)."""
    W, H = 1520, 680
    b = Image.new("RGB", (W, H), BG_DARK)
    d = ImageDraw.Draw(b)
    f_t = load_font(21)
    f_s = load_font(14)
    f_c = load_font(14)
    f_sm = load_font(12)

    d.text((20, 14), "Uji Ukuran Layar Terpisah (Elevasi Dikunci 45°) — 10% vs 12% vs 14% Tinggi Layar", fill=TXT_MAIN, font=f_t)
    d.text((20, 44), "Skala Wira terhadap pintu rumah & sumur tetap sama; hanya jarak pandang (ortho_scale) berubah. Atas: 1280×720 1:1 | Bawah: 960×540 1:1.", fill=TXT_MUTED, font=f_s)

    col_w = 480
    pad = 20
    specs = [(10, "72 px", "54 px"), (12, "86 px", "65 px"), (14, "101 px", "76 px")]
    for idx, (pct, px7, px5) in enumerate(specs):
        im7 = Image.open(CAM_DIR / f"size_45deg_{pct}pct_720p.png").convert("RGB")
        im5 = Image.open(CAM_DIR / f"size_45deg_{pct}pct_540p.png").convert("RGB")

        c7 = im7.crop((400, 200, 400 + col_w, 200 + 300))
        c5 = im5.crop((240, 140, 240 + col_w, 140 + 220))

        cx = pad + idx * (col_w + pad)
        col_h = COL_OK if pct == 12 else COL_WARN
        d.rectangle([(cx, 80), (cx + col_w, 108)], fill=CARD_BG)
        d.text((cx + 8, 86), f"{pct}% Layar · 720p ≈ {px7} (1:1 Piksel Aktual)", fill=col_h, font=f_c)
        b.paste(c7, (cx, 108))
        d.rectangle([(cx, 80), (cx + col_w, 408)], outline=(82, 86, 92), width=1)

        y2 = 424
        d.rectangle([(cx, y2), (cx + col_w, y2 + 24)], fill=CARD_BG)
        d.text((cx + 8, y2 + 4), f"{pct}% Layar · 540p ≈ {px5} (1:1 Piksel Aktual)", fill=TXT_MUTED, font=f_sm)
        b.paste(c5, (cx, y2 + 24))
        d.rectangle([(cx, y2), (cx + col_w, y2 + 244)], outline=(82, 86, 92), width=1)

    out = OUT_DIR / "02_uji_ukuran_10_12_14_persen.png"
    b.save(out)
    print(f"Saved {out}")


def build_8dir_board():
    """Papan 03: Grid 8 arah penuh (tanpa flip) × 3 pose pada 45° — 86 px warna + 65 px abu-abu & siluet."""
    dirs = [
        ("0_S", "S (0°)"),
        ("1_SE", "SE (45°)"),
        ("2_E", "E (90°)"),
        ("3_NE", "NE (135°)"),
        ("4_N", "N (180°)"),
        ("5_NW", "NW (225°)"),
        ("6_W", "W (270°)"),
        ("7_SW", "SW (315°)"),
    ]
    poses = [("diam", "Pose 1: Diam"), ("melangkah", "Pose 2: Melangkah"), ("periksa", "Pose 3: Periksa Pasien")]

    W, H = 1480, 1040
    b = Image.new("RGB", (W, H), (232, 229, 222))
    d = ImageDraw.Draw(b)
    f_t = load_font(21)
    f_s = load_font(14)
    f_c = load_font(13)
    f_sm = load_font(12)

    d.text((22, 14), "Audit 8 Arah Penuh (Tanpa Horizontal Flip) × 3 Pose — Blender 5.3 EEVEE (Elevasi 45°, Cahaya Layar Kiri-Atas)", fill=INK_DARK, font=f_t)
    d.text((22, 44), "Setiap sel menunjukkan 86 px (720p warna), 65 px (540p abu-abu), dan 65 px (siluet hitam polos). Cek sisi wadah bambu tetap di pinggul-belakang kiri!", fill=(85, 80, 74), font=f_s)

    left_m = 165
    col_w = (W - left_m - 22) // 8
    for ci, (_, dlbl) in enumerate(dirs):
        cx = left_m + ci * col_w + col_w // 2
        tw = d.textlength(dlbl, font=f_c)
        d.text((cx - tw / 2, 78), dlbl, fill=INK_DARK, font=f_c)

    row_h = 296
    ry0 = 104
    for ri, (pkey, plbl) in enumerate(poses):
        ry = ry0 + ri * (row_h + 14)
        d.rectangle([(18, ry), (W - 18, ry + row_h)], fill=PANEL_LIGHT, outline=(188, 184, 176), width=1)
        d.text((28, ry + 18), plbl, fill=INK_DARK, font=f_c)
        d.text((28, ry + 56), "Atas: 86px Warna", fill=(90, 86, 80), font=f_sm)
        d.text((28, ry + 148), "Tengah: 65px Abu", fill=(90, 86, 80), font=f_sm)
        d.text((28, ry + 236), "Bawah: 65px Siluet", fill=(90, 86, 80), font=f_sm)

        for ci, (dtag, _) in enumerate(dirs):
            cx = left_m + ci * col_w
            if ci > 0:
                d.line([(cx, ry + 8), (cx, ry + row_h - 8)], fill=(198, 194, 186), width=1)
            raw = crop_tight_rgba(DIR8 / f"{pkey}_{dtag}.png")
            s86 = resize_to_height(raw, 86)
            s65g = to_grayscale_rgba(resize_to_height(raw, 65))
            s65s = to_silhouette_rgba(resize_to_height(raw, 65))

            mid_x = cx + col_w // 2
            b.paste(s86, (mid_x - s86.size[0] // 2, ry + 106 - 86), s86)
            b.paste(s65g, (mid_x - s65g.size[0] // 2, ry + 194 - 65), s65g)
            b.paste(s65s, (mid_x - s65s.size[0] // 2, ry + 280 - 65), s65s)

    out = OUT_DIR / "03_grid_8arah_3pose_45deg.png"
    b.save(out)
    print(f"Saved {out}")


def build_blender_vs_2d_stage1():
    """Papan 04 & 05: Banding langsung Blender EEVEE Prarender (86 px) vs 2D Jalur 1 (86 px) di Stage 1 nyata!"""
    # Pakai render 35° serong depan-kiri agar sudutnya setara 1-to-1 dengan konsep 2D Jalur 1 (~35°)
    sp_periksa = crop_tight_rgba(DIR8 / "stage1_35deg_periksa.png")
    sp_jalan = crop_tight_rgba(DIR8 / "stage1_35deg_melangkah.png")

    # Ambil Bahula & Mbok Sari Jalur 1 (2D) untuk layar utuh 05 supaya konsisten!
    trio_figs, _ = extract_figures(J1_TRIO_DIR / "02_gaya_bersama_trio_jalur1.jpg", 3)
    bahula_2d = trio_figs[0]["img"]
    mbok_2d = trio_figs[2]["img"].transpose(Image.Transpose.FLIP_LEFT_RIGHT)

    # 1. Layar Utuh 720p Rumah Mbok Sari dengan Wira PRARENDER BLENDER (86 px)
    im_mbok = Image.open(D720_06 / "10-rumah-2.png").convert("RGB")
    clean_mbok = patch_out_wira06(im_mbok, (600, 276, 684, 380), (0, 108))
    clean_mbok = patch_out_wira06(clean_mbok, (512, 314, 566, 396), (-86, 6))
    clean_mbok = patch_out_wira06(clean_mbok, (516, 254, 568, 326), (-90, 26))

    comp_mbok = clean_mbok.convert("RGBA")
    tint_sore = (255, 228, 175)
    paste_wira_j1(comp_mbok, mbok_2d, 548, 330, 82, tint_sore, 0.14)
    paste_wira_j1(comp_mbok, sp_periksa, 636, 366, 86, tint_sore, 0.14)
    paste_wira_j1(comp_mbok, bahula_2d, 536, 396, 90, tint_sore, 0.14)
    fs_mbok = comp_mbok.convert("RGB")
    fs_mbok.save(OUT_DIR / "05_layar_utuh_blender_mboksari_720p_86px.png")
    print("Saved 05_layar_utuh_blender_mboksari_720p_86px.png")

    # 2. Jembatan Utara (Blender 86 px)
    im_jemb = Image.open(D720_06 / "13-jembatan-utara.png").convert("RGB")
    clean_jemb = patch_out_wira06(im_jemb, (604, 280, 678, 378), (78, 0)).convert("RGBA")
    paste_wira_j1(clean_jemb, sp_jalan, 642, 368, 86, (240, 224, 195), 0.10)
    fs_jemb = clean_jemb.convert("RGB")

    # 3. Hutan Bambu (Blender 86 px + Bahula 2D)
    im_hut = Image.open(D720_06 / "15-hutan.png").convert("RGB")
    clean_hut = patch_out_wira06(im_hut, (606, 294, 676, 378), (92, 10))
    clean_hut = patch_out_wira06(clean_hut, (510, 312, 564, 396), (-74, -4)).convert("RGBA")
    paste_wira_j1(clean_hut, sp_jalan, 642, 368, 86, (165, 215, 210), 0.16)
    paste_wira_j1(clean_hut, bahula_2d, 538, 392, 90, (165, 215, 210), 0.16)
    fs_hut = clean_hut.convert("RGB")

    # 4. Papan 04: Perbandingan langsung 2D Jalur 1 vs Prarender Blender EEVEE di 3 lokasi (Warna & Abu-abu)
    im_2d_mbok = Image.open(J1_TRIO_DIR / "04a_layar_utuh_trio_jalur1_mboksari_720p.png").convert("RGB")
    # Untuk jembatan & hutan, ambil dari papan 01_jalur1_pada_stage1_720p_86px.png atau buat langsung cepat
    j1_poses_2d, _ = extract_figures(J1_2D_STAGE1 / "01a_sumber_wira_jalur1.jpg", 3)
    w2d_jalan = j1_poses_2d[1]["img"]
    im_2d_jemb = patch_out_wira06(im_jemb, (604, 280, 678, 378), (78, 0)).convert("RGBA")
    paste_wira_j1(im_2d_jemb, w2d_jalan, 642, 368, 86, (240, 224, 195), 0.10)
    im_2d_hut = patch_out_wira06(im_hut, (606, 294, 676, 378), (92, 10))
    im_2d_hut = patch_out_wira06(im_2d_hut, (510, 312, 564, 396), (-74, -4)).convert("RGBA")
    paste_wira_j1(im_2d_hut, w2d_jalan, 642, 368, 86, (165, 215, 210), 0.16)
    paste_wira_j1(im_2d_hut, bahula_2d, 538, 392, 90, (165, 215, 210), 0.16)

    cw, ch = 420, 240
    pad = 12
    BW = pad + 3 * (cw + pad)
    BH = 82 + 3 * (ch + 24 + pad) + pad
    board = Image.new("RGB", (BW, BH), BG_DARK)
    d = ImageDraw.Draw(board)
    f_t = load_font(20)
    f_s = load_font(13)
    f_sm = load_font(12)

    d.text((pad, 14), "Banding Mutu Nyata di Stage 1 (86 px · 12% 720p) — Acuan 2D Jalur 1 vs Prarender Blender 5.3 EEVEE", fill=TXT_MAIN, font=f_t)
    d.text((pad, 44), "Kiri: Konsep 2D Jalur 1 | Tengah: Prarender Blender EEVEE dari wira_jalur1.blend (Base Mesh CC0) | Kanan: Abu-abu (Y') Blender.", fill=TXT_MUTED, font=f_s)

    crop_box = (390, 190, 390 + cw, 190 + ch)
    rows_data = [
        ("Rumah Mbok Sari (Sore)", im_2d_mbok, fs_mbok),
        ("Jembatan Utara (Kayu)", im_2d_jemb.convert("RGB"), fs_jemb),
        ("Hutan Bambu (Gelap)", im_2d_hut.convert("RGB"), fs_hut),
    ]
    for ri, (rlbl, im2d, im3d) in enumerate(rows_data):
        ry = 82 + ri * (ch + 24 + pad)
        c2 = im2d.crop(crop_box)
        c3 = im3d.crop(crop_box)
        c3g = to_grayscale_rgb(c3)
        for ci, (clbl, cim, ccol) in enumerate([
            (f"Acuan 2D Jalur 1 — {rlbl}", c2, COL_WARN),
            (f"Prarender Blender EEVEE — {rlbl}", c3, COL_OK),
            (f"Prarender Blender (Abu-abu Y') — {rlbl}", c3g, TXT_MUTED),
        ]):
            cx = pad + ci * (cw + pad)
            d.rectangle([(cx, ry), (cx + cw, ry + 24)], fill=CARD_BG)
            d.text((cx + 8, ry + 4), clbl, fill=ccol, font=f_sm)
            board.paste(cim, (cx, ry + 24))
            d.rectangle([(cx, ry), (cx + cw, ry + 24 + ch)], outline=(78, 82, 88), width=1)

    out = OUT_DIR / "04_banding_blender_vs_2d_stage1.png"
    board.save(out)
    print(f"Saved {out}")


def main():
    build_elevation_board()
    build_size_board()
    build_8dir_board()
    build_blender_vs_2d_stage1()


if __name__ == "__main__":
    main()
