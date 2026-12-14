"""
24_audit_quality_gate_poles3d.py
Menyusun papan audit Quality Gate Poles Tahap 3D (Sebelum vs Sesudah + Bukti Menu Lipat):
  - Baris 1: Sebelum (HUD penuh teks & kotak nama) vs Sesudah (HUD minimalis + nama warna tanpa kotak di zoom-out!)
  - Baris 2: Hutan & Tempur (Bilah HP 2D tajam di atas kepala musuh + nama merah) vs Layar Lega (Minimap dilipat!)
  - Baris 3: Menu Lipat Hamburger (≡) terbuka (Kontrol + Kamera 3D) vs Laci Catatan Diagnosis & Pesan terbuka!

Output: `docs/studi_blender_jalur1/15_audit_quality_gate_poles3d_hud_nama_hpbar.png`
Husada Girah · 13 Desember 2026
"""

from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(r"c:\Calon Arang")
BEFORE = ROOT / "docs" / "studi_blender_jalur1" / "sebelum_poles_3d"
AFTER = ROOT / "docs" / "studi_blender_jalur1" / "sesudah_poles_3d"
OUT_PNG = ROOT / "docs" / "studi_blender_jalur1" / "15_audit_quality_gate_poles3d_hud_nama_hpbar.png"


def get_font(sz: int):
    for fp in [
        r"C:\Windows\Fonts\segoeuib.ttf",
        r"C:\Windows\Fonts\arialbd.ttf",
        r"C:\Windows\Fonts\segoeui.ttf",
    ]:
        if Path(fp).exists():
            return ImageFont.truetype(fp, sz)
    return ImageFont.load_default()


def main():
    TW, TH = 720, 405
    PAD = 18
    HDR = 34
    TITLE_H = 74
    W = PAD * 3 + TW * 2
    H = TITLE_H + PAD * 4 + (TH + HDR) * 3

    board = Image.new("RGB", (W, H), (26, 22, 20))
    dr = ImageDraw.Draw(board)
    f_title = get_font(22)
    f_sub = get_font(15)
    f_hdr = get_font(15)

    dr.rectangle([(0, 0), (W, TITLE_H)], fill=(38, 30, 25))
    dr.text(
        (PAD, 12),
        "QUALITY GATE POLES 3D — NAMA WARNA TANPA KOTAK, BILAH HP 2D MUSUH & HUD MINIMALIS LIPAT",
        fill=(248, 232, 192),
        font=f_title,
    )
    dr.text(
        (PAD, 44),
        "Hijau Aktif · Biru Sekutu · Putih Sehat · Ungu Sakit · Kuning Dicek · Merah Musuh + HP Bar · Menu Lipat (≡ / Catatan / Peta)",
        fill=(198, 212, 178),
        font=f_sub,
    )

    rows = [
        (
            BEFORE / "01_desa_hud_dan_nama_sebelum.png",
            "SEBELUM — Kotak Nama & Teks Status + HUD Penuh Teks",
            (58, 42, 34),
            AFTER / "01_desa_hud_minimalis_dan_warna_nama.png",
            "SESUDAH — Nama Warna Tanpa Kotak + HUD Ringkas & Dock Tengah",
            (38, 64, 46),
        ),
        (
            AFTER / "02_hutan_musuh_hpbar_2d.png",
            "TEMPUR HUTAN — Nama Merah Musuh & Bilah HP 2D Tajam (+ Jejak Kuning)",
            (84, 38, 34),
            AFTER / "05_minimap_dilipat_layar_lega.png",
            "MODE LAYAR LEGA — Minimap Dilipat (1 Klik) & Semua Laci Tertutup",
            (38, 64, 46),
        ),
        (
            AFTER / "03_menu_hamburger_terbuka.png",
            "MENU HAMBURGER (≡) — Panduan Kontrol & Kamera 3D Terlipat Rapi",
            (52, 48, 70),
            AFTER / "04_laci_catatan_diagnosis_terbuka.png",
            "LACI CATATAN & PESAN — Diagnosis Warga & Riwayat Pesan (1 Klik)",
            (52, 48, 70),
        ),
    ]

    for row_i, (lp, lt, lc, rp, rt, rc) in enumerate(rows):
        y_top = TITLE_H + PAD + row_i * (TH + HDR + PAD)
        for col_i, (p, label, hdr_col) in enumerate([(lp, lt, lc), (rp, rt, rc)]):
            x_left = PAD + col_i * (TW + PAD)
            dr.rectangle([(x_left, y_top), (x_left + TW, y_top + HDR)], fill=hdr_col)
            dr.text((x_left + 10, y_top + 7), label, fill=(248, 238, 212), font=f_hdr)
            im = Image.open(p).convert("RGB").resize((TW, TH), Image.Resampling.LANCZOS)
            board.paste(im, (x_left, y_top + HDR))
            dr.rectangle([(x_left, y_top), (x_left + TW, y_top + HDR + TH)], outline=(128, 110, 86), width=2)

    board.save(OUT_PNG)
    print("SAVED_POLES_3D_BOARD:", OUT_PNG)


if __name__ == "__main__":
    main()
