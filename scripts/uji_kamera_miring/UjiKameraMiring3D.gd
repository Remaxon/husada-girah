extends Node3D

## Ruang Uji Mini 3D Terpisah — Opsi T1 (3D Ringan ala Ravenswatch) + Opsi P1 (~6,24 Kepala)
## Kamera 2 Miring/Serong Diagonal (Azimut +40°, Elevasi 38°) dengan preset Zoom-In langsung.
## Tidak menyentuh Stage01_DesaGirah.tscn maupun aset produksi lama.

const AZIMUT_DEG := 40.0
const ELEVASI_DEG := 38.0
const DEFAULT_FOV := 28.0

# Preset tinggi Wira di layar (720p): [1]=12% (86px), [2]=15% (108px DEFAULT Ravenswatch), [3]=18% (130px)
const PRESETS := {
	1: {"label": "12% (86 px · Agak Jauh)", "ortho": 15.2, "dist": 30.8},
	2: {"label": "15% (108 px · Zoom-In Ravenswatch)", "ortho": 12.1, "dist": 24.5},
	3: {"label": "18% (130 px · Lebih Dekat)", "ortho": 10.1, "dist": 20.2},
}

# Palet Toon 2-Tingkat Hangat (lit_hex, shadow_hex, threshold, is_unshaded, outline_width)
const MATERIAL_PALETTE := {
	"M_Kulit_Wira": ["#E1A46B", "#B37042", 0.16, false, 0.015],
	"M_Rambut_Wira": ["#362821", "#201713", 0.24, false, 0.014],
	"M_Selempang_Kain": ["#F0E6D2", "#C4B59B", 0.22, false, 0.011],
	"M_Wdihan_Indigo": ["#454E65", "#293042", 0.22, false, 0.015],
	"M_Sabuk_Indigo": ["#363E52", "#202636", 0.22, false, 0.011],
	"M_Wadah_Bambu": ["#BA8448", "#835527", 0.22, false, 0.014],
	"M_Mata_Putih": ["#F6F1E8", "#DCD3C5", 0.10, true, 0.0],
	"M_Mata_Iris": ["#231815", "#1A110E", 0.10, true, 0.0],
	"D_Rumput": ["#8B8E56", "#6D7242", 0.15, false, 0.0],
	"D_RumputTua": ["#727A48", "#586036", 0.15, false, 0.0],
	"D_Jalan": ["#BA9A6A", "#9B7C52", 0.15, false, 0.0],
	"D_TepiJalan": ["#A48458", "#836742", 0.18, false, 0.0],
	"D_Dinding": ["#DEC28F", "#A68958", 0.20, false, 0.022],
	"D_Kayu": ["#6E4828", "#442B16", 0.22, false, 0.015],
	"D_Atap": ["#C67A38", "#874C1E", 0.20, false, 0.024],
	"D_Pintu": ["#3B2416", "#25150C", 0.25, true, 0.0],
	"D_KainMerah": ["#B73828", "#7A2016", 0.22, false, 0.012],
	"D_Batu": ["#A49E92", "#6E6A60", 0.22, false, 0.018],
	"D_Air": ["#34646D", "#24474E", 0.20, true, 0.0],
	"D_Bambu": ["#688246", "#42552B", 0.22, false, 0.014],
	"D_Daun": ["#4E773D", "#2E4D24", 0.22, false, 0.020],
	"D_Herbal": ["#6FA34B", "#466E2E", 0.22, false, 0.014],
	"D_BungaKunyit": ["#E6B438", "#B58620", 0.20, false, 0.010],
	"D_VKulit": ["#D4A276", "#9E704D", 0.18, false, 0.014],
	"D_VKain": ["#7A5260", "#4E323D", 0.22, false, 0.015],
	"D_BahulaKain": ["#3E3A47", "#25222C", 0.22, false, 0.015],
	"D_BahulaIkat": ["#B0432D", "#782A1B", 0.22, false, 0.012],
	"D_VRambut": ["#2C211D", "#1A1310", 0.24, false, 0.013],
	"D_ApiObor": ["#F5B942", "#D97A24", 0.10, true, 0.0],
}

@onready var wira: WiraUji3D = $Wira
@onready var cam: Camera3D = $KameraMiring
@onready var sun: DirectionalLight3D = $MatahariSore
@onready var torch_light: OmniLight3D = $LampuOborTeras
@onready var info_label: Label = $HUD/PanelInfo/LabelInfo
@onready var perf_label: Label = $HUD/PanelPerf/LabelPerf

var toon_shader: Shader = null
var outline_shader: Shader = null
var outline_materials: Array[ShaderMaterial] = []

var active_preset: int = 2
var use_perspective: bool = true  # Default Perspektif Sempit FOV 28° ala Ravenswatch 3D!
var outline_enabled: bool = true
var zoom_mult: float = 1.0
var cam_focus: Vector3 = Vector3(0.0, 0.92, 0.0)
var cam_dir: Vector3 = Vector3.ZERO
var torch_time: float = 0.0
var frame_times_ms: Array[float] = []
var auto_test_mode: bool = false
var auto_profile_mode: bool = false
var auto_test_frame: int = 0
var profile_elapsed: float = 0.0
var profile_samples_ms: Array[float] = []
var auto_out_dir: String = ""


func _ready() -> void:
	toon_shader = load("res://assets/uji_kamera_miring/toon_tinta.gdshader") as Shader
	outline_shader = load("res://assets/uji_kamera_miring/outline_tinta.gdshader") as Shader

	var az := deg_to_rad(AZIMUT_DEG)
	var el := deg_to_rad(ELEVASI_DEG)
	# Blender (+cos(el)*sin(az), -cos(el)*cos(az), +sin(el)) -> Godot (+X, +Y_up, +Z_south)
	cam_dir = Vector3(cos(el) * sin(az), sin(el), cos(el) * cos(az)).normalized()

	# Arahkan matahari sore bersih dari kiri-atas kamera miring (+40°) agar dinding depan & samping kontras hangat!
	if sun != null:
		sun.global_position = Vector3(-4.5, 9.5, 6.5)
		sun.look_at(Vector3.ZERO, Vector3.UP)

	_load_diorama_and_collisions()
	wira.camera_ref = cam
	wira.setup_wira_model(_apply_toon_recursive)

	cam_focus = wira.global_position + Vector3(0.0, 0.92, 0.0)
	_apply_camera_settings(1.0)
	_update_hud_text()

	var args := OS.get_cmdline_user_args()
	if args.has("--uji-otomatis"):
		auto_test_mode = true
		wira.external_pose_override = true
		auto_out_dir = "res://docs/studi_blender_jalur1/godot_3d_bukti"
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(auto_out_dir))
		print("UJI_OTOMATIS_MULAI | anims=", wira.anim_map, " | outline_mats=", outline_materials.size())
	elif args.has("--uji-profil"):
		auto_profile_mode = true
		wira.external_pose_override = true
		wira._play_clip("jalan", 1.0)


func _load_diorama_and_collisions() -> void:
	var packed := load("res://assets/uji_kamera_miring/diorama_desa_uji.glb") as PackedScene
	if packed == null:
		push_error("Gagal memuat res://assets/uji_kamera_miring/diorama_desa_uji.glb")
		return
	var diorama := packed.instantiate()
	diorama.name = "DioramaDesaJawa"
	add_child(diorama)
	_apply_toon_recursive(diorama, false)

	# Bayangan kontak di bawah Mbok Sari & Mpu Bahula
	_add_contact_shadow(Vector3(-2.25, 0.014, -0.95), 0.34)
	_add_contact_shadow(Vector3(1.95, 0.014, -2.65), 0.38)

	# Kolisi sederhana (Rumah 1, Rumah 2, Sumur, Pagar Bambu, Warga, dan Batas Arena)
	var col_root := StaticBody3D.new()
	col_root.name = "KolisiDiorama"
	add_child(col_root)
	# Koordinat Godot: (X_blender, Y_up, -Y_blender)
	_add_box_col(col_root, Vector3(-3.3, 1.2, -3.1), Vector3(4.3, 2.4, 3.4))     # Rumah 1 Mbok Sari
	_add_box_col(col_root, Vector3(4.6, 1.2, -7.6), Vector3(4.1, 2.4, 3.3))      # Rumah 2 Tetangga
	_add_cyl_col(col_root, Vector3(3.1, 0.8, -2.1), 0.86, 1.8)                   # Sumur Batu
	_add_box_col(col_root, Vector3(2.55, 0.6, 1.4), Vector3(0.28, 1.2, 5.1))     # Pagar Bambu Timur
	_add_cyl_col(col_root, Vector3(-2.25, 0.9, -0.95), 0.36, 1.8)                # Mbok Sari
	_add_cyl_col(col_root, Vector3(1.95, 0.9, -2.65), 0.40, 1.9)                 # Mpu Bahula
	# Batas keliling area uji (26m x 26m)
	_add_box_col(col_root, Vector3(0.0, 1.0, -13.0), Vector3(28.0, 2.5, 0.8))
	_add_box_col(col_root, Vector3(0.0, 1.0, 13.0), Vector3(28.0, 2.5, 0.8))
	_add_box_col(col_root, Vector3(-13.0, 1.0, 0.0), Vector3(0.8, 2.5, 28.0))
	_add_box_col(col_root, Vector3(13.0, 1.0, 0.0), Vector3(0.8, 2.5, 28.0))


func _add_contact_shadow(pos: Vector3, rad: float) -> void:
	var m := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = rad
	c.bottom_radius = rad
	c.height = 0.012
	c.radial_segments = 20
	m.mesh = c
	m.position = pos
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var smat := StandardMaterial3D.new()
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.albedo_color = Color(0.18, 0.14, 0.10, 0.38)
	m.material_override = smat
	add_child(m)


func _add_box_col(parent: StaticBody3D, pos: Vector3, sz: Vector3) -> void:
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = sz
	cs.shape = b
	cs.position = pos
	parent.add_child(cs)


func _add_cyl_col(parent: StaticBody3D, pos: Vector3, rad: float, h: float) -> void:
	var cs := CollisionShape3D.new()
	var c := CylinderShape3D.new()
	c.radius = rad
	c.height = h
	cs.shape = c
	cs.position = pos
	parent.add_child(cs)


func _apply_toon_recursive(node: Node, is_character: bool) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		var mesh := mi.mesh
		if mesh != null:
			for s_idx in range(mesh.get_surface_count()):
				var orig_mat := mi.get_active_material(s_idx)
				var mat_name := orig_mat.resource_name if orig_mat != null else ""
				var cfg: Variant = _lookup_palette(mat_name)
				var sm := ShaderMaterial.new()
				sm.shader = toon_shader
				if cfg != null:
					sm.set_shader_parameter("lit_color", Color(cfg[0]))
					sm.set_shader_parameter("shadow_color", Color(cfg[1]))
					sm.set_shader_parameter("shadow_threshold", float(cfg[2]))
					sm.set_shader_parameter("is_unshaded", bool(cfg[3]))
					var ow := float(cfg[4])
					if ow > 0.0001 and outline_shader != null:
						var om := ShaderMaterial.new()
						om.shader = outline_shader
						om.set_shader_parameter("outline_color", Color("#231815"))
						om.set_shader_parameter("outline_width", ow)
						om.set_shader_parameter("use_vertex_color_mask", true)
						sm.next_pass = om
						outline_materials.append(om)
				elif orig_mat is StandardMaterial3D:
					var c_base := (orig_mat as StandardMaterial3D).albedo_color
					sm.set_shader_parameter("lit_color", c_base)
					sm.set_shader_parameter("shadow_color", c_base.darkened(0.28))
				mi.set_surface_override_material(s_idx, sm)
			# Matikan cast_shadow pada lantai datar agar bersih
			if not is_character and (mi.name.begins_with("Tanah") or mi.name.begins_with("Jalan") or mi.name.begins_with("Rumput")):
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for child in node.get_children():
		_apply_toon_recursive(child, is_character)


func _lookup_palette(mat_name: String) -> Variant:
	if MATERIAL_PALETTE.has(mat_name):
		return MATERIAL_PALETTE[mat_name]
	for key in MATERIAL_PALETTE.keys():
		if mat_name.begins_with(key):
			return MATERIAL_PALETTE[key]
	return null


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var k := event as InputEventKey
		if k.keycode == KEY_1:
			active_preset = 1
			zoom_mult = 1.0
			_update_hud_text()
		elif k.keycode == KEY_2:
			active_preset = 2
			zoom_mult = 1.0
			_update_hud_text()
		elif k.keycode == KEY_3:
			active_preset = 3
			zoom_mult = 1.0
			_update_hud_text()
		elif k.keycode == KEY_P:
			use_perspective = not use_perspective
			_update_hud_text()
		elif k.keycode == KEY_O:
			outline_enabled = not outline_enabled
			for om in outline_materials:
				om.set_shader_parameter("outline_width", om.get_meta("orig_w", 0.015) if outline_enabled else 0.0)
			_update_hud_text()
	elif event is InputEventMouseButton and event.pressed:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom_mult = clampf(zoom_mult * 0.92, 0.65, 1.45)
			_update_hud_text()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom_mult = clampf(zoom_mult * 1.08, 0.65, 1.45)
			_update_hud_text()


func _process(delta: float) -> void:
	# Simpan orig_w sekali untuk sakelar [O]
	for om in outline_materials:
		if not om.has_meta("orig_w"):
			om.set_meta("orig_w", om.get_shader_parameter("outline_width"))

	# Pendar halus obor teras sore
	torch_time += delta
	if torch_light != null:
		torch_light.light_energy = 1.25 + 0.16 * sin(torch_time * 7.5) + 0.08 * sin(torch_time * 13.0)

	_apply_camera_settings(delta)

	# Catat kinerja waktu bingkai langsung (median & p95 sederhana)
	frame_times_ms.append(delta * 1000.0)
	if frame_times_ms.size() > 120:
		frame_times_ms.pop_front()
	var fps := Engine.get_frames_per_second()
	var sorted: Array[float] = frame_times_ms.duplicate()
	sorted.sort()
	var med: float = sorted[sorted.size() / 2] if sorted.size() > 0 else 0.0
	var p95: float = sorted[int(sorted.size() * 0.95)] if sorted.size() > 0 else 0.0
	if perf_label != null:
		perf_label.text = "FPS: %d | Med: %.1f ms | P95: %.1f ms\nKecepatan Wira: %.2f m/dtk | Klip: %s" % [
			fps, med, p95, wira.actual_speed, wira.current_anim
		]

	if auto_test_mode:
		_step_auto_test(fps, med, p95)
	elif auto_profile_mode:
		profile_elapsed += delta
		# Pemanasan 0.8 dtk, lalu rekam sampel murni tanpa screenshot selama 2.5 dtk (dengan Wira berjalan melingkar!)
		var ang := profile_elapsed * 1.4
		wira.global_position = Vector3(cos(ang) * 1.2, 0.0, sin(ang) * 1.2)
		wira.rotation.y = atan2(-sin(ang), cos(ang))
		if profile_elapsed > 0.8:
			profile_samples_ms.append(delta * 1000.0)
		if profile_elapsed >= 3.3:
			var ps: Array[float] = profile_samples_ms.duplicate()
			ps.sort()
			var p_med: float = ps[ps.size() / 2] if ps.size() > 0 else 0.0
			var p_95: float = ps[int(ps.size() * 0.95)] if ps.size() > 0 else 0.0
			var avg_fps: float = 1000.0 / max(p_med, 0.01)
			print("PROFIL_RTX3050_MURNI | samples=%d | med=%.2fms (%.0f FPS) | p95=%.2fms | fps_engine=%d" % [ps.size(), p_med, avg_fps, p_95, fps])
			get_tree().quit(0)


func _step_auto_test(fps: int, med: float, p95: float) -> void:
	auto_test_frame += 1
	var base := ProjectSettings.globalize_path(auto_out_dir)
	if auto_test_frame == 15:
		# 1. Default 15% Perspektif Sempit FOV 28° (Diam)
		_save_shot(base.path_join("01_godot_persp28_15pct_diam.png"))
	elif auto_test_frame == 25:
		# 2. Pose Periksa menghadap Mbok Sari di dekat rumah!
		wira.global_position = Vector3(-1.35, 0.0, -0.55)
		wira.rotation.y = deg_to_rad(-115.0)
		wira._play_clip("periksa", 1.0)
		cam_focus = wira.global_position + Vector3(0.0, 0.92, 0.0)
		_apply_camera_settings(1.0)
	elif auto_test_frame == 36:
		_save_shot(base.path_join("02_godot_persp28_15pct_periksa.png"))
	elif auto_test_frame == 44:
		# 3. Preset [3] Lebih Dekat 18% (130 px) saat Jalan di pertigaan
		active_preset = 3
		wira.global_position = Vector3(0.15, 0.0, 0.20)
		wira.rotation.y = deg_to_rad(32.0)
		wira._play_clip("jalan", 1.0)
		cam_focus = wira.global_position + Vector3(0.0, 0.92, 0.0)
		_update_hud_text()
		_apply_camera_settings(1.0)
	elif auto_test_frame == 55:
		_save_shot(base.path_join("03_godot_persp28_18pct_jalan.png"))
	elif auto_test_frame == 63:
		# 4. Ortografis 15% (banding langsung Hades vs Ravenswatch di Godot!)
		active_preset = 2
		use_perspective = false
		wira._play_clip("diam", 1.0)
		_update_hud_text()
		_apply_camera_settings(1.0)
	elif auto_test_frame == 74:
		_save_shot(base.path_join("04_godot_ortho_15pct_diam.png"))
	elif auto_test_frame == 82:
		print("UJI_OTOMATIS_SELESAI | fps=%d med=%.2fms p95=%.2fms" % [fps, med, p95])
		get_tree().quit(0)


func _save_shot(abs_path: String) -> void:
	var img := get_viewport().get_texture().get_image()
	if img != null:
		img.save_png(abs_path)
		print("SAVED_SHOT: ", abs_path)


func _apply_camera_settings(delta: float) -> void:
	var lead := Vector3.ZERO
	if wira.velocity.length() > 0.2:
		lead = wira.velocity.normalized() * (0.85 if wira.is_sprinting else 0.25)
	var desired_focus := wira.global_position + Vector3(0.0, 0.92, 0.0) + lead
	cam_focus = cam_focus.lerp(desired_focus, 1.0 - exp(-7.5 * delta))

	var p: Dictionary = PRESETS[active_preset]
	if use_perspective:
		cam.projection = Camera3D.PROJECTION_PERSPECTIVE
		cam.fov = DEFAULT_FOV
		var d := float(p["dist"]) * zoom_mult
		cam.global_position = cam_focus + cam_dir * d
	else:
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.size = float(p["ortho"]) * zoom_mult
		cam.global_position = cam_focus + cam_dir * 26.0
	cam.look_at(cam_focus, Vector3.UP)


func _update_hud_text() -> void:
	if info_label == null:
		return
	var proj_txt := "Perspektif Sempit FOV 28° (ala Ravenswatch)" if use_perspective else "Ortografis (ala Hades)"
	var p_label: String = PRESETS[active_preset]["label"]
	info_label.text = (
		"UJI KAMERA MIRING 3D — Opsi T1 + P1 (~6,24 Kepala)\n"
		+ "Sudut: Azimut +40° · Elevasi 38° | Proyeksi: %s\n"
		+ "Jarak: %s (Zoom %.0f%%) | Tinta #231815: %s\n"
		+ "Kontrol: [WASD] Jalan · [Shift] Sprint · [E/Spasi] Periksa · [1/2/3] Jarak · [Scroll] Zoom · [P] Persp/Ortho · [O] Tinta"
	) % [proj_txt, p_label, (1.0 / zoom_mult) * 100.0, "AKTIF" if outline_enabled else "MATI"]
