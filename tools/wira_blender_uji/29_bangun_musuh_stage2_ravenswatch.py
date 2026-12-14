"""
29_bangun_musuh_stage2_ravenswatch.py
Membangun 2 musuh 3D baru Stage 2 (Pulau Sendang di Tengah Rimba) ber-rig & beranimasi penuh
bergaya ilustrasi Ravenswatch x folklor Jawa Timur abad XI (masker tinta COLOR_0, siluet tajam 38°):

  1. assets/stage2_3d/musuh/penjaga_rimbun_p1.glb
     - Raksasa Akar Teluh (~2.35 m): kaki akar kokoh, tubuh batang berongga dengan inti teluh ungu
       menyala, bahu berlapis lumut & mahkota ranting tanduk, mata emas menyala, 2 lengan cabang
       berduri besar.
     - 5 klip NLA: `Diam`, `Jalan`, `Ancang`, `Ayun`, `Tumbang`.

  2. assets/stage2_3d/musuh/murid_teluh_p1.glb
     - Cantrik Girah (~1.84 m): tudung caping gelap bertepi gerigi, jubah indigo-plum berlapis,
       selendang jimat ungu berlis emas, tongkat ritual bercabang dengan bola teluh ungu menyala.
     - 5 klip NLA: `Diam`, `Jalan`, `Rapal`, `Lontar`, `Tumbang`.

Konvensi arah: menghadap -Y di Blender -> otomatis +Z (Depan) di Godot 4.7.2!
"""

import math
from pathlib import Path
import bpy
import bmesh
from mathutils import Vector, Euler

OUT_DIR = Path(r"c:\Calon Arang\assets\stage2_3d\musuh")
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
    bsdf.inputs["Roughness"].default_value = 0.90
    if "Specular IOR Level" in bsdf.inputs:
        bsdf.inputs["Specular IOR Level"].default_value = 0.04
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


def add_tapered_tube(bm, points, radii_xy, segs=10, cap_start=True, cap_end=True):
    rings = []
    for i, (pt, (rx, rz)) in enumerate(zip(points, radii_xy)):
        if i == 0:
            tang = (points[1] - points[0]).normalized()
        elif i == len(points) - 1:
            tang = (points[-1] - points[-2]).normalized()
        else:
            tang = (points[i + 1] - points[i - 1]).normalized()
        up_ref = Vector((0.0, 0.0, 1.0)) if abs(tang.z) < 0.90 else Vector((0.0, 1.0, 0.0))
        right = tang.cross(up_ref).normalized()
        up = right.cross(tang).normalized()
        ring = []
        for s in range(segs):
            ang = (s / segs) * math.tau
            p = pt + right * (math.cos(ang) * rx) + up * (math.sin(ang) * rz)
            ring.append(bm.verts.new(p))
        rings.append(ring)
    for r_i in range(len(rings) - 1):
        r0, r1 = rings[r_i], rings[r_i + 1]
        for s in range(segs):
            sn = (s + 1) % segs
            bm.faces.new((r0[s], r0[sn], r1[sn], r1[s]))
    if cap_start:
        bm.faces.new(list(reversed(rings[0])))
    if cap_end:
        bm.faces.new(rings[-1])
    return rings


def push_nla(arm, action, end_frame: int):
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
# 1. PENJAGA RIMBUN (Raksasa Akar Teluh — penjaga_rimbun_p1.glb)
# ==============================================================================
def build_penjaga_rimbun_glb(glb_path: Path):
    clear_scene()
    m_bark = make_mat("M_Rimbun_KulitKayu", "#4F3B29")
    m_root = make_mat("M_Rimbun_AkarGelap", "#35261A")
    m_moss = make_mat("M_Rimbun_Lumut", "#3E6D3B")
    m_leaf = make_mat("M_Rimbun_DaunMuda", "#6C9B48")
    m_core = make_mat("M_Rimbun_IntiTeluh", "#CC6EF8", emit=1.6)
    m_eye = make_mat("M_Rimbun_Mata", "#FFE159", emit=1.8)

    # Armature (menghadap -Y di Blender -> +Z di Godot)
    arm_data = bpy.data.armatures.new("PenjagaRimbunArm")
    arm = bpy.data.objects.new("PenjagaRimbunArm", arm_data)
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

    add_b("Root", (0, 0, 0.0), (0, 0, 0.72))
    add_b("Torso", (0, 0, 0.84), (0, -0.06, 1.66), "Root")
    add_b("Head", (0, -0.10, 1.68), (0, -0.22, 2.26), "Torso")
    add_b("Core", (0, -0.34, 1.28), (0, -0.52, 1.28), "Torso")
    add_b("Arm_L", (-0.64, -0.02, 1.56), (-0.98, -0.24, 0.62), "Torso")
    add_b("Arm_R", (0.64, -0.02, 1.56), (0.98, -0.24, 0.62), "Torso")
    add_b("Leg_L", (-0.34, 0.04, 0.84), (-0.38, 0.0, 0.04), "Root")
    add_b("Leg_R", (0.34, 0.04, 0.84), (0.38, 0.0, 0.04), "Root")
    bpy.ops.object.mode_set(mode="OBJECT")

    meshes = []

    # --- TORSO (Batang bungkuk berurat akar + tulang rusuk kayu mengapit inti teluh) ---
    bm_t = bmesh.new()
    add_ellipsoid(bm_t, (0, 0.04, 1.28), (0.56, 0.44, 0.56), (math.radians(10), 0, 0), subdivs=2)
    add_ellipsoid(bm_t, (0, 0.14, 1.52), (0.66, 0.46, 0.34), (math.radians(16), 0, 0), subdivs=2)
    # 4 sulur akar melilit pinggang & dada
    for sx in (-1.0, 1.0):
        pts = [
            Vector((sx * 0.24, -0.28, 0.88)),
            Vector((sx * 0.48, -0.24, 1.18)),
            Vector((sx * 0.54, -0.04, 1.52)),
            Vector((sx * 0.34, 0.28, 1.66)),
        ]
        add_tapered_tube(bm_t, pts, [(0.11, 0.10), (0.13, 0.11), (0.12, 0.10), (0.07, 0.07)], segs=8)
    o_torso = make_obj_from_bm("Rimbun_Torso", bm_t, m_bark, smooth=True, outline_w=1.0)
    bind_rigid(o_torso, arm, "Torso")
    meshes.append(o_torso)

    # Bahu lumut & rumpun daun punggung (bacaan siluet atas super kuat!)
    bm_tm = bmesh.new()
    for pos, rad in [
        ((-0.58, 0.08, 1.68), (0.34, 0.32, 0.28)),
        ((0.58, 0.08, 1.68), (0.34, 0.32, 0.28)),
        ((0.0, 0.26, 1.72), (0.52, 0.34, 0.26)),
        ((-0.34, 0.34, 1.50), (0.28, 0.24, 0.24)),
        ((0.34, 0.34, 1.50), (0.28, 0.24, 0.24)),
    ]:
        add_ellipsoid(bm_tm, pos, rad, subdivs=2)
    o_tmoss = make_obj_from_bm("Rimbun_BahuLumut", bm_tm, m_moss, smooth=True, outline_w=0.95)
    bind_rigid(o_tmoss, arm, "Torso")
    meshes.append(o_tmoss)

    # Inti Teluh Ungu Menyala di Dada
    bm_c = bmesh.new()
    add_ellipsoid(bm_c, (0.0, -0.38, 1.28), (0.19, 0.14, 0.24), subdivs=2)
    add_ellipsoid(bm_c, (-0.18, -0.34, 1.18), (0.07, 0.06, 0.10), subdivs=1)
    add_ellipsoid(bm_c, (0.18, -0.34, 1.18), (0.07, 0.06, 0.10), subdivs=1)
    o_core = make_obj_from_bm("Rimbun_IntiTeluh", bm_c, m_core, smooth=True, outline_w=0.0)
    bind_rigid(o_core, arm, "Core")
    meshes.append(o_core)

    # --- HEAD (Topeng kayu tua + mahkota tanduk cabang & tajuk lumut) ---
    bm_h = bmesh.new()
    add_ellipsoid(bm_h, (0, -0.14, 1.88), (0.34, 0.32, 0.34), subdivs=2)
    # Rahang dagu kayu
    add_ellipsoid(bm_h, (0, -0.26, 1.66), (0.22, 0.16, 0.16), subdivs=2)
    # 2 tanduk cabang ranting menjulang asimetris
    for sx, h_off in [(-1.0, 0.06), (1.0, 0.0)]:
        pts = [
            Vector((sx * 0.20, -0.06, 2.04)),
            Vector((sx * 0.44, 0.02, 2.24 + h_off)),
            Vector((sx * 0.56, 0.10, 2.48 + h_off)),
            Vector((sx * 0.48, 0.04, 2.66 + h_off)),
        ]
        add_tapered_tube(bm_h, pts, [(0.08, 0.08), (0.065, 0.065), (0.045, 0.045), (0.022, 0.022)], segs=7)
        # Cabang ranting kecil
        pts2 = [Vector((sx * 0.42, 0.02, 2.24 + h_off)), Vector((sx * 0.64, -0.10, 2.34 + h_off))]
        add_tapered_tube(bm_h, pts2, [(0.045, 0.045), (0.018, 0.018)], segs=6)
    o_head = make_obj_from_bm("Rimbun_Kepala", bm_h, m_root, smooth=True, outline_w=1.0)
    bind_rigid(o_head, arm, "Head")
    meshes.append(o_head)

    bm_hl = bmesh.new()
    add_ellipsoid(bm_hl, (0, -0.04, 2.18), (0.44, 0.38, 0.24), subdivs=2)
    add_ellipsoid(bm_hl, (-0.28, 0.04, 2.12), (0.24, 0.22, 0.18), subdivs=2)
    add_ellipsoid(bm_hl, (0.28, 0.04, 2.12), (0.24, 0.22, 0.18), subdivs=2)
    o_hleaf = make_obj_from_bm("Rimbun_MahkotaDaun", bm_hl, m_leaf, smooth=True, outline_w=0.9)
    bind_rigid(o_hleaf, arm, "Head")
    meshes.append(o_hleaf)

    bm_e = bmesh.new()
    add_ellipsoid(bm_e, (-0.13, -0.43, 1.88), (0.065, 0.04, 0.045), (0, math.radians(-14), 0), subdivs=1)
    add_ellipsoid(bm_e, (0.13, -0.43, 1.88), (0.065, 0.04, 0.045), (0, math.radians(14), 0), subdivs=1)
    o_eyes = make_obj_from_bm("Rimbun_Mata", bm_e, m_eye, smooth=True, outline_w=0.0)
    bind_rigid(o_eyes, arm, "Head")
    meshes.append(o_eyes)

    # --- ARMS (Lengan gada cabang raksasa berlumut + cakar akar tajam) ---
    for side, sx in [("L", -1.0), ("R", 1.0)]:
        bm_a = bmesh.new()
        pts = [
            Vector((sx * 0.62, -0.02, 1.54)),
            Vector((sx * 0.84, -0.08, 1.18)),
            Vector((sx * 0.94, -0.24, 0.78)),
            Vector((sx * 0.90, -0.34, 0.50)),
        ]
        add_tapered_tube(bm_a, pts, [(0.16, 0.15), (0.18, 0.17), (0.22, 0.21), (0.15, 0.15)], segs=8)
        # 3 cakar ranting di ujung tangan
        for c_off in (-0.11, 0.0, 0.11):
            cpts = [
                Vector((sx * 0.90 + c_off, -0.34, 0.52)),
                Vector((sx * 0.92 + c_off * 1.4, -0.48, 0.34)),
            ]
            add_tapered_tube(bm_a, cpts, [(0.048, 0.048), (0.016, 0.016)], segs=6)
        o_arm = make_obj_from_bm(f"Rimbun_Arm_{side}", bm_a, m_bark, smooth=True, outline_w=1.0)
        bind_rigid(o_arm, arm, f"Arm_{side}")
        meshes.append(o_arm)

        bm_am = bmesh.new()
        add_ellipsoid(bm_am, (sx * 0.88, -0.14, 1.06), (0.24, 0.22, 0.22), subdivs=2)
        o_am = make_obj_from_bm(f"Rimbun_ArmLumut_{side}", bm_am, m_moss, smooth=True, outline_w=0.85)
        bind_rigid(o_am, arm, f"Arm_{side}")
        meshes.append(o_am)

    # --- LEGS (Kaki akar bercabang kokoh menancap) ---
    for side, sx in [("L", -1.0), ("R", 1.0)]:
        bm_l = bmesh.new()
        pts = [
            Vector((sx * 0.32, 0.04, 0.88)),
            Vector((sx * 0.36, 0.02, 0.46)),
            Vector((sx * 0.40, -0.04, 0.12)),
        ]
        add_tapered_tube(bm_l, pts, [(0.20, 0.19), (0.18, 0.17), (0.24, 0.22)], segs=8)
        # 2 jari akar menyebar
        for a_deg in (-32.0, 26.0):
            rad = math.radians(a_deg)
            tpts = [
                Vector((sx * 0.40, -0.04, 0.16)),
                Vector((sx * 0.40 + math.sin(rad) * 0.26, -0.04 - math.cos(rad) * 0.28, 0.04)),
            ]
            add_tapered_tube(bm_l, tpts, [(0.08, 0.07), (0.03, 0.03)], segs=6)
        o_leg = make_obj_from_bm(f"Rimbun_Leg_{side}", bm_l, m_root, smooth=True, outline_w=1.0)
        bind_rigid(o_leg, arm, f"Leg_{side}")
        meshes.append(o_leg)

    # --- ANIMASI (5 KLIP NLA: Diam, Jalan, Ancang, Ayun, Tumbang) ---
    arm.animation_data_create()
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="POSE")
    pb = arm.pose.bones
    for b in pb:
        b.rotation_mode = "XYZ"

    def reset_p():
        for b in pb:
            b.location = (0, 0, 0)
            b.rotation_euler = (0, 0, 0)
            b.scale = (1, 1, 1)

    def key_all(fr):
        for b in pb:
            b.keyframe_insert("location", frame=fr)
            b.keyframe_insert("rotation_euler", frame=fr)
            b.keyframe_insert("scale", frame=fr)

    # 1. Diam
    a_diam = bpy.data.actions.new("Diam")
    a_diam.use_fake_user = True
    arm.animation_data.action = a_diam
    for fr, ph in [(0, 0.0), (9, 0.25), (18, 0.50), (27, 0.75), (36, 1.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        s = math.sin(ph * math.tau)
        pb["Torso"].location = (0, 0, 0.04 * s)
        pb["Torso"].rotation_euler = (math.radians(3.0 * s), 0, math.radians(2.5 * math.cos(ph * math.tau)))
        pb["Head"].rotation_euler = (math.radians(-4.0 * s), 0, math.radians(4.0 * s))
        pb["Arm_L"].rotation_euler = (math.radians(6.0 * s), 0, math.radians(-5.0 * s))
        pb["Arm_R"].rotation_euler = (math.radians(-6.0 * s), 0, math.radians(5.0 * s))
        sc = 1.0 + 0.14 * (0.5 + 0.5 * s)
        pb["Core"].scale = (sc, sc, sc)
        key_all(fr)
    push_nla(arm, a_diam, 36)

    # 2. Jalan (Langkah berat bergoyang)
    a_jalan = bpy.data.actions.new("Jalan")
    a_jalan.use_fake_user = True
    arm.animation_data.action = a_jalan
    for fr, ph in [(0, 0.0), (7, 0.25), (14, 0.50), (21, 0.75), (28, 1.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        s = math.sin(ph * math.tau)
        c = math.cos(ph * math.tau)
        pb["Root"].location = (0, 0, 0.08 * abs(s))
        pb["Torso"].rotation_euler = (math.radians(8.0), math.radians(8.0 * s), math.radians(10.0 * s))
        pb["Leg_L"].rotation_euler = (math.radians(28.0 * s), 0, 0)
        pb["Leg_R"].rotation_euler = (math.radians(-28.0 * s), 0, 0)
        pb["Arm_L"].rotation_euler = (math.radians(-26.0 * s), 0, math.radians(-8.0))
        pb["Arm_R"].rotation_euler = (math.radians(26.0 * s), 0, math.radians(8.0))
        pb["Head"].rotation_euler = (math.radians(-6.0 + 4.0 * c), 0, math.radians(-6.0 * s))
        key_all(fr)
    push_nla(arm, a_jalan, 28)

    # 3. Ancang (WINDUP AoE — angkat kedua cabang tinggi, badan mundur & mengaum!)
    a_ancang = bpy.data.actions.new("Ancang")
    a_ancang.use_fake_user = True
    arm.animation_data.action = a_ancang
    for fr, k in [(0, 0.0), (8, 0.75), (16, 1.0), (22, 0.92)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Torso"].rotation_euler = (math.radians(-18.0 * k), 0, math.radians(-26.0 * k))
        pb["Head"].rotation_euler = (math.radians(-16.0 * k), 0, 0)
        pb["Arm_L"].rotation_euler = (math.radians(-78.0 * k), 0, math.radians(-42.0 * k))
        pb["Arm_R"].rotation_euler = (math.radians(-88.0 * k), 0, math.radians(46.0 * k))
        sc = 1.0 + 0.35 * k
        pb["Core"].scale = (sc, sc, sc)
        key_all(fr)
    push_nla(arm, a_ancang, 22)

    # 4. Ayun (SWING AoE — tebasan cabang 270° penuh!)
    a_ayun = bpy.data.actions.new("Ayun")
    a_ayun.use_fake_user = True
    arm.animation_data.action = a_ayun
    for fr, twist, pitch in [(0, -36.0, -14.0), (5, 22.0, 20.0), (11, 48.0, 18.0), (18, 0.0, 0.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Torso"].rotation_euler = (math.radians(pitch), 0, math.radians(twist))
        pb["Arm_L"].rotation_euler = (math.radians(-42.0 + pitch * 1.4), 0, math.radians(-65.0))
        pb["Arm_R"].rotation_euler = (math.radians(-42.0 + pitch * 1.4), 0, math.radians(65.0))
        key_all(fr)
    push_nla(arm, a_ayun, 18)

    # 5. Tumbang (KO — roboh berat ke depan-samping lalu diam di tanah!)
    a_tumbang = bpy.data.actions.new("Tumbang")
    a_tumbang.use_fake_user = True
    arm.animation_data.action = a_tumbang
    for fr, rloc, rpitch, rroll, arm_sp in [
        (0, (0, 0, 0), 0.0, 0.0, 0.0),
        (5, (0, 0.16, 0.06), -18.0, 14.0, 28.0),
        (13, (0.14, 0.24, -0.58), 22.0, 84.0, 58.0),
        (18, (0.15, 0.25, -0.52), 18.0, 78.0, 52.0),
        (24, (0.16, 0.26, -0.60), 24.0, 88.0, 64.0),
    ]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Root"].location = rloc
        pb["Root"].rotation_euler = (math.radians(rpitch), math.radians(rroll), 0)
        pb["Arm_L"].rotation_euler = (math.radians(-arm_sp * 0.6), 0, math.radians(-arm_sp))
        pb["Arm_R"].rotation_euler = (math.radians(arm_sp * 0.4), 0, math.radians(arm_sp * 0.8))
        pb["Core"].scale = (0.4, 0.4, 0.4) if fr >= 13 else (1.0, 1.0, 1.0)
        key_all(fr)
    push_nla(arm, a_tumbang, 24)

    export_rigged_glb(arm, meshes, glb_path)
    print("EXPORTED_PENJAGA_RIMBUN:", glb_path)


# ==============================================================================
# 2. MURID TELUH AWAL (Cantrik Girah — murid_teluh_p1.glb)
# ==============================================================================
def build_murid_teluh_glb(glb_path: Path):
    clear_scene()
    m_robe = make_mat("M_Teluh_Jubah", "#3B2255")
    m_robe_dk = make_mat("M_Teluh_JubahGelap", "#231434")
    m_sash = make_mat("M_Teluh_Selendang", "#9B40C9")
    m_gold = make_mat("M_Teluh_Emas", "#D8AF52")
    m_hat = make_mat("M_Teluh_Tudung", "#2A2036")
    m_skin = make_mat("M_Teluh_Kulit", "#B58D6E")
    m_wood = make_mat("M_Teluh_KayuTongkat", "#4A2E1B")
    m_orb = make_mat("M_Teluh_Bola", "#EE82FF", emit=2.0)
    m_eye = make_mat("M_Teluh_Mata", "#F4A4FF", emit=1.8)

    arm_data = bpy.data.armatures.new("MuridTeluhArm")
    arm = bpy.data.objects.new("MuridTeluhArm", arm_data)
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

    add_b("Root", (0, 0, 0.0), (0, 0, 0.72))
    add_b("Torso", (0, 0, 0.78), (0, -0.02, 1.40), "Root")
    add_b("Head", (0, -0.02, 1.42), (0, -0.04, 1.92), "Torso")
    add_b("Arm_L", (-0.28, 0.0, 1.32), (-0.42, -0.26, 0.92), "Torso")
    add_b("Arm_R", (0.28, 0.0, 1.32), (0.42, -0.26, 0.96), "Torso")
    add_b("Staff", (0.44, -0.32, 0.98), (0.46, -0.36, 2.02), "Arm_R")
    add_b("Leg_L", (-0.12, 0.0, 0.76), (-0.14, 0.0, 0.04), "Root")
    add_b("Leg_R", (0.12, 0.0, 0.76), (0.14, 0.0, 0.04), "Root")
    bpy.ops.object.mode_set(mode="OBJECT")

    meshes = []

    # --- JUBAH BAWAH (Rok jubah cantrik melebar dengan potongan bawah dinamis) ---
    bm_rk = bmesh.new()
    pts_rk = [
        Vector((0, 0, 0.08)),
        Vector((0, 0.02, 0.42)),
        Vector((0, 0.0, 0.86)),
    ]
    add_tapered_tube(bm_rk, pts_rk, [(0.42, 0.40), (0.32, 0.30), (0.24, 0.22)], segs=12)
    o_rok = make_obj_from_bm("Teluh_JubahBawah", bm_rk, m_robe_dk, smooth=True, outline_w=1.0)
    bind_rigid(o_rok, arm, "Root")
    meshes.append(o_rok)

    # --- TORSO (Jubah atas + bahu jubah berkerah tinggi + selendang jimat ungu-emas) ---
    bm_t = bmesh.new()
    pts_t = [Vector((0, 0, 0.78)), Vector((0, 0, 1.12)), Vector((0, -0.02, 1.40))]
    add_tapered_tube(bm_t, pts_t, [(0.24, 0.22), (0.28, 0.23), (0.22, 0.19)], segs=12)
    # Mantol bahu lebar (siluet atas langsung terbaca sebagai penyihir/cantrik!)
    add_ellipsoid(bm_t, (0, 0.04, 1.30), (0.44, 0.28, 0.18), (math.radians(10), 0, 0), subdivs=2)
    o_torso = make_obj_from_bm("Teluh_JubahAtas", bm_t, m_robe, smooth=True, outline_w=1.0)
    bind_rigid(o_torso, arm, "Torso")
    meshes.append(o_torso)

    # Selendang jimat ungu menyilang & pita pinggang
    bm_s = bmesh.new()
    pts_s = [Vector((-0.24, -0.14, 1.36)), Vector((0.0, -0.24, 1.08)), Vector((0.24, -0.18, 0.84)), Vector((0.18, -0.26, 0.48))]
    add_tapered_tube(bm_s, pts_s, [(0.08, 0.04), (0.09, 0.04), (0.08, 0.04), (0.06, 0.02)], segs=8)
    o_sash = make_obj_from_bm("Teluh_Selendang", bm_s, m_sash, smooth=True, outline_w=0.8)
    bind_rigid(o_sash, arm, "Torso")
    meshes.append(o_sash)

    bm_g = bmesh.new()
    add_ellipsoid(bm_g, (0, -0.23, 0.86), (0.26, 0.08, 0.05), subdivs=1)
    add_ellipsoid(bm_g, (0, -0.23, 1.24), (0.11, 0.05, 0.06), subdivs=1)
    o_gold = make_obj_from_bm("Teluh_TrimEmas", bm_g, m_gold, smooth=True, outline_w=0.6)
    bind_rigid(o_gold, arm, "Torso")
    meshes.append(o_gold)

    # --- HEAD (Wajah teduh + tudung caping kerucut khas cantrik Jawa!) ---
    bm_hd = bmesh.new()
    add_ellipsoid(bm_hd, (0, -0.02, 1.54), (0.15, 0.16, 0.17), subdivs=2)
    o_head = make_obj_from_bm("Teluh_Wajah", bm_hd, m_skin, smooth=True, outline_w=0.9)
    bind_rigid(o_head, arm, "Head")
    meshes.append(o_head)

    bm_hat = bmesh.new()
    # Tudung kerucut lebar miring sedikit ke belakang
    pts_hat = [
        Vector((0, -0.02, 1.60)),
        Vector((0, 0.0, 1.76)),
        Vector((0, 0.04, 1.94)),
        Vector((0, 0.10, 2.08)),
    ]
    add_tapered_tube(bm_hat, pts_hat, [(0.44, 0.44), (0.28, 0.28), (0.12, 0.12), (0.03, 0.03)], segs=12)
    o_hat = make_obj_from_bm("Teluh_Tudung", bm_hat, m_hat, smooth=True, outline_w=1.0)
    bind_rigid(o_hat, arm, "Head")
    meshes.append(o_hat)

    bm_eye = bmesh.new()
    add_ellipsoid(bm_eye, (-0.06, -0.17, 1.54), (0.028, 0.02, 0.02), subdivs=1)
    add_ellipsoid(bm_eye, (0.06, -0.17, 1.54), (0.028, 0.02, 0.02), subdivs=1)
    o_eye = make_obj_from_bm("Teluh_Mata", bm_eye, m_eye, smooth=True, outline_w=0.0)
    bind_rigid(o_eye, arm, "Head")
    meshes.append(o_eye)

    # --- ARMS (Lengan jubah lebar) ---
    for side, sx in [("L", -1.0), ("R", 1.0)]:
        bm_a = bmesh.new()
        pts_a = [
            Vector((sx * 0.28, 0.0, 1.32)),
            Vector((sx * 0.36, -0.12, 1.12)),
            Vector((sx * 0.40, -0.26, 0.96)),
        ]
        add_tapered_tube(bm_a, pts_a, [(0.11, 0.11), (0.12, 0.12), (0.14, 0.14)], segs=8)
        o_arm = make_obj_from_bm(f"Teluh_Arm_{side}", bm_a, m_robe, smooth=True, outline_w=0.95)
        bind_rigid(o_arm, arm, f"Arm_{side}")
        meshes.append(o_arm)

    # --- STAFF (Tongkat Lipyakara berlekuk + cabang tanduk + bola teluh menyala!) ---
    bm_st = bmesh.new()
    pts_st = [
        Vector((0.42, -0.32, 0.06)),
        Vector((0.43, -0.32, 0.96)),
        Vector((0.46, -0.34, 1.72)),
        Vector((0.44, -0.36, 1.92)),
    ]
    add_tapered_tube(bm_st, pts_st, [(0.038, 0.038), (0.045, 0.045), (0.052, 0.052), (0.040, 0.040)], segs=8)
    # 2 tanduk pengapit bola teluh
    for sx in (-1.0, 1.0):
        cpts = [
            Vector((0.44, -0.36, 1.86)),
            Vector((0.44 + sx * 0.18, -0.36, 2.02)),
            Vector((0.44 + sx * 0.10, -0.36, 2.22)),
        ]
        add_tapered_tube(bm_st, cpts, [(0.036, 0.036), (0.030, 0.030), (0.015, 0.015)], segs=6)
    o_staff = make_obj_from_bm("Teluh_Tongkat", bm_st, m_wood, smooth=True, outline_w=0.95)
    bind_rigid(o_staff, arm, "Staff")
    meshes.append(o_staff)

    bm_orb = bmesh.new()
    add_ellipsoid(bm_orb, (0.44, -0.36, 2.06), (0.14, 0.14, 0.14), subdivs=2)
    o_orb = make_obj_from_bm("Teluh_BolaSihir", bm_orb, m_orb, smooth=True, outline_w=0.0)
    bind_rigid(o_orb, arm, "Staff")
    meshes.append(o_orb)

    # --- ANIMASI (5 KLIP NLA: Diam, Jalan, Rapal, Lontar, Tumbang) ---
    arm.animation_data_create()
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="POSE")
    pb = arm.pose.bones
    for b in pb:
        b.rotation_mode = "XYZ"

    def reset_p():
        for b in pb:
            b.location = (0, 0, 0)
            b.rotation_euler = (0, 0, 0)
            b.scale = (1, 1, 1)

    def key_all(fr):
        for b in pb:
            b.keyframe_insert("location", frame=fr)
            b.keyframe_insert("rotation_euler", frame=fr)
            b.keyframe_insert("scale", frame=fr)

    # 1. Diam
    a_diam = bpy.data.actions.new("Diam")
    a_diam.use_fake_user = True
    arm.animation_data.action = a_diam
    for fr, ph in [(0, 0.0), (9, 0.25), (18, 0.50), (27, 0.75), (36, 1.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        s = math.sin(ph * math.tau)
        pb["Torso"].location = (0, 0, 0.03 * s)
        pb["Head"].rotation_euler = (math.radians(3.0 * s), 0, math.radians(5.0 * math.cos(ph * math.tau)))
        pb["Arm_L"].rotation_euler = (math.radians(-12.0 + 6.0 * s), 0, 0)
        pb["Arm_R"].rotation_euler = (math.radians(-6.0 * s), 0, 0)
        key_all(fr)
    push_nla(arm, a_diam, 36)

    # 2. Jalan (Meluncur gesit condong depan)
    a_jalan = bpy.data.actions.new("Jalan")
    a_jalan.use_fake_user = True
    arm.animation_data.action = a_jalan
    for fr, ph in [(0, 0.0), (6, 0.25), (12, 0.50), (18, 0.75), (24, 1.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        s = math.sin(ph * math.tau)
        pb["Root"].location = (0, 0, 0.05 * abs(s))
        pb["Torso"].rotation_euler = (math.radians(12.0), math.radians(5.0 * s), math.radians(6.0 * s))
        pb["Arm_L"].rotation_euler = (math.radians(-18.0 + 18.0 * s), 0, 0)
        pb["Arm_R"].rotation_euler = (math.radians(-16.0 - 12.0 * s), 0, 0)
        key_all(fr)
    push_nla(arm, a_jalan, 24)

    # 3. Rapal (CASTING telegraph — angkat tongkat tinggi, tangan kiri merapal mantra!)
    a_rapal = bpy.data.actions.new("Rapal")
    a_rapal.use_fake_user = True
    arm.animation_data.action = a_rapal
    for fr, k in [(0, 0.0), (7, 0.75), (15, 1.0), (22, 0.90)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Torso"].rotation_euler = (math.radians(-12.0 * k), 0, math.radians(14.0 * k))
        pb["Head"].rotation_euler = (math.radians(-10.0 * k), 0, 0)
        pb["Arm_R"].rotation_euler = (math.radians(-58.0 * k), 0, math.radians(16.0 * k))
        pb["Arm_L"].rotation_euler = (math.radians(-68.0 * k), 0, math.radians(-28.0 * k))
        sc = 1.0 + 0.35 * k
        pb["Staff"].scale = (1.0, 1.0, 1.0)
        pb["Staff"].location = (0, 0, 0.08 * k)
        key_all(fr)
    push_nla(arm, a_rapal, 22)

    # 4. Lontar (PROJECTILE FIRE — sodokan tongkat tajam ke depan!)
    a_lontar = bpy.data.actions.new("Lontar")
    a_lontar.use_fake_user = True
    arm.animation_data.action = a_lontar
    for fr, fwd in [(0, -0.4), (5, 1.0), (11, 0.7), (16, 0.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Torso"].rotation_euler = (math.radians(18.0 * fwd), 0, math.radians(-18.0 * fwd))
        pb["Arm_R"].rotation_euler = (math.radians(-38.0 - 44.0 * fwd), 0, 0)
        pb["Arm_L"].rotation_euler = (math.radians(-52.0 * fwd), 0, math.radians(-14.0 * fwd))
        key_all(fr)
    push_nla(arm, a_lontar, 16)

    # 5. Tumbang (KO — terjatuh menyamping & tongkat rebah)
    a_tumbang = bpy.data.actions.new("Tumbang")
    a_tumbang.use_fake_user = True
    arm.animation_data.action = a_tumbang
    for fr, rloc, rroll, rpitch in [
        (0, (0, 0, 0), 0.0, 0.0),
        (4, (0, 0.14, 0.05), -20.0, -16.0),
        (12, (-0.12, 0.24, -0.56), -86.0, 12.0),
        (17, (-0.13, 0.25, -0.52), -80.0, 10.0),
        (22, (-0.14, 0.26, -0.58), -88.0, 14.0),
    ]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Root"].location = rloc
        pb["Root"].rotation_euler = (math.radians(rpitch), math.radians(rroll), 0)
        pb["Arm_R"].rotation_euler = (math.radians(-42.0), 0, math.radians(38.0))
        pb["Arm_L"].rotation_euler = (math.radians(-26.0), 0, math.radians(-46.0))
        key_all(fr)
    push_nla(arm, a_tumbang, 22)

    export_rigged_glb(arm, meshes, glb_path)
    print("EXPORTED_MURID_TELUH:", glb_path)


# ==============================================================================
# 3. PRATINJAU EEVEE SUDUT MIRING 38° (QUALITY CHECK BLENDER)
# ==============================================================================
def render_preview(rimbun_glb: Path, murid_glb: Path, out_png: Path):
    clear_scene()
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_EEVEE"
    sc.render.resolution_x = 1280
    sc.render.resolution_y = 640
    sc.render.filepath = str(out_png)

    # Lantai teduh hutan
    bpy.ops.mesh.primitive_plane_add(size=18.0, location=(0, 0, 0))
    fl = bpy.context.active_object
    fl.data.materials.append(make_mat("M_LantaiUji", "#435947"))

    bpy.ops.import_scene.gltf(filepath=str(rimbun_glb))
    for o in bpy.context.selected_objects:
        if o.parent is None:
            o.location = (-1.65, 0.0, 0.0)
            o.rotation_euler = (0, 0, math.radians(18.0))

    bpy.ops.import_scene.gltf(filepath=str(murid_glb))
    for o in bpy.context.selected_objects:
        if o.parent is None:
            o.location = (1.65, 0.0, 0.0)
            o.rotation_euler = (0, 0, math.radians(-22.0))

    # Matahari & kamera sudut miring Ravenswatch
    bpy.ops.object.light_add(type="SUN", location=(-4, -4, 7))
    sun = bpy.context.active_object
    sun.data.energy = 3.2
    sun.rotation_euler = (math.radians(48), math.radians(-16), math.radians(-38))

    bpy.ops.object.camera_add(location=(3.9, -5.8, 5.2))
    cam = bpy.context.active_object
    sc.camera = cam
    direction = Vector((0.0, 0.0, 1.05)) - cam.location
    cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    cam.data.lens = 58.0

    bpy.ops.render.render(write_still=True)
    print("SAVED_ENEMY_PREVIEW:", out_png)


def main():
    p_rimbun = OUT_DIR / "penjaga_rimbun_p1.glb"
    p_murid = OUT_DIR / "murid_teluh_p1.glb"
    build_penjaga_rimbun_glb(p_rimbun)
    build_murid_teluh_glb(p_murid)
    render_preview(p_rimbun, p_murid, PREV_DIR / "18a_pratinjau_musuh_stage2_blender.png")


if __name__ == "__main__":
    main()
