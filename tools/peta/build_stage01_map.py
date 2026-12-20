"""Build the redesigned organic Stage 1 map scenes for Husada Girah:
  - scenes/stages/Stage01_Lingkungan.tscn
  - scenes/stages/Stage01_DesaGirah.tscn

Faithfully implements the redesigned Stage 1 layout (3200 x 4220) using existing
Girah SVG assets plus matching village palisade fence, village gate, and curved
continuous river SVGs, with exact collision alignment and automatic obstacle
clearance for all vegetation and props.
"""
from __future__ import annotations

import math
import random
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
LINGKUNGAN_PATH = ROOT / "scenes" / "stages" / "Stage01_Lingkungan.tscn"
STAGE_PATH = ROOT / "scenes" / "stages" / "Stage01_DesaGirah.tscn"

MAP_W = 3200.0
MAP_H = 4220.0
VILLAGE_GATE = (1600.0, 2610.0)


def fmt(v: float) -> str:
    s = f"{v:.1f}"
    return s[:-2] if s.endswith(".0") else s


def pack_vec2(pts: list[tuple[float, float]]) -> str:
    return ", ".join(f"{fmt(x)}, {fmt(y)}" for x, y in pts)


def catmull_rom(
    pts: list[tuple[float, float]], samples_per_seg: int = 10, closed: bool = False
) -> list[tuple[float, float]]:
    if len(pts) < 2:
        return list(pts)
    n = len(pts)
    out: list[tuple[float, float]] = []
    segs = n if closed else n - 1
    for i in range(segs):
        p0 = pts[(i - 1) % n] if closed else pts[max(0, i - 1)]
        p1 = pts[i % n]
        p2 = pts[(i + 1) % n]
        p3 = pts[(i + 2) % n] if closed else pts[min(n - 1, i + 2)]
        steps = samples_per_seg
        for s in range(steps):
            t = s / steps
            t2 = t * t
            t3 = t2 * t
            x = 0.5 * (
                (2 * p1[0])
                + (-p0[0] + p2[0]) * t
                + (2 * p0[0] - 5 * p1[0] + 4 * p2[0] - p3[0]) * t2
                + (-p0[0] + 3 * p1[0] - 3 * p2[0] + p3[0]) * t3
            )
            y = 0.5 * (
                (2 * p1[1])
                + (-p0[1] + p2[1]) * t
                + (2 * p0[1] - 5 * p1[1] + 4 * p2[1] - p3[1]) * t2
                + (-p0[1] + 3 * p1[1] - 3 * p2[1] + p3[1]) * t3
            )
            out.append((x, y))
    if not closed:
        out.append(pts[-1])
    return out


def ribbon_polygon(
    center: list[tuple[float, float]], half_width: float, cap_round: bool = True
) -> tuple[list[tuple[float, float]], list[tuple[float, float]], list[tuple[float, float]]]:
    """Return (closed_polygon, left_edge, right_edge) for an open polyline."""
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


def sample_polyline_by_step(
    pts: list[tuple[float, float]], step: float
) -> list[tuple[float, float, float]]:
    """Return evenly spaced (x, y, tangent_angle) samples along polyline."""
    cum = [0.0]
    for i in range(1, len(pts)):
        cum.append(cum[-1] + math.hypot(pts[i][0] - pts[i - 1][0], pts[i][1] - pts[i - 1][1]))
    total = cum[-1]
    if total < 1.0:
        return []
    count = max(2, int(round(total / step)) + 1)
    out = []
    idx = 0
    for k in range(count):
        target = total * k / (count - 1)
        while idx < len(cum) - 2 and cum[idx + 1] < target:
            idx += 1
        seg_len = max(1e-6, cum[idx + 1] - cum[idx])
        u = (target - cum[idx]) / seg_len
        x = pts[idx][0] + (pts[idx + 1][0] - pts[idx][0]) * u
        y = pts[idx][1] + (pts[idx + 1][1] - pts[idx][1]) * u
        ang = math.atan2(pts[idx + 1][1] - pts[idx][1], pts[idx + 1][0] - pts[idx][0])
        out.append((x, y, ang))
    return out


def capsule_collision_segments(
    pts: list[tuple[float, float]], half_thick: float, max_seg_len: float = 160.0
) -> list[tuple[float, float, float, float, float]]:
    """Convert polyline into rotated RectangleShape2D tuples (cx, cy, length, thickness, rot_rad)."""
    sampled = sample_polyline_by_step(pts, max_seg_len)
    segs = []
    for i in range(len(sampled) - 1):
        x1, y1, _ = sampled[i]
        x2, y2, _ = sampled[i + 1]
        cx, cy = (x1 + x2) * 0.5, (y1 + y2) * 0.5
        length = math.hypot(x2 - x1, y2 - y1) + half_thick * 0.9
        rot = math.atan2(y2 - y1, x2 - x1)
        segs.append((cx, cy, length, half_thick * 2.0, rot))
    return segs


def build_geometry() -> dict:
    # 1. Curved continuous river centerline (upper-right -> 2 bridges -> hugs east village fence -> bottom-right)
    river_ctrl = [
        (3660.0, 400.0),
        (3380.0, 560.0),
        (3160.0, 720.0),
        (2940.0, 920.0),
        (2700.0, 1120.0),
        (2520.0, 1320.0),
        (2468.0, 1520.0),
        (2465.0, 1650.0),
        (2468.0, 1850.0),
        (2465.0, 2050.0),
        (2468.0, 2190.0),
        (2515.0, 2460.0),
        (2615.0, 2760.0),
        (2690.0, 3080.0),
        (2675.0, 3420.0),
        (2575.0, 3740.0),
        (2465.0, 4040.0),
        (2390.0, 4340.0),
        (2340.0, 4640.0),
    ]
    river_center = catmull_rom(river_ctrl, samples_per_seg=6)
    river_poly, river_left, river_right = ribbon_polygon(river_center, half_width=68.0, cap_round=False)

    # River collision segments (3 pieces leaving clean gaps at Jembatan Utara y=1580 & Jembatan Selatan y=2110)
    river_n_pts = [p for p in river_center if p[1] <= 1515.0] + [(2465.0, 1515.0)]
    river_m_pts = [(2465.0, 1645.0)] + [p for p in river_center if 1650.0 <= p[1] <= 2045.0] + [(2465.0, 2045.0)]
    river_s_pts = [(2465.0, 2175.0)] + [p for p in river_center if p[1] >= 2180.0]

    # 2. Village palisade fence curves (North-West arc, North-East + East arc, South fence)
    # Gate sits cleanly at (1600, 2610) with clear walkable gap x = 1525..1675
    fence_nw_ctrl = [
        (110.0, 2710.0),
        (460.0, 2685.0),
        (860.0, 2645.0),
        (1220.0, 2618.0),
        (1470.0, 2610.0),
    ]
    fence_ne_east_ctrl = [
        (1730.0, 2610.0),
        (1980.0, 2635.0),
        (2210.0, 2735.0),
        (2345.0, 2930.0),
        (2405.0, 3220.0),
        (2395.0, 3550.0),
        (2315.0, 3860.0),
        (2185.0, 4050.0),
    ]
    fence_south_ctrl = [
        (2185.0, 4050.0),
        (1760.0, 4058.0),
        (1340.0, 4055.0),
    ]
    fence_nw = catmull_rom(fence_nw_ctrl, samples_per_seg=6)
    fence_ne = catmull_rom(fence_ne_east_ctrl, samples_per_seg=6)
    fence_s = catmull_rom(fence_south_ctrl, samples_per_seg=5)

    # Village safe zone interior polygon (for GameManager.is_position_in_village & Minimap)
    village_safe_poly = (
        [(100.0, 2710.0)]
        + fence_nw[1:]
        + [(1600.0, 2625.0)]
        + fence_ne
        + [(2185.0, 4065.0), (1320.0, 4070.0), (100.0, 4070.0)]
    )

    # Village ground biome visual polygon (extends naturally past the river to bottom-right bank like the denah)
    village_ground_top = catmull_rom(
        [
            (-320.0, 2720.0),
            (160.0, 2705.0),
            (720.0, 2655.0),
            (1320.0, 2615.0),
            (1600.0, 2608.0),
            (1960.0, 2635.0),
            (2260.0, 2760.0),
            (2560.0, 2835.0),
            (2960.0, 2860.0),
            (3520.0, 2880.0),
        ],
        samples_per_seg=5,
    )
    village_ground_poly = village_ground_top + [(3520.0, 4540.0), (-320.0, 4540.0)]

    # 3. Village organic loop roads (entering from Jam 8, smooth loop, gate connector, SE house hook)
    v_entry = catmull_rom([(-160.0, 3360.0), (180.0, 3395.0), (490.0, 3440.0), (775.0, 3425.0)], 6)
    v_loop_west_north = catmull_rom(
        [
            (940.0, 3640.0),
            (785.0, 3535.0),
            (765.0, 3360.0),
            (830.0, 3150.0),
            (1060.0, 3045.0),
            (1340.0, 3025.0),
            (1585.0, 3060.0),
            (1720.0, 3190.0),
        ],
        7,
    )
    v_loop_east_south = catmull_rom(
        [
            (1585.0, 3060.0),
            (1750.0, 3230.0),
            (1760.0, 3470.0),
            (1625.0, 3645.0),
            (1320.0, 3688.0),
            (980.0, 3655.0),
            (800.0, 3545.0),
            (765.0, 3380.0),
        ],
        7,
    )
    v_gate_road = catmull_rom([(1460.0, 3035.0), (1565.0, 2910.0), (1598.0, 2750.0), (1600.0, 2608.0)], 6)
    v_se_hook = catmull_rom([(1640.0, 3640.0), (1765.0, 3760.0), (1915.0, 3755.0), (1975.0, 3695.0)], 5)

    # 4. Forest organic loop roads (NO straight 90-degree PCB corridors!)
    f_south_trunk = catmull_rom([(1600.0, 2612.0), (1602.0, 2410.0), (1600.0, 2180.0)], 5)
    f_west_loop = catmull_rom(
        [
            (1600.0, 2180.0),
            (1310.0, 2135.0),
            (950.0, 2115.0),
            (790.0, 1980.0),
            (770.0, 1660.0),
            (785.0, 1260.0),
            (920.0, 1085.0),
            (1260.0, 1055.0),
            (1510.0, 965.0),
            (1595.0, 775.0),
        ],
        7,
    )
    f_ruin_spur = catmull_rom([(800.0, 1180.0), (680.0, 1010.0), (545.0, 845.0), (440.0, 680.0)], 5)
    f_east_south = catmull_rom([(1600.0, 2180.0), (1880.0, 2125.0), (2160.0, 2110.0), (2415.0, 2110.0)], 6)
    f_east_river_loop = catmull_rom(
        [
            (2515.0, 2110.0),
            (2680.0, 2080.0),
            (2745.0, 1940.0),
            (2745.0, 1740.0),
            (2680.0, 1610.0),
            (2515.0, 1580.0),
        ],
        6,
    )
    f_east_north_loop = catmull_rom(
        [
            (2415.0, 1580.0),
            (2150.0, 1565.0),
            (1995.0, 1445.0),
            (2040.0, 1245.0),
            (2250.0, 1030.0),
            (2470.0, 815.0),
            (2540.0, 610.0),
            (2410.0, 455.0),
            (2120.0, 450.0),
            (1840.0, 560.0),
            (1600.0, 600.0),
        ],
        7,
    )
    f_north_trunk = catmull_rom([(1598.0, 820.0), (1600.0, 580.0), (1600.0, 360.0), (1600.0, 225.0)], 6)

    village_roads = [
        ("JalanDesaMasuk", v_entry, 54.0),
        ("JalanDesaBarat", v_loop_west_north, 56.0),
        ("JalanDesaTimur", v_loop_east_south, 56.0),
        ("JalanDesaGerbang", v_gate_road, 60.0),
        ("JalanDesaTenggara", v_se_hook, 44.0),
    ]
    forest_roads = [
        ("JalanHutanGerbang", f_south_trunk, 58.0),
        ("JalanHutanBarat", f_west_loop, 50.0),
        ("JalanHutanReruntuhan", f_ruin_spur, 42.0),
        ("JalanHutanTimurSelatan", f_east_south, 50.0),
        ("JalanHutanSeberangSungai", f_east_river_loop, 48.0),
        ("JalanHutanSarang", f_east_north_loop, 50.0),
        ("JalanHutanUtara", f_north_trunk, 58.0),
    ]

    # 5. Houses (6 village buildings matching the redesigned denah!)
    # Each entry: (name, sprite_tex, center_x, base_y, col_w, col_h, scale_x, scale_y, has_bedeng)
    houses = [
        ("Rumah01", "rumah", 560.0, 3240.0, 180.0, 110.0, 1.0, 1.0, True),       # Rumah Mbok Sari (mid-left)
        ("Rumah02", "rumah", 1060.0, 2900.0, 180.0, 110.0, 1.0, 1.0, True),      # Rumah Pak Kartono (top-left)
        ("Rumah03", "rumah_teduh", 1970.0, 3220.0, 180.0, 110.0, 1.0, 1.0, True),# Rumah Kang Jaka (mid-right)
        ("Rumah04", "rumah_teduh", 620.0, 3640.0, 180.0, 110.0, 1.0, 1.0, True), # Rumah Nyi Warni (bottom-left)
        ("Rumah05", "balai", 1260.0, 3915.0, 210.0, 120.0, 1.17, 1.09, False),   # Balai Desa Girah (bottom-center)
        ("Rumah06", "rumah", 1970.0, 3640.0, 180.0, 110.0, 1.0, 1.0, True),      # Rumah Peramu Jamu (bottom-right)
    ]

    well_pos = (1260.0, 3350.0)

    # 6. Entities & landmarks (for automatic vegetation clearance checks)
    patients = [
        ("Patient01_Kartono", (1080.0, 2975.0), "patient_1", "Pak Kartono", ["demam_panas", "mual_perut"]),
        ("Patient02_Sari", (660.0, 3315.0), "patient_2", "Mbok Sari", ["batuk_kabut", "luka_ruam"]),
        ("Patient03_Warni", (730.0, 3720.0), "patient_3", "Nyi Warni", ["menggigil_beku", "bengkak_sendi"]),
        ("Patient04_Jaka", (1860.0, 3310.0), "patient_4", "Kang Jaka", ["demam_panas", "racun_darah", "igau_resah"]),
    ]
    herbs = [
        ("Herb01_KunyitDesa", (410.0, 3310.0), "kunyit", False),
        ("Herb02_AsamJawaDesa", (1805.0, 3695.0), "asam_jawa", False),
        ("Herb03_TemulawakSungai", (2220.0, 1490.0), "temulawak", True),
        ("Herb04_PegaganSungai", (2790.0, 1620.0), "pegagan", True),
        ("Herb05_MeniranSungai", (2790.0, 2060.0), "meniran", True),
        ("Herb06_JaheMerahBambu", (460.0, 1640.0), "jahe_merah", True),
        ("Herb07_DaunSirihBambu", (1040.0, 1720.0), "daun_sirih", True),
        ("Herb08_KencurBambu", (540.0, 2240.0), "kencur", True),
        ("Herb09_AkarAlangReruntuhan", (400.0, 560.0), "akar_alang_alang", True),
        ("Herb10_SambilotoReruntuhan", (920.0, 520.0), "sambiloto", True),
        ("Herb11_MelatiReruntuhan", (610.0, 920.0), "bunga_melati", True),
        ("Herb12_SambilotoSarang", (2340.0, 580.0), "sambiloto", True),
        ("Herb13_KecubungSarang", (2760.0, 620.0), "biji_kecubung", True),
        ("Herb14_SeraiSarang", (2120.0, 920.0), "serai_wangi", True),
    ]
    enemies = [
        ("Boar01_BambuUtara", "boar", (560.0, 1780.0), "Babi Hutan Liar", 50),
        ("Boar02_BambuSelatan", "boar", (1020.0, 2220.0), "Babi Hutan Liar", 50),
        ("Boar03_SarangBarat", "boar", (2210.0, 740.0), "Babi Hutan Liar", 55),
        ("Boar04_SarangTimur", "boar", (2620.0, 780.0), "Babi Hutan Liar", 55),
        ("Snake01_SungaiBarat", "snake", (2180.0, 1860.0), "Ular Berbisa", 28),
        ("Snake02_SungaiTimur", "snake", (2780.0, 1840.0), "Ular Berbisa", 28),
        ("Snake03_ReruntuhanUtara", "snake", (640.0, 540.0), "Ular Berbisa", 30),
        ("Snake04_ReruntuhanSelatan", "snake", (980.0, 820.0), "Ular Berbisa", 30),
    ]
    ruins = [
        (330.0, 440.0, 1.05),
        (960.0, 420.0, 1.15),
        (430.0, 880.0, 0.94),
        (980.0, 760.0, 0.80),
        (650.0, 490.0, 0.74),
        (295.0, 960.0, 0.70),
        (1140.0, 860.0, 0.68),
    ]
    nests = [
        (2310.0, 600.0, 1.15),
        (2710.0, 790.0, 1.35),
        (2850.0, 430.0, 0.92),
        (1990.0, 780.0, 0.88),
    ]
    signposts = [
        (
            "Sign01_BalaiDesa",
            (1425.0, 3600.0),
            "Papan Balai Desa Girah",
            "↗ Gerbang Desa",
            "Starter Pack Anda (Kunyit x2, Asam Jawa x2) cukup untuk mengobati Pak Kartono di utara lingkaran desa! Tekan [R] untuk meracik di Kuali Portabel, dan [Tab] untuk mengutus Mpu Bahula ke hutan.",
        ),
        (
            "Sign02_PerbatasanHutan",
            (1465.0, 2725.0),
            "Papan Gerbang Desa Girah",
            "↑ Hutan Girah [Tab]",
            "Pagar kayu ini melindungi Desa Girah dari hewan buas. Selama wabah aktif, hanya Mpu Bahula [Tab] yang dapat melintasi Gerbang Desa ke hutan. Setelah 4/4 warga sembuh, Gerbang Desa & Gerbang Utara akan terbuka!",
        ),
        (
            "Sign03_SimpangHutanSelatan",
            (1600.0, 2060.0),
            "Papan Simpang Hutan Selatan",
            "← Bambu • Sungai →",
            "BARAT: Rumpun Bambu Lebat (Jahe Merah, Daun Sirih, Kencur — dijaga Babi Hutan). TIMUR: Tepi Sungai & 2 Jembatan Kayu (Temulawak, Pegagan, Meniran — dijaga Ular Berbisa).",
        ),
        (
            "Sign04_SimpangHutanUtara",
            (1460.0, 760.0),
            "Papan Simpang Hutan Dalam",
            "← Reruntuhan • Sarang →",
            "BARAT: Reruntuhan Batu Tua (Sambiloto, Akar Alang-Alang, Melati — dijaga Ular Berbisa). TIMUR: Sarang Babi Hutan (Sambiloto, Kecubung [! TOKSIK], Serai — dijaga Babi Hutan). Lurus utara: Gerbang Stage 2.",
        ),
        (
            "Sign05_JembatanSungai",
            (2260.0, 2215.0),
            "Papan Jembatan Sungai Girah",
            "→ Seberang Sungai",
            "Seberangi Jembatan Selatan untuk memetik Meniran & Pegagan di tepi timur sungai, lalu kembali lewat Jembatan Utara menuju Sarang Babi Hutan!",
        ),
    ]

    return {
        "river_center": river_center,
        "river_poly": river_poly,
        "river_left": river_left,
        "river_right": river_right,
        "river_n_pts": river_n_pts,
        "river_m_pts": river_m_pts,
        "river_s_pts": river_s_pts,
        "fence_nw": fence_nw,
        "fence_ne": fence_ne,
        "fence_s": fence_s,
        "village_safe_poly": village_safe_poly,
        "village_ground_top": village_ground_top,
        "village_ground_poly": village_ground_poly,
        "village_roads": village_roads,
        "forest_roads": forest_roads,
        "houses": houses,
        "well_pos": well_pos,
        "patients": patients,
        "herbs": herbs,
        "enemies": enemies,
        "ruins": ruins,
        "nests": nests,
        "signposts": signposts,
    }


def make_organic_blob(cx: float, cy: float, rx: float, ry: float, seed: int, pts: int = 36) -> list[tuple[float, float]]:
    rng = random.Random(seed)
    phases = [rng.uniform(0, math.tau) for _ in range(3)]
    out = []
    for i in range(pts):
        a = i * math.tau / pts
        mod = 1.0 + 0.11 * math.sin(a * 3 + phases[0]) + 0.06 * math.cos(a * 5 + phases[1]) + 0.04 * math.sin(a * 7 + phases[2])
        out.append((cx + math.cos(a) * rx * mod, cy + math.sin(a) * ry * mod))
    return out


def build_lingkungan_tscn(g: dict) -> str:
    lines: list[str] = []
    lines.append('[gd_scene load_steps=26 format=3]')
    lines.append('')
    lines.append('[ext_resource type="Script" path="res://scripts/stages/Stage01_Lingkungan.gd" id="layout"]')
    lines.append('[ext_resource type="Texture2D" path="res://assets/stage01/girah/lingkungan/tanah_hutan.svg" id="tanah_hutan"]')
    lines.append('[ext_resource type="Texture2D" path="res://assets/stage01/girah/lingkungan/tanah_desa.svg" id="tanah_desa"]')
    lines.append('[ext_resource type="Texture2D" path="res://assets/stage01/girah/lingkungan/jalan_hutan.svg" id="jalan_hutan"]')
    lines.append('[ext_resource type="Texture2D" path="res://assets/stage01/girah/lingkungan/jalan_desa.svg" id="jalan_desa"]')
    lines.append('[ext_resource type="Texture2D" path="res://assets/stage01/girah/lingkungan/air_sungai.svg" id="air_sungai"]')
    lines.append('[ext_resource type="Texture2D" path="res://assets/stage01/girah/lingkungan/jembatan.svg" id="jembatan"]')
    lines.append('[ext_resource type="Texture2D" path="res://assets/stage01/girah/lingkungan/pagar_jembatan.svg" id="pagar_jembatan"]')
    lines.append('[ext_resource type="Texture2D" path="res://assets/preview/girah/rumah.svg" id="rumah"]')
    lines.append('[ext_resource type="Texture2D" path="res://assets/preview/girah/pelita.svg" id="pelita"]')
    lines.append('[ext_resource type="Texture2D" path="res://assets/preview/girah/kebun_obat.svg" id="kebun_obat"]')
    lines.append('[ext_resource type="Texture2D" path="res://assets/preview/girah/pelataran.svg" id="pelataran"]')
    lines.append('[ext_resource type="Texture2D" path="res://assets/stage01/girah/lingkungan/rumah_teduh.svg" id="rumah_teduh"]')
    lines.append('[ext_resource type="Texture2D" path="res://assets/stage01/girah/lingkungan/balai.svg" id="balai"]')
    lines.append('[ext_resource type="Texture2D" path="res://assets/stage01/girah/lingkungan/sumur_desa.svg" id="sumur_desa"]')
    lines.append('[ext_resource type="Texture2D" path="res://assets/stage01/girah/lingkungan/reruntuhan.svg" id="reruntuhan"]')
    lines.append('[ext_resource type="Texture2D" path="res://assets/stage01/girah/lingkungan/sarang.svg" id="sarang"]')
    lines.append('[ext_resource type="Texture2D" path="res://assets/stage01/girah/lingkungan/bambu.svg" id="bambu"]')
    lines.append('[ext_resource type="Texture2D" path="res://assets/stage01/girah/lingkungan/semak.svg" id="semak"]')
    lines.append('[ext_resource type="Texture2D" path="res://assets/stage01/girah/lingkungan/pohon.svg" id="pohon"]')
    lines.append('[ext_resource type="Texture2D" path="res://assets/stage01/girah/lingkungan/pisang.svg" id="pisang"]')
    lines.append('[ext_resource type="Texture2D" path="res://assets/stage01/girah/lingkungan/pagar_desa.svg" id="pagar_desa"]')
    lines.append('[ext_resource type="Texture2D" path="res://assets/stage01/girah/lingkungan/pagar_desa_tegak.svg" id="pagar_desa_tegak"]')
    lines.append('[ext_resource type="Texture2D" path="res://assets/stage01/girah/lingkungan/gerbang_desa.svg" id="gerbang_desa"]')
    lines.append('')
    lines.append('[node name="LingkunganGirah" type="Node2D"]')
    lines.append('script = ExtResource("layout")')
    lines.append('y_sort_enabled = true')
    lines.append('')
    lines.append('[node name="Lantai" type="Node2D" parent="."]')
    lines.append('z_index = -10')
    lines.append('')

    # Forest base ground (extended beyond camera limits so void never appears)
    base_pts = [(-360.0, -360.0), (3560.0, -360.0), (3560.0, 4580.0), (-360.0, 4580.0)]
    bstr = pack_vec2(base_pts)
    lines.extend([
        '[node name="TanahHutan" type="Polygon2D" parent="Lantai"]',
        f'polygon = PackedVector2Array({bstr})',
        f'uv = PackedVector2Array({bstr})',
        'texture = ExtResource("tanah_hutan")',
        'texture_repeat = 2',
        '',
    ])

    # Curved village biome ground + soft grass transition seam
    vg_str = pack_vec2(g["village_ground_poly"])
    lines.extend([
        '[node name="TanahDesa" type="Polygon2D" parent="Lantai"]',
        f'polygon = PackedVector2Array({vg_str})',
        f'uv = PackedVector2Array({vg_str})',
        'texture = ExtResource("tanah_desa")',
        'texture_repeat = 2',
        '',
        '[node name="TransisiBioma" type="Line2D" parent="Lantai"]',
        f'points = PackedVector2Array({pack_vec2(g["village_ground_top"])})',
        'width = 46.0',
        '',
    ])

    # Hidden reference polygon for GameManager.is_position_in_village & Minimap safe-zone
    vs_str = pack_vec2(g["village_safe_poly"])
    lines.extend([
        '[node name="ZonaDesaRef" type="Polygon2D" parent="Lantai"]',
        'visible = false',
        f'polygon = PackedVector2Array({vs_str})',
        '',
    ])

    # Subtle landmark ground patches (4 forest zones)
    blobs = [
        ("TanahLandmark1", make_organic_blob(660, 720, 460, 360, 11), "Color(0.3922, 0.4196, 0.349, 0.42)"),
        ("TanahLandmark2", make_organic_blob(2420, 700, 470, 350, 22), "Color(0.4275, 0.3922, 0.3176, 0.42)"),
        ("TanahLandmark3", make_organic_blob(690, 1860, 450, 430, 33), "Color(0.3294, 0.3922, 0.3059, 0.42)"),
        ("TanahLandmark4", make_organic_blob(2490, 1860, 470, 490, 44), "Color(0.3961, 0.4392, 0.349, 0.42)"),
    ]
    for bname, bpts, bcol in blobs:
        lines.extend([
            f'[node name="{bname}" type="Polygon2D" parent="Lantai"]',
            f'polygon = PackedVector2Array({pack_vec2(bpts)})',
            f'color = {bcol}',
            '',
        ])

    # Forest roads container
    lines.append('[node name="JalanHutan" type="Node2D" parent="Lantai"]')
    lines.append('')
    for rname, rpts, hw in g["forest_roads"]:
        use_cap = rname != "JalanHutanGerbang"
        poly, _, _ = ribbon_polygon(rpts, hw, cap_round=use_cap)
        pstr = pack_vec2(poly)
        lines.extend([
            f'[node name="{rname}" type="Polygon2D" parent="Lantai/JalanHutan"]',
            f'polygon = PackedVector2Array({pstr})',
            f'uv = PackedVector2Array({pstr})',
            'texture = ExtResource("jalan_hutan")',
            'texture_repeat = 2',
            '',
        ])

    # Village roads container
    lines.append('[node name="JalanDesa" type="Node2D" parent="Lantai"]')
    lines.append('')
    for rname, rpts, hw in g["village_roads"]:
        use_cap = rname != "JalanDesaGerbang"
        poly, _, _ = ribbon_polygon(rpts, hw, cap_round=use_cap)
        pstr = pack_vec2(poly)
        lines.extend([
            f'[node name="{rname}" type="Polygon2D" parent="Lantai/JalanDesa"]',
            f'polygon = PackedVector2Array({pstr})',
            f'uv = PackedVector2Array({pstr})',
            'texture = ExtResource("jalan_desa")',
            'texture_repeat = 2',
            '',
        ])

    # Seamless alpha-fade soil transition under Gerbang Desa (eliminates sharp road cap seam)
    gx, gy = VILLAGE_GATE
    blend_pts = [
        (gx - 61.0, gy - 34.0),
        (gx + 61.0, gy - 34.0),
        (gx + 61.0, gy + 72.0),
        (gx - 61.0, gy + 72.0),
    ]
    bstr = pack_vec2(blend_pts)
    lines.extend([
        '[node name="TransisiJalanGerbang" type="Polygon2D" parent="Lantai"]',
        f'polygon = PackedVector2Array({bstr})',
        f'uv = PackedVector2Array({bstr})',
        'vertex_colors = PackedColorArray(1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 0)',
        'texture = ExtResource("jalan_hutan")',
        'texture_repeat = 2',
        '',
    ])

    # Hidden fence polylines reference for Minimap
    lines.append('[node name="PagarGaris" type="Node2D" parent="Lantai"]')
    lines.append('visible = false')
    lines.append('')
    for idx, fpts in enumerate((g["fence_nw"], g["fence_ne"], g["fence_s"]), start=1):
        lines.extend([
            f'[node name="Garis{idx}" type="Line2D" parent="Lantai/PagarGaris"]',
            f'points = PackedVector2Array({pack_vec2(fpts)})',
            '',
        ])

    # Curved river polygon + left & right mossy stone bank lines + minimap centerline ref
    rv_str = pack_vec2(g["river_poly"])
    rv_line_pts = [p for p in g["river_center"] if -100.0 <= p[0] <= 3300.0 and -100.0 <= p[1] <= 4320.0]
    lines.extend([
        '[node name="Sungai" type="Polygon2D" parent="Lantai"]',
        f'polygon = PackedVector2Array({rv_str})',
        f'uv = PackedVector2Array({rv_str})',
        'texture = ExtResource("air_sungai")',
        'texture_repeat = 2',
        '',
        '[node name="SungaiGaris" type="Line2D" parent="Lantai"]',
        'visible = false',
        f'points = PackedVector2Array({pack_vec2(rv_line_pts)})',
        '',
        '[node name="TepiSungaiKiri" type="Line2D" parent="Lantai"]',
        f'points = PackedVector2Array({pack_vec2(g["river_left"])})',
        'width = 30.0',
        '',
        '[node name="TepiSungaiKanan" type="Line2D" parent="Lantai"]',
        f'points = PackedVector2Array({pack_vec2(g["river_right"])})',
        'width = 30.0',
        '',
    ])

    # 2 Wooden Bridges (Jembatan Utara at y=1580, Jembatan Selatan at y=2110)
    for idx, by in ((1, 1580.0), (2, 2110.0)):
        bx = 2365.0
        lines.extend([
            f'[node name="Dek{idx}" type="Sprite2D" parent="Lantai"]',
            f'position = Vector2({fmt(bx)}, {fmt(by - 55.0)})',
            'centered = false',
            'texture = ExtResource("jembatan")',
            '',
            f'[node name="PagarJembatan{idx}_1" type="Sprite2D" parent="."]',
            f'position = Vector2({fmt(bx)}, {fmt(by - 46.0)})',
            'centered = false',
            'offset = Vector2(0, -21)',
            'z_index = 5',
            'texture = ExtResource("pagar_jembatan")',
            '',
            f'[node name="PagarJembatan{idx}_2" type="Sprite2D" parent="."]',
            f'position = Vector2({fmt(bx)}, {fmt(by + 54.0)})',
            'centered = false',
            'offset = Vector2(0, -21)',
            'z_index = 5',
            'texture = ExtResource("pagar_jembatan")',
            '',
        ])

    # 6 Village Houses + yards + herb beds + lanterns
    for i, (hname, htex, hx, hy, cw, ch, sx, sy, has_bedeng) in enumerate(g["houses"], start=1):
        lines.extend([
            f'[node name="{hname}" type="Sprite2D" parent="."]',
            f'position = Vector2({fmt(hx)}, {fmt(hy)})',
            'centered = false',
            'offset = Vector2(-115, -182)',
            f'scale = Vector2({fmt(sx)}, {fmt(sy)})',
            'z_index = 5',
            f'texture = ExtResource("{htex}")',
            '',
            f'[node name="Pelita{i:02d}" type="Sprite2D" parent="."]',
            f'position = Vector2({fmt(hx + (138 if htex == "balai" else 118))}, {fmt(hy + 10)})',
            'centered = false',
            'offset = Vector2(-77, -120)',
            'scale = Vector2(0.88, 0.88)',
            'z_index = 5',
            'texture = ExtResource("pelita")',
            '',
            f'[node name="Pelataran{i:02d}" type="Sprite2D" parent="Lantai"]',
            f'position = Vector2({fmt(hx - 95)}, {fmt(hy - 13)})',
            'centered = false',
            'texture = ExtResource("pelataran")',
            '',
        ])
        if has_bedeng:
            lines.extend([
                f'[node name="Bedeng{i:02d}" type="Sprite2D" parent="Lantai"]',
                f'position = Vector2({fmt(hx - 215)}, {fmt(hy - 30)})',
                'centered = false',
                'scale = Vector2(0.62, 0.62)',
                'texture = ExtResource("kebun_obat")',
                '',
            ])

    # Central Village Plaza Well (SumurBersama)
    wx, wy = g["well_pos"]
    lines.extend([
        '[node name="SumurBersama" type="Sprite2D" parent="."]',
        f'position = Vector2({fmt(wx)}, {fmt(wy)})',
        'centered = false',
        'offset = Vector2(-47, -64)',
        'scale = Vector2(1.06, 1.06)',
        'z_index = 5',
        'texture = ExtResource("sumur_desa")',
        '',
    ])

    # Village Gate + 2 flanking Pelita lanterns
    gx, gy = VILLAGE_GATE
    lines.extend([
        '[node name="GerbangDesa" type="Sprite2D" parent="."]',
        f'position = Vector2({fmt(gx)}, {fmt(gy)})',
        'centered = false',
        'offset = Vector2(-138, -142)',
        'scale = Vector2(1.02, 1.02)',
        'z_index = 5',
        'texture = ExtResource("gerbang_desa")',
        '',
        '[node name="PelitaGerbangBarat" type="Sprite2D" parent="."]',
        f'position = Vector2({fmt(gx - 108)}, {fmt(gy + 16)})',
        'centered = false',
        'offset = Vector2(-77, -120)',
        'scale = Vector2(0.92, 0.92)',
        'z_index = 5',
        'texture = ExtResource("pelita")',
        '',
        '[node name="PelitaGerbangTimur" type="Sprite2D" parent="."]',
        f'position = Vector2({fmt(gx + 108)}, {fmt(gy + 16)})',
        'centered = false',
        'offset = Vector2(-77, -120)',
        'scale = Vector2(0.92, 0.92)',
        'z_index = 5',
        'texture = ExtResource("pelita")',
        '',
    ])

    # NorthGate flanking palisade wings & 2 lanterns (frames NorthGate grandly like the denah!)
    for idx, (nx, ny) in enumerate(((1355, 224), (1465, 224), (1735, 224), (1845, 224)), start=1):
        lines.extend([
            f'[node name="PagarUtara{idx}" type="Sprite2D" parent="."]',
            f'position = Vector2({nx}, {ny})',
            'centered = false',
            'offset = Vector2(-66, -68)',
            'z_index = 5',
            'texture = ExtResource("pagar_desa")',
            '',
        ])
    for pname, px, py in (("PelitaUtaraBarat", 1495, 240), ("PelitaUtaraTimur", 1705, 240)):
        lines.extend([
            f'[node name="{pname}" type="Sprite2D" parent="."]',
            f'position = Vector2({px}, {py})',
            'centered = false',
            'offset = Vector2(-77, -120)',
            'scale = Vector2(0.88, 0.88)',
            'z_index = 5',
            'texture = ExtResource("pelita")',
            '',
        ])

    # Curved Wooden Palisade Village Fence Sprites along NW, NE+East, and South
    fence_idx = 0
    for fpts, step in ((g["fence_nw"], 114.0), (g["fence_ne"], 74.0), (g["fence_s"], 114.0)):
        samples = sample_polyline_by_step(fpts, step)
        for sx, sy, ang in samples:
            fence_idx += 1
            # Choose vertical clustered palisade for steep segments, horizontal segment for gentler slopes
            steep = abs(math.sin(ang)) > 0.52
            if steep:
                lines.extend([
                    f'[node name="PagarDesa{fence_idx:03d}" type="Sprite2D" parent="."]',
                    f'position = Vector2({fmt(sx)}, {fmt(sy)})',
                    'centered = false',
                    'offset = Vector2(-28, -79)',
                    'scale = Vector2(1.08, 1.08)',
                    'z_index = 5',
                    'texture = ExtResource("pagar_desa_tegak")',
                    '',
                ])
            else:
                lines.extend([
                    f'[node name="PagarDesa{fence_idx:03d}" type="Sprite2D" parent="."]',
                    f'position = Vector2({fmt(sx)}, {fmt(sy)})',
                    'centered = false',
                    'offset = Vector2(-66, -68)',
                    f'rotation = {ang * 0.28:.3f}',
                    'z_index = 5',
                    'texture = ExtResource("pagar_desa")',
                    '',
                ])

    # Stone Ruins (Top-Left Landmark — natural Y-sort without forced z_index)
    for i, (rx, ry, sc) in enumerate(g["ruins"], start=1):
        lines.extend([
            f'[node name="Reruntuhan{i}" type="Sprite2D" parent="."]',
            f'position = Vector2({fmt(rx)}, {fmt(ry)})',
            'centered = false',
            'offset = Vector2(-125, -139)',
            f'scale = Vector2({fmt(sc)}, {fmt(sc)})',
            'texture = ExtResource("reruntuhan")',
            '',
        ])

    # Boar Mud Nests (Top-Right Landmark)
    for i, (nx, ny, sc) in enumerate(g["nests"], start=1):
        lines.extend([
            f'[node name="Sarang{i}" type="Sprite2D" parent="Lantai"]',
            f'position = Vector2({fmt(nx)}, {fmt(ny)})',
            'centered = false',
            'offset = Vector2(-130, -142)',
            f'scale = Vector2({fmt(sc)}, {fmt(sc)})',
            'texture = ExtResource("sarang")',
            '',
        ])

    # Helper to check clearance against roads, river, houses, fences, gate, well, entities
    all_roads = [pts for _, pts, _ in g["village_roads"]] + [pts for _, pts, _ in g["forest_roads"]]
    all_fences = [g["fence_nw"], g["fence_ne"], g["fence_s"]]
    keepout_pts: list[tuple[float, float, float]] = [
        (VILLAGE_GATE[0], VILLAGE_GATE[1], 185.0),
        (1600.0, 225.0, 210.0),  # NorthGate
        (wx, wy, 115.0),
        (1260.0, 3680.0, 120.0),  # Wira spawn
        (1185.0, 3695.0, 110.0),  # Bahula spawn
        (2465.0, 1580.0, 155.0),  # Bridge N
        (2465.0, 2110.0, 155.0),  # Bridge S
    ]
    for _, _, hx, hy, cw, ch, _, _, _ in g["houses"]:
        keepout_pts.append((hx, hy - 45.0, 175.0))
        keepout_pts.append((hx - 140.0, hy - 20.0, 105.0))
    for _, pos, _, _, _ in g["patients"]:
        keepout_pts.append((pos[0], pos[1], 90.0))
    for _, pos, _, _ in g["herbs"]:
        keepout_pts.append((pos[0], pos[1], 88.0))
    for _, _, pos, _, _ in g["enemies"]:
        keepout_pts.append((pos[0], pos[1], 95.0))
    for _, pos, _, _, _ in g["signposts"]:
        keepout_pts.append((pos[0], pos[1], 85.0))
    for rx, ry, _ in g["ruins"]:
        keepout_pts.append((rx, ry, 100.0))
    for nx, ny, _ in g["nests"]:
        keepout_pts.append((nx, ny, 125.0))

    def is_clear(px: float, py: float, road_margin: float = 95.0, river_margin: float = 115.0, fence_margin: float = 75.0) -> bool:
        for rpts in all_roads:
            if dist_to_polyline(px, py, rpts) < road_margin:
                return False
        if dist_to_polyline(px, py, g["river_center"]) < river_margin:
            return False
        for fpts in all_fences:
            if dist_to_polyline(px, py, fpts) < fence_margin:
                return False
        for kx, ky, kr in keepout_pts:
            if math.hypot(px - kx, py - ky) < kr:
                return False
        return True

    rng = random.Random(20260401)
    edge_idx = 0

    def emit_veg(prefix: str, idx: int, x: float, y: float, sc: float, tex: str) -> None:
        lines.extend([
            f'[node name="{prefix}{idx:03d}" type="Sprite2D" parent="."]',
            f'position = Vector2({fmt(x)}, {fmt(y)})',
            'centered = false',
            'offset = Vector2(-90, -174)',
            f'scale = Vector2({fmt(sc)}, {fmt(sc)})',
            'z_index = 5',
            f'texture = ExtResource("{tex}")',
            '',
        ])

    # Dense natural Girah forest border framing ALL 4 outer edges (including buffer outside limits!)
    # Top border (skip NorthGate opening x=1330..1870)
    for row_y in (60.0, 145.0):
        x = -80.0
        while x <= 3280.0:
            if not (1310.0 <= x <= 1890.0):
                px = x + rng.uniform(-22, 22)
                py = row_y + rng.uniform(-18, 22)
                tex = rng.choice(["pohon", "pohon", "bambu", "semak"])
                edge_idx += 1
                emit_veg("TumbuhanTepi", edge_idx, px, py, rng.uniform(0.95, 1.32), tex)
            x += rng.uniform(105, 145)

    # Left border (skip Jam 8 village entry path y=3240..3540)
    for col_x in (25.0, 115.0):
        y = 190.0
        while y <= 4180.0:
            if not (3230.0 <= y <= 3550.0):
                px = col_x + rng.uniform(-20, 20)
                py = y + rng.uniform(-18, 18)
                tex = rng.choice(["pohon", "pohon", "bambu", "semak"])
                edge_idx += 1
                emit_veg("TumbuhanTepi", edge_idx, px, py, rng.uniform(0.95, 1.30), tex)
            y += rng.uniform(115, 155)

    # Right border (skip upper-right river inlet y=470..830)
    for col_x in (3085.0, 3190.0):
        y = 190.0
        while y <= 4180.0:
            if not (470.0 <= y <= 840.0):
                px = col_x + rng.uniform(-20, 20)
                py = y + rng.uniform(-18, 18)
                tex = rng.choice(["pohon", "pohon", "bambu", "semak"])
                edge_idx += 1
                emit_veg("TumbuhanTepi", edge_idx, px, py, rng.uniform(0.95, 1.32), tex)
            y += rng.uniform(115, 155)

    # Bottom border (skip bottom-right river exit x=2280..2600)
    for row_y in (4135.0, 4235.0):
        x = 120.0
        while x <= 3080.0:
            if not (2270.0 <= x <= 2610.0):
                px = x + rng.uniform(-22, 22)
                py = row_y + rng.uniform(-16, 18)
                tex = rng.choice(["pohon", "bambu", "semak", "pohon"])
                edge_idx += 1
                emit_veg("TumbuhanTepi", edge_idx, px, py, rng.uniform(0.90, 1.25), tex)
            x += rng.uniform(110, 150)

    # Interior forest vegetation (rich Girah bamboo groves mid-left, trees & bushes across all 4 zones)
    forest_idx = 0
    placed_forest: list[tuple[float, float]] = []
    for _ in range(420):
        px = rng.uniform(210.0, 2980.0)
        py = rng.uniform(240.0, 2540.0)
        if not is_clear(px, py, road_margin=96.0, river_margin=115.0, fence_margin=82.0):
            continue
        if any(math.hypot(px - ox, py - oy) < 88.0 for ox, oy in placed_forest):
            continue
        # Favor bamboo in mid-left Rumpun Bambu zone; mixed trees & bushes elsewhere
        if px < 1420.0 and py > 1280.0:
            tex = rng.choices(["bambu", "semak", "pohon"], weights=[55, 25, 20])[0]
        elif px > 1850.0 and py < 1200.0:
            tex = rng.choices(["semak", "pohon", "bambu"], weights=[45, 35, 20])[0]
        else:
            tex = rng.choices(["pohon", "semak", "bambu"], weights=[42, 38, 20])[0]
        placed_forest.append((px, py))
        forest_idx += 1
        emit_veg("TumbuhanHutan", forest_idx, px, py, rng.uniform(0.68, 1.15), tex)
        if forest_idx >= 118:
            break

    # Soft bushes nestled right along the outside/inside of the village palisade & lush village trees
    desa_idx = 0
    village_veg_spots = [
        (290, 2860, "pohon", 0.95), (360, 3040, "semak", 0.80), (770, 2810, "semak", 0.78),
        (1320, 2750, "pohon", 0.96), (1860, 2760, "semak", 0.80), (2140, 2900, "pohon", 0.92),
        (2250, 3150, "pisang", 0.88), (2260, 3480, "pohon", 0.90), (2190, 3840, "semak", 0.82),
        (930, 3880, "pisang", 0.88), (380, 3880, "pohon", 0.96), (1560, 3910, "semak", 0.82),
        (1810, 3930, "pisang", 0.86), (270, 3620, "pisang", 0.88), (1090, 3360, "semak", 0.72),
        (1450, 3260, "semak", 0.70), (2880, 3240, "pohon", 1.05), (2910, 3680, "bambu", 0.98),
        (2810, 3920, "semak", 0.88), (2790, 2920, "pohon", 1.02),
    ]
    for px, py, tex, sc in village_veg_spots:
        if is_clear(px, py, road_margin=72.0, river_margin=95.0, fence_margin=42.0):
            desa_idx += 1
            emit_veg("TumbuhanDesa", desa_idx, px, py, sc, tex)

    return "\n".join(lines)


def build_stage_tscn(g: dict) -> str:
    # Build all sub_resources first
    sub_res: list[str] = []
    # Outer world walls
    sub_res.append('[sub_resource type="RectangleShape2D" id="RectangleShape2D_top"]\nsize = Vector2(3280, 40)\n')
    sub_res.append('[sub_resource type="RectangleShape2D" id="RectangleShape2D_bottom"]\nsize = Vector2(3280, 40)\n')
    sub_res.append('[sub_resource type="RectangleShape2D" id="RectangleShape2D_left"]\nsize = Vector2(40, 4280)\n')
    sub_res.append('[sub_resource type="RectangleShape2D" id="RectangleShape2D_right"]\nsize = Vector2(40, 4280)\n')
    # Village gate FogBarrier blocker (blocks ONLY Wira on layer 2 until 4/4 patients cured!)
    # Overlaps both solid gate pillars so zero gap exists at any angle.
    sub_res.append('[sub_resource type="RectangleShape2D" id="RectangleShape2D_gate_fog"]\nsize = Vector2(184, 44)\n')
    sub_res.append('[sub_resource type="RectangleShape2D" id="RectangleShape2D_gate_warn"]\nsize = Vector2(190, 44)\n')
    sub_res.append('[sub_resource type="RectangleShape2D" id="RectangleShape2D_gate_pillar"]\nsize = Vector2(70, 56)\n')
    # Houses & central well
    sub_res.append('[sub_resource type="RectangleShape2D" id="RectangleShape2D_house_std"]\nsize = Vector2(180, 110)\n')
    sub_res.append('[sub_resource type="RectangleShape2D" id="RectangleShape2D_house_balai"]\nsize = Vector2(210, 120)\n')
    sub_res.append('[sub_resource type="CircleShape2D" id="CircleShape2D_well"]\nradius = 38.0\n')
    # NorthGate flanking walls
    sub_res.append('[sub_resource type="RectangleShape2D" id="RectangleShape2D_ngate_wing"]\nsize = Vector2(230, 32)\n')

    # Solid stone ruin colliders (Layer 1 — smooth horizontal capsules matching stone bases)
    ruin_shapes: list[tuple[str, float, float]] = []
    for i, (rx, ry, sc) in enumerate(g["ruins"], start=1):
        sid = f"CapsuleShape2D_ruin_{i:02d}"
        rad = round(22.0 * sc, 1)
        hgt = round(154.0 * sc, 1)
        sub_res.append(f'[sub_resource type="CapsuleShape2D" id="{sid}"]\nradius = {fmt(rad)}\nheight = {fmt(hgt)}\n')
        ruin_shapes.append((sid, rx, ry - 16.0 * sc))

    # Fence collision segments (Layer 1 — blocks everyone except at the open Village Gate!)
    fence_segs: list[tuple[str, float, float, float, float, float]] = []
    f_id = 0
    for fpts in (g["fence_nw"], g["fence_ne"], g["fence_s"]):
        for cx, cy, length, thick, rot in capsule_collision_segments(fpts, half_thick=18.0, max_seg_len=150.0):
            f_id += 1
            sid = f"RectangleShape2D_fence_{f_id:02d}"
            sub_res.append(f'[sub_resource type="RectangleShape2D" id="{sid}"]\nsize = Vector2({fmt(length)}, {fmt(thick)})\n')
            fence_segs.append((sid, cx, cy, length, thick, rot))

    # River collision segments (3 continuous pieces: North of Bridge 1, Between Bridges, South of Bridge 2)
    river_segs: list[tuple[str, float, float, float, float, float]] = []
    r_id = 0
    for rpts in (g["river_n_pts"], g["river_m_pts"], g["river_s_pts"]):
        for cx, cy, length, thick, rot in capsule_collision_segments(rpts, half_thick=56.0, max_seg_len=165.0):
            r_id += 1
            sid = f"RectangleShape2D_river_{r_id:02d}"
            sub_res.append(f'[sub_resource type="RectangleShape2D" id="{sid}"]\nsize = Vector2({fmt(length)}, {fmt(thick)})\n')
            river_segs.append((sid, cx, cy, length, thick, rot))

    load_steps = 43 + len(sub_res)
    lines: list[str] = [f'[gd_scene load_steps={load_steps} format=3]', '']

    # External resources (identical to original Stage01_DesaGirah.tscn)
    ext_res = [
        ('Script', 'res://scripts/stages/Stage01_DesaGirah.gd', '1_stage'),
        ('PackedScene', 'res://scenes/entities/PlayerTabib.tscn', '2_tabib'),
        ('PackedScene', 'res://scenes/entities/PlayerBahula.tscn', '3_bahula'),
        ('PackedScene', 'res://scenes/entities/VillagerPatient.tscn', '4_villager'),
        ('PackedScene', 'res://scenes/entities/HerbNode.tscn', '5_herb'),
        ('PackedScene', 'res://scenes/entities/EnemyBoar.tscn', '6_boar'),
        ('PackedScene', 'res://scenes/entities/EnemySnake.tscn', '7_snake'),
        ('PackedScene', 'res://scenes/components/NorthGate.tscn', '8_gate'),
        ('PackedScene', 'res://scenes/components/WoodenSignpost.tscn', '9_sign'),
        ('PackedScene', 'res://scenes/components/QuestPointer.tscn', '10_ptr'),
        ('PackedScene', 'res://scenes/components/ProxyCamera2D.tscn', '11_cam'),
        ('PackedScene', 'res://scenes/ui/GameHUD.tscn', '12_hud'),
        ('PackedScene', 'res://scenes/ui/AlchemyTableUI.tscn', '13_alchemy_ui'),
        ('PackedScene', 'res://scenes/ui/LontarUsadaUI.tscn', '14_lontar_ui'),
        ('PackedScene', 'res://scenes/stages/Stage01_Lingkungan.tscn', '15_lingkungan'),
        ('PackedScene', 'res://scenes/components/Stage01Audio.tscn', '16_audio'),
    ]
    herb_ids = [
        "kunyit", "asam_jawa", "temulawak", "pegagan", "meniran",
        "jahe_merah", "daun_sirih", "kencur", "akar_alang_alang",
        "sambiloto", "bunga_melati", "biji_kecubung", "serai_wangi",
    ]
    for hid in herb_ids:
        ext_res.append(('Texture2D', f'res://assets/stage01/girah/herbal/{hid}_siap.svg', f'herb_{hid}_siap'))
        ext_res.append(('Texture2D', f'res://assets/stage01/girah/herbal/{hid}_dipanen.svg', f'herb_{hid}_dipanen'))

    for rtype, path, rid in ext_res:
        lines.append(f'[ext_resource type="{rtype}" path="{path}" id="{rid}"]')
    lines.append('')
    lines.extend(sub_res)

    # Root node
    lines.extend([
        '[node name="Stage01_DesaGirah" type="Node2D"]',
        'script = ExtResource("1_stage")',
        '',
        '[node name="MapVisuals" type="Node2D" parent="."]',
        'z_index = -10',
        '',
    ])

    # Minimal Landmark & Bridge title anchors (reparented by Stage01_Lingkungan.gd so labels appear cleanly)
    landmark_labels = [
        ("Landmark_ReruntuhanBg", 200, 290, 960, 46, "Reruntuhan Batu Tua", "Color(0.92, 0.96, 0.88, 1)", "Color(0.08, 0.1, 0.08, 1)"),
        ("Landmark_SarangBabiBg", 1920, 290, 960, 46, "Sarang Babi Hutan", "Color(1, 0.88, 0.72, 1)", "Color(0.14, 0.07, 0.03, 1)"),
        ("Landmark_RumpunBambuBg", 240, 1340, 960, 46, "Rumpun Bambu", "Color(0.86, 1, 0.78, 1)", "Color(0.06, 0.14, 0.05, 1)"),
        ("Landmark_TepiSungaiBg", 2060, 1320, 860, 46, "Tepi Sungai Girah", "Color(0.82, 0.98, 1, 1)", "Color(0.05, 0.16, 0.22, 1)"),
    ]
    for lname, lx, ly, lw, lh, ltxt, lcol, lout in landmark_labels:
        lines.extend([
            f'[node name="{lname}" type="ColorRect" parent="MapVisuals"]',
            f'offset_left = {lx}.0',
            f'offset_top = {ly}.0',
            f'offset_right = {lx + lw}.0',
            f'offset_bottom = {ly + lh}.0',
            'color = Color(0, 0, 0, 0)',
            '',
            f'[node name="Label" type="Label" parent="MapVisuals/{lname}"]',
            'layout_mode = 0',
            f'offset_right = {lw}.0',
            f'offset_bottom = {lh}.0',
            f'theme_override_colors/font_color = {lcol}',
            f'theme_override_colors/font_outline_color = {lout}',
            'theme_override_constants/outline_size = 4',
            'theme_override_font_sizes/font_size = 18',
            f'text = "{ltxt}"',
            'horizontal_alignment = 1',
            '',
        ])

    for bname, bx, by, btxt in (
        ("BridgeNorth", 2365, 1525, "Jembatan Utara"),
        ("BridgeSouth", 2365, 2055, "Jembatan Selatan"),
    ):
        lines.extend([
            f'[node name="{bname}" type="ColorRect" parent="MapVisuals"]',
            f'offset_left = {bx}.0',
            f'offset_top = {by}.0',
            f'offset_right = {bx + 200}.0',
            f'offset_bottom = {by + 110}.0',
            'color = Color(0, 0, 0, 0)',
            '',
            f'[node name="Label" type="Label" parent="MapVisuals/{bname}"]',
            'layout_mode = 0',
            'offset_top = 24.0',
            'offset_right = 200.0',
            'offset_bottom = 86.0',
            'theme_override_colors/font_color = Color(1, 0.94, 0.78, 1)',
            'theme_override_colors/font_outline_color = Color(0.16, 0.08, 0.03, 1)',
            'theme_override_constants/outline_size = 3',
            'theme_override_font_sizes/font_size = 12',
            f'text = "{btxt}"',
            'horizontal_alignment = 1',
            'vertical_alignment = 1',
            '',
        ])

    # WorldBoundaries (Layer 1 — keeps players neatly inside the dense 4-sided forest border)
    lines.extend([
        '[node name="WorldBoundaries" type="StaticBody2D" parent="."]',
        'collision_layer = 1',
        'collision_mask = 0',
        '',
        '[node name="TopWall" type="CollisionShape2D" parent="WorldBoundaries"]',
        'position = Vector2(1600, 155)',
        'shape = SubResource("RectangleShape2D_top")',
        '',
        '[node name="BottomWall" type="CollisionShape2D" parent="WorldBoundaries"]',
        'position = Vector2(1600, 4085)',
        'shape = SubResource("RectangleShape2D_bottom")',
        '',
        '[node name="LeftWall" type="CollisionShape2D" parent="WorldBoundaries"]',
        'position = Vector2(130, 2110)',
        'shape = SubResource("RectangleShape2D_left")',
        '',
        '[node name="RightWall" type="CollisionShape2D" parent="WorldBoundaries"]',
        'position = Vector2(3070, 2110)',
        'shape = SubResource("RectangleShape2D_right")',
        '',
        '[node name="NorthGateWingLeft" type="CollisionShape2D" parent="WorldBoundaries"]',
        'position = Vector2(1410, 218)',
        'shape = SubResource("RectangleShape2D_ngate_wing")',
        '',
        '[node name="NorthGateWingRight" type="CollisionShape2D" parent="WorldBoundaries"]',
        'position = Vector2(1790, 218)',
        'shape = SubResource("RectangleShape2D_ngate_wing")',
        '',
    ])

    # Curved Village Palisade Fence Collisions (Layer 1)
    lines.extend([
        '[node name="VillageFenceCollision" type="StaticBody2D" parent="."]',
        'collision_layer = 1',
        'collision_mask = 0',
        '',
    ])
    for i, (sid, cx, cy, _l, _t, rot) in enumerate(fence_segs, start=1):
        lines.extend([
            f'[node name="FenceSeg{i:02d}" type="CollisionShape2D" parent="VillageFenceCollision"]',
            f'position = Vector2({fmt(cx)}, {fmt(cy)})',
            f'rotation = {rot:.4f}',
            f'shape = SubResource("{sid}")',
            '',
        ])
    gx, gy = VILLAGE_GATE
    lines.extend([
        '[node name="GatePillarLeft" type="CollisionShape2D" parent="VillageFenceCollision"]',
        f'position = Vector2({fmt(gx - 108.0)}, {fmt(gy)})',
        'shape = SubResource("RectangleShape2D_gate_pillar")',
        '',
        '[node name="GatePillarRight" type="CollisionShape2D" parent="VillageFenceCollision"]',
        f'position = Vector2({fmt(gx + 108.0)}, {fmt(gy)})',
        'shape = SubResource("RectangleShape2D_gate_pillar")',
        '',
    ])

    # Solid Stone Ruins Collisions (Layer 1 — prevents walking over large stone ruins)
    lines.extend([
        '[node name="RuinsCollision" type="StaticBody2D" parent="."]',
        'collision_layer = 1',
        'collision_mask = 0',
        '',
    ])
    for i, (sid, rcx, rcy) in enumerate(ruin_shapes, start=1):
        lines.extend([
            f'[node name="RuinCol{i:02d}" type="CollisionShape2D" parent="RuinsCollision"]',
            f'position = Vector2({fmt(rcx)}, {fmt(rcy)})',
            'rotation = 1.5708',
            f'shape = SubResource("{sid}")',
            '',
        ])

    # Curved Continuous River Collisions (Layer 1 — mandatory bridge crossings!)
    lines.extend([
        '[node name="ForestRiverCollision" type="StaticBody2D" parent="."]',
        'collision_layer = 1',
        'collision_mask = 0',
        '',
    ])
    for i, (sid, cx, cy, _l, _t, rot) in enumerate(river_segs, start=1):
        lines.extend([
            f'[node name="RiverSeg{i:02d}" type="CollisionShape2D" parent="ForestRiverCollision"]',
            f'position = Vector2({fmt(cx)}, {fmt(cy)})',
            f'rotation = {rot:.4f}',
            f'shape = SubResource("{sid}")',
            '',
        ])

    # 6 Village Houses + Central Well Collisions (Layer 1)
    lines.extend([
        '[node name="VillageHousesCollision" type="StaticBody2D" parent="."]',
        'collision_layer = 1',
        'collision_mask = 0',
        '',
    ])
    for i, (hname, htex, hx, hy, cw, ch, _sx, _sy, _) in enumerate(g["houses"], start=1):
        shape_id = "RectangleShape2D_house_balai" if htex == "balai" else "RectangleShape2D_house_std"
        col_y = hy - ch * 0.5
        lines.extend([
            f'[node name="House{i:02d}Col" type="CollisionShape2D" parent="VillageHousesCollision"]',
            f'position = Vector2({fmt(hx)}, {fmt(col_y)})',
            f'shape = SubResource("{shape_id}")',
            '',
        ])
    wx, wy = g["well_pos"]
    lines.extend([
        '[node name="WellCol" type="CollisionShape2D" parent="VillageHousesCollision"]',
        f'position = Vector2({fmt(wx)}, {fmt(wy - 14.0)})',
        'shape = SubResource("CircleShape2D_well")',
        '',
    ])

    # FogBarrier (Layer 2 — sits cleanly across the Village Gate opening, blocks ONLY Tabib Wira during plague!)
    gx, gy = VILLAGE_GATE
    lines.extend([
        '[node name="FogBarrier" type="StaticBody2D" parent="."]',
        f'position = Vector2({fmt(gx)}, {fmt(gy)})',
        'collision_layer = 2',
        'collision_mask = 0',
        '',
        '[node name="VillageGateBlocker" type="CollisionShape2D" parent="FogBarrier"]',
        'position = Vector2(0, 0)',
        'shape = SubResource("RectangleShape2D_gate_fog")',
        '',
        '[node name="FogWarningZone" type="Area2D" parent="FogBarrier"]',
        'collision_layer = 0',
        'collision_mask = 4',
        '',
        '[node name="WarnGate" type="CollisionShape2D" parent="FogBarrier/FogWarningZone"]',
        'position = Vector2(0, 26)',
        'shape = SubResource("RectangleShape2D_gate_warn")',
        '',
    ])

    # NorthGate (top-center, well framed below HUD)
    lines.extend([
        '[node name="NorthGate" parent="." instance=ExtResource("8_gate")]',
        'position = Vector2(1600, 225)',
        '',
    ])

    # Signposts (5)
    lines.append('[node name="Signposts" type="Node2D" parent="."]')
    lines.append('')
    for sname, (sx, sy), title, short_lbl, detail in g["signposts"]:
        short_esc = short_lbl.replace('"', '\\"')
        detail_esc = detail.replace('"', '\\"')
        lines.extend([
            f'[node name="{sname}" parent="Signposts" instance=ExtResource("9_sign")]',
            f'position = Vector2({fmt(sx)}, {fmt(sy)})',
            f'sign_title = "{title}"',
            f'short_label = "{short_esc}"',
            f'detail_text = "{detail_esc}"',
            '',
        ])

    # Patients (4)
    lines.append('[node name="Patients" type="Node2D" parent="."]')
    lines.append('')
    for pname, (px, py), pid, disp_name, syms in g["patients"]:
        sym_str = ", ".join(f'"{s}"' for s in syms)
        lines.extend([
            f'[node name="{pname}" parent="Patients" instance=ExtResource("4_villager")]',
            f'position = Vector2({fmt(px)}, {fmt(py)})',
            f'patient_id = "{pid}"',
            f'patient_name = "{disp_name}"',
            f'initial_symptoms = PackedStringArray({sym_str})',
            '',
        ])

    # Herbs (14)
    lines.append('[node name="Herbs" type="Node2D" parent="."]')
    lines.append('')
    for hname, (hx, hy), hid, danger in g["herbs"]:
        lines.extend([
            f'[node name="{hname}" parent="Herbs" instance=ExtResource("5_herb")]',
            f'position = Vector2({fmt(hx)}, {fmt(hy)})',
            f'herb_id = "{hid}"',
            f'ready_texture = ExtResource("herb_{hid}_siap")',
            f'harvested_texture = ExtResource("herb_{hid}_dipanen")',
            'harvest_amount = 2',
            'respawn_time = 90.0',
            'min_respawn_player_distance = 450.0',
            f'is_danger_zone = {"true" if danger else "false"}',
            '',
        ])

    # Enemies (8)
    lines.append('[node name="Enemies" type="Node2D" parent="."]')
    lines.append('')
    for ename, kind, (ex, ey), disp_name, hp in g["enemies"]:
        inst = 'ExtResource("6_boar")' if kind == "boar" else 'ExtResource("7_snake")'
        lines.extend([
            f'[node name="{ename}" parent="Enemies" instance={inst}]',
            f'position = Vector2({fmt(ex)}, {fmt(ey)})',
            f'enemy_name = "{disp_name}"',
            f'max_hp = {hp}',
            'danger_zone_max_y = 2585.0',
            '',
        ])

    # Entities (Y-sorted players + LingkunganGirah)
    lines.extend([
        '[node name="Entities" type="Node2D" parent="."]',
        '',
        '[node name="PlayerTabib" parent="Entities" instance=ExtResource("2_tabib")]',
        'position = Vector2(1260, 3645)',
        '',
        '[node name="PlayerBahula" parent="Entities" instance=ExtResource("3_bahula")]',
        'position = Vector2(1185, 3660)',
        '',
        '[node name="LingkunganGirah" parent="Entities" instance=ExtResource("15_lingkungan")]',
        '',
        '[node name="QuestPointer" parent="." instance=ExtResource("10_ptr")]',
        'use_lontar_style = true',
        '',
        '[node name="ProxyCamera2D" parent="." instance=ExtResource("11_cam")]',
        'position = Vector2(1260, 3645)',
        '',
        '[node name="GameHUD" parent="." instance=ExtResource("12_hud")]',
        'use_lontar_style = true',
        '',
        '[node name="AlchemyTableUI" parent="." instance=ExtResource("13_alchemy_ui")]',
        'use_lontar_style = true',
        '',
        '[node name="LontarUsadaUI" parent="." instance=ExtResource("14_lontar_ui")]',
        'use_lontar_style = true',
        '',
        '[node name="AudioGirah" parent="." instance=ExtResource("16_audio")]',
    ])

    return "\n".join(lines) + "\n"


def main() -> None:
    g = build_geometry()
    LINGKUNGAN_PATH.write_text(build_lingkungan_tscn(g), encoding="utf-8")
    STAGE_PATH.write_text(build_stage_tscn(g), encoding="utf-8")
    print(f"Wrote {LINGKUNGAN_PATH.relative_to(ROOT)} and {STAGE_PATH.relative_to(ROOT)} successfully.")


if __name__ == "__main__":
    main()
