#!/usr/bin/env python3
"""Generate cohesive Girah-style SVG assets for Stage 2 (Hutan Bambu & Sendang Hulu)
plus 20 new Nusantara herb SVG pairs matching assets/stage01/girah/ style."""
from __future__ import annotations

import math
import random
from pathlib import Path

ROOT = Path(r"c:\Calon Arang")
S2_ENV = ROOT / "assets" / "stage02" / "sendang" / "lingkungan"
S2_ENT = ROOT / "assets" / "stage02" / "sendang" / "entitas"
HERB_DIR = ROOT / "assets" / "stage01" / "girah" / "herbal"

for d in (S2_ENV, S2_ENT, HERB_DIR):
    d.mkdir(parents=True, exist_ok=True)


def write_svg(path: Path, content: str) -> None:
    path.write_text(content.strip() + "\n", encoding="utf-8")


# ---------------------------------------------------------------------------
# 1. TILED GROUND, ROAD & WATER TEXTURES (matching Stage 1 grain & palette)
# ---------------------------------------------------------------------------
def make_grass_tile(base: str, dark: str, light: str, seed: int, bamboo_litter: bool = False) -> str:
    rng = random.Random(seed)
    lines = [
        f'<svg xmlns="http://www.w3.org/2000/svg" width="384" height="384" viewBox="0 0 384 384" stroke-linejoin="round">',
        f'<path d="M0 0H384V384H0Z" fill="{base}"/>',
    ]
    for _ in range(190):
        x = rng.randint(14, 370)
        y = rng.randint(14, 370)
        col = light if rng.random() < 0.48 else dark
        lines.append(f'<path d="M{x} {y}q-3 -5 -7 -7l7 3 2 -8 2 7 6 -4 -5 8Z" fill="{col}" opacity=".56"/>')
    if bamboo_litter:
        for _ in range(42):
            x = rng.randint(16, 368)
            y = rng.randint(16, 368)
            ang = rng.randint(-65, 65)
            col = "#858f62" if rng.random() < 0.5 else "#566a4d"
            lines.append(
                f'<ellipse cx="{x}" cy="{y}" rx="6.5" ry="1.8" transform="rotate({ang} {x} {y})" fill="{col}" opacity=".45"/>'
            )
    lines.append("</svg>")
    return "\n".join(lines)


def make_road_tile(base: str, speck1: str, speck2: str, seed: int) -> str:
    rng = random.Random(seed)
    lines = [
        '<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256" stroke-linejoin="round">',
        f'<rect width="256" height="256" fill="{base}"/>',
    ]
    for _ in range(85):
        x = rng.randint(8, 248)
        y = rng.randint(8, 248)
        rx = rng.uniform(2.0, 5.5)
        ry = rng.uniform(1.2, 3.0)
        col = speck1 if rng.random() < 0.52 else speck2
        lines.append(f'<ellipse cx="{x}" cy="{y}" rx="{rx:.1f}" ry="{ry:.1f}" fill="{col}" opacity=".42"/>')
    for _ in range(18):
        x = rng.randint(14, 240)
        y = rng.randint(14, 240)
        w = rng.randint(12, 28)
        lines.append(f'<path d="M{x} {y}q{w//2} -3 {w} 1" fill="none" stroke="{speck2}" stroke-width="1.4" opacity=".36"/>')
    lines.append("</svg>")
    return "\n".join(lines)


def make_water_tile(base: str, band1: str, band2: str, band3: str, hi: str, lo: str, mist_tint: str = "") -> str:
    extra = ""
    if mist_tint:
        extra = (
            f'<path d="M0 40 Q128 18 256 44 V92 Q128 70 0 96 Z" fill="{mist_tint}" opacity="0.22"/>'
            f'<path d="M0 165 Q128 145 256 170 V218 Q128 196 0 220 Z" fill="{mist_tint}" opacity="0.18"/>'
        )
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256" stroke-linejoin="round" stroke-linecap="round">
  <rect width="256" height="256" fill="{base}"/>
  <path d="M20 0 Q38 64 20 128 Q2 192 20 256 H58 Q40 192 58 128 Q76 64 58 0 Z" fill="{band1}" opacity="0.46"/>
  <path d="M108 0 Q126 64 108 128 Q90 192 108 256 H154 Q136 192 154 128 Q172 64 154 0 Z" fill="{band2}" opacity="0.46"/>
  <path d="M196 0 Q214 64 196 128 Q178 192 196 256 H232 Q214 192 232 128 Q250 64 232 0 Z" fill="{band3}" opacity="0.45"/>
  {extra}
  <g fill="{hi}" opacity="0.38">
    <path d="M22 34 q14 -5 28 -3 l-5 2 q-8 -1 -23 1 Z"/>
    <path d="M118 22 q16 -5 32 -3 l-5 2 q-9 -1 -27 1 Z"/>
    <path d="M190 54 q14 -5 28 -3 l-5 2 q-8 -1 -23 1 Z"/>
    <path d="M64 88 q18 -5 34 -3 l-6 2 q-9 -1 -28 1 Z"/>
    <path d="M150 108 q15 -5 30 -3 l-5 2 q-8 -1 -25 1 Z"/>
    <path d="M18 148 q16 -5 32 -3 l-5 2 q-9 -1 -27 1 Z"/>
    <path d="M112 164 q14 -5 28 -3 l-5 2 q-8 -1 -23 1 Z"/>
    <path d="M196 184 q16 -5 32 -3 l-5 2 q-9 -1 -27 1 Z"/>
    <path d="M68 214 q15 -5 30 -3 l-5 2 q-8 -1 -25 1 Z"/>
    <path d="M152 236 q14 -5 28 -3 l-5 2 q-8 -1 -23 1 Z"/>
  </g>
  <g fill="{lo}" opacity="0.36">
    <path d="M84 44 q14 -4 26 -2 l-4 2 q-7 -1 -22 0 Z"/>
    <path d="M168 76 q16 -4 30 -2 l-5 2 q-8 -1 -25 0 Z"/>
    <path d="M36 116 q14 -4 28 -2 l-4 2 q-8 -1 -24 0 Z"/>
    <path d="M134 140 q15 -4 28 -2 l-5 2 q-8 -1 -23 0 Z"/>
    <path d="M90 194 q16 -4 30 -2 l-5 2 q-8 -1 -25 0 Z"/>
    <path d="M24 234 q14 -4 28 -2 l-4 2 q-8 -1 -24 0 Z"/>
  </g>
</svg>"""


# ---------------------------------------------------------------------------
# 2. STAGE 2 ARCHITECTURE & PROPS (Girah 3/4 top-down, #312c28 ink)
# ---------------------------------------------------------------------------
def build_stage02_env_svgs() -> None:
    write_svg(S2_ENV / "tanah_posko.svg", make_grass_tile("#708259", "#5c6e49", "#8d9c6c", 201, bamboo_litter=True))
    write_svg(S2_ENV / "tanah_bambu.svg", make_grass_tile("#2a4b43", "#1e3a35", "#4c6b53", 202, bamboo_litter=True))
    write_svg(S2_ENV / "jalan_posko.svg", make_road_tile("#a2936f", "#8a7a59", "#bdad85", 203))
    write_svg(S2_ENV / "jalan_bambu.svg", make_road_tile("#6d6c58", "#555748", "#88856d", 204))
    write_svg(
        S2_ENV / "air_sendang.svg",
        make_water_tile("#1d7a78", "#166264", "#2c938a", "#14575c", "#8be0c4", "#0d444e"),
    )
    write_svg(
        S2_ENV / "air_sendang_kabut.svg",
        make_water_tile("#244c5c", "#1b3a4b", "#315b6d", "#273752", "#8e88c2", "#162638", mist_tint="#6c458c"),
    )

    # Mossy stone bank edge for Sendang pools
    write_svg(
        S2_ENV / "tepi_sendang.svg",
        """<svg xmlns="http://www.w3.org/2000/svg" width="128" height="38" viewBox="0 0 128 38" stroke-linejoin="round" stroke-linecap="round">
  <path d="M0 10 Q32 4 64 11 Q96 17 128 10 V28 Q96 34 64 27 Q32 21 0 28 Z" fill="#5e6b54" stroke="#312c28" stroke-width="1.6"/>
  <path d="M4 12 Q24 7 46 13 L42 25 Q22 21 6 24 Z" fill="#7c8270" stroke="#3c3a33" stroke-width="1.4"/>
  <path d="M48 14 Q74 9 96 16 L92 27 Q68 23 46 25 Z" fill="#898c79" stroke="#3c3a33" stroke-width="1.4"/>
  <path d="M98 13 Q114 9 126 14 V26 Q112 24 96 26 Z" fill="#727968" stroke="#3c3a33" stroke-width="1.4"/>
  <path d="M12 15 Q26 12 38 16 M58 17 Q74 14 86 19 M104 17 Q114 15 122 18" fill="none" stroke="#b3b89a" stroke-width="1.3" opacity="0.72"/>
  <path d="M18 9 Q23 3 28 10 M74 11 Q80 4 85 12" fill="#537850" stroke="#2d4230" stroke-width="1.2"/>
</svg>""",
    )

    # Bamboo palisade horizontal (matching pagar_desa.svg proportions 132x78)
    write_svg(
        S2_ENV / "pagar_bambu.svg",
        """<svg xmlns="http://www.w3.org/2000/svg" width="132" height="78" viewBox="0 0 132 78" stroke-linejoin="round" stroke-linecap="round">
  <ellipse cx="66" cy="67" rx="63" ry="8.5" fill="#25362c" opacity="0.30"/>
  <path d="M4 50 Q66 48 128 50 L128 57 Q66 55 4 57 Z" fill="#567349" stroke="#313829" stroke-width="1.8"/>
  <path d="M4 28 Q66 26 128 28 L128 35 Q66 33 4 35 Z" fill="#6f8c56" stroke="#313829" stroke-width="1.8"/>
  <g stroke="#313829" stroke-width="1.8">
    <path d="M8 66 V18 L14 10 L21 18 V66 Z" fill="#6c8752"/>
    <path d="M23 67 V15 L30 7 L36 15 V67 Z" fill="#819b60"/>
    <path d="M38 66 V19 L45 11 L52 19 V66 Z" fill="#5e7949"/>
    <path d="M54 67 V14 L61 6 L68 14 V67 Z" fill="#89a366"/>
    <path d="M70 66 V18 L77 10 L84 18 V66 Z" fill="#688450"/>
    <path d="M86 67 V15 L93 7 L100 15 V67 Z" fill="#7c965c"/>
    <path d="M102 66 V19 L109 11 L116 19 V66 Z" fill="#5b7547"/>
    <path d="M118 67 V17 L124 9 L129 17 V67 Z" fill="#769158"/>
  </g>
  <!-- Bamboo culm nodes & warm highlights -->
  <g fill="none" stroke="#c3d494" stroke-width="1.4" opacity="0.72">
    <path d="M11 22 V61 M26 18 V62 M41 22 V61 M57 17 V62 M73 21 V61 M89 18 V62 M105 22 V61 M121 20 V62"/>
  </g>
  <g fill="none" stroke="#3d4d31" stroke-width="1.6">
    <path d="M9 42 H20 M24 39 H35 M39 44 H51 M55 38 H67 M71 42 H83 M87 40 H99 M103 44 H115 M119 41 H128"/>
  </g>
  <!-- Rattan lashings -->
  <g fill="none" stroke="#b9935a" stroke-width="2.1">
    <path d="M11 27 L19 35 M19 27 L11 35 M41 27 L49 35 M49 27 L41 35 M73 27 L81 35 M81 27 L73 35 M105 27 L113 35 M113 27 L105 35"/>
    <path d="M26 49 L34 57 M34 49 L26 57 M57 49 L65 57 M65 49 L57 57 M89 49 L97 57 M97 49 L89 57"/>
  </g>
  <!-- Small bamboo leaf shoots -->
  <g fill="#4f7c4c" stroke="#293d2c" stroke-width="1.2">
    <path d="M21 67 Q25 58 29 65 Q33 58 36 67 Z"/>
    <path d="M88 67 Q93 58 97 65 Q102 59 105 67 Z"/>
  </g>
</svg>""",
    )

    # Bamboo palisade vertical/curved run (66x136)
    write_svg(
        S2_ENV / "pagar_bambu_tegak.svg",
        """<svg xmlns="http://www.w3.org/2000/svg" width="66" height="136" viewBox="0 0 66 136" stroke-linejoin="round" stroke-linecap="round">
  <ellipse cx="34" cy="126" rx="22" ry="7" fill="#25362c" opacity="0.30"/>
  <g stroke="#313829" stroke-width="1.8">
    <path d="M15 62 V14 L22 6 L29 14 V62 Z" fill="#688450"/>
    <path d="M29 74 V22 L36 14 L43 22 V74 Z" fill="#819b60"/>
    <path d="M21 98 V46 L28 38 L35 46 V98 Z" fill="#5e7949"/>
    <path d="M33 114 V60 L40 52 L47 60 V114 Z" fill="#89a366"/>
    <path d="M24 128 V78 L31 70 L38 78 V128 Z" fill="#6f8b55"/>
  </g>
  <g fill="none" stroke="#c3d494" stroke-width="1.4" opacity="0.72">
    <path d="M18 17 V58 M32 25 V70 M24 49 V94 M36 63 V110 M27 81 V124"/>
  </g>
  <g fill="none" stroke="#b9935a" stroke-width="2.2">
    <path d="M15 36 L44 44 M19 66 L48 76 M22 96 L46 104"/>
  </g>
</svg>""",
    )

    # Bamboo Posko Gate (276x162, matching gerbang_desa.svg dimensions)
    write_svg(
        S2_ENV / "gerbang_bambu.svg",
        """<svg xmlns="http://www.w3.org/2000/svg" width="276" height="162" viewBox="0 0 276 162" stroke-linejoin="round" stroke-linecap="round">
  <ellipse cx="48" cy="144" rx="40" ry="11" fill="#25362c" opacity="0.32"/>
  <ellipse cx="228" cy="144" rx="40" ry="11" fill="#25362c" opacity="0.32"/>
  <!-- Flanking bamboo stakes -->
  <g stroke="#313829" stroke-width="1.8">
    <path d="M6 138 V84 L13 75 L20 84 V138 Z" fill="#688450"/>
    <path d="M21 140 V82 L28 73 L35 82 V140 Z" fill="#819b60"/>
    <path d="M241 140 V82 L248 73 L255 82 V140 Z" fill="#819b60"/>
    <path d="M256 138 V84 L263 75 L270 84 V138 Z" fill="#688450"/>
    <rect x="4" y="100" width="38" height="7" rx="1.5" fill="#5e7949"/>
    <rect x="4" y="121" width="38" height="7" rx="1.5" fill="#4f693e"/>
    <rect x="234" y="100" width="38" height="7" rx="1.5" fill="#5e7949"/>
    <rect x="234" y="121" width="38" height="7" rx="1.5" fill="#4f693e"/>
  </g>
  <!-- Mossy river-stone plinths -->
  <g stroke="#3c3f37" stroke-width="2">
    <path d="M35 144 L38 118 H72 L75 144 Z" fill="#6e7668"/>
    <path d="M37 118 L41 112 H69 L72 118 Z" fill="#929a89"/>
    <path d="M201 144 L204 118 H238 L241 144 Z" fill="#6e7668"/>
    <path d="M204 118 L207 112 H235 L238 118 Z" fill="#929a89"/>
  </g>
  <!-- Bundled thick bamboo pillars -->
  <g stroke="#313829" stroke-width="2.1">
    <path d="M43 122 V42 H55 V122 Z" fill="#7f9b5e"/>
    <path d="M55 122 V42 H67 V122 Z" fill="#5b7547"/>
    <path d="M209 122 V42 H221 V122 Z" fill="#7f9b5e"/>
    <path d="M221 122 V42 H233 V122 Z" fill="#5b7547"/>
    <path d="M67 66 L93 48 L93 58 L67 76 Z" fill="#6f8a52"/>
    <path d="M209 66 L183 48 L183 58 L209 76 Z" fill="#6f8a52"/>
  </g>
  <!-- Bamboo joint rings & rattan ties -->
  <g fill="none" stroke="#c3d494" stroke-width="1.8" opacity="0.72">
    <path d="M47 46 V118 M213 46 V118"/>
  </g>
  <g fill="none" stroke="#c89e5a" stroke-width="2.6">
    <path d="M42 64 H68 M42 94 H68 M208 64 H234 M208 94 H234"/>
  </g>
  <!-- Crossbeam lintel -->
  <path d="M26 38 H250 V54 H26 Z" fill="#7b9459" stroke="#313829" stroke-width="2.1"/>
  <!-- Palm-fiber & bamboo thatch arch roof -->
  <path d="M16 42 L48 11 H228 L260 42 Q138 49 16 42 Z" fill="#7a6d49" stroke="#353127" stroke-width="2.2"/>
  <path d="M46 11 H230 L236 18 H40 Z" fill="#a89968" stroke="#3c372b" stroke-width="1.8"/>
  <g fill="none" stroke="#534931" stroke-width="1.3" opacity="0.78">
    <path d="M56 19 L44 39 M74 19 L64 40 M92 19 L85 41 M110 19 L106 41 M128 19 L127 42 M146 19 L147 42 M164 19 L168 41 M182 19 L189 41 M200 19 L210 40 M218 19 L230 39"/>
  </g>
  <!-- Hanging woven janur/amulet crest -->
  <path d="M126 36 H150 L154 47 L138 54 L122 47 Z" fill="#cfb060" stroke="#3f3425" stroke-width="1.7"/>
  <path d="M138 54 V64 M133 52 L131 61 M143 52 L145 61" fill="none" stroke="#85a264" stroke-width="1.8"/>
</svg>""",
    )

    # Tenda Pengungsi (240x208, 3/4 top-down woven-bamboo & canvas refugee shelter)
    write_svg(
        S2_ENV / "tenda_pengungsi.svg",
        """<svg xmlns="http://www.w3.org/2000/svg" width="240" height="208" viewBox="0 0 240 208" stroke-linejoin="round" stroke-linecap="round">
  <!-- Ground contact shadow -->
  <ellipse cx="122" cy="182" rx="98" ry="20" fill="#233329" opacity="0.34"/>
  <!-- Raised bamboo sleeping deck -->
  <path d="M36 168 L52 152 H190 L206 168 L194 184 H48 Z" fill="#8b734f" stroke="#352c24" stroke-width="2"/>
  <path d="M48 168 H194 M56 176 H186" fill="none" stroke="#68543a" stroke-width="1.5"/>
  <!-- Interior dim opening & rolled reed mat -->
  <path d="M54 114 H186 V170 H54 Z" fill="#44382c" stroke="#312c28" stroke-width="2"/>
  <path d="M62 158 H116 L112 169 H58 Z" fill="#c7b082" stroke="#4c3d2d" stroke-width="1.5"/>
  <!-- Side woven bamboo wall panels -->
  <path d="M44 106 L58 106 V170 L44 166 Z" fill="#9a8358" stroke="#352c24" stroke-width="1.8"/>
  <path d="M182 106 L196 106 V166 L182 170 Z" fill="#776342" stroke="#352c24" stroke-width="1.8"/>
  <!-- Bamboo support poles -->
  <g stroke="#313829" stroke-width="2">
    <rect x="46" y="102" width="9" height="72" rx="2" fill="#789258"/>
    <rect x="185" y="102" width="9" height="72" rx="2" fill="#5c7445"/>
    <rect x="115" y="102" width="8" height="68" rx="2" fill="#6b844e"/>
  </g>
  <!-- Warm cloth awning & pitched canvas-thatch roof (1.5x wall height per PANDUAN_GAYA) -->
  <path d="M18 118 L52 38 H188 L222 118 Q120 128 18 118 Z" fill="#b89d6d" stroke="#383026" stroke-width="2.4"/>
  <!-- Right-side cool shade plane -->
  <path d="M148 38 H188 L222 118 Q182 123 144 122 Z" fill="#8f7852" opacity="0.58"/>
  <!-- Warm canvas top-left highlight & bamboo ridge pole -->
  <path d="M52 38 H188 L194 48 H46 Z" fill="#d9c393" stroke="#473c2d" stroke-width="2"/>
  <path d="M42 36 H198" fill="none" stroke="#6f8952" stroke-width="5.5"/>
  <path d="M42 36 H198" fill="none" stroke="#313829" stroke-width="1.8"/>
  <!-- Stitched cloth panels & rope guylines -->
  <g fill="none" stroke="#6d583c" stroke-width="1.5" opacity="0.72">
    <path d="M78 48 L60 119 M118 48 L118 122 M158 48 L176 119"/>
    <path d="M36 86 Q120 92 204 86"/>
  </g>
  <!-- Terracotta cloth trim along front eaves -->
  <path d="M22 115 Q120 124 218 115 L215 123 Q120 132 25 123 Z" fill="#a8553f" stroke="#382924" stroke-width="1.6"/>
  <!-- Small clay water jug & herb basket beside entrance -->
  <ellipse cx="164" cy="168" rx="11" ry="9" fill="#9c6144" stroke="#382924" stroke-width="1.7"/>
  <ellipse cx="164" cy="160" rx="6" ry="3" fill="#ba7b57" stroke="#382924" stroke-width="1.4"/>
  <!-- Warm lantern hanging from front pole -->
  <circle cx="52" cy="128" r="14" fill="#f3c46b" opacity="0.28"/>
  <rect x="47" y="122" width="9" height="12" rx="3" fill="#f5cf73" stroke="#4a3824" stroke-width="1.5"/>
</svg>""",
    )

    # Pendapa Sendang (254x224, open-sided timber pavilion with tiered Javanese roof)
    write_svg(
        S2_ENV / "pendapa_sendang.svg",
        """<svg xmlns="http://www.w3.org/2000/svg" width="254" height="224" viewBox="0 0 254 224" stroke-linejoin="round" stroke-linecap="round">
  <ellipse cx="127" cy="198" rx="108" ry="22" fill="#21342c" opacity="0.34"/>
  <!-- Carved mossy river-stone foundation platform -->
  <path d="M28 176 L46 154 H208 L226 176 L214 198 H40 Z" fill="#7c8071" stroke="#36352f" stroke-width="2.2"/>
  <path d="M36 176 H218 L210 186 H44 Z" fill="#9da18f" stroke="#4a4a40" stroke-width="1.5"/>
  <!-- Open timber pillars (soko guru) -->
  <g stroke="#352a22" stroke-width="2">
    <rect x="52" y="114" width="12" height="66" fill="#855e3d"/>
    <rect x="190" y="114" width="12" height="66" fill="#6b4b31"/>
    <rect x="92" y="122" width="10" height="54" fill="#745235"/>
    <rect x="152" y="122" width="10" height="54" fill="#62442c"/>
  </g>
  <!-- Wooden railing & sitting bench -->
  <path d="M64 156 H190 V165 H64 Z" fill="#9c734c" stroke="#352a22" stroke-width="1.7"/>
  <!-- Lower skirt roof (limasan pendapa) -->
  <path d="M12 128 L46 68 H208 L242 128 Q127 138 12 128 Z" fill="#916843" stroke="#352a22" stroke-width="2.4"/>
  <path d="M158 68 H208 L242 128 Q198 134 156 133 Z" fill="#6f4d32" opacity="0.52"/>
  <!-- Upper crown roof (joglo peak) -->
  <path d="M52 72 L94 20 H160 L202 72 Q127 79 52 72 Z" fill="#ab7e51" stroke="#352a22" stroke-width="2.3"/>
  <path d="M92 20 H162 L168 28 H86 Z" fill="#d4ab73" stroke="#4a3829" stroke-width="1.8"/>
  <!-- Thatch rib lines -->
  <g fill="none" stroke="#62432c" stroke-width="1.3" opacity="0.72">
    <path d="M74 74 L42 127 M100 76 L82 130 M127 77 L127 132 M154 76 L172 130 M180 74 L212 127"/>
    <path d="M104 28 L76 72 M127 28 L127 74 M150 28 L178 72"/>
  </g>
  <!-- Center bronze roof finial -->
  <path d="M122 20 L127 8 L132 20 Z" fill="#cfa355" stroke="#453324" stroke-width="1.6"/>
  <!-- Lantern glow on front left pillar -->
  <circle cx="58" cy="136" r="15" fill="#f5c96e" opacity="0.30"/>
  <rect x="53" y="130" width="10" height="12" rx="3" fill="#f7d37a" stroke="#473422" stroke-width="1.5"/>
</svg>""",
    )

    # Meja Alkimia Posko (156x116)
    write_svg(
        S2_ENV / "meja_alkimia.svg",
        """<svg xmlns="http://www.w3.org/2000/svg" width="156" height="116" viewBox="0 0 156 116" stroke-linejoin="round" stroke-linecap="round">
  <ellipse cx="78" cy="96" rx="68" ry="15" fill="#233228" opacity="0.34"/>
  <!-- Table legs -->
  <g stroke="#36281f" stroke-width="2">
    <rect x="20" y="64" width="11" height="32" rx="2" fill="#6a4930"/>
    <rect x="125" y="64" width="11" height="32" rx="2" fill="#583c27"/>
    <rect x="24" y="78" width="108" height="7" fill="#5e402a"/>
  </g>
  <!-- Sturdy teak tabletop -->
  <path d="M12 42 L22 30 H134 L144 42 V72 H12 Z" fill="#8f6642" stroke="#36281f" stroke-width="2.2"/>
  <path d="M14 42 H142 L134 31 H22 Z" fill="#b38859" stroke="#36281f" stroke-width="1.8"/>
  <path d="M16 54 H140 M16 64 H140" fill="none" stroke="#66472f" stroke-width="1.4" opacity="0.7"/>
  <!-- Stone Mortar (Lumpang) & Golden Pestle (Alu) on left -->
  <ellipse cx="48" cy="48" rx="18" ry="10" fill="#666a69" stroke="#2f3130" stroke-width="1.9"/>
  <path d="M31 46 L36 62 Q48 68 60 62 L65 46 Z" fill="#585d5d" stroke="#2f3130" stroke-width="1.9"/>
  <ellipse cx="48" cy="46" rx="13" ry="6" fill="#3c4242" stroke="#2f3130" stroke-width="1.4"/>
  <path d="M46 47 L58 24 L65 28 L52 50 Z" fill="#d4a446" stroke="#473420" stroke-width="1.7"/>
  <!-- Glowing herbal bowl in center -->
  <path d="M72 48 Q84 62 96 48 Z" fill="#9a5c3d" stroke="#3c281e" stroke-width="1.7"/>
  <ellipse cx="84" cy="47" rx="12" ry="5" fill="#4e8f55" stroke="#29482e" stroke-width="1.5"/>
  <path d="M78 46 Q84 36 90 46" fill="#77b86f" stroke="#29482e" stroke-width="1.3"/>
  <!-- Rolled Lontar Usada scroll & warm candle on right -->
  <rect x="103" y="42" width="26" height="12" rx="3" fill="#e6d3a3" stroke="#4a3a26" stroke-width="1.6"/>
  <path d="M108 45 H124 M108 49 H120" fill="none" stroke="#7c6343" stroke-width="1.2"/>
  <circle cx="122" cy="30" r="14" fill="#f7cb6a" opacity="0.34"/>
  <rect x="119" y="29" width="6" height="11" rx="1.5" fill="#f2e4c2" stroke="#4a3a26" stroke-width="1.3"/>
  <path d="M122 21 Q126 26 122 29 Q118 26 122 21 Z" fill="#ffe17d" stroke="#c97b28" stroke-width="1"/>
</svg>""",
    )

    # Mossy Sendang carved rock & water lilies
    write_svg(
        S2_ENV / "batu_sendang.svg",
        """<svg xmlns="http://www.w3.org/2000/svg" width="116" height="84" viewBox="0 0 116 84" stroke-linejoin="round" stroke-linecap="round">
  <ellipse cx="58" cy="72" rx="46" ry="10" fill="#1e322e" opacity="0.32"/>
  <path d="M14 68 L22 36 Q38 16 64 18 L92 34 L102 66 Q58 76 14 68 Z" fill="#6d7669" stroke="#31332e" stroke-width="2.2"/>
  <path d="M22 36 Q38 16 64 18 L74 34 Q48 40 24 44 Z" fill="#929c8b" stroke="none"/>
  <path d="M68 20 L92 34 L102 66 L76 70 Z" fill="#50584f" opacity="0.6"/>
  <!-- Mossy patches -->
  <path d="M28 32 Q42 22 58 28 Q50 38 30 38 Z" fill="#527b50" stroke="#2d432f" stroke-width="1.3"/>
  <path d="M68 54 Q82 48 94 58 Q84 66 66 64 Z" fill="#4a704a" stroke="#2d432f" stroke-width="1.3"/>
  <!-- Subtle ancient Javanese swirl carving -->
  <path d="M44 50 Q54 42 62 50 Q58 58 48 56" fill="none" stroke="#42473f" stroke-width="1.8"/>
</svg>""",
    )

    write_svg(
        S2_ENV / "teratai.svg",
        """<svg xmlns="http://www.w3.org/2000/svg" width="76" height="54" viewBox="0 0 76 54" stroke-linejoin="round" stroke-linecap="round">
  <!-- Lily pads -->
  <path d="M26 32 m-18 0 a18 12 0 1 0 34 -4 l-16 4 Z" fill="#3c7a57" stroke="#224536" stroke-width="1.7"/>
  <path d="M54 24 m-14 0 a14 9 0 1 0 26 3 l-12 -3 Z" fill="#4f8f62" stroke="#224536" stroke-width="1.6"/>
  <path d="M16 32 L26 32 M22 25 L26 32 M54 24 L46 21" fill="none" stroke="#8ec28d" stroke-width="1.1"/>
  <!-- Pale pink-cream lotus bloom -->
  <g transform="translate(38 24)">
    <path d="M0 4 Q-12 2 -11 -6 Q-5 -4 0 0 Q5 -4 11 -6 Q12 2 0 4 Z" fill="#e8c3c0" stroke="#5b3d42" stroke-width="1.4"/>
    <path d="M0 3 Q-7 -2 -5 -11 Q0 -7 0 -13 Q0 -7 5 -11 Q7 -2 0 3 Z" fill="#f7e5dc" stroke="#5b3d42" stroke-width="1.4"/>
    <circle cx="0" cy="-2" r="2.6" fill="#e8bd54"/>
  </g>
</svg>""",
    )

    # Stage 2 canopy light + damp-bamboo-to-northeast-teluh-mist shader
    (S2_ENV / "naungan_s2.gdshader").write_text(
        """shader_type canvas_item;

varying vec2 world;
void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0., 1.)).xy;
}
float hash_cell(vec2 cell) {
	vec3 q = fract(cell.xyx * vec3(.1031,.1030,.0973));
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float lattice(vec2 p) {
	vec2 cell = floor(p);
	vec2 t = smoothstep(vec2(0.), vec2(1.), fract(p));
	vec4 n = vec4(hash_cell(cell), hash_cell(cell+vec2(1.,0.)), hash_cell(cell+vec2(0.,1.)), hash_cell(cell+vec2(1.)));
	return mix(mix(n.x,n.y,t.x),mix(n.z,n.w,t.x),t.y);
}
void fragment() {
	vec2 p = vec2(world.x + world.y * .46, world.y - world.x * .34);
	float broad = lattice(p / vec2(270.,175.));
	float canopy = broad * .68 + .24*lattice(p / 68.) + .08*lattice(p / 22.);
	float sun = smoothstep(.30,.74,canopy);
	// Warm damp posko south (y > 2480) -> cool deep bamboo north (y < 2480)
	float is_south = smoothstep(2410., 2560., world.y);
	vec3 shadow = mix(vec3(.46,.58,.66), vec3(.72,.70,.64), is_south);
	vec3 lit = mix(vec3(1.10,1.14,1.02), vec3(1.20,1.17,1.02), is_south);
	vec3 col = COLOR.rgb * mix(shadow, lit, sun);
	// Subtle teluh violet mist creeping into Northeast Sendang Berkabut
	float ne_mist = (1.0 - smoothstep(1450., 2100., world.y)) * smoothstep(1620., 2380., world.x);
	col = mix(col, col * vec3(.86, .76, 1.06) + vec3(.06, .02, .10), ne_mist * 0.55);
	COLOR.rgb = col;
}
""",
        encoding="utf-8",
    )


# ---------------------------------------------------------------------------
# 3. STAGE 2 ENTITIES: 5 REFUGEES + PENJAGA RIMBUN + MURID TELUH + PROJECTILE
# ---------------------------------------------------------------------------
def make_refugee_svg(
    kain_a: str,
    kain_b: str,
    baju: str,
    baju_sh: str,
    skin_sick: str,
    skin_ok: str,
    hair_svg: str,
    sick: bool,
) -> str:
    skin = skin_sick if sick else skin_ok
    if sick:
        badan = (
            f'<path d="M30 33q5 4 12 2l9 4 1 12q-11 7 -27 1l-3 -10Z" fill="{baju}" stroke="#332d29" stroke-width="1.8"/>'
            f'<path d="M42 35l8 1 2 14 -8 4 -7 -1Z" fill="{baju_sh}" stroke="none"/>'
        )
        tangan = (
            f'<path d="M23 39l6 3 3 5 10 2 -1 5 -13 -1 -8 -7Z" fill="{skin}" stroke="#332d29" stroke-width="1.8"/>'
            f'<path d="M50 40l4 1 -1 7 -7 5 -6 0 -1 -5 9 -5Z" fill="{skin}" stroke="#332d29" stroke-width="1.8"/>'
        )
        head_tx = "translate(-4 7)"
        mouth = '<path d="M41 30q3 -3 7 0" fill="none" stroke="#764d3f" stroke-width="1.5"/>'
        teluh = '<path d="M8 34q10 -4 10 -10q-8 0 -9 -8q7 7 13 6 2 8 -14 12Z" fill="#9c89ad" opacity="0.82"/><path d="M55 42q13 -3 13 -9m-3 14q10 -2 11 -8" fill="none" stroke="#8d78a0" stroke-width="1.8"/>'
    else:
        badan = (
            f'<path d="M27 31l9 -4 10 -1 11 7 -4 15q-12 8 -29 1l-1 -13Z" fill="{baju}" stroke="#332d29" stroke-width="1.8"/>'
            f'<path d="M42 29l8 1 2 14 -8 4 -7 -1Z" fill="{baju_sh}" stroke="none"/>'
        )
        tangan = (
            f'<path d="M23 35l6 4 -5 10 -1 8 -6 -1 1 -9Z" fill="{skin}" stroke="#332d29" stroke-width="1.8"/>'
            f'<path d="M54 33l5 4 2 -7 5 0 1 5 -5 12 -7 -4 -4 -5Z" fill="{skin}" stroke="#332d29" stroke-width="1.8"/>'
        )
        head_tx = "translate(0 0)"
        mouth = '<path d="M41 29q4 4 8 -1" fill="none" stroke="#764d3f" stroke-width="1.5"/>'
        teluh = ""

    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="80" height="80" viewBox="0 0 80 80" stroke-linejoin="round" stroke-linecap="round">
<g id="kaki">
  <path d="M27 57l8 0 -1 8 3 4q-6 3 -13 0l2 -4Z" fill="{skin}" stroke="#332d29" stroke-width="1.8"/>
  <path d="M43 56l7 0 0 9 5 3q-5 4 -13 1Z" fill="{skin}" stroke="#332d29" stroke-width="1.8"/>
</g>
<g id="kain">
  <path d="M26 47q10 3 22 -2l7 16 -13 4 -20 -3Z" fill="{kain_a}" stroke="#332d29" stroke-width="1.8"/>
  <path d="M38 47l8 0 5 15 -11 3 -4 -2Z" fill="{kain_b}" stroke="#332d29" stroke-width="1.8"/>
  <path d="M25 53l13 8m-13 -4 8 5m8 -11 10 8M23 61l18 3 13 -3" fill="none" stroke="#9b835d" stroke-width="1.3"/>
</g>
<g id="badan">
  {badan}
  <path d="M24 47q14 5 29 -2l1 6q-15 7 -30 2Z" fill="#6f5a47" stroke="#332d29" stroke-width="1.8"/>
</g>
<g id="tangan">{tangan}</g>
<g transform="{head_tx}">
  <g id="wajah">
    <path d="M25 19q-1 -13 12 -14q14 -3 18 11l-1 6 3 4 -5 2q-1 7 -10 9 -9 -1 -14 -10 -6 0 -3 -8Z" fill="{skin}" stroke="#332d29" stroke-width="1.8"/>
    <path d="M28 23l5 4 2 5 -5 0Z" fill="#a87860" stroke="none"/>
    <path d="M38 21l5 -1m6 0 4 1" fill="none" stroke="#533d2e" stroke-width="1.7"/>
    {mouth}
  </g>
  <g id="rambut">{hair_svg}</g>
</g>
<g id="isyarat-teluh">{teluh}</g>
</svg>"""


def build_stage02_entity_svgs() -> None:
    refugees = {
        "taruna": (
            "#a89872", "#675743", "#7d6b52", "#5d4f3d", "#c19270", "#d4a17b",
            '<path d="M24 22q-4 -10 2 -16l12 -5 15 4 3 10 -6 0 -9 -4 -14 9Z" fill="#5e5552" stroke="#332d29" stroke-width="1.8"/><path d="M26 12q14 -7 28 -2l1 5q-14 -4 -29 2Z" fill="#7c6042" stroke="#332d29" stroke-width="1.5"/>',
        ),
        "sekar": (
            "#c2a278", "#5b705a", "#6e8869", "#52694f", "#c99a78", "#dca882",
            '<path d="M24 24q-5 -7 -2 -15q-6 -8 2 -11q9 -2 12 5q12 -4 19 8l1 5 -11 -1 -10 -4 -7 14Z" fill="#3c3133" stroke="#332d29" stroke-width="1.8"/><circle cx="24" cy="9" r="3.2" fill="#e5c678" stroke="#4c3a25" stroke-width="1.2"/>',
        ),
        "darma": (
            "#9b7c5b", "#59483c", "#b59568", "#8e714c", "#bf8d6a", "#d29d75",
            '<path d="M25 23q-4 -10 1 -16l11 -6 15 4 4 11 -6 0 -9 -4 -14 9Z" fill="#3d3234" stroke="#332d29" stroke-width="1.8"/><path d="M38 26q5 -2 12 -1l-1 3 -7 -1 -4 1Z" fill="#4c3b34"/>',
        ),
        "ranti": (
            "#c9b790", "#8e5144", "#a86252", "#7d453a", "#c49473", "#d6a47e",
            '<path d="M23 23q-4 -8 -1 -15q-5 -6 3 -9q8 -2 12 4q12 -3 18 8l1 5 -10 -1 -11 -4 -8 13Z" fill="#584e50" stroke="#332d29" stroke-width="1.8"/>',
        ),
        "jaya": (
            "#6b7b59", "#465740", "#5d6f52", "#43523c", "#be8f6c", "#d29f78",
            '<path d="M24 22q-4 -10 2 -16l12 -5 15 4 3 10 -6 0 -9 -4 -14 9Z" fill="#3a3234" stroke="#332d29" stroke-width="1.8"/><path d="M25 12q14 -6 29 -1l1 5q-14 -4 -30 2Z" fill="#4f7c54" stroke="#2c3e2e" stroke-width="1.5"/>',
        ),
    }
    for name, cfg in refugees.items():
        write_svg(S2_ENT / f"{name}_sakit.svg", make_refugee_svg(*cfg, sick=True))
        write_svg(S2_ENT / f"{name}_pulih.svg", make_refugee_svg(*cfg, sick=False))

    # Penjaga Rimbun (3 poses: patroli, angkat [windup], ayun [cooldown/swing]) — 112x112
    for pose, arm_l, arm_r, glow, eye in [
        (
            "patroli",
            "M28 52 L10 64 L16 74 L33 66 Z",
            "M84 52 L102 64 L96 74 L79 66 Z",
            "#7a4594",
            "#f5a847",
        ),
        (
            "angkat",
            "M30 48 L8 22 L18 14 L38 38 Z",
            "M82 48 L104 22 L94 14 L74 38 Z",
            "#c94fe0",
            "#ff6242",
        ),
        (
            "ayun",
            "M28 54 L6 72 L18 84 L38 68 Z",
            "M84 54 L106 42 L100 58 L80 68 Z",
            "#b247c2",
            "#ff9944",
        ),
    ]:
        write_svg(
            S2_ENT / f"rimbun_{pose}.svg",
            f"""<svg xmlns="http://www.w3.org/2000/svg" width="112" height="112" viewBox="0 0 112 112" stroke-linejoin="round" stroke-linecap="round">
  <ellipse cx="56" cy="98" rx="34" ry="10" fill="#1b2621" opacity="0.38"/>
  <!-- Root legs -->
  <g fill="#5b4331" stroke="#2f2620" stroke-width="2.2">
    <path d="M36 80 L28 98 L44 98 L48 84 Z"/>
    <path d="M76 80 L84 98 L68 98 L64 84 Z"/>
  </g>
  <!-- Branch arms -->
  <g fill="#694d38" stroke="#2f2620" stroke-width="2.3">
    <path d="{arm_l}"/>
    <path d="{arm_r}"/>
  </g>
  <!-- Gnarled woody trunk torso -->
  <path d="M34 38 Q56 18 78 38 L86 74 Q56 90 26 74 Z" fill="#594736" stroke="#2f2620" stroke-width="2.5"/>
  <path d="M58 28 L78 38 L86 74 L60 84 Z" fill="#433529" opacity="0.65"/>
  <!-- Mossy bamboo-leaf shoulder crown -->
  <path d="M26 38 Q36 16 56 20 Q76 16 86 38 Q70 46 56 42 Q42 46 26 38 Z" fill="#466b46" stroke="#273a2a" stroke-width="2.1"/>
  <path d="M34 30 Q46 22 58 26 Q50 35 34 34 Z" fill="#6b8f59"/>
  <!-- Glowing Teluh curse vein core -->
  <path d="M48 48 L56 42 L64 48 L60 72 L56 78 L52 72 Z" fill="{glow}" stroke="#3b1d4a" stroke-width="1.7"/>
  <!-- Glowing eyes -->
  <ellipse cx="47" cy="48" rx="4.2" ry="3.2" fill="{eye}" stroke="#2f2620" stroke-width="1.3"/>
  <ellipse cx="65" cy="48" rx="4.2" ry="3.2" fill="{eye}" stroke="#2f2620" stroke-width="1.3"/>
  <!-- Bark grain highlights -->
  <path d="M38 56 V72 M72 56 V70 M44 64 L40 76" fill="none" stroke="#8a7055" stroke-width="1.5" opacity="0.72"/>
</svg>""",
        )

    # Murid Teluh Awal (2 poses: patroli, rapal [casting]) — 92x92
    for pose, staff, orb in [
        (
            "patroli",
            '<path d="M70 24 L66 78" fill="none" stroke="#5c4230" stroke-width="4.2"/><path d="M70 24 L66 78" fill="none" stroke="#2f2620" stroke-width="1.4"/><circle cx="70" cy="21" r="6" fill="#8b4db8" stroke="#361c47" stroke-width="1.8"/>',
            "",
        ),
        (
            "rapal",
            '<path d="M74 14 L64 74" fill="none" stroke="#5c4230" stroke-width="4.2"/><circle cx="74" cy="13" r="8" fill="#c96ef5" stroke="#361c47" stroke-width="1.8"/>',
            '<circle cx="46" cy="44" r="14" fill="#c768f5" opacity="0.34"/><circle cx="46" cy="44" r="7.5" fill="#e6a8ff" stroke="#5b2878" stroke-width="1.8"/>',
        ),
    ]:
        write_svg(
            S2_ENT / f"murid_{pose}.svg",
            f"""<svg xmlns="http://www.w3.org/2000/svg" width="92" height="92" viewBox="0 0 92 92" stroke-linejoin="round" stroke-linecap="round">
  <ellipse cx="46" cy="80" rx="22" ry="7" fill="#1d1828" opacity="0.36"/>
  {staff}
  <!-- Flowing dark violet-indigo robe -->
  <path d="M30 40 L62 40 L69 76 Q46 84 23 76 Z" fill="#463357" stroke="#2b2330" stroke-width="2.1"/>
  <path d="M48 40 L62 40 L69 76 L50 80 Z" fill="#322440" opacity="0.65"/>
  <!-- Deep crimson-terracotta sash & Javanese teluh trim -->
  <path d="M29 52 Q46 57 63 52 L65 59 Q46 64 27 59 Z" fill="#8f3d44" stroke="#2b2330" stroke-width="1.7"/>
  <path d="M41 58 L46 76 L51 58 Z" fill="#a84e52" stroke="#2b2330" stroke-width="1.5"/>
  <!-- Sleeves / hands -->
  <path d="M30 42 L18 54 L26 60 L35 50 Z" fill="#463357" stroke="#2b2330" stroke-width="1.9"/>
  <path d="M62 42 L74 52 L66 59 L57 49 Z" fill="#392848" stroke="#2b2330" stroke-width="1.9"/>
  <!-- Hood & shadowed face -->
  <path d="M28 38 Q26 14 46 12 Q66 14 64 38 Q46 44 28 38 Z" fill="#3b294a" stroke="#2b2330" stroke-width="2.1"/>
  <ellipse cx="46" cy="30" rx="11" ry="9" fill="#231a2b"/>
  <!-- Glowing purple eyes -->
  <ellipse cx="41.5" cy="30" rx="2.5" ry="1.8" fill="#e58cff"/>
  <ellipse cx="50.5" cy="30" rx="2.5" ry="1.8" fill="#e58cff"/>
  {orb}
</svg>""",
        )

    # EnemyProjectile purple teluh orb (44x44)
    write_svg(
        S2_ENT / "proyektil_kabut.svg",
        """<svg xmlns="http://www.w3.org/2000/svg" width="44" height="44" viewBox="0 0 44 44" stroke-linejoin="round" stroke-linecap="round">
  <circle cx="22" cy="22" r="18" fill="#7d36a8" opacity="0.32"/>
  <path d="M22 6 Q34 9 36 22 Q34 35 22 38 Q10 35 8 22 Q10 9 22 6 Z" fill="#9a46cc" stroke="#361a47" stroke-width="2"/>
  <circle cx="20" cy="20" r="8" fill="#e3a4ff" opacity="0.86"/>
  <circle cx="18" cy="18" r="3.5" fill="#fff5ff"/>
</svg>""",
    )


# ---------------------------------------------------------------------------
# 4. 20 NEW NUSANTARA HERB SVG PAIRS (76x76 matching kunyit_siap/dipanen)
# ---------------------------------------------------------------------------
def make_herb_pair(herb_id: str, leaf_a: str, leaf_b: str, foliage_kind: str, harvest_svg: str) -> tuple[str, str]:
    tapak = '<ellipse cx="38" cy="65" rx="26" ry="6.5" fill="#504837" stroke="#393a30" stroke-width="1.35"/><path d="M15 63q9 -3 14 0m15 4 13 -3" fill="none" stroke="#958365" stroke-width="1.2"/>'

    if foliage_kind == "broad":
        tanaman = (
            f'<path d="M36 60q2 -22 3 -34" fill="none" stroke="#85926a" stroke-width="2"/>'
            f'<g transform="translate(36 59) rotate(-48) scale(1.0)"><path d="M0 2Q-12 -3 -11 -15Q-10 -24 0 -28Q11 -22 11 -14Q10 -4 0 2Z" fill="{leaf_a}" stroke="#3e382e" stroke-width="1.8"/><path d="M0 0Q-1 -11 0 -23" fill="none" stroke="#ced09c" stroke-width="1.1"/></g>'
            f'<g transform="translate(36 59) rotate(-18) scale(1.32)"><path d="M0 2Q-12 -3 -11 -15Q-10 -24 0 -28Q11 -22 11 -14Q10 -4 0 2Z" fill="{leaf_b}" stroke="#3e382e" stroke-width="1.8"/><path d="M0 0Q-1 -11 0 -23" fill="none" stroke="#ced09c" stroke-width="1.1"/></g>'
            f'<g transform="translate(36 59) rotate(14) scale(1.12)"><path d="M0 2Q-12 -3 -11 -15Q-10 -24 0 -28Q11 -22 11 -14Q10 -4 0 2Z" fill="{leaf_a}" stroke="#3e382e" stroke-width="1.8"/><path d="M0 0Q-1 -11 0 -23" fill="none" stroke="#ced09c" stroke-width="1.1"/></g>'
            f'<g transform="translate(36 59) rotate(44) scale(0.92)"><path d="M0 2Q-12 -3 -11 -15Q-10 -24 0 -28Q11 -22 11 -14Q10 -4 0 2Z" fill="{leaf_b}" stroke="#3e382e" stroke-width="1.8"/></g>'
        )
    elif foliage_kind == "tall":
        tanaman = (
            f'<path d="M30 61 Q20 38 14 20 Q26 32 34 58 Z" fill="{leaf_a}" stroke="#3e382e" stroke-width="1.7"/>'
            f'<path d="M36 61 Q34 32 37 12 Q42 32 40 60 Z" fill="{leaf_b}" stroke="#3e382e" stroke-width="1.7"/>'
            f'<path d="M42 60 Q52 38 60 22 Q50 38 45 60 Z" fill="{leaf_a}" stroke="#3e382e" stroke-width="1.7"/>'
            f'<path d="M26 59 Q14 48 8 36 Q20 44 30 58 Z" fill="{leaf_b}" stroke="#3e382e" stroke-width="1.6"/>'
        )
    elif foliage_kind == "vine":
        tanaman = (
            f'<path d="M26 60 Q22 40 36 28 Q50 18 46 38 Q42 52 52 58" fill="none" stroke="#4f6b43" stroke-width="3.2"/>'
            f'<path d="M26 60 Q22 40 36 28 Q50 18 46 38 Q42 52 52 58" fill="none" stroke="#313829" stroke-width="1.2"/>'
            f'<ellipse cx="22" cy="42" rx="8" ry="5" transform="rotate(-28 22 42)" fill="{leaf_a}" stroke="#3e382e" stroke-width="1.5"/>'
            f'<ellipse cx="34" cy="24" rx="9" ry="5.5" transform="rotate(-10 34 24)" fill="{leaf_b}" stroke="#3e382e" stroke-width="1.5"/>'
            f'<ellipse cx="52" cy="30" rx="8" ry="5" transform="rotate(24 52 30)" fill="{leaf_a}" stroke="#3e382e" stroke-width="1.5"/>'
            f'<ellipse cx="48" cy="48" rx="7.5" ry="4.8" transform="rotate(15 48 48)" fill="{leaf_b}" stroke="#3e382e" stroke-width="1.5"/>'
        )
    elif foliage_kind == "shrub":
        tanaman = (
            f'<path d="M38 60 V28 M38 48 L24 38 M38 44 L52 35" fill="none" stroke="#5e4633" stroke-width="2.8"/>'
            f'<circle cx="24" cy="35" r="10" fill="{leaf_a}" stroke="#3e382e" stroke-width="1.7"/>'
            f'<circle cx="38" cy="24" r="12" fill="{leaf_b}" stroke="#3e382e" stroke-width="1.7"/>'
            f'<circle cx="52" cy="34" r="10" fill="{leaf_a}" stroke="#3e382e" stroke-width="1.7"/>'
            f'<circle cx="34" cy="37" r="9" fill="{leaf_b}" stroke="#3e382e" stroke-width="1.5"/>'
        )
    else:  # airy/feathery
        tanaman = (
            f'<path d="M38 60 L26 28 M38 60 L38 18 M38 60 L50 28" fill="none" stroke="#5b7a4a" stroke-width="2"/>'
            f'<g fill="{leaf_b}" stroke="#38472e" stroke-width="1.3">'
            f'<circle cx="24" cy="34" r="4.5"/><circle cx="30" cy="26" r="4.5"/><circle cx="38" cy="20" r="5"/>'
            f'<circle cx="46" cy="26" r="4.5"/><circle cx="52" cy="34" r="4.5"/><circle cx="32" cy="40" r="4.2"/><circle cx="44" cy="40" r="4.2"/>'
            f'</g>'
        )

    siap = f"""<svg xmlns="http://www.w3.org/2000/svg" width="76" height="76" viewBox="0 0 76 76" stroke-linejoin="round" stroke-linecap="round">
<g id="tapak">{tapak}</g>
<g id="tanaman">{tanaman}</g>
<g id="bagian-panen">{harvest_svg}</g>
</svg>"""

    dipanen = f"""<svg xmlns="http://www.w3.org/2000/svg" width="76" height="76" viewBox="0 0 76 76" stroke-linejoin="round" stroke-linecap="round">
<g id="tapak">{tapak}</g>
<g id="tanaman">
  <path d="M20 59q9 -6 15 -4q10 10 18 3l5 5q-26 7 -40 -1Z" fill="#6d6047" stroke="#3e382e" stroke-width="1.7"/>
  <path d="M24 60q6 -3 12 0m5 4 10 -3" fill="none" stroke="#b89b6e" stroke-width="1.5"/>
  <g transform="translate(34 58) rotate(-65) scale(0.32)">
    <path d="M0 2Q-13 -3 -12 -15Q-11 -25 0 -29Q12 -23 12 -14Q11 -4 0 2Z" fill="{leaf_a}" stroke="#3e382e" stroke-width="1.8"/>
  </g>
</g>
</svg>"""
    return siap, dipanen


def build_stage02_herb_svgs() -> None:
    specs = [
        # (id, leaf_a, leaf_b, kind, harvest_svg)
        (
            "temu_ireng", "#5a7c56", "#7a9866", "broad",
            '<path d="M36 53 Q46 44 58 50 Q62 59 50 63 Q38 63 36 53 Z" fill="#7c6d5a" stroke="#3a332b" stroke-width="1.7"/><ellipse cx="46" cy="56" rx="6" ry="4.5" fill="#4f6073" stroke="#2c323b" stroke-width="1.4"/><circle cx="46" cy="56" r="2.2" fill="#899fb5"/>',
        ),
        (
            "lempuyang", "#688c58", "#8ca868", "broad",
            '<ellipse cx="52" cy="34" rx="6" ry="10" fill="#c44d39" stroke="#452721" stroke-width="1.6"/><path d="M38 56 Q48 48 60 54 Q58 63 45 63 Z" fill="#d9873b" stroke="#4f3522" stroke-width="1.7"/>',
        ),
        (
            "kumis_kucing", "#4e7c5a", "#6e9e74", "tall",
            '<g stroke="#4b3d59" stroke-width="1.3"><circle cx="38" cy="20" r="6" fill="#f0ecf7"/><path d="M38 18 L52 8 M38 20 L56 16 M38 22 L54 24 M38 18 L24 9 M38 20 L20 17" fill="none" stroke="#e4d9f5" stroke-width="1.5"/></g>',
        ),
        (
            "daun_saga", "#558c59", "#7cb06f", "vine",
            '<g fill="#73b369" stroke="#304a2e" stroke-width="1.4"><ellipse cx="44" cy="53" rx="6" ry="3.5"/><ellipse cx="54" cy="51" rx="6" ry="3.5"/><ellipse cx="49" cy="58" rx="6" ry="3.5"/></g>',
        ),
        (
            "kayu_secang", "#537a4e", "#769a64", "shrub",
            '<path d="M36 56 L58 46 L61 52 L39 62 Z" fill="#a8352d" stroke="#421d1b" stroke-width="1.7"/><path d="M40 60 L60 56 L61 61 L41 65 Z" fill="#c95242" stroke="#421d1b" stroke-width="1.6"/>',
        ),
        (
            "cengkeh", "#4a754c", "#6c9460", "shrub",
            '<g stroke="#38231c" stroke-width="1.5"><path d="M44 58 L48 44" stroke="#6b3727" stroke-width="3.2"/><circle cx="48" cy="43" r="4" fill="#8c4832"/><path d="M54 60 L58 47" stroke="#6b3727" stroke-width="3.2"/><circle cx="58" cy="46" r="3.8" fill="#a1553b"/></g>',
        ),
        (
            "kapulaga", "#5c8856", "#83a668", "tall",
            '<g fill="#dfd9c3" stroke="#4a4537" stroke-width="1.5"><ellipse cx="44" cy="56" rx="5" ry="6.5"/><ellipse cx="54" cy="58" rx="5" ry="6.5"/><ellipse cx="49" cy="61" rx="5" ry="5.5"/></g>',
        ),
        (
            "lada_hitam", "#48754b", "#6b965d", "vine",
            '<g fill="#3a3d45" stroke="#222429" stroke-width="1.3"><circle cx="46" cy="48" r="3.4"/><circle cx="52" cy="51" r="3.4"/><circle cx="47" cy="55" r="3.4"/><circle cx="53" cy="58" r="3.4"/><circle cx="49" cy="61" r="3.4"/></g>',
        ),
        (
            "bangle", "#628652", "#88a562", "broad",
            '<path d="M37 54 Q48 44 61 51 Q62 61 48 64 Q36 62 37 54 Z" fill="#c28329" stroke="#47331e" stroke-width="1.8"/><ellipse cx="47" cy="56" rx="5.5" ry="4" fill="#e8ba4a" stroke="#6b4b22" stroke-width="1.3"/>',
        ),
        (
            "brotowali", "#3f7045", "#5e9158", "vine",
            '<path d="M34 58 Q46 46 60 54" fill="none" stroke="#4c7d42" stroke-width="7"/><path d="M34 58 Q46 46 60 54" fill="none" stroke="#284226" stroke-width="1.6"/><g fill="#88b56b" stroke="#2f472b" stroke-width="1"><circle cx="40" cy="54" r="2.2"/><circle cx="47" cy="50" r="2.3"/><circle cx="54" cy="52" r="2.2"/></g>',
        ),
        (
            "biji_pala", "#4f7c4f", "#739c62", "shrub",
            '<circle cx="50" cy="53" r="9.5" fill="#d9a64c" stroke="#4a341e" stroke-width="1.7"/><ellipse cx="50" cy="54" rx="5.5" ry="6.5" fill="#7d3b22" stroke="#361c14" stroke-width="1.4"/><path d="M46 50 Q50 56 54 50" fill="none" stroke="#d44234" stroke-width="2"/>',
        ),
        (
            "lengkuas", "#638a57", "#88a86a", "broad",
            '<path d="M36 55 Q46 45 59 50 Q62 59 50 63 Q38 63 36 55 Z" fill="#d99a79" stroke="#52372b" stroke-width="1.7"/><ellipse cx="45" cy="57" rx="5.5" ry="4" fill="#f2d6c2" stroke="#6e4b3c" stroke-width="1.3"/>',
        ),
        (
            "temu_kunci", "#68905c", "#8eb070", "broad",
            '<g fill="#dfb27c" stroke="#523b26" stroke-width="1.6"><ellipse cx="42" cy="56" rx="3.8" ry="8" transform="rotate(-22 42 56)"/><ellipse cx="49" cy="57" rx="3.8" ry="8.5"/><ellipse cx="56" cy="56" rx="3.8" ry="8" transform="rotate(20 56 56)"/></g>',
        ),
        (
            "daun_jambu_biji", "#4d7d4c", "#74a163", "shrub",
            '<circle cx="50" cy="54" r="8.5" fill="#8ec267" stroke="#364f2c" stroke-width="1.7"/><circle cx="47" cy="51" r="2.5" fill="#cde89e"/>',
        ),
        (
            "daun_salam", "#447346", "#689458", "shrub",
            '<g fill="#5b8c52" stroke="#2c4529" stroke-width="1.6"><ellipse cx="44" cy="54" rx="9" ry="5" transform="rotate(-26 44 54)"/><ellipse cx="54" cy="56" rx="9" ry="5" transform="rotate(18 54 56)"/></g>',
        ),
        (
            "daun_kelor", "#4d8553", "#77b06d", "airy",
            '<g fill="#6eb065" stroke="#2f4d2c" stroke-width="1.3"><circle cx="42" cy="54" r="4"/><circle cx="49" cy="51" r="4"/><circle cx="56" cy="54" r="4"/><circle cx="46" cy="59" r="4"/><circle cx="53" cy="59" r="4"/></g>',
        ),
        (
            "kayu_manis", "#567d4d", "#7a9e60", "shrub",
            '<path d="M36 58 L56 46 L60 52 L40 64 Z" fill="#9e532b" stroke="#422417" stroke-width="1.7"/><circle cx="58" cy="49" r="3.4" fill="#c77848" stroke="#422417" stroke-width="1.4"/>',
        ),
        (
            "adas_manis", "#5b8e5a", "#83b070", "airy",
            '<g fill="#e8c858" stroke="#594a22" stroke-width="1.3"><circle cx="38" cy="18" r="4"/><circle cx="31" cy="22" r="3.5"/><circle cx="45" cy="22" r="3.5"/><ellipse cx="49" cy="56" rx="7" ry="4.5" fill="#a8ba75"/></g>',
        ),
        (
            "ketumbar", "#588c58", "#80ad6e", "airy",
            '<g fill="#d9ae72" stroke="#544026" stroke-width="1.4"><circle cx="44" cy="56" r="4.2"/><circle cx="52" cy="54" r="4.2"/><circle cx="49" cy="60" r="4.2"/></g>',
        ),
        (
            "jeruk_nipis", "#467a48", "#6da15c", "shrub",
            '<circle cx="45" cy="55" r="7.5" fill="#6fb048" stroke="#2d4a25" stroke-width="1.7"/><circle cx="56" cy="57" r="7" fill="#c9e682" stroke="#365429" stroke-width="1.6"/><circle cx="56" cy="57" r="4.2" fill="#9bd160"/>',
        ),
    ]
    for hid, la, lb, kind, hsv in specs:
        siap, dipanen = make_herb_pair(hid, la, lb, kind, hsv)
        write_svg(HERB_DIR / f"{hid}_siap.svg", siap)
        write_svg(HERB_DIR / f"{hid}_dipanen.svg", dipanen)


def main() -> None:
    build_stage02_env_svgs()
    build_stage02_entity_svgs()
    build_stage02_herb_svgs()
    print(f"Stage 2 env SVGs: {len(list(S2_ENV.glob('*.svg')))}")
    print(f"Stage 2 entity SVGs: {len(list(S2_ENT.glob('*.svg')))}")
    print(f"Total Girah herbal SVGs: {len(list(HERB_DIR.glob('*.svg')))}")


if __name__ == "__main__":
    main()
