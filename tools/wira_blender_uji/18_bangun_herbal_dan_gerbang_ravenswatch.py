"""
18_bangun_herbal_dan_gerbang_ravenswatch.py
Membangun 6 arketipe 3D Tanaman Herbal Jawa (mencakup seluruh 14 titik herbal Stage 1)
+ 3 bangunan/reruntuhan khas Jawa Timur abad XI (Kahuripan) bergaya Ravenswatch:

  Herbal (`assets/stage1_3d/herbal/`):
    1. herbal_rimpang.glb         (kunyit, temulawak, jahe_merah, kencur)
    2. herbal_rumput_tinggi.glb   (serai_wangi, akar_alang_alang)
    3. herbal_bunga_semak.glb     (bunga_melati, sambiloto, meniran)
    4. herbal_daun_jantung.glb    (daun_sirih, pegagan)
    5. herbal_asam_jawa.glb       (asam_jawa)
    6. herbal_kecubung_toksik.glb (biji_kecubung !TOKSIK — bunga terompet + buah berduri!)

  Gerbang & Reruntuhan (`assets/stage1_3d/lingkungan/`):
    7. gerbang_desa_jawa.glb      (Gerbang Desa atap Limasan 2-undak + konsol jati + kain merah)
    8. candi_bentar_jawa.glb      (Gapura Candi Bentar Jawa Kuno berundak + simbar + puncak ratna)
    9. reruntuhan_candi_jawa.glb  (Pilar candi patah berlumut + bongkah batu jatuh untuk Hutan Barat Laut)

Husada Girah · 13 Desember 2026
"""

import math
from pathlib import Path
import bpy
import bmesh
from mathutils import Vector, Matrix, Euler

TEX_DIR = Path(r"c:\Calon Arang\assets\stage1_3d\tekstur")
HERB_DIR = Path(r"c:\Calon Arang\assets\stage1_3d\herbal")
ENV_DIR = Path(r"c:\Calon Arang\assets\stage1_3d\lingkungan")
PREV_DIR = Path(r"c:\Calon Arang\docs\studi_blender_jalur1")
HERB_DIR.mkdir(parents=True, exist_ok=True)
ENV_DIR.mkdir(parents=True, exist_ok=True)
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
    bsdf.inputs["Roughness"].default_value = 0.92
    if "Specular IOR Level" in bsdf.inputs:
        bsdf.inputs["Specular IOR Level"].default_value = 0.04
    if tex_file and (TEX_DIR / tex_file).exists():
        tex_node = nt.nodes.new("ShaderNodeTexImage")
        tex_node.image = bpy.data.images.load(str(TEX_DIR / tex_file), check_existing=True)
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
    ca = mesh.color_attributes.new(name="Color", type="BYTE_COLOR", domain="POINT")
    for v in mesh.vertices:
        ca.data[v.index].color = (weight, weight, weight, 1.0)
    mesh.color_attributes.active_color = ca
    mesh.color_attributes.render_color_index = 0
    mesh.update()


def create_obj(name, bm, mat, parent=None, smooth=True, outline_w=0.90, uv_scale=0.65, auto_uv=True, solidify=0.0):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if auto_uv:
        apply_box_uv(bm, uv_scale=uv_scale)
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    obj.data.materials.append(mat)
    for p in obj.data.polygons:
        p.use_smooth = smooth
    if solidify > 0.0:
        sol = obj.modifiers.new("Solidify", "SOLIDIFY")
        sol.thickness = solidify
        sol.offset = 0.0
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.modifier_apply(modifier="Solidify")
    paint_outline_mask(obj, outline_w)
    if parent is not None:
        obj.parent = parent
    return obj


def add_box(bm, center, size, rot_euler=(0.0, 0.0, 0.0)):
    m = Matrix.Translation(Vector(center)) @ Euler(rot_euler, "XYZ").to_matrix().to_4x4() @ Matrix.Diagonal((size[0], size[1], size[2], 1.0))
    bmesh.ops.create_cube(bm, size=1.0, matrix=m)


def add_cyl(bm, center, r_bot, r_top, h, segs=10, rot_euler=(0.0, 0.0, 0.0)):
    m = Matrix.Translation(Vector(center)) @ Euler(rot_euler, "XYZ").to_matrix().to_4x4()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=segs, radius1=r_bot, radius2=r_top, depth=h, matrix=m)


def add_ellip(bm, center, radii, rot_euler=(0.0, 0.0, 0.0), subdivs=2):
    ret = bmesh.ops.create_icosphere(bm, subdivisions=subdivs, radius=1.0)
    rm = Euler(rot_euler, "XYZ").to_matrix()
    c = Vector(center)
    rx, ry, rz = radii
    for v in ret["verts"]:
        v.co = c + (rm @ Vector((v.co.x * rx, v.co.y * ry, v.co.z * rz)))


def add_leaf_blade(bm, origin, yaw, length, width, arch_h, droop_z, n_seg=5):
    uv_layer = bm.loops.layers.uv.verify()
    ca, sa = math.cos(yaw), math.sin(yaw)
    rows = []
    for i in range(n_seg + 1):
        t = i / n_seg
        r = t * length
        z = arch_h * math.sin(t * math.pi * 0.78) - droop_z * (t * t)
        w = max(0.015, width * math.sin(t * math.pi) * (1.0 - 0.12 * t))
        c = origin + Vector((ca * r, sa * r, z))
        side = Vector((-sa, ca, 0.0))
        vl = bm.verts.new(c - side * w + Vector((0, 0, 0.025 * (1.0 - t))))
        vm = bm.verts.new(c)
        vr = bm.verts.new(c + side * w + Vector((0, 0, 0.025 * (1.0 - t))))
        rows.append((vl, vm, vr, t))
    for i in range(n_seg):
        l0, m0, r0, t0 = rows[i]
        l1, m1, r1, t1 = rows[i + 1]
        for q, uvs in [
            ((l0, m0, m1, l1), [(0.0, t0), (0.5, t0), (0.5, t1), (0.0, t1)]),
            ((m0, r0, r1, m1), [(0.5, t0), (1.0, t0), (1.0, t1), (0.5, t1)]),
        ]:
            f = bm.faces.new(q)
            for lp, uv in zip(f.loops, uvs):
                lp[uv_layer].uv = uv


def add_frustum_roof_tier(bm, z_bot, z_top, bx, by, tx, ty, uv_u=0.45, uv_v=0.52):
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
    slopes = [
        (vb[0], vb[1], vt[1], vt[0], bx * 2.0, math.hypot(z_top - z_bot, by - ty)),
        (vb[1], vb[2], vt[2], vt[1], by * 2.0, math.hypot(z_top - z_bot, bx - tx)),
        (vb[2], vb[3], vt[3], vt[2], bx * 2.0, math.hypot(z_top - z_bot, by - ty)),
        (vb[3], vb[0], vt[0], vt[3], by * 2.0, math.hypot(z_top - z_bot, bx - tx)),
    ]
    for v0, v1, v2, v3, sw, sl in slopes:
        f = bm.faces.new((v0, v1, v2, v3))
        uh, vt_uv = (sw * 0.5) * uv_u, sl * uv_v
        for lp, uv in zip(f.loops, [(-uh, vt_uv), (uh, vt_uv), (uh * 0.48, 0.0), (-uh * 0.48, 0.0)]):
            lp[uv_layer].uv = uv
    bm.faces.new((vt[0], vt[1], vt[2], vt[3]))
    bm.faces.new((vb[3], vb[2], vb[1], vb[0]))


def export_glb(path: Path):
    bpy.ops.export_scene.gltf(
        filepath=str(path),
        export_format="GLB",
        export_materials="EXPORT",
        export_image_format="NONE",
        export_vertex_color="ACTIVE",
        export_all_vertex_colors=True,
        export_attributes=True,
        export_yup=True,
    )
    print("EXPORTED:", path)


# ==============================================================================
# A. 6 ARKETIPE TANAMAN HERBAL JAWA
# ==============================================================================
def build_herb_rimpang(path: Path):
    """Kunyit, Temulawak, Jahe Merah, Kencur: umbi rimpang mencuat + daun lebar + bunga obor."""
    clear_scene()
    m_leaf = make_mat("M_DaunHerbal", "#5B8E3E")
    m_acc = make_mat("M_AksenHerbal", "#E5A429")
    m_stem = make_mat("M_BatangHerbal", "#7B5B3B")
    root = bpy.data.objects.new("HerbalRimpangRoot", None)
    bpy.context.collection.objects.link(root)

    # Gundukan tanah tipis di dasar
    bm_soil = bmesh.new()
    add_ellip(bm_soil, (0, 0, 0.05), (0.44, 0.40, 0.09), subdivs=1)
    create_obj("Rimpang_Dasar", bm_soil, m_stem, root, smooth=True, outline_w=0.6)

    # 7 daun rimpang lebar melengkung menjulang
    bm_leaf = bmesh.new()
    for k in range(7):
        yaw = (k / 7.0) * math.tau + 0.2
        add_leaf_blade(bm_leaf, Vector((0, 0, 0.10)), yaw, 0.68 + (k % 2) * 0.14, 0.19, 0.56 + (k % 3) * 0.09, 0.16)
    create_obj("Rimpang_Daun", bm_leaf, m_leaf, root, smooth=True, outline_w=0.85, auto_uv=False, solidify=0.022)

    # Umbi rimpang beruas menyembul di sisi depan + 2 kuncup bunga obor di tengah!
    bm_acc = bmesh.new()
    for c, r, rot in [
        ((-0.14, -0.22, 0.09), (0.14, 0.08, 0.07), (0.1, 0.15, 0.4)),
        ((0.10, -0.24, 0.08), (0.12, 0.075, 0.065), (-0.1, -0.1, -0.35)),
        ((0.0, -0.16, 0.11), (0.11, 0.09, 0.08), (0, 0, 0.1)),
    ]:
        add_ellip(bm_acc, c, r, rot, subdivs=1)
    # 2 bunga obor khas jahe/kunyit/temulawak di pusat rumpun
    for bx, by, bh in [(0.02, 0.02, 0.52), (-0.12, 0.08, 0.42)]:
        add_cyl(bm_acc, (bx, by, bh * 0.5), 0.035, 0.055, bh * 0.6, segs=7)
        add_ellip(bm_acc, (bx, by, bh), (0.095, 0.095, 0.17), subdivs=2)
    create_obj("Rimpang_Aksen", bm_acc, m_acc, root, smooth=True, outline_w=0.90)
    export_glb(path)


def build_herb_rumput_tinggi(path: Path):
    """Serai Wangi & Akar Alang-Alang: rumpun batang serai pucat + helai menjuntai + malai bulu."""
    clear_scene()
    m_leaf = make_mat("M_DaunHerbal", "#6C9A42")
    m_acc = make_mat("M_AksenHerbal", "#E9DFB8")
    m_stem = make_mat("M_BatangHerbal", "#C8C294")
    root = bpy.data.objects.new("HerbalRumputRoot", None)
    bpy.context.collection.objects.link(root)

    # Batang pangkal serai membulat di dasar
    bm_st = bmesh.new()
    for k in range(5):
        a = (k / 5.0) * math.tau
        add_cyl(bm_st, (math.cos(a) * 0.09, math.sin(a) * 0.09, 0.16), 0.065, 0.035, 0.34, segs=7, rot_euler=(math.sin(a) * 0.15, -math.cos(a) * 0.15, 0))
    create_obj("Rumput_Batang", bm_st, m_stem, root, smooth=True, outline_w=0.75)

    # 12 helai rumput panjang melengkung seperti air mancur
    bm_lf = bmesh.new()
    for k in range(12):
        yaw = (k / 12.0) * math.tau + (k % 2) * 0.12
        add_leaf_blade(bm_lf, Vector((0, 0, 0.20)), yaw, 0.78 + (k % 3) * 0.10, 0.075, 0.68 + (k % 2) * 0.16, 0.34)
    create_obj("Rumput_Daun", bm_lf, m_leaf, root, smooth=True, outline_w=0.78, auto_uv=False, solidify=0.018)

    # 3 malai bunga ilalang / pucuk wangi menjulang di puncak
    bm_acc = bmesh.new()
    for x, y, h, tilt in [(0.0, 0.0, 0.88, 0.10), (0.14, -0.10, 0.76, -0.18), (-0.13, 0.09, 0.72, 0.16)]:
        add_cyl(bm_acc, (x * 0.5, y * 0.5, h * 0.45), 0.02, 0.015, h * 0.75, segs=6, rot_euler=(tilt, -tilt, 0))
        add_ellip(bm_acc, (x, y, h), (0.065, 0.065, 0.20), (tilt, -tilt, 0), subdivs=2)
    create_obj("Rumput_Malai", bm_acc, m_acc, root, smooth=True, outline_w=0.82)
    export_glb(path)


def build_herb_bunga_semak(path: Path):
    """Bunga Melati, Sambiloto, Meniran: perdu hijau gelap rapi + 7 bintang bunga cerah."""
    clear_scene()
    m_leaf = make_mat("M_DaunHerbal", "#3E7034")
    m_acc = make_mat("M_AksenHerbal", "#F8F4E6")
    m_stem = make_mat("M_BatangHerbal", "#5F4429")
    root = bpy.data.objects.new("HerbalBungaRoot", None)
    bpy.context.collection.objects.link(root)

    bm_st = bmesh.new()
    add_cyl(bm_st, (0, 0, 0.14), 0.07, 0.05, 0.28, segs=7)
    create_obj("Bunga_Batang", bm_st, m_stem, root, smooth=True, outline_w=0.70)

    # 5 klaster daun pahatan organik
    bm_lf = bmesh.new()
    for c, r in [
        ((0, 0, 0.34), (0.36, 0.34, 0.24)),
        ((-0.24, -0.14, 0.25), (0.26, 0.24, 0.19)),
        ((0.25, -0.12, 0.26), (0.26, 0.23, 0.19)),
        ((0.02, 0.24, 0.28), (0.28, 0.24, 0.20)),
        ((-0.14, 0.18, 0.22), (0.22, 0.20, 0.17)),
    ]:
        add_ellip(bm_lf, c, r, subdivs=2)
    create_obj("Bunga_Daun", bm_lf, m_leaf, root, smooth=True, outline_w=0.88)

    # 7 bunga bintang 5-kelopak mencolok di permukaan atas semak!
    bm_acc = bmesh.new()
    flower_pos = [
        (0.0, 0.0, 0.56),
        (-0.24, -0.16, 0.42),
        (0.26, -0.14, 0.43),
        (0.04, 0.25, 0.45),
        (-0.14, 0.16, 0.39),
        (0.14, 0.14, 0.48),
        (-0.04, -0.26, 0.36),
    ]
    for fx, fy, fz in flower_pos:
        add_ellip(bm_acc, (fx, fy, fz), (0.045, 0.045, 0.035), subdivs=1)
        for p in range(5):
            a = (p / 5.0) * math.tau + fx * 3.0
            add_ellip(bm_acc, (fx + math.cos(a) * 0.075, fy + math.sin(a) * 0.075, fz - 0.01), (0.055, 0.035, 0.025), (0, 0, a), subdivs=1)
    create_obj("Bunga_Kelopak", bm_acc, m_acc, root, smooth=True, outline_w=0.80)
    export_glb(path)


def build_herb_daun_jantung(path: Path):
    """Daun Sirih & Pegagan: pancang rambat kayu kecil + roset 9 daun hati lebar mengilap."""
    clear_scene()
    m_leaf = make_mat("M_DaunHerbal", "#4D8A3B")
    m_acc = make_mat("M_AksenHerbal", "#9CD45A")
    m_stem = make_mat("M_BatangHerbal", "#6C4C2C")
    root = bpy.data.objects.new("HerbalDaunJantungRoot", None)
    bpy.context.collection.objects.link(root)

    # Pancang bambu/kayu rambat kecil (khas tanaman sirih Jawa!)
    bm_st = bmesh.new()
    add_cyl(bm_st, (0.0, 0.0, 0.42), 0.055, 0.04, 0.86, segs=7, rot_euler=(0.06, -0.05, 0))
    create_obj("Sirih_Pancang", bm_st, m_stem, root, smooth=True, outline_w=0.85)

    # 9 helai daun lebar bentuk hati merambat dari dasar hingga puncak pancang
    bm_lf = bmesh.new()
    for k in range(6):
        yaw = (k / 6.0) * math.tau
        add_leaf_blade(bm_lf, Vector((0, 0, 0.14)), yaw, 0.56, 0.24, 0.22, 0.14, n_seg=4)
    for k in range(4):
        yaw = (k / 4.0) * math.tau + 0.45
        add_leaf_blade(bm_lf, Vector((0, 0, 0.42 + k * 0.08)), yaw, 0.42, 0.20, 0.16, 0.12, n_seg=4)
    create_obj("Sirih_Daun", bm_lf, m_leaf, root, smooth=True, outline_w=0.85, auto_uv=False, solidify=0.022)

    # Pucuk daun muda cerah di puncak & keliling agar gampang dikenali dari atas!
    bm_acc = bmesh.new()
    for k in range(3):
        yaw = (k / 3.0) * math.tau + 0.2
        add_leaf_blade(bm_acc, Vector((0, 0, 0.72)), yaw, 0.30, 0.14, 0.16, 0.06, n_seg=3)
    create_obj("Sirih_Pucuk", bm_acc, m_acc, root, smooth=True, outline_w=0.82, auto_uv=False, solidify=0.020)
    export_glb(path)


def build_herb_asam_jawa(path: Path):
    """Asam Jawa: anakan pohon perdu berbatang ramping + tajuk pipih + 6 polong asam menggantung."""
    clear_scene()
    m_leaf = make_mat("M_DaunHerbal", "#568339")
    m_acc = make_mat("M_AksenHerbal", "#B67032")
    m_stem = make_mat("M_BatangHerbal", "#694526")
    root = bpy.data.objects.new("HerbalAsamRoot", None)
    bpy.context.collection.objects.link(root)

    bm_st = bmesh.new()
    add_cyl(bm_st, (0, 0, 0.28), 0.08, 0.055, 0.58, segs=7)
    add_cyl(bm_st, (-0.16, -0.08, 0.58), 0.045, 0.03, 0.36, segs=6, rot_euler=(0.25, -0.55, 0))
    add_cyl(bm_st, (0.18, 0.06, 0.60), 0.045, 0.03, 0.38, segs=6, rot_euler=(-0.18, 0.52, 0))
    create_obj("Asam_Batang", bm_st, m_stem, root, smooth=True, outline_w=0.85)

    bm_lf = bmesh.new()
    for c, r in [
        ((0, 0, 0.80), (0.44, 0.42, 0.22)),
        ((-0.30, -0.14, 0.68), (0.32, 0.28, 0.17)),
        ((0.32, 0.10, 0.70), (0.32, 0.28, 0.17)),
        ((0.04, -0.26, 0.66), (0.28, 0.25, 0.15)),
    ]:
        add_ellip(bm_lf, c, r, subdivs=2)
    create_obj("Asam_Tajuk", bm_lf, m_leaf, root, smooth=True, outline_w=0.88)

    # 6 polong asam jawa cokelat hangat menggantung jelas di tepi tajuk!
    bm_acc = bmesh.new()
    for k in range(6):
        a = (k / 6.0) * math.tau + 0.3
        px, py = math.cos(a) * 0.36, math.sin(a) * 0.34
        add_ellip(bm_acc, (px, py, 0.56), (0.055, 0.055, 0.13), (0.28 * math.sin(a), -0.28 * math.cos(a), a), subdivs=1)
        add_ellip(bm_acc, (px * 1.08, py * 1.08, 0.44), (0.050, 0.050, 0.09), (0.40 * math.sin(a), -0.40 * math.cos(a), a), subdivs=1)
    create_obj("Asam_Polong", bm_acc, m_acc, root, smooth=True, outline_w=0.85)
    export_glb(path)


def build_herb_kecubung_toksik(path: Path):
    """Kecubung Gunung (!TOKSIK): daun hijau-ungu gelap + 3 bunga terompet besar + 3 buah berduri!"""
    clear_scene()
    m_leaf = make_mat("M_DaunToksik", "#314F42")
    m_acc = make_mat("M_AksenHerbal", "#C98EF2")
    m_pod = make_mat("M_DuriKecubung", "#5C356B")
    m_stem = make_mat("M_BatangHerbal", "#452D42")
    root = bpy.data.objects.new("HerbalKecubungRoot", None)
    bpy.context.collection.objects.link(root)

    bm_st = bmesh.new()
    add_cyl(bm_st, (0, 0, 0.22), 0.075, 0.05, 0.45, segs=7)
    create_obj("Kecubung_Batang", bm_st, m_stem, root, smooth=True, outline_w=0.85)

    # 7 daun lebar gelap berujung lancip
    bm_lf = bmesh.new()
    for k in range(7):
        yaw = (k / 7.0) * math.tau + 0.15
        add_leaf_blade(bm_lf, Vector((0, 0, 0.22)), yaw, 0.62, 0.23, 0.34, 0.20, n_seg=4)
    create_obj("Kecubung_Daun", bm_lf, m_leaf, root, smooth=True, outline_w=0.90, auto_uv=False, solidify=0.024)

    # 3 bunga terompet kecubung besar menggantung miring (siluet ikonik berbahaya!)
    bm_acc = bmesh.new()
    for k in range(3):
        a = (k / 3.0) * math.tau + 0.55
        cx, cy = math.cos(a) * 0.28, math.sin(a) * 0.28
        rot = (math.sin(a) * 0.55, -math.cos(a) * 0.55, a)
        # Corong terompet melebar ke luar
        add_cyl(bm_acc, (cx, cy, 0.58), 0.17, 0.04, 0.34, segs=8, rot_euler=rot)
        add_ellip(bm_acc, (cx * 1.18, cy * 1.18, 0.47), (0.16, 0.16, 0.06), rot, subdivs=1)
    create_obj("Kecubung_Terompet", bm_acc, m_acc, root, smooth=True, outline_w=0.90)

    # 3 buah kecubung bulat berduri tajam (ciri khas botani Datura!)
    bm_pod = bmesh.new()
    for k in range(3):
        a = (k / 3.0) * math.tau + 1.55
        px, py, pz = math.cos(a) * 0.24, math.sin(a) * 0.24, 0.42
        add_ellip(bm_pod, (px, py, pz), (0.11, 0.11, 0.11), subdivs=1)
        for sp in range(6):
            sa = (sp / 6.0) * math.tau
            add_cyl(bm_pod, (px + math.cos(sa) * 0.11, py + math.sin(sa) * 0.11, pz + 0.03), 0.025, 0.004, 0.09, segs=5, rot_euler=(math.sin(sa) * 1.1, -math.cos(sa) * 1.1, 0))
    create_obj("Kecubung_Duri", bm_pod, m_pod, root, smooth=False, outline_w=0.88)
    export_glb(path)


# ==============================================================================
# B. GERBANG DESA, GAPURA CANDI BENTAR & RERUNTUHAN CANDI JAWA KUNO
# ==============================================================================
def build_village_gate_glb(path: Path):
    """Gerbang Desa Dukuh Wates: portal kayu jati + umpak batu + atap Limasan 2-undak + kain merah."""
    clear_scene()
    m_wood = make_mat("M_KayuUkir", "#C9A582", "tex_kayu_ukir.png")
    m_stone = make_mat("M_BatuCandi", "#E0DDD4", "tex_batu_candi.png")
    m_roof = make_mat("M_AtapGenteng", "#E8B084", "tex_atap_ijuk_genteng.png")
    m_red = make_mat("M_KainMerah", "#B83828")
    root = bpy.data.objects.new("GerbangDesaRoot", None)
    bpy.context.collection.objects.link(root)

    # 1. Umpak batu andesit berundak di kedua tiang (x = +-2.15 m, bersih dari lubang jalan 3.8 m!)
    bm_st = bmesh.new()
    for sx in (-1.0, 1.0):
        px = sx * 2.18
        add_box(bm_st, (px, 0.0, 0.22), (0.96, 1.02, 0.44))
        add_box(bm_st, (px, 0.0, 0.56), (0.76, 0.82, 0.28))
        # Tonggak batu pengawal kecil di sisi luar gerbang
        add_box(bm_st, (px + sx * 0.72, -0.35, 0.34), (0.36, 0.36, 0.68))
        add_cyl(bm_st, (px + sx * 0.72, -0.35, 0.76), 0.19, 0.08, 0.20, segs=6)
    create_obj("Gerbang_Batu", bm_st, m_stone, root, smooth=False, outline_w=0.95, uv_scale=0.52)

    # 2. Tiang jati tebal, balok ambang ganda & 4 siku konsol Ravenswatch!
    bm_w = bmesh.new()
    for sx in (-1.0, 1.0):
        px = sx * 2.18
        # Sepasang tiang kembar depan-belakang per sisi agar megah dari sudut 38°!
        for sy in (-0.24, 0.24):
            add_box(bm_w, (px, sy, 1.72), (0.28, 0.24, 2.38))
        # Balok pengikat silang tiang
        add_box(bm_w, (px, 0.0, 1.50), (0.34, 0.76, 0.18))
        add_box(bm_w, (px, 0.0, 2.68), (0.42, 0.92, 0.26))
        # Siku konsol diagonal penyangga atap menjulur ke dalam & keluar
        add_box(bm_w, (px - sx * 0.42, 0.0, 2.34), (0.16, 0.26, 0.82), rot_euler=(0.0, sx * 0.72, 0.0))
        add_box(bm_w, (px + sx * 0.38, 0.0, 2.40), (0.16, 0.26, 0.72), rot_euler=(0.0, -sx * 0.68, 0.0))
    # Balok ambang atas ganda membentang 5.4 m
    add_box(bm_w, (0.0, 0.0, 2.66), (5.55, 0.56, 0.28))
    add_box(bm_w, (0.0, 0.0, 2.94), (5.10, 0.42, 0.22))
    # Bubungan puncak & sepasang mahkota ujung
    add_box(bm_w, (0.0, 0.0, 4.32), (2.75, 0.26, 0.22))
    for sx in (-1.0, 1.0):
        add_cyl(bm_w, (sx * 1.32, 0.0, 4.52), 0.14, 0.04, 0.34, segs=6)
    create_obj("Gerbang_Kayu", bm_w, m_wood, root, smooth=False, outline_w=0.95, uv_scale=0.62)

    # 3. Atap Limasan 2-undak berpinggul genteng terakota (UV sejajar cucuran!)
    bm_rf = bmesh.new()
    add_frustum_roof_tier(bm_rf, z_bot=2.84, z_top=3.48, bx=3.30, by=1.22, tx=2.55, ty=0.68, uv_u=0.42, uv_v=0.48)
    add_frustum_roof_tier(bm_rf, z_bot=3.44, z_top=4.26, bx=2.66, by=0.76, tx=1.30, ty=0.14, uv_u=0.44, uv_v=0.52)
    create_obj("Gerbang_Atap", bm_rf, m_roof, root, smooth=False, outline_w=1.0, auto_uv=False)

    # 4. Panji kain merah penanda batas wabah di kedua sisi dalam tiang
    bm_rd = bmesh.new()
    for sx in (-1.0, 1.0):
        add_box(bm_rd, (sx * 1.88, -0.26, 1.98), (0.34, 0.06, 1.08), rot_euler=(0.06, 0, sx * 0.05))
    add_box(bm_rd, (0.0, -0.29, 2.50), (3.40, 0.06, 0.20))
    create_obj("Gerbang_Kain", bm_rd, m_red, root, smooth=False, outline_w=0.80)
    export_glb(path)


def build_candi_bentar_glb(path: Path):
    """Gapura Candi Bentar Jawa Timur Abad XI: menara kembar terbelah tajam di tengah + simbar + ratna!"""
    clear_scene()
    m_stone = make_mat("M_BatuCandi", "#E2DFD6", "tex_batu_candi.png")
    m_moss = make_mat("M_BatuLumut", "#CED9BE", "tex_batu_candi.png")
    root = bpy.data.objects.new("CandiBentarRoot", None)
    bpy.context.collection.objects.link(root)

    bm_st = bmesh.new()
    bm_ms = bmesh.new()

    # Ciri sejati Candi Bentar Jawa: sisi DALAM (x = +-inner_x) TERBELAH VERTIKAL RATA,
    # sementara sisi LUAR, DEPAN & BELAKANG berundak mengecil ke atas dengan pelipit & simbar!
    inner_x = 1.68

    tiers = [
        # (z_bot, height, width_out, depth_y, use_moss, has_simbar)
        (0.00, 0.44, 1.82, 1.88, True, False),   # Batur dasar lebar
        (0.44, 0.34, 1.54, 1.56, False, False),  # Pelipit padma (teratai)
        (0.78, 0.24, 1.66, 1.68, True, True),    # Bibir atas kaki candi
        (1.02, 0.88, 1.32, 1.32, False, False),  # Badan candi utama
        (1.90, 0.26, 1.52, 1.52, True, True),    # Pelipit leher menonjol + simbar!
        (2.16, 0.56, 1.16, 1.14, False, True),   # Undak atap 1
        (2.72, 0.22, 1.30, 1.28, True, True),    # Pelipit atap 1
        (2.94, 0.48, 0.94, 0.92, False, True),   # Undak atap 2
        (3.42, 0.20, 1.04, 1.02, True, True),    # Pelipit atap 2
        (3.62, 0.42, 0.72, 0.70, False, False),  # Undak mahkota
    ]

    for sx in (-1.0, 1.0):
        for zb, h, w_out, dy, is_moss, simbar in tiers:
            bm = bm_ms if is_moss else bm_st
            # Pusat X sehingga tepi dalam TEPAT berada di sx * inner_x (rata tegak terbelah!)
            cx = sx * (inner_x + w_out * 0.5)
            add_box(bm, (cx, 0.0, zb + h * 0.5), (w_out, dy, h))
            # Antefiks / simbar runcing di sudut luar & depan-belakang (khas candi Jawa Timur!)
            if simbar:
                ox = sx * (inner_x + w_out - 0.06)
                for sy in (-1.0, 1.0):
                    add_cyl(bm_st, (ox, sy * (dy * 0.5 - 0.06), zb + h + 0.14), 0.16, 0.03, 0.34, segs=4, rot_euler=(0, 0, math.radians(45)))
                    add_cyl(bm_st, (sx * (inner_x + 0.14), sy * (dy * 0.5 - 0.04), zb + h + 0.12), 0.13, 0.03, 0.28, segs=4, rot_euler=(0, 0, math.radians(45)))

        # Puncak Ratna (stupa kecil berundak di puncak tiap belahan menara!)
        rx = sx * (inner_x + 0.32)
        add_box(bm_ms, (rx, 0.0, 4.16), (0.56, 0.54, 0.24))
        add_cyl(bm_st, (rx, 0.0, 4.46), 0.24, 0.12, 0.40, segs=8)
        add_cyl(bm_st, (rx, 0.0, 4.76), 0.13, 0.02, 0.28, segs=8)

        # Pipi tangga / altar batu pendek menjulur ke depan (-Y) mengapit jalan masuk
        add_box(bm_ms, (sx * (inner_x + 0.36), -1.26, 0.42), (0.62, 0.92, 0.84))
        add_box(bm_st, (sx * (inner_x + 0.36), -1.26, 0.90), (0.72, 1.00, 0.14))
        add_cyl(bm_st, (sx * (inner_x + 0.36), -1.56, 1.12), 0.18, 0.06, 0.32, segs=4, rot_euler=(0, 0, math.radians(45)))

    create_obj("CandiBentar_Batu", bm_st, m_stone, root, smooth=False, outline_w=0.95, uv_scale=0.48)
    create_obj("CandiBentar_Lumut", bm_ms, m_moss, root, smooth=False, outline_w=0.95, uv_scale=0.48)
    export_glb(path)


def build_temple_ruin_glb(path: Path):
    """Reruntuhan batu candi Jawa Kuno untuk 7 titik di Hutan Barat Laut (ganti kubus polos!)."""
    clear_scene()
    m_moss = make_mat("M_BatuLumut", "#CFD9BE", "tex_batu_candi.png")
    root = bpy.data.objects.new("ReruntuhanCandiRoot", None)
    bpy.context.collection.objects.link(root)

    bm = bmesh.new()
    # Batur & pilar candi patah miring
    add_box(bm, (0.0, 0.0, 0.22), (1.35, 1.15, 0.44))
    add_box(bm, (-0.08, 0.02, 0.86), (0.88, 0.78, 0.90), rot_euler=(0.04, -0.06, 0.05))
    add_box(bm, (-0.12, 0.04, 1.38), (0.98, 0.86, 0.22), rot_euler=(0.05, -0.08, 0.05))
    add_box(bm, (-0.18, 0.0, 1.66), (0.58, 0.56, 0.42), rot_euler=(0.12, -0.15, 0.12))
    # Bongkahan batu ukir jatuh di samping
    add_box(bm, (0.76, -0.34, 0.22), (0.56, 0.48, 0.42), rot_euler=(0.18, 0.25, 0.42))
    add_box(bm, (-0.72, -0.42, 0.16), (0.44, 0.38, 0.30), rot_euler=(-0.10, -0.20, -0.35))
    create_obj("ReruntuhanCandi", bm, m_moss, root, smooth=False, outline_w=0.95, uv_scale=0.52)
    export_glb(path)


def render_herbs_and_gates_preview():
    clear_scene()
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_EEVEE"
    sc.render.resolution_x = 1280
    sc.render.resolution_y = 720
    sc.view_settings.view_transform = "Standard"

    m_ground = make_mat("M_PrevGround", "#B5BA7A", "tex_tanah_desa.png")
    bm_g = bmesh.new()
    add_box(bm_g, (0, 0, -0.05), (34, 24, 0.10))
    create_obj("Ground", bm_g, m_ground, smooth=False, outline_w=0.0, uv_scale=0.14)

    # Bahan untuk link ulang tekstur di preview
    mats = {
        "M_KayuUkir": make_mat("M_KayuUkir", "#C9A582", "tex_kayu_ukir.png"),
        "M_BatuCandi": make_mat("M_BatuCandi", "#E0DDD4", "tex_batu_candi.png"),
        "M_BatuLumut": make_mat("M_BatuLumut", "#CED9BE", "tex_batu_candi.png"),
        "M_AtapGenteng": make_mat("M_AtapGenteng", "#E8B084", "tex_atap_ijuk_genteng.png"),
    }

    items = [
        (ENV_DIR / "gerbang_desa_jawa.glb", (-3.8, 1.8, 0.0)),
        (ENV_DIR / "candi_bentar_jawa.glb", (3.6, 2.0, 0.0)),
        (ENV_DIR / "reruntuhan_candi_jawa.glb", (7.6, 0.4, 0.0)),
        (HERB_DIR / "herbal_rimpang.glb", (-5.0, -2.2, 0.0)),
        (HERB_DIR / "herbal_rumput_tinggi.glb", (-3.0, -2.2, 0.0)),
        (HERB_DIR / "herbal_bunga_semak.glb", (-1.0, -2.2, 0.0)),
        (HERB_DIR / "herbal_daun_jantung.glb", (1.0, -2.2, 0.0)),
        (HERB_DIR / "herbal_asam_jawa.glb", (3.0, -2.2, 0.0)),
        (HERB_DIR / "herbal_kecubung_toksik.glb", (5.0, -2.2, 0.0)),
    ]
    for fp, loc in items:
        before = set(bpy.data.objects)
        bpy.ops.import_scene.gltf(filepath=str(fp))
        for o in bpy.data.objects:
            if o not in before:
                if o.parent is None:
                    o.location = Vector(loc)
                if o.type == "MESH":
                    for i, sl in enumerate(o.material_slots):
                        if sl.material:
                            bn = sl.material.name.split(".")[0]
                            if bn in mats:
                                o.data.materials[i] = mats[bn]

    world = bpy.data.worlds.new("PW")
    sc.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    if bg:
        bg.inputs[0].default_value = (0.35, 0.32, 0.24, 1.0)
        bg.inputs[1].default_value = 0.78

    sun_d = bpy.data.lights.new("Sun", type="SUN")
    sun_d.energy = 3.2
    sun_d.color = (1.0, 0.92, 0.76)
    sun = bpy.data.objects.new("Sun", sun_d)
    bpy.context.collection.objects.link(sun)
    sun.rotation_euler = Euler((math.radians(48), math.radians(-18), math.radians(-38)), "XYZ")

    cam_d = bpy.data.cameras.new("Cam")
    cam_d.lens = 52.0
    cam = bpy.data.objects.new("Cam", cam_d)
    bpy.context.collection.objects.link(cam)
    sc.camera = cam
    az = math.radians(32.0)
    el = math.radians(34.0)
    dist = 22.0
    focus = Vector((0.5, -0.3, 1.4))
    cdir = Vector((math.cos(el) * math.sin(az), -math.cos(el) * math.cos(az), math.sin(el)))
    cam.location = focus + cdir * dist
    cam.rotation_euler = (focus - cam.location).to_track_quat("-Z", "Y").to_euler()

    out_png = PREV_DIR / "11c_pratinjau_herbal_dan_gerbang_paket3.png"
    sc.render.filepath = str(out_png)
    bpy.ops.render.render(write_still=True)
    print("RENDERED_HERBS_GATES_PREVIEW:", out_png)


def main():
    build_herb_rimpang(HERB_DIR / "herbal_rimpang.glb")
    build_herb_rumput_tinggi(HERB_DIR / "herbal_rumput_tinggi.glb")
    build_herb_bunga_semak(HERB_DIR / "herbal_bunga_semak.glb")
    build_herb_daun_jantung(HERB_DIR / "herbal_daun_jantung.glb")
    build_herb_asam_jawa(HERB_DIR / "herbal_asam_jawa.glb")
    build_herb_kecubung_toksik(HERB_DIR / "herbal_kecubung_toksik.glb")
    build_village_gate_glb(ENV_DIR / "gerbang_desa_jawa.glb")
    build_candi_bentar_glb(ENV_DIR / "candi_bentar_jawa.glb")
    build_temple_ruin_glb(ENV_DIR / "reruntuhan_candi_jawa.glb")
    render_herbs_and_gates_preview()


if __name__ == "__main__":
    main()
