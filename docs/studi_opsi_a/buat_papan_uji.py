"""
Skrip audit dan papan uji visual Opsi A — Tabib Wira (Alternatif 1)
Husada Girah · 13 Desember 2026

Menghasilkan:
1. 03_uji_ab_proporsi_65_vs_60.png — Perbandingan terkontrol A (6,5 kepala) vs B (6,0 kepala)
   dengan mengunci badan dan hanya memperbesar kepala +8,33% pada sambungan leher.
2. 04_uji_skala_siluet_alt1.png — Papan keterbacaan 7 tampak (4 turnaround + 3 pose ~45°)
   pada ukuran bermain 86, 75, 65, dan 56 px dalam 3 mode (warna datar, abu-abu Y', siluet polos).
"""

from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent
TURNAROUND_PATH = ROOT / "01_turnaround_alt1.jpg"
POSES_PATH = ROOT / "02_pose_3aksi_alt1.jpg"
OUT_AB = ROOT / "03_uji_ab_proporsi_65_vs_60.png"
OUT_SCALE = ROOT / "04_uji_skala_siluet_alt1.png"

BG_OUT = (232, 229, 222)
BG_DARK_PANEL = (218, 214, 206)
INK_TEXT = (35, 32, 30)
MUTED_TEXT = (95, 90, 84)
GRID_COL = (180, 70, 60)


def load_font(size: int):
    for name in ["segoeui.ttf", "arial.ttf", "DejaVuSans.ttf"]:
        try:
            return ImageFont.truetype(name, size)
        except OSError:
            continue
    return ImageFont.load_default()


def extract_figures(img_path: Path, expected_count: int, thresh: float = 18.0):
    """Segmentasi figur berdasarkan jarak warna dari latar seragam."""
    im = Image.open(img_path).convert("RGB")
    arr = np.array(im, dtype=np.float32)
    # Ambil median tepi untuk latar
    border = np.concatenate([arr[5, :], arr[-6, :], arr[:, 5], arr[:, -6]], axis=0)
    bg = np.median(border, axis=0)
    dist = np.sqrt(((arr - bg) ** 2).sum(axis=2))
    mask = dist > thresh

    # Bersihkan noise piksel tunggal dengan erosi/dilasi ringan via rolling sum
    H, W = mask.shape
    col_count = mask.sum(axis=0)
    col_any = col_count > 3

    segs = []
    in_s = False
    start = 0
    for x in range(W):
        if col_any[x] and not in_s:
            start = x
            in_s = True
        elif not col_any[x] and in_s:
            if x - start > 50:
                segs.append((start, x - 1))
            in_s = False
    if in_s and W - start > 50:
        segs.append((start, W - 1))

    assert len(segs) == expected_count, f"Expected {expected_count} figures in {img_path.name}, found {len(segs)}: {segs}"

    figures = []
    for (x0, x1) in segs:
        sub_mask = mask[:, x0 : x1 + 1]
        ys = np.where(sub_mask.any(axis=1))[0]
        y0, y1 = int(ys[0]), int(ys[-1])
        pad = 6
        cx0 = max(0, x0 - pad)
        cy0 = max(0, y0 - pad)
        cx1 = min(W - 1, x1 + pad)
        cy1 = min(H - 1, y1 + pad)

        crop_rgb = arr[cy0 : cy1 + 1, cx0 : cx1 + 1]
        crop_dist = dist[cy0 : cy1 + 1, cx0 : cx1 + 1]
        # Alpha lembut agar tepi tinta tidak bergerigi saat diperkecil
        alpha = np.clip((crop_dist - 10.0) / 14.0, 0.0, 1.0)
        # Tutup lubang terang di dalam selempang putih/kulit dengan flood-fill dari tepi kotak
        bg_seed = crop_dist <= 13.0
        visited = np.zeros_like(bg_seed, dtype=bool)
        stack = []
        ch, cw = bg_seed.shape
        for xx in range(cw):
            if bg_seed[0, xx]:
                visited[0, xx] = True
                stack.append((0, xx))
            if bg_seed[ch - 1, xx]:
                visited[ch - 1, xx] = True
                stack.append((ch - 1, xx))
        for yy in range(ch):
            if bg_seed[yy, 0]:
                visited[yy, 0] = True
                stack.append((yy, 0))
            if bg_seed[yy, cw - 1]:
                visited[yy, cw - 1] = True
                stack.append((yy, cw - 1))
        while stack:
            py, px = stack.pop()
            for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                ny, nx = py + dy, px + dx
                if 0 <= ny < ch and 0 <= nx < cw and not visited[ny, nx] and bg_seed[ny, nx]:
                    visited[ny, nx] = True
                    stack.append((ny, nx))

        # Piksel di dalam kontur tertutup (bukan bagian luar bg) dibuat opak penuh
        inside = ~visited
        alpha_clean = np.where(inside, 1.0, 0.0)
        # Haluskan 1 px di perbatasan dengan nilai dist asli
        from PIL import ImageFilter
        a_img = Image.fromarray((alpha_clean * 255).astype(np.uint8), mode="L")
        # Gabungkan tepi anti-alias lembut hanya di border outside
        border_soft = np.where(inside, 255.0, np.clip((crop_dist - 11.0) / 10.0, 0.0, 1.0) * 255.0)
        # Untuk benar-benar menghilangkan halo latar di luar figur, pakai inside saja
        rgba = np.zeros((ch, cw, 4), dtype=np.uint8)
        rgba[:, :, :3] = np.clip(crop_rgb, 0, 255).astype(np.uint8)
        rgba[:, :, 3] = (alpha_clean * 255).astype(np.uint8)
        fig_im = Image.fromarray(rgba, mode="RGBA")
        # Crop ketat ke bounding box alpha
        bbox = fig_im.getbbox()
        fig_im = fig_im.crop(bbox)
        figures.append({
            "img": fig_im,
            "orig_bbox": (cx0 + bbox[0], cy0 + bbox[1], cx0 + bbox[2], cy0 + bbox[3]),
        })
    return figures, bg


def to_grayscale_rgba(im: Image.Image) -> Image.Image:
    arr = np.array(im, dtype=np.float32)
    y = 0.2126 * arr[:, :, 0] + 0.7152 * arr[:, :, 1] + 0.0722 * arr[:, :, 2]
    out = np.zeros_like(arr, dtype=np.uint8)
    out[:, :, 0] = np.clip(y, 0, 255)
    out[:, :, 1] = np.clip(y, 0, 255)
    out[:, :, 2] = np.clip(y, 0, 255)
    out[:, :, 3] = arr[:, :, 3].astype(np.uint8)
    return Image.fromarray(out, mode="RGBA")


def to_silhouette_rgba(im: Image.Image, fill=(24, 22, 26)) -> Image.Image:
    arr = np.array(im)
    out = np.zeros_like(arr)
    out[:, :, 0] = fill[0]
    out[:, :, 1] = fill[1]
    out[:, :, 2] = fill[2]
    out[:, :, 3] = arr[:, :, 3]
    return Image.fromarray(out, mode="RGBA")


def resize_to_height(im: Image.Image, target_h: int) -> Image.Image:
    w, h = im.size
    new_w = max(1, int(round(w * (target_h / h))))
    return im.resize((new_w, target_h), Image.Resampling.LANCZOS)


def make_variant_b_head_scaled(front_fig: Image.Image, orig_bbox, scale_head: float = 1.0833):
    """
    Kunci badan (dari sambungan leher ke telapak kaki), perbesar kepala saja +8,33%
    agar A (6,5 kepala) dibandingkan secara murni terhadap B (6,0 kepala).
    Koordinat asli pada 01_turnaround_alt1.jpg:
      - Puncak rambut halus: y=56, puncak tengkorak: y=63
      - Dagu bawah: y=162 (tinggi kepala tengkorak-dagu = 99 px)
      - Pangkal leher aman potong: y=167 (bersih di atas bahu & selempang y=176)
      - Tengah telapak: y=714, ujung jempol: y=721 (tinggi tengkorak-telapak ~651 px -> 6,58 kepala)
    """
    x0, y0, x1, y1 = orig_bbox
    w, h = front_fig.size
    neck_cut_y = 167 - y0  # lokal pada crop
    chin_y = 162 - y0
    crown_y = 63 - y0

    # Lebar atas ditambah sedikit padding agar kepala yang membesar tidak terpotong
    top_pad = 24
    side_pad = 16
    canvas_w = w + side_pad * 2
    canvas_h = h + top_pad

    # 1. Buat salinan A di kanvas sama (posisi telapak sejajar persis!)
    img_a = Image.new("RGBA", (canvas_w, canvas_h), (0, 0, 0, 0))
    img_a.paste(front_fig, (side_pad, top_pad), front_fig)

    # 2. Buat B: badan di bawah neck_cut_y identik 100%, kepala di atas neck_cut_y diperbesar +8,33%
    img_b = Image.new("RGBA", (canvas_w, canvas_h), (0, 0, 0, 0))

    # Badan bawah (mulai sedikit di atas neck_cut_y untuk tumpang tindih aman)
    body_crop = front_fig.crop((0, neck_cut_y - 4, w, h))
    img_b.paste(body_crop, (side_pad, top_pad + neck_cut_y - 4), body_crop)

    # Ekstrak kepala (0 .. neck_cut_y + 2) dengan feather halus 5 px di tepi bawah leher
    head_h_cut = neck_cut_y + 2
    head_crop = front_fig.crop((0, 0, w, head_h_cut))
    h_arr = np.array(head_crop, dtype=np.float32)
    feather_rows = 6
    for r in range(feather_rows):
        row_idx = head_h_cut - 1 - r
        factor = r / float(feather_rows)
        h_arr[row_idx, :, 3] *= factor
    head_feathered = Image.fromarray(np.clip(h_arr, 0, 255).astype(np.uint8), mode="RGBA")

    # Cari pusat X kepala (centroid piksel opak di area wajah/dagu)
    face_band = np.array(front_fig)[crown_y:chin_y, :, 3] > 128
    xs = np.where(face_band.any(axis=0))[0]
    head_cx = float((xs[0] + xs[-1]) / 2.0)

    # Skala kepala sebesar scale_head (+8,33%), jangkar di (head_cx, neck_cut_y)
    new_hw = int(round(w * scale_head))
    new_hh = int(round(head_h_cut * scale_head))
    head_scaled = head_feathered.resize((new_hw, new_hh), Image.Resampling.LANCZOS)

    anchor_x_scaled = head_cx * scale_head
    anchor_y_scaled = neck_cut_y * scale_head

    paste_x = int(round(side_pad + head_cx - anchor_x_scaled))
    paste_y = int(round(top_pad + neck_cut_y - anchor_y_scaled))

    img_b.alpha_composite(head_scaled, (paste_x, paste_y))

    # Hitung ulang posisi tengkorak & dagu untuk A dan B pada kanvas bersama
    crown_a = top_pad + crown_y
    chin_a = top_pad + chin_y
    sole_y = top_pad + (714 - y0)  # garis tengah telapak sama untuk A dan B

    # Pada B, kepala membesar ke atas dari anchor neck_cut_y:
    head_h_a = chin_a - crown_a
    head_h_b = head_h_a * scale_head
    chin_b = top_pad + neck_cut_y - (neck_cut_y - chin_y) * scale_head
    crown_b = chin_b - head_h_b

    ratio_a = (sole_y - crown_a) / head_h_a
    ratio_b = (sole_y - crown_b) / head_h_b

    # Crop ketat bersama (bounding box gabungan A & B agar skala 100% identik saat resize!)
    bb_a = img_a.getbbox()
    bb_b = img_b.getbbox()
    union = (
        min(bb_a[0], bb_b[0]),
        min(bb_a[1], bb_b[1]),
        max(bb_a[2], bb_b[2]),
        max(bb_a[3], bb_b[3]),
    )
    img_a = img_a.crop(union)
    img_b = img_b.crop(union)

    metrics = {
        "head_px_a": head_h_a,
        "head_px_b": round(head_h_b, 1),
        "body_total_px_a": round(sole_y - crown_a, 1),
        "body_total_px_b": round(sole_y - crown_b, 1),
        "ratio_a": round(ratio_a, 2),
        "ratio_b": round(ratio_b, 2),
        "crown_a_local": crown_a - union[1],
        "chin_a_local": chin_a - union[1],
        "crown_b_local": crown_b - union[1],
        "chin_b_local": chin_b - union[1],
        "sole_local": sole_y - union[1],
    }
    return img_a, img_b, metrics


def build_ab_board(img_a: Image.Image, img_b: Image.Image, metrics: dict):
    """Papan uji 03: A (6,5 kepala) vs B (6,0 kepala) ukuran besar + 86/75/65/56 px."""
    W, H = 1480, 960
    board = Image.new("RGB", (W, H), BG_OUT)
    draw = ImageDraw.Draw(board)

    f_title = load_font(22)
    f_sub = load_font(15)
    f_lbl = load_font(14)
    f_sm = load_font(12)

    draw.text((28, 20), "Uji Terkontrol Proporsi Polos — Kandidat A (~6,5 kepala) vs Kontrol B (~6,0 kepala, kepala +8,3%)", fill=INK_TEXT, font=f_title)
    draw.text(
        (28, 50),
        f"Badan, bahu, panggul, kaki, selempang & wadah dikunci identik. Ukur tengkorak–dagu ke telapak: A = {metrics['ratio_a']} kepala ({metrics['head_px_a']} px), B = {metrics['ratio_b']} kepala ({metrics['head_px_b']} px).",
        fill=MUTED_TEXT,
        font=f_sub,
    )

    # Panel Atas: Tampilan Besar (tinggi 430 px) untuk 6 kolom: A warna, B warna, A abu, B abu, A siluet, B siluet
    top_y = 92
    panel_h = 475
    draw.rectangle([(24, top_y), (W - 24, top_y + panel_h)], fill=BG_DARK_PANEL, outline=(195, 190, 182), width=1)

    disp_h = 415
    a_big = resize_to_height(img_a, disp_h)
    b_big = resize_to_height(img_b, disp_h)
    scale_disp = disp_h / img_a.size[1]

    cols = [
        ("A · 6,5 kepala (Warna)", a_big, "A"),
        ("B · 6,0 kepala (Warna)", b_big, "B"),
        ("A · Abu-abu (Y')", to_grayscale_rgba(a_big), "A"),
        ("B · Abu-abu (Y')", to_grayscale_rgba(b_big), "B"),
        ("A · Siluet Polos", to_silhouette_rgba(a_big), "A"),
        ("B · Siluet Polos", to_silhouette_rgba(b_big), "B"),
    ]
    col_w = (W - 64) // 6
    base_y = top_y + 44

    # Garis acuan tipis bahu, pinggang, lutut, telapak melintang seluruh panel atas
    sole_disp = base_y + int(round(metrics["sole_local"] * scale_disp))
    chin_a_disp = base_y + int(round(metrics["chin_a_local"] * scale_disp))
    crown_a_disp = base_y + int(round(metrics["crown_a_local"] * scale_disp))
    crown_b_disp = base_y + int(round(metrics["crown_b_local"] * scale_disp))

    for gy, glbl, gcol, dy_lbl in [
        (crown_b_disp, "tengkorak B", (180, 95, 85), -15),
        (crown_a_disp, "tengkorak A", (85, 120, 175), 3),
        (chin_a_disp, "dagu", (120, 115, 108), -15),
        (sole_disp, "telapak", (120, 115, 108), -15),
    ]:
        draw.line([(32, gy), (W - 32, gy)], fill=gcol, width=1)
        draw.text((W - 104, gy + dy_lbl), glbl, fill=gcol, font=f_sm)

    for idx, (label, im_col, _) in enumerate(cols):
        cx = 32 + idx * col_w + col_w // 2
        px = cx - im_col.size[0] // 2
        board.paste(im_col, (px, base_y), im_col)
        tw = draw.textlength(label, font=f_lbl)
        draw.text((cx - tw / 2, top_y + 12), label, fill=INK_TEXT, font=f_lbl)

    # Panel Bawah: Ukuran Bermain 1:1 (86, 75, 65, 56 px) — Warna, Abu-abu, Siluet
    W_BOT = W
    bot_y = top_y + panel_h + 18
    bot_h = H - bot_y - 16
    draw.rectangle([(24, bot_y), (W - 24, bot_y + bot_h)], fill=BG_DARK_PANEL, outline=(195, 190, 182), width=1)
    draw.text(
        (38, bot_y + 10),
        "Ukuran Piksel Aktual 1:1 (tanpa pembesaran) — Cek 86 px (12% 720p), 75 px (kontrol 720p), 65 px (12% 540p), 56 px (kontrol 540p)",
        fill=INK_TEXT,
        font=f_sub,
    )

    heights = [
        (86, "86 px (12% 720p)"),
        (75, "75 px (Kontrol 720p)"),
        (65, "65 px (12% 540p)"),
        (56, "56 px (Kontrol 540p)"),
    ]
    modes = [
        ("Warna Datar", lambda im: im),
        ("Abu-abu (Y')", to_grayscale_rgba),
        ("Siluet Polos", to_silhouette_rgba),
    ]

    sec_w = (W - 80) // 4
    for s_idx, (th, h_lbl) in enumerate(heights):
        sx = 40 + s_idx * sec_w
        draw.text((sx + 10, bot_y + 38), h_lbl, fill=INK_TEXT, font=f_lbl)
        if s_idx > 0:
            draw.line([(sx - 6, bot_y + 38), (sx - 6, bot_y + bot_h - 10)], fill=(195, 190, 182), width=1)

        a_s = resize_to_height(img_a, th)
        b_s = resize_to_height(img_b, th)

        # 3 baris mode (Warna, Abu, Siluet)
        row_step = 94
        for m_idx, (m_lbl, m_fn) in enumerate(modes):
            ry = bot_y + 78 + m_idx * row_step
            draw.text((sx + 10, ry + 42 - 8), m_lbl, fill=MUTED_TEXT, font=f_sm)

            ia = m_fn(a_s)
            ib = m_fn(b_s)
            ax = sx + 115
            bx = sx + 185
            # Sejajarkan dasar kaki di ry + 86
            foot_line = ry + 86
            board.paste(ia, (ax, foot_line - th), ia)
            board.paste(ib, (bx, foot_line - th), ib)
            if m_idx == 0:
                draw.text((ax + ia.size[0] // 2 - 4, ry - 15), "A", fill=(50, 90, 150), font=f_sm)
                draw.text((bx + ib.size[0] // 2 - 4, ry - 15), "B", fill=(160, 60, 50), font=f_sm)

    board.save(OUT_AB)
    print(f"Saved {OUT_AB}")


def build_scale_board(turn_figs, pose_figs):
    """Papan uji 04: 7 tampak (4 turnaround + 3 pose ~45°) pada 86, 75, 65, 56 px × 3 mode."""
    items = [
        ("1. Depan", turn_figs[0]["img"]),
        ("2. Samping Kiri\n(Sisi Wadah)", turn_figs[1]["img"]),
        ("3. Samping Kanan\n(Sisi Lawan)", turn_figs[2]["img"]),
        ("4. Belakang", turn_figs[3]["img"]),
        ("5. Pose Diam\n(~45°)", pose_figs[0]["img"]),
        ("6. Melangkah\n(~45°)", pose_figs[1]["img"]),
        ("7. Periksa Pasien\n(~45°)", pose_figs[2]["img"]),
    ]

    W, H = 1600, 1180
    board = Image.new("RGB", (W, H), BG_OUT)
    draw = ImageDraw.Draw(board)
    f_title = load_font(22)
    f_sub = load_font(15)
    f_lbl = load_font(13)
    f_sm = load_font(12)

    draw.text((28, 18), "Papan Audit Keterbacaan Alternatif 1 — 7 Tampak pada 86 / 75 / 65 / 56 px (1:1 Piksel Aktual)", fill=INK_TEXT, font=f_title)
    draw.text(
        (28, 48),
        "Uji siluet, celah ruang negatif lengan–kaki, visibilitas wadah bambu di sisi lawan, dan telapak terbuka saat memeriksa pasien.",
        fill=MUTED_TEXT,
        font=f_sub,
    )

    left_margin = 138
    col_w = (W - left_margin - 30) // 7

    # Header kolom
    for c_idx, (title, _) in enumerate(items):
        cx = left_margin + c_idx * col_w + col_w // 2
        lines = title.split("\n")
        for li, line in enumerate(lines):
            tw = draw.textlength(line, font=f_lbl)
            draw.text((cx - tw / 2, 82 + li * 16), line, fill=INK_TEXT, font=f_lbl)

    # 3 Blok Mode: Warna Datar, Abu-abu Y', Siluet Hitam Polos
    modes = [
        ("MODE 1\nWarna Datar", lambda im: im),
        ("MODE 2\nAbu-abu (Y')", to_grayscale_rgba),
        ("MODE 3\nSiluet Polos", to_silhouette_rgba),
    ]
    heights = [86, 75, 65, 56]

    block_y = 124
    block_h = 336
    block_gap = 14

    for b_idx, (m_title, m_fn) in enumerate(modes):
        by = block_y + b_idx * (block_h + block_gap)
        draw.rectangle([(20, by), (W - 20, by + block_h)], fill=BG_DARK_PANEL, outline=(195, 190, 182), width=1)
        for li, line in enumerate(m_title.split("\n")):
            draw.text((32, by + 18 + li * 18), line, fill=INK_TEXT, font=f_lbl)

        # Di tiap blok mode, tampilkan 4 skala berjajar horizontal dalam tiap kolom? Tidak — lebih rapi 2×2 atau 4 baris kecil!
        # Lebih bersih: di tiap kolom, baris atas = 86 px & 75 px berdampingan; baris bawah = 65 px & 56 px berdampingan!
        for c_idx, (_, fig_im) in enumerate(items):
            col_x = left_margin + c_idx * col_w
            if c_idx > 0:
                draw.line([(col_x, by + 8), (col_x, by + block_h - 8)], fill=(202, 198, 190), width=1)

            im_mode = m_fn(fig_im)
            # Baris atas blok: 86 px (kiri) dan 75 px (kanan), alas kaki di by + 135
            f86 = resize_to_height(im_mode, 86)
            f75 = resize_to_height(im_mode, 75)
            foot_top = by + 136
            x86 = col_x + 18
            x75 = col_x + col_w // 2 + 12
            board.paste(f86, (x86, foot_top - 86), f86)
            board.paste(f75, (x75, foot_top - 75), f75)
            draw.text((x86, foot_top + 4), "86px", fill=MUTED_TEXT, font=f_sm)
            draw.text((x75, foot_top + 4), "75px", fill=MUTED_TEXT, font=f_sm)

            # Baris bawah blok: 65 px (kiri) dan 56 px (kanan), alas kaki di by + 295
            f65 = resize_to_height(im_mode, 65)
            f56 = resize_to_height(im_mode, 56)
            foot_bot = by + 292
            x65 = col_x + 24
            x56 = col_x + col_w // 2 + 18
            board.paste(f65, (x65, foot_bot - 65), f65)
            board.paste(f56, (x56, foot_bot - 56), f56)
            draw.text((x65, foot_bot + 4), "65px", fill=MUTED_TEXT, font=f_sm)
            draw.text((x56, foot_bot + 4), "56px", fill=MUTED_TEXT, font=f_sm)

    board.save(OUT_SCALE)
    print(f"Saved {OUT_SCALE}")


def measure_values(turn_path: Path):
    """Ukur median luma Y' tiap bahan utama pada tampak depan untuk audit pemisahan nilai."""
    im = Image.open(turn_path).convert("RGB")
    arr = np.array(im, dtype=np.float32)
    y = 0.2126 * arr[:, :, 0] + 0.7152 * arr[:, :, 1] + 0.0722 * arr[:, :, 2]

    # Sample patch sederhana yang aman pada View 1 (Depan, x=81..315, y=56..722)
    # Kulit dada tengah: x=175..220, y=220..265
    # Selempang kain terang (dekat bahu-dada): cari piksel terang di dada x=145..255, y=185..345
    # Kain wdihan gelap: x=140..255, y=380..490
    # Wadah bambu (View 2 samping kiri, jelas penuh): x=555..605, y=350..410
    # Rambut gelung (View 4 belakang): x=1120..1175, y=90..145
    skin_patch = y[225:265, 195:235]
    chest_box = y[180:350, 140:265]
    sling_pixels = chest_box[chest_box > 195]  # kain selempang terang
    wdihan_patch = y[395:485, 150:245]
    bamboo_patch = y[350:410, 560:605]
    hair_patch = y[85:135, 1120:1170]
    bg_luma = float(np.median(y[10:40, 10:40]))

    print("=== Luma Y' (0-255) Pemisahan Nilai Bahan ===")
    print(f"Latar netral       : {bg_luma:.1f}")
    print(f"Selempang kain     : {float(np.median(sling_pixels)) if len(sling_pixels) else 0:.1f}")
    print(f"Kulit dada         : {float(np.median(skin_patch)):.1f}")
    print(f"Wadah bambu (V2)   : {float(np.median(bamboo_patch)):.1f}")
    print(f"Kain wdihan        : {float(np.median(wdihan_patch)):.1f}")
    print(f"Rambut gelung (V4) : {float(np.median(hair_patch)):.1f}")


def main():
    turn_figs, bg_t = extract_figures(TURNAROUND_PATH, 4)
    pose_figs, bg_p = extract_figures(POSES_PATH, 3)

    print("=== Dimensi Figur Terekstrak ===")
    for i, f in enumerate(turn_figs):
        w, h = f["img"].size
        print(f"Turnaround V{i+1}: {w}x{h} px (rasio w/h={w/h:.2f}), orig_bbox={f['orig_bbox']}")
    for i, f in enumerate(pose_figs):
        w, h = f["img"].size
        print(f"Pose P{i+1}      : {w}x{h} px (rasio w/h={w/h:.2f}), orig_bbox={f['orig_bbox']}")

    img_a, img_b, metrics = make_variant_b_head_scaled(turn_figs[0]["img"], turn_figs[0]["orig_bbox"], scale_head=1.0833)
    print("=== Metrik A vs B ===")
    for k, v in metrics.items():
        print(f"  {k}: {v}")

    build_ab_board(img_a, img_b, metrics)
    build_scale_board(turn_figs, pose_figs)
    measure_values(TURNAROUND_PATH)


if __name__ == "__main__":
    main()
