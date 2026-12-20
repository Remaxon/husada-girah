"""
Skrip uji turnaround Wira Jalur 1 & uji gaya bersama Trio Stage 1 (Bahula · Wira · Mbok Sari)
Husada Girah · 13 Desember 2026

Menghasilkan:
1. 03_audit_turnaround_wira_jalur1_86_65_56px.png — 4 tampak turnaround Wira Jalur 1 pada 86/75/65/56 px (Warna, Abu-abu, Siluet)
2. 04a_layar_utuh_trio_jalur1_mboksari_720p.png — Layar utuh 1280x720 Dukuh Wates (Bahula + Wira + Mbok Sari serasi!)
3. 04b_layar_utuh_trio_jalur1_mboksari_540p.png — Layar utuh 960x540 Dukuh Wates
4. 05_uji_pemisahan_trio_stage1_720p_540p.png — Sebelum vs Sesudah (Desa & Hutan) + Lineup Warna/Abu-abu/Siluet 86/65/56 px
"""

from pathlib import Path
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter

ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT.parent / "studi_opsi_a"))
sys.path.insert(0, str(ROOT.parent / "studi_stage1"))
sys.path.insert(0, str(ROOT.parent / "studi_gaya_jalur"))
from buat_papan_uji import extract_figures, resize_to_height, to_grayscale_rgba, to_silhouette_rgba
from uji_stage1 import patch_out_wira06, to_grayscale_rgb
from buat_banding_jalur import paste_wira_j1

D720_06 = Path(r"c:\Calon Arang\.godot\wira06-1280x720-2269")
D540_06 = Path(r"c:\Calon Arang\.godot\wira06-960x540-2359")

TURN_PATH = ROOT / "01_turnaround_wira_jalur1.jpg"
TRIO_PATH = ROOT / "02_gaya_bersama_trio_jalur1.jpg"
J1_POSES_PATH = ROOT.parent / "studi_gaya_jalur" / "01a_sumber_wira_jalur1.jpg"

BG_BOARD = (26, 28, 32)
CARD_BG = (38, 41, 46)
PANEL_LIGHT = (224, 220, 212)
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


def build_turnaround_audit(turn_figs):
    """Papan 03: Audit 4 tampak turnaround Wira Jalur 1 pada 86 / 75 / 65 / 56 px × 3 mode."""
    items = [
        ("1. Depan", turn_figs[0]["img"]),
        ("2. Samping Kiri (Sisi Wadah)", turn_figs[1]["img"]),
        ("3. Samping Kanan (Sisi Lawan)", turn_figs[2]["img"]),
        ("4. Belakang", turn_figs[3]["img"]),
    ]
    W, H = 1220, 1080
    board = Image.new("RGB", (W, H), (232, 229, 222))
    d = ImageDraw.Draw(board)
    f_t = load_font(21)
    f_s = load_font(14)
    f_l = load_font(13)
    f_sm = load_font(12)

    d.text((24, 16), "Audit Turnaround 4 Tampak Wira Jalur 1 (~5 Kepala · Garis Tegas #231815) pada 86 / 75 / 65 / 56 px", fill=INK_DARK, font=f_t)
    d.text((24, 46), "Uji keterbacaan kontur luar, celah lengan–kaki, dan visibilitas wadah bambu di keempat arah pada piksel 1:1.", fill=(90, 86, 80), font=f_s)

    left_m = 136
    col_w = (W - left_m - 24) // 4
    for i, (lbl, _) in enumerate(items):
        cx = left_m + i * col_w + col_w // 2
        tw = d.textlength(lbl, font=f_l)
        d.text((cx - tw / 2, 82), lbl, fill=INK_DARK, font=f_l)

    modes = [
        ("MODE 1\nWarna Datar", lambda im: im),
        ("MODE 2\nAbu-abu (Y')", to_grayscale_rgba),
        ("MODE 3\nSiluet Polos", to_silhouette_rgba),
    ]
    by0 = 112
    bh = 306
    bgap = 14
    for mi, (mlbl, mfn) in enumerate(modes):
        by = by0 + mi * (bh + bgap)
        d.rectangle([(20, by), (W - 20, by + bh)], fill=PANEL_LIGHT, outline=(192, 188, 180), width=1)
        for li, line in enumerate(mlbl.split("\n")):
            d.text((32, by + 18 + li * 18), line, fill=INK_DARK, font=f_l)

        for ci, (_, fim) in enumerate(items):
            cx = left_m + ci * col_w
            if ci > 0:
                d.line([(cx, by + 8), (cx, by + bh - 8)], fill=(198, 194, 186), width=1)
            mim = mfn(fim)

            # Baris atas: 86 & 75 px
            f86 = resize_to_height(mim, 86)
            f75 = resize_to_height(mim, 75)
            ft = by + 124
            x86 = cx + 38
            x75 = cx + col_w // 2 + 24
            board.paste(f86, (x86, ft - 86), f86)
            board.paste(f75, (x75, ft - 75), f75)
            d.text((x86 + 2, ft + 4), "86px", fill=(85, 80, 74), font=f_sm)
            d.text((x75 + 2, ft + 4), "75px", fill=(85, 80, 74), font=f_sm)

            # Baris bawah: 65 & 56 px
            f65 = resize_to_height(mim, 65)
            f56 = resize_to_height(mim, 56)
            fb = by + 268
            x65 = cx + 44
            x56 = cx + col_w // 2 + 28
            board.paste(f65, (x65, fb - 65), f65)
            board.paste(f56, (x56, fb - 56), f56)
            d.text((x65 + 2, fb + 4), "65px", fill=(85, 80, 74), font=f_sm)
            d.text((x56 + 2, fb + 4), "56px", fill=(85, 80, 74), font=f_sm)

    out = ROOT / "03_audit_turnaround_wira_jalur1_86_65_56px.png"
    board.save(out)
    print(f"Saved {out}")


def build_trio_scenes(bahula_im, wira_periksa_im, mbok_im, wira_jalan_im):
    """Tempel trio Jalur 1 serasi (Bahula + Wira + Mbok Sari) di layar utuh 720p & 540p + hutan."""
    # Mbok Sari menghadap kanan ke arah Wira pada adegan interaksi (Wira & Bahula TIDAK di-flip!)
    mbok_facing_right = mbok_im.transpose(Image.Transpose.FLIP_LEFT_RIGHT)

    # --- 1. Layar Utuh 720p Rumah Mbok Sari (10-rumah-2.png) ---
    im720 = Image.open(D720_06 / "10-rumah-2.png").convert("RGB")
    # Hapus Wira 06 lama di jalan (x=600..684, y=276..380) memakai pasir bersih di bawahnya
    clean = patch_out_wira06(im720, (600, 276, 684, 380), (0, 108))
    # Hapus Bahula lama (x=514..562, y=312..394) & Mbok Sari lama (x=516..568, y=254..326) memakai rumput bersih di kiri-bawahnya (x=420..480)
    clean = patch_out_wira06(clean, (512, 314, 566, 396), (-86, 6))
    clean = patch_out_wira06(clean, (516, 254, 568, 326), (-90, 26))

    comp720 = clean.convert("RGBA")
    tint_sore = (255, 228, 175)
    # Urutan depth Y (atas ke bawah): Mbok Sari (y=328), Wira (y=366), Bahula (y=394)
    paste_wira_j1(comp720, mbok_facing_right, 548, 330, 82, tint_sore, 0.14)
    paste_wira_j1(comp720, wira_periksa_im, 634, 366, 86, tint_sore, 0.14)
    paste_wira_j1(comp720, bahula_im, 536, 396, 90, tint_sore, 0.14)
    out_720 = comp720.convert("RGB")
    out_720.save(ROOT / "04a_layar_utuh_trio_jalur1_mboksari_720p.png")
    print("Saved 04a_layar_utuh_trio_jalur1_mboksari_720p.png")

    # --- 2. Layar Utuh 540p Rumah Mbok Sari (10-rumah-2.png) ---
    im540 = Image.open(D540_06 / "10-rumah-2.png").convert("RGB")
    clean540 = patch_out_wira06(im540, (450, 207, 514, 286), (0, 82))
    clean540 = patch_out_wira06(clean540, (384, 236, 426, 298), (-64, 5))
    clean540 = patch_out_wira06(clean540, (386, 190, 428, 246), (-68, 20))
    comp540 = clean540.convert("RGBA")
    paste_wira_j1(comp540, mbok_facing_right, 411, 248, 62, tint_sore, 0.14)
    paste_wira_j1(comp540, wira_periksa_im, 476, 274, 65, tint_sore, 0.14)
    paste_wira_j1(comp540, bahula_im, 402, 297, 68, tint_sore, 0.14)
    out_540 = comp540.convert("RGB")
    out_540.save(ROOT / "04b_layar_utuh_trio_jalur1_mboksari_540p.png")
    print("Saved 04b_layar_utuh_trio_jalur1_mboksari_540p.png")

    # --- 3. Adegan Hutan Bambu (15-hutan.png) dengan Bahula + Wira Jalur 1 ---
    im_h = Image.open(D720_06 / "15-hutan.png").convert("RGB")
    clean_h = patch_out_wira06(im_h, (606, 294, 676, 378), (92, 10))
    # Hapus Bahula lama di hutan (x=512..562, y=312..394) memakai jalan/rumput kiri (dx=-76, dy=-2)
    clean_h = patch_out_wira06(clean_h, (510, 312, 564, 396), (-74, -4))
    comp_h = clean_h.convert("RGBA")
    tint_hutan = (165, 215, 210)
    paste_wira_j1(comp_h, wira_jalan_im, 642, 368, 86, tint_hutan, 0.16)
    paste_wira_j1(comp_h, bahula_im, 538, 392, 90, tint_hutan, 0.16)
    out_h = comp_h.convert("RGB")

    # --- 4. Papan 05: Sebelum vs Sesudah (Desa & Hutan) + Uji Pengenalan Trio 86 / 65 / 56 px ---
    W, H = 1480, 980
    b = Image.new("RGB", (W, H), BG_BOARD)
    d = ImageDraw.Draw(b)
    f_t = load_font(21)
    f_s = load_font(14)
    f_c = load_font(13)
    f_sm = load_font(12)

    d.text((20, 14), "Uji Gaya Bersama & Pemisahan Peran Jalur 1 — Mpu Bahula · Tabib Wira · Mbok Sari", fill=TXT_MAIN, font=f_t)
    d.text((20, 44), "Atas: Sebelum (trio lama 4 kepala chibi) vs Sesudah (trio Jalur 1 ~5 kepala serasi) di Desa & Hutan. Bawah: uji pengenalan 86 / 65 / 56 px.", fill=TXT_MUTED, font=f_s)

    # Baris Atas: 4 panel (350×240): Desa Sebelum, Desa Sesudah, Desa Abu-abu, Hutan Sesudah (Bahula + Wira)
    pw, ph = 350, 240
    pad = 14
    crop_d = (400, 190, 400 + pw, 190 + ph)
    crop_h = (420, 200, 420 + pw, 200 + ph)

    top_panels = [
        ("SEBELUM · Trio Lama (Chibi 4 Kepala)", im720.crop(crop_d), (235, 145, 130)),
        ("SESUDAH · Trio Jalur 1 (Desa · 86 px)", out_720.crop(crop_d), COL_OK),
        ("SESUDAH · Trio Jalur 1 (Abu-abu Y')", to_grayscale_rgb(out_720.crop(crop_d)), COL_WARN),
        ("SESUDAH · Bahula + Wira (Hutan · 86 px)", out_h.crop(crop_h), COL_OK),
    ]
    ry1 = 80
    for idx, (lbl, cim, col) in enumerate(top_panels):
        px = 20 + idx * (pw + pad)
        d.rectangle([(px, ry1), (px + pw, ry1 + 24)], fill=CARD_BG)
        d.text((px + 8, ry1 + 4), lbl, fill=col, font=f_c)
        b.paste(cim, (px, ry1 + 24))
        d.rectangle([(px, ry1), (px + pw, ry1 + 24 + ph)], outline=(78, 82, 88), width=1)

    # Baris Bawah: Panel Terang Uji Pengenalan Trio (Bahula · Wira · Mbok Sari) pada 86 px, 65 px, 56 px × Warna / Abu-abu / Siluet
    ry2 = ry1 + 24 + ph + 20
    bot_h = H - ry2 - 20
    d.rectangle([(20, ry2), (W - 20, ry2 + bot_h)], fill=(228, 224, 216), outline=(140, 136, 130), width=1)
    d.text((34, ry2 + 12), "Uji Pengenalan Peran & Siluet Trio (Bahula · Wira · Mbok Sari) pada Piksel Aktual 1:1 — 86 px (720p), 65 px (540p), 56 px (kontrol 540p)", fill=INK_DARK, font=f_s)

    scales = [
        ("86 px (12% 720p)", 90, 86, 82),
        ("65 px (12% 540p)", 68, 65, 62),
        ("56 px (Kontrol 540p)", 59, 56, 53),
    ]
    modes = [
        ("Warna Datar", lambda im: im),
        ("Abu-abu (Y')", to_grayscale_rgba),
        ("Siluet Polos", to_silhouette_rgba),
    ]
    sec_w = (W - 60) // 3
    for s_idx, (slbl, hb, hw, hm) in enumerate(scales):
        sx = 34 + s_idx * sec_w
        d.text((sx + 8, ry2 + 44), slbl, fill=INK_DARK, font=f_c)
        if s_idx > 0:
            d.line([(sx - 8, ry2 + 44), (sx - 8, ry2 + bot_h - 14)], fill=(192, 188, 180), width=1)

        sb = resize_to_height(bahula_im, hb)
        sw = resize_to_height(wira_periksa_im, hw)
        sm = resize_to_height(mbok_im, hm)

        for m_idx, (mlbl, mfn) in enumerate(modes):
            my = ry2 + 80 + m_idx * 172
            d.text((sx + 8, my + 48), mlbl, fill=(90, 86, 80), font=f_sm)
            foot_y = my + 124
            xb = sx + 112
            xw = sx + 210
            xm = sx + 324

            ib, iw, im_m = mfn(sb), mfn(sw), mfn(sm)
            b.paste(ib, (xb - ib.size[0] // 2, foot_y - ib.size[1]), ib)
            b.paste(iw, (xw - iw.size[0] // 2, foot_y - iw.size[1]), iw)
            b.paste(im_m, (xm - im_m.size[0] // 2, foot_y - im_m.size[1]), im_m)

            if m_idx == 0:
                for tx, tlbl in [(xb, "Bahula"), (xw, "Wira"), (xm, "Mbok Sari")]:
                    tw = d.textlength(tlbl, font=f_sm)
                    d.text((tx - tw / 2, foot_y + 8), tlbl, fill=INK_DARK, font=f_sm)

    b.save(ROOT / "05_uji_pemisahan_trio_stage1_720p_540p.png")
    print("Saved 05_uji_pemisahan_trio_stage1_720p_540p.png")


def main():
    turn_figs, _ = extract_figures(TURN_PATH, 4)
    trio_figs, _ = extract_figures(TRIO_PATH, 3)
    j1_poses, _ = extract_figures(J1_POSES_PATH, 3)

    print("=== Dimensi Turnaround Wira Jalur 1 ===")
    for i, f in enumerate(turn_figs):
        w, h = f["img"].size
        print(f"  V{i+1}: {w}x{h} px (rasio w/h={w/h:.2f}), bbox={f['orig_bbox']}")

    print("=== Dimensi Trio Gaya Bersama Jalur 1 ===")
    for lbl, f in zip(["Bahula", "Wira", "Mbok Sari"], trio_figs):
        w, h = f["img"].size
        print(f"  {lbl:10s}: {w}x{h} px (rasio w/h={w/h:.2f}), bbox={f['orig_bbox']}")

    build_turnaround_audit(turn_figs)
    build_trio_scenes(trio_figs[0]["img"], trio_figs[1]["img"], trio_figs[2]["img"], j1_poses[1]["img"])


if __name__ == "__main__":
    main()
