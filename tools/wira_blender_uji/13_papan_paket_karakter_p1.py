"""
13_papan_paket_karakter_p1.py
Menyusun papan bukti visual Paket Karakter 3D Utuh + Potret HUD Baru di:
  docs/studi_blender_jalur1/10_bukti_paket_karakter_dan_potret_hud.png
"""

from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

IN_DIR = Path(r"c:\Calon Arang\docs\studi_blender_jalur1\stage1_3d_bukti")
OUT_PATH = Path(r"c:\Calon Arang\docs\studi_blender_jalur1\10_bukti_paket_karakter_dan_potret_hud.png")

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

    d.text((pad, 14), "Lock-In Aset Paket 1: 6 Karakter 3D Utuh Beranimasi (CC0) + Potret HUD Baru — Godot 4.7.2", fill=TXT, font=ft)
    d.text((pad, 44), "Tabib Wira + Mpu Bahula (5 klip) + 4 Warga Sakit (Pak Kartono, Mbok Sari, Nyi Warni, Kang Jaka · klip Sakit/Sembuh) + Potret HUD serasi 100%.", fill=MUTED, font=fs)

    panels = [
        (0, 0, "01_desa_awal_15pct.png", "1. Wira + Mpu Bahula + Nyi Warni + Potret HUD Wira Baru", "Siluet 3 tokoh terpisah tegas · Nyi Warni menggigil memeluk bahu di kiri atas.", GREEN),
        (1, 0, "02_kartono_18pct_periksa.png", "2. Pak Kartono (Pria Paruh Baya Uban · Pegang Perut)", "Animasi Sakit sesuai gejala (demam & mual perut) berubah jadi tegak lega saat Sembuh.", GOLD),
        (0, 1, "03_gerbang_desa_kabut.png", "3. Mbok Sari (Kemben & Kain Plum · Pegang Dada) + Wira Periksa", "Base mesh wanita CC0 + pose Periksa telapak kanan terbuka di depan obor teras.", GREEN),
        (1, 1, "04_hutan_jembatan_sungai.png", "4. Mpu Bahula 3D (Kuncir Tinggi, Sabuk Silang, Bilah) + Potret HUD Bahula", "Potret kiri-atas otomatis beralih serasi ke Bahula P1 saat tekan [Tab] · 5 klip animasi.", GOLD),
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
