"""
12_bangun_4_warga_p1.py
Membangun 4 model 3D warga sakit Jawa abad XI (Kahuripan) utuh beranimasi dari
Blender Studio CC0 Human Base Meshes (`GEO-body_male_stylized` & `GEO-body_female_stylized`),
masing-masing memiliki 2 klip NLA (`Sakit` & `Sembuh`) + iris mata 2-material + masker tinta `COLOR_0`:
  1. `assets/stage1_3d/karakter/warga_kartono.glb` (Pak Kartono — pria paruh baya, uban, pegang perut saat sakit)
  2. `assets/stage1_3d/karakter/warga_sari.glb` (Mbok Sari — wanita dewasa, kemben & kain plum, pegang dada saat sakit)
  3. `assets/stage1_3d/karakter/warga_warni.glb` (Nyi Warni — wanita paruh baya, uban, kemben & kain lumut, menggigil memeluk bahu saat sakit)
  4. `assets/stage1_3d/karakter/warga_jaka.glb` (Kang Jaka — pemuda pekerja desa, wdihan kelabu + selendang bahu, pegang dahi saat sakit)

Husada Girah · 13 Desember 2026
"""

import math
from pathlib import Path
import bpy
import bmesh
from mathutils import Vector, Matrix, Euler
from mathutils.bvhtree import BVHTree

ROOT = Path(r"c:\Calon Arang\tools\wira_blender_uji")
BUNDLE_PATH = ROOT / "base_meshes" / "human_base_meshes_bundle.blend"
PREVIEW_DIR = ROOT / "pratinjau_karakter"
PREVIEW_DIR.mkdir(parents=True, exist_ok=True)
CHAR_DIR = Path(r"c:\Calon Arang\assets\stage1_3d\karakter")
CHAR_DIR.mkdir(parents=True, exist_ok=True)

VILLAGERS = [
    {
        "id": "kartono",
        "gender": "male",
        "z_stretch": 1.01,
        "head_scale": 0.92,
        "width_scale": 1.02,
        "skin_hex": "#D29B6C",
        "hair_hex": "#7D766E",   # beruban hangat
        "cloth_hex": "#6E523D",  # wdihan cokelat tanah
        "sash_hex": "#C8B899",   # sabuk krem
        "sick_anim": "stomach",  # demam & mual perut
    },
    {
        "id": "sari",
        "gender": "female",
        "z_stretch": 1.03,
        "head_scale": 0.92,
        "width_scale": 1.00,
        "skin_hex": "#DBA476",
        "hair_hex": "#2B201C",   # rambut gelap sanggul rendah
        "cloth_hex": "#764B5B",  # kemben & kain panjang plum teduh
        "sash_hex": "#C4AA8E",   # ikat pinggang tenun pucat
        "sick_anim": "chest",    # batuk kabut & luka ruam
    },
    {
        "id": "warni",
        "gender": "female",
        "z_stretch": 1.00,
        "head_scale": 0.93,
        "width_scale": 1.02,
        "skin_hex": "#CCA07A",
        "hair_hex": "#8F8980",   # uban perak hangat
        "cloth_hex": "#4B6554",  # kemben & kain panjang hijau lumut
        "sash_hex": "#CFC3AC",
        "sick_anim": "shiver",   # menggigil beku & bengkak sendi
    },
    {
        "id": "jaka",
        "gender": "male",
        "z_stretch": 1.05,
        "head_scale": 0.91,
        "width_scale": 1.04,
        "skin_hex": "#D79A66",
        "hair_hex": "#2F241E",
        "cloth_hex": "#494F64",  # wdihan kelabu-nila tua
        "sash_hex": "#7B573D",   # sabuk cokelat pekerja
        "sick_anim": "headache", # demam panas, racun darah, igau resah
    },
]


def srgb_to_linear(hex_str: str):
    h = hex_str.lstrip("#")
    r, g, b = [int(h[i : i + 2], 16) / 255.0 for i in (0, 2, 4)]
    def conv(c):
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    return (conv(r), conv(g), conv(b), 1.0)


def make_principled_mat(name: str, hex_str: str):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    bsdf.inputs["Base Color"].default_value = srgb_to_linear(hex_str)
    bsdf.inputs["Roughness"].default_value = 0.92
    if "Specular IOR Level" in bsdf.inputs:
        bsdf.inputs["Specular IOR Level"].default_value = 0.04
    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    return mat


def set_smooth(obj):
    for p in obj.data.polygons:
        p.use_smooth = True


def assign_two_tone_eye(eye_obj, mat_white, mat_iris):
    eye_obj.data.materials.clear()
    eye_obj.data.materials.append(mat_white)
    eye_obj.data.materials.append(mat_iris)
    verts = eye_obj.data.vertices
    center = sum((v.co for v in verts), Vector((0, 0, 0))) / len(verts)
    for poly in eye_obj.data.polygons:
        pc = sum((verts[vi].co for vi in poly.vertices), Vector((0, 0, 0))) / len(poly.vertices)
        poly.material_index = 1 if (pc - center).normalized().y < -0.78 else 0


def bind_rigid(obj, arm, bone_name: str):
    vg = obj.vertex_groups.new(name=bone_name)
    vg.add([v.index for v in obj.data.vertices], 1.0, "REPLACE")
    mod = obj.modifiers.new("Armature", "ARMATURE")
    mod.object = arm
    bpy.context.view_layer.objects.active = obj
    while obj.modifiers[0].name != mod.name:
        bpy.ops.object.modifier_move_up(modifier=mod.name)
    obj.parent = arm


def aim_bone_world(arm, bone_name: str, tgt_dir: Vector):
    bpy.context.view_layer.update()
    pb = arm.pose.bones[bone_name]
    cur_dir = (arm.matrix_world.to_3x3() @ pb.matrix.to_3x3() @ Vector((0, 1, 0))).normalized()
    tgt = tgt_dir.normalized()
    q_delta = cur_dir.rotation_difference(tgt)
    parent_rot = (arm.matrix_world.to_3x3() @ pb.parent.matrix.to_3x3()).to_quaternion() if pb.parent else arm.matrix_world.to_quaternion()
    rest_local = pb.bone.matrix_local.to_3x3().to_quaternion()
    if pb.parent:
        rest_local = (pb.parent.bone.matrix_local.to_3x3().inverted() @ pb.bone.matrix_local.to_3x3()).to_quaternion()
    cur_world = (arm.matrix_world.to_3x3() @ pb.matrix.to_3x3()).to_quaternion()
    pb.rotation_mode = "QUATERNION"
    pb.rotation_quaternion = (parent_rot @ rest_local).inverted() @ (q_delta @ cur_world)
    bpy.context.view_layer.update()


def build_one_villager(cfg: dict):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.render.fps = 24
    vid = cfg["id"]
    is_female = (cfg["gender"] == "female")
    base_name = "GEO-body_female_stylized" if is_female else "GEO-body_male_stylized"
    names = [base_name, base_name + ".eye.L", base_name + ".eye.R"]

    with bpy.data.libraries.load(str(BUNDLE_PATH), link=False) as (df, dt):
        dt.objects = [n for n in names if n in df.objects]
    objs = {}
    for o in dt.objects:
        bpy.context.collection.objects.link(o)
        if o.animation_data:
            o.animation_data_clear()
        o.modifiers.clear()
        objs[o.name] = o

    body = objs[base_name]
    eye_l = objs[base_name + ".eye.L"]
    eye_r = objs[base_name + ".eye.R"]

    bpy.context.view_layer.update()
    wmats = {o.name: o.matrix_world.copy() for o in (body, eye_l, eye_r)}
    for o in (body, eye_l, eye_r):
        o.parent = None
        o.matrix_world = wmats[o.name]

    pts0 = [wmats[body.name] @ v.co for v in body.data.vertices]
    cx = 0.5 * (min(p.x for p in pts0) + max(p.x for p in pts0))
    z0 = min(p.z for p in pts0)
    shift = Vector((-cx, 0.0, -z0))
    for o in (body, eye_l, eye_r):
        mw = wmats[o.name]
        for v in o.data.vertices:
            v.co = (mw @ v.co) + shift
        o.matrix_world = Matrix.Identity(4)
        o.data.update()

    # Tentukan tinggi leher asli dinamis berdasarkan tinggi mesh pria vs wanita
    raw_h = max(v.co.z for v in body.data.vertices)
    neck_raw = raw_h * 0.818
    zs = cfg["z_stretch"]
    hs = cfg["head_scale"]
    ws = cfg["width_scale"]
    hp_old = Vector((0.0, -0.02, neck_raw + 0.02))
    hp_new = Vector((0.0, -0.02, (neck_raw + 0.02) * zs))

    for v in body.data.vertices:
        p = v.co.copy()
        if p.z <= neck_raw:
            p.z *= zs
            if raw_h * 0.28 < v.co.z < neck_raw:
                p.x *= ws
                p.y *= ws
            v.co = p
        else:
            t = min(1.0, (p.z - neck_raw) / 0.08)
            s = 1.0 + (hs - 1.0) * (t * t * (3.0 - 2.0 * t))
            v.co = hp_new + (p - hp_old) * s
    body.data.update()
    for eo in (eye_l, eye_r):
        for v in eo.data.vertices:
            v.co = hp_new + (v.co - hp_old) * hs
        eo.data.update()

    all_pts = [v.co for v in body.data.vertices]
    z_crown = max(p.z for p in all_pts)
    z_neck = neck_raw * zs
    chin_pts = [p.z for p in all_pts if p.z > z_neck - 0.03 and p.y < -0.055 and abs(p.x) < 0.045]
    z_chin = min(chin_pts) if chin_pts else z_neck + 0.02
    z_mid = 0.5 * (z_chin + z_crown)
    h_tot = z_crown

    # Material khusus per warga (dengan prefiks V_ agar shader Godot otomatis mengenalinya!)
    m_skin = make_principled_mat(f"V_{vid}_Kulit", cfg["skin_hex"])
    m_hair = make_principled_mat(f"V_{vid}_Rambut", cfg["hair_hex"])
    m_cloth = make_principled_mat(f"V_{vid}_Kain", cfg["cloth_hex"])
    m_sash = make_principled_mat(f"V_{vid}_Sabuk", cfg["sash_hex"])
    m_ew = make_principled_mat("M_Mata_Putih", "#F6F1E8")
    m_ei = make_principled_mat("M_Mata_Iris", "#231815")

    body.data.materials.clear()
    body.data.materials.append(m_skin)
    assign_two_tone_eye(eye_l, m_ew, m_ei)
    assign_two_tone_eye(eye_r, m_ew, m_ei)
    body.name = f"Warga_{vid}_Tubuh"
    eye_l.name = f"Warga_{vid}_Mata_L"
    eye_r.name = f"Warga_{vid}_Mata_R"
    set_smooth(body)
    set_smooth(eye_l)
    set_smooth(eye_r)

    # Masker garis tinta pada wajah & jari
    vg = body.vertex_groups.new(name="Outline_Mask")
    for v in body.data.vertices:
        p = v.co
        w = 1.0
        if (z_chin - 0.01) < p.z < (z_crown - 0.04) and p.y < -0.055 and abs(p.x) < 0.085:
            w = 0.0
        elif p.z < 0.075 and p.y < -0.04:
            w = 0.45
        elif abs(p.x) > 0.34 and p.z < h_tot * 0.56:
            w = 0.55
        vg.add([v.index], w, "REPLACE")

    # Rambut & sanggul/gelung Jawa
    head_pts = [p for p in all_pts if p.z > z_chin]
    y_back = max(p.y for p in head_pts)
    y_front = min(p.y for p in head_pts)
    x_max = max(abs(p.x) for p in head_pts if p.z > z_mid)
    bvh = BVHTree.FromObject(body, bpy.context.evaluated_depsgraph_get())

    bpy.ops.mesh.primitive_uv_sphere_add(segments=26, ring_count=16, radius=1.0)
    hair = bpy.context.active_object
    hair.name = f"Warga_{vid}_Rambut"
    hc = Vector((0.0, 0.010, z_mid + 0.030))
    rx_c = x_max + 0.003
    ry_c = (y_back - y_front) * 0.50 + 0.006
    rz_c = (z_crown - z_mid) * 0.88
    for v in hair.data.vertices:
        sx, sy, sz = v.co.x, v.co.y, v.co.z
        px, py, pz = sx * rx_c, hc.y + sy * ry_c, hc.z + sz * rz_c * (0.93 if sz > 0.45 else 1.0)
        if sy < -0.04:
            ft = min(1.0, (-sy - 0.04) / 0.86)
            hl = (z_mid + 0.068) - 0.040 * (sx * sx)
            if pz < hl:
                pz = hl + (pz - hl) * 0.12
                py = py + 0.025 * ft
        if abs(sx) > 0.56 and -0.25 < sy < 0.28 and pz < (z_mid + 0.022):
            pz = (z_mid + 0.022) + (pz - (z_mid + 0.022)) * 0.14
        if sy > 0.18 and sz < 0.0:
            pz = max(z_chin + 0.026, pz - 0.012 * sy)
        pt = Vector((px, py, pz))
        if pt.z > z_mid + 0.05 or pt.y > 0.02:
            loc, _, _, _ = bvh.find_nearest(pt)
            if loc is not None:
                rc = Vector((0.0, -0.005, z_mid + 0.01))
                if (pt - rc).length < (loc - rc).length + 0.010:
                    pt = loc + (loc - rc).normalized() * 0.013
        v.co = pt
    hair.data.update()
    hair.data.materials.append(m_hair)
    set_smooth(hair)

    # Sanggul (wanita lebih besar) atau gelung belakang (pria lebih ringkas)
    bun_r = 0.068 if is_female else 0.046
    bpy.ops.mesh.primitive_uv_sphere_add(segments=18, ring_count=12, radius=bun_r, location=(0.0, y_back + bun_r * 0.65, z_chin + 0.068))
    bun = bpy.context.active_object
    bun.name = f"Warga_{vid}_Sanggul"
    bun.scale = (1.18 if is_female else 1.04, 0.88, 0.94)
    bpy.ops.object.transform_apply(scale=True)
    bun.data.materials.append(m_hair)
    set_smooth(bun)

    head_objs = [eye_l, eye_r, hair, bun]

    # Busana Jawa abad XI:
    # - Wanita: kemben menutup dada hingga mata kaki/betis bawah (kain panjang sebetis + ikat pinggang)
    # - Pria: wdihan selutut + sabuk pinggang
    cloth_objs = []
    if is_female:
        z_fracs = [0.16, 0.28, 0.40, 0.52, 0.62, 0.70, 0.755]  # dari betis bawah hingga atas dada (kemben!)
    else:
        z_fracs = [0.27, 0.34, 0.42, 0.49, 0.555]  # selutut hingga pinggang (wdihan!)
    z_levels = [f * h_tot for f in z_fracs]
    n_seg = 32
    bm = bmesh.new()
    rings = []
    for zi, z in enumerate(z_levels):
        band = [p for p in all_pts if abs(p.z - z) < 0.06 and abs(p.x) < 0.23]
        if not band:
            band = [Vector((0.14, 0.0, z)), Vector((-0.14, 0.0, z))]
        rx = max(abs(p.x) for p in band) + 0.020
        y_min = min(p.y for p in band) - 0.020
        y_max = max(p.y for p in band) + 0.020
        yc, ry = 0.5 * (y_min + y_max), 0.5 * (y_max - y_min)
        if zi == 0:
            rx += 0.018
            ry += 0.016
        rings.append([bm.verts.new((rx * math.cos(2 * math.pi * i / n_seg), yc + ry * math.sin(2 * math.pi * i / n_seg), z)) for i in range(n_seg)])
    for zi in range(len(rings) - 1):
        for si in range(n_seg):
            sn = (si + 1) % n_seg
            bm.faces.new((rings[zi][si], rings[zi][sn], rings[zi + 1][sn], rings[zi + 1][si]))
    mc = bpy.data.meshes.new(f"Warga_{vid}_Kain_Mesh")
    bm.to_mesh(mc)
    bm.free()
    cloth = bpy.data.objects.new(f"Warga_{vid}_Kain", mc)
    bpy.context.collection.objects.link(cloth)
    cloth.data.materials.append(m_cloth)
    sol = cloth.modifiers.new("Tebal", "SOLIDIFY")
    sol.thickness = 0.011
    sol.offset = 0.25
    set_smooth(cloth)
    cloth_objs.append(cloth)

    # Sabuk / ikat pinggang
    bm_s = bmesh.new()
    s_rings = []
    for zf, add_r in [(0.525, 0.008), (0.555, 0.014), (0.585, 0.008)]:
        z_s = zf * h_tot
        band = [p for p in all_pts if abs(p.z - z_s) < 0.05 and abs(p.x) < 0.23]
        rx = max(abs(p.x) for p in band) + 0.024 + add_r
        y_min = min(p.y for p in band) - 0.024 - add_r
        y_max = max(p.y for p in band) + 0.024 + add_r
        yc, ry = 0.5 * (y_min + y_max), 0.5 * (y_max - y_min)
        s_rings.append([bm_s.verts.new((rx * math.cos(2 * math.pi * i / n_seg), yc + ry * math.sin(2 * math.pi * i / n_seg), z_s)) for i in range(n_seg)])
    for zi in range(len(s_rings) - 1):
        for si in range(n_seg):
            sn = (si + 1) % n_seg
            bm_s.faces.new((s_rings[zi][si], s_rings[zi][sn], s_rings[zi + 1][sn], s_rings[zi + 1][si]))
    ms = bpy.data.meshes.new(f"Warga_{vid}_Sabuk_Mesh")
    bm_s.to_mesh(ms)
    bm_s.free()
    sash = bpy.data.objects.new(f"Warga_{vid}_Sabuk", ms)
    bpy.context.collection.objects.link(sash)
    sash.data.materials.append(m_sash)
    sol_s = sash.modifiers.new("Tebal", "SOLIDIFY")
    sol_s.thickness = 0.010
    set_smooth(sash)
    cloth_objs.append(sash)

    # Armature sederhana proporsional terhadap tinggi badan warga
    arm_d = bpy.data.armatures.new(f"Warga_{vid}_RigData")
    arm = bpy.data.objects.new(f"Warga_{vid}_Rig", arm_d)
    bpy.context.collection.objects.link(arm)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="EDIT")
    eb = arm_d.edit_bones

    def ab(name, h, t, parent=None, conn=False, deform=True):
        b = eb.new(name)
        b.head = Vector(h)
        b.tail = Vector(t)
        b.use_deform = deform
        if parent:
            b.parent = eb[parent]
            b.use_connect = conn
        return b

    ab("Root", (0, 0, 0), (0, 0, 0.20), deform=False)
    ab("Pelvis", (0, 0, 0.46 * h_tot), (0, 0, 0.55 * h_tot), parent="Root")
    ab("Spine", (0, 0, 0.55 * h_tot), (0, 0, 0.66 * h_tot), parent="Pelvis", conn=True)
    ab("Chest", (0, 0, 0.66 * h_tot), (0, 0, 0.78 * h_tot), parent="Spine", conn=True)
    ab("Neck", (0, -0.01, 0.78 * h_tot), (0, -0.02, z_neck + 0.01), parent="Chest", conn=True)
    ab("Head", (0, -0.02, z_neck + 0.01), (0, -0.02, z_crown), parent="Neck", conn=True)

    sh_x = 0.145 if is_female else 0.175
    el_x = 0.255 if is_female else 0.305
    wr_x = 0.335 if is_female else 0.395
    for side, s in (("L", 1.0), ("R", -1.0)):
        ab(f"Shoulder.{side}", (s * 0.035, 0, 0.75 * h_tot), (s * sh_x, 0, 0.74 * h_tot), parent="Chest")
        ab(f"UpperArm.{side}", (s * sh_x, 0, 0.74 * h_tot), (s * el_x, 0.01, 0.62 * h_tot), parent=f"Shoulder.{side}", conn=True)
        ab(f"Forearm.{side}", (s * el_x, 0.01, 0.62 * h_tot), (s * wr_x, -0.02, 0.50 * h_tot), parent=f"UpperArm.{side}", conn=True)
        ab(f"Thigh.{side}", (s * 0.088, 0, 0.46 * h_tot), (s * 0.082, -0.01, 0.26 * h_tot), parent="Pelvis")
        ab(f"Shin.{side}", (s * 0.082, -0.01, 0.26 * h_tot), (s * 0.088, 0.005, 0.05 * h_tot), parent=f"Thigh.{side}", conn=True)

    bpy.ops.object.mode_set(mode="OBJECT")

    bpy.ops.object.select_all(action="DESELECT")
    body.select_set(True)
    arm.select_set(True)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.parent_set(type="ARMATURE_AUTO")

    for co in cloth_objs:
        bpy.ops.object.select_all(action="DESELECT")
        co.select_set(True)
        arm.select_set(True)
        bpy.context.view_layer.objects.active = arm
        bpy.ops.object.parent_set(type="ARMATURE_NAME")
        dt = co.modifiers.new("CopyW", "DATA_TRANSFER")
        dt.object = body
        dt.use_vert_data = True
        dt.data_types_verts = {"VGROUP_WEIGHTS"}
        dt.vert_mapping = "POLYINTERP_NEAREST"
        bpy.context.view_layer.objects.active = co
        bpy.ops.object.modifier_apply(modifier=dt.name)
        # Apply Tebal solidify sambil Armature dimatikan sementara
        am = [m for m in co.modifiers if m.type == "ARMATURE"][0]
        am.show_viewport = False
        for m in list(co.modifiers):
            if m.type != "ARMATURE":
                bpy.ops.object.modifier_apply(modifier=m.name)
        am.show_viewport = True

    for ho in head_objs:
        bind_rigid(ho, arm, "Head")

    # 2 Klip NLA: `Sakit` (0..40) dan `Sembuh` (0..40)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="POSE")
    pb = arm.pose.bones
    for b in pb:
        b.rotation_mode = "QUATERNION"
    arm.animation_data_create()

    def reset_p():
        for b in pb:
            b.location = (0, 0, 0)
            b.rotation_quaternion = (1, 0, 0, 0)
        bpy.context.view_layer.update()

    def key_all(fr):
        for b in pb:
            b.keyframe_insert("location", frame=fr)
            b.keyframe_insert("rotation_quaternion", frame=fr)

    def push_nla(a, end_f):
        tr = arm.animation_data.nla_tracks.new()
        tr.name = a.name
        st = tr.strips.new(a.name, 0, a)
        st.frame_start = 0
        st.frame_end = end_f
        arm.animation_data.action = None

    # --- KLIP `Sakit` sesuai gejala masing-masing warga! ---
    a_sakit = bpy.data.actions.new(name="Sakit")
    a_sakit.use_fake_user = True
    arm.animation_data.action = a_sakit
    mode = cfg["sick_anim"]
    for fr, ph in [(0, 0.0), (10, 0.5), (20, 1.0), (30, 0.5), (40, 0.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        shiver_x = (0.04 if fr in (10, 30) else -0.04) if mode == "shiver" else 0.0
        pb["Pelvis"].location = (0, 0, -0.045 - 0.015 * ph)
        aim_bone_world(arm, "Spine", Vector((shiver_x, -0.26 - 0.05 * ph, 0.95)))
        aim_bone_world(arm, "Chest", Vector((shiver_x, -0.32 - 0.06 * ph, 0.93)))
        aim_bone_world(arm, "Head", Vector((shiver_x * 1.2, -0.28 - 0.06 * ph, 0.95)))
        if mode == "stomach":
            aim_bone_world(arm, "UpperArm.R", Vector((-0.26, -0.32, -0.90)))
            aim_bone_world(arm, "Forearm.R", Vector((0.68, -0.58, -0.42)))
            aim_bone_world(arm, "UpperArm.L", Vector((0.28, -0.24, -0.92)))
            aim_bone_world(arm, "Forearm.L", Vector((-0.52, -0.62, -0.56)))
        elif mode == "chest":
            aim_bone_world(arm, "UpperArm.R", Vector((-0.30, -0.42, -0.85)))
            aim_bone_world(arm, "Forearm.R", Vector((0.72, -0.45, 0.50)))
            aim_bone_world(arm, "UpperArm.L", Vector((0.28, -0.18, -0.94)))
            aim_bone_world(arm, "Forearm.L", Vector((0.12, -0.36, -0.92)))
        elif mode == "shiver":
            aim_bone_world(arm, "UpperArm.R", Vector((-0.24, -0.46, -0.85)))
            aim_bone_world(arm, "Forearm.R", Vector((0.78, -0.32, 0.52)))
            aim_bone_world(arm, "UpperArm.L", Vector((0.24, -0.46, -0.85)))
            aim_bone_world(arm, "Forearm.L", Vector((-0.78, -0.32, 0.52)))
        else:  # headache / igau resah
            aim_bone_world(arm, "UpperArm.R", Vector((-0.44, -0.68, 0.56)))
            aim_bone_world(arm, "Forearm.R", Vector((0.65, -0.25, 0.70)))
            aim_bone_world(arm, "UpperArm.L", Vector((0.36, -0.18, -0.91)))
            aim_bone_world(arm, "Forearm.L", Vector((0.16, -0.40, -0.90)))
        aim_bone_world(arm, "Thigh.R", Vector((-0.07, -0.18, -0.98)))
        aim_bone_world(arm, "Shin.R", Vector((-0.04, 0.16, -0.98)))
        aim_bone_world(arm, "Thigh.L", Vector((0.08, -0.12, -0.98)))
        aim_bone_world(arm, "Shin.L", Vector((0.05, 0.14, -0.98)))
        key_all(fr)
    push_nla(a_sakit, 40)

    # --- KLIP `Sembuh` (tegak sehat, lega & ramah!) ---
    a_sembuh = bpy.data.actions.new(name="Sembuh")
    a_sembuh.use_fake_user = True
    arm.animation_data.action = a_sembuh
    for fr, br in [(0, 0.0), (20, 1.0), (40, 0.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Pelvis"].location = (0, 0, 0.008 * br)
        aim_bone_world(arm, "Spine", Vector((0, -0.02, 0.999)))
        aim_bone_world(arm, "Chest", Vector((0, -0.01, 0.999)))
        aim_bone_world(arm, "Head", Vector((0, 0.02 * br, 0.999)))
        aim_bone_world(arm, "UpperArm.R", Vector((-0.30, -0.06, -0.95)))
        aim_bone_world(arm, "Forearm.R", Vector((-0.18, -0.22, -0.96)))
        aim_bone_world(arm, "UpperArm.L", Vector((0.30, -0.06, -0.95)))
        aim_bone_world(arm, "Forearm.L", Vector((0.18, -0.22, -0.96)))
        aim_bone_world(arm, "Thigh.R", Vector((-0.05, -0.03, -0.998)))
        aim_bone_world(arm, "Shin.R", Vector((-0.03, 0.02, -0.999)))
        aim_bone_world(arm, "Thigh.L", Vector((0.05, 0.03, -0.998)))
        aim_bone_world(arm, "Shin.L", Vector((0.03, 0.03, -0.999)))
        key_all(fr)
    push_nla(a_sembuh, 40)

    bpy.ops.object.mode_set(mode="OBJECT")
    bpy.context.scene.frame_set(0)

    # Bakar Outline_Mask ke COLOR_0 pada semua mesh
    all_meshes = [body] + head_objs + cloth_objs
    for obj in all_meshes:
        mesh = obj.data
        while len(mesh.color_attributes) > 0:
            mesh.color_attributes.remove(mesh.color_attributes[0])
        ca = mesh.color_attributes.new(name="Color", type="BYTE_COLOR", domain="POINT")
        vgo = obj.vertex_groups.get("Outline_Mask")
        for v in mesh.vertices:
            w = 1.0
            if vgo is not None:
                try:
                    w = vgo.weight(v.index)
                except RuntimeError:
                    w = 1.0
            if "Mata" in obj.name:
                w = 0.0
            ca.data[v.index].color = (w, w, w, 1.0)
        mesh.color_attributes.active_color = ca
        mesh.color_attributes.render_color_index = 0
        mesh.update()

    # Ekspor GLB ke Godot!
    bpy.ops.object.select_all(action="DESELECT")
    arm.select_set(True)
    for o in all_meshes:
        o.select_set(True)
    bpy.context.view_layer.objects.active = arm

    out_glb = CHAR_DIR / f"warga_{vid}.glb"
    bpy.ops.export_scene.gltf(
        filepath=str(out_glb),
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
    print(f"EXPORTED_VILLAGER: {out_glb} ({out_glb.stat().st_size} bytes, h={h_tot:.2f}m)")


def main():
    for cfg in VILLAGERS:
        build_one_villager(cfg)
    print("ALL_4_VILLAGERS_DONE")


if __name__ == "__main__":
    main()
