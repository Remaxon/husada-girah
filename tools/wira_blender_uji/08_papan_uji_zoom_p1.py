"""
08_papan_uji_zoom_p1.py
Menyusun papan bukti perbandingan jarak kamera zoom-in Ravenswatch (Kamera 2 miring +40° / 38°)
untuk Wira P1 (~6,24 kepala) di:
  docs/studi_blender_jalur1/07_uji_zoom_in_ravenswatch_p1.png

Husada Girah · 13 Desember 2026
"""

from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

IN_DIR = Path(r"c:\Calon Arang\tools\wira_blender_uji\uji_zoom_p1")
OUT_PATH = Path(r"c:\Calon Arang\docs\studi_blender_jalur1\07_uji_zoom_in_ravenswatch_p1.png")

BG = (24, 26, 30)
CARD = (36, 39, 45)
BORDER = (82, 86, 94)
TXT = (242, 238, 228)
MUTED = (182, 178, 168)
GREEN = (132, 214, 158)
GOLD = (242, 198, 114)


def font(size: int):
    for name in ("segoeui.ttf", "arial.ttf", "DejaVuSans.ttf"):
        try:
            return ImageFont.truetype(name, size)
        except OSError:
            continue
    return ImageFont.load_default()


def main():
    cw, ch = 640, 360
    pad = 20
    W = pad * 3 + cw * 2  # 1340
    H = 92 + (46 + ch + pad) * 2  # 944

    board = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(board)
    ft = font(22)
    fs = font(14)
    fc = font(15)
    fsm = font(13)

    d.text((pad, 14), "Uji Jarak Zoom-In Kamera 2 (Azimut +40°, Elevasi 38°) — Wira P1 (~6,24 Kepala · Gaya Ravenswatch)", fill=TXT, font=ft)
    d.text((pad, 44), "Keempat preset ini bisa ditukar langsung di scene uji Godot 4.7 memakai tombol [1], [2], [3], dan [P]!", fill=MUTED, font=fs)

    panels = [
        (0, 0, "zoom_12pct_86px.png", "[1] 12% Layar (86 px · Ortografis)", "Paling luas melihat desa, tokoh sedikit lebih kecil (seperti uji sebelumnya).", MUTED),
        (1, 0, "zoom_15pct_108px_default.png", "[2] 15% Layar (108 px · Ortografis) — Zoom-In Seimbang", "Wajah, selempang, wadah bambu & herbal sangat jelas; rumah & sumur tetap utuh.", GOLD),
        (0, 1, "zoom_15pct_persp28.png", "[2 + P] 15% Layar (108 px · Perspektif Sempit FOV 28°) — DEFAULT GODOT", "Rekomendasi utama ala Ravenswatch 3D: paralaks halus alami + rasa kedalaman nyata!", GREEN),
        (1, 1, "zoom_18pct_130px.png", "[3] 18% Layar (130 px · Ortografis) — Lebih Dekat Lagi", "Ekspresi & detail Wira paling dekat/intim, bidang pandang desa lebih sempit.", GOLD),
    ]

    for col, row, fname, title, sub, acc in panels:
        x = pad + col * (cw + pad)
        y = 82 + row * (46 + ch + pad)
        d.rectangle([(x, y), (x + cw, y + 46)], fill=CARD)
        d.text((x + 10, y + 6), title, fill=acc, font=fc)
        d.text((x + 10, y + 26), sub, fill=MUTED, font=fsm)
        im = Image.open(IN_DIR / fname).convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS)
        board.paste(im, (x, y + 46))
        d.rectangle([(x, y), (x + cw, y + 46 + ch)], outline=BORDER, width=1)

    board.save(OUT_PATH)
    print(f"SAVED: {OUT_PATH} ({W}x{H})")


if __name__ == "__main__":
    main()
