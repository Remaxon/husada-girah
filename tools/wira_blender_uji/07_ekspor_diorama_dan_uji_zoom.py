"""
07_ekspor_diorama_dan_uji_zoom.py
1. Mengekspor diorama mini Desa Dukuh Wates (`assets/uji_kamera_miring/diorama_desa_uji.glb`)
   untuk scene uji 3D terpisah di Godot 4.7 (Rumah Limasan 2 sisi + teras + kendi + jendela depan/samping,
   rumah tetangga, sumur + katrol, pagar bambu, bedeng herbal kunyit, rumpun bambu/pohon,
   jalan pertigaan, rumput, serta patung pembanding Mbok Sari & Mpu Bahula proporsi P1).
2. Merender perbandingan jarak zoom-in Kamera 2 (Azimut +40°, Elevasi 38°) memakai `wira_ravenswatch_p1.blend`:
   - 12% (86 px) vs 15% (108 px — Default Ravenswatch Zoom-In) vs 18% (130 px) + 15% Perspektif Sempit FOV 28°!

Husada Girah · 13 Desember 2026
"""

import math
import json
from pathlib import Path
import bpy
from mathutils import Vector

ROOT = Path(r"c:\Calon Arang\tools\wira_blender_uji")
BLEND_P1 = ROOT / "wira_ravenswatch_p1.blend"
OUT_ZOOM_DIR = ROOT / "uji_zoom_p1"
OUT_ZOOM_DIR.mkdir(parents=True, exist_ok=True)

GODOT_ASSET_DIR = Path(r"c:\Calon Arang\assets\uji_kamera_miring")
GODOT_ASSET_DIR.mkdir(parents=True, exist_ok=True)
OUT_DIORAMA_GLB = GODOT_ASSET_DIR / "diorama_desa_uji.glb"

DIORAMA_PALETTE = {
    "D_Rumput": ("#8B8E56", "#6D7242", 0.35, 0.0),
    "D_RumputTua": ("#727A48", "#586036", 0.35, 0.0),
    "D_Jalan": ("#BA9A6A", "#9B7C52", 0.35, 0.0),
    "D_TepiJalan": ("#A48458", "#836742", 0.35, 0.0),
    "D_Dinding": ("#DEC28F", "#A68958", 0.40, 1.0),
    "D_Kayu": ("#6E4828", "#442B16", 0.42, 1.0),
    "D_Atap": ("#C67A38", "#874C1E", 0.40, 1.0),
    "D_Pintu": ("#3B2416", "#25150C", 0.45, 0.0),
    "D_KainMerah": ("#B73828", "#7A2016", 0.42, 0.7),
    "D_Batu": ("#A49E92", "#6E6A60", 0.42, 1.0),
    "D_Air": ("#34646D", "#24474E", 0.40, 0.0),
    "D_Bambu": ("#688246", "#42552B", 0.42, 0.8),
    "D_Daun": ("#4E773D", "#2E4D24", 0.42, 1.0),
    "D_Herbal": ("#6FA34B", "#466E2E", 0.42, 0.8),
    "D_BungaKunyit": ("#E6B438", "#B58620", 0.42, 0.5),
    "D_VKulit": ("#D4A276", "#9E704D", 0.42, 0.8),
    "D_VKain": ("#7A5260", "#4E323D", 0.42, 1.0),
    "D_BahulaKain": ("#3E3A47", "#25222C", 0.42, 1.0),
    "D_BahulaIkat": ("#B0432D", "#782A1B", 0.42, 0.6),
    "D_VRambut": ("#2C211D", "#1A1310", 0.45, 1.0),
    "D_ApiObor": ("#F5B942", "#D97A24", 0.30, 0.0),
}


def srgb_to_linear(hex_str: str):
    h = hex_str.lstrip("#")
    r, g, b = [int(h[i : i + 2], 16) / 255.0 for i in (0, 2, 4)]
    def conv(c):
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    return (conv(r), conv(g), conv(b), 1.0)


def make_toon_mat(name: str, lit_hex: str, sh_hex: str, thr: float = 0.42):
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
    emis.inputs["Strength"].default_value = 1.0
    nt.links.new(emis.outputs["Emission"], out.inputs["Surface"])
    return mat


def add_outline(obj, outline_mat, thickness=0.025):
    obj.data.materials.append(outline_mat)
    mod = obj.modifiers.new("DioramaOutline", "SOLIDIFY")
    mod.thickness = thickness
    mod.offset = 1.0
    mod.use_flip_normals = True
    mod.use_even_offset = False
    mod.material_offset = len(obj.data.materials) - 1


def build_diorama_objects(mats, m_ink=None):
    objs = []

    def reg(o, mat_name, thick=0.0):
        o.data.materials.clear()
        o.data.materials.append(mats[mat_name])
        o["outline_w"] = DIORAMA_PALETTE[mat_name][3]
        if m_ink and thick > 0.0:
            add_outline(o, m_ink, thick)
        objs.append(o)
        return o

    def box(name, loc, scale, mat_name, rot_z=0.0, thick=0.0):
        bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc, rotation=(0, 0, rot_z))
        o = bpy.context.active_object
        o.name = name
        o.scale = scale
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
        return reg(o, mat_name, thick)

    def cyl(name, loc, r, h, mat_name, verts=20, thick=0.0):
        bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=r, depth=h, location=loc)
        o = bpy.context.active_object
        o.name = name
        return reg(o, mat_name, thick)

    # 1. Tanah & jalan pertigaan
    bpy.ops.mesh.primitive_plane_add(size=48.0, location=(0, 0, -0.012))
    reg(bpy.context.active_object, "D_Rumput")
    bpy.context.active_object.name = "Tanah_Rumput"

    bpy.ops.mesh.primitive_plane_add(size=1.0, location=(0.2, 1.5, -0.005))
    r1 = bpy.context.active_object
    r1.name = "Jalan_NS"
    r1.scale = (3.4, 38.0, 1.0)
    bpy.ops.object.transform_apply(scale=True)
    reg(r1, "D_Jalan")

    bpy.ops.mesh.primitive_plane_add(size=1.0, location=(-1.2, -0.6, -0.003))
    r2 = bpy.context.active_object
    r2.name = "Jalan_EW"
    r2.scale = (32.0, 3.0, 1.0)
    bpy.ops.object.transform_apply(scale=True)
    reg(r2, "D_Jalan")

    for idx, (px, py, sx, sy) in enumerate([
        (-5.5, -3.2, 3.2, 2.0), (5.0, -2.6, 2.8, 2.2), (5.4, 4.6, 3.6, 2.8), (-6.4, 5.4, 3.4, 2.6)
    ]):
        bpy.ops.mesh.primitive_plane_add(size=1.0, location=(px, py, -0.008))
        p = bpy.context.active_object
        p.name = f"Rumput_Tua_{idx}"
        p.scale = (sx, sy, 1.0)
        bpy.ops.object.transform_apply(scale=True)
        reg(p, "D_RumputTua")

    # 2. Rumah Limasan Mbok Sari (x=-3.3, y=3.1) — 2 sisi detail lengkap
    hx, hy = -3.3, 3.1
    box("Rumah1_Pondasi", (hx, hy, 0.16), (4.2, 3.3, 0.32), "D_Batu", thick=0.024)
    box("Rumah1_Tangga", (hx + 0.35, hy - 1.85, 0.10), (1.35, 0.55, 0.20), "D_Batu", thick=0.018)
    box("Rumah1_Dinding", (hx, hy, 1.48), (3.8, 2.9, 2.35), "D_Dinding", thick=0.028)
    for sx in (-1.92, 1.92):
        for sy in (-1.47, 1.47):
            box(f"Rumah1_Tiang_{sx}_{sy}", (hx + sx, hy + sy, 1.48), (0.16, 0.16, 2.40), "D_Kayu")
    box("Rumah1_Pintu", (hx + 0.35, hy - 1.47, 1.24), (1.02, 0.08, 1.86), "D_Pintu")
    box("Rumah1_Kusen", (hx + 0.35, hy - 1.49, 2.20), (1.18, 0.12, 0.12), "D_Kayu")
    box("Rumah1_KainMerah", (hx + 0.72, hy - 1.52, 1.48), (0.28, 0.05, 0.85), "D_KainMerah")
    box("Rumah1_JendelaDepan", (hx - 0.95, hy - 1.47, 1.45), (0.85, 0.08, 0.78), "D_Pintu")
    for bx in (-0.24, 0.0, 0.24):
        box(f"Rumah1_JerujiD_{bx}", (hx - 0.95 + bx, hy - 1.50, 1.45), (0.06, 0.06, 0.76), "D_Kayu")
    box("Rumah1_JendelaSamping", (hx + 1.92, hy - 0.15, 1.50), (0.08, 0.92, 0.76), "D_Pintu")
    for by in (-0.24, 0.0, 0.24):
        box(f"Rumah1_JerujiS_{by}", (hx + 1.95, hy - 0.15 + by, 1.50), (0.06, 0.06, 0.74), "D_Kayu")
    box("Rumah1_RakSamping", (hx + 2.08, hy + 0.85, 0.45), (0.38, 0.95, 0.10), "D_Kayu", thick=0.015)
    cyl("Rumah1_Kendi1", (hx + 1.35, hy - 1.72, 0.45), 0.19, 0.36, "D_Atap", thick=0.015)
    cyl("Rumah1_Kendi2", (hx + 1.68, hy - 1.66, 0.38), 0.14, 0.26, "D_Atap", thick=0.015)
    # Tiang Obor Teras
    cyl("Obor_Tiang", (hx + 2.15, hy - 1.85, 0.82), 0.055, 1.64, "D_Bambu", verts=10)
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1, radius=0.14, location=(hx + 2.15, hy - 1.85, 1.74))
    fl_o = bpy.context.active_object
    fl_o.name = "Obor_Api"
    fl_o.scale = (0.85, 0.85, 1.35)
    bpy.ops.object.transform_apply(scale=True)
    reg(fl_o, "D_ApiObor")

    bpy.ops.mesh.primitive_cone_add(
        vertices=4, radius1=3.55, radius2=1.05, depth=1.65,
        location=(hx, hy, 3.45), rotation=(0, 0, math.radians(45))
    )
    roof = bpy.context.active_object
    roof.name = "Rumah1_Atap"
    bpy.ops.object.transform_apply(rotation=True)
    roof.scale = (1.16, 0.90, 1.0)
    bpy.ops.object.transform_apply(scale=True)
    reg(roof, "D_Atap", thick=0.032)
    box("Rumah1_Bubungan", (hx, hy, 4.30), (1.75, 0.24, 0.22), "D_Kayu", thick=0.018)

    # 3. Rumah Tetangga (x=4.6, y=7.6)
    h2x, h2y = 4.6, 7.6
    box("Rumah2_Pondasi", (h2x, h2y, 0.14), (4.0, 3.2, 0.28), "D_Batu", thick=0.022)
    box("Rumah2_Dinding", (h2x, h2y, 1.40), (3.6, 2.8, 2.30), "D_Dinding", thick=0.028)
    box("Rumah2_Pintu", (h2x - 1.82, h2y - 0.15, 1.18), (0.08, 0.96, 1.82), "D_Pintu")
    bpy.ops.mesh.primitive_cone_add(
        vertices=4, radius1=3.3, radius2=0.95, depth=1.55,
        location=(h2x, h2y, 3.30), rotation=(0, 0, math.radians(45))
    )
    r2o = bpy.context.active_object
    r2o.name = "Rumah2_Atap"
    bpy.ops.object.transform_apply(rotation=True)
    r2o.scale = (1.12, 0.88, 1.0)
    bpy.ops.object.transform_apply(scale=True)
    reg(r2o, "D_Atap", thick=0.030)

    # 4. Sumur batu + katrol (x=3.1, y=2.1)
    wx, wy = 3.1, 2.1
    cyl("Sumur_Batu", (wx, wy, 0.34), 0.72, 0.68, "D_Batu", verts=24, thick=0.022)
    cyl("Sumur_Air", (wx, wy, 0.67), 0.56, 0.04, "D_Air", verts=24)
    for sx in (-0.74, 0.74):
        box(f"Sumur_Tiang_{sx}", (wx + sx, wy, 0.98), (0.12, 0.12, 1.96), "D_Kayu", thick=0.014)
    box("Sumur_Palang", (wx, wy, 1.92), (1.76, 0.14, 0.14), "D_Kayu", thick=0.014)

    # 5. Pagar bambu tepi timur jalan
    for i in range(6):
        fy = -3.8 + i * 0.95
        cyl(f"Pagar_Tiang_{i}", (2.55, fy, 0.48), 0.055, 0.96, "D_Bambu", verts=10)
    box("Pagar_Palang1", (2.55, -1.4, 0.32), (0.06, 4.9, 0.07), "D_Bambu")
    box("Pagar_Palang2", (2.55, -1.4, 0.68), (0.06, 4.9, 0.07), "D_Bambu")

    # 6. Bedeng herbal kunyit (x=-2.2, y=-2.5)
    kx, ky = -2.2, -2.5
    box("Herbal_Bedeng", (kx, ky, 0.06), (1.55, 0.95, 0.12), "D_TepiJalan", thick=0.014)
    for idx, (dx, dy) in enumerate([(-0.42, -0.18), (0.0, 0.14), (0.42, -0.12), (-0.18, 0.22), (0.35, 0.22)]):
        bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=0.22, location=(kx + dx, ky + dy, 0.26))
        h = bpy.context.active_object
        h.name = f"Herbal_Daun_{idx}"
        h.scale = (1.1, 1.1, 0.72)
        bpy.ops.object.transform_apply(scale=True)
        reg(h, "D_Herbal", thick=0.014)
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1, radius=0.10, location=(kx + 0.02, ky + 0.14, 0.44))
    fl = bpy.context.active_object
    fl.name = "Herbal_Bunga"
    reg(fl, "D_BungaKunyit")

    # 7. Rumpun bambu & pohon tropis latar
    bamboo_spots = [(-6.4, 3.8), (-6.0, 4.6), (-5.5, 4.2), (1.8, 6.8), (2.5, 7.5), (-1.2, 8.8), (-2.1, 8.2), (-5.2, -2.8)]
    for idx, (bx, by) in enumerate(bamboo_spots):
        h_stalk = 3.8 + (idx % 3) * 0.65
        cyl(f"Bambu_Batang_{idx}", (bx, by, h_stalk * 0.5), 0.085, h_stalk, "D_Bambu", verts=10)
        bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=0.95, location=(bx, by, h_stalk + 0.25))
        can = bpy.context.active_object
        can.name = f"Bambu_Tajuk_{idx}"
        can.scale = (1.15, 1.05, 0.75)
        bpy.ops.object.transform_apply(scale=True)
        reg(can, "D_Daun", thick=0.022)

    # 8. Pembanding warga: Mbok Sari (dekat tangga rumah: x=-2.25, y=0.95, tinggi ~1.70m / ~6.1 kepala)
    vx, vy = -2.25, 0.95
    cyl("MbokSari_Kain", (vx, vy, 0.56), 0.21, 1.02, "D_VKain", verts=16, thick=0.015)
    cyl("MbokSari_Badan", (vx, vy, 1.22), 0.17, 0.42, "D_VKulit", verts=16, thick=0.015)
    bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=12, radius=0.145, location=(vx, vy, 1.56))
    vh = bpy.context.active_object
    vh.name = "MbokSari_Kepala"
    reg(vh, "D_VKulit", thick=0.014)
    bpy.ops.mesh.primitive_uv_sphere_add(segments=14, ring_count=10, radius=0.15, location=(vx, vy + 0.025, 1.60))
    vr = bpy.context.active_object
    vr.name = "MbokSari_Rambut"
    reg(vr, "D_VRambut", thick=0.012)

    # 9. Pembanding Mpu Bahula (dekat sumur: x=1.95, y=2.65, tinggi ~1.92m / ~6.4 kepala lebih tegap)
    mx, my = 1.95, 2.65
    cyl("Bahula_Kain", (mx, my, 0.56), 0.23, 1.02, "D_BahulaKain", verts=16, thick=0.016)
    cyl("Bahula_Badan", (mx, my, 1.30), 0.22, 0.54, "D_VKulit", verts=16, thick=0.016)
    box("Bahula_SabukDada", (mx, my, 1.32), (0.48, 0.48, 0.14), "D_BahulaIkat", rot_z=math.radians(30), thick=0.012)
    bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=12, radius=0.155, location=(mx, my, 1.74))
    bh = bpy.context.active_object
    bh.name = "Bahula_Kepala"
    reg(bh, "D_VKulit", thick=0.015)
    bpy.ops.mesh.primitive_uv_sphere_add(segments=14, ring_count=10, radius=0.16, location=(mx, my + 0.02, 1.78))
    br = bpy.context.active_object
    br.name = "Bahula_Rambut"
    reg(br, "D_VRambut", thick=0.013)
    cyl("Bahula_Kuncir", (mx, my + 0.04, 1.97), 0.055, 0.16, "D_VRambut", verts=12, thick=0.010)

    return objs


def export_diorama_glb():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    mats = {}
    for k, (lit_hex, _sh, _thr, _ow) in DIORAMA_PALETTE.items():
        mat = bpy.data.materials.new(name=k)
        mat.use_nodes = True
        nt = mat.node_tree
        nt.nodes.clear()
        out = nt.nodes.new("ShaderNodeOutputMaterial")
        bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
        bsdf.inputs["Base Color"].default_value = srgb_to_linear(lit_hex)
        bsdf.inputs["Roughness"].default_value = 0.94
        if "Specular IOR Level" in bsdf.inputs:
            bsdf.inputs["Specular IOR Level"].default_value = 0.04
        nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
        mats[k] = mat

    objs = build_diorama_objects(mats, m_ink=None)
    # Bakar outline_w ke vertex color COLOR_0 tiap objek diorama!
    for o in objs:
        if o.type != "MESH":
            continue
        mesh = o.data
        while len(mesh.color_attributes) > 0:
            mesh.color_attributes.remove(mesh.color_attributes[0])
        ca = mesh.color_attributes.new(name="Color", type="BYTE_COLOR", domain="POINT")
        w = float(o.get("outline_w", 0.0))
        for v in mesh.vertices:
            ca.data[v.index].color = (w, w, w, 1.0)
        mesh.color_attributes.active_color = ca
        mesh.color_attributes.render_color_index = 0
        mesh.update()

    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.export_scene.gltf(
        filepath=str(OUT_DIORAMA_GLB),
        export_format="GLB",
        use_selection=True,
        export_yup=True,
        export_apply=True,
        export_materials="EXPORT",
        export_vertex_color="ACTIVE",
        export_all_vertex_colors=True,
        export_attributes=True,
    )
    print(f"EXPORTED_DIORAMA_GLB: {OUT_DIORAMA_GLB} ({OUT_DIORAMA_GLB.stat().st_size} bytes)")


def measure_wira_height_px(scene, cam_obj, wira_objs, res_y=720) -> int:
    bpy.context.view_layer.update()
    deps = bpy.context.evaluated_depsgraph_get()
    from bpy_extras.object_utils import world_to_camera_view
    ys = []
    for o in wira_objs:
        if o.type != "MESH":
            continue
        eo = o.evaluated_get(deps)
        for corner in eo.bound_box:
            co = world_to_camera_view(scene, cam_obj, eo.matrix_world @ Vector(corner))
            ys.append(co.y)
    return int(round((max(ys) - min(ys)) * res_y)) if ys else 0


def render_zoom_in_comparison():
    """Render pembanding zoom-in (12% vs 15% vs 18% + 15% Persp FOV 28°) pada Kamera 2 (+40° azimut, 38° elevasi)."""
    bpy.ops.wm.open_mainfile(filepath=str(BLEND_P1))
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.resolution_x = 1280
    scene.render.resolution_y = 720
    scene.render.film_transparent = False
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGB"

    rig = bpy.data.objects["Wira_Rig"]
    wira_meshes = [o for o in bpy.data.objects if o.type == "MESH"]
    # Pose Jalan langkah mantap atau Diam — pakai Diam + hadap sedikit ke jalan
    act_diam = bpy.data.actions.get("Diam")
    if act_diam:
        rig.animation_data.action = act_diam
    scene.frame_set(0)
    rig.rotation_euler = (0.0, 0.0, math.radians(24.0))

    # Tambah diorama toon
    m_ink = make_flat_mat("M_Ink_Diorama", "#231815", backface_cull=True)
    mats = {k: make_toon_mat(k, v[0], v[1], v[2]) for k, v in DIORAMA_PALETTE.items()}
    build_diorama_objects(mats, m_ink=m_ink)

    # Bayangan kontak Wira
    m_sh = make_flat_mat("D_Bayangan", "#5E513B")
    bpy.ops.mesh.primitive_cylinder_add(vertices=28, radius=0.40, depth=0.008, location=(0, 0, 0.006))
    bpy.context.active_object.data.materials.append(m_sh)

    # Kamera & matahari relatif kiri-atas
    bpy.ops.object.camera_add()
    cam = bpy.context.active_object
    scene.camera = cam

    sun = next((o for o in bpy.data.objects if o.type == "LIGHT"), None)
    if sun is None:
        bpy.ops.object.light_add(type="SUN", location=(4, -4, 8))
        sun = bpy.context.active_object
    sun.data.energy = 3.2
    sun.data.use_shadow = False

    az = math.radians(40.0)
    elev = math.radians(38.0)
    target = Vector((-0.30, 0.85, 0.90))
    dir_cam = Vector((math.cos(elev) * math.sin(az), -math.cos(elev) * math.cos(az), math.sin(elev))).normalized()

    cam.location = target + dir_cam * 20.0
    cam.rotation_euler = (target - cam.location).to_track_quat("-Z", "Y").to_euler()
    # Matahari kiri-atas relatif terhadap kamera (+40°)
    sun.rotation_euler = (math.radians(42.0), 0.0, math.radians(-5.0))

    meta = {}
    for pct, target_px, fname in [
        (12, 86, "zoom_12pct_86px.png"),
        (15, 108, "zoom_15pct_108px_default.png"),
        (18, 130, "zoom_18pct_130px.png"),
    ]:
        cam.data.type = "ORTHO"
        cam.data.sensor_fit = "VERTICAL"
        scale = 12.0
        for _ in range(8):
            cam.data.ortho_scale = scale
            h = measure_wira_height_px(scene, cam, wira_meshes, 720)
            if h > 0:
                scale *= (h / float(target_px))
        cam.data.ortho_scale = round(scale, 4)
        h_final = measure_wira_height_px(scene, cam, wira_meshes, 720)
        scene.render.filepath = str(OUT_ZOOM_DIR / fname)
        bpy.ops.render.render(write_still=True)
        meta[f"ortho_{pct}pct"] = {"ortho_y": cam.data.ortho_scale, "wira_px": h_final}

    # Bonus: 15% Perspektif Sempit FOV 28° (nuansa Ravenswatch 3D asli!)
    cam.data.type = "PERSP"
    cam.data.sensor_fit = "VERTICAL"
    cam.data.lens_unit = "FOV"
    cam.data.angle = math.radians(28.0)
    dist = 24.0
    for _ in range(8):
        cam.location = target + dir_cam * dist
        cam.rotation_euler = (target - cam.location).to_track_quat("-Z", "Y").to_euler()
        h = measure_wira_height_px(scene, cam, wira_meshes, 720)
        if h > 0:
            dist *= (h / 108.0)
    h_p = measure_wira_height_px(scene, cam, wira_meshes, 720)
    scene.render.filepath = str(OUT_ZOOM_DIR / "zoom_15pct_persp28.png")
    bpy.ops.render.render(write_still=True)
    meta["persp28_15pct"] = {"dist_m": round(dist, 2), "wira_px": h_p}

    (OUT_ZOOM_DIR / "meta_zoom_p1.json").write_text(json.dumps(meta, indent=2), encoding="utf-8")
    print("ZOOM_P1_DONE:", json.dumps(meta))


def main():
    export_diorama_glb()
    render_zoom_in_comparison()


if __name__ == "__main__":
    main()
