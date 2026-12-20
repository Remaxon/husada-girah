"""Susun papan audit Quality Gate 6 panel untuk Menu Utama [F5] & Transisi Stage 1 3D."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import shutil

ROOT = Path(r"c:\Calon Arang")
SHOT_DIR = ROOT / "docs" / "studi_blender_jalur1" / "uji_menu_utama"
OUT_DOCS = ROOT / "docs" / "studi_blender_jalur1" / "16_audit_quality_gate_menu_utama_f5_dan_stage1_3d.png"
OUT_ART = Path(r"C:\Users\LENOVO LOQ\.gemini\antigravity\brain\e703180e-021b-440f-99b1-043fa4bf4900\16_audit_quality_gate_menu_utama_f5_dan_stage1_3d.png")


def load_font(size: int, bold: bool = False) -> ImageFont.FreeTypeFont:
    candidates = (
        ["C:/Windows/Fonts/segoeuib.ttf", "C:/Windows/Fonts/arialbd.ttf"]
        if bold
        else ["C:/Windows/Fonts/segoeui.ttf", "C:/Windows/Fonts/arial.ttf"]
    )
    for p in candidates:
        if Path(p).exists():
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()


def main() -> None:
    tiles = [
        ("01_menu_utama_default.png", "F5 -> MENU UTAMA (LONTAR x PANORAMA 3D)", "#84df96"),
        ("02_menu_pilih_stage.png", "PILIH STAGE 1-4 (STAGE 1 3D UTAMA)", "#79c7eb"),
        ("03_menu_panduan_singkat.png", "PANDUAN KONTROL & KODE WARNA NAMA", "#e6c373"),
        ("04_menu_buku_lontar.png", "BUKU LONTAR USADA (40 HERBAL DARI MENU)", "#dfb065"),
        ("05_transisi_masuk_stage1_3d.png", "MULAI -> STAGE 1 3D (DUKUH WATES)", "#8ee6a3"),
        ("06_menu_jeda_tombol_menu_utama.png", "MENU JEDA [ESC] -> KEMBALI KE MENU UTAMA", "#f0b478"),
    ]

    tw, th = 780, 439
    pad = 22
    hdr_h = 84
    cap_h = 34
    cols, rows = 2, 3
    W = cols * tw + (cols + 1) * pad
    H = hdr_h + rows * (th + cap_h + 12) + pad + 10

    canvas = Image.new("RGB", (W, H), (22, 17, 13))
    draw = ImageDraw.Draw(canvas)

    f_title = load_font(26, bold=True)
    f_sub = load_font(15, bold=False)
    f_cap = load_font(15, bold=True)

    draw.text((pad, 16), "QUALITY GATE — MENU UTAMA [F5], TRANSISI STAGE 1 3D & ARSIP 2D LAWAS", fill=(246, 223, 176), font=f_title)
    draw.text((pad, 50), "Tekan [F5] -> MainMenu.tscn -> Stage01_DesaGirah3D.tscn -> Pause/Menu Utama (0 Error · 0 Leak · Wabah Dijeda di Menu)", fill=(208, 190, 158), font=f_sub)

    for idx, (fname, caption, accent) in enumerate(tiles):
        r = idx // cols
        c = idx % cols
        x = pad + c * (tw + pad)
        y = hdr_h + r * (th + cap_h + 12)

        # Frame kartu
        draw.rounded_rectangle([x - 3, y - 3, x + tw + 3, y + cap_h + th + 3], radius=8, fill=(38, 30, 23), outline=accent, width=2)
        draw.text((x + 10, y + 7), caption, fill=accent, font=f_cap)

        img = Image.open(SHOT_DIR / fname).convert("RGB").resize((tw, th), Image.Resampling.LANCZOS)
        canvas.paste(img, (x, y + cap_h))

    OUT_DOCS.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(OUT_DOCS, optimize=True)
    shutil.copy2(OUT_DOCS, OUT_ART)
    print(f"SAVED_QG_BOARD: {OUT_DOCS} ({W}x{H})")


if __name__ == "__main__":
    main()
