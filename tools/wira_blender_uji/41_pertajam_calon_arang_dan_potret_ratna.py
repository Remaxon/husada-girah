"""
41_pertajam_calon_arang_dan_potret_ratna.py
Mempertajam desain Final Boss Calon Arang V2 (calon_arang_p1.glb — 11 tulang, 4 klip NLA)
serta merender 2 potret HUD 3D cel-shaded bertinta (#231815) seragam:
  1. assets/stage4_3d/boss/calon_arang_p1.glb  (Calon Arang V2: lebih agung ~2.95m, Prabhamandala lidah api
     belakang berukir, jamang 3-puncak & sumping emas tinggi, kerah badong lebar + sampur sayap,
     11 helai surai rambut berombak, kuku ritual Pancanaka, dan Kitab Lipyakara terbuka berlontar!)
  2. assets/stage3_3d/ui/potret_ratna_p1.png   (256x256 cel-shaded tinta dari ratna_manggali_p1.glb!)
  3. assets/stage4_3d/ui/potret_calon_arang_p1.png (256x256 cel-shaded tinta dari Calon Arang V2!)
"""

import math
from pathlib import Path
import bpy
import bmesh
from mathutils import Vector, Euler

OUT_BOSS = Path(r"c:\Calon Arang\assets\stage4_3d\boss")
OUT_UI_S4 = Path(r"c:\Calon Arang\assets\stage4_3d\ui")
OUT_UI_S3 = Path(r"c:\Calon Arang\assets\stage3_3d\ui")
RATNA_GLB = Path(r"c:\Calon Arang\assets\stage3_3d\karakter\ratna_manggali_p1.glb")
PREV_DIR = Path(r"c:\Calon Arang\docs\studi_blender_jalur1")
for d in (OUT_BOSS, OUT_UI_S4, OUT_UI_S3, PREV_DIR):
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


def add_ring_torus(bm, center, major_r, minor_r, seg_u=24, seg_v=8, normal_axis="Y"):
    rings = []
    c = Vector(center)
    for i in range(seg_u):
        u = 2.0 * math.pi * i / seg_u
        cu, su = math.cos(u), math.sin(u)
        ring = []
        for j in range(seg_v):
            v = 2.0 * math.pi * j / seg_v
            cv, sv = math.cos(v), math.sin(v)
            rr = major_r + minor_r * cv
            if normal_axis == "Y":
                p = Vector((rr * cu, minor_r * sv, rr * su))
            else:
                p = Vector((rr * cu, rr * su, minor_r * sv))
            ring.append(bm.verts.new(c + p))
        rings.append(ring)
    for i in range(seg_u):
        r0 = rings[i]
        r1 = rings[(i + 1) % seg_u]
        for j in range(seg_v):
            jn = (j + 1) % seg_v
            bm.faces.new((r0[j], r1[j], r1[jn], r0[jn]))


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
# 1. FINAL BOSS CALON ARANG V2 (calon_arang_p1.glb — 11 Tulang, 4 Klip NLA)
#    Siluet agung ~2.95 m, Prabhamandala lidah api belakang berukir, jamang 3-puncak,
#    kerah badong lebar + sampur sayap, 11 helai surai rambut, cakar Pancanaka,
#    & Kitab Lipyakara terbuka berlontar!
# ==============================================================================
def build_calon_arang_v2_glb(glb_path: Path):
    clear_scene()
    m_jubah = make_mat("M_CA_Jubah", "#851A42")
    m_jubah_gelap = make_mat("M_CA_JubahGelap", "#320A1F")
    m_selendang = make_mat("M_CA_Selendang", "#C42E66")
    m_emas = make_mat("M_CA_Emas", "#F5CB5C")
    m_kulit = make_mat("M_CA_Kulit", "#E2CBBF")
    m_rambut = make_mat("M_CA_Rambut", "#1F0E1B")
    m_cakar = make_mat("M_CA_Cakar", "#4D122C")
    m_mata = make_mat("M_CA_Mata", "#FF3854", emit=2.8)
    m_aura = make_mat("M_CA_Aura", "#E672FF", emit=2.4)
    m_prabha = make_mat("M_CA_Prabha", "#D65BFF", emit=2.2)
    m_kitab = make_mat("M_CA_Kitab", "#FFE88A", emit=1.6)
    m_kitab_sampul = make_mat("M_CA_KitabSampul", "#5E1032")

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

    add_b("Root", (0, 0, 0.24), (0, 0, 1.18))
    add_b("Skirt", (0, 0, 1.28), (0, 0.10, 0.24), "Root")
    add_b("Torso", (0, 0, 1.32), (0, -0.02, 2.18), "Root")
    add_b("Head", (0, -0.02, 2.20), (0, -0.04, 2.84), "Torso")
    add_b("HairMane", (0, 0.12, 2.44), (0, 0.66, 1.88), "Head")
    add_b("Arm_L", (-0.38, -0.02, 2.08), (-0.72, -0.18, 1.74), "Torso")
    add_b("ForeArm_L", (-0.72, -0.18, 1.74), (-0.94, -0.50, 1.94), "Arm_L")
    add_b("Arm_R", (0.38, -0.02, 2.08), (0.72, -0.18, 1.74), "Torso")
    add_b("ForeArm_R", (0.72, -0.18, 1.74), (0.94, -0.50, 1.94), "Arm_R")
    add_b("Kitab", (0.0, 0.0, 2.04), (0.0, -0.38, 2.04), "Root")
    add_b("Prabhamandala", (0.0, 0.32, 2.28), (0.0, 0.32, 2.86), "Torso")

    bpy.ops.object.mode_set(mode="OBJECT")
    meshes = []

    # 1. Rok kain dodot ritual berlapis & 10 helai juntaian lancip berkibar
    bm = bmesh.new()
    add_tapered_tube(
        bm,
        [Vector((0, 0.08, 0.20)), Vector((0, 0.05, 0.66)), Vector((0, 0.02, 1.06)), Vector((0, 0.0, 1.38))],
        [(0.78, 0.60), (0.62, 0.48), (0.44, 0.34), (0.30, 0.25)],
        segs=16,
    )
    o_skirt = make_obj_from_bm("CA_JubahBawah", bm, m_jubah, smooth=True, outline_w=1.0)
    bind_rigid(o_skirt, arm, "Skirt")
    meshes.append(o_skirt)

    bm = bmesh.new()
    for k in range(10):
        a = 2.0 * math.pi * k / 10.0 + 0.16
        r0, r1, r2 = 0.46, 0.74, 0.92
        p0 = Vector((math.cos(a) * r0, math.sin(a) * r0 * 0.80, 1.22))
        p1 = Vector((math.cos(a) * r1, math.sin(a) * r1 * 0.80 + 0.08, 0.66))
        p2 = Vector((math.cos(a) * r2, math.sin(a) * r2 * 0.80 + 0.18, 0.14 + (k % 2) * 0.12))
        add_tapered_tube(bm, [p0, p1, p2], [(0.14, 0.04), (0.11, 0.03), (0.02, 0.02)], segs=6)
    o_tat = make_obj_from_bm("CA_JuntaianGelap", bm, m_jubah_gelap, smooth=True, outline_w=1.0)
    bind_rigid(o_tat, arm, "Skirt")
    meshes.append(o_tat)

    # 2. Torso kemben ritual + kerah badong bersayap lebar membingkai bahu & leher
    bm = bmesh.new()
    add_tapered_tube(
        bm,
        [Vector((0, 0.0, 1.34)), Vector((0, -0.02, 1.72)), Vector((0, -0.02, 2.08)), Vector((0, -0.02, 2.22))],
        [(0.28, 0.22), (0.34, 0.25), (0.40, 0.26), (0.17, 0.16)],
        segs=14,
    )
    # Kerah badong punggung melebar tajam seperti sayap ukir Jawa Timur
    add_tapered_tube(
        bm,
        [
            Vector((-0.66, 0.08, 1.96)),
            Vector((-0.52, 0.20, 2.38)),
            Vector((-0.24, 0.28, 2.62)),
            Vector((0.0, 0.30, 2.68)),
            Vector((0.24, 0.28, 2.62)),
            Vector((0.52, 0.20, 2.38)),
            Vector((0.66, 0.08, 1.96)),
        ],
        [(0.11, 0.04), (0.15, 0.05), (0.16, 0.06), (0.17, 0.06), (0.16, 0.06), (0.15, 0.05), (0.11, 0.04)],
        segs=8,
    )
    o_torso = make_obj_from_bm("CA_KembenKerah", bm, m_jubah_gelap, smooth=True, outline_w=1.0)
    bind_rigid(o_torso, arm, "Torso")
    meshes.append(o_torso)

    # 3. Selendang sampur merah-magenta berkibar lebar di kiri, kanan & wiron depan (siluet V agung!)
    bm = bmesh.new()
    add_tapered_tube(
        bm,
        [Vector((0, -0.24, 1.44)), Vector((0, -0.38, 0.96)), Vector((0, -0.50, 0.36))],
        [(0.18, 0.03), (0.16, 0.03), (0.06, 0.02)],
        segs=8,
    )
    for sx in (-1.0, 1.0):
        add_tapered_tube(
            bm,
            [
                Vector((sx * 0.40, -0.02, 2.12)),
                Vector((sx * 0.78, 0.08, 1.88)),
                Vector((sx * 1.10, 0.22, 1.46)),
                Vector((sx * 1.24, 0.36, 0.90)),
            ],
            [(0.10, 0.03), (0.15, 0.03), (0.14, 0.03), (0.04, 0.02)],
            segs=8,
        )
    o_sash = make_obj_from_bm("CA_Selendang", bm, m_selendang, smooth=True, outline_w=0.9)
    bind_rigid(o_sash, arm, "Torso")
    meshes.append(o_sash)

    # 4. Ornamen emas Jawa Timur: pending pinggang, kalung kace 2 lapis, kelat bahu, & lis kerah badong!
    bm = bmesh.new()
    add_tapered_tube(bm, [Vector((0, 0.0, 1.34)), Vector((0, 0.0, 1.47))], [(0.32, 0.26), (0.32, 0.26)], segs=14)
    add_ellipsoid(bm, (0.0, -0.27, 1.41), (0.16, 0.07, 0.11), subdivs=2)  # Pending emas besar
    # Kalung kace lebar + upavita silang dada
    add_tapered_tube(
        bm,
        [Vector((-0.28, -0.16, 2.10)), Vector((0.0, -0.30, 1.88)), Vector((0.28, -0.16, 2.10))],
        [(0.06, 0.03), (0.10, 0.035), (0.06, 0.03)],
        segs=8,
    )
    add_tapered_tube(
        bm,
        [Vector((-0.34, -0.12, 2.04)), Vector((0.0, -0.28, 1.72)), Vector((0.34, -0.12, 2.04))],
        [(0.04, 0.025), (0.06, 0.025), (0.04, 0.025)],
        segs=8,
    )
    # Lis emas puncak kerah badong + pelindung bahu tajam (sumping bahu)
    add_tapered_tube(
        bm,
        [Vector((-0.66, 0.06, 1.98)), Vector((-0.52, 0.18, 2.42)), Vector((0.0, 0.28, 2.74)), Vector((0.52, 0.18, 2.42)), Vector((0.66, 0.06, 1.98))],
        [(0.04, 0.04), (0.05, 0.05), (0.06, 0.05), (0.05, 0.05), (0.04, 0.04)],
        segs=6,
    )
    for sx in (-1.0, 1.0):
        add_ellipsoid(bm, (sx * 0.44, -0.02, 2.10), (0.20, 0.16, 0.10), (0.0, sx * -0.35, 0.0), subdivs=2)
        add_cone(bm, (sx * 0.56, 0.02, 2.16), 0.08, 0.015, 0.26, segs=6, rot_euler=(0.0, sx * -0.72, 0.0))
    o_gold = make_obj_from_bm("CA_PerhiasanEmas", bm, m_emas, smooth=True, outline_w=0.65)
    bind_rigid(o_gold, arm, "Torso")
    meshes.append(o_gold)

    # 5. Kepala pucat berwibawa + wajah terpahat tajam + mahkota jamang 3-puncak & sumping telinga tinggi!
    bm = bmesh.new()
    add_ellipsoid(bm, (0, -0.03, 2.42), (0.205, 0.225, 0.265), subdivs=3)
    add_cone(bm, (0, -0.02, 2.18), 0.095, 0.105, 0.18, segs=10)
    add_tapered_tube(bm, [Vector((0, -0.235, 2.46)), Vector((0, -0.285, 2.38)), Vector((0, -0.245, 2.35))], [(0.026, 0.022), (0.030, 0.025), (0.022, 0.018)], segs=6)
    for sx in (-1.0, 1.0):
        add_ellipsoid(bm, (sx * 0.205, -0.02, 2.41), (0.042, 0.050, 0.068), subdivs=2)
    o_head = make_obj_from_bm("CA_Kepala", bm, m_kulit, smooth=True, outline_w=0.9)
    bind_rigid(o_head, arm, "Head")
    meshes.append(o_head)

    bm = bmesh.new()
    # Jamang emas 3-puncak berukir tinggi (siluet ratu sakti Jawa Timur terbaca super jelas dari 38°!)
    add_tapered_tube(
        bm,
        [Vector((-0.23, -0.12, 2.56)), Vector((0.0, -0.24, 2.68)), Vector((0.23, -0.12, 2.56))],
        [(0.045, 0.035), (0.095, 0.045), (0.045, 0.035)],
        segs=8,
    )
    # Puncak tengah tinggi + 2 puncak samping melengkung
    add_cone(bm, (0.0, -0.12, 2.94), 0.16, 0.02, 0.48, segs=8)
    for sx in (-1.0, 1.0):
        add_cone(bm, (sx * 0.15, -0.14, 2.80), 0.085, 0.015, 0.34, segs=6, rot_euler=(0.0, sx * -0.34, 0.0))
        # Sumping telinga panjang melengkung khas Jawa-Bali
        add_tapered_tube(
            bm,
            [Vector((sx * 0.22, -0.02, 2.40)), Vector((sx * 0.30, 0.06, 2.56)), Vector((sx * 0.36, 0.16, 2.74))],
            [(0.050, 0.025), (0.058, 0.025), (0.015, 0.015)],
            segs=6,
        )
    o_crown = make_obj_from_bm("CA_JamangMahkota", bm, m_emas, smooth=True, outline_w=0.65)
    bind_rigid(o_crown, arm, "Head")
    meshes.append(o_crown)

    # Mata bara merah menyala + permata urna merah-bara di dahi!
    bm = bmesh.new()
    for sx in (-0.078, 0.078):
        add_ellipsoid(bm, (sx, -0.244, 2.44), (0.040, 0.022, 0.026), (0, 0, sx * -2.8), subdivs=2)
    add_ellipsoid(bm, (0.0, -0.246, 2.53), (0.024, 0.018, 0.036), subdivs=2)  # Urna dahi menyala
    o_eyes = make_obj_from_bm("CA_MataMerah", bm, m_mata, smooth=True, outline_w=0.0)
    bind_rigid(o_eyes, arm, "Head")
    meshes.append(o_eyes)

    # Alis tajam menukik & bibir murka tegas
    bm_br = bmesh.new()
    for sx in (-1.0, 1.0):
        add_tapered_tube(
            bm_br,
            [Vector((sx * 0.030, -0.250, 2.482)), Vector((sx * 0.138, -0.220, 2.522))],
            [(0.016, 0.013), (0.009, 0.009)],
            segs=6,
        )
    add_tapered_tube(
        bm_br,
        [Vector((-0.062, -0.238, 2.305)), Vector((0.0, -0.256, 2.318)), Vector((0.062, -0.238, 2.305))],
        [(0.011, 0.009), (0.014, 0.011), (0.011, 0.009)],
        segs=6,
    )
    o_br = make_obj_from_bm("CA_AlisMulut", bm_br, m_rambut, smooth=True, outline_w=0.0)
    bind_rigid(o_br, arm, "Head")
    meshes.append(o_br)

    # 6. Surai rambut hitam tebal berombak (11 helaian berlapis — ciri ikonik Calon Arang!)
    bm = bmesh.new()
    add_ellipsoid(bm, (0.0, 0.09, 2.48), (0.31, 0.29, 0.30), subdivs=2)
    strand_specs = [
        (-0.30, 0.06, 2.50, -0.68, 0.22, 2.10, -0.88, 0.38, 1.54),
        (-0.20, 0.14, 2.54, -0.48, 0.34, 2.12, -0.62, 0.54, 1.48),
        (-0.10, 0.18, 2.58, -0.24, 0.42, 2.16, -0.32, 0.62, 1.44),
        (0.00, 0.20, 2.60, 0.00, 0.48, 2.18, 0.00, 0.72, 1.38),
        (0.10, 0.18, 2.58, 0.24, 0.42, 2.16, 0.32, 0.62, 1.44),
        (0.20, 0.14, 2.54, 0.48, 0.34, 2.12, 0.62, 0.54, 1.48),
        (0.30, 0.06, 2.50, 0.68, 0.22, 2.10, 0.88, 0.38, 1.54),
        (-0.26, 0.10, 2.66, -0.58, 0.28, 2.78, -0.82, 0.44, 2.62),
        (0.26, 0.10, 2.66, 0.58, 0.28, 2.78, 0.82, 0.44, 2.62),
        (-0.22, 0.02, 2.42, -0.44, -0.06, 2.14, -0.52, -0.08, 1.76),
        (0.22, 0.02, 2.42, 0.44, -0.06, 2.14, 0.52, -0.08, 1.76),
    ]
    for x0, y0, z0, x1, y1, z1, x2, y2, z2 in strand_specs:
        add_tapered_tube(
            bm,
            [Vector((x0, y0, z0)), Vector((x1, y1, z1)), Vector((x2, y2, z2))],
            [(0.13, 0.10), (0.11, 0.08), (0.025, 0.025)],
            segs=7,
        )
    o_hair = make_obj_from_bm("CA_SuraiRambut", bm, m_rambut, smooth=True, outline_w=1.0)
    bind_rigid(o_hair, arm, "HairMane")
    meshes.append(o_hair)

    # 7. Lengan panjang ber-kelat bahu & gelang emas + cakar ritual Kuku Pancanaka + bola bara telapak!
    for side, sx in (("L", -1.0), ("R", 1.0)):
        bm_u = bmesh.new()
        add_tapered_tube(
            bm_u,
            [Vector((sx * 0.38, -0.02, 2.08)), Vector((sx * 0.56, -0.10, 1.90)), Vector((sx * 0.72, -0.18, 1.74))],
            [(0.10, 0.10), (0.085, 0.085), (0.075, 0.075)],
            segs=8,
        )
        o_u = make_obj_from_bm(f"CA_LenganAtas_{side}", bm_u, m_kulit, smooth=True, outline_w=0.9)
        bind_rigid(o_u, arm, f"Arm_{side}")
        meshes.append(o_u)

        bm_kb = bmesh.new()
        add_tapered_tube(
            bm_kb,
            [Vector((sx * 0.52, -0.08, 1.94)), Vector((sx * 0.60, -0.12, 1.86))],
            [(0.11, 0.11), (0.10, 0.10)],
            segs=8,
        )
        o_kb = make_obj_from_bm(f"CA_KelatBahu_{side}", bm_kb, m_emas, smooth=True, outline_w=0.55)
        bind_rigid(o_kb, arm, f"Arm_{side}")
        meshes.append(o_kb)

        bm_f = bmesh.new()
        add_tapered_tube(
            bm_f,
            [Vector((sx * 0.72, -0.18, 1.74)), Vector((sx * 0.84, -0.34, 1.84)), Vector((sx * 0.94, -0.50, 1.94))],
            [(0.074, 0.074), (0.064, 0.064), (0.058, 0.058)],
            segs=8,
        )
        o_f = make_obj_from_bm(f"CA_LenganBawah_{side}", bm_f, m_kulit, smooth=True, outline_w=0.85)
        bind_rigid(o_f, arm, f"ForeArm_{side}")
        meshes.append(o_f)

        # 4 kuku panjang melengkung ritual khas Calon Arang/Rangda!
        bm_cl = bmesh.new()
        for k in (-1.5, -0.5, 0.5, 1.5):
            add_tapered_tube(
                bm_cl,
                [
                    Vector((sx * 0.94 + k * 0.024, -0.50, 1.94)),
                    Vector((sx * 1.00 + k * 0.036, -0.62, 2.02)),
                    Vector((sx * 1.04 + k * 0.048, -0.74, 2.04)),
                ],
                [(0.020, 0.018), (0.013, 0.012), (0.004, 0.004)],
                segs=5,
            )
        o_cl = make_obj_from_bm(f"CA_KukuPancanaka_{side}", bm_cl, m_cakar, smooth=True, outline_w=0.7)
        bind_rigid(o_cl, arm, f"ForeArm_{side}")
        meshes.append(o_cl)

        bm_a = bmesh.new()
        add_ellipsoid(bm_a, (sx * 0.96, -0.64, 2.08), (0.125, 0.125, 0.125), subdivs=2)
        o_a = make_obj_from_bm(f"CA_BolaAura_{side}", bm_a, m_aura, smooth=True, outline_w=0.0)
        bind_rigid(o_a, arm, f"ForeArm_{side}")
        meshes.append(o_a)

    # 8. PRABHAMANDALA LIDAH API TELUH BELAKANG (membingkai siluet boss tanpa menutup wajah!)
    bm_pr = bmesh.new()
    pr_center = Vector((0.0, 0.34, 2.30))
    add_ring_torus(bm_pr, pr_center, 0.88, 0.045, seg_u=28, seg_v=7, normal_axis="Y")
    # 9 lidah api melengkung tajam memancar di sekeliling lingkaran Prabhamandala!
    for k in range(9):
        ang = math.radians(-140.0 + k * 35.0)  # melengkung dari kiri-bawah melewati atas ke kanan-bawah
        ca, sa = math.cos(ang), math.sin(ang)
        p0 = pr_center + Vector((ca * 0.86, 0.0, sa * 0.86))
        p1 = pr_center + Vector((ca * 1.14 - sa * 0.06, 0.02, sa * 1.14 + ca * 0.06))
        p2 = pr_center + Vector((ca * 1.38 + sa * 0.08, 0.05, sa * 1.38 - ca * 0.08))
        add_tapered_tube(bm_pr, [p0, p1, p2], [(0.085, 0.032), (0.055, 0.024), (0.010, 0.010)], segs=6)
    o_prabha = make_obj_from_bm("CA_PrabhamandalaApi", bm_pr, m_prabha, smooth=True, outline_w=0.0)
    bind_rigid(o_prabha, arm, "Prabhamandala")
    meshes.append(o_prabha)

    # 9. KITAB LIPYAKARA TERBUKA (2 daun lontar melengkung berbingkai sampul merah tua + 3 lembar terbang!)
    bm_ks = bmesh.new()
    kx, ky, kz = 1.32, -0.26, 2.06
    add_box(bm_ks, (kx - 0.16, ky, kz), (0.34, 0.42, 0.045), (0.28, -0.34, 0.25))
    add_box(bm_ks, (kx + 0.16, ky, kz), (0.34, 0.42, 0.045), (0.28, 0.34, 0.25))
    o_ks = make_obj_from_bm("CA_KitabSampul", bm_ks, m_kitab_sampul, smooth=False, outline_w=0.65)
    bind_rigid(o_ks, arm, "Kitab")
    meshes.append(o_ks)

    bm_kl = bmesh.new()
    # Lembar emas terbuka di atas sampul + 3 lempeng lontar rune melayang di sekeliling kitab
    add_box(bm_kl, (kx - 0.15, ky - 0.02, kz + 0.035), (0.30, 0.36, 0.025), (0.28, -0.30, 0.25))
    add_box(bm_kl, (kx + 0.15, ky - 0.02, kz + 0.035), (0.30, 0.36, 0.025), (0.28, 0.30, 0.25))
    for lx, ly, lz, rz in [(-0.22, -0.18, 0.32, 0.4), (0.24, -0.12, 0.36, -0.5), (0.02, -0.26, 0.44, 0.15)]:
        add_box(bm_kl, (kx + lx, ky + ly, kz + lz), (0.24, 0.09, 0.018), (0.2, 0.1, rz))
    o_kl = make_obj_from_bm("CA_KitabLipyakara", bm_kl, m_kitab, smooth=False, outline_w=0.55)
    bind_rigid(o_kl, arm, "Kitab")
    meshes.append(o_kl)

    # --- 4 KLIP ANIMASI NLA CALON ARANG V2 ---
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

    # 1. Melayang (agung, surai & sampur berombak, Kitab mengorbit, Prabhamandala berdenyut!)
    a_mel = bpy.data.actions.new("Melayang")
    a_mel.use_fake_user = True
    arm.animation_data_create()
    arm.animation_data.action = a_mel
    for fr, k, rot_k in [(0, 0.0, 0.0), (16, 1.0, 90.0), (32, 0.0, 180.0), (48, -1.0, 270.0), (64, 0.0, 360.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Root"].location = (0, 0, 0.16 * k)
        pb["Torso"].rotation_euler = (math.radians(-4.0 + 4.5 * k), 0, 0)
        pb["Head"].rotation_euler = (math.radians(3.5 * k), 0, math.radians(5.5 * k))
        pb["HairMane"].rotation_euler = (math.radians(9.5 * k), 0, math.radians(-6.0 * k))
        pb["Skirt"].rotation_euler = (math.radians(6.0 * k), 0, 0)
        pb["Arm_L"].rotation_euler = (math.radians(-14.0 - 9.0 * k), 0, math.radians(-12.0))
        pb["Arm_R"].rotation_euler = (math.radians(-14.0 + 9.0 * k), 0, math.radians(12.0))
        pb["ForeArm_L"].rotation_euler = (math.radians(-18.0 * k), 0, 0)
        pb["ForeArm_R"].rotation_euler = (math.radians(18.0 * k), 0, 0)
        pb["Kitab"].rotation_euler = (0, math.radians(rot_k), 0)
        pb["Kitab"].location = (0, 0, 0.12 * k)
        pb["Prabhamandala"].rotation_euler = (0, math.radians(8.0 * k), 0)
        key_all(fr)
    push_nla(arm, a_mel, 64)

    # 2. Rapal (membusung tinggi lalu menghentak kedua cakar & kitab ke depan!)
    a_rap = bpy.data.actions.new("Rapal")
    a_rap.use_fake_user = True
    arm.animation_data.action = a_rap
    for fr, k in [(0, 0.0), (8, -0.6), (16, 1.0), (26, 0.85), (36, 0.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Root"].location = (0, 0, 0.24 * max(0.0, k))
        pb["Torso"].rotation_euler = (math.radians(16.0 * k), 0, 0)
        pb["Head"].rotation_euler = (math.radians(-12.0 * k), 0, 0)
        pb["HairMane"].rotation_euler = (math.radians(18.0 * k), 0, 0)
        pb["Arm_L"].rotation_euler = (math.radians(-48.0 * k), 0, math.radians(24.0 * k))
        pb["Arm_R"].rotation_euler = (math.radians(-48.0 * k), 0, math.radians(-24.0 * k))
        pb["ForeArm_L"].rotation_euler = (math.radians(-30.0 * k), 0, 0)
        pb["ForeArm_R"].rotation_euler = (math.radians(-30.0 * k), 0, 0)
        pb["Kitab"].location = (0, -0.40 * k, 0.18 * k)
        pb["Prabhamandala"].rotation_euler = (math.radians(-8.0 * k), 0, 0)
        key_all(fr)
    push_nla(arm, a_rap, 36)

    # 3. Retak (Stagger 24 dtk — merosot rendah, terhuyung, menahan amarah yang pecah!)
    a_ret = bpy.data.actions.new("Retak")
    a_ret.use_fake_user = True
    arm.animation_data.action = a_ret
    for fr, k in [(0, 0.0), (10, 1.0), (20, -1.0), (30, 1.0), (40, 0.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Root"].location = (0, 0, -0.34 + 0.05 * k)
        pb["Torso"].rotation_euler = (math.radians(24.0 + 4.0 * k), math.radians(9.0 * k), 0)
        pb["Head"].rotation_euler = (math.radians(20.0), 0, math.radians(-14.0 * k))
        pb["HairMane"].rotation_euler = (math.radians(-14.0 + 6.0 * k), 0, 0)
        pb["Arm_L"].rotation_euler = (math.radians(-28.0), 0, math.radians(42.0))
        pb["Arm_R"].rotation_euler = (math.radians(-28.0), 0, math.radians(-42.0))
        pb["Kitab"].rotation_euler = (math.radians(22.0 * k), math.radians(120.0 * (fr / 40.0)), math.radians(-18.0 * k))
        pb["Prabhamandala"].rotation_euler = (math.radians(14.0), math.radians(16.0 * k), 0)
        key_all(fr)
    push_nla(arm, a_ret, 40)

    # 4. Kalah / Bertobat (bersimpuh rendah & khidmat, bahu tenang, Kitab Lipyakara jatuh & sirna!)
    a_kal = bpy.data.actions.new("Kalah")
    a_kal.use_fake_user = True
    arm.animation_data.action = a_kal
    for fr, k in [(0, 0.0), (16, 0.72), (32, 1.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Root"].location = (0, 0, -0.78 * k)
        pb["Torso"].rotation_euler = (math.radians(32.0 * k), 0, 0)
        pb["Head"].rotation_euler = (math.radians(26.0 * k), 0, 0)
        pb["HairMane"].rotation_euler = (math.radians(-16.0 * k), 0, 0)
        pb["Arm_L"].rotation_euler = (math.radians(28.0 * k), 0, math.radians(26.0 * k))
        pb["Arm_R"].rotation_euler = (math.radians(28.0 * k), 0, math.radians(-26.0 * k))
        pb["Kitab"].location = (0, 0, -1.65 * k)
        pb["Prabhamandala"].location = (0, 0.20 * k, -0.60 * k)
        key_all(fr)
    push_nla(arm, a_kal, 32)

    export_rigged_glb(arm, meshes, glb_path)
    print("EXPORTED_CALON_ARANG_V2:", glb_path)


# ==============================================================================
# 2. RENDER POTRET CEL-SHADED TINTA 256x256 (RATNA MANGGALI & CALON ARANG V2)
# ==============================================================================
PORTRAIT_MAT_COLORS = {
    # Calon Arang V2
    "M_CA_Jubah": ("#851A42", "#3E0A20", False),
    "M_CA_JubahGelap": ("#320A1F", "#16030E", False),
    "M_CA_Selendang": ("#C42E66", "#641234", False),
    "M_CA_Emas": ("#F5CB5C", "#A87B22", False),
    "M_CA_Kulit": ("#E2CBBF", "#A0857A", False),
    "M_CA_Rambut": ("#1F0E1B", "#0D040B", False),
    "M_CA_Cakar": ("#4D122C", "#240614", False),
    "M_CA_Mata": ("#FF3854", "#FF3854", True),
    "M_CA_Aura": ("#E672FF", "#E672FF", True),
    "M_CA_Prabha": ("#D65BFF", "#D65BFF", True),
    "M_CA_Kitab": ("#FFE88A", "#C49E32", False),
    "M_CA_KitabSampul": ("#5E1032", "#2C0618", False),
    # Ratna Manggali (dari ratna_manggali_p1.glb!)
    "M_Ratna_Kulit": ("#E0A774", "#AC744B", False),
    "M_Ratna_Rambut": ("#2C211D", "#18120F", False),
    "M_Ratna_Kain": ("#64336E", "#381A42", False),
    "M_Ratna_KainGelap": ("#40204C", "#220F2B", False),
    "M_Ratna_Selendang": ("#EEC460", "#AC822B", False),
    "M_Ratna_Emas": ("#F5D26E", "#B38A30", False),
    "M_Ratna_Melati": ("#FAF6EA", "#CFC7B4", False),
    "M_Mata_Putih": ("#F6F1E8", "#F6F1E8", True),
    "M_Mata_Iris": ("#231815", "#231815", True),
}


def _convert_scene_to_ink_toon_portrait():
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
        if any(k in obj.name for k in ("Mata", "Alis", "BolaAura", "Prabhamandala")):
            continue
        obj.data.materials.append(ink_mat)
        mod = obj.modifiers.new("InkOutline", "SOLIDIFY")
        mod.thickness = 0.009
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


def render_ratna_portrait_polished(glb_path: Path, out_png: Path):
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
        bg_node.inputs["Color"].default_value = srgb_to_linear("#2E2042")
        bg_node.inputs["Strength"].default_value = 1.0

    bpy.ops.import_scene.gltf(filepath=str(glb_path))
    roots = [o for o in bpy.context.selected_objects if o.parent is None]
    bpy.context.view_layer.update()

    # Hitung koordinat presisi mata & wajah Ratna langsung dari mesh Ratna_MataPutih & Ratna_Kepala!
    eye_obj = next((o for o in bpy.data.objects if o.type == "MESH" and "MataPutih" in o.name), None)
    head_obj = next((o for o in bpy.data.objects if o.type == "MESH" and "Kepala" in o.name), None)
    eye_z = 1.60
    eye_y = -0.155
    eye_half_x = 0.052
    if eye_obj is not None:
        pts_w = [eye_obj.matrix_world @ v.co for v in eye_obj.data.vertices]
        eye_z = sum(p.z for p in pts_w) / len(pts_w)
        eye_y = min(p.y for p in pts_w)
        xs = [abs(p.x) for p in pts_w]
        eye_half_x = sum(xs) / len(xs)
    head_z = eye_z - 0.01
    if head_obj is not None:
        hpts = [head_obj.matrix_world @ v.co for v in head_obj.data.vertices]
        head_z = sum(p.z for p in hpts) / len(hpts)

    m_brow = make_mat("M_Ratna_Rambut", "#2C211D")
    m_lip = make_mat("M_Ratna_Bibir", "#B9675A")
    PORTRAIT_MAT_COLORS["M_Ratna_Bibir"] = ("#B9675A", "#8A463E", False)

    bm_f = bmesh.new()
    for sx in (-1.0, 1.0):
        # Alis melengkung lembut tepat di atas posisi mata aktual!
        add_tapered_tube(
            bm_f,
            [
                Vector((sx * (eye_half_x - 0.028), eye_y - 0.008, eye_z + 0.032)),
                Vector((sx * eye_half_x, eye_y - 0.010, eye_z + 0.042)),
                Vector((sx * (eye_half_x + 0.032), eye_y + 0.008, eye_z + 0.030)),
            ],
            [(0.007, 0.006), (0.009, 0.007), (0.005, 0.005)],
            segs=6,
        )
    o_brow = make_obj_from_bm("Ratna_AlisPotret", bm_f, m_brow, smooth=True, outline_w=0.0)

    bm_l = bmesh.new()
    # Senyum hangat tepat di bawah hidung!
    lip_z = eye_z - 0.088
    add_tapered_tube(
        bm_l,
        [
            Vector((-0.038, eye_y + 0.014, lip_z + 0.008)),
            Vector((0.0, eye_y - 0.004, lip_z)),
            Vector((0.038, eye_y + 0.014, lip_z + 0.008)),
        ],
        [(0.007, 0.006), (0.011, 0.009), (0.007, 0.006)],
        segs=6,
    )
    o_lip = make_obj_from_bm("Ratna_BibirPotret", bm_l, m_lip, smooth=True, outline_w=0.0)

    # Parent ke root agar berputar serempak presisi tanpa pernah melenceng!
    if roots:
        o_brow.parent = roots[0]
        o_lip.parent = roots[0]
        roots[0].rotation_euler = (0, 0, math.radians(-22.0))

    _convert_scene_to_ink_toon_portrait()

    for o in list(bpy.data.objects):
        if o.type == "MESH" and any(k in o.name for k in ("AlisPotret", "BibirPotret", "Mata")):
            for mod in list(o.modifiers):
                if mod.name == "InkOutline":
                    o.modifiers.remove(mod)

    bpy.ops.object.light_add(type="SUN", location=(2.0, -3.2, 4.2))
    sun = bpy.context.active_object
    sun.data.energy = 2.6
    sun.rotation_euler = (math.radians(48), math.radians(10), math.radians(22))

    cd = bpy.data.cameras.new("CamPortrait")
    cd.type = "ORTHO"
    cd.ortho_scale = 0.74
    cam = bpy.data.objects.new("CamPortrait", cd)
    bpy.context.collection.objects.link(cam)
    cam.location = (0.01, -3.2, head_z - 0.02)
    cam.rotation_euler = (Vector((0.01, 0.0, head_z - 0.04)) - cam.location).to_track_quat("-Z", "Y").to_euler()
    sc.camera = cam

    bpy.ops.render.render(write_still=True)
    print("SAVED_PORTRAIT_RATNA_V3:", out_png, f"eye_z={eye_z:.3f} head_z={head_z:.3f}")


def main():
    import sys
    if "--hanya-potret-ratna" in sys.argv:
        if RATNA_GLB.exists():
            render_ratna_portrait_polished(RATNA_GLB, OUT_UI_S3 / "potret_ratna_p1.png")
        return

    p_ca = OUT_BOSS / "calon_arang_p1.glb"
    build_calon_arang_v2_glb(p_ca)

    # Render potret Calon Arang V2 & Ratna Manggali 256x256 cel-shaded bertinta!
    render_portrait(p_ca, OUT_UI_S4 / "potret_calon_arang_p1.png", 2.48, 1.48, "#35122C", 14.0)
    if RATNA_GLB.exists():
        render_ratna_portrait_polished(RATNA_GLB, OUT_UI_S3 / "potret_ratna_p1.png")
    else:
        print("WARN_RATNA_GLB_MISSING:", RATNA_GLB)


if __name__ == "__main__":
    main()
