"""
40_bangun_lingkungan_stage4_ravenswatch.py
Membangun 3 aset altar, pilar, dan herbal legendaris khusus Stage 4 ("Dalam Gua Altar Kuil Dewi Durga")
bergaya ilustrasi Ravenswatch x arkeologi Jawa Timur abad XI (Candi Singasari / Kahuripan):

  1. assets/stage4_3d/lingkungan/arca_dewi_durga_relung.glb
     - Relung Candi Batu bertingkat (umpak berundak, 2 pilaster berukir, ambang Kepala Kala bermata bara,
       mahkota candi bersusun 3 dengan puncak ratna) + node terpisah `PrabhamandalaMesh` (lingkaran sinar
       purnama di belakang kepala) + Pahatan Arca Dewi Durga Mahisasuramardini 4-lengan di atas padmasana
       teratai, bermahkota jatamakuta emas, memegang atribut ritual (cakra, sangkha, trisula/khadga)!

  2. assets/stage4_3d/lingkungan/pilar_segel_durga.glb
     - Pilar Segel Kuil Dewi Durga khas Stage 4 (berbeda siluet dari Batu Segel Stage 3):
       umpak oktagonal basalt & batu merah altar, 4 tanduk api/simbar sudut, sangkar batu 4 rusuk
       mengapit `IntiSegelMesh` (kristal ganda tajam) & `SerpihRuneGroup` (4 lempeng rune mengorbit),
       mahkota candi ganda dengan cincin sabuk emas!

  3. assets/stage4_3d/herbal/herbal_wijaya_kusuma.glb
     - Bunga Wijaya Kusuma (Herbal ke-40 Legendaris — *Epiphyllum oxypetalum*):
       rumpun batang daun pipih hijau zamrud melengkung anggun dari celah batu berlumut,
       tangkai kuncup melengkung, 2 lapis kelopak luar gading meruncing, mahkota kelopak dalam putih-mutiara
       mekar lebar, dan benang sari emas menyala magis!

Konvensi arah: menghadap -Y di Blender -> otomatis +Z (Depan) di Godot 4.7.2!
"""

import math
from pathlib import Path
import bpy
import bmesh
from mathutils import Vector, Euler

TEX_DIR = Path(r"c:\Calon Arang\assets\stage1_3d\tekstur")
OUT_ENV = Path(r"c:\Calon Arang\assets\stage4_3d\lingkungan")
OUT_HERB = Path(r"c:\Calon Arang\assets\stage4_3d\herbal")
PREV_DIR = Path(r"c:\Calon Arang\docs\studi_blender_jalur1")
for d in (OUT_ENV, OUT_HERB, PREV_DIR):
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
    bsdf.inputs["Roughness"].default_value = 0.90
    if "Specular IOR Level" in bsdf.inputs:
        bsdf.inputs["Specular IOR Level"].default_value = 0.05
    c = srgb_to_linear(hex_col)
    if tex_file and (TEX_DIR / tex_file).exists():
        tex_node = nt.nodes.new("ShaderNodeTexImage")
        tex_node.image = bpy.data.images.load(str(TEX_DIR / tex_file), check_existing=True)
        mix = nt.nodes.new("ShaderNodeMix")
        mix.data_type = "RGBA"
        mix.blend_type = "MULTIPLY"
        mix.inputs["Factor"].default_value = 0.42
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


def add_ellipsoid(bm, center, radii, rot_euler=(0.0, 0.0, 0.0), subdivs=2):
    ret = bmesh.ops.create_icosphere(bm, subdivisions=subdivs, radius=1.0)
    rm = Euler(rot_euler, "XYZ").to_matrix()
    c = Vector(center)
    rx, ry, rz = radii
    for v in ret["verts"]:
        v.co = c + (rm @ Vector((v.co.x * rx, v.co.y * ry, v.co.z * rz)))


def add_tapered_tube(bm, points, radii_xy, segs=8, cap_start=True, cap_end=True):
    rings = []
    chord = (points[-1] - points[0]).normalized() if (points[-1] - points[0]).length > 1e-5 else Vector((0, 0, 1))
    up_ref = Vector((0.0, 1.0, 0.0)) if abs(chord.z) > 0.80 else Vector((0.0, 0.0, 1.0))
    prev_right = None
    for i, (pt, (rx, ry)) in enumerate(zip(points, radii_xy)):
        if i == 0:
            tang = (points[1] - points[0]).normalized()
        elif i == len(points) - 1:
            tang = (points[-1] - points[-2]).normalized()
        else:
            tang = (points[i + 1] - points[i - 1]).normalized()
        if prev_right is None:
            right = tang.cross(up_ref)
            if right.length < 1e-4:
                right = tang.cross(Vector((1.0, 0.0, 0.0)))
            right.normalize()
        else:
            right = (prev_right - tang * prev_right.dot(tang))
            if right.length < 1e-4:
                right = tang.cross(up_ref)
            right.normalize()
        prev_right = right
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
# 1. ARCA DEWI DURGA MAHISASURAMARDINI & RELUNG CANDI (arca_dewi_durga_relung.glb)
# ==============================================================================
def build_arca_durga_glb(glb_path: Path):
    clear_scene()
    m_batu = make_mat("M_Durga_Batu", "#867A96", "tex_batu_candi.png")
    m_kala = make_mat("M_Durga_Kala", "#6A4B74", "tex_batu_candi.png")
    m_arca = make_mat("M_Durga_Arca", "#A69AB8", "tex_batu_candi.png")
    m_padma = make_mat("M_Durga_Padma", "#79688D", "tex_batu_candi.png")
    m_emas = make_mat("M_Durga_Emas", "#F2C962")
    m_halo = make_mat("M_Durga_Halo", "#C6B2FF", emit=1.6)
    m_mata_k = make_mat("M_KalaMata", "#FFC447", emit=2.2)

    root = bpy.data.objects.new("ArcaDurgaRelungRoot", None)
    bpy.context.collection.objects.link(root)

    # 1. Umpak candi 2 tingkat + dinding relung berpilaster + atap candi bertingkat
    bm_wall = bmesh.new()
    add_box(bm_wall, (0, 0.0, 0.24), (4.25, 1.90, 0.48))
    add_box(bm_wall, (0, 0.04, 0.62), (3.75, 1.62, 0.30))
    # Dinding belakang relung
    add_box(bm_wall, (0, 0.44, 2.68), (3.25, 0.66, 3.85))
    # 2 Pilaster candi kiri & kanan mengapit relung arca
    for sx in (-1.52, 1.52):
        add_box(bm_wall, (sx, 0.02, 2.52), (0.58, 1.05, 3.60))
        add_box(bm_wall, (sx, -0.02, 4.38), (0.72, 1.18, 0.30))
        add_cone(bm_wall, (sx, -0.05, 0.96), 0.36, 0.16, 0.42, segs=4, rot_euler=(0, 0, math.pi * 0.25))
    # Atap candi bersusun 3 bergaya Singasari + ratna puncak
    add_box(bm_wall, (0, 0.26, 4.98), (3.65, 1.32, 0.42))
    add_box(bm_wall, (0, 0.30, 5.42), (2.75, 1.10, 0.44))
    add_box(bm_wall, (0, 0.32, 5.82), (1.85, 0.90, 0.38))
    add_cone(bm_wall, (0, 0.34, 6.26), 0.56, 0.06, 0.62, segs=8)
    # 4 Simbar sudut atap
    for sx in (-1.65, 1.65):
        add_cone(bm_wall, (sx, -0.25, 5.38), 0.24, 0.04, 0.56, segs=4, rot_euler=(0, 0, math.pi * 0.25))
    o_wall = make_obj("Durga_RelungBatu", bm_wall, m_batu, smooth=False, outline_w=1.0, parent=root)

    # 2. Ambang Kepala Kala di atas relung (z = 4.45 .. 4.95) + mata bara
    bm_kala = bmesh.new()
    add_box(bm_kala, (0, -0.24, 4.58), (2.35, 0.54, 0.58))
    add_ellipsoid(bm_kala, (0, -0.42, 4.64), (0.86, 0.36, 0.42), subdivs=2)
    for sx in (-0.42, 0.42):
        add_cone(bm_kala, (sx, -0.58, 4.30), 0.08, 0.01, 0.28, segs=5, rot_euler=(math.pi, 0, 0))
    o_kala = make_obj("Durga_KepalaKala", bm_kala, m_kala, smooth=False, outline_w=1.0, parent=root)

    bm_km = bmesh.new()
    for sx in (-0.32, 0.32):
        add_ellipsoid(bm_km, (sx, -0.70, 4.68), (0.12, 0.08, 0.10), subdivs=1)
    o_km = make_obj("Durga_KalaMata", bm_km, m_mata_k, smooth=True, outline_w=0.0, parent=root)

    # 3. Padmasana Teratai & Sandaran Prasasti (Stella) di dalam relung
    bm_padma = bmesh.new()
    add_cone(bm_padma, (0, -0.18, 0.94), 0.92, 0.78, 0.34, segs=12)
    for k in range(10):
        a = 2.0 * math.pi * k / 10.0
        add_ellipsoid(bm_padma, (math.cos(a) * 0.78, -0.18 + math.sin(a) * 0.62, 1.02), (0.20, 0.14, 0.16), (0, 0, a), subdivs=1)
    # Sandaran arca melengkung (Prabhamandala batu)
    add_tapered_tube(
        bm_padma,
        [Vector((-0.96, 0.08, 1.10)), Vector((-1.02, 0.08, 2.45)), Vector((-0.68, 0.08, 3.55)), Vector((0.0, 0.08, 3.92)), Vector((0.68, 0.08, 3.55)), Vector((1.02, 0.08, 2.45)), Vector((0.96, 0.08, 1.10))],
        [(0.14, 0.12)] * 7,
        segs=8,
    )
    o_padma = make_obj("Durga_Padmasana", bm_padma, m_padma, smooth=True, outline_w=0.95, parent=root)

    # 4. Node Terpisah: Lingkaran Sinar Prabhamandala 3D di belakang kepala Arca Durga (bisa dipulse Godot!)
    bm_halo = bmesh.new()
    segs_h = 28
    r_mid = 0.88
    c_y, c_z = -0.04, 3.04
    halo_pts = [
        Vector((math.cos(2.0 * math.pi * k / segs_h) * r_mid, c_y, c_z + math.sin(2.0 * math.pi * k / segs_h) * r_mid))
        for k in range(segs_h + 1)
    ]
    add_tapered_tube(bm_halo, halo_pts, [(0.085, 0.045)] * (segs_h + 1), segs=6, cap_start=False, cap_end=False)
    o_halo = make_obj("PrabhamandalaMesh", bm_halo, m_halo, smooth=True, outline_w=0.0, parent=root)

    # 5. Pahatan Arca Dewi Durga Mahisasuramardini 4-Lengan (berdiri anggun tri-bhanga di padmasana!)
    bm_arca = bmesh.new()
    # Kain bawah wiron candi
    add_tapered_tube(
        bm_arca,
        [Vector((0, -0.22, 1.12)), Vector((0.04, -0.22, 1.65)), Vector((0.02, -0.22, 2.12))],
        [(0.48, 0.34), (0.36, 0.28), (0.28, 0.22)],
        segs=12,
    )
    # Torso & bahu arca klasik Jawa Timur
    add_tapered_tube(
        bm_arca,
        [Vector((0.02, -0.22, 2.10)), Vector((0.0, -0.24, 2.48)), Vector((0.0, -0.22, 2.74))],
        [(0.26, 0.20), (0.32, 0.22), (0.20, 0.16)],
        segs=12,
    )
    # Kepala tenang berwibawa
    add_ellipsoid(bm_arca, (0.0, -0.24, 3.00), (0.22, 0.23, 0.27), subdivs=2)
    # 4 Lengan pahatan batu (2 bawah terbuka, 2 atas terangkat membawa atribut suci!)
    for sx in (-1.0, 1.0):
        # Lengan atas
        add_tapered_tube(
            bm_arca,
            [Vector((sx * 0.30, -0.20, 2.66)), Vector((sx * 0.68, -0.22, 2.86)), Vector((sx * 0.84, -0.28, 3.24))],
            [(0.095, 0.095), (0.08, 0.08), (0.07, 0.07)],
            segs=8,
        )
        # Lengan bawah
        add_tapered_tube(
            bm_arca,
            [Vector((sx * 0.30, -0.22, 2.54)), Vector((sx * 0.66, -0.26, 2.22)), Vector((sx * 0.78, -0.36, 1.98))],
            [(0.09, 0.09), (0.075, 0.075), (0.065, 0.065)],
            segs=8,
        )
    o_arca = make_obj("Durga_ArcaBatu", bm_arca, m_arca, smooth=True, outline_w=1.0, parent=root)

    # 6. Mahkota Jatamakuta emas + kalung kace + cakra & trisula atribut emas di tangan atas!
    bm_emas = bmesh.new()
    add_cone(bm_emas, (0.0, -0.24, 3.40), 0.23, 0.12, 0.38, segs=10)
    add_cone(bm_emas, (0.0, -0.24, 3.74), 0.12, 0.02, 0.34, segs=8)
    # Cakra di tangan kanan atas (x = +0.86)
    add_ellipsoid(bm_emas, (0.86, -0.32, 3.40), (0.18, 0.06, 0.18), subdivs=2)
    # Trisula / khadga di tangan kiri atas (x = -0.86)
    add_cone(bm_emas, (-0.86, -0.32, 3.36), 0.03, 0.03, 0.82, segs=6)
    for dx in (-0.12, 0.0, 0.12):
        add_cone(bm_emas, (-0.86 + dx, -0.32, 3.82), 0.035, 0.008, 0.26, segs=5)
    # Kalung & sabuk emas arca
    add_tapered_tube(bm_emas, [Vector((0.02, -0.22, 2.08)), Vector((0.02, -0.22, 2.18))], [(0.29, 0.23), (0.29, 0.23)], segs=12)
    o_emas = make_obj("Durga_MahkotaAtribut", bm_emas, m_emas, smooth=True, outline_w=0.65, parent=root)

    export_static_glb([root, o_wall, o_kala, o_km, o_padma, o_halo, o_arca, o_emas], glb_path)
    print("EXPORTED_ARCA_DURGA:", glb_path)


# ==============================================================================
# 2. PILAR SEGEL KUIL DEWI DURGA (pilar_segel_durga.glb)
# ==============================================================================
def build_pilar_durga_glb(glb_path: Path):
    clear_scene()
    m_batu = make_mat("M_PilD_Batu", "#504464", "tex_batu_candi.png")
    m_merah = make_mat("M_PilD_BatuMerah", "#723C5C", "tex_batu_candi.png")
    m_emas = make_mat("M_PilD_Emas", "#F2C85B")
    m_inti = make_mat("M_Segel_Inti", "#E282FF", emit=2.2)

    root = bpy.data.objects.new("PilarSegelDurgaRoot", None)
    bpy.context.collection.objects.link(root)

    # 1. Umpak oktagonal bertingkat + 4 tanduk simbar melengkung keluar (siluet beda tegas dgn Stage 3!)
    bm_base = bmesh.new()
    add_cone(bm_base, (0, 0, 0.16), 1.24, 1.12, 0.32, segs=8)
    add_cone(bm_base, (0, 0, 0.42), 0.98, 0.86, 0.24, segs=8)
    for k in range(4):
        ang = math.pi * 0.25 + k * math.pi * 0.5
        c, s = math.cos(ang), math.sin(ang)
        add_tapered_tube(
            bm_base,
            [Vector((c * 0.78, s * 0.78, 0.45)), Vector((c * 1.04, s * 1.04, 0.82)), Vector((c * 0.92, s * 0.92, 1.12))],
            [(0.18, 0.14), (0.12, 0.10), (0.03, 0.03)],
            segs=6,
        )
    o_base = make_obj("PilD_UmpakBasalt", bm_base, m_batu, smooth=False, outline_w=1.0, parent=root)

    # 2. Badan Pilar Merah-Ungu Altar + 4 rusuk melengkung mengapit ruang kristal + mahkota tanduk
    bm_body = bmesh.new()
    add_cone(bm_body, (0, 0, 0.86), 0.68, 0.56, 0.68, segs=8)
    for k in range(4):
        ang = k * math.pi * 0.5
        c, s = math.cos(ang), math.sin(ang)
        add_tapered_tube(
            bm_body,
            [Vector((c * 0.44, s * 0.44, 1.16)), Vector((c * 0.58, s * 0.58, 1.72)), Vector((c * 0.42, s * 0.42, 2.26))],
            [(0.14, 0.12), (0.13, 0.11), (0.14, 0.12)],
            segs=6,
        )
    add_cone(bm_body, (0, 0, 2.42), 0.66, 0.48, 0.34, segs=8)
    add_cone(bm_body, (0, 0, 2.78), 0.42, 0.18, 0.40, segs=8)
    add_cone(bm_body, (0, 0, 3.12), 0.16, 0.03, 0.34, segs=8)
    o_body = make_obj("PilD_MonolitAltar", bm_body, m_merah, smooth=False, outline_w=1.0, parent=root)

    # 3. Cincin & sabuk emas candi
    bm_emas = bmesh.new()
    add_cone(bm_emas, (0, 0, 1.18), 0.60, 0.60, 0.10, segs=8)
    add_cone(bm_emas, (0, 0, 2.28), 0.58, 0.58, 0.10, segs=8)
    o_emas = make_obj("PilD_SabukEmas", bm_emas, m_emas, smooth=False, outline_w=0.6, parent=root)

    # 4. Node Terpisah: IntiSegelMesh (kristal ganda di tengah sangkar)
    bm_core = bmesh.new()
    add_cone(bm_core, (0, 0, 1.94), 0.28, 0.02, 0.48, segs=6)
    add_cone(bm_core, (0, 0, 1.48), 0.02, 0.28, 0.44, segs=6)
    o_core = make_obj("IntiSegelMesh", bm_core, m_inti, smooth=False, outline_w=0.0, parent=root)

    # 5. Node Terpisah: SerpihRuneGroup (4 lempeng rune mengorbit)
    shards_root = bpy.data.objects.new("SerpihRuneGroup", None)
    bpy.context.collection.objects.link(shards_root)
    shards_root.parent = root
    bm_sh = bmesh.new()
    for k in range(4):
        ang = k * math.pi * 0.5 + math.pi * 0.25
        c, s = math.cos(ang), math.sin(ang)
        add_box(bm_sh, (c * 0.86, s * 0.86, 1.72 + (k % 2) * 0.16), (0.16, 0.07, 0.48), (0.14, 0.0, ang + math.pi * 0.5))
    o_sh = make_obj("SerpihRuneMesh", bm_sh, m_inti, smooth=False, outline_w=0.0, parent=shards_root)

    export_static_glb([root, o_base, o_body, o_emas, o_core, shards_root, o_sh], glb_path)
    print("EXPORTED_PILAR_DURGA:", glb_path)


# ==============================================================================
# 3. BUNGA WIJAYA KUSUMA — HERBAL KE-40 LEGENDARIS (herbal_wijaya_kusuma.glb)
# ==============================================================================
def build_wijaya_kusuma_glb(glb_path: Path):
    clear_scene()
    m_batu = make_mat("M_WK_Batu", "#524964", "tex_batu_candi.png")
    m_daun = make_mat("M_WK_Daun", "#2C734C")
    m_daun_g = make_mat("M_WK_DaunGelap", "#194832")
    m_kelopak_l = make_mat("M_WK_KelopakLuar", "#F4E4B4", emit=0.55)
    m_kelopak_d = make_mat("M_WK_KelopakDalam", "#FFFDF2", emit=1.15)
    m_sari = make_mat("M_WK_BenangSari", "#FFE868", emit=2.2)

    root = bpy.data.objects.new("WijayaKusumaRoot", None)
    bpy.context.collection.objects.link(root)

    # 1. Celah batu basalt berlumut tempat tumbuhnya Wijaya Kusuma di gua
    bm_rk = bmesh.new()
    add_ellipsoid(bm_rk, (0, 0, 0.08), (0.42, 0.38, 0.14), subdivs=2)
    add_ellipsoid(bm_rk, (-0.22, 0.14, 0.12), (0.20, 0.18, 0.14), subdivs=1)
    add_ellipsoid(bm_rk, (0.24, -0.10, 0.11), (0.18, 0.16, 0.12), subdivs=1)
    o_rk = make_obj("WK_BatuDasar", bm_rk, m_batu, smooth=False, outline_w=0.9, parent=root)

    # 2. 7 Batang daun pipih melengkung khas Epiphyllum oxypetalum (Wijaya Kusuma!)
    bm_d1 = bmesh.new()
    bm_d2 = bmesh.new()
    for k in range(7):
        ang = 2.0 * math.pi * k / 7.0 + 0.18
        c, s = math.cos(ang), math.sin(ang)
        pts = [
            Vector((c * 0.08, s * 0.08, 0.14)),
            Vector((c * 0.28, s * 0.28, 0.36 + (k % 2) * 0.06)),
            Vector((c * 0.56, s * 0.56, 0.42 + (k % 2) * 0.05)),
            Vector((c * 0.72, s * 0.72, 0.28)),
        ]
        rads = [(0.05, 0.022), (0.11, 0.024), (0.12, 0.020), (0.02, 0.012)]
        add_tapered_tube(bm_d1 if k % 2 == 0 else bm_d2, pts, rads, segs=6)
    o_d1 = make_obj("WK_DaunPipih", bm_d1, m_daun, smooth=True, outline_w=0.95, parent=root)
    o_d2 = make_obj("WK_DaunGelap", bm_d2, m_daun_g, smooth=True, outline_w=0.95, parent=root)

    # 3. Tangkai melengkung + 2 lapis kelopak bunga mekar purnama (terbaca sangat jelas dari sudut 38°!)
    bm_kl = bmesh.new()
    for k in range(10):
        ang = 2.0 * math.pi * k / 10.0
        c, s = math.cos(ang), math.sin(ang)
        pts = [
            Vector((c * 0.06, s * 0.06, 0.48)),
            Vector((c * 0.28, s * 0.28, 0.56)),
            Vector((c * 0.52, s * 0.52, 0.52)),
        ]
        add_tapered_tube(bm_kl, pts, [(0.055, 0.018), (0.065, 0.018), (0.012, 0.010)], segs=6)
    o_kl = make_obj("WK_KelopakLuar", bm_kl, m_kelopak_l, smooth=True, outline_w=0.65, parent=root)

    bm_kd = bmesh.new()
    for k in range(8):
        ang = 2.0 * math.pi * k / 8.0 + math.pi / 8.0
        c, s = math.cos(ang), math.sin(ang)
        pts = [
            Vector((c * 0.05, s * 0.05, 0.52)),
            Vector((c * 0.20, s * 0.20, 0.68)),
            Vector((c * 0.34, s * 0.34, 0.72)),
        ]
        add_tapered_tube(bm_kd, pts, [(0.065, 0.022), (0.085, 0.022), (0.018, 0.012)], segs=6)
    o_kd = make_obj("WK_KelopakDalam", bm_kd, m_kelopak_d, smooth=True, outline_w=0.50, parent=root)

    # 4. Mahkota benang sari emas menyala di pusat bunga
    bm_sr = bmesh.new()
    add_ellipsoid(bm_sr, (0, 0, 0.62), (0.14, 0.14, 0.14), subdivs=2)
    for k in range(6):
        ang = 2.0 * math.pi * k / 6.0
        c, s = math.cos(ang), math.sin(ang)
        add_tapered_tube(
            bm_sr,
            [Vector((0, 0, 0.60)), Vector((c * 0.12, s * 0.12, 0.78))],
            [(0.016, 0.016), (0.026, 0.026)],
            segs=5,
        )
    o_sr = make_obj("WK_BenangSari", bm_sr, m_sari, smooth=True, outline_w=0.0, parent=root)

    export_static_glb([root, o_rk, o_d1, o_d2, o_kl, o_kd, o_sr], glb_path)
    print("EXPORTED_WIJAYA_KUSUMA:", glb_path)


# ==============================================================================
# 4. PRATINJAU EEVEE GABUNGAN 3 ASET ALTAR/HERBAL STAGE 4
# ==============================================================================
def render_env_preview(p_durga: Path, p_pil: Path, p_wk: Path, out_png: Path):
    clear_scene()
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_EEVEE"
    sc.render.resolution_x = 1440
    sc.render.resolution_y = 640
    sc.render.filepath = str(out_png)

    world = bpy.data.worlds.new("CaveEnvWorld")
    sc.world = world
    world.use_nodes = True
    bg_node = world.node_tree.nodes.get("Background")
    if bg_node:
        bg_node.inputs["Color"].default_value = srgb_to_linear("#1B132B")
        bg_node.inputs["Strength"].default_value = 0.75

    bpy.ops.mesh.primitive_plane_add(size=28.0, location=(0, 0, 0))
    fl = bpy.context.active_object
    fl.data.materials.append(make_mat("M_LantaiGuaEnv", "#3A2F4F"))

    for glb_p, loc, scl, rot_d in [
        (p_durga, (-2.6, 0.4, 0.0), (0.72, 0.72, 0.72), 14.0),
        (p_pil, (1.45, 0.0, 0.0), (0.95, 0.95, 0.95), -10.0),
        (p_wk, (3.45, -0.5, 0.0), (1.85, 1.85, 1.85), 0.0),
    ]:
        bpy.ops.import_scene.gltf(filepath=str(glb_p))
        for o in bpy.context.selected_objects:
            if o.parent is None:
                o.location = loc
                o.scale = scl
                o.rotation_euler = (0, 0, math.radians(rot_d))

    bpy.ops.object.light_add(type="SUN", location=(-4, -6, 9))
    sun = bpy.context.active_object
    sun.data.energy = 3.2
    sun.rotation_euler = (math.radians(46), math.radians(-16), math.radians(-38))

    bpy.ops.object.camera_add(location=(5.4, -9.2, 6.4))
    cam = bpy.context.active_object
    sc.camera = cam
    direction = Vector((0.3, 0.0, 1.85)) - cam.location
    cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    cam.data.lens = 48.0

    bpy.ops.render.render(write_still=True)
    print("SAVED_STAGE4_ENV_PREVIEW:", out_png)


def main():
    p_durga = OUT_ENV / "arca_dewi_durga_relung.glb"
    p_pil = OUT_ENV / "pilar_segel_durga.glb"
    p_wk = OUT_HERB / "herbal_wijaya_kusuma.glb"

    build_arca_durga_glb(p_durga)
    build_pilar_durga_glb(p_pil)
    build_wijaya_kusuma_glb(p_wk)
    render_env_preview(p_durga, p_pil, p_wk, PREV_DIR / "23b_pratinjau_lingkungan_stage4_blender.png")


if __name__ == "__main__":
    main()
