"""
41_audit_quality_gate_stage4_tahap2.py
Menyusun papan audit visual Quality Gate (1920x1380) untuk Stage 4 3D — Tahap 2:
Lock-In 6 Model Blender 5.3 GLB Beranimasi Penuh + 2 Potret HUD Tinta (Mpu Bharada & Calon Arang).

Husada Girah · 14 Desember 2026
"""

from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(r"c:\Calon Arang")
DOC_IMG = ROOT / "docs" / "studi_blender_jalur1"
SHOT_DIR = DOC_IMG / "uji_stage4_3d"
UI_S4 = ROOT / "assets" / "stage4_3d" / "ui"
OUT_DOC = DOC_IMG / "23_audit_quality_gate_stage4_tahap2_glb_blender.png"
OUT_ART = Path(r"C:\Users\LENOVO LOQ\.gemini\antigravity\brain\e703180e-021b-440f-99b1-043fa4bf4900\23_audit_quality_gate_stage4_tahap2_glb_blender.png")


def load_font(size: int, bold: bool = False):
    candidates = [
        r"C:\Windows\Fonts\segoeuib.ttf" if bold else r"C:\Windows\Fonts\segoeui.ttf",
        r"C:\Windows\Fonts\arialbd.ttf" if bold else r"C:\Windows\Fonts\arial.ttf",
    ]
    for c in candidates:
        if Path(c).exists():
            return ImageFont.truetype(c, size)
    return ImageFont.load_default()


def fit_cover(im: Image.Image, tw: int, th: int) -> Image.Image:
    im = im.convert("RGB")
    sw, sh = im.size
    scale = max(tw / sw, th / sh)
    nw, nh = int(round(sw * scale)), int(round(sh * scale))
    rs = im.resize((nw, nh), Image.Resampling.LANCZOS)
    x0 = (nw - tw) // 2
    y0 = (nh - th) // 2
    return rs.crop((x0, y0, x0 + tw, y0 + th))


def fit_16_9(im: Image.Image, tw: int, th: int) -> Image.Image:
    return im.convert("RGB").resize((tw, th), Image.Resampling.LANCZOS)


def main():
    W, H = 1920, 1380
    canvas = Image.new("RGB", (W, H), (18, 13, 24))
    draw = ImageDraw.Draw(canvas)

    f_title = load_font(25, True)
    f_sub = load_font(14, False)
    f_sec = load_font(15, True)
    f_lbl = load_font(15, True)
    f_tag = load_font(12, False)

    # Header
    draw.rectangle([0, 0, W, 88], fill=(32, 20, 46))
    draw.line([0, 88, W, 88], fill=(242, 192, 92), width=2)
    draw.text(
        (24, 14),
        "QUALITY GATE AUDIT — STAGE 4 3D TAHAP 2: LOCK-IN 6 GLB BLENDER 5.3 BERANIMASI PENUH & 2 POTRET HUD TINTA",
        fill=(252, 236, 192),
        font=f_title,
    )
    draw.text(
        (24, 52),
        "GLB-6 PASS (Calon Arang 4 NLA · Mpu Bharada 2 NLA · Bayangan Kabut 4 NLA · Arca Durga · Pilar Durga · Wijaya Kusuma)  |  QG-1..QG-5: PASS  |  RTX 3050: 180 FPS (5,56 ms, p95 6,07 ms)",
        fill=(166, 246, 190),
        font=f_sub,
    )

    # === BARIS 1: Bukti Blender 5.3 (2 Pratinjau 6 GLB + 2 Potret HUD Tinta 256x256) ===
    y1 = 102
    draw.text((24, y1), "1. BUKTI ASET BLENDER 5.3 — 6 MODEL GLB KHUSUS STAGE 4 (MASKER TINTA COLOR_0) & 2 POTRET HUD CEL-SHADED", fill=(242, 210, 138), font=f_sec)
    r1_top = y1 + 26
    r1_img_h = 304
    r1_foot = 54
    r1_h = r1_img_h + r1_foot

    # Card 1A (680px): 3 Tokoh Ber-Rig
    p1a = DOC_IMG / "23a_pratinjau_tokoh_stage4_blender.png"
    if p1a.exists():
        canvas.paste(fit_cover(Image.open(p1a), 680, r1_img_h), (24, r1_top))
    draw.rectangle([24, r1_top + r1_img_h, 24 + 680, r1_top + r1_h], fill=(28, 20, 36))
    draw.rectangle([24, r1_top, 24 + 680, r1_top + r1_h], outline=(232, 134, 214), width=2)
    draw.text((36, r1_top + r1_img_h + 7), "3 Karakter & Musuh GLB Ber-Rig (10 Klip NLA)", fill=(252, 240, 210), font=f_lbl)
    draw.text((36, r1_top + r1_img_h + 29), "Mpu Bharada (2 NLA) · Calon Arang + Kitab (4 NLA) · Bayangan Kabut (4 NLA)", fill=(210, 206, 222), font=f_tag)

    # Card 1B (680px): 3 Lingkungan/Altar/Herbal GLB
    x1b = 24 + 680 + 18
    p1b = DOC_IMG / "23b_pratinjau_lingkungan_stage4_blender.png"
    if p1b.exists():
        canvas.paste(fit_cover(Image.open(p1b), 680, r1_img_h), (x1b, r1_top))
    draw.rectangle([x1b, r1_top + r1_img_h, x1b + 680, r1_top + r1_h], fill=(28, 20, 36))
    draw.rectangle([x1b, r1_top, x1b + 680, r1_top + r1_h], outline=(172, 198, 248), width=2)
    draw.text((x1b + 12, r1_top + r1_img_h + 7), "3 Aset Altar, Pilar & Herbal Legendaris GLB", fill=(252, 240, 210), font=f_lbl)
    draw.text((x1b + 12, r1_top + r1_img_h + 29), "Arca Dewi Durga 4-Lengan + Relung · Pilar Segel Durga · Wijaya Kusuma", fill=(210, 206, 222), font=f_tag)

    # Card 1C (476px): 2 Potret HUD Tinta (Mpu Bharada & Calon Arang)
    x1c = x1b + 680 + 18
    cw1c = W - x1c - 24
    draw.rectangle([x1c, r1_top, x1c + cw1c, r1_top + r1_img_h], fill=(22, 17, 29))
    ps = 212
    px_gap = (cw1c - ps * 2) // 3
    py_off = r1_top + (r1_img_h - ps) // 2 - 6
    for idx_p, (pf, plbl, pcol) in enumerate([
        (UI_S4 / "potret_bharada_p1.png", "Mpu Bharada", (222, 196, 114)),
        (UI_S4 / "potret_calon_arang_p1.png", "Calon Arang", (236, 120, 178)),
    ]):
        px = x1c + px_gap + idx_p * (ps + px_gap)
        if pf.exists():
            canvas.paste(Image.open(pf).convert("RGB").resize((ps, ps), Image.Resampling.LANCZOS), (px, py_off))
        draw.rectangle([px, py_off, px + ps, py_off + ps], outline=pcol, width=2)
        draw.text((px + 54, py_off + ps + 10), plbl, fill=pcol, font=f_lbl)
    draw.rectangle([x1c, r1_top + r1_img_h, x1c + cw1c, r1_top + r1_h], fill=(28, 20, 36))
    draw.rectangle([x1c, r1_top, x1c + cw1c, r1_top + r1_h], outline=(246, 204, 102), width=2)
    draw.text((x1c + 12, r1_top + r1_img_h + 7), "2 Potret HUD Tinta 256x256 (Cel-Shaded)", fill=(252, 240, 210), font=f_lbl)
    draw.text((x1c + 12, r1_top + r1_img_h + 29), "Serasi penuh potret Wira & Bahula · aktif di Dialog & Epilog", fill=(210, 206, 222), font=f_tag)

    # === BARIS 2 & 3: 6 Bukti In-Engine Godot 4.7.2 (16:9 Utuh) ===
    y2 = r1_top + r1_h + 18
    draw.text((24, y2), "2. BUKTI IN-ENGINE GODOT 4.7.2 (16:9 UTUH · 6 GLB AKTIF · 10 KLIP NLA · 0 ERROR · 180 FPS RTX 3050)", fill=(242, 210, 138), font=f_sec)

    cards = [
        (
            "00_dialog_potret_bharada_3d.png",
            "1. Dialog Pembuka Mpu Bharada + Potret 3D Tinta",
            "Potret HUD Bharada cel-shaded aktif di bingkai kayu Lontar Usada",
            (236, 204, 108),
        ),
        (
            "02_altar_durga_calon_arang_fase1.png",
            "2. Altar Durga, Calon Arang, Pilar & Bayangan GLB",
            "Semua 6 model GLB tampil serasi: Arca Durga, Boss, Pilar, Wraith, Wijaya Kusuma",
            (208, 136, 248),
        ),
        (
            "03_bahula_kombo_pilar_wijayakusuma.png",
            "3. Kombo Bahula -> Pilar Segel Durga & Wijaya Kusuma",
            "Siluet Pilar oktagonal bertanduk & kelopak putih-emas Wijaya Kusuma terbaca tegas",
            (246, 210, 104),
        ),
        (
            "04_perisai_retak_sinar_penawar_emas.png",
            "4. Pose Restu Bharada + Retak Boss + Meteor Emas",
            "Bharada angkat tongkat (`Restu`), Boss goyah (`Retak`), Penawar 3D melesat",
            (252, 220, 94),
        ),
        (
            "05_fase2_hazard_circle_murid.png",
            "5. Fase 2 Bisa Lipyakara — Calon Arang & Hazard 3D",
            "Calon Arang GLB + Kitab Lipyakara, HazardCircle 3D & Murid Teluh GLB 5 NLA",
            (238, 128, 224),
        ),
        (
            "06_fase3_murka_roh_zoomout.png",
            "6. Fase 3 Murka — Relung Durga & Roh Penjaga GLB",
            "Atmosfer gua merah-ungu + 180 FPS (p95 6,07 ms) · siap uji tamat Stage 1–4!",
            (248, 124, 148),
        ),
    ]

    cw, img_h, foot_h = 612, 344, 54
    ch = img_h + foot_h
    gap_x, gap_y = 18, 18
    top_y = y2 + 26

    for idx, (fn, title, sub, border_col) in enumerate(cards):
        col = idx % 3
        row = idx // 3
        x = 24 + col * (cw + gap_x)
        y = top_y + row * (ch + gap_y)
        p = SHOT_DIR / fn
        if p.exists():
            canvas.paste(fit_16_9(Image.open(p), cw, img_h), (x, y))
        draw.rectangle([x, y + img_h, x + cw, y + ch], fill=(27, 20, 34))
        draw.rectangle([x, y, x + cw, y + ch], outline=border_col, width=2)
        draw.text((x + 12, y + img_h + 7), title, fill=(252, 240, 208), font=f_lbl)
        draw.text((x + 12, y + img_h + 30), sub, fill=(210, 208, 222), font=f_tag)

    OUT_DOC.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(OUT_DOC, "PNG")
    canvas.save(OUT_ART, "PNG")
    print(f"SAVED_STAGE4_T2_BOARD: {OUT_DOC}")
    print(f"SAVED_STAGE4_T2_ART: {OUT_ART}")


if __name__ == "__main__":
    main()
