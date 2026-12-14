"""
09_papan_bukti_godot3d.py
Menyusun papan bukti tangkapan nyata langsung dari mesin game Godot 4.7.2 (GL Compatibility · RTX 3050):
  docs/studi_blender_jalur1/08_bukti_godot47_3d_miring_p1.png

Husada Girah · 13 Desember 2026
"""

from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

IN_DIR = Path(r"c:\Calon Arang\docs\studi_blender_jalur1\godot_3d_bukti")
OUT_PATH = Path(r"c:\Calon Arang\docs\studi_blender_jalur1\08_bukti_godot47_3d_miring_p1.png")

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
    ft = font(22)
    fs = font(14)
    fc = font(15)
    fsm = font(13)

    d.text((pad, 14), "Bukti Tangkapan Nyata Godot 4.7.2 (GL Compatibility · RTX 3050) — Ruang Uji 3D Opsi T1 + P1", fill=TXT, font=ft)
    d.text((pad, 44), "Shader toon 2-tingkat + garis tinta #231815 + obor teras + 4 klip animasi GLB (Diam/Jalan/Sprint/Periksa) di scene terpisah.", fill=MUTED, font=fs)

    panels = [
        (0, 0, "01_godot_persp28_15pct_diam.png", "1. Default: 15% Perspektif Sempit FOV 28° (Klip: Diam)", "Azimut +40°, Elevasi 38° · bayangan pohon & pendar obor sore nyata.", GREEN),
        (1, 0, "02_godot_persp28_15pct_periksa.png", "2. Dekat Rumah Mbok Sari (Klip: Periksa)", "Wira menghadap pasien di teras obor · gelung, selempang & wadah bambu jelas.", GOLD),
        (0, 1, "03_godot_persp28_18pct_jalan.png", "3. Preset [3] Lebih Dekat 18% · ~130 px (Klip: Jalan)", "Langkah & ayunan tangan terbuka keluar kontur · garis tinta #231815 tajam.", GREEN),
        (1, 1, "04_godot_ortho_15pct_diam.png", "4. Preset [P] Ortografis 15% (Pembanding ala Hades)", "Tanpa konvergensi perspektif · bisa ditukar instan di Godot pakai tombol [P].", MUTED),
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
    print(f"SAVED_GODOT_BOARD: {OUT_PATH} ({W}x{H})")


if __name__ == "__main__":
    main()
