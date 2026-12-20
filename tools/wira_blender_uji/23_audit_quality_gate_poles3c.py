"""
23_audit_quality_gate_poles3c.py
Menyusun papan audit Quality Gate Poles Tahap 3C (Sebelum vs Sesudah):
  - Baris 1: Zoom-Out Jauh (12% x 1,38) — Nama karakter 3D buram vs Papan Nama 2D anti-buram + Daun Sirih Desa!
  - Baris 2: Buku Lontar Usada [L] — Tampilan lama (info "Zona Aman" keliru & tab abu-abu) vs Manuskrip Lontar baru + Filter Stage 1 + Lokasi Akurat!
  - Baris 3: Kuali Portabel [R] — Tampilan lama (kotak polos tanpa tag & tanpa gambar kuali) vs Meja Kuali lukis tangan + 3 medali + tag langsung terlihat!

Output: `docs/studi_blender_jalur1/14_audit_quality_gate_poles3c_sirih_ui_nama.png`
Husada Girah · 13 Desember 2026
"""

from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(r"c:\Calon Arang")
BEFORE = ROOT / "docs" / "studi_blender_jalur1" / "sebelum_poles_3c"
AFTER = ROOT / "docs" / "studi_blender_jalur1" / "sesudah_poles_3c"
OUT_PNG = ROOT / "docs" / "studi_blender_jalur1" / "14_audit_quality_gate_poles3c_sirih_ui_nama.png"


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
    f_title = get_font(23)
    f_sub = get_font(15)
    f_hdr = get_font(15)

    dr.rectangle([(0, 0), (W, TITLE_H)], fill=(38, 30, 25))
    dr.text(
        (PAD, 12),
        "QUALITY GATE POLES 3C — DAUN SIRIH HIJAU, ROMBAK BUKU LONTAR & KUALI [R], DAN NAMA ZOOM-OUT",
        fill=(248, 232, 192),
        font=f_title,
    )
    dr.text(
        (PAD, 44),
        "Daun Sirih Desa + Data Lokasi Akurat · UI Manuskrip Lontar & Kuali Lukis Tangan · Papan Nama 2D Tajam Anti-Tumpuk",
        fill=(198, 212, 178),
        font=f_sub,
    )

    rows = [
        (
            BEFORE / "01_zoomout_nama_karakter.png",
            "SEBELUM — Zoom-Out Nama Buram & Tanpa Daun Sirih di Desa",
            AFTER / "01_zoomout_nama_karakter.png",
            "SESUDAH — Nama 2D Tajam Anti-Tumpuk + Daun Sirih Hijau di Pekarangan Desa",
        ),
        (
            BEFORE / "03_buku_lontar_herbal.png",
            "SEBELUM — Buku Lontar Lama (Tab Polos & Info Lokasi Keliru)",
            AFTER / "03_buku_lontar_herbal.png",
            "SESUDAH — Manuskrip Lontar Berukir + Filter Stage 1 (13) + Lokasi Tepat",
        ),
        (
            BEFORE / "05_kuali_portabel_R.png",
            "SEBELUM — Kuali [R] Lama (Kartu Tanpa Tag & Tanpa Ilustrasi Kuali)",
            AFTER / "05_kuali_portabel_R.png",
            "SESUDAH — Meja Kuali Lukis Tangan + 3 Medali + Tag Efek di Setiap Kartu",
        ),
    ]

    for row_i, (lp, lt, rp, rt) in enumerate(rows):
        y_top = TITLE_H + PAD + row_i * (TH + HDR + PAD)
        for col_i, (p, label) in enumerate([(lp, lt), (rp, rt)]):
            x_left = PAD + col_i * (TW + PAD)
            dr.rectangle([(x_left, y_top), (x_left + TW, y_top + HDR)], fill=(58, 42, 34) if col_i == 0 else (38, 64, 46))
            dr.text((x_left + 10, y_top + 7), label, fill=(248, 238, 212), font=f_hdr)
            im = Image.open(p).convert("RGB").resize((TW, TH), Image.Resampling.LANCZOS)
            board.paste(im, (x_left, y_top + HDR))
            dr.rectangle([(x_left, y_top), (x_left + TW, y_top + HDR + TH)], outline=(128, 110, 86), width=2)

    board.save(OUT_PNG)
    print("SAVED_POLES_3C_BOARD:", OUT_PNG)


if __name__ == "__main__":
    main()
