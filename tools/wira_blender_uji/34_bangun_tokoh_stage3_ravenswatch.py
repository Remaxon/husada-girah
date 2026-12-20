"""
34_bangun_tokoh_stage3_ravenswatch.py
Membangun 2 tokoh 3D baru Stage 3 (Inti Desa Girah & Ngarai Mulut Gua Gandamayu)
ber-rig & beranimasi penuh bergaya Ravenswatch x Jawa Timur abad XI (masker tinta COLOR_0):

  1. assets/stage3_3d/musuh/roh_lipyakara_p1.glb
     - Roh Penjaga Lipyakara (~2.40 m melayang): jubah kabut compang-camping berlapis,
       bahu berpelindung ritual berlapis emas, topeng Bhuta/Kala Jawa bertanduk melengkung,
       mata ambar menyala, inti dada kristal (berubah kuning menyala saat TELEGRAPH),
       dan lengan cakar roh.
     - 5 klip NLA: `Diam`, `Jalan`, `Ancang`, `Terjang`, `Tumbang`.

  2. assets/stage3_3d/karakter/ratna_manggali_p1.glb
     - Ratna Manggali (~1.72 m, proporsi 6.5 kepala serasi Tabib Wira):
       kain wiron & kemben ungu-indigo tua, selendang emas-kunyit terurai anggun di bahu,
       sanggul Jawa klasik berhias untaian melati putih & tusuk konde emas.
     - 2 klip NLA: `Diam`, `Sapa`.

Konvensi arah: menghadap -Y di Blender -> otomatis +Z (Depan) di Godot 4.7.2!
"""

import math
from pathlib import Path
import bpy
import bmesh
from mathutils import Vector, Euler

OUT_MUSUH = Path(r"c:\Calon Arang\assets\stage3_3d\musuh")
OUT_KAR = Path(r"c:\Calon Arang\assets\stage3_3d\karakter")
PREV_DIR = Path(r"c:\Calon Arang\docs\studi_blender_jalur1")
for d in (OUT_MUSUH, OUT_KAR, PREV_DIR):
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


def add_box(bm, center, size, rot_euler=(0.0, 0.0, 0.0)):
    ret = bmesh.ops.create_cube(bm, size=1.0)
    rm = Euler(rot_euler, "XYZ").to_matrix()
    c = Vector(center)
    sx, sy, sz = size
    for v in ret["verts"]:
        p = Vector((v.co.x * sx, v.co.y * sy, v.co.z * sz))
        v.co = c + (rm @ p)


def add_tapered_tube(bm, points, radii_xy, segs=12, cap_start=True, cap_end=True):
    rings = []
    # Pilih referensi sumbu sekali per tabung + transport paralel agar cincin tidak pernah terpuntir 90°!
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
# 1. ROH PENJAGA LIPYAKARA (roh_lipyakara_p1.glb — 8 Tulang, 5 Klip NLA)
# ==============================================================================
def build_roh_lipyakara_glb(glb_path: Path):
    clear_scene()
    m_jubah = make_mat("M_Roh_Jubah", "#343266")
    m_jubah_gelap = make_mat("M_Roh_JubahGelap", "#1F1D42")
    m_selendang = make_mat("M_Roh_Selendang", "#7E48B5")
    m_emas = make_mat("M_Roh_Emas", "#DFB452")
    m_topeng = make_mat("M_Roh_Topeng", "#EAE0CA")
    m_tanduk = make_mat("M_Roh_Tanduk", "#4D3B59")
    m_inti = make_mat("M_Roh_Inti", "#CE85FF", emit=1.8)
    m_mata = make_mat("M_Roh_Mata", "#FFE84D", emit=2.2)

    arm_data = bpy.data.armatures.new("RohLipyakaraArm")
    arm = bpy.data.objects.new("RohLipyakaraArm", arm_data)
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

    add_b("Root", (0, 0, 0.18), (0, 0, 0.92))
    add_b("Tail", (0, 0.04, 0.92), (0, 0.18, 0.24), "Root")
    add_b("Torso", (0, 0, 0.95), (0, -0.04, 1.78), "Root")
    add_b("Head", (0, -0.05, 1.80), (0, -0.10, 2.36), "Torso")
    add_b("Core", (0, -0.26, 1.38), (0, -0.44, 1.38), "Torso")
    add_b("Arm_L", (-0.52, -0.02, 1.62), (-0.78, -0.34, 1.02), "Torso")
    add_b("Arm_R", (0.52, -0.02, 1.62), (0.78, -0.34, 1.02), "Torso")
    add_b("AuraCollar", (0, 0.08, 1.72), (0, 0.18, 2.25), "Torso")

    bpy.ops.object.mode_set(mode="OBJECT")
    meshes = []

    # 1. Ekor kabut roh melayang + 6 juntaian kain compang-camping
    bm = bmesh.new()
    add_tapered_tube(
        bm,
        [Vector((0, 0.16, 0.22)), Vector((0, 0.10, 0.50)), Vector((0, 0.04, 0.80)), Vector((0, 0.0, 1.05))],
        [(0.05, 0.05), (0.20, 0.18), (0.34, 0.28), (0.38, 0.30)],
        segs=12,
    )
    for k in range(6):
        a = 2.0 * math.pi * k / 6.0 + 0.25
        rad = 0.32
        p0 = Vector((math.cos(a) * rad, math.sin(a) * rad * 0.85, 0.98))
        p1 = Vector((math.cos(a) * (rad + 0.08), math.sin(a) * (rad + 0.08) * 0.85 + 0.06, 0.62))
        p2 = Vector((math.cos(a) * (rad - 0.04), math.sin(a) * (rad - 0.04) * 0.85 + 0.14, 0.28 + (k % 2) * 0.08))
        add_tapered_tube(bm, [p0, p1, p2], [(0.11, 0.05), (0.08, 0.04), (0.02, 0.02)], segs=6)
    o_tail = make_obj_from_bm("Roh_EkorKabut", bm, m_jubah_gelap, smooth=True, outline_w=1.0)
    bind_rigid(o_tail, arm, "Tail")
    meshes.append(o_tail)

    # 2. Badan jubah atas lebar + pelindung bahu ritual bersayap
    bm = bmesh.new()
    add_tapered_tube(
        bm,
        [Vector((0, 0.0, 0.96)), Vector((0, -0.02, 1.34)), Vector((0, -0.04, 1.68)), Vector((0, -0.03, 1.84))],
        [(0.36, 0.28), (0.44, 0.32), (0.50, 0.33), (0.26, 0.22)],
        segs=12,
    )
    for sx in (-1.0, 1.0):
        add_ellipsoid(bm, (sx * 0.56, -0.02, 1.66), (0.28, 0.24, 0.18), (0.0, sx * -0.28, 0.0), subdivs=2)
        add_tapered_tube(
            bm,
            [Vector((sx * 0.64, 0.02, 1.68)), Vector((sx * 0.86, 0.06, 1.84)), Vector((sx * 0.98, 0.10, 1.98))],
            [(0.12, 0.10), (0.07, 0.06), (0.02, 0.02)],
            segs=7,
        )
    o_torso = make_obj_from_bm("Roh_JubahAtas", bm, m_jubah, smooth=True, outline_w=1.0)
    bind_rigid(o_torso, arm, "Torso")
    meshes.append(o_torso)

    # 3. Selendang & lis emas ritual di dada/pinggang
    bm = bmesh.new()
    add_tapered_tube(
        bm,
        [Vector((0, 0.0, 0.98)), Vector((0, -0.02, 1.10))],
        [(0.40, 0.31), (0.41, 0.31)],
        segs=12,
    )
    add_box(bm, (0.0, -0.32, 0.80), (0.22, 0.05, 0.42), (0.14, 0.0, 0.0))
    o_sash = make_obj_from_bm("Roh_Selendang", bm, m_selendang, smooth=True, outline_w=0.8)
    bind_rigid(o_sash, arm, "Torso")
    meshes.append(o_sash)

    bm = bmesh.new()
    for sx in (-1.0, 1.0):
        add_box(bm, (sx * 0.52, -0.18, 1.72), (0.34, 0.08, 0.08), (0.0, sx * -0.26, sx * 0.22))
    add_ellipsoid(bm, (0.0, -0.30, 1.04), (0.15, 0.07, 0.11), subdivs=2)
    o_gold = make_obj_from_bm("Roh_LisEmas", bm, m_emas, smooth=True, outline_w=0.6)
    bind_rigid(o_gold, arm, "Torso")
    meshes.append(o_gold)

    # 4. Kerah belakang melengkung tinggi (bingkai siluet dari sudut atas 38°!)
    bm = bmesh.new()
    add_tapered_tube(
        bm,
        [Vector((-0.44, 0.16, 1.66)), Vector((-0.34, 0.24, 2.08)), Vector((0.0, 0.28, 2.34)), Vector((0.34, 0.24, 2.08)), Vector((0.44, 0.16, 1.66))],
        [(0.12, 0.06), (0.13, 0.06), (0.16, 0.07), (0.13, 0.06), (0.12, 0.06)],
        segs=8,
    )
    o_collar = make_obj_from_bm("Roh_KerahTinggi", bm, m_jubah_gelap, smooth=True, outline_w=1.0)
    bind_rigid(o_collar, arm, "AuraCollar")
    meshes.append(o_collar)

    # 5. Inti kristal dada berpendar (outline_w=0.0, nama M_Roh_Inti agar bisa diubah kuning saat TELEGRAPH!)
    bm = bmesh.new()
    add_ellipsoid(bm, (0.0, -0.33, 1.40), (0.18, 0.11, 0.26), subdivs=1)
    o_core = make_obj_from_bm("Roh_IntiDada", bm, m_inti, smooth=False, outline_w=0.0)
    bind_rigid(o_core, arm, "Core")
    meshes.append(o_core)

    # 6. Kepala berkerudung + Topeng Bhuta/Kala Jawa bertanduk + Mata ambar menyala
    bm = bmesh.new()
    add_ellipsoid(bm, (0.0, 0.02, 2.04), (0.28, 0.28, 0.30), subdivs=2)
    o_head_hood = make_obj_from_bm("Roh_TudungKepala", bm, m_jubah_gelap, smooth=True, outline_w=1.0)
    bind_rigid(o_head_hood, arm, "Head")
    meshes.append(o_head_hood)

    bm = bmesh.new()
    # Wajah topeng pahatan persegi-oval tegas
    add_ellipsoid(bm, (0.0, -0.22, 2.02), (0.22, 0.10, 0.25), subdivs=2)
    add_box(bm, (0.0, -0.27, 2.13), (0.34, 0.08, 0.08))  # alis tegas
    add_box(bm, (0.0, -0.27, 1.88), (0.26, 0.08, 0.09))  # rahang taring
    for sx in (-1.0, 1.0):
        add_tapered_tube(
            bm,
            [Vector((sx * 0.10, -0.29, 1.90)), Vector((sx * 0.11, -0.30, 1.80))],
            [(0.03, 0.03), (0.01, 0.01)],
            segs=6,
        )
    o_mask = make_obj_from_bm("Roh_TopengRitual", bm, m_topeng, smooth=True, outline_w=0.7)
    bind_rigid(o_mask, arm, "Head")
    meshes.append(o_mask)

    # Tanduk melengkung megah
    bm = bmesh.new()
    for sx in (-1.0, 1.0):
        add_tapered_tube(
            bm,
            [
                Vector((sx * 0.18, -0.10, 2.22)),
                Vector((sx * 0.34, -0.06, 2.42)),
                Vector((sx * 0.42, -0.14, 2.66)),
                Vector((sx * 0.30, -0.22, 2.82)),
            ],
            [(0.085, 0.075), (0.065, 0.06), (0.042, 0.04), (0.014, 0.014)],
            segs=8,
        )
    o_horns = make_obj_from_bm("Roh_Tanduk", bm, m_tanduk, smooth=True, outline_w=1.0)
    bind_rigid(o_horns, arm, "Head")
    meshes.append(o_horns)

    # Mata kuning menyala (outline_w=0.0)
    bm = bmesh.new()
    for sx in (-0.09, 0.09):
        add_ellipsoid(bm, (sx, -0.30, 2.06), (0.055, 0.03, 0.042), (0.0, sx * -2.2, 0.0), subdivs=2)
    o_eyes = make_obj_from_bm("Roh_Mata", bm, m_mata, smooth=True, outline_w=0.0)
    bind_rigid(o_eyes, arm, "Head")
    meshes.append(o_eyes)

    # 7. Lengan jubah panjang + Cakar bercahaya (Arm_L & Arm_R)
    for side, bname in ((-1.0, "Arm_L"), (1.0, "Arm_R")):
        bm_a = bmesh.new()
        add_tapered_tube(
            bm_a,
            [
                Vector((side * 0.52, -0.02, 1.58)),
                Vector((side * 0.68, -0.14, 1.32)),
                Vector((side * 0.76, -0.32, 1.06)),
            ],
            [(0.13, 0.12), (0.14, 0.13), (0.10, 0.10)],
            segs=9,
        )
        o_arm = make_obj_from_bm(f"Roh_{bname}", bm_a, m_jubah, smooth=True, outline_w=1.0)
        bind_rigid(o_arm, arm, bname)
        meshes.append(o_arm)

        bm_c = bmesh.new()
        add_ellipsoid(bm_c, (side * 0.78, -0.36, 1.00), (0.10, 0.12, 0.10), subdivs=1)
        for cf in (-0.06, 0.0, 0.06):
            add_tapered_tube(
                bm_c,
                [Vector((side * 0.78 + cf, -0.40, 0.98)), Vector((side * 0.78 + cf * 1.3, -0.58, 0.88))],
                [(0.026, 0.026), (0.008, 0.008)],
                segs=5,
            )
        o_claw = make_obj_from_bm(f"Roh_Cakar_{bname}", bm_c, m_inti, smooth=False, outline_w=0.0)
        bind_rigid(o_claw, arm, bname)
        meshes.append(o_claw)

    # --- 5 KLIP ANIMASI NLA ROH PENJAGA ---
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

    def key_all(fr: int):
        for b in pb:
            b.keyframe_insert("location", frame=fr)
            b.keyframe_insert("rotation_euler", frame=fr)
            b.keyframe_insert("scale", frame=fr)

    # 1. Diam (melayang naik-turun perlahan)
    a_diam = bpy.data.actions.new("Diam")
    a_diam.use_fake_user = True
    arm.animation_data_create()
    arm.animation_data.action = a_diam
    for fr, k in [(0, 0.0), (12, 1.0), (24, 0.0), (36, -1.0), (48, 0.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Root"].location = (0, 0, 0.12 * k)
        pb["Tail"].rotation_euler = (math.radians(8.0 * k), 0, math.radians(6.0 * k))
        pb["Arm_L"].rotation_euler = (math.radians(6.0 * k), 0, math.radians(-8.0 * k))
        pb["Arm_R"].rotation_euler = (math.radians(-6.0 * k), 0, math.radians(8.0 * k))
        pb["Head"].rotation_euler = (math.radians(4.0 * k), 0, 0)
        key_all(fr)
    push_nla(arm, a_diam, 48)

    # 2. Jalan (meluncur condong ke depan)
    a_jalan = bpy.data.actions.new("Jalan")
    a_jalan.use_fake_user = True
    arm.animation_data.action = a_jalan
    for fr, k in [(0, 0.0), (8, 1.0), (16, 0.0), (24, -1.0), (32, 0.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Root"].location = (0, 0, 0.10 + 0.08 * k)
        pb["Torso"].rotation_euler = (math.radians(16.0), 0, math.radians(5.0 * k))
        pb["Tail"].rotation_euler = (math.radians(24.0 + 10.0 * k), 0, math.radians(-8.0 * k))
        pb["Arm_L"].rotation_euler = (math.radians(-18.0 + 14.0 * k), 0, math.radians(-10.0))
        pb["Arm_R"].rotation_euler = (math.radians(-18.0 - 14.0 * k), 0, math.radians(10.0))
        key_all(fr)
    push_nla(arm, a_jalan, 32)

    # 3. Ancang (TELEGRAPH KUNING — menarik badan & membuka kedua cakar lebar!)
    a_ancang = bpy.data.actions.new("Ancang")
    a_ancang.use_fake_user = True
    arm.animation_data.action = a_ancang
    for fr, k in [(0, 0.2), (8, 1.0), (16, 0.8), (24, 1.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Root"].location = (0, 0.18 * k, 0.22 * k)
        pb["Torso"].rotation_euler = (math.radians(-18.0 * k), 0, 0)
        pb["Head"].rotation_euler = (math.radians(-14.0 * k), 0, 0)
        pb["Arm_L"].rotation_euler = (math.radians(-35.0 * k), 0, math.radians(-42.0 * k))
        pb["Arm_R"].rotation_euler = (math.radians(-35.0 * k), 0, math.radians(42.0 * k))
        sc = 1.0 + 0.35 * k
        pb["Core"].scale = (sc, sc, sc)
        key_all(fr)
    push_nla(arm, a_ancang, 24)

    # 4. Terjang (CHARGING — tubuh menukik tajam ke depan, kedua cakar menyodok!)
    a_terjang = bpy.data.actions.new("Terjang")
    a_terjang.use_fake_user = True
    arm.animation_data.action = a_terjang
    for fr, k in [(0, 0.8), (6, 1.0), (12, 0.9), (18, 1.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Root"].location = (0, -0.22 * k, 0.14)
        pb["Torso"].rotation_euler = (math.radians(36.0 * k), 0, 0)
        pb["Tail"].rotation_euler = (math.radians(42.0 * k), 0, 0)
        pb["Arm_L"].rotation_euler = (math.radians(-72.0 * k), 0, math.radians(14.0))
        pb["Arm_R"].rotation_euler = (math.radians(-72.0 * k), 0, math.radians(-14.0))
        pb["Core"].scale = (1.30, 1.30, 1.30)
        key_all(fr)
    push_nla(arm, a_terjang, 18)

    # 5. Tumbang (KO — jatuh ke tanah, lengan terkulai, inti padam)
    a_tumbang = bpy.data.actions.new("Tumbang")
    a_tumbang.use_fake_user = True
    arm.animation_data.action = a_tumbang
    for fr, z_off, pitch, core_sc in [(0, 0.0, 0.0, 1.0), (6, -0.18, -22.0, 0.7), (16, -0.72, 74.0, 0.25), (24, -0.78, 82.0, 0.12)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Root"].location = (0, 0.15, z_off)
        pb["Torso"].rotation_euler = (math.radians(pitch), 0, math.radians(18.0))
        pb["Arm_L"].rotation_euler = (math.radians(24.0), 0, math.radians(-52.0))
        pb["Arm_R"].rotation_euler = (math.radians(24.0), 0, math.radians(52.0))
        pb["Core"].scale = (core_sc, core_sc, core_sc)
        key_all(fr)
    push_nla(arm, a_tumbang, 24)

    export_rigged_glb(arm, meshes, glb_path)
    print("EXPORTED_ROH_LIPYAKARA:", glb_path)


# ==============================================================================
# 2. RATNA MANGGALI (ratna_manggali_p1.glb — 8 Tulang, 2 Klip NLA)
# ==============================================================================
def build_ratna_manggali_glb(glb_path: Path):
    clear_scene()
    m_kulit = make_mat("M_Ratna_Kulit", "#DFA674")
    m_rambut = make_mat("M_Ratna_Rambut", "#2A201C")
    m_kain = make_mat("M_Ratna_Kain", "#5A2F63")
    m_kain_gelap = make_mat("M_Ratna_KainGelap", "#3B1D45")
    m_selendang = make_mat("M_Ratna_Selendang", "#E6BC5A")
    m_emas = make_mat("M_Ratna_Emas", "#F2CE6B")
    m_melati = make_mat("M_Ratna_Melati", "#F7F3E6")
    m_mata_p = make_mat("M_Mata_Putih", "#F6F1E8")
    m_mata_i = make_mat("M_Mata_Iris", "#231815")

    arm_data = bpy.data.armatures.new("RatnaManggaliArm")
    arm = bpy.data.objects.new("RatnaManggaliArm", arm_data)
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

    add_b("Root", (0, 0, 0.0), (0, 0, 0.88))
    add_b("Skirt", (0, 0, 0.88), (0, 0, 0.04), "Root")
    add_b("Torso", (0, 0, 0.88), (0, 0, 1.38), "Root")
    add_b("Head", (0, 0, 1.40), (0, 0, 1.72), "Torso")
    add_b("Arm_L", (-0.21, 0.0, 1.32), (-0.26, -0.14, 0.90), "Torso")
    add_b("Arm_R", (0.21, 0.0, 1.32), (0.26, -0.14, 0.90), "Torso")
    add_b("Selendang", (-0.23, 0.02, 1.24), (-0.29, 0.05, 0.56), "Torso")
    add_b("Sanggul", (0, 0.14, 1.56), (0, 0.28, 1.54), "Head")

    bpy.ops.object.mode_set(mode="OBJECT")
    meshes = []

    # 1. Kain panjang (wdihan) + lipatan wiron depan + kaki telanjang Jawa abad XI
    bm = bmesh.new()
    add_tapered_tube(
        bm,
        [Vector((0, 0, 0.06)), Vector((0, 0, 0.44)), Vector((0, 0, 0.86)), Vector((0, 0, 0.96))],
        [(0.24, 0.21), (0.22, 0.19), (0.19, 0.16), (0.16, 0.14)],
        segs=14,
    )
    o_kain = make_obj_from_bm("Ratna_Kain", bm, m_kain, smooth=True, outline_w=1.0)
    bind_rigid(o_kain, arm, "Skirt")
    meshes.append(o_kain)

    # Lipatan wiron & sabuk gelap
    bm = bmesh.new()
    add_box(bm, (0.0, -0.20, 0.50), (0.12, 0.05, 0.82), (-0.03, 0.0, 0.0))
    add_tapered_tube(bm, [Vector((0, 0, 0.88)), Vector((0, 0, 0.98))], [(0.195, 0.165), (0.185, 0.155)], segs=14)
    o_wiron = make_obj_from_bm("Ratna_Wiron", bm, m_kain_gelap, smooth=True, outline_w=0.8)
    bind_rigid(o_wiron, arm, "Skirt")
    meshes.append(o_wiron)

    # Ujung kaki
    bm = bmesh.new()
    for sx in (-0.08, 0.08):
        add_ellipsoid(bm, (sx, -0.05, 0.035), (0.048, 0.09, 0.035), subdivs=1)
    o_feet = make_obj_from_bm("Ratna_Kaki", bm, m_kulit, smooth=True, outline_w=0.8)
    bind_rigid(o_feet, arm, "Root")
    meshes.append(o_feet)

    # 2. Kemben & tubuh atas + bahu kulit
    bm = bmesh.new()
    add_tapered_tube(
        bm,
        [Vector((0, 0, 0.94)), Vector((0, -0.02, 1.14)), Vector((0, -0.01, 1.26))],
        [(0.165, 0.135), (0.19, 0.155), (0.18, 0.14)],
        segs=14,
    )
    o_kemben = make_obj_from_bm("Ratna_Kemben", bm, m_kain, smooth=True, outline_w=1.0)
    bind_rigid(o_kemben, arm, "Torso")
    meshes.append(o_kemben)

    bm = bmesh.new()
    add_ellipsoid(bm, (0, 0.0, 1.32), (0.205, 0.115, 0.095), subdivs=2)  # bahu
    add_tapered_tube(bm, [Vector((0, 0, 1.34)), Vector((0, 0, 1.46))], [(0.068, 0.064), (0.058, 0.056)], segs=10)  # leher
    o_bahu = make_obj_from_bm("Ratna_BahuLeher", bm, m_kulit, smooth=True, outline_w=0.9)
    bind_rigid(o_bahu, arm, "Torso")
    meshes.append(o_bahu)

    # Kalung & kelat bahu emas Jawa abad XI
    bm = bmesh.new()
    add_tapered_tube(bm, [Vector((0, -0.02, 1.34)), Vector((0, -0.03, 1.38))], [(0.115, 0.095), (0.095, 0.085)], segs=12)
    add_ellipsoid(bm, (0.0, -0.175, 0.94), (0.08, 0.03, 0.055), subdivs=1)  # gesper sabuk emas
    o_emas = make_obj_from_bm("Ratna_PerhiasanEmas", bm, m_emas, smooth=True, outline_w=0.4)
    bind_rigid(o_emas, arm, "Torso")
    meshes.append(o_emas)

    # 3. Selendang emas menyilang anggun + juntaian samping (tulang Selendang)
    bm = bmesh.new()
    add_tapered_tube(
        bm,
        [Vector((0.20, 0.02, 1.30)), Vector((0.06, -0.14, 1.20)), Vector((-0.14, -0.12, 1.06)), Vector((-0.24, 0.02, 1.22))],
        [(0.06, 0.04), (0.075, 0.035), (0.075, 0.035), (0.065, 0.04)],
        segs=8,
    )
    o_sel_atas = make_obj_from_bm("Ratna_SelendangBahu", bm, m_selendang, smooth=True, outline_w=0.8)
    bind_rigid(o_sel_atas, arm, "Torso")
    meshes.append(o_sel_atas)

    bm = bmesh.new()
    add_tapered_tube(
        bm,
        [Vector((-0.23, 0.02, 1.22)), Vector((-0.27, 0.04, 0.90)), Vector((-0.29, 0.06, 0.52))],
        [(0.07, 0.03), (0.085, 0.025), (0.095, 0.02)],
        segs=8,
    )
    o_sel_juntai = make_obj_from_bm("Ratna_SelendangJuntai", bm, m_selendang, smooth=True, outline_w=0.9)
    bind_rigid(o_sel_juntai, arm, "Selendang")
    meshes.append(o_sel_juntai)

    # 4. Lengan & telapak tangan mulus dengan sendi bahu bulat (Arm_L & Arm_R)
    for side, bname in ((-1.0, "Arm_L"), (1.0, "Arm_R")):
        bm_a = bmesh.new()
        add_ellipsoid(bm_a, (side * 0.20, 0.0, 1.31), (0.062, 0.060, 0.060), subdivs=2)
        add_tapered_tube(
            bm_a,
            [Vector((side * 0.21, 0.0, 1.30)), Vector((side * 0.24, -0.05, 1.11)), Vector((side * 0.20, -0.16, 0.94))],
            [(0.054, 0.052), (0.045, 0.045), (0.036, 0.035)],
            segs=10,
        )
        add_ellipsoid(bm_a, (side * 0.19, -0.19, 0.91), (0.042, 0.062, 0.035), subdivs=2)
        o_arm = make_obj_from_bm(f"Ratna_{bname}", bm_a, m_kulit, smooth=True, outline_w=0.9)
        bind_rigid(o_arm, arm, bname)
        meshes.append(o_arm)

    # 5. Kepala, wajah, mata, sanggul Jawa + untaian melati
    bm = bmesh.new()
    add_ellipsoid(bm, (0.0, -0.01, 1.57), (0.128, 0.135, 0.150), subdivs=2)
    add_ellipsoid(bm, (0.0, -0.135, 1.56), (0.022, 0.028, 0.026), subdivs=1)  # hidung lembut
    o_head = make_obj_from_bm("Ratna_Kepala", bm, m_kulit, smooth=True, outline_w=0.9)
    bind_rigid(o_head, arm, "Head")
    meshes.append(o_head)

    bm_mp = bmesh.new()
    bm_mi = bmesh.new()
    for sx in (-0.046, 0.046):
        add_ellipsoid(bm_mp, (sx, -0.125, 1.59), (0.022, 0.012, 0.016), subdivs=1)
        add_ellipsoid(bm_mi, (sx, -0.135, 1.59), (0.013, 0.008, 0.013), subdivs=1)
    o_mp = make_obj_from_bm("Ratna_MataPutih", bm_mp, m_mata_p, smooth=True, outline_w=0.0)
    o_mi = make_obj_from_bm("Ratna_MataIris", bm_mi, m_mata_i, smooth=True, outline_w=0.0)
    bind_rigid(o_mp, arm, "Head")
    bind_rigid(o_mi, arm, "Head")
    meshes.extend([o_mp, o_mi])

    # Rambut rapi menyisir ke belakang (garis dahi mulus tanpa gerigi)
    bm = bmesh.new()
    add_ellipsoid(bm, (0.0, 0.036, 1.615), (0.142, 0.145, 0.148), subdivs=2)
    o_hair = make_obj_from_bm("Ratna_Rambut", bm, m_rambut, smooth=True, outline_w=1.0)
    bind_rigid(o_hair, arm, "Head")
    meshes.append(o_hair)

    # Sanggul klasik + melati + tusuk konde emas
    bm = bmesh.new()
    add_ellipsoid(bm, (0.0, 0.17, 1.56), (0.115, 0.095, 0.092), subdivs=2)
    o_bun = make_obj_from_bm("Ratna_Sanggul", bm, m_rambut, smooth=True, outline_w=1.0)
    bind_rigid(o_bun, arm, "Sanggul")
    meshes.append(o_bun)

    bm = bmesh.new()
    for k in range(5):
        ang = -0.7 + k * 0.35
        add_ellipsoid(bm, (math.sin(ang) * 0.12, 0.15 + math.cos(ang) * 0.05, 1.62 - abs(ang) * 0.04), (0.028, 0.024, 0.024), subdivs=1)
    o_mel = make_obj_from_bm("Ratna_Melati", bm, m_melati, smooth=True, outline_w=0.4)
    bind_rigid(o_mel, arm, "Sanggul")
    meshes.append(o_mel)

    bm = bmesh.new()
    add_tapered_tube(bm, [Vector((-0.14, 0.16, 1.62)), Vector((0.16, 0.16, 1.56))], [(0.012, 0.012), (0.018, 0.018)], segs=6)
    o_pin = make_obj_from_bm("Ratna_TusukKonde", bm, m_emas, smooth=True, outline_w=0.3)
    bind_rigid(o_pin, arm, "Sanggul")
    meshes.append(o_pin)

    # --- 2 KLIP ANIMASI NLA RATNA MANGGALI ---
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

    # 1. Diam (napas anggun, sedikit menengok, selendang berayun pelan)
    a_diam = bpy.data.actions.new("Diam")
    a_diam.use_fake_user = True
    arm.animation_data_create()
    arm.animation_data.action = a_diam
    for fr, k in [(0, 0.0), (16, 1.0), (32, 0.0), (48, -1.0), (64, 0.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Torso"].rotation_euler = (math.radians(2.0 * k), 0, 0)
        pb["Head"].rotation_euler = (math.radians(-2.0 * k), 0, math.radians(6.0 * k))
        pb["Selendang"].rotation_euler = (math.radians(4.0 * k), math.radians(5.0 * k), 0)
        pb["Arm_L"].rotation_euler = (math.radians(-8.0 - 3.0 * k), 0, math.radians(6.0))
        pb["Arm_R"].rotation_euler = (math.radians(-8.0 - 3.0 * k), 0, math.radians(-6.0))
        key_all(fr)
    push_nla(arm, a_diam, 64)

    # 2. Sapa (gestur sembah ramah menyambut Tabib Wira & Mpu Bahula)
    a_sapa = bpy.data.actions.new("Sapa")
    a_sapa.use_fake_user = True
    arm.animation_data.action = a_sapa
    for fr, k in [(0, 0.0), (12, 1.0), (24, 1.0), (36, 0.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Torso"].rotation_euler = (math.radians(8.0 * k), 0, 0)
        pb["Head"].rotation_euler = (math.radians(10.0 * k), 0, 0)
        pb["Arm_L"].rotation_euler = (math.radians(-48.0 * k), 0, math.radians(26.0 * k))
        pb["Arm_R"].rotation_euler = (math.radians(-48.0 * k), 0, math.radians(-26.0 * k))
        pb["Selendang"].rotation_euler = (math.radians(8.0 * k), 0, 0)
        key_all(fr)
    push_nla(arm, a_sapa, 36)

    export_rigged_glb(arm, meshes, glb_path)
    print("EXPORTED_RATNA_MANGGALI:", glb_path)


# ==============================================================================
# 3. PRATINJAU EEVEE SUDUT MIRING 38°
# ==============================================================================
def render_preview(roh_glb: Path, ratna_glb: Path, out_png: Path):
    clear_scene()
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_EEVEE"
    sc.render.resolution_x = 1280
    sc.render.resolution_y = 640
    sc.render.filepath = str(out_png)

    bpy.ops.mesh.primitive_plane_add(size=18.0, location=(0, 0, 0))
    fl = bpy.context.active_object
    fl.data.materials.append(make_mat("M_LantaiSenja", "#4B4358"))

    bpy.ops.import_scene.gltf(filepath=str(roh_glb))
    for o in bpy.context.selected_objects:
        if o.parent is None:
            o.location = (-1.45, 0.0, 0.0)
            o.rotation_euler = (0, 0, math.radians(18.0))

    bpy.ops.import_scene.gltf(filepath=str(ratna_glb))
    for o in bpy.context.selected_objects:
        if o.parent is None:
            o.location = (1.45, 0.0, 0.0)
            o.rotation_euler = (0, 0, math.radians(-18.0))

    bpy.ops.object.light_add(type="SUN", location=(-4, -4, 7))
    sun = bpy.context.active_object
    sun.data.energy = 3.2
    sun.rotation_euler = (math.radians(48), math.radians(-16), math.radians(-38))

    bpy.ops.object.camera_add(location=(4.6, -6.8, 5.6))
    cam = bpy.context.active_object
    sc.camera = cam
    direction = Vector((0.0, 0.0, 1.35)) - cam.location
    cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    cam.data.lens = 50.0

    bpy.ops.render.render(write_still=True)
    print("SAVED_STAGE3_CHAR_PREVIEW:", out_png)


def main():
    p_roh = OUT_MUSUH / "roh_lipyakara_p1.glb"
    p_ratna = OUT_KAR / "ratna_manggali_p1.glb"
    build_roh_lipyakara_glb(p_roh)
    build_ratna_manggali_glb(p_ratna)
    render_preview(p_roh, p_ratna, PREV_DIR / "20a_pratinjau_tokoh_stage3_blender.png")


if __name__ == "__main__":
    main()
