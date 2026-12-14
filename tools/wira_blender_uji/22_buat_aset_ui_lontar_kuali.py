"""
22_buat_aset_ui_lontar_kuali.py
Membuat paket aset UI lukis tangan (gaya gouache-tinta Ravenswatch x Kahuripan abad XI)
untuk merombak total tampilan Buku Lontar Usada [L] dan Kuali Portabel [R]:
  1. panel_meja_ukir.png     (160x160 9-slice) — Bingkai kayu jati gelap berukir + list kuningan & paku sudut
  2. panel_lembar_lontar.png (160x160 9-slice) — Lembar daun lontar krem hangat berserat + tepi sepuh emas
  3. panel_batu_gelap.png    (128x128 9-slice) — Baki kayu-batu gelap cekung untuk kantong & tungku kuali
  4. hiasan_tali_lontar.png  (520x28)          — Tali pengikat lontar merah-emas + 3 kepeng kuningan khas naskah
  5. kuali_kosong.png        (320x190)         — Ilustrasi Kuali tanah liat & batu pipisan (siap diisi bahan)
  6. kuali_aman.png          (320x190)         — Kuali mengepul kuah herbal hijau-emas + uap berkilau & bara hangat
  7. kuali_toksik.png        (320x190)         — Kuali berbuih ungu gelap beracun + asap pekat & percik bahaya
  8. ikon_botol_kosong.png   (64x64)           — Botol kendi ramuan kosong berbingkai tinta
  9. ikon_botol_penuh.png    (64x64)           — Botol kendi ramuan terisi penuh ramuan zamrud-emas
 10. slot_medali_kosong.png  (108x108)         — Bingkai slot lumpang kosong berukir perunggu
 11. slot_medali_terisi.png  (108x108)         — Bingkai slot lumpang terisi menyala emas-zamrud

Output: `assets/stage1_3d/ui/` + papan cek `docs/studi_blender_jalur1/13b_cek_aset_ui_lontar_kuali.png`
Husada Girah · 13 Desember 2026
"""

import math
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(r"c:\Calon Arang")
OUT_DIR = ROOT / "assets" / "stage1_3d" / "ui"
OUT_DIR.mkdir(parents=True, exist_ok=True)
PREVIEW_PNG = ROOT / "docs" / "studi_blender_jalur1" / "13b_cek_aset_ui_lontar_kuali.png"

INK = (32, 22, 18, 255)
BRASS_DARK = (128, 92, 42, 255)
BRASS_MID = (196, 152, 74, 255)
BRASS_HI = (242, 212, 134, 255)


def make_noise(h: int, w: int, seed: int, scale: float = 1.0) -> np.ndarray:
    rng = np.random.default_rng(seed)
    n = rng.standard_normal((h, w)).astype(np.float32)
    img = Image.fromarray(((n - n.min()) / (n.max() - n.min() + 1e-6) * 255).astype(np.uint8))
    if scale > 1.0:
        img = img.filter(ImageFilter.GaussianBlur(radius=scale))
    arr = np.array(img, dtype=np.float32) / 255.0 - 0.5
    return arr


def build_panel_meja_ukir() -> Image.Image:
    S = 160
    arr = np.zeros((S, S, 4), dtype=np.float32)
    # Dasar kayu jati gelap hangat dengan serat horisontal halus
    y, x = np.mgrid[0:S, 0:S].astype(np.float32)
    grain = np.sin(y * 0.42 + np.sin(x * 0.08) * 1.4) * 0.5 + make_noise(S, S, 11, 2.0) * 1.2
    vign = np.clip(np.hypot((x - S / 2) / (S * 0.55), (y - S / 2) / (S * 0.55)), 0, 1)
    r = 46 - vign * 12 + grain * 4.5
    g = 32 - vign * 9 + grain * 3.2
    b = 24 - vign * 7 + grain * 2.2
    arr[:, :, 0] = np.clip(r, 18, 72)
    arr[:, :, 1] = np.clip(g, 13, 52)
    arr[:, :, 2] = np.clip(b, 10, 40)
    arr[:, :, 3] = 250

    img = Image.fromarray(arr.astype(np.uint8), "RGBA")
    dr = ImageDraw.Draw(img)
    # Potong sudut tumpul & lukis bingkai tinta + kuningan berlapis
    mask = Image.new("L", (S, S), 0)
    ImageDraw.Draw(mask).rounded_rectangle([(0, 0), (S - 1, S - 1)], radius=16, fill=255)
    img.putalpha(mask)
    dr = ImageDraw.Draw(img)
    dr.rounded_rectangle([(1, 1), (S - 2, S - 2)], radius=15, outline=INK, width=3)
    dr.rounded_rectangle([(4, 4), (S - 5, S - 5)], radius=12, outline=BRASS_DARK, width=3)
    dr.rounded_rectangle([(6, 6), (S - 7, S - 7)], radius=10, outline=BRASS_MID, width=2)
    dr.rounded_rectangle([(10, 10), (S - 11, S - 11)], radius=7, outline=(96, 68, 36, 175), width=1)

    # Paku keling kuningan & ornamen siku di keempat sudut (masuk area 9-slice corner <= 24px)
    for cx, cy in [(15, 15), (S - 16, 15), (15, S - 16), (S - 16, S - 16)]:
        dr.ellipse([(cx - 6, cy - 6), (cx + 6, cy + 6)], fill=BRASS_DARK, outline=INK, width=2)
        dr.ellipse([(cx - 4, cy - 4), (cx + 4, cy + 4)], fill=BRASS_MID)
        dr.ellipse([(cx - 2, cy - 3), (cx + 1, cy)], fill=BRASS_HI)
    return img


def build_panel_lembar_lontar() -> Image.Image:
    S = 160
    y, x = np.mgrid[0:S, 0:S].astype(np.float32)
    # Serat halus daun lontar horisontal + noda hangat tepi perkamen tua
    fiber = np.sin(y * 1.15) * 2.2 + make_noise(S, S, 22, 1.5) * 8.0 + make_noise(S, S, 23, 6.0) * 10.0
    edge_d = np.minimum(np.minimum(x, S - 1 - x), np.minimum(y, S - 1 - y))
    stain = np.clip(1.0 - edge_d / 28.0, 0.0, 1.0) ** 1.6
    arr = np.zeros((S, S, 4), dtype=np.float32)
    arr[:, :, 0] = np.clip(242 - stain * 24 + fiber * 0.7, 185, 250)
    arr[:, :, 1] = np.clip(228 - stain * 30 + fiber * 0.65, 165, 240)
    arr[:, :, 2] = np.clip(194 - stain * 38 + fiber * 0.55, 125, 212)
    arr[:, :, 3] = 255

    img = Image.fromarray(arr.astype(np.uint8), "RGBA")
    mask = Image.new("L", (S, S), 0)
    ImageDraw.Draw(mask).rounded_rectangle([(0, 0), (S - 1, S - 1)], radius=12, fill=255)
    img.putalpha(mask)
    dr = ImageDraw.Draw(img)
    dr.rounded_rectangle([(1, 1), (S - 2, S - 2)], radius=11, outline=(96, 66, 36, 255), width=2)
    dr.rounded_rectangle([(5, 5), (S - 6, S - 6)], radius=8, outline=(176, 134, 68, 220), width=2)
    dr.rounded_rectangle([(9, 9), (S - 10, S - 10)], radius=5, outline=(146, 108, 56, 130), width=1)
    # Hiasan siku tinta halus khas manuskrip Jawa
    for (ox, oy, dx, dy) in [(13, 13, 1, 1), (S - 14, 13, -1, 1), (13, S - 14, 1, -1), (S - 14, S - 14, -1, -1)]:
        dr.line([(ox, oy), (ox + dx * 10, oy)], fill=(138, 92, 38, 210), width=2)
        dr.line([(ox, oy), (ox, oy + dy * 10)], fill=(138, 92, 38, 210), width=2)
        dr.ellipse([(ox - 2, oy - 2), (ox + 2, oy + 2)], fill=(172, 118, 42, 230))
    return img


def build_panel_batu_gelap() -> Image.Image:
    S = 128
    y, x = np.mgrid[0:S, 0:S].astype(np.float32)
    n = make_noise(S, S, 31, 3.0) * 9.0 + make_noise(S, S, 32, 1.0) * 3.5
    edge_d = np.minimum(np.minimum(x, S - 1 - x), np.minimum(y, S - 1 - y))
    inset = np.clip(1.0 - edge_d / 18.0, 0.0, 1.0)
    arr = np.zeros((S, S, 4), dtype=np.float32)
    arr[:, :, 0] = np.clip(32 - inset * 9 + n * 0.6, 14, 48)
    arr[:, :, 1] = np.clip(24 - inset * 7 + n * 0.5, 11, 38)
    arr[:, :, 2] = np.clip(19 - inset * 6 + n * 0.4, 9, 30)
    arr[:, :, 3] = 246

    img = Image.fromarray(arr.astype(np.uint8), "RGBA")
    mask = Image.new("L", (S, S), 0)
    ImageDraw.Draw(mask).rounded_rectangle([(0, 0), (S - 1, S - 1)], radius=10, fill=255)
    img.putalpha(mask)
    dr = ImageDraw.Draw(img)
    dr.rounded_rectangle([(1, 1), (S - 2, S - 2)], radius=9, outline=(20, 14, 10, 255), width=2)
    dr.rounded_rectangle([(3, 3), (S - 4, S - 4)], radius=7, outline=(126, 92, 48, 200), width=2)
    return img


def build_hiasan_tali_lontar() -> Image.Image:
    W, H = 520, 28
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    dr = ImageDraw.Draw(img)
    cy = H // 2
    # Garis serat halus + tali sutra merah-emas pengikat daun lontar
    dr.line([(16, cy - 5), (W - 16, cy - 5)], fill=(166, 124, 62, 140), width=1)
    dr.line([(16, cy + 5), (W - 16, cy + 5)], fill=(166, 124, 62, 140), width=1)
    dr.line([(20, cy), (W - 20, cy)], fill=(142, 40, 32, 235), width=4)
    dr.line([(20, cy - 1), (W - 20, cy - 1)], fill=(216, 168, 76, 190), width=1)
    # 3 lubang/kepeng kuningan pengikat lontar (kiri, tengah, kanan)
    for cx, r in [(54, 7), (W // 2, 10), (W - 54, 7)]:
        dr.ellipse([(cx - r - 2, cy - r - 2), (cx + r + 2, cy + r + 2)], fill=BRASS_DARK, outline=INK, width=2)
        dr.ellipse([(cx - r, cy - r), (cx + r, cy + r)], fill=BRASS_MID)
        dr.ellipse([(cx - r + 2, cy - r + 2), (cx + r - 3, cy + r - 3)], fill=BRASS_HI)
        # Lubang persegi khas uang kepeng Nusantara
        sq = max(2, r // 3)
        dr.rectangle([(cx - sq, cy - sq), (cx + sq, cy + sq)], fill=(86, 26, 20, 255), outline=INK, width=1)
    return img


def build_slot_medali(filled: bool) -> Image.Image:
    S = 108
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    dr = ImageDraw.Draw(img)
    bg = (36, 64, 44, 245) if filled else (34, 24, 18, 235)
    rim_out = (232, 192, 92, 255) if filled else (136, 98, 52, 235)
    rim_in = (118, 198, 128, 220) if filled else (88, 62, 36, 185)
    dr.rounded_rectangle([(3, 3), (S - 4, S - 4)], radius=18, fill=bg, outline=INK, width=3)
    dr.rounded_rectangle([(6, 6), (S - 7, S - 7)], radius=15, outline=rim_out, width=3)
    dr.rounded_rectangle([(10, 10), (S - 11, S - 11)], radius=12, outline=rim_in, width=2)
    # Aksen berlian kecil di 4 sisi
    for (px, py) in [(S // 2, 7), (S // 2, S - 8), (7, S // 2), (S - 8, S // 2)]:
        dr.polygon([(px, py - 4), (px + 4, py), (px, py + 4), (px - 4, py)], fill=BRASS_HI if filled else BRASS_MID, outline=INK)
    return img


def build_kuali_illustration(mode: str) -> Image.Image:
    """Melukis kuali tanah liat & perunggu bergaya gouache-tinta di atas tungku bara."""
    W, H = 320, 186
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    dr = ImageDraw.Draw(img)
    cx = W // 2

    # 1. Cahaya latar lembut di belakang kuali (aura bara & uap ramuan)
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gdr = ImageDraw.Draw(glow)
    if mode == "aman":
        gdr.ellipse([(cx - 115, 10), (cx + 115, 165)], fill=(74, 206, 126, 72))
        gdr.ellipse([(cx - 82, 26), (cx + 82, 140)], fill=(238, 208, 104, 65))
    elif mode == "toksik":
        gdr.ellipse([(cx - 118, 8), (cx + 118, 165)], fill=(176, 52, 212, 86))
        gdr.ellipse([(cx - 82, 24), (cx + 82, 140)], fill=(235, 64, 96, 68))
    else:
        gdr.ellipse([(cx - 95, 58), (cx + 95, 172)], fill=(228, 146, 62, 48))
    glow = glow.filter(ImageFilter.GaussianBlur(radius=14))
    img.alpha_composite(glow)
    dr = ImageDraw.Draw(img)

    # 2. Alas batu tungku & bara api di bawah kuali
    dr.ellipse([(cx - 108, 140), (cx + 108, 178)], fill=(26, 18, 14, 210))
    # Batu tungku 3 buah
    for bx, bw, bh in [(cx - 72, 46, 26), (cx + 26, 46, 26), (cx - 24, 48, 22)]:
        dr.rounded_rectangle([(bx, 138), (bx + bw, 138 + bh)], radius=8, fill=(84, 72, 62, 255), outline=INK, width=3)
        dr.rounded_rectangle([(bx + 4, 141), (bx + bw - 6, 138 + bh // 2)], radius=4, fill=(116, 102, 88, 255))
    # Bara api menyala di kolong tungku
    ember_c1 = (242, 106, 36, 255) if mode != "toksik" else (196, 52, 152, 255)
    ember_c2 = (255, 214, 96, 255) if mode != "toksik" else (246, 132, 232, 255)
    dr.ellipse([(cx - 44, 145), (cx + 44, 168)], fill=ember_c1)
    dr.ellipse([(cx - 26, 149), (cx + 26, 164)], fill=ember_c2)
    for ex, ey, er in [(cx - 32, 152, 4), (cx + 24, 154, 4), (cx - 4, 156, 5), (cx + 12, 148, 3)]:
        dr.ellipse([(ex - er, ey - er), (ex + er, ey + er)], fill=(255, 242, 184, 255))

    # 3. Uap & asap naik dari mulut kuali (di belakang bibir depan)
    if mode in ("aman", "toksik"):
        steam = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        sdr = ImageDraw.Draw(steam)
        scol1 = (138, 242, 166, 128) if mode == "aman" else (216, 108, 246, 145)
        scol2 = (252, 232, 146, 135) if mode == "aman" else (248, 92, 126, 135)
        for sx, amp, top_y in [(cx - 38, 12, 18), (cx, 15, 10), (cx + 36, 11, 22)]:
            pts = []
            for k in range(18):
                t = k / 17.0
                py = 82 - t * (82 - top_y)
                px = sx + math.sin(t * math.pi * 2.2 + sx * 0.05) * amp
                pts.append((px, py))
            for k in range(len(pts) - 1):
                w_st = int(14 * (1.0 - k / 22.0))
                sdr.line([pts[k], pts[k + 1]], fill=scol1 if k % 2 == 0 else scol2, width=max(3, w_st))
        steam = steam.filter(ImageFilter.GaussianBlur(radius=3.5))
        img.alpha_composite(steam)
        dr = ImageDraw.Draw(img)

    # 4. Gagang kuping kiri & kanan kuali (perunggu/terakota)
    for sign in (-1, 1):
        hx = cx + sign * 86
        dr.ellipse([(hx - 18, 80), (hx + 18, 112)], outline=INK, width=8)
        dr.ellipse([(hx - 18, 80), (hx + 18, 112)], outline=(172, 112, 62, 255), width=4)

    # 5. Badan perut Kuali gerabah-perunggu (terakota hangat + sorotan kiri atas + bayang kanan bawah)
    dr.ellipse([(cx - 86, 62), (cx + 86, 158)], fill=(138, 72, 42, 255), outline=INK, width=4)
    # Lapis bayangan sisi bawah-kanan
    dr.pieslice([(cx - 82, 66), (cx + 82, 154)], start=12, end=168, fill=(96, 46, 28, 255))
    # Sorotan gouache kiri-atas
    dr.ellipse([(cx - 70, 78), (cx - 10, 124)], fill=(176, 98, 56, 220))
    dr.ellipse([(cx - 60, 86), (cx - 26, 108)], fill=(214, 140, 84, 180))
    # Sabuk ukiran kuningan melingkari perut kuali (ornamen tumpal Kahuripan)
    dr.arc([(cx - 82, 86), (cx + 82, 134)], start=10, end=170, fill=INK, width=7)
    dr.arc([(cx - 82, 86), (cx + 82, 134)], start=10, end=170, fill=BRASS_MID, width=4)
    for tx in range(cx - 56, cx + 60, 16):
        ty = 123 - int(((tx - cx) / 76.0) ** 2 * 10)
        dr.polygon([(tx, ty - 5), (tx + 5, ty + 4), (tx - 5, ty + 4)], fill=BRASS_HI, outline=INK)

    # 6. Mulut & bibir Kuali (elips atas)
    dr.ellipse([(cx - 84, 54), (cx + 84, 96)], fill=(116, 60, 34, 255), outline=INK, width=4)
    dr.ellipse([(cx - 76, 58), (cx + 76, 91)], fill=(48, 30, 22, 255), outline=(188, 124, 68, 255), width=3)

    # 7. Isi cairan di dalam kuali sesuai status
    if mode == "aman":
        dr.ellipse([(cx - 71, 64), (cx + 71, 89)], fill=(38, 152, 88, 255))
        dr.ellipse([(cx - 58, 67), (cx + 52, 85)], fill=(78, 204, 118, 255))
        dr.ellipse([(cx - 38, 70), (cx + 22, 82)], fill=(184, 240, 136, 235))
        # Gelembung & helai daun herbal mengapung
        for bx, by, br in [(cx - 32, 74, 5), (cx + 22, 76, 6), (cx + 4, 71, 4), (cx + 42, 75, 3)]:
            dr.ellipse([(bx - br, by - br), (bx + br, by + br)], fill=(238, 252, 186, 255), outline=(34, 114, 62, 255), width=1)
        # Helai daun terapung
        dr.polygon([(cx - 18, 78), (cx - 4, 72), (cx + 6, 78), (cx - 8, 82)], fill=(46, 132, 54, 255), outline=INK)
        # Percik kilau emas di udara
        for px, py in [(cx - 52, 34), (cx + 48, 28), (cx - 12, 20), (cx + 24, 42)]:
            dr.polygon([(px, py - 5), (px + 3, py), (px, py + 5), (px - 3, py)], fill=(255, 238, 142, 245))
    elif mode == "toksik":
        dr.ellipse([(cx - 71, 64), (cx + 71, 89)], fill=(104, 24, 136, 255))
        dr.ellipse([(cx - 56, 67), (cx + 52, 85)], fill=(166, 46, 198, 255))
        dr.ellipse([(cx - 36, 70), (cx + 22, 82)], fill=(236, 98, 178, 235))
        for bx, by, br in [(cx - 28, 73, 7), (cx + 24, 74, 6), (cx, 69, 5), (cx - 46, 76, 4)]:
            dr.ellipse([(bx - br, by - br), (bx + br, by + br)], fill=(246, 152, 255, 255), outline=(84, 18, 108, 255), width=2)
        for px, py in [(cx - 48, 30), (cx + 44, 24), (cx + 8, 18)]:
            dr.ellipse([(px - 4, py - 4), (px + 4, py + 4)], fill=(248, 86, 138, 235), outline=INK, width=1)
    else:
        # Kuali kosong: dasar gelap hangat + batu ulekan/pipisan bersandar di kanan!
        dr.ellipse([(cx - 68, 66), (cx + 68, 87)], fill=(58, 38, 26, 255))
        dr.arc([(cx - 58, 70), (cx + 58, 85)], start=190, end=350, fill=(92, 62, 42, 180), width=2)

    # 8. Sendok/Ulekan kayu jati menyembul miring di sisi kanan mulut kuali
    dr.line([(cx + 22, 76), (cx + 78, 24)], fill=INK, width=15)
    dr.line([(cx + 22, 76), (cx + 78, 24)], fill=(176, 118, 62, 255), width=9)
    dr.line([(cx + 24, 74), (cx + 76, 25)], fill=(216, 158, 92, 255), width=3)
    # Tutup bibir depan kuali agar sendok tampak masuk ke dalam
    dr.arc([(cx - 84, 54), (cx + 84, 96)], start=8, end=172, fill=INK, width=5)
    dr.arc([(cx - 80, 57), (cx + 80, 93)], start=12, end=168, fill=(196, 132, 74, 255), width=3)

    return img


def build_botol_ramuan(filled: bool) -> Image.Image:
    S = 64
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    dr = ImageDraw.Draw(img)
    cx = S // 2
    if filled:
        # Aura lembut di belakang botol
        g = Image.new("RGBA", (S, S), (0, 0, 0, 0))
        ImageDraw.Draw(g).ellipse([(10, 14), (S - 10, S - 4)], fill=(86, 224, 136, 95))
        g = g.filter(ImageFilter.GaussianBlur(radius=4))
        img.alpha_composite(g)
        dr = ImageDraw.Draw(img)
    # Leher botol & sumbat gabus
    dr.rounded_rectangle([(cx - 6, 6), (cx + 6, 15)], radius=2, fill=(176, 118, 64, 255) if filled else (96, 78, 62, 160), outline=INK, width=2)
    dr.rounded_rectangle([(cx - 9, 13), (cx + 9, 23)], radius=3, fill=(216, 206, 184, 220) if filled else (120, 108, 94, 110), outline=INK, width=2)
    # Badan botol kendi bulat
    body_fill = (52, 178, 104, 245) if filled else (56, 46, 38, 120)
    dr.ellipse([(14, 21), (50, 58)], fill=body_fill, outline=INK, width=3)
    if filled:
        # Permukaan cairan bercahaya & kilau kaca
        dr.ellipse([(18, 28), (46, 54)], fill=(78, 214, 128, 255))
        dr.ellipse([(20, 27), (44, 37)], fill=(196, 248, 156, 230))
        dr.line([(21, 33), (21, 46)], fill=(255, 255, 240, 220), width=3)
        # Tali emas kecil di leher
        dr.line([(cx - 8, 22), (cx + 8, 22)], fill=BRASS_HI, width=3)
    else:
        dr.arc([(18, 25), (46, 53)], start=195, end=270, fill=(168, 154, 134, 140), width=2)
    return img


def main():
    assets = {
        "panel_meja_ukir.png": build_panel_meja_ukir(),
        "panel_lembar_lontar.png": build_panel_lembar_lontar(),
        "panel_batu_gelap.png": build_panel_batu_gelap(),
        "hiasan_tali_lontar.png": build_hiasan_tali_lontar(),
        "slot_medali_kosong.png": build_slot_medali(False),
        "slot_medali_terisi.png": build_slot_medali(True),
        "kuali_kosong.png": build_kuali_illustration("kosong"),
        "kuali_aman.png": build_kuali_illustration("aman"),
        "kuali_toksik.png": build_kuali_illustration("toksik"),
        "ikon_botol_kosong.png": build_botol_ramuan(False),
        "ikon_botol_penuh.png": build_botol_ramuan(True),
    }
    for fname, im in assets.items():
        p = OUT_DIR / fname
        im.save(p)
        print(f"SAVED UI: {p} ({im.size[0]}x{im.size[1]})")

    # Papan pratinjau cepat untuk inspeksi visual sebelum dipakai Godot
    sheet = Image.new("RGB", (1040, 440), (30, 24, 20))
    sheet.paste(assets["panel_meja_ukir.png"], (20, 20), assets["panel_meja_ukir.png"])
    sheet.paste(assets["panel_lembar_lontar.png"], (200, 20), assets["panel_lembar_lontar.png"])
    sheet.paste(assets["panel_batu_gelap.png"], (380, 20), assets["panel_batu_gelap.png"])
    sheet.paste(assets["slot_medali_kosong.png"], (530, 30), assets["slot_medali_kosong.png"])
    sheet.paste(assets["slot_medali_terisi.png"], (655, 30), assets["slot_medali_terisi.png"])
    sheet.paste(assets["ikon_botol_kosong.png"], (790, 50), assets["ikon_botol_kosong.png"])
    sheet.paste(assets["ikon_botol_penuh.png"], (870, 50), assets["ikon_botol_penuh.png"])
    sheet.paste(assets["hiasan_tali_lontar.png"], (20, 195), assets["hiasan_tali_lontar.png"])
    sheet.paste(assets["kuali_kosong.png"], (20, 235), assets["kuali_kosong.png"])
    sheet.paste(assets["kuali_aman.png"], (360, 235), assets["kuali_aman.png"])
    sheet.paste(assets["kuali_toksik.png"], (700, 235), assets["kuali_toksik.png"])
    sheet.save(PREVIEW_PNG)
    print("PREVIEW_UI_BOARD:", PREVIEW_PNG)


if __name__ == "__main__":
    main()
