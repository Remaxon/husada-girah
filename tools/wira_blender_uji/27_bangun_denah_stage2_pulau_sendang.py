"""Membangun ulang scenes/stages/Stage02_HutanSendang.tscn untuk denah terkunci Pilihan 3:
'Pulau Sendang di Tengah Rimba' (3200x4220) — Posko Tengah Asimetris, Kolam Sendang Hulu di Tenggara,
3 Gerbang Terarah (Selatan, Barat, Utara-Timur), Hutan Perbatasan Selatan (Babi & Ular),
Labirin Hutan Bambu Barat (Penjaga Rimbun), Sendang Berkabut Utara-Timur (Murid Teluh),
serta Jalan Lingkar Utara & Jembatan Kayu Selatan.
"""
from pathlib import Path
import math

ROOT = Path(r"c:\Calon Arang")
OUT_TSCN = ROOT / "scenes" / "stages" / "Stage02_HutanSendang.tscn"

# 4 segmen pagar bambu yang mengitari Posko Tengah (disambung alami oleh Kolam Sendang Hulu di sisi Tenggara!)
FENCE_CHAINS = [
    # A. Barat-Laut (Gerbang Barat atas -> sudut barat laut -> Gerbang Utara kiri)
    [(960, 2290), (960, 2115), (1085, 1915), (1300, 1885), (1505, 1875)],
    # B. Timur-Laut (Gerbang Utara kanan -> sudut timur laut -> tepi utara Kolam Sendang Hulu)
    [(1735, 1875), (1960, 1895), (2155, 1945), (2265, 2145), (2290, 2365)],
    # C. Tenggara (tepi selatan Kolam Sendang Hulu -> Gerbang Selatan kanan)
    [(2195, 2835), (2025, 2915), (1845, 2935), (1675, 2940)],
    # D. Barat-Daya (Gerbang Selatan kiri -> sudut barat daya -> Gerbang Barat bawah)
    [(1445, 2940), (1245, 2925), (1065, 2875), (965, 2685), (960, 2510)],
]

# Aliran sungai berkesinambungan: Sendang Berkabut (2540,940) -> sisi timur -> Sendang Hulu (2415,2680) -> Selatan (menyambung Stage 1!)
# Diputus di Jembatan Kayu Selatan (2545, 3520) agar kolisi sungai terbuka rapi di jembatan!
STREAM_CHAINS = [
    # Hulu atas: Sendang Berkabut -> Sendang Hulu
    [
        (2675, 1085), (2795, 1275), (2865, 1500), (2885, 1745),
        (2865, 1995), (2795, 2225), (2670, 2435),
    ],
    # Hilir sebelum jembatan: Sendang Hulu -> Utara Jembatan Kayu Selatan
    [
        (2460, 2975), (2495, 3170), (2525, 3365),
    ],
    # Hilir sesudah jembatan: Selatan Jembatan Kayu Selatan -> tepi selatan peta (sambung Sungai Stage 1!)
    [
        (2575, 3675), (2625, 3895), (2675, 4140),
    ],
]

BUILDINGS = [
    ("Tenda01_TarunaCol", 1180, 2065, "RectangleShape2D_tenda"),
    ("Tenda02_SekarCol", 1860, 2075, "RectangleShape2D_tenda"),
    ("Tenda03_DarmaCol", 1880, 2690, "RectangleShape2D_tenda"),
    ("Tenda04_RantiCol", 1170, 2665, "RectangleShape2D_tenda"),
    ("PendapaSendangCol", 2045, 2410, "RectangleShape2D_pendapa"),
    ("AlchemyTableCol", 1560, 2390, "RectangleShape2D_alchemy_col"),
]

ROCKS = [
    ("BatuSendangCol01", 2245, 2480, 24, 72),
    ("BatuSendangCol02", 2625, 2540, 26, 78),
    ("BatuSendangCol03", 2275, 2855, 22, 68),
    ("BatuSendangCol04", 2620, 2860, 24, 74),
    ("BatuSendangCol05", 2320, 825, 24, 76),
    ("BatuSendangCol06", 2745, 845, 26, 82),
    ("BatuSendangCol07", 2405, 1090, 22, 70),
    ("ReruntuhanCol01", 1350, 380, 22, 132),
    ("ReruntuhanCol02", 1850, 380, 22, 132),
    ("ReruntuhanCol03", 1235, 540, 20, 118),
    ("ReruntuhanCol04", 1965, 530, 20, 118),
    ("ReruntuhanCol05", 2280, 720, 21, 122),
    ("ReruntuhanCol06", 1840, 915, 20, 116),
]

PATIENTS = [
    ("Patient01_Taruna", 1180, 2175, "patient_s2_1", "Ki Taruna", ["racun_darah", "mual_perut"]),
    ("Patient02_Sekar", 1860, 2185, "patient_s2_2", "Nyi Sekar", ["nyeri_kepala", "bengkak_sendi"]),
    ("Patient03_Darma", 1880, 2795, "patient_s2_3", "Pak Darma", ["igau_resah", "demam_panas"]),
    ("Patient04_Ranti", 1170, 2770, "patient_s2_4", "Mbok Ranti", ["racun_darah", "batuk_kabut"]),
    ("Patient05_Jaya", 1945, 2465, "patient_s2_5", "Ki Jaya (Penjaga)", ["nyeri_kepala", "igau_resah"]),
]

# 22 Node Herbal (12 Posko Aman + 4 Hutan Selatan Tier 1 + 3 Bambu Barat Tier 2 + 3 Sendang Berkabut Tier 3)
HERBS = [
    # Posko Aman (12)
    ("Herb01_TemuIreng", 1045, 2170, "temu_ireng", False),
    ("Herb02_Lempuyang", 1420, 1995, "lempuyang", False),
    ("Herb03_DaunSalam", 1040, 2560, "daun_salam", False),
    ("Herb04_DaunSaga", 1335, 2815, "daun_saga", False),
    ("Herb05_DaunJambu", 1735, 2835, "daun_jambu_biji", False),
    ("Herb06_JerukNipis", 1355, 2465, "jeruk_nipis", False),
    ("Herb07_AdasManis", 1405, 2255, "adas_manis", False),
    ("Herb08_Ketumbar", 1740, 2295, "ketumbar", False),
    ("Herb09_KayuManis", 1735, 2565, "kayu_manis", False),
    ("Herb10_PegaganSendang", 2110, 2610, "pegagan", False),
    ("Herb11_Cengkeh", 2065, 2175, "cengkeh", False),
    ("Herb12_Kapulaga", 1990, 2000, "kapulaga", False),
    # Sayap 1: Hutan Perbatasan Selatan — Tier 1 (Babi & Ular, sambungan Stage 1!)
    ("Herb13_LengkuasSelatan", 720, 3550, "lengkuas", True),
    ("Herb14_TemuKunciSelatan", 1160, 3860, "temu_kunci", True),
    ("Herb15_DaunKelorSelatan", 2160, 3760, "daun_kelor", True),
    ("Herb16_LadaHitamSungai", 2850, 3260, "lada_hitam", True),
    # Sayap 2: Labirin Hutan Bambu Pekat Barat — Tier 2 (Penjaga Rimbun)
    ("Herb17_BrotowaliBambu", 420, 1740, "brotowali", True),
    ("Herb18_BangleBambu", 490, 960, "bangle", True),
    ("Herb19_KayuSecangBambu", 940, 1340, "kayu_secang", True),
    # Sayap 3: Tepi Sendang Berkabut Utara-Timur — Tier 3 (Murid Teluh)
    ("Herb20_BijiPalaSendang", 2160, 620, "biji_pala", True),
    ("Herb21_KumisKucingSendang", 2460, 1520, "kumis_kucing", True),
    ("Herb22_KecubungSendang", 2240, 1140, "biji_kecubung", True),
]

ENEMIES = [
    # Tier 1 — Hutan Perbatasan Selatan (Hewan Buas Stage 1)
    ("Boar01_HutanSelatanBarat", "boar", 860, 3480, "Babi Hutan Liar", 50),
    ("Boar02_HutanSelatanTimur", "boar", 2140, 3540, "Babi Hutan Liar", 50),
    ("Snake01_RimbaSelatan", "snake", 1260, 3760, "Ular Berbisa", 28),
    ("Snake02_TepiSungaiSelatan", "snake", 2810, 3410, "Ular Berbisa", 28),
    # Tier 2 — Labirin Hutan Bambu Barat (Penjaga Rimbun)
    ("Rimbun01_BambuSelatan", "rimbun", 580, 2120, "Penjaga Rimbun", 60),
    ("Rimbun02_BambuUtara", "rimbun", 680, 1080, "Penjaga Rimbun", 60),
    # Tier 3 — Tepi Sendang Berkabut Utara-Timur (Murid Teluh Awal)
    ("Murid01_SendangTimur", "murid", 2240, 1520, "Murid Teluh Awal", 45),
    ("Murid02_SendangUtara", "murid", 2060, 860, "Murid Teluh Awal", 45),
]

SIGNPOSTS = [
    (
        "Sign01_AlunPosko", 1455, 2610,
        "Papan Posko Pulau Sendang", "↗ Meja Tabib Posko",
        "Posko Pengungsi Sendang Hulu berdiri di tengah rimba! Di pusat alun-alun terdapat Meja Alkimia Posko [E] (Wabah Dijeda 0%). Keluar lewat 3 gerbang: Selatan (Hewan Buas), Barat (Bambu), & Utara (Sendang Berkabut).",
    ),
    (
        "Sign02_GerbangSelatan", 1420, 2860,
        "Papan Gerbang Selatan", "↓ Hutan Selatan (Babi/Ular)",
        "Hutan Perbatasan Selatan menyambung langsung ke Hutan Dukuh Wates! Dijaga Babi Hutan & Ular Berbisa — tempat tumbuh Lengkuas, Temu Kunci, Daun Kelor, dan Lada Hitam (seberang jembatan timur).",
    ),
    (
        "Sign03_GerbangBarat", 1045, 2320,
        "Papan Gerbang Bambu Barat", "← Labirin Bambu [Tab]",
        "Di balik gerbang barat terbentang Labirin Hutan Bambu Pekat yang dijaga 2x Penjaga Rimbun. Di dalamnya tumbuh Brotowali, Bangle, dan Kayu Secang, serta jalur lingkar menuju utara!",
    ),
    (
        "Sign04_GerbangUtara", 1480, 1955,
        "Papan Gerbang Rimba Utara", "↑ Sendang Berkabut & S3",
        "Menuju Simpang Rimba Utara, Tepi Sendang Berkabut (dijaga Murid Teluh — Biji Pala, Kumis Kucing, & Kecubung [! TOKSIK]), serta Gapura Batu menuju Stage 3 (Inti Desa Girah).",
    ),
    (
        "Sign05_GapuraGirah", 1455, 520,
        "Papan Batas Desa Girah", "↑ Inti Desa Girah (S3)",
        "Jalan batu kuno di utara mengarah langsung ke Inti Desa Girah & Pedepokan Calon Arang (Stage 3). Sembuhkan seluruh 5/5 pengungsi untuk membuka gerbang utara!",
    ),
]


def make_segments(chains, width):
    segs = []
    for chain in chains:
        for i in range(len(chain) - 1):
            x1, y1 = chain[i]
            x2, y2 = chain[i + 1]
            dx, dy = x2 - x1, y2 - y1
            length = math.hypot(dx, dy) + 16.0
            ang = math.atan2(dy, dx)
            segs.append(((x1 + x2) * 0.5, (y1 + y2) * 0.5, length, width, ang))
    return segs


def main() -> None:
    fence_segs = make_segments(FENCE_CHAINS, 36.0)
    stream_segs = make_segments(STREAM_CHAINS, 88.0)

    unique_herbs = sorted({h[3] for h in HERBS})

    lines = []
    ext_lines = [
        '[ext_resource type="Script" path="res://scripts/stages/Stage02_HutanSendang.gd" id="1_stage2"]',
        '[ext_resource type="PackedScene" path="res://scenes/entities/PlayerTabib.tscn" id="2_tabib"]',
        '[ext_resource type="PackedScene" path="res://scenes/entities/PlayerBahula.tscn" id="3_bahula"]',
        '[ext_resource type="PackedScene" path="res://scenes/entities/VillagerPatient.tscn" id="4_villager"]',
        '[ext_resource type="PackedScene" path="res://scenes/entities/HerbNode.tscn" id="5_herb"]',
        '[ext_resource type="PackedScene" path="res://scenes/entities/EnemyPenjagaRimbun.tscn" id="6_rimbun"]',
        '[ext_resource type="PackedScene" path="res://scenes/entities/EnemyMuridTeluh.tscn" id="7_murid"]',
        '[ext_resource type="PackedScene" path="res://scenes/entities/EnemyBoar.tscn" id="18_boar"]',
        '[ext_resource type="PackedScene" path="res://scenes/entities/EnemySnake.tscn" id="19_snake"]',
        '[ext_resource type="PackedScene" path="res://scenes/components/NorthGate.tscn" id="8_gate"]',
        '[ext_resource type="PackedScene" path="res://scenes/components/WoodenSignpost.tscn" id="9_sign"]',
        '[ext_resource type="PackedScene" path="res://scenes/components/QuestPointer.tscn" id="10_ptr"]',
        '[ext_resource type="PackedScene" path="res://scenes/components/ProxyCamera2D.tscn" id="11_cam"]',
        '[ext_resource type="PackedScene" path="res://scenes/components/AlchemyStation.tscn" id="12_station"]',
        '[ext_resource type="PackedScene" path="res://scenes/ui/GameHUD.tscn" id="13_hud"]',
        '[ext_resource type="PackedScene" path="res://scenes/ui/AlchemyTableUI.tscn" id="14_alchemy_ui"]',
        '[ext_resource type="PackedScene" path="res://scenes/ui/LontarUsadaUI.tscn" id="15_lontar_ui"]',
        '[ext_resource type="PackedScene" path="res://scenes/components/Stage01Audio.tscn" id="17_audio"]',
    ]
    for hid in unique_herbs:
        ext_lines.append(f'[ext_resource type="Texture2D" path="res://assets/stage01/girah/herbal/{hid}_siap.svg" id="herb_{hid}_siap"]')
        ext_lines.append(f'[ext_resource type="Texture2D" path="res://assets/stage01/girah/herbal/{hid}_dipanen.svg" id="herb_{hid}_dipanen"]')

    sub_lines = [
        '[sub_resource type="RectangleShape2D" id="RectangleShape2D_top"]\nsize = Vector2(3280, 120)',
        '[sub_resource type="RectangleShape2D" id="RectangleShape2D_bottom"]\nsize = Vector2(3280, 160)',
        '[sub_resource type="RectangleShape2D" id="RectangleShape2D_left"]\nsize = Vector2(200, 4280)',
        '[sub_resource type="RectangleShape2D" id="RectangleShape2D_right"]\nsize = Vector2(200, 4280)',
        '[sub_resource type="RectangleShape2D" id="RectangleShape2D_ngate_wing"]\nsize = Vector2(230, 56)',
        '[sub_resource type="RectangleShape2D" id="RectangleShape2D_tenda"]\nsize = Vector2(182, 102)',
        '[sub_resource type="RectangleShape2D" id="RectangleShape2D_pendapa"]\nsize = Vector2(190, 110)',
        '[sub_resource type="RectangleShape2D" id="RectangleShape2D_alchemy_col"]\nsize = Vector2(118, 60)',
        '[sub_resource type="RectangleShape2D" id="RectangleShape2D_gate_pillar"]\nsize = Vector2(56, 56)',
        '[sub_resource type="RectangleShape2D" id="RectangleShape2D_gate_fog_h"]\nsize = Vector2(215, 42)',
        '[sub_resource type="RectangleShape2D" id="RectangleShape2D_gate_fog_v"]\nsize = Vector2(42, 215)',
        '[sub_resource type="RectangleShape2D" id="RectangleShape2D_gate_warn_h"]\nsize = Vector2(220, 46)',
        '[sub_resource type="RectangleShape2D" id="RectangleShape2D_gate_warn_v"]\nsize = Vector2(46, 220)',
        '[sub_resource type="CapsuleShape2D" id="CapsuleShape2D_sendang_hulu"]\nradius = 215.0\nheight = 560.0',
        '[sub_resource type="CapsuleShape2D" id="CapsuleShape2D_sendang_kabut"]\nradius = 175.0\nheight = 450.0',
    ]

    for idx, (_, _, length, width, _) in enumerate(fence_segs, 1):
        sub_lines.append(f'[sub_resource type="RectangleShape2D" id="FenceSeg_{idx:02d}"]\nsize = Vector2({length:.1f}, {width:.1f})')
    for idx, (_, _, length, width, _) in enumerate(stream_segs, 1):
        sub_lines.append(f'[sub_resource type="RectangleShape2D" id="StreamSeg_{idx:02d}"]\nsize = Vector2({length:.1f}, {width:.1f})')
    for idx, (rname, _, _, rad, hgt) in enumerate(ROCKS, 1):
        sub_lines.append(f'[sub_resource type="CapsuleShape2D" id="RockCol_{idx:02d}"]\nradius = {rad:.1f}\nheight = {hgt:.1f}')

    load_steps = len(ext_lines) + len(sub_lines) + 1
    lines.append(f"[gd_scene load_steps={load_steps} format=3]\n")
    lines.extend(ext_lines)
    lines.append("")
    lines.extend(sub_lines)
    lines.append("")

    # Root node
    lines.append('[node name="Stage02_HutanSendang" type="Node2D"]\nscript = ExtResource("1_stage2")\n')

    # WorldBounds
    lines.append("""[node name="WorldBounds" type="StaticBody2D" parent="."]
collision_layer = 1
collision_mask = 0
[node name="TopWall" type="CollisionShape2D" parent="WorldBounds"]
position = Vector2(1600, 110)
shape = SubResource("RectangleShape2D_top")
[node name="BottomWall" type="CollisionShape2D" parent="WorldBounds"]
position = Vector2(1600, 4125)
shape = SubResource("RectangleShape2D_bottom")
[node name="LeftWall" type="CollisionShape2D" parent="WorldBounds"]
position = Vector2(95, 2110)
shape = SubResource("RectangleShape2D_left")
[node name="RightWall" type="CollisionShape2D" parent="WorldBounds"]
position = Vector2(3105, 2110)
shape = SubResource("RectangleShape2D_right")
[node name="NorthGateWingL" type="CollisionShape2D" parent="WorldBounds"]
position = Vector2(1410, 218)
shape = SubResource("RectangleShape2D_ngate_wing")
[node name="NorthGateWingR" type="CollisionShape2D" parent="WorldBounds"]
position = Vector2(1790, 218)
shape = SubResource("RectangleShape2D_ngate_wing")
""")

    # BambooFenceCollision (Posko Tengah + Tiang 3 Gerbang)
    lines.append('[node name="BambooFenceCollision" type="StaticBody2D" parent="."]\ncollision_layer = 1\ncollision_mask = 0')
    for idx, (cx, cy, _, _, ang) in enumerate(fence_segs, 1):
        lines.append(f'[node name="FenceCol{idx:02d}" type="CollisionShape2D" parent="BambooFenceCollision"]\nposition = Vector2({cx:.1f}, {cy:.1f})\nrotation = {ang:.4f}\nshape = SubResource("FenceSeg_{idx:02d}")')
    gate_pillars = [
        ("SouthGatePillarL", 1450, 2940), ("SouthGatePillarR", 1670, 2940),
        ("WestGatePillarT", 960, 2290), ("WestGatePillarB", 960, 2510),
        ("NorthGatePillarL", 1510, 1875), ("NorthGatePillarR", 1730, 1875),
    ]
    for pname, px, py in gate_pillars:
        lines.append(f'[node name="{pname}" type="CollisionShape2D" parent="BambooFenceCollision"]\nposition = Vector2({px}, {py})\nshape = SubResource("RectangleShape2D_gate_pillar")')
    lines.append("")

    # Rocks & Ruins
    lines.append('[node name="RocksAndRuinsCollision" type="StaticBody2D" parent="."]\ncollision_layer = 1\ncollision_mask = 0')
    for idx, (rname, rx, ry, _, _) in enumerate(ROCKS, 1):
        lines.append(f'[node name="{rname}" type="CollisionShape2D" parent="RocksAndRuinsCollision"]\nposition = Vector2({rx}, {ry})\nrotation = 1.5708\nshape = SubResource("RockCol_{idx:02d}")')
    lines.append("")

    # WaterCollision (Sendang Hulu + Sendang Berkabut + Aliran Sungai dengan celah Jembatan Selatan)
    lines.append("""[node name="WaterCollision" type="StaticBody2D" parent="."]
collision_layer = 1
collision_mask = 0
[node name="SendangHuluCol" type="CollisionShape2D" parent="WaterCollision"]
position = Vector2(2435, 2675)
rotation = 0.08
shape = SubResource("CapsuleShape2D_sendang_hulu")
[node name="SendangBerkabutCol" type="CollisionShape2D" parent="WaterCollision"]
position = Vector2(2540, 940)
rotation = 1.5708
shape = SubResource("CapsuleShape2D_sendang_kabut")""")
    for idx, (cx, cy, _, _, ang) in enumerate(stream_segs, 1):
        lines.append(f'[node name="StreamCol{idx:02d}" type="CollisionShape2D" parent="WaterCollision"]\nposition = Vector2({cx:.1f}, {cy:.1f})\nrotation = {ang:.4f}\nshape = SubResource("StreamSeg_{idx:02d}")')
    lines.append("")

    # Posko Buildings
    lines.append('[node name="PoskoBuildingsCollision" type="StaticBody2D" parent="."]\ncollision_layer = 1\ncollision_mask = 0')
    for bname, bx, by, shp in BUILDINGS:
        lines.append(f'[node name="{bname}" type="CollisionShape2D" parent="PoskoBuildingsCollision"]\nposition = Vector2({bx}, {by})\nshape = SubResource("{shp}")')
    lines.append("")

    # FogBarrier (3 Gerbang Posko Tengah — Layer 2 hanya menahan Tabib Wira!)
    lines.append("""[node name="FogBarrier" type="StaticBody2D" parent="."]
collision_layer = 2
collision_mask = 0
[node name="SouthGateBlocker" type="CollisionShape2D" parent="FogBarrier"]
position = Vector2(1560, 2945)
shape = SubResource("RectangleShape2D_gate_fog_h")
[node name="WestGateBlocker" type="CollisionShape2D" parent="FogBarrier"]
position = Vector2(955, 2400)
shape = SubResource("RectangleShape2D_gate_fog_v")
[node name="NorthGateBlocker" type="CollisionShape2D" parent="FogBarrier"]
position = Vector2(1620, 1870)
shape = SubResource("RectangleShape2D_gate_fog_h")
[node name="FogWarningZone" type="Area2D" parent="FogBarrier"]
collision_layer = 0
collision_mask = 4
[node name="WarnSouth" type="CollisionShape2D" parent="FogBarrier/FogWarningZone"]
position = Vector2(1560, 2912)
shape = SubResource("RectangleShape2D_gate_warn_h")
[node name="WarnWest" type="CollisionShape2D" parent="FogBarrier/FogWarningZone"]
position = Vector2(990, 2400)
shape = SubResource("RectangleShape2D_gate_warn_v")
[node name="WarnNorth" type="CollisionShape2D" parent="FogBarrier/FogWarningZone"]
position = Vector2(1620, 1904)
shape = SubResource("RectangleShape2D_gate_warn_h")
""")

    # AlchemyStation + NorthGate
    lines.append("""[node name="AlchemyStation" parent="." instance=ExtResource("12_station")]
position = Vector2(1560, 2390)

[node name="NorthGate" parent="." instance=ExtResource("8_gate")]
position = Vector2(1600, 225)
target_stage_label = "STAGE 3"
target_stage_name = "Inti Desa Girah & Pedepokan"
current_region_name = "Pulau Sendang & Hutan Bambu"
""")

    # Signposts
    lines.append('[node name="Signposts" type="Node2D" parent="."]')
    for sname, sx, sy, title, short, detail in SIGNPOSTS:
        lines.append(
            f'[node name="{sname}" parent="Signposts" instance=ExtResource("9_sign")]\n'
            f'position = Vector2({sx}, {sy})\n'
            f'sign_title = "{title}"\n'
            f'short_label = "{short}"\n'
            f'detail_text = "{detail}"\n'
        )

    # Patients
    lines.append('[node name="Patients" type="Node2D" parent="."]')
    for pname, px, py, pid, disp, syms in PATIENTS:
        sym_str = ", ".join(f'"{s}"' for s in syms)
        lines.append(
            f'[node name="{pname}" parent="Patients" instance=ExtResource("4_villager")]\n'
            f'position = Vector2({px}, {py})\n'
            f'patient_id = "{pid}"\n'
            f'patient_name = "{disp}"\n'
            f'initial_symptoms = PackedStringArray({sym_str})\n'
        )

    # Herbs
    lines.append('[node name="Herbs" type="Node2D" parent="."]')
    for hname, hx, hy, hid, is_danger in HERBS:
        lines.append(
            f'[node name="{hname}" parent="Herbs" instance=ExtResource("5_herb")]\n'
            f'position = Vector2({hx}, {hy})\n'
            f'herb_id = "{hid}"\n'
            f'ready_texture = ExtResource("herb_{hid}_siap")\n'
            f'harvested_texture = ExtResource("herb_{hid}_dipanen")\n'
            f'harvest_amount = 2\n'
            f'respawn_time = 65.0\n'
            f'is_danger_zone = {"true" if is_danger else "false"}\n'
        )

    # Enemies (4 jenis: Boar, Snake, Penjaga Rimbun, Murid Teluh — semua pakai use_safe_zone_polygon_only = true!)
    ext_map = {"boar": "18_boar", "snake": "19_snake", "rimbun": "6_rimbun", "murid": "7_murid"}
    lines.append('[node name="Enemies" type="Node2D" parent="."]')
    for ename, etype, ex, ey, disp, hp in ENEMIES:
        lines.append(
            f'[node name="{ename}" parent="Enemies" instance=ExtResource("{ext_map[etype]}")]\n'
            f'position = Vector2({ex}, {ey})\n'
            f'enemy_name = "{disp}"\n'
            f'max_hp = {hp}\n'
            f'danger_zone_max_y = 4200.0\n'
            f'use_safe_zone_polygon_only = true\n'
        )

    # Entities (Spawn aman tepat di dalam Gerbang Selatan Posko Tengah!)
    lines.append("""[node name="Entities" type="Node2D" parent="."]

[node name="PlayerTabib" parent="Entities" instance=ExtResource("2_tabib")]
position = Vector2(1560, 2760)

[node name="PlayerBahula" parent="Entities" instance=ExtResource("3_bahula")]
position = Vector2(1485, 2785)

[node name="QuestPointer" parent="." instance=ExtResource("10_ptr")]
use_lontar_style = true

[node name="ProxyCamera2D" parent="." instance=ExtResource("11_cam")]
position = Vector2(1560, 2760)

[node name="GameHUD" parent="." instance=ExtResource("13_hud")]
use_lontar_style = true

[node name="AlchemyTableUI" parent="." instance=ExtResource("14_alchemy_ui")]
use_lontar_style = true

[node name="LontarUsadaUI" parent="." instance=ExtResource("15_lontar_ui")]
use_lontar_style = true

[node name="AudioSendang" parent="." instance=ExtResource("17_audio")]
""")

    OUT_TSCN.write_text("\n".join(lines), encoding="utf-8")
    print(f"GENERATED_STAGE2_TSCN: {OUT_TSCN} | fence={len(fence_segs)} stream={len(stream_segs)} herbs={len(HERBS)} enemies={len(ENEMIES)}")


if __name__ == "__main__":
    main()
