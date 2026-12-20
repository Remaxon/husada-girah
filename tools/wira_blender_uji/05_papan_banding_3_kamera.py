"""
05_papan_banding_3_kamera.py
Menyusun papan perbandingan visual 3 sudut kamera di:
  docs/studi_blender_jalur1/06_banding_3_kamera_lurus_miring_pov.png

Menampilkan:
  - Baris 1: 3 Tampilan Layar Penuh 16:9 berdampingan (Lurus 3/4 vs Miring Serong Hades/Ravenswatch vs POV Belakang Bahu)
  - Baris 2: Perbesaran Area Interaksi (Wira + Rumah + Pasien + Herbal) + Ringkasan Dampak Nyata untuk Husada Girah

Husada Girah · 13 Desember 2026
"""

from pathlib import Path
import json
from PIL import Image, ImageDraw, ImageFont

IN_DIR = Path(r"c:\Calon Arang\tools\wira_blender_uji\uji_3kamera")
OUT_PATH = Path(r"c:\Calon Arang\docs\studi_blender_jalur1\06_banding_3_kamera_lurus_miring_pov.png")

BG = (24, 26, 30)
CARD = (36, 39, 45)
BORDER = (82, 86, 94)
TXT = (242, 238, 228)
MUTED = (182, 178, 168)
GREEN = (132, 214, 158)
GOLD = (242, 198, 114)
CORAL = (238, 132, 118)


def font(size: int):
    for name in ("segoeui.ttf", "arial.ttf", "DejaVuSans.ttf"):
        try:
            return ImageFont.truetype(name, size)
        except OSError:
            continue
    return ImageFont.load_default()


def main():
    meta = json.loads((IN_DIR / "meta_3kamera.json").read_text(encoding="utf-8"))

    # Lebar total: 3 kolom @ 600 px + 4 margin @ 20 px = 1880 px
    col_w = 600
    col_h = 338  # 16:9 pas (600 x 337.5)
    pad = 20
    W = pad * 4 + col_w * 3  # 1880
    H = 920

    board = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(board)
    ft = font(24)
    fs = font(15)
    fc = font(16)
    fb = font(14)
    fsm = font(13)

    d.text(
        (pad, 16),
        "Perbandingan 3 Sudut Kamera Husada Girah — Diorama Desa Jawa Sama (Blender 5.3 EEVEE)",
        fill=TXT,
        font=ft,
    )
    d.text(
        (pad, 48),
        "Semua kamera memotret desa yang sama (Rumah Limasan 2 sisi, Warga, Herbal Kunyit, Sumur, Pagar Bambu, dan Wira). "
        "Kamera 1 & 2 dikunci di tinggi Wira 12% (~86 px di 720p).",
        fill=MUTED,
        font=fs,
    )

    cols = [
        {
            "img": IN_DIR / "cam1_lurus_34.png",
            "title": "1. Lurus 3/4 dari Atas (Azimut 0°, Elevasi 35°)",
            "subtitle": "Gaya: Cult of the Lamb · Children of Morta · Peta Stage 1 Sekarang",
            "accent": GREEN,
            "zoom_box": (310, 265, 910, 489),  # tepat 600x224 (1:1 piksel 720p, 0% distorsi!)
            "zoom_lbl": "Detail 1:1 — Dinding depan datar, jalan lurus, herbal & warga langsung terlihat",
            "notes": [
                "+ 100% cocok dengan peta Stage 1 Dukuh Wates sekarang (Jalur 1).",
                "+ Herbal, 4 pasien, & arah minimap Utara (U↑) paling mudah dibaca.",
                "- Rumah hanya tampak sisi depan (lebih datar dibanding isometrik).",
                "Dampak peta: TIDAK perlu rombak peta Stage 1 (paling cepat selesai).",
            ],
        },
        {
            "img": IN_DIR / "cam2_miring_hades_ravenswatch.png",
            "title": "2. Miring / Serong (Azimut +40°, Elevasi 38°)",
            "subtitle": "Gaya: Hades · Ravenswatch · Diablo (Isometrik / Diagonal)",
            "accent": GOLD,
            "zoom_box": (320, 250, 920, 474),  # tepat 600x224 (1:1 piksel 720p, 0% distorsi!)
            "zoom_lbl": "Detail 1:1 — Rumah terlihat 2 sisi dinding (depan+samping), jalan miring bervolume",
            "notes": [
                "+ Visual paling hidup, bervolume, dan persis nuansa Hades / Ravenswatch.",
                "+ Herbal, pasien, sumur, & pertarungan tetap terbaca jelas dari atas.",
                "- Tidak cocok ditempel ke peta 2D Stage 1 yang sekarang (lurus 0°).",
                "Dampak peta: HARUS gambar ulang peta miring (2D iso) atau pindah Godot 3D.",
            ],
        },
        {
            "img": IN_DIR / "cam3_pov_belakang.png",
            "title": "3. POV Belakang Bahu (Third-Person FOV 46°)",
            "subtitle": "Gaya: Ghost of Tsushima · Zelda BotW (Kamera Rendah di Belakang Wira)",
            "accent": CORAL,
            "zoom_box": (280, 290, 880, 514),  # tepat 600x224 (1:1 piksel 720p, 0% distorsi!)
            "zoom_lbl": "Detail 1:1 — Imersif ke depan desa, tapi punggung Wira menutupi area kaki/herbal",
            "notes": [
                "+ Suasana paling imersif & terasa dekat saat menyusuri jalan desa.",
                "- Badan Wira menghalangi pandangan bawah; herbal & musuh samping mudah luput.",
                "- Kurang pas untuk tukar cepat 2 tokoh [Tab] & pantau wabah seluruh dusun.",
                "Dampak proyek: HARUS rombak total jadi Full 3D (beban kerja 5–10× lipat).",
            ],
        },
    ]

    for i, c in enumerate(cols):
        x = pad + i * (col_w + pad)
        y_top = 86

        # Header kartu
        d.rectangle([(x, y_top), (x + col_w, y_top + 56)], fill=CARD)
        d.text((x + 12, y_top + 8), c["title"], fill=c["accent"], font=fc)
        d.text((x + 12, y_top + 31), c["subtitle"], fill=MUTED, font=fsm)

        # Frame 16:9 penuh (600x338)
        im = Image.open(c["img"]).convert("RGB")
        thumb = im.resize((col_w, col_h), Image.Resampling.LANCZOS)
        board.paste(thumb, (x, y_top + 56))
        d.rectangle([(x, y_top), (x + col_w, y_top + 56 + col_h)], outline=BORDER, width=1)

        # Baris 2: Crop detail 1:1 (600 x 210)
        y_z = y_top + 56 + col_h + 14
        d.rectangle([(x, y_z), (x + col_w, y_z + 26)], fill=CARD)
        d.text((x + 10, y_z + 5), c["zoom_lbl"], fill=TXT, font=fsm)

        zx1, zy1, zx2, zy2 = c["zoom_box"]
        crop = im.crop((zx1, zy1, zx2, zy2))  # 1:1 piksel asli tanpa peregangan!
        board.paste(crop, (x, y_z + 26))
        d.rectangle([(x, y_z), (x + col_w, y_z + 26 + 224)], outline=BORDER, width=1)

        # Baris 3: Ringkasan Pro/Kontra & Dampak Peta
        y_n = y_z + 26 + 224 + 12
        d.rectangle([(x, y_n), (x + col_w, H - 18)], fill=CARD, outline=BORDER, width=1)
        for j, line in enumerate(c["notes"]):
            col_txt = GREEN if line.startswith("+") else (CORAL if line.startswith("-") else GOLD)
            d.text((x + 12, y_n + 12 + j * 29), line, fill=col_txt, font=fb)

    board.save(OUT_PATH)
    print(f"Papan tersimpan: {OUT_PATH} ({W}x{H})")
    print("Meta:", json.dumps(meta))


if __name__ == "__main__":
    main()
