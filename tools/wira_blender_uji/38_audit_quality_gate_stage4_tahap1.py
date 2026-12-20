"""
38_audit_quality_gate_stage4_tahap1.py
Menyusun papan audit visual Quality Gate (1920x1040, rasio 16:9 utuh tanpa crop HUD/Minimap!)
untuk Stage 4 3D — Tahap 1: "Dalam Gua Altar Kuil Dewi Durga & Final Boss Calon Arang" (Opsi A).

Husada Girah · 14 Desember 2026
"""

from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(r"c:\Calon Arang")
SHOT_DIR = ROOT / "docs" / "studi_blender_jalur1" / "uji_stage4_3d"
OUT_DOC = ROOT / "docs" / "studi_blender_jalur1" / "22_audit_quality_gate_stage4_3d_tahap1.png"
OUT_ART = Path(r"C:\Users\LENOVO LOQ\.gemini\antigravity\brain\e703180e-021b-440f-99b1-043fa4bf4900\22_audit_quality_gate_stage4_3d_tahap1.png")


def load_font(size: int, bold: bool = False):
    candidates = [
        r"C:\Windows\Fonts\segoeuib.ttf" if bold else r"C:\Windows\Fonts\segoeui.ttf",
        r"C:\Windows\Fonts\arialbd.ttf" if bold else r"C:\Windows\Fonts\arial.ttf",
    ]
    for c in candidates:
        if Path(c).exists():
            return ImageFont.truetype(c, size)
    return ImageFont.load_default()


def fit_16_9(im: Image.Image, tw: int, th: int) -> Image.Image:
    return im.convert("RGB").resize((tw, th), Image.Resampling.LANCZOS)


def main():
    W, H = 1920, 1020
    canvas = Image.new("RGB", (W, H), (18, 13, 24))
    draw = ImageDraw.Draw(canvas)

    f_title = load_font(25, True)
    f_sub = load_font(14, False)
    f_sec = load_font(15, True)
    f_lbl = load_font(15, True)
    f_tag = load_font(12, False)

    # Header
    draw.rectangle([0, 0, W, 88], fill=(31, 20, 44))
    draw.line([0, 88, W, 88], fill=(238, 186, 86), width=2)
    draw.text(
        (24, 14),
        "QUALITY GATE AUDIT — STAGE 4 3D TAHAP 1: DALAM GUA ALTAR KUIL DEWI DURGA & FINAL BOSS CALON ARANG (OPSI A)",
        fill=(252, 234, 188),
        font=f_title,
    )
    draw.text(
        (24, 52),
        "QG-1 Wira & Bahula Kombo 3x2: PASS  |  QG-2 Bayangan Kabut (maxY=1105, HP 100/100): PASS  |  QG-3 2 Pilar -> Celah 25s: PASS  |  QG-4 Penawar 3D Beam & Fase 1-3 Menang: PASS  |  QG-5 HazardCircle 3D: PASS  |  QG-6 RTX 3050: 180 FPS (5,56 ms)",
        fill=(164, 244, 188),
        font=f_sub,
    )

    cards = [
        (
            "01_posko_bharada_mulut_gua.png",
            "1. Posko Mantra Suci Selatan & Lorong Masuk Gua",
            "Sisi dalam Mulut Gua Kala · Mpu Bharada · Meja Alkimia · HUD Pil Boss Ringkas (0 tabrakan)",
            (130, 218, 156),
        ),
        (
            "02_altar_durga_calon_arang_fase1.png",
            "2. Altar Kuil Dewi Durga — Fase 1 (Kabut Amarah)",
            "Relung Arca Durga 4-lengan · Calon Arang + Perisai Ungu · 2 Pilar Segel · Bayangan Kabut",
            (204, 134, 246),
        ),
        (
            "03_bahula_kombo_pilar_wijayakusuma.png",
            "3. Mpu Bahula Kombo Pilar Barat & Wijaya Kusuma",
            "Kombo 3 tahap menebas Pilar Barat (HP bar live) tepat di sisi Bunga Wijaya Kusuma emas",
            (244, 206, 102),
        ),
        (
            "04_perisai_retak_sinar_penawar_emas.png",
            "4. Perisai Retak Emas (CELAH 25s!) & Meteor Penawar 3D",
            "Pil HUD emas [CELAH 25s!] · Lingkaran Penyalur berpijar · Sinar Emas Penawar 3D melesat",
            (252, 218, 92),
        ),
        (
            "05_fase2_hazard_circle_murid.png",
            "5. Fase 2 (Bisa Lipyakara) — HazardCircle 3D & Murid Teluh",
            "Telegraph lingkaran kabut 3D (! KABUT 1.1s) + Murid Teluh GLB 5 NLA · 0 objek 2D bocor",
            (238, 128, 224),
        ),
        (
            "06_fase3_murka_roh_zoomout.png",
            "6. Fase 3 (Murka Walu Nateng Girah) — Roh & Minimap Gua",
            "Atmosfer gua merah-ungu · Roh Penjaga GLB telegraph emas · Minimap Gua Gelap vs Posko Aman",
            (248, 124, 148),
        ),
    ]

    draw.text(
        (24, 102),
        "BUKTI TANGKAPAN IN-ENGINE GODOT 4.7.2 (16:9 UTUH · RTX 3050 · 0 ERROR · 180 FPS · MENU UTAMA 4 STAGE 3D TERHUBUNG)",
        fill=(240, 208, 138),
        font=f_sec,
    )

    cw, img_h, foot_h = 612, 344, 58
    ch = img_h + foot_h
    gap_x, gap_y = 18, 20
    top_y = 132

    for idx, (fn, title, sub, border_col) in enumerate(cards):
        col = idx % 3
        row = idx // 3
        x = 24 + col * (cw + gap_x)
        y = top_y + row * (ch + gap_y)
        p = SHOT_DIR / fn
        if p.exists():
            tile = fit_16_9(Image.open(p), cw, img_h)
            canvas.paste(tile, (x, y))
        draw.rectangle([x, y + img_h, x + cw, y + ch], fill=(27, 20, 34))
        draw.rectangle([x, y, x + cw, y + ch], outline=border_col, width=2)
        draw.text((x + 12, y + img_h + 8), title, fill=(252, 240, 208), font=f_lbl)
        draw.text((x + 12, y + img_h + 32), sub, fill=(210, 208, 222), font=f_tag)

    OUT_DOC.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(OUT_DOC, "PNG")
    canvas.save(OUT_ART, "PNG")
    print(f"SAVED_STAGE4_BOARD: {OUT_DOC}")
    print(f"SAVED_STAGE4_ART: {OUT_ART}")


if __name__ == "__main__":
    main()
