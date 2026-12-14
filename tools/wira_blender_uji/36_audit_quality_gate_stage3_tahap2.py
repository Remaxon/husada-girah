from pathlib import Path
import shutil
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(r"c:\Calon Arang")
BEFORE = ROOT / "docs" / "studi_blender_jalur1" / "sebelum_stage3_tahap2"
AFTER = ROOT / "docs" / "studi_blender_jalur1" / "uji_stage3_3d"
OUT_DOC = ROOT / "docs" / "studi_blender_jalur1" / "20_audit_quality_gate_stage3_tahap2_glb_blender.png"
OUT_ART = Path(r"C:\Users\LENOVO LOQ\.gemini\antigravity\brain\e703180e-021b-440f-99b1-043fa4bf4900\20_audit_quality_gate_stage3_tahap2_glb_blender.png")

def load_font(size: int, bold: bool = False):
    candidates = [
        r"C:\Windows\Fonts\segoeuib.ttf" if bold else r"C:\Windows\Fonts\segoeui.ttf",
        r"C:\Windows\Fonts\arialbd.ttf" if bold else r"C:\Windows\Fonts\arial.ttf",
    ]
    for p in candidates:
        if Path(p).exists():
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()

def build_board(fps_text: str):
    PANELS = [
        ("SEBELUM — Blokout Ratna Manggali & Pohon Stage 1", BEFORE / "01_inti_desa_ratna_alkimia.png", (215, 134, 68)),
        ("SESUDAH — GLB Ratna Manggali (2 NLA) & Pohon Kamboja Senja", AFTER / "01_inti_desa_ratna_alkimia.png", (240, 204, 112)),
        ("SEBELUM — Blokout Roh Penjaga & Batu Segel Polos", BEFORE / "04_ngarai_segel2_roh_telegraph.png", (215, 134, 68)),
        ("SESUDAH — GLB Roh Penjaga (5 NLA) & Batu Segel Candi Berukir", AFTER / "04_ngarai_segel2_roh_telegraph.png", (250, 218, 78)),
        ("SESUDAH — GLB Mulut Gua Kala & Tebing Vulkanik Pahatan", AFTER / "05_mulut_gua_kala_gandamayu.png", (226, 108, 174)),
        (f"SESUDAH — Animasi Tumbang Roh Penjaga + HUD Segel Kiri Atas ({fps_text})", AFTER / "07_roh_lipyakara_tumbang_glb.png", (108, 222, 152)),
    ]

    PW, PH = 780, 439
    PAD = 18
    HEAD = 86
    CAP = 34
    COLS, ROWS = 2, 3
    W = PAD + COLS * (PW + PAD)
    H = HEAD + ROWS * (PH + CAP + PAD) + PAD

    img = Image.new("RGB", (W, H), (20, 16, 24))
    draw = ImageDraw.Draw(img)
    f_title = load_font(25, True)
    f_sub = load_font(15, False)
    f_cap = load_font(15, True)

    draw.text((PAD, 16), "QUALITY GATE STAGE 3 3D (TAHAP 2) — LOCK-IN 6 GLB BLENDER BERANIMASI", fill=(248, 238, 220), font=f_title)
    draw.text((PAD, 50), f"Roh Penjaga (5 NLA) · Ratna Manggali (2 NLA) · Batu Segel · Mulut Gua Kala · Tebing Vulkanik · Pohon Kamboja · {fps_text}", fill=(202, 188, 216), font=f_sub)

    for idx, (label, path, border_col) in enumerate(PANELS):
        r = idx // COLS
        c = idx % COLS
        x0 = PAD + c * (PW + PAD)
        y0 = HEAD + r * (PH + CAP + PAD)
        draw.rounded_rectangle([x0 - 3, y0 - 3, x0 + PW + 3, y0 + CAP + PH + 3], radius=8, outline=border_col, width=2, fill=(30, 24, 36))
        draw.text((x0 + 10, y0 + 7), label, fill=border_col, font=f_cap)
        src = Image.open(path).convert("RGB").resize((PW, PH), Image.Resampling.LANCZOS)
        img.paste(src, (x0, y0 + CAP))

    img.save(OUT_DOC, optimize=True)
    shutil.copy2(OUT_DOC, OUT_ART)
    print(f"SAVED_STAGE3_T2_QG: {OUT_DOC} ({W}x{H})")

if __name__ == "__main__":
    import sys
    fps_arg = sys.argv[1] if len(sys.argv) > 1 else "RTX 3050"
    build_board(fps_arg)
