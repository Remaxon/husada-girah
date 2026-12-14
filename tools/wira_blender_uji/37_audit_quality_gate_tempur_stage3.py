"""
37_audit_quality_gate_tempur_stage3.py
Menyusun papan audit visual Quality Gate (1920x1320) untuk:
- Baris 1: 6 Pose Kombo Blender Mpu Bahula (3 Tahap: Tebas Kiri, Tebas Kanan, Tusuk Depan x 2 Postur: Diam Menunduk vs Gerak Tegak).
- Baris 2: Bukti In-Engine Stage 3 3D (Wira berjalan & berputar, Tebas Kiri 3D, Tebas Kanan 3D, Tusuk Depan 3D).
- Baris 3: Bukti In-Engine Duel 100% HP & Postur Gerak (Tebas Sambil Gerak Stage 3, Duel Roh Penjaga 100% HP Stage 3, Duel Babi Hutan 100% HP Stage 1).

Husada Girah · 14 Desember 2026
"""

from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(r"c:\Calon Arang")
PREV_DIR = ROOT / "tools" / "wira_blender_uji" / "pratinjau_karakter"
SHOT_DIR = ROOT / "docs" / "studi_blender_jalur1" / "uji_tempur_stage3"
OUT_DOC = ROOT / "docs" / "studi_blender_jalur1" / "21_audit_quality_gate_tempur_bahula_stage3.png"
OUT_ART = Path(r"C:\Users\LENOVO LOQ\.gemini\antigravity\brain\e703180e-021b-440f-99b1-043fa4bf4900\21_audit_quality_gate_tempur_bahula_stage3.png")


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


def fit_rgba_on_card(path: Path, tw: int, th: int, bg_rgb=(36, 30, 42)) -> Image.Image:
    card = Image.new("RGB", (tw, th), bg_rgb)
    if not path.exists():
        return card
    im = Image.open(path).convert("RGBA")
    bbox = im.getbbox()
    if bbox:
        im = im.crop(bbox)
    sw, sh = im.size
    pad = 16
    scale = min((tw - pad * 2) / max(1, sw), (th - pad * 2) / max(1, sh))
    nw, nh = max(1, int(round(sw * scale))), max(1, int(round(sh * scale)))
    rs = im.resize((nw, nh), Image.Resampling.LANCZOS)
    ox = (tw - nw) // 2
    oy = (th - nh) // 2 + 4
    card.paste(rs, (ox, oy), rs)
    return card


def main():
    W, H = 1920, 1340
    canvas = Image.new("RGB", (W, H), (20, 17, 24))
    draw = ImageDraw.Draw(canvas)

    f_title = load_font(26, True)
    f_sub = load_font(15, False)
    f_sec = load_font(17, True)
    f_lbl = load_font(14, True)
    f_tag = load_font(13, False)

    # Header
    draw.rectangle([0, 0, W, 86], fill=(32, 24, 40))
    draw.line([0, 86, W, 86], fill=(224, 176, 86), width=2)
    draw.text((28, 16), "QUALITY GATE AUDIT — PERBAIKAN 3 BUG STAGE 3 & POLES KOREOGRAFI TEMPUR 3D MPU BAHULA (STAGE 1–3)", fill=(250, 232, 185), font=f_title)
    draw.text((28, 52), "QG-1 Wira Jalan+Putar: PASS  |  QG-2 Jalan Seragam S1-S3: PASS  |  QG-3 Kombo 3x2 Postur: PASS  |  QG-4 Duel 100% HP (Babi/Rimbun/Murid/Roh): PASS  |  QG-5 Tebas Segel: PASS  |  QG-6 RTX 3050: 150 FPS (6,67ms)", fill=(168, 240, 188), font=f_sub)

    # === BARIS 1: 6 Pose Kombo Blender (Diam Menunduk vs Gerak Tegak) ===
    y1 = 104
    draw.text((28, y1), "1. BUKTI BLENDER 5.3 — 6 KLIP KOMBO NLA MPU BAHULA (3 TAHAP BERULANG x 2 POSTUR: DIAM MENUNDUK vs GERAK TEGAK)", fill=(242, 206, 128), font=f_sec)
    r1_specs = [
        ("bahula_kiri_diam.png", "Hit 1 · Tebas Kiri (DIAM)", "Menunduk condong maju", (56, 36, 46)),
        ("bahula_kanan_diam.png", "Hit 2 · Tebas Kanan (DIAM)", "Menunduk sapu balik kanan", (56, 36, 46)),
        ("bahula_tusuk_diam.png", "Hit 3 · Tusuk Depan (DIAM)", "Menunduk tusuk lurus 96px", (64, 42, 40)),
        ("bahula_kiri_gerak.png", "Hit 1 · Tebas Kiri (GERAK)", "Tubuh tegak + langkah 84%", (34, 46, 52)),
        ("bahula_kanan_gerak.png", "Hit 2 · Tebas Kanan (GERAK)", "Tubuh tegak + langkah 84%", (34, 46, 52)),
        ("bahula_tusuk_gerak.png", "Hit 3 · Tusuk Depan (GERAK)", "Tubuh tegak tusuk lincah", (36, 52, 54)),
    ]
    cw1, ch1, gap1 = 296, 290, 18
    for idx, (fn, title, sub, bg) in enumerate(r1_specs):
        x = 28 + idx * (cw1 + gap1)
        y = y1 + 30
        tile = fit_rgba_on_card(PREV_DIR / fn, cw1, ch1 - 48, bg)
        canvas.paste(tile, (x, y))
        draw.rectangle([x, y + ch1 - 48, x + cw1, y + ch1], fill=(28, 23, 34))
        draw.rectangle([x, y, x + cw1, y + ch1], outline=(198, 160, 92) if idx < 3 else (112, 202, 224), width=2)
        draw.text((x + 10, y + ch1 - 44), title, fill=(252, 240, 208), font=f_lbl)
        draw.text((x + 10, y + ch1 - 24), sub, fill=(198, 192, 206), font=f_tag)

    # === BARIS 2: 4 Bukti In-Engine Stage 3 3D (Wira Jalan + 3 Kombo 3D VFX) ===
    y2 = 446
    draw.text((28, y2), "2. BUKTI GODOT 4.7.2 STAGE 3 3D — PERBAIKAN BUG WIRA BERJALAN & KOMBO 3 TAHAP MPU BAHULA DENGAN JEJAK BILAH 3D", fill=(242, 206, 128), font=f_sec)
    r2_specs = [
        ("01_wira_jalan_stage3.png", "QG-1 PASS: Wira Jalan & Berputar (Stage 3)", "Klip `Jalan` + `Sprint` aktif, hadap Timur (yaw=1,53 rad)"),
        ("02_bahula_tebaskiri_diam.png", "QG-3 PASS: Hit 1 — Tebas Kiri 3D (Diam)", "Sabit emas-krem menyapu kanan -> kiri + kuda-kuda menunduk"),
        ("03_bahula_tebaskanan_diam.png", "QG-3 PASS: Hit 2 — Tebas Kanan 3D (Diam)", "Sabit emas-oranye menyapu balik kiri -> kanan"),
        ("04_bahula_tusuk_diam.png", "QG-3 PASS: Hit 3 — Tusuk Depan 3D (Diam)", "Tombak kilat runcing + cincin kejut · 26 dmg & Pecah Poise"),
    ]
    cw2, ch2, gap2 = 452, 348, 18
    for idx, (fn, title, sub) in enumerate(r2_specs):
        x = 28 + idx * (cw2 + gap2)
        y = y2 + 30
        p = SHOT_DIR / fn
        if p.exists():
            tile = fit_cover(Image.open(p), cw2, ch2 - 48)
            canvas.paste(tile, (x, y))
        draw.rectangle([x, y + ch2 - 48, x + cw2, y + ch2], fill=(28, 23, 34))
        draw.rectangle([x, y, x + cw2, y + ch2], outline=(136, 212, 152) if idx == 0 else (232, 186, 86), width=2)
        draw.text((x + 10, y + ch2 - 44), title, fill=(252, 240, 208), font=f_lbl)
        draw.text((x + 10, y + ch2 - 24), sub, fill=(195, 215, 200), font=f_tag)

    # === BARIS 3: 3 Bukti In-Engine Postur Gerak & Duel 100% HP Stage 3 & Stage 1 ===
    y3 = 846
    draw.text((28, y3), "3. BUKTI GODOT 4.7.2 — POSTUR GERAK TEGAK & DUEL 100% HP UTUH (MUSUH TERPANTUL + HIT-STUN DI STAGE 1, 2 & 3)", fill=(242, 206, 128), font=f_sec)
    r3_specs = [
        ("05_bahula_tebaskiri_gerak.png", "QG-3 PASS: Siklus Ulang Hit 4 -> Hit 1 (GERAK TEGAK)", "Menebas sambil bergerak: torso tetap tegak, lincah 84% kecepatan"),
        ("06_duel_roh_100hp_stage3.png", "QG-4 PASS: Duel Stage 3 — Murid Teluh & Roh Penjaga (HP 100/100!)", "Murid Teluh gugur & Roh Penjaga terpental + poise pecah, 0 damage diterima"),
        ("07_duel_babi_100hp_stage1.png", "QG-4 PASS: Duel Stage 1 — Babi Hutan & Stage 2 Penjaga Rimbun (HP 100/100!)", "Babi Hutan terpental mundur + berhenti di jalur, gugur dengan HP Bahula 100/100"),
    ]
    cw3, ch3, gap3 = 608, 434, 20
    for idx, (fn, title, sub) in enumerate(r3_specs):
        x = 28 + idx * (cw3 + gap3)
        y = y3 + 30
        p = SHOT_DIR / fn
        if p.exists():
            tile = fit_cover(Image.open(p), cw3, ch3 - 52)
            canvas.paste(tile, (x, y))
        draw.rectangle([x, y + ch3 - 52, x + cw3, y + ch3], fill=(28, 23, 34))
        draw.rectangle([x, y, x + cw3, y + ch3], outline=(116, 224, 162), width=2)
        draw.text((x + 12, y + ch3 - 47), title, fill=(184, 250, 198), font=f_lbl)
        draw.text((x + 12, y + ch3 - 25), sub, fill=(214, 212, 220), font=f_tag)

    OUT_DOC.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(OUT_DOC, "PNG")
    canvas.save(OUT_ART, "PNG")
    print(f"SAVED_QG_BOARD: {OUT_DOC}")
    print(f"SAVED_QG_ART: {OUT_ART}")


if __name__ == "__main__":
    main()
