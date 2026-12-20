"""
17_bangun_musuh_3d_ravenswatch.py
Membangun 2 hewan musuh 3D ber-rig & beranimasi penuh bergaya ilustrasi Ravenswatch
(siluet tajam dari sudut 38° atas-miring, telegraf bahaya terbaca, masker tinta COLOR_0):

  1. assets/stage1_3d/musuh/babi_hutan_p1.glb
     - Celeng / Babi Hutan Jawa berotot dengan surai punggung tajam, gading melengkung besar,
       telinga runcing, mata menyala kuning-amber, 4 kaki berkuku belah, ekor melingkar.
     - 4 klip NLA: `Diam`, `Jalan`, `Ancang` (telegraf seruduk!), `Seruduk` (lari kencang!).

  2. assets/stage1_3d/musuh/ular_berbisa_p1.glb
     - Ular Gadung / Welang Hutan Jawa posisi siaga huruf S terangkat, tudung leher melebar,
       sisik punggung hijau zamrud + belang gelap/emas + perut kuning pucat kontras, kepala
       berlian bertaring & lidah bercabang merah, mata amber menyala.
     - 3 klip NLA: `Diam`, `Melata`, `Patuk`.

Konvensi arah: menghadap -Y di Blender -> otomatis +Z (Depan) di Godot 4.7.2!
Husada Girah · 13 Desember 2026
"""

import math
from pathlib import Path
import bpy
import bmesh
from mathutils import Vector, Matrix, Euler

OUT_DIR = Path(r"c:\Calon Arang\assets\stage1_3d\musuh")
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


def add_tapered_tube(bm, points, radii_xy, segs=10, mat_index=0, cap_start=True, cap_end=True):
    """Tabung organik melengkung dengan penampang elips (rx, rz) untuk tubuh hewan & tanduk/gading."""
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
            f = bm.faces.new((r0[s], r0[sn], r1[sn], r1[s]))
            f.material_index = mat_index

    if cap_start:
        f0 = bm.faces.new(list(reversed(rings[0])))
        f0.material_index = mat_index
    if cap_end:
        f1 = bm.faces.new(rings[-1])
        f1.material_index = mat_index
    return rings


def push_nla(arm, action, end_frame: int):
    track = arm.animation_data.nla_tracks.new()
    track.name = action.name
    strip = track.strips.new(action.name, 0, action)
    strip.action_frame_start = 0
    strip.action_frame_end = end_frame
    arm.animation_data.action = None


# ==============================================================================
# 1. BABI HUTAN JAWA (babi_hutan_p1.glb) — 4 Klip NLA: Diam, Jalan, Ancang, Seruduk
# ==============================================================================
def build_boar_glb(glb_path: Path):
    clear_scene()
    m_fur = make_mat("M_Babi_Bulu", "#5C3A26")
    m_mane = make_mat("M_Babi_Surai", "#2B1A13")
    m_snout = make_mat("M_Babi_Moncong", "#8E6350")
    m_hoof = make_mat("M_Babi_Kuku", "#281D18")
    m_tusk = make_mat("M_Babi_Gading", "#F3E8CE")
    m_eye = make_mat("M_Mata_Buas", "#F5AE2E", emit=0.35)
    m_pupil = make_mat("M_Mata_Iris", "#231815")

    # Armature Babi (menghadap -Y!)
    arm_data = bpy.data.armatures.new("Armature_Babi")
    arm = bpy.data.objects.new("Armature_Babi", arm_data)
    bpy.context.collection.objects.link(arm)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="EDIT")

    def add_bone(name, head, tail, parent=None):
        b = arm_data.edit_bones.new(name)
        b.head = Vector(head)
        b.tail = Vector(tail)
        if parent is not None:
            b.parent = parent
        return b

    b_root = add_bone("Root", (0, 0, 0.0), (0, 0, 0.35))
    b_torso = add_bone("Torso", (0, 0.12, 0.54), (0, -0.32, 0.62), b_root)
    b_head = add_bone("Head", (0, -0.32, 0.60), (0, -0.82, 0.50), b_torso)
    b_tail = add_bone("Tail", (0, 0.56, 0.54), (0, 0.80, 0.44), b_torso)
    b_fl = add_bone("Leg_FL", (-0.23, -0.28, 0.44), (-0.23, -0.28, 0.04), b_torso)
    b_fr = add_bone("Leg_FR", (0.23, -0.28, 0.44), (0.23, -0.28, 0.04), b_torso)
    b_bl = add_bone("Leg_BL", (-0.20, 0.36, 0.42), (-0.20, 0.36, 0.04), b_torso)
    b_br = add_bone("Leg_BR", (0.20, 0.36, 0.42), (0.20, 0.36, 0.04), b_torso)
    bpy.ops.object.mode_set(mode="OBJECT")

    meshes = []

    # A. Torso berotot (bahu bidang tinggi -> pinggul meruncing khas celeng Ravenswatch!)
    bm_torso = bmesh.new()
    torso_pts = [
        Vector((0, 0.58, 0.50)),
        Vector((0, 0.38, 0.55)),
        Vector((0, 0.10, 0.59)),
        Vector((0, -0.18, 0.63)),
        Vector((0, -0.38, 0.60)),
    ]
    torso_rads = [
        (0.18, 0.18),
        (0.28, 0.26),
        (0.34, 0.30),
        (0.37, 0.35),
        (0.30, 0.28),
    ]
    add_tapered_tube(bm_torso, torso_pts, torso_rads, segs=12)
    # Otot punuk bahu tambahan
    add_ellipsoid(bm_torso, (0, -0.22, 0.72), (0.31, 0.28, 0.24), subdivs=2)
    obj_torso = make_obj_from_bm("Babi_Badan", bm_torso, m_fur, smooth=True, outline_w=1.0)
    bind_rigid(obj_torso, arm, "Torso")
    meshes.append(obj_torso)

    # B. Surai punggung bergerigi tajam (ciri khas siluet Ravenswatch dari atas!)
    bm_mane = bmesh.new()
    mane_specs = [
        ((0, -0.38, 0.86), (0.09, 0.13, 0.17), (0.22, 0, 0)),
        ((0, -0.22, 0.94), (0.09, 0.15, 0.21), (0.30, 0, 0)),
        ((0, -0.04, 0.91), (0.08, 0.15, 0.18), (0.35, 0, 0)),
        ((0, 0.14, 0.85), (0.07, 0.14, 0.15), (0.40, 0, 0)),
        ((0, 0.32, 0.78), (0.06, 0.12, 0.12), (0.45, 0, 0)),
    ]
    for c, r, rot in mane_specs:
        add_ellipsoid(bm_mane, c, r, rot_euler=rot, subdivs=1)
    obj_mane = make_obj_from_bm("Babi_Surai", bm_mane, m_mane, smooth=False, outline_w=0.95)
    bind_rigid(obj_mane, arm, "Torso")
    meshes.append(obj_mane)

    # C. Kepala, Moncong, Rahang & Telinga Runcing
    bm_head = bmesh.new()
    head_pts = [
        Vector((0, -0.32, 0.62)),
        Vector((0, -0.52, 0.58)),
        Vector((0, -0.74, 0.50)),
        Vector((0, -0.89, 0.48)),
    ]
    head_rads = [(0.26, 0.25), (0.23, 0.22), (0.15, 0.15), (0.11, 0.10)]
    add_tapered_tube(bm_head, head_pts, head_rads, segs=10)
    # Alis tebal garang & pipi berbulu
    for sx in (-1.0, 1.0):
        add_ellipsoid(bm_head, (sx * 0.19, -0.52, 0.54), (0.10, 0.14, 0.09), (0.1, sx * 0.2, 0.15 * sx), subdivs=1)
        add_ellipsoid(bm_head, (sx * 0.14, -0.57, 0.70), (0.08, 0.10, 0.05), (0.18, -sx * 0.35, 0.0), subdivs=1)
        # Telinga runcing tegak sedikit miring ke belakang
        add_ellipsoid(bm_head, (sx * 0.20, -0.40, 0.82), (0.055, 0.095, 0.14), (-0.28, sx * 0.38, sx * 0.22), subdivs=1)
    # Rahang bawah
    add_ellipsoid(bm_head, (0, -0.66, 0.42), (0.12, 0.17, 0.07), (0.12, 0, 0), subdivs=1)
    obj_head = make_obj_from_bm("Babi_Kepala", bm_head, m_fur, smooth=True, outline_w=1.0)
    bind_rigid(obj_head, arm, "Head")
    meshes.append(obj_head)

    # D. Moncong pipih & hidung
    bm_snout = bmesh.new()
    add_ellipsoid(bm_snout, (0, -0.92, 0.485), (0.115, 0.055, 0.095), (0.08, 0, 0), subdivs=2)
    obj_snout = make_obj_from_bm("Babi_Moncong", bm_snout, m_snout, smooth=True, outline_w=0.85)
    bind_rigid(obj_snout, arm, "Head")
    meshes.append(obj_snout)

    # E. Sepasang Gading Celeng Melengkung Halus 7-Titik (siluet bulan sabit tajam!)
    bm_tusks = bmesh.new()
    for sx in (-1.0, 1.0):
        t_pts = [
            Vector((sx * 0.11, -0.74, 0.43)),
            Vector((sx * 0.17, -0.79, 0.44)),
            Vector((sx * 0.23, -0.84, 0.48)),
            Vector((sx * 0.27, -0.87, 0.54)),
            Vector((sx * 0.28, -0.87, 0.61)),
            Vector((sx * 0.26, -0.85, 0.68)),
            Vector((sx * 0.22, -0.82, 0.75)),
        ]
        t_rads = [(0.044, 0.044), (0.040, 0.040), (0.034, 0.034), (0.028, 0.028), (0.022, 0.022), (0.014, 0.014), (0.005, 0.005)]
        add_tapered_tube(bm_tusks, t_pts, t_rads, segs=8)
    obj_tusks = make_obj_from_bm("Babi_Gading", bm_tusks, m_tusk, smooth=True, outline_w=0.90)
    bind_rigid(obj_tusks, arm, "Head")
    meshes.append(obj_tusks)

    # F. Sepasang Mata Kuning-Amber Menyala + Pupil Gelap
    bm_eye = bmesh.new()
    bm_pup = bmesh.new()
    for sx in (-1.0, 1.0):
        add_ellipsoid(bm_eye, (sx * 0.165, -0.59, 0.635), (0.046, 0.052, 0.042), subdivs=2)
        add_ellipsoid(bm_pup, (sx * 0.188, -0.625, 0.638), (0.022, 0.024, 0.028), subdivs=1)
    obj_eye = make_obj_from_bm("Babi_Mata", bm_eye, m_eye, smooth=True, outline_w=0.0)
    bind_rigid(obj_eye, arm, "Head")
    meshes.append(obj_eye)
    obj_pup = make_obj_from_bm("Babi_Pupil", bm_pup, m_pupil, smooth=True, outline_w=0.0)
    bind_rigid(obj_pup, arm, "Head")
    meshes.append(obj_pup)

    # G. Ekor melingkar berjumbai
    bm_tail = bmesh.new()
    tail_pts = [
        Vector((0, 0.56, 0.54)),
        Vector((0, 0.70, 0.57)),
        Vector((0.04, 0.79, 0.49)),
        Vector((0.02, 0.84, 0.39)),
    ]
    add_tapered_tube(bm_tail, tail_pts, [(0.045, 0.045), (0.032, 0.032), (0.025, 0.025), (0.050, 0.050)], segs=6)
    obj_tail = make_obj_from_bm("Babi_Ekor", bm_tail, m_mane, smooth=True, outline_w=0.80)
    bind_rigid(obj_tail, arm, "Tail")
    meshes.append(obj_tail)

    # H. 4 Kaki kokoh + kuku belah gelap (menapak z=0.0!)
    leg_specs = [
        ("Leg_FL", -0.23, -0.28, 0.46),
        ("Leg_FR", 0.23, -0.28, 0.46),
        ("Leg_BL", -0.20, 0.36, 0.44),
        ("Leg_BR", 0.20, 0.36, 0.44),
    ]
    for lname, lx, ly, lh in leg_specs:
        bm_l = bmesh.new()
        l_pts = [
            Vector((lx, ly, lh)),
            Vector((lx, ly + (0.03 if ly < 0 else 0.05), lh * 0.55)),
            Vector((lx, ly, 0.11)),
        ]
        add_tapered_tube(bm_l, l_pts, [(0.115, 0.125), (0.075, 0.085), (0.058, 0.062)], segs=8)
        obj_l = make_obj_from_bm(f"Babi_{lname}", bm_l, m_fur, smooth=True, outline_w=0.90)
        bind_rigid(obj_l, arm, lname)
        meshes.append(obj_l)

        bm_h = bmesh.new()
        add_tapered_tube(
            bm_h,
            [Vector((lx, ly, 0.12)), Vector((lx, ly - 0.02, 0.0))],
            [(0.062, 0.066), (0.068, 0.076)],
            segs=8,
        )
        obj_h = make_obj_from_bm(f"Babi_Kuku_{lname}", bm_h, m_hoof, smooth=False, outline_w=0.85)
        bind_rigid(obj_h, arm, lname)
        meshes.append(obj_h)

    # === ANIMASI 4 KLIP NLA ===
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="POSE")
    arm.animation_data_create()
    pb = arm.pose.bones
    for b in pb:
        b.rotation_mode = "XYZ"

    def reset_p():
        for b in pb:
            b.location = (0, 0, 0)
            b.rotation_euler = (0, 0, 0)

    def key_all(fr):
        for b in pb:
            b.keyframe_insert("location", frame=fr)
            b.keyframe_insert("rotation_euler", frame=fr)

    # 1. `Diam` (napas berat, kepala mengendus, ekor bergoyang)
    a_diam = bpy.data.actions.new("Diam")
    a_diam.use_fake_user = True
    arm.animation_data.action = a_diam
    for fr, t in [(0, 0.0), (15, 1.0), (30, 0.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Torso"].location = (0, 0, 0.022 * t)
        pb["Head"].rotation_euler = (math.radians(-6.0 + 10.0 * t), 0, math.radians(4.0 * math.sin(fr * 0.2)))
        pb["Tail"].rotation_euler = (0, 0, math.radians(16.0 * (t - 0.5)))
        key_all(fr)
    push_nla(arm, a_diam, 30)

    # 2. `Jalan` (langkah patroli/kejar 4 kaki mantap)
    a_jalan = bpy.data.actions.new("Jalan")
    a_jalan.use_fake_user = True
    arm.animation_data.action = a_jalan
    for fr, ph in [(0, 0.0), (6, 0.25), (12, 0.50), (18, 0.75), (24, 1.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        s = math.sin(ph * math.tau)
        c = math.cos(ph * math.tau)
        pb["Torso"].location = (0, 0, abs(s) * 0.04)
        pb["Torso"].rotation_euler = (math.radians(3.5 * c), math.radians(4.0 * s), 0)
        pb["Head"].rotation_euler = (math.radians(-5.0 - 5.0 * c), 0, math.radians(-5.0 * s))
        pb["Leg_FL"].rotation_euler = (math.radians(28.0 * s), 0, 0)
        pb["Leg_BR"].rotation_euler = (math.radians(26.0 * s), 0, 0)
        pb["Leg_FR"].rotation_euler = (math.radians(-28.0 * s), 0, 0)
        pb["Leg_BL"].rotation_euler = (math.radians(-26.0 * s), 0, 0)
        pb["Tail"].rotation_euler = (math.radians(10.0 * c), 0, math.radians(18.0 * s))
        key_all(fr)
    push_nla(arm, a_jalan, 24)

    # 3. `Ancang` (TELEGRAF SERUDUK ala Ravenswatch! Merendah, kepala turun pamer gading, kaki depan mengais tanah!)
    a_ancang = bpy.data.actions.new("Ancang")
    a_ancang.use_fake_user = True
    arm.animation_data.action = a_ancang
    for fr, paw in [(0, 0.0), (5, 1.0), (10, 0.0), (15, 1.0), (20, 0.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Torso"].location = (0, 0.05, -0.07)
        pb["Torso"].rotation_euler = (math.radians(10.0), 0, 0)
        pb["Head"].rotation_euler = (math.radians(24.0 + 6.0 * paw), 0, 0)
        pb["Leg_FR"].rotation_euler = (math.radians(-38.0 * paw + 10.0), 0, 0)
        pb["Leg_FL"].rotation_euler = (math.radians(14.0), 0, 0)
        pb["Leg_BL"].rotation_euler = (math.radians(-18.0), 0, 0)
        pb["Leg_BR"].rotation_euler = (math.radians(-18.0), 0, 0)
        pb["Tail"].rotation_euler = (math.radians(35.0), 0, 0)
        key_all(fr)
    push_nla(arm, a_ancang, 20)

    # 4. `Seruduk` (CHARGE gallop agresif, kepala rendah maju!)
    a_seruduk = bpy.data.actions.new("Seruduk")
    a_seruduk.use_fake_user = True
    arm.animation_data.action = a_seruduk
    for fr, ph in [(0, 0.0), (4, 0.25), (8, 0.50), (12, 0.75), (16, 1.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        s = math.sin(ph * math.tau)
        c = math.cos(ph * math.tau)
        pb["Torso"].location = (0, -0.04, 0.06 * abs(s))
        pb["Torso"].rotation_euler = (math.radians(10.0 + 8.0 * c), 0, 0)
        pb["Head"].rotation_euler = (math.radians(22.0 - 6.0 * c), 0, 0)
        pb["Leg_FL"].rotation_euler = (math.radians(44.0 * s), 0, 0)
        pb["Leg_FR"].rotation_euler = (math.radians(40.0 * math.sin(ph * math.tau + 0.5)), 0, 0)
        pb["Leg_BL"].rotation_euler = (math.radians(-44.0 * s), 0, 0)
        pb["Leg_BR"].rotation_euler = (math.radians(-40.0 * math.sin(ph * math.tau + 0.5)), 0, 0)
        pb["Tail"].rotation_euler = (math.radians(42.0), 0, math.radians(15.0 * s))
        key_all(fr)
    push_nla(arm, a_seruduk, 16)

    # 5. `Tumbang` (KO/Mati: terpelanting & roboh menyamping ke tanah lalu terbaring lunglai!)
    a_tumbang = bpy.data.actions.new("Tumbang")
    a_tumbang.use_fake_user = True
    arm.animation_data.action = a_tumbang
    tumbang_keys = [
        # (fr, root_loc, root_rot_y_roll, torso_pitch, head_pitch, legs_splay)
        (0, (0.0, 0.0, 0.0), 0.0, 0.0, 0.0, 0.0),
        (4, (0.04, 0.14, 0.12), 24.0, -16.0, -20.0, 34.0),    # tersentak ke belakang-atas
        (11, (0.14, 0.24, -0.24), 84.0, 6.0, 18.0, 52.0),     # jatuh membanting menyamping!
        (15, (0.16, 0.25, -0.20), 78.0, 4.0, 14.0, 48.0),     # pantulan kecil tanah
        (20, (0.17, 0.26, -0.25), 86.0, 8.0, 22.0, 56.0),     # tergeletak diam lunglai!
    ]
    for fr, rloc, rroll, tpitch, hpitch, lsplay in tumbang_keys:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Root"].location = rloc
        pb["Root"].rotation_euler = (0, math.radians(rroll), math.radians(10.0 * (rroll / 86.0)))
        pb["Torso"].rotation_euler = (math.radians(tpitch), 0, 0)
        pb["Head"].rotation_euler = (math.radians(hpitch), math.radians(-12.0 * (rroll / 86.0)), 0)
        pb["Leg_FL"].rotation_euler = (math.radians(-lsplay * 0.65), math.radians(-lsplay * 0.25), 0)
        pb["Leg_FR"].rotation_euler = (math.radians(lsplay * 0.55), math.radians(lsplay * 0.30), 0)
        pb["Leg_BL"].rotation_euler = (math.radians(lsplay * 0.50), math.radians(-lsplay * 0.20), 0)
        pb["Leg_BR"].rotation_euler = (math.radians(-lsplay * 0.45), math.radians(lsplay * 0.25), 0)
        pb["Tail"].rotation_euler = (math.radians(-22.0 * (rroll / 86.0)), 0, 0)
        key_all(fr)
    push_nla(arm, a_tumbang, 20)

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
    print("EXPORTED_BOAR:", glb_path)


# ==============================================================================
# 2. ULAR BERBISA JAWA (ular_berbisa_p1.glb) — 3 Klip NLA: Diam, Melata, Patuk
# ==============================================================================
def build_snake_glb(glb_path: Path):
    clear_scene()
    m_scale = make_mat("M_Ular_Sisik", "#32753A")
    m_band = make_mat("M_Ular_Belang", "#1C4522")
    m_belly = make_mat("M_Ular_Perut", "#DFCF74")
    m_eye = make_mat("M_Mata_Ular", "#F8D234", emit=0.40)
    m_pupil = make_mat("M_Mata_Iris", "#231815")
    m_fang = make_mat("M_Babi_Gading", "#F5ECD8")
    m_tongue = make_mat("M_Lidah_Merah", "#E8382B", emit=0.22)

    # Tulang punggung ular S-curve elegan terangkat tinggi (menghadap -Y!)
    bone_pts = [
        Vector((0.24, 0.92, 0.04)),   # 0: ujung ekor
        Vector((-0.24, 0.58, 0.08)),  # 1: ekor tengah
        Vector((0.22, 0.24, 0.11)),   # 2: badan belakang
        Vector((-0.14, -0.06, 0.14)), # 3: badan tengah (akar gerak!)
        Vector((0.04, -0.22, 0.36)),  # 4: pangkal leher naik
        Vector((0.00, -0.32, 0.68)),  # 5: puncak leher / tudung kobra gagah!
        Vector((0.00, -0.54, 0.70)),  # 6: ujung kepala berlian menghadap -Y!
    ]

    arm_data = bpy.data.armatures.new("Armature_Ular")
    arm = bpy.data.objects.new("Armature_Ular", arm_data)
    bpy.context.collection.objects.link(arm)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="EDIT")

    def add_b(name, h, t, p=None):
        b = arm_data.edit_bones.new(name)
        b.head = Vector(h)
        b.tail = Vector(t)
        if p is not None:
            b.parent = p
        return b

    b_root = add_b("Root", (0, 0, 0), (0, 0, 0.20))
    # Rantai depan dari badan tengah (idx 3) naik ke kepala (idx 6)
    b_mid = add_b("Body_Mid", bone_pts[3], bone_pts[4], b_root)
    b_neck = add_b("Neck", bone_pts[4], bone_pts[5], b_mid)
    b_head = add_b("Head", bone_pts[5], bone_pts[6], b_neck)
    # Rantai belakang dari badan tengah (idx 3) mundur ke ekor (idx 0)
    b_back = add_b("Tail_1", bone_pts[3], bone_pts[2], b_root)
    b_t2 = add_b("Tail_2", bone_pts[2], bone_pts[1], b_back)
    b_t3 = add_b("Tail_3", bone_pts[1], bone_pts[0], b_t2)
    bpy.ops.object.mode_set(mode="OBJECT")

    # Bangun tubuh ular mulus 25 cincin (interpolasi halus Catmull-Rom sepanjang bone_pts!)
    def sample_curve(u):
        # u dalam [0..1] sepanjang 6 segmen
        f = u * (len(bone_pts) - 1)
        i = min(len(bone_pts) - 2, int(f))
        lt = f - i
        p0 = bone_pts[max(0, i - 1)]
        p1 = bone_pts[i]
        p2 = bone_pts[i + 1]
        p3 = bone_pts[min(len(bone_pts) - 1, i + 2)]
        # Catmull-Rom spline
        t2 = lt * lt
        t3 = t2 * lt
        return 0.5 * (
            (2.0 * p1)
            + (-p0 + p2) * lt
            + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2
            + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3
        )

    n_rings = 42
    segs = 12
    bm_body = bmesh.new()
    rings = []
    u_vals = []
    for r_i in range(n_rings):
        u = r_i / (n_rings - 1) * 0.88  # sampai pangkal kepala (u=0.88)
        u_vals.append(u)
        pt = sample_curve(u)
        pt_n = sample_curve(min(0.95, u + 0.02))
        pt_p = sample_curve(max(0.0, u - 0.02))
        tang = (pt_n - pt_p).normalized()
        up_ref = Vector((0, 0, 1)) if abs(tang.z) < 0.88 else Vector((0, 1, 0))
        right = tang.cross(up_ref).normalized()
        up = right.cross(tang).normalized()

        # Profil radius: ekor runcing -> badan mulus -> TUDUNG KOBRA MELEBAR DRAMATIS (u ~ 0.62..0.85)!
        if u < 0.18:
            rx = 0.022 + 0.082 * (u / 0.18)
            rz = rx * 0.90
        elif u < 0.60:
            rx = 0.104 + 0.016 * math.sin((u - 0.18) * 4.5)
            rz = rx * 0.84
        elif u < 0.85:
            hood = math.sin(((u - 0.60) / 0.25) * math.pi)
            rx = 0.095 + 0.145 * hood
            rz = 0.068 - 0.014 * hood
        else:
            rx = 0.086
            rz = 0.064

        ring = []
        for s in range(segs):
            ang = (s / segs) * math.tau
            p = pt + right * (math.cos(ang) * rx) + up * (math.sin(ang) * rz)
            ring.append(bm_body.verts.new(p))
        rings.append(ring)

    # 3 material pada tubuh ular: 0=sisik hijau, 1=belang gelap/emas, 2=perut kuning kontras!
    for r_i in range(len(rings) - 1):
        r0, r1 = rings[r_i], rings[r_i + 1]
        is_band = (r_i % 3 == 1 and r_i > 2)
        for s in range(segs):
            sn = (s + 1) % segs
            f = bm_body.faces.new((r0[s], r0[sn], r1[sn], r1[s]))
            # Bagian bawah/depan (s sekitar 7..10 -> sin(ang) < -0.25) adalah perut kuning pucat!
            ang_mid = ((s + 0.5) / segs) * math.tau
            if math.sin(ang_mid) < -0.32:
                f.material_index = 2
            elif is_band:
                f.material_index = 1
            else:
                f.material_index = 0

    f_tail = bm_body.faces.new(list(reversed(rings[0])))
    f_tail.material_index = 0
    f_neck = bm_body.faces.new(rings[-1])
    f_neck.material_index = 0

    bmesh.ops.recalc_face_normals(bm_body, faces=bm_body.faces)
    bm_body.verts.index_update()
    ring_v_indices = [[v.index for v in ring] for ring in rings]
    mesh_body = bpy.data.meshes.new("Ular_Badan")
    bm_body.to_mesh(mesh_body)
    bm_body.free()
    obj_body = bpy.data.objects.new("Ular_Badan", mesh_body)
    bpy.context.collection.objects.link(obj_body)
    obj_body.data.materials.append(m_scale)
    obj_body.data.materials.append(m_band)
    obj_body.data.materials.append(m_belly)
    for p in obj_body.data.polygons:
        p.use_smooth = True
    paint_outline_mask(obj_body, 1.0)

    # Pembobotan halus (smooth skinning) sepanjang 6 tulang ular!
    vg_names = ["Tail_3", "Tail_2", "Tail_1", "Body_Mid", "Neck", "Head"]
    vgs = {nm: obj_body.vertex_groups.new(name=nm) for nm in vg_names}
    # Posisi u pusat tiap tulang: Tail_3(0.08), Tail_2(0.25), Tail_1(0.42), Body_Mid(0.58), Neck(0.75), Head(0.88)
    b_centers = [0.08, 0.25, 0.42, 0.58, 0.75, 0.88]
    for r_i, v_idxs in enumerate(ring_v_indices):
        u = u_vals[r_i]
        # Bobot Gaussian halus agar lengkungan melata super luwes bebas patah!
        ws = [math.exp(-((u - bc) / 0.13) ** 2) for bc in b_centers]
        s_w = sum(ws) + 1e-6
        for nm, w in zip(vg_names, ws):
            nw = w / s_w
            if nw > 0.02:
                vgs[nm].add(v_idxs, nw, "REPLACE")
    mod = obj_body.modifiers.new("Armature", "ARMATURE")
    mod.object = arm
    obj_body.parent = arm
    meshes = [obj_body]

    # Kepala berlian ular berbisa GARANG (alis tajam menyipit, rahang terbuka, taring & lidah merah!)
    bm_head = bmesh.new()
    add_tapered_tube(
        bm_head,
        [
            Vector((0, -0.30, 0.69)),
            Vector((0, -0.43, 0.71)),
            Vector((0, -0.60, 0.68)),
            Vector((0, -0.71, 0.65)),
        ],
        [(0.11, 0.072), (0.160, 0.074), (0.098, 0.052), (0.042, 0.030)],
        segs=8,
    )
    # Alis sisik tajam menukik garang (gaya viper Ravenswatch, bukan mata kodok lucu!)
    for sx in (-1.0, 1.0):
        add_ellipsoid(bm_head, (sx * 0.105, -0.52, 0.745), (0.055, 0.095, 0.028), (0.14, -sx * 0.35, -sx * 0.22), subdivs=1)
    # Rahang bawah sedikit membuka menampakkan taring
    add_ellipsoid(bm_head, (0, -0.52, 0.61), (0.085, 0.15, 0.032), (-0.18, 0, 0), subdivs=1)
    obj_head = make_obj_from_bm("Ular_Kepala", bm_head, m_scale, smooth=True, outline_w=1.0)
    bind_rigid(obj_head, arm, "Head")
    meshes.append(obj_head)

    # 2 taring putih melengkung
    bm_fang = bmesh.new()
    for sx in (-1.0, 1.0):
        add_tapered_tube(
            bm_fang,
            [Vector((sx * 0.046, -0.60, 0.65)), Vector((sx * 0.046, -0.63, 0.58))],
            [(0.015, 0.015), (0.003, 0.003)],
            segs=6,
        )
    obj_fang = make_obj_from_bm("Ular_Taring", bm_fang, m_fang, smooth=True, outline_w=0.0)
    bind_rigid(obj_fang, arm, "Head")
    meshes.append(obj_fang)

    # Lidah bercabang merah menyolok
    bm_tng = bmesh.new()
    add_tapered_tube(bm_tng, [Vector((0, -0.63, 0.63)), Vector((0, -0.80, 0.60))], [(0.014, 0.008), (0.011, 0.007)], segs=5)
    for sx in (-1.0, 1.0):
        add_tapered_tube(
            bm_tng,
            [Vector((0, -0.79, 0.60)), Vector((sx * 0.052, -0.89, 0.59))],
            [(0.009, 0.006), (0.003, 0.003)],
            segs=4,
        )
    obj_tng = make_obj_from_bm("Ular_Lidah", bm_tng, m_tongue, smooth=False, outline_w=0.0)
    bind_rigid(obj_tng, arm, "Head")
    meshes.append(obj_tng)

    # Mata kuning sipit garang di bawah alis + pupil celah vertikal tajam
    bm_eye = bmesh.new()
    bm_pup = bmesh.new()
    for sx in (-1.0, 1.0):
        add_ellipsoid(bm_eye, (sx * 0.102, -0.52, 0.715), (0.026, 0.036, 0.022), (0, 0, -sx * 0.25), subdivs=2)
        add_ellipsoid(bm_pup, (sx * 0.118, -0.535, 0.715), (0.010, 0.014, 0.021), subdivs=1)
    obj_eye = make_obj_from_bm("Ular_Mata", bm_eye, m_eye, smooth=True, outline_w=0.0)
    bind_rigid(obj_eye, arm, "Head")
    meshes.append(obj_eye)
    obj_pup = make_obj_from_bm("Ular_Pupil", bm_pup, m_pupil, smooth=True, outline_w=0.0)
    bind_rigid(obj_pup, arm, "Head")
    meshes.append(obj_pup)

    # === ANIMASI 3 KLIP NLA ===
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="POSE")
    arm.animation_data_create()
    pb = arm.pose.bones
    for b in pb:
        b.rotation_mode = "XYZ"

    def reset_p():
        for b in pb:
            b.location = (0, 0, 0)
            b.rotation_euler = (0, 0, 0)

    def key_all(fr):
        for b in pb:
            b.keyframe_insert("location", frame=fr)
            b.keyframe_insert("rotation_euler", frame=fr)

    # 1. `Diam` (ayunan tudung angka-8 menghipnotis!)
    a_diam = bpy.data.actions.new("Diam")
    a_diam.use_fake_user = True
    arm.animation_data.action = a_diam
    for fr, ph in [(0, 0.0), (8, 0.25), (16, 0.50), (24, 0.75), (32, 1.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        s = math.sin(ph * math.tau)
        c = math.cos(ph * math.tau)
        pb["Body_Mid"].rotation_euler = (0, math.radians(8.0 * s), math.radians(10.0 * s))
        pb["Neck"].rotation_euler = (math.radians(5.0 * c), math.radians(-10.0 * s), math.radians(8.0 * s))
        pb["Head"].rotation_euler = (math.radians(-6.0 * c), 0, math.radians(-12.0 * s))
        pb["Tail_1"].rotation_euler = (0, 0, math.radians(-8.0 * s))
        pb["Tail_2"].rotation_euler = (0, 0, math.radians(12.0 * c))
        key_all(fr)
    push_nla(arm, a_diam, 32)

    # 2. `Melata` (gelombang sinusoidal S-wave cepat mengalir dari leher ke ekor!)
    a_melata = bpy.data.actions.new("Melata")
    a_melata.use_fake_user = True
    arm.animation_data.action = a_melata
    for fr, ph in [(0, 0.0), (4, 0.25), (8, 0.50), (12, 0.75), (16, 1.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        ang = ph * math.tau
        pb["Root"].location = (0.04 * math.sin(ang), 0, 0)
        pb["Body_Mid"].rotation_euler = (0, 0, math.radians(24.0 * math.sin(ang)))
        pb["Neck"].rotation_euler = (math.radians(6.0), 0, math.radians(-18.0 * math.sin(ang)))
        pb["Head"].rotation_euler = (math.radians(-6.0), 0, math.radians(-10.0 * math.cos(ang)))
        pb["Tail_1"].rotation_euler = (0, 0, math.radians(26.0 * math.sin(ang - 1.1)))
        pb["Tail_2"].rotation_euler = (0, 0, math.radians(32.0 * math.sin(ang - 2.2)))
        pb["Tail_3"].rotation_euler = (0, 0, math.radians(36.0 * math.sin(ang - 3.3)))
        key_all(fr)
    push_nla(arm, a_melata, 16)

    # 3. `Patuk` (melengkung ke belakang lalu menerjang cepat ke depan!)
    a_patuk = bpy.data.actions.new("Patuk")
    a_patuk.use_fake_user = True
    arm.animation_data.action = a_patuk
    poses = [
        (0, 0.0, 0.0, 0.0),
        (5, 0.12, -24.0, 18.0),    # tarik ke belakang
        (10, -0.32, 34.0, -24.0),  # PATUK cepat ke depan!
        (16, -0.10, 10.0, -8.0),
        (22, 0.0, 0.0, 0.0),
    ]
    for fr, dy, pitch_mid, pitch_head in poses:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Root"].location = (0, dy, 0)
        pb["Body_Mid"].rotation_euler = (math.radians(pitch_mid), 0, 0)
        pb["Neck"].rotation_euler = (math.radians(pitch_mid * 0.6), 0, 0)
        pb["Head"].rotation_euler = (math.radians(pitch_head), 0, 0)
        key_all(fr)
    push_nla(arm, a_patuk, 22)

    # 4. `Tumbang` (KO/Mati: tudung & leher ambruk lunglai ke samping, badan lemas rata di tanah!)
    a_tumbang_s = bpy.data.actions.new("Tumbang")
    a_tumbang_s.use_fake_user = True
    arm.animation_data.action = a_tumbang_s
    s_keys = [
        # (fr, root_loc, root_roll, mid_pitch, neck_pitch, head_pitch, yaw_flop)
        (0, (0.0, 0.0, 0.0), 0.0, 0.0, 0.0, 0.0, 0.0),
        (5, (0.02, 0.10, 0.06), 18.0, -24.0, -18.0, -12.0, 16.0),
        (13, (0.10, 0.14, -0.05), 76.0, 44.0, 38.0, 20.0, 32.0),
        (19, (0.12, 0.15, -0.06), 84.0, 48.0, 42.0, 24.0, 36.0),
    ]
    for fr, rloc, rroll, mp, np_, hp, yf in s_keys:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Root"].location = rloc
        pb["Root"].rotation_euler = (0, math.radians(rroll), 0)
        pb["Body_Mid"].rotation_euler = (math.radians(mp), 0, math.radians(yf))
        pb["Neck"].rotation_euler = (math.radians(np_), 0, math.radians(-yf * 0.6))
        pb["Head"].rotation_euler = (math.radians(hp), 0, math.radians(yf * 0.4))
        pb["Tail_1"].rotation_euler = (0, 0, math.radians(-yf * 0.5))
        pb["Tail_2"].rotation_euler = (0, 0, math.radians(yf * 0.4))
        key_all(fr)
    push_nla(arm, a_tumbang_s, 19)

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
    print("EXPORTED_SNAKE:", glb_path)


def render_enemies_preview():
    clear_scene()
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_EEVEE"
    sc.render.resolution_x = 1280
    sc.render.resolution_y = 640
    sc.view_settings.view_transform = "Standard"

    # Alas hutan
    m_g = make_mat("M_PrevFloor", "#556E44")
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0, matrix=Matrix.Translation((0, 0, -0.05)) @ Matrix.Diagonal((16, 12, 0.1, 1)))
    make_obj_from_bm("Floor", bm, m_g, smooth=False, outline_w=0.0)

    # Impor Babi Hutan (kiri, serong ke kanan depan) & Ular Berbisa (kanan, menghadap kiri depan)
    for fname, loc, rot_z in [
        ("babi_hutan_p1.glb", (-1.15, 0.0, 0.0), math.radians(38)),
        ("babi_hutan_p1.glb", (-2.65, 0.3, 0.0), math.radians(-55)),
        ("ular_berbisa_p1.glb", (1.05, 0.0, 0.0), math.radians(-28)),
        ("ular_berbisa_p1.glb", (2.45, 0.2, 0.0), math.radians(52)),
    ]:
        before = set(bpy.data.objects)
        bpy.ops.import_scene.gltf(filepath=str(OUT_DIR / fname))
        for o in bpy.data.objects:
            if o not in before and o.parent is None:
                o.location = Vector(loc)
                o.rotation_euler = Euler((0, 0, rot_z), "XYZ")

    world = bpy.data.worlds.new("PrevW")
    sc.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    if bg:
        bg.inputs[0].default_value = (0.30, 0.34, 0.25, 1.0)
        bg.inputs[1].default_value = 0.80

    sun_d = bpy.data.lights.new("Sun", type="SUN")
    sun_d.energy = 3.2
    sun_d.color = (1.0, 0.92, 0.78)
    sun = bpy.data.objects.new("Sun", sun_d)
    bpy.context.collection.objects.link(sun)
    sun.rotation_euler = Euler((math.radians(48), math.radians(-18), math.radians(-38)), "XYZ")

    cam_d = bpy.data.cameras.new("Cam")
    cam_d.lens = 58.0
    cam = bpy.data.objects.new("Cam", cam_d)
    bpy.context.collection.objects.link(cam)
    sc.camera = cam
    az = math.radians(35.0)
    el = math.radians(36.0)
    dist = 9.2
    focus = Vector((0.0, 0.0, 0.42))
    cdir = Vector((math.cos(el) * math.sin(az), -math.cos(el) * math.cos(az), math.sin(el)))
    cam.location = focus + cdir * dist
    cam.rotation_euler = (focus - cam.location).to_track_quat("-Z", "Y").to_euler()

    out_png = PREV_DIR / "11b_pratinjau_musuh_3d_paket3.png"
    sc.render.filepath = str(out_png)
    bpy.ops.render.render(write_still=True)
    print("RENDERED_ENEMIES_PREVIEW:", out_png)


def main():
    build_boar_glb(OUT_DIR / "babi_hutan_p1.glb")
    build_snake_glb(OUT_DIR / "ular_berbisa_p1.glb")
    render_enemies_preview()


if __name__ == "__main__":
    main()
