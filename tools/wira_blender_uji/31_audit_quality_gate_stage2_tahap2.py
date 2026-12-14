"""Susun papan audit Quality Gate 6 panel Sebelum vs Sesudah untuk Stage 2 3D Tahap 2 (Lock-In 6 GLB Blender)."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import shutil

ROOT = Path(r"c:\Calon Arang")
BEFORE_DIR = ROOT / "docs" / "studi_blender_jalur1" / "sebelum_stage2_tahap2"
AFTER_DIR = ROOT / "docs" / "studi_blender_jalur1" / "uji_stage2_3d"
OUT_DOCS = ROOT / "docs" / "studi_blender_jalur1" / "18_audit_quality_gate_stage2_tahap2_glb_blender.png"
OUT_ART = Path(r"C:\Users\LENOVO LOQ\.gemini\antigravity\brain\e703180e-021b-440f-99b1-043fa4bf4900\18_audit_quality_gate_stage2_tahap2_glb_blender.png")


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
        (BEFORE_DIR / "01_posko_tengah_dan_sendang_hulu.png", "SEBELUM — Blokout Posko (Tenda, Pendapa & Meja Polos)", "#c79a6b"),
        (AFTER_DIR / "01_posko_tengah_dan_sendang_hulu.png", "SESUDAH — GLB Pendapa Joglo, Tenda Gedek & Meja Alkimia", "#7ce2cc"),
        (BEFORE_DIR / "03_labirin_bambu_penjaga_rimbun.png", "SEBELUM — Blokout Penjaga Rimbun (Silinder & Bola)", "#c79a6b"),
        (AFTER_DIR / "03_labirin_bambu_penjaga_rimbun.png", "SESUDAH — GLB Penjaga Rimbun Ber-Rig 5 Klip NLA", "#84df96"),
        (AFTER_DIR / "04_sendang_berkabut_murid_teluh_kecubung.png", "SESUDAH — GLB Murid Teluh 5 Klip NLA + Anglo Kemenyan", "#d892ff"),
        (AFTER_DIR / "07_penjaga_rimbun_tumbang_glb.png", "SESUDAH — Animasi Tumbang Rebah di Jalan Bambu", "#f0b478"),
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

    draw.text((pad, 16), "QUALITY GATE STAGE 2 3D (TAHAP 2) — LOCK-IN 6 GLB BLENDER BERANIMASI", fill=(242, 232, 196), font=f_title)
    draw.text((pad, 50), "Penjaga Rimbun (5 NLA) · Murid Teluh (5 NLA) · Pendapa Joglo · Tenda · Meja Alkimia · Anglo · 120 FPS RTX 3050", fill=(182, 210, 194), font=f_sub)

    for idx, (path, caption, accent) in enumerate(tiles):
        r = idx // cols
        c = idx % cols
        x = pad + c * (tw + pad)
        y = hdr_h + r * (th + cap_h + 12)

        draw.rounded_rectangle([x - 3, y - 3, x + tw + 3, y + cap_h + th + 3], radius=8, fill=(32, 36, 33), outline=accent, width=2)
        draw.text((x + 10, y + 7), caption, fill=accent, font=f_cap)

        img = Image.open(path).convert("RGB").resize((tw, th), Image.Resampling.LANCZOS)
        canvas.paste(img, (x, y + cap_h))

    OUT_DOCS.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(OUT_DOCS, optimize=True)
    shutil.copy2(OUT_DOCS, OUT_ART)
    print(f"SAVED_STAGE2_T2_QG: {OUT_DOCS} ({W}x{H})")


if __name__ == "__main__":
    main()
