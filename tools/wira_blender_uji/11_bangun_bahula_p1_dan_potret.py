"""
11_bangun_bahula_p1_dan_potret.py
1. Membangun model 3D utuh Mpu Bahula (~6,4 kepala, 1,91 m tegap ala Ravenswatch,
   kuncir puncak berikat pita merah, sabuk dada silang merah bata, wdihan arang-indigo,
   bilah pendek Jawa di tangan kanan & sarung di pinggang) dari CC0 `GEO-body_male_stylized`.
2. Menyusun 5 klip NLA lengkap: `Diam`, `Jalan`, `Sprint`, `Tebas`, `Dash`.
3. Menyimpan master `tools/wira_blender_uji/bahula_p1.blend` & mengekspor
   `assets/stage1_3d/karakter/bahula_p1.glb`.
4. Merender 2 potret HUD EEVEE 256×256 yang serasi 100% dengan model 3D:
   - `assets/stage1_3d/ui/potret_wira_p1.png` (dari `wira_ravenswatch_p1.blend`)
   - `assets/stage1_3d/ui/potret_bahula_p1.png` (dari `bahula_p1.blend`)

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
WIRA_BLEND = ROOT / "wira_ravenswatch_p1.blend"
OUT_BAHULA_BLEND = ROOT / "bahula_p1.blend"
PREVIEW_DIR = ROOT / "pratinjau_karakter"
PREVIEW_DIR.mkdir(parents=True, exist_ok=True)

CHAR_DIR = Path(r"c:\Calon Arang\assets\stage1_3d\karakter")
UI_DIR = Path(r"c:\Calon Arang\assets\stage1_3d\ui")
CHAR_DIR.mkdir(parents=True, exist_ok=True)
UI_DIR.mkdir(parents=True, exist_ok=True)
OUT_BAHULA_GLB = CHAR_DIR / "bahula_p1.glb"

PALETTE = {
    "M_Kulit_Bahula": ("#D4945E", "#A16238", 0.34),
    "M_Rambut_Bahula": ("#2B211D", "#18120F", 0.45),
    "M_Pita_Bahula": ("#B83B28", "#7C2015", 0.42),
    "M_SabukDada_Bahula": ("#983424", "#641D14", 0.42),
    "M_Wdihan_Bahula": ("#353340", "#1E1C26", 0.44),
    "M_Sabuk_Bahula": ("#5E2C22", "#3A1812", 0.44),
    "M_Bilah_Logam": ("#B7B3AA", "#78746D", 0.38),
    "M_Hulu_Kayu": ("#6D4426", "#422714", 0.42),
    "M_Mata_Putih": ("#F6F1E8", "#D9D0C2", 0.30),
    "M_Mata_Iris": ("#231815", "#1A110E", 0.50),
}


def srgb_to_linear(hex_str: str):
    h = hex_str.lstrip("#")
    r, g, b = [int(h[i : i + 2], 16) / 255.0 for i in (0, 2, 4)]
    def conv(c):
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    return (conv(r), conv(g), conv(b), 1.0)


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.film_transparent = True
    scene.render.fps = 24
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "None"
    if hasattr(scene.eevee, "taa_render_samples"):
        scene.eevee.taa_render_samples = 16


def make_toon_mat(name: str, lit_hex: str, sh_hex: str, thr: float = 0.40):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    diff = nt.nodes.new("ShaderNodeBsdfDiffuse")
    diff.inputs["Color"].default_value = (1, 1, 1, 1)
    s2rgb = nt.nodes.new("ShaderNodeShaderToRGB")
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.interpolation = "CONSTANT"
    ramp.color_ramp.elements[0].position = 0.0
    ramp.color_ramp.elements[0].color = srgb_to_linear(sh_hex)
    ramp.color_ramp.elements[1].position = thr
    ramp.color_ramp.elements[1].color = srgb_to_linear(lit_hex)
    emis = nt.nodes.new("ShaderNodeEmission")
    nt.links.new(diff.outputs["BSDF"], s2rgb.inputs["Shader"])
    nt.links.new(s2rgb.outputs["Color"], ramp.inputs["Fac"])
    nt.links.new(ramp.outputs["Color"], emis.inputs["Color"])
    nt.links.new(emis.outputs["Emission"], out.inputs["Surface"])
    return mat


def make_flat_mat(name: str, hex_str: str, backface_cull: bool = False):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    mat.use_backface_culling = backface_cull
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    emis = nt.nodes.new("ShaderNodeEmission")
    emis.inputs["Color"].default_value = srgb_to_linear(hex_str)
    nt.links.new(emis.outputs["Emission"], out.inputs["Surface"])
    return mat


def set_smooth(obj):
    for p in obj.data.polygons:
        p.use_smooth = True


def add_ink_outline(obj, outline_mat, thickness: float = 0.015, vgroup_name: str = None):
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


def assign_two_tone_eye_faces(eye_obj, mat_white, mat_iris):
    eye_obj.data.materials.clear()
    eye_obj.data.materials.append(mat_white)
    eye_obj.data.materials.append(mat_iris)
    verts = eye_obj.data.vertices
    center = sum((v.co for v in verts), Vector((0, 0, 0))) / len(verts)
    for poly in eye_obj.data.polygons:
        pc = sum((verts[vi].co for vi in poly.vertices), Vector((0, 0, 0))) / len(poly.vertices)
        out_dir = (pc - center).normalized()
        poly.material_index = 1 if out_dir.y < -0.78 else 0


def append_bahula_body():
    names = ["GEO-body_male_stylized", "GEO-body_male_stylized.eye.L", "GEO-body_male_stylized.eye.R"]
    with bpy.data.libraries.load(str(BUNDLE_PATH), link=False) as (df, dt):
        dt.objects = [n for n in names if n in df.objects]
    objs = {}
    for o in dt.objects:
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

    # Mpu Bahula: lebih tinggi (~1,91 m) & bahu/dada lebih bidang dari Wira (6,4 kepala tegap)
    neck_z_raw = 1.45
    z_stretch = 1.090
    head_scale = 0.900
    head_pivot_old = Vector((0.0, -0.02, 1.47))
    head_pivot_new = Vector((0.0, -0.02, 1.47 * z_stretch))

    for v in body.data.vertices:
        p = v.co.copy()
        if p.z <= neck_z_raw:
            p.z *= z_stretch
            # Bahu & dada prajurit lebih bidang (+8% X, +5% Y)
            if 0.85 < v.co.z < 1.42:
                p.x *= 1.08
                p.y *= 1.05
            elif 0.0 < v.co.z <= 0.85:
                p.x *= 1.04
                p.y *= 1.03
            v.co = p
        else:
            t = min(1.0, (p.z - neck_z_raw) / 0.08)
            s = 1.0 + (head_scale - 1.0) * (t * t * (3.0 - 2.0 * t))
            v.co = head_pivot_new + (p - head_pivot_old) * s
    body.data.update()

    for eo in (eye_l, eye_r):
        for v in eo.data.vertices:
            v.co = head_pivot_new + (v.co - head_pivot_old) * head_scale
        eo.data.update()

    all_pts = [v.co for v in body.data.vertices]
    z_crown = max(p.z for p in all_pts)
    new_neck_z = neck_z_raw * z_stretch
    chin_pts = [p.z for p in all_pts if p.z > new_neck_z - 0.03 and p.y < -0.06 and abs(p.x) < 0.045]
    z_chin = min(chin_pts) if chin_pts else new_neck_z + 0.02
    print(f"BAHULA_P1: total_h={z_crown:.3f}m, head_h={z_crown - z_chin:.3f}m -> {z_crown / (z_crown - z_chin):.2f} kepala")

    vg = body.vertex_groups.new(name="Outline_Mask")
    for v in body.data.vertices:
        p = v.co
        w = 1.0
        if (z_chin - 0.01) < p.z < (z_crown - 0.05) and p.y < -0.062 and abs(p.x) < 0.088:
            w = 0.0
        elif p.z < 0.075 and p.y < -0.05:
            w = 0.45
        elif abs(p.x) > 0.40 and p.z < 1.00:
            w = 0.55
        vg.add([v.index], w, "REPLACE")

    body.name = "Bahula_Tubuh"
    eye_l.name = "Bahula_Mata_L"
    eye_r.name = "Bahula_Mata_R"
    set_smooth(body)
    set_smooth(eye_l)
    set_smooth(eye_r)
    return body, eye_l, eye_r, {"z_scale": z_stretch, "z_crown": z_crown, "z_chin": z_chin, "z_neck": new_neck_z}


def build_bahula_hair_and_topknot(body, mat_hair, mat_tie, lm):
    z_chin, z_crown = lm["z_chin"], lm["z_crown"]
    z_mid = 0.5 * (z_chin + z_crown)
    head_pts = [v.co for v in body.data.vertices if v.co.z > z_chin]
    y_back = max(p.y for p in head_pts)
    y_front = min(p.y for p in head_pts)
    x_max = max(abs(p.x) for p in head_pts if p.z > z_mid)

    bpy.ops.mesh.primitive_uv_sphere_add(segments=30, ring_count=20, radius=1.0)
    hair = bpy.context.active_object
    hair.name = "Bahula_Rambut"
    bvh = BVHTree.FromObject(body, bpy.context.evaluated_depsgraph_get())
    hc = Vector((0.0, 0.010, z_mid + 0.032))
    rx_cap = x_max + 0.003
    ry_cap = (y_back - y_front) * 0.50 + 0.006
    rz_cap = (z_crown - z_mid) * 0.88

    for v in hair.data.vertices:
        sx, sy, sz = v.co.x, v.co.y, v.co.z
        px = sx * rx_cap
        py = hc.y + sy * ry_cap
        pz = hc.z + sz * rz_cap * (0.93 if sz > 0.45 else 1.0)
        if sy < -0.04:
            front_t = min(1.0, (-sy - 0.04) / 0.86)
            hairline_z = (z_mid + 0.072) - 0.036 * (sx * sx)
            if pz < hairline_z:
                pz = hairline_z + (pz - hairline_z) * 0.12
                py = py + 0.028 * front_t
        if abs(sx) > 0.56 and -0.26 < sy < 0.28 and pz < (z_mid + 0.025):
            pz = (z_mid + 0.025) + (pz - (z_mid + 0.025)) * 0.14
        if sy > 0.18 and sz < 0.0:
            pz = max(z_chin + 0.032, pz - 0.012 * sy)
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
    sub_h = hair.modifiers.new("Halus", "SUBSURF")
    sub_h.levels = 1
    set_smooth(hair)

    # Kuncir tinggi khas Mpu Bahula (di ubun-ubun belakang — sangat mudah dibedakan dari gelung rendah Wira!)
    tk_loc = Vector((0.0, 0.048, z_crown + 0.042))
    bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=12, radius=0.058, location=tk_loc)
    knot = bpy.context.active_object
    knot.name = "Bahula_KuncirTinggi"
    knot.scale = (0.95, 0.95, 1.38)
    bpy.ops.object.transform_apply(scale=True)
    knot.data.materials.append(mat_hair)
    set_smooth(knot)

    # Pita merah melingkar rapat di pangkal kuncir tinggi (tanpa cincin dahi mengambang!)
    bpy.ops.mesh.primitive_torus_add(
        major_segments=24, minor_segments=10,
        major_radius=0.052, minor_radius=0.012,
        location=(0.0, 0.044, z_crown - 0.005),
        rotation=(math.radians(14), 0.0, 0.0),
    )
    tie = bpy.context.active_object
    tie.name = "Bahula_IkatKuncir"
    tie.data.materials.append(mat_tie)
    set_smooth(tie)

    # Alis tajam waspada (tegas, tanpa bola dagu)
    brows = []
    for side, sx in (("L", 1.0), ("R", -1.0)):
        probe = Vector((sx * 0.044, y_front - 0.04, z_mid + 0.030))
        loc, _, _, _ = bvh.find_nearest(probe)
        b_loc = loc + Vector((0, -0.009, 0.002)) if loc else probe
        bpy.ops.mesh.primitive_cube_add(size=1.0, location=b_loc)
        br = bpy.context.active_object
        br.name = f"Bahula_Alis_{side}"
        br.scale = (0.044, 0.012, 0.013)
        br.rotation_euler = (0.0, sx * math.radians(12), sx * math.radians(-16))
        bpy.ops.object.transform_apply(rotation=True, scale=True)
        sub_b = br.modifiers.new("Sub", "SUBSURF")
        sub_b.levels = 2
        br.data.materials.append(mat_hair)
        set_smooth(br)
        brows.append(br)

    return [hair, knot, tie] + brows


def build_bahula_clothes(body, mat_wdihan, mat_sabuk, mat_chest, zs: float):
    pts = [v.co for v in body.data.vertices]
    z_levels = [z * zs for z in (0.48, 0.58, 0.68, 0.78, 0.88, 0.95, 1.01)]
    n_seg = 36
    bm = bmesh.new()
    rings = []
    for zi, z in enumerate(z_levels):
        band = [p for p in pts if abs(p.z - z) < 0.055 and abs(p.x) < 0.26]
        rx = max(abs(p.x) for p in band) + 0.022
        y_min = min(p.y for p in band) - 0.024
        y_max = max(p.y for p in band) + 0.022
        yc = 0.5 * (y_min + y_max)
        ry = 0.5 * (y_max - y_min)
        if zi == 0:
            rx += 0.022
            ry += 0.018
        ring = [bm.verts.new((rx * math.cos(2 * math.pi * i / n_seg), yc + ry * math.sin(2 * math.pi * i / n_seg), z)) for i in range(n_seg)]
        rings.append(ring)
    for zi in range(len(rings) - 1):
        for si in range(n_seg):
            sn = (si + 1) % n_seg
            bm.faces.new((rings[zi][si], rings[zi][sn], rings[zi + 1][sn], rings[zi + 1][si]))
    mesh_w = bpy.data.meshes.new("Bahula_Wdihan_Mesh")
    bm.to_mesh(mesh_w)
    bm.free()
    wdihan = bpy.data.objects.new("Bahula_Wdihan", mesh_w)
    bpy.context.collection.objects.link(wdihan)
    wdihan.data.materials.append(mat_wdihan)
    sol = wdihan.modifiers.new("Tebal", "SOLIDIFY")
    sol.thickness = 0.013
    sol.offset = 0.2
    sub = wdihan.modifiers.new("Halus", "SUBSURF")
    sub.levels = 1
    set_smooth(wdihan)

    # Sabuk pinggang lebar
    bm_s = bmesh.new()
    s_rings = []
    for zb, add_r in [(0.92, 0.010), (0.98, 0.016), (1.035, 0.010)]:
        z_s = zb * zs
        band = [p for p in pts if abs(p.z - z_s) < 0.05 and abs(p.x) < 0.26]
        rx = max(abs(p.x) for p in band) + 0.024 + add_r
        y_min = min(p.y for p in band) - 0.024 - add_r
        y_max = max(p.y for p in band) + 0.024 + add_r
        yc, ry = 0.5 * (y_min + y_max), 0.5 * (y_max - y_min)
        s_rings.append([bm_s.verts.new((rx * math.cos(2 * math.pi * i / n_seg), yc + ry * math.sin(2 * math.pi * i / n_seg), z_s)) for i in range(n_seg)])
    for zi in range(len(s_rings) - 1):
        for si in range(n_seg):
            sn = (si + 1) % n_seg
            bm_s.faces.new((s_rings[zi][si], s_rings[zi][sn], s_rings[zi + 1][sn], s_rings[zi + 1][si]))
    mesh_s = bpy.data.meshes.new("Bahula_Sabuk_Mesh")
    bm_s.to_mesh(mesh_s)
    bm_s.free()
    sabuk = bpy.data.objects.new("Bahula_Sabuk", mesh_s)
    bpy.context.collection.objects.link(sabuk)
    sabuk.data.materials.append(mat_sabuk)
    sol_s = sabuk.modifiers.new("Tebal", "SOLIDIFY")
    sol_s.thickness = 0.012
    set_smooth(sabuk)

    # Sabuk dada silang ganda (2 selempang menyilang X dari kiri & kanan — sangat khas Bahula!)
    bvh = BVHTree.FromObject(body, bpy.context.evaluated_depsgraph_get())
    cross_objs = []
    for side_sign, cname in ((1.0, "Bahula_Selempang_A"), (-1.0, "Bahula_Selempang_B")):
        raw = [
            (-0.155 * side_sign, 0.00, 1.44),
            (-0.120 * side_sign, -0.17, 1.35),
            (-0.045 * side_sign, -0.19, 1.24),
            (0.045 * side_sign, -0.19, 1.12),
            (0.145 * side_sign, -0.17, 1.01),
            (0.225 * side_sign, 0.00, 0.94),
            (0.155 * side_sign, 0.17, 1.01),
            (0.045 * side_sign, 0.17, 1.13),
            (-0.045 * side_sign, 0.17, 1.24),
            (-0.120 * side_sign, 0.15, 1.35),
        ]
        guides = [Vector((x, y, z * zs)) for (x, y, z) in raw]
        pts_c = []
        m = len(guides)
        for i in range(m):
            p0, p1, p2, p3 = guides[(i - 1) % m], guides[i], guides[(i + 1) % m], guides[(i + 2) % m]
            for k in range(4):
                t = k / 4.0
                t2, t3 = t * t, t * t * t
                pt = 0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 + (-p0 + 3 * p1 - 3 * p2 + p3) * t3)
                loc, norm, _, _ = bvh.find_nearest(pt)
                if loc is not None:
                    pad = 0.016 if side_sign > 0 else 0.023  # rapat menempel bahu & dada!
                    if pt.z < 1.05 * zs:
                        pad += 0.020
                    nd = norm.normalized() if norm.length > 0.01 else Vector((pt.x, pt.y, 0.0)).normalized()
                    pt = loc + nd * pad
                pts_c.append(pt)
        bm_c = bmesh.new()
        hw = 0.034
        rgs = []
        L = len(pts_c)
        for i in range(L):
            tang = (pts_c[(i + 1) % L] - pts_c[(i - 1) % L]).normalized()
            nout = Vector((-0.2 * side_sign, 0.0, 1.0)).normalized() if pts_c[i].z > 1.40 * zs else Vector((pts_c[i].x, pts_c[i].y, 0.0)).normalized()
            sd = tang.cross(nout).normalized()
            rgs.append((bm_c.verts.new(pts_c[i] - sd * hw), bm_c.verts.new(pts_c[i] + sd * hw)))
        for i in range(L):
            jn = (i + 1) % L
            bm_c.faces.new((rgs[i][0], rgs[i][1], rgs[jn][1], rgs[jn][0]))
        mc = bpy.data.meshes.new(cname + "_Mesh")
        bm_c.to_mesh(mc)
        bm_c.free()
        co = bpy.data.objects.new(cname, mc)
        bpy.context.collection.objects.link(co)
        co.data.materials.append(mat_chest)
        sc = co.modifiers.new("Tebal", "SOLIDIFY")
        sc.thickness = 0.011
        sc.offset = 0.5
        set_smooth(co)
        cross_objs.append(co)

    return [wdihan, sabuk] + cross_objs


def build_bahula_blade(mat_metal, mat_wood, zs: float):
    """Bilah pendek Jawa (golok/keris ringkas utuh tanpa celah) digenggam mantap di tangan kanan (diikat ke Hand.R)."""
    hand_pos = Vector((-0.440, -0.042, 0.81 * zs))
    # Arah bilah alami keluar 26° dari sumbu kepalan (-Z) -> saat lengan lurus menebas/menusuk, pergelangan 100% lurus alami & bilah menebas/menusuk HORIZONTAL tajam!
    blade_dir = Vector((-0.04, -0.44, -0.90)).normalized()
    blade_rot = Vector((0, -1, 0)).rotation_difference(blade_dir).to_euler()

    # Hulu kayu rapat di genggaman tangan
    bpy.ops.mesh.primitive_cylinder_add(vertices=12, radius=0.022, depth=0.15, location=hand_pos + blade_dir * (-0.01))
    hilt = bpy.context.active_object
    hilt.name = "Bahula_HuluBilah"
    hilt.rotation_euler = (blade_rot.x + math.radians(90), blade_rot.y, blade_rot.z)
    bpy.ops.object.transform_apply(location=False, rotation=True)
    hilt.data.materials.append(mat_wood)
    set_smooth(hilt)

    # Bilah logam menyatu langsung keluar dari pangkal hulu (0 celah!) meruncing tajam ke ujung
    bm = bmesh.new()
    segs = [
        (0.055, 0.014, 0.036),
        (0.140, 0.015, 0.038),
        (0.320, 0.012, 0.032),
        (0.450, 0.008, 0.020),
        (0.515, 0.002, 0.004),
    ]
    right_ax = blade_dir.cross(Vector((0, 0, 1))).normalized()
    up_ax = right_ax.cross(blade_dir).normalized()
    rings = []
    for dist, hx, hz in segs:
        c = hand_pos + blade_dir * dist
        rings.append([
            bm.verts.new(c + up_ax * hz),
            bm.verts.new(c + right_ax * hx),
            bm.verts.new(c - up_ax * hz),
            bm.verts.new(c - right_ax * hx),
        ])
    for ri in range(len(rings) - 1):
        for k in range(4):
            kn = (k + 1) % 4
            bm.faces.new((rings[ri][k], rings[ri][kn], rings[ri + 1][kn], rings[ri + 1][k]))
    bm.faces.new(rings[0][::-1])
    bm.faces.new(rings[-1])
    mesh_b = bpy.data.meshes.new("Bahula_Bilah_Mesh")
    bm.to_mesh(mesh_b)
    bm.free()
    blade = bpy.data.objects.new("Bahula_Bilah", mesh_b)
    bpy.context.collection.objects.link(blade)
    blade.data.materials.append(mat_metal)
    set_smooth(blade)

    # Sarung kayu pendek di pinggul kiri belakang (terikat ke Pelvis)
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0.24, 0.10, 0.90 * zs))
    scab = bpy.context.active_object
    scab.name = "Bahula_Sarung"
    scab.scale = (0.045, 0.36, 0.085)
    scab.rotation_euler = (math.radians(-18), math.radians(12), math.radians(24))
    bpy.ops.object.transform_apply(rotation=True, scale=True)
    scab.data.materials.append(mat_wood)
    set_smooth(scab)

    return [hilt, blade], [scab]


def bind_rigid(obj, arm, bone_name: str):
    vg = obj.vertex_groups.new(name=bone_name)
    vg.add([v.index for v in obj.data.vertices], 1.0, "REPLACE")
    mod = obj.modifiers.new("Armature", "ARMATURE")
    mod.object = arm
    bpy.context.view_layer.objects.active = obj
    while obj.modifiers[0].name != mod.name:
        bpy.ops.object.modifier_move_up(modifier=mod.name)
    obj.parent = arm


def aim_bone_world(arm, bone_name: str, tgt_dir: Vector, roll_deg: float = 0.0):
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
    new_world = q_delta @ cur_world
    if abs(roll_deg) > 1e-4:
        new_world = Quaternion(tgt, math.radians(roll_deg)) @ new_world
    pb.rotation_mode = "QUATERNION"
    pb.rotation_quaternion = (parent_rot @ rest_local).inverted() @ new_world
    bpy.context.view_layer.update()


def build_bahula_rig_and_clips(body, cloth_objs, head_objs, blade_objs, scab_objs, lm):
    zs, z_crown, z_neck = lm["z_scale"], lm["z_crown"], lm["z_neck"]
    arm_data = bpy.data.armatures.new("Bahula_Rig_Data")
    arm = bpy.data.objects.new("Bahula_Rig", arm_data)
    bpy.context.collection.objects.link(arm)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="EDIT")
    eb = arm_data.edit_bones

    def ab(name, h, t, parent=None, conn=False, deform=True):
        b = eb.new(name)
        b.head = Vector(h)
        b.tail = Vector(t)
        b.use_deform = deform
        if parent:
            b.parent = eb[parent]
            b.use_connect = conn
        return b

    ab("Root", (0, 0, 0), (0, 0, 0.25), deform=False)
    ab("Pelvis", (0, 0, 0.80 * zs), (0, 0, 0.96 * zs), parent="Root")
    ab("Spine", (0, 0, 0.96 * zs), (0, 0, 1.16 * zs), parent="Pelvis", conn=True)
    ab("Chest", (0, 0, 1.16 * zs), (0, 0, 1.41 * zs), parent="Spine", conn=True)
    ab("Neck", (0, -0.01, 1.41 * zs), (0, -0.02, z_neck + 0.02), parent="Chest", conn=True)
    ab("Head", (0, -0.02, z_neck + 0.02), (0, -0.02, z_crown), parent="Neck", conn=True)

    for side, s in (("L", 1.0), ("R", -1.0)):
        ab(f"Shoulder.{side}", (s * 0.04, 0, 1.34 * zs), (s * 0.19, 0, 1.33 * zs), parent="Chest")
        ab(f"UpperArm.{side}", (s * 0.19, 0, 1.33 * zs), (s * 0.33, 0.015, 1.12 * zs), parent=f"Shoulder.{side}", conn=True)
        ab(f"Forearm.{side}", (s * 0.33, 0.015, 1.12 * zs), (s * 0.42, -0.025, 0.90 * zs), parent=f"UpperArm.{side}", conn=True)
        ab(f"Hand.{side}", (s * 0.42, -0.025, 0.90 * zs), (s * 0.46, -0.045, 0.74 * zs), parent=f"Forearm.{side}", conn=True)
        ab(f"Thigh.{side}", (s * 0.10, -0.005, 0.80 * zs), (s * 0.095, -0.015, 0.46 * zs), parent="Pelvis")
        ab(f"Shin.{side}", (s * 0.095, -0.015, 0.46 * zs), (s * 0.10, 0.005, 0.09 * zs), parent=f"Thigh.{side}", conn=True)
        ab(f"Foot.{side}", (s * 0.10, 0.005, 0.09 * zs), (s * 0.11, -0.145, 0.02), parent=f"Shin.{side}", conn=True)

    bpy.ops.object.mode_set(mode="OBJECT")

    bpy.ops.object.select_all(action="DESELECT")
    body.select_set(True)
    arm.select_set(True)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.parent_set(type="ARMATURE_AUTO")
    bpy.context.view_layer.objects.active = body
    am = [m for m in body.modifiers if m.type == "ARMATURE"][0]
    while body.modifiers[0].name != am.name:
        bpy.ops.object.modifier_move_up(modifier=am.name)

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
        cm = [m for m in co.modifiers if m.type == "ARMATURE"][0]
        while co.modifiers[0].name != cm.name:
            bpy.ops.object.modifier_move_up(modifier=cm.name)

    for ho in head_objs:
        bind_rigid(ho, arm, "Head")
    for bo in blade_objs:
        bind_rigid(bo, arm, "Hand.R")
    for so in scab_objs:
        bind_rigid(so, arm, "Pelvis")

    # === 5 Klip NLA: Diam, Jalan, Sprint, Tebas, Dash ===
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

    def start_act(name):
        a = bpy.data.actions.new(name=name)
        a.use_fake_user = True
        arm.animation_data.action = a
        return a

    def push_nla(a, end_f):
        tr = arm.animation_data.nla_tracks.new()
        tr.name = a.name
        st = tr.strips.new(a.name, 0, a)
        st.frame_start = 0
        st.frame_end = end_f
        tr.mute = True
        arm.animation_data.action = None

    # 1. Diam (kuda-kuda pengawal siaga, bilah kanan terbuka!)
    a_diam = start_act("Diam")
    for fr, br in [(0, 0.0), (20, 1.0), (40, 0.0)]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Pelvis"].location = (0, 0, -0.025 + 0.012 * br)
        aim_bone_world(arm, "Spine", Vector((0.0, -0.06, 0.998)))
        aim_bone_world(arm, "Head", Vector((0.0, -0.02, 0.999)))
        aim_bone_world(arm, "UpperArm.R", Vector((-0.46, 0.06, -0.88)))
        aim_bone_world(arm, "Forearm.R", Vector((-0.34, -0.45, -0.82)))
        aim_bone_world(arm, "Hand.R", Vector((-0.24, -0.62, -0.74)))
        aim_bone_world(arm, "UpperArm.L", Vector((0.44, -0.14, -0.88)))
        aim_bone_world(arm, "Forearm.L", Vector((0.20, -0.58, -0.78)))
        aim_bone_world(arm, "Thigh.R", Vector((-0.14, -0.12, -0.98)))
        aim_bone_world(arm, "Shin.R", Vector((-0.06, 0.08, -0.99)))
        aim_bone_world(arm, "Thigh.L", Vector((0.14, 0.10, -0.98)))
        aim_bone_world(arm, "Shin.L", Vector((0.06, 0.10, -0.99)))
        key_all(fr)
    push_nla(a_diam, 40)

    # 2. Jalan (langkah tegap)
    a_jalan = start_act("Jalan")
    for fr, pz, sy, rty, rsy, lty, lsy, ray, lay in [
        (0,  -0.045, -0.12, -0.46, -0.14,  0.36,  0.54,  0.20, -0.34),
        (6,   0.015, -0.08, -0.04,  0.06, -0.20,  0.54, -0.06, -0.12),
        (12, -0.045, -0.12,  0.36,  0.54, -0.46, -0.14, -0.32,  0.22),
        (18,  0.015, -0.08, -0.20,  0.54, -0.04,  0.06, -0.06, -0.12),
        (24, -0.045, -0.12, -0.46, -0.14,  0.36,  0.54,  0.20, -0.34),
    ]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Pelvis"].location = (0, 0, pz)
        aim_bone_world(arm, "Spine", Vector((0.0, sy, 0.99)))
        aim_bone_world(arm, "Head", Vector((0.0, -0.02, 0.999)))
        aim_bone_world(arm, "Thigh.R", Vector((-0.08, rty, -math.sqrt(max(0.1, 1.0 - rty * rty)))))
        aim_bone_world(arm, "Shin.R", Vector((-0.05, rsy, -math.sqrt(max(0.1, 1.0 - rsy * rsy)))))
        aim_bone_world(arm, "Thigh.L", Vector((0.08, lty, -math.sqrt(max(0.1, 1.0 - lty * lty)))))
        aim_bone_world(arm, "Shin.L", Vector((0.05, lsy, -math.sqrt(max(0.1, 1.0 - lsy * lsy)))))
        aim_bone_world(arm, "UpperArm.R", Vector((-0.44, ray, -0.84)))
        aim_bone_world(arm, "Forearm.R", Vector((-0.34, ray - 0.32, -0.78)))
        aim_bone_world(arm, "Hand.R", Vector((-0.24, ray - 0.45, -0.75)))
        aim_bone_world(arm, "UpperArm.L", Vector((0.40, lay, -0.86)))
        aim_bone_world(arm, "Forearm.L", Vector((0.28, lay - 0.34, -0.82)))
        key_all(fr)
    push_nla(a_jalan, 24)

    # 3. Sprint (condong cepat, bilah siap ayun)
    a_sprint = start_act("Sprint")
    for fr, pz, rty, rsy, lty, lsy in [
        (0,  -0.07, -0.62, -0.08,  0.48,  0.78),
        (4,   0.02, -0.06,  0.16, -0.36,  0.80),
        (8,  -0.07,  0.48,  0.78, -0.62, -0.08),
        (12,  0.02, -0.36,  0.80, -0.06,  0.16),
        (16, -0.07, -0.62, -0.08,  0.48,  0.78),
    ]:
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Pelvis"].location = (0, 0, pz)
        aim_bone_world(arm, "Spine", Vector((0.0, -0.26, 0.96)))
        aim_bone_world(arm, "Chest", Vector((0.0, -0.28, 0.95)))
        aim_bone_world(arm, "Head", Vector((0.0, -0.02, 0.999)))
        aim_bone_world(arm, "Thigh.R", Vector((-0.08, rty, -math.sqrt(max(0.1, 1.0 - rty * rty)))))
        aim_bone_world(arm, "Shin.R", Vector((-0.05, rsy, -math.sqrt(max(0.1, 1.0 - rsy * rsy)))))
        aim_bone_world(arm, "Thigh.L", Vector((0.08, lty, -math.sqrt(max(0.1, 1.0 - lty * lty)))))
        aim_bone_world(arm, "Shin.L", Vector((0.05, lsy, -math.sqrt(max(0.1, 1.0 - lsy * lsy)))))
        aim_bone_world(arm, "UpperArm.R", Vector((-0.50, 0.44, -0.74)))
        aim_bone_world(arm, "Forearm.R", Vector((-0.44, 0.30, -0.84)))
        aim_bone_world(arm, "UpperArm.L", Vector((0.46, -0.42, -0.76)))
        aim_bone_world(arm, "Forearm.L", Vector((0.30, -0.72, -0.58)))
        key_all(fr)
    push_nla(a_sprint, 16)

    # 4..9. Enam Klip Kombo 3 Tahap x 2 Postur (Diam Menunduk vs Gerak Agak Tegak):
    # - Tahap 1: TebasKiri  (kanan-belakang -> sapu lebar ke kiri depan)
    # - Tahap 2: TebasKanan (kiri-depan -> sapu balik lebar ke kanan depan)
    # - Tahap 3: Tusuk      (tarik siku kanan ke rusuk -> tusuk lurus tajam ke depan)
    def build_combo_clip(act_name: str, style: str, moving: bool):
        act = start_act(act_name)
        if style == "kiri":
            arm_keys = [
                # (frame, twist_x, lunge_y, arm_r, forearm_r, hand_r, hand_roll, arm_l, forearm_l)
                # Pergelangan segaris lurus dengan lengan bawah + bilah keluar 26° dari kepalan -> sapuan & tusukan 100% horizontal alami!
                (0,  -0.26,  0.02, Vector((-0.82,  0.34, -0.44)), Vector((-0.86,  0.14, -0.48)), Vector((-0.86,  0.10, -0.50)), -55.0, Vector((0.36, -0.58, -0.72)), Vector((0.18, -0.76, -0.62))),
                (4,   0.04, -0.07, Vector((-0.24, -0.92, -0.26)), Vector((-0.02, -0.94, -0.34)), Vector(( 0.08, -0.92, -0.38)),  12.0, Vector((0.54,  0.18, -0.82)), Vector((0.40, -0.02, -0.90))),
                (8,   0.28, -0.08, Vector(( 0.48, -0.78, -0.38)), Vector(( 0.74, -0.56, -0.36)), Vector(( 0.78, -0.48, -0.40)),  55.0, Vector((0.62,  0.46, -0.64)), Vector((0.46,  0.34, -0.82))),
                (12,  0.08, -0.02, Vector(( 0.16, -0.62, -0.74)), Vector(( 0.34, -0.64, -0.68)), Vector(( 0.34, -0.62, -0.70)),  24.0, Vector((0.48,  0.04, -0.86)), Vector((0.28, -0.40, -0.86))),
            ]
        elif style == "kanan":
            arm_keys = [
                (0,   0.26,  0.01, Vector(( 0.46, -0.74, -0.44)), Vector(( 0.74, -0.52, -0.38)), Vector(( 0.76, -0.48, -0.42)),  55.0, Vector((0.60,  0.44, -0.66)), Vector((0.44,  0.30, -0.84))),
                (4,  -0.06, -0.07, Vector((-0.26, -0.92, -0.24)), Vector((-0.44, -0.86, -0.26)), Vector((-0.52, -0.80, -0.30)), -20.0, Vector((0.52, -0.14, -0.84)), Vector((0.36, -0.42, -0.82))),
                (8,  -0.30, -0.08, Vector((-0.86, -0.20, -0.44)), Vector((-0.90, -0.14, -0.40)), Vector((-0.90, -0.12, -0.42)), -58.0, Vector((0.40, -0.56, -0.72)), Vector((0.20, -0.74, -0.64))),
                (12, -0.04, -0.02, Vector((-0.46,  0.06, -0.88)), Vector((-0.34, -0.45, -0.82)), Vector((-0.28, -0.56, -0.78)), -12.0, Vector((0.44, -0.14, -0.88)), Vector((0.20, -0.58, -0.78))),
            ]
        else:
            # Tusuk lurus ke depan: tarik siku ke rusuk -> sodok lurus penuh horizontal dengan pergelangan lurus alami!
            arm_keys = [
                (0,  -0.20,  0.05, Vector((-0.36,  0.72, -0.58)), Vector((-0.20, -0.42, -0.88)), Vector((-0.14, -0.64, -0.75)),   0.0, Vector((0.26, -0.68, -0.68)), Vector((0.12, -0.84, -0.52))),
                (4,   0.14, -0.15, Vector((-0.10, -0.96, -0.24)), Vector((-0.04, -0.95, -0.30)), Vector((-0.02, -0.92, -0.38)),   0.0, Vector((0.52,  0.74, -0.42)), Vector((0.40,  0.66, -0.62))),
                (7,   0.14, -0.14, Vector((-0.10, -0.96, -0.24)), Vector((-0.04, -0.95, -0.30)), Vector((-0.02, -0.92, -0.38)),   0.0, Vector((0.52,  0.74, -0.42)), Vector((0.40,  0.66, -0.62))),
                (12,  0.00, -0.02, Vector((-0.46,  0.06, -0.88)), Vector((-0.34, -0.45, -0.82)), Vector((-0.28, -0.56, -0.78)),   0.0, Vector((0.44, -0.14, -0.88)), Vector((0.20, -0.58, -0.78))),
            ]

        # Postur Diam = agak menunduk/condong mantap ke depan; Postur Gerak = berdiri lebih tegak + langkah aktif!
        if not moving:
            pz_base = -0.135 if style == "tusuk" else -0.105
            spine_y = -0.46 if style == "tusuk" else -0.40
            chest_y = -0.54 if style == "tusuk" else -0.48
            head_y = -0.08
            lunge_mul = 1.0
        else:
            pz_base = -0.032
            spine_y = -0.14 if style == "tusuk" else -0.11
            chest_y = -0.18 if style == "tusuk" else -0.14
            head_y = -0.03
            lunge_mul = 0.25

        stride_cycle = [
            (-0.46, -0.12,  0.38,  0.56),
            (-0.08,  0.10, -0.22,  0.56),
            ( 0.38,  0.56, -0.46, -0.12),
            (-0.18,  0.48, -0.06,  0.10),
        ]

        for idx, (fr, cx_tw, ly, ar, far, hr, hroll, al, fal) in enumerate(arm_keys):
            bpy.context.scene.frame_set(fr)
            reset_p()
            pz = pz_base + (0.015 if (moving and idx % 2 == 1) else 0.0)
            pb["Pelvis"].location = (0.0, ly * lunge_mul, pz)
            aim_bone_world(arm, "Spine", Vector((cx_tw * 0.45, spine_y, math.sqrt(max(0.2, 1.0 - spine_y * spine_y)))))
            aim_bone_world(arm, "Chest", Vector((cx_tw, chest_y, math.sqrt(max(0.2, 1.0 - chest_y * chest_y)))))
            aim_bone_world(arm, "Head", Vector((0.0, head_y, 0.995)))
            aim_bone_world(arm, "UpperArm.R", ar)
            aim_bone_world(arm, "Forearm.R", far)
            aim_bone_world(arm, "Hand.R", hr, roll_deg=hroll)
            aim_bone_world(arm, "UpperArm.L", al)
            aim_bone_world(arm, "Forearm.L", fal)

            if not moving:
                # Kuda-kuda rendah mantap (kaki kanan maju menumpu, kaki kiri mendorong dari belakang)
                r_fwd = -0.56 if style == "tusuk" else -0.46
                l_bck = 0.46 if style == "tusuk" else 0.34
                aim_bone_world(arm, "Thigh.R", Vector((-0.14, r_fwd, -math.sqrt(max(0.1, 1.0 - r_fwd * r_fwd)))))
                aim_bone_world(arm, "Shin.R", Vector((-0.06, 0.24, -0.96)))
                aim_bone_world(arm, "Thigh.L", Vector((0.16, l_bck, -math.sqrt(max(0.1, 1.0 - l_bck * l_bck)))))
                aim_bone_world(arm, "Shin.L", Vector((0.08, 0.48, -0.87)))
            else:
                rty, rsy, lty, lsy = stride_cycle[idx % len(stride_cycle)]
                aim_bone_world(arm, "Thigh.R", Vector((-0.08, rty, -math.sqrt(max(0.1, 1.0 - rty * rty)))))
                aim_bone_world(arm, "Shin.R", Vector((-0.05, rsy, -math.sqrt(max(0.1, 1.0 - rsy * rsy)))))
                aim_bone_world(arm, "Thigh.L", Vector((0.08, lty, -math.sqrt(max(0.1, 1.0 - lty * lty)))))
                aim_bone_world(arm, "Shin.L", Vector((0.05, lsy, -math.sqrt(max(0.1, 1.0 - lsy * lsy)))))
            key_all(fr)
        push_nla(act, 12)
        return act

    a_kiri_diam = build_combo_clip("TebasKiri_Diam", "kiri", False)
    a_kanan_diam = build_combo_clip("TebasKanan_Diam", "kanan", False)
    a_tusuk_diam = build_combo_clip("Tusuk_Diam", "tusuk", False)
    a_kiri_gerak = build_combo_clip("TebasKiri_Gerak", "kiri", True)
    a_kanan_gerak = build_combo_clip("TebasKanan_Gerak", "kanan", True)
    a_tusuk_gerak = build_combo_clip("Tusuk_Gerak", "tusuk", True)

    # 10. Dash (0..10 @ 24fps: melesat rendah aerodinamis)
    a_dash = start_act("Dash")
    for fr in (0, 5, 10):
        bpy.context.scene.frame_set(fr)
        reset_p()
        pb["Pelvis"].location = (0, 0, -0.14)
        aim_bone_world(arm, "Spine", Vector((0.0, -0.45, 0.89)))
        aim_bone_world(arm, "Chest", Vector((0.0, -0.48, 0.87)))
        aim_bone_world(arm, "Head", Vector((0.0, -0.06, 0.998)))
        aim_bone_world(arm, "UpperArm.R", Vector((-0.56, 0.62, -0.54)))
        aim_bone_world(arm, "Forearm.R", Vector((-0.44, 0.72, -0.52)))
        aim_bone_world(arm, "UpperArm.L", Vector((0.54, 0.58, -0.60)))
        aim_bone_world(arm, "Forearm.L", Vector((0.42, 0.68, -0.58)))
        aim_bone_world(arm, "Thigh.R", Vector((-0.10, -0.52, -0.84)))
        aim_bone_world(arm, "Shin.R", Vector((-0.05, 0.26, -0.96)))
        aim_bone_world(arm, "Thigh.L", Vector((0.12, 0.58, -0.80)))
        aim_bone_world(arm, "Shin.L", Vector((0.06, 0.82, -0.56)))
        key_all(fr)
    push_nla(a_dash, 10)

    arm.animation_data.action = a_diam
    bpy.ops.object.mode_set(mode="OBJECT")
    bpy.context.scene.frame_set(0)
    return arm, [
        a_diam, a_jalan, a_sprint,
        a_kiri_diam, a_kanan_diam, a_tusuk_diam,
        a_kiri_gerak, a_kanan_gerak, a_tusuk_gerak,
        a_dash,
    ]


def render_portrait_from_active_scene(arm, out_png: Path, bg_hex: str, focus_z: float, ortho_scale: float, yaw_deg: float):
    """Render potret bust 3/4 bergaya ilustrasi tinta 256×256 langsung dari model 3D aktif (100% serasi!)."""
    scene = bpy.context.scene
    scene.render.resolution_x = 256
    scene.render.resolution_y = 256
    scene.render.film_transparent = False
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGB"

    if scene.world is None:
        scene.world = bpy.data.worlds.new("PortraitWorld")
    scene.world.use_nodes = True
    nt = scene.world.node_tree
    nt.nodes.clear()
    out_w = nt.nodes.new("ShaderNodeOutputWorld")
    bg = nt.nodes.new("ShaderNodeBackground")
    bg.inputs["Color"].default_value = srgb_to_linear(bg_hex)
    bg.inputs["Strength"].default_value = 1.0
    nt.links.new(bg.outputs["Background"], out_w.inputs["Surface"])

    cam_d = bpy.data.cameras.new("Cam_Portrait")
    cam_d.type = "ORTHO"
    cam_d.ortho_scale = ortho_scale
    cam = bpy.data.objects.new("Cam_Portrait", cam_d)
    bpy.context.collection.objects.link(cam)
    scene.camera = cam

    # Sudut potret 3/4 hangat (agak ke samping + sedikit dari atas mata)
    yaw = math.radians(yaw_deg)
    tgt = Vector((0.0, 0.0, focus_z))
    cam.location = tgt + Vector((math.sin(yaw) * 3.0, -math.cos(yaw) * 3.0, 0.14))
    cam.rotation_euler = (tgt - cam.location).to_track_quat("-Z", "Y").to_euler()

    scene.render.filepath = str(out_png)
    bpy.ops.render.render(write_still=True)
    bpy.data.objects.remove(cam, do_unlink=True)
    print(f"SAVED_PORTRAIT: {out_png}")


def export_bahula_glb(arm, all_meshes):
    arm.animation_data.action = None
    for tr in arm.animation_data.nla_tracks:
        tr.mute = False
    bpy.context.scene.frame_set(0)

    for obj in all_meshes:
        bpy.context.view_layer.objects.active = obj
        for m in list(obj.modifiers):
            if m.name == "Tinta_Outline":
                obj.modifiers.remove(m)
        for idx in range(len(obj.data.materials) - 1, -1, -1):
            if obj.data.materials[idx] and obj.data.materials[idx].name == "M_Tinta_Outline":
                obj.data.materials.pop(index=idx)
        arm_mod = next((m for m in obj.modifiers if m.type == "ARMATURE"), None)
        non_arm = [m for m in obj.modifiers if m.type != "ARMATURE"]
        if non_arm:
            if arm_mod:
                arm_mod.show_viewport = False
            for m in non_arm:
                try:
                    bpy.ops.object.modifier_apply(modifier=m.name)
                except RuntimeError:
                    pass
            if arm_mod:
                arm_mod.show_viewport = True

        # Bakar Outline_Mask ke COLOR_0
        mesh = obj.data
        while len(mesh.color_attributes) > 0:
            mesh.color_attributes.remove(mesh.color_attributes[0])
        ca = mesh.color_attributes.new(name="Color", type="BYTE_COLOR", domain="POINT")
        vg = obj.vertex_groups.get("Outline_Mask")
        for v in mesh.vertices:
            w = 1.0
            if vg is not None:
                try:
                    w = vg.weight(v.index)
                except RuntimeError:
                    w = 1.0
            if any(k in obj.name for k in ("Mata", "Alis", "Jenggot", "Ikat")):
                w = 0.0
            ca.data[v.index].color = (w, w, w, 1.0)
        mesh.color_attributes.active_color = ca
        mesh.color_attributes.render_color_index = 0
        mesh.update()

    # Principled BSDF bersih untuk glTF
    for name, (lit_hex, _sh, _thr) in PALETTE.items():
        mat = bpy.data.materials.get(name)
        if not mat:
            continue
        mat.use_nodes = True
        nt = mat.node_tree
        nt.nodes.clear()
        out = nt.nodes.new("ShaderNodeOutputMaterial")
        bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
        bsdf.inputs["Base Color"].default_value = srgb_to_linear(lit_hex)
        bsdf.inputs["Roughness"].default_value = 0.90
        if "Specular IOR Level" in bsdf.inputs:
            bsdf.inputs["Specular IOR Level"].default_value = 0.05
        nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])

    bpy.ops.object.select_all(action="DESELECT")
    arm.select_set(True)
    for o in all_meshes:
        o.select_set(True)
    bpy.context.view_layer.objects.active = arm

    bpy.ops.export_scene.gltf(
        filepath=str(OUT_BAHULA_GLB),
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
    print(f"EXPORTED_BAHULA_GLB: {OUT_BAHULA_GLB} ({OUT_BAHULA_GLB.stat().st_size} bytes)")


def main():
    clear_scene()
    sun_d = bpy.data.lights.new("Sun", type="SUN")
    sun_d.energy = 3.2
    sun = bpy.data.objects.new("Sun", sun_d)
    bpy.context.collection.objects.link(sun)
    sun.rotation_euler = Euler((math.radians(46), math.radians(-16), math.radians(-35)), "XYZ")

    mat_out = make_flat_mat("M_Tinta_Outline", "#231815", backface_cull=True)
    mats = {k: make_toon_mat(k, v[0], v[1], v[2]) for k, v in PALETTE.items()}

    body, eye_l, eye_r, lm = append_bahula_body()
    body.data.materials.clear()
    body.data.materials.append(mats["M_Kulit_Bahula"])
    assign_two_tone_eye_faces(eye_l, mats["M_Mata_Putih"], mats["M_Mata_Iris"])
    assign_two_tone_eye_faces(eye_r, mats["M_Mata_Putih"], mats["M_Mata_Iris"])

    zs = lm["z_scale"]
    head_parts = build_bahula_hair_and_topknot(body, mats["M_Rambut_Bahula"], mats["M_Pita_Bahula"], lm)
    cloth_parts = build_bahula_clothes(body, mats["M_Wdihan_Bahula"], mats["M_Sabuk_Bahula"], mats["M_SabukDada_Bahula"], zs)
    blade_parts, scab_parts = build_bahula_blade(mats["M_Bilah_Logam"], mats["M_Hulu_Kayu"], zs)

    add_ink_outline(body, mat_out, 0.015, "Outline_Mask")
    for o in head_parts[:3] + cloth_parts + blade_parts + scab_parts:
        add_ink_outline(o, mat_out, 0.013)

    all_meshes = [body, eye_l, eye_r] + head_parts + cloth_parts + blade_parts + scab_parts
    arm, actions = build_bahula_rig_and_clips(body, cloth_parts, [eye_l, eye_r] + head_parts, blade_parts, scab_parts, lm)

    bpy.ops.wm.save_as_mainfile(filepath=str(OUT_BAHULA_BLEND))
    print(f"SAVED_BAHULA_BLEND: {OUT_BAHULA_BLEND}")

    # Render potret HUD Mpu Bahula (sebelum ubah material ke Principled!)
    arm.animation_data.action = actions[0]
    bpy.context.scene.frame_set(0)
    render_portrait_from_active_scene(arm, UI_DIR / "potret_bahula_p1.png", "#4D2C26", lm["z_crown"] - 0.16, 0.64, yaw_deg=18.0)

    # Render pratinjau 6 pose kombo (3 kombo x 2 postur: Diam Menunduk vs Gerak Tegak!) dari sudut 3/4 samping agar kemiringan badan & arah bilah terbaca sangat jelas!
    scene = bpy.context.scene
    scene.render.film_transparent = True
    scene.render.resolution_x = 380
    scene.render.resolution_y = 460
    scene.render.image_settings.color_mode = "RGBA"
    cd = bpy.data.cameras.new("CamP")
    cd.type = "ORTHO"
    cd.ortho_scale = 2.55
    cp = bpy.data.objects.new("CamP", cd)
    bpy.context.collection.objects.link(cp)
    scene.camera = cp
    az, el = math.radians(56), math.radians(24)
    tgt = Vector((0, -0.10, 0.96))
    cp.location = tgt + Vector((5 * math.cos(el) * math.sin(az), -5 * math.cos(el) * math.cos(az), 5 * math.sin(el)))
    cp.rotation_euler = (tgt - cp.location).to_track_quat("-Z", "Y").to_euler()
    preview_specs = [
        (actions[0], 0, "bahula_diam.png"),
        (actions[3], 7, "bahula_kiri_diam.png"),
        (actions[4], 7, "bahula_kanan_diam.png"),
        (actions[5], 5, "bahula_tusuk_diam.png"),
        (actions[6], 7, "bahula_kiri_gerak.png"),
        (actions[7], 7, "bahula_kanan_gerak.png"),
        (actions[8], 5, "bahula_tusuk_gerak.png"),
    ]
    for act, fr, fn in preview_specs:
        arm.animation_data.action = act
        scene.frame_set(fr)
        scene.render.filepath = str(PREVIEW_DIR / fn)
        bpy.ops.render.render(write_still=True)
    bpy.data.objects.remove(cp, do_unlink=True)

    # Ekspor GLB Mpu Bahula ke Godot!
    export_bahula_glb(arm, all_meshes)

    # Render juga potret HUD Tabib Wira langsung dari wira_ravenswatch_p1.blend!
    bpy.ops.wm.open_mainfile(filepath=str(WIRA_BLEND))
    w_arm = bpy.data.objects["Wira_Rig"]
    w_diam = bpy.data.actions.get("Diam")
    if w_diam:
        w_arm.animation_data.action = w_diam
    bpy.context.scene.frame_set(0)
    render_portrait_from_active_scene(w_arm, UI_DIR / "potret_wira_p1.png", "#344A3D", 1.66, 0.58, yaw_deg=-18.0)
    print("ALL_BAHULA_AND_PORTRAITS_DONE")


if __name__ == "__main__":
    main()
