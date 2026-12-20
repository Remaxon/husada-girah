"""Generate Girah-harmonized 8-direction vector sprite sheets and HUD portraits
for Tabib Wira and Mpu Bahula, faithful to their character turnaround sheets.

Outputs:
  - assets/stage01/girah/wira/sheet.svg      (1024 x 3072: 8 cols x 24 rows, 128px cells)
      Rows  0..7 : idle   (4 frames, cols 0..3)
      Rows  8..15: walk   (8 frames, cols 0..7)
      Rows 16..23: sprint (8 frames, cols 0..7)
  - assets/stage01/girah/bahula/sheet.svg    (1536 x 3072: 12 cols x 24 rows, 128px cells)
      Rows  0..7 : idle   (4 frames, cols 0..3), attack (4 frames, cols 4..7), dash (2 frames, cols 8..9)
      Rows  8..15: walk   (8 frames, cols 0..7)
      Rows 16..23: sprint (8 frames, cols 0..7)
  - assets/stage01/girah/ui/potret_wira.svg   (96 x 96)
  - assets/stage01/girah/ui/potret_bahula.svg (96 x 96)

Directions (row index % 8):
  0: down (front), 1: down_right, 2: right, 3: up_right,
  4: up (back), 5: up_left, 6: left, 7: down_left
All 8 directions are drawn explicitly (no horizontal mirroring) so asymmetrical
props (Wira's left-hip herb basket & right wristband; Bahula's left-hip keris &
right pauldron/bracer) remain anatomically accurate in every facing.
"""
from __future__ import annotations

import math
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ART_DIR = ROOT / "assets" / "stage01" / "girah"

CELL = 128
# Girah harmonized warm-earthy palette (matches PANDUAN_GAYA.md & kartono_pulih.svg)
INK = "#312c28"
SKIN = "#ca9268"
SKIN_HI = "#e1ac80"
SKIN_SH = "#9e6a49"
SKIN_FOOT_SH = "#b47d56"

HAIR = "#2e262a"
HAIR_HI = "#4f4348"
BEARD = "#523a2d"

# Wira palette
W_IKET = "#5a464b"
W_IKET_STRIPE = "#d0be9b"
W_IKET_DARK = "#3e3136"
W_SASH_RED = "#91443a"
W_SASH_GOLD = "#cca25e"
W_BELT = "#6d5240"
W_SARUNG = "#e2d5b5"
W_SARUNG_SH = "#b7a789"
W_SARUNG_STRIPE = "#49403e"
W_STRAP = "#dcc89f"
W_BASKET = "#c69c5f"
W_BASKET_SH = "#9e7641"
W_BASKET_WEAVE = "#7c5c34"
W_BASKET_RIM = "#dab578"
W_LEAF = "#6e995a"
W_LEAF_SH = "#4f7342"
W_LEAF_HI = "#adc989"

# Bahula palette
B_HEADBAND = "#a75339"
B_HEADBAND_GOLD = "#d3a45b"
B_BRONZE = "#bc9654"
B_BRONZE_HI = "#d9b875"
B_BRONZE_SH = "#886736"
B_SASH_RED = "#964536"
B_SASH_GOLD = "#cea35e"
B_BELT = "#5a4638"
B_SHORTS = "#4c4345"
B_SHORTS_SH = "#362f31"
B_LOIN = "#a6583b"
B_LOIN_SH = "#7c3f2a"
B_KERIS = "#9e7145"
B_KERIS_SH = "#704c2d"
B_KERIS_HILT = "#5e3e2a"
B_BLADE = "#dad2be"
B_BLADE_EDGE = "#f4eedc"
B_SCLERA = "#f2e8d0"


def f(n: float) -> str:
    return f"{n:.2f}".rstrip("0").rstrip(".") if "." in f"{n:.2f}" else f"{n:.2f}"


def capsule_path(
    x1: float, y1: float, x2: float, y2: float, r1: float, r2: float
) -> str:
    dx, dy = x2 - x1, y2 - y1
    dist = math.hypot(dx, dy)
    if dist < 1e-4:
        return (
            f"M{f(x1-r1)} {f(y1)} a{f(r1)} {f(r1)} 0 1 0 {f(2*r1)} 0 "
            f"a{f(r1)} {f(r1)} 0 1 0 {f(-2*r1)} 0 Z"
        )
    nx, ny = -dy / dist, dx / dist
    ax1, ay1 = x1 + nx * r1, y1 + ny * r1
    bx1, by1 = x1 - nx * r1, y1 - ny * r1
    ax2, ay2 = x2 + nx * r2, y2 + ny * r2
    bx2, by2 = x2 - nx * r2, y2 - ny * r2
    return (
        f"M{f(ax1)} {f(ay1)} L{f(ax2)} {f(ay2)} "
        f"A{f(r2)} {f(r2)} 0 0 1 {f(bx2)} {f(by2)} "
        f"L{f(bx1)} {f(by1)} A{f(r1)} {f(r1)} 0 0 1 {f(ax1)} {f(ay1)} Z"
    )


def draw_leg(
    hx: float,
    hy: float,
    fx: float,
    fy: float,
    foot_dir: float,
    r_top: float,
    r_bot: float,
    color: str,
    bend_x: float = 0.0,
    is_shorts: bool = False,
) -> str:
    kx = (hx + fx) * 0.5 + bend_x
    ky = (hy + fy) * 0.5 + 1.4
    parts = []
    upper_col = B_SHORTS if is_shorts else color
    parts.append(
        f'<path d="{capsule_path(hx, hy, kx, ky, r_top, r_top * 0.9)}" '
        f'fill="{upper_col}" stroke="{INK}" stroke-width="2.1"/>'
    )
    parts.append(
        f'<path d="{capsule_path(kx, ky, fx, fy - 2.0, r_top * 0.86, r_bot)}" '
        f'fill="{color}" stroke="{INK}" stroke-width="2.1"/>'
    )
    if abs(foot_dir) < 0.25:
        parts.append(
            f'<path d="M{f(fx - r_bot - 1.8)} {f(fy - 2.6)} '
            f'Q{f(fx - r_bot - 2.8)} {f(fy + 2.0)} {f(fx)} {f(fy + 2.2)} '
            f'Q{f(fx + r_bot + 2.8)} {f(fy + 2.0)} {f(fx + r_bot + 1.8)} {f(fy - 2.6)} Z" '
            f'fill="{color}" stroke="{INK}" stroke-width="2.1"/>'
        )
    else:
        s = 1.0 if foot_dir > 0 else -1.0
        parts.append(
            f'<path d="M{f(fx - s * (r_bot + 1.4))} {f(fy - 3.4)} '
            f'L{f(fx + s * (r_bot + 5.8))} {f(fy - 0.6)} '
            f'Q{f(fx + s * (r_bot + 7.0))} {f(fy + 2.2)} {f(fx + s * (r_bot + 2.6))} {f(fy + 2.4)} '
            f'L{f(fx - s * (r_bot + 2.0))} {f(fy + 2.0)} '
            f'Q{f(fx - s * (r_bot + 2.8))} {f(fy + 0.2)} {f(fx - s * (r_bot + 1.4))} {f(fy - 3.4)} Z" '
            f'fill="{color}" stroke="{INK}" stroke-width="2.1"/>'
        )
    return "".join(parts)


def draw_arm(
    sx: float,
    sy: float,
    ex: float,
    ey: float,
    hx: float,
    hy: float,
    r_sh: float,
    r_el: float,
    r_wr: float,
    color: str,
    pauldron: bool = False,
    bracer: str | None = None,
    wristband: str | None = None,
) -> str:
    parts = []
    parts.append(
        f'<path d="{capsule_path(sx, sy, ex, ey, r_sh, r_el)}" '
        f'fill="{color}" stroke="{INK}" stroke-width="2.1"/>'
    )
    parts.append(
        f'<path d="{capsule_path(ex, ey, hx, hy, r_el * 0.95, r_wr)}" '
        f'fill="{color}" stroke="{INK}" stroke-width="2.1"/>'
    )
    parts.append(
        f'<circle cx="{f(hx)}" cy="{f(hy + 1.2)}" r="{f(r_wr + 1.4)}" '
        f'fill="{color}" stroke="{INK}" stroke-width="2.1"/>'
    )
    if bracer:
        bx1 = ex + (hx - ex) * 0.40
        by1 = ey + (hy - ey) * 0.40
        bx2 = ex + (hx - ex) * 0.85
        by2 = ey + (hy - ey) * 0.85
        parts.append(
            f'<path d="{capsule_path(bx1, by1, bx2, by2, r_el * 0.96, r_wr + 0.8)}" '
            f'fill="{bracer}" stroke="{INK}" stroke-width="1.9"/>'
        )
        parts.append(
            f'<line x1="{f(bx1)}" y1="{f(by1)}" x2="{f(bx2)}" y2="{f(by2)}" '
            f'stroke="{B_BRONZE_HI}" stroke-width="1.3" opacity="0.75"/>'
        )
    if wristband:
        wx1 = ex + (hx - ex) * 0.60
        wy1 = ey + (hy - ey) * 0.60
        wx2 = ex + (hx - ex) * 0.84
        wy2 = ey + (hy - ey) * 0.84
        parts.append(
            f'<path d="{capsule_path(wx1, wy1, wx2, wy2, r_wr + 0.7, r_wr + 0.7)}" '
            f'fill="{wristband}" stroke="{INK}" stroke-width="1.7"/>'
        )
    if pauldron:
        px = sx + (ex - sx) * 0.34
        py = sy + (ey - sy) * 0.34
        parts.append(
            f'<path d="{capsule_path(sx, sy - 1.6, px, py + 1.0, r_sh + 2.2, r_el + 1.7)}" '
            f'fill="{B_BRONZE}" stroke="{INK}" stroke-width="2.1"/>'
        )
        parts.append(
            f'<path d="M{f(sx - 2.0)} {f(sy - 2.8)} Q{f(sx + 1.5)} {f(sy - 0.5)} {f(px - 1.0)} {f(py)}" '
            f'fill="none" stroke="{B_BRONZE_HI}" stroke-width="1.7"/>'
        )
    return "".join(parts)


def gait_kinematics(gait: str, frame: int, direction: int) -> dict:
    ang_dir = direction * math.pi / 4.0
    dx = math.sin(ang_dir)
    dy = math.cos(ang_dir)

    if gait == "idle":
        t = frame / 4.0
        breathe = math.sin(t * math.tau)
        return {
            "bob": breathe * 0.9,
            "lean_x": 0.0,
            "lean_y": 0.0,
            "l_step": 0.0,
            "r_step": 0.0,
            "l_lift": 0.0,
            "r_lift": 0.0,
            "arm_swing": breathe * 0.12,
            "sway": breathe * 0.45,
            "dx": dx,
            "dy": dy,
            "dash": False,
        }

    if gait == "dash":
        t = frame / 2.0
        return {
            "bob": 5.5 + t * 1.0,
            "lean_x": dx * 9.5,
            "lean_y": dy * 3.8,
            "l_step": -1.15,
            "r_step": 1.15,
            "l_lift": 6.5,
            "r_lift": 1.5,
            "arm_swing": 1.15,
            "sway": 2.4,
            "dx": dx,
            "dy": dy,
            "dash": True,
        }

    if gait == "attack":
        lunge = [-0.25, 1.05, 0.80, 0.25][frame]
        return {
            "bob": 2.0 + max(0.0, lunge) * 2.2,
            "lean_x": dx * (lunge * 6.5),
            "lean_y": dy * (lunge * 2.4),
            "l_step": -0.55 * max(0.0, lunge),
            "r_step": 0.85 * max(0.0, lunge),
            "l_lift": 0.0,
            "r_lift": 2.0 if frame == 1 else 0.0,
            "arm_swing": 0.0,
            "sway": 0.0,
            "dx": dx,
            "dy": dy,
            "attack_frame": frame,
            "dash": False,
        }

    t = frame / 8.0
    ang = t * math.tau
    is_sprint = gait == "sprint"
    amp = 1.05 if is_sprint else 0.75
    lift_max = 8.0 if is_sprint else 4.8
    bob_amp = 3.0 if is_sprint else 1.8

    l_step = math.sin(ang) * amp
    r_step = -math.sin(ang) * amp
    l_lift = max(0.0, math.cos(ang)) * lift_max
    r_lift = max(0.0, -math.cos(ang)) * lift_max
    bob = -abs(math.cos(ang)) * bob_amp + (3.0 if is_sprint else 0.7)

    return {
        "bob": bob,
        "lean_x": dx * (5.2 if is_sprint else 1.8),
        "lean_y": dy * (2.2 if is_sprint else 0.7),
        "l_step": l_step,
        "r_step": r_step,
        "l_lift": l_lift,
        "r_lift": r_lift,
        "arm_swing": math.sin(ang) * (1.1 if is_sprint else 0.72),
        "sway": math.sin(ang) * (2.5 if is_sprint else 1.3),
        "dx": dx,
        "dy": dy,
        "dash": False,
    }


def draw_wira_basket(bx: float, by: float, tilt: float = 0.0, scale_x: float = 1.0) -> str:
    return (
        f'<g transform="translate({f(bx)} {f(by)}) rotate({f(tilt)}) scale({f(scale_x)} 1)">'
        f'<path d="M-4.5 -2 Q-12 -14 -8.5 -21 Q-2 -17 1 -5 Z" fill="{W_LEAF}" stroke="{INK}" stroke-width="1.9"/>'
        f'<path d="M-2 -3 Q-3 -19 3.5 -25 Q10 -17 4.5 -2 Z" fill="{W_LEAF}" stroke="{INK}" stroke-width="1.9"/>'
        f'<path d="M3.5 -2 Q11 -13 14.5 -17 Q14.5 -7 6.5 0 Z" fill="{W_LEAF_SH}" stroke="{INK}" stroke-width="1.9"/>'
        f'<path d="M-6.5 -15 L-2 -5 M2.5 -19.5 L2.2 -5 M10 -13 L5.5 -3" fill="none" stroke="{W_LEAF_HI}" stroke-width="1.3"/>'
        f'<path d="M-10 -3 L10 -3 L8 11 Q0 14 -8 11 Z" fill="{W_BASKET}" stroke="{INK}" stroke-width="2.0"/>'
        f'<path d="M2 -3 L10 -3 L8 11 Q4 12.5 1 12 Z" fill="{W_BASKET_SH}" opacity="0.7"/>'
        f'<path d="M-11 -3 Q0 -5.4 11 -3 L10.2 0.8 Q0 -1.4 -10.2 0.8 Z" fill="{W_BASKET_RIM}" stroke="{INK}" stroke-width="1.8"/>'
        f'<path d="M-5.5 1.2 L-4.5 10.5 M0 1.0 L0 11.2 M5.5 1.2 L4.5 10.5 M-8.2 5.4 Q0 6.8 8.2 5.4" '
        f'fill="none" stroke="{W_BASKET_WEAVE}" stroke-width="1.2"/>'
        f"</g>"
    )


def draw_wira_head(cx: float, cy: float, direction: int, sway: float = 0.0) -> str:
    parts = []
    front = direction in (0, 1, 7)
    back = direction in (3, 4, 5)
    side_r = direction == 2
    side_l = direction == 6
    face_shift = {1: 4.8, 7: -4.8, 3: 4.2, 5: -4.2}.get(direction, 0.0)
    tail_wag = sway * 1.6

    # Headband knot tails sticking out the back
    if side_r:
        parts.append(
            f'<path d="M{f(cx-13)} {f(cy-2)} Q{f(cx-22)} {f(cy-5.5+tail_wag)} {f(cx-26)} {f(cy-1+tail_wag)} '
            f'Q{f(cx-19)} {f(cy+2.5)} {f(cx-13)} {f(cy+1.2)} Z" fill="{W_IKET_DARK}" stroke="{INK}" stroke-width="1.9"/>'
            f'<path d="M{f(cx-13)} {f(cy)} Q{f(cx-22)} {f(cy+4.5+tail_wag)} {f(cx-24)} {f(cy+10+tail_wag)} '
            f'Q{f(cx-16)} {f(cy+8.5)} {f(cx-12)} {f(cy+2)} Z" fill="{W_IKET}" stroke="{INK}" stroke-width="1.9"/>'
        )
    elif side_l:
        parts.append(
            f'<path d="M{f(cx+13)} {f(cy-2)} Q{f(cx+22)} {f(cy-5.5+tail_wag)} {f(cx+26)} {f(cy-1+tail_wag)} '
            f'Q{f(cx+19)} {f(cy+2.5)} {f(cx+13)} {f(cy+1.2)} Z" fill="{W_IKET_DARK}" stroke="{INK}" stroke-width="1.9"/>'
            f'<path d="M{f(cx+13)} {f(cy)} Q{f(cx+22)} {f(cy+4.5+tail_wag)} {f(cx+24)} {f(cy+10+tail_wag)} '
            f'Q{f(cx+16)} {f(cy+8.5)} {f(cx+12)} {f(cy+2)} Z" fill="{W_IKET}" stroke="{INK}" stroke-width="1.9"/>'
        )
    elif direction == 1:
        parts.append(
            f'<path d="M{f(cx-14)} {f(cy-1)} Q{f(cx-22)} {f(cy+2.5+tail_wag)} {f(cx-23)} {f(cy+7+tail_wag)} '
            f'Q{f(cx-16)} {f(cy+7)} {f(cx-13)} {f(cy+1.2)} Z" fill="{W_IKET}" stroke="{INK}" stroke-width="1.8"/>'
        )
    elif direction == 7:
        parts.append(
            f'<path d="M{f(cx+14)} {f(cy-1)} Q{f(cx+22)} {f(cy+2.5+tail_wag)} {f(cx+23)} {f(cy+7+tail_wag)} '
            f'Q{f(cx+16)} {f(cy+7)} {f(cx+13)} {f(cy+1.2)} Z" fill="{W_IKET}" stroke="{INK}" stroke-width="1.8"/>'
        )

    if front or back:
        if direction != 1:
            parts.append(
                f'<ellipse cx="{f(cx - 17.0)}" cy="{f(cy + 2.8)}" rx="3.7" ry="4.5" '
                f'fill="{SKIN}" stroke="{INK}" stroke-width="2.0"/>'
            )
        if direction != 7:
            parts.append(
                f'<ellipse cx="{f(cx + 17.0)}" cy="{f(cy + 2.8)}" rx="3.7" ry="4.5" '
                f'fill="{SKIN_SH if front else SKIN}" stroke="{INK}" stroke-width="2.0"/>'
            )

    if side_r:
        parts.append(
            f'<path d="M{f(cx-14)} {f(cy-4)} Q{f(cx-14)} {f(cy-17)} {f(cx)} {f(cy-17)} '
            f'Q{f(cx+14)} {f(cy-17)} {f(cx+14.5)} {f(cy-2)} '
            f'L{f(cx+17.8)} {f(cy+2.4)} Q{f(cx+18.2)} {f(cy+4.6)} {f(cx+14.8)} {f(cy+5.6)} '
            f'Q{f(cx+14)} {f(cy+14)} {f(cx+2)} {f(cy+15.6)} '
            f'Q{f(cx-13)} {f(cy+15)} {f(cx-14)} {f(cy-4)} Z" '
            f'fill="{SKIN}" stroke="{INK}" stroke-width="2.2"/>'
        )
        parts.append(
            f'<path d="M{f(cx-9)} {f(cy+11)} Q{f(cx+2)} {f(cy+15)} {f(cx+12)} {f(cy+10)} '
            f'Q{f(cx+4)} {f(cy+12.5)} {f(cx-9)} {f(cy+11)} Z" fill="{SKIN_SH}" opacity="0.6"/>'
        )
    elif side_l:
        parts.append(
            f'<path d="M{f(cx+14)} {f(cy-4)} Q{f(cx+14)} {f(cy-17)} {f(cx)} {f(cy-17)} '
            f'Q{f(cx-14)} {f(cy-17)} {f(cx-14.5)} {f(cy-2)} '
            f'L{f(cx-17.8)} {f(cy+2.4)} Q{f(cx-18.2)} {f(cy+4.6)} {f(cx-14.8)} {f(cy+5.6)} '
            f'Q{f(cx-14)} {f(cy+14)} {f(cx-2)} {f(cy+15.6)} '
            f'Q{f(cx+13)} {f(cy+15)} {f(cx+14)} {f(cy-4)} Z" '
            f'fill="{SKIN}" stroke="{INK}" stroke-width="2.2"/>'
        )
        parts.append(
            f'<path d="M{f(cx+9)} {f(cy+11)} Q{f(cx-2)} {f(cy+15)} {f(cx-12)} {f(cy+10)} '
            f'Q{f(cx-4)} {f(cy+12.5)} {f(cx+9)} {f(cy+11)} Z" fill="{SKIN_SH}" opacity="0.6"/>'
        )
    else:
        parts.append(
            f'<ellipse cx="{f(cx)}" cy="{f(cy)}" rx="17.0" ry="16.2" '
            f'fill="{SKIN}" stroke="{INK}" stroke-width="2.2"/>'
        )
        if front:
            parts.append(
                f'<path d="M{f(cx+9)} {f(cy-12)} A16 15.5 0 0 1 {f(cx+4.5)} {f(cy+15)} '
                f'Q{f(cx+12)} {f(cy+6)} {f(cx+9)} {f(cy-12)} Z" fill="{SKIN_SH}" opacity="0.5"/>'
            )

    if back:
        parts.append(
            f'<path d="M{f(cx-16.8)} {f(cy+2)} Q{f(cx-17.2)} {f(cy-17.2)} {f(cx)} {f(cy-17.6)} '
            f'Q{f(cx+17.2)} {f(cy-17.2)} {f(cx+16.8)} {f(cy+2)} '
            f'Q{f(cx+12)} {f(cy+13)} {f(cx)} {f(cy+13.5)} '
            f'Q{f(cx-12)} {f(cy+13)} {f(cx-16.8)} {f(cy+2)} Z" '
            f'fill="{HAIR}" stroke="{INK}" stroke-width="2.2"/>'
        )
        kx = cx - face_shift * 0.65
        parts.append(
            f'<path d="M{f(cx-16.6)} {f(cy-6.8)} Q{f(cx)} {f(cy-2.2)} {f(cx+16.6)} {f(cy-6.8)} '
            f'L{f(cx+16.8)} {f(cy-0.2)} Q{f(cx)} {f(cy+4.2)} {f(cx-16.8)} {f(cy-0.2)} Z" '
            f'fill="{W_IKET}" stroke="{INK}" stroke-width="1.9"/>'
            f'<path d="M{f(cx-15.4)} {f(cy-4.0)} Q{f(cx)} {f(cy+0.2)} {f(cx+15.4)} {f(cy-4.0)}" '
            f'fill="none" stroke="{W_IKET_STRIPE}" stroke-width="2.0" opacity="0.88"/>'
        )
        parts.append(
            f'<path d="M{f(kx-1.2)} {f(cy+2.5)} Q{f(kx-8)} {f(cy+10)} {f(kx-11+tail_wag*0.5)} {f(cy+14.5)} '
            f'Q{f(kx-4.5)} {f(cy+13.5)} {f(kx)} {f(cy+5.5)} Z" fill="{W_IKET}" stroke="{INK}" stroke-width="1.8"/>'
            f'<path d="M{f(kx+1.2)} {f(cy+2.5)} Q{f(kx+8)} {f(cy+10)} {f(kx+11+tail_wag*0.5)} {f(cy+14.5)} '
            f'Q{f(kx+4.5)} {f(cy+13.5)} {f(kx)} {f(cy+5.5)} Z" fill="{W_IKET_DARK}" stroke="{INK}" stroke-width="1.8"/>'
            f'<circle cx="{f(kx)}" cy="{f(cy+2.6)}" r="3.6" fill="{W_IKET}" stroke="{INK}" stroke-width="1.8"/>'
        )
    elif side_r:
        parts.append(
            f'<path d="M{f(cx-14.5)} {f(cy-1)} Q{f(cx-15)} {f(cy-17.5)} {f(cx+1)} {f(cy-17.5)} '
            f'Q{f(cx+14.5)} {f(cy-16)} {f(cx+14.8)} {f(cy-4)} '
            f'Q{f(cx+4)} {f(cy-6.5)} {f(cx-2)} {f(cy-2)} '
            f'L{f(cx-3)} {f(cy+4.5)} Q{f(cx-13)} {f(cy+7.5)} {f(cx-14.5)} {f(cy-1)} Z" '
            f'fill="{HAIR}" stroke="{INK}" stroke-width="2.1"/>'
        )
        parts.append(
            f'<path d="M{f(cx-14.4)} {f(cy-4.5)} Q{f(cx+1)} {f(cy-10.8)} {f(cx+14.6)} {f(cy-8.0)} '
            f'L{f(cx+14.8)} {f(cy-3.4)} Q{f(cx+1)} {f(cy-5.8)} {f(cx-14.2)} {f(cy+0.8)} Z" '
            f'fill="{W_IKET}" stroke="{INK}" stroke-width="1.9"/>'
            f'<path d="M{f(cx-13.2)} {f(cy-2.2)} Q{f(cx+1)} {f(cy-8.2)} {f(cx+13.6)} {f(cy-5.8)}" '
            f'fill="none" stroke="{W_IKET_STRIPE}" stroke-width="2.0"/>'
        )
        parts.append(
            f'<ellipse cx="{f(cx - 2.8)}" cy="{f(cy + 3.2)}" rx="3.4" ry="4.3" '
            f'fill="{SKIN}" stroke="{INK}" stroke-width="1.9"/>'
            f'<path d="M{f(cx-3.0)} {f(cy+1.6)} Q{f(cx-1.3)} {f(cy+3.2)} {f(cx-2.8)} {f(cy+4.8)}" '
            f'fill="none" stroke="{SKIN_SH}" stroke-width="1.3"/>'
        )
        parts.append(
            f'<path d="M{f(cx+7.8)} {f(cy-1.2)} Q{f(cx+10.2)} {f(cy-2.4)} {f(cx+12.2)} {f(cy-1.2)}" '
            f'fill="none" stroke="{INK}" stroke-width="1.6"/>'
            f'<circle cx="{f(cx+10.2)}" cy="{f(cy+1.8)}" r="1.7" fill="{INK}"/>'
            f'<path d="M{f(cx+8.8)} {f(cy+8.8)} Q{f(cx+11.6)} {f(cy+10.2)} {f(cx+13.6)} {f(cy+8.2)}" '
            f'fill="none" stroke="#6d4736" stroke-width="1.6"/>'
        )
    elif side_l:
        parts.append(
            f'<path d="M{f(cx+14.5)} {f(cy-1)} Q{f(cx+15)} {f(cy-17.5)} {f(cx-1)} {f(cy-17.5)} '
            f'Q{f(cx-14.5)} {f(cy-16)} {f(cx-14.8)} {f(cy-4)} '
            f'Q{f(cx-4)} {f(cy-6.5)} {f(cx+2)} {f(cy-2)} '
            f'L{f(cx+3)} {f(cy+4.5)} Q{f(cx+13)} {f(cy+7.5)} {f(cx+14.5)} {f(cy-1)} Z" '
            f'fill="{HAIR}" stroke="{INK}" stroke-width="2.1"/>'
        )
        parts.append(
            f'<path d="M{f(cx+14.4)} {f(cy-4.5)} Q{f(cx-1)} {f(cy-10.8)} {f(cx-14.6)} {f(cy-8.0)} '
            f'L{f(cx-14.8)} {f(cy-3.4)} Q{f(cx-1)} {f(cy-5.8)} {f(cx+14.2)} {f(cy+0.8)} Z" '
            f'fill="{W_IKET}" stroke="{INK}" stroke-width="1.9"/>'
            f'<path d="M{f(cx+13.2)} {f(cy-2.2)} Q{f(cx-1)} {f(cy-8.2)} {f(cx-13.6)} {f(cy-5.8)}" '
            f'fill="none" stroke="{W_IKET_STRIPE}" stroke-width="2.0"/>'
        )
        parts.append(
            f'<ellipse cx="{f(cx + 2.8)}" cy="{f(cy + 3.2)}" rx="3.4" ry="4.3" '
            f'fill="{SKIN}" stroke="{INK}" stroke-width="1.9"/>'
            f'<path d="M{f(cx+3.0)} {f(cy+1.6)} Q{f(cx+1.3)} {f(cy+3.2)} {f(cx+2.8)} {f(cy+4.8)}" '
            f'fill="none" stroke="{SKIN_SH}" stroke-width="1.3"/>'
        )
        parts.append(
            f'<path d="M{f(cx-7.8)} {f(cy-1.2)} Q{f(cx-10.2)} {f(cy-2.4)} {f(cx-12.2)} {f(cy-1.2)}" '
            f'fill="none" stroke="{INK}" stroke-width="1.6"/>'
            f'<circle cx="{f(cx-10.2)}" cy="{f(cy+1.8)}" r="1.7" fill="{INK}"/>'
            f'<path d="M{f(cx-8.8)} {f(cy+8.8)} Q{f(cx-11.6)} {f(cy+10.2)} {f(cx-13.6)} {f(cy+8.2)}" '
            f'fill="none" stroke="#6d4736" stroke-width="1.6"/>'
        )
    else:
        # Front / 3/4 front — faithful diagonal-wrapped headband from Wira turnaround!
        parts.append(
            f'<path d="M{f(cx-17.0)} {f(cy-1.5)} Q{f(cx-17.2)} {f(cy-17.5)} {f(cx)} {f(cy-17.8)} '
            f'Q{f(cx+17.2)} {f(cy-17.5)} {f(cx+17.0)} {f(cy-1.5)} '
            f'Q{f(cx+8)} {f(cy-6.8)} {f(cx+face_shift*0.3)} {f(cy-7.4)} '
            f'Q{f(cx-8)} {f(cy-6.8)} {f(cx-17.0)} {f(cy-1.5)} Z" '
            f'fill="{HAIR}" stroke="{INK}" stroke-width="2.1"/>'
        )
        # Layered diagonal iket folds across forehead
        parts.append(
            f'<path d="M{f(cx-16.8)} {f(cy-5.2)} Q{f(cx-2)} {f(cy-15.5)} {f(cx+16.0)} {f(cy-7.2)} '
            f'L{f(cx+16.6)} {f(cy-2.2)} Q{f(cx)} {f(cy-9.0)} {f(cx-16.8)} {f(cy-0.8)} Z" '
            f'fill="{W_IKET}" stroke="{INK}" stroke-width="1.9"/>'
            f'<path d="M{f(cx-15.2)} {f(cy-4.6)} Q{f(cx-2)} {f(cy-13.0)} {f(cx+9.5)} {f(cy-10.2)}" '
            f'fill="none" stroke="{W_IKET_STRIPE}" stroke-width="2.2"/>'
            f'<path d="M{f(cx-1.5)} {f(cy-11.2)} Q{f(cx+8)} {f(cy-8.5)} {f(cx+15.6)} {f(cy-4.2)}" '
            f'fill="none" stroke="{INK}" stroke-width="1.5"/>'
        )
        fx = cx + face_shift
        eye_sp = 5.8 if direction == 0 else 4.7
        parts.append(
            f'<path d="M{f(fx-eye_sp-2.4)} {f(cy-1.6)} Q{f(fx-eye_sp)} {f(cy-3.0)} {f(fx-eye_sp+2.2)} {f(cy-1.6)}" '
            f'fill="none" stroke="{INK}" stroke-width="1.6"/>'
            f'<path d="M{f(fx+eye_sp-2.2)} {f(cy-1.6)} Q{f(fx+eye_sp)} {f(cy-3.0)} {f(fx+eye_sp+2.4)} {f(cy-1.6)}" '
            f'fill="none" stroke="{INK}" stroke-width="1.6"/>'
            f'<circle cx="{f(fx-eye_sp)}" cy="{f(cy+1.6)}" r="1.8" fill="{INK}"/>'
            f'<circle cx="{f(fx+eye_sp)}" cy="{f(cy+1.6)}" r="1.8" fill="{INK}"/>'
            f'<path d="M{f(fx-1.2)} {f(cy+4.6)} Q{f(fx)} {f(cy+5.6)} {f(fx+1.2)} {f(cy+4.6)}" '
            f'fill="none" stroke="#7d533c" stroke-width="1.4"/>'
            f'<path d="M{f(fx-4.0)} {f(cy+8.2)} Q{f(fx)} {f(cy+11.2)} {f(fx+4.0)} {f(cy+8.2)}" '
            f'fill="none" stroke="#6c4534" stroke-width="1.7"/>'
        )
    return "".join(parts)


def draw_wira_frame(direction: int, gait: str, frame: int) -> str:
    k = gait_kinematics(gait, frame, direction)
    cx = 64.0 + k["lean_x"] * 0.45
    feet_y = 94.0
    bob = max(-0.5, k["bob"])
    hip_y = 67.5 + bob
    sh_y = 47.5 + bob
    head_y = 30.5 + bob
    sway = k["sway"]

    side_r = direction == 2
    side_l = direction == 6
    back = direction in (3, 4, 5)
    front = direction in (0, 1, 7)

    ang = direction * math.pi / 4.0
    char_left_x = math.cos(ang)

    lat = 5.8
    r_hip_x = cx - char_left_x * lat
    l_hip_x = cx + char_left_x * lat
    stride_x = 15.5 * k["dx"]
    stride_y = 5.6 * k["dy"]
    r_fx = r_hip_x + k["r_step"] * stride_x
    r_fy = feet_y + k["r_step"] * stride_y - k["r_lift"]
    l_fx = l_hip_x + k["l_step"] * stride_x
    l_fy = feet_y + k["l_step"] * stride_y - k["l_lift"]

    foot_dir = k["dx"]
    r_bend = k["dx"] * (3.6 if k["r_lift"] > 0.5 else 1.4)
    l_bend = k["dx"] * (3.6 if k["l_lift"] > 0.5 else 1.4)

    leg_r = draw_leg(r_hip_x, hip_y, r_fx, r_fy, foot_dir, 4.5, 3.3, SKIN_FOOT_SH if side_l else SKIN, r_bend)
    leg_l = draw_leg(l_hip_x, hip_y, l_fx, l_fy, foot_dir, 4.5, 3.3, SKIN_FOOT_SH if side_r else SKIN, l_bend)

    sh_lat = 11.2
    r_sx = cx - char_left_x * sh_lat
    l_sx = cx + char_left_x * sh_lat
    arm_amp = 12.2
    r_hx = r_sx - char_left_x * 2.5 + (-k["arm_swing"] * arm_amp * k["dx"])
    r_hy = sh_y + 21.0 - abs(k["arm_swing"]) * 2.6 + (-k["arm_swing"] * 3.8 * k["dy"])
    r_ex = (r_sx + r_hx) * 0.5 - k["dx"] * 2.4 - char_left_x * 1.5
    r_ey = (sh_y + r_hy) * 0.5 + 1.0

    # Herb basket at Wira's LEFT hip (clearly peeks behind back in SIDE RIGHT!)
    if side_r:
        basket_x = cx - 9.2
    elif side_l:
        basket_x = cx + 2.2
    else:
        basket_x = cx + char_left_x * 13.0
    basket_y = hip_y + 1.5 + sway * 0.35

    l_hx = basket_x - char_left_x * 1.8 + (k["arm_swing"] * 3.0 * k["dx"])
    l_hy = sh_y + 15.8 - abs(k["arm_swing"]) * 1.2
    l_ex = (l_sx + l_hx) * 0.5 + char_left_x * 3.2 - k["dx"] * 1.5
    l_ey = (sh_y + l_hy) * 0.5 + 1.2

    arm_r = draw_arm(r_sx, sh_y + 2.0, r_ex, r_ey, r_hx, r_hy, 4.2, 3.5, 3.0, SKIN_SH if side_l else SKIN, wristband=W_BELT)
    arm_l = draw_arm(l_sx, sh_y + 2.0, l_ex, l_ey, l_hx, l_hy, 4.2, 3.5, 3.0, SKIN_SH if side_r else SKIN)

    tw = 8.4 if (side_r or side_l) else (12.0 if direction in (0, 4) else 10.4)
    torso = []
    torso.append(
        f'<rect x="{f(cx - 4.4)}" y="{f(head_y + 12.0)}" width="8.8" height="7.5" rx="2.8" '
        f'fill="{SKIN}" stroke="{INK}" stroke-width="2.0"/>'
    )
    torso.append(
        f'<path d="M{f(cx - tw)} {f(sh_y + 1.5)} Q{f(cx)} {f(sh_y - 2.6)} {f(cx + tw)} {f(sh_y + 1.5)} '
        f'L{f(cx + tw * 0.92)} {f(hip_y + 1.0)} Q{f(cx)} {f(hip_y + 3.4)} {f(cx - tw * 0.92)} {f(hip_y + 1.0)} Z" '
        f'fill="{SKIN}" stroke="{INK}" stroke-width="2.2"/>'
    )
    torso.append(
        f'<path d="M{f(cx + tw * 0.25)} {f(sh_y + 1)} L{f(cx + tw * 0.92)} {f(sh_y + 2)} '
        f'L{f(cx + tw * 0.85)} {f(hip_y)} L{f(cx + tw * 0.2)} {f(hip_y)} Z" fill="{SKIN_SH}" opacity="0.45"/>'
    )

    sash_top_x = cx + char_left_x * (tw * 0.65)
    sash_bot_x = cx - char_left_x * (tw * 0.72)
    if side_r:
        torso.append(
            f'<path d="M{f(cx - 1.5)} {f(sh_y + 0.5)} L{f(cx + 6.2)} {f(sh_y + 1.5)} '
            f'L{f(cx + 7.4)} {f(hip_y - 2.0)} L{f(cx + 0.5)} {f(hip_y - 1.0)} Z" '
            f'fill="{W_SASH_RED}" stroke="{INK}" stroke-width="1.8"/>'
            f'<line x1="{f(cx+2.4)}" y1="{f(sh_y+1.2)}" x2="{f(cx+4.2)}" y2="{f(hip_y-1.6)}" '
            f'stroke="{W_SASH_GOLD}" stroke-width="1.7"/>'
        )
    elif side_l:
        torso.append(
            f'<path d="M{f(cx - 6.0)} {f(sh_y + 1.0)} L{f(cx + 1.8)} {f(sh_y + 0.5)} '
            f'L{f(cx - 0.5)} {f(hip_y - 1.0)} L{f(cx - 7.4)} {f(hip_y - 2.0)} Z" '
            f'fill="{W_SASH_RED}" stroke="{INK}" stroke-width="1.8"/>'
            f'<line x1="{f(cx-2.2)}" y1="{f(sh_y+1.2)}" x2="{f(cx-4.2)}" y2="{f(hip_y-1.6)}" '
            f'stroke="{W_SASH_GOLD}" stroke-width="1.7"/>'
        )
    else:
        torso.append(
            f'<path d="M{f(sash_top_x - 3.9)} {f(sh_y + 0.2)} L{f(sash_top_x + 3.9)} {f(sh_y + 1.6)} '
            f'L{f(sash_bot_x + 3.7)} {f(hip_y - 1.2)} L{f(sash_bot_x - 3.7)} {f(hip_y - 2.4)} Z" '
            f'fill="{W_SASH_RED}" stroke="{INK}" stroke-width="1.8"/>'
            f'<line x1="{f(sash_top_x)}" y1="{f(sh_y + 1.0)}" x2="{f(sash_bot_x)}" y2="{f(hip_y - 1.8)}" '
            f'stroke="{W_SASH_GOLD}" stroke-width="1.8"/>'
        )

    strap_top_x = cx - char_left_x * (tw * 0.68)
    if not side_r:
        torso.append(
            f'<line x1="{f(strap_top_x)}" y1="{f(sh_y + 0.8)}" x2="{f(basket_x - char_left_x * 2.5)}" y2="{f(basket_y - 1.0)}" '
            f'stroke="{INK}" stroke-width="4.8"/>'
            f'<line x1="{f(strap_top_x)}" y1="{f(sh_y + 0.8)}" x2="{f(basket_x - char_left_x * 2.5)}" y2="{f(basket_y - 1.0)}" '
            f'stroke="{W_STRAP}" stroke-width="2.4"/>'
        )

    torso.append(
        f'<path d="M{f(cx - tw * 0.96)} {f(hip_y - 3.2)} Q{f(cx)} {f(hip_y - 1.2)} {f(cx + tw * 0.96)} {f(hip_y - 3.2)} '
        f'L{f(cx + tw * 0.98)} {f(hip_y + 1.8)} Q{f(cx)} {f(hip_y + 3.6)} {f(cx - tw * 0.98)} {f(hip_y + 1.8)} Z" '
        f'fill="{W_BELT}" stroke="{INK}" stroke-width="1.9"/>'
    )

    sw = tw * 1.15
    hem_y = hip_y + 18.0
    hem_shift = sway * 1.2
    sarung = []
    sarung.append(
        f'<path d="M{f(cx - tw * 0.96)} {f(hip_y + 1.2)} Q{f(cx)} {f(hip_y + 3.0)} {f(cx + tw * 0.96)} {f(hip_y + 1.2)} '
        f'L{f(cx + sw + hem_shift)} {f(hem_y)} Q{f(cx + hem_shift)} {f(hem_y + 2.8)} {f(cx - sw + hem_shift)} {f(hem_y)} Z" '
        f'fill="{W_SARUNG}" stroke="{INK}" stroke-width="2.2"/>'
    )
    sarung.append(
        f'<path d="M{f(cx + tw * 0.2)} {f(hip_y + 2.2)} L{f(cx + tw * 0.92)} {f(hip_y + 1.4)} '
        f'L{f(cx + sw + hem_shift)} {f(hem_y)} L{f(cx + sw * 0.15 + hem_shift)} {f(hem_y + 1.4)} Z" '
        f'fill="{W_SARUNG_SH}" opacity="0.65"/>'
    )
    sarung.append(
        f'<path d="M{f(cx - sw * 0.85 + hem_shift)} {f(hem_y - 3.2)} Q{f(cx + hem_shift)} {f(hem_y - 1.0)} '
        f'{f(cx + sw * 0.85 + hem_shift)} {f(hem_y - 3.2)}" fill="none" stroke="{W_SARUNG_STRIPE}" stroke-width="2.1"/>'
    )
    if front or back:
        sarung.append(
            f'<path d="M{f(cx - sw * 0.72)} {f(hip_y + 4.0)} L{f(cx - sw * 0.12 + hem_shift * 0.5)} {f(hip_y + 11.8)} '
            f'M{f(cx - sw * 0.82)} {f(hip_y + 7.5)} L{f(cx - sw * 0.35 + hem_shift * 0.5)} {f(hip_y + 13.8)} '
            f'M{f(cx + sw * 0.25)} {f(hip_y + 3.8)} L{f(cx + sw * 0.65 + hem_shift * 0.5)} {f(hip_y + 9.4)}" '
            f'fill="none" stroke="{W_SARUNG_STRIPE}" stroke-width="2.1"/>'
            f'<line x1="{f(cx)}" y1="{f(hip_y + 3.0)}" x2="{f(cx + hem_shift * 0.6)}" y2="{f(hem_y + 1.0)}" '
            f'stroke="{INK}" stroke-width="1.35" opacity="0.65"/>'
        )
    else:
        s = 1.0 if side_r else -1.0
        sarung.append(
            f'<path d="M{f(cx - s * 4.8)} {f(hip_y + 4.5)} L{f(cx + s * 5.2 + hem_shift * 0.5)} {f(hip_y + 11.2)} '
            f'M{f(cx - s * 5.5)} {f(hip_y + 8.5)} L{f(cx + s * 2.8 + hem_shift * 0.5)} {f(hip_y + 13.8)}" '
            f'fill="none" stroke="{W_SARUNG_STRIPE}" stroke-width="2.0"/>'
        )

    basket = draw_wira_basket(
        basket_x,
        basket_y,
        tilt=sway * 2.2 - char_left_x * 4.0,
        scale_x=-1.0 if (side_r or back) else 1.0,
    )
    head = draw_wira_head(cx + k["lean_x"] * 0.35, head_y, direction, sway)

    layers = []
    if side_r:
        layers.extend([basket, arm_l, leg_l, leg_r, "".join(sarung), "".join(torso), arm_r, head])
    elif side_l:
        layers.extend([arm_r, leg_r, leg_l, "".join(sarung), "".join(torso), basket, arm_l, head])
    elif back:
        layers.extend([leg_l, leg_r, "".join(sarung), "".join(torso), basket, arm_l, arm_r, head])
    else:
        if direction == 1:
            layers.extend([leg_l, leg_r, "".join(sarung), "".join(torso), arm_r, basket, arm_l, head])
        else:
            layers.extend([leg_r, leg_l, "".join(sarung), "".join(torso), arm_r, basket, arm_l, head])
    return "".join(layers)


def draw_bahula_keris(
    kx: float, ky: float, angle_deg: float, drawn: bool = False, glow: bool = False
) -> str:
    if not drawn:
        return (
            f'<g transform="translate({f(kx)} {f(ky)}) rotate({f(angle_deg)})">'
            f'<path d="M-3.0 -3 L3.0 -3 L2.0 19 L0 23.0 L-2.0 19 Z" '
            f'fill="{B_KERIS}" stroke="{INK}" stroke-width="1.9"/>'
            f'<path d="M0 -3 L3.0 -3 L2.0 19 L0 23.0 Z" fill="{B_KERIS_SH}" opacity="0.55"/>'
            f'<path d="M-6.0 -5.8 Q0 -8.0 6.0 -4.8 L4.8 -1.5 Q0 -3.2 -5.2 -2.2 Z" '
            f'fill="{B_BRONZE}" stroke="{INK}" stroke-width="1.8"/>'
            f'<path d="M-2.4 -5.8 Q-3.8 -11.0 -0.8 -13.2 Q2.6 -13.2 2.6 -9.4 L2.0 -5.4 Z" '
            f'fill="{B_KERIS_HILT}" stroke="{INK}" stroke-width="1.8"/>'
            f"</g>"
        )
    smear = ""
    if glow:
        smear = (
            f'<path d="M-8 4 Q10 14 2 28 Q-6 22 -2 10 Z" '
            f'fill="#efd78d" opacity="0.45"/>'
        )
    return (
        f'<g transform="translate({f(kx)} {f(ky)}) rotate({f(angle_deg)})">'
        f"{smear}"
        f'<path d="M-2.5 -2 L2.5 -2 Q4.6 5.5 1.4 11 Q-2.4 16.5 1.2 22 L-0.4 27.5 L-2.8 21 Q-4.4 14.5 -1.4 9 Q1.4 3.5 -2.5 -2 Z" '
        f'fill="{B_BLADE}" stroke="{INK}" stroke-width="1.8"/>'
        f'<path d="M0 -1 Q2.8 5.5 0 11 Q-2.2 16.5 0 23" fill="none" stroke="{B_BLADE_EDGE}" stroke-width="1.3"/>'
        f'<rect x="-5.0" y="-4.8" width="10" height="3.2" rx="1.3" fill="{B_BRONZE}" stroke="{INK}" stroke-width="1.6"/>'
        f'<rect x="-2.2" y="-10.8" width="4.4" height="6.4" rx="1.5" fill="{B_KERIS_HILT}" stroke="{INK}" stroke-width="1.6"/>'
        f"</g>"
    )


def draw_bahula_head(
    cx: float, cy: float, direction: int, sway: float = 0.0, fierce: bool = False, dash: bool = False
) -> str:
    parts = []
    front = direction in (0, 1, 7)
    back = direction in (3, 4, 5)
    side_r = direction == 2
    side_l = direction == 6
    face_shift = {1: 4.8, 7: -4.8, 3: 4.2, 5: -4.2}.get(direction, 0.0)
    hair_wag = sway * 1.6 + (-6.5 if (dash and side_r) else (6.5 if (dash and side_l) else 0.0))

    if front:
        parts.append(
            f'<path d="M{f(cx-15.5)} {f(cy-2)} Q{f(cx-20.5)} {f(cy+11)} {f(cx-19.5+hair_wag*0.4)} {f(cy+20)} '
            f'L{f(cx-11)} {f(cy+16)} L{f(cx+11)} {f(cy+16)} L{f(cx+19.5+hair_wag*0.4)} {f(cy+20)} '
            f'Q{f(cx+20.5)} {f(cy+11)} {f(cx+15.5)} {f(cy-2)} Z" '
            f'fill="{HAIR}" stroke="{INK}" stroke-width="2.1"/>'
        )
    elif side_r:
        parts.append(
            f'<path d="M{f(cx-13)} {f(cy-5)} Q{f(cx-21)} {f(cy+6)} {f(cx-24+hair_wag)} {f(cy+15)} '
            f'L{f(cx-17+hair_wag*0.7)} {f(cy+15)} L{f(cx-21+hair_wag)} {f(cy+21.5)} '
            f'Q{f(cx-9)} {f(cy+19)} {f(cx-4)} {f(cy+10)} Z" '
            f'fill="{HAIR}" stroke="{INK}" stroke-width="2.1"/>'
        )
    elif side_l:
        parts.append(
            f'<path d="M{f(cx+13)} {f(cy-5)} Q{f(cx+21)} {f(cy+6)} {f(cx+24+hair_wag)} {f(cy+15)} '
            f'L{f(cx+17+hair_wag*0.7)} {f(cy+15)} L{f(cx+21+hair_wag)} {f(cy+21.5)} '
            f'Q{f(cx+9)} {f(cy+19)} {f(cx+4)} {f(cy+10)} Z" '
            f'fill="{HAIR}" stroke="{INK}" stroke-width="2.1"/>'
        )

    bun_x = cx - (2.2 if side_r else (-2.2 if side_l else face_shift * 0.25))
    parts.append(
        f'<ellipse cx="{f(bun_x)}" cy="{f(cy - 19.2)}" rx="7.0" ry="6.0" '
        f'fill="{HAIR}" stroke="{INK}" stroke-width="2.2"/>'
        f'<path d="M{f(bun_x-3.8)} {f(cy-20.5)} Q{f(bun_x)} {f(cy-22.8)} {f(bun_x+3.5)} {f(cy-20.2)}" '
        f'fill="none" stroke="{HAIR_HI}" stroke-width="1.5"/>'
    )

    if front or back:
        if direction != 1:
            parts.append(
                f'<ellipse cx="{f(cx - 17.0)}" cy="{f(cy + 2.2)}" rx="3.4" ry="4.3" '
                f'fill="{SKIN}" stroke="{INK}" stroke-width="2.0"/>'
            )
        if direction != 7:
            parts.append(
                f'<ellipse cx="{f(cx + 17.0)}" cy="{f(cy + 2.2)}" rx="3.4" ry="4.3" '
                f'fill="{SKIN_SH if front else SKIN}" stroke="{INK}" stroke-width="2.0"/>'
            )

    if side_r:
        parts.append(
            f'<path d="M{f(cx-13.5)} {f(cy-4)} Q{f(cx-13.5)} {f(cy-16.5)} {f(cx)} {f(cy-16.5)} '
            f'Q{f(cx+13.5)} {f(cy-16)} {f(cx+14.2)} {f(cy-2)} '
            f'L{f(cx+18.0)} {f(cy+2.6)} Q{f(cx+18.2)} {f(cy+4.8)} {f(cx+14.5)} {f(cy+5.6)} '
            f'Q{f(cx+13.8)} {f(cy+14.5)} {f(cx+2)} {f(cy+15.8)} '
            f'Q{f(cx-12)} {f(cy+15)} {f(cx-13.5)} {f(cy-4)} Z" '
            f'fill="{SKIN}" stroke="{INK}" stroke-width="2.2"/>'
        )
    elif side_l:
        parts.append(
            f'<path d="M{f(cx+13.5)} {f(cy-4)} Q{f(cx+13.5)} {f(cy-16.5)} {f(cx)} {f(cy-16.5)} '
            f'Q{f(cx-13.5)} {f(cy-16)} {f(cx-14.2)} {f(cy-2)} '
            f'L{f(cx-18.0)} {f(cy+2.6)} Q{f(cx-18.2)} {f(cy+4.8)} {f(cx-14.5)} {f(cy+5.6)} '
            f'Q{f(cx-13.8)} {f(cy+14.5)} {f(cx-2)} {f(cy+15.8)} '
            f'Q{f(cx+12)} {f(cy+15)} {f(cx+13.5)} {f(cy-4)} Z" '
            f'fill="{SKIN}" stroke="{INK}" stroke-width="2.2"/>'
        )
    else:
        parts.append(
            f'<path d="M{f(cx-16.6)} {f(cy-2)} Q{f(cx-16.8)} {f(cy-16.6)} {f(cx)} {f(cy-16.6)} '
            f'Q{f(cx+16.8)} {f(cy-16.6)} {f(cx+16.6)} {f(cy-2)} '
            f'Q{f(cx+16.0)} {f(cy+13.5)} {f(cx)} {f(cy+16.2)} '
            f'Q{f(cx-16.0)} {f(cy+13.5)} {f(cx-16.6)} {f(cy-2)} Z" '
            f'fill="{SKIN}" stroke="{INK}" stroke-width="2.2"/>'
        )

    if back:
        parts.append(
            f'<path d="M{f(cx-16.4)} {f(cy-3)} Q{f(cx-16.8)} {f(cy-16.8)} {f(cx)} {f(cy-17.2)} '
            f'Q{f(cx+16.8)} {f(cy-16.8)} {f(cx+16.4)} {f(cy-3)} '
            f'Q{f(cx+19.0)} {f(cy+12.5)} {f(cx+16.5+hair_wag*0.5)} {f(cy+23.5)} '
            f'L{f(cx+8.5+hair_wag*0.4)} {f(cy+21)} L{f(cx+hair_wag*0.5)} {f(cy+26)} '
            f'L{f(cx-8.5+hair_wag*0.4)} {f(cy+21)} L{f(cx-16.5+hair_wag*0.5)} {f(cy+23.5)} '
            f'Q{f(cx-19.0)} {f(cy+12.5)} {f(cx-16.4)} {f(cy-3)} Z" '
            f'fill="{HAIR}" stroke="{INK}" stroke-width="2.2"/>'
            f'<path d="M{f(cx-6.5)} {f(cy+2)} Q{f(cx-7.5)} {f(cy+12)} {f(cx-5.5+hair_wag*0.3)} {f(cy+19.5)} '
            f'M{f(cx+5.5)} {f(cy+2)} Q{f(cx+6.5)} {f(cy+12)} {f(cx+4.5+hair_wag*0.3)} {f(cy+19.5)}" '
            f'fill="none" stroke="{HAIR_HI}" stroke-width="1.6"/>'
            f'<path d="M{f(cx-16.5)} {f(cy-9.0)} Q{f(cx)} {f(cy-6.2)} {f(cx+16.5)} {f(cy-9.0)} '
            f'L{f(cx+16.6)} {f(cy-3.8)} Q{f(cx)} {f(cy-1.0)} {f(cx-16.6)} {f(cy-3.8)} Z" '
            f'fill="{B_HEADBAND}" stroke="{INK}" stroke-width="1.9"/>'
            f'<path d="M{f(cx-15.6)} {f(cy-6.4)} Q{f(cx)} {f(cy-3.6)} {f(cx+15.6)} {f(cy-6.4)}" '
            f'fill="none" stroke="{B_HEADBAND_GOLD}" stroke-width="2.1"/>'
        )
    elif side_r:
        parts.append(
            f'<path d="M{f(cx-2)} {f(cy+6.5)} Q{f(cx+4.5)} {f(cy+9.2)} {f(cx+14.2)} {f(cy+7.5)} '
            f'Q{f(cx+13.8)} {f(cy+15.2)} {f(cx+2.2)} {f(cy+16.0)} '
            f'Q{f(cx-6.5)} {f(cy+15.2)} {f(cx-6.5)} {f(cy+8.5)} Z" '
            f'fill="{BEARD}" stroke="{INK}" stroke-width="1.9"/>'
            f'<path d="M{f(cx-14.2)} {f(cy-1)} Q{f(cx-14.2)} {f(cy-16.8)} {f(cx+0.5)} {f(cy-16.8)} '
            f'Q{f(cx+13.8)} {f(cy-15.5)} {f(cx+14.0)} {f(cy-6.8)} '
            f'L{f(cx-1.6)} {f(cy-4.8)} L{f(cx-4.8)} {f(cy+6.5)} Q{f(cx-13)} {f(cy+7.0)} {f(cx-14.2)} {f(cy-1)} Z" '
            f'fill="{HAIR}" stroke="{INK}" stroke-width="2.1"/>'
            f'<path d="M{f(cx-14.0)} {f(cy-7.5)} Q{f(cx+1)} {f(cy-11.2)} {f(cx+14.2)} {f(cy-9.6)} '
            f'L{f(cx+14.3)} {f(cy-4.8)} Q{f(cx+1)} {f(cy-6.4)} {f(cx-13.8)} {f(cy-2.6)} Z" '
            f'fill="{B_HEADBAND}" stroke="{INK}" stroke-width="1.9"/>'
            f'<path d="M{f(cx-13.0)} {f(cy-5.2)} Q{f(cx+1)} {f(cy-8.8)} {f(cx+13.5)} {f(cy-7.2)}" '
            f'fill="none" stroke="{B_HEADBAND_GOLD}" stroke-width="2.0"/>'
            f'<ellipse cx="{f(cx - 2.6)}" cy="{f(cy + 2.6)}" rx="3.2" ry="4.1" '
            f'fill="{SKIN}" stroke="{INK}" stroke-width="1.9"/>'
            f'<path d="M{f(cx+7.4)} {f(cy+0.5)} L{f(cx+12.8)} {f(cy+1.0)} '
            f'Q{f(cx+12.2)} {f(cy+4.0)} {f(cx+8.8)} {f(cy+3.8)} Z" '
            f'fill="{B_SCLERA}" stroke="{INK}" stroke-width="1.4"/>'
            f'<circle cx="{f(cx+10.8)}" cy="{f(cy+2.1)}" r="1.45" fill="{INK}"/>'
            f'<path d="M{f(cx+6.6)} {f(cy-1.8)} L{f(cx+13.4)} {f(cy+0.2)}" '
            f'fill="none" stroke="{INK}" stroke-width="2.5"/>'
        )
    elif side_l:
        parts.append(
            f'<path d="M{f(cx+2)} {f(cy+6.5)} Q{f(cx-4.5)} {f(cy+9.2)} {f(cx-14.2)} {f(cy+7.5)} '
            f'Q{f(cx-13.8)} {f(cy+15.2)} {f(cx-2.2)} {f(cy+16.0)} '
            f'Q{f(cx+6.5)} {f(cy+15.2)} {f(cx+6.5)} {f(cy+8.5)} Z" '
            f'fill="{BEARD}" stroke="{INK}" stroke-width="1.9"/>'
            f'<path d="M{f(cx+14.2)} {f(cy-1)} Q{f(cx+14.2)} {f(cy-16.8)} {f(cx-0.5)} {f(cy-16.8)} '
            f'Q{f(cx-13.8)} {f(cy-15.5)} {f(cx-14.0)} {f(cy-6.8)} '
            f'L{f(cx+1.6)} {f(cy-4.8)} L{f(cx+4.8)} {f(cy+6.5)} Q{f(cx+13)} {f(cy+7.0)} {f(cx+14.2)} {f(cy-1)} Z" '
            f'fill="{HAIR}" stroke="{INK}" stroke-width="2.1"/>'
            f'<path d="M{f(cx+14.0)} {f(cy-7.5)} Q{f(cx-1)} {f(cy-11.2)} {f(cx-14.2)} {f(cy-9.6)} '
            f'L{f(cx-14.3)} {f(cy-4.8)} Q{f(cx-1)} {f(cy-6.4)} {f(cx+13.8)} {f(cy-2.6)} Z" '
            f'fill="{B_HEADBAND}" stroke="{INK}" stroke-width="1.9"/>'
            f'<path d="M{f(cx+13.0)} {f(cy-5.2)} Q{f(cx-1)} {f(cy-8.8)} {f(cx-13.5)} {f(cy-7.2)}" '
            f'fill="none" stroke="{B_HEADBAND_GOLD}" stroke-width="2.0"/>'
            f'<ellipse cx="{f(cx + 2.6)}" cy="{f(cy + 2.6)}" rx="3.2" ry="4.1" '
            f'fill="{SKIN}" stroke="{INK}" stroke-width="1.9"/>'
            f'<path d="M{f(cx-7.4)} {f(cy+0.5)} L{f(cx-12.8)} {f(cy+1.0)} '
            f'Q{f(cx-12.2)} {f(cy+4.0)} {f(cx-8.8)} {f(cy+3.8)} Z" '
            f'fill="{B_SCLERA}" stroke="{INK}" stroke-width="1.4"/>'
            f'<circle cx="{f(cx-10.8)}" cy="{f(cy+2.1)}" r="1.45" fill="{INK}"/>'
            f'<path d="M{f(cx-6.6)} {f(cy-1.8)} L{f(cx-13.4)} {f(cy+0.2)}" '
            f'fill="none" stroke="{INK}" stroke-width="2.5"/>'
        )
    else:
        fx = cx + face_shift
        eye_sp = 6.0 if direction == 0 else 4.9
        parts.append(
            f'<path d="M{f(cx-15.6)} {f(cy+2.8)} Q{f(cx-12)} {f(cy+8.2)} {f(fx-5.6)} {f(cy+8.0)} '
            f'Q{f(fx)} {f(cy+5.6)} {f(fx+5.6)} {f(cy+8.0)} Q{f(cx+12)} {f(cy+8.2)} {f(cx+15.6)} {f(cy+2.8)} '
            f'Q{f(cx+14.8)} {f(cy+14.5)} {f(cx)} {f(cy+16.8)} '
            f'Q{f(cx-14.8)} {f(cy+14.5)} {f(cx-15.6)} {f(cy+2.8)} Z" '
            f'fill="{BEARD}" stroke="{INK}" stroke-width="2.0"/>'
            f'<ellipse cx="{f(fx)}" cy="{f(cy+10.5)}" rx="4.2" ry="2.4" fill="{SKIN}" opacity="0.88"/>'
            f'<path d="M{f(fx-3.0)} {f(cy+11.0)} Q{f(fx)} {f(cy+9.0 if fierce else cy+9.6)} {f(fx+3.0)} {f(cy+11.0)}" '
            f'fill="none" stroke="{INK}" stroke-width="1.7"/>'
            f'<path d="M{f(cx-16.6)} {f(cy-2.2)} Q{f(cx-16.6)} {f(cy-17.0)} {f(cx)} {f(cy-17.2)} '
            f'Q{f(cx+16.6)} {f(cy-17.0)} {f(cx+16.6)} {f(cy-2.2)} '
            f'L{f(cx+15.4)} {f(cy-6.2)} Q{f(cx)} {f(cy-9.0)} {f(cx-15.4)} {f(cy-6.2)} Z" '
            f'fill="{HAIR}" stroke="{INK}" stroke-width="2.1"/>'
            f'<path d="M{f(cx-16.6)} {f(cy-9.6)} Q{f(cx)} {f(cy-13.2)} {f(cx+16.6)} {f(cy-9.6)} '
            f'L{f(cx+16.7)} {f(cy-4.8)} Q{f(cx)} {f(cy-8.4)} {f(cx-16.7)} {f(cy-4.8)} Z" '
            f'fill="{B_HEADBAND}" stroke="{INK}" stroke-width="1.9"/>'
            f'<path d="M{f(cx-15.8)} {f(cy-7.2)} Q{f(cx)} {f(cy-10.8)} {f(cx+15.8)} {f(cy-7.2)}" '
            f'fill="none" stroke="{B_HEADBAND_GOLD}" stroke-width="2.1"/>'
            f'<path d="M{f(fx-eye_sp-2.8)} {f(cy-0.2)} L{f(fx-eye_sp+2.6)} {f(cy+1.0)} '
            f'Q{f(fx-eye_sp+1.8)} {f(cy+3.8)} {f(fx-eye_sp-2.2)} {f(cy+3.3)} Z" '
            f'fill="{B_SCLERA}" stroke="{INK}" stroke-width="1.4"/>'
            f'<path d="M{f(fx+eye_sp+2.8)} {f(cy-0.2)} L{f(fx+eye_sp-2.6)} {f(cy+1.0)} '
            f'Q{f(fx+eye_sp-1.8)} {f(cy+3.8)} {f(fx+eye_sp+2.2)} {f(cy+3.3)} Z" '
            f'fill="{B_SCLERA}" stroke="{INK}" stroke-width="1.4"/>'
            f'<circle cx="{f(fx-eye_sp+0.3)}" cy="{f(cy+1.8)}" r="1.5" fill="{INK}"/>'
            f'<circle cx="{f(fx+eye_sp-0.3)}" cy="{f(cy+1.8)}" r="1.5" fill="{INK}"/>'
            f'<path d="M{f(fx-eye_sp-3.3)} {f(cy-2.0)} L{f(fx-eye_sp+2.8)} {f(cy+0.2)} '
            f'M{f(fx+eye_sp+3.3)} {f(cy-2.0)} L{f(fx+eye_sp-2.8)} {f(cy+0.2)}" '
            f'fill="none" stroke="{INK}" stroke-width="2.5"/>'
            f'<path d="M{f(fx-1.6)} {f(cy+5.2)} Q{f(fx)} {f(cy+6.4)} {f(fx+1.6)} {f(cy+5.2)}" '
            f'fill="none" stroke="#784d37" stroke-width="1.6"/>'
        )
    return "".join(parts)


def draw_bahula_frame(direction: int, gait: str, frame: int) -> str:
    k = gait_kinematics(gait, frame, direction)
    cx = 64.0 + k["lean_x"] * 0.55
    feet_y = 94.0
    bob = max(-0.5, k["bob"])
    hip_y = 67.5 + bob
    sh_y = 46.0 + bob
    head_y = 30.0 + bob
    sway = k["sway"]
    is_attack = gait == "attack"
    is_dash = gait == "dash"
    atk_f = k.get("attack_frame", 0)

    side_r = direction == 2
    side_l = direction == 6
    back = direction in (3, 4, 5)
    front = direction in (0, 1, 7)

    ang = direction * math.pi / 4.0
    char_left_x = math.cos(ang)

    lat = 7.0
    r_hip_x = cx - char_left_x * lat
    l_hip_x = cx + char_left_x * lat
    stride_x = 17.0 * k["dx"]
    stride_y = 6.0 * k["dy"]
    r_fx = r_hip_x + k["r_step"] * stride_x
    r_fy = feet_y + k["r_step"] * stride_y - k["r_lift"]
    l_fx = l_hip_x + k["l_step"] * stride_x
    l_fy = feet_y + k["l_step"] * stride_y - k["l_lift"]

    foot_dir = k["dx"]
    r_bend = k["dx"] * (4.0 if k["r_lift"] > 0.5 else 1.8)
    l_bend = k["dx"] * (4.0 if k["l_lift"] > 0.5 else 1.8)

    leg_r = draw_leg(r_hip_x, hip_y, r_fx, r_fy, foot_dir, 5.6, 3.6, SKIN_FOOT_SH if side_l else SKIN, r_bend, is_shorts=True)
    leg_l = draw_leg(l_hip_x, hip_y, l_fx, l_fy, foot_dir, 5.6, 3.6, SKIN_FOOT_SH if side_r else SKIN, l_bend, is_shorts=True)

    sh_lat = 13.8
    r_sx = cx - char_left_x * sh_lat
    l_sx = cx + char_left_x * sh_lat
    arm_amp = 13.5

    if is_attack:
        # Frame 0: windup raised high back; Frame 1: fierce slash forward; Frame 2: wide follow-through; Frame 3: recover
        base_ang = math.atan2(k["dy"], k["dx"])
        if atk_f == 0:
            r_hx = r_sx - k["dx"] * 12.0 - char_left_x * 6.0
            r_hy = sh_y - 10.0
            r_ex = (r_sx + r_hx) * 0.5 - k["dx"] * 5.0
            r_ey = sh_y - 2.0
        else:
            slash_ang = base_ang + [0.0, -0.15, 0.95, 0.50][atk_f]
            reach = [0.0, 25.0, 22.0, 16.0][atk_f]
            r_hx = r_sx + math.cos(slash_ang) * reach
            r_hy = sh_y + 5.0 + math.sin(slash_ang) * reach * 0.72
            r_ex = (r_sx + r_hx) * 0.5 - char_left_x * 2.5
            r_ey = (sh_y + r_hy) * 0.5 + 1.5
    elif is_dash:
        # Dynamic combat lunge: right arm forward clutching keris, left arm trailing back
        r_hx = r_sx + k["dx"] * 15.0 - char_left_x * 3.0
        r_hy = sh_y + 11.0 + k["dy"] * 5.0
        r_ex = (r_sx + r_hx) * 0.5 - k["dx"] * 2.0
        r_ey = (sh_y + r_hy) * 0.5 + 3.0
    else:
        r_hx = r_sx - char_left_x * 3.8 + (-k["arm_swing"] * arm_amp * k["dx"])
        r_hy = sh_y + 22.0 - abs(k["arm_swing"]) * 2.6 + (-k["arm_swing"] * 3.8 * k["dy"])
        r_ex = (r_sx + r_hx) * 0.5 - char_left_x * 2.8 - k["dx"] * 2.6
        r_ey = (sh_y + r_hy) * 0.5 + 0.5

    if is_attack or is_dash:
        l_hx = l_sx + char_left_x * 4.5 - k["dx"] * 11.0
        l_hy = sh_y + 14.5
        l_ex = (l_sx + l_hx) * 0.5 + char_left_x * 3.2 - k["dx"] * 4.0
        l_ey = (sh_y + l_hy) * 0.5 + 1.5
    else:
        l_hx = l_sx + char_left_x * 3.8 + (k["arm_swing"] * arm_amp * k["dx"])
        l_hy = sh_y + 22.0 - abs(k["arm_swing"]) * 2.6 + (k["arm_swing"] * 3.8 * k["dy"])
        l_ex = (l_sx + l_hx) * 0.5 + char_left_x * 2.8 - k["dx"] * 2.6
        l_ey = (sh_y + l_hy) * 0.5 + 0.5

    arm_r = draw_arm(
        r_sx, sh_y + 2.0, r_ex, r_ey, r_hx, r_hy,
        5.2, 4.3, 3.7, SKIN_SH if side_l else SKIN,
        pauldron=True, bracer=B_BRONZE,
    )
    arm_l = draw_arm(
        l_sx, sh_y + 2.0, l_ex, l_ey, l_hx, l_hy,
        5.0, 4.1, 3.5, SKIN_SH if side_r else SKIN,
    )

    tw = 9.2 if (side_r or side_l) else (14.2 if direction in (0, 4) else 12.2)
    torso = []
    torso.append(
        f'<rect x="{f(cx - 5.2)}" y="{f(head_y + 12.0)}" width="10.4" height="7.8" rx="2.8" '
        f'fill="{SKIN}" stroke="{INK}" stroke-width="2.0"/>'
    )
    torso.append(
        f'<path d="M{f(cx - tw)} {f(sh_y + 1.5)} Q{f(cx)} {f(sh_y - 3.4)} {f(cx + tw)} {f(sh_y + 1.5)} '
        f'L{f(cx + tw * 0.88)} {f(hip_y + 1.5)} Q{f(cx)} {f(hip_y + 3.8)} {f(cx - tw * 0.88)} {f(hip_y + 1.5)} Z" '
        f'fill="{SKIN}" stroke="{INK}" stroke-width="2.2"/>'
    )
    torso.append(
        f'<path d="M{f(cx + tw * 0.25)} {f(sh_y + 1.5)} L{f(cx + tw * 0.94)} {f(sh_y + 2.2)} '
        f'L{f(cx + tw * 0.82)} {f(hip_y + 0.5)} L{f(cx + tw * 0.2)} {f(hip_y + 0.5)} Z" fill="{SKIN_SH}" opacity="0.48"/>'
    )
    if front:
        torso.append(
            f'<path d="M{f(cx - tw * 0.55)} {f(sh_y + 9.6)} Q{f(cx - tw * 0.2)} {f(sh_y + 11.8)} {f(cx - 1.2)} {f(sh_y + 10.0)} '
            f'M{f(cx + 1.2)} {f(sh_y + 10.0)} Q{f(cx + tw * 0.25)} {f(sh_y + 11.8)} {f(cx + tw * 0.55)} {f(sh_y + 9.6)}" '
            f'fill="none" stroke="{SKIN_SH}" stroke-width="1.5" opacity="0.82"/>'
        )

    sash_top_x = cx + char_left_x * (tw * 0.65)
    sash_bot_x = cx - char_left_x * (tw * 0.72)
    if side_r:
        torso.append(
            f'<path d="M{f(cx - 1.6)} {f(sh_y + 0.5)} L{f(cx + 6.8)} {f(sh_y + 1.8)} '
            f'L{f(cx + 8.2)} {f(hip_y - 2.0)} L{f(cx + 0.8)} {f(hip_y - 1.0)} Z" '
            f'fill="{B_SASH_RED}" stroke="{INK}" stroke-width="1.9"/>'
            f'<line x1="{f(cx+2.6)}" y1="{f(sh_y+1.4)}" x2="{f(cx+4.6)}" y2="{f(hip_y-1.6)}" '
            f'stroke="{B_SASH_GOLD}" stroke-width="1.8"/>'
        )
    elif side_l:
        torso.append(
            f'<path d="M{f(cx - 6.8)} {f(sh_y + 1.8)} L{f(cx + 1.6)} {f(sh_y + 0.5)} '
            f'L{f(cx - 0.8)} {f(hip_y - 1.0)} L{f(cx - 8.2)} {f(hip_y - 2.0)} Z" '
            f'fill="{B_SASH_RED}" stroke="{INK}" stroke-width="1.9"/>'
            f'<line x1="{f(cx-2.6)}" y1="{f(sh_y+1.4)}" x2="{f(cx-4.6)}" y2="{f(hip_y-1.6)}" '
            f'stroke="{B_SASH_GOLD}" stroke-width="1.8"/>'
        )
    else:
        torso.append(
            f'<path d="M{f(sash_top_x - 4.1)} {f(sh_y + 0.2)} L{f(sash_top_x + 4.1)} {f(sh_y + 1.8)} '
            f'L{f(sash_bot_x + 3.9)} {f(hip_y - 1.4)} L{f(sash_bot_x - 3.9)} {f(hip_y - 2.6)} Z" '
            f'fill="{B_SASH_RED}" stroke="{INK}" stroke-width="1.9"/>'
            f'<line x1="{f(sash_top_x)}" y1="{f(sh_y + 1.0)}" x2="{f(sash_bot_x)}" y2="{f(hip_y - 2.0)}" '
            f'stroke="{B_SASH_GOLD}" stroke-width="1.9"/>'
        )

    torso.append(
        f'<path d="M{f(cx - tw * 0.92)} {f(hip_y - 4.0)} Q{f(cx)} {f(hip_y - 1.6)} {f(cx + tw * 0.92)} {f(hip_y - 4.0)} '
        f'L{f(cx + tw * 0.95)} {f(hip_y + 2.4)} Q{f(cx)} {f(hip_y + 4.6)} {f(cx - tw * 0.95)} {f(hip_y + 2.4)} Z" '
        f'fill="{B_BELT}" stroke="{INK}" stroke-width="2.0"/>'
        f'<path d="M{f(cx - tw * 0.88)} {f(hip_y - 0.8)} Q{f(cx)} {f(hip_y + 1.5)} {f(cx + tw * 0.88)} {f(hip_y - 0.8)}" '
        f'fill="none" stroke="{B_BRONZE}" stroke-width="2.2"/>'
    )

    shorts = []
    shorts.append(
        f'<path d="M{f(cx - tw * 0.92)} {f(hip_y + 1.5)} L{f(cx + tw * 0.92)} {f(hip_y + 1.5)} '
        f'L{f(cx + tw * 0.96)} {f(hip_y + 12.6)} L{f(cx + 1.6)} {f(hip_y + 13.0)} '
        f'L{f(cx)} {f(hip_y + 9.4)} L{f(cx - 1.6)} {f(hip_y + 13.0)} L{f(cx - tw * 0.96)} {f(hip_y + 12.6)} Z" '
        f'fill="{B_SHORTS}" stroke="{INK}" stroke-width="2.1"/>'
    )
    flap_sway = sway * 1.5 + (-k["dx"] * 5.2 if is_dash else 0.0)
    if front:
        shorts.append(
            f'<path d="M{f(cx - 6.0)} {f(hip_y + 2.0)} L{f(cx + 6.0)} {f(hip_y + 2.0)} '
            f'L{f(cx + 7.4 + flap_sway)} {f(hip_y + 16.4)} L{f(cx + 2.2 + flap_sway * 0.8)} {f(hip_y + 16.4)} '
            f'L{f(cx + flap_sway * 0.6)} {f(hip_y + 9.0)} L{f(cx - 2.2 + flap_sway * 0.8)} {f(hip_y + 16.4)} '
            f'L{f(cx - 7.4 + flap_sway)} {f(hip_y + 16.4)} Z" '
            f'fill="{B_LOIN}" stroke="{INK}" stroke-width="2.0"/>'
        )
    elif back:
        shorts.append(
            f'<path d="M{f(cx - 6.2)} {f(hip_y + 2.0)} L{f(cx + 6.2)} {f(hip_y + 2.0)} '
            f'L{f(cx + 7.4 + flap_sway)} {f(hip_y + 15.8)} Q{f(cx + flap_sway)} {f(hip_y + 18.2)} '
            f'{f(cx - 7.4 + flap_sway)} {f(hip_y + 15.8)} Z" '
            f'fill="{B_LOIN}" stroke="{INK}" stroke-width="2.0"/>'
        )
    else:
        s = 1.0 if side_r else -1.0
        shorts.append(
            f'<path d="M{f(cx + s * 5.0)} {f(hip_y + 2.0)} L{f(cx + s * 9.2)} {f(hip_y + 2.0)} '
            f'L{f(cx + s * 10.6 + flap_sway)} {f(hip_y + 15.6)} L{f(cx + s * 5.6 + flap_sway * 0.7)} {f(hip_y + 15.6)} Z" '
            f'fill="{B_LOIN}" stroke="{INK}" stroke-width="1.9"/>'
        )

    if is_attack:
        keris_hip = ""
        base_deg = math.degrees(math.atan2(k["dy"], k["dx"])) - 90.0
        blade_rot = base_deg + [-145.0, -5.0, 65.0, 35.0][atk_f]
        drawn_keris = draw_bahula_keris(r_hx, r_hy, blade_rot, drawn=True, glow=(atk_f in (1, 2)))
    elif is_dash:
        keris_hip = ""
        base_deg = math.degrees(math.atan2(k["dy"], k["dx"])) - 90.0
        drawn_keris = draw_bahula_keris(r_hx, r_hy, base_deg + 10.0, drawn=True, glow=False)
    else:
        drawn_keris = ""
        if side_r:
            keris_hip = draw_bahula_keris(cx - 4.8, hip_y + 4.2, 42.0 + sway * 2.5)
        elif side_l:
            keris_hip = draw_bahula_keris(cx + 1.8, hip_y + 4.2, -42.0 + sway * 2.5)
        elif back:
            keris_hip = draw_bahula_keris(cx - 9.2, hip_y + 3.2, 34.0 + sway * 2.0)
        else:
            keris_hip = draw_bahula_keris(cx + char_left_x * 9.0, hip_y + 3.2, -32.0 * char_left_x + sway * 2.0)

    head = draw_bahula_head(
        cx + k["lean_x"] * 0.40, head_y, direction, sway,
        fierce=(is_attack or is_dash), dash=is_dash,
    )

    layers = []
    if side_r:
        layers.extend([keris_hip, arm_l, leg_l, leg_r, "".join(shorts), "".join(torso), arm_r, drawn_keris, head])
    elif side_l:
        layers.extend([arm_r, drawn_keris, leg_r, leg_l, "".join(shorts), "".join(torso), arm_l, keris_hip, head])
    elif back:
        layers.extend([leg_l, leg_r, "".join(shorts), "".join(torso), keris_hip, arm_l, arm_r, drawn_keris, head])
    else:
        layers.extend([leg_r, leg_l, "".join(shorts), "".join(torso), keris_hip, arm_l, arm_r, drawn_keris, head])
    return "".join(layers)


def build_wira_sheet() -> str:
    width = 8 * CELL
    height = 24 * CELL
    cells = []
    for d in range(8):
        for col in range(4):
            cells.append(f'<g transform="translate({col * CELL} {d * CELL})">{draw_wira_frame(d, "idle", col)}</g>')
        for col in range(8):
            cells.append(f'<g transform="translate({col * CELL} {(8 + d) * CELL})">{draw_wira_frame(d, "walk", col)}</g>')
        for col in range(8):
            cells.append(f'<g transform="translate({col * CELL} {(16 + d) * CELL})">{draw_wira_frame(d, "sprint", col)}</g>')
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" '
        f'viewBox="0 0 {width} {height}" stroke-linecap="round" stroke-linejoin="round">\n'
        + "\n".join(cells)
        + "\n</svg>\n"
    )


def build_bahula_sheet() -> str:
    width = 12 * CELL
    height = 24 * CELL
    cells = []
    for d in range(8):
        for col in range(4):
            cells.append(f'<g transform="translate({col * CELL} {d * CELL})">{draw_bahula_frame(d, "idle", col)}</g>')
        for col in range(4):
            cells.append(f'<g transform="translate({(4 + col) * CELL} {d * CELL})">{draw_bahula_frame(d, "attack", col)}</g>')
        for col in range(2):
            cells.append(f'<g transform="translate({(8 + col) * CELL} {d * CELL})">{draw_bahula_frame(d, "dash", col)}</g>')
        for col in range(8):
            cells.append(f'<g transform="translate({col * CELL} {(8 + d) * CELL})">{draw_bahula_frame(d, "walk", col)}</g>')
        for col in range(8):
            cells.append(f'<g transform="translate({col * CELL} {(16 + d) * CELL})">{draw_bahula_frame(d, "sprint", col)}</g>')
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" '
        f'viewBox="0 0 {width} {height}" stroke-linecap="round" stroke-linejoin="round">\n'
        + "\n".join(cells)
        + "\n</svg>\n"
    )


def build_wira_portrait() -> str:
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 96 96" stroke-linecap="round" stroke-linejoin="round">
<defs><clipPath id="inframe"><path d="M11 6H85L90 11V85L85 90H11L6 85V11Z"/></clipPath></defs>
<path d="M9 2H87L94 9V87L87 94H9L2 87V9Z" fill="#3a4d3b" stroke="#b89b68" stroke-width="2"/>
<path d="M11 6H85L90 11V85L85 90H11L6 85V11Z" fill="#465b45" stroke="#837354" stroke-width="1.2"/>
<g clip-path="url(#inframe)">
  <circle cx="48" cy="46" r="34" fill="#5e7254" opacity="0.32"/>
  <path d="M18 92 Q22 68 38 66 L58 66 Q74 68 78 92 Z" fill="{SKIN}" stroke="{INK}" stroke-width="2.4"/>
  <path d="M54 66 Q72 68 77 92 L58 92 Z" fill="{SKIN_SH}" opacity="0.45"/>
  <path d="M55 64 L68 68 L36 92 L22 92 Z" fill="{W_SASH_RED}" stroke="{INK}" stroke-width="2.1"/>
  <line x1="61" y1="67" x2="29" y2="91" stroke="{W_SASH_GOLD}" stroke-width="2.4"/>
  <line x1="33" y1="66" x2="64" y2="92" stroke="{INK}" stroke-width="6.0"/>
  <line x1="33" y1="66" x2="64" y2="92" stroke="{W_STRAP}" stroke-width="2.8"/>
  <path d="M62 88 Q58 72 66 65 Q72 72 68 88 Z" fill="{W_LEAF}" stroke="{INK}" stroke-width="2.0"/>
  <path d="M68 89 Q74 74 83 71 Q83 80 74 90 Z" fill="{W_LEAF_SH}" stroke="{INK}" stroke-width="2.0"/>
  <path d="M66 72 L66 86 M78 76 L72 87" fill="none" stroke="{W_LEAF_HI}" stroke-width="1.5"/>
  <rect x="41" y="56" width="14" height="14" rx="4" fill="{SKIN}" stroke="{INK}" stroke-width="2.2"/>
  <ellipse cx="24.5" cy="44" rx="5.2" ry="6.2" fill="{SKIN}" stroke="{INK}" stroke-width="2.2"/>
  <ellipse cx="71.5" cy="44" rx="5.2" ry="6.2" fill="{SKIN_SH}" stroke="{INK}" stroke-width="2.2"/>
  <ellipse cx="48" cy="40" rx="23.5" ry="22.2" fill="{SKIN}" stroke="{INK}" stroke-width="2.4"/>
  <path d="M60 22 A22 21 0 0 1 55 60 Q65 48 60 22 Z" fill="{SKIN_SH}" opacity="0.48"/>
  <path d="M24.5 38 Q24 15.5 48 15 Q72 15.5 71.5 38 Q58 30 48 29 Q38 30 24.5 38 Z" fill="{HAIR}" stroke="{INK}" stroke-width="2.3"/>
  <path d="M24.5 32 Q46 18 70.5 29 L71.5 35.5 Q48 26 24.5 38 Z" fill="{W_IKET}" stroke="{INK}" stroke-width="2.1"/>
  <path d="M27 31 Q46 21 62 25.5" fill="none" stroke="{W_IKET_STRIPE}" stroke-width="3.0"/>
  <path d="M46 24 Q58 27 70 33" fill="none" stroke="{INK}" stroke-width="1.8"/>
  <path d="M35 37.5 Q39 35 43 37.5 M53 37.5 Q57 35 61 37.5" fill="none" stroke="{INK}" stroke-width="2.1"/>
  <circle cx="39" cy="43" r="2.6" fill="{INK}"/>
  <circle cx="57" cy="43" r="2.6" fill="{INK}"/>
  <path d="M46 47 Q48 48.8 50 47" fill="none" stroke="#7d533c" stroke-width="1.8"/>
  <path d="M42 52.5 Q48 56.5 54 52.5" fill="none" stroke="#6c4534" stroke-width="2.2"/>
</g>
<path d="M11 6H85L90 11V85L85 90H11L6 85V11Z" fill="none" stroke="#b89b68" stroke-width="1.6"/>
</svg>
"""


def build_bahula_portrait() -> str:
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 96 96" stroke-linecap="round" stroke-linejoin="round">
<defs><clipPath id="inframe"><path d="M11 6H85L90 11V85L85 90H11L6 85V11Z"/></clipPath></defs>
<path d="M9 2H87L94 9V87L87 94H9L2 87V9Z" fill="#4f3b31" stroke="#b89b68" stroke-width="2"/>
<path d="M11 6H85L90 11V85L85 90H11L6 85V11Z" fill="#5b4539" stroke="#837354" stroke-width="1.2"/>
<g clip-path="url(#inframe)">
  <circle cx="48" cy="48" r="34" fill="#775744" opacity="0.35"/>
  <path d="M24 38 Q16 62 19 82 L77 82 Q80 62 72 38 Z" fill="{HAIR}" stroke="{INK}" stroke-width="2.3"/>
  <path d="M13 92 Q18 68 37 66 L59 66 Q78 68 83 92 Z" fill="{SKIN}" stroke="{INK}" stroke-width="2.4"/>
  <path d="M55 66 Q76 68 82 92 L58 92 Z" fill="{SKIN_SH}" opacity="0.48"/>
  <path d="M13 84 Q15 67 28 65 L35 76 Q25 84 15 88 Z" fill="{B_BRONZE}" stroke="{INK}" stroke-width="2.2"/>
  <path d="M18 76 Q23 70 29 70" fill="none" stroke="{B_BRONZE_HI}" stroke-width="2.0"/>
  <path d="M58 65 L71 69 L38 92 L24 92 Z" fill="{B_SASH_RED}" stroke="{INK}" stroke-width="2.1"/>
  <line x1="64" y1="68" x2="31" y2="91" stroke="{B_SASH_GOLD}" stroke-width="2.5"/>
  <rect x="40" y="56" width="16" height="14" rx="4" fill="{SKIN}" stroke="{INK}" stroke-width="2.2"/>
  <ellipse cx="48" cy="14" rx="10" ry="8" fill="{HAIR}" stroke="{INK}" stroke-width="2.3"/>
  <path d="M43 12 Q48 9 53 12" fill="none" stroke="{HAIR_HI}" stroke-width="1.8"/>
  <ellipse cx="25" cy="45" rx="4.8" ry="5.8" fill="{SKIN}" stroke="{INK}" stroke-width="2.2"/>
  <ellipse cx="71" cy="45" rx="4.8" ry="5.8" fill="{SKIN_SH}" stroke="{INK}" stroke-width="2.2"/>
  <path d="M26 40 Q26 20 48 20 Q70 20 70 40 Q69 60 48 63 Q27 60 26 40 Z" fill="{SKIN}" stroke="{INK}" stroke-width="2.4"/>
  <path d="M33 47 Q38 45 43 47" fill="none" stroke="{SKIN_HI}" stroke-width="2.0" opacity="0.6"/>
  <path d="M27 46 Q33 53 41 53 Q48 49 55 53 Q63 53 69 46 Q68 62 48 65 Q28 62 27 46 Z" fill="{BEARD}" stroke="{INK}" stroke-width="2.2"/>
  <ellipse cx="48" cy="56" rx="5.5" ry="3.0" fill="{SKIN}" opacity="0.88"/>
  <path d="M44 56.8 Q48 54.5 52 56.8" fill="none" stroke="{INK}" stroke-width="2.0"/>
  <path d="M26 39 Q26 19 48 19 Q70 19 70 39 L68 33 Q48 29 28 33 Z" fill="{HAIR}" stroke="{INK}" stroke-width="2.2"/>
  <path d="M26 29 Q48 24 70 29 L70 36 Q48 31 26 36 Z" fill="{B_HEADBAND}" stroke="{INK}" stroke-width="2.1"/>
  <path d="M28 32.5 Q48 27.5 68 32.5" fill="none" stroke="{B_HEADBAND_GOLD}" stroke-width="2.6"/>
  <path d="M34 42 L43 44 Q41.5 48 35.5 47 Z" fill="{B_SCLERA}" stroke="{INK}" stroke-width="1.6"/>
  <path d="M62 42 L53 44 Q54.5 48 60.5 47 Z" fill="{B_SCLERA}" stroke="{INK}" stroke-width="1.6"/>
  <circle cx="39.5" cy="44.8" r="2.0" fill="{INK}"/>
  <circle cx="56.5" cy="44.8" r="2.0" fill="{INK}"/>
  <path d="M33 39.5 L43.5 42.8 M63 39.5 L52.5 42.8" fill="none" stroke="{INK}" stroke-width="3.0"/>
  <path d="M46 49.5 Q48 51.2 50 49.5" fill="none" stroke="#784d37" stroke-width="2.0"/>
</g>
<path d="M11 6H85L90 11V85L85 90H11L6 85V11Z" fill="none" stroke="#b89b68" stroke-width="1.6"/>
</svg>
"""


def main() -> None:
    (ART_DIR / "wira" / "sheet.svg").write_text(build_wira_sheet(), encoding="utf-8")
    (ART_DIR / "bahula" / "sheet.svg").write_text(build_bahula_sheet(), encoding="utf-8")
    (ART_DIR / "ui" / "potret_wira.svg").write_text(build_wira_portrait(), encoding="utf-8")
    (ART_DIR / "ui" / "potret_bahula.svg").write_text(build_bahula_portrait(), encoding="utf-8")
    print("Generated polished Wira & Bahula 8-direction sheets and HUD portraits.")


if __name__ == "__main__":
    main()
