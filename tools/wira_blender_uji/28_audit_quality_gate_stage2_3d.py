"""Susun papan audit Quality Gate 6 panel untuk Stage 2 3D Tahap 1 — Pulau Sendang di Tengah Rimba."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import shutil

ROOT = Path(r"c:\Calon Arang")
SHOT_DIR = ROOT / "docs" / "studi_blender_jalur1" / "uji_stage2_3d"
OUT_DOCS = ROOT / "docs" / "studi_blender_jalur1" / "17_audit_quality_gate_stage2_3d_pulau_sendang.png"
OUT_ART = Path(r"C:\Users\LENOVO LOQ\.gemini\antigravity\brain\e703180e-021b-440f-99b1-043fa4bf4900\17_audit_quality_gate_stage2_3d_pulau_sendang.png")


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
        ("01_posko_tengah_dan_sendang_hulu.png", "POSKO TENGAH — MEJA ALKIMIA, TENDA & PENDAPA", "#7ce2cc"),
        ("02_hutan_selatan_babi_ular_jembatan.png", "SAYAP SELATAN (TIER 1) — BABI, ULAR & JEMBATAN", "#e6c373"),
        ("03_labirin_bambu_penjaga_rimbun.png", "SAYAP BARAT (TIER 2) — LABIRIN BAMBU & PENJAGA RIMBUN", "#84df96"),
        ("04_sendang_berkabut_murid_teluh_kecubung.png", "SAYAP TIMUR (TIER 3) — MURID TELUH, SENDANG & KECUBUNG", "#d892ff"),
        ("05_gapura_utara_stage3.png", "GAPURA BATU UTARA (STAGE 3) & ANGLO KEMENYAN", "#b8b0ff"),
        ("06_zoomout_pulau_sendang_minimap.png", "ZOOM-OUT PULAU SENDANG — 3 GERBANG & MINIMAP 360", "#95e2a8"),
    ]

    tw, th = 780, 439
    pad = 22
    hdr_h = 84
    cap_h = 34
    cols, rows = 2, 3
    W = cols * tw + (cols + 1) * pad
    H = hdr_h + rows * (th + cap_h + 12) + pad + 10

    canvas = Image.new("RGB", (W, H), (20, 22, 20))
    draw = ImageDraw.Draw(canvas)

    f_title = load_font(26, bold=True)
    f_sub = load_font(15, bold=False)
    f_cap = load_font(15, bold=True)

    draw.text((pad, 16), "QUALITY GATE STAGE 2 3D (TAHAP 1) — PULAU SENDANG DI TENGAH RIMBA", fill=(238, 232, 198), font=f_title)
    draw.text((pad, 50), "Posko Tengah + Kolam Sendang Hulu · 3 Gerbang · 4 Jenis Musuh (AI 360° Lulus) · 22 Herbal · 114 FPS RTX 3050", fill=(182, 206, 192), font=f_sub)

    for idx, (fname, caption, accent) in enumerate(tiles):
        r = idx // cols
        c = idx % cols
        x = pad + c * (tw + pad)
        y = hdr_h + r * (th + cap_h + 12)

        draw.rounded_rectangle([x - 3, y - 3, x + tw + 3, y + cap_h + th + 3], radius=8, fill=(32, 36, 33), outline=accent, width=2)
        draw.text((x + 10, y + 7), caption, fill=accent, font=f_cap)

        img = Image.open(SHOT_DIR / fname).convert("RGB").resize((tw, th), Image.Resampling.LANCZOS)
        canvas.paste(img, (x, y + cap_h))

    OUT_DOCS.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(OUT_DOCS, optimize=True)
    shutil.copy2(OUT_DOCS, OUT_ART)
    print(f"SAVED_STAGE2_QG: {OUT_DOCS} ({W}x{H})")


if __name__ == "__main__":
    main()
