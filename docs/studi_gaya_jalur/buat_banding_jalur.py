"""
Skrip pembanding Jalur 1 (Wira distilisasi ke peta Dukuh Wates sekarang)
vs Jalur 2 (Style Frame adegan penuh Hybrid Illustration Dark Folklore 6,5 kepala)
Husada Girah · 13 Desember 2026
"""

from pathlib import Path
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter

ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT.parent / "studi_opsi_a"))
sys.path.insert(0, str(ROOT.parent / "studi_stage1"))
from buat_papan_uji import extract_figures, resize_to_height
from uji_stage1 import patch_out_wira06, to_grayscale_rgb, luma_rgb

D720_06 = Path(r"c:\Calon Arang\.godot\wira06-1280x720-2269")
OPSI_A_STAGE1 = ROOT.parent / "studi_stage1"

SRC_J1 = ROOT / "01a_sumber_wira_jalur1.jpg"
SRC_J2 = ROOT / "02a_sumber_styleframe_jalur2.jpg"

BG_BOARD = (26, 28, 32)
CARD_BG = (38, 41, 46)
TXT_MAIN = (240, 236, 226)
TXT_MUTED = (182, 178, 168)
COL_J1 = (135, 210, 160)
COL_J2 = (238, 196, 120)


def load_font(size: int):
    for name in ["segoeui.ttf", "arial.ttf", "DejaVuSans.ttf"]:
        try:
            return ImageFont.truetype(name, size)
        except OSError:
            continue
    return ImageFont.load_default()


def apply_ambient_tint(sprite_rgba: Image.Image, tint_rgb, strength: float = 0.14) -> Image.Image:
    """Beri bias cahaya lingkungan halus (setara CanvasModulate ringan) agar menyatu dengan suhu warna latar."""
    arr = np.array(sprite_rgba, dtype=np.float32)
    rgb = arr[:, :, :3]
    tint = np.array(tint_rgb, dtype=np.float32).reshape((1, 1, 3))
    # Multiply halus
    mult = rgb * (tint / 255.0)
    blended = rgb * (1.0 - strength) + mult * strength
    out = np.zeros_like(arr, dtype=np.uint8)
    out[:, :, :3] = np.clip(blended, 0, 255)
    out[:, :, 3] = arr[:, :, 3].astype(np.uint8)
    return Image.fromarray(out, mode="RGBA")


def paste_wira_j1(base_rgba: Image.Image, sprite_rgba: Image.Image, foot_x: int, foot_y: int, target_h: int, tint_rgb, tint_strength: float):
    sp = resize_to_height(sprite_rgba, target_h)
    sp = apply_ambient_tint(sp, tint_rgb, tint_strength)
    sw, sh = sp.size

    # Bayangan kontak terpisah sedikit lebih tegas mengikuti gaya Dukuh Wates
    sh_w = max(18, int(round(target_h * 0.50)))
    sh_h = max(7, int(round(target_h * 0.16)))
    shadow = Image.new("RGBA", (sh_w + 8, sh_h + 8), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.ellipse([(4, 4), (4 + sh_w, 4 + sh_h)], fill=(20, 16, 12, 118))
    shadow = shadow.filter(ImageFilter.GaussianBlur(radius=1.4))

    base_rgba.alpha_composite(shadow, (foot_x - shadow.size[0] // 2, foot_y - shadow.size[1] // 2 - 2))
    base_rgba.alpha_composite(sp, (foot_x - sw // 2, foot_y - sh))
    return (foot_x - sw // 2, foot_y - sh, foot_x + sw // 2, foot_y)


def measure_contrast_region(bg_rgb: Image.Image, box_xyxy, sprite_rgba: Image.Image):
    x0, y0, x1, y1 = box_xyxy
    W, H = bg_rgb.size
    pad = 24
    region = np.array(bg_rgb.crop((max(0, x0 - pad), max(0, y0 - pad), min(W, x1 + pad), min(H, y1 + pad))), dtype=np.float32)
    med_bg = float(np.median(luma_rgb(region)))
    sp_arr = np.array(sprite_rgba, dtype=np.float32)
    vals = luma_rgb(sp_arr[:, :, :3])[sp_arr[:, :, 3] > 180]
    p85 = float(np.percentile(vals, 85))
    p15 = float(np.percentile(vals, 15))
    return round(med_bg, 1), round(abs(p85 - med_bg), 1), round(abs(p15 - med_bg), 1), round(max(abs(p85 - med_bg), abs(p15 - med_bg)), 1)


def main():
    j1_figs, _ = extract_figures(SRC_J1, 3)
    p_diam = j1_figs[0]["img"]
    p_jalan = j1_figs[1]["img"]
    p_periksa = j1_figs[2]["img"]

    print("=== Dimensi Ekstrak Wira Jalur 1 ===")
    for name, im in [("Diam", p_diam), ("Melangkah", p_jalan), ("Periksa", p_periksa)]:
        w, h = im.size
        print(f"  {name:10s}: {w}x{h} px (rasio w/h={w/h:.2f})")

    # 1. Buat 3 layar utuh Jalur 1 pada Stage 1 (720p, 86 px, dengan bias cahaya lingkungan)
    # 1a. Rumah Mbok Sari (sore hangat)
    im_mbok = Image.open(D720_06 / "10-rumah-2.png").convert("RGB")
    clean_mbok = patch_out_wira06(im_mbok, (600, 276, 684, 380), (0, 108))
    j1_mbok_rgba = clean_mbok.convert("RGBA")
    box_mbok = paste_wira_j1(j1_mbok_rgba, p_periksa, 636, 366, 86, (255, 228, 175), 0.14)
    j1_mbok = j1_mbok_rgba.convert("RGB")
    j1_mbok.save(ROOT / "01b_jalur1_layar_utuh_mboksari_720p_86px.png")

    # 1b. Jembatan Utara (hangat-netral)
    im_jemb = Image.open(D720_06 / "13-jembatan-utara.png").convert("RGB")
    clean_jemb = patch_out_wira06(im_jemb, (604, 280, 678, 378), (78, 0))
    j1_jemb_rgba = clean_jemb.convert("RGBA")
    box_jemb = paste_wira_j1(j1_jemb_rgba, p_jalan, 642, 368, 86, (240, 224, 195), 0.10)
    j1_jemb = j1_jemb_rgba.convert("RGB")

    # 1c. Hutan Bambu (hijau-biru sejuk)
    im_hutan = Image.open(D720_06 / "15-hutan.png").convert("RGB")
    clean_hutan = patch_out_wira06(im_hutan, (606, 294, 676, 378), (92, 10))
    j1_hutan_rgba = clean_hutan.convert("RGBA")
    box_hutan = paste_wira_j1(j1_hutan_rgba, p_jalan, 640, 368, 86, (165, 215, 210), 0.16)
    j1_hutan = j1_hutan_rgba.convert("RGB")

    # Ukur kontras Jalur 1 pada 3 adegan
    print("\n=== Kontras Luma Y' Jalur 1 (86 px) ===")
    for lbl, bg_clean, bx, sp_ref, tint, st in [
        ("Mbok Sari (Sore)", clean_mbok, box_mbok, p_periksa, (255, 228, 175), 0.14),
        ("Jembatan Utara", clean_jemb, box_jemb, p_jalan, (240, 224, 195), 0.10),
        ("Hutan Bambu", clean_hutan, box_hutan, p_jalan, (165, 215, 210), 0.16),
    ]:
        sp_eval = apply_ambient_tint(resize_to_height(sp_ref, 86), tint, st)
        bg_m, dl, dd, db = measure_contrast_region(bg_clean, bx, sp_eval)
        print(f"  {lbl:18s}: Y_latar={bg_m:5.1f} | ΔTerang={dl:5.1f} | ΔGelap={dd:5.1f} | ΔTerbaik={db:5.1f}")

    # 2. Papan Banding Opsi A (6,5 kepala tak menyatu) vs Jalur 1 (5 kepala garis tegas menyatu) pada 3 lokasi
    f_title = load_font(20)
    f_sub = load_font(13)
    f_col = load_font(14)
    f_sm = load_font(12)

    cw, ch = 420, 240
    pad = 12
    bw1 = pad + 3 * (cw + pad)
    bh1 = 82 + 3 * (ch + 24 + pad) + pad
    b1 = Image.new("RGB", (bw1, bh1), BG_BOARD)
    d1 = ImageDraw.Draw(b1)
    d1.text((pad, 14), "Uji Adaptasi Jalur 1 — Wira Garis Tegas (~5 Kepala + Bias Cahaya) vs Opsi A (6,5 Kepala) di Peta Saat Ini", fill=TXT_MAIN, font=f_title)
    d1.text((pad, 44), "Lokasi, skala (86 px = 12% 720p), dan peta Dukuh Wates sama persis. Kanan: uji abu-abu (Y') untuk Jalur 1.", fill=TXT_MUTED, font=f_sub)

    opsi_a_files = [
        ("Rumah Mbok Sari (Sore)", OPSI_A_STAGE1 / "05a_layar_utuh_desa_mboksari_720p_86px.png", j1_mbok),
        ("Jembatan Utara (Papan Kayu)", OPSI_A_STAGE1 / "05c_layar_utuh_jembatan_720p_86px.png", j1_jemb),
        ("Hutan Bambu (Gelap)", OPSI_A_STAGE1 / "05b_layar_utuh_hutan_720p_86px.png", j1_hutan),
    ]
    crop_box = (390, 190, 390 + cw, 190 + ch)
    for r_idx, (lbl, path_a, im_j1) in enumerate(opsi_a_files):
        im_a = Image.open(path_a).convert("RGB").crop(crop_box)
        im_1 = im_j1.crop(crop_box)
        im_1g = to_grayscale_rgb(im_1)
        ry = 82 + r_idx * (ch + 24 + pad)
        for c_idx, (clbl, cim, ccol) in enumerate([
            (f"Opsi A (6,5 kepala · Tidak menyatu) — {lbl}", im_a, (235, 145, 130)),
            (f"Jalur 1 (~5 kepala · Garis tegas) — {lbl}", im_1, COL_J1),
            (f"Jalur 1 (Abu-abu Y') — {lbl}", im_1g, COL_J2),
        ]):
            cx = pad + c_idx * (cw + pad)
            d1.rectangle([(cx, ry), (cx + cw, ry + 24)], fill=CARD_BG)
            d1.text((cx + 8, ry + 4), clbl, fill=ccol, font=f_sm)
            b1.paste(cim, (cx, ry + 24))
            d1.rectangle([(cx, ry), (cx + cw, ry + 24 + ch)], outline=(72, 76, 82), width=1)

    b1.save(ROOT / "01_jalur1_pada_stage1_720p_86px.png")
    print("Saved 01_jalur1_pada_stage1_720p_86px.png")

    # 3. Jalur 2 Full 1280x720 (bersih & dengan bingkai HUD asli 10-rumah-2.png)
    j2_full = Image.open(SRC_J2).convert("RGB").resize((1280, 720), Image.Resampling.LANCZOS)
    j2_full.save(ROOT / "02b_jalur2_styleframe_1280x720_bersih.png")

    # Tempel potongan HUD asli (atas, bawah, panel kanan) dari 10-rumah-2.png untuk pembanding adil
    j2_hud = j2_full.copy()
    # Area HUD pada 1280x720:
    # - Bilah atas: y=0..96 (kiri 0..456, tengah 464..832, skor 840..1088, minimap 1098..1274 y=0..246)
    # - Panel catatan diagnosis kanan: x=995..1274, y=246..368
    # - Bilah bawah: y=632..720
    hud_rects = [
        (8, 6, 456, 98),
        (466, 6, 834, 98),
        (842, 6, 1088, 98),
        (1098, 6, 1274, 246),
        (995, 248, 1274, 366),
        (8, 634, 1272, 714),
    ]
    for rect in hud_rects:
        j2_hud.paste(im_mbok.crop(rect), rect[:2])
    j2_hud.save(ROOT / "02c_jalur2_styleframe_1280x720_dengan_hud.png")
    print("Saved 02b & 02c Jalur 2 1280x720")

    # 4. PAPAN KEPUTUSAN UTAMA: JALUR 1 vs JALUR 2 (Side-by-Side 1600x1060)
    MW, MH = 1560, 1040
    m = Image.new("RGB", (MW, MH), BG_BOARD)
    dm = ImageDraw.Draw(m)
    dm.text((20, 16), "Papan Keputusan Gaya — Jalur 1 (Wira Diadaptasi ke Peta Sekarang) vs Jalur 2 (Seluruh Adegan Naik Kelas)", fill=TXT_MAIN, font=load_font(22))
    dm.text((20, 48), "Adegan identik: Rumah Pasien 2 (Mbok Sari), Mpu Bahula, Tabib Wira (Alternatif 1), kebun Kunyit, obor & jalan desa pada resolusi setara 1280×720.", fill=TXT_MUTED, font=f_sub)

    col_w = 750
    panel_h = 422  # 750 x 422 = persis 16:9!
    j1_disp = j1_mbok.resize((col_w, panel_h), Image.Resampling.LANCZOS)
    j2_disp = j2_hud.resize((col_w, panel_h), Image.Resampling.LANCZOS)

    # Baris 1: Warna Penuh (16:9 dengan HUD)
    y_r1 = 84
    for idx, (lbl, im_d, col) in enumerate([
        ("JALUR 1 · Peta Dukuh Wates Sekarang + Wira Garis Tegas (~5 Kepala · 86 px)", j1_disp, COL_J1),
        ("JALUR 2 · Seluruh Dunia + Bahula + Mbok Sari + Wira (6,5 Kepala · Dark Folklore)", j2_disp, COL_J2),
    ]):
        x = 20 + idx * (col_w + 20)
        dm.rectangle([(x, y_r1), (x + col_w, y_r1 + 28)], fill=CARD_BG)
        dm.text((x + 10, y_r1 + 6), lbl, fill=col, font=f_col)
        m.paste(im_d, (x, y_r1 + 28))
        dm.rectangle([(x, y_r1), (x + col_w, y_r1 + 28 + panel_h)], outline=(82, 86, 94), width=1)

    # Baris 2: Kiri = Close-up 1:1 Warna & Abu-abu Jalur 1; Kanan = Close-up 1:1 Warna & Abu-abu Jalur 2
    y_r2 = y_r1 + 28 + panel_h + 18
    sub_w = 370
    sub_h = 260
    # Crop interaksi 1:1 (x=320..690, y=170..430) pada 1280x720
    c_j1 = j1_mbok.crop((335, 175, 335 + sub_w, 175 + sub_h))
    c_j1g = to_grayscale_rgb(c_j1)
    c_j2 = j2_full.crop((355, 185, 355 + sub_w, 185 + sub_h))
    c_j2g = to_grayscale_rgb(c_j2)

    sub_items = [
        (20, "Jalur 1 · Zoom 1:1 (Piksel Aktual 720p)", c_j1, COL_J1),
        (20 + sub_w + 10, "Jalur 1 · Abu-abu (Y')", c_j1g, TXT_MUTED),
        (790, "Jalur 2 · Zoom 1:1 (Piksel Aktual 720p)", c_j2, COL_J2),
        (790 + sub_w + 10, "Jalur 2 · Abu-abu (Y')", c_j2g, TXT_MUTED),
    ]
    for sx, slbl, sim, scol in sub_items:
        dm.rectangle([(sx, y_r2), (sx + sub_w, y_r2 + 24)], fill=CARD_BG)
        dm.text((sx + 8, y_r2 + 4), slbl, fill=scol, font=f_sm)
        m.paste(sim, (sx, y_r2 + 24))
        dm.rectangle([(sx, y_r2), (sx + sub_w, y_r2 + 24 + sub_h)], outline=(78, 82, 88), width=1)

    # Baris 3: Ringkasan Dampak Lingkup & Biaya Kerja
    y_r3 = y_r2 + 24 + sub_h + 16
    box_h = MH - y_r3 - 18
    for idx, (title, lines, col) in enumerate([
        (
            "RINGKASAN DAMPAK JALUR 1 (Hemat Waktu · Pertahankan Peta Stage 1)",
            [
                "• Aset yang perlu dibuat/diubah: Wira baru + pembaruan ringan Bahula, 4 warga & potret HUD agar ~5 kepala serasi.",
                "• Peta Dukuh Wates (rumah, jalan, jembatan, hutan, herbal, tumbukan) tetap terpakai (cukup penyesuaian cahaya ringan).",
                "• Risiko waktu paling rendah; estetika akhir 2D Stylized Indie hangat (lebih dekat ke Cult of the Lamb / RPG klasik).",
            ],
            COL_J1,
        ),
        (
            "RINGKASAN DAMPAK JALUR 2 (Mutu Steam Dark Folklore · Rombak Penuh Stage 1)",
            [
                "• Aset yang perlu dirombak total: Wira + Bahula + 4 warga + potret HUD + seluruh tanah, rumah, pohon, jembatan & herbal.",
                "• Memenuhi sasaran 'Hybrid Illustration' dewasa ala Ravenswatch & atmosfer Dark Folklore Jawa abad XI secara utuh.",
                "• Cakupan pekerjaan & revisi seni Stage 1 jauh lebih besar (perlu dikunci sejak awal agar tidak tumpang tindih).",
            ],
            COL_J2,
        ),
    ]):
        bx = 20 + idx * (col_w + 20)
        dm.rectangle([(bx, y_r3), (bx + col_w, y_r3 + box_h)], fill=CARD_BG, outline=(82, 86, 94), width=1)
        dm.text((bx + 12, y_r3 + 10), title, fill=col, font=f_col)
        for li, line in enumerate(lines):
            dm.text((bx + 12, y_r3 + 36 + li * 22), line, fill=TXT_MAIN, font=f_sm)

    m.save(ROOT / "03_papan_keputusan_jalur1_vs_jalur2.png")
    print("Saved 03_papan_keputusan_jalur1_vs_jalur2.png")


if __name__ == "__main__":
    main()
