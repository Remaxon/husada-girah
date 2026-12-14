"""Poles gambar tangkapan 3D Dukuh Wates menjadi latar Menu Utama Husada Girah (1280x720)."""
from pathlib import Path
from PIL import Image, ImageEnhance, ImageFilter
import math

ROOT = Path(r"c:\Calon Arang")
RAW_PATH = ROOT / "assets" / "stage1_3d" / "ui" / "latar_menu_utama_mentah.png"
OUT_PATH = ROOT / "assets" / "stage1_3d" / "ui" / "latar_menu_utama.png"


def main() -> None:
    base = Image.open(RAW_PATH).convert("RGBA")
    w, h = base.size

    # Sedikit hangat & kontras sinematik pada latar 3D
    rgb = base.convert("RGB")
    rgb = ImageEnhance.Contrast(rgb).enhance(1.06)
    rgb = ImageEnhance.Color(rgb).enhance(1.05)
    base = rgb.convert("RGBA")

    # Buat lapisan vinyet gelap hangat (kuat di sisi kiri untuk panel Menu, lega di kanan untuk Wira & Bahula!)
    overlay = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = overlay.load()
    for y in range(h):
        ny = y / float(h - 1)
        edge_y = max(0.0, (0.14 - ny) / 0.14) ** 1.6 + max(0.0, (ny - 0.84) / 0.16) ** 1.7
        for x in range(w):
            nx = x / float(w - 1)
            # Sisi kiri (0.0 .. 0.56) gelap lembut, sisi kanan (0.56 .. 1.0) terang terbuka
            left_fade = max(0.0, min(1.0, (0.56 - nx) / 0.56)) ** 1.45
            right_rim = max(0.0, (nx - 0.90) / 0.10) ** 1.8 * 0.35
            dark_a = min(0.84, left_fade * 0.78 + edge_y * 0.32 + right_rim)

            # Aksen cahaya sore keemasan halus dari kanan atas
            dx = (nx - 0.88) / 0.48
            dy = (ny - 0.10) / 0.55
            glow = max(0.0, 1.0 - math.sqrt(dx * dx + dy * dy)) ** 2.2 * 0.16

            if glow > 0.01 and dark_a < 0.25:
                r = int(255)
                g = int(214)
                b = int(136)
                a = int(glow * 255)
            else:
                r, g, b = 19, 13, 10
                a = int(dark_a * 255)
            px[x, y] = (r, g, b, a)

    overlay = overlay.filter(ImageFilter.GaussianBlur(radius=3.0))
    out = Image.alpha_composite(base, overlay).convert("RGB")
    out.save(OUT_PATH, optimize=True)
    if RAW_PATH.exists():
        RAW_PATH.unlink()
    print(f"SAVED_MENU_BG: {OUT_PATH} ({w}x{h})")


if __name__ == "__main__":
    main()
