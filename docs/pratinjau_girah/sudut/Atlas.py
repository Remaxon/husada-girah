"""Build preview sheets from the earlier layered Girah artwork."""
from copy import deepcopy
from pathlib import Path
import math
import re
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[3]
NS = "http://www.w3.org/2000/svg"
ET.register_namespace("", NS)


def adjust(node, transform):
    node.set("transform", transform + " " + node.get("transform", ""))


def polish(cell, name, direction):
    torso = cell[2][0]
    if direction in (0, 1):
        face = torso[4]
        face[0].set("d", "M49 12Q54 0 70 5Q77 8 77 18L79 23Q79 25 75 26Q72 33 65 34Q56 33 52 25Q47 25 47 20Z"
                    if name == "wira" else "M49 10Q57 0 71 7Q77 11 75 20L79 23L75 26Q70 34 62 33Q54 30 51 23Q46 22 48 16Z")
        face[2].set("d", "M58.5 19Q62 16.8 65 18M70.5 18Q73 17.3 75 19"
                    if name == "wira" else "M59 17Q63 17 66 19M71 18Q73 16.5 75 16.8")
        face[2].set("stroke-width", "1.65")
        ET.SubElement(face, "{%s}path" % NS, d="M68 20q0.4 2.5 2 3.6l-2.6 0.8", fill="none", stroke="#935f45", **{"stroke-width": "1.15"})
        adjust(face, "translate(0 1)")
        if direction == 1:
            adjust(face, "translate(6.5 0) translate(64 0) scale(.91 1) translate(-64 0)")
            adjust(torso[2], "translate(1 0)")
    elif direction == 2:
        arm = torso[5 if name == "wira" else 3][0]
        arm.set("d", "M58 32Q65 29 67 36L65 45Q65 47 68 48L74 52Q78 57 73 60L68 58L59 51Q57 49 57 46Z")
        face = torso[7 if name == "wira" else 5]
        face.set("d", "M50 11Q52 -1 67 0Q78 1 79 13L78 19L83 24Q83 26 77 27Q76 33 70 34Q63 34 57 28L52 25Z")
        torso[8 if name == "wira" else 6].set("d", "M71.5 17Q74 15.5 78 16.6M74.5 21l1.2 0")
    if direction in (1, 2, 3):
        for leg in cell[:2]:
            path = leg[0][0]
            # Round the original knee/ankle corners without moving the sole.
            d = path.get("d")
            m = re.match(r"M([\d.]+) ([\d.]+) L([\d.]+) ([\d.]+) L([\d.]+) ([\d.]+) ", d)
            if m:
                x, y, kx, ky, ax, ay = map(float, m.groups())
                path.set("d", f"M{x} {y} Q{kx-1:.2f} {ky-3:.2f} {kx} {ky} Q{kx+.3:.2f} {ky+1.6:.2f} {ax} {ay} " + d[m.end():])


def orient_accessory(cell, name, sector):
    # The source front view carries both items on anatomical left.
    # Interpolate its horizontal anchor through profile and around the back.
    body = cell[2][0]
    start = "M74 52l16" if name == "wira" else "M85 44l5"
    item = next(g for g in body if len(g) and g[0].get("d", "").startswith(start))
    mirrored = sector > 4
    axis = math.cos(sector * math.pi / 4)
    offset = 18 if name == "wira" else 13
    screen_side = -1 if mirrored else 1
    # Profile and back source cells already have view-specific hip transforms.
    # Retain their sway, then anchor the pouch/sheath once in the new view.
    sway = re.match(r"rotate\([^)]*\)", item.get("transform", ""))
    side = -1 if axis * screen_side < -0.01 else 1
    shift = side * offset * (abs(axis) - 1)
    mirror = "translate(128 0) scale(-1 1)" if side < 0 else ""
    item.set("transform", f"{sway.group() if sway else ''} translate({shift:.2f} 0) {mirror}")
    # The far hip disappears behind the torso in the right-facing profile.
    if sector in (1, 2, 3):
        body.remove(item)
        body.insert(0, item)
    if sector == 2:
        adjust(item, "translate(-3 0)")
    if side < 0 and name == "wira" and sector not in (2,6):
        for strap in body[1][-2:]:
            if strap.get("d", "").startswith("M47 34"):
                adjust(strap, "translate(128 0) scale(-1 1)")


def walking_feet(cell, direction, sample):
    angle = direction * math.pi / 4
    stride = 90 if direction == 2 else 72
    for leg_index, leg in enumerate(cell[:2]):
        phase = (sample / 12 + leg_index * .5) % 1
        travel = (.25 - phase) * stride if phase < .5 else -math.cos((phase-.5)*2*math.pi)*stride*.25
        lift = 0 if phase < .5 else 6.5*math.sin((phase-.5)*2*math.pi)
        hip = (60 + leg_index*7) if direction == 2 else (55 + leg_index*16)
        ankle = hip + travel*math.sin(angle)
        sole = 91 + travel*math.cos(angle) - lift
        knee_x = hip*.48 + ankle*.52 + 2.7 + lift*.48
        knee_y = 59 + (sole-59)*.55
        toe = 8 if direction == 2 else 5
        leg.set("transform", "translate(0 0)")
        leg[0][0].set("d", (
            f"M{hip-4} 59 Q{knee_x-4:.2f} {knee_y-3:.2f} {knee_x-3:.2f} {knee_y:.2f} "
            f"L{ankle-3:.2f} {sole-5:.2f} Q{ankle-5:.2f} {sole:.2f} {ankle-2:.2f} {sole:.2f} "
            f"L{ankle+toe:.2f} {sole:.2f} Q{ankle+toe+2:.2f} {sole-1:.2f} {ankle+3:.2f} {sole-5:.2f} "
            f"L{knee_x+4:.2f} {knee_y:.2f} Q{knee_x+4:.2f} {knee_y-2:.2f} {hip+4} 59Z"))


for name in ("wira", "bahula"):
    base = ET.parse(ROOT / f"assets/stage01/girah/{name}/langkah.svg").getroot()
    out = ET.Element(base.tag, width="1536", height="3072", viewBox="0 0 1536 3072")
    cells = {tuple(map(int, re.findall(r"\d+", c.get("transform")))): c for c in base}
    for gait, count in enumerate((2, 6, 6)):
        for sector in range(8):
            direction = min(sector, 8-sector)
            walking = gait == 1 and direction in (1,2,3)
            for frame in range(12 if walking else count):
                c = deepcopy(cells[(128*(frame//2 if walking else frame), 128*(gait*5 + direction))])
                c.set("transform", f"translate({128*frame} {128*(gait*8+sector)})")
                if (gait == 0 and direction <= 1) or (gait == 1 and direction in (1, 2, 3)):
                    polish(c, name, direction)
                if walking:
                    walking_feet(c, direction, frame)
                orient_accessory(c, name, sector)
                if sector > 4:
                    c.set("transform", c.get("transform") + " translate(128 0) scale(-1 1)")
                out.append(c)
    ET.ElementTree(out).write(ROOT / f"assets/preview/sudut_girah/{name}.svg", encoding="utf-8")
