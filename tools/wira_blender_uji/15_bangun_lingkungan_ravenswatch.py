"""
15_bangun_lingkungan_ravenswatch.py
Membangun 5 aset lingkungan 3D bergaya ilustrasi Ravenswatch × arsitektur & flora Jawa Timur
abad XI (Kahuripan), lengkap dengan UV rapi (bebas tarik/distorsi), masker tinta COLOR_0,
dan pratinjau EEVEE sudut miring (Azimut +40°, Elevasi 38°):

  1. assets/stage1_3d/lingkungan/rumah_limasan_jawa.glb  (4.09×2.50 m, node AtapGroup terpisah)
  2. assets/stage1_3d/lingkungan/balai_desa_jawa.glb     (4.77×2.73 m, pendopo-limasan + AtapGroup)
  3. assets/stage1_3d/lingkungan/pohon_tropis_jawa.glb   (BatangPohon berakar + TajukPohon 7-lobus)
  4. assets/stage1_3d/lingkungan/rumpun_bambu_jawa.glb   (BatangBambu 5 ruas melengkung + DaunBambu)
  5. assets/stage1_3d/lingkungan/semak_pisang_jawa.glb   (SemakPisang 7 pelepah melengkung + pakis)

Konvensi sumbu Blender -> glTF -> Godot:
  Blender (+X, -Y, +Z) -> Godot (+X Timur, +Z Selatan/Depan menuju kamera, +Y Atas).

Husada Girah · 13 Desember 2026
"""

import math
from pathlib import Path
import bpy
import bmesh
from mathutils import Vector, Matrix, Euler

ROOT = Path(r"c:\Calon Arang\tools\wira_blender_uji")
TEX_DIR = Path(r"c:\Calon Arang\assets\stage1_3d\tekstur")
OUT_DIR = Path(r"c:\Calon Arang\assets\stage1_3d\lingkungan")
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


def make_mat(name: str, hex_col: str, tex_file: str = None):
    if name in bpy.data.materials:
        return bpy.data.materials[name]
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    bsdf.inputs["Roughness"].default_value = 0.94
    if "Specular IOR Level" in bsdf.inputs:
        bsdf.inputs["Specular IOR Level"].default_value = 0.03
    if tex_file and (TEX_DIR / tex_file).exists():
        tex_node = nt.nodes.new("ShaderNodeTexImage")
        img = bpy.data.images.load(str(TEX_DIR / tex_file), check_existing=True)
        tex_node.image = img
        mix = nt.nodes.new("ShaderNodeMix")
        mix.data_type = "RGBA"
        mix.blend_type = "MULTIPLY"
        mix.inputs["Factor"].default_value = 0.35
        mix.inputs["B"].default_value = srgb_to_linear(hex_col)
        nt.links.new(tex_node.outputs["Color"], mix.inputs["A"])
        nt.links.new(mix.outputs["Result"], bsdf.inputs["Base Color"])
    else:
        bsdf.inputs["Base Color"].default_value = srgb_to_linear(hex_col)
    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    return mat


def get_materials():
    return {
        "gedek": make_mat("M_DindingGedek", "#F2E2BE", "tex_dinding_gedek.png"),
        "gedek_balai": make_mat("M_DindingBalai", "#F7E9C8", "tex_dinding_gedek.png"),
        "atap": make_mat("M_AtapGenteng", "#E8B084", "tex_atap_ijuk_genteng.png"),
        "atap_balai": make_mat("M_AtapBalai", "#D8895C", "tex_atap_ijuk_genteng.png"),
        "kayu": make_mat("M_KayuUkir", "#C9A582", "tex_kayu_ukir.png"),
        "kayu_cerah": make_mat("M_KayuCerah", "#E4C49B", "tex_kayu_ukir.png"),
        "batu": make_mat("M_BatuCandi", "#E0DDD4", "tex_batu_candi.png"),
        "pintu": make_mat("M_PintuGelap", "#362014", None),
        "kain": make_mat("M_KainMerah", "#B83828", None),
        "terakota": make_mat("M_Terakota", "#C76D34", None),
        "bambu": make_mat("M_BatangBambu", "#7A984F", None),
        "bambu_ruas": make_mat("M_RuasBambu", "#536C34", None),
        "daun_pohon": make_mat("M_DaunPohon", "#C8E0B4", "tex_daun_kanopi.png"),
        "daun_bambu": make_mat("M_DaunBambu", "#DCF0C2", "tex_daun_kanopi.png"),
        "daun_pisang": make_mat("M_DaunPisang", "#7CA846", "tex_daun_kanopi.png"),
    }


def apply_box_uv(bm: bmesh.types.BMesh, uv_scale: float = 0.55):
    """Triplanar box UV projection pada setiap face agar tekstur ubin tidak pernah melar!"""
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


def create_mesh_obj(name: str, bm: bmesh.types.BMesh, mat, parent=None, smooth=False, outline_w=1.0, uv_scale=0.55, auto_uv=True):
    if auto_uv:
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        apply_box_uv(bm, uv_scale=uv_scale)
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    if mat is not None:
        obj.data.materials.append(mat)
    for p in obj.data.polygons:
        p.use_smooth = smooth
    paint_outline_mask(obj, outline_w)
    if parent is not None:
        obj.parent = parent
    return obj


def add_box_to_bm(bm, center, size, rot_euler=(0.0, 0.0, 0.0)):
    m = Matrix.Translation(Vector(center)) @ Euler(rot_euler, "XYZ").to_matrix().to_4x4() @ Matrix.Diagonal((size[0], size[1], size[2], 1.0))
    bmesh.ops.create_cube(bm, size=1.0, matrix=m)


def add_cyl_to_bm(bm, center, r_bot, r_top, h, segs=12, rot_euler=(0.0, 0.0, 0.0)):
    m = Matrix.Translation(Vector(center)) @ Euler(rot_euler, "XYZ").to_matrix().to_4x4()
    bmesh.ops.create_cone(
        bm,
        cap_ends=True,
        cap_tris=False,
        segments=segs,
        radius1=r_bot,
        radius2=r_top,
        depth=h,
        matrix=m,
    )


def add_frustum_tier(bm, z_bot, z_top, bx, by, tx, ty, uv_scale_u=0.62, uv_scale_v=0.72):
    """Satu tingkat atap Limasan Jawa berpinggul dengan UV sejajar lereng atap (baris genteng lurus!)."""
    uv_layer = bm.loops.layers.uv.verify()
    vb = [
        bm.verts.new((-bx, -by, z_bot)),
        bm.verts.new((bx, -by, z_bot)),
        bm.verts.new((bx, by, z_bot)),
        bm.verts.new((-bx, by, z_bot)),
    ]
    vt = [
        bm.verts.new((-tx, -ty, z_top)),
        bm.verts.new((tx, -ty, z_top)),
        bm.verts.new((tx, ty, z_top)),
        bm.verts.new((-tx, ty, z_top)),
    ]
    # 4 bidang lereng atap (urutan CCW menghadap keluar)
    slopes = [
        (vb[0], vb[1], vt[1], vt[0], bx * 2.0, math.hypot(z_top - z_bot, by - ty)),  # Depan (-Y)
        (vb[1], vb[2], vt[2], vt[1], by * 2.0, math.hypot(z_top - z_bot, bx - tx)),  # Timur (+X)
        (vb[2], vb[3], vt[3], vt[2], bx * 2.0, math.hypot(z_top - z_bot, by - ty)),  # Belakang (+Y)
        (vb[3], vb[0], vt[0], vt[3], by * 2.0, math.hypot(z_top - z_bot, bx - tx)),  # Barat (-X)
    ]
    for v0, v1, v2, v3, span_w, slope_l in slopes:
        f = bm.faces.new((v0, v1, v2, v3))
        u_half = (span_w * 0.5) * uv_scale_u
        v_top = slope_l * uv_scale_v
        # Bibir genteng mengarah ke bawah (v=0 di puncak -> v=v_top di cucuran air bawah)
        coords = [(-u_half, v_top), (u_half, v_top), (u_half * 0.45, 0.0), (-u_half * 0.45, 0.0)]
        for loop, uv in zip(f.loops, coords):
            loop[uv_layer].uv = uv
    # Tutup atas & bawah agar kedap bayangan (zero backface leak)
    f_top = bm.faces.new((vt[0], vt[1], vt[2], vt[3]))
    for loop in f_top.loops:
        loop[uv_layer].uv = (loop.vert.co.x * 0.5, loop.vert.co.y * 0.5)
    f_bot = bm.faces.new((vb[3], vb[2], vb[1], vb[0]))
    for loop in f_bot.loops:
        loop[uv_layer].uv = (loop.vert.co.x * 0.5, loop.vert.co.y * 0.5)


def build_house_scene(is_balai: bool, glb_path: Path):
    clear_scene()
    mats = get_materials()
    root = bpy.data.objects.new("BalaiDesaRoot" if is_balai else "RumahLimasanRoot", None)
    bpy.context.collection.objects.link(root)

    # Footprint exact Stage 1 collision (180x110 px = 4.09x2.50m; Balai 210x120 px = 4.77x2.73m)
    w = 4.77 if is_balai else 4.09
    d = 2.73 if is_balai else 2.50
    wall_h = 2.48 if is_balai else 2.24
    plinth_h = 0.42 if is_balai else 0.34
    hw, hd = w * 0.5, d * 0.5

    # 1. Pondasi Umpak Batu Andesit + Tangga Depan (-Y di Blender = +Z Selatan/Kamera di Godot!)
    bm_stone = bmesh.new()
    add_box_to_bm(bm_stone, (0.0, 0.0, plinth_h * 0.5), (w + 0.44, d + 0.44, plinth_h))
    # Bibir atas pondasi sedikit berundak
    add_box_to_bm(bm_stone, (0.0, 0.0, plinth_h - 0.04), (w + 0.52, d + 0.52, 0.09))
    # 2 anak tangga depan di sisi pintu (-Y)
    door_x = 0.0 if is_balai else 0.32
    step_w = 1.85 if is_balai else 1.32
    add_box_to_bm(bm_stone, (door_x, -hd - 0.38, plinth_h * 0.38), (step_w, 0.46, plinth_h * 0.76))
    add_box_to_bm(bm_stone, (door_x, -hd - 0.66, plinth_h * 0.19), (step_w + 0.16, 0.34, plinth_h * 0.38))
    # Umpak batu tiang teras depan
    for px in ([-hw + 0.18, -0.92, 0.92, hw - 0.18] if is_balai else [-hw + 0.25, hw - 0.25]):
        add_cyl_to_bm(bm_stone, (px, -hd - 0.52, 0.15), 0.19, 0.14, 0.30, segs=8)
    create_mesh_obj("PondasiBatu", bm_stone, mats["batu"], root, smooth=False, outline_w=0.95, uv_scale=0.52)

    # 2. Dinding Anyaman Bambu (Gedek)
    bm_wall = bmesh.new()
    add_box_to_bm(bm_wall, (0.0, 0.0, plinth_h + wall_h * 0.5), (w, d, wall_h))
    create_mesh_obj(
        "DindingGedek",
        bm_wall,
        mats["gedek_balai" if is_balai else "gedek"],
        root,
        smooth=False,
        outline_w=1.0,
        uv_scale=0.58,
    )

    # 3. Rangka Kayu Jati Tebal + Siku Penyangga (Konsol) ala Ravenswatch Dark Hills!
    bm_wood = bmesh.new()
    post_w = 0.18 if is_balai else 0.16
    # 4 tiang sudut utama + tiang tengah depan/belakang
    for sx in (-1.0, 1.0):
        for sy in (-1.0, 1.0):
            add_box_to_bm(bm_wood, (sx * (hw + 0.02), sy * (hd + 0.02), plinth_h + wall_h * 0.5), (post_w, post_w, wall_h + 0.08))
            # Siku konsol penyangga atap menjulur keluar (siluet Ravenswatch super khas!)
            add_box_to_bm(
                bm_wood,
                (sx * (hw + 0.18), sy * (hd + 0.18), plinth_h + wall_h - 0.22),
                (0.12, 0.52, 0.14),
                rot_euler=(sy * 0.62, -sx * 0.62, 0.0),
            )
    # Balok datar bawah (sloof), tengah (ring), dan atas (blandar) mengelilingi rumah
    for zb, thick in [(plinth_h + 0.08, 0.12), (plinth_h + wall_h - 0.06, 0.16)]:
        add_box_to_bm(bm_wood, (0.0, -hd - 0.03, zb), (w + 0.24, 0.12, thick))
        add_box_to_bm(bm_wood, (0.0, hd + 0.03, zb), (w + 0.24, 0.12, thick))
        add_box_to_bm(bm_wood, (hw + 0.03, 0.0, zb), (0.12, d + 0.24, thick))
        add_box_to_bm(bm_wood, (-hw - 0.03, 0.0, zb), (0.12, d + 0.24, thick))

    # Tiang teras depan (emperan) & balok penyangga atap emperan!
    porch_posts = [-hw + 0.18, -0.92, 0.92, hw - 0.18] if is_balai else [-hw + 0.25, hw - 0.25]
    for px in porch_posts:
        add_box_to_bm(bm_wood, (px, -hd - 0.52, plinth_h + wall_h * 0.46), (0.14, 0.14, wall_h * 0.88))
        add_box_to_bm(bm_wood, (px, -hd - 0.30, plinth_h + wall_h - 0.14), (0.12, 0.62, 0.14))
    add_box_to_bm(bm_wood, (0.0, -hd - 0.52, plinth_h + wall_h - 0.16), (w + 0.12, 0.14, 0.15))

    # Kusen pintu depan & kusen jendela jeruji (depan + timur menghadap kamera!)
    door_w = 1.24 if is_balai else 0.98
    door_h = 1.88 if is_balai else 1.72
    add_box_to_bm(bm_wood, (door_x, -hd - 0.05, plinth_h + door_h + 0.07), (door_w + 0.24, 0.14, 0.14))
    for sx in (-1.0, 1.0):
        add_box_to_bm(bm_wood, (door_x + sx * (door_w * 0.5 + 0.06), -hd - 0.04, plinth_h + door_h * 0.5), (0.11, 0.12, door_h))

    # Jendela jeruji depan (kiri pintu)
    win_x = -hw * 0.52 if not is_balai else -hw * 0.58
    win_z = plinth_h + 1.18
    add_box_to_bm(bm_wood, (win_x, -hd - 0.05, win_z + 0.40), (0.86, 0.12, 0.09))
    add_box_to_bm(bm_wood, (win_x, -hd - 0.05, win_z - 0.40), (0.90, 0.14, 0.10))
    for bx in (-0.38, -0.18, 0.0, 0.18, 0.38):
        add_box_to_bm(bm_wood, (win_x + bx, -hd - 0.04, win_z), (0.055 if abs(bx) < 0.3 else 0.09, 0.10, 0.78))

    # Jendela jeruji Timur (+X — sangat terlihat dari kamera Tenggara!)
    add_box_to_bm(bm_wood, (hw + 0.06, 0.0, win_z + 0.45), (0.14, 1.04, 0.10))
    add_box_to_bm(bm_wood, (hw + 0.06, 0.0, win_z - 0.45), (0.16, 1.08, 0.11))
    for by in (-0.46, -0.23, 0.0, 0.23, 0.46):
        add_box_to_bm(bm_wood, (hw + 0.06, by, win_z), (0.11, 0.06 if abs(by) < 0.4 else 0.10, 0.88))

    create_mesh_obj("RangkaKayu", bm_wood, mats["kayu"], root, smooth=False, outline_w=0.92, uv_scale=0.65)

    # 4. Bukaan Pintu & Jendela Gelap (tanpa outline tebal agar tajam!)
    bm_door = bmesh.new()
    add_box_to_bm(bm_door, (door_x, -hd - 0.02, plinth_h + door_h * 0.5), (door_w, 0.06, door_h))
    add_box_to_bm(bm_door, (win_x, -hd - 0.02, win_z), (0.76, 0.05, 0.72))
    add_box_to_bm(bm_door, (hw + 0.02, 0.0, win_z), (0.05, 0.92, 0.82))
    create_mesh_obj("BukaanGelap", bm_door, mats["pintu"], root, smooth=False, outline_w=0.0, uv_scale=0.5)

    # 5. Kain Merah Tradisional + Bangku/Rak Herbal Kayu Cerah + Kendi Terakota!
    bm_cloth = bmesh.new()
    if is_balai:
        # Kain hias gantung khas Balai Desa di kiri-kanan tiang depan
        add_box_to_bm(bm_cloth, (-1.42, -hd - 0.54, plinth_h + wall_h - 0.68), (0.34, 0.06, 0.95), rot_euler=(0.06, 0.0, 0.0))
        add_box_to_bm(bm_cloth, (1.42, -hd - 0.54, plinth_h + wall_h - 0.68), (0.34, 0.06, 0.95), rot_euler=(0.06, 0.0, 0.0))
        add_box_to_bm(bm_cloth, (0.0, -hd - 0.54, plinth_h + wall_h - 0.32), (1.76, 0.07, 0.24))
    else:
        add_box_to_bm(bm_cloth, (door_x + 0.36, -hd - 0.07, plinth_h + 1.18), (0.28, 0.05, 0.86), rot_euler=(0.05, 0.0, 0.04))
    create_mesh_obj("KainHiasMerah", bm_cloth, mats["kain"], root, smooth=False, outline_w=0.80, uv_scale=1.0)

    bm_bench = bmesh.new()
    # Bangku/amben kayu di sisi Timur rumah (+X) — ciri desa Jawa yang hidup!
    add_box_to_bm(bm_bench, (hw + 0.42, -0.42, 0.44), (0.52, 1.18, 0.09))
    for ly in (-0.88, 0.04):
        add_box_to_bm(bm_bench, (hw + 0.26, ly, 0.22), (0.09, 0.09, 0.44))
        add_box_to_bm(bm_bench, (hw + 0.58, ly, 0.22), (0.09, 0.09, 0.44))
    create_mesh_obj("BangkuKayu", bm_bench, mats["kayu_cerah"], root, smooth=False, outline_w=0.85, uv_scale=0.8)

    bm_jar = bmesh.new()
    jar_positions = [(-hw * 0.42, -hd - 0.34), (hw * 0.42, -hd - 0.34)] if is_balai else [(hw * 0.38, -hd - 0.28)]
    for jx, jy in jar_positions:
        add_cyl_to_bm(bm_jar, (jx, jy, plinth_h + 0.14), 0.15, 0.21, 0.24, segs=10)
        add_cyl_to_bm(bm_jar, (jx, jy, plinth_h + 0.31), 0.21, 0.10, 0.14, segs=10)
        add_cyl_to_bm(bm_jar, (jx, jy, plinth_h + 0.41), 0.09, 0.13, 0.08, segs=10)
    create_mesh_obj("KendiTerakota", bm_jar, mats["terakota"], root, smooth=True, outline_w=0.85, uv_scale=1.0)

    # 6. ATAP LIMASAN JAWA 2-TINGKAT (DI DALAM NODE TERPISAH `AtapGroup` untuk auto-hide di Godot!)
    atap_group = bpy.data.objects.new("AtapGroup", None)
    bpy.context.collection.objects.link(atap_group)
    atap_group.parent = root

    z_eave = plinth_h + wall_h - 0.14
    z_mid = z_eave + (0.88 if is_balai else 0.72)
    z_peak = z_mid + (1.32 if is_balai else 1.04)

    bm_roof = bmesh.new()
    # Tingkat 1 (Emperan melebar hangat melindungi dinding & teras depan!)
    add_frustum_tier(
        bm_roof,
        z_bot=z_eave - 0.18,
        z_top=z_mid,
        bx=hw + 0.88,
        by=hd + 0.96,
        tx=hw + 0.04,
        ty=hd + 0.08,
        uv_scale_u=0.42,
        uv_scale_v=0.48,
    )
    # Tingkat 2 (Mahkota Limasan utama curam, sedikit menonjol di sambungan undak!)
    add_frustum_tier(
        bm_roof,
        z_bot=z_mid - 0.06,
        z_top=z_peak,
        bx=hw + 0.16,
        by=hd + 0.20,
        tx=hw * (0.48 if is_balai else 0.42),
        ty=0.14,
        uv_scale_u=0.44,
        uv_scale_v=0.52,
    )
    bmesh.ops.recalc_face_normals(bm_roof, faces=bm_roof.faces)
    create_mesh_obj(
        "AtapLimasan",
        bm_roof,
        mats["atap_balai" if is_balai else "atap"],
        atap_group,
        smooth=False,
        outline_w=1.0,
        auto_uv=False,
    )

    # Bubungan kayu jati + 4 usuk jurai sudut + mahkota ujung bubungan (khas arsitektur Jawa!)
    bm_ridge = bmesh.new()
    ridge_len = hw * (0.98 if is_balai else 0.88)
    add_box_to_bm(bm_ridge, (0.0, 0.0, z_peak + 0.09), (ridge_len + 0.28, 0.26, 0.24))
    # Mahkota ujung bubungan menjulang kecil di kiri & kanan
    for sx in (-1.0, 1.0):
        rx = sx * (ridge_len * 0.5 + 0.10)
        add_cyl_to_bm(bm_ridge, (rx, 0.0, z_peak + 0.28), 0.14, 0.05, 0.34, segs=6)
        # List kayu pemanis di puncak undak tengah
        add_box_to_bm(bm_ridge, (0.0, sx * (hd + 0.20), z_mid - 0.04), (w + 0.36, 0.10, 0.10))
    create_mesh_obj("BubunganKayu", bm_ridge, mats["kayu"], atap_group, smooth=False, outline_w=0.95, uv_scale=0.6)

    bpy.ops.export_scene.gltf(
        filepath=str(glb_path),
        export_format="GLB",
        export_materials="EXPORT",
        export_image_format="NONE",
        export_vertex_color="ACTIVE",
        export_all_vertex_colors=True,
        export_attributes=True,
        export_yup=True,
    )
    print("EXPORTED:", glb_path)


def add_curved_tube(bm, points, radii, segs=8):
    """Membangun batang/ruas melengkung organik sepanjang rangkaian titik 3D dengan UV silindris rapi."""
    uv_layer = bm.loops.layers.uv.verify()
    rings = []
    acc_len = 0.0
    lens = [0.0]
    for i in range(1, len(points)):
        acc_len += (points[i] - points[i - 1]).length
        lens.append(acc_len)

    for idx, (pt, rad) in enumerate(zip(points, radii)):
        if idx == 0:
            tang = (points[1] - points[0]).normalized()
        elif idx == len(points) - 1:
            tang = (points[-1] - points[-2]).normalized()
        else:
            tang = (points[idx + 1] - points[idx - 1]).normalized()
        ref = Vector((1.0, 0.0, 0.0)) if abs(tang.x) < 0.85 else Vector((0.0, 1.0, 0.0))
        side = tang.cross(ref).normalized()
        fwd = side.cross(tang).normalized()
        ring = []
        for s in range(segs):
            ang = (s / segs) * math.tau
            p = pt + (side * math.cos(ang) + fwd * math.sin(ang)) * rad
            ring.append(bm.verts.new(p))
        rings.append(ring)

    for r_i in range(len(rings) - 1):
        r0, r1 = rings[r_i], rings[r_i + 1]
        v0_uv = lens[r_i] * 0.55
        v1_uv = lens[r_i + 1] * 0.55
        for s in range(segs):
            sn = (s + 1) % segs
            f = bm.faces.new((r0[s], r0[sn], r1[sn], r1[s]))
            u0 = s / segs
            u1 = (s + 1) / segs
            for loop, uv in zip(f.loops, [(u0, v0_uv), (u1, v0_uv), (u1, v1_uv), (u0, v1_uv)]):
                loop[uv_layer].uv = uv

    # Tutup ujung atas & bawah
    bm.faces.new(list(reversed(rings[0])))
    bm.faces.new(rings[-1])


def add_sculpted_foliage_lobe(bm, center, radii_xyz, seed=1, subdivs=2, rot_euler=(0.0, 0.0, 0.0)):
    """Satu lobus tajuk daun bergaya lukisan Ravenswatch (agak pipih di bawah, tepi organik berlekuk!)."""
    ret = bmesh.ops.create_icosphere(bm, subdivisions=subdivs, radius=1.0)
    verts = ret["verts"]
    rot_m = Euler(rot_euler, "XYZ").to_matrix()
    cx, cy, cz = center
    rx, ry, rz = radii_xyz
    for v in verts:
        p = v.co.copy()
        # Gelombang organik lembut agar siluet lobus tidak bulat bola plastik!
        bump = (
            1.0
            + 0.14 * math.sin(p.x * 3.1 + seed * 1.7) * math.cos(p.y * 2.8 - seed)
            + 0.10 * math.cos(p.z * 3.6 + p.x * 2.1 + seed)
        )
        # Bagian bawah sedikit dipipihkan agar tajuk terasa berteduh (ciri Ravenswatch canopy!)
        if p.z < 0.0:
            p.z *= 0.68
        p = Vector((p.x * rx * bump, p.y * ry * bump, p.z * rz * bump))
        v.co = Vector((cx, cy, cz)) + (rot_m @ p)


def build_tree_scene(glb_path: Path):
    clear_scene()
    mats = get_materials()
    root = bpy.data.objects.new("PohonTropisRoot", None)
    bpy.context.collection.objects.link(root)

    # 1. Batang pohon melengkung gagah + pangkal akar menyatu halus (bukan duri tajam!)
    bm_trunk = bmesh.new()
    trunk_pts = [
        Vector((0.0, 0.0, -0.10)),
        Vector((0.02, -0.01, 0.28)),
        Vector((0.06, -0.03, 0.95)),
        Vector((0.09, -0.02, 1.65)),
        Vector((0.03, 0.02, 2.35)),
        Vector((-0.01, 0.04, 2.85)),
    ]
    trunk_rads = [0.40, 0.31, 0.23, 0.20, 0.17, 0.12]
    add_curved_tube(bm_trunk, trunk_pts, trunk_rads, segs=10)

    # 4 banir akar rapat membulat memeluk tanah
    for a_i in range(4):
        ang = a_i * (math.pi * 0.5) + 0.42
        dx, dy = math.cos(ang), math.sin(ang)
        add_curved_tube(
            bm_trunk,
            [
                Vector((dx * 0.14, dy * 0.14, 0.58)),
                Vector((dx * 0.26, dy * 0.26, 0.22)),
                Vector((dx * 0.38, dy * 0.38, -0.06)),
            ],
            [0.14, 0.12, 0.08],
            segs=7,
        )
    # 3 dahan utama masuk ke tajuk
    branches = [
        ([Vector((0.05, -0.01, 2.05)), Vector((0.48, -0.22, 2.55)), Vector((0.80, -0.35, 2.82))], [0.13, 0.10, 0.06]),
        ([Vector((0.03, 0.02, 2.12)), Vector((-0.50, -0.18, 2.60)), Vector((-0.82, -0.28, 2.85))], [0.13, 0.09, 0.06]),
        ([Vector((0.01, 0.03, 2.20)), Vector((0.06, 0.48, 2.70)), Vector((0.12, 0.78, 2.95))], [0.12, 0.09, 0.06]),
    ]
    for pts, rads in branches:
        add_curved_tube(bm_trunk, pts, rads, segs=7)

    bmesh.ops.recalc_face_normals(bm_trunk, faces=bm_trunk.faces)
    create_mesh_obj("BatangPohon", bm_trunk, mats["kayu"], root, smooth=True, outline_w=0.95, auto_uv=False)

    # 2. Tajuk rimbun menyatu bergaya Ravenswatch (inti lebar + 9 klaster lobus tumpang-tindih rapat!)
    bm_canopy = bmesh.new()
    lobes = [
        # Inti utama lebar menyatukan semua dahan agar tidak pernah terpisah seperti kapas!
        ((0.00, 0.02, 3.05), (1.32, 1.24, 0.76), 5, (0.02, -0.02, 0.0)),
        # Puncak mahkota sedikit miring organik
        ((-0.08, 0.08, 3.68), (1.02, 0.96, 0.66), 11, (0.06, -0.08, 0.25)),
        ((0.45, -0.10, 3.45), (0.86, 0.80, 0.56), 19, (0.05, 0.08, -0.2)),
        # Lingkar dahan tengah rapat tumpang-tindih (40-50% overlap!)
        ((0.88, -0.36, 2.95), (0.92, 0.84, 0.62), 23, (0.08, 0.12, -0.3)),
        ((-0.88, -0.30, 3.00), (0.94, 0.86, 0.64), 37, (-0.06, -0.10, 0.4)),
        ((0.14, 0.86, 3.12), (0.98, 0.88, 0.64), 41, (-0.10, 0.04, 0.1)),
        ((-0.62, 0.62, 2.92), (0.86, 0.80, 0.58), 53, (0.05, -0.08, 0.6)),
        ((0.72, 0.54, 2.90), (0.84, 0.78, 0.56), 67, (-0.05, 0.10, -0.5)),
        ((0.02, -0.78, 2.86), (0.88, 0.76, 0.54), 79, (0.12, 0.02, 0.2)),
    ]
    for c, r, sd, rot in lobes:
        add_sculpted_foliage_lobe(bm_canopy, c, r, seed=sd, subdivs=2, rot_euler=rot)

    bmesh.ops.recalc_face_normals(bm_canopy, faces=bm_canopy.faces)
    apply_box_uv(bm_canopy, uv_scale=0.42)
    # Flat-faceted halus pada subdivs=2 menghasilkan bidang cahaya toon ala lukisan Ravenswatch!
    create_mesh_obj("TajukPohon", bm_canopy, mats["daun_pohon"], root, smooth=True, outline_w=0.92, auto_uv=False)

    bpy.ops.export_scene.gltf(
        filepath=str(glb_path),
        export_format="GLB",
        export_materials="EXPORT",
        export_image_format="NONE",
        export_vertex_color="ACTIVE",
        export_all_vertex_colors=True,
        export_attributes=True,
        export_yup=True,
    )
    print("EXPORTED:", glb_path)


def add_bamboo_spray(bm, origin, base_yaw, n_blades=5, length=1.18, width=0.22):
    """Satu kipas ranting daun bambu runcing melengkung (bukan gumpalan marshmallow!)."""
    for k in range(n_blades):
        frac = (k / max(1, n_blades - 1)) - 0.5  # -0.5 .. +0.5
        yaw = base_yaw + frac * 1.65
        lng = length * (1.0 - abs(frac) * 0.30)
        wid = width * (1.0 - abs(frac) * 0.20)
        arch = 0.24 + (0.14 if abs(frac) < 0.25 else 0.05)
        droop = 0.42 + abs(frac) * 0.16
        add_curved_frond(bm, origin, yaw, lng, wid, arch, droop)


def build_bamboo_scene(glb_path: Path):
    clear_scene()
    mats = get_materials()
    root = bpy.data.objects.new("RumpunBambuRoot", None)
    bpy.context.collection.objects.link(root)

    # 5 batang bambu melengkung anggun dengan ruas (bulges) khas hutan Jawa!
    stalk_specs = [
        # (base_xy, lean_xy, height, r_base)
        ((-0.24, -0.16), (-0.42, -0.35), 4.25, 0.072),
        ((0.26, -0.14), (0.50, -0.28), 4.65, 0.076),
        ((0.02, 0.24), (0.12, 0.56), 4.95, 0.080),
        ((-0.28, 0.22), (-0.54, 0.30), 3.85, 0.066),
        ((0.22, 0.24), (0.44, 0.40), 3.55, 0.064),
    ]
    bm_stalks = bmesh.new()
    bm_leaves = bmesh.new()

    for idx, (bxy, lxy, h, rb) in enumerate(stalk_specs):
        pts = []
        rads = []
        n_steps = 8
        for s in range(n_steps + 1):
            t = s / n_steps
            curve = t * t * 1.15
            px = bxy[0] + lxy[0] * curve
            py = bxy[1] + lxy[1] * curve
            pz = -0.05 + h * t
            pts.append(Vector((px, py, pz)))
            # Tonjolan halus ruas bambu di tiap segmen
            rad = rb * (1.0 - 0.42 * t) * (1.16 if (s in (2, 4, 6)) else 1.0)
            rads.append(rad)
        add_curved_tube(bm_stalks, pts, rads, segs=6)

        # 3 kipas daun bambu tipis bertingkat sepanjang bagian atas tiap batang!
        ang_out = math.atan2(lxy[1], lxy[0])
        add_bamboo_spray(bm_leaves, pts[-1], ang_out, n_blades=5, length=1.22, width=0.22)
        add_bamboo_spray(bm_leaves, pts[-2], ang_out + 0.55, n_blades=4, length=1.08, width=0.20)
        add_bamboo_spray(bm_leaves, pts[-3], ang_out - 0.65, n_blades=4, length=0.96, width=0.18)

    bmesh.ops.recalc_face_normals(bm_stalks, faces=bm_stalks.faces)
    create_mesh_obj("BatangBambu", bm_stalks, mats["bambu"], root, smooth=True, outline_w=0.85, auto_uv=False)

    bmesh.ops.recalc_face_normals(bm_leaves, faces=bm_leaves.faces)
    create_mesh_obj("DaunBambu", bm_leaves, mats["daun_bambu"], root, smooth=True, outline_w=0.72, auto_uv=False)
    obj_l = bpy.data.objects["DaunBambu"]
    sol = obj_l.modifiers.new(name="Solidify", type="SOLIDIFY")
    sol.thickness = 0.028
    sol.offset = 0.0
    bpy.context.view_layer.objects.active = obj_l
    bpy.ops.object.modifier_apply(modifier="Solidify")
    paint_outline_mask(obj_l, 0.72)

    bpy.ops.export_scene.gltf(
        filepath=str(glb_path),
        export_format="GLB",
        export_materials="EXPORT",
        export_image_format="NONE",
        export_vertex_color="ACTIVE",
        export_all_vertex_colors=True,
        export_attributes=True,
        export_yup=True,
    )
    print("EXPORTED:", glb_path)


def add_curved_frond(bm, origin, yaw, length, width, arch_h, droop_z):
    """Satu pelepah daun pisang / pakis tropis melengkung dengan tulang tengah (bervolume & terbaca dari atas!)."""
    uv_layer = bm.loops.layers.uv.verify()
    ca, sa = math.cos(yaw), math.sin(yaw)
    n_seg = 5
    rows = []
    for i in range(n_seg + 1):
        t = i / n_seg
        r = t * length
        # Lengkungan naik lalu melengkung turun anggun di ujung
        z = arch_h * math.sin(t * math.pi * 0.78) - droop_z * (t * t)
        w = width * math.sin(t * math.pi) * (1.0 - 0.15 * t)
        w = max(w, 0.03)
        center = origin + Vector((ca * r, sa * r, z))
        side = Vector((-sa, ca, 0.0))
        # Lipatan V ringan (tulang daun tengah sedikit lebih rendah / tegas)
        v_l = bm.verts.new(center - side * w + Vector((0.0, 0.0, 0.04 * (1.0 - t))))
        v_m = bm.verts.new(center)
        v_r = bm.verts.new(center + side * w + Vector((0.0, 0.0, 0.04 * (1.0 - t))))
        rows.append((v_l, v_m, v_r, t))

    # Buat bidang atas & bawah tipis (double-sided solid tipis) agar aman dari culling di segala sudut!
    for i in range(n_seg):
        l0, m0, r0, t0 = rows[i]
        l1, m1, r1, t1 = rows[i + 1]
        for quad, uvs in [
            ((l0, m0, m1, l1), [(0.0, t0), (0.5, t0), (0.5, t1), (0.0, t1)]),
            ((m0, r0, r1, m1), [(0.5, t0), (1.0, t0), (1.0, t1), (0.5, t1)]),
        ]:
            f = bm.faces.new(quad)
            for loop, uv in zip(f.loops, uvs):
                loop[uv_layer].uv = uv


def build_banana_shrub_scene(glb_path: Path):
    clear_scene()
    mats = get_materials()
    root = bpy.data.objects.new("SemakPisangRoot", None)
    bpy.context.collection.objects.link(root)

    bm = bmesh.new()
    # Batang semu rumpun pisang/keladi di tengah + 8 pelepah daun lebar 2 tingkat!
    add_cyl_to_bm(bm, (0.0, 0.0, 0.26), 0.20, 0.14, 0.54, segs=8)
    # 5 pelepah bawah lebar melengkung
    for k in range(5):
        yaw = (k / 5.0) * math.tau + 0.18
        add_curved_frond(bm, Vector((0.0, 0.0, 0.24)), yaw, 1.25 + (k % 2) * 0.15, 0.34, 0.85, 0.42)
    # 4 pelepah atas lebih tegak menjulang
    for k in range(4):
        yaw = (k / 4.0) * math.tau + 0.62
        add_curved_frond(bm, Vector((0.0, 0.0, 0.42)), yaw, 1.05, 0.28, 1.15, 0.24)

    create_mesh_obj("SemakPisang", bm, mats["daun_pisang"], root, smooth=True, outline_w=0.80, auto_uv=False)
    obj = bpy.data.objects["SemakPisang"]
    sol = obj.modifiers.new(name="Solidify", type="SOLIDIFY")
    sol.thickness = 0.032
    sol.offset = 0.0
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.modifier_apply(modifier="Solidify")
    paint_outline_mask(obj, 0.80)

    bpy.ops.export_scene.gltf(
        filepath=str(glb_path),
        export_format="GLB",
        export_materials="EXPORT",
        export_image_format="NONE",
        export_vertex_color="ACTIVE",
        export_all_vertex_colors=True,
        export_attributes=True,
        export_yup=True,
    )
    print("EXPORTED:", glb_path)


def render_showcase_preview():
    """Render 1 papan pratinjau EEVEE BERTEKSTUR (Azimut +40°, Elevasi 38°) dari kelima aset GLB baru!"""
    clear_scene()
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_EEVEE"
    sc.render.resolution_x = 1280
    sc.render.resolution_y = 720
    sc.view_settings.view_transform = "Standard"

    mats = get_materials()
    mat_by_name = {m.name: m for m in mats.values()}
    mat_ground = make_mat("M_GroundPrev", "#B5BA7A", "tex_tanah_desa.png")
    bm_g = bmesh.new()
    add_box_to_bm(bm_g, (0.0, 0.0, -0.05), (42.0, 30.0, 0.10))
    create_mesh_obj("GroundPrev", bm_g, mat_ground, None, smooth=False, outline_w=0.0, uv_scale=0.14)

    placements = [
        ("rumah_limasan_jawa.glb", (-5.5, 0.5, 0.0)),
        ("balai_desa_jawa.glb", (0.2, 0.8, 0.0)),
        ("pohon_tropis_jawa.glb", (5.0, 0.6, 0.0)),
        ("rumpun_bambu_jawa.glb", (7.4, -1.2, 0.0)),
        ("semak_pisang_jawa.glb", (-2.6, -2.6, 0.0)),
    ]
    for fname, loc in placements:
        before = set(bpy.data.objects)
        bpy.ops.import_scene.gltf(filepath=str(OUT_DIR / fname))
        added = [o for o in bpy.data.objects if o not in before]
        for o in added:
            if o.parent is None:
                o.location = Vector(loc)
            if o.type == "MESH":
                for idx, slot in enumerate(o.material_slots):
                    if slot.material is None:
                        continue
                    base_nm = slot.material.name.split(".")[0]
                    if base_nm in mat_by_name:
                        o.data.materials[idx] = mat_by_name[base_nm]

    # Matahari sore hangat + langit lembut
    world = bpy.data.worlds.new("PrevWorld")
    sc.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    if bg:
        bg.inputs[0].default_value = (0.34, 0.30, 0.22, 1.0)
        bg.inputs[1].default_value = 0.72

    sun_d = bpy.data.lights.new("Sun", type="SUN")
    sun_d.energy = 3.2
    sun_d.color = (1.0, 0.90, 0.72)
    sun = bpy.data.objects.new("Sun", sun_d)
    bpy.context.collection.objects.link(sun)
    sun.rotation_euler = Euler((math.radians(48), math.radians(-18), math.radians(-38)), "XYZ")

    cam_d = bpy.data.cameras.new("Cam")
    cam_d.lens = 52.0
    cam = bpy.data.objects.new("Cam", cam_d)
    bpy.context.collection.objects.link(cam)
    sc.camera = cam
    az = math.radians(40.0)
    el = math.radians(38.0)
    dist = 25.5
    focus = Vector((1.2, -0.3, 1.7))
    cdir = Vector((math.cos(el) * math.sin(az), -math.cos(el) * math.cos(az), math.sin(el)))
    cam.location = focus + cdir * dist
    cam.rotation_euler = (focus - cam.location).to_track_quat("-Z", "Y").to_euler()

    out_png = PREV_DIR / "10c_pratinjau_aset_3d_paket2.png"
    sc.render.filepath = str(out_png)
    bpy.ops.render.render(write_still=True)
    print("RENDERED_PREVIEW:", out_png)


def main():
    build_house_scene(False, OUT_DIR / "rumah_limasan_jawa.glb")
    build_house_scene(True, OUT_DIR / "balai_desa_jawa.glb")
    build_tree_scene(OUT_DIR / "pohon_tropis_jawa.glb")
    build_bamboo_scene(OUT_DIR / "rumpun_bambu_jawa.glb")
    build_banana_shrub_scene(OUT_DIR / "semak_pisang_jawa.glb")
    render_showcase_preview()


if __name__ == "__main__":
    main()
