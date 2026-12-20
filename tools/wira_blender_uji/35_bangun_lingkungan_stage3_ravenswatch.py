"""
35_bangun_lingkungan_stage3_ravenswatch.py
Membangun 4 aset arsitektur & alam ikonik Stage 3 ("Inti Desa Girah & Ngarai Mulut Gua Gandamayu")
bergaya ilustrasi Ravenswatch x arkeologi Jawa Timur abad XI (terinspirasi Goa Selomangleng Kediri):

  1. assets/stage3_3d/lingkungan/batu_segel_lipyakara.glb
     - Monolit Batu Segel Kitab Lipyakara berumpak candi + simbar sudut + jendela relung,
       dengan node terpisah `IntiSegelMesh` & `SerpihRuneGroup` agar berputar & berubah warna
       ungu -> emas-hijau secara langsung di Godot!

  2. assets/stage3_3d/lingkungan/mulut_gua_kala_gandamayu.glb
     - Gerbang Mulut Gua pahatan tebing vulkanik (~14.5 m lebar x 7.0 m tinggi),
       relief kepala Kala bermata bara ambar & bertaring, sulur akar beringin menjuntai,
       rongga terowongan gelap + retakan bara Durga menyala menuju Stage 4 di Dalam Gua!

  3. assets/stage3_3d/lingkungan/tebing_gua_vulkanik.glb
     - Modul tebing ngarai batu vulkanik berfaset organik + lumut puncak + stalagmit kaki tebing.

  4. assets/stage3_3d/lingkungan/pohon_kamboja_senja.glb
     - Pohon Kamboja / beringin senja bercabang melengkung tua + tajuk daun senja berfaset
       + untaian kuntum kamboja krem-emas khas Pedepokan & Setra Jawa!
"""

import math
from pathlib import Path
import bpy
import bmesh
from mathutils import Vector, Euler

TEX_DIR = Path(r"c:\Calon Arang\assets\stage1_3d\tekstur")
OUT_DIR = Path(r"c:\Calon Arang\assets\stage3_3d\lingkungan")
PREV_DIR = Path(r"c:\Calon Arang\docs\studi_blender_jalur1")
for d in (OUT_DIR, PREV_DIR):
    d.mkdir(parents=True, exist_ok=True)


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
        tex_node.image = bpy.data.images.load(str(TEX_DIR / tex_file), check_existing=True)
        mix = nt.nodes.new("ShaderNodeMix")
        mix.data_type = "RGBA"
        mix.blend_type = "MULTIPLY"
        mix.inputs["Factor"].default_value = 0.40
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
        "batu": make_mat("M_BatuCandi", "#CFCAC0", "tex_batu_candi.png"),
        "batu_lumut": make_mat("M_BatuLumut", "#A7B59A", "tex_batu_candi.png"),
        "segel_batu": make_mat("M_Segel_Batu", "#5D5272", "tex_batu_candi.png"),
        "segel_inti": make_mat("M_Segel_Inti", "#E080FF", emit=2.0),
        "tebing": make_mat("M_TebingVulkanik", "#4C445D"),
        "tebing_gelap": make_mat("M_TebingGelap", "#342D42"),
        "tebing_lumut": make_mat("M_TebingLumut", "#4F5D47"),
        "kala_batu": make_mat("M_KalaBatu", "#857A94", "tex_batu_candi.png"),
        "kala_mata": make_mat("M_KalaMata", "#FFC447", emit=2.4),
        "gua_gelap": make_mat("M_GuaGelap", "#14091D"),
        "bara_durga": make_mat("M_BaraDurga", "#C93E5E", emit=1.8),
        "kayu": make_mat("M_KayuUkir", "#6B5243", "tex_kayu_ukir.png"),
        "kamboja_batang": make_mat("M_Kamboja_Batang", "#5D4B44", "tex_kayu_ukir.png"),
        "kamboja_daun": make_mat("M_Kamboja_Daun", "#5F6E54", "tex_daun_kanopi.png"),
        "kamboja_bunga": make_mat("M_Kamboja_Bunga", "#F6ECD0"),
    }


def apply_box_uv(bm: bmesh.types.BMesh, uv_scale: float = 0.45):
    uv_layer = bm.loops.layers.uv.verify()
    for f in bm.faces:
        n = f.normal
        ax, ay, az = abs(n.x), abs(n.y), abs(n.z)
        for lp in f.loops:
            co = lp.vert.co
            if az >= ax and az >= ay:
                lp[uv_layer].uv = (co.x * uv_scale, co.y * uv_scale)
            elif ax >= ay:
                lp[uv_layer].uv = (co.y * uv_scale, co.z * uv_scale)
            else:
                lp[uv_layer].uv = (co.x * uv_scale, co.z * uv_scale)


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


def make_obj(name: str, bm: bmesh.types.BMesh, mat, smooth=False, outline_w=1.0, uv_scale=0.45, parent=None):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    apply_box_uv(bm, uv_scale)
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


def add_box(bm, center, size, rot_euler=(0.0, 0.0, 0.0)):
    ret = bmesh.ops.create_cube(bm, size=1.0)
    rm = Euler(rot_euler, "XYZ").to_matrix()
    c = Vector(center)
    sx, sy, sz = size
    for v in ret["verts"]:
        v.co = c + (rm @ Vector((v.co.x * sx, v.co.y * sy, v.co.z * sz)))


def add_cone(bm, center, r1, r2, h, segs=8, rot_euler=(0.0, 0.0, 0.0)):
    ret = bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=segs, radius1=r1, radius2=r2, depth=h)
    rm = Euler(rot_euler, "XYZ").to_matrix()
    c = Vector(center)
    for v in ret["verts"]:
        v.co = c + (rm @ v.co)


def add_rock_crag(bm, center, radii, seed=1.0, subdivs=2, rot_euler=(0.0, 0.0, 0.0), jitter=0.18):
    ret = bmesh.ops.create_icosphere(bm, subdivisions=subdivs, radius=1.0)
    rm = Euler(rot_euler, "XYZ").to_matrix()
    c = Vector(center)
    rx, ry, rz = radii
    for v in ret["verts"]:
        p = v.co.copy()
        n1 = math.sin(p.x * 4.3 + seed * 1.7) * math.cos(p.y * 3.9 - seed * 2.1)
        n2 = math.sin(p.z * 5.1 + p.x * 2.7 + seed)
        d = 1.0 + jitter * (0.65 * n1 + 0.35 * n2)
        # Ratakan bagian bawah agar duduk mantap di tanah/tebing
        if p.z < -0.55:
            p.z = -0.55 + (p.z + 0.55) * 0.35
        q = Vector((p.x * rx * d, p.y * ry * d, p.z * rz * d))
        v.co = c + (rm @ q)


def add_tapered_tube(bm, points, radii_xy, segs=8, cap_start=True, cap_end=True):
    rings = []
    for i, (pt, (rx, ry)) in enumerate(zip(points, radii_xy)):
        if i == 0:
            tang = (points[1] - points[0]).normalized()
        elif i == len(points) - 1:
            tang = (points[-1] - points[-2]).normalized()
        else:
            tang = (points[i + 1] - points[i - 1]).normalized()
        up_ref = Vector((0.0, 1.0, 0.0)) if abs(tang.z) > 0.90 else Vector((0.0, 0.0, 1.0))
        right = tang.cross(up_ref).normalized()
        fwd = right.cross(tang).normalized()
        ring = []
        for s in range(segs):
            a = 2.0 * math.pi * s / segs
            ring.append(bm.verts.new(pt + right * (math.cos(a) * rx) + fwd * (math.sin(a) * ry)))
        rings.append(ring)
    for r0, r1 in zip(rings[:-1], rings[1:]):
        for s in range(segs):
            sn = (s + 1) % segs
            bm.faces.new((r0[s], r0[sn], r1[sn], r1[s]))
    if cap_start:
        bm.faces.new(list(reversed(rings[0])))
    if cap_end:
        bm.faces.new(rings[-1])


def export_static_glb(objs, glb_path: Path):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.export_scene.gltf(
        filepath=str(glb_path),
        export_format="GLB",
        use_selection=True,
        export_yup=True,
        export_apply=False,
        export_animations=False,
        export_materials="EXPORT",
        export_vertex_color="ACTIVE",
        export_all_vertex_colors=True,
        export_attributes=True,
    )


# ==============================================================================
# 1. BATU SEGEL LIPYAKARA (batu_segel_lipyakara.glb)
# ==============================================================================
def build_batu_segel_glb(glb_path: Path):
    clear_scene()
    M = get_mats()
    root = bpy.data.objects.new("BatuSegelRoot", None)
    bpy.context.collection.objects.link(root)

    # Umpak candi 2 tingkat + 4 simbar sudut
    bm_ped = bmesh.new()
    add_box(bm_ped, (0, 0, 0.14), (2.10, 2.10, 0.28))
    add_box(bm_ped, (0, 0, 0.36), (1.72, 1.72, 0.18))
    for sx in (-0.82, 0.82):
        for sy in (-0.82, 0.82):
            add_cone(bm_ped, (sx, sy, 0.56), 0.18, 0.05, 0.36, segs=4, rot_euler=(0, 0, math.pi * 0.25))
    o_ped = make_obj("Segel_UmpakCandi", bm_ped, M["batu"], smooth=False, outline_w=1.0, parent=root)

    # Tubuh monolit batu candi bertingkat dengan relung tengah terbuka + mahkota ratna
    bm_body = bmesh.new()
    add_cone(bm_body, (0, 0, 0.86), 0.62, 0.52, 0.84, segs=8)
    # 4 pilar sudut mengapit ruang kristal inti di tengah (z = 1.24 .. 1.98)
    for k in range(4):
        ang = math.pi * 0.25 + k * math.pi * 0.5
        px, py = math.cos(ang) * 0.36, math.sin(ang) * 0.36
        add_box(bm_body, (px, py, 1.62), (0.19, 0.19, 0.78), (0, 0, ang))
    # Kepala candi bertingkat di atas relung (z = 2.02 .. 2.75)
    add_cone(bm_body, (0, 0, 2.12), 0.58, 0.44, 0.28, segs=8)
    add_cone(bm_body, (0, 0, 2.40), 0.42, 0.26, 0.30, segs=8)
    add_cone(bm_body, (0, 0, 2.68), 0.22, 0.04, 0.32, segs=8)
    o_body = make_obj("Segel_MonolitBatu", bm_body, M["segel_batu"], smooth=False, outline_w=1.0, parent=root)

    # Node terpisah 1: Inti Kristal Segel (berubah warna ungu -> emas-hijau di Godot!)
    bm_core = bmesh.new()
    add_cone(bm_core, (0, 0, 1.78), 0.26, 0.02, 0.40, segs=6)
    add_cone(bm_core, (0, 0, 1.38), 0.02, 0.26, 0.40, segs=6)
    o_core = make_obj("IntiSegelMesh", bm_core, M["segel_inti"], smooth=False, outline_w=0.0, parent=root)

    # Node terpisah 2: 4 Serpihan Rune Mengorbit di sekitar batu segel!
    shards_grp = bpy.data.objects.new("SerpihRuneGroup", None)
    shards_grp.location = (0.0, 0.0, 1.58)
    bpy.context.collection.objects.link(shards_grp)
    shards_grp.parent = root

    bm_sh = bmesh.new()
    for k in range(4):
        ang = k * math.pi * 0.5
        rx, ry = math.cos(ang) * 0.84, math.sin(ang) * 0.84
        add_cone(bm_sh, (rx, ry, 0.14), 0.11, 0.02, 0.28, segs=4, rot_euler=(0.18, 0.14, ang))
        add_cone(bm_sh, (rx, ry, -0.14), 0.02, 0.11, 0.28, segs=4, rot_euler=(0.18, 0.14, ang))
    o_sh = make_obj("SerpihRuneMesh", bm_sh, M["segel_inti"], smooth=False, outline_w=0.0, parent=shards_grp)

    export_static_glb([root, o_ped, o_body, o_core, shards_grp, o_sh], glb_path)
    print("EXPORTED_BATU_SEGEL:", glb_path)


# ==============================================================================
# 2. MULUT GUA KALA GANDAMAYU (mulut_gua_kala_gandamayu.glb — Goa Selomangleng XI)
# ==============================================================================
def build_mulut_gua_kala_glb(glb_path: Path):
    clear_scene()
    M = get_mats()
    objs = []

    # 1. Massa tebing gunung vulkanik berfaset organik mengapit kiri, kanan & puncak gua
    bm_cliff = bmesh.new()
    bm_dark = bmesh.new()
    bm_moss = bmesh.new()

    # Tebing Kiri & Kanan bertingkat (menghadap -Y di Blender -> +Z di Godot!)
    for side in (-1.0, 1.0):
        add_rock_crag(bm_cliff, (side * 4.45, 0.65, 2.55), (2.25, 2.05, 2.95), seed=2.1 * side, subdivs=2, jitter=0.19)
        add_rock_crag(bm_dark, (side * 6.45, 0.05, 1.95), (2.10, 1.95, 2.45), seed=4.7 * side, subdivs=2, jitter=0.22)
        add_rock_crag(bm_dark, (side * 3.55, 1.15, 4.95), (2.35, 1.95, 1.65), seed=6.3 * side, subdivs=2, jitter=0.18)
        # Stalagmit di kaki depan mulut gua
        add_cone(bm_dark, (side * 3.65, -1.05, 0.68), 0.44, 0.08, 1.36, segs=7)
        add_cone(bm_cliff, (side * 4.25, -0.85, 0.45), 0.30, 0.06, 0.90, segs=6)
        # Lumut atas tebing
        add_rock_crag(bm_moss, (side * 4.35, 0.55, 5.45), (1.95, 1.45, 0.62), seed=8.1 * side, subdivs=2, jitter=0.16)

    # Puncak lengkung gunung di atas Kepala Kala (tidak menjorok jauh ke -Y -> kamera 38° tetap bersih!)
    add_rock_crag(bm_cliff, (0.0, 0.95, 5.35), (3.85, 2.20, 1.65), seed=1.9, subdivs=2, jitter=0.16)
    add_rock_crag(bm_dark, (0.0, 1.45, 6.45), (4.65, 2.05, 1.25), seed=5.5, subdivs=2, jitter=0.18)
    add_rock_crag(bm_moss, (0.0, 1.10, 6.95), (3.55, 1.55, 0.55), seed=9.4, subdivs=2, jitter=0.16)

    objs.append(make_obj("Gua_TebingUtama", bm_cliff, M["tebing"], smooth=False, outline_w=1.0, uv_scale=0.35))
    objs.append(make_obj("Gua_TebingGelap", bm_dark, M["tebing_gelap"], smooth=False, outline_w=1.0, uv_scale=0.35))
    objs.append(make_obj("Gua_LumutAtas", bm_moss, M["tebing_lumut"], smooth=True, outline_w=0.8, uv_scale=0.5))

    # 2. Bingkai Candi & Pahatan KEPALA KALA Jawa Abad XI (menghadap -Y!)
    bm_kala = bmesh.new()
    # Pilar tepi mulut gua berundak
    for side in (-1.0, 1.0):
        add_box(bm_kala, (side * 2.52, -0.78, 0.36), (1.42, 1.45, 0.72))
        add_box(bm_kala, (side * 2.48, -0.70, 1.85), (1.08, 1.25, 2.40))
        add_box(bm_kala, (side * 2.52, -0.78, 3.22), (1.28, 1.38, 0.42))
    # Ambang kepala Kala bertingkat (Goa Selomangleng style!)
    add_box(bm_kala, (0.0, -0.95, 3.72), (5.35, 0.92, 0.54))
    add_box(bm_kala, (0.0, -1.08, 4.35), (4.35, 0.85, 1.05))
    add_box(bm_kala, (0.0, -1.02, 5.05), (3.15, 0.78, 0.62))
    # Mahkota segitiga Kala di puncak dahi
    add_cone(bm_kala, (0.0, -1.10, 5.62), 1.15, 0.16, 0.75, segs=4, rot_euler=(0, 0, math.pi * 0.25))
    # Alis melengkung ganas, pipi berukir & hidung lebar
    add_box(bm_kala, (0.0, -1.46, 4.68), (3.65, 0.36, 0.28))
    add_box(bm_kala, (0.0, -1.52, 4.10), (0.64, 0.42, 0.68))
    for side in (-1.0, 1.0):
        add_rock_crag(bm_kala, (side * 1.48, -1.36, 4.02), (0.58, 0.34, 0.40), seed=3.3 * side, subdivs=1, jitter=0.10)
        # Sulur tanduk / makara mencuat di kedua sisi kepala Kala
        add_tapered_tube(
            bm_kala,
            [
                Vector((side * 1.95, -1.05, 4.55)),
                Vector((side * 2.65, -1.20, 4.95)),
                Vector((side * 2.95, -1.25, 5.55)),
                Vector((side * 2.55, -1.28, 5.95)),
            ],
            [(0.28, 0.22), (0.22, 0.18), (0.14, 0.12), (0.05, 0.05)],
            segs=7,
        )
        # Taring rahang atas Kala menggantung mengapit ambang gua!
        add_cone(bm_kala, (side * 1.24, -1.36, 3.24), 0.05, 0.18, 0.56, segs=6)
        add_cone(bm_kala, (side * 1.66, -1.32, 3.32), 0.04, 0.14, 0.42, segs=6)
    # Deretan gigi tengah Kala
    for gx in (-0.64, -0.22, 0.22, 0.64):
        add_box(bm_kala, (gx, -1.38, 3.36), (0.26, 0.22, 0.30))
    objs.append(make_obj("Gua_KepalaKala", bm_kala, M["kala_batu"], smooth=False, outline_w=1.0, uv_scale=0.45))

    # Sepasang mata Kala melotot menyala ambar! (outline_w=0.0)
    bm_eye = bmesh.new()
    for sx in (-0.98, 0.98):
        add_rock_crag(bm_eye, (sx, -1.52, 4.36), (0.30, 0.18, 0.25), seed=1.0, subdivs=2, jitter=0.02)
    objs.append(make_obj("Gua_MataKala", bm_eye, M["kala_mata"], smooth=True, outline_w=0.0))

    # 3. Akar beringin raksasa menjuntai di kedua sisi mulut gua
    bm_roots = bmesh.new()
    for side in (-1.0, 1.0):
        add_tapered_tube(
            bm_roots,
            [
                Vector((side * 1.85, -1.15, 5.25)),
                Vector((side * 2.18, -1.36, 3.80)),
                Vector((side * 2.02, -1.42, 2.25)),
                Vector((side * 2.15, -1.35, 0.85)),
            ],
            [(0.18, 0.14), (0.14, 0.12), (0.11, 0.09), (0.06, 0.05)],
            segs=7,
        )
        add_tapered_tube(
            bm_roots,
            [
                Vector((side * 2.55, -1.05, 4.65)),
                Vector((side * 2.95, -1.28, 3.15)),
                Vector((side * 3.12, -1.22, 1.45)),
            ],
            [(0.14, 0.11), (0.10, 0.09), (0.05, 0.05)],
            segs=6,
        )
    objs.append(make_obj("Gua_AkarBeringin", bm_roots, M["kayu"], smooth=True, outline_w=0.9, uv_scale=0.6))

    # 4. Rongga Terowongan Gua Gelap & Retakan Bara Altar Durga di Dalam (+Y adalah kedalaman utara!)
    bm_void = bmesh.new()
    add_box(bm_void, (0.0, 2.25, 1.80), (4.6, 0.40, 3.7))
    add_box(bm_void, (-2.12, 0.65, 1.80), (0.45, 3.2, 3.6))
    add_box(bm_void, (2.12, 0.65, 1.80), (0.45, 3.2, 3.6))
    add_box(bm_void, (0.0, 0.65, 0.04), (4.3, 3.2, 0.08))
    objs.append(make_obj("Gua_RonggaGelap", bm_void, M["gua_gelap"], smooth=False, outline_w=0.0))

    bm_bara = bmesh.new()
    # Pendar bara rendah & dalam di dasar terowongan gua (nuansa obor/altar Durga di kejauhan Stage 4!)
    add_box(bm_bara, (0.0, 1.35, 0.08), (0.24, 1.75, 0.04))
    add_box(bm_bara, (-0.42, 1.65, 0.08), (0.14, 0.95, 0.04), (0, 0, 0.42))
    add_box(bm_bara, (0.42, 1.65, 0.08), (0.14, 0.95, 0.04), (0, 0, -0.42))
    add_rock_crag(bm_bara, (0.0, 1.98, 0.48), (1.05, 0.22, 0.36), seed=2.2, subdivs=2, jitter=0.10)
    objs.append(make_obj("Gua_BaraDurga", bm_bara, M["bara_durga"], smooth=True, outline_w=0.0))

    export_static_glb(objs, glb_path)
    print("EXPORTED_MULUT_GUA_KALA:", glb_path)


# ==============================================================================
# 3. TEBING GUA VULKANIK MODULAR (tebing_gua_vulkanik.glb)
# ==============================================================================
def build_tebing_vulkanik_glb(glb_path: Path):
    clear_scene()
    M = get_mats()
    objs = []

    bm_main = bmesh.new()
    add_rock_crag(bm_main, (0.0, 0.0, 2.35), (2.75, 1.85, 2.55), seed=1.4, subdivs=2, jitter=0.22)
    add_rock_crag(bm_main, (-1.85, 0.35, 1.85), (1.65, 1.55, 2.05), seed=3.8, subdivs=2, jitter=0.24)
    add_rock_crag(bm_main, (1.85, 0.25, 1.95), (1.70, 1.50, 2.15), seed=6.2, subdivs=2, jitter=0.22)
    objs.append(make_obj("Tebing_BatuUtama", bm_main, M["tebing"], smooth=False, outline_w=1.0, uv_scale=0.32))

    bm_dark = bmesh.new()
    add_rock_crag(bm_dark, (0.15, 1.25, 3.25), (2.95, 1.75, 2.65), seed=5.1, subdivs=2, jitter=0.24)
    # 3 stalagmit runcing di kaki depan tebing (-Y)
    add_cone(bm_dark, (-1.35, -1.65, 0.72), 0.44, 0.07, 1.44, segs=7)
    add_cone(bm_dark, (0.25, -1.82, 0.56), 0.36, 0.06, 1.12, segs=7)
    add_cone(bm_dark, (1.65, -1.55, 0.85), 0.48, 0.08, 1.70, segs=7)
    objs.append(make_obj("Tebing_GelapStalagmit", bm_dark, M["tebing_gelap"], smooth=False, outline_w=1.0, uv_scale=0.35))

    bm_moss = bmesh.new()
    add_rock_crag(bm_moss, (0.0, 0.15, 4.75), (2.35, 1.45, 0.55), seed=7.7, subdivs=2, jitter=0.16)
    add_rock_crag(bm_moss, (-1.75, 0.45, 3.72), (1.35, 1.10, 0.42), seed=2.9, subdivs=2, jitter=0.16)
    objs.append(make_obj("Tebing_LumutPuncak", bm_moss, M["tebing_lumut"], smooth=True, outline_w=0.8, uv_scale=0.5))

    export_static_glb(objs, glb_path)
    print("EXPORTED_TEBING_VULKANIK:", glb_path)


# ==============================================================================
# 4. POHON KAMBOJA SENJA JAWA (pohon_kamboja_senja.glb)
# ==============================================================================
def build_pohon_kamboja_glb(glb_path: Path):
    clear_scene()
    M = get_mats()
    objs = []

    # Batang & cabang melengkung khas pohon Kamboja tua Jawa
    bm_bark = bmesh.new()
    add_tapered_tube(
        bm_bark,
        [Vector((0, 0, 0.0)), Vector((0.06, -0.04, 0.65)), Vector((-0.05, 0.05, 1.35)), Vector((0.0, 0.0, 1.85))],
        [(0.34, 0.32), (0.26, 0.25), (0.21, 0.20), (0.18, 0.18)],
        segs=9,
    )
    # 4 akar banir mencengkeram tanah
    for k in range(4):
        ang = k * math.pi * 0.5 + 0.35
        add_tapered_tube(
            bm_bark,
            [Vector((0, 0, 0.36)), Vector((math.cos(ang) * 0.42, math.sin(ang) * 0.42, 0.12)), Vector((math.cos(ang) * 0.68, math.sin(ang) * 0.68, 0.02))],
            [(0.16, 0.14), (0.11, 0.09), (0.04, 0.04)],
            segs=6,
        )
    # 4 cabang utama menyebar berkelok
    branch_tips = []
    for k in range(4):
        ang = k * math.pi * 0.5 + 0.42
        h_tip = 3.15 + (k % 2) * 0.42
        r_mid = 0.62
        r_tip = 1.24 + (k % 2) * 0.18
        p_mid = Vector((math.cos(ang) * r_mid, math.sin(ang) * r_mid, 2.38))
        p_tip = Vector((math.cos(ang + 0.15) * r_tip, math.sin(ang + 0.15) * r_tip, h_tip))
        add_tapered_tube(bm_bark, [Vector((0, 0, 1.72)), p_mid, p_tip], [(0.16, 0.15), (0.11, 0.11), (0.06, 0.06)], segs=7)
        branch_tips.append(p_tip)
        # Sub-cabang pendek
        p_sub = p_mid + Vector((math.cos(ang - 0.65) * 0.58, math.sin(ang - 0.65) * 0.58, 0.62))
        add_tapered_tube(bm_bark, [p_mid, p_sub], [(0.09, 0.09), (0.045, 0.045)], segs=6)
        branch_tips.append(p_sub)
    objs.append(make_obj("Kamboja_BatangCabang", bm_bark, M["kamboja_batang"], smooth=True, outline_w=1.0, uv_scale=0.6))

    # Tajuk daun senja berfaset organik (bukan bola mulus!)
    bm_leaf = bmesh.new()
    bm_flw = bmesh.new()
    add_rock_crag(bm_leaf, (0.0, 0.0, 3.65), (1.15, 1.08, 0.58), seed=2.3, subdivs=2, jitter=0.22)
    for idx, tip in enumerate(branch_tips):
        rx = 0.78 if idx % 2 == 0 else 0.58
        rz = 0.44 if idx % 2 == 0 else 0.36
        add_rock_crag(bm_leaf, tip + Vector((0, 0, 0.18)), (rx, rx * 0.94, rz), seed=4.1 + idx * 1.7, subdivs=2, jitter=0.24)
        # 2-3 kuntum kamboja krem-emas di puncak tajuk
        for fk in range(2):
            fa = idx * 1.3 + fk * 2.4
            fp = tip + Vector((math.cos(fa) * rx * 0.45, math.sin(fa) * rx * 0.45, rz + 0.10))
            add_rock_crag(bm_flw, fp, (0.13, 0.13, 0.07), seed=fk + idx, subdivs=1, jitter=0.10)
    objs.append(make_obj("Kamboja_DaunSenja", bm_leaf, M["kamboja_daun"], smooth=False, outline_w=1.0, uv_scale=0.5))
    objs.append(make_obj("Kamboja_BungaKrem", bm_flw, M["kamboja_bunga"], smooth=True, outline_w=0.4, uv_scale=1.0))

    export_static_glb(objs, glb_path)
    print("EXPORTED_POHON_KAMBOJA:", glb_path)


# ==============================================================================
# 5. PRATINJAU EEVEE 4 ASET LINGKUNGAN STAGE 3
# ==============================================================================
def render_preview(p_gua: Path, p_segel: Path, p_tebing: Path, p_pohon: Path, out_png: Path):
    clear_scene()
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_EEVEE"
    sc.render.resolution_x = 1440
    sc.render.resolution_y = 720
    sc.render.filepath = str(out_png)

    bpy.ops.mesh.primitive_plane_add(size=42.0, location=(0, 0, 0))
    fl = bpy.context.active_object
    fl.data.materials.append(make_mat("M_LantaiNgarai", "#423A4F"))

    def place_glb(path: Path, loc, rot_z_deg=0.0, sc_xyz=(1.0, 1.0, 1.0)):
        bpy.ops.import_scene.gltf(filepath=str(path))
        for o in bpy.context.selected_objects:
            if o.parent is None:
                o.location = loc
                o.rotation_euler = (0, 0, math.radians(rot_z_deg))
                o.scale = sc_xyz

    place_glb(p_gua, (0.0, 2.2, 0.0), 0.0, (0.72, 0.72, 0.72))
    place_glb(p_segel, (-3.6, -2.5, 0.0), 15.0, (1.0, 1.0, 1.0))
    place_glb(p_tebing, (-6.8, 0.8, 0.0), -25.0, (0.85, 0.85, 0.85))
    place_glb(p_pohon, (4.8, -2.2, 0.0), -18.0, (1.0, 1.0, 1.0))

    bpy.ops.object.light_add(type="SUN", location=(-6, -8, 12))
    sun = bpy.context.active_object
    sun.data.energy = 3.0
    sun.rotation_euler = (math.radians(46), math.radians(-18), math.radians(-36))

    bpy.ops.object.camera_add(location=(7.2, -13.5, 10.6))
    cam = bpy.context.active_object
    sc.camera = cam
    direction = Vector((-0.3, 0.2, 2.2)) - cam.location
    cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    cam.data.lens = 48.0

    bpy.ops.render.render(write_still=True)
    print("SAVED_STAGE3_ENV_PREVIEW:", out_png)


def main():
    p_segel = OUT_DIR / "batu_segel_lipyakara.glb"
    p_gua = OUT_DIR / "mulut_gua_kala_gandamayu.glb"
    p_tebing = OUT_DIR / "tebing_gua_vulkanik.glb"
    p_pohon = OUT_DIR / "pohon_kamboja_senja.glb"
    build_batu_segel_glb(p_segel)
    build_mulut_gua_kala_glb(p_gua)
    build_tebing_vulkanik_glb(p_tebing)
    build_pohon_kamboja_glb(p_pohon)
    render_preview(p_gua, p_segel, p_tebing, p_pohon, PREV_DIR / "20b_pratinjau_lingkungan_stage3_blender.png")


if __name__ == "__main__":
    main()
