"""
02_render_uji_kamera_dan_8arah.py
Menjalankan 3 percobaan terkontrol dari `wira_jalur1.blend` (EEVEE ortografis):
1. Uji Elevasi 35° / 45° / 55° (tinggi tokoh diam dikunci tepat 12% = 86 px di 720p)
   bersama pintu rumah Jawa, sumur desa, dan lingkaran kalibrasi lantai (uji sin(elev) = 0,57 / 0,71 / 0,82).
2. Uji Ukuran Layar 10% / 12% / 14% pada elevasi 45° terkunci (tanpa mengubah skala terhadap pintu/sumur).
3. Render 8 Arah Penuh (tanpa flip) × 3 Pose (Diam, Melangkah, Periksa Pasien) pada 45° (24 PNG RGBA transparan).

Husada Girah · 13 Desember 2026
"""

import math
import json
from pathlib import Path
import bpy
from mathutils import Vector, Euler

ROOT = Path(r"c:\Calon Arang\tools\wira_blender_uji")
BLEND_PATH = ROOT / "wira_jalur1.blend"
OUT_CAM = ROOT / "uji_kamera"
OUT_8DIR = ROOT / "render_8arah"
OUT_CAM.mkdir(parents=True, exist_ok=True)
OUT_8DIR.mkdir(parents=True, exist_ok=True)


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


def make_toon_mat(name: str, lit_hex: str, sh_hex: str, thr: float = 0.44):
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


def add_calibration_stage():
    """Tambahkan ruang uji sederhana: lantai tanah, lingkaran kalibrasi lantai, rumah & pintu, sumur bulat."""
    stage_objs = []
    m_ground = make_flat_mat("S_Tanah", "#B69B6C")
    m_grass = make_flat_mat("S_Rumput", "#8B8955")
    m_ring = make_flat_mat("S_Cincin_Kalibrasi", "#D93829")
    m_wall = make_toon_mat("S_Dinding", "#D8BC88", "#9E8255", 0.42)
    m_roof = make_toon_mat("S_Atap", "#B96F33", "#7E481F", 0.42)
    m_door = make_flat_mat("S_Pintu", "#4A2F1F")
    m_stone = make_toon_mat("S_BatuSumur", "#9E9B92", "#6A6861", 0.42)
    m_water = make_flat_mat("S_AirSumur", "#345C63")
    m_wood = make_toon_mat("S_Kayu", "#7A5230", "#4F331C", 0.42)

    # Lantai rumput luas + jalan tanah vertikal di tengah
    bpy.ops.mesh.primitive_plane_add(size=36.0, location=(0, 0, -0.008))
    gr = bpy.context.active_object
    gr.name = "Stage_Rumput"
    gr.data.materials.append(m_grass)
    stage_objs.append(gr)

    bpy.ops.mesh.primitive_plane_add(size=1.0, location=(0, 0, -0.004))
    rd = bpy.context.active_object
    rd.name = "Stage_Jalan"
    rd.scale = (3.4, 30.0, 1.0)
    rd.data.materials.append(m_ground)
    stage_objs.append(rd)

    # Lingkaran datar kalibrasi tepat di tanah (radius luar 0,90 m, dalam 0,83 m) di depan-kiri Wira (x=0, y=-1.35)
    # Bebas tertutup badan Wira sehingga rasio sumbu pendek/panjang = sin(elevasi) dapat diukur eksak!
    bpy.ops.mesh.primitive_circle_add(vertices=72, radius=0.90, fill_type="NOTHING", location=(0.0, -1.65, 0.004))
    # Buat pita datar cincin yang jelas
    bpy.data.objects.remove(bpy.context.active_object, do_unlink=True)
    bpy.ops.mesh.primitive_cylinder_add(vertices=72, radius=0.90, depth=0.004, location=(0.0, -1.75, 0.002))
    ring_outer = bpy.context.active_object
    ring_outer.name = "Stage_LingkaranKalibrasi"
    ring_outer.data.materials.append(m_ring)
    stage_objs.append(ring_outer)

    # Rumah sederhana Jawa (belakang-kiri: dinding lebar 3,8 m, tinggi dinding 2,4 m, pintu tinggi 1,90 m, atap limas)
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(-3.1, 2.2, 1.2))
    house = bpy.context.active_object
    house.name = "Stage_Rumah"
    house.scale = (3.6, 2.8, 2.4)
    house.data.materials.append(m_wall)
    stage_objs.append(house)

    # Pintu depan rumah (tinggi 1,90 m, lebar 0,95 m — acuan tinggi terhadap Wira ~1,83 m!)
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(-2.9, 0.78, 0.95))
    door = bpy.context.active_object
    door.name = "Stage_Pintu"
    door.scale = (0.95, 0.08, 1.90)
    door.data.materials.append(m_door)
    stage_objs.append(door)

    # Atap limas trapesium sederhana
    bpy.ops.mesh.primitive_cone_add(vertices=4, radius1=3.05, radius2=0.85, depth=1.55, location=(-3.1, 2.2, 3.175), rotation=(0, 0, math.radians(45)))
    roof = bpy.context.active_object
    roof.name = "Stage_Atap"
    roof.scale = (1.15, 0.92, 1.0)
    roof.data.materials.append(m_roof)
    stage_objs.append(roof)

    # Sumur bulat di sebelah kanan (radius 0,68 m, tinggi bibir 0,62 m — bandingkan bentuk bundarnya di 35/45/55°!)
    bpy.ops.mesh.primitive_cylinder_add(vertices=36, radius=0.68, depth=0.62, location=(2.6, 0.6, 0.31))
    well = bpy.context.active_object
    well.name = "Stage_Sumur"
    well.data.materials.append(m_stone)
    stage_objs.append(well)

    bpy.ops.mesh.primitive_cylinder_add(vertices=36, radius=0.52, depth=0.04, location=(2.6, 0.6, 0.61))
    water = bpy.context.active_object
    water.name = "Stage_AirSumur"
    water.data.materials.append(m_water)
    stage_objs.append(water)

    # Tiang katrol sumur
    for sx in (-0.70, 0.70):
        bpy.ops.mesh.primitive_cube_add(size=1.0, location=(2.6 + sx, 0.6, 0.92))
        post = bpy.context.active_object
        post.scale = (0.10, 0.10, 1.84)
        post.data.materials.append(m_wood)
        stage_objs.append(post)
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(2.6, 0.6, 1.80))
    beam = bpy.context.active_object
    beam.scale = (1.65, 0.12, 0.12)
    beam.data.materials.append(m_wood)
    stage_objs.append(beam)

    return stage_objs


def measure_character_projected_height(cam_obj, elev_deg: float, char_height_z: float = 1.83):
    """
    Pada proyeksi ortografis dengan elevasi E dari horizontal ke bawah:
    Tinggi proyeksi vertikal suatu figur tegak H adalah kira-kira H * cos(E) + kedalaman_tubuh * sin(E).
    Untuk akurasi piksel eksak, kita hitung ortho_scale awal lalu kalibrasi 1 langkah dari bounding box dunia!
    """
    return char_height_z * math.cos(math.radians(elev_deg)) + 0.24 * math.sin(math.radians(elev_deg))


def set_ortho_camera(cam, elev_deg: float, azimuth_deg: float, target: Vector, ortho_scale_y: float):
    """
    Atur kamera ortografis pada elevasi `elev_deg` dari horizontal ke bawah, azimut `azimuth_deg` (0° = selatan/-Y).
    Catatan Blender: ortho_scale adalah sumbu terpanjang (lebar untuk 16:9!), jadi dengan sensor_fit='VERTICAL',
    ortho_scale langsung mengendalikan TINGGI layar dalam satuan meter!
    """
    cam.data.type = "ORTHO"
    cam.data.sensor_fit = "VERTICAL"
    cam.data.ortho_scale = ortho_scale_y
    dist = 12.0
    e = math.radians(elev_deg)
    a = math.radians(azimuth_deg)
    # Azimut 0° = kamera di -Y menghadap +Y (melihat depan Wira yang menghadap -Y)
    horiz = dist * math.cos(e)
    x = target.x + horiz * math.sin(a)
    y = target.y - horiz * math.cos(a)
    z = target.z + dist * math.sin(e)
    cam.location = Vector((x, y, z))
    direction = target - cam.location
    cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()


def measure_rendered_char_height_px(png_path: Path):
    import numpy as np
    img = bpy.data.images.load(str(png_path), check_existing=False)
    w, h = img.size[0], img.size[1]
    pix = np.empty(w * h * 4, dtype=np.float32)
    img.pixels.foreach_get(pix)
    bpy.data.images.remove(img)
    alpha = pix.reshape((h, w, 4))[:, :, 3]
    ys = np.where(alpha.max(axis=1) > 0.5)[0]
    if len(ys) == 0:
        return 0
    return int(ys[-1] - ys[0] + 1)


def main():
    bpy.ops.wm.open_mainfile(filepath=str(BLEND_PATH))
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "None"
    if hasattr(scene.eevee, "taa_render_samples"):
        scene.eevee.taa_render_samples = 16

    cam_data = bpy.data.cameras.new("Cam_Uji")
    cam = bpy.data.objects.new("Cam_Uji", cam_data)
    bpy.context.collection.objects.link(cam)
    scene.camera = cam

    # Pastikan lampu utama selalu mengikuti arah layar kiri-atas
    sun = bpy.data.objects.get("Sun_KiriAtas")
    target = Vector((0.0, 0.0, 0.90))

    # =========================================================================
    # TAHAP A: Kalibrasi ortho_scale eksak agar Wira Pose_Diam (frame 1)
    #          tepat 86 px (12% dari 720p) pada 35°, 45°, dan 55°!
    # =========================================================================
    scene.frame_set(1)
    scene.render.film_transparent = True
    scene.render.resolution_x = 1280
    scene.render.resolution_y = 720
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"

    calibrated_scales = {}
    for elev in (35, 45, 55):
        est_h = measure_character_projected_height(cam, elev, 1.84)
        ortho_y = est_h / 0.12  # target 12% tinggi layar = 86,4 px di 720p
        set_ortho_camera(cam, elev, 0.0, target, ortho_y)
        tmp_png = OUT_CAM / f"_cal_{elev}.png"
        scene.render.filepath = str(tmp_png)
        bpy.ops.render.render(write_still=True)
        h_px = measure_rendered_char_height_px(tmp_png)
        # Koreksi satu langkah agar tepat 86 px (±1 px)
        if h_px > 0:
            ortho_y = ortho_y * (h_px / 86.0)
        set_ortho_camera(cam, elev, 0.0, target, ortho_y)
        bpy.ops.render.render(write_still=True)
        h_px_final = measure_rendered_char_height_px(tmp_png)
        calibrated_scales[elev] = {"ortho_y_12pct": round(ortho_y, 4), "char_px_720p": h_px_final}
        print(f"CAL elev={elev}°: ortho_y={ortho_y:.4f} -> char_px={h_px_final} px (target 86 px)")
        tmp_png.unlink(missing_ok=True)

    # =========================================================================
    # TAHAP B: Render Uji Elevasi 35° / 45° / 55° dengan ruang kalibrasi
    #          (pintu rumah, sumur, lingkaran lantai 0,57/0,71/0,82)
    # =========================================================================
    stage_objs = add_calibration_stage()
    scene.render.film_transparent = False
    scene.render.resolution_x = 1280
    scene.render.resolution_y = 720

    for elev in (35, 45, 55):
        ortho_y = calibrated_scales[elev]["ortho_y_12pct"]
        set_ortho_camera(cam, elev, 0.0, target, ortho_y)
        scene.render.filepath = str(OUT_CAM / f"elev_{elev}deg_12pct_720p.png")
        bpy.ops.render.render(write_still=True)

    # =========================================================================
    # TAHAP C: Uji Ukuran Layar 10% / 12% / 14% pada elevasi 45° terkunci
    #          (720p: 72/86/101 px; 540p: 54/65/76 px)
    # =========================================================================
    ortho_45_12 = calibrated_scales[45]["ortho_y_12pct"]
    for pct in (10, 12, 14):
        ortho_y = ortho_45_12 * (12.0 / pct)
        set_ortho_camera(cam, 45.0, 0.0, target, ortho_y)
        scene.render.resolution_x = 1280
        scene.render.resolution_y = 720
        scene.render.filepath = str(OUT_CAM / f"size_45deg_{pct}pct_720p.png")
        bpy.ops.render.render(write_still=True)

        scene.render.resolution_x = 960
        scene.render.resolution_y = 540
        scene.render.filepath = str(OUT_CAM / f"size_45deg_{pct}pct_540p.png")
        bpy.ops.render.render(write_still=True)

    # Sembunyikan ruang kalibrasi untuk render sprite transparan 8 arah!
    for o in stage_objs:
        o.hide_render = True

    # =========================================================================
    # TAHAP D: Render 8 Arah Penuh (Transparan RGBA, TANPA flip!) × 3 Pose
    #          pada elevasi 45° (sel 256×256, Wira tinggi ~180 px untuk downscale bersih ke 86/65/56 px)
    # =========================================================================
    scene.render.film_transparent = True
    scene.render.resolution_x = 256
    scene.render.resolution_y = 256
    cam_data.ortho_scale = 2.15  # pas membingkai seluruh pose 1,84 m + tangan terulur

    dirs = [
        ("0_S", 0),
        ("1_SE", 45),
        ("2_E", 90),
        ("3_NE", 135),
        ("4_N", 180),
        ("5_NW", 225),
        ("6_W", 270),
        ("7_SW", 315),
    ]
    poses = [(1, "diam"), (2, "melangkah"), (3, "periksa")]

    # Jaga cahaya relatif terhadap KAMERA (kiri-atas layar di setiap arah, sesuai docs/09:
    # "hindari bayangan arah yang ikut berputar bersama tubuh")!
    for frame, pname in poses:
        scene.frame_set(frame)
        for dtag, az in dirs:
            set_ortho_camera(cam, 45.0, az, Vector((0.0, 0.0, 0.90)), 2.15)
            if sun:
                # Putar lampu ikut azimut kamera agar arah cahaya layar tetap konsisten dari kiri-atas!
                sun.rotation_euler = Euler((math.radians(46), math.radians(-16), math.radians(-35 + az)), "XYZ")
            scene.render.filepath = str(OUT_8DIR / f"{pname}_{dtag}.png")
            bpy.ops.render.render(write_still=True)

    # Render juga 1 set pada 35° untuk pose melangkah & periksa (tenggara/barat-daya serong depan-kiri) untuk uji tempel Stage 1!
    for frame, pname in [(1, "diam"), (2, "melangkah"), (3, "periksa")]:
        scene.frame_set(frame)
        az = 30.0  # serong depan-kiri layar (seperti lembar konsep 2D Jalur 1!)
        set_ortho_camera(cam, 35.0, az, Vector((0.0, 0.0, 0.90)), 2.15)
        if sun:
            sun.rotation_euler = Euler((math.radians(46), math.radians(-16), math.radians(-35 + az)), "XYZ")
        scene.render.filepath = str(OUT_8DIR / f"stage1_35deg_{pname}.png")
        bpy.ops.render.render(write_still=True)

    meta = {
        "blender_version": bpy.app.version_string,
        "engine": scene.render.engine,
        "calibrated_scales": calibrated_scales,
        "directions": [d[0] for d in dirs],
        "poses": [p[1] for p in poses],
    }
    (ROOT / "uji_kamera_meta.json").write_text(json.dumps(meta, indent=2), encoding="utf-8")
    print("ALL_CAMERA_AND_8DIR_RENDERS_DONE")


if __name__ == "__main__":
    main()
