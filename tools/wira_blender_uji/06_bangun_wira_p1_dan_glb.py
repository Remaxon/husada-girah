"""
06_bangun_wira_p1_dan_glb.py
Membangun model induk editable `wira_ravenswatch_p1.blend` (Opsi P1 · ~6,4 kepala dewasa
berisi wajar ala Ravenswatch · Alternatif 1 · polesan rambut & Pose_Periksa) + 4 klip animasi
NLA (`Diam`, `Jalan`, `Sprint`, `Periksa`), lalu mengekspor:
  1. `tools/wira_blender_uji/wira_ravenswatch_p1.blend` (master EEVEE toon)
  2. `assets/uji_kamera_miring/wira_p1.glb` (khusus Godot 4.7 GL Compatibility, Principled + Color mask + 4 klip NLA)
  3. Pratinjau cepat turnaround & 3 pose di `tools/wira_blender_uji/pratinjau_p1/`

Husada Girah · 13 Desember 2026
"""

import math
from pathlib import Path
import bpy
import bmesh
from mathutils import Vector, Matrix, Euler, Quaternion
from mathutils.bvhtree import BVHTree

ROOT = Path(r"c:\Calon Arang\tools\wira_blender_uji")
BUNDLE_PATH = ROOT / "base_meshes" / "human_base_meshes_bundle.blend"
OUT_BLEND = ROOT / "wira_ravenswatch_p1.blend"
PREVIEW_DIR = ROOT / "pratinjau_p1"
PREVIEW_DIR.mkdir(parents=True, exist_ok=True)

GODOT_ASSET_DIR = Path(r"c:\Calon Arang\assets\uji_kamera_miring")
GODOT_ASSET_DIR.mkdir(parents=True, exist_ok=True)
OUT_GLB = GODOT_ASSET_DIR / "wira_p1.glb"

PALETTE = {
    "M_Kulit_Wira": ("#E1A46B", "#B37042", 0.34),
    "M_Rambut_Wira": ("#362821", "#201713", 0.45),
    "M_Selempang_Kain": ("#F0E6D2", "#C4B59B", 0.44),
    "M_Wdihan_Indigo": ("#454E65", "#293042", 0.44),
    "M_Sabuk_Indigo": ("#363E52", "#202636", 0.44),
    "M_Wadah_Bambu": ("#BA8448", "#835527", 0.44),
    "M_Mata_Putih": ("#F6F1E8", "#D9D0C2", 0.30),
    "M_Mata_Iris": ("#231815", "#1A110E", 0.50),
}


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.film_transparent = True
    scene.render.fps = 24
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "None"
    scene.view_settings.exposure = 0.0
    if hasattr(scene.eevee, "taa_render_samples"):
        scene.eevee.taa_render_samples = 16


def srgb_to_linear(hex_str: str):
    h = hex_str.lstrip("#")
    r, g, b = [int(h[i : i + 2], 16) / 255.0 for i in (0, 2, 4)]
    def conv(c):
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    return (conv(r), conv(g), conv(b), 1.0)


def make_toon_material(name: str, lit_hex: str, shadow_hex: str, threshold: float = 0.38):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    diff = nt.nodes.new("ShaderNodeBsdfDiffuse")
    diff.inputs["Color"].default_value = (1.0, 1.0, 1.0, 1.0)
    s2rgb = nt.nodes.new("ShaderNodeShaderToRGB")
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.interpolation = "CONSTANT"
    ramp.color_ramp.elements[0].position = 0.0
    ramp.color_ramp.elements[0].color = srgb_to_linear(shadow_hex)
    ramp.color_ramp.elements[1].position = threshold
    ramp.color_ramp.elements[1].color = srgb_to_linear(lit_hex)
    emis = nt.nodes.new("ShaderNodeEmission")
    emis.inputs["Strength"].default_value = 1.0
    nt.links.new(diff.outputs["BSDF"], s2rgb.inputs["Shader"])
    nt.links.new(s2rgb.outputs["Color"], ramp.inputs["Fac"])
    nt.links.new(ramp.outputs["Color"], emis.inputs["Color"])
    nt.links.new(emis.outputs["Emission"], out.inputs["Surface"])
    return mat


def make_flat_material(name: str, hex_str: str, backface_cull: bool = False):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    mat.use_backface_culling = backface_cull
    if hasattr(mat, "shadow_method"):
        mat.shadow_method = "NONE"
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    emis = nt.nodes.new("ShaderNodeEmission")
    emis.inputs["Color"].default_value = srgb_to_linear(hex_str)
    emis.inputs["Strength"].default_value = 1.0
    nt.links.new(emis.outputs["Emission"], out.inputs["Surface"])
    return mat


def convert_materials_to_principled_for_gltf():
    """Ganti shader toon EEVEE menjadi Principled BSDF bersih agar warna & nama material diekspor 100% ke Godot GLB."""
    for name, (lit_hex, _sh_hex, _thr) in PALETTE.items():
        mat = bpy.data.materials.get(name)
        if not mat:
            continue
        mat.use_nodes = True
        nt = mat.node_tree
        nt.nodes.clear()
        out = nt.nodes.new("ShaderNodeOutputMaterial")
        bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
        bsdf.inputs["Base Color"].default_value = srgb_to_linear(lit_hex)
        bsdf.inputs["Roughness"].default_value = 0.92
        if "Specular IOR Level" in bsdf.inputs:
            bsdf.inputs["Specular IOR Level"].default_value = 0.05
        nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])


def add_ink_outline(obj, outline_mat, thickness: float = 0.015, vgroup_name: str = None):
    if len(obj.data.materials) == 0:
        return
    if outline_mat.name not in [m.name for m in obj.data.materials if m]:
        obj.data.materials.append(outline_mat)
    mat_idx = [m.name for m in obj.data.materials].index(outline_mat.name)

    mod = obj.modifiers.new(name="Tinta_Outline", type="SOLIDIFY")
    mod.thickness = thickness
    mod.offset = 1.0
    mod.use_even_offset = False
    mod.use_flip_normals = True
    mod.material_offset = mat_idx
    mod.use_rim = False
    if vgroup_name:
        mod.vertex_group = vgroup_name
        mod.thickness_vertex_group = 0.0


def set_smooth(obj):
    for p in obj.data.polygons:
        p.use_smooth = True


def assign_two_tone_eye_faces(eye_obj, mat_white, mat_iris):
    """Assign material putih & iris gelap berdasarkan arah normal depan (-Y) bola mata (100% tahan ekspor GLB!)."""
    eye_obj.data.materials.clear()
    eye_obj.data.materials.append(mat_white)
    eye_obj.data.materials.append(mat_iris)
    verts = eye_obj.data.vertices
    center = sum((v.co for v in verts), Vector((0, 0, 0))) / len(verts)
    iris_count = 0
    for poly in eye_obj.data.polygons:
        pc = sum((verts[vi].co for vi in poly.vertices), Vector((0, 0, 0))) / len(poly.vertices)
        out_dir = (pc - center).normalized()
        # Sisi depan bola mata menghadap -Y (dot dengan (0,-1,0) > 0.78 -> jari-jari iris ~38° kerucut)
        if out_dir.y < -0.78:
            poly.material_index = 1
            iris_count += 1
        else:
            poly.material_index = 0
    print(f"EYE_IRIS {eye_obj.name}: {iris_count}/{len(eye_obj.data.polygons)} polys")


def append_stylized_male_p1():
    """Muat GEO-body_male_stylized CC0 dan kalibrasi ke Proporsi P1 (~6,4 kepala dewasa berisi wajar)."""
    names = ["GEO-body_male_stylized", "GEO-body_male_stylized.eye.L", "GEO-body_male_stylized.eye.R"]
    with bpy.data.libraries.load(str(BUNDLE_PATH), link=False) as (data_from, data_to):
        data_to.objects = [n for n in names if n in data_from.objects]

    objs = {}
    for o in data_to.objects:
        bpy.context.collection.objects.link(o)
        if o.animation_data:
            o.animation_data_clear()
        o.modifiers.clear()
        objs[o.name] = o

    body = objs["GEO-body_male_stylized"]
    eye_l = objs["GEO-body_male_stylized.eye.L"]
    eye_r = objs["GEO-body_male_stylized.eye.R"]

    bpy.context.view_layer.update()
    world_mats = {o.name: o.matrix_world.copy() for o in (body, eye_l, eye_r)}
    for o in (body, eye_l, eye_r):
        o.parent = None
        o.matrix_world = world_mats[o.name]

    pts = [world_mats[body.name] @ v.co for v in body.data.vertices]
    cx = (min(p.x for p in pts) + max(p.x for p in pts)) / 2.0
    z0 = min(p.z for p in pts)
    shift = Vector((-cx, 0.0, -z0))

    for o in (body, eye_l, eye_r):
        mw = world_mats[o.name]
        for v in o.data.vertices:
            v.co = (mw @ v.co) + shift
        o.matrix_world = Matrix.Identity(4)
        o.data.update()

    # Kalibrasi Proporsi P1 (dewasa berisi wajar ~6,4 kepala ala Ravenswatch):
    # - Panjangkan tungkai & badan halus (+5,5% pada Z di bawah leher) -> postur lebih tinggi & dewasa
    # - Kepala sedikit lebih proporsional (0,90x halus di atas leher) -> tinggi total / tinggi kepala ~6,45!
    neck_z_raw = 1.45
    z_stretch = 1.055
    head_scale = 0.905
    new_neck_z = neck_z_raw * z_stretch
    head_pivot_old = Vector((0.0, -0.02, 1.47))
    head_pivot_new = Vector((0.0, -0.02, 1.47 * z_stretch))

    def map_point(p: Vector) -> Vector:
        q = p.copy()
        if q.z <= neck_z_raw:
            q.z *= z_stretch
            # Torso berisi sehat & bidang bahu mantap (+3% dada/pinggang, bukan kurus)
            if 0.50 < p.z < 1.38 and abs(p.x) < 0.24:
                q.x *= 1.03
                q.y *= 1.02
        else:
            # Bagian leher & kepala bergeser naik tepat menyambung leher baru, lalu skalakan halus ke head_scale
            t = min(1.0, (p.z - neck_z_raw) / 0.08)
            s = 1.0 + (head_scale - 1.0) * (t * t * (3.0 - 2.0 * t))
            q = head_pivot_new + (p - head_pivot_old) * s
        return q

    for v in body.data.vertices:
        v.co = map_point(v.co)
    body.data.update()

    for eo in (eye_l, eye_r):
        for v in eo.data.vertices:
            v.co = head_pivot_new + (v.co - head_pivot_old) * head_scale
        eo.data.update()

    # Ukur rasio kepala eksak (tanpa rambut)
    all_pts = [v.co for v in body.data.vertices]
    z_crown = max(p.z for p in all_pts)
    # Dagu: titik terendah pada wajah depan (y < -0.06, |x| < 0.05, z > new_neck_z)
    chin_pts = [p.z for p in all_pts if p.z > new_neck_z - 0.03 and p.y < -0.06 and abs(p.x) < 0.045]
    z_chin = min(chin_pts) if chin_pts else new_neck_z + 0.02
    head_h = z_crown - z_chin
    ratio_heads = z_crown / head_h
    print(f"P1_PROPORTION: total_h={z_crown:.3f}m, z_chin={z_chin:.3f}m, head_h={head_h:.3f}m -> {ratio_heads:.2f} kepala!")

    # Masker ketebalan garis tinta (0 di wajah tengah agar mata/hidung bersih; tipis di jari kaki/tangan)
    vg = body.vertex_groups.new(name="Outline_Mask")
    for v in body.data.vertices:
        p = v.co
        w = 1.0
        if (z_chin - 0.01) < p.z < (z_crown - 0.05) and p.y < -0.062 and abs(p.x) < 0.088:
            w = 0.0
        elif p.z < 0.075 and p.y < -0.05:
            w = 0.45
        elif abs(p.x) > 0.37 and p.z < 0.96:
            w = 0.55
        vg.add([v.index], w, "REPLACE")

    body.name = "Wira_Tubuh"
    eye_l.name = "Wira_Mata_L"
    eye_r.name = "Wira_Mata_R"
    set_smooth(body)
    set_smooth(eye_l)
    set_smooth(eye_r)

    landmarks = {
        "z_scale": z_stretch,
        "z_crown": z_crown,
        "z_chin": z_chin,
        "z_neck": new_neck_z,
        "head_h": head_h,
        "ratio_heads": round(ratio_heads, 2),
    }
    return body, eye_l, eye_r, landmarks


def build_hair_and_bun_polished(body, mat_hair, mat_tie, lm):
    """Polesan 1 dari docs/18: rambut lebih rata memeluk kepala (bukan bulat mangkuk) + poni/belahan tipis + gelung rendah."""
    z_chin, z_crown = lm["z_chin"], lm["z_crown"]
    z_mid = 0.5 * (z_chin + z_crown)
    head_pts = [v.co for v in body.data.vertices if v.co.z > z_chin]
    y_back = max(p.y for p in head_pts)
    y_front = min(p.y for p in head_pts)
    x_max = max(abs(p.x) for p in head_pts if p.z > z_mid)

    bpy.ops.mesh.primitive_uv_sphere_add(segments=30, ring_count=20, radius=1.0, location=(0.0, 0.0, 0.0))
    hair = bpy.context.active_object
    hair.name = "Wira_Rambut"

    bvh = BVHTree.FromObject(body, bpy.context.evaluated_depsgraph_get())
    hc = Vector((0.0, 0.010, z_mid + 0.032))
    rx_cap = x_max + 0.002
    ry_cap = (y_back - y_front) * 0.50 + 0.006
    rz_cap = (z_crown - z_mid) * 0.86

    for v in hair.data.vertices:
        sx, sy, sz = v.co.x, v.co.y, v.co.z
        # Pipihkan puncak sedikit & rapatkan pelipis agar tidak berbentuk helm/mangkuk bulat
        crown_flat = 0.92 if sz > 0.45 else 1.0
        px = sx * rx_cap
        py = hc.y + sy * ry_cap
        pz = hc.z + sz * rz_cap * crown_flat

        # Garis dahi dengan belahan & sapuan poni tipis asimetris (lebih alami ala Ravenswatch/Jalur 1)
        if sy < -0.04:
            front_t = min(1.0, (-sy - 0.04) / 0.86)
            part_dip = 0.014 * math.exp(-((sx + 0.22) / 0.24) ** 2)  # sedikit poni miring di kanan-tengah dahi
            hairline_z = (z_mid + 0.068) - 0.042 * (sx * sx) - part_dip
            if pz < hairline_z:
                pz = hairline_z + (pz - hairline_z) * 0.12
                py = py + 0.028 * front_t
        # Potongan samping di atas telinga (rapi, bukan melebar)
        if abs(sx) > 0.56 and -0.26 < sy < 0.28 and pz < (z_mid + 0.025):
            pz = (z_mid + 0.025) + (pz - (z_mid + 0.025)) * 0.14
        # Bagian belakang turun rapi menuju tengkuk
        if sy > 0.18 and sz < 0.0:
            pz = max(z_chin + 0.030, pz - 0.014 * sy)

        pt = Vector((px, py, pz))
        if pt.z > z_mid + 0.055 or pt.y > 0.025:
            loc, _, _, _ = bvh.find_nearest(pt)
            if loc is not None:
                ref_c = Vector((0.0, -0.005, z_mid + 0.01))
                if (pt - ref_c).length < (loc - ref_c).length + 0.010:
                    pt = loc + (loc - ref_c).normalized() * 0.013
        v.co = pt

    hair.data.update()
    hair.data.materials.append(mat_hair)
    sub_h = hair.modifiers.new("Halus_Rambut", "SUBSURF")
    sub_h.levels = 1
    sub_h.render_levels = 1
    set_smooth(hair)

    # Gelung rendah khas pria Jawa di tengkuk
    z_bun = z_chin + 0.072
    bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=12, radius=0.050, location=(0.0, y_back + 0.038, z_bun))
    bun = bpy.context.active_object
    bun.name = "Wira_Gelung"
    bun.scale = (1.06, 0.92, 0.94)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    bun.data.materials.append(mat_hair)
    set_smooth(bun)

    bpy.ops.mesh.primitive_torus_add(
        major_segments=24, minor_segments=10,
        major_radius=0.040, minor_radius=0.008,
        location=(0.0, y_back + 0.014, z_bun),
        rotation=(math.radians(84), 0.0, 0.0),
    )
    tie = bpy.context.active_object
    tie.name = "Wira_IkatRambut"
    tie.data.materials.append(mat_tie)
    set_smooth(tie)

    # Alis tegas & ekspresif tenang (tepat di atas rongga mata)
    brow_objs = []
    for side, sx in (("L", 1.0), ("R", -1.0)):
        probe = Vector((sx * 0.044, y_front - 0.04, z_mid + 0.032))
        loc, _, _, _ = bvh.find_nearest(probe)
        b_loc = loc + Vector((0, -0.008, 0.002)) if loc else probe
        bpy.ops.mesh.primitive_cube_add(size=1.0, location=b_loc)
        br = bpy.context.active_object
        br.name = f"Wira_Alis_{side}"
        br.scale = (0.040, 0.011, 0.011)
        br.rotation_euler = (0.0, sx * math.radians(-3), sx * math.radians(-16))
        bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
        sub_b = br.modifiers.new("Sub", "SUBSURF")
        sub_b.levels = 2
        sub_b.render_levels = 2
        br.data.materials.append(mat_hair)
        set_smooth(br)
        brow_objs.append(br)

    return hair, bun, tie, brow_objs


def build_wdihan_and_sash_p1(body, mat_wdihan, mat_sabuk, zs: float):
    pts = [v.co for v in body.data.vertices]
    z_levels = [z * zs for z in (0.47, 0.56, 0.66, 0.76, 0.86, 0.94, 1.00)]
    n_seg = 36

    bm = bmesh.new()
    rings = []
    for zi, z in enumerate(z_levels):
        band = [p for p in pts if abs(p.z - z) < 0.05 and abs(p.x) < 0.23]
        rx = max(abs(p.x) for p in band) + 0.022
        y_min = min(p.y for p in band) - 0.024
        y_max = max(p.y for p in band) + 0.022
        yc = (y_min + y_max) / 2.0
        ry = (y_max - y_min) / 2.0
        if zi == 0:
            rx += 0.026
            ry += 0.020
        elif zi == 1:
            rx += 0.016
            ry += 0.014

        ring = []
        for si in range(n_seg):
            ang = 2.0 * math.pi * si / n_seg
            fold = 0.005 * math.sin(ang * 5.0 + 0.6) * (1.0 - zi / (len(z_levels) - 1))
            ring.append(bm.verts.new(((rx + fold) * math.cos(ang), yc + (ry + fold) * math.sin(ang), z)))
        rings.append(ring)

    for zi in range(len(rings) - 1):
        for si in range(n_seg):
            sn = (si + 1) % n_seg
            bm.faces.new((rings[zi][si], rings[zi][sn], rings[zi + 1][sn], rings[zi + 1][si]))

    mesh_w = bpy.data.meshes.new("Wira_Wdihan_Mesh")
    bm.to_mesh(mesh_w)
    bm.free()

    wdihan = bpy.data.objects.new("Wira_Wdihan", mesh_w)
    bpy.context.collection.objects.link(wdihan)
    wdihan.data.materials.append(mat_wdihan)
    sol = wdihan.modifiers.new("Tebal_Kain", "SOLIDIFY")
    sol.thickness = 0.012
    sol.offset = 0.2
    sub = wdihan.modifiers.new("Halus_Kain", "SUBSURF")
    sub.levels = 1
    sub.render_levels = 1
    set_smooth(wdihan)

    bm_s = bmesh.new()
    s_rings = []
    for z_base, rad_add in [(0.925, 0.008), (0.975, 0.014), (1.020, 0.008)]:
        z_s = z_base * zs
        band = [p for p in pts if abs(p.z - z_s) < 0.045 and abs(p.x) < 0.23]
        rx = max(abs(p.x) for p in band) + 0.022 + rad_add
        y_min = min(p.y for p in band) - 0.022 - rad_add
        y_max = max(p.y for p in band) + 0.022 + rad_add
        yc = (y_min + y_max) / 2.0
        ry = (y_max - y_min) / 2.0
        ring = [bm_s.verts.new((rx * math.cos(2 * math.pi * i / n_seg), yc + ry * math.sin(2 * math.pi * i / n_seg), z_s)) for i in range(n_seg)]
        s_rings.append(ring)
    for zi in range(len(s_rings) - 1):
        for si in range(n_seg):
            sn = (si + 1) % n_seg
            bm_s.faces.new((s_rings[zi][si], s_rings[zi][sn], s_rings[zi + 1][sn], s_rings[zi + 1][si]))
    mesh_s = bpy.data.meshes.new("Wira_Sabuk_Mesh")
    bm_s.to_mesh(mesh_s)
    bm_s.free()
    sabuk = bpy.data.objects.new("Wira_Sabuk", mesh_s)
    bpy.context.collection.objects.link(sabuk)
    sabuk.data.materials.append(mat_sabuk)
    sol_s = sabuk.modifiers.new("Tebal_Sabuk", "SOLIDIFY")
    sol_s.thickness = 0.010
    set_smooth(sabuk)

    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0.0, -0.156, 0.80 * zs))
    flap = bpy.context.active_object
    flap.name = "Wira_LipatDepan"
    flap.scale = (0.075, 0.022, 0.31 * zs)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    sub_f = flap.modifiers.new("Sub", "SUBSURF")
    sub_f.levels = 2
    sub_f.render_levels = 2
    flap.data.materials.append(mat_sabuk)
    set_smooth(flap)
    return wdihan, sabuk, flap


def build_diagonal_sling_p1(body, mat_sling, zs: float):
    bvh = BVHTree.FromObject(body, bpy.context.evaluated_depsgraph_get())
    raw_guides = [
        (-0.140, 0.000, 1.445),
        (-0.115, -0.155, 1.350),
        (-0.050, -0.178, 1.240),
        (0.028, -0.180, 1.120),
        (0.120, -0.168, 1.005),
        (0.205, -0.055, 0.910),
        (0.220, 0.095, 0.875),
        (0.145, 0.160, 0.975),
        (0.052, 0.158, 1.105),
        (-0.045, 0.156, 1.235),
        (-0.115, 0.138, 1.358),
    ]
    guides = [Vector((x, y, z * zs)) for (x, y, z) in raw_guides]

    n_sub = 4
    pts_curve = []
    m = len(guides)
    for i in range(m):
        p0, p1, p2, p3 = guides[(i - 1) % m], guides[i], guides[(i + 1) % m], guides[(i + 2) % m]
        for k in range(n_sub):
            t = k / float(n_sub)
            t2, t3 = t * t, t * t * t
            pt = 0.5 * (
                (2.0 * p1) + (-p0 + p2) * t
                + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2
                + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3
            )
            loc, norm, _, _ = bvh.find_nearest(pt)
            if loc is not None:
                if pt.z < 1.04 * zs:
                    pad_out = 0.048
                elif pt.y > 0.04:
                    pad_out = 0.024
                else:
                    pad_out = 0.021
                out_dir = norm.normalized() if norm.length > 0.01 else Vector((pt.x, pt.y, 0.0)).normalized()
                pt = loc + out_dir * pad_out
            pts_curve.append(pt)

    bm = bmesh.new()
    half_w = 0.036
    rings = []
    L = len(pts_curve)
    for i in range(L):
        p_prev, p_curr, p_next = pts_curve[(i - 1) % L], pts_curve[i], pts_curve[(i + 1) % L]
        tang = (p_next - p_prev).normalized()
        n_out = Vector((-0.25, 0.0, 1.0)).normalized() if p_curr.z > 1.40 * zs else Vector((p_curr.x, p_curr.y, 0.0)).normalized()
        side = tang.cross(n_out).normalized()
        rings.append((bm.verts.new(p_curr - side * half_w), bm.verts.new(p_curr + side * half_w)))
    for i in range(L):
        jn = (i + 1) % L
        bm.faces.new((rings[i][0], rings[i][1], rings[jn][1], rings[jn][0]))

    mesh = bpy.data.meshes.new("Wira_Selempang_Mesh")
    bm.to_mesh(mesh)
    bm.free()
    sling = bpy.data.objects.new("Wira_Selempang", mesh)
    bpy.context.collection.objects.link(sling)
    sling.data.materials.append(mat_sling)
    sol = sling.modifiers.new("Tebal_Selempang", "SOLIDIFY")
    sol.thickness = 0.013
    sol.offset = 0.6
    sub = sling.modifiers.new("Halus_Selempang", "SUBSURF")
    sub.levels = 1
    sub.render_levels = 1
    set_smooth(sling)
    return sling


def build_bamboo_vessel_p1(mat_bamboo, mat_tie, zs: float):
    vessel_loc = Vector((0.242, 0.125, 0.835 * zs))
    vessel_rot = Euler((math.radians(-10), math.radians(16), math.radians(-18)), "XYZ")

    bpy.ops.mesh.primitive_cylinder_add(vertices=24, radius=0.082, depth=0.215, location=(0, 0, 0))
    body_v = bpy.context.active_object
    body_v.name = "Wira_WadahBambu"
    body_v.scale = (1.0, 0.88, 1.0)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

    bpy.ops.mesh.primitive_cylinder_add(vertices=24, radius=0.089, depth=0.048, location=(0, 0, 0.092))
    lid = bpy.context.active_object
    lid.scale = (1.0, 0.88, 1.0)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

    bpy.ops.object.select_all(action="DESELECT")
    lid.select_set(True)
    body_v.select_set(True)
    bpy.context.view_layer.objects.active = body_v
    bpy.ops.object.join()
    body_v.data.materials.append(mat_bamboo)
    bev = body_v.modifiers.new("Bevel", "BEVEL")
    bev.width = 0.008
    bev.segments = 2
    set_smooth(body_v)

    tie_objs = []
    for z_t in (0.044, -0.016):
        bpy.ops.mesh.primitive_torus_add(major_segments=24, minor_segments=10, major_radius=0.084, minor_radius=0.009, location=(0, 0, z_t))
        t_obj = bpy.context.active_object
        t_obj.scale = (1.0, 0.88, 1.0)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
        tie_objs.append(t_obj)
    bpy.ops.object.select_all(action="DESELECT")
    for t_obj in tie_objs:
        t_obj.select_set(True)
    bpy.context.view_layer.objects.active = tie_objs[0]
    bpy.ops.object.join()
    tie_v = tie_objs[0]
    tie_v.name = "Wira_IkatWadah"
    tie_v.data.materials.append(mat_tie)
    set_smooth(tie_v)

    bpy.ops.mesh.primitive_cylinder_add(vertices=16, radius=0.019, depth=0.180, location=(0.088, 0.032, 0.070))
    tube = bpy.context.active_object
    tube.name = "Wira_TabungBambu"
    tube.data.materials.append(mat_bamboo)
    set_smooth(tube)

    for obj in (body_v, tie_v, tube):
        obj.location = vessel_loc + (vessel_rot.to_matrix() @ obj.location)
        obj.rotation_euler = vessel_rot
    bpy.context.view_layer.update()
    bpy.ops.object.select_all(action="DESELECT")
    for obj in (body_v, tie_v, tube):
        obj.select_set(True)
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    return body_v, tie_v, tube


def bind_rigid_to_bone(obj, arm, bone_name: str):
    vg = obj.vertex_groups.new(name=bone_name)
    vg.add([v.index for v in obj.data.vertices], 1.0, "REPLACE")
    mod = obj.modifiers.new(name="Armature", type="ARMATURE")
    mod.object = arm
    bpy.context.view_layer.objects.active = obj
    while obj.modifiers[0].name != mod.name:
        bpy.ops.object.modifier_move_up(modifier=mod.name)
    obj.parent = arm


def aim_bone_world(arm, bone_name: str, target_dir_world: Vector, roll_deg: float = 0.0):
    """Arahkan sumbu panjang tulang (+Y lokal) ke vektor ruang-dunia + putaran aksial (roll) bila perlu."""
    bpy.context.view_layer.update()
    pb = arm.pose.bones[bone_name]
    cur_dir = (arm.matrix_world.to_3x3() @ pb.matrix.to_3x3() @ Vector((0, 1, 0))).normalized()
    tgt = target_dir_world.normalized()
    q_delta = cur_dir.rotation_difference(tgt)
    parent_rot = (arm.matrix_world.to_3x3() @ pb.parent.matrix.to_3x3()).to_quaternion() if pb.parent else arm.matrix_world.to_quaternion()
    rest_local = pb.bone.matrix_local.to_3x3().to_quaternion()
    if pb.parent:
        rest_local = (pb.parent.bone.matrix_local.to_3x3().inverted() @ pb.bone.matrix_local.to_3x3()).to_quaternion()
    cur_world = (arm.matrix_world.to_3x3() @ pb.matrix.to_3x3()).to_quaternion()
    new_world = q_delta @ cur_world
    if abs(roll_deg) > 1e-4:
        q_roll = Quaternion(tgt, math.radians(roll_deg))
        new_world = q_roll @ new_world
    basis_q = (parent_rot @ rest_local).inverted() @ new_world
    pb.rotation_mode = "QUATERNION"
    pb.rotation_quaternion = basis_q
    bpy.context.view_layer.update()


def build_armature_and_nla_clips(body, cloth_objs, head_objs, vessel_objs, lm):
    zs = lm["z_scale"]
    z_crown = lm["z_crown"]
    z_neck = lm["z_neck"]

    arm_data = bpy.data.armatures.new("Wira_Rig_Data")
    arm = bpy.data.objects.new("Wira_Rig", arm_data)
    bpy.context.collection.objects.link(arm)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="EDIT")
    eb = arm_data.edit_bones

    def add_bone(name, head, tail, parent=None, connect=False, deform=True):
        b = eb.new(name)
        b.head = Vector(head)
        b.tail = Vector(tail)
        b.use_deform = deform
        if parent:
            b.parent = eb[parent]
            b.use_connect = connect
        return b

    add_bone("Root", (0, 0, 0.0), (0, 0, 0.25), deform=False)
    add_bone("Pelvis", (0, 0.0, 0.80 * zs), (0, 0.0, 0.96 * zs), parent="Root")
    add_bone("Spine", (0, 0.0, 0.96 * zs), (0, 0.0, 1.16 * zs), parent="Pelvis", connect=True)
    add_bone("Chest", (0, 0.0, 1.16 * zs), (0, 0.0, 1.41 * zs), parent="Spine", connect=True)
    add_bone("Neck", (0, -0.01, 1.41 * zs), (0, -0.02, z_neck + 0.02), parent="Chest", connect=True)
    add_bone("Head", (0, -0.02, z_neck + 0.02), (0, -0.02, z_crown), parent="Neck", connect=True)
    add_bone("Vessel_L", (0.21, 0.10, 0.85 * zs), (0.25, 0.12, 0.72 * zs), parent="Pelvis", deform=True)

    for side, s in (("L", 1.0), ("R", -1.0)):
        add_bone(f"Shoulder.{side}", (s * 0.04, 0.0, 1.34 * zs), (s * 0.175, 0.0, 1.33 * zs), parent="Chest")
        add_bone(f"UpperArm.{side}", (s * 0.175, 0.0, 1.33 * zs), (s * 0.305, 0.015, 1.12 * zs), parent=f"Shoulder.{side}", connect=True)
        add_bone(f"Forearm.{side}", (s * 0.305, 0.015, 1.12 * zs), (s * 0.395, -0.025, 0.90 * zs), parent=f"UpperArm.{side}", connect=True)
        add_bone(f"Hand.{side}", (s * 0.395, -0.025, 0.90 * zs), (s * 0.435, -0.045, 0.74 * zs), parent=f"Forearm.{side}", connect=True)

        add_bone(f"Thigh.{side}", (s * 0.095, -0.005, 0.80 * zs), (s * 0.088, -0.015, 0.46 * zs), parent="Pelvis")
        add_bone(f"Shin.{side}", (s * 0.088, -0.015, 0.46 * zs), (s * 0.095, 0.005, 0.09 * zs), parent=f"Thigh.{side}", connect=True)
        add_bone(f"Foot.{side}", (s * 0.095, 0.005, 0.09 * zs), (s * 0.105, -0.145, 0.02), parent=f"Shin.{side}", connect=True)

    bpy.ops.object.mode_set(mode="OBJECT")

    arm_data.bones["Vessel_L"].use_deform = False
    bpy.ops.object.select_all(action="DESELECT")
    body.select_set(True)
    arm.select_set(True)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.parent_set(type="ARMATURE_AUTO")
    bpy.context.view_layer.objects.active = body
    arm_mod = [m for m in body.modifiers if m.type == "ARMATURE"][0]
    while body.modifiers[0].name != arm_mod.name:
        bpy.ops.object.modifier_move_up(modifier=arm_mod.name)
    arm_data.bones["Vessel_L"].use_deform = True

    for c_obj in cloth_objs:
        bpy.ops.object.select_all(action="DESELECT")
        c_obj.select_set(True)
        arm.select_set(True)
        bpy.context.view_layer.objects.active = arm
        bpy.ops.object.parent_set(type="ARMATURE_NAME")
        dt = c_obj.modifiers.new("CopyWeights", "DATA_TRANSFER")
        dt.object = body
        dt.use_vert_data = True
        dt.data_types_verts = {"VGROUP_WEIGHTS"}
        dt.vert_mapping = "POLYINTERP_NEAREST"
        bpy.context.view_layer.objects.active = c_obj
        bpy.ops.object.modifier_apply(modifier=dt.name)
        c_arm = [m for m in c_obj.modifiers if m.type == "ARMATURE"][0]
        while c_obj.modifiers[0].name != c_arm.name:
            bpy.ops.object.modifier_move_up(modifier=c_arm.name)

    for h_obj in head_objs:
        bind_rigid_to_bone(h_obj, arm, "Head")
    for v_obj in vessel_objs:
        bind_rigid_to_bone(v_obj, arm, "Vessel_L")

    # =========================================================================
    # Buat 4 Klip Animasi NLA Bersih (`Diam`, `Jalan`, `Sprint`, `Periksa`)
    # =========================================================================
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="POSE")
    pb = arm.pose.bones
    for b in pb:
        b.rotation_mode = "QUATERNION"

    arm.animation_data_create()

    def reset_pose():
        for b in pb:
            b.location = (0, 0, 0)
            b.rotation_quaternion = (1, 0, 0, 0)
        bpy.context.view_layer.update()

    def key_all(frame: int):
        for b in pb:
            b.keyframe_insert(data_path="location", frame=frame)
            b.keyframe_insert(data_path="rotation_quaternion", frame=frame)

    def start_action(name: str):
        act = bpy.data.actions.new(name=name)
        act.use_fake_user = True
        arm.animation_data.action = act
        return act

    def push_to_nla(act, end_frame: int):
        track = arm.animation_data.nla_tracks.new()
        track.name = act.name
        strip = track.strips.new(act.name, 0, act)
        strip.frame_start = 0
        strip.frame_end = end_frame
        track.mute = True
        arm.animation_data.action = None

    # --- 1. KLIP `Diam` (0..40 @ 24fps: napas tenang & tangan kiri menjaga tutup wadah) ---
    act_diam = start_action("Diam")
    for frame, breath in [(0, 0.0), (20, 1.0), (40, 0.0)]:
        bpy.context.scene.frame_set(frame)
        reset_pose()
        pb["Pelvis"].location = (0, 0, -0.008 + 0.010 * breath)
        aim_bone_world(arm, "Spine", Vector((0.01, -0.04 + 0.015 * breath, 0.998)))
        aim_bone_world(arm, "Head", Vector((0.0, -0.05, 0.998)))
        aim_bone_world(arm, "UpperArm.R", Vector((-0.34 - 0.02 * breath, -0.07, -0.935)))
        aim_bone_world(arm, "Forearm.R", Vector((-0.22, -0.20, -0.955)))
        aim_bone_world(arm, "Hand.R", Vector((-0.14, -0.18, -0.972)))
        aim_bone_world(arm, "UpperArm.L", Vector((0.50, 0.15, -0.850)))
        aim_bone_world(arm, "Forearm.L", Vector((-0.26, 0.08, -0.960)))
        aim_bone_world(arm, "Hand.L", Vector((-0.16, -0.04, -0.985)))
        aim_bone_world(arm, "Thigh.R", Vector((-0.07, -0.05, -0.996)))
        aim_bone_world(arm, "Shin.R", Vector((-0.03, 0.04, -0.998)))
        aim_bone_world(arm, "Thigh.L", Vector((0.08, 0.05, -0.995)))
        aim_bone_world(arm, "Shin.L", Vector((0.05, 0.06, -0.996)))
        key_all(frame)
    push_to_nla(act_diam, 40)

    # --- 2. KLIP `Jalan` (0..24 @ 24fps: siklus jalan 2 langkah penuh, mulus & membumi) ---
    act_jalan = start_action("Jalan")
    walk_keys = [
        # (frame, pelvis_z, spine_y, chest_yaw, r_th_y, r_sh_y, l_th_y, l_sh_y, r_arm_y, r_fa_y)
        (0,  -0.040, -0.10,  0.05, -0.44, -0.16,  0.34,  0.54,  0.22,  0.04),  # Kontak Kanan depan
        (6,   0.015, -0.08,  0.00, -0.04,  0.05, -0.18,  0.52, -0.05, -0.20),  # Passing Kanan
        (12, -0.040, -0.10, -0.05,  0.34,  0.54, -0.44, -0.16, -0.34, -0.50),  # Kontak Kiri depan
        (18,  0.015, -0.08,  0.00, -0.18,  0.52, -0.04,  0.05, -0.06, -0.22),  # Passing Kiri
        (24, -0.040, -0.10,  0.05, -0.44, -0.16,  0.34,  0.54,  0.22,  0.04),  # Loop tepat ke 0
    ]
    for frame, pz, sy, cyaw, rty, rsy, lty, lsy, ray, rfay in walk_keys:
        bpy.context.scene.frame_set(frame)
        reset_pose()
        pb["Pelvis"].location = (0.0, 0.0, pz)
        aim_bone_world(arm, "Spine", Vector((cyaw * 0.4, sy, 0.99)))
        aim_bone_world(arm, "Chest", Vector((cyaw, sy, 0.99)))
        aim_bone_world(arm, "Head", Vector((0.0, -0.03, 0.999)))
        aim_bone_world(arm, "Thigh.R", Vector((-0.06, rty, -math.sqrt(max(0.1, 1.0 - rty * rty)))))
        aim_bone_world(arm, "Shin.R", Vector((-0.04, rsy, -math.sqrt(max(0.1, 1.0 - rsy * rsy)))))
        aim_bone_world(arm, "Thigh.L", Vector((0.06, lty, -math.sqrt(max(0.1, 1.0 - lty * lty)))))
        aim_bone_world(arm, "Shin.L", Vector((0.04, lsy, -math.sqrt(max(0.1, 1.0 - lsy * lsy)))))
        # Tangan KANAN ayun bebas alami keluar kontur
        aim_bone_world(arm, "UpperArm.R", Vector((-0.36, ray, -0.86)))
        aim_bone_world(arm, "Forearm.R", Vector((-0.28, rfay, -0.84)))
        aim_bone_world(arm, "Hand.R", Vector((-0.20, rfay - 0.05, -0.88)))
        # Tangan KIRI menjaga stabilitas wadah bambu saat berjalan
        aim_bone_world(arm, "UpperArm.L", Vector((0.50, 0.18 + 0.04 * (1 if frame == 12 else -1), -0.84)))
        aim_bone_world(arm, "Forearm.L", Vector((-0.26, 0.04, -0.96)))
        aim_bone_world(arm, "Hand.L", Vector((-0.18, -0.06, -0.98)))
        key_all(frame)
    push_to_nla(act_jalan, 24)

    # --- 3. KLIP `Sprint` (0..16 @ 24fps: lari tangkas condong depan) ---
    act_sprint = start_action("Sprint")
    sprint_keys = [
        (0,  -0.065, -0.24,  0.07, -0.60, -0.10,  0.46,  0.76,  0.34,  0.02),
        (4,   0.025, -0.20,  0.00, -0.05,  0.14, -0.34,  0.78, -0.10, -0.45),
        (8,  -0.065, -0.24, -0.07,  0.46,  0.76, -0.60, -0.10, -0.52, -0.78),
        (12,  0.025, -0.20,  0.00, -0.34,  0.78, -0.05,  0.14, -0.10, -0.45),
        (16, -0.065, -0.24,  0.07, -0.60, -0.10,  0.46,  0.76,  0.34,  0.02),
    ]
    for frame, pz, sy, cyaw, rty, rsy, lty, lsy, ray, rfay in sprint_keys:
        bpy.context.scene.frame_set(frame)
        reset_pose()
        pb["Pelvis"].location = (0.0, 0.0, pz)
        aim_bone_world(arm, "Spine", Vector((cyaw * 0.4, sy, 0.96)))
        aim_bone_world(arm, "Chest", Vector((cyaw, sy, 0.96)))
        aim_bone_world(arm, "Head", Vector((0.0, -0.02, 0.999)))
        aim_bone_world(arm, "Thigh.R", Vector((-0.07, rty, -math.sqrt(max(0.1, 1.0 - rty * rty)))))
        aim_bone_world(arm, "Shin.R", Vector((-0.04, rsy, -math.sqrt(max(0.1, 1.0 - rsy * rsy)))))
        aim_bone_world(arm, "Thigh.L", Vector((0.07, lty, -math.sqrt(max(0.1, 1.0 - lty * lty)))))
        aim_bone_world(arm, "Shin.L", Vector((0.04, lsy, -math.sqrt(max(0.1, 1.0 - lsy * lsy)))))
        aim_bone_world(arm, "UpperArm.R", Vector((-0.40, ray, -0.78)))
        aim_bone_world(arm, "Forearm.R", Vector((-0.30, rfay, -0.60)))
        aim_bone_world(arm, "Hand.R", Vector((-0.24, rfay - 0.08, -0.55)))
        aim_bone_world(arm, "UpperArm.L", Vector((0.52, 0.22, -0.82)))
        aim_bone_world(arm, "Forearm.L", Vector((-0.30, 0.02, -0.95)))
        aim_bone_world(arm, "Hand.L", Vector((-0.22, -0.06, -0.97)))
        key_all(frame)
    push_to_nla(act_sprint, 16)

    # --- 4. KLIP `Periksa` (0..24 @ 24fps — POLESAN 2: wajah terangkat menatap pasien, telapak kanan terbuka lembut!) ---
    act_periksa = start_action("Periksa")
    for frame, sway in [(0, 0.0), (12, 1.0), (24, 0.0)]:
        bpy.context.scene.frame_set(frame)
        reset_pose()
        pb["Pelvis"].location = (0, 0, -0.050 + 0.008 * sway)
        aim_bone_world(arm, "Spine", Vector((-0.03, -0.20, 0.979)))
        aim_bone_world(arm, "Chest", Vector((-0.04, -0.22, 0.974)))
        # Kepala terangkat sedikit (+Z lebih tegak, tidak menunduk dalam) agar sorot mata ramah terlihat jelas!
        aim_bone_world(arm, "Head", Vector((-0.02, -0.02, 0.999)))
        # Lengan KANAN terulur keluar kontur + supinasi halus (bebas puntiran jepit pergelangan!)
        aim_bone_world(arm, "UpperArm.R", Vector((-0.56, -0.56, -0.61)), roll_deg=18.0)
        aim_bone_world(arm, "Forearm.R", Vector((-0.48, -0.80, -0.34 + 0.04 * sway)), roll_deg=44.0)
        aim_bone_world(arm, "Hand.R", Vector((-0.40, -0.88, -0.24 + 0.05 * sway)), roll_deg=52.0)
        # Lengan KIRI menumpu tenang di tutup wadah bambu
        aim_bone_world(arm, "UpperArm.L", Vector((0.58, 0.20, -0.78)))
        aim_bone_world(arm, "Forearm.L", Vector((-0.36, -0.04, -0.93)))
        aim_bone_world(arm, "Hand.L", Vector((-0.28, -0.10, -0.95)))
        # Kuda-kuda merawat kokoh
        aim_bone_world(arm, "Thigh.R", Vector((-0.12, -0.24, -0.96)))
        aim_bone_world(arm, "Shin.R", Vector((-0.05, 0.12, -0.99)))
        aim_bone_world(arm, "Thigh.L", Vector((0.14, 0.10, -0.985)))
        aim_bone_world(arm, "Shin.L", Vector((0.07, 0.16, -0.984)))
        key_all(frame)
    push_to_nla(act_periksa, 24)

    # Aktifkan Diam sebagai pratinjau default di .blend
    arm.animation_data.action = act_diam
    bpy.ops.object.mode_set(mode="OBJECT")
    bpy.context.scene.frame_set(0)
    return arm, [act_diam, act_jalan, act_sprint, act_periksa]


def bake_outline_mask_to_vertex_color(objs):
    """Bakar Outline_Mask (atau 1.0 default) sebagai satu-satunya atribut warna COLOR_0 untuk shader garis tinta Godot!"""
    for obj in objs:
        if obj.type != "MESH":
            continue
        mesh = obj.data
        while len(mesh.color_attributes) > 0:
            mesh.color_attributes.remove(mesh.color_attributes[0])
        col_attr = mesh.color_attributes.new(name="Color", type="BYTE_COLOR", domain="POINT")
        vg = obj.vertex_groups.get("Outline_Mask")
        for v in mesh.vertices:
            w = 1.0
            if vg is not None:
                try:
                    w = vg.weight(v.index)
                except RuntimeError:
                    w = 1.0
            if "Mata" in obj.name or "Alis" in obj.name or "Ikat" in obj.name:
                w = 0.0
            col_attr.data[v.index].color = (w, w, w, 1.0)
        mesh.color_attributes.active_color = col_attr
        mesh.color_attributes.render_color_index = 0
        mesh.update()


def prepare_and_export_glb(arm, all_meshes):
    """Hapus outline Solidify khusus Blender, apply modifier pemodelan non-Armature, pakai Principled BSDF, lalu ekspor GLB ke Godot."""
    # Pastikan di rest frame & unmute semua NLA track agar glTF mengekspor seluruh 4 klip!
    arm.animation_data.action = None
    for tr in arm.animation_data.nla_tracks:
        tr.mute = False

    bpy.context.scene.frame_set(0)
    bpy.ops.object.select_all(action="DESELECT")

    for obj in all_meshes:
        if obj.type != "MESH":
            continue
        bpy.context.view_layer.objects.active = obj
        # 1. Hapus Tinta_Outline (Godot akan merendernya lebih tajam lewat outline_tinta.gdshader!)
        for m in list(obj.modifiers):
            if m.name == "Tinta_Outline":
                obj.modifiers.remove(m)
        # Bersihkan slot material Tinta_Outline
        for idx in range(len(obj.data.materials) - 1, -1, -1):
            if obj.data.materials[idx] and obj.data.materials[idx].name == "M_Tinta_Outline":
                obj.data.materials.pop(index=idx)

        # 2. Apply modifier struktural (Tebal_Kain, Subsurf, Bevel) sambil mempertahankan Armature!
        arm_mod = next((m for m in obj.modifiers if m.type == "ARMATURE"), None)
        non_arm = [m for m in obj.modifiers if m.type != "ARMATURE"]
        if non_arm:
            if arm_mod:
                arm_mod.show_viewport = False
            for m in non_arm:
                try:
                    bpy.ops.object.modifier_apply(modifier=m.name)
                except RuntimeError as e:
                    print(f"Warn apply {obj.name}.{m.name}: {e}")
            if arm_mod:
                arm_mod.show_viewport = True

    bake_outline_mask_to_vertex_color(all_meshes)
    convert_materials_to_principled_for_gltf()

    # Pilih hanya Armature + mesh Wira untuk ekspor bersih
    bpy.ops.object.select_all(action="DESELECT")
    arm.select_set(True)
    for obj in all_meshes:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = arm

    bpy.ops.export_scene.gltf(
        filepath=str(OUT_GLB),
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
    print(f"EXPORTED_GLB: {OUT_GLB} ({OUT_GLB.stat().st_size} bytes)")


def render_p1_previews(arm, actions):
    scene = bpy.context.scene
    cam_data = bpy.data.cameras.new("Cam_Preview")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = 2.28
    cam = bpy.data.objects.new("Cam_Preview", cam_data)
    bpy.context.collection.objects.link(cam)
    scene.camera = cam

    scene.render.resolution_x = 360
    scene.render.resolution_y = 460
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"

    # Kamera serong atas ala Kamera 2 (+40° azimut, 38° elevasi)
    az = math.radians(40.0)
    el = math.radians(38.0)
    dist = 5.0
    tgt = Vector((0.0, 0.0, 0.94))
    cam.location = tgt + Vector((dist * math.cos(el) * math.sin(az), -dist * math.cos(el) * math.cos(az), dist * math.sin(el)))
    cam.rotation_euler = (tgt - cam.location).to_track_quat("-Z", "Y").to_euler()

    for act, frame, fname in [
        (actions[0], 0, "p1_diam_miring.png"),
        (actions[1], 12, "p1_jalan_miring.png"),
        (actions[2], 8, "p1_sprint_miring.png"),
        (actions[3], 12, "p1_periksa_miring.png"),
    ]:
        arm.animation_data.action = act
        scene.frame_set(frame)
        scene.render.filepath = str(PREVIEW_DIR / fname)
        bpy.ops.render.render(write_still=True)

    # Tampak depan tegak untuk cek proporsi 6,4 kepala + polesan rambut
    arm.animation_data.action = actions[0]
    scene.frame_set(0)
    cam.location = (0.0, -4.5, 0.95)
    cam.rotation_euler = (math.radians(90), 0.0, 0.0)
    cam_data.ortho_scale = 2.15
    scene.render.filepath = str(PREVIEW_DIR / "p1_depan_tegak.png")
    bpy.ops.render.render(write_still=True)

    bpy.data.objects.remove(cam, do_unlink=True)


def setup_light():
    light_data = bpy.data.lights.new(name="Sun_KiriAtas", type="SUN")
    light_data.energy = 3.2
    light_data.angle = math.radians(1.0)
    light_obj = bpy.data.objects.new(name="Sun_KiriAtas", object_data=light_data)
    bpy.context.collection.objects.link(light_obj)
    light_obj.rotation_euler = Euler((math.radians(46), math.radians(-16), math.radians(-35)), "XYZ")
    return light_obj


def main():
    clear_scene()
    setup_light()

    mat_outline = make_flat_material("M_Tinta_Outline", "#231815", backface_cull=True)
    mats = {k: make_toon_material(k, v[0], v[1], v[2]) for k, v in PALETTE.items()}

    body, eye_l, eye_r, lm = append_stylized_male_p1()
    body.data.materials.clear()
    body.data.materials.append(mats["M_Kulit_Wira"])
    assign_two_tone_eye_faces(eye_l, mats["M_Mata_Putih"], mats["M_Mata_Iris"])
    assign_two_tone_eye_faces(eye_r, mats["M_Mata_Putih"], mats["M_Mata_Iris"])

    zs = lm["z_scale"]
    hair, bun, tie, brows = build_hair_and_bun_polished(body, mats["M_Rambut_Wira"], mats["M_Selempang_Kain"], lm)
    wdihan, sabuk, flap = build_wdihan_and_sash_p1(body, mats["M_Wdihan_Indigo"], mats["M_Sabuk_Indigo"], zs)
    sling = build_diagonal_sling_p1(body, mats["M_Selempang_Kain"], zs)
    vessel, vessel_tie, vessel_tube = build_bamboo_vessel_p1(mats["M_Wadah_Bambu"], mats["M_Selempang_Kain"], zs)

    add_ink_outline(body, mat_outline, thickness=0.015, vgroup_name="Outline_Mask")
    add_ink_outline(hair, mat_outline, thickness=0.014)
    add_ink_outline(bun, mat_outline, thickness=0.013)
    add_ink_outline(wdihan, mat_outline, thickness=0.015)
    add_ink_outline(sabuk, mat_outline, thickness=0.012)
    add_ink_outline(flap, mat_outline, thickness=0.010)
    add_ink_outline(sling, mat_outline, thickness=0.011)
    add_ink_outline(vessel, mat_outline, thickness=0.014)
    add_ink_outline(vessel_tube, mat_outline, thickness=0.009)

    all_meshes = [body, eye_l, eye_r, hair, bun, tie, wdihan, sabuk, flap, sling, vessel, vessel_tie, vessel_tube] + brows
    arm, actions = build_armature_and_nla_clips(
        body=body,
        cloth_objs=[wdihan, sabuk, flap, sling],
        head_objs=[hair, bun, tie, eye_l, eye_r] + brows,
        vessel_objs=[vessel, vessel_tie, vessel_tube],
        lm=lm,
    )

    # 1. Simpan berkas master .blend dengan pratinjau EEVEE toon
    bpy.ops.wm.save_as_mainfile(filepath=str(OUT_BLEND))
    print(f"SAVED_BLEND: {OUT_BLEND}")

    # 2. Render pratinjau cepat untuk audit visual
    render_p1_previews(arm, actions)

    # 3. Ekspor GLB bersih khusus Godot 4.7 (Principled BSDF + vertex Color mask + 4 NLA klip)
    prepare_and_export_glb(arm, all_meshes)
    print("DONE_P1_AND_GLB")


if __name__ == "__main__":
    main()
