from pathlib import Path
import shutil
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(r"c:\Calon Arang")
SHOTS = ROOT / "docs" / "studi_blender_jalur1" / "uji_stage3_3d"
OUT_DOC = ROOT / "docs" / "studi_blender_jalur1" / "19_audit_quality_gate_stage3_3d_desa_girah_gua.png"
OUT_ART = Path(r"C:\Users\LENOVO LOQ\.gemini\antigravity\brain\e703180e-021b-440f-99b1-043fa4bf4900\19_audit_quality_gate_stage3_3d_desa_girah_gua.png")

def load_font(size: int, bold: bool = False):
    candidates = [
        r"C:\Windows\Fonts\segoeuib.ttf" if bold else r"C:\Windows\Fonts\segoeui.ttf",
        r"C:\Windows\Fonts\arialbd.ttf" if bold else r"C:\Windows\Fonts\arial.ttf",
    ]
    for p in candidates:
        if Path(p).exists():
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()

PANELS = [
    ("BABAK 1 — Inti Desa Girah, Pendapa Ratna Manggali & Meja Alkimia", SHOTS / "01_inti_desa_ratna_alkimia.png", (236, 198, 108)),
    ("BABAK 2 — Pelataran Barat: Batu Segel 1 & Murid Teluh GLB (5 NLA)", SHOTS / "02_pelataran_barat_segel1_murid.png", (184, 126, 240)),
    ("BABAK 2 — Pelataran Timur: Batu Segel 3, Murid Teluh & Herbal Sakral", SHOTS / "03_pelataran_timur_segel3.png", (184, 126, 240)),
    ("BABAK 3 — Ngarai Tebing: Batu Segel 2 & Roh Penjaga (Telegraph Kuning 3D)", SHOTS / "04_ngarai_segel2_roh_telegraph.png", (248, 214, 72)),
    ("BABAK 3 — MULUT GUA KALA GANDAMAYU (Transisi ke Stage 4 di Dalam Gua!)", SHOTS / "05_mulut_gua_kala_gandamayu.png", (226, 104, 168)),
    ("TRANSISI 3 BABAK — Tembok Batu Pedepokan & Minimap Opsi B (96 FPS RTX 3050)", SHOTS / "06_zoomout_tembok_pedepokan_minimap.png", (108, 218, 152)),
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

draw.text((PAD, 16), "QUALITY GATE STAGE 3 3D (TAHAP 1) — INTI DESA GIRAH & MULUT GUA KALA GANDAMAYU", fill=(248, 238, 220), font=f_title)
draw.text((PAD, 50), "Denah Opsi B (Desa -> Pedepokan Batu -> Ngarai Mulut Gua S4) · 3 Segel [100->75->50->30%] · Roh Telegraph 3D · 96 FPS RTX 3050", fill=(202, 188, 216), font=f_sub)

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
print(f"SAVED_STAGE3_T1_QG: {OUT_DOC} ({W}x{H})")
