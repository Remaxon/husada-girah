#!/usr/bin/env python3
"""Generate cohesive Girah-style SVG assets for Stage 3 (Inti Desa Girah & Pedepokan Calon Arang)
plus 6 new sacred/rare Nusantara herb pairs (reaching 39/40 total herbs) and Ratna Manggali Lontar portrait."""
from __future__ import annotations

import math
import random
from pathlib import Path

ROOT = Path(r"c:\Calon Arang")
S3_ENV = ROOT / "assets" / "stage03" / "girah_inti" / "lingkungan"
S3_ENT = ROOT / "assets" / "stage03" / "girah_inti" / "entitas"
HERB_DIR = ROOT / "assets" / "stage01" / "girah" / "herbal"
UI_DIR = ROOT / "assets" / "stage01" / "girah" / "ui"

for d in (S3_ENV, S3_ENT, HERB_DIR, UI_DIR):
    d.mkdir(parents=True, exist_ok=True)


def write_text(path: Path, content: str) -> None:
    path.write_text(content.strip() + "\n", encoding="utf-8")


# ---------------------------------------------------------------------------
# 1. TILED GROUND, ROAD & COURTYARD STONE TEXTURES
# ---------------------------------------------------------------------------
def make_grass_tile(base: str, dark: str, light: str, seed: int, petal_color: str = "") -> str:
    rng = random.Random(seed)
    lines = [
        '<svg xmlns="http://www.w3.org/2000/svg" width="384" height="384" viewBox="0 0 384 384" stroke-linejoin="round">',
        f'<path d="M0 0H384V384H0Z" fill="{base}"/>',
    ]
    for _ in range(185):
        x = rng.randint(14, 370)
        y = rng.randint(14, 370)
        col = light if rng.random() < 0.45 else dark
        lines.append(f'<path d="M{x} {y}q-3 -5 -7 -7l7 3 2 -8 2 7 6 -4 -5 8Z" fill="{col}" opacity=".52"/>')
    if petal_color:
        for _ in range(28):
            x = rng.randint(18, 366)
            y = rng.randint(18, 366)
            lines.append(f'<circle cx="{x}" cy="{y}" r="2.2" fill="{petal_color}" opacity=".55"/>')
    lines.append("</svg>")
    return "\n".join(lines)


def make_road_tile(base: str, speck1: str, speck2: str, seed: int) -> str:
    rng = random.Random(seed)
    lines = [
        '<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256" stroke-linejoin="round">',
        f'<rect width="256" height="256" fill="{base}"/>',
    ]
    for _ in range(75):
        x = rng.randint(8, 248)
        y = rng.randint(8, 248)
        rx = rng.uniform(2.2, 6.2)
        ry = rng.uniform(1.4, 3.4)
        col = speck1 if rng.random() < 0.5 else speck2
        lines.append(f'<ellipse cx="{x}" cy="{y}" rx="{rx:.1f}" ry="{ry:.1f}" fill="{col}" opacity=".42"/>')
    for _ in range(16):
        x = rng.randint(12, 232)
        y = rng.randint(12, 232)
        w = rng.randint(14, 30)
        lines.append(f'<path d="M{x} {y}q{w//2} -3 {w} 1" fill="none" stroke="{speck2}" stroke-width="1.4" opacity=".36"/>')
    lines.append("</svg>")
    return "\n".join(lines)


def make_courtyard_stone_tile() -> str:
    rng = random.Random(303)
    lines = [
        '<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256" stroke-linejoin="round">',
        '<rect width="256" height="256" fill="#6f6a7d"/>',
    ]
    rows = 4
    cols = 4
    tw = 256 // cols
    th = 256 // rows
    shades = ["#827c92", "#797489", "#8a849b", "#726d82"]
    for r in range(rows):
        offset = (tw // 2) if (r % 2 == 1) else 0
        for c in range(-1, cols + 1):
            x = c * tw + offset
            y = r * th
            col = shades[(r * 3 + c) % len(shades)]
            lines.append(
                f'<rect x="{x + 2}" y="{y + 2}" width="{tw - 4}" height="{th - 4}" rx="4" fill="{col}" stroke="#484454" stroke-width="1.8"/>'
            )
            lines.append(
                f'<path d="M{x + 6} {y + 6} H{x + tw - 8}" stroke="#a39db5" stroke-width="1.3" opacity=".52"/>'
            )
    for _ in range(28):
        x = rng.randint(12, 244)
        y = rng.randint(12, 244)
        lines.append(f'<ellipse cx="{x}" cy="{y}" rx="4.5" ry="2.2" fill="#5e7d5d" opacity=".46"/>')
    lines.append("</svg>")
    return "\n".join(lines)


# ---------------------------------------------------------------------------
# 2. BUILDINGS, GATES, WALLS, BRAZIERS & FLORA (GIRAH VECTOR STYLE)
# ---------------------------------------------------------------------------
def make_rumah_girah(variant: int = 0) -> str:
    roof_main = "#8e5536" if variant == 0 else "#6e493a"
    roof_hi = "#ab6b45" if variant == 0 else "#875c49"
    roof_sh = "#683c26" if variant == 0 else "#503429"
    wall = "#cbb898" if variant == 0 else "#b3a58c"
    win_glow = "#f0b95a" if variant == 0 else "#756a7c"
    moss = '<path d="M52 64 q16 -8 30 2 q-14 6 -30 -2Z" fill="#4d6d49" opacity=".62"/>' if variant == 1 else ""
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="236" height="196" viewBox="0 0 236 196" stroke-linejoin="round" stroke-linecap="round">
  <ellipse cx="118" cy="176" rx="96" ry="15" fill="#1e1b22" opacity="0.34"/>
  <!-- Stone plinth -->
  <path d="M30 164 L206 164 L214 176 L22 176 Z" fill="#6f6a64" stroke="#312c28" stroke-width="2.4"/>
  <!-- Timber walls -->
  <rect x="42" y="102" width="152" height="62" fill="{wall}" stroke="#312c28" stroke-width="2.4"/>
  <rect x="136" y="102" width="58" height="62" fill="#9c8a70" opacity="0.45"/>
  <!-- Pillars -->
  <g fill="#5b412e" stroke="#312c28" stroke-width="2">
    <rect x="42" y="102" width="12" height="62"/>
    <rect x="182" y="102" width="12" height="62"/>
    <rect x="92" y="102" width="9" height="62"/>
    <rect x="135" y="102" width="9" height="62"/>
  </g>
  <!-- Door & warm dusk windows -->
  <rect x="103" y="120" width="30" height="44" rx="2" fill="#4a3324" stroke="#312c28" stroke-width="2"/>
  <rect x="60" y="118" width="24" height="22" rx="2" fill="{win_glow}" stroke="#312c28" stroke-width="2"/>
  <path d="M72 118 V140 M60 129 H84" stroke="#312c28" stroke-width="1.6"/>
  <rect x="152" y="118" width="24" height="22" rx="2" fill="{win_glow}" stroke="#312c28" stroke-width="2"/>
  <path d="M164 118 V140 M152 129 H176" stroke="#312c28" stroke-width="1.6"/>
  <!-- Javanese Limasan two-tier roof -->
  <path d="M16 108 L48 58 L188 58 L220 108 Z" fill="{roof_main}" stroke="#312c28" stroke-width="2.6"/>
  <path d="M16 108 L48 58 L118 58 L98 108 Z" fill="{roof_hi}" opacity="0.52"/>
  <path d="M150 58 L188 58 L220 108 L174 108 Z" fill="{roof_sh}" opacity="0.48"/>
  <!-- Upper Joglo crown -->
  <path d="M56 62 L92 22 L144 22 L180 62 Z" fill="{roof_main}" stroke="#312c28" stroke-width="2.6"/>
  <path d="M56 62 L92 22 L118 22 L102 62 Z" fill="{roof_hi}" opacity="0.58"/>
  <path d="M88 22 H148" stroke="#d5b27a" stroke-width="4"/>
  <!-- Roof tile lines -->
  <g stroke="#312c28" stroke-width="1.4" opacity="0.45">
    <path d="M36 92 H200 M44 76 H192 M72 44 H164"/>
  </g>
  {moss}
</svg>"""


def make_pendapa_ratna() -> str:
    return """<svg xmlns="http://www.w3.org/2000/svg" width="248" height="196" viewBox="0 0 248 196" stroke-linejoin="round" stroke-linecap="round">
  <ellipse cx="124" cy="176" rx="104" ry="16" fill="#1e1b22" opacity="0.34"/>
  <!-- Carved Javanese stepped stone platform -->
  <path d="M22 162 L226 162 L236 178 L12 178 Z" fill="#77747c" stroke="#312c28" stroke-width="2.4"/>
  <path d="M34 150 L214 150 L224 162 L24 162 Z" fill="#928e94" stroke="#312c28" stroke-width="2.2"/>
  <!-- Teal silk curtain backdrop -->
  <path d="M62 104 H186 V150 H62 Z" fill="#2d595b" opacity="0.72" stroke="#312c28" stroke-width="1.8"/>
  <path d="M62 104 Q124 118 186 104" fill="none" stroke="#e4c26b" stroke-width="2.5"/>
  <!-- 4 carved teak pillars -->
  <g fill="#5b3d28" stroke="#312c28" stroke-width="2.2">
    <rect x="46" y="102" width="14" height="52"/>
    <rect x="188" y="102" width="14" height="52"/>
    <rect x="92" y="104" width="11" height="46"/>
    <rect x="145" y="104" width="11" height="46"/>
  </g>
  <!-- Graceful Pendapa roof with golden ridge -->
  <path d="M12 108 L54 58 L194 58 L236 108 Z" fill="#704a36" stroke="#312c28" stroke-width="2.6"/>
  <path d="M12 108 L54 58 L124 58 L100 108 Z" fill="#8b5e46" opacity="0.52"/>
  <path d="M58 60 L98 20 L150 20 L190 60 Z" fill="#7a513b" stroke="#312c28" stroke-width="2.6"/>
  <path d="M94 20 H154" stroke="#ecd286" stroke-width="4.2"/>
  <circle cx="94" cy="20" r="4" fill="#ecd286" stroke="#312c28" stroke-width="1.6"/>
  <circle cx="154" cy="20" r="4" fill="#ecd286" stroke="#312c28" stroke-width="1.6"/>
</svg>"""


def make_gerbang_pedepokan(cursed: bool = True) -> str:
    accent = "#8f4ec9" if cursed else "#d9b45b"
    glow = "#c27dff" if cursed else "#f2dc8b"
    stone = "#5a5562" if cursed else "#6e6860"
    stone_hi = "#746e7d" if cursed else "#8a8278"
    banner = f"""
      <path d="M58 76 H76 V136 L67 124 L58 136 Z" fill="{accent}" stroke="#312c28" stroke-width="1.8"/>
      <path d="M224 76 H242 V136 L233 124 L224 136 Z" fill="{accent}" stroke="#312c28" stroke-width="1.8"/>
    """ if cursed else ""
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="300" height="176" viewBox="0 0 300 176" stroke-linejoin="round" stroke-linecap="round">
  <ellipse cx="44" cy="162" rx="34" ry="9" fill="#18141e" opacity="0.38"/>
  <ellipse cx="256" cy="162" rx="34" ry="9" fill="#18141e" opacity="0.38"/>
  <!-- Left & Right Candi Stone Pillars (aligned at x=30..78 and x=222..270) -->
  <rect x="26" y="72" width="52" height="90" rx="3" fill="{stone}" stroke="#312c28" stroke-width="2.6"/>
  <rect x="26" y="72" width="22" height="90" fill="{stone_hi}" opacity="0.45"/>
  <rect x="222" y="72" width="52" height="90" rx="3" fill="{stone}" stroke="#312c28" stroke-width="2.6"/>
  <rect x="222" y="72" width="22" height="90" fill="{stone_hi}" opacity="0.45"/>
  <!-- Stepped Candi bases -->
  <rect x="18" y="148" width="68" height="16" rx="2" fill="#46424d" stroke="#312c28" stroke-width="2.2"/>
  <rect x="214" y="148" width="68" height="16" rx="2" fill="#46424d" stroke="#312c28" stroke-width="2.2"/>
  <!-- Grand Paduraksa Archway Lintel & Roof -->
  <path d="M16 74 L44 38 L256 38 L284 74 Z" fill="{stone}" stroke="#312c28" stroke-width="2.8"/>
  <path d="M62 40 L98 14 L202 14 L238 40 Z" fill="{stone_hi}" stroke="#312c28" stroke-width="2.6"/>
  <!-- Carved fierce Javanese Kala Emblem in center -->
  <polygon points="150,22 178,46 168,76 132,76 122,46" fill="#484252" stroke="#312c28" stroke-width="2.4"/>
  <path d="M133 44 L146 50 M167 44 L154 50" stroke="#221c29" stroke-width="2.6"/>
  <polygon points="135,51 146,53 141,57" fill="{glow}"/>
  <polygon points="165,51 154,53 159,57" fill="{glow}"/>
  <path d="M137 66 L142 61 L147 67 L150 61 L153 67 L158 61 L163 66" fill="none" stroke="{glow}" stroke-width="2"/>
  {banner}
</svg>"""


def make_tembok_pedepokan() -> str:
    return """<svg xmlns="http://www.w3.org/2000/svg" width="128" height="72" viewBox="0 0 128 72" stroke-linejoin="round" stroke-linecap="round">
  <ellipse cx="64" cy="64" rx="58" ry="7" fill="#18141e" opacity="0.32"/>
  <rect x="4" y="18" width="120" height="46" rx="3" fill="#5c5763" stroke="#312c28" stroke-width="2.4"/>
  <rect x="4" y="18" width="120" height="12" rx="2" fill="#756f7e" stroke="#312c28" stroke-width="2.2"/>
  <g stroke="#312c28" stroke-width="1.6" opacity="0.65">
    <path d="M4 42 H124 M34 30 V42 M68 30 V42 M100 30 V42 M20 42 V64 M54 42 V64 M86 42 V64"/>
  </g>
  <path d="M16 18 Q28 12 40 19 M84 18 Q98 13 110 19" fill="none" stroke="#4d6d49" stroke-width="3" opacity="0.72"/>
</svg>"""


def make_anglo(cursed: bool = False) -> str:
    flame_out = "#b459ff" if cursed else "#f29b38"
    flame_in = "#f3d8ff" if cursed else "#fff3a6"
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="52" height="80" viewBox="0 0 52 80" stroke-linejoin="round" stroke-linecap="round">
  <ellipse cx="26" cy="72" rx="16" ry="5" fill="#18141e" opacity="0.35"/>
  <path d="M16 70 L20 40 H32 L36 70 Z" fill="#5e5964" stroke="#312c28" stroke-width="2.2"/>
  <path d="M10 34 H42 L36 44 H16 Z" fill="#49444f" stroke="#312c28" stroke-width="2.2"/>
  <path d="M26 8 Q37 22 33 34 H19 Q15 22 26 8 Z" fill="{flame_out}" stroke="#312c28" stroke-width="1.6"/>
  <path d="M26 16 Q32 25 29 33 H23 Q20 25 26 16 Z" fill="{flame_in}"/>
</svg>"""


def make_pohon_kamboja() -> str:
    return """<svg xmlns="http://www.w3.org/2000/svg" width="160" height="172" viewBox="0 0 160 172" stroke-linejoin="round" stroke-linecap="round">
  <ellipse cx="80" cy="156" rx="52" ry="12" fill="#1c1922" opacity="0.34"/>
  <!-- Gnarled frangipani trunk & forks -->
  <path d="M72 154 Q70 124 76 102 L50 74 M86 154 Q88 122 84 102 L112 72 M80 108 L80 68" fill="none" stroke="#6d5d52" stroke-width="11"/>
  <path d="M72 154 Q70 124 76 102 L50 74 M86 154 Q88 122 84 102 L112 72 M80 108 L80 68" fill="none" stroke="#312c28" stroke-width="2.4"/>
  <!-- Foliage crowns -->
  <g fill="#455f49" stroke="#312c28" stroke-width="2.4">
    <ellipse cx="48" cy="68" rx="34" ry="24"/>
    <ellipse cx="112" cy="66" rx="34" ry="24"/>
    <ellipse cx="80" cy="48" rx="40" ry="28"/>
  </g>
  <ellipse cx="74" cy="40" rx="26" ry="16" fill="#5e7c5d" opacity="0.65"/>
  <!-- Cream-yellow kamboja flowers -->
  <g fill="#f5ecd4" stroke="#b99c4a" stroke-width="1.2">
    <circle cx="42" cy="64" r="4.5"/><circle cx="66" cy="44" r="5"/>
    <circle cx="92" cy="38" r="4.5"/><circle cx="116" cy="60" r="5"/>
    <circle cx="80" cy="62" r="4.2"/><circle cx="54" cy="76" r="4"/>
  </g>
</svg>"""


def make_pohon_dusk() -> str:
    return """<svg xmlns="http://www.w3.org/2000/svg" width="172" height="196" viewBox="0 0 172 196" stroke-linejoin="round" stroke-linecap="round">
  <ellipse cx="86" cy="180" rx="58" ry="14" fill="#18141e" opacity="0.38"/>
  <path d="M72 178 Q74 142 78 112 H94 Q98 142 100 178 Z" fill="#554236" stroke="#312c28" stroke-width="2.4"/>
  <g fill="#354b42" stroke="#26282b" stroke-width="2.6">
    <circle cx="52" cy="92" r="36"/>
    <circle cx="120" cy="92" r="36"/>
    <circle cx="86" cy="62" r="44"/>
  </g>
  <circle cx="76" cy="50" r="28" fill="#4b6859" opacity="0.58"/>
  <circle cx="52" cy="84" r="18" fill="#466154" opacity="0.45"/>
</svg>"""


def make_semak_kabut() -> str:
    return """<svg xmlns="http://www.w3.org/2000/svg" width="94" height="62" viewBox="0 0 94 62" stroke-linejoin="round">
  <ellipse cx="47" cy="52" rx="38" ry="8" fill="#1a1720" opacity="0.3"/>
  <path d="M12 48 Q16 20 34 24 Q46 8 62 22 Q80 18 82 48 Z" fill="#3f574b" stroke="#2c2b2c" stroke-width="2.2"/>
  <path d="M22 44 Q28 26 44 28 Q54 20 66 30" fill="none" stroke="#5b7a68" stroke-width="3" opacity="0.6"/>
</svg>"""


def make_batu_candi() -> str:
    return """<svg xmlns="http://www.w3.org/2000/svg" width="126" height="92" viewBox="0 0 126 92" stroke-linejoin="round" stroke-linecap="round">
  <ellipse cx="63" cy="80" rx="50" ry="10" fill="#18141e" opacity="0.35"/>
  <path d="M16 74 L24 38 L46 20 L84 22 L106 42 L110 74 Q63 82 16 74 Z" fill="#635f6b" stroke="#312c28" stroke-width="2.4"/>
  <path d="M24 38 L46 20 L84 22 L76 42 L24 48 Z" fill="#807b8a" opacity="0.65"/>
  <!-- Carved Javanese temple relief lines -->
  <path d="M36 52 H86 M42 62 H78 M54 34 L63 26 L72 34" fill="none" stroke="#3b3742" stroke-width="2"/>
  <path d="M26 62 Q40 54 50 66 Z" fill="#4f7250" opacity="0.72"/>
</svg>"""


def make_rak_herbal() -> str:
    return """<svg xmlns="http://www.w3.org/2000/svg" width="108" height="86" viewBox="0 0 108 86" stroke-linejoin="round" stroke-linecap="round">
  <ellipse cx="54" cy="78" rx="44" ry="7" fill="#1c1922" opacity="0.32"/>
  <g fill="#6c4b31" stroke="#312c28" stroke-width="2.2">
    <rect x="14" y="18" width="9" height="58"/>
    <rect x="85" y="18" width="9" height="58"/>
    <rect x="10" y="24" width="88" height="8"/>
    <rect x="10" y="50" width="88" height="8"/>
  </g>
  <!-- Hanging dried herbs & clay jars -->
  <path d="M28 32 L24 46 M32 32 L34 45 M48 32 L45 47 M52 32 L55 46" stroke="#4f7d49" stroke-width="3.2"/>
  <circle cx="72" cy="44" r="6" fill="#b46a3c" stroke="#312c28" stroke-width="1.6"/>
  <circle cx="34" cy="66" r="6" fill="#8d5c3a" stroke="#312c28" stroke-width="1.6"/>
  <circle cx="56" cy="66" r="7" fill="#c79546" stroke="#312c28" stroke-width="1.6"/>
  <circle cx="76" cy="67" r="5.5" fill="#497754" stroke="#312c28" stroke-width="1.6"/>
</svg>"""


# ---------------------------------------------------------------------------
# 3. ENTITIES: 6 CITIZENS, RATNA MANGGALI (+ PORTRAIT), ROH LIPYAKARA, BATU SEGEL
# ---------------------------------------------------------------------------
def make_villager_svg(shirt: str, cloth: str, hair: str, accessory: str, sick: bool) -> str:
    skin = "#b89f87" if sick else "#c98b5b"
    brow = '<path d="M36 33 L42 36 M54 33 L48 36" stroke="#312c28" stroke-width="1.8"/>' if sick else ""
    mouth = '<path d="M41 44 Q45 41 49 44" fill="none" stroke="#312c28" stroke-width="1.8"/>' if sick else '<path d="M40 42 Q45 46 50 42" fill="none" stroke="#312c28" stroke-width="1.8"/>'
    aura = '<ellipse cx="45" cy="54" rx="28" ry="34" fill="#8848c4" opacity="0.16"/>' if sick else ""
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="90" height="106" viewBox="0 0 90 106" stroke-linejoin="round" stroke-linecap="round">
  {aura}
  <ellipse cx="45" cy="96" rx="20" ry="6" fill="#18141e" opacity="0.34"/>
  <!-- Legs -->
  <rect x="36" y="76" width="7" height="18" rx="3" fill="{skin}" stroke="#312c28" stroke-width="2"/>
  <rect x="47" y="76" width="7" height="18" rx="3" fill="{skin}" stroke="#312c28" stroke-width="2"/>
  <!-- Sarung / skirt -->
  <path d="M30 62 H60 L63 82 H27 Z" fill="{cloth}" stroke="#312c28" stroke-width="2.2"/>
  <!-- Torso / kebaya -->
  <path d="M28 46 Q45 42 62 46 L60 66 H30 Z" fill="{shirt}" stroke="#312c28" stroke-width="2.2"/>
  <!-- Arms -->
  <path d="M28 48 L22 66 M62 48 L68 66" stroke="{skin}" stroke-width="6.5"/>
  <path d="M28 48 L22 66 M62 48 L68 66" stroke="#312c28" stroke-width="2"/>
  <!-- Head -->
  <circle cx="45" cy="34" r="15" fill="{skin}" stroke="#312c28" stroke-width="2.2"/>
  <path d="M30 30 Q34 15 45 15 Q56 15 60 30 Q52 24 45 24 Q38 24 30 30 Z" fill="{hair}" stroke="#312c28" stroke-width="2"/>
  {accessory}
  <circle cx="40" cy="36" r="2.1" fill="#312c28"/>
  <circle cx="50" cy="36" r="2.1" fill="#312c28"/>
  {brow}
  {mouth}
</svg>"""


def make_ratna_sprite() -> str:
    return """<svg xmlns="http://www.w3.org/2000/svg" width="96" height="114" viewBox="0 0 96 114" stroke-linejoin="round" stroke-linecap="round">
  <ellipse cx="48" cy="102" rx="22" ry="6.5" fill="#18141e" opacity="0.34"/>
  <!-- Long Javanese batik kain -->
  <path d="M31 64 H65 L68 98 H28 Z" fill="#4b352a" stroke="#312c28" stroke-width="2.2"/>
  <path d="M34 72 L62 84 M33 84 L63 94" stroke="#d8b566" stroke-width="1.6" opacity="0.65"/>
  <!-- Jade-teal kebaya -->
  <path d="M30 46 Q48 42 66 46 L64 68 H32 Z" fill="#2c7a78" stroke="#312c28" stroke-width="2.2"/>
  <!-- Golden selendang sash -->
  <path d="M32 46 L62 66 L54 72 L27 53 Z" fill="#e6c365" stroke="#312c28" stroke-width="1.8"/>
  <!-- Arms -->
  <path d="M30 49 L24 68 M66 49 L72 68" stroke="#d9a173" stroke-width="6.2"/>
  <path d="M30 49 L24 68 M66 49 L72 68" stroke="#312c28" stroke-width="2"/>
  <!-- Hair bun (sanggul) & head -->
  <circle cx="48" cy="17" r="9" fill="#2a2124" stroke="#312c28" stroke-width="2"/>
  <circle cx="48" cy="34" r="15" fill="#d9a173" stroke="#312c28" stroke-width="2.2"/>
  <path d="M33 32 Q36 16 48 16 Q60 16 63 32 Q55 24 48 24 Q41 24 33 32 Z" fill="#2a2124" stroke="#312c28" stroke-width="2"/>
  <!-- Golden jasmine hairpin -->
  <circle cx="55" cy="18" r="3.4" fill="#f7e8a8" stroke="#8a6c27" stroke-width="1.2"/>
  <circle cx="43" cy="35" r="2.1" fill="#312c28"/>
  <circle cx="53" cy="35" r="2.1" fill="#312c28"/>
  <path d="M43 42 Q48 46 53 42" fill="none" stroke="#312c28" stroke-width="1.8"/>
</svg>"""


def make_ratna_portrait() -> str:
    return """<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128" stroke-linejoin="round" stroke-linecap="round">
  <rect width="128" height="128" rx="10" fill="#242030"/>
  <circle cx="64" cy="56" r="50" fill="#372d4a" opacity="0.65"/>
  <!-- Shoulders & jade kebaya -->
  <path d="M18 128 Q26 88 64 88 Q102 88 110 128 Z" fill="#2c7a78" stroke="#312c28" stroke-width="3"/>
  <path d="M32 94 L92 126 L76 128 L24 104 Z" fill="#e6c365" stroke="#312c28" stroke-width="2.4"/>
  <!-- Neck -->
  <rect x="55" y="76" width="18" height="16" rx="6" fill="#d9a173" stroke="#312c28" stroke-width="2.4"/>
  <!-- Sanggul & hair -->
  <circle cx="64" cy="24" r="14" fill="#2a2124" stroke="#312c28" stroke-width="2.6"/>
  <circle cx="77" cy="25" r="5" fill="#f7e8a8" stroke="#8a6c27" stroke-width="1.6"/>
  <circle cx="83" cy="31" r="3.5" fill="#f7e8a8" stroke="#8a6c27" stroke-width="1.4"/>
  <!-- Face -->
  <circle cx="64" cy="54" r="25" fill="#d9a173" stroke="#312c28" stroke-width="2.8"/>
  <path d="M39 50 Q42 26 64 26 Q86 26 89 50 Q76 38 64 38 Q52 38 39 50 Z" fill="#2a2124" stroke="#312c28" stroke-width="2.4"/>
  <!-- Eyes & warm expression -->
  <circle cx="55" cy="55" r="3" fill="#312c28"/>
  <circle cx="73" cy="55" r="3" fill="#312c28"/>
  <path d="M49 48 Q55 45 60 48 M68 48 Q73 45 79 48" fill="none" stroke="#312c28" stroke-width="2"/>
  <path d="M57 66 Q64 71 71 66" fill="none" stroke="#312c28" stroke-width="2.2"/>
  <rect x="2" y="2" width="124" height="124" rx="9" fill="none" stroke="#d8b566" stroke-width="3.5"/>
</svg>"""


def make_roh_lipyakara(mode: str) -> str:
    # mode: "patroli", "siaga" (yellow telegraph), "terjang" (charging!)
    robe = "#2b3052" if mode == "patroli" else ("#4d4224" if mode == "siaga" else "#6e561c")
    glow = "#73b5ff" if mode == "patroli" else ("#ffe75a" if mode == "siaga" else "#fff599")
    aura_op = "0.22" if mode == "patroli" else ("0.52" if mode == "siaga" else "0.72")
    lean = "transform='translate(0 -4)'" if mode == "siaga" else ("transform='skewX(-10) translate(8 -4)'" if mode == "terjang" else "")
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="110" height="122" viewBox="0 0 110 122" stroke-linejoin="round" stroke-linecap="round">
  <ellipse cx="55" cy="110" rx="28" ry="7" fill="#141022" opacity="0.4"/>
  <ellipse cx="55" cy="60" rx="40" ry="44" fill="{glow}" opacity="{aura_op}"/>
  <g {lean}>
    <!-- Floating spectral wayang robes -->
    <path d="M30 48 L80 48 L88 94 L72 86 L55 102 L38 86 L22 94 Z" fill="{robe}" stroke="#23202d" stroke-width="2.6"/>
    <!-- Glowing Lipyakara diamond rune -->
    <polygon points="55,54 66,70 55,86 44,70" fill="{glow}" stroke="#23202d" stroke-width="1.8"/>
    <!-- Floating spectral sleeves -->
    <path d="M30 52 L14 66 L26 74 Z M80 52 L96 66 L84 74 Z" fill="{robe}" stroke="#23202d" stroke-width="2.2"/>
    <!-- Carved Javanese mask & golden crown -->
    <path d="M39 28 H71 L74 46 L55 54 L36 46 Z" fill="#dfd9cb" stroke="#23202d" stroke-width="2.4"/>
    <path d="M37 28 L45 12 L55 20 L65 12 L73 28 Z" fill="#e5be4f" stroke="#23202d" stroke-width="2.2"/>
    <!-- Glowing eyes -->
    <ellipse cx="47" cy="39" rx="4.2" ry="2.8" fill="{glow}" stroke="#23202d" stroke-width="1.2"/>
    <ellipse cx="63" cy="39" rx="4.2" ry="2.8" fill="{glow}" stroke="#23202d" stroke-width="1.2"/>
  </g>
</svg>"""


def make_batu_segel(active: bool) -> str:
    stone = "#493b5c" if active else "#576158"
    stone_hi = "#65527d" if active else "#758276"
    rune = "#d37aff" if active else "#f4dd6b"
    halo = "#9f46e6" if active else "#5bd47a"
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="116" height="132" viewBox="0 0 116 132" stroke-linejoin="round" stroke-linecap="round">
  <ellipse cx="58" cy="116" rx="42" ry="11" fill="#181224" opacity="0.38"/>
  <ellipse cx="58" cy="70" rx="46" ry="48" fill="{halo}" opacity="0.22"/>
  <!-- Stepped pedestal -->
  <rect x="20" y="96" width="76" height="20" rx="4" fill="#3a3344" stroke="#27222d" stroke-width="2.4"/>
  <!-- Carved Javanese obelisk stele -->
  <path d="M30 98 L34 36 L58 14 L82 36 L86 98 Z" fill="{stone}" stroke="#27222d" stroke-width="2.8"/>
  <path d="M34 36 L58 14 L58 98 L30 98 Z" fill="{stone_hi}" opacity="0.48"/>
  <!-- Carved Lipyakara seal glyph -->
  <polygon points="58,34 72,58 58,82 44,58" fill="{rune}" stroke="#27222d" stroke-width="2"/>
  <circle cx="58" cy="58" r="7" fill="#ffffff" opacity="0.82"/>
</svg>"""


# ---------------------------------------------------------------------------
# 4. 6 NEW STAGE 3 SACRED/RARE NUSANTARA HERBS (39/40 TOTAL!)
# ---------------------------------------------------------------------------
def herb_shell(inner: str, harvested: bool) -> str:
    soil = '<ellipse cx="48" cy="68" rx="34" ry="11" fill="#463a2f" stroke="#2e2721" stroke-width="2"/>'
    if harvested:
        return f"""<svg xmlns="http://www.w3.org/2000/svg" width="96" height="90" viewBox="0 0 96 90" stroke-linejoin="round" stroke-linecap="round">
  {soil}
  <path d="M36 66 Q44 56 50 66 M50 66 Q56 58 62 66" fill="none" stroke="#6d7c58" stroke-width="3"/>
</svg>"""
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="96" height="90" viewBox="0 0 96 90" stroke-linejoin="round" stroke-linecap="round">
  {soil}
  {inner}
</svg>"""


STAGE3_HERBS = {
    "daun_bidara": """
      <path d="M48 66 Q44 46 34 30 M48 66 Q52 44 62 28" fill="none" stroke="#5b4933" stroke-width="3"/>
      <g fill="#4ca160" stroke="#2c3329" stroke-width="2">
        <ellipse cx="32" cy="36" rx="11" ry="7" transform="rotate(-24 32 36)"/>
        <ellipse cx="46" cy="24" rx="11" ry="7"/>
        <ellipse cx="64" cy="34" rx="11" ry="7" transform="rotate(24 64 34)"/>
        <ellipse cx="40" cy="48" rx="10" ry="6.5" transform="rotate(-14 40 48)"/>
        <ellipse cx="58" cy="48" rx="10" ry="6.5" transform="rotate(14 58 48)"/>
      </g>
      <circle cx="48" cy="22" r="3" fill="#e9f5a6"/>
    """,
    "kayu_cendana": """
      <g stroke="#312c28" stroke-width="2.2">
        <rect x="26" y="48" width="44" height="14" rx="6" fill="#d4aa6e" transform="rotate(-12 48 55)"/>
        <rect x="30" y="34" width="38" height="12" rx="5" fill="#e3be84" transform="rotate(10 49 40)"/>
      </g>
      <circle cx="66" cy="52" r="4" fill="#f3dcb2" stroke="#312c28" stroke-width="1.4"/>
      <path d="M46 28 Q52 16 62 24" fill="none" stroke="#7ea86e" stroke-width="3"/>
      <circle cx="62" cy="24" r="3.5" fill="#f6e39b"/>
    """,
    "bunga_kenanga": """
      <path d="M48 66 Q46 42 48 26" fill="none" stroke="#4d6e42" stroke-width="3.2"/>
      <ellipse cx="34" cy="52" rx="12" ry="6" transform="rotate(-22 34 52)" fill="#4e8048" stroke="#2c3329" stroke-width="1.8"/>
      <ellipse cx="62" cy="52" rx="12" ry="6" transform="rotate(22 62 52)" fill="#4e8048" stroke="#2c3329" stroke-width="1.8"/>
      <g fill="#d7dc66" stroke="#394025" stroke-width="1.8">
        <path d="M48 26 Q34 18 26 30 Q38 34 48 26 Z"/>
        <path d="M48 26 Q62 18 70 30 Q58 34 48 26 Z"/>
        <path d="M48 26 Q38 40 34 48 Q46 42 48 26 Z"/>
        <path d="M48 26 Q58 40 62 48 Q50 42 48 26 Z"/>
        <path d="M48 26 Q48 10 56 14 Q52 22 48 26 Z"/>
      </g>
      <circle cx="48" cy="26" r="3.8" fill="#8b9c38"/>
    """,
    "temu_putih": """
      <g fill="#5b8e53" stroke="#2b3329" stroke-width="2">
        <path d="M48 60 Q28 38 30 18 Q44 30 48 60 Z"/>
        <path d="M48 60 Q68 38 66 18 Q52 30 48 60 Z"/>
      </g>
      <path d="M48 56 Q44 34 48 18 Q54 34 48 56 Z" fill="#c985cf" stroke="#3a273f" stroke-width="1.8"/>
      <ellipse cx="42" cy="64" rx="11" ry="7" fill="#ebe2c8" stroke="#312c28" stroke-width="2"/>
      <ellipse cx="56" cy="65" rx="9" ry="6" fill="#dfd3b4" stroke="#312c28" stroke-width="2"/>
    """,
    "pasak_bumi": """
      <path d="M48 68 V22" stroke="#7c5636" stroke-width="4.5"/>
      <path d="M48 62 L32 68 M48 62 L64 68" stroke="#7c5636" stroke-width="3.2"/>
      <g fill="#4d854b" stroke="#2b3329" stroke-width="1.8">
        <ellipse cx="34" cy="40" rx="10" ry="5" transform="rotate(-18 34 40)"/>
        <ellipse cx="62" cy="40" rx="10" ry="5" transform="rotate(18 62 40)"/>
        <ellipse cx="36" cy="28" rx="9" ry="4.5" transform="rotate(-24 36 28)"/>
        <ellipse cx="60" cy="28" rx="9" ry="4.5" transform="rotate(24 60 28)"/>
        <ellipse cx="48" cy="18" rx="6" ry="8"/>
      </g>
    """,
    "kulit_pule": """
      <g stroke="#312c28" stroke-width="2.2">
        <path d="M26 62 Q48 48 70 62 L66 70 Q48 58 30 70 Z" fill="#8b8378"/>
        <path d="M30 48 Q48 36 66 48 L62 56 Q48 46 34 56 Z" fill="#a89f92"/>
      </g>
      <path d="M48 42 Q44 26 38 22 M48 42 Q54 26 60 22" fill="none" stroke="#4d7849" stroke-width="2.6"/>
      <circle cx="38" cy="22" r="4" fill="#f5f3e6" stroke="#4d5746" stroke-width="1.2"/>
      <circle cx="48" cy="18" r="4.5" fill="#f5f3e6" stroke="#4d5746" stroke-width="1.2"/>
      <circle cx="60" cy="22" r="4" fill="#f5f3e6" stroke="#4d5746" stroke-width="1.2"/>
    """,
}


NAUNGAN_S3_SHADER = """shader_type canvas_item;

varying vec2 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec4 base = texture(TEXTURE, UV) * COLOR;
	// Readable dusk warmth in southern Desa Girah -> mystical twilight lavender-slate north of y=2460
	float north_t = smoothstep(2540.0, 2240.0, world_pos.y);
	vec3 dusk_tint = mix(vec3(0.98, 0.96, 0.93), vec3(0.89, 0.86, 0.98), north_t);
	float grain = sin(world_pos.x * 0.011) * cos(world_pos.y * 0.011) * 0.02;
	COLOR = vec4(base.rgb * (dusk_tint + vec3(grain)), base.a);
}
"""


def main() -> None:
    # Environment tiles & shader
    write_text(S3_ENV / "tanah_desa_girah.svg", make_grass_tile("#7b8964", "#647250", "#909f77", 311, "#efe5c8"))
    write_text(S3_ENV / "tanah_pedepokan.svg", make_grass_tile("#5e5b78", "#4d4a66", "#736f91", 312, "#cbb0e6"))
    write_text(S3_ENV / "jalan_batu_desa.svg", make_road_tile("#c4b494", "#d8caa9", "#a09072", 313))
    write_text(S3_ENV / "ubin_pedepokan.svg", make_courtyard_stone_tile())
    write_text(S3_ENV / "naungan_s3.gdshader", NAUNGAN_S3_SHADER)

    # Architecture & props
    write_text(S3_ENV / "rumah_girah_redup.svg", make_rumah_girah(0))
    write_text(S3_ENV / "rumah_girah_gelap.svg", make_rumah_girah(1))
    write_text(S3_ENV / "pendapa_ratna.svg", make_pendapa_ratna())
    write_text(S3_ENV / "gapura_girah.svg", make_gerbang_pedepokan(cursed=False))
    write_text(S3_ENV / "gerbang_pedepokan.svg", make_gerbang_pedepokan(cursed=True))
    write_text(S3_ENV / "tembok_pedepokan.svg", make_tembok_pedepokan())
    write_text(S3_ENV / "anglo_obor.svg", make_anglo(cursed=False))
    write_text(S3_ENV / "anglo_teluh.svg", make_anglo(cursed=True))
    write_text(S3_ENV / "pohon_kamboja.svg", make_pohon_kamboja())
    write_text(S3_ENV / "pohon_dusk.svg", make_pohon_dusk())
    write_text(S3_ENV / "semak_kabut.svg", make_semak_kabut())
    write_text(S3_ENV / "batu_candi.svg", make_batu_candi())
    write_text(S3_ENV / "rak_herbal.svg", make_rak_herbal())

    # 6 Curable Desa Girah citizens (sakit & pulih)
    villager_specs = [
        ("warga_s3_1", "#6d5846", "#3d332c", "#7c7774", '<rect x="31" y="21" width="28" height="6" rx="2" fill="#9e8762" stroke="#312c28" stroke-width="1.6"/>'),
        ("warga_s3_2", "#47557a", "#3a2e3e", "#2b2224", '<circle cx="45" cy="14" r="6" fill="#2b2224" stroke="#312c28" stroke-width="1.6"/>'),
        ("warga_s3_3", "#5c4234", "#2e3d3a", "#2b2220", '<rect x="30" y="22" width="30" height="5" rx="2" fill="#8b3f34" stroke="#312c28" stroke-width="1.5"/>'),
        ("warga_s3_4", "#915342", "#4b3b2c", "#342a26", '<path d="M30 24 Q45 14 60 24 Z" fill="#c79e65" stroke="#312c28" stroke-width="1.6"/>'),
        ("warga_s3_5", "#566a50", "#43362a", "#2c2420", '<path d="M38 40 Q45 38 52 40" stroke="#2c2420" stroke-width="2.2"/>'),
        ("warga_s3_6", "#647a63", "#4c3b32", "#2e2426", '<circle cx="52" cy="18" r="4" fill="#e6cf8b" stroke="#312c28" stroke-width="1.3"/>'),
    ]
    for vid, shirt, cloth, hair, acc in villager_specs:
        write_text(S3_ENT / f"{vid}_sakit.svg", make_villager_svg(shirt, cloth, hair, acc, sick=True))
        write_text(S3_ENT / f"{vid}_pulih.svg", make_villager_svg(shirt, cloth, hair, acc, sick=False))

    # Ratna Manggali sprite & Lontar portrait
    write_text(S3_ENT / "ratna_manggali.svg", make_ratna_sprite())
    write_text(UI_DIR / "potret_ratna.svg", make_ratna_portrait())

    # Roh Penjaga Lipyakara (3 states)
    for m in ("patroli", "siaga", "terjang"):
        write_text(S3_ENT / f"roh_{m}.svg", make_roh_lipyakara(m))

    # Batu Segel Lipyakara (active & purified)
    write_text(S3_ENT / "batu_segel_aktif.svg", make_batu_segel(active=True))
    write_text(S3_ENT / "batu_segel_padam.svg", make_batu_segel(active=False))

    # 6 new sacred/rare Stage 3 herbs
    for hid, inner in STAGE3_HERBS.items():
        write_text(HERB_DIR / f"{hid}_siap.svg", herb_shell(inner, harvested=False))
        write_text(HERB_DIR / f"{hid}_dipanen.svg", herb_shell(inner, harvested=True))

    print("Generated all Stage 3 Girah SVG assets, 6 sacred herb pairs (39/40 total), and potret_ratna.svg!")


if __name__ == "__main__":
    main()
