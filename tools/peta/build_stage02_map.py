#!/usr/bin/env python3
"""Deterministic builder for Stage 2: Hutan Bambu & Sendang Hulu (3200x4220).
Generates:
  - scenes/stages/Stage02_Lingkungan.tscn (organic vector SVG world layer)
  - scenes/stages/Stage02_HutanSendang.tscn (gameplay scene with collisions, entities, 5 patients, 22 herbs, 4 enemies)
Matches border-to-border continuity with Stage 1 (Dukuh Wates):
  - South entry gate at x=1600 (continuing Stage 1 NorthGate)
  - Southeast river outlet flowing from Kolam Sendang Hulu toward Stage 1 northeast river
  - West bamboo belt thickening into the Northwest Bamboo Maze
  - North exit gate at x=1600 (foreshadowing Stage 3 Inti Desa Girah & Pedepokan)
"""
from __future__ import annotations

import math
import random
from pathlib import Path

ROOT = Path(r"c:\Calon Arang")
SCENE_ENV = ROOT / "scenes" / "stages" / "Stage02_Lingkungan.tscn"
SCENE_MAIN = ROOT / "scenes" / "stages" / "Stage02_HutanSendang.tscn"

MAP_W = 3200.0
MAP_H = 4220.0


def fmt_f(v: float) -> str:
    s = f"{v:.1f}"
    return s[:-2] if s.endswith(".0") else s


def fmt_pts(pts: list[tuple[float, float]]) -> str:
    return ", ".join(f"{fmt_f(x)}, {fmt_f(y)}" for x, y in pts)


def catmull_rom(ctrl: list[tuple[float, float]], samples_per_seg: int = 6) -> list[tuple[float, float]]:
    if len(ctrl) < 2:
        return list(ctrl)
    ext = [ctrl[0]] + list(ctrl) + [ctrl[-1]]
    out: list[tuple[float, float]] = []
    for i in range(1, len(ext) - 2):
        p0, p1, p2, p3 = ext[i - 1], ext[i], ext[i + 1], ext[i + 2]
        for s in range(samples_per_seg):
            t = s / samples_per_seg
            t2, t3 = t * t, t * t * t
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
    out.append(ctrl[-1])
    return out


def ribbon_polygon(
    center: list[tuple[float, float]], half_width: float, cap_round: bool = True
) -> tuple[list[tuple[float, float]], list[tuple[float, float]], list[tuple[float, float]]]:
    left, right = [], []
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
    cx: float, cy: float, rx: float, ry: float, n: int = 28, wobble: float = 0.08, seed: int = 7
) -> list[tuple[float, float]]:
    rng = random.Random(seed)
    p1 = rng.uniform(0, math.tau)
    p2 = rng.uniform(0, math.tau)
    pts = []
    for i in range(n):
        a = (i / n) * math.tau
        r_mod = 1.0 + wobble * math.sin(a * 2.0 + p1) + (wobble * 0.55) * math.cos(a * 3.0 + p2)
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
    # 1. Continuous water system: Sendang Berkabut (NE) -> Aliran Timur -> Sendang Hulu (SE-mid) -> Sungai keluar ke Stage 1
    stream_ctrl = [
        (2640.0, 960.0),
        (2810.0, 1220.0),
        (2900.0, 1620.0),
        (2915.0, 2060.0),
        (2865.0, 2520.0),
        (2715.0, 2940.0),
        (2565.0, 3260.0),
        (2640.0, 3660.0),
        (2710.0, 4080.0),
        (2780.0, 4560.0),
    ]
    stream_center = catmull_rom(stream_ctrl, samples_per_seg=6)
    stream_poly, stream_left, stream_right = ribbon_polygon(stream_center, half_width=56.0, cap_round=False)

    sendang_hulu_poly = organic_oval(2520.0, 3160.0, 235.0, 185.0, n=30, wobble=0.07, seed=21)
    sendang_kabut_poly = organic_oval(2580.0, 960.0, 230.0, 175.0, n=30, wobble=0.08, seed=22)

    # 2. Curved lashed-bamboo Posko fence (West & East wings framing Gerbang Posko at 1600, 2480)
    fence_nw_ctrl = [
        (110.0, 2565.0),
        (460.0, 2540.0),
        (880.0, 2505.0),
        (1240.0, 2485.0),
        (1470.0, 2480.0),
    ]
    fence_ne_ctrl = [
        (1730.0, 2480.0),
        (2060.0, 2495.0),
        (2420.0, 2535.0),
        (2820.0, 2575.0),
    ]
    fence_nw = catmull_rom(fence_nw_ctrl, samples_per_seg=6)
    fence_ne = catmull_rom(fence_ne_ctrl, samples_per_seg=6)

    # Posko safe zone interior polygon
    posko_safe_poly = (
        [(90.0, 2565.0)]
        + fence_nw[1:]
        + [(1600.0, 2495.0)]
        + fence_ne
        + [(3080.0, 2595.0), (3080.0, 4090.0), (90.0, 4090.0)]
    )

    posko_ground_top = catmull_rom(
        [
            (-320.0, 2580.0),
            (180.0, 2560.0),
            (840.0, 2505.0),
            (1600.0, 2475.0),
            (2260.0, 2515.0),
            (2860.0, 2575.0),
            (3520.0, 2600.0),
        ],
        samples_per_seg=5,
    )
    posko_ground_poly = posko_ground_top + [(3520.0, 4560.0), (-320.0, 4560.0)]

    # 3. Posko organic roads (South Gate entry -> Open Crossroads -> Side Alcove Meja Tabib Posko -> Tents & Sendang loop -> Gerbang Posko)
    p_entry = catmull_rom([(1600.0, 4205.0), (1600.0, 4020.0), (1600.0, 3760.0), (1600.0, 3530.0)], 5)
    p_loop_west = catmull_rom(
        [(1600.0, 3740.0), (1240.0, 3720.0), (880.0, 3680.0), (780.0, 3360.0), (860.0, 3040.0), (1220.0, 2940.0), (1600.0, 2920.0)],
        6,
    )
    p_loop_east = catmull_rom(
        [(1600.0, 3740.0), (1940.0, 3710.0), (2120.0, 3520.0), (2120.0, 3220.0), (2040.0, 2960.0), (1600.0, 2920.0)],
        6,
    )
    p_plaza_oval = organic_oval(1600.0, 3475.0, 114.0, 92.0, n=22, wobble=0.04, seed=25)
    p_alchemy_spur = catmull_rom([(1600.0, 3435.0), (1710.0, 3385.0), (1815.0, 3340.0)], 4)
    p_alchemy_pad = organic_oval(1815.0, 3340.0, 118.0, 86.0, n=20, wobble=0.04, seed=29)
    p_gate_conn = catmull_rom([(1600.0, 3440.0), (1600.0, 2920.0), (1600.0, 2660.0), (1600.0, 2478.0)], 5)

    # 4. Northern Danger Zone organic trails (Bamboo Maze West Loop + Inner Shortcut + Sendang Berkabut East Loop + North Exit)
    f_trunk_s = catmull_rom([(1600.0, 2482.0), (1600.0, 2280.0), (1600.0, 2080.0)], 5)
    f_west_outer = catmull_rom(
        [(1600.0, 2080.0), (1220.0, 2050.0), (760.0, 1980.0), (490.0, 1740.0), (470.0, 1340.0), (540.0, 940.0), (820.0, 680.0), (1240.0, 620.0), (1600.0, 620.0)],
        6,
    )
    f_west_inner = catmull_rom(
        [(1180.0, 2040.0), (990.0, 1680.0), (1040.0, 1280.0), (1180.0, 920.0), (1440.0, 680.0)],
        5,
    )
    f_east_loop = catmull_rom(
        [(1600.0, 2080.0), (1980.0, 2020.0), (2360.0, 1820.0), (2380.0, 1460.0), (2120.0, 1140.0), (2060.0, 820.0), (2240.0, 560.0), (1900.0, 560.0), (1600.0, 620.0)],
        6,
    )
    f_north_exit = catmull_rom([(1600.0, 620.0), (1600.0, 380.0), (1600.0, 160.0)], 5)

    posko_road_polys = [
        ribbon_polygon(p_entry, 62.0)[0],
        ribbon_polygon(p_loop_west, 54.0)[0],
        ribbon_polygon(p_loop_east, 54.0)[0],
        p_plaza_oval,
        ribbon_polygon(p_alchemy_spur, 44.0)[0],
        p_alchemy_pad,
        ribbon_polygon(p_gate_conn, 60.0, cap_round=False)[0],
    ]
    forest_road_polys = [
        ribbon_polygon(f_trunk_s, 60.0, cap_round=False)[0],
        ribbon_polygon(f_west_outer, 54.0)[0],
        ribbon_polygon(f_west_inner, 46.0)[0],
        ribbon_polygon(f_east_loop, 54.0)[0],
        ribbon_polygon(f_north_exit, 62.0)[0],
    ]

    all_road_centers = [
        p_entry, p_loop_west, p_loop_east, p_alchemy_spur, p_gate_conn,
        f_trunk_s, f_west_outer, f_west_inner, f_east_loop, f_north_exit,
    ]

    return {
        "stream_center": stream_center,
        "stream_poly": stream_poly,
        "stream_left": stream_left,
        "stream_right": stream_right,
        "sendang_hulu_poly": sendang_hulu_poly,
        "sendang_kabut_poly": sendang_kabut_poly,
        "fence_nw": fence_nw,
        "fence_ne": fence_ne,
        "posko_safe_poly": posko_safe_poly,
        "posko_ground_top": posko_ground_top,
        "posko_ground_poly": posko_ground_poly,
        "posko_road_polys": posko_road_polys,
        "forest_road_polys": forest_road_polys,
        "all_road_centers": all_road_centers,
    }


def stage2_entities() -> dict:
    # Buildings: (name, texture_key, sprite_pos, collision_center, collision_size)
    buildings = [
        ("Tenda01_Taruna", "tenda", (760.0, 2940.0), (760.0, 2930.0), (186.0, 106.0)),
        ("Tenda02_Sekar", "tenda", (1240.0, 2770.0), (1240.0, 2760.0), (186.0, 106.0)),
        ("Tenda03_Darma", "tenda", (1960.0, 3610.0), (1960.0, 3600.0), (186.0, 106.0)),
        ("Tenda04_Ranti", "tenda", (740.0, 3590.0), (740.0, 3580.0), (186.0, 106.0)),
        ("PendapaSendang", "pendapa", (2020.0, 3040.0), (2020.0, 3030.0), (196.0, 114.0)),
    ]

    patients = [
        ("Patient01_Taruna", "patient_s2_1", "Ki Taruna", (760.0, 3035.0), ["racun_darah", "mual_perut"]),
        ("Patient02_Sekar", "patient_s2_2", "Nyi Sekar", (1240.0, 2865.0), ["nyeri_kepala", "bengkak_sendi"]),
        ("Patient03_Darma", "patient_s2_3", "Pak Darma", (1960.0, 3705.0), ["igau_resah", "demam_panas"]),
        ("Patient04_Ranti", "patient_s2_4", "Mbok Ranti", (740.0, 3685.0), ["racun_darah", "batuk_kabut"]),
        ("Patient05_Jaya", "patient_s2_5", "Ki Jaya (Penjaga)", (2020.0, 3145.0), ["nyeri_kepala", "igau_resah"]),
    ]

    herbs = [
        # Safe Posko & Sendang Hulu Shores (14 nodes)
        ("Herb01_TemuIreng", "temu_ireng", (560.0, 2860.0), False),
        ("Herb02_Lempuyang", "lempuyang", (1020.0, 2720.0), False),
        ("Herb03_DaunSalam", "daun_salam", (520.0, 3260.0), False),
        ("Herb04_DaunSaga", "daun_saga", (510.0, 3750.0), False),
        ("Herb05_DaunJambu", "daun_jambu_biji", (980.0, 3840.0), False),
        ("Herb06_JerukNipis", "jeruk_nipis", (1240.0, 3820.0), False),
        ("Herb07_AdasManis", "adas_manis", (1120.0, 3240.0), False),
        ("Herb08_Ketumbar", "ketumbar", (1220.0, 3480.0), False),
        ("Herb09_KayuManis", "kayu_manis", (1840.0, 3840.0), False),
        ("Herb10_Cengkeh", "cengkeh", (2220.0, 3740.0), False),
        ("Herb11_Kapulaga", "kapulaga", (2240.0, 3440.0), False),
        ("Herb12_LadaHitam", "lada_hitam", (2120.0, 2740.0), False),
        ("Herb13_KayuSecang", "kayu_secang", (1830.0, 2810.0), False),
        ("Herb14_PegaganSendang", "pegagan", (2220.0, 3160.0), False),
        # Danger Zone North: Bamboo Maze & Sendang Berkabut (8 nodes)
        ("Herb15_Brotowali", "brotowali", (460.0, 1080.0), True),
        ("Herb16_Bangle", "bangle", (840.0, 740.0), True),
        ("Herb17_DaunKelor", "daun_kelor", (580.0, 1960.0), True),
        ("Herb18_TemuKunci", "temu_kunci", (1160.0, 1460.0), True),
        ("Herb19_BijiPala", "biji_pala", (2140.0, 740.0), True),
        ("Herb20_KecubungSendang", "biji_kecubung", (2240.0, 1180.0), True),
        ("Herb21_KumisKucing", "kumis_kucing", (2480.0, 1660.0), True),
        ("Herb22_Lengkuas", "lengkuas", (2060.0, 1860.0), True),
    ]

    enemies = [
        ("Rimbun01_BambuUtara", "rimbun", "Penjaga Rimbun", (660.0, 960.0), 60),
        ("Rimbun02_BambuSelatan", "rimbun", "Penjaga Rimbun", (860.0, 1680.0), 60),
        ("Murid01_SendangUtara", "murid", "Murid Teluh Awal", (2060.0, 960.0), 45),
        ("Murid02_TepiSendang", "murid", "Murid Teluh Awal", (2240.0, 1660.0), 45),
    ]

    signposts = [
        (
            "Sign01_PoskoPengungsi",
            (1455.0, 3560.0),
            "Papan Posko Pengungsi Girah",
            "↗ Meja Tabib Posko",
            "Posko ini menampung 5 pengungsi dari Desa Girah di tepi Sendang Hulu. Di ceruk timur tersedia Meja Tabib Posko [E] yang menjeda Wabah penuh (0%) saat meracik!",
        ),
        (
            "Sign02_GerbangPosko",
            (1465.0, 2600.0),
            "Papan Gerbang Bambu Utara",
            "↑ Hutan Bambu [Tab]",
            "Di balik pagar bambu ini membentang Labirin Hutan Bambu Pekat (Barat) dan Tepi Sendang Berkabut (Timur). Tekan [Tab] untuk mengutus Mpu Bahula menerobos kabut!",
        ),
        (
            "Sign03_SimpangBambu",
            (1455.0, 2020.0),
            "Papan Simpang Rimba Utara",
            "← Bambu • Sendang →",
            "BARAT: Labirin Bambu Pekat (Brotowali, Bangle, Daun Kelor, Temu Kunci — dijaga 2x Penjaga Rimbun). TIMUR: Sendang Berkabut (Biji Pala, Kumis Kucing, Lengkuas, & Kecubung [! TOKSIK] — dijaga Murid Teluh).",
        ),
        (
            "Sign04_SendangHulu",
            (2210.0, 3295.0),
            "Papan Sendang Hulu",
            "→ Kolam Sendang Hulu",
            "Mata air Sendang Hulu yang mengalir ke selatan menuju Dukuh Wates! Di tepinya tumbuh Pegagan, Kayu Secang, dan Kapulaga untuk membantu pemulihan pengungsi.",
        ),
        (
            "Sign05_ArahDesaGirah",
            (1455.0, 560.0),
            "Papan Batas Desa Girah",
            "↑ Inti Desa Girah (S3)",
            "Jalan batu kuno di utara mengarah langsung ke Inti Desa Girah & Pedepokan Calon Arang (Stage 3). Sembuhkan 5/5 pengungsi untuk membuka gerbang utara!",
        ),
    ]

    stones = [
        (2315.0, 3010.0, 0.92), (2710.0, 3035.0, 1.0), (2355.0, 3330.0, 0.85), (2695.0, 3325.0, 0.95),
        (2370.0, 860.0, 0.96), (2755.0, 865.0, 1.02), (2425.0, 1115.0, 0.88),
    ]
    ruins = [
        (1340.0, 360.0, 0.92), (1860.0, 365.0, 0.92), (1240.0, 520.0, 0.78),
        (1960.0, 505.0, 0.82), (2340.0, 740.0, 0.84), (1760.0, 860.0, 0.76),
    ]

    return {
        "buildings": buildings,
        "patients": patients,
        "herbs": herbs,
        "enemies": enemies,
        "signposts": signposts,
        "stones": stones,
        "ruins": ruins,
        "alchemy_pos": (1815.0, 3340.0),
        "spawn_wira": (1600.0, 3620.0),
        "spawn_bahula": (1520.0, 3640.0),
    }


def build_lingkungan_tscn(geom: dict, ent: dict) -> str:
    rng = random.Random(202602)
    ext_res = [
        ("Script", "res://scripts/stages/Stage02_Lingkungan.gd", "layout"),
        ("Texture2D", "res://assets/stage02/sendang/lingkungan/tanah_bambu.svg", "tanah_bambu"),
        ("Texture2D", "res://assets/stage02/sendang/lingkungan/tanah_posko.svg", "tanah_posko"),
        ("Texture2D", "res://assets/stage02/sendang/lingkungan/jalan_bambu.svg", "jalan_bambu"),
        ("Texture2D", "res://assets/stage02/sendang/lingkungan/jalan_posko.svg", "jalan_posko"),
        ("Texture2D", "res://assets/stage02/sendang/lingkungan/air_sendang.svg", "air_sendang"),
        ("Texture2D", "res://assets/stage02/sendang/lingkungan/air_sendang_kabut.svg", "air_sendang_kabut"),
        ("Texture2D", "res://assets/stage02/sendang/lingkungan/tenda_pengungsi.svg", "tenda"),
        ("Texture2D", "res://assets/stage02/sendang/lingkungan/pendapa_sendang.svg", "pendapa"),
        ("Texture2D", "res://assets/stage02/sendang/lingkungan/pagar_bambu.svg", "pagar_bambu"),
        ("Texture2D", "res://assets/stage02/sendang/lingkungan/pagar_bambu_tegak.svg", "pagar_bambu_tegak"),
        ("Texture2D", "res://assets/stage02/sendang/lingkungan/gerbang_bambu.svg", "gerbang_bambu"),
        ("Texture2D", "res://assets/stage02/sendang/lingkungan/batu_sendang.svg", "batu_sendang"),
        ("Texture2D", "res://assets/stage02/sendang/lingkungan/teratai.svg", "teratai"),
        ("Texture2D", "res://assets/stage01/girah/lingkungan/gerbang_desa.svg", "gerbang_selatan"),
        ("Texture2D", "res://assets/stage01/girah/lingkungan/pagar_desa.svg", "pagar_kayu"),
        ("Texture2D", "res://assets/stage01/girah/lingkungan/bambu.svg", "bambu"),
        ("Texture2D", "res://assets/stage01/girah/lingkungan/pohon.svg", "pohon"),
        ("Texture2D", "res://assets/stage01/girah/lingkungan/semak.svg", "semak"),
        ("Texture2D", "res://assets/stage01/girah/lingkungan/pisang.svg", "pisang"),
        ("Texture2D", "res://assets/stage01/girah/lingkungan/reruntuhan.svg", "reruntuhan"),
        ("Texture2D", "res://assets/preview/girah/pelita.svg", "pelita"),
    ]

    lines = [f"[gd_scene load_steps={len(ext_res) + 1} format=3]", ""]
    for typ, path, rid in ext_res:
        lines.append(f'[ext_resource type="{typ}" path="{path}" id="{rid}"]')
    lines += [
        "",
        '[node name="LingkunganSendang" type="Node2D"]',
        'script = ExtResource("layout")',
        "y_sort_enabled = true",
        "",
        '[node name="Lantai" type="Node2D" parent="."]',
        "z_index = -10",
        "",
        '[node name="TanahHutan" type="Polygon2D" parent="Lantai"]',
        "polygon = PackedVector2Array(-360, -360, 3560, -360, 3560, 4580, -360, 4580)",
        "uv = PackedVector2Array(-360, -360, 3560, -360, 3560, 4580, -360, 4580)",
        'texture = ExtResource("tanah_bambu")',
        "texture_repeat = 2",
        "",
        '[node name="TanahPosko" type="Polygon2D" parent="Lantai"]',
        f"polygon = PackedVector2Array({fmt_pts(geom['posko_ground_poly'])})",
        f"uv = PackedVector2Array({fmt_pts(geom['posko_ground_poly'])})",
        'texture = ExtResource("tanah_posko")',
        "texture_repeat = 2",
        "",
        '[node name="TransisiBioma" type="Line2D" parent="Lantai"]',
        f"points = PackedVector2Array({fmt_pts(geom['posko_ground_top'])})",
        "width = 36.0",
        "texture_mode = 1",
        "texture_repeat = 2",
        "",
        '[node name="ZonaPoskoRef" type="Polygon2D" parent="Lantai"]',
        "visible = false",
        f"polygon = PackedVector2Array({fmt_pts(geom['posko_safe_poly'])})",
        "",
        '[node name="JalanHutan" type="Node2D" parent="Lantai"]',
    ]
    for i, poly in enumerate(geom["forest_road_polys"], 1):
        lines += [
            f'[node name="JalanHutan{i:02d}" type="Polygon2D" parent="Lantai/JalanHutan"]',
            f"polygon = PackedVector2Array({fmt_pts(poly)})",
            f"uv = PackedVector2Array({fmt_pts(poly)})",
            'texture = ExtResource("jalan_bambu")',
            "texture_repeat = 2",
            "",
        ]
    lines.append('[node name="JalanPosko" type="Node2D" parent="Lantai"]')
    for i, poly in enumerate(geom["posko_road_polys"], 1):
        lines += [
            f'[node name="JalanPosko{i:02d}" type="Polygon2D" parent="Lantai/JalanPosko"]',
            f"polygon = PackedVector2Array({fmt_pts(poly)})",
            f"uv = PackedVector2Array({fmt_pts(poly)})",
            'texture = ExtResource("jalan_posko")',
            "texture_repeat = 2",
            "",
        ]

    # Seamless alpha-fade soil transition under Gerbang Posko (eliminates pointed bright cap seam)
    gate_blend_pts = [
        (1539.0, 2445.0),
        (1661.0, 2445.0),
        (1661.0, 2555.0),
        (1539.0, 2555.0),
    ]
    lines += [
        '[node name="TransisiJalanGerbang" type="Polygon2D" parent="Lantai"]',
        f"polygon = PackedVector2Array({fmt_pts(gate_blend_pts)})",
        f"uv = PackedVector2Array({fmt_pts(gate_blend_pts)})",
        "vertex_colors = PackedColorArray(1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 0)",
        'texture = ExtResource("jalan_bambu")',
        "texture_repeat = 2",
        "",
    ]

    # Water bodies (stream + Sendang Hulu + Sendang Berkabut)
    lines += [
        '[node name="SungaiHulu" type="Polygon2D" parent="Lantai"]',
        f"polygon = PackedVector2Array({fmt_pts(geom['stream_poly'])})",
        f"uv = PackedVector2Array({fmt_pts(geom['stream_poly'])})",
        'texture = ExtResource("air_sendang")',
        "texture_repeat = 2",
        "",
        '[node name="TepiSungaiKiri" type="Line2D" parent="Lantai"]',
        f"points = PackedVector2Array({fmt_pts(geom['stream_left'])})",
        "width = 24.0",
        "texture_mode = 1",
        "texture_repeat = 2",
        "",
        '[node name="TepiSungaiKanan" type="Line2D" parent="Lantai"]',
        f"points = PackedVector2Array({fmt_pts(geom['stream_right'])})",
        "width = 24.0",
        "texture_mode = 1",
        "texture_repeat = 2",
        "",
        '[node name="SendangHulu" type="Polygon2D" parent="Lantai"]',
        f"polygon = PackedVector2Array({fmt_pts(geom['sendang_hulu_poly'])})",
        f"uv = PackedVector2Array({fmt_pts(geom['sendang_hulu_poly'])})",
        'texture = ExtResource("air_sendang")',
        "texture_repeat = 2",
        "",
        '[node name="TepiSendangHulu" type="Line2D" parent="Lantai"]',
        f"points = PackedVector2Array({fmt_pts(geom['sendang_hulu_poly'] + [geom['sendang_hulu_poly'][0]])})",
        "width = 30.0",
        "texture_mode = 1",
        "texture_repeat = 2",
        "",
        '[node name="SendangBerkabut" type="Polygon2D" parent="Lantai"]',
        f"polygon = PackedVector2Array({fmt_pts(geom['sendang_kabut_poly'])})",
        f"uv = PackedVector2Array({fmt_pts(geom['sendang_kabut_poly'])})",
        'texture = ExtResource("air_sendang_kabut")',
        "texture_repeat = 2",
        "",
        '[node name="TepiSendangBerkabut" type="Line2D" parent="Lantai"]',
        f"points = PackedVector2Array({fmt_pts(geom['sendang_kabut_poly'] + [geom['sendang_kabut_poly'][0]])})",
        "width = 30.0",
        "texture_mode = 1",
        "texture_repeat = 2",
        "",
    ]

    # Clipped river centerline for Minimap
    clipped_stream = [p for p in geom["stream_center"] if 0.0 <= p[0] <= MAP_W and 0.0 <= p[1] <= MAP_H]
    lines += [
        '[node name="SungaiGaris" type="Line2D" parent="Lantai"]',
        "visible = false",
        f"points = PackedVector2Array({fmt_pts(clipped_stream)})",
        "",
        '[node name="PagarGaris" type="Node2D" parent="Lantai"]',
        "visible = false",
        "",
        '[node name="PagarNW" type="Line2D" parent="Lantai/PagarGaris"]',
        f"points = PackedVector2Array({fmt_pts(geom['fence_nw'])})",
        "",
        '[node name="PagarNE" type="Line2D" parent="Lantai/PagarGaris"]',
        f"points = PackedVector2Array({fmt_pts(geom['fence_ne'])})",
        "",
    ]

    # Floating lotus lilies on Sendang Hulu
    lotus_pts = [
        (2440, 3110, 0.92), (2610, 3080, 0.85), (2550, 3240, 0.98),
        (2410, 3230, 0.78), (2640, 3190, 0.86),
        (2520, 910, 0.88), (2650, 1000, 0.82),
    ]
    for i, (lx, ly, sc) in enumerate(lotus_pts, 1):
        lines += [
            f'[node name="Teratai{i:02d}" type="Sprite2D" parent="Lantai"]',
            f"position = Vector2({lx}, {ly})",
            f"scale = Vector2({sc:.2f}, {sc:.2f})",
            'texture = ExtResource("teratai")',
            "",
        ]

    # --- Y-SORTED WORLD PROPS ---
    # 1. Buildings (4 Refugee Tents + 1 Spring Pendapa)
    for bname, tex, (bx, by), _, _ in ent["buildings"]:
        off_y = -68.0 if tex == "tenda" else -76.0
        lines += [
            f'[node name="{bname}" type="Sprite2D" parent="."]',
            f"position = Vector2({fmt_f(bx)}, {fmt_f(by)})",
            f"offset = Vector2(0, {fmt_f(off_y)})",
            f'texture = ExtResource("{tex}")',
            "",
        ]

    # 2. Sendang decorative carved stones around both spring pools (shared with solid collision!)
    for i, (sx, sy, sc) in enumerate(ent["stones"], 1):
        lines += [
            f'[node name="BatuSendang{i:02d}" type="Sprite2D" parent="."]',
            f"position = Vector2({fmt_f(sx)}, {fmt_f(sy)})",
            "offset = Vector2(0, -28)",
            f"scale = Vector2({sc:.2f}, {sc:.2f})",
            'texture = ExtResource("batu_sendang")',
            "",
        ]

    # 3. Ancient ruins near northern approach to Stage 3 (shared with solid collision!)
    for i, (rx, ry, sc) in enumerate(ent["ruins"], 1):
        lines += [
            f'[node name="ReruntuhanUtara{i:02d}" type="Sprite2D" parent="."]',
            f"position = Vector2({fmt_f(rx)}, {fmt_f(ry)})",
            "offset = Vector2(0, -34)",
            f"scale = Vector2({sc:.2f}, {sc:.2f})",
            'texture = ExtResource("reruntuhan")',
            "",
        ]

    # 4. Bamboo Posko Gate (1600, 2480) + South Entry Gate (1600, 4050) + NorthGate flanking wings
    lines += [
        '[node name="GerbangPosko" type="Sprite2D" parent="."]',
        "position = Vector2(1600, 2480)",
        "offset = Vector2(0, -58)",
        'texture = ExtResource("gerbang_bambu")',
        "",
        '[node name="GerbangSelatan" type="Sprite2D" parent="."]',
        "position = Vector2(1600, 4065)",
        "offset = Vector2(0, -56)",
        'texture = ExtResource("gerbang_selatan")',
        "",
    ]
    # Flanking bamboo/wood wings at NorthGate & SouthGate
    for tag, x, y, tex in [
        ("PagarBambuUtaraL1", 1365, 225, "pagar_bambu"),
        ("PagarBambuUtaraL2", 1468, 225, "pagar_bambu"),
        ("PagarBambuUtaraR1", 1732, 225, "pagar_bambu"),
        ("PagarBambuUtaraR2", 1835, 225, "pagar_bambu"),
        ("PagarKayuSelatanL1", 1365, 4065, "pagar_kayu"),
        ("PagarKayuSelatanL2", 1468, 4065, "pagar_kayu"),
        ("PagarKayuSelatanR1", 1732, 4065, "pagar_kayu"),
        ("PagarKayuSelatanR2", 1835, 4065, "pagar_kayu"),
    ]:
        lines += [
            f'[node name="{tag}" type="Sprite2D" parent="."]',
            f"position = Vector2({x}, {y})",
            "offset = Vector2(0, -28)",
            f'texture = ExtResource("{tex}")',
            "",
        ]

    # Curved bamboo palisade fence segments
    pf_idx = 1
    for curve in (geom["fence_nw"], geom["fence_ne"]):
        for fx, fy, ang in sample_polyline_by_step(curve, 118.0):
            if abs(fx - 1600.0) < 130.0 and abs(fy - 2480.0) < 50.0:
                continue
            lines += [
                f'[node name="PagarBambu{pf_idx:02d}" type="Sprite2D" parent="."]',
                f"position = Vector2({fmt_f(fx)}, {fmt_f(fy)})",
                "offset = Vector2(0, -28)",
                f"rotation = {ang:.3f}",
                'texture = ExtResource("pagar_bambu")',
                "",
            ]
            pf_idx += 1

    # 5. Pelita lanterns (Posko Gate, South Gate, North Gate, Side Alchemy Alcove, Crossroads, Pendapa)
    lanterns = [
        (1490, 2498), (1710, 2498),
        (1490, 4040), (1710, 4040),
        (1495, 248), (1705, 248),
        (1718, 3345), (1912, 3345),
        (1505, 3420),
        (1900, 3060),
    ]
    for i, (lx, ly) in enumerate(lanterns, 1):
        lines += [
            f'[node name="Pelita{i:02d}" type="Sprite2D" parent="."]',
            f"position = Vector2({lx}, {ly})",
            "offset = Vector2(0, -24)",
            'texture = ExtResource("pelita")',
            "",
        ]

    # 6. Dense 4-sided forest/bamboo perimeter + lush Northwest Bamboo Maze clusters
    keep_clear: list[tuple[float, float, float]] = [
        (1600.0, 2480.0, 175.0),
        (1600.0, 4050.0, 175.0),
        (1600.0, 225.0, 195.0),
        (ent["alchemy_pos"][0], ent["alchemy_pos"][1], 145.0),
        (ent["spawn_wira"][0], ent["spawn_wira"][1], 130.0),
        (ent["spawn_bahula"][0], ent["spawn_bahula"][1], 130.0),
    ]
    for _, _, (bx, by), _, _ in ent["buildings"]:
        keep_clear.append((bx, by, 170.0))
    for _, _, _, (px, py), _ in ent["patients"]:
        keep_clear.append((px, py, 105.0))
    for _, _, (hx, hy), _ in ent["herbs"]:
        keep_clear.append((hx, hy, 105.0))
    for _, _, _, (ex, ey), _ in ent["enemies"]:
        keep_clear.append((ex, ey, 130.0))
    for _, (sx, sy), _, _, _ in ent["signposts"]:
        keep_clear.append((sx, sy, 90.0))

    def is_clear_for_foliage(x: float, y: float, road_pad: float = 95.0) -> bool:
        for rc in geom["all_road_centers"]:
            if dist_to_polyline(x, y, rc) < road_pad:
                return False
        if dist_to_polyline(x, y, geom["stream_center"]) < 98.0:
            return False
        if math.hypot((x - 2520.0) / 290.0, (y - 3160.0) / 245.0) < 1.0:
            return False
        if math.hypot((x - 2580.0) / 285.0, (y - 960.0) / 235.0) < 1.0:
            return False
        if dist_to_polyline(x, y, geom["fence_nw"]) < 72.0 or dist_to_polyline(x, y, geom["fence_ne"]) < 72.0:
            return False
        for cx, cy, r in keep_clear:
            if math.hypot(x - cx, y - cy) < r:
                return False
        return True

    foliage_nodes: list[tuple[str, str, float, float, float]] = []
    # Outer dense visual frame on all 4 edges (bambu heavy on West, pohon/bambu North/South/East)
    edge_idx = 1
    for gx in range(-180, 3380, 145):
        for gy in (-90, 55, 4170, 4310):
            x = gx + rng.uniform(-34, 34)
            y = gy + rng.uniform(-28, 28)
            if abs(x - 1600.0) < 210.0 and (y < 290.0 or y > 3950.0):
                continue
            if dist_to_polyline(x, y, geom["stream_center"]) < 95.0:
                continue
            tex = "bambu" if (x < 1450.0 and rng.random() < 0.72) or rng.random() < 0.35 else "pohon"
            sc = rng.uniform(0.92, 1.18)
            foliage_nodes.append((f"TumbuhanTepi{edge_idx:03d}", tex, x, y, sc))
            edge_idx += 1

    for gy in range(180, 4060, 145):
        for gx in (-120, 45, 3145, 3295):
            x = gx + rng.uniform(-26, 26)
            y = gy + rng.uniform(-32, 32)
            if dist_to_polyline(x, y, geom["stream_center"]) < 95.0:
                continue
            tex = "bambu" if gx < 200 else ("bambu" if rng.random() < 0.42 else "pohon")
            sc = rng.uniform(0.90, 1.16)
            foliage_nodes.append((f"TumbuhanTepi{edge_idx:03d}", tex, x, y, sc))
            edge_idx += 1

    # Interior Northwest Bamboo Maze (dense tall bamboo clusters between the two west loops!)
    hutan_idx = 1
    placed_pts: list[tuple[float, float]] = []
    for _ in range(260):
        x = rng.uniform(160.0, 3040.0)
        y = rng.uniform(220.0, 2390.0)
        if not is_clear_for_foliage(x, y, road_pad=104.0):
            continue
        if any(math.hypot(x - px, y - py) < 125.0 for px, py in placed_pts):
            continue
        placed_pts.append((x, y))
        if x < 1550.0:
            tex = "bambu" if rng.random() < 0.72 else ("semak" if rng.random() < 0.5 else "pohon")
        else:
            tex = "pohon" if rng.random() < 0.46 else ("bambu" if rng.random() < 0.55 else "semak")
        sc = rng.uniform(0.84, 1.10)
        foliage_nodes.append((f"TumbuhanHutan{hutan_idx:03d}", tex, x, y, sc))
        hutan_idx += 1

    # Interior Posko greenery (light bananas, bushes & bamboo clusters along edges)
    posko_idx = 1
    for _ in range(95):
        x = rng.uniform(180.0, 2980.0)
        y = rng.uniform(2600.0, 3980.0)
        if not is_clear_for_foliage(x, y, road_pad=98.0):
            continue
        if any(math.hypot(x - px, y - py) < 135.0 for px, py in placed_pts):
            continue
        placed_pts.append((x, y))
        r = rng.random()
        tex = "pisang" if r < 0.34 else ("semak" if r < 0.72 else "bambu")
        sc = rng.uniform(0.76, 0.98)
        foliage_nodes.append((f"TumbuhanPosko{posko_idx:03d}", tex, x, y, sc))
        posko_idx += 1

    for name, tex, fx, fy, sc in foliage_nodes:
        off_y = -72.0 if tex in ("bambu", "pohon") else (-44.0 if tex == "pisang" else -18.0)
        lines += [
            f'[node name="{name}" type="Sprite2D" parent="."]',
            f"position = Vector2({fmt_f(fx)}, {fmt_f(fy)})",
            f"offset = Vector2(0, {fmt_f(off_y)})",
            f"scale = Vector2({sc:.2f}, {sc:.2f})",
            f'texture = ExtResource("{tex}")',
            "",
        ]

    return "\n".join(lines).strip() + "\n"


def build_main_tscn(geom: dict, ent: dict) -> str:
    ext_res = [
        ("Script", "res://scripts/stages/Stage02_HutanSendang.gd", "1_stage2"),
        ("PackedScene", "res://scenes/entities/PlayerTabib.tscn", "2_tabib"),
        ("PackedScene", "res://scenes/entities/PlayerBahula.tscn", "3_bahula"),
        ("PackedScene", "res://scenes/entities/VillagerPatient.tscn", "4_villager"),
        ("PackedScene", "res://scenes/entities/HerbNode.tscn", "5_herb"),
        ("PackedScene", "res://scenes/entities/EnemyPenjagaRimbun.tscn", "6_rimbun"),
        ("PackedScene", "res://scenes/entities/EnemyMuridTeluh.tscn", "7_murid"),
        ("PackedScene", "res://scenes/components/NorthGate.tscn", "8_gate"),
        ("PackedScene", "res://scenes/components/WoodenSignpost.tscn", "9_sign"),
        ("PackedScene", "res://scenes/components/QuestPointer.tscn", "10_ptr"),
        ("PackedScene", "res://scenes/components/ProxyCamera2D.tscn", "11_cam"),
        ("PackedScene", "res://scenes/components/AlchemyStation.tscn", "12_station"),
        ("PackedScene", "res://scenes/ui/GameHUD.tscn", "13_hud"),
        ("PackedScene", "res://scenes/ui/AlchemyTableUI.tscn", "14_alchemy_ui"),
        ("PackedScene", "res://scenes/ui/LontarUsadaUI.tscn", "15_lontar_ui"),
        ("PackedScene", "res://scenes/stages/Stage02_Lingkungan.tscn", "16_lingkungan"),
        ("PackedScene", "res://scenes/components/Stage01Audio.tscn", "17_audio"),
    ]

    unique_herbs = sorted({hid for _, hid, _, _ in ent["herbs"]})
    for hid in unique_herbs:
        ext_res.append(("Texture2D", f"res://assets/stage01/girah/herbal/{hid}_siap.svg", f"herb_{hid}_siap"))
        ext_res.append(("Texture2D", f"res://assets/stage01/girah/herbal/{hid}_dipanen.svg", f"herb_{hid}_dipanen"))

    # Collision segments for Bamboo Fence & Eastern Stream
    fence_segs = capsule_collision_segments(geom["fence_nw"], 18.0, 150.0) + capsule_collision_segments(
        geom["fence_ne"], 18.0, 150.0
    )
    stream_segs = capsule_collision_segments(geom["stream_center"], 46.0, 180.0)

    sub_shapes = [
        ("RectangleShape2D_top", "RectangleShape2D", "size = Vector2(3280, 120)"),
        ("RectangleShape2D_bottom", "RectangleShape2D", "size = Vector2(3280, 160)"),
        ("RectangleShape2D_left", "RectangleShape2D", "size = Vector2(200, 4280)"),
        ("RectangleShape2D_right", "RectangleShape2D", "size = Vector2(200, 4280)"),
        ("RectangleShape2D_ngate_wing", "RectangleShape2D", "size = Vector2(230, 56)"),
        ("RectangleShape2D_tenda", "RectangleShape2D", "size = Vector2(186, 106)"),
        ("RectangleShape2D_pendapa", "RectangleShape2D", "size = Vector2(196, 114)"),
        ("RectangleShape2D_alchemy_col", "RectangleShape2D", "size = Vector2(124, 62)"),
        ("RectangleShape2D_gate_pillar", "RectangleShape2D", "size = Vector2(70, 56)"),
        ("RectangleShape2D_gate_fog", "RectangleShape2D", "size = Vector2(184, 44)"),
        ("RectangleShape2D_gate_warn", "RectangleShape2D", "size = Vector2(190, 44)"),
        ("CapsuleShape2D_sendang_hulu", "CapsuleShape2D", "radius = 180.0\nheight = 460.0"),
        ("CapsuleShape2D_sendang_kabut", "CapsuleShape2D", "radius = 170.0\nheight = 445.0"),
    ]
    for i, (_, _, length, thick, _) in enumerate(fence_segs, 1):
        sub_shapes.append((f"FenceSeg_{i:02d}", "RectangleShape2D", f"size = Vector2({fmt_f(length)}, {fmt_f(thick)})"))
    for i, (_, _, length, thick, _) in enumerate(stream_segs, 1):
        sub_shapes.append((f"StreamSeg_{i:02d}", "RectangleShape2D", f"size = Vector2({fmt_f(length)}, {fmt_f(thick)})"))
    for i, (_, _, sc) in enumerate(ent["stones"], 1):
        rad = round(22.0 * sc, 1)
        hgt = round(84.0 * sc, 1)
        sub_shapes.append((f"StoneCol_{i:02d}", "CapsuleShape2D", f"radius = {fmt_f(rad)}\nheight = {fmt_f(hgt)}"))
    for i, (_, _, sc) in enumerate(ent["ruins"], 1):
        rad = round(24.0 * sc, 1)
        hgt = round(154.0 * sc, 1)
        sub_shapes.append((f"RuinCol_{i:02d}", "CapsuleShape2D", f"radius = {fmt_f(rad)}\nheight = {fmt_f(hgt)}"))

    lines = [f"[gd_scene load_steps={len(ext_res) + len(sub_shapes) + 1} format=3]", ""]
    for typ, path, rid in ext_res:
        lines.append(f'[ext_resource type="{typ}" path="{path}" id="{rid}"]')
    lines.append("")
    for sid, styp, body in sub_shapes:
        lines += [f'[sub_resource type="{styp}" id="{sid}"]', body, ""]

    lines += [
        '[node name="Stage02_HutanSendang" type="Node2D"]',
        'script = ExtResource("1_stage2")',
        "",
        '[node name="MapVisuals" type="Node2D" parent="."]',
        "z_index = -10",
        "",
        '[node name="Landmark_BambuPekat" type="Node2D" parent="MapVisuals"]',
        "position = Vector2(720, 470)",
        '[node name="Title" type="Label" parent="MapVisuals/Landmark_BambuPekat"]',
        "offset_left = -220.0",
        "offset_right = 220.0",
        "offset_bottom = 32.0",
        'text = "LABIRIN HUTAN BAMBU PEKAT"',
        "horizontal_alignment = 1",
        "theme_override_colors/font_color = Color(0.86, 0.96, 0.84, 0.92)",
        "theme_override_colors/font_outline_color = Color(0.10, 0.14, 0.11, 1)",
        "theme_override_constants/outline_size = 4",
        "theme_override_font_sizes/font_size = 15",
        "",
        '[node name="Landmark_SendangBerkabut" type="Node2D" parent="MapVisuals"]',
        "position = Vector2(2460, 680)",
        '[node name="Title" type="Label" parent="MapVisuals/Landmark_SendangBerkabut"]',
        "offset_left = -220.0",
        "offset_right = 220.0",
        "offset_bottom = 32.0",
        'text = "TEPI SENDANG BERKABUT"',
        "horizontal_alignment = 1",
        "theme_override_colors/font_color = Color(0.92, 0.82, 1.0, 0.92)",
        "theme_override_colors/font_outline_color = Color(0.12, 0.06, 0.18, 1)",
        "theme_override_constants/outline_size = 4",
        "theme_override_font_sizes/font_size = 15",
        "",
        '[node name="Landmark_SendangHulu" type="Node2D" parent="MapVisuals"]',
        "position = Vector2(2520, 2905)",
        '[node name="Title" type="Label" parent="MapVisuals/Landmark_SendangHulu"]',
        "offset_left = -180.0",
        "offset_right = 180.0",
        "offset_bottom = 32.0",
        'text = "SENDANG HULU"',
        "horizontal_alignment = 1",
        "theme_override_colors/font_color = Color(0.84, 0.98, 0.96, 0.92)",
        "theme_override_colors/font_outline_color = Color(0.08, 0.18, 0.20, 1)",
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
        # Bamboo Fence Collisions (Layer 1 — blocks everyone outside Posko Gate 1600, 2480)
        '[node name="BambooFenceCollision" type="StaticBody2D" parent="."]',
        "collision_layer = 1",
        "collision_mask = 0",
    ]
    for i, (cx, cy, _, _, rot) in enumerate(fence_segs, 1):
        lines += [
            f'[node name="FenceCol{i:02d}" type="CollisionShape2D" parent="BambooFenceCollision"]',
            f"position = Vector2({fmt_f(cx)}, {fmt_f(cy)})",
            f"rotation = {rot:.4f}",
            f'shape = SubResource("FenceSeg_{i:02d}")',
        ]
    lines += [
        '[node name="GatePillarLeft" type="CollisionShape2D" parent="BambooFenceCollision"]',
        "position = Vector2(1492, 2480)",
        'shape = SubResource("RectangleShape2D_gate_pillar")',
        '[node name="GatePillarRight" type="CollisionShape2D" parent="BambooFenceCollision"]',
        "position = Vector2(1708, 2480)",
        'shape = SubResource("RectangleShape2D_gate_pillar")',
        "",
        # Large Sendang Boulders & Northern Stone Ruins Collisions (Layer 1 — smooth rounded capsules)
        '[node name="RocksAndRuinsCollision" type="StaticBody2D" parent="."]',
        "collision_layer = 1",
        "collision_mask = 0",
    ]
    for i, (sx, sy, sc) in enumerate(ent["stones"], 1):
        lines += [
            f'[node name="BatuSendangCol{i:02d}" type="CollisionShape2D" parent="RocksAndRuinsCollision"]',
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
        # Water collisions (Sendang Hulu + Sendang Berkabut + Eastern Stream)
        '[node name="WaterCollision" type="StaticBody2D" parent="."]',
        "collision_layer = 1",
        "collision_mask = 0",
        '[node name="SendangHuluCol" type="CollisionShape2D" parent="WaterCollision"]',
        "position = Vector2(2520, 3160)",
        "rotation = 1.5708",
        'shape = SubResource("CapsuleShape2D_sendang_hulu")',
        '[node name="SendangBerkabutCol" type="CollisionShape2D" parent="WaterCollision"]',
        "position = Vector2(2580, 960)",
        "rotation = 1.5708",
        'shape = SubResource("CapsuleShape2D_sendang_kabut")',
    ]
    for i, (cx, cy, _, _, rot) in enumerate(stream_segs, 1):
        lines += [
            f'[node name="StreamCol{i:02d}" type="CollisionShape2D" parent="WaterCollision"]',
            f"position = Vector2({fmt_f(cx)}, {fmt_f(cy)})",
            f"rotation = {rot:.4f}",
            f'shape = SubResource("StreamSeg_{i:02d}")',
        ]

    lines += [
        "",
        # Buildings & Meja Alkimia solid collisions
        '[node name="PoskoBuildingsCollision" type="StaticBody2D" parent="."]',
        "collision_layer = 1",
        "collision_mask = 0",
    ]
    for bname, tex, _, (ccx, ccy), _ in ent["buildings"]:
        sh = "RectangleShape2D_tenda" if tex == "tenda" else "RectangleShape2D_pendapa"
        lines += [
            f'[node name="{bname}Col" type="CollisionShape2D" parent="PoskoBuildingsCollision"]',
            f"position = Vector2({fmt_f(ccx)}, {fmt_f(ccy)})",
            f'shape = SubResource("{sh}")',
        ]
    lines += [
        '[node name="AlchemyTableCol" type="CollisionShape2D" parent="PoskoBuildingsCollision"]',
        f"position = Vector2({fmt_f(ent['alchemy_pos'][0])}, {fmt_f(ent['alchemy_pos'][1])})",
        'shape = SubResource("RectangleShape2D_alchemy_col")',
        "",
        # FogBarrier at Gerbang Posko (1600, 2480) — Layer 2 blocks Tabib Wira only
        '[node name="FogBarrier" type="StaticBody2D" parent="."]',
        "position = Vector2(1600, 2480)",
        "collision_layer = 2",
        "collision_mask = 0",
        '[node name="PoskoGateBlocker" type="CollisionShape2D" parent="FogBarrier"]',
        'shape = SubResource("RectangleShape2D_gate_fog")',
        '[node name="FogWarningZone" type="Area2D" parent="FogBarrier"]',
        "collision_layer = 0",
        "collision_mask = 4",
        '[node name="WarnGate" type="CollisionShape2D" parent="FogBarrier/FogWarningZone"]',
        "position = Vector2(0, 26)",
        'shape = SubResource("RectangleShape2D_gate_warn")',
        "",
        # AlchemyStation (Meja Alkimia Posko)
        '[node name="AlchemyStation" parent="." instance=ExtResource("12_station")]',
        f"position = Vector2({fmt_f(ent['alchemy_pos'][0])}, {fmt_f(ent['alchemy_pos'][1])})",
        "",
        # NorthGate -> Stage 3
        '[node name="NorthGate" parent="." instance=ExtResource("8_gate")]',
        "position = Vector2(1600, 225)",
        'target_stage_label = "STAGE 3"',
        'target_stage_name = "Inti Desa Girah & Pedepokan"',
        'current_region_name = "Hutan Bambu & Sendang Hulu"',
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

    lines.append('[node name="Herbs" type="Node2D" parent="."]')
    for hname, hid, (hx, hy), danger in ent["herbs"]:
        lines += [
            f'[node name="{hname}" parent="Herbs" instance=ExtResource("5_herb")]',
            f"position = Vector2({fmt_f(hx)}, {fmt_f(hy)})",
            f'herb_id = "{hid}"',
            f'ready_texture = ExtResource("herb_{hid}_siap")',
            f'harvested_texture = ExtResource("herb_{hid}_dipanen")',
            "harvest_amount = 2",
            "respawn_time = 65.0",
            f"is_danger_zone = {'true' if danger else 'false'}",
            "",
        ]

    lines.append('[node name="Enemies" type="Node2D" parent="."]')
    for ename, ekind, disp, (ex, ey), hp in ent["enemies"]:
        ext_id = "6_rimbun" if ekind == "rimbun" else "7_murid"
        lines += [
            f'[node name="{ename}" parent="Enemies" instance=ExtResource("{ext_id}")]',
            f"position = Vector2({fmt_f(ex)}, {fmt_f(ey)})",
            f'enemy_name = "{disp}"',
            f"max_hp = {hp}",
            "danger_zone_max_y = 2440.0",
            "",
        ]

    lines += [
        '[node name="Entities" type="Node2D" parent="."]',
        "",
        '[node name="PlayerTabib" parent="Entities" instance=ExtResource("2_tabib")]',
        f"position = Vector2({fmt_f(ent['spawn_wira'][0])}, {fmt_f(ent['spawn_wira'][1])})",
        "",
        '[node name="PlayerBahula" parent="Entities" instance=ExtResource("3_bahula")]',
        f"position = Vector2({fmt_f(ent['spawn_bahula'][0])}, {fmt_f(ent['spawn_bahula'][1])})",
        "",
        '[node name="LingkunganSendang" parent="Entities" instance=ExtResource("16_lingkungan")]',
        "",
        '[node name="QuestPointer" parent="." instance=ExtResource("10_ptr")]',
        "use_lontar_style = true",
        "",
        '[node name="ProxyCamera2D" parent="." instance=ExtResource("11_cam")]',
        f"position = Vector2({fmt_f(ent['spawn_wira'][0])}, {fmt_f(ent['spawn_wira'][1])})",
        "",
        '[node name="GameHUD" parent="." instance=ExtResource("13_hud")]',
        "use_lontar_style = true",
        "",
        '[node name="AlchemyTableUI" parent="." instance=ExtResource("14_alchemy_ui")]',
        "use_lontar_style = true",
        "",
        '[node name="LontarUsadaUI" parent="." instance=ExtResource("15_lontar_ui")]',
        "use_lontar_style = true",
        "",
        '[node name="AudioSendang" parent="." instance=ExtResource("17_audio")]',
        "",
    ]

    return "\n".join(lines).strip() + "\n"


def main() -> None:
    geom = build_geometry()
    ent = stage2_entities()
    SCENE_ENV.write_text(build_lingkungan_tscn(geom, ent), encoding="utf-8")
    SCENE_MAIN.write_text(build_main_tscn(geom, ent), encoding="utf-8")
    print(f"Wrote {SCENE_ENV} ({SCENE_ENV.stat().st_size} bytes)")
    print(f"Wrote {SCENE_MAIN} ({SCENE_MAIN.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
