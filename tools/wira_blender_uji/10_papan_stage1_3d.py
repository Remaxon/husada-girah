"""
10_papan_stage1_3d.py
Menyusun papan bukti tangkapan nyata Stage 1 3D utuh (`Stage01_DesaGirah3D.tscn`) dari Godot 4.7.2:
  docs/studi_blender_jalur1/09_bukti_stage1_3d_playable.png
"""

from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

IN_DIR = Path(r"c:\Calon Arang\docs\studi_blender_jalur1\stage1_3d_bukti")
OUT_PATH = Path(r"c:\Calon Arang\docs\studi_blender_jalur1\09_bukti_stage1_3d_playable.png")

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
    W = pad * 3 + cw * 2
    H = 92 + (44 + ch + pad) * 2

    board = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(board)
    ft = font(21)
    fs = font(14)
    fc = font(15)
    fsm = font(13)

    d.text((pad, 14), "Stage 1 Utuh Dapat Dimainkan dalam 3D (Stage01_DesaGirah3D.tscn) — Godot 4.7.2 · RTX 3050 (180 FPS)", fill=TXT, font=ft)
    d.text((pad, 44), "100% logika Stage 1 (4 pasien, 14 herbal, 8 musuh, Kuali [R], Lontar [L], [Tab] Wira-Bahula, Minimap) di atas dunia 3D miring ala Ravenswatch.", fill=MUTED, font=fs)

    panels = [
        (0, 0, "01_desa_awal_15pct.png", "1. Titik Awal Dukuh Wates (15% · Persp FOV 28°)", "Wira P1 + Mpu Bahula + Sumur + Balai Desa (atap otomatis transparan bila di belakangnya).", GREEN),
        (1, 0, "02_kartono_18pct_periksa.png", "2. Diagnosa Pak Kartono (18% Lebih Dekat · Prompt [E])", "Interaksi [E], HUD, Minimap, Kuali [R], Lontar [L] & pose Periksa Wira bekerja penuh.", GOLD),
        (0, 1, "03_gerbang_desa_kabut.png", "3. Gerbang Desa Berkabut Teluh + Pagar Kayu 3D", "Pagar desa rapi, obor menyala, dan tabir ungu yang mereda otomatis saat 4/4 pasien sembuh.", GOLD),
        (1, 1, "04_hutan_jembatan_sungai.png", "4. Hutan Girah: Sungai, Jembatan Kayu & Ular Berbisa", "Mpu Bahula [Tab] menyeberangi jembatan hutan; seluruh 14 herbal & 8 musuh tersinkron penuh.", GREEN),
    ]

    for col, row, fname, title, sub, acc in panels:
        x = pad + col * (cw + pad)
        y = 82 + row * (44 + ch + pad)
        d.rectangle([(x, y), (x + cw, y + 44)], fill=CARD)
        d.text((x + 10, y + 5), title, fill=acc, font=fc)
        d.text((x + 10, y + 24), sub, fill=MUTED, font=fsm)
        im = Image.open(IN_DIR / fname).convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS)
        board.paste(im, (x, y + 44))
        d.rectangle([(x, y), (x + cw, y + 44 + ch)], outline=BORDER, width=1)

    board.save(OUT_PATH)
    print(f"SAVED: {OUT_PATH} ({W}x{H})")


if __name__ == "__main__":
    main()
