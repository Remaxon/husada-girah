"""
14_buat_tekstur_lukis_ravenswatch.py (Rev 3 — Poles Kaya Sapuan Gouache & Tinta ala Ravenswatch)
Membuat 10 tekstur seamless/lukis tangan (512×512 PNG) dengan sapuan kuas gouache berlapis,
variasi hangat-sejuk (warm sunlit vs cool moss/earth), batu pipih & rumpun rumput berbayang,
tetap tenang (low-noise) agar tokoh, musuh & herbal menonjol tajam:

  1. tex_tanah_desa.png        — Padang rumput sore Dukuh Wates hangat + klaster rumput & semanggi
  2. tex_tanah_hutan.png       — Lantai hutan Girah berlumut + serasah daun bambu & ranting halus
  3. tex_jalan_desa.png        — Jalan tanah padat desa + batu pipih berbayang halus & sapuan debu
  4. tex_jalan_hutan.png       — Setapak tanah hutan hangat-gelap + batu & serasah tepi
  5. tex_sungai_air.png        — Arus sungai biru-toska berlapis + kilau riak periodik mulus
  6. tex_dinding_gedek.png     — Anyaman bilik bambu (gedek) bertekstur kuas hangat
  7. tex_atap_ijuk_genteng.png — Sirap/genteng limasan terakota berundak + sorot hangat & lumut
  8. tex_kayu_ukir.png         — Papan kayu jati gelap berurat periodik + bevel & mata kayu
  9. tex_batu_candi.png        — Batu andesit candi Jawa berbevel tegas + patina lumut
 10. tex_daun_kanopi.png       — Klaster daun gouache berlapis gelap-tengah-emas matahari sore

Husada Girah · 13 Desember 2026
"""

import math
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT_DIR = Path(r"c:\Calon Arang\assets\stage1_3d\tekstur")
OUT_DIR.mkdir(parents=True, exist_ok=True)
SZ = 512


def hex_rgb(h: str):
    h = h.lstrip("#")
    return tuple(int(h[i : i + 2], 16) for i in (0, 2, 4))


def draw_wrapped(draw: ImageDraw.ImageDraw, fn, *args, **kwargs):
    for ox in (-SZ, 0, SZ):
        for oy in (-SZ, 0, SZ):
            fn(draw, ox, oy, *args, **kwargs)


def tile_blur(im: Image.Image, radius: float) -> Image.Image:
    tiled = Image.new("RGB", (SZ * 3, SZ * 3))
    for tx in range(3):
        for ty in range(3):
            tiled.paste(im, (tx * SZ, ty * SZ))
    tiled = tiled.filter(ImageFilter.GaussianBlur(radius=radius))
    return tiled.crop((SZ, SZ, SZ * 2, SZ * 2))


def angled_dab_pts(cx: float, cy: float, rx: float, ry: float, ang: float, n: int = 10):
    ca, sa = math.cos(ang), math.sin(ang)
    pts = []
    for i in range(n):
        t = (i / n) * math.tau
        lx = math.cos(t) * rx
        ly = math.sin(t) * ry
        pts.append((cx + lx * ca - ly * sa, cy + lx * sa + ly * ca))
    return pts


def make_gouache_base(
    base_hex: str,
    patch_colors: list,
    n_patches: int,
    seed: int,
    rx_range=(42, 118),
    ry_range=(18, 52),
    angle_range=(-0.65, 0.65),
    blur=6.5,
    alpha_range=(44, 96),
    crisp_layer=True,
):
    """Alas gouache 3 lapis: bidang lebar halus -> sapuan miring tegas -> aksen kuas datar Ravenswatch."""
    rng = np.random.default_rng(seed)
    im = Image.new("RGB", (SZ, SZ), hex_rgb(base_hex))
    d = ImageDraw.Draw(im, "RGBA")
    for _ in range(n_patches):
        cx = float(rng.uniform(0, SZ))
        cy = float(rng.uniform(0, SZ))
        rx = float(rng.uniform(rx_range[0], rx_range[1]))
        ry = float(rng.uniform(ry_range[0], ry_range[1]))
        ang = float(rng.uniform(angle_range[0], angle_range[1]))
        col = hex_rgb(patch_colors[int(rng.integers(0, len(patch_colors)))])
        alpha = int(rng.integers(alpha_range[0], alpha_range[1]))
        base_pts = angled_dab_pts(cx, cy, rx, ry, ang, n=12)

        def _poly(dr, ox, oy, pts=base_pts, c=col + (alpha,)):
            dr.polygon([(px + ox, py + oy) for px, py in pts], fill=c)

        draw_wrapped(d, _poly)

    if blur > 0.2:
        im = tile_blur(im, blur)

    if crisp_layer:
        # Sapuan kuas gouache lebar yang tetap terasa goresannya (signature brushwork Ravenswatch!)
        d2 = ImageDraw.Draw(im, "RGBA")
        for _ in range(max(24, n_patches // 2)):
            cx = float(rng.uniform(0, SZ))
            cy = float(rng.uniform(0, SZ))
            rx = float(rng.uniform(rx_range[0] * 0.48, rx_range[1] * 0.68))
            ry = float(rng.uniform(ry_range[0] * 0.36, ry_range[1] * 0.56))
            ang = float(rng.uniform(angle_range[0], angle_range[1]))
            col = hex_rgb(patch_colors[int(rng.integers(0, len(patch_colors)))])
            alpha = int(rng.integers(34, 68))
            base_pts = angled_dab_pts(cx, cy, rx, ry, ang, n=9)

            def _poly2(dr, ox, oy, pts=base_pts, c=col + (alpha,)):
                dr.polygon([(px + ox, py + oy) for px, py in pts], fill=c)

            draw_wrapped(d2, _poly2)

        im = tile_blur(im, 1.0)
    return im


def add_rich_grass_tufts(
    im: Image.Image,
    shadow_hex: str,
    mid_hex: str,
    tip_hex: str,
    count: int,
    seed: int,
    blade_len=(11, 23),
    alpha=168,
):
    rng = np.random.default_rng(seed)
    d = ImageDraw.Draw(im, "RGBA")
    for _ in range(count):
        bx = float(rng.uniform(0, SZ))
        by = float(rng.uniform(0, SZ))
        # Bayangan pangkal oval lembut
        sh_c = hex_rgb(shadow_hex) + (int(alpha * 0.52),)

        def _sh(dr, ox, oy, x=bx, y=by, c=sh_c):
            dr.ellipse([(x + ox - 12, y + oy - 3), (x + ox + 12, y + oy + 6)], fill=c)

        draw_wrapped(d, _sh)
        n_blades = int(rng.integers(4, 7))
        for b in range(n_blades):
            ang = math.radians(-136 + b * (92.0 / max(1, n_blades - 1)) + float(rng.uniform(-7, 7)))
            ln = float(rng.uniform(blade_len[0], blade_len[1]))
            mx = bx + math.cos(ang) * (ln * 0.55)
            my = by + math.sin(ang) * (ln * 0.55)
            x2 = bx + math.cos(ang + (0.14 if ang > -1.57 else -0.14)) * ln
            y2 = by + math.sin(ang + (0.14 if ang > -1.57 else -0.14)) * ln
            col = hex_rgb(tip_hex if b in (n_blades // 2, n_blades // 2 - 1) else mid_hex) + (alpha,)
            w = 3 if b == n_blades // 2 else 2

            def _ln(dr, ox, oy, x1=bx, y1=by, mx=mx, my=my, x2=x2, y2=y2, c=col, w=w):
                dr.line([(x1 + ox, y1 + oy), (mx + ox, my + oy), (x2 + ox, y2 + oy)], fill=c, width=w, joint="curve")

            draw_wrapped(d, _ln)
    return im


def add_painted_pebbles(im: Image.Image, shadow_hex: str, stone_colors: list, hi_hex: str, count: int, seed: int, r_range=(5, 13)):
    rng = np.random.default_rng(seed)
    d = ImageDraw.Draw(im, "RGBA")
    for _ in range(count):
        cx = float(rng.uniform(0, SZ))
        cy = float(rng.uniform(0, SZ))
        rx = float(rng.uniform(r_range[0], r_range[1]))
        ry = float(rng.uniform(rx * 0.55, rx * 0.85))
        ang = float(rng.uniform(-0.6, 0.6))
        col = hex_rgb(stone_colors[int(rng.integers(0, len(stone_colors)))]) + (165,)
        sh_pts = angled_dab_pts(cx + 2.0, cy + 2.5, rx * 1.08, ry * 1.05, ang, n=8)
        st_pts = angled_dab_pts(cx, cy, rx, ry, ang, n=8)
        hi_pts = angled_dab_pts(cx - rx * 0.2, cy - ry * 0.25, rx * 0.45, ry * 0.35, ang, n=6)

        def _st(dr, ox, oy, shp=sh_pts, stp=st_pts, hip=hi_pts, c=col):
            dr.polygon([(px + ox, py + oy) for px, py in shp], fill=hex_rgb(shadow_hex) + (110,))
            dr.polygon([(px + ox, py + oy) for px, py in stp], fill=c)
            dr.polygon([(px + ox, py + oy) for px, py in hip], fill=hex_rgb(hi_hex) + (95,))

        draw_wrapped(d, _st)
    return im


def build_tanah_desa():
    # Padang rumput sore Dukuh Wates — sapuan kuas emas-zaitun-lumut hangat + klaster rumput & bunga liar mungil!
    im = make_gouache_base(
        "#7D874B",
        ["#949E59", "#6B763F", "#8A8D4C", "#626E3C", "#9CA25E", "#8B814D"],
        n_patches=72,
        seed=101,
        rx_range=(42, 118),
        ry_range=(18, 52),
        blur=6.5,
    )
    im = add_rich_grass_tufts(im, "#485428", "#5E6B35", "#B3BC70", count=68, seed=102, blade_len=(11, 21), alpha=158)
    # Bintik bunga rumput krem-kuning sangat halus (ciri padang desa hidup tanpa ramai!)
    rng = np.random.default_rng(105)
    d = ImageDraw.Draw(im, "RGBA")
    for _ in range(18):
        fx, fy = float(rng.uniform(0, SZ)), float(rng.uniform(0, SZ))
        col = hex_rgb("#ECE0A8" if rng.random() < 0.7 else "#DFC27C") + (135,)

        def _fl(dr, ox, oy, x=fx, y=fy, c=col):
            dr.ellipse([(x + ox - 3, y + oy - 3), (x + ox + 3, y + oy + 3)], fill=c)

        draw_wrapped(d, _fl)
    im.save(OUT_DIR / "tex_tanah_desa.png")


def build_tanah_hutan():
    # Lantai Hutan Girah — lumut zamrud Dark Folklore + bantalan lumut + serasah bambu & ranting halus!
    im = make_gouache_base(
        "#4E6941",
        ["#3F5934", "#5F7C4D", "#44603E", "#5A6C44", "#374F2F", "#536E4A"],
        n_patches=76,
        seed=201,
        rx_range=(40, 112),
        ry_range=(18, 50),
        blur=6.8,
    )
    im = add_rich_grass_tufts(im, "#273A1F", "#3B542E", "#7C9B60", count=64, seed=202, blade_len=(12, 23), alpha=160)
    # Serasah daun bambu kering & ranting mungil khas lantai hutan Jawa
    rng = np.random.default_rng(203)
    d = ImageDraw.Draw(im, "RGBA")
    for _ in range(44):
        cx, cy = float(rng.uniform(0, SZ)), float(rng.uniform(0, SZ))
        ang = float(rng.uniform(0, math.pi))
        pts = angled_dab_pts(cx, cy, float(rng.uniform(8, 16)), float(rng.uniform(2.5, 4.2)), ang, n=6)
        col = hex_rgb("#7A704B" if rng.random() < 0.65 else "#93865A") + (132,)

        def _lf(dr, ox, oy, pts=pts, c=col):
            dr.polygon([(px + ox, py + oy) for px, py in pts], fill=c)

        draw_wrapped(d, _lf)
    im = add_painted_pebbles(im, "#2A3824", ["#626B55", "#565E4B"], "#8B937C", count=14, seed=208, r_range=(5, 11))
    im.save(OUT_DIR / "tex_tanah_hutan.png")


def build_jalan_desa():
    # Jalan tanah padat sore hangat — nilai terang-sedang tenang (Y' ~0.66) + batu pipih berbayang ala Ravenswatch!
    im = make_gouache_base(
        "#C5A574",
        ["#D4B684", "#B39262", "#CEAD7B", "#A78658", "#DCBF8E"],
        n_patches=64,
        seed=301,
        rx_range=(50, 130),
        ry_range=(22, 54),
        blur=7.5,
        alpha_range=(36, 76),
    )
    im = add_painted_pebbles(im, "#7C603D", ["#A8895F", "#B89A6F", "#9E825B"], "#E6CDA0", count=28, seed=304, r_range=(5, 12))
    im.save(OUT_DIR / "tex_jalan_desa.png")


def build_jalan_hutan():
    # Jalan setapak hutan — tanah hangat-teduh + batu pipih berlumut tipis & ranting tepi
    im = make_gouache_base(
        "#947F5B",
        ["#A58F6A", "#826E4D", "#776548", "#A38E6B", "#736044"],
        n_patches=68,
        seed=401,
        rx_range=(46, 122),
        ry_range=(20, 52),
        blur=7.2,
        alpha_range=(40, 82),
    )
    im = add_painted_pebbles(im, "#544530", ["#7F7056", "#8E7E62", "#6E654F"], "#B8A582", count=30, seed=405, r_range=(5, 13))
    im.save(OUT_DIR / "tex_jalan_hutan.png")


def build_sungai_air():
    # Sungai lukis tangan periodik — arus biru-toska cerah Ravenswatch mengalir mulus sepanjang Y!
    im = make_gouache_base(
        "#387A8B",
        ["#2B6777", "#478E9F", "#327080", "#55A0AF", "#245B6B"],
        n_patches=60,
        seed=501,
        rx_range=(22, 54),
        ry_range=(68, 150),
        angle_range=(-0.12, 0.12),
        blur=8.5,
    )
    rng = np.random.default_rng(502)
    d = ImageDraw.Draw(im, "RGBA")
    for _ in range(30):
        x0 = float(rng.uniform(0, SZ))
        y0 = float(rng.uniform(0, SZ))
        ln = float(rng.uniform(95, 195))
        w = int(rng.integers(9, 18))
        col = hex_rgb("#68B5C2" if rng.random() < 0.56 else "#225564") + (76,)
        pts = [(x0 + math.sin(k * 0.55) * 9.0, y0 + k * (ln / 12.0)) for k in range(13)]

        def _band(dr, ox, oy, pts=pts, c=col, w=w):
            dr.line([(px + ox, py + oy) for px, py in pts], fill=c, width=w, joint="curve")

        draw_wrapped(d, _band)

    for _ in range(42):
        x0 = float(rng.uniform(0, SZ))
        y0 = float(rng.uniform(0, SZ))
        ln = float(rng.uniform(52, 118))
        w = int(rng.integers(3, 6))
        col = hex_rgb("#C0F0F5" if rng.random() < 0.65 else "#8BD4DE") + (182,)
        amp = float(rng.uniform(3.5, 8.0))
        pts = [(x0 + math.sin(k * 0.62) * amp, y0 + k * (ln / 10.0)) for k in range(11)]

        def _glint(dr, ox, oy, pts=pts, c=col, w=w):
            dr.line([(px + ox, py + oy) for px, py in pts], fill=c, width=w, joint="curve")

        draw_wrapped(d, _glint)

    im = tile_blur(im, 0.55)
    im.save(OUT_DIR / "tex_sungai_air.png")


def build_dinding_gedek():
    # Anyaman bilik bambu (gedek) Jawa — sel 64px dengan bayangan sela lebih tajam & sapuan hangat
    im = make_gouache_base(
        "#DFC38F",
        ["#ECD4A4", "#CEAD79", "#C4A26D", "#E6CA96"],
        n_patches=44,
        seed=601,
        rx_range=(44, 110),
        ry_range=(30, 75),
        blur=7.5,
    )
    d = ImageDraw.Draw(im, "RGBA")
    cell = 64
    ink = hex_rgb("#654929") + (148,)
    sub_ink = hex_rgb("#89683E") + (96,)
    hi = hex_rgb("#F7E6BF") + (102,)
    sh = hex_rgb("#B5915B") + (104,)

    for y in range(0, SZ, cell):
        for x in range(0, SZ, cell):
            parity = ((x // cell) + (y // cell)) % 2
            if parity == 0:
                d.rectangle([(x + 2, y + 4), (x + cell - 2, y + cell - 4)], fill=hi)
                d.line([(x, y + cell // 2), (x + cell, y + cell // 2)], fill=sub_ink, width=2)
                d.line([(x, y + 3), (x + cell, y + 3)], fill=ink, width=3)
                d.line([(x, y + cell - 3), (x + cell, y + cell - 3)], fill=ink, width=3)
                d.rectangle([(x + 2, y + 5), (x + 12, y + cell - 5)], fill=hex_rgb("#86653C") + (82,))
                d.rectangle([(x + cell - 12, y + 5), (x + cell - 2, y + cell - 5)], fill=hex_rgb("#86653C") + (82,))
            else:
                d.rectangle([(x + 4, y + 2), (x + cell - 4, y + cell - 2)], fill=sh)
                d.line([(x + cell // 2, y), (x + cell // 2, y + cell)], fill=sub_ink, width=2)
                d.line([(x + 3, y), (x + 3, y + cell)], fill=ink, width=3)
                d.line([(x + cell - 3, y), (x + cell - 3, y + cell)], fill=ink, width=3)
                d.rectangle([(x + 5, y + 2), (x + cell - 5, y + 12)], fill=hex_rgb("#765833") + (86,))
                d.rectangle([(x + 5, y + cell - 12), (x + cell - 5, y + cell - 2)], fill=hex_rgb("#765833") + (86,))

    rng = np.random.default_rng(602)
    for _ in range(30):
        cx, cy = float(rng.uniform(0, SZ)), float(rng.uniform(0, SZ))
        pts = angled_dab_pts(cx, cy, float(rng.uniform(28, 65)), float(rng.uniform(18, 42)), float(rng.uniform(-0.5, 0.5)), n=10)
        col = hex_rgb("#967546" if rng.random() < 0.55 else "#F5E3B8") + (38,)

        def _w(dr, ox, oy, pts=pts, c=col):
            dr.polygon([(px + ox, py + oy) for px, py in pts], fill=c)

        draw_wrapped(d, _w)
    im.save(OUT_DIR / "tex_dinding_gedek.png")


def build_atap_ijuk_genteng():
    # Atap sirap/genteng Jawa bergaya Ravenswatch: 8×8 keping seamless + sorot emas & lumut halus
    im = make_gouache_base(
        "#C57230",
        ["#D8873E", "#AE5B21", "#BE6928", "#9B4D1A", "#DF934A"],
        n_patches=50,
        seed=701,
        rx_range=(40, 100),
        ry_range=(24, 58),
        blur=6.5,
    )
    d = ImageDraw.Draw(im, "RGBA")
    rng = np.random.default_rng(702)
    row_h = 64
    tile_w = 64
    palette = ["#D68238", "#BE6B29", "#DE8E44", "#AD5B21", "#CB7530", "#9E501C"]
    ink_dark = hex_rgb("#421C09") + (215,)
    ink_mid = hex_rgb("#652F12") + (160,)
    hi_edge = hex_rgb("#F4B870") + (142,)

    for row_i in range(SZ // row_h):
        y = row_i * row_h
        off_x = (row_i % 2) * (tile_w // 2)
        for col_i in range(SZ // tile_w):
            tx = (col_i * tile_w + off_x) % SZ
            fill_c = hex_rgb(palette[int(rng.integers(0, len(palette)))]) + (172,)
            jitter_h = int(rng.integers(-3, 4))
            has_moss = (rng.random() < 0.18)

            def _shingle(dr, ox, oy, x=tx, y=y, jh=jitter_h, fc=fill_c, moss=has_moss):
                x0, y0 = x + ox, y + oy
                x1, y1 = x0 + tile_w, y0 + row_h + jh
                pts = [
                    (x0 + 2, y0 + 2),
                    (x1 - 2, y0 + 2),
                    (x1 - 3, y1 - 7),
                    (x0 + tile_w * 0.5, y1 - 2),
                    (x0 + 3, y1 - 7),
                ]
                dr.polygon(pts, fill=fc)
                dr.line([(x0 + 6, y0 + 6), (x1 - 7, y0 + 6)], fill=hi_edge, width=4)
                dr.line([(x0 + 1, y0 + 2), (x0 + 1, y1 - 5)], fill=ink_mid, width=3)
                dr.line([(x0 + 2, y1 - 6), (x0 + tile_w * 0.5, y1 - 1), (x1 - 2, y1 - 6)], fill=ink_dark, width=5)
                if moss:
                    dr.ellipse([(x0 + 10, y0 + 8), (x0 + 36, y0 + 25)], fill=hex_rgb("#5F7639") + (108,))

            draw_wrapped(d, _shingle)

    im.save(OUT_DIR / "tex_atap_ijuk_genteng.png")


def build_kayu_ukir():
    arr = np.zeros((SZ, SZ, 3), dtype=np.float32)
    ys = np.linspace(0, math.tau, SZ, endpoint=False)[:, None]
    xs = np.linspace(0, math.tau, SZ, endpoint=False)[None, :]

    grain = (
        0.45 * np.sin(xs * 14.0 + 1.8 * np.sin(ys * 1.0 + xs * 2.0))
        + 0.30 * np.sin(xs * 28.0 + 1.1 * np.sin(ys * 2.0 - xs * 3.0))
        + 0.25 * np.cos(ys * 1.0 + 0.6 * np.sin(xs * 8.0))
    )
    grain = (grain + 1.0) * 0.5

    c_dark = np.array(hex_rgb("#452813"), dtype=np.float32)
    c_mid = np.array(hex_rgb("#724826"), dtype=np.float32)
    c_hi = np.array(hex_rgb("#946238"), dtype=np.float32)

    for c in range(3):
        arr[:, :, c] = np.where(
            grain < 0.55,
            c_dark[c] + (c_mid[c] - c_dark[c]) * (grain / 0.55),
            c_mid[c] + (c_hi[c] - c_mid[c]) * ((grain - 0.55) / 0.45),
        )
    im = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGB")

    d = ImageDraw.Draw(im, "RGBA")
    plank_w = 128
    for p_i in range(SZ // plank_w):
        x0 = p_i * plank_w
        tint = [-11, 7, -6, 10][p_i]
        col = (255, 224, 180, abs(tint) * 3) if tint > 0 else (32, 16, 7, abs(tint) * 4)
        d.rectangle([(x0 + 3, 0), (x0 + plank_w - 3, SZ)], fill=col)
        d.line([(x0 + 1, 0), (x0 + 1, SZ)], fill=hex_rgb("#281509") + (205,), width=4)
        d.line([(x0 + 5, 0), (x0 + 5, SZ)], fill=hex_rgb("#AA7648") + (108,), width=3)

    rng = np.random.default_rng(803)
    for _ in range(10):
        kx = float(rng.uniform(0, SZ))
        ky = float(rng.uniform(0, SZ))

        def _knot(dr, ox, oy, x=kx, y=ky):
            dr.ellipse([(x + ox - 8, y + oy - 18), (x + ox + 8, y + oy + 18)], outline=hex_rgb("#311A0B") + (132,), width=3)

        draw_wrapped(d, _knot)
    im = tile_blur(im, 0.7)
    im.save(OUT_DIR / "tex_kayu_ukir.png")


def build_batu_candi():
    im = make_gouache_base(
        "#8A877C",
        ["#9D998D", "#77746A", "#838476", "#6A7260", "#A6A294"],
        n_patches=48,
        seed=901,
        rx_range=(36, 92),
        ry_range=(22, 54),
        blur=7.0,
    )
    d = ImageDraw.Draw(im, "RGBA")
    rng = np.random.default_rng(902)
    row_h = 64
    row_patterns = [
        [128, 112, 144, 128],
        [96, 144, 128, 144],
        [144, 112, 128, 128],
        [112, 128, 144, 128],
    ]
    stone_cols = ["#9C988B", "#858277", "#79776D", "#949083", "#8E8A7E"]

    for r_i in range(SZ // row_h):
        y = r_i * row_h
        widths = row_patterns[r_i % len(row_patterns)]
        x = ((r_i % 2) * 56) % SZ
        for bw in widths:
            fc = hex_rgb(stone_cols[int(rng.integers(0, len(stone_cols)))]) + (152,)
            moss = rng.random() < 0.35

            def _blk(dr, ox, oy, x=x, y=y, bw=bw, fc=fc, moss=moss):
                x0, y0 = x + ox, y + oy
                x1, y1 = x0 + bw, y0 + row_h
                dr.rectangle([(x0 + 3, y0 + 3), (x1 - 3, y1 - 3)], fill=fc)
                dr.line([(x0 + 5, y0 + 5), (x1 - 6, y0 + 5)], fill=hex_rgb("#C4BFB0") + (148,), width=4)
                dr.line([(x0 + 5, y0 + 5), (x0 + 5, y1 - 7)], fill=hex_rgb("#B3AE9F") + (112,), width=3)
                dr.rectangle([(x0 + 1, y0 + 1), (x1 - 1, y1 - 1)], outline=hex_rgb("#35332C") + (205,), width=4)
                if moss:
                    dr.ellipse([(x0 + 8, y1 - 14), (x0 + min(bw - 8, 58), y1 - 2)], fill=hex_rgb("#536A3E") + (145,))

            draw_wrapped(d, _blk)
            x = (x + bw) % SZ

    im.save(OUT_DIR / "tex_batu_candi.png")


def build_daun_kanopi():
    # Sapuan daun gouache berlapis dengan ujung emas hangat tersentuh sinar matahari sore!
    im = make_gouache_base(
        "#4E7C3B",
        ["#3D662E", "#639448", "#477336", "#6EA050"],
        n_patches=52,
        seed=1001,
        rx_range=(36, 86),
        ry_range=(22, 54),
        blur=7.0,
    )
    rng = np.random.default_rng(1002)
    d = ImageDraw.Draw(im, "RGBA")

    layers = [
        (["#315425", "#3C642D"], 100, (20, 36), (10, 18), 168),
        (["#588941", "#689B4C", "#4D7C39"], 120, (16, 30), (8, 15), 182),
        (["#85B85D", "#98C86B", "#76A850"], 90, (12, 24), (6, 12), 175),
    ]
    for cols, cnt, rx_r, ry_r, alp in layers:
        for _ in range(cnt):
            cx, cy = float(rng.uniform(0, SZ)), float(rng.uniform(0, SZ))
            rx = float(rng.uniform(rx_r[0], rx_r[1]))
            ry = float(rng.uniform(ry_r[0], ry_r[1]))
            ang = float(rng.uniform(-0.85, 0.85))
            pts = angled_dab_pts(cx, cy, rx, ry, ang, n=8)
            col = hex_rgb(cols[int(rng.integers(0, len(cols)))]) + (alp,)

            def _lf(dr, ox, oy, pts=pts, c=col):
                dr.polygon([(px + ox, py + oy) for px, py in pts], fill=c)

            draw_wrapped(d, _lf)

    im = tile_blur(im, 0.7)
    im.save(OUT_DIR / "tex_daun_kanopi.png")


def main():
    build_tanah_desa()
    build_tanah_hutan()
    build_jalan_desa()
    build_jalan_hutan()
    build_sungai_air()
    build_dinding_gedek()
    build_atap_ijuk_genteng()
    build_kayu_ukir()
    build_batu_candi()
    build_daun_kanopi()
    files = sorted(p.name for p in OUT_DIR.glob("*.png"))
    print(f"GENERATED_{len(files)}_TEXTURES_REV3:", files)


if __name__ == "__main__":
    main()
