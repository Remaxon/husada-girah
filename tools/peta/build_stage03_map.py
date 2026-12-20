#!/usr/bin/env python3
"""Build Stage 3 (Inti Desa Girah & Pedepokan Calon Arang, 3200x4220 organic map):
- scenes/stages/Stage03_Lingkungan.tscn
- scenes/stages/Stage03_PedepokanGirah.tscn
Includes zero-gap solid gate pillars, smooth alpha-faded gate road transitions,
solid boulder/ruin/building collisions, and shifted side-alcove Meja Alkimia Posko."""
from __future__ import annotations

import math
import random
from pathlib import Path

ROOT = Path(r"c:\Calon Arang")
OUT_LING = ROOT / "scenes" / "stages" / "Stage03_Lingkungan.tscn"
OUT_STAGE = ROOT / "scenes" / "stages" / "Stage03_PedepokanGirah.tscn"

MAP_W = 3200.0
MAP_H = 4220.0
WALL_GATE_Y = 2460.0


def fmt_f(v: float) -> str:
    s = f"{v:.1f}"
    return s[:-2] if s.endswith(".0") else s


def fmt_pts(pts: list[tuple[float, float]]) -> str:
    return ", ".join(f"{fmt_f(x)}, {fmt_f(y)}" for x, y in pts)


def catmull_rom(ctrl: list[tuple[float, float]], samples_per_seg: int = 6) -> list[tuple[float, float]]:
    if len(ctrl) < 2:
        return list(ctrl)
    pts = [ctrl[0]] + list(ctrl) + [ctrl[-1]]
    out: list[tuple[float, float]] = []
    for i in range(1, len(pts) - 2):
        p0, p1, p2, p3 = pts[i - 1], pts[i], pts[i + 1], pts[i + 2]
        for s in range(samples_per_seg):
            t = s / float(samples_per_seg)
            t2, t3 = t * t, t * t * t
            x = 0.5 * (
                (2.0 * p1[0])
                + (-p0[0] + p2[0]) * t
                + (2.0 * p0[0] - 5.0 * p1[0] + 4.0 * p2[0] - p3[0]) * t2
                + (-p0[0] + 3.0 * p1[0] - 3.0 * p2[0] + p3[0]) * t3
            )
            y = 0.5 * (
                (2.0 * p1[1])
                + (-p0[1] + p2[1]) * t
                + (2.0 * p0[1] - 5.0 * p1[1] + 4.0 * p2[1] - p3[1]) * t2
                + (-p0[1] + 3.0 * p1[1] - 3.0 * p2[1] + p3[1]) * t3
            )
            out.append((x, y))
    out.append(ctrl[-1])
    return out


def ribbon_polygon(
    center: list[tuple[float, float]], half_width: float, cap_round: bool = True
) -> tuple[list[tuple[float, float]], list[tuple[float, float]], list[tuple[float, float]]]:
    left: list[tuple[float, float]] = []
    right: list[tuple[float, float]] = []
    n = len(center)
    for i, (x, y) in enumerate(center):
        if i == 0:
            dx, dy = center[1][0] - x, center[1][1] - y
        elif i == n - 1:
            dx, dy = x - center[n - 2][0], y - center[n - 2][1]
        else:
            dx, dy = center[i + 1][0] - center[i - 1][0], center[i + 1][1] - center[i - 1][1]
        d = max(1e-6, math.hypot(dx, dy))
        nx, ny = -dy / d, dx / d
        left.append((x + nx * half_width, y + ny * half_width))
        right.append((x - nx * half_width, y - ny * half_width))
    poly = list(left)
    if cap_round:
        ex, ey = center[-1]
        dx, dy = ex - center[-2][0], ey - center[-2][1]
        ang = math.atan2(dy, dx)
        for k in (1, 2, 3):
            a = ang + math.pi * 0.5 - k * math.pi * 0.25
            poly.append((ex + math.cos(a) * half_width, ey + math.sin(a) * half_width))
    poly.extend(reversed(right))
    if cap_round:
        sx, sy = center[0]
        dx, dy = center[1][0] - sx, center[1][1] - sy
        ang = math.atan2(dy, dx)
        for k in (1, 2, 3):
            a = ang - math.pi * 0.5 - k * math.pi * 0.25
            poly.append((sx + math.cos(a) * half_width, sy + math.sin(a) * half_width))
    return poly, left, right


def organic_oval(
    cx: float, cy: float, rx: float, ry: float, n: int = 26, wobble: float = 0.05, seed: int = 31
) -> list[tuple[float, float]]:
    rng = random.Random(seed)
    p1, p2 = rng.uniform(0, math.tau), rng.uniform(0, math.tau)
    pts = []
    for i in range(n):
        a = (i / n) * math.tau
        r_mod = 1.0 + wobble * math.sin(a * 2.0 + p1) + (wobble * 0.5) * math.cos(a * 3.0 + p2)
        pts.append((cx + math.cos(a) * rx * r_mod, cy + math.sin(a) * ry * r_mod))
    return pts


def dist_point_to_seg(px: float, py: float, ax: float, ay: float, bx: float, by: float) -> float:
    vx, vy = bx - ax, by - ay
    wx, wy = px - ax, py - ay
    c1 = vx * wx + vy * wy
    if c1 <= 0.0:
        return math.hypot(px - ax, py - ay)
    c2 = vx * vx + vy * vy
    if c2 <= c1:
        return math.hypot(px - bx, py - by)
    t = c1 / c2
    return math.hypot(px - (ax + t * vx), py - (ay + t * vy))


def dist_to_polyline(px: float, py: float, pts: list[tuple[float, float]]) -> float:
    best = 1e9
    for i in range(len(pts) - 1):
        d = dist_point_to_seg(px, py, pts[i][0], pts[i][1], pts[i + 1][0], pts[i + 1][1])
        if d < best:
            best = d
    return best


def sample_polyline_by_step(pts: list[tuple[float, float]], step: float) -> list[tuple[float, float, float]]:
    cum = [0.0]
    for i in range(1, len(pts)):
        cum.append(cum[-1] + math.hypot(pts[i][0] - pts[i - 1][0], pts[i][1] - pts[i - 1][1]))
    total = cum[-1]
    out = []
    d = step * 0.5
    while d < total - step * 0.25:
        for i in range(len(pts) - 1):
            if cum[i] <= d <= cum[i + 1]:
                seg = max(1e-6, cum[i + 1] - cum[i])
                t = (d - cum[i]) / seg
                x = pts[i][0] + (pts[i + 1][0] - pts[i][0]) * t
                y = pts[i][1] + (pts[i + 1][1] - pts[i][1]) * t
                ang = math.atan2(pts[i + 1][1] - pts[i][1], pts[i + 1][0] - pts[i][0])
                out.append((x, y, ang))
                break
        d += step
    return out


def capsule_collision_segments(
    pts: list[tuple[float, float]], half_thick: float, max_seg_len: float = 155.0
) -> list[tuple[float, float, float, float, float]]:
    segs = []
    n = len(pts)
    i = 0
    while i < n - 1:
        j = i + 1
        while j < n - 1 and math.hypot(pts[j + 1][0] - pts[i][0], pts[j + 1][1] - pts[i][1]) <= max_seg_len:
            j += 1
        ax, ay = pts[i]
        bx, by = pts[j]
        dx, dy = bx - ax, by - ay
        length = math.hypot(dx, dy) + half_thick * 0.9
        segs.append(((ax + bx) * 0.5, (ay + by) * 0.5, length, half_thick * 2.0, math.atan2(dy, dx)))
        i = j
    return segs


def stage3_geometry() -> dict:
    # 1. Curved Pedepokan stone wall (West & East wings framing Gerbang Pedepokan at 1600, 2460)
    wall_nw = catmull_rom(
        [(110.0, 2535.0), (480.0, 2515.0), (880.0, 2485.0), (1240.0, 2465.0), (1470.0, 2460.0)], 6
    )
    wall_ne = catmull_rom(
        [(1730.0, 2460.0), (2060.0, 2470.0), (2440.0, 2495.0), (2820.0, 2525.0), (3090.0, 2540.0)], 6
    )

    village_safe_poly = (
        [(90.0, 2535.0)]
        + wall_nw[1:]
        + [(1600.0, 2475.0)]
        + wall_ne
        + [(3100.0, 2545.0), (3100.0, 4100.0), (90.0, 4100.0)]
    )

    village_ground_top = catmull_rom(
        [
            (-320.0, 2550.0),
            (180.0, 2530.0),
            (840.0, 2485.0),
            (1600.0, 2456.0),
            (2260.0, 2485.0),
            (2860.0, 2530.0),
            (3520.0, 2555.0),
        ],
        5,
    )
    village_ground_poly = village_ground_top + [(3520.0, 4560.0), (-320.0, 4560.0)]

    # 2. Southern Inti Desa Girah organic village lanes (South Gate -> Open Crossroads -> Side Alcoves & Houses -> Pedepokan Gate)
    v_entry = catmull_rom([(1600.0, 4205.0), (1600.0, 3960.0), (1600.0, 3690.0), (1600.0, 3530.0)], 5)
    v_loop_west = catmull_rom(
        [
            (1600.0, 3760.0),
            (1180.0, 3750.0),
            (720.0, 3710.0),
            (580.0, 3360.0),
            (660.0, 2970.0),
            (1080.0, 2895.0),
            (1600.0, 2890.0),
        ],
        6,
    )
    v_loop_east = catmull_rom(
        [
            (1600.0, 3760.0),
            (2040.0, 3745.0),
            (2480.0, 3695.0),
            (2600.0, 3350.0),
            (2510.0, 2970.0),
            (2080.0, 2895.0),
            (1600.0, 2890.0),
        ],
        6,
    )
    v_crossroads = organic_oval(1600.0, 3520.0, 118.0, 96.0, n=22, wobble=0.04, seed=33)
    v_ratna_spur = catmull_rom([(1600.0, 3470.0), (1440.0, 3410.0), (1280.0, 3365.0)], 4)
    v_ratna_pad = organic_oval(1280.0, 3330.0, 128.0, 94.0, n=20, wobble=0.03, seed=34)
    v_alchemy_spur = catmull_rom([(1600.0, 3480.0), (1735.0, 3450.0), (1860.0, 3420.0)], 4)
    v_alchemy_pad = organic_oval(1860.0, 3420.0, 124.0, 86.0, n=20, wobble=0.03, seed=35)
    v_gate_conn = catmull_rom([(1600.0, 3490.0), (1600.0, 2890.0), (1600.0, 2650.0), (1600.0, 2458.0)], 5)

    # 3. Northern Pelataran Pedepokan Calon Arang (Stone Flagstone Courtyard + 3 Seal Shrines + North Gate to Stage 4)
    p_trunk_s = catmull_rom([(1600.0, 2462.0), (1600.0, 2240.0), (1600.0, 1980.0)], 5)
    p_west_wing = catmull_rom(
        [(1600.0, 1980.0), (1180.0, 1940.0), (740.0, 1840.0), (650.0, 1560.0), (780.0, 1220.0), (1180.0, 1020.0), (1600.0, 940.0)],
        6,
    )
    p_east_wing = catmull_rom(
        [(1600.0, 1980.0), (2020.0, 1940.0), (2460.0, 1840.0), (2550.0, 1560.0), (2420.0, 1220.0), (2020.0, 1020.0), (1600.0, 940.0)],
        6,
    )
    p_center_spine = catmull_rom([(1600.0, 1980.0), (1600.0, 1460.0), (1600.0, 940.0)], 5)
    p_north_exit = catmull_rom([(1600.0, 940.0), (1600.0, 560.0), (1600.0, 175.0)], 5)

    # 3 stone shrine plazas around the 3 Batu Segel + grand central ceremonial circle
    p_shrine_west = organic_oval(680.0, 1580.0, 215.0, 170.0, n=24, wobble=0.04, seed=36)
    p_shrine_east = organic_oval(2520.0, 1580.0, 215.0, 170.0, n=24, wobble=0.04, seed=37)
    p_shrine_north = organic_oval(1600.0, 960.0, 275.0, 200.0, n=26, wobble=0.04, seed=38)
    p_south_court = organic_oval(1600.0, 1960.0, 180.0, 128.0, n=22, wobble=0.04, seed=39)

    village_road_polys = [
        ribbon_polygon(v_entry, 62.0)[0],
        ribbon_polygon(v_loop_west, 54.0)[0],
        ribbon_polygon(v_loop_east, 54.0)[0],
        v_crossroads,
        ribbon_polygon(v_ratna_spur, 46.0)[0],
        v_ratna_pad,
        ribbon_polygon(v_alchemy_spur, 46.0)[0],
        v_alchemy_pad,
        ribbon_polygon(v_gate_conn, 60.0, cap_round=False)[0],
    ]
    pedepokan_road_polys = [
        ribbon_polygon(p_trunk_s, 60.0, cap_round=False)[0],
        ribbon_polygon(p_west_wing, 58.0)[0],
        ribbon_polygon(p_east_wing, 58.0)[0],
        ribbon_polygon(p_center_spine, 52.0)[0],
        ribbon_polygon(p_north_exit, 64.0)[0],
        p_shrine_west,
        p_shrine_east,
        p_shrine_north,
        p_south_court,
    ]
    all_road_centers = [
        v_entry, v_loop_west, v_loop_east, v_ratna_spur, v_alchemy_spur, v_gate_conn,
        p_trunk_s, p_west_wing, p_east_wing, p_center_spine, p_north_exit,
    ]
    return {
        "wall_nw": wall_nw,
        "wall_ne": wall_ne,
        "village_safe_poly": village_safe_poly,
        "village_ground_top": village_ground_top,
        "village_ground_poly": village_ground_poly,
        "village_road_polys": village_road_polys,
        "pedepokan_road_polys": pedepokan_road_polys,
        "all_road_centers": all_road_centers,
    }


def stage3_entities() -> dict:
    # Buildings: (name, tex, sprite_pos, col_center, col_size)
    buildings = [
        ("RumahGirah01_Karto", "rumah_redup", (640.0, 2810.0), (640.0, 2798.0), (192.0, 108.0)),
        ("RumahGirah02_Laksmi", "rumah_gelap", (1070.0, 2730.0), (1070.0, 2718.0), (192.0, 108.0)),
        ("RumahGirah03_Suro", "rumah_gelap", (540.0, 3550.0), (540.0, 3538.0), (192.0, 108.0)),
        ("RumahGirah04_Darmi", "rumah_redup", (2130.0, 2735.0), (2130.0, 2723.0), (192.0, 108.0)),
        ("RumahGirah05_Wiro", "rumah_gelap", (2560.0, 2820.0), (2560.0, 2808.0), (192.0, 108.0)),
        ("RumahGirah06_Endang", "rumah_redup", (2580.0, 3545.0), (2580.0, 3533.0), (192.0, 108.0)),
        ("PendapaRatna", "pendapa_ratna", (1280.0, 3230.0), (1280.0, 3218.0), (204.0, 112.0)),
    ]

    # 6 Curable Desa Girah Citizens (3 carrying kutukan_kabut!)
    patients = [
        ("Patient01_Karto", "warga_s3_1", "Mbah Karto", (640.0, 2905.0), ["kutukan_kabut", "demam_panas"]),
        ("Patient02_Laksmi", "warga_s3_2", "Nyi Laksmi", (1070.0, 2830.0), ["kutukan_kabut", "igau_resah", "nyeri_kepala"]),
        ("Patient03_Suro", "warga_s3_3", "Ki Suro", (615.0, 3655.0), ["racun_darah", "bengkak_sendi"]),
        ("Patient04_Darmi", "warga_s3_4", "Mbok Darmi", (2130.0, 2835.0), ["kutukan_kabut", "batuk_kabut"]),
        ("Patient05_Wiro", "warga_s3_5", "Ki Wiro", (2560.0, 2920.0), ["lemah_lesu", "mual_perut", "demam_panas"]),
        ("Patient06_Endang", "warga_s3_6", "Nyi Endang", (2500.0, 3650.0), ["menggigil_beku", "luka_ruam"]),
    ]

    # 3 Batu Segel Kitab Lipyakara in Pelataran Pedepokan
    seals = [
        ("BatuSegel01", 1, "Segel 1 — Pelataran Barat", (680.0, 1580.0)),
        ("BatuSegel02", 2, "Segel 2 — Altar Pedepokan", (1600.0, 940.0)),
        ("BatuSegel03", 3, "Segel 3 — Pelataran Timur", (2520.0, 1580.0)),
    ]

    # 19 Herbal Nodes (all 6 new Stage 3 sacred/rare herbs + Kecubung + supporting herbs!)
    herbs = [
        # Southern Safe Desa Girah (10 nodes)
        ("Herb01_TemuPutih", "temu_putih", (880.0, 3190.0), False),
        ("Herb02_PasakBumi", "pasak_bumi", (940.0, 3550.0), False),
        ("Herb03_KulitPule", "kulit_pule", (1180.0, 3880.0), False),
        ("Herb04_BungaKenanga", "bunga_kenanga", (1410.0, 3055.0), False),
        ("Herb05_JaheMerah", "jahe_merah", (2110.0, 3140.0), False),
        ("Herb06_Sambiloto", "sambiloto", (2280.0, 3490.0), False),
        ("Herb07_BungaMelati", "bunga_melati", (1840.0, 3870.0), False),
        ("Herb08_Kencur", "kencur", (415.0, 3240.0), False),
        ("Herb09_Brotowali", "brotowali", (2770.0, 3230.0), False),
        ("Herb10_Cengkeh", "cengkeh", (2220.0, 3860.0), False),
        # Northern Pelataran Pedepokan (9 rare/sacred nodes + Kecubung)
        ("Herb11_DaunBidaraBarat", "daun_bidara", (520.0, 1460.0), True),
        ("Herb12_TemuPutihBarat", "temu_putih", (890.0, 1890.0), True),
        ("Herb13_PasakBumiBarat", "pasak_bumi", (960.0, 1140.0), True),
        ("Herb14_KayuCendanaUtara", "kayu_cendana", (1410.0, 790.0), True),
        ("Herb15_DaunBidaraUtara", "daun_bidara", (1790.0, 790.0), True),
        ("Herb16_BungaKenangaTimur", "bunga_kenanga", (2680.0, 1460.0), True),
        ("Herb17_KulitPuleTimur", "kulit_pule", (2310.0, 1890.0), True),
        ("Herb18_KayuCendanaTimur", "kayu_cendana", (2240.0, 1140.0), True),
        ("Herb19_KecubungTeluh", "biji_kecubung", (1840.0, 1660.0), True),
    ]

    # Enemies: 2x Murid Teluh Girah + 2x Roh Penjaga Lipyakara (guarding Segel 2 & upper courtyard)
    enemies = [
        ("MuridTeluh01_Barat", "murid", "Murid Teluh Barat", (830.0, 1570.0)),
        ("MuridTeluh02_Timur", "murid", "Murid Teluh Timur", (2370.0, 1570.0)),
        ("RohLipyakara01_Altar", "roh", "Roh Penjaga Lipyakara", (1600.0, 1120.0)),
        ("RohLipyakara02_Utara", "roh", "Roh Penjaga Utara", (1600.0, 620.0)),
    ]

    # Solid decorative carved Candi boulders & stone ruins (shared between visual sprites & solid colliders)
    stones = [
        (450.0, 1740.0, 0.96), (920.0, 1410.0, 0.88), (2280.0, 1410.0, 0.90), (2750.0, 1740.0, 0.98),
        (1250.0, 860.0, 1.02), (1950.0, 860.0, 1.02), (1320.0, 2110.0, 0.86), (1880.0, 2110.0, 0.86),
    ]
    ruins = [
        (420.0, 1140.0, 0.92), (2780.0, 1140.0, 0.92), (1120.0, 560.0, 0.88), (2080.0, 560.0, 0.88),
        (390.0, 2180.0, 0.82), (2810.0, 2180.0, 0.82),
    ]
    racks = [
        (1975.0, 3360.0), (1145.0, 3260.0),
    ]

    signposts = [
        (
            "Sign01_IntiGirah",
            (1455.0, 3590.0),
            "Papan Inti Desa Girah",
            "← Ratna • Meja Posko →",
            "Anda telah tiba di Inti Desa Girah! Temui Ratna Manggali di Pendapa Barat untuk petunjuk 3 Batu Segel Lipyakara, atau gunakan Meja Alkimia Posko di ceruk timur (Wabah dijeda 0%).",
        ),
        (
            "Sign02_GerbangPedepokan",
            (1455.0, 2585.0),
            "Papan Gerbang Pedepokan",
            "↑ Pelataran Segel [Tab]",
            "Di balik tembok batu ini membentang Pelataran Pedepokan Calon Arang! Utus Mpu Bahula [Tab] untuk menonaktifkan 3 Batu Segel Lipyakara & memetik Daun Bidara / Kayu Cendana.",
        ),
        (
            "Sign03_SimpangPelataran",
            (1455.0, 1980.0),
            "Papan Simpang Pelataran",
            "← Segel 1 • Segel 2 ↑ • Segel 3 →",
            "BARAT: Segel 1 (dijaga Murid Teluh). TENGAH UTARA: Segel 2 & Kayu Cendana (dijaga Roh Penjaga Lipyakara — awasi cahaya kuning sebelum charge!). TIMUR: Segel 3 & Bunga Kenanga.",
        ),
        (
            "Sign04_MenujuSetra",
            (1455.0, 480.0),
            "Papan Batas Setra Gandamayu",
            "↑ Altar Kuil Durga (S4)",
            "Gapura utara mengarah langsung ke Setra Gandamayu — tempat persembunyian Calon Arang (Stage 4). Sembuhkan 6/6 warga dan nonaktifkan 3/3 Batu Segel untuk membuka gapura!",
        ),
    ]

    return {
        "buildings": buildings,
        "patients": patients,
        "seals": seals,
        "herbs": herbs,
        "enemies": enemies,
        "stones": stones,
        "ruins": ruins,
        "racks": racks,
        "signposts": signposts,
        "ratna_pos": (1280.0, 3365.0),
        "alchemy_pos": (1860.0, 3420.0),
        "spawn_wira": (1600.0, 3675.0),
        "spawn_bahula": (1520.0, 3695.0),
    }


def build_lingkungan_tscn(geom: dict, ent: dict) -> str:
    rng = random.Random(202603)
    ext_res = [
        ("Script", "res://scripts/stages/Stage03_Lingkungan.gd", "layout"),
        ("Texture2D", "res://assets/stage03/girah_inti/lingkungan/tanah_pedepokan.svg", "tanah_pedepokan"),
        ("Texture2D", "res://assets/stage03/girah_inti/lingkungan/tanah_desa_girah.svg", "tanah_desa"),
        ("Texture2D", "res://assets/stage03/girah_inti/lingkungan/jalan_batu_desa.svg", "jalan_desa"),
        ("Texture2D", "res://assets/stage03/girah_inti/lingkungan/ubin_pedepokan.svg", "ubin_pedepokan"),
        ("Texture2D", "res://assets/stage03/girah_inti/lingkungan/rumah_girah_redup.svg", "rumah_redup"),
        ("Texture2D", "res://assets/stage03/girah_inti/lingkungan/rumah_girah_gelap.svg", "rumah_gelap"),
        ("Texture2D", "res://assets/stage03/girah_inti/lingkungan/pendapa_ratna.svg", "pendapa_ratna"),
        ("Texture2D", "res://assets/stage03/girah_inti/lingkungan/gapura_girah.svg", "gapura_girah"),
        ("Texture2D", "res://assets/stage03/girah_inti/lingkungan/gerbang_pedepokan.svg", "gerbang_pedepokan"),
        ("Texture2D", "res://assets/stage03/girah_inti/lingkungan/tembok_pedepokan.svg", "tembok"),
        ("Texture2D", "res://assets/stage03/girah_inti/lingkungan/anglo_obor.svg", "anglo_obor"),
        ("Texture2D", "res://assets/stage03/girah_inti/lingkungan/anglo_teluh.svg", "anglo_teluh"),
        ("Texture2D", "res://assets/stage03/girah_inti/lingkungan/pohon_kamboja.svg", "kamboja"),
        ("Texture2D", "res://assets/stage03/girah_inti/lingkungan/pohon_dusk.svg", "pohon_dusk"),
        ("Texture2D", "res://assets/stage03/girah_inti/lingkungan/semak_kabut.svg", "semak_kabut"),
        ("Texture2D", "res://assets/stage03/girah_inti/lingkungan/batu_candi.svg", "batu_candi"),
        ("Texture2D", "res://assets/stage03/girah_inti/lingkungan/rak_herbal.svg", "rak_herbal"),
        ("Texture2D", "res://assets/stage01/girah/lingkungan/reruntuhan.svg", "reruntuhan"),
    ]

    lines = [f"[gd_scene load_steps={len(ext_res) + 1} format=3]", ""]
    for typ, path, rid in ext_res:
        lines.append(f'[ext_resource type="{typ}" path="{path}" id="{rid}"]')
    lines.append("")

    lines += [
        '[node name="LingkunganGirahInti" type="Node2D"]',
        'script = ExtResource("layout")',
        "",
        '[node name="Lantai" type="Node2D" parent="."]',
        "z_index = -5",
        "",
        '[node name="TanahPedepokan" type="Polygon2D" parent="Lantai"]',
        "polygon = PackedVector2Array(-320, -320, 3520, -320, 3520, 4560, -320, 4560)",
        "uv = PackedVector2Array(-320, -320, 3520, -320, 3520, 4560, -320, 4560)",
        'texture = ExtResource("tanah_pedepokan")',
        "texture_repeat = 2",
        "",
        '[node name="TanahDesaGirah" type="Polygon2D" parent="Lantai"]',
        f"polygon = PackedVector2Array({fmt_pts(geom['village_ground_poly'])})",
        f"uv = PackedVector2Array({fmt_pts(geom['village_ground_poly'])})",
        'texture = ExtResource("tanah_desa")',
        "texture_repeat = 2",
        "",
        '[node name="TransisiBioma" type="Line2D" parent="Lantai"]',
        f"points = PackedVector2Array({fmt_pts(geom['village_ground_top'])})",
        "width = 34.0",
        "texture_mode = 1",
        "texture_repeat = 2",
        "",
        '[node name="ZonaDesaRef" type="Polygon2D" parent="Lantai"]',
        "visible = false",
        f"polygon = PackedVector2Array({fmt_pts(geom['village_safe_poly'])})",
        "",
        '[node name="JalanPedepokan" type="Node2D" parent="Lantai"]',
        "",
    ]
    for i, poly in enumerate(geom["pedepokan_road_polys"], 1):
        lines += [
            f'[node name="JalanPedepokan{i:02d}" type="Polygon2D" parent="Lantai/JalanPedepokan"]',
            f"polygon = PackedVector2Array({fmt_pts(poly)})",
            f"uv = PackedVector2Array({fmt_pts(poly)})",
            'texture = ExtResource("ubin_pedepokan")',
            "texture_repeat = 2",
            "",
        ]

    lines += ['[node name="JalanDesa" type="Node2D" parent="Lantai"]', ""]
    for i, poly in enumerate(geom["village_road_polys"], 1):
        lines += [
            f'[node name="JalanDesa{i:02d}" type="Polygon2D" parent="Lantai/JalanDesa"]',
            f"polygon = PackedVector2Array({fmt_pts(poly)})",
            f"uv = PackedVector2Array({fmt_pts(poly)})",
            'texture = ExtResource("jalan_desa")',
            "texture_repeat = 2",
            "",
        ]

    # Seamless alpha-fade transition under Gerbang Pedepokan (zero pointed road cap!)
    gate_blend_pts = [(1539.0, 2425.0), (1661.0, 2425.0), (1661.0, 2535.0), (1539.0, 2535.0)]
    lines += [
        '[node name="TransisiJalanGerbang" type="Polygon2D" parent="Lantai"]',
        f"polygon = PackedVector2Array({fmt_pts(gate_blend_pts)})",
        f"uv = PackedVector2Array({fmt_pts(gate_blend_pts)})",
        "vertex_colors = PackedColorArray(1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 0)",
        'texture = ExtResource("ubin_pedepokan")',
        "texture_repeat = 2",
        "",
        '[node name="PagarGaris" type="Node2D" parent="Lantai"]',
        "visible = false",
        "",
        '[node name="TembokNW" type="Line2D" parent="Lantai/PagarGaris"]',
        f"points = PackedVector2Array({fmt_pts(geom['wall_nw'])})",
        "",
        '[node name="TembokNE" type="Line2D" parent="Lantai/PagarGaris"]',
        f"points = PackedVector2Array({fmt_pts(geom['wall_ne'])})",
        "",
    ]

    # --- Y-SORTED WORLD PROPS ---
    # 1. Buildings (6 Desa Girah Houses + Pendapa Ratna)
    for bname, tex, (bx, by), _, _ in ent["buildings"]:
        lines += [
            f'[node name="{bname}" type="Sprite2D" parent="."]',
            f"position = Vector2({fmt_f(bx)}, {fmt_f(by)})",
            "offset = Vector2(0, -76)",
            f'texture = ExtResource("{tex}")',
            "",
        ]

    # 2. Herbal Drying Racks
    for i, (rx, ry) in enumerate(ent["racks"], 1):
        lines += [
            f'[node name="RakHerbal{i:02d}" type="Sprite2D" parent="."]',
            f"position = Vector2({fmt_f(rx)}, {fmt_f(ry)})",
            "offset = Vector2(0, -34)",
            'texture = ExtResource("rak_herbal")',
            "",
        ]

    # 3. Carved Candi Boulders
    for i, (sx, sy, sc) in enumerate(ent["stones"], 1):
        lines += [
            f'[node name="BatuCandi{i:02d}" type="Sprite2D" parent="."]',
            f"position = Vector2({fmt_f(sx)}, {fmt_f(sy)})",
            "offset = Vector2(0, -30)",
            f"scale = Vector2({sc:.2f}, {sc:.2f})",
            'texture = ExtResource("batu_candi")',
            "",
        ]

    # 4. Stone Ruins
    for i, (rx, ry, sc) in enumerate(ent["ruins"], 1):
        lines += [
            f'[node name="Reruntuhan{i:02d}" type="Sprite2D" parent="."]',
            f"position = Vector2({fmt_f(rx)}, {fmt_f(ry)})",
            "offset = Vector2(0, -34)",
            f"scale = Vector2({sc:.2f}, {sc:.2f})",
            'texture = ExtResource("reruntuhan")',
            "",
        ]

    # 5. Gates (Gerbang Pedepokan at 1600, 2460 + South Gapura Girah at 1600, 4065) & Stone Wall segments
    lines += [
        '[node name="GerbangPedepokan" type="Sprite2D" parent="."]',
        "position = Vector2(1600, 2460)",
        "offset = Vector2(0, -68)",
        'texture = ExtResource("gerbang_pedepokan")',
        "",
        '[node name="GerbangSelatan" type="Sprite2D" parent="."]',
        "position = Vector2(1600, 4065)",
        "offset = Vector2(0, -68)",
        'texture = ExtResource("gapura_girah")',
        "",
    ]
    for tag, x, y in [
        ("TembokUtaraL1", 1365, 225), ("TembokUtaraL2", 1468, 225),
        ("TembokUtaraR1", 1732, 225), ("TembokUtaraR2", 1835, 225),
        ("TembokSelatanL1", 1365, 4065), ("TembokSelatanL2", 1468, 4065),
        ("TembokSelatanR1", 1732, 4065), ("TembokSelatanR2", 1835, 4065),
    ]:
        lines += [
            f'[node name="{tag}" type="Sprite2D" parent="."]',
            f"position = Vector2({x}, {y})",
            "offset = Vector2(0, -24)",
            'texture = ExtResource("tembok")',
            "",
        ]

    tw_idx = 1
    for curve in (geom["wall_nw"], geom["wall_ne"]):
        for fx, fy, ang in sample_polyline_by_step(curve, 118.0):
            if abs(fx - 1600.0) < 130.0 and abs(fy - WALL_GATE_Y) < 55.0:
                continue
            lines += [
                f'[node name="TembokPedepokan{tw_idx:02d}" type="Sprite2D" parent="."]',
                f"position = Vector2({fmt_f(fx)}, {fmt_f(fy)})",
                "offset = Vector2(0, -24)",
                f"rotation = {ang:.3f}",
                'texture = ExtResource("tembok")',
                "",
            ]
            tw_idx += 1

    # 6. Warm Anglo Braziers (Desa Girah) & Purple Teluh Braziers (Pelataran Pedepokan)
    warm_anglos = [
        (1490, 2485), (1710, 2485),
        (1490, 4040), (1710, 4040),
        (1170, 3330), (1390, 3330),
        (1755, 3425), (1965, 3425),
        (1500, 3450),
    ]
    for i, (lx, ly) in enumerate(warm_anglos, 1):
        lines += [
            f'[node name="AngloHangat{i:02d}" type="Sprite2D" parent="."]',
            f"position = Vector2({lx}, {ly})",
            "offset = Vector2(0, -28)",
            'texture = ExtResource("anglo_obor")',
            "",
        ]
    teluh_anglos = [
        (560, 1580), (800, 1580),
        (2400, 1580), (2640, 1580),
        (1440, 940), (1760, 940),
        (1495, 250), (1705, 250),
    ]
    for i, (lx, ly) in enumerate(teluh_anglos, 1):
        lines += [
            f'[node name="AngloTeluh{i:02d}" type="Sprite2D" parent="."]',
            f"position = Vector2({lx}, {ly})",
            "offset = Vector2(0, -28)",
            'texture = ExtResource("anglo_teluh")',
            "",
        ]

    # 7. Dense Dusk Forest Perimeter + Kamboja & Mist Bushes Scatter
    keep_clear: list[tuple[float, float, float]] = [
        (1600.0, WALL_GATE_Y, 185.0),
        (1600.0, 4050.0, 185.0),
        (1600.0, 225.0, 195.0),
        (ent["alchemy_pos"][0], ent["alchemy_pos"][1], 160.0),
        (ent["ratna_pos"][0], ent["ratna_pos"][1], 150.0),
        (ent["spawn_wira"][0], ent["spawn_wira"][1], 130.0),
        (ent["spawn_bahula"][0], ent["spawn_bahula"][1], 130.0),
        (680.0, 1580.0, 225.0),
        (1600.0, 960.0, 285.0),
        (2520.0, 1580.0, 225.0),
    ]
    for _, _, (bx, by), _, _ in ent["buildings"]:
        keep_clear.append((bx, by, 175.0))
    for _, _, _, (px, py), _ in ent["patients"]:
        keep_clear.append((px, py, 105.0))
    for _, _, (hx, hy), _ in ent["herbs"]:
        keep_clear.append((hx, hy, 105.0))
    for _, _, _, (ex, ey) in ent["enemies"]:
        keep_clear.append((ex, ey, 130.0))
    for sx, sy, _ in ent["stones"]:
        keep_clear.append((sx, sy, 90.0))
    for rx, ry, _ in ent["ruins"]:
        keep_clear.append((rx, ry, 130.0))
    for _, (sx, sy), _, _, _ in ent["signposts"]:
        keep_clear.append((sx, sy, 90.0))

    def is_clear(x: float, y: float, road_pad: float = 95.0) -> bool:
        for rc in geom["all_road_centers"]:
            if dist_to_polyline(x, y, rc) < road_pad:
                return False
        if abs(y - WALL_GATE_Y) < 88.0:
            return False
        for cx, cy, r in keep_clear:
            if math.hypot(x - cx, y - cy) < r:
                return False
        return True

    t_idx = 1
    def emit_foliage(tex: str, x: float, y: float, sc: float) -> None:
        nonlocal t_idx
        off_y = -74.0 if tex == "pohon_dusk" else (-68.0 if tex == "kamboja" else -22.0)
        lines.extend([
            f'[node name="Tumbuhan{t_idx:03d}" type="Sprite2D" parent="."]',
            f"position = Vector2({fmt_f(x)}, {fmt_f(y)})",
            f"offset = Vector2(0, {fmt_f(off_y)})",
            f"scale = Vector2({sc:.2f}, {sc:.2f})",
            f'texture = ExtResource("{tex}")',
            "",
        ])
        t_idx += 1

    # Perimeter ring (all 4 borders)
    for x in range(-40, 3260, 125):
        if abs(x - 1600) > 250:
            emit_foliage(rng.choice(["pohon_dusk", "pohon_dusk", "kamboja"]), x + rng.uniform(-22, 22), 75 + rng.uniform(-25, 35), rng.uniform(0.95, 1.15))
            emit_foliage(rng.choice(["pohon_dusk", "kamboja"]), x + rng.uniform(-22, 22), 4135 + rng.uniform(-25, 30), rng.uniform(0.92, 1.12))
    for y in range(180, 4050, 130):
        emit_foliage(rng.choice(["pohon_dusk", "pohon_dusk", "kamboja"]), 58 + rng.uniform(-22, 26), y + rng.uniform(-20, 20), rng.uniform(0.95, 1.15))
        emit_foliage(rng.choice(["pohon_dusk", "pohon_dusk", "kamboja"]), 3142 + rng.uniform(-26, 22), y + rng.uniform(-20, 20), rng.uniform(0.95, 1.15))

    # Interior scenic Kamboja trees & mist bushes
    placed: list[tuple[float, float]] = []
    for _ in range(260):
        x = rng.uniform(220.0, 2980.0)
        y = rng.uniform(260.0, 3960.0)
        if not is_clear(x, y, road_pad=98.0):
            continue
        if any(math.hypot(x - px, y - py) < 118.0 for px, py in placed):
            continue
        placed.append((x, y))
        tex = rng.choices(["kamboja", "semak_kabut", "pohon_dusk"], weights=[45, 38, 17])[0]
        sc = rng.uniform(0.84, 1.04) if tex != "semak_kabut" else rng.uniform(0.76, 0.98)
        emit_foliage(tex, x, y, sc)

    return "\n".join(lines) + "\n"


def build_stage_tscn(geom: dict, ent: dict) -> str:
    ext_res = [
        ("Script", "res://scripts/stages/Stage03_PedepokanGirah.gd", "1_stage3"),
        ("PackedScene", "res://scenes/entities/PlayerTabib.tscn", "2_tabib"),
        ("PackedScene", "res://scenes/entities/PlayerBahula.tscn", "3_bahula"),
        ("PackedScene", "res://scenes/entities/VillagerPatient.tscn", "4_villager"),
        ("PackedScene", "res://scenes/entities/HerbNode.tscn", "5_herb"),
        ("PackedScene", "res://scenes/entities/EnemyMuridTeluh.tscn", "6_murid"),
        ("PackedScene", "res://scenes/entities/EnemyRohLipyakara.tscn", "7_roh"),
        ("PackedScene", "res://scenes/components/NorthGate.tscn", "8_gate"),
        ("PackedScene", "res://scenes/components/WoodenSignpost.tscn", "9_sign"),
        ("PackedScene", "res://scenes/components/QuestPointer.tscn", "10_ptr"),
        ("PackedScene", "res://scenes/components/ProxyCamera2D.tscn", "11_cam"),
        ("PackedScene", "res://scenes/components/AlchemyStation.tscn", "12_station"),
        ("PackedScene", "res://scenes/components/BatuSegel.tscn", "13_segel"),
        ("PackedScene", "res://scenes/entities/RatnaManggali.tscn", "14_ratna"),
        ("PackedScene", "res://scenes/ui/GameHUD.tscn", "15_hud"),
        ("PackedScene", "res://scenes/ui/AlchemyTableUI.tscn", "16_alchemy_ui"),
        ("PackedScene", "res://scenes/ui/LontarUsadaUI.tscn", "17_lontar_ui"),
        ("PackedScene", "res://scenes/stages/Stage03_Lingkungan.tscn", "18_lingkungan"),
        ("PackedScene", "res://scenes/components/Stage01Audio.tscn", "19_audio"),
    ]
    used_herbs = sorted({hid for _, hid, _, _ in ent["herbs"]})
    for hid in used_herbs:
        ext_res.append(("Texture2D", f"res://assets/stage01/girah/herbal/{hid}_siap.svg", f"herb_{hid}_siap"))
        ext_res.append(("Texture2D", f"res://assets/stage01/girah/herbal/{hid}_dipanen.svg", f"herb_{hid}_dipanen"))

    wall_segs = capsule_collision_segments(geom["wall_nw"], 20.0, 150.0) + capsule_collision_segments(
        geom["wall_ne"], 20.0, 150.0
    )

    sub_shapes = [
        ("RectangleShape2D_top", "RectangleShape2D", "size = Vector2(3280, 120)"),
        ("RectangleShape2D_bottom", "RectangleShape2D", "size = Vector2(3280, 160)"),
        ("RectangleShape2D_left", "RectangleShape2D", "size = Vector2(200, 4280)"),
        ("RectangleShape2D_right", "RectangleShape2D", "size = Vector2(200, 4280)"),
        ("RectangleShape2D_ngate_wing", "RectangleShape2D", "size = Vector2(230, 56)"),
        ("RectangleShape2D_rumah", "RectangleShape2D", "size = Vector2(192, 108)"),
        ("RectangleShape2D_pendapa", "RectangleShape2D", "size = Vector2(204, 112)"),
        ("RectangleShape2D_alchemy_col", "RectangleShape2D", "size = Vector2(124, 62)"),
        ("RectangleShape2D_rack_col", "RectangleShape2D", "size = Vector2(88, 38)"),
        ("RectangleShape2D_gate_pillar", "RectangleShape2D", "size = Vector2(70, 56)"),
        ("RectangleShape2D_gate_fog", "RectangleShape2D", "size = Vector2(184, 44)"),
        ("RectangleShape2D_gate_warn", "RectangleShape2D", "size = Vector2(190, 44)"),
    ]
    for i, (_, _, length, thick, _) in enumerate(wall_segs, 1):
        sub_shapes.append((f"WallSeg_{i:02d}", "RectangleShape2D", f"size = Vector2({fmt_f(length)}, {fmt_f(thick)})"))
    for i, (_, _, sc) in enumerate(ent["stones"], 1):
        sub_shapes.append((f"StoneCol_{i:02d}", "CapsuleShape2D", f"radius = {fmt_f(round(24.0 * sc, 1))}\nheight = {fmt_f(round(90.0 * sc, 1))}"))
    for i, (_, _, sc) in enumerate(ent["ruins"], 1):
        sub_shapes.append((f"RuinCol_{i:02d}", "CapsuleShape2D", f"radius = {fmt_f(round(24.0 * sc, 1))}\nheight = {fmt_f(round(154.0 * sc, 1))}"))

    lines = [f"[gd_scene load_steps={len(ext_res) + len(sub_shapes) + 1} format=3]", ""]
    for typ, path, rid in ext_res:
        lines.append(f'[ext_resource type="{typ}" path="{path}" id="{rid}"]')
    lines.append("")
    for sid, styp, body in sub_shapes:
        lines += [f'[sub_resource type="{styp}" id="{sid}"]', body, ""]

    lines += [
        '[node name="Stage03_PedepokanGirah" type="Node2D"]',
        'script = ExtResource("1_stage3")',
        "",
        '[node name="MapVisuals" type="Node2D" parent="."]',
        "z_index = -10",
        "",
        '[node name="Landmark_PelataranBarat" type="Node2D" parent="MapVisuals"]',
        "position = Vector2(680, 1340)",
        '[node name="Title" type="Label" parent="MapVisuals/Landmark_PelataranBarat"]',
        "offset_left = -220.0",
        "offset_right = 220.0",
        "offset_bottom = 32.0",
        'text = "PELATARAN SEGEL BARAT"',
        "horizontal_alignment = 1",
        "theme_override_colors/font_color = Color(0.92, 0.82, 1.0, 0.94)",
        "theme_override_colors/font_outline_color = Color(0.12, 0.06, 0.18, 1)",
        "theme_override_constants/outline_size = 4",
        "theme_override_font_sizes/font_size = 15",
        "",
        '[node name="Landmark_AltarPedepokan" type="Node2D" parent="MapVisuals"]',
        "position = Vector2(1600, 685)",
        '[node name="Title" type="Label" parent="MapVisuals/Landmark_AltarPedepokan"]',
        "offset_left = -240.0",
        "offset_right = 240.0",
        "offset_bottom = 32.0",
        'text = "ALTAR PEDEPOKAN CALON ARANG"',
        "horizontal_alignment = 1",
        "theme_override_colors/font_color = Color(0.98, 0.88, 0.56, 0.96)",
        "theme_override_colors/font_outline_color = Color(0.14, 0.06, 0.16, 1)",
        "theme_override_constants/outline_size = 4",
        "theme_override_font_sizes/font_size = 16",
        "",
        '[node name="Landmark_PelataranTimur" type="Node2D" parent="MapVisuals"]',
        "position = Vector2(2520, 1340)",
        '[node name="Title" type="Label" parent="MapVisuals/Landmark_PelataranTimur"]',
        "offset_left = -220.0",
        "offset_right = 220.0",
        "offset_bottom = 32.0",
        'text = "PELATARAN SEGEL TIMUR"',
        "horizontal_alignment = 1",
        "theme_override_colors/font_color = Color(0.92, 0.82, 1.0, 0.94)",
        "theme_override_colors/font_outline_color = Color(0.12, 0.06, 0.18, 1)",
        "theme_override_constants/outline_size = 4",
        "theme_override_font_sizes/font_size = 15",
        "",
        # World bounds
        '[node name="WorldBounds" type="StaticBody2D" parent="."]',
        "collision_layer = 1",
        "collision_mask = 0",
        '[node name="TopWall" type="CollisionShape2D" parent="WorldBounds"]',
        "position = Vector2(1600, 110)",
        'shape = SubResource("RectangleShape2D_top")',
        '[node name="BottomWall" type="CollisionShape2D" parent="WorldBounds"]',
        "position = Vector2(1600, 4125)",
        'shape = SubResource("RectangleShape2D_bottom")',
        '[node name="LeftWall" type="CollisionShape2D" parent="WorldBounds"]',
        "position = Vector2(95, 2110)",
        'shape = SubResource("RectangleShape2D_left")',
        '[node name="RightWall" type="CollisionShape2D" parent="WorldBounds"]',
        "position = Vector2(3105, 2110)",
        'shape = SubResource("RectangleShape2D_right")',
        '[node name="NorthGateWingL" type="CollisionShape2D" parent="WorldBounds"]',
        "position = Vector2(1410, 218)",
        'shape = SubResource("RectangleShape2D_ngate_wing")',
        '[node name="NorthGateWingR" type="CollisionShape2D" parent="WorldBounds"]',
        "position = Vector2(1790, 218)",
        'shape = SubResource("RectangleShape2D_ngate_wing")',
        '[node name="SouthGatePillarL" type="CollisionShape2D" parent="WorldBounds"]',
        "position = Vector2(1492, 4050)",
        'shape = SubResource("RectangleShape2D_gate_pillar")',
        '[node name="SouthGatePillarR" type="CollisionShape2D" parent="WorldBounds"]',
        "position = Vector2(1708, 4050)",
        'shape = SubResource("RectangleShape2D_gate_pillar")',
        "",
        # Pedepokan Stone Wall Collisions (Layer 1 + solid Gate Pillars overlapping walls with ZERO gap!)
        '[node name="PedepokanWallCollision" type="StaticBody2D" parent="."]',
        "collision_layer = 1",
        "collision_mask = 0",
    ]
    for i, (cx, cy, _, _, rot) in enumerate(wall_segs, 1):
        lines += [
            f'[node name="WallCol{i:02d}" type="CollisionShape2D" parent="PedepokanWallCollision"]',
            f"position = Vector2({fmt_f(cx)}, {fmt_f(cy)})",
            f"rotation = {rot:.4f}",
            f'shape = SubResource("WallSeg_{i:02d}")',
        ]
    lines += [
        '[node name="GatePillarLeft" type="CollisionShape2D" parent="PedepokanWallCollision"]',
        f"position = Vector2(1492, {fmt_f(WALL_GATE_Y)})",
        'shape = SubResource("RectangleShape2D_gate_pillar")',
        '[node name="GatePillarRight" type="CollisionShape2D" parent="PedepokanWallCollision"]',
        f"position = Vector2(1708, {fmt_f(WALL_GATE_Y)})",
        'shape = SubResource("RectangleShape2D_gate_pillar")',
        "",
        # Buildings, Meja Alkimia & Herb Racks Collisions (Layer 1)
        '[node name="GirahBuildingsCollision" type="StaticBody2D" parent="."]',
        "collision_layer = 1",
        "collision_mask = 0",
    ]
    for bname, tex, _, (ccx, ccy), _ in ent["buildings"]:
        sh = "RectangleShape2D_pendapa" if tex == "pendapa_ratna" else "RectangleShape2D_rumah"
        lines += [
            f'[node name="{bname}Col" type="CollisionShape2D" parent="GirahBuildingsCollision"]',
            f"position = Vector2({fmt_f(ccx)}, {fmt_f(ccy)})",
            f'shape = SubResource("{sh}")',
        ]
    lines += [
        '[node name="AlchemyTableCol" type="CollisionShape2D" parent="GirahBuildingsCollision"]',
        f"position = Vector2({fmt_f(ent['alchemy_pos'][0])}, {fmt_f(ent['alchemy_pos'][1])})",
        'shape = SubResource("RectangleShape2D_alchemy_col")',
    ]
    for i, (rx, ry) in enumerate(ent["racks"], 1):
        lines += [
            f'[node name="RakCol{i:02d}" type="CollisionShape2D" parent="GirahBuildingsCollision"]',
            f"position = Vector2({fmt_f(rx)}, {fmt_f(ry - 8.0)})",
            'shape = SubResource("RectangleShape2D_rack_col")',
        ]

    lines += [
        "",
        # Solid Candi Boulders & Stone Ruins Collisions (Layer 1)
        '[node name="RocksAndRuinsCollision" type="StaticBody2D" parent="."]',
        "collision_layer = 1",
        "collision_mask = 0",
    ]
    for i, (sx, sy, sc) in enumerate(ent["stones"], 1):
        lines += [
            f'[node name="BatuCandiCol{i:02d}" type="CollisionShape2D" parent="RocksAndRuinsCollision"]',
            f"position = Vector2({fmt_f(sx)}, {fmt_f(sy - 16.0 * sc)})",
            "rotation = 1.5708",
            f'shape = SubResource("StoneCol_{i:02d}")',
        ]
    for i, (rx, ry, sc) in enumerate(ent["ruins"], 1):
        lines += [
            f'[node name="ReruntuhanCol{i:02d}" type="CollisionShape2D" parent="RocksAndRuinsCollision"]',
            f"position = Vector2({fmt_f(rx)}, {fmt_f(ry - 6.0 * sc)})",
            "rotation = 1.5708",
            f'shape = SubResource("RuinCol_{i:02d}")',
        ]

    lines += [
        "",
        # FogBarrier at Gerbang Pedepokan (1600, 2460) — Layer 2 blocks Tabib Wira only, zero side gaps!
        '[node name="FogBarrier" type="StaticBody2D" parent="."]',
        f"position = Vector2(1600, {fmt_f(WALL_GATE_Y)})",
        "collision_layer = 2",
        "collision_mask = 0",
        '[node name="PedepokanGateBlocker" type="CollisionShape2D" parent="FogBarrier"]',
        'shape = SubResource("RectangleShape2D_gate_fog")',
        '[node name="FogWarningZone" type="Area2D" parent="FogBarrier"]',
        "collision_layer = 0",
        "collision_mask = 4",
        '[node name="WarnGate" type="CollisionShape2D" parent="FogBarrier/FogWarningZone"]',
        "position = Vector2(0, 26)",
        'shape = SubResource("RectangleShape2D_gate_warn")',
        "",
        # AlchemyStation (Meja Alkimia Posko di ceruk timur)
        '[node name="AlchemyStation" parent="." instance=ExtResource("12_station")]',
        f"position = Vector2({fmt_f(ent['alchemy_pos'][0])}, {fmt_f(ent['alchemy_pos'][1])})",
        "",
        # NPC Ratna Manggali (di Pendapa Barat)
        '[node name="RatnaManggali" parent="." instance=ExtResource("14_ratna")]',
        f"position = Vector2({fmt_f(ent['ratna_pos'][0])}, {fmt_f(ent['ratna_pos'][1])})",
        "",
        # NorthGate -> Stage 4
        '[node name="NorthGate" parent="." instance=ExtResource("8_gate")]',
        "position = Vector2(1600, 225)",
        'target_stage_label = "STAGE 4"',
        'target_stage_name = "Setra Gandamayu & Altar Durga"',
        'current_region_name = "Inti Desa Girah & Pedepokan"',
        "",
        '[node name="Signposts" type="Node2D" parent="."]',
    ]
    for sname, (sx, sy), title, short, detail in ent["signposts"]:
        lines += [
            f'[node name="{sname}" parent="Signposts" instance=ExtResource("9_sign")]',
            f"position = Vector2({fmt_f(sx)}, {fmt_f(sy)})",
            f'sign_title = "{title}"',
            f'short_label = "{short}"',
            f'detail_text = "{detail}"',
            "",
        ]

    lines.append('[node name="Patients" type="Node2D" parent="."]')
    for pname, pid, disp, (px, py), syms in ent["patients"]:
        sym_str = ", ".join(f'"{s}"' for s in syms)
        lines += [
            f'[node name="{pname}" parent="Patients" instance=ExtResource("4_villager")]',
            f"position = Vector2({fmt_f(px)}, {fmt_f(py)})",
            f'patient_id = "{pid}"',
            f'patient_name = "{disp}"',
            f"initial_symptoms = PackedStringArray({sym_str})",
            "",
        ]

    lines.append('[node name="Seals" type="Node2D" parent="."]')
    for sname, sid, label, (sx, sy) in ent["seals"]:
        lines += [
            f'[node name="{sname}" parent="Seals" instance=ExtResource("13_segel")]',
            f"position = Vector2({fmt_f(sx)}, {fmt_f(sy)})",
            f"seal_id = {sid}",
            f'seal_name = "{label}"',
            "",
        ]

    lines.append('[node name="Herbs" type="Node2D" parent="."]')
    for hname, hid, (hx, hy), is_danger in ent["herbs"]:
        lines += [
            f'[node name="{hname}" parent="Herbs" instance=ExtResource("5_herb")]',
            f"position = Vector2({fmt_f(hx)}, {fmt_f(hy)})",
            f'herb_id = "{hid}"',
            f"is_danger_zone = {'true' if is_danger else 'false'}",
            f'ready_texture = ExtResource("herb_{hid}_siap")',
            f'harvested_texture = ExtResource("herb_{hid}_dipanen")',
            "",
        ]

    lines.append('[node name="Enemies" type="Node2D" parent="."]')
    for ename, etype, disp, (ex, ey) in ent["enemies"]:
        inst = "6_murid" if etype == "murid" else "7_roh"
        lines += [
            f'[node name="{ename}" parent="Enemies" instance=ExtResource("{inst}")] ',
            f"position = Vector2({fmt_f(ex)}, {fmt_f(ey)})",
            f'enemy_name = "{disp}"',
            "danger_zone_max_y = 2410.0",
            "",
        ]

    lines += [
        '[node name="Entities" type="Node2D" parent="."]',
        "y_sort_enabled = true",
        "",
        '[node name="LingkunganGirahInti" parent="Entities" instance=ExtResource("18_lingkungan")]',
        "",
        '[node name="PlayerTabib" parent="Entities" instance=ExtResource("2_tabib")]',
        f"position = Vector2({fmt_f(ent['spawn_wira'][0])}, {fmt_f(ent['spawn_wira'][1])})",
        "",
        '[node name="PlayerBahula" parent="Entities" instance=ExtResource("3_bahula")]',
        f"position = Vector2({fmt_f(ent['spawn_bahula'][0])}, {fmt_f(ent['spawn_bahula'][1])})",
        "",
        '[node name="QuestPointer" parent="." instance=ExtResource("10_ptr")]',
        '[node name="ProxyCamera2D" parent="." instance=ExtResource("11_cam")]',
        f"position = Vector2({fmt_f(ent['spawn_wira'][0])}, {fmt_f(ent['spawn_wira'][1])})",
        "",
        '[node name="GameHUD" parent="." instance=ExtResource("15_hud")]',
        "use_lontar_style = true",
        '[node name="AlchemyTableUI" parent="." instance=ExtResource("16_alchemy_ui")]',
        "use_lontar_style = true",
        '[node name="LontarUsadaUI" parent="." instance=ExtResource("17_lontar_ui")]',
        "use_lontar_style = true",
        '[node name="Stage01Audio" parent="." instance=ExtResource("19_audio")]',
        "",
    ]
    return "\n".join(lines) + "\n"


def main() -> None:
    geom = stage3_geometry()
    ent = stage3_entities()
    OUT_LING.write_text(build_lingkungan_tscn(geom, ent), encoding="utf-8")
    OUT_STAGE.write_text(build_stage_tscn(geom, ent), encoding="utf-8")
    print(f"Wrote {OUT_LING} ({OUT_LING.stat().st_size} bytes)")
    print(f"Wrote {OUT_STAGE} ({OUT_STAGE.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
