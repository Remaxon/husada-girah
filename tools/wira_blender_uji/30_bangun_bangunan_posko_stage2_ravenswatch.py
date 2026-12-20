"""
30_bangun_bangunan_posko_stage2_ravenswatch.py
Membangun 4 aset arsitektur & properti hero Stage 2 ("Pulau Sendang di Tengah Rimba")
bergaya ilustrasi Ravenswatch x arsitektur Jawa Timur abad XI (Kahuripan), lengkap dengan
triplanar box UV rapi, tekstur lukis tangan Stage 1/2, masker tinta COLOR_0, node AtapGroup
terpisah (untuk oklusi atap otomatis), dan pratinjau EEVEE sudut miring 38°:

  1. assets/stage2_3d/lingkungan/tenda_pengungsi_jawa.glb  (4.10x2.50 m + AtapGroup)
  2. assets/stage2_3d/lingkungan/pendapa_sendang_jawa.glb  (4.80x3.20 m + AtapGroup Joglo-Limasan)
  3. assets/stage2_3d/lingkungan/meja_alkimia_posko.glb    (Meja Tabib + Lumpang/Alu + Kuali + Jemuran Herbal)
  4. assets/stage2_3d/lingkungan/anglo_kemenyan_jawa.glb   (Pedestal Batu Candi + Anglo Terakota + Bara Ungu)
"""

import math
from pathlib import Path
import bpy
import bmesh
from mathutils import Vector, Matrix, Euler

TEX_DIR = Path(r"c:\Calon Arang\assets\stage1_3d\tekstur")
OUT_DIR = Path(r"c:\Calon Arang\assets\stage2_3d\lingkungan")
OUT_DIR.mkdir(parents=True, exist_ok=True)
PREV_DIR = Path(r"c:\Calon Arang\docs\studi_blender_jalur1")
PREV_DIR.mkdir(parents=True, exist_ok=True)


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def srgb_to_linear(hex_str: str):
    h = hex_str.lstrip("#")
    r, g, b = [int(h[i : i + 2], 16) / 255.0 for i in (0, 2, 4)]
    def conv(c):
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    return (conv(r), conv(g), conv(b), 1.0)


def make_mat(name: str, hex_col: str, tex_file: str = None, emit: float = 0.0):
    if name in bpy.data.materials:
        return bpy.data.materials[name]
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    bsdf.inputs["Roughness"].default_value = 0.92
    if "Specular IOR Level" in bsdf.inputs:
        bsdf.inputs["Specular IOR Level"].default_value = 0.04
    c = srgb_to_linear(hex_col)
    if tex_file and (TEX_DIR / tex_file).exists():
        tex_node = nt.nodes.new("ShaderNodeTexImage")
        img = bpy.data.images.load(str(TEX_DIR / tex_file), check_existing=True)
        tex_node.image = img
        mix = nt.nodes.new("ShaderNodeMix")
        mix.data_type = "RGBA"
        mix.blend_type = "MULTIPLY"
        mix.inputs["Factor"].default_value = 0.36
        mix.inputs["B"].default_value = c
        nt.links.new(tex_node.outputs["Color"], mix.inputs["A"])
        nt.links.new(mix.outputs["Result"], bsdf.inputs["Base Color"])
    else:
        bsdf.inputs["Base Color"].default_value = c
    if emit > 0.0 and "Emission Color" in bsdf.inputs:
        bsdf.inputs["Emission Color"].default_value = c
        bsdf.inputs["Emission Strength"].default_value = emit
    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    return mat


def get_mats():
    return {
        "gedek": make_mat("M_DindingGedek", "#F2E2BE", "tex_dinding_gedek.png"),
        "atap": make_mat("M_AtapGenteng", "#D69D6C", "tex_atap_ijuk_genteng.png"),
        "atap_balai": make_mat("M_AtapBalai", "#CE7E54", "tex_atap_ijuk_genteng.png"),
        "kayu": make_mat("M_KayuUkir", "#C9A582", "tex_kayu_ukir.png"),
        "kayu_cerah": make_mat("M_KayuCerah", "#E4C49B", "tex_kayu_ukir.png"),
        "batu": make_mat("M_BatuCandi", "#DBD8CE", "tex_batu_candi.png"),
        "batu_lumut": make_mat("M_BatuLumut", "#BCC9AE", "tex_batu_candi.png"),
        "kain": make_mat("M_KainMerah", "#B73828"),
        "terakota": make_mat("M_Terakota", "#C76D34"),
        "bambu": make_mat("M_BatangBambu", "#7A984F"),
        "bambu_ruas": make_mat("M_RuasBambu", "#536C34"),
        "daun": make_mat("M_DaunPohon", "#72A44D", "tex_daun_kanopi.png"),
        "api": make_mat("M_ApiObor", "#FBC94A", emit=2.0),
        "usada": make_mat("M_CairanUsada", "#4EE2B8", emit=1.6),
        "bara_teluh": make_mat("M_BaraTeluh", "#EA76FA", emit=2.0),
    }


def apply_box_uv(bm: bmesh.types.BMesh, uv_scale: float = 0.55):
    uv_layer = bm.loops.layers.uv.verify()
    for f in bm.faces:
        n = f.normal
        ax, ay, az = abs(n.x), abs(n.y), abs(n.z)
        for loop in f.loops:
            v = loop.vert.co
            if az >= ax and az >= ay:
                u, w = v.x * uv_scale, v.y * uv_scale
            elif ax >= ay:
                u, w = v.y * uv_scale, v.z * uv_scale
            else:
                u, w = v.x * uv_scale, v.z * uv_scale
            loop[uv_layer].uv = (u, w)


def paint_outline_mask(obj, weight: float = 1.0):
    mesh = obj.data
    while len(mesh.color_attributes) > 0:
        mesh.color_attributes.remove(mesh.color_attributes[0])
    ca = mesh.color_attributes.new(name="Color", type="BYTE_COLOR", domain="CORNER")
    mesh.color_attributes.active_color = ca
    for i in range(len(ca.data)):
        ca.data[i].color = (weight, weight, weight, 1.0)


def create_obj(name: str, bm: bmesh.types.BMesh, mat, parent=None, smooth=False, outline_w=1.0, uv_scale=0.55):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    apply_box_uv(bm, uv_scale=uv_scale)
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    obj.data.materials.append(mat)
    for p in obj.data.polygons:
        p.use_smooth = smooth
    paint_outline_mask(obj, outline_w)
    if parent is not None:
        obj.parent = parent
    return obj


def add_box(bm, center, size, rot=(0.0, 0.0, 0.0)):
    sx, sy, sz = size
    mat = Matrix.Translation(Vector(center)) @ Euler(rot, "XYZ").to_matrix().to_4x4() @ Matrix.Diagonal((sx, sy, sz, 1.0))
    bmesh.ops.create_cube(bm, size=1.0, matrix=mat)


def add_cyl(bm, center, r1, r2, h, segs=10, rot=(0.0, 0.0, 0.0)):
    mat = Matrix.Translation(Vector(center)) @ Euler(rot, "XYZ").to_matrix().to_4x4()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=segs, radius1=r1, radius2=r2, depth=h, matrix=mat)


def add_sphere(bm, center, radii, subdivs=2):
    ret = bmesh.ops.create_icosphere(bm, subdivisions=subdivs, radius=1.0)
    c = Vector(center)
    rx, ry, rz = radii
    for v in ret["verts"]:
        v.co = c + Vector((v.co.x * rx, v.co.y * ry, v.co.z * rz))


def export_glb(root, glb_path: Path):
    bpy.ops.object.select_all(action="DESELECT")
    def sel_rec(o):
        o.select_set(True)
        for ch in o.children:
            sel_rec(ch)
    sel_rec(root)
    bpy.context.view_layer.objects.active = root
    bpy.ops.export_scene.gltf(
        filepath=str(glb_path),
        export_format="GLB",
        use_selection=True,
        export_yup=True,
        export_apply=True,
        export_materials="EXPORT",
        export_vertex_color="ACTIVE",
        export_all_vertex_colors=True,
        export_attributes=True,
    )


# ==============================================================================
# 1. TENDA PENGUNGSI JAWA (tenda_pengungsi_jawa.glb)
# ==============================================================================
def build_tenda_glb(glb_path: Path):
    clear_scene()
    M = get_mats()
    root = bpy.data.objects.new("TendaPengungsi", None)
    bpy.context.collection.objects.link(root)

    # Batur batu & dek kayu panggung rendah
    bm_base = bmesh.new()
    add_box(bm_base, (0, 0, 0.11), (4.16, 2.58, 0.22))
    add_box(bm_base, (0, -1.36, 0.07), (1.35, 0.34, 0.14))  # tangga masuk depan (-Y = Selatan/+Z Godot)
    create_obj("Tenda_Pondasi", bm_base, M["batu_lumut"], root, smooth=False, outline_w=0.9)

    bm_floor = bmesh.new()
    add_box(bm_floor, (0, 0, 0.25), (3.86, 2.28, 0.08))
    add_box(bm_floor, (-0.52, 0.14, 0.32), (1.65, 1.18, 0.06))  # tikar pandan
    create_obj("Tenda_LantaiTikar", bm_floor, M["kayu_cerah"], root, smooth=False, outline_w=0.7)

    # Bantal & gulungan kain merah + kendi obat terakota
    bm_kain = bmesh.new()
    add_cyl(bm_kain, (-1.08, 0.14, 0.42), 0.14, 0.14, 0.92, segs=10, rot=(math.pi * 0.5, 0, 0))
    create_obj("Tenda_Selimut", bm_kain, M["kain"], root, smooth=True, outline_w=0.8)

    bm_pot = bmesh.new()
    add_sphere(bm_pot, (1.18, -0.52, 0.50), (0.24, 0.24, 0.27))
    add_cyl(bm_pot, (1.18, -0.52, 0.76), 0.13, 0.16, 0.12, segs=10)
    create_obj("Tenda_KendiObat", bm_pot, M["terakota"], root, smooth=True, outline_w=0.9)

    # 6 Tiang bambu + palang kayu + tiang pelita sudut kanan depan
    bm_bambu = bmesh.new()
    for sx in (-1.82, 0.0, 1.82):
        for sy in (-1.06, 1.06):
            add_cyl(bm_bambu, (sx, sy, 1.04), 0.085, 0.075, 1.80, segs=8)
    # Palang atas & kuda-kuda
    add_cyl(bm_bambu, (0, -1.06, 1.88), 0.075, 0.075, 3.88, segs=8, rot=(0, math.pi * 0.5, 0))
    add_cyl(bm_bambu, (0, 1.06, 1.88), 0.075, 0.075, 3.88, segs=8, rot=(0, math.pi * 0.5, 0))
    # Tiang pelita depan kanan
    add_cyl(bm_bambu, (2.16, -1.08, 0.90), 0.058, 0.048, 1.80, segs=8)
    create_obj("Tenda_TiangBambu", bm_bambu, M["bambu"], root, smooth=True, outline_w=0.95)

    # Ikatan ruas bambu & balok penguat
    bm_kayu = bmesh.new()
    for sx in (-1.82, 1.82):
        add_box(bm_kayu, (sx, 0, 1.86), (0.14, 2.26, 0.12))
    create_obj("Tenda_BalokKayu", bm_kayu, M["kayu"], root, smooth=False, outline_w=0.9)

    # Dinding anyaman gedek belakang (+Y) dan samping kiri/kanan (terbuka hangat di depan -Y)
    bm_wall = bmesh.new()
    add_box(bm_wall, (0, 1.06, 1.06), (3.58, 0.12, 1.56))
    add_box(bm_wall, (-1.82, 0.12, 1.06), (0.12, 1.84, 1.56))
    add_box(bm_wall, (1.82, 0.12, 1.06), (0.12, 1.84, 1.56))
    create_obj("Tenda_DindingGedek", bm_wall, M["gedek"], root, smooth=False, outline_w=0.95)

    # Nyala pelita bambu
    bm_api = bmesh.new()
    add_sphere(bm_api, (2.16, -1.08, 1.86), (0.14, 0.14, 0.17))
    create_obj("Tenda_ApiPelita", bm_api, M["api"], root, smooth=True, outline_w=0.0)

    # ATAP GROUP TERPISAH (agar otomatis menghilang saat tokoh di belakang!)
    atap_grp = bpy.data.objects.new("AtapGroup", None)
    bpy.context.collection.objects.link(atap_grp)
    atap_grp.parent = root

    bm_roof = bmesh.new()
    # Pelana miring 2 bidang bersih + gunungan segitiga tepat di bawah atap (nol ujung menonjol!)
    add_box(bm_roof, (0, -0.76, 2.24), (4.58, 1.88, 0.22), rot=(math.radians(31.0), 0, 0))
    add_box(bm_roof, (0, 0.76, 2.24), (4.58, 1.88, 0.22), rot=(math.radians(-31.0), 0, 0))
    create_obj("Tenda_AtapIjuk", bm_roof, M["atap"], atap_grp, smooth=False, outline_w=1.0, uv_scale=0.52)

    # Gunungan segitiga tipis presisi di bawah atap (bahan gedek hangat)
    bm_gab = bmesh.new()
    for sx in (-1.82, 1.82):
        for dx in (-0.05, 0.05):
            v0 = bm_gab.verts.new((sx + dx, -1.04, 1.84))
            v1 = bm_gab.verts.new((sx + dx, 1.04, 1.84))
            v2 = bm_gab.verts.new((sx + dx, 0.0, 2.52))
            bm_gab.faces.new((v0, v1, v2) if dx > 0 else (v1, v0, v2))
    create_obj("Tenda_GununganGedek", bm_gab, M["gedek"], atap_grp, smooth=False, outline_w=0.8)

    bm_ridge = bmesh.new()
    add_cyl(bm_ridge, (0, 0, 2.74), 0.13, 0.13, 4.78, segs=8, rot=(0, math.pi * 0.5, 0))
    create_obj("Tenda_Bubungan", bm_ridge, M["kayu"], atap_grp, smooth=True, outline_w=1.0)

    export_glb(root, glb_path)
    print("EXPORTED_TENDA:", glb_path)


# ==============================================================================
# 2. PENDAPA SENDANG JAWA (pendapa_sendang_jawa.glb)
# ==============================================================================
def build_pendapa_glb(glb_path: Path):
    clear_scene()
    M = get_mats()
    root = bpy.data.objects.new("PendapaSendang", None)
    bpy.context.collection.objects.link(root)

    # Batur batu candi 2 tingkat + anak tangga depan (-Y) & kiri (-X)
    bm_batu = bmesh.new()
    add_box(bm_batu, (0, 0, 0.15), (4.84, 3.28, 0.30))
    add_box(bm_batu, (0, 0, 0.34), (4.42, 2.88, 0.12))
    add_box(bm_batu, (0, -1.78, 0.12), (1.76, 0.42, 0.24))
    add_box(bm_batu, (-2.56, 0, 0.12), (0.42, 1.56, 0.24))
    # Umpak batu di kaki 4 Soko Guru
    for sx in (-1.05, 1.05):
        for sy in (-0.68, 0.68):
            add_cyl(bm_batu, (sx, sy, 0.46), 0.22, 0.17, 0.18, segs=8)
    create_obj("Pendapa_BaturBatu", bm_batu, M["batu"], root, smooth=False, outline_w=0.95)

    # Lantai kayu pendapa
    bm_floor = bmesh.new()
    add_box(bm_floor, (0, 0, 0.42), (4.18, 2.66, 0.06))
    create_obj("Pendapa_LantaiKayu", bm_floor, M["kayu_cerah"], root, smooth=False, outline_w=0.6)

    # 4 Soko Guru kokoh + 4 tiang sudut + balok blander ukir + pagar rendah sisi timur (+X, tepi kolam!)
    bm_kayu = bmesh.new()
    for sx in (-1.05, 1.05):
        for sy in (-0.68, 0.68):
            add_cyl(bm_kayu, (sx, sy, 1.52), 0.13, 0.12, 2.10, segs=10)
            add_box(bm_kayu, (sx, sy, 2.42), (0.34, 0.34, 0.16))  # tumpangsari kapital
    for sx in (-1.92, 1.92):
        for sy in (-1.18, 1.18):
            add_cyl(bm_kayu, (sx, sy, 1.38), 0.10, 0.095, 1.88, segs=8)
    # Balok ring keliling
    add_box(bm_kayu, (0, -1.18, 2.28), (4.06, 0.14, 0.16))
    add_box(bm_kayu, (0, 1.18, 2.28), (4.06, 0.14, 0.16))
    add_box(bm_kayu, (-1.92, 0, 2.28), (0.14, 2.50, 0.16))
    add_box(bm_kayu, (1.92, 0, 2.28), (0.14, 2.50, 0.16))
    # Pagar kayu rendah sisi kolam (+X) & belakang (+Y)
    add_box(bm_kayu, (1.92, 0, 0.96), (0.10, 2.36, 0.10))
    add_box(bm_kayu, (0, 1.18, 0.96), (3.84, 0.10, 0.10))
    for sy in (-0.6, 0.0, 0.6):
        add_box(bm_kayu, (1.92, sy, 0.70), (0.08, 0.08, 0.52))
    create_obj("Pendapa_TiangUkir", bm_kayu, M["kayu"], root, smooth=False, outline_w=1.0)

    # Gentong air suci terakota & kain merah penjaga sendang
    bm_pot = bmesh.new()
    add_sphere(bm_pot, (1.35, 0.62, 0.78), (0.32, 0.32, 0.36))
    add_cyl(bm_pot, (1.35, 0.62, 1.14), 0.18, 0.22, 0.12, segs=10)
    create_obj("Pendapa_Gentong", bm_pot, M["terakota"], root, smooth=True, outline_w=0.95)

    bm_api = bmesh.new()
    add_sphere(bm_api, (-1.92, -1.18, 2.12), (0.15, 0.15, 0.18))
    add_sphere(bm_api, (1.92, -1.18, 2.12), (0.15, 0.15, 0.18))
    create_obj("Pendapa_Pelita", bm_api, M["api"], root, smooth=True, outline_w=0.0)

    # ATAP GROUP TERPISAH — Atap Joglo-Limasan bertingkat 2 khas Jawa Timur!
    atap_grp = bpy.data.objects.new("AtapGroup", None)
    bpy.context.collection.objects.link(atap_grp)
    atap_grp.parent = root

    bm_roof = bmesh.new()
    # Tingkat 1 (tritisan lebar melandai)
    bmesh.ops.create_cone(
        bm_roof, cap_ends=True, cap_tris=False, segments=4,
        radius1=3.55, radius2=2.05, depth=0.72,
        matrix=Matrix.Translation((0, 0, 2.66)) @ Matrix.Diagonal((1.12, 0.78, 1.0, 1.0)) @ Matrix.Rotation(math.pi * 0.25, 4, "Z")
    )
    # Tingkat 2 (tajug/brunjung menjulang curam)
    bmesh.ops.create_cone(
        bm_roof, cap_ends=True, cap_tris=False, segments=4,
        radius1=2.12, radius2=0.58, depth=0.96,
        matrix=Matrix.Translation((0, 0, 3.44)) @ Matrix.Diagonal((1.08, 0.76, 1.0, 1.0)) @ Matrix.Rotation(math.pi * 0.25, 4, "Z")
    )
    create_obj("Pendapa_AtapJoglo", bm_roof, M["atap_balai"], atap_grp, smooth=False, outline_w=1.0, uv_scale=0.50)

    # Mustaka / mahkota bubungan terakota
    bm_crown = bmesh.new()
    add_box(bm_crown, (0, 0, 3.96), (1.18, 0.22, 0.18))
    add_sphere(bm_crown, (0, 0, 4.18), (0.16, 0.16, 0.24))
    create_obj("Pendapa_Mustaka", bm_crown, M["terakota"], atap_grp, smooth=True, outline_w=0.95)

    export_glb(root, glb_path)
    print("EXPORTED_PENDAPA:", glb_path)


# ==============================================================================
# 3. MEJA ALKIMIA POSKO (meja_alkimia_posko.glb)
# ==============================================================================
def build_meja_alkimia_glb(glb_path: Path):
    clear_scene()
    M = get_mats()
    root = bpy.data.objects.new("MejaAlkimiaPosko", None)
    bpy.context.collection.objects.link(root)

    # Batur batu rata + lumpang batu pahat
    bm_batu = bmesh.new()
    add_box(bm_batu, (0, 0, 0.08), (2.78, 1.66, 0.16))
    # Lumpang batu di sebelah kiri meja
    add_cyl(bm_batu, (-0.52, -0.04, 1.20), 0.21, 0.28, 0.36, segs=12)
    create_obj("Meja_BatuLumpang", bm_batu, M["batu"], root, smooth=False, outline_w=0.95)

    # Meja kayu ukir kokoh + rak bawah + alu penumbuk
    bm_kayu = bmesh.new()
    for sx in (-1.08, 1.08):
        for sy in (-0.54, 0.54):
            add_cyl(bm_kayu, (sx, sy, 0.56), 0.09, 0.08, 0.86, segs=8)
    add_box(bm_kayu, (0, 0, 0.44), (2.16, 1.06, 0.08))  # rak simpan bawah
    add_box(bm_kayu, (0, 0, 1.00), (2.56, 1.40, 0.14))  # papan meja utama
    # Alu penumbuk miring di dalam lumpang
    add_cyl(bm_kayu, (-0.36, -0.04, 1.44), 0.052, 0.042, 0.58, segs=8, rot=(0, math.radians(28.0), 0))
    create_obj("Meja_KayuUkir", bm_kayu, M["kayu"], root, smooth=False, outline_w=1.0)

    # Tiang gantung jemuran herbal bambu di sisi belakang (+Y)
    bm_bambu = bmesh.new()
    for sx in (-1.18, 1.18):
        add_cyl(bm_bambu, (sx, 0.62, 1.68), 0.055, 0.048, 1.42, segs=8)
    add_cyl(bm_bambu, (0, 0.62, 2.34), 0.048, 0.048, 2.66, segs=8, rot=(0, math.pi * 0.5, 0))
    create_obj("Meja_GantunganBambu", bm_bambu, M["bambu"], root, smooth=True, outline_w=0.9)

    # Kuali tanah liat racik + 2 mangkuk rempah + botol kendi di rak bawah
    bm_pot = bmesh.new()
    add_sphere(bm_pot, (0.48, -0.04, 1.24), (0.36, 0.36, 0.28))
    add_cyl(bm_pot, (0.48, -0.04, 1.44), 0.28, 0.32, 0.08, segs=12)
    add_sphere(bm_pot, (-0.98, 0.26, 1.14), (0.16, 0.16, 0.11))
    add_sphere(bm_pot, (1.02, 0.26, 1.14), (0.15, 0.15, 0.10))
    add_sphere(bm_pot, (0.64, -0.10, 0.64), (0.18, 0.18, 0.22))
    create_obj("Meja_KualiTerakota", bm_pot, M["terakota"], root, smooth=True, outline_w=0.95)

    # Cairan ramuan usada berkilau hijau-toska di dalam kuali
    bm_usada = bmesh.new()
    add_cyl(bm_usada, (0.48, -0.04, 1.46), 0.25, 0.25, 0.04, segs=12)
    add_sphere(bm_usada, (0.42, -0.08, 1.54), (0.07, 0.07, 0.07))
    add_sphere(bm_usada, (0.56, 0.02, 1.51), (0.05, 0.05, 0.05))
    create_obj("Meja_CairanUsada", bm_usada, M["usada"], root, smooth=True, outline_w=0.0)

    # Ikatan daun herbal segar di mangkuk & digantung di palang atas!
    bm_daun = bmesh.new()
    add_sphere(bm_daun, (-0.98, 0.26, 1.22), (0.15, 0.15, 0.10))
    add_sphere(bm_daun, (1.02, 0.26, 1.22), (0.14, 0.14, 0.10))
    for gx in (-0.72, -0.20, 0.34, 0.80):
        add_cyl(bm_daun, (gx, 0.62, 2.08), 0.03, 0.14, 0.44, segs=7)
    create_obj("Meja_JemuranHerbal", bm_daun, M["daun"], root, smooth=True, outline_w=0.85)

    # Gulungan naskah lontar terbuka di pojok depan meja
    bm_lon = bmesh.new()
    add_box(bm_lon, (-0.96, -0.34, 1.11), (0.44, 0.24, 0.05), rot=(0, 0, math.radians(14.0)))
    create_obj("Meja_LembarLontar", bm_lon, M["gedek"], root, smooth=False, outline_w=0.7)

    export_glb(root, glb_path)
    print("EXPORTED_MEJA_ALKIMIA:", glb_path)


# ==============================================================================
# 4. ANGLO KEMENYAN JAWA (anglo_kemenyan_jawa.glb)
# ==============================================================================
def build_anglo_glb(glb_path: Path):
    clear_scene()
    M = get_mats()
    root = bpy.data.objects.new("AngloKemenyan", None)
    bpy.context.collection.objects.link(root)

    # Pedestal batu candi berundak segi-8
    bm_batu = bmesh.new()
    add_cyl(bm_batu, (0, 0, 0.14), 0.56, 0.48, 0.28, segs=8)
    add_cyl(bm_batu, (0, 0, 0.42), 0.42, 0.38, 0.32, segs=8)
    add_cyl(bm_batu, (0, 0, 0.62), 0.46, 0.46, 0.10, segs=8)
    create_obj("Anglo_PedestalBatu", bm_batu, M["batu_lumut"], root, smooth=False, outline_w=0.95)

    # Mangkuk anglo terakota berbingkai ukir
    bm_pot = bmesh.new()
    add_cyl(bm_pot, (0, 0, 0.84), 0.26, 0.42, 0.36, segs=12)
    add_cyl(bm_pot, (0, 0, 1.04), 0.44, 0.40, 0.08, segs=12)
    create_obj("Anglo_WadahTerakota", bm_pot, M["terakota"], root, smooth=True, outline_w=0.95)

    # Bara kemenyan ungu-merah menyala + asap kristal tipis
    bm_bara = bmesh.new()
    add_sphere(bm_bara, (0, 0, 1.06), (0.28, 0.28, 0.18))
    add_sphere(bm_bara, (-0.12, -0.08, 1.24), (0.10, 0.10, 0.14))
    add_sphere(bm_bara, (0.10, 0.06, 1.32), (0.08, 0.08, 0.12))
    create_obj("Anglo_BaraTeluh", bm_bara, M["bara_teluh"], root, smooth=True, outline_w=0.0)

    export_glb(root, glb_path)
    print("EXPORTED_ANGLO:", glb_path)


# ==============================================================================
# 5. PRATINJAU EEVEE SUDUT MIRING 38° (QUALITY CHECK BLENDER)
# ==============================================================================
def render_preview(paths, out_png: Path):
    clear_scene()
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_EEVEE"
    sc.render.resolution_x = 1440
    sc.render.resolution_y = 680
    sc.render.filepath = str(out_png)

    bpy.ops.mesh.primitive_plane_add(size=28.0, location=(0, 0, 0))
    fl = bpy.context.active_object
    fl.data.materials.append(make_mat("M_LantaiPosko", "#7D8B5C"))

    spots = [(-4.8, 0.0), (0.4, 0.4), (4.6, -0.3), (7.1, -0.6)]
    for p, (sx, sy) in zip(paths, spots):
        bpy.ops.import_scene.gltf(filepath=str(p))
        for o in bpy.context.selected_objects:
            if o.parent is None:
                o.location = (sx, sy, 0.0)

    bpy.ops.object.light_add(type="SUN", location=(-6, -6, 10))
    sun = bpy.context.active_object
    sun.data.energy = 3.2
    sun.rotation_euler = (math.radians(48), math.radians(-16), math.radians(-38))

    bpy.ops.object.camera_add(location=(7.8, -11.4, 9.6))
    cam = bpy.context.active_object
    sc.camera = cam
    direction = Vector((0.8, 0.0, 1.2)) - cam.location
    cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    cam.data.lens = 52.0

    bpy.ops.render.render(write_still=True)
    print("SAVED_PROPS_PREVIEW:", out_png)


def main():
    p_tenda = OUT_DIR / "tenda_pengungsi_jawa.glb"
    p_pendapa = OUT_DIR / "pendapa_sendang_jawa.glb"
    p_meja = OUT_DIR / "meja_alkimia_posko.glb"
    p_anglo = OUT_DIR / "anglo_kemenyan_jawa.glb"
    build_tenda_glb(p_tenda)
    build_pendapa_glb(p_pendapa)
    build_meja_alkimia_glb(p_meja)
    build_anglo_glb(p_anglo)
    render_preview([p_tenda, p_pendapa, p_meja, p_anglo], PREV_DIR / "18b_pratinjau_bangunan_posko_stage2_blender.png")


if __name__ == "__main__":
    main()
