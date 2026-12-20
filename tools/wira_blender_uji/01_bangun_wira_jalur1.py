"""
01_bangun_wira_jalur1.py (Revisi 3 — posisi mata presisi, aim_bone_world untuk 3 pose akurat, selempang mulus)
Membangun model induk editable `wira_jalur1.blend` untuk Tabib Wira (Jalur 1 · Alternatif 1)
dari Blender Studio Human Base Meshes (CC0 — GEO-body_male_stylized).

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
OUT_BLEND = ROOT / "wira_jalur1.blend"
PREVIEW_DIR = ROOT / "pratinjau"
PREVIEW_DIR.mkdir(parents=True, exist_ok=True)


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.film_transparent = True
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


def make_toon_material(name: str, lit_hex: str, shadow_hex: str, threshold: float = 0.36):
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


def make_eye_material(name: str):
    """Material bola mata stylized (putih hangat + iris espresso #231815 menghadap -Y)."""
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")

    tex = nt.nodes.new("ShaderNodeTexCoord")
    sub_c = nt.nodes.new("ShaderNodeVectorMath")
    sub_c.operation = "SUBTRACT"
    sub_c.inputs[1].default_value = (0.5, 0.5, 0.5)
    nt.links.new(tex.outputs["Generated"], sub_c.inputs[0])

    sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    nt.links.new(sub_c.outputs["Vector"], sep.inputs["Vector"])

    comb = nt.nodes.new("ShaderNodeCombineXYZ")
    nt.links.new(sep.outputs["X"], comb.inputs["X"])
    nt.links.new(sep.outputs["Z"], comb.inputs["Y"])

    vlen = nt.nodes.new("ShaderNodeVectorMath")
    vlen.operation = "LENGTH"
    nt.links.new(comb.outputs["Vector"], vlen.inputs[0])

    less_y = nt.nodes.new("ShaderNodeMath")
    less_y.operation = "LESS_THAN"
    less_y.inputs[1].default_value = 0.0
    nt.links.new(sep.outputs["Y"], less_y.inputs[0])

    less_r = nt.nodes.new("ShaderNodeMath")
    less_r.operation = "LESS_THAN"
    less_r.inputs[1].default_value = 0.28
    nt.links.new(vlen.outputs["Value"], less_r.inputs[0])

    is_iris = nt.nodes.new("ShaderNodeMath")
    is_iris.operation = "MULTIPLY"
    nt.links.new(less_r.outputs["Value"], is_iris.inputs[0])
    nt.links.new(less_y.outputs["Value"], is_iris.inputs[1])

    mix = nt.nodes.new("ShaderNodeMix")
    mix.data_type = "RGBA"
    mix.inputs[6].default_value = srgb_to_linear("#F6F1E8")
    mix.inputs[7].default_value = srgb_to_linear("#231815")
    nt.links.new(is_iris.outputs["Value"], mix.inputs[0])

    emis = nt.nodes.new("ShaderNodeEmission")
    nt.links.new(mix.outputs[2], emis.inputs["Color"])
    nt.links.new(emis.outputs["Emission"], out.inputs["Surface"])
    return mat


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


def append_stylized_male():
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

    # PENTING: Simpan matrix_world SEBELUM melepas parent agar posisi mata tidak melompat!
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

    # Verifikasi posisi mata sesudah normalisasi
    for eo in (eye_l, eye_r):
        ec = sum((v.co for v in eo.data.vertices), Vector((0, 0, 0))) / len(eo.data.vertices)
        print(f"Normalized {eo.name} center: ({ec.x:+.3f}, {ec.y:+.3f}, {ec.z:+.3f})")

    # Sesuaikan proporsi kepala (+6% halus di atas leher Z=1.45) -> ~5,2 kepala (Jalur 1)
    head_pivot = Vector((0.0, -0.02, 1.47))
    head_scale = 1.06
    for v in body.data.vertices:
        if 0.45 < v.co.z < 1.38 and abs(v.co.x) < 0.23:
            v.co.x *= 1.05
            v.co.y *= 1.04
        if v.co.z > 1.44:
            t = min(1.0, (v.co.z - 1.44) / 0.08)
            s = 1.0 + (head_scale - 1.0) * (t * t * (3.0 - 2.0 * t))
            v.co = head_pivot + (v.co - head_pivot) * s
    body.data.update()

    for eo in (eye_l, eye_r):
        for v in eo.data.vertices:
            v.co = head_pivot + (v.co - head_pivot) * head_scale
        eo.data.update()

    vg = body.vertex_groups.new(name="Outline_Mask")
    for v in body.data.vertices:
        p = v.co
        w = 1.0
        if 1.50 < p.z < 1.72 and p.y < -0.075 and abs(p.x) < 0.095:
            w = 0.0
        elif p.z < 0.065 and p.y < -0.06:
            w = 0.45
        elif abs(p.x) > 0.37 and p.z < 0.90:
            w = 0.55
        vg.add([v.index], w, "REPLACE")

    body.name = "Wira_Tubuh"
    eye_l.name = "Wira_Mata_L"
    eye_r.name = "Wira_Mata_R"
    set_smooth(body)
    set_smooth(eye_l)
    set_smooth(eye_r)
    return body, eye_l, eye_r


def build_hair_and_bun(body, mat_hair, mat_tie):
    head_pts = [v.co for v in body.data.vertices if v.co.z > 1.52]
    y_back = max(p.y for p in head_pts)
    x_max = max(abs(p.x) for p in head_pts if p.z > 1.66)

    bpy.ops.mesh.primitive_uv_sphere_add(segments=28, ring_count=18, radius=1.0, location=(0.0, 0.0, 0.0))
    hair = bpy.context.active_object
    hair.name = "Wira_Rambut"

    bvh = BVHTree.FromObject(body, bpy.context.evaluated_depsgraph_get())
    hc = Vector((0.0, 0.012, 1.686))
    for v in hair.data.vertices:
        sx, sy, sz = v.co.x, v.co.y, v.co.z
        # Lebih memeluk pelipis agar tidak melebar seperti topi jamur dari depan
        px = sx * (x_max + 0.006)
        py = hc.y + sy * 0.130
        pz = hc.z + sz * 0.122

        if sy < -0.05:
            front_t = min(1.0, (-sy - 0.05) / 0.85)
            hairline_z = 1.730 - 0.065 * (sx * sx)
            if pz < hairline_z:
                pz = hairline_z + (pz - hairline_z) * 0.12
                py = py + 0.032 * front_t
        if abs(sx) > 0.55 and -0.28 < sy < 0.28 and pz < 1.675:
            pz = 1.675 + (pz - 1.675) * 0.15
        if sy > 0.20 and sz < 0.0:
            pz = max(1.555, pz - 0.015 * sy)

        pt = Vector((px, py, pz))
        if pt.z > 1.715 or pt.y > 0.03:
            loc, _, _, _ = bvh.find_nearest(pt)
            if loc is not None and (pt - Vector((0, -0.01, 1.66))).length < (loc - Vector((0, -0.01, 1.66))).length + 0.014:
                out_d = (loc - Vector((0, -0.01, 1.66))).normalized()
                pt = loc + out_d * 0.018
        v.co = pt

    hair.data.update()
    hair.data.materials.append(mat_hair)
    sub_h = hair.modifiers.new("Halus_Rambut", "SUBSURF")
    sub_h.levels = 1
    sub_h.render_levels = 1
    set_smooth(hair)

    bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=12, radius=0.058, location=(0.0, y_back + 0.044, 1.605))
    bun = bpy.context.active_object
    bun.name = "Wira_Gelung"
    bun.scale = (1.06, 0.94, 0.96)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    bun.data.materials.append(mat_hair)
    set_smooth(bun)

    bpy.ops.mesh.primitive_torus_add(
        major_segments=24, minor_segments=10,
        major_radius=0.046, minor_radius=0.009,
        location=(0.0, y_back + 0.016, 1.605),
        rotation=(math.radians(84), 0.0, 0.0),
    )
    tie = bpy.context.active_object
    tie.name = "Wira_IkatRambut"
    tie.data.materials.append(mat_tie)
    set_smooth(tie)

    # Alis tegas & jelas (sedikit lebih tebal agar terbaca di 86 px)
    brow_objs = []
    for side, sx in (("L", 1.0), ("R", -1.0)):
        probe = Vector((sx * 0.046, -0.180, 1.694))
        loc, _, _, _ = bvh.find_nearest(probe)
        b_loc = loc + Vector((0, -0.011, 0.004)) if loc else probe
        bpy.ops.mesh.primitive_cube_add(size=1.0, location=b_loc)
        br = bpy.context.active_object
        br.name = f"Wira_Alis_{side}"
        br.scale = (0.048, 0.014, 0.015)
        br.rotation_euler = (0.0, sx * math.radians(-5), sx * math.radians(-16))
        bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
        sub_b = br.modifiers.new("Sub", "SUBSURF")
        sub_b.levels = 2
        sub_b.render_levels = 2
        br.data.materials.append(mat_hair)
        set_smooth(br)
        brow_objs.append(br)

    return hair, bun, tie, brow_objs


def build_wdihan_and_sash(body, mat_wdihan, mat_sabuk):
    pts = [v.co for v in body.data.vertices]
    z_levels = [0.47, 0.56, 0.66, 0.76, 0.86, 0.94, 1.00]
    n_seg = 36

    bm = bmesh.new()
    rings = []
    for zi, z in enumerate(z_levels):
        band = [p for p in pts if abs(p.z - z) < 0.045 and abs(p.x) < 0.22]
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
    for z_s, rad_add in [(0.925, 0.008), (0.975, 0.014), (1.020, 0.008)]:
        band = [p for p in pts if abs(p.z - z_s) < 0.04 and abs(p.x) < 0.22]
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

    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0.0, -0.156, 0.80))
    flap = bpy.context.active_object
    flap.name = "Wira_LipatDepan"
    flap.scale = (0.075, 0.022, 0.31)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    sub_f = flap.modifiers.new("Sub", "SUBSURF")
    sub_f.levels = 2
    sub_f.render_levels = 2
    flap.data.materials.append(mat_sabuk)
    set_smooth(flap)
    return wdihan, sabuk, flap


def build_diagonal_sling(body, mat_sling):
    bvh = BVHTree.FromObject(body, bpy.context.evaluated_depsgraph_get())
    guides = [
        Vector((-0.140, 0.000, 1.445)),
        Vector((-0.115, -0.155, 1.350)),
        Vector((-0.050, -0.178, 1.240)),
        Vector((0.028, -0.180, 1.120)),
        Vector((0.120, -0.168, 1.005)),
        Vector((0.205, -0.055, 0.910)),
        Vector((0.220, 0.095, 0.875)),
        Vector((0.145, 0.160, 0.975)),
        Vector((0.052, 0.158, 1.105)),
        Vector((-0.045, 0.156, 1.235)),
        Vector((-0.115, 0.138, 1.358)),
    ]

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
                if pt.z < 1.04:
                    pad_out = 0.050  # bersih di luar sabuk pinggang!
                elif pt.y > 0.04:
                    pad_out = 0.026
                else:
                    pad_out = 0.022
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
        n_out = Vector((-0.25, 0.0, 1.0)).normalized() if p_curr.z > 1.40 else Vector((p_curr.x, p_curr.y, 0.0)).normalized()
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
    sol.thickness = 0.014
    sol.offset = 0.6
    sub = sling.modifiers.new("Halus_Selempang", "SUBSURF")
    sub.levels = 1
    sub.render_levels = 1
    set_smooth(sling)
    return sling


def build_bamboo_vessel(mat_bamboo, mat_tie):
    vessel_loc = Vector((0.245, 0.125, 0.825))
    vessel_rot = Euler((math.radians(-10), math.radians(16), math.radians(-18)), "XYZ")

    bpy.ops.mesh.primitive_cylinder_add(vertices=24, radius=0.082, depth=0.205, location=(0, 0, 0))
    body_v = bpy.context.active_object
    body_v.name = "Wira_WadahBambu"
    body_v.scale = (1.0, 0.88, 1.0)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

    bpy.ops.mesh.primitive_cylinder_add(vertices=24, radius=0.089, depth=0.048, location=(0, 0, 0.088))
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
    for z_t in (0.042, -0.015):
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

    bpy.ops.mesh.primitive_cylinder_add(vertices=16, radius=0.019, depth=0.175, location=(0.088, 0.032, 0.068))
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


def aim_bone_world(arm, bone_name: str, target_dir_world: Vector):
    """Arahkan sumbu panjang tulang (+Y lokal) persis ke vektor arah ruang-dunia (tanpa tebak Euler lokal!)."""
    bpy.context.view_layer.update()
    pb = arm.pose.bones[bone_name]
    cur_dir = (arm.matrix_world.to_3x3() @ pb.matrix.to_3x3() @ Vector((0, 1, 0))).normalized()
    tgt = target_dir_world.normalized()
    q_delta = cur_dir.rotation_difference(tgt)
    # Konversi rotasi ruang-dunia ke rotasi lokal tulang
    parent_rot = (arm.matrix_world.to_3x3() @ pb.parent.matrix.to_3x3()).to_quaternion() if pb.parent else arm.matrix_world.to_quaternion()
    rest_local = (pb.bone.matrix_local.to_3x3()).to_quaternion()
    if pb.parent:
        rest_local = (pb.parent.bone.matrix_local.to_3x3().inverted() @ pb.bone.matrix_local.to_3x3()).to_quaternion()
    cur_world = (arm.matrix_world.to_3x3() @ pb.matrix.to_3x3()).to_quaternion()
    new_world = q_delta @ cur_world
    # pb.matrix_world = parent_world @ rest_local @ pose_basis_rot
    # => pose_basis_rot = (parent_world @ rest_local)^-1 @ new_world
    basis_q = (parent_rot @ rest_local).inverted() @ new_world
    pb.rotation_mode = "QUATERNION"
    pb.rotation_quaternion = basis_q
    bpy.context.view_layer.update()


def build_armature_and_skin(body, cloth_objs, head_objs, vessel_objs):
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
    add_bone("Pelvis", (0, 0.0, 0.80), (0, 0.0, 0.96), parent="Root")
    add_bone("Spine", (0, 0.0, 0.96), (0, 0.0, 1.16), parent="Pelvis", connect=True)
    add_bone("Chest", (0, 0.0, 1.16), (0, 0.0, 1.41), parent="Spine", connect=True)
    add_bone("Neck", (0, -0.01, 1.41), (0, -0.02, 1.50), parent="Chest", connect=True)
    add_bone("Head", (0, -0.02, 1.50), (0, -0.02, 1.84), parent="Neck", connect=True)
    add_bone("Vessel_L", (0.21, 0.10, 0.85), (0.25, 0.12, 0.72), parent="Pelvis", deform=True)

    for side, s in (("L", 1.0), ("R", -1.0)):
        add_bone(f"Shoulder.{side}", (s * 0.04, 0.0, 1.34), (s * 0.175, 0.0, 1.33), parent="Chest")
        add_bone(f"UpperArm.{side}", (s * 0.175, 0.0, 1.33), (s * 0.305, 0.015, 1.12), parent=f"Shoulder.{side}", connect=True)
        add_bone(f"Forearm.{side}", (s * 0.305, 0.015, 1.12), (s * 0.395, -0.025, 0.90), parent=f"UpperArm.{side}", connect=True)
        add_bone(f"Hand.{side}", (s * 0.395, -0.025, 0.90), (s * 0.435, -0.045, 0.74), parent=f"Forearm.{side}", connect=True)

        add_bone(f"Thigh.{side}", (s * 0.095, -0.005, 0.80), (s * 0.088, -0.015, 0.46), parent="Pelvis")
        add_bone(f"Shin.{side}", (s * 0.088, -0.015, 0.46), (s * 0.095, 0.005, 0.09), parent=f"Thigh.{side}", connect=True)
        add_bone(f"Foot.{side}", (s * 0.095, 0.005, 0.09), (s * 0.105, -0.145, 0.02), parent=f"Shin.{side}", connect=True)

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

    # === 4 Pose Presisi Ruang-Dunia (Frame 0=Rest, 1=Diam, 2=Melangkah, 3=Memeriksa Pasien) ===
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="POSE")
    pb = arm.pose.bones
    for b in pb:
        b.rotation_mode = "QUATERNION"

    def begin_frame(frame: int):
        bpy.context.scene.frame_set(frame)
        for b in pb:
            b.location = (0, 0, 0)
            b.rotation_quaternion = (1, 0, 0, 0)
        bpy.context.view_layer.update()

    def key_all(frame: int):
        for b in pb:
            b.keyframe_insert(data_path="location", frame=frame)
            b.keyframe_insert(data_path="rotation_quaternion", frame=frame)

    # Frame 0: Rest A-pose bersih untuk Turnaround 4 tampak
    begin_frame(0)
    aim_bone_world(arm, "UpperArm.R", Vector((-0.34, 0.02, -0.94)))
    aim_bone_world(arm, "Forearm.R", Vector((-0.24, -0.05, -0.97)))
    aim_bone_world(arm, "UpperArm.L", Vector((0.36, 0.02, -0.93)))
    aim_bone_world(arm, "Forearm.L", Vector((0.26, -0.05, -0.96)))
    key_all(0)

    # Frame 1: Pose_Diam (tenang, bahu rileks, tangan kiri menjaga tepi/tutup wadah, siku kanan terbuka bersih!)
    begin_frame(1)
    aim_bone_world(arm, "Spine", Vector((0.02, -0.04, 0.998)))
    aim_bone_world(arm, "Head", Vector((0.0, -0.08, 0.996)))
    # Lengan KANAN (sisi bebas, -X): turun rileks agak menjauh dari pinggang (buka ruang negatif!)
    aim_bone_world(arm, "UpperArm.R", Vector((-0.36, -0.08, -0.93)))
    aim_bone_world(arm, "Forearm.R", Vector((-0.22, -0.22, -0.95)))
    aim_bone_world(arm, "Hand.R", Vector((-0.14, -0.20, -0.97)))
    # Lengan KIRI (sisi wadah, +X): siku buka keluar, lengan bawah mengarah ke tutup wadah di pinggul-belakang!
    aim_bone_world(arm, "UpperArm.L", Vector((0.52, 0.16, -0.84)))
    aim_bone_world(arm, "Forearm.L", Vector((-0.28, 0.08, -0.95)))
    aim_bone_world(arm, "Hand.L", Vector((-0.18, -0.05, -0.98)))
    # Kaki berdiri kokoh & sedikit terbuka
    aim_bone_world(arm, "Thigh.R", Vector((-0.08, -0.06, -0.995)))
    aim_bone_world(arm, "Shin.R", Vector((-0.04, 0.04, -0.998)))
    aim_bone_world(arm, "Thigh.L", Vector((0.09, 0.06, -0.994)))
    aim_bone_world(arm, "Shin.L", Vector((0.06, 0.08, -0.995)))
    key_all(1)

    # Frame 2: Pose_Melangkah (langkah maju mantap — kaki kanan maju, kaki kiri belakang, tangan kanan ayun bebas!)
    begin_frame(2)
    pb["Pelvis"].location = (0, 0, -0.045)
    aim_bone_world(arm, "Spine", Vector((0.02, -0.10, 0.994)))
    aim_bone_world(arm, "Chest", Vector((0.03, -0.10, 0.994)))
    aim_bone_world(arm, "Head", Vector((0.0, -0.04, 0.999)))
    # Kaki KANAN melangkah maju (-Y)
    aim_bone_world(arm, "Thigh.R", Vector((-0.06, -0.44, -0.896)))
    aim_bone_world(arm, "Shin.R", Vector((-0.04, -0.16, -0.986)))
    # Kaki KIRI mendorong ke belakang (+Y)
    aim_bone_world(arm, "Thigh.L", Vector((0.08, 0.34, -0.937)))
    aim_bone_world(arm, "Shin.L", Vector((0.06, 0.56, -0.826)))
    # Tangan KANAN (sisi bebas) mengayun ke depan-luar (-X, -Y)
    aim_bone_world(arm, "UpperArm.R", Vector((-0.44, -0.34, -0.831)))
    aim_bone_world(arm, "Forearm.R", Vector((-0.34, -0.52, -0.783)))
    aim_bone_world(arm, "Hand.R", Vector((-0.26, -0.50, -0.826)))
    # Tangan KIRI menahan dekat wadah bambu (+X, +Y)
    aim_bone_world(arm, "UpperArm.L", Vector((0.52, 0.24, -0.820)))
    aim_bone_world(arm, "Forearm.L", Vector((-0.28, 0.02, -0.960)))
    aim_bone_world(arm, "Hand.L", Vector((-0.20, -0.08, -0.976)))
    key_all(2)

    # Frame 3: Pose_Periksa (Memeriksa Pasien — tangan KANAN terbuka keluar kontur -X/-Y, tangan KIRI pada tutup wadah!)
    begin_frame(3)
    pb["Pelvis"].location = (0, 0, -0.055)
    aim_bone_world(arm, "Spine", Vector((-0.04, -0.24, 0.970)))
    aim_bone_world(arm, "Chest", Vector((-0.05, -0.26, 0.964)))
    aim_bone_world(arm, "Head", Vector((-0.04, -0.12, 0.992)))
    # Tangan KANAN (sisi bebas) menjulur jauh keluar-samping-depan (-X, -Y) KELUAR KONTUR BADAN!
    aim_bone_world(arm, "UpperArm.R", Vector((-0.68, -0.44, -0.586)))
    aim_bone_world(arm, "Forearm.R", Vector((-0.72, -0.58, -0.380)))
    aim_bone_world(arm, "Hand.R", Vector((-0.70, -0.64, -0.316)))
    # Tangan KIRI (sisi wadah) menekuk rapi membentuk celah segitiga & menyentuh tutup wadah bambu!
    aim_bone_world(arm, "UpperArm.L", Vector((0.60, 0.22, -0.769)))
    aim_bone_world(arm, "Forearm.L", Vector((-0.38, -0.04, -0.924)))
    aim_bone_world(arm, "Hand.L", Vector((-0.30, -0.12, -0.946)))
    # Kuda-kuda merawat mantap & lutut terpisah
    aim_bone_world(arm, "Thigh.R", Vector((-0.14, -0.28, -0.950)))
    aim_bone_world(arm, "Shin.R", Vector((-0.06, 0.14, -0.988)))
    aim_bone_world(arm, "Thigh.L", Vector((0.16, 0.12, -0.980)))
    aim_bone_world(arm, "Shin.L", Vector((0.08, 0.20, -0.976)))
    key_all(3)

    bpy.ops.object.mode_set(mode="OBJECT")
    bpy.context.scene.frame_set(0)
    return arm


def setup_light():
    light_data = bpy.data.lights.new(name="Sun_KiriAtas", type="SUN")
    light_data.energy = 3.2
    light_data.angle = math.radians(1.0)
    light_obj = bpy.data.objects.new(name="Sun_KiriAtas", object_data=light_data)
    bpy.context.collection.objects.link(light_obj)
    light_obj.rotation_euler = Euler((math.radians(46), math.radians(-16), math.radians(-35)), "XYZ")
    return light_obj


def render_quick_4view(arm):
    scene = bpy.context.scene
    cam_data = bpy.data.cameras.new("Cam_Preview")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = 2.18
    cam = bpy.data.objects.new("Cam_Preview", cam_data)
    bpy.context.collection.objects.link(cam)
    scene.camera = cam

    scene.render.resolution_x = 320
    scene.render.resolution_y = 420
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"

    scene.frame_set(0)
    views = [
        ("v1_depan", (0.0, -4.0, 0.94), (math.radians(90), 0.0, 0.0)),
        ("v2_samping_kiri", (4.0, 0.0, 0.94), (math.radians(90), 0.0, math.radians(90))),
        ("v3_samping_kanan", (-4.0, 0.0, 0.94), (math.radians(90), 0.0, math.radians(-90))),
        ("v4_belakang", (0.0, 4.0, 0.94), (math.radians(90), 0.0, math.radians(180))),
    ]
    for name, loc, rot in views:
        cam.location = loc
        cam.rotation_euler = rot
        scene.render.filepath = str(PREVIEW_DIR / f"{name}.png")
        bpy.ops.render.render(write_still=True)

    # Kamera serong depan-kanan (+X, -Y, +Z -> karakter menghadap serong kiri layar, persis seperti lembar 2D!)
    cam.location = (2.1, -3.5, 3.1)
    direction = Vector((0.0, 0.0, 0.90)) - cam.location
    cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    cam_data.ortho_scale = 2.40
    for frame, pname in [(1, "p1_diam"), (2, "p2_melangkah"), (3, "p3_periksa")]:
        scene.frame_set(frame)
        scene.render.filepath = str(PREVIEW_DIR / f"{pname}.png")
        bpy.ops.render.render(write_still=True)

    bpy.data.objects.remove(cam, do_unlink=True)
    scene.frame_set(1)


def main():
    clear_scene()
    setup_light()

    mat_outline = make_flat_material("M_Tinta_Outline", "#231815", backface_cull=True)
    mat_skin = make_toon_material("M_Kulit_Wira", "#E1A46B", "#B97546", threshold=0.32)
    mat_hair = make_toon_material("M_Rambut_Wira", "#3B2D26", "#231915", threshold=0.45)
    mat_sling = make_toon_material("M_Selempang_Kain", "#F1E8D5", "#C9BCA4", threshold=0.44)
    mat_wdihan = make_toon_material("M_Wdihan_Indigo", "#4A5268", "#2E3446", threshold=0.44)
    mat_sabuk = make_toon_material("M_Sabuk_Indigo", "#3C4356", "#252A38", threshold=0.44)
    mat_bamboo = make_toon_material("M_Wadah_Bambu", "#BA854B", "#86592B", threshold=0.44)
    mat_eye = make_eye_material("M_Mata_Stylized")

    body, eye_l, eye_r = append_stylized_male()
    body.data.materials.clear()
    body.data.materials.append(mat_skin)
    eye_l.data.materials.clear()
    eye_l.data.materials.append(mat_eye)
    eye_r.data.materials.clear()
    eye_r.data.materials.append(mat_eye)

    hair, bun, tie, brows = build_hair_and_bun(body, mat_hair, mat_sling)
    wdihan, sabuk, flap = build_wdihan_and_sash(body, mat_wdihan, mat_sabuk)
    sling = build_diagonal_sling(body, mat_sling)
    vessel, vessel_tie, vessel_tube = build_bamboo_vessel(mat_bamboo, mat_sling)

    add_ink_outline(body, mat_outline, thickness=0.017, vgroup_name="Outline_Mask")
    add_ink_outline(hair, mat_outline, thickness=0.016)
    add_ink_outline(bun, mat_outline, thickness=0.015)
    add_ink_outline(wdihan, mat_outline, thickness=0.017)
    add_ink_outline(sabuk, mat_outline, thickness=0.013)
    add_ink_outline(flap, mat_outline, thickness=0.011)
    add_ink_outline(sling, mat_outline, thickness=0.012)
    add_ink_outline(vessel, mat_outline, thickness=0.015)
    add_ink_outline(vessel_tube, mat_outline, thickness=0.010)

    arm = build_armature_and_skin(
        body=body,
        cloth_objs=[wdihan, sabuk, flap, sling],
        head_objs=[hair, bun, tie, eye_l, eye_r] + brows,
        vessel_objs=[vessel, vessel_tie, vessel_tube],
    )

    bpy.ops.wm.save_as_mainfile(filepath=str(OUT_BLEND))
    print(f"SAVED_BLEND: {OUT_BLEND}")
    render_quick_4view(arm)
    print("PREVIEW_RENDER_DONE")


if __name__ == "__main__":
    main()
