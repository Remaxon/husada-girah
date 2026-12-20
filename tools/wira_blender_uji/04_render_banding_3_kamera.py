"""
04_render_banding_3_kamera.py
Membuat 1 papan perbandingan visual langsung 3 sudut kamera pada diorama desa Jawa
(Rumah Limasan 2 sisi, teras, pintu+jendela, sumur, jalan pertigaan, kebun herbal,
rumpun bambu, warga pembanding, dan Tabib Wira dari `wira_jalur1.blend` tanpa mengubah berkas master):

  1. Kamera 1 — Top-Down Lurus 3/4 (Azimut 0°, Elevasi 35°, Ortografis, Wira = 12% / 86 px)
     Gaya Cult of the Lamb / Children of Morta / Peta Stage 1 Dukuh Wates saat ini.
  2. Kamera 2 — Miring / Serong Diagonal (Azimut +40°, Elevasi 38°, Ortografis, Wira = 12% / 86 px)
     Gaya Hades & Ravenswatch (rumah terlihat 2 sisi dinding, jalan mengalir diagonal).
  3. Kamera 3 — POV Belakang Bahu (Third-Person Perspektif FOV 48°, belakang-kanan Wira)
     Gaya Ghost of Tsushima / Zelda BotW (kamera rendah di belakang punggung Wira).

Keluaran:
  - tools/wira_blender_uji/uji_3kamera/cam1_lurus_34.png
  - tools/wira_blender_uji/uji_3kamera/cam2_miring_hades_ravenswatch.png
  - tools/wira_blender_uji/uji_3kamera/cam3_pov_belakang.png
  - tools/wira_blender_uji/uji_3kamera/cam2b_miring_perspektif.png (pembanding tambahan perspektif sempit)
  - tools/wira_blender_uji/uji_3kamera/meta_3kamera.json

Husada Girah · 13 Desember 2026
"""

import math
import json
from pathlib import Path
import bpy
from mathutils import Vector

ROOT = Path(r"c:\Calon Arang\tools\wira_blender_uji")
BLEND_PATH = ROOT / "wira_jalur1.blend"
OUT_DIR = ROOT / "uji_3kamera"
OUT_DIR.mkdir(parents=True, exist_ok=True)


def srgb_to_linear(hex_str: str):
    h = hex_str.lstrip("#")
    r, g, b = [int(h[i : i + 2], 16) / 255.0 for i in (0, 2, 4)]
    def conv(c):
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    return (conv(r), conv(g), conv(b), 1.0)


def make_flat_mat(name: str, hex_str: str):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    emis = nt.nodes.new("ShaderNodeEmission")
    emis.inputs["Color"].default_value = srgb_to_linear(hex_str)
    emis.inputs["Strength"].default_value = 1.0
    nt.links.new(emis.outputs["Emission"], out.inputs["Surface"])
    return mat


def make_toon_mat(name: str, lit_hex: str, sh_hex: str, thr: float = 0.43):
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


def make_outline_mat(name: str = "M_Garis_Diorama", hex_str: str = "#231815"):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    mat.use_backface_culling = True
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
    mod = obj.modifiers.new("InkOutline", "SOLIDIFY")
    mod.thickness = thickness
    mod.offset = 1.0
    mod.use_flip_normals = True
    mod.use_even_offset = False
    mod.material_offset = len(obj.data.materials) - 1


def add_box(name, loc, scale, mat, rot_z=0.0, outline_mat=None, thick=0.025):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc, rotation=(0, 0, rot_z))
    o = bpy.context.active_object
    o.name = name
    o.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    o.data.materials.append(mat)
    if outline_mat:
        add_outline(o, outline_mat, thick)
    return o


def add_cyl(name, loc, radius, depth, mat, verts=24, rot=(0, 0, 0), outline_mat=None, thick=0.02):
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=radius, depth=depth, location=loc, rotation=rot)
    o = bpy.context.active_object
    o.name = name
    o.data.materials.append(mat)
    if outline_mat:
        add_outline(o, outline_mat, thick)
    return o


def build_dukuh_wates_diorama():
    """Bangun diorama mini Dukuh Wates agar perbedaan 3 kamera tampak dramatis & jujur."""
    objs = []
    m_ink = make_outline_mat()
    m_grass = make_flat_mat("D_Rumput", "#8B8E56")
    m_grass_hi = make_flat_mat("D_RumputTua", "#737A48")
    m_road = make_flat_mat("D_Jalan", "#BA9A6A")
    m_road_edge = make_flat_mat("D_TepiJalan", "#A48458")
    m_wall = make_toon_mat("D_Dinding", "#DEC28F", "#A48858", 0.40)
    m_wood = make_toon_mat("D_Kayu", "#6F4929", "#462D18", 0.42)
    m_roof = make_toon_mat("D_Atap", "#C67B39", "#874D1E", 0.40)
    m_door = make_flat_mat("D_Pintu", "#3C2416")
    m_cloth_red = make_toon_mat("D_KainMerah", "#B73828", "#7B2118", 0.42)
    m_stone = make_toon_mat("D_Batu", "#A49E92", "#6F6B62", 0.42)
    m_water = make_flat_mat("D_Air", "#34646D")
    m_bamboo = make_toon_mat("D_Bambu", "#6A8247", "#43562B", 0.42)
    m_leaf = make_toon_mat("D_Daun", "#4E773D", "#2E4C24", 0.42)
    m_herb = make_toon_mat("D_Herbal", "#6FA34B", "#466E2E", 0.42)
    m_flower = make_flat_mat("D_BungaKunyit", "#E6B438")
    m_shadow = make_flat_mat("D_Bayangan", "#5E513B")

    # 1. Tanah rumput luas + langit hangat sore (untuk POV belakang yang melihat horizon!)
    bpy.ops.mesh.primitive_plane_add(size=80.0, location=(0, 0, -0.01))
    gr = bpy.context.active_object
    gr.name = "D_TanahRumput"
    gr.data.materials.append(m_grass)
    objs.append(gr)

    # Jalan pertigaan (Utara-Selatan + cabang Barat-Timur di depan rumah)
    bpy.ops.mesh.primitive_plane_add(size=1.0, location=(0.2, 2.0, -0.004))
    r1 = bpy.context.active_object
    r1.name = "D_Jalan_NS"
    r1.scale = (3.4, 42.0, 1.0)
    r1.data.materials.append(m_road)
    objs.append(r1)

    bpy.ops.mesh.primitive_plane_add(size=1.0, location=(-1.5, -0.6, -0.003))
    r2 = bpy.context.active_object
    r2.name = "D_Jalan_EW"
    r2.scale = (34.0, 3.0, 1.0)
    r2.data.materials.append(m_road)
    objs.append(r2)

    # Pemanis tekstur tanah (petak rumput & batu jalan)
    for idx, (px, py, sx, sy) in enumerate([
        (-5.5, -3.2, 3.0, 1.8), (4.8, -2.5, 2.6, 2.2), (5.2, 4.5, 3.4, 2.6),
        (-6.2, 5.2, 3.2, 2.4), (0.2, 11.0, 14.0, 6.0)
    ]):
        bpy.ops.mesh.primitive_plane_add(size=1.0, location=(px, py, -0.007))
        p = bpy.context.active_object
        p.name = f"D_Patch_{idx}"
        p.scale = (sx, sy, 1.0)
        p.data.materials.append(m_grass_hi)
        objs.append(p)

    # 2. Rumah Jawa Limasan (kiri-utara: pusat x=-3.3, y=3.1) — PUNYA DETAIL DEPAN + SAMPING KANAN!
    hx, hy = -3.3, 3.1
    # Umpak / pondasi batu
    objs.append(add_box("D_Pondasi", (hx, hy, 0.16), (4.2, 3.3, 0.32), m_stone, outline_mat=m_ink, thick=0.025))
    # Tangga depan (sisi Selatan)
    objs.append(add_box("D_Tangga", (hx + 0.35, hy - 1.85, 0.10), (1.35, 0.55, 0.20), m_stone, outline_mat=m_ink, thick=0.02))
    # Badan dinding rumah
    objs.append(add_box("D_DindingRumah", (hx, hy, 1.48), (3.8, 2.9, 2.35), m_wall, outline_mat=m_ink, thick=0.03))
    # Tiang kayu sudut (4 sudut + rangka atas)
    for sx in (-1.92, 1.92):
        for sy in (-1.47, 1.47):
            objs.append(add_box(f"D_Tiang_{sx}_{sy}", (hx + sx, hy + sy, 1.48), (0.16, 0.16, 2.40), m_wood))
    # Pintu depan (Selatan) + kain merah tipis khas rumah Mbok Sari
    objs.append(add_box("D_PintuDepan", (hx + 0.35, hy - 1.47, 1.24), (1.02, 0.08, 1.86), m_door))
    objs.append(add_box("D_KusenPintu", (hx + 0.35, hy - 1.49, 2.20), (1.18, 0.12, 0.12), m_wood))
    objs.append(add_box("D_KainPintu", (hx + 0.72, hy - 1.52, 1.48), (0.28, 0.05, 0.85), m_cloth_red))
    # Jendela jeruji di dinding DEPAN (Selatan-kiri)
    objs.append(add_box("D_JendelaDepan", (hx - 0.95, hy - 1.47, 1.45), (0.85, 0.08, 0.78), m_door))
    for bx in (-0.24, 0.0, 0.24):
        objs.append(add_box(f"D_JerujiD_{bx}", (hx - 0.95 + bx, hy - 1.50, 1.45), (0.06, 0.06, 0.76), m_wood))
    # Jendela & rak kayu di dinding SAMPING KANAN (Timur — HANYA TERLIHAT DI KAMERA MIRING & POV!)
    objs.append(add_box("D_JendelaSamping", (hx + 1.92, hy - 0.15, 1.50), (0.08, 0.92, 0.76), m_door))
    for by in (-0.24, 0.0, 0.24):
        objs.append(add_box(f"D_JerujiS_{by}", (hx + 1.95, hy - 0.15 + by, 1.50), (0.06, 0.06, 0.74), m_wood))
    objs.append(add_box("D_RakSamping", (hx + 2.08, hy + 0.85, 0.45), (0.38, 0.95, 0.10), m_wood, outline_mat=m_ink, thick=0.015))
    # Kendi tanah liat di teras
    objs.append(add_cyl("D_Kendi1", (hx + 1.35, hy - 1.72, 0.45), 0.19, 0.36, m_roof, outline_mat=m_ink, thick=0.015))
    objs.append(add_cyl("D_Kendi2", (hx + 1.68, hy - 1.66, 0.38), 0.14, 0.26, m_roof, outline_mat=m_ink, thick=0.015))
    # Atap Limasan berundak (apply rotasi dulu baru skala agar simetris murni!)
    bpy.ops.mesh.primitive_cone_add(
        vertices=4, radius1=3.55, radius2=1.05, depth=1.65,
        location=(hx, hy, 3.45), rotation=(0, 0, math.radians(45))
    )
    roof = bpy.context.active_object
    roof.name = "D_AtapLimasan"
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=False)
    roof.scale = (1.16, 0.90, 1.0)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    roof.data.materials.append(m_roof)
    add_outline(roof, m_ink, 0.035)
    objs.append(roof)
    objs.append(add_box("D_Bubungan", (hx, hy, 4.30), (1.75, 0.24, 0.22), m_wood, outline_mat=m_ink, thick=0.02))

    # 3. Rumah kedua jauh di utara-kanan (x=4.6, y=8.5) — penting untuk latar POV belakang & serong!
    h2x, h2y = 4.6, 8.2
    objs.append(add_box("D_Rumah2_Dinding", (h2x, h2y, 1.35), (3.6, 2.8, 2.3), m_wall, outline_mat=m_ink, thick=0.03))
    objs.append(add_box("D_Rumah2_Pintu", (h2x - 1.82, h2y - 0.2, 1.15), (0.08, 0.95, 1.80), m_door))
    bpy.ops.mesh.primitive_cone_add(
        vertices=4, radius1=3.3, radius2=0.95, depth=1.55,
        location=(h2x, h2y, 3.25), rotation=(0, 0, math.radians(45))
    )
    r2o = bpy.context.active_object
    r2o.name = "D_Rumah2_Atap"
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=False)
    r2o.scale = (1.12, 0.88, 1.0)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    r2o.data.materials.append(m_roof)
    add_outline(r2o, m_ink, 0.035)
    objs.append(r2o)

    # 4. Sumur batu + katrol (kanan-utara jalan: x=3.1, y=2.1)
    wx, wy = 3.1, 2.1
    objs.append(add_cyl("D_SumurBatu", (wx, wy, 0.34), 0.72, 0.68, m_stone, verts=28, outline_mat=m_ink, thick=0.025))
    objs.append(add_cyl("D_SumurAir", (wx, wy, 0.67), 0.56, 0.04, m_water, verts=28))
    for sx in (-0.74, 0.74):
        objs.append(add_box(f"D_TiangSumur_{sx}", (wx + sx, wy, 0.98), (0.12, 0.12, 1.96), m_wood, outline_mat=m_ink, thick=0.015))
    objs.append(add_box("D_PalangSumur", (wx, wy, 1.92), (1.76, 0.14, 0.14), m_wood, outline_mat=m_ink, thick=0.015))

    # 5. Pagar bambu sepanjang tepi timur jalan & belakang rumah (memperjelas arah grid dunia!)
    for i in range(6):
        fy = -3.8 + i * 0.95
        objs.append(add_cyl(f"D_PagarTiang_{i}", (2.55, fy, 0.48), 0.055, 0.96, m_bamboo))
    objs.append(add_box("D_PagarPalang1", (2.55, -1.4, 0.32), (0.06, 4.9, 0.07), m_bamboo))
    objs.append(add_box("D_PagarPalang2", (2.55, -1.4, 0.68), (0.06, 4.9, 0.07), m_bamboo))

    # 6. Petak herbal kunyit di pinggir kiri jalan (uji keterbacaan objek lantai di ke-3 kamera!)
    kx, ky = -2.2, -2.5
    objs.append(add_box("D_BedengHerbal", (kx, ky, 0.06), (1.55, 0.95, 0.12), m_road_edge, outline_mat=m_ink, thick=0.015))
    for dx, dy in [(-0.42, -0.18), (0.0, 0.14), (0.42, -0.12), (-0.18, 0.22), (0.35, 0.22)]:
        bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=0.22, location=(kx + dx, ky + dy, 0.26))
        h = bpy.context.active_object
        h.scale = (1.1, 1.1, 0.72)
        bpy.ops.object.transform_apply(scale=True)
        h.data.materials.append(m_herb)
        add_outline(h, m_ink, 0.015)
        objs.append(h)
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1, radius=0.10, location=(kx + 0.02, ky + 0.14, 0.44))
    fl = bpy.context.active_object
    fl.data.materials.append(m_flower)
    objs.append(fl)

    # 7. Rumpun bambu & pohon latar (kiri-belakang & utara jalan)
    bamboo_spots = [(-6.4, 3.8), (-6.0, 4.6), (-5.5, 4.2), (1.8, 7.2), (2.4, 7.8), (-1.2, 9.2), (-2.1, 8.6)]
    for idx, (bx, by) in enumerate(bamboo_spots):
        h_stalk = 3.8 + (idx % 3) * 0.7
        objs.append(add_cyl(f"D_Bambu_{idx}", (bx, by, h_stalk * 0.5), 0.08, h_stalk, m_bamboo, verts=10))
        bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=0.95, location=(bx, by, h_stalk + 0.25))
        can = bpy.context.active_object
        can.scale = (1.15, 1.05, 0.75)
        bpy.ops.object.transform_apply(scale=True)
        can.data.materials.append(m_leaf)
        add_outline(can, m_ink, 0.025)
        objs.append(can)

    # 8. Sosok pembanding warga sakit (Mbok Sari sederhana dekat tangga rumah: x=-2.25, y=0.95 — bebas tumpang tindih!)
    vx, vy = -2.25, 0.95
    m_vskin = make_toon_mat("D_VKulit", "#CFA078", "#9D7150", 0.44)
    m_vcloth = make_toon_mat("D_VKain", "#7A5260", "#4E323D", 0.44)
    m_vhair = make_flat_mat("D_VRambut", "#2A201C")
    objs.append(add_cyl("D_VShadow", (vx, vy, 0.006), 0.36, 0.008, m_shadow, verts=24))
    objs.append(add_cyl("D_VKainBawah", (vx, vy, 0.56), 0.22, 0.98, m_vcloth, verts=16, outline_mat=m_ink, thick=0.018))
    objs.append(add_cyl("D_VBadan", (vx, vy, 1.15), 0.19, 0.42, m_vskin, verts=16, outline_mat=m_ink, thick=0.018))
    bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=12, radius=0.17, location=(vx, vy, 1.54))
    vh = bpy.context.active_object
    vh.data.materials.append(m_vskin)
    add_outline(vh, m_ink, 0.018)
    objs.append(vh)
    bpy.ops.mesh.primitive_uv_sphere_add(segments=14, ring_count=10, radius=0.175, location=(vx, vy + 0.03, 1.58))
    vr = bpy.context.active_object
    vr.data.materials.append(m_vhair)
    objs.append(vr)

    # Bayangan kontak Wira di (0, 0)
    objs.append(add_cyl("D_WiraShadow", (0.0, 0.0, 0.006), 0.40, 0.008, m_shadow, verts=28))
    return objs


def setup_world_sky(is_pov: bool):
    world = bpy.context.scene.world
    if world is None:
        world = bpy.data.worlds.new("World")
        bpy.context.scene.world = world
    world.use_nodes = True
    nt = world.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputWorld")
    bg = nt.nodes.new("ShaderNodeBackground")
    # Sore hangat berkabut tipis khas Dukuh Wates (terlihat di horizon POV belakang)
    bg.inputs["Color"].default_value = srgb_to_linear("#D9B886" if is_pov else "#8B8E56")
    bg.inputs["Strength"].default_value = 0.85 if is_pov else 0.5
    nt.links.new(bg.outputs["Background"], out.inputs["Surface"])


def point_camera(cam_obj, loc: Vector, target: Vector):
    cam_obj.location = loc
    direction = target - loc
    cam_obj.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()


def set_sun_relative(sun_obj, cam_obj, yaw_offset_deg: float = -35.0, pitch_deg: float = 52.0):
    """Atur arah matahari konsisten dari kiri-atas kamera agar bayangan toon selalu enak dibaca."""
    cam_fwd = (cam_obj.matrix_world.to_quaternion() @ Vector((0, 0, -1))).normalized()
    horiz = Vector((cam_fwd.x, cam_fwd.y, 0.0))
    if horiz.length < 1e-4:
        horiz = Vector((0.0, 1.0, 0.0))
    else:
        horiz.normalize()
    cam_az = math.atan2(horiz.x, horiz.y)
    # Matahari datang dari kiri-atas pandangan kamera
    sun_az = cam_az + math.radians(yaw_offset_deg)
    sun_obj.rotation_euler = (math.radians(90.0 - pitch_deg), 0.0, -sun_az)


def measure_wira_height_px(scene, cam_obj, wira_objs, res_y=720) -> int:
    """Proyeksikan semua sudut bbox Wira (dalam pose aktif) ke kamera untuk kalibrasi 12% tepat."""
    bpy.context.view_layer.update()
    deps = bpy.context.evaluated_depsgraph_get()
    ys = []
    from bpy_extras.object_utils import world_to_camera_view
    for o in wira_objs:
        if o.type != "MESH":
            continue
        eo = o.evaluated_get(deps)
        for corner in eo.bound_box:
            wc = eo.matrix_world @ Vector(corner)
            co_ndc = world_to_camera_view(scene, cam_obj, wc)
            ys.append(co_ndc.y)
    if not ys:
        return 0
    return int(round((max(ys) - min(ys)) * res_y))


def calibrate_ortho_for_12pct(scene, cam_obj, wira_objs, target_px=86):
    cam_obj.data.type = "ORTHO"
    cam_obj.data.sensor_fit = "VERTICAL"
    scale = 12.0
    for _ in range(8):
        cam_obj.data.ortho_scale = scale
        h_px = measure_wira_height_px(scene, cam_obj, wira_objs, 720)
        if h_px <= 0:
            break
        scale *= (h_px / float(target_px))
    cam_obj.data.ortho_scale = round(scale, 4)
    return measure_wira_height_px(scene, cam_obj, wira_objs, 720), cam_obj.data.ortho_scale


def main():
    bpy.ops.wm.open_mainfile(filepath=str(BLEND_PATH))
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.resolution_x = 1280
    scene.render.resolution_y = 720
    scene.render.resolution_percentage = 100
    scene.render.film_transparent = False
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGB"

    rig = bpy.data.objects["Wira_Rig"]
    wira_meshes = [o for o in bpy.data.objects if o.type == "MESH"]
    cam = scene.camera or next((o for o in bpy.data.objects if o.type == "CAMERA"), None)
    if cam is None:
        bpy.ops.object.camera_add(location=(0, -10, 8))
        cam = bpy.context.active_object
    scene.camera = cam

    sun = next((o for o in bpy.data.objects if o.type == "LIGHT"), None)
    if sun is None:
        bpy.ops.object.light_add(type="SUN", location=(4, -4, 8))
        sun = bpy.context.active_object
    sun.data.energy = 3.2
    sun.data.use_shadow = False

    # Pose_Diam (frame 1) untuk perbandingan tenang & setara
    scene.frame_set(1)
    bpy.context.view_layer.update()

    # Bangun diorama desa Jawa
    build_dukuh_wates_diorama()

    meta = {}

    # =========================================================================
    # KAMERA 1: Top-Down Lurus 3/4 (Azimut 0°, Elevasi 35°, Ortografis, Wira=12%)
    # =========================================================================
    setup_world_sky(is_pov=False)
    rig.rotation_euler = (0.0, 0.0, math.radians(-18.0))  # menghadap agak serong ke kanan-bawah
    target1 = Vector((-0.25, 1.05, 0.85))
    dist = 20.0
    elev1 = math.radians(35.0)
    loc1 = target1 + Vector((0.0, -dist * math.cos(elev1), dist * math.sin(elev1)))
    point_camera(cam, loc1, target1)
    h1, ortho1 = calibrate_ortho_for_12pct(scene, cam, wira_meshes, target_px=86)
    set_sun_relative(sun, cam, yaw_offset_deg=-32.0, pitch_deg=50.0)
    out1 = OUT_DIR / "cam1_lurus_34.png"
    scene.render.filepath = str(out1)
    bpy.ops.render.render(write_still=True)
    meta["cam1_lurus_34"] = {"azimut_deg": 0, "elevasi_deg": 35, "type": "ORTHO", "ortho_y": ortho1, "wira_px": h1}

    # =========================================================================
    # KAMERA 2: Miring / Serong Diagonal ala Hades & Ravenswatch
    # Azimut +40° (kamera dari Tenggara menyorot Barat-Laut), Elevasi 38°, Ortografis
    # Terlihat 2 sisi dinding rumah (Selatan + Timur) & jalan mengalir diagonal!
    # =========================================================================
    setup_world_sky(is_pov=False)
    rig.rotation_euler = (0.0, 0.0, math.radians(22.0))  # tetap hadap serong alami ke arah kamera/jalan
    target2 = Vector((-0.35, 1.05, 0.85))
    az2 = math.radians(40.0)
    elev2 = math.radians(38.0)
    horiz_d = dist * math.cos(elev2)
    loc2 = target2 + Vector((horiz_d * math.sin(az2), -horiz_d * math.cos(az2), dist * math.sin(elev2)))
    point_camera(cam, loc2, target2)
    h2, ortho2 = calibrate_ortho_for_12pct(scene, cam, wira_meshes, target_px=86)
    set_sun_relative(sun, cam, yaw_offset_deg=-35.0, pitch_deg=50.0)
    out2 = OUT_DIR / "cam2_miring_hades_ravenswatch.png"
    scene.render.filepath = str(out2)
    bpy.ops.render.render(write_still=True)
    meta["cam2_miring_hades_ravenswatch"] = {"azimut_deg": 40, "elevasi_deg": 38, "type": "ORTHO", "ortho_y": ortho2, "wira_px": h2}

    # =========================================================================
    # KAMERA 2B (Pembanding bonus): Miring Serong Perspektif Sempit (FOV 28°, ala Ravenswatch 3D)
    # =========================================================================
    cam.data.type = "PERSP"
    cam.data.sensor_fit = "VERTICAL"
    cam.data.lens_unit = "FOV"
    cam.data.angle = math.radians(28.0)
    # Cari jarak agar tinggi Wira tetap ~86 px
    d_persp = 24.0
    for _ in range(8):
        hd = d_persp * math.cos(elev2)
        loc2b = target2 + Vector((hd * math.sin(az2), -hd * math.cos(elev2) * math.cos(az2) / math.cos(elev2), d_persp * math.sin(elev2)))
        # Sederhana: vektor arah sama persis dengan loc2 - target2
        dir_v = (loc2 - target2).normalized()
        point_camera(cam, target2 + dir_v * d_persp, target2)
        hp = measure_wira_height_px(scene, cam, wira_meshes, 720)
        if hp > 0:
            d_persp *= (hp / 86.0)
    h2b = measure_wira_height_px(scene, cam, wira_meshes, 720)
    out2b = OUT_DIR / "cam2b_miring_perspektif.png"
    scene.render.filepath = str(out2b)
    bpy.ops.render.render(write_still=True)
    meta["cam2b_miring_perspektif"] = {"azimut_deg": 40, "elevasi_deg": 38, "type": "PERSP_FOV28", "dist_m": round(d_persp, 2), "wira_px": h2b}

    # =========================================================================
    # KAMERA 3: POV Belakang Bahu (Third-Person Over-the-Shoulder)
    # Wira menghadap ke utara menuju desa/rumah/pasien; kamera di belakang bahu kanannya
    # =========================================================================
    setup_world_sky(is_pov=True)
    rig.rotation_euler = (0.0, 0.0, math.radians(172.0))  # Wira menghadap ke utara (jalan & desa di depannya)
    cam.data.type = "PERSP"
    cam.data.sensor_fit = "VERTICAL"
    cam.data.lens_unit = "FOV"
    cam.data.angle = math.radians(46.0)
    # Posisi kamera di belakang-kanan bahu Wira (kaki utuh terlihat, seimbang ala third-person modern)
    loc3 = Vector((0.82, -4.05, 2.25))
    target3 = Vector((-0.50, 2.80, 1.12))
    point_camera(cam, loc3, target3)
    set_sun_relative(sun, cam, yaw_offset_deg=-35.0, pitch_deg=44.0)
    h3 = measure_wira_height_px(scene, cam, wira_meshes, 720)
    out3 = OUT_DIR / "cam3_pov_belakang.png"
    scene.render.filepath = str(out3)
    bpy.ops.render.render(write_still=True)
    meta["cam3_pov_belakang"] = {"type": "PERSP_OTS_FOV46", "cam_loc": [0.82, -4.05, 2.25], "wira_px": h3}

    (OUT_DIR / "meta_3kamera.json").write_text(json.dumps(meta, indent=2), encoding="utf-8")
    print("SELESAI_3KAMERA:", json.dumps(meta))


if __name__ == "__main__":
    main()
