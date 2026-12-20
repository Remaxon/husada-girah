"""
39_bangun_tokoh_stage4_ravenswatch.py
Membangun 3 tokoh/musuh 3D ber-rig & beranimasi penuh khusus Stage 4 ("Dalam Gua Altar Kuil Dewi Durga")
serta 2 potret HUD 3D (Mpu Bharada & Calon Arang) bergaya Ravenswatch x Jawa Timur abad XI (masker tinta COLOR_0):

  1. assets/stage4_3d/boss/calon_arang_p1.glb
     - Final Boss Calon Arang / Walu Nateng Girah (~2.65 m melayang):
       jubah kain dodot ritual merah-anggur tua berlapis, sabuk & upavita emas,
       surai rambut tebal berkibar dramatis khas legenda Jawa/Bali (tanpa topi penyihir Barat!),
       jamang mahkota emas berukir, mata merah menyala, cakar ritual, serta Kitab Lipyakara
       berbingkai emas yang ikut mengorbit pada tulang `Kitab`!
     - 10 tulang, 4 klip NLA: `Melayang`, `Rapal`, `Retak`, `Kalah`.

  2. assets/stage4_3d/karakter/mpu_bharada_p1.glb
     - Mpu Bharada (~1.84 m, pandita sepuh Kahuripan):
       kain dodot & kampuh gading-putih berlapis, selendang upavita emas-kunyit,
       sanggul jatamakuta putih-perak + janggut tipis bijak, tongkat danda kayu ukir
       berujung padma emas & kristal mantra menyala!
     - 9 tulang, 2 klip NLA: `Diam`, `Restu`.

  3. assets/stage4_3d/musuh/bayangan_kabut_p1.glb
     - Bayangan Kabut (~1.78 m, minion Fase 1):
       selubung jubah kabut ungu gelap berjuntai ekor asap bergelombang, kerah kabut berduri,
       tudung berbayang dengan 2 mata magenta menyala, lengan cakar kabut, & inti roh di dada!
     - 7 tulang, 4 klip NLA: `Diam`, `Kejar`, `Serang`, `Tumbang`.

  4. Potret HUD 3D:
     - assets/stage4_3d/ui/potret_bharada_p1.png (256x256)
     - assets/stage4_3d/ui/potret_calon_arang_p1.png (256x256)

Konvensi arah: menghadap -Y di Blender -> otomatis +Z (Depan) di Godot 4.7.2!
"""

import math
from pathlib import Path
import bpy
import bmesh
from mathutils import Vector, Euler

OUT_BOSS = Path(r"c:\Calon Arang\assets\stage4_3d\boss")
OUT_KAR = Path(r"c:\Calon Arang\assets\stage4_3d\karakter")
OUT_MUSUH = Path(r"c:\Calon Arang\assets\stage4_3d\musuh")
OUT_UI = Path(r"c:\Calon Arang\assets\stage4_3d\ui")
PREV_DIR = Path(r"c:\Calon Arang\docs\studi_blender_jalur1")
for d in (OUT_BOSS, OUT_KAR, OUT_MUSUH, OUT_UI, PREV_DIR):
    d.mkdir(parents=True, exist_ok=True)


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def srgb_to_linear(hex_str: str):
    h = hex_str.lstrip("#")
    r, g, b = [int(h[i : i + 2], 16) / 255.0 for i in (0, 2, 4)]
    def conv(c):
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    return (conv(r), conv(g), conv(b), 1.0)


def make_mat(name: str, hex_col: str, emit: float = 0.0):
    if name in bpy.data.materials:
        return bpy.data.materials[name]
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    c = srgb_to_linear(hex_col)
    bsdf.inputs["Base Color"].default_value = c
    bsdf.inputs["Roughness"].default_value = 0.88
    if "Specular IOR Level" in bsdf.inputs:
        bsdf.inputs["Specular IOR Level"].default_value = 0.05
    if emit > 0.0 and "Emission Color" in bsdf.inputs:
        bsdf.inputs["Emission Color"].default_value = c
        bsdf.inputs["Emission Strength"].default_value = emit
    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    return mat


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


def bind_rigid(obj, arm, bone_name: str):
    vg = obj.vertex_groups.new(name=bone_name)
    vg.add([v.index for v in obj.data.vertices], 1.0, "REPLACE")
    mod = obj.modifiers.new(name="Armature", type="ARMATURE")
    mod.object = arm
    obj.parent = arm


def make_obj_from_bm(name: str, bm: bmesh.types.BMesh, mat, smooth=True, outline_w=1.0):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    obj.data.materials.append(mat)
    for p in obj.data.polygons:
        p.use_smooth = smooth
    paint_outline_mask(obj, outline_w)
    return obj


def add_ellipsoid(bm, center, radii, rot_euler=(0.0, 0.0, 0.0), subdivs=2):
    ret = bmesh.ops.create_icosphere(bm, subdivisions=subdivs, radius=1.0)
    rm = Euler(rot_euler, "XYZ").to_matrix()
    c = Vector(center)
    rx, ry, rz = radii
    for v in ret["verts"]:
        p = Vector((v.co.x * rx, v.co.y * ry, v.co.z * rz))
        v.co = c + (rm @ p)


def add_box(bm, center, size, rot_euler=(0.0, 0.0, 0.0)):
    ret = bmesh.ops.create_cube(bm, size=1.0)
    rm = Euler(rot_euler, "XYZ").to_matrix()
    c = Vector(center)
    sx, sy, sz = size
    for v in ret["verts"]:
        p = Vector((v.co.x * sx, v.co.y * sy, v.co.z * sz))
        v.co = c + (rm @ p)


def add_cone(bm, center, r1, r2, h, segs=8, rot_euler=(0.0, 0.0, 0.0)):
    ret = bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=segs, radius1=r1, radius2=r2, depth=h)
    rm = Euler(rot_euler, "XYZ").to_matrix()
    c = Vector(center)
    for v in ret["verts"]:
        v.co = c + (rm @ v.co)


def add_tapered_tube(bm, points, radii_xy, segs=12, cap_start=True, cap_end=True):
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
            vco = pt + right * (math.cos(a) * rx) + fwd * (math.sin(a) * ry)
            ring.append(bm.verts.new(vco))
        rings.append(ring)
    for r0, r1 in zip(rings[:-1], rings[1:]):
        for s in range(segs):
            sn = (s + 1) % segs
            bm.faces.new((r0[s], r0[sn], r1[sn], r1[s]))
    if cap_start and len(rings) > 0:
        bm.faces.new(list(reversed(rings[0])))
    if cap_end and len(rings) > 0:
        bm.faces.new(rings[-1])


def push_nla(arm, action, end_frame: int):
    if arm.animation_data is None:
        arm.animation_data_create()
    track = arm.animation_data.nla_tracks.new()
    track.name = action.name
    strip = track.strips.new(action.name, 0, action)
    strip.action_frame_start = 0
    strip.action_frame_end = end_frame
    arm.animation_data.action = None


def export_rigged_glb(arm, meshes, glb_path: Path):
    bpy.ops.object.mode_set(mode="OBJECT")
    bpy.context.scene.frame_set(0)
    bpy.ops.object.select_all(action="DESELECT")
    arm.select_set(True)
    for o in meshes:
        o.select_set(True)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.export_scene.gltf(
        filepath=str(glb_path),
        export_format="GLB",
        use_selection=True,
        export_yup=True,
        export_apply=False,
        export_animations=True,
        export_animation_mode="NLA_TRACKS",
        export_nla_strips=True,
        export_nla_strips_merged_animation_name="",
        export_bake_animation=True,
        export_optimize_animation_size=False,
        export_materials="EXPORT",
        export_vertex_color="ACTIVE",
        export_all_vertex_colors=True,
        export_attributes=True,
    )


# ==============================================================================
# 1. FINAL BOSS: CALON ARANG (calon_arang_p1.glb — 10 Tulang, 4 Klip NLA)
# ==============================================================================
def build_calon_arang_glb(glb_path: Path):
    clear_scene()
    m_jubah = make_mat("M_CA_Jubah", "#7D1B3F")
    m_jubah_gelap = make_mat("M_CA_JubahGelap", "#3B0D24")
    m_selendang = make_mat("M_CA_Selendang", "#A82858")
    m_emas = make_mat("M_CA_Emas", "#F0C55A")
    m_kulit = make_mat("M_CA_Kulit", "#D8C1B2")
    m_rambut = make_mat("M_CA_Rambut", "#23121E")
    m_mata = make_mat("M_CA_Mata", "#FF3B52", emit=2.6)
    m_aura = make_mat("M_CA_Aura", "#DE6CFF", emit=2.2)
    m_kitab = make_mat("M_CA_Kitab", "#FFE680", emit=1.5)

    arm_data = bpy.data.armatures.new("CalonArangArm")
    arm = bpy.data.objects.new("CalonArangArm", arm_data)
    bpy.context.collection.objects.link(arm)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="EDIT")
    eb = arm_data.edit_bones

    def add_b(name, head, tail, parent=None):
        b = eb.new(name)
        b.head = Vector(head)
        b.tail = Vector(tail)
        if parent:
            b.parent = eb[parent]
        return b

    add_b("Root", (0, 0, 0.20), (0, 0, 1.05))
    add_b("Skirt", (0, 0, 1.18), (0, 0.08, 0.25), "Root")
    add_b("Torso", (0, 0, 1.22), (0, -0.02, 2.02), "Root")
    add_b("Head", (0, -0.02, 2.04), (0, -0.04, 2.58), "Torso")
    add_b("HairMane", (0, 0.10, 2.26), (0, 0.56, 1.85), "Head")
    add_b("Arm_L", (-0.34, -0.02, 1.92), (-0.64, -0.18, 1.62), "Torso")
    add_b("ForeArm_L", (-0.64, -0.18, 1.62), (-0.82, -0.46, 1.80), "Arm_L")
    add_b("Arm_R", (0.34, -0.02, 1.92), (0.64, -0.18, 1.62), "Torso")
    add_b("ForeArm_R", (0.64, -0.18, 1.62), (0.82, -0.46, 1.80), "Arm_R")
    add_b("Kitab", (0.0, 0.0, 1.85), (0.0, -0.35, 1.85), "Root")

    bpy.ops.object.mode_set(mode="OBJECT")
    meshes = []

    # 1. Rok kain dodot ritual mengembang + 8 helai juntaian berkibar (siluet melayang megah!)
    bm = bmesh.new()
    add_tapered_tube(
        bm,
        [Vector((0, 0.06, 0.22)), Vector((0, 0.04, 0.62)), Vector((0, 0.02, 0.98)), Vector((0, 0.0, 1.28))],
        [(0.68, 0.54), (0.56, 0.44), (0.40, 0.32), (0.28, 0.24)],
        segs=14,
    )
    o_skirt = make_obj_from_bm("CA_JubahBawah", bm, m_jubah, smooth=True, outline_w=1.0)
    bind_rigid(o_skirt, arm, "Skirt")
    meshes.append(o_skirt)

    bm = bmesh.new()
    for k in range(8):
        a = 2.0 * math.pi * k / 8.0 + 0.2
        r0, r1, r2 = 0.44, 0.68, 0.80
        p0 = Vector((math.cos(a) * r0, math.sin(a) * r0 * 0.82, 1.10))
        p1 = Vector((math.cos(a) * r1, math.sin(a) * r1 * 0.82 + 0.06, 0.60))
        p2 = Vector((math.cos(a) * r2, math.sin(a) * r2 * 0.82 + 0.14, 0.18 + (k % 2) * 0.10))
        add_tapered_tube(bm, [p0, p1, p2], [(0.13, 0.04), (0.10, 0.03), (0.02, 0.02)], segs=6)
    o_tat = make_obj_from_bm("CA_JuntaianGelap", bm, m_jubah_gelap, smooth=True, outline_w=1.0)
    bind_rigid(o_tat, arm, "Skirt")
    meshes.append(o_tat)

    # 2. Torso kemben ritual + kerah tinggi bahu bersayap ala relief Kahuripan
    bm = bmesh.new()
    add_tapered_tube(
        bm,
        [Vector((0, 0.0, 1.24)), Vector((0, -0.02, 1.58)), Vector((0, -0.02, 1.94)), Vector((0, -0.02, 2.06))],
        [(0.26, 0.21), (0.31, 0.24), (0.35, 0.24), (0.16, 0.15)],
        segs=12,
    )
    # Mantel kerah gelap berdiri tinggi di belakang bahu (membingkai wajah pucat di kamera 38°!)
    add_tapered_tube(
        bm,
        [Vector((-0.46, 0.12, 1.88)), Vector((-0.34, 0.22, 2.28)), Vector((0.0, 0.28, 2.48)), Vector((0.34, 0.22, 2.28)), Vector((0.46, 0.12, 1.88))],
        [(0.11, 0.05), (0.13, 0.05), (0.15, 0.06), (0.13, 0.05), (0.11, 0.05)],
        segs=8,
    )
    o_torso = make_obj_from_bm("CA_KembenKerah", bm, m_jubah_gelap, smooth=True, outline_w=1.0)
    bind_rigid(o_torso, arm, "Torso")
    meshes.append(o_torso)

    # 3. Selendang merah-magenta ritual menjuntai panjang di depan & samping
    bm = bmesh.new()
    add_tapered_tube(
        bm,
        [Vector((0, -0.22, 1.32)), Vector((0, -0.34, 0.92)), Vector((0, -0.44, 0.42))],
        [(0.16, 0.03), (0.14, 0.03), (0.06, 0.02)],
        segs=8,
    )
    for sx in (-1.0, 1.0):
        add_tapered_tube(
            bm,
            [Vector((sx * 0.36, -0.04, 1.96)), Vector((sx * 0.62, 0.08, 1.52)), Vector((sx * 0.84, 0.24, 0.94))],
            [(0.09, 0.03), (0.11, 0.03), (0.04, 0.02)],
            segs=7,
        )
    o_sash = make_obj_from_bm("CA_Selendang", bm, m_selendang, smooth=True, outline_w=0.85)
    bind_rigid(o_sash, arm, "Torso")
    meshes.append(o_sash)

    # 4. Ornamen emas Jawa (kalung kace, ikat pinggang pending, upavita silang, sumping bahu)
    bm = bmesh.new()
    add_tapered_tube(
        bm,
        [Vector((0, 0.0, 1.24)), Vector((0, 0.0, 1.35))],
        [(0.29, 0.24), (0.29, 0.24)],
        segs=12,
    )
    add_ellipsoid(bm, (0.0, -0.25, 1.30), (0.13, 0.06, 0.09), subdivs=2)  # Pending emas
    add_tapered_tube(
        bm,
        [Vector((-0.24, -0.14, 1.94)), Vector((0.0, -0.26, 1.76)), Vector((0.24, -0.14, 1.94))],
        [(0.05, 0.03), (0.08, 0.03), (0.05, 0.03)],
        segs=8,
    )
    for sx in (-1.0, 1.0):
        add_ellipsoid(bm, (sx * 0.40, -0.02, 1.94), (0.16, 0.14, 0.09), (0.0, sx * -0.30, 0.0), subdivs=2)
    o_gold = make_obj_from_bm("CA_PerhiasanEmas", bm, m_emas, smooth=True, outline_w=0.65)
    bind_rigid(o_gold, arm, "Torso")
    meshes.append(o_gold)

    # 5. Kepala pucat berwibawa + wajah terpahat (hidung, alis tajam, mulut murka) + mahkota jamang emas
    bm = bmesh.new()
    add_ellipsoid(bm, (0, -0.03, 2.24), (0.19, 0.21, 0.25), subdivs=3)
    add_cone(bm, (0, -0.02, 2.02), 0.09, 0.10, 0.16, segs=10)
    # Hidung & tulang pipi terpahat
    add_tapered_tube(bm, [Vector((0, -0.22, 2.28)), Vector((0, -0.265, 2.20)), Vector((0, -0.23, 2.18))], [(0.024, 0.020), (0.028, 0.024), (0.022, 0.018)], segs=6)
    for sx in (-1.0, 1.0):
        add_ellipsoid(bm, (sx * 0.19, -0.02, 2.23), (0.038, 0.048, 0.065), subdivs=2)  # Telinga
    o_head = make_obj_from_bm("CA_Kepala", bm, m_kulit, smooth=True, outline_w=0.9)
    bind_rigid(o_head, arm, "Head")
    meshes.append(o_head)

    bm = bmesh.new()
    # Jamang emas berundak + sumping telinga khas Jawa Timur (bukan topi penyihir!)
    add_tapered_tube(
        bm,
        [Vector((-0.20, -0.12, 2.38)), Vector((0.0, -0.22, 2.48)), Vector((0.20, -0.12, 2.38))],
        [(0.04, 0.03), (0.08, 0.04), (0.04, 0.03)],
        segs=8,
    )
    add_cone(bm, (0.0, -0.12, 2.66), 0.14, 0.02, 0.34, segs=8)
    for sx in (-1.0, 1.0):
        add_cone(bm, (sx * 0.21, -0.02, 2.36), 0.055, 0.015, 0.24, segs=6, rot_euler=(0.0, sx * -0.45, 0.0))
    o_crown = make_obj_from_bm("CA_JamangMahkota", bm, m_emas, smooth=True, outline_w=0.6)
    bind_rigid(o_crown, arm, "Head")
    meshes.append(o_crown)

    bm = bmesh.new()
    for sx in (-0.072, 0.072):
        add_ellipsoid(bm, (sx, -0.226, 2.26), (0.036, 0.020, 0.024), (0, 0, sx * -2.6), subdivs=2)
    o_eyes = make_obj_from_bm("CA_MataMerah", bm, m_mata, smooth=True, outline_w=0.0)
    bind_rigid(o_eyes, arm, "Head")
    meshes.append(o_eyes)

    # Alis tajam murka & garis bibir tegas
    bm_br = bmesh.new()
    for sx in (-1.0, 1.0):
        add_tapered_tube(
            bm_br,
            [Vector((sx * 0.03, -0.232, 2.295)), Vector((sx * 0.125, -0.206, 2.328))],
            [(0.014, 0.012), (0.008, 0.008)],
            segs=6,
        )
    add_tapered_tube(
        bm_br,
        [Vector((-0.055, -0.222, 2.132)), Vector((0.0, -0.238, 2.142)), Vector((0.055, -0.222, 2.132))],
        [(0.010, 0.008), (0.013, 0.010), (0.010, 0.008)],
        segs=6,
    )
    o_br = make_obj_from_bm("CA_AlisMulut", bm_br, m_rambut, smooth=True, outline_w=0.0)
    bind_rigid(o_br, arm, "Head")
    meshes.append(o_br)

    # 6. Surai rambut hitam tebal terurai & berkibar liar (ciri ikonik Walu Nateng Girah!)
    bm = bmesh.new()
    add_ellipsoid(bm, (0.0, 0.08, 2.30), (0.28, 0.26, 0.27), subdivs=2)
    strand_specs = [
        (-0.26, 0.06, 2.32, -0.58, 0.22, 1.98, -0.74, 0.36, 1.50),
        (-0.14, 0.14, 2.36, -0.34, 0.36, 2.02, -0.44, 0.52, 1.48),
        (0.00, 0.18, 2.40, 0.00, 0.44, 2.06, 0.00, 0.62, 1.42),
        (0.14, 0.14, 2.36, 0.34, 0.36, 2.02, 0.44, 0.52, 1.48),
        (0.26, 0.06, 2.32, 0.58, 0.22, 1.98, 0.74, 0.36, 1.50),
        (-0.22, 0.12, 2.46, -0.46, 0.30, 2.54, -0.66, 0.44, 2.38),
        (0.22, 0.12, 2.46, 0.46, 0.30, 2.54, 0.66, 0.44, 2.38),
    ]
    for x0, y0, z0, x1, y1, z1, x2, y2, z2 in strand_specs:
        add_tapered_tube(
            bm,
            [Vector((x0, y0, z0)), Vector((x1, y1, z1)), Vector((x2, y2, z2))],
            [(0.12, 0.10), (0.10, 0.08), (0.025, 0.025)],
            segs=7,
        )
    o_hair = make_obj_from_bm("CA_SuraiRambut", bm, m_rambut, smooth=True, outline_w=1.0)
    bind_rigid(o_hair, arm, "HairMane")
    meshes.append(o_hair)

    # 7. Lengan & tangan panjang merapal teluh + bola bara aura di kedua telapak
    for side, sx in (("L", -1.0), ("R", 1.0)):
        bm_u = bmesh.new()
        add_tapered_tube(
            bm_u,
            [Vector((sx * 0.34, -0.02, 1.92)), Vector((sx * 0.50, -0.10, 1.76)), Vector((sx * 0.64, -0.18, 1.62))],
            [(0.095, 0.095), (0.08, 0.08), (0.072, 0.072)],
            segs=8,
        )
        o_u = make_obj_from_bm(f"CA_LenganAtas_{side}", bm_u, m_kulit, smooth=True, outline_w=0.9)
        bind_rigid(o_u, arm, f"Arm_{side}")
        meshes.append(o_u)

        bm_f = bmesh.new()
        add_tapered_tube(
            bm_f,
            [Vector((sx * 0.64, -0.18, 1.62)), Vector((sx * 0.74, -0.32, 1.70)), Vector((sx * 0.82, -0.46, 1.80))],
            [(0.07, 0.07), (0.06, 0.06), (0.055, 0.055)],
            segs=8,
        )
        # Jemari panjang tajam ala tokoh mistis
        for k in (-1, 0, 1):
            add_tapered_tube(
                bm_f,
                [Vector((sx * 0.82 + k * 0.025, -0.46, 1.80)), Vector((sx * 0.88 + k * 0.04, -0.58, 1.88))],
                [(0.022, 0.022), (0.008, 0.008)],
                segs=5,
            )
        o_f = make_obj_from_bm(f"CA_LenganBawah_{side}", bm_f, m_kulit, smooth=True, outline_w=0.85)
        bind_rigid(o_f, arm, f"ForeArm_{side}")
        meshes.append(o_f)

        bm_a = bmesh.new()
        add_ellipsoid(bm_a, (sx * 0.84, -0.56, 1.94), (0.11, 0.11, 0.11), subdivs=2)
        o_a = make_obj_from_bm(f"CA_BolaAura_{side}", bm_a, m_aura, smooth=True, outline_w=0.0)
        bind_rigid(o_a, arm, f"ForeArm_{side}")
        meshes.append(o_a)

    # 8. Kitab Lipyakara (naskah lontar tebal berlapis emas mengorbit di sisi kanan!)
    bm_k = bmesh.new()
    add_box(bm_k, (1.16, -0.26, 1.86), (0.48, 0.30, 0.09), (0.24, -0.20, 0.30))
    add_box(bm_k, (1.16, -0.26, 1.92), (0.52, 0.34, 0.03), (0.24, -0.20, 0.30))
    o_kitab = make_obj_from_bm("CA_KitabLipyakara", bm_k, m_kitab, smooth=False, outline_w=0.6)
    bind_rigid(o_kitab, arm, "Kitab")
    meshes.append(o_kitab)

    # --- 4 KLIP ANIMASI NLA CALON ARANG ---
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="POSE")
    pb = arm.pose.bones
    for b in pb:
        b.rotation_mode = "XYZ"

    def reset_p():
        for b in pb:
            b.location = (0, 0, 0)
            b.rotation_euler = (0, 0, 0)

    def key_all(fr: int):
        for b in pb:
            b.keyframe_insert("location", frame=fr)
            b.keyframe_insert("rotation_euler", frame=fr)

    # 1. Melayang (loop agung & menyeramkan, Kitab berputar!)
    a_mel = bpy.data.actions.new("Melayang")
    a_mel.use_fake_user = True
    arm.animation_data_create()
    arm.animation_data.action = a_mel
    for fr, k, rot_k in [(0, 0.0, 0.0), (16, 1.0, 90.0), (32, 0.0, 180.0), (48, -1.0, 270.0), (64, 0.0, 360.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Root"].location = (0, 0, 0.14 * k)
        pb["Torso"].rotation_euler = (math.radians(-4.0 + 4.0 * k), 0, 0)
        pb["Head"].rotation_euler = (math.radians(3.0 * k), 0, math.radians(6.0 * k))
        pb["HairMane"].rotation_euler = (math.radians(8.0 * k), 0, math.radians(-5.0 * k))
        pb["Skirt"].rotation_euler = (math.radians(5.0 * k), 0, 0)
        pb["Arm_L"].rotation_euler = (math.radians(-12.0 - 8.0 * k), 0, math.radians(-10.0))
        pb["Arm_R"].rotation_euler = (math.radians(-12.0 + 8.0 * k), 0, math.radians(10.0))
        pb["ForeArm_L"].rotation_euler = (math.radians(-16.0 * k), 0, 0)
        pb["ForeArm_R"].rotation_euler = (math.radians(16.0 * k), 0, 0)
        pb["Kitab"].rotation_euler = (0, math.radians(rot_k), 0)
        pb["Kitab"].location = (0, 0, 0.10 * k)
        key_all(fr)
    push_nla(arm, a_mel, 64)

    # 2. Rapal (mengerahkan mantra: kedua lengan mengarah depan, tubuh melengkung)
    a_rap = bpy.data.actions.new("Rapal")
    a_rap.use_fake_user = True
    arm.animation_data.action = a_rap
    for fr, k in [(0, 0.0), (8, -0.5), (16, 1.0), (26, 0.8), (36, 0.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Root"].location = (0, 0, 0.20 * max(0.0, k))
        pb["Torso"].rotation_euler = (math.radians(14.0 * k), 0, 0)
        pb["Head"].rotation_euler = (math.radians(-10.0 * k), 0, 0)
        pb["HairMane"].rotation_euler = (math.radians(16.0 * k), 0, 0)
        pb["Arm_L"].rotation_euler = (math.radians(-42.0 * k), 0, math.radians(22.0 * k))
        pb["Arm_R"].rotation_euler = (math.radians(-42.0 * k), 0, math.radians(-22.0 * k))
        pb["ForeArm_L"].rotation_euler = (math.radians(-28.0 * k), 0, 0)
        pb["ForeArm_R"].rotation_euler = (math.radians(-28.0 * k), 0, 0)
        pb["Kitab"].location = (0, -0.35 * k, 0.15 * k)
        key_all(fr)
    push_nla(arm, a_rap, 36)

    # 3. Retak (perisai retak 25 detik — terhuyung & goyah menahan celah!)
    a_ret = bpy.data.actions.new("Retak")
    a_ret.use_fake_user = True
    arm.animation_data.action = a_ret
    for fr, k in [(0, 0.0), (10, 1.0), (20, -1.0), (30, 1.0), (40, 0.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Root"].location = (0, 0, -0.18 + 0.05 * k)
        pb["Torso"].rotation_euler = (math.radians(18.0 + 4.0 * k), math.radians(8.0 * k), 0)
        pb["Head"].rotation_euler = (math.radians(14.0), 0, math.radians(-12.0 * k))
        pb["HairMane"].rotation_euler = (math.radians(-12.0 + 6.0 * k), 0, 0)
        pb["Arm_L"].rotation_euler = (math.radians(-32.0), 0, math.radians(38.0))
        pb["Arm_R"].rotation_euler = (math.radians(-32.0), 0, math.radians(-38.0))
        pb["Kitab"].rotation_euler = (math.radians(18.0 * k), math.radians(120.0 * (fr / 40.0)), math.radians(-14.0 * k))
        key_all(fr)
    push_nla(arm, a_ret, 40)

    # 4. Kalah (runtuh berlutut di altar setelah 3 fase perisai hancur!)
    a_kal = bpy.data.actions.new("Kalah")
    a_kal.use_fake_user = True
    arm.animation_data.action = a_kal
    for fr, k in [(0, 0.0), (16, 0.7), (32, 1.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Root"].location = (0, 0, -0.58 * k)
        pb["Torso"].rotation_euler = (math.radians(36.0 * k), 0, 0)
        pb["Head"].rotation_euler = (math.radians(28.0 * k), 0, 0)
        pb["Arm_L"].rotation_euler = (math.radians(26.0 * k), 0, math.radians(18.0 * k))
        pb["Arm_R"].rotation_euler = (math.radians(26.0 * k), 0, math.radians(-18.0 * k))
        pb["Kitab"].location = (0, 0, -1.25 * k)
        key_all(fr)
    push_nla(arm, a_kal, 32)

    export_rigged_glb(arm, meshes, glb_path)
    print("EXPORTED_CALON_ARANG:", glb_path)


# ==============================================================================
# 2. MPU BHARADA (mpu_bharada_p1.glb — 9 Tulang, 2 Klip NLA)
# ==============================================================================
def build_mpu_bharada_glb(glb_path: Path):
    clear_scene()
    m_jubah = make_mat("M_Bh_Jubah", "#EFE8D6")
    m_lipat = make_mat("M_Bh_JubahLipat", "#D4C9B2")
    m_selendang = make_mat("M_Bh_Selendang", "#E6AF42")
    m_emas = make_mat("M_Bh_Emas", "#F5D46C")
    m_kulit = make_mat("M_Bh_Kulit", "#C99262")
    m_rambut = make_mat("M_Bh_Rambut", "#E6E2DA")
    m_kayu = make_mat("M_Bh_Kayu", "#6A4528")
    m_kristal = make_mat("M_Bh_Kristal", "#FFF28A", emit=2.4)
    m_mata_p = make_mat("M_Mata_Putih", "#F6F1E8")
    m_mata_i = make_mat("M_Mata_Iris", "#231815")

    arm_data = bpy.data.armatures.new("MpuBharadaArm")
    arm = bpy.data.objects.new("MpuBharadaArm", arm_data)
    bpy.context.collection.objects.link(arm)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="EDIT")
    eb = arm_data.edit_bones

    def add_b(name, head, tail, parent=None):
        b = eb.new(name)
        b.head = Vector(head)
        b.tail = Vector(tail)
        if parent:
            b.parent = eb[parent]
        return b

    add_b("Root", (0, 0, 0.0), (0, 0, 0.85))
    add_b("Skirt", (0, 0, 0.88), (0, 0, 0.04), "Root")
    add_b("Torso", (0, 0, 0.88), (0, 0, 1.44), "Root")
    add_b("Head", (0, 0, 1.46), (0, 0, 1.84), "Torso")
    add_b("Selendang", (0, 0.08, 1.38), (0, 0.22, 0.72), "Torso")
    add_b("Arm_L", (-0.28, 0.0, 1.38), (-0.42, -0.18, 1.00), "Torso")
    add_b("Arm_R", (0.28, 0.0, 1.38), (0.38, -0.22, 1.04), "Torso")
    add_b("Staff", (-0.42, -0.20, 0.0), (-0.42, -0.20, 1.96), "Arm_L")
    add_b("Kristal", (-0.42, -0.20, 1.98), (-0.42, -0.20, 2.22), "Staff")

    bpy.ops.object.mode_set(mode="OBJECT")
    meshes = []

    # 1. Kain dodot & jubah putih gading berlapis (berdiri mantap di tanah z=0)
    bm = bmesh.new()
    add_tapered_tube(
        bm,
        [Vector((0, 0, 0.02)), Vector((0, 0, 0.45)), Vector((0, 0, 0.90))],
        [(0.40, 0.34), (0.35, 0.29), (0.27, 0.22)],
        segs=14,
    )
    o_sk = make_obj_from_bm("Bh_KainBawah", bm, m_jubah, smooth=True, outline_w=1.0)
    bind_rigid(o_sk, arm, "Skirt")
    meshes.append(o_sk)

    bm = bmesh.new()
    # Lipatan wiron kain depan
    add_box(bm, (0.0, -0.29, 0.48), (0.22, 0.06, 0.84), (-0.06, 0.0, 0.0))
    o_wiron = make_obj_from_bm("Bh_WironKain", bm, m_lipat, smooth=True, outline_w=0.7)
    bind_rigid(o_wiron, arm, "Skirt")
    meshes.append(o_wiron)

    # 2. Badan atas jubah pandita + bahu mantap
    bm = bmesh.new()
    add_tapered_tube(
        bm,
        [Vector((0, 0, 0.88)), Vector((0, 0, 1.18)), Vector((0, 0, 1.44))],
        [(0.26, 0.21), (0.28, 0.22), (0.24, 0.19)],
        segs=12,
    )
    o_torso = make_obj_from_bm("Bh_JubahAtas", bm, m_jubah, smooth=True, outline_w=1.0)
    bind_rigid(o_torso, arm, "Torso")
    meshes.append(o_torso)

    # 3. Selendang upavita emas-kunyit menyilang bahu & punggung + sabuk emas
    bm = bmesh.new()
    add_tapered_tube(
        bm,
        [Vector((-0.24, -0.10, 1.42)), Vector((0.0, -0.23, 1.18)), Vector((0.25, -0.12, 0.94))],
        [(0.075, 0.03), (0.085, 0.03), (0.075, 0.03)],
        segs=8,
    )
    add_tapered_tube(
        bm,
        [Vector((0, 0, 0.86)), Vector((0, 0, 0.96))],
        [(0.29, 0.24), (0.29, 0.24)],
        segs=12,
    )
    o_upavita = make_obj_from_bm("Bh_Upavita", bm, m_selendang, smooth=True, outline_w=0.7)
    bind_rigid(o_upavita, arm, "Torso")
    meshes.append(o_upavita)

    bm = bmesh.new()
    add_tapered_tube(
        bm,
        [Vector((-0.20, 0.12, 1.40)), Vector((-0.14, 0.22, 1.04)), Vector((-0.08, 0.26, 0.56))],
        [(0.12, 0.035), (0.14, 0.035), (0.09, 0.025)],
        segs=8,
    )
    o_sel = make_obj_from_bm("Bh_SelendangBelakang", bm, m_selendang, smooth=True, outline_w=0.8)
    bind_rigid(o_sel, arm, "Selendang")
    meshes.append(o_sel)

    # 4. Kepala pandita sepuh halus (subdivs=3), hidung, telinga, sanggul jatamakuta, kumis & janggut bijak
    bm = bmesh.new()
    add_ellipsoid(bm, (0, -0.01, 1.60), (0.155, 0.168, 0.190), subdivs=3)
    add_cone(bm, (0, 0, 1.44), 0.082, 0.088, 0.13, segs=10)
    # Hidung terpahat & sepasang telinga
    add_tapered_tube(bm, [Vector((0, -0.165, 1.63)), Vector((0, -0.198, 1.575)), Vector((0, -0.172, 1.555))], [(0.020, 0.018), (0.024, 0.020), (0.018, 0.016)], segs=6)
    for sx in (-1.0, 1.0):
        add_ellipsoid(bm, (sx * 0.155, -0.01, 1.595), (0.030, 0.042, 0.056), subdivs=2)
    o_head = make_obj_from_bm("Bh_Kepala", bm, m_kulit, smooth=True, outline_w=0.9)
    bind_rigid(o_head, arm, "Head")
    meshes.append(o_head)

    bm = bmesh.new()
    # Rambut & sanggul jatamakuta putih-perak + alis bijak + kumis & janggut melengkung halus
    add_ellipsoid(bm, (0, 0.04, 1.66), (0.165, 0.165, 0.152), subdivs=3)
    add_cone(bm, (0, 0.02, 1.84), 0.105, 0.055, 0.22, segs=12)
    add_ellipsoid(bm, (0, 0.02, 1.95), (0.075, 0.075, 0.075), subdivs=2)
    # Alis perak bijak
    for sx in (-1.0, 1.0):
        add_tapered_tube(
            bm,
            [Vector((sx * 0.022, -0.170, 1.655)), Vector((sx * 0.095, -0.148, 1.648))],
            [(0.014, 0.010), (0.009, 0.008)],
            segs=6,
        )
    # Kumis melengkung & janggut pendek meruncing halus
    add_tapered_tube(
        bm,
        [Vector((-0.078, -0.146, 1.525)), Vector((0.0, -0.180, 1.542)), Vector((0.078, -0.146, 1.525))],
        [(0.014, 0.010), (0.022, 0.014), (0.014, 0.010)],
        segs=7,
    )
    add_tapered_tube(
        bm,
        [Vector((0, -0.145, 1.50)), Vector((0, -0.164, 1.43)), Vector((0, -0.152, 1.355))],
        [(0.078, 0.036), (0.062, 0.032), (0.022, 0.016)],
        segs=10,
    )
    o_hair = make_obj_from_bm("Bh_RambutJanggut", bm, m_rambut, smooth=True, outline_w=0.85)
    bind_rigid(o_hair, arm, "Head")
    meshes.append(o_hair)

    bm = bmesh.new()
    add_tapered_tube(bm, [Vector((0, 0.02, 1.74)), Vector((0, 0.02, 1.80))], [(0.115, 0.115), (0.105, 0.105)], segs=12)
    o_band = make_obj_from_bm("Bh_IkatEmas", bm, m_emas, smooth=True, outline_w=0.5)
    bind_rigid(o_band, arm, "Head")
    meshes.append(o_band)

    bm_ew = bmesh.new()
    bm_ei = bmesh.new()
    for sx in (-0.056, 0.056):
        add_ellipsoid(bm_ew, (sx, -0.160, 1.615), (0.026, 0.016, 0.019), subdivs=2)
        add_ellipsoid(bm_ei, (sx, -0.174, 1.615), (0.014, 0.010, 0.015), subdivs=2)
    o_ew = make_obj_from_bm("Bh_MataPutih", bm_ew, m_mata_p, smooth=True, outline_w=0.0)
    o_ei = make_obj_from_bm("Bh_MataIris", bm_ei, m_mata_i, smooth=True, outline_w=0.0)
    bind_rigid(o_ew, arm, "Head")
    bind_rigid(o_ei, arm, "Head")
    meshes.extend([o_ew, o_ei])

    # 5. Lengan (kiri memegang tongkat danda, kanan siap mudra restu!)
    for side, sx in (("L", -1.0), ("R", 1.0)):
        bm_sl = bmesh.new()
        add_tapered_tube(
            bm_sl,
            [Vector((sx * 0.26, 0.0, 1.38)), Vector((sx * 0.36, -0.10, 1.18)), Vector((sx * 0.40, -0.20, 1.04))],
            [(0.095, 0.095), (0.085, 0.085), (0.075, 0.075)],
            segs=8,
        )
        o_sl = make_obj_from_bm(f"Bh_Lengan_{side}", bm_sl, m_jubah, smooth=True, outline_w=0.9)
        bind_rigid(o_sl, arm, f"Arm_{side}")
        meshes.append(o_sl)

        bm_h = bmesh.new()
        add_ellipsoid(bm_h, (sx * 0.41, -0.22, 1.00), (0.06, 0.065, 0.065), subdivs=2)
        o_h = make_obj_from_bm(f"Bh_Tangan_{side}", bm_h, m_kulit, smooth=True, outline_w=0.7)
        bind_rigid(o_h, arm, f"Arm_{side}")
        meshes.append(o_h)

    # 6. Tongkat Danda kayu ukir + mahkota teratai emas + kristal mantra melayang di ujung!
    bm_st = bmesh.new()
    add_cone(bm_st, (-0.42, -0.22, 0.96), 0.036, 0.032, 1.92, segs=8)
    o_st = make_obj_from_bm("Bh_TongkatKayu", bm_st, m_kayu, smooth=True, outline_w=0.85)
    bind_rigid(o_st, arm, "Staff")
    meshes.append(o_st)

    bm_fin = bmesh.new()
    add_cone(bm_fin, (-0.42, -0.22, 1.92), 0.04, 0.13, 0.16, segs=8)
    for k in range(4):
        ang = k * math.pi * 0.5
        px = -0.42 + math.cos(ang) * 0.11
        py = -0.22 + math.sin(ang) * 0.11
        add_cone(bm_fin, (px, py, 2.02), 0.04, 0.01, 0.16, segs=5, rot_euler=(math.sin(ang) * 0.25, -math.cos(ang) * 0.25, 0.0))
    o_fin = make_obj_from_bm("Bh_PadmaTongkat", bm_fin, m_emas, smooth=True, outline_w=0.55)
    bind_rigid(o_fin, arm, "Staff")
    meshes.append(o_fin)

    bm_kr = bmesh.new()
    add_cone(bm_kr, (-0.42, -0.22, 2.15), 0.085, 0.01, 0.16, segs=6)
    add_cone(bm_kr, (-0.42, -0.22, 2.01), 0.01, 0.085, 0.12, segs=6)
    o_kr = make_obj_from_bm("Bh_KristalMantra", bm_kr, m_kristal, smooth=False, outline_w=0.0)
    bind_rigid(o_kr, arm, "Kristal")
    meshes.append(o_kr)

    # --- 2 KLIP ANIMASI NLA MPU BHARADA ---
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="POSE")
    pb = arm.pose.bones
    for b in pb:
        b.rotation_mode = "XYZ"

    def reset_p():
        for b in pb:
            b.location = (0, 0, 0)
            b.rotation_euler = (0, 0, 0)

    def key_all(fr: int):
        for b in pb:
            b.keyframe_insert("location", frame=fr)
            b.keyframe_insert("rotation_euler", frame=fr)

    # 1. Diam (napas tenang & kristal mantra berputar halus)
    a_diam = bpy.data.actions.new("Diam")
    a_diam.use_fake_user = True
    arm.animation_data_create()
    arm.animation_data.action = a_diam
    for fr, k, rk in [(0, 0.0, 0.0), (16, 1.0, 90.0), (32, 0.0, 180.0), (48, -1.0, 270.0), (64, 0.0, 360.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Torso"].rotation_euler = (math.radians(2.0 * k), 0, 0)
        pb["Head"].rotation_euler = (math.radians(-2.0 * k), 0, math.radians(4.0 * k))
        pb["Selendang"].rotation_euler = (math.radians(4.0 * k), 0, 0)
        pb["Kristal"].location = (0, 0, 0.05 * k)
        pb["Kristal"].rotation_euler = (0, math.radians(rk), 0)
        key_all(fr)
    push_nla(arm, a_diam, 64)

    # 2. Restu (mengangkat tongkat & tangan kanan memberi restu mantra emas!)
    a_res = bpy.data.actions.new("Restu")
    a_res.use_fake_user = True
    arm.animation_data.action = a_res
    for fr, k in [(0, 0.0), (14, 1.0), (28, 1.0), (42, 0.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Torso"].rotation_euler = (math.radians(-4.0 * k), 0, 0)
        pb["Arm_L"].rotation_euler = (math.radians(-24.0 * k), 0, math.radians(-8.0 * k))
        pb["Arm_R"].rotation_euler = (math.radians(-58.0 * k), 0, math.radians(-14.0 * k))
        pb["Kristal"].location = (0, 0, 0.12 * k)
        pb["Kristal"].rotation_euler = (0, math.radians(180.0 * (fr / 42.0)), 0)
        key_all(fr)
    push_nla(arm, a_res, 42)

    export_rigged_glb(arm, meshes, glb_path)
    print("EXPORTED_MPU_BHARADA:", glb_path)


# ==============================================================================
# 3. BAYANGAN KABUT (bayangan_kabut_p1.glb — 7 Tulang, 4 Klip NLA)
# ==============================================================================
def build_bayangan_kabut_glb(glb_path: Path):
    clear_scene()
    m_jubah = make_mat("M_BK_Jubah", "#56207C")
    m_gelap = make_mat("M_BK_JubahGelap", "#250D3D")
    m_kabut = make_mat("M_BK_Kabut", "#8E3EC9")
    m_cakar = make_mat("M_BK_Cakar", "#3A155A")
    m_mata = make_mat("M_BK_Mata", "#FF7AF6", emit=2.6)
    m_inti = make_mat("M_BK_Inti", "#E068FF", emit=2.0)

    arm_data = bpy.data.armatures.new("BayanganKabutArm")
    arm = bpy.data.objects.new("BayanganKabutArm", arm_data)
    bpy.context.collection.objects.link(arm)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="EDIT")
    eb = arm_data.edit_bones

    def add_b(name, head, tail, parent=None):
        b = eb.new(name)
        b.head = Vector(head)
        b.tail = Vector(tail)
        if parent:
            b.parent = eb[parent]
        return b

    add_b("Root", (0, 0, 0.16), (0, 0, 0.88))
    add_b("Tendrils", (0, 0.04, 0.84), (0, 0.24, 0.18), "Root")
    add_b("Torso", (0, 0, 0.88), (0, -0.06, 1.48), "Root")
    add_b("Head", (0, -0.06, 1.48), (0, -0.14, 1.84), "Torso")
    add_b("Arm_L", (-0.36, -0.04, 1.38), (-0.56, -0.44, 1.06), "Torso")
    add_b("Arm_R", (0.36, -0.04, 1.38), (0.56, -0.44, 1.06), "Torso")
    add_b("Core", (0, -0.22, 1.18), (0, -0.36, 1.18), "Torso")

    bpy.ops.object.mode_set(mode="OBJECT")
    meshes = []

    # 1. Ekor kabut berpilin & 5 sulur compang-camping
    bm = bmesh.new()
    add_tapered_tube(
        bm,
        [Vector((0, 0.22, 0.14)), Vector((0, 0.14, 0.44)), Vector((0, 0.04, 0.74)), Vector((0, 0.0, 0.96))],
        [(0.04, 0.04), (0.18, 0.16), (0.30, 0.26), (0.34, 0.28)],
        segs=10,
    )
    for k in range(5):
        a = 2.0 * math.pi * k / 5.0 + 0.3
        p0 = Vector((math.cos(a) * 0.30, math.sin(a) * 0.25, 0.88))
        p1 = Vector((math.cos(a) * 0.38, math.sin(a) * 0.32 + 0.10, 0.52))
        p2 = Vector((math.cos(a) * 0.28, math.sin(a) * 0.26 + 0.22, 0.20 + (k % 2) * 0.08))
        add_tapered_tube(bm, [p0, p1, p2], [(0.10, 0.05), (0.07, 0.04), (0.02, 0.02)], segs=6)
    o_tend = make_obj_from_bm("BK_SulurKabut", bm, m_gelap, smooth=True, outline_w=1.0)
    bind_rigid(o_tend, arm, "Tendrils")
    meshes.append(o_tend)

    # 2. Tubuh jubah kabut + kerah bahu bergerigi
    bm = bmesh.new()
    add_tapered_tube(
        bm,
        [Vector((0, 0.0, 0.86)), Vector((0, -0.04, 1.18)), Vector((0, -0.06, 1.48))],
        [(0.32, 0.26), (0.38, 0.30), (0.34, 0.26)],
        segs=10,
    )
    o_body = make_obj_from_bm("BK_JubahAtas", bm, m_jubah, smooth=True, outline_w=1.0)
    bind_rigid(o_body, arm, "Torso")
    meshes.append(o_body)

    bm = bmesh.new()
    for sx in (-1.0, 1.0):
        add_tapered_tube(
            bm,
            [Vector((sx * 0.28, 0.04, 1.44)), Vector((sx * 0.50, 0.12, 1.62)), Vector((sx * 0.62, 0.20, 1.76))],
            [(0.12, 0.08), (0.08, 0.05), (0.02, 0.02)],
            segs=6,
        )
    o_mantle = make_obj_from_bm("BK_KerahKabut", bm, m_kabut, smooth=True, outline_w=0.85)
    bind_rigid(o_mantle, arm, "Torso")
    meshes.append(o_mantle)

    # 3. Tudung runcing + wajah bayangan gelap + 2 mata magenta menyala
    bm = bmesh.new()
    add_ellipsoid(bm, (0, -0.05, 1.62), (0.26, 0.28, 0.26), subdivs=2)
    add_tapered_tube(
        bm,
        [Vector((0, 0.08, 1.76)), Vector((0, 0.26, 1.84)), Vector((0, 0.44, 1.78))],
        [(0.18, 0.16), (0.11, 0.10), (0.02, 0.02)],
        segs=7,
    )
    o_hood = make_obj_from_bm("BK_Tudung", bm, m_jubah, smooth=True, outline_w=1.0)
    bind_rigid(o_hood, arm, "Head")
    meshes.append(o_hood)

    bm = bmesh.new()
    add_ellipsoid(bm, (0, -0.22, 1.60), (0.16, 0.12, 0.16), subdivs=2)
    o_face = make_obj_from_bm("BK_WajahGelap", bm, m_gelap, smooth=True, outline_w=0.0)
    bind_rigid(o_face, arm, "Head")
    meshes.append(o_face)

    bm = bmesh.new()
    for sx in (-0.075, 0.075):
        add_ellipsoid(bm, (sx, -0.32, 1.62), (0.042, 0.022, 0.028), (0, 0, sx * -2.2), subdivs=1)
    o_eyes = make_obj_from_bm("BK_Mata", bm, m_mata, smooth=True, outline_w=0.0)
    bind_rigid(o_eyes, arm, "Head")
    meshes.append(o_eyes)

    # 4. Lengan cakar kabut & inti dada berpendar
    for side, sx in (("L", -1.0), ("R", 1.0)):
        bm_a = bmesh.new()
        add_tapered_tube(
            bm_a,
            [Vector((sx * 0.34, -0.04, 1.38)), Vector((sx * 0.48, -0.24, 1.22)), Vector((sx * 0.56, -0.44, 1.08))],
            [(0.09, 0.08), (0.075, 0.07), (0.06, 0.055)],
            segs=7,
        )
        for k in (-1, 0, 1):
            add_tapered_tube(
                bm_a,
                [Vector((sx * 0.56 + k * 0.03, -0.44, 1.08)), Vector((sx * 0.62 + k * 0.05, -0.64, 1.00))],
                [(0.028, 0.025), (0.008, 0.008)],
                segs=5,
            )
        o_a = make_obj_from_bm(f"BK_Cakar_{side}", bm_a, m_cakar, smooth=True, outline_w=0.9)
        bind_rigid(o_a, arm, f"Arm_{side}")
        meshes.append(o_a)

    bm_c = bmesh.new()
    add_ellipsoid(bm_c, (0, -0.26, 1.18), (0.11, 0.08, 0.16), subdivs=1)
    o_c = make_obj_from_bm("BK_Inti", bm_c, m_inti, smooth=False, outline_w=0.0)
    bind_rigid(o_c, arm, "Core")
    meshes.append(o_c)

    # --- 4 KLIP ANIMASI NLA BAYANGAN KABUT ---
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="POSE")
    pb = arm.pose.bones
    for b in pb:
        b.rotation_mode = "XYZ"

    def reset_p():
        for b in pb:
            b.location = (0, 0, 0)
            b.rotation_euler = (0, 0, 0)

    def key_all(fr: int):
        for b in pb:
            b.keyframe_insert("location", frame=fr)
            b.keyframe_insert("rotation_euler", frame=fr)

    # 1. Diam
    a_d = bpy.data.actions.new("Diam")
    a_d.use_fake_user = True
    arm.animation_data_create()
    arm.animation_data.action = a_d
    for fr, k in [(0, 0.0), (14, 1.0), (28, 0.0), (42, -1.0), (56, 0.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Root"].location = (0, 0, 0.12 * k)
        pb["Tendrils"].rotation_euler = (math.radians(8.0 * k), 0, math.radians(6.0 * k))
        pb["Arm_L"].rotation_euler = (math.radians(8.0 * k), 0, 0)
        pb["Arm_R"].rotation_euler = (math.radians(-8.0 * k), 0, 0)
        key_all(fr)
    push_nla(arm, a_d, 56)

    # 2. Kejar
    a_k = bpy.data.actions.new("Kejar")
    a_k.use_fake_user = True
    arm.animation_data.action = a_k
    for fr, k in [(0, 0.0), (10, 1.0), (20, 0.0), (30, -1.0), (40, 0.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Root"].location = (0, 0, 0.08 + 0.08 * k)
        pb["Torso"].rotation_euler = (math.radians(16.0 + 4.0 * k), 0, 0)
        pb["Tendrils"].rotation_euler = (math.radians(22.0 + 8.0 * k), 0, 0)
        pb["Arm_L"].rotation_euler = (math.radians(-26.0 + 10.0 * k), 0, 0)
        pb["Arm_R"].rotation_euler = (math.radians(-26.0 - 10.0 * k), 0, 0)
        key_all(fr)
    push_nla(arm, a_k, 40)

    # 3. Serang
    a_s = bpy.data.actions.new("Serang")
    a_s.use_fake_user = True
    arm.animation_data.action = a_s
    for fr, k in [(0, 0.0), (6, -0.7), (14, 1.0), (24, 0.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Torso"].rotation_euler = (math.radians(24.0 * k), 0, 0)
        pb["Arm_L"].rotation_euler = (math.radians(-48.0 * k), 0, math.radians(22.0 * k))
        pb["Arm_R"].rotation_euler = (math.radians(-48.0 * k), 0, math.radians(-22.0 * k))
        key_all(fr)
    push_nla(arm, a_s, 24)

    # 4. Tumbang
    a_t = bpy.data.actions.new("Tumbang")
    a_t.use_fake_user = True
    arm.animation_data.action = a_t
    for fr, k in [(0, 0.0), (12, 0.65), (24, 1.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Root"].location = (0, 0, -0.72 * k)
        pb["Torso"].rotation_euler = (math.radians(68.0 * k), 0, math.radians(22.0 * k))
        pb["Arm_L"].rotation_euler = (math.radians(38.0 * k), 0, math.radians(-24.0 * k))
        pb["Arm_R"].rotation_euler = (math.radians(38.0 * k), 0, math.radians(24.0 * k))
        key_all(fr)
    push_nla(arm, a_t, 24)

    export_rigged_glb(arm, meshes, glb_path)
    print("EXPORTED_BAYANGAN_KABUT:", glb_path)


# ==============================================================================
# 4. RENDER POTRET HUD 3D (Mpu Bharada & Calon Arang) + PRATINJAU GABUNGAN
# ==============================================================================
PORTRAIT_MAT_COLORS = {
    "M_CA_Jubah": ("#7D1B3F", "#3D0A1F", False),
    "M_CA_JubahGelap": ("#3B0D24", "#1B0411", False),
    "M_CA_Selendang": ("#A82858", "#5A102E", False),
    "M_CA_Emas": ("#F0C55A", "#A87B22", False),
    "M_CA_Kulit": ("#D8C1B2", "#9A8075", False),
    "M_CA_Rambut": ("#23121E", "#10060D", False),
    "M_CA_Mata": ("#FF3B52", "#FF3B52", True),
    "M_CA_Aura": ("#DE6CFF", "#DE6CFF", True),
    "M_CA_Kitab": ("#FFE680", "#C49E32", False),
    "M_Bh_Jubah": ("#EFE8D6", "#B3A890", False),
    "M_Bh_JubahLipat": ("#D4C9B2", "#9B907A", False),
    "M_Bh_Selendang": ("#E6AF42", "#9D6E19", False),
    "M_Bh_Emas": ("#F5D46C", "#AC8226", False),
    "M_Bh_Kulit": ("#D69B6A", "#9E6A43", False),
    "M_Bh_Rambut": ("#ECE8DF", "#B4AEA2", False),
    "M_Bh_Kayu": ("#6A4528", "#3D2412", False),
    "M_Bh_Kristal": ("#FFF28A", "#FFF28A", True),
    "M_Mata_Putih": ("#F6F1E8", "#F6F1E8", True),
    "M_Mata_Iris": ("#231815", "#231815", True),
}


def _convert_scene_to_ink_toon_portrait():
    # Terapkan cel-shading 2-step berwarna asli + outline tinta #231815 serasi potret_wira_p1.png!
    ink_mat = bpy.data.materials.new("M_InkOutline_Potret")
    ink_mat.use_nodes = True
    ink_mat.use_backface_culling = True
    nt = ink_mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    em = nt.nodes.new("ShaderNodeEmission")
    em.inputs["Color"].default_value = srgb_to_linear("#231815")
    em.inputs["Strength"].default_value = 1.0
    nt.links.new(em.outputs["Emission"], out.inputs["Surface"])

    for mat in list(bpy.data.materials):
        if mat == ink_mat or not mat.use_nodes:
            continue
        cfg = None
        for prefix, val in PORTRAIT_MAT_COLORS.items():
            if mat.name.startswith(prefix):
                cfg = val
                break
        if cfg is None:
            continue
        lit_c = srgb_to_linear(cfg[0])
        sh_c = srgb_to_linear(cfg[1])
        is_unshaded = cfg[2]
        nt = mat.node_tree
        nt.nodes.clear()
        out = nt.nodes.new("ShaderNodeOutputMaterial")
        if is_unshaded:
            em = nt.nodes.new("ShaderNodeEmission")
            em.inputs["Color"].default_value = lit_c
            em.inputs["Strength"].default_value = 1.05
            nt.links.new(em.outputs["Emission"], out.inputs["Surface"])
        else:
            diff = nt.nodes.new("ShaderNodeBsdfDiffuse")
            diff.inputs["Color"].default_value = (1.0, 1.0, 1.0, 1.0)
            s2r = nt.nodes.new("ShaderNodeShaderToRGB")
            ramp = nt.nodes.new("ShaderNodeValToRGB")
            ramp.color_ramp.interpolation = "CONSTANT"
            ramp.color_ramp.elements[0].position = 0.0
            ramp.color_ramp.elements[0].color = sh_c
            ramp.color_ramp.elements[1].position = 0.34
            ramp.color_ramp.elements[1].color = lit_c
            nt.links.new(diff.outputs["BSDF"], s2r.inputs["Shader"])
            nt.links.new(s2r.outputs["Color"], ramp.inputs["Fac"])
            nt.links.new(ramp.outputs["Color"], out.inputs["Surface"])

    for obj in list(bpy.data.objects):
        if obj.type != "MESH":
            continue
        if any(k in obj.name for k in ("Mata", "Alis", "BolaAura", "Kristal")):
            continue
        obj.data.materials.append(ink_mat)
        mod = obj.modifiers.new("InkOutline", "SOLIDIFY")
        mod.thickness = 0.010
        mod.offset = 1.0
        mod.use_flip_normals = True
        mod.material_offset = len(obj.data.materials) - 1


def render_portrait(glb_path: Path, out_png: Path, target_z: float, ortho_scale: float, bg_hex: str, yaw_deg: float):
    clear_scene()
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_EEVEE"
    sc.render.resolution_x = 256
    sc.render.resolution_y = 256
    sc.render.film_transparent = False
    sc.view_settings.view_transform = "Standard"
    sc.view_settings.look = "None"
    sc.render.filepath = str(out_png)

    world = bpy.data.worlds.new("PotretWorld")
    sc.world = world
    world.use_nodes = True
    bg_node = world.node_tree.nodes.get("Background")
    if bg_node:
        bg_node.inputs["Color"].default_value = srgb_to_linear(bg_hex)
        bg_node.inputs["Strength"].default_value = 1.0

    bpy.ops.import_scene.gltf(filepath=str(glb_path))
    for o in bpy.context.selected_objects:
        if o.parent is None:
            o.rotation_euler = (0, 0, math.radians(yaw_deg))

    _convert_scene_to_ink_toon_portrait()

    bpy.ops.object.light_add(type="SUN", location=(2.2, -3.0, 4.5))
    sun = bpy.context.active_object
    sun.data.energy = 2.6
    sun.rotation_euler = (math.radians(52), math.radians(12), math.radians(28))

    cd = bpy.data.cameras.new("CamPortrait")
    cd.type = "ORTHO"
    cd.ortho_scale = ortho_scale
    cam = bpy.data.objects.new("CamPortrait", cd)
    bpy.context.collection.objects.link(cam)
    cam.location = (0.0, -3.2, target_z + 0.05)
    cam.rotation_euler = (Vector((0.0, 0.0, target_z)) - cam.location).to_track_quat("-Z", "Y").to_euler()
    sc.camera = cam

    bpy.ops.render.render(write_still=True)
    print("SAVED_PORTRAIT:", out_png)


def render_combined_preview(p_ca: Path, p_bh: Path, p_bk: Path, out_png: Path):
    clear_scene()
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_EEVEE"
    sc.render.resolution_x = 1440
    sc.render.resolution_y = 640
    sc.render.filepath = str(out_png)

    world = bpy.data.worlds.new("CaveWorld")
    sc.world = world
    world.use_nodes = True
    bg_node = world.node_tree.nodes.get("Background")
    if bg_node:
        bg_node.inputs["Color"].default_value = srgb_to_linear("#1E152E")
        bg_node.inputs["Strength"].default_value = 0.7

    bpy.ops.mesh.primitive_plane_add(size=22.0, location=(0, 0, 0))
    fl = bpy.context.active_object
    fl.data.materials.append(make_mat("M_LantaiGua", "#3D3152"))

    for glb_p, x_pos, rot_d in [(p_bh, -2.25, 18.0), (p_ca, 0.0, 0.0), (p_bk, 2.25, -18.0)]:
        bpy.ops.import_scene.gltf(filepath=str(glb_p))
        for o in bpy.context.selected_objects:
            if o.parent is None:
                o.location = (x_pos, 0.0, 0.0)
                o.rotation_euler = (0, 0, math.radians(rot_d))

    bpy.ops.object.light_add(type="SUN", location=(-4, -5, 8))
    sun = bpy.context.active_object
    sun.data.energy = 3.2
    sun.rotation_euler = (math.radians(46), math.radians(-16), math.radians(-38))

    bpy.ops.object.camera_add(location=(5.2, -7.8, 5.8))
    cam = bpy.context.active_object
    sc.camera = cam
    direction = Vector((0.0, 0.0, 1.35)) - cam.location
    cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    cam.data.lens = 50.0

    bpy.ops.render.render(write_still=True)
    print("SAVED_STAGE4_CHAR_PREVIEW:", out_png)


def main():
    p_ca = OUT_BOSS / "calon_arang_p1.glb"
    p_bh = OUT_KAR / "mpu_bharada_p1.glb"
    p_bk = OUT_MUSUH / "bayangan_kabut_p1.glb"

    build_calon_arang_glb(p_ca)
    build_mpu_bharada_glb(p_bh)
    build_bayangan_kabut_glb(p_bk)

    render_portrait(p_bh, OUT_UI / "potret_bharada_p1.png", 1.62, 0.88, "#314231", -16.0)
    render_portrait(p_ca, OUT_UI / "potret_calon_arang_p1.png", 2.28, 1.28, "#3B1732", 16.0)
    render_combined_preview(p_ca, p_bh, p_bk, PREV_DIR / "23a_pratinjau_tokoh_stage4_blender.png")


if __name__ == "__main__":
    main()
