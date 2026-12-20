from pathlib import Path
import shutil
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(r"c:\Calon Arang")
BEFORE = ROOT / "docs" / "studi_blender_jalur1" / "sebelum_perbaikan_sungai_s2"
AFTER = ROOT / "docs" / "studi_blender_jalur1" / "uji_stage2_3d"
OUT_DOC = ROOT / "docs" / "studi_blender_jalur1" / "18c_perbaikan_sungai_sendang_stage2.png"
OUT_ART = Path(r"C:\Users\LENOVO LOQ\.gemini\antigravity\brain\e703180e-021b-440f-99b1-043fa4bf4900\18c_perbaikan_sungai_sendang_stage2.png")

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
    ("SEBELUM — Sungai Datar Tanpa Tekstur + Jalan Menutup Air", BEFORE / "02_hutan_selatan_babi_ular_jembatan.png", (215, 130, 62)),
    ("SESUDAH — Shader Air Mengalir + Jembatan di Atas Arus + Muara Mulus", AFTER / "02_hutan_selatan_babi_ular_jembatan.png", (76, 198, 174)),
    ("SEBELUM — Sendang Berkabut Ungu Polos Tanpa Riak", BEFORE / "04_sendang_berkabut_murid_teluh_kecubung.png", (215, 130, 62)),
    ("SESUDAH — Sendang Berkabut Beriak + Buih Tepi Organik", AFTER / "04_sendang_berkabut_murid_teluh_kecubung.png", (175, 128, 240)),
    ("SEBELUM — Sendang Hulu Toska Polos Tanpa Kedalaman", BEFORE / "06_zoomout_pulau_sendang_minimap.png", (215, 130, 62)),
    ("SESUDAH — Sendang Hulu Beriak + Teratai + Tepi Lumut (118 FPS)", AFTER / "06_zoomout_pulau_sendang_minimap.png", (110, 212, 130)),
]

PW, PH = 780, 439
PAD = 18
HEAD = 84
CAP = 34
COLS, ROWS = 2, 3
W = PAD + COLS * (PW + PAD)
H = HEAD + ROWS * (PH + CAP + PAD) + PAD

img = Image.new("RGB", (W, H), (22, 19, 17))
draw = ImageDraw.Draw(img)
f_title = load_font(26, True)
f_sub = load_font(15, False)
f_cap = load_font(15, True)

draw.text((PAD, 16), "PERBAIKAN AIR SUNGAI & 2 SENDANG STAGE 2 3D + LAJU WABAH -50% SEMUA STAGE", fill=(246, 236, 212), font=f_title)
draw.text((PAD, 50), "Shader air_sendang_tinta.gdshader (2 lapis riak + buih pantai + muara mulus) · Wabah S1 0,081% · S2 0,20% · S3 0,29% · S4 0,375–0,45%/dtk", fill=(196, 188, 168), font=f_sub)

for idx, (label, path, border_col) in enumerate(PANELS):
    r = idx // COLS
    c = idx % COLS
    x0 = PAD + c * (PW + PAD)
    y0 = HEAD + r * (PH + CAP + PAD)
    draw.rounded_rectangle([x0 - 3, y0 - 3, x0 + PW + 3, y0 + CAP + PH + 3], radius=8, outline=border_col, width=2, fill=(32, 28, 25))
    draw.text((x0 + 10, y0 + 7), label, fill=border_col, font=f_cap)
    src = Image.open(path).convert("RGB").resize((PW, PH), Image.Resampling.LANCZOS)
    img.paste(src, (x0, y0 + CAP))

img.save(OUT_DOC, optimize=True)
shutil.copy2(OUT_DOC, OUT_ART)
print(f"SAVED_WATER_QG: {OUT_DOC} ({W}x{H})")
