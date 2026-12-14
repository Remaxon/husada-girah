"""
Skrip uji tempel skala bermain Proporsi A (Alternatif 1) pada seluruh Stage 1 (Dukuh Wates)
Husada Girah · 13 Desember 2026

Memakai tangkapan layar nyata arsip Stage 1:
- 1280x720 zoom 1,35 (wira06-1280x720-2269: skala dunia ~12% / 86-88 px; 08-tanpa-kabut dari wira07-1280x720-9832)
- 960x540 zoom 1,35 (wira06-960x540-2359: skala dunia ~12% / 65 px; 08-tanpa-kabut dari wira07-960x540-9635)
- Pembanding Wira 07 dari wira07-1280x720-9832 (zoom 1,76)

Menghasilkan papan uji di docs/studi_stage1/ dan mencetak metrik kontras luma Y' per lokasi.
"""

from pathlib import Path
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter

ROOT = Path(__file__).resolve().parent
OPSI_A_DIR = ROOT.parent / "studi_opsi_a"
sys.path.insert(0, str(OPSI_A_DIR))
from buat_papan_uji import extract_figures, resize_to_height, to_grayscale_rgba

D720_06 = Path(r"c:\Calon Arang\.godot\wira06-1280x720-2269")
D540_06 = Path(r"c:\Calon Arang\.godot\wira06-960x540-2359")
D720_07 = Path(r"c:\Calon Arang\.godot\wira07-1280x720-9832")
D540_07 = Path(r"c:\Calon Arang\.godot\wira07-960x540-9635")

BG_BOARD = (28, 30, 32)
CARD_BG = (40, 42, 46)
TXT_MAIN = (238, 234, 224)
TXT_MUTED = (182, 178, 168)
ACCENT_OK = (140, 210, 150)
ACCENT_WARN = (238, 195, 110)

# 15 lokasi mencakup seluruh rute aktif Stage 1 Dukuh Wates:
# (id, label, filename, source_tag, pose_key, dx86, dy86, dx75, dy75)
# dx/dy relatif terhadap pusat Wira (640, 360) di 720p (otomatis diskala 0.75 untuk 540p)
LOCATIONS = [
    ("01", "Desa Awal (Sore + Bahula)", "01-awal.png", "06", "diam", 90, 6, 152, 6),
    ("02", "Pusat Desa (Sumur + Bahula)", "07-pusat.png", "06", "jalan", -65, 58, 22, 58),
    ("03", "Gerbang (Berkabut)", "08-gerbang.png", "06", "belakang", 42, 48, 102, 48),
    ("04", "Gerbang (Terbuka/Tanpa Kabut)", "08-tanpa-kabut.png", "07", "belakang", 88, 32, 150, 32),
    ("05", "Rumah Pasien 1 · Pak Kartono", "09-rumah-1.png", "06", "periksa", 78, 14, 148, 14),
    ("06", "Rumah Pasien 2 · Mbok Sari", "10-rumah-2.png", "06", "periksa", 76, 18, 144, 18),
    ("07", "Rumah Pasien 3 · Nyi Warni", "11-rumah-3.png", "06", "periksa", 80, 12, 148, 12),
    ("08", "Rumah Pasien 4 · Kang Jaka", "12-rumah-4.png", "06", "periksa", 74, 24, 140, 24),
    ("09", "Jembatan Utara (Sungai)", "13-jembatan-utara.png", "06", "jalan", 56, 8, 108, 8),
    ("10", "Jembatan Selatan (Sungai)", "14-jembatan-selatan.png", "06", "jalan", 56, 8, 108, 8),
    ("11", "Hutan Bambu (Persimpangan)", "15-hutan.png", "06", "jalan", 84, 14, 152, 14),
    ("12", "Tepi Utara (Gerbang Terkunci)", "16-utara.png", "06", "belakang", 112, 40, 174, 40),
    ("13", "Tepi Barat (Hutan + Babi)", "17-barat.png", "06", "diam", 80, 16, 146, 16),
    ("14", "Tepi Timur (Seberang Sungai)", "18-timur.png", "06", "jalan", -62, 52, 4, 52),
    ("15", "Tepi Selatan (Kanopi Rimbun)", "19-selatan.png", "06", "diam", 92, 46, 154, 46),
]


def load_font(size: int):
    for name in ["segoeui.ttf", "arial.ttf", "DejaVuSans.ttf"]:
        try:
            return ImageFont.truetype(name, size)
        except OSError:
            continue
    return ImageFont.load_default()


def paste_wira_with_shadow(base: Image.Image, sprite_rgba: Image.Image, foot_x: int, foot_y: int, target_h: int):
    """Tempel Wira Proporsi A pada titik pijak (foot_x, foot_y) dengan bayangan kontak terpisah."""
    sp = resize_to_height(sprite_rgba, target_h)
    sw, sh = sp.size

    # Bayangan kontak elips tipis terpisah di lantai (tanpa persegi latar)
    sh_w = max(16, int(round(target_h * 0.44)))
    sh_h = max(6, int(round(target_h * 0.14)))
    shadow_layer = Image.new("RGBA", (sh_w + 8, sh_h + 8), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow_layer)
    sd.ellipse([(4, 4), (4 + sh_w, 4 + sh_h)], fill=(16, 14, 12, 105))
    shadow_layer = shadow_layer.filter(ImageFilter.GaussianBlur(radius=1.5))

    sx = foot_x - shadow_layer.size[0] // 2
    sy = foot_y - shadow_layer.size[1] // 2 - 1
    base.alpha_composite(shadow_layer, (sx, sy))

    px = foot_x - sw // 2
    py = foot_y - sh
    base.alpha_composite(sp, (px, py))
    return (px, py, px + sw, py + sh)


def luma_rgb(arr_rgb: np.ndarray) -> np.ndarray:
    a = arr_rgb.astype(np.float32)
    return 0.2126 * a[:, :, 0] + 0.7152 * a[:, :, 1] + 0.0722 * a[:, :, 2]


def to_grayscale_rgb(im: Image.Image) -> Image.Image:
    arr = np.array(im.convert("RGB"), dtype=np.float32)
    y = np.clip(0.2126 * arr[:, :, 0] + 0.7152 * arr[:, :, 1] + 0.0722 * arr[:, :, 2], 0, 255).astype(np.uint8)
    return Image.fromarray(np.stack([y, y, y], axis=2), mode="RGB")


def patch_out_wira06(im_rgb: Image.Image, box_xyxy, src_shift_xy):
    """Ganti area Wira 06 lama dengan tambalan tanah/papan tetangga ber-feather halus untuk mockup layar utuh."""
    out = im_rgb.copy()
    x0, y0, x1, y1 = box_xyxy
    dx, dy = src_shift_xy
    pw, ph = x1 - x0, y1 - y0
    patch = im_rgb.crop((x0 + dx, y0 + dy, x1 + dx, y1 + dy)).convert("RGBA")

    # Mask feather lembut di tepi tambalan
    mask = Image.new("L", (pw, ph), 255)
    md = ImageDraw.Draw(mask)
    feather = 10
    for i in range(feather):
        val = int(255 * (i + 1) / (feather + 1))
        md.rectangle([(i, i), (pw - 1 - i, ph - 1 - i)], outline=val)
    out.paste(patch, (x0, y0), mask)
    return out


def measure_local_contrast(bg_rgb: Image.Image, box_xyxy, sprite_rgba: Image.Image):
    """Hitung median luma latar di sekitar kotak Wira vs median luma Wira (keseluruhan, selempang/atas, wdihan/bawah)."""
    x0, y0, x1, y1 = box_xyxy
    W, H = bg_rgb.size
    pad = 24
    rx0, ry0 = max(0, x0 - pad), max(0, y0 - pad)
    rx1, ry1 = min(W, x1 + pad), min(H, y1 + pad)
    region = np.array(bg_rgb.crop((rx0, ry0, rx1, ry1)), dtype=np.float32)
    bg_y = luma_rgb(region)
    med_bg = float(np.median(bg_y))
    p10_bg = float(np.percentile(bg_y, 10))
    p90_bg = float(np.percentile(bg_y, 90))

    sp_arr = np.array(sprite_rgba, dtype=np.float32)
    alpha_mask = sp_arr[:, :, 3] > 180
    sp_y = luma_rgb(sp_arr[:, :, :3])
    vals = sp_y[alpha_mask]
    # Pisahkan terang (selempang/kulit p85) dan gelap (wdihan/rambut p15)
    wira_light = float(np.percentile(vals, 85))
    wira_dark = float(np.percentile(vals, 15))
    wira_med = float(np.median(vals))
    # Kontras terbaik dari elemen terang atau gelap Wira terhadap latar
    d_light = abs(wira_light - med_bg)
    d_dark = abs(wira_dark - med_bg)
    best_contrast = max(d_light, d_dark)
    return {
        "bg_med": round(med_bg, 1),
        "bg_p10": round(p10_bg, 1),
        "bg_p90": round(p90_bg, 1),
        "wira_med": round(wira_med, 1),
        "wira_light_p85": round(wira_light, 1),
        "wira_dark_p15": round(wira_dark, 1),
        "delta_light": round(d_light, 1),
        "delta_dark": round(d_dark, 1),
        "best_delta": round(best_contrast, 1),
    }


def build_15loc_boards(poses: dict):
    """Bangun papan 15 lokasi untuk 720p (Warna & Abu-abu) dan 540p (Warna + strip abu-abu)."""
    f_title = load_font(22)
    f_sub = load_font(14)
    f_card = load_font(13)
    f_sm = load_font(11)

    # --- 1 & 2: 720p (86 px & 75 px), 5 baris × 3 kolom ---
    tile_w, tile_h = 492, 246
    hdr_h = 26
    pad = 14
    cols, rows = 3, 5
    BW = pad + cols * (tile_w + pad)
    BH = 84 + rows * (tile_h + hdr_h + pad) + pad

    board_720 = Image.new("RGB", (BW, BH), BG_BOARD)
    board_720_gray = Image.new("RGB", (BW, BH), BG_BOARD)
    d7 = ImageDraw.Draw(board_720)
    d7g = ImageDraw.Draw(board_720_gray)

    title_720 = "Uji Tempel Proporsi A (Alternatif 1) — Seluruh 15 Lokasi Stage 1 Dukuh Wates · 1280×720 (1:1 Piksel Aktual)"
    sub_720 = "Kiri di tiap ubin: arsip tokoh lama (Bahula, warga, Wira 06/07). Kanan: Wira Proporsi A pada 86 px (12% layar) & 75 px (kontrol historis) + bayangan kontak."
    d7.text((pad, 16), title_720, fill=TXT_MAIN, font=f_title)
    d7.text((pad, 46), sub_720, fill=TXT_MUTED, font=f_sub)
    d7g.text((pad, 16), title_720 + " · ABU-ABU (Y')", fill=TXT_MAIN, font=f_title)
    d7g.text((pad, 46), "Uji pemisahan nilai terang–gelap murni (Y' = 0,2126R + 0,7152G + 0,0722B) di seluruh 15 zona Stage 1.", fill=TXT_MUTED, font=f_sub)

    metrics_720 = []

    for idx, (cid, label, fname, src_tag, pose_key, dx86, dy86, dx75, dy75) in enumerate(LOCATIONS):
        src_dir = D720_06 if src_tag == "06" else D720_07
        im_src = Image.open(src_dir / fname).convert("RGBA")
        # Pusat kamera Stage 1 pada 720p: (640, 360)
        cx, cy = 640, 360
        # Crop 1:1 492x246 sedikit bergeser ke kiri-atas agar Bahula, warga/rumah, Wira lama, dan 2 Wira baru semua masuk
        crop_x0 = max(0, min(1280 - tile_w, cx - 205))
        crop_y0 = max(92, min(720 - 78 - tile_h, cy - 140))

        # Ukur latar bersih SEBELUM menempel Wira baru
        sp = poses[pose_key]
        fx86, fy86 = cx + dx86, cy + dy86 + 8
        fx75, fy75 = cx + dx75, cy + dy75 + 8

        # Simpan copy bersih untuk pengukuran kontras lokal di titik tempel 86 px
        clean_rgb = im_src.convert("RGB")
        sp86_temp = resize_to_height(sp, 86)
        est_box = (fx86 - sp86_temp.size[0] // 2, fy86 - 86, fx86 + sp86_temp.size[0] // 2, fy86)
        m = measure_local_contrast(clean_rgb, est_box, sp86_temp)
        m["id"] = cid
        m["label"] = label
        m["file"] = fname
        m["zoom"] = "1,35 (12%)" if src_tag == "06" else "1,76 (15%)"
        m["pose"] = pose_key
        metrics_720.append(m)

        # Tempel 86 px dan 75 px
        comp = im_src.copy()
        b86 = paste_wira_with_shadow(comp, sp, fx86, fy86, 86)
        b75 = paste_wira_with_shadow(comp, sp, fx75, fy75, 75)

        tile = comp.crop((crop_x0, crop_y0, crop_x0 + tile_w, crop_y0 + tile_h)).convert("RGB")
        tile_g = to_grayscale_rgb(tile)

        # Tambah label kecil '86' dan '75' di bawah kaki pada tile
        td = ImageDraw.Draw(tile)
        tdg = ImageDraw.Draw(tile_g)
        for bx, by_bot, tag in [
            (fx86 - crop_x0, fy86 - crop_y0 + 7, "86px"),
            (fx75 - crop_x0, fy75 - crop_y0 + 7, "75px"),
        ]:
            for draw_obj, fg_c in ((td, (255, 245, 190)), (tdg, (250, 250, 250))):
                draw_obj.rectangle([(bx - 16, by_bot - 1), (bx + 16, by_bot + 13)], fill=(18, 18, 20))
                draw_obj.text((bx - 13, by_bot), tag, fill=fg_c, font=f_sm)

        r, c = divmod(idx, cols)
        tx = pad + c * (tile_w + pad)
        ty = 84 + r * (tile_h + hdr_h + pad)

        badge_col = ACCENT_OK if m["best_delta"] >= 55 else ACCENT_WARN
        hdr_text = f"{cid}. {label}  |  Y' latar={m['bg_med']:.0f}  ΔY'={m['best_delta']:.0f}"

        for b_im, b_draw, t_im in ((board_720, d7, tile), (board_720_gray, d7g, tile_g)):
            b_draw.rectangle([(tx, ty), (tx + tile_w, ty + hdr_h)], fill=CARD_BG)
            b_draw.text((tx + 8, ty + 5), hdr_text, fill=badge_col, font=f_card)
            b_im.paste(t_im, (tx, ty + hdr_h))
            b_draw.rectangle([(tx, ty), (tx + tile_w, ty + hdr_h + tile_h)], outline=(72, 75, 80), width=1)

    p_720 = ROOT / "01_seluruh_stage1_720p_warna.png"
    p_720g = ROOT / "02_seluruh_stage1_720p_abu_abu.png"
    board_720.save(p_720)
    board_720_gray.save(p_720g)
    print(f"Saved {p_720}")
    print(f"Saved {p_720g}")

    # --- 3: 540p (65 px & 56 px), 5 baris × 3 kolom + 1 baris strip abu-abu (4 zona ekstrem) ---
    t5_w, t5_h = 370, 186
    hdr5_h = 24
    pad5 = 12
    BW5 = pad5 + cols * (t5_w + pad5)
    # 5 baris warna + 1 baris abu-abu 3 zona kunci (Rumah 2, Jembatan Utara, Hutan)
    BH5 = 82 + (rows + 1) * (t5_h + hdr5_h + pad5) + 26
    board_540 = Image.new("RGB", (BW5, BH5), BG_BOARD)
    d5 = ImageDraw.Draw(board_540)
    d5.text((pad5, 14), "Uji Tempel Proporsi A — Seluruh 15 Lokasi Stage 1 · 960×540 (1:1 Piksel Aktual: 65 px & 56 px)", fill=TXT_MAIN, font=load_font(19))
    d5.text((pad5, 44), "Setiap ubin memakai piksel asli 960×540 tanpa pembesaran. Baris terbawah: uji abu-abu (Y') pada 3 latar paling kontras.", fill=TXT_MUTED, font=f_sub)

    gray_picks = []
    for idx, (cid, label, fname, src_tag, pose_key, dx86, dy86, dx75, dy75) in enumerate(LOCATIONS):
        src_dir = D540_06 if src_tag == "06" else D540_07
        im_src = Image.open(src_dir / fname).convert("RGBA")
        cx, cy = 480, 270
        crop_x0 = max(0, min(960 - t5_w, cx - 154))
        crop_y0 = max(68, min(540 - 60 - t5_h, cy - 105))

        sp = poses[pose_key]
        fx65, fy65 = cx + int(round(dx86 * 0.75)), cy + int(round((dy86 + 8) * 0.75))
        fx56, fy56 = cx + int(round(dx75 * 0.75)), cy + int(round((dy75 + 8) * 0.75))

        comp = im_src.copy()
        paste_wira_with_shadow(comp, sp, fx65, fy65, 65)
        paste_wira_with_shadow(comp, sp, fx56, fy56, 56)

        tile = comp.crop((crop_x0, crop_y0, crop_x0 + t5_w, crop_y0 + t5_h)).convert("RGB")
        td = ImageDraw.Draw(tile)
        for bx, by_bot, tag in [
            (fx65 - crop_x0, fy65 - crop_y0 + 5, "65px"),
            (fx56 - crop_x0, fy56 - crop_y0 + 5, "56px"),
        ]:
            td.rectangle([(bx - 15, by_bot - 1), (bx + 15, by_bot + 12)], fill=(18, 18, 20))
            td.text((bx - 13, by_bot), tag, fill=(255, 245, 190), font=f_sm)

        r, c = divmod(idx, cols)
        tx = pad5 + c * (t5_w + pad5)
        ty = 80 + r * (t5_h + hdr5_h + pad5)
        d5.rectangle([(tx, ty), (tx + t5_w, ty + hdr5_h)], fill=CARD_BG)
        d5.text((tx + 6, ty + 4), f"{cid}. {label}", fill=TXT_MAIN, font=f_sm)
        board_540.paste(tile, (tx, ty + hdr5_h))
        d5.rectangle([(tx, ty), (tx + t5_w, ty + hdr5_h + t5_h)], outline=(72, 75, 80), width=1)

        if cid in ("06", "09", "11"):
            gray_picks.append((f"Abu-abu Y' · {label} (65 & 56 px)", to_grayscale_rgb(tile)))

    # Baris 6: 3 ubin abu-abu 540p
    gy_base = 80 + rows * (t5_h + hdr5_h + pad5) + 12
    for g_idx, (g_lbl, g_tile) in enumerate(gray_picks):
        tx = pad5 + g_idx * (t5_w + pad5)
        d5.rectangle([(tx, gy_base), (tx + t5_w, gy_base + hdr5_h)], fill=(54, 56, 62))
        d5.text((tx + 6, gy_base + 4), g_lbl, fill=ACCENT_WARN, font=f_sm)
        board_540.paste(g_tile, (tx, gy_base + hdr5_h))
        d5.rectangle([(tx, gy_base), (tx + t5_w, gy_base + hdr5_h + t5_h)], outline=(95, 98, 104), width=1)

    p_540 = ROOT / "03_seluruh_stage1_540p_65_vs_56px.png"
    board_540.save(p_540)
    print(f"Saved {p_540}")
    return metrics_720


def build_before_after_and_fullscreens(poses: dict):
    """Buat 4 mockup layar utuh (3× 720p 86px + 1× 540p 65px) dan papan Sebelum/Sesudah (Wira 06 & 07 vs Proporsi A)."""
    # 1. Layar utuh 720p Rumah Pasien 2 (Mbok Sari) — Wira 06 dihapus rapi & diganti Wira Proporsi A 86 px (Pose Periksa)
    im_mbok_720 = Image.open(D720_06 / "10-rumah-2.png").convert("RGB")
    # Pada wira06 10-rumah-2.png, Wira 06 + lingkaran pijak berada di x=605..678, y=282..374 (di atas jalan pasir mulus)
    # Tambal dari jalan pasir bersih tepat di bawah (dy = +105 px)
    clean_mbok_720 = patch_out_wira06(im_mbok_720, (600, 276, 684, 380), (0, 108)).convert("RGBA")
    paste_wira_with_shadow(clean_mbok_720, poses["periksa"], 636, 364, 86)
    p_fs_desa = ROOT / "05a_layar_utuh_desa_mboksari_720p_86px.png"
    clean_mbok_720.convert("RGB").save(p_fs_desa)
    print(f"Saved {p_fs_desa}")

    # 2. Layar utuh 720p Hutan Bambu (15-hutan.png) — tambal area Wira 06 dari jalan bersih di sebelah kanan (bebas teks panah!)
    im_hutan_720 = Image.open(D720_06 / "15-hutan.png").convert("RGB")
    clean_hutan_720 = patch_out_wira06(im_hutan_720, (606, 294, 676, 378), (92, 10)).convert("RGBA")
    paste_wira_with_shadow(clean_hutan_720, poses["jalan"], 640, 368, 86)
    p_fs_hutan = ROOT / "05b_layar_utuh_hutan_720p_86px.png"
    clean_hutan_720.convert("RGB").save(p_fs_hutan)
    print(f"Saved {p_fs_hutan}")

    # 3. Layar utuh 720p Jembatan Utara (13-jembatan-utara.png) — Wira 06 berdiri di papan kayu vertikal jembatan (x=605..678, y=282..374)
    # Papan kayu di kanan (dx=+84, dy=0) berpola papan vertikal identik!
    im_jemb_720 = Image.open(D720_06 / "13-jembatan-utara.png").convert("RGB")
    clean_jemb_720 = patch_out_wira06(im_jemb_720, (604, 280, 678, 378), (78, 0)).convert("RGBA")
    paste_wira_with_shadow(clean_jemb_720, poses["jalan"], 642, 366, 86)
    p_fs_jemb = ROOT / "05c_layar_utuh_jembatan_720p_86px.png"
    clean_jemb_720.convert("RGB").save(p_fs_jemb)
    print(f"Saved {p_fs_jemb}")

    # 4. Layar utuh 540p Rumah Pasien 2 (Mbok Sari) — 960×540, Wira Proporsi A 65 px
    im_mbok_540 = Image.open(D540_06 / "10-rumah-2.png").convert("RGB")
    clean_mbok_540 = patch_out_wira06(im_mbok_540, (450, 207, 514, 286), (0, 82)).convert("RGBA")
    paste_wira_with_shadow(clean_mbok_540, poses["periksa"], 477, 273, 65)
    p_fs_540 = ROOT / "05d_layar_utuh_desa_mboksari_540p_65px.png"
    clean_mbok_540.convert("RGB").save(p_fs_540)
    print(f"Saved {p_fs_540}")

    # 5. Papan Banding Sebelum (Wira 06 & Wira 07) vs Sesudah (Wira Proporsi A 86 px) — Warna & Abu-abu pada 3 lokasi kunci
    f_title = load_font(20)
    f_sub = load_font(13)
    f_col = load_font(14)

    cw, ch = 360, 240
    pad = 12
    BW = pad + 4 * (cw + pad)
    BH = 84 + 3 * (ch + 24 + pad) + pad
    ba = Image.new("RGB", (BW, BH), BG_BOARD)
    d = ImageDraw.Draw(ba)
    d.text((pad, 14), "Perbandingan Sebelum vs Sesudah — Lokasi & Cahaya Sama (1280×720, 1:1 Piksel Aktual)", fill=TXT_MAIN, font=f_title)
    d.text((pad, 44), "Kolom 1: Wira 06 (zoom 1,35 · ~88 px) | Kolom 2: Wira 07 (zoom 1,76 · ~110 px) | Kolom 3: Wira Proporsi A (86 px · Warna) | Kolom 4: Proporsi A (Abu-abu Y')", fill=TXT_MUTED, font=f_sub)

    scenes = [
        ("Mbok Sari (Sore)", "10-rumah-2.png", clean_mbok_720.convert("RGB")),
        ("Jembatan Utara", "13-jembatan-utara.png", clean_jemb_720.convert("RGB")),
        ("Hutan Bambu", "15-hutan.png", clean_hutan_720.convert("RGB")),
    ]

    for r_idx, (s_lbl, fname, after_im) in enumerate(scenes):
        im06 = Image.open(D720_06 / fname).convert("RGB")
        im07 = Image.open(D720_07 / fname).convert("RGB")
        # Crop ketat seputar tokoh (x=420..780, y=195..435)
        box = (420, 195, 420 + cw, 195 + ch)
        c06 = im06.crop(box)
        c07 = im07.crop(box)
        ca = after_im.crop(box)
        cag = to_grayscale_rgb(ca)

        ry = 82 + r_idx * (ch + 24 + pad)
        cols_data = [
            (f"Wira 06 · {s_lbl}", c06, TXT_MUTED),
            (f"Wira 07 (Ditolak) · {s_lbl}", c07, (235, 145, 130)),
            (f"Proporsi A (86 px · Warna)", ca, ACCENT_OK),
            (f"Proporsi A (86 px · Abu-abu Y')", cag, ACCENT_WARN),
        ]
        for c_idx, (clbl, cim, ccol) in enumerate(cols_data):
            cx = pad + c_idx * (cw + pad)
            d.rectangle([(cx, ry), (cx + cw, ry + 24)], fill=CARD_BG)
            d.text((cx + 8, ry + 4), clbl, fill=ccol, font=f_col)
            ba.paste(cim, (cx, ry + 24))
            d.rectangle([(cx, ry), (cx + cw, ry + 24 + ch)], outline=(75, 78, 84), width=1)

    p_ba = ROOT / "04_banding_sebelum_sesudah_720p.png"
    ba.save(p_ba)
    print(f"Saved {p_ba}")


def main():
    turn_figs, _ = extract_figures(OPSI_A_DIR / "01_turnaround_alt1.jpg", 4)
    pose_figs, _ = extract_figures(OPSI_A_DIR / "02_pose_3aksi_alt1.jpg", 3)
    poses = {
        "depan": turn_figs[0]["img"],
        "belakang": turn_figs[3]["img"],
        "diam": pose_figs[0]["img"],
        "jalan": pose_figs[1]["img"],
        "periksa": pose_figs[2]["img"],
    }

    metrics = build_15loc_boards(poses)
    build_before_after_and_fullscreens(poses)

    print("\n=== TABEL KONTRAS LUMA Y' (0-255) SELURUH 15 LOKASI STAGE 1 (86 px) ===")
    print(f"{'ID':>2} | {'Lokasi':32s} | {'Y_latar':>7} | {'Y_p10-p90':>11} | {'ΔTerang':>7} | {'ΔGelap':>6} | {'ΔTerbaik':>8}")
    print("-" * 88)
    for m in metrics:
        print(
            f"{m['id']:>2} | {m['label']:32s} | {m['bg_med']:7.1f} | "
            f"{m['bg_p10']:4.0f}–{m['bg_p90']:<5.0f} | {m['delta_light']:7.1f} | {m['delta_dark']:6.1f} | {m['best_delta']:8.1f}"
        )


if __name__ == "__main__":
    main()
