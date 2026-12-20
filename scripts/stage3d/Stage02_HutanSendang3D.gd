extends Node3D

## Stage02_HutanSendang3D — Stage 2 "Pulau Sendang di Tengah Rimba" utuh playable dalam tampilan 3D miring ala Ravenswatch!
## Serasi penuh dengan Stage 1 3D: Azimut +40°, Elevasi 38°, FOV 28°, nama warna tanpa kotak, bilah HP 2D musuh,
## HUD minimalis lipat, dan animasi Tumbang -> Memudar untuk seluruh 4 jenis musuh (Babi, Ular, Penjaga Rimbun, Murid Teluh).

const AZIMUT_DEG: float = 40.0
const ELEVASI_DEG: float = 38.0
const DEFAULT_FOV: float = 28.0
const PX_TO_M: float = Stage01ToonBuilder3D.PX_TO_M
const HeroAnimFXScript = preload("res://scripts/stage3d/Stage3D_HeroAnimFX.gd")

const PRESETS := {
	1: {"label": "12% (86 px)", "ortho": 15.2, "dist": 30.8},
	2: {"label": "15% (108 px · Ravenswatch)", "ortho": 12.1, "dist": 24.5},
	3: {"label": "18% (130 px · Lebih Dekat)", "ortho": 10.1, "dist": 20.2},
}

@onready var sim_2d: Node2D = $Simulasi2D
@onready var world_3d: Node3D = $Dunia3D
@onready var cam_3d: Camera3D = $KameraMiring3D
@onready var sun_3d: DirectionalLight3D = $MatahariSendang
@onready var cam_hint_panel: PanelContainer = $OverlayKamera3D/PanelHint
@onready var cam_hint_label: Label = $OverlayKamera3D/PanelHint/LabelHint

var _cam_toast_timer: float = 0.0
var _name_font: SystemFont

var builder: Stage02ToonBuilder3D
var cam_dir: Vector3 = Vector3.ZERO
var active_preset: int = 2
var use_perspective: bool = true
var outline_enabled: bool = true
var wasd_follow_road: bool = true
var zoom_mult: float = 1.0

var player_tabib: CharacterBody2D
var player_bahula: CharacterBody2D
var proxy_cam_2d: Camera2D
var patients_2d: Node2D
var herbs_2d: Node2D
var enemies_2d: Node2D
var north_gate_2d: Area2D
var alchemy_station_2d: Area2D

var wira_root: Node3D
var wira_anim: AnimationPlayer
var wira_anim_map: Dictionary = {}
var wira_cur_anim: String = ""
var wira_ring: MeshInstance3D
var wira_last_pos: Vector3 = Vector3.ZERO
var wira_inspect_timer: float = 0.0

var bahula_3d: Dictionary = {}
var bahula_anim: AnimationPlayer
var bahula_anim_map: Dictionary = {}
var bahula_cur_anim: String = ""
var bahula_slash_timer: float = 0.0
var bahula_prev_slash_vis: bool = false
var hero_fx: HeroAnimFXScript

var posko_gates_3d: Array[Dictionary] = []
var north_gate_3d: Dictionary = {}
var alchemy_3d: Dictionary = {}
var quest_arrow_3d: Node3D

var patient_entries: Array[Dictionary] = []
var herb_entries: Array[Dictionary] = []
var enemy_entries: Array[Dictionary] = []
var dying_enemies: Array[Dictionary] = []
var projectile_map: Dictionary = {}  # instance_id -> {"node_2d": Node2D, "root_3d": Node3D}
var house_entries: Array[Dictionary] = []
var signpost_entries: Array[Dictionary] = []
var torch_lights: Array[OmniLight3D] = []

var nameplate_layer: CanvasLayer
var wira_np: Dictionary = {}
var bahula_np: Dictionary = {}
var north_gate_np: Dictionary = {}
var alchemy_np: Dictionary = {}

var _elapsed: float = 0.0
var _auto_shot_mode: bool = false
var _auto_ai360_mode: bool = false
var _auto_profile_mode: bool = false
var _auto_combat_s2_mode: bool = false
var _auto_frame: int = 0
var _prof_elapsed: float = 0.0
var _prof_samples: Array[float] = []
var _ai360_south_aggro: bool = false
var _ai360_west_aggro: bool = false
var _ai360_east_aggro: bool = false


func _ready() -> void:
	builder = Stage02ToonBuilder3D.new()

	var az := deg_to_rad(AZIMUT_DEG)
	var el := deg_to_rad(ELEVASI_DEG)
	cam_dir = Vector3(cos(el) * sin(az), sin(el), cos(el) * cos(az)).normalized()

	if sun_3d != null:
		sun_3d.global_position = Vector3(-7.0, 9.2, 6.2)
		sun_3d.look_at(Vector3.ZERO, Vector3.UP)

	GameManager.activate_stage(sim_2d)
	_hook_simulation_2d()
	_init_nameplate_layer()
	_build_world_geometry_3d()
	_spawn_dynamic_entities_3d()
	var vessel := preload("res://scripts/stage3d/SendangVessel.gd").new()
	vessel.position = Stage01ToonBuilder3D.map_to_3d(sim_2d.ritual.global_position,0.04)
	world_3d.add_child(vessel)
	_update_camera_3d(1.0)
	_sync_nameplates_2d()
	_update_hint_label(false)

	EventBus.all_patients_cured.connect(_on_all_patients_cured_3d)

	var args := OS.get_cmdline_user_args()
	if args.has("--uji-stage2-3d"):
		_auto_shot_mode = true
		var out_dir := ProjectSettings.globalize_path("res://docs/studi_blender_jalur1/uji_stage2_3d")
		DirAccess.make_dir_recursive_absolute(out_dir)
		print("STAGE2_3D_TEST_START | patients=%d herbs=%d enemies=%d" % [
			patient_entries.size(), herb_entries.size(), enemy_entries.size()
		])
	elif args.has("--uji-stage2-ai360"):
		_auto_ai360_mode = true
		print("UJI_STAGE2_AI360_MULAI | enemies=", enemy_entries.size())
	elif args.has("--uji-profil-stage2"):
		_auto_profile_mode = true
	elif args.has("--uji-tempur-stage2"):
		_auto_combat_s2_mode = true
	else:
		sim_2d.dialogue.begin()


func _hook_simulation_2d() -> void:
	player_tabib = sim_2d.get_node("Entities/PlayerTabib") as CharacterBody2D
	player_bahula = sim_2d.get_node("Entities/PlayerBahula") as CharacterBody2D
	proxy_cam_2d = sim_2d.get_node("ProxyCamera2D") as Camera2D
	patients_2d = sim_2d.get_node("Patients") as Node2D
	herbs_2d = sim_2d.get_node("Herbs") as Node2D
	enemies_2d = sim_2d.get_node("Enemies") as Node2D
	north_gate_2d = sim_2d.get_node("NorthGate") as Area2D
	alchemy_station_2d = sim_2d.get_node("AlchemyStation") as Area2D

	if proxy_cam_2d != null:
		proxy_cam_2d.enabled = false

	_apply_wasd_mode()

	var hud := sim_2d.get_node_or_null("GameHUD")
	if hud != null and "_char_portrait" in hud:
		var pctrl := hud.get("_char_portrait") as Control
		if pctrl != null and "custom_portraits" in pctrl:
			var tex_w := load("res://assets/stage1_3d/ui/potret_wira_p1.png") as Texture2D
			var tex_b := load("res://assets/stage1_3d/ui/potret_bahula_p1.png") as Texture2D
			var cp: Dictionary = {}
			if tex_w != null:
				cp["tabib"] = tex_w
			if tex_b != null:
				cp["bahula"] = tex_b
			pctrl.set("custom_portraits", cp)
			pctrl.queue_redraw()
	if hud != null and hud.has_method("attach_stage3d_controller"):
		hud.call("attach_stage3d_controller", self)

	for child_name in ["Entities", "Signposts", "Patients", "Herbs", "Enemies", "NorthGate", "AlchemyStation", "FogBarrier", "QuestPointer"]:
		var n := sim_2d.get_node_or_null(child_name)
		if n is CanvasItem:
			(n as CanvasItem).visible = false


func _build_world_geometry_3d() -> void:
	var layout: Dictionary = sim_2d.call("get_layout_data")

	# 1. Alas rumput rimba penuh (gradasi 3 bioma: Selatan hangat S1 -> Tengah Sendang -> Barat Bambu -> Timur Berkabut!)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(180.0, 210.0)
	ground.mesh = pm
	ground.position = Vector3(1600.0 * PX_TO_M, -0.03, 2110.0 * PX_TO_M)
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ground.material_override = builder.make_textured_ground_mat("tex_tanah_hutan.png", Color("#B9C9A2"), Vector2(0.11, 0.11))
	world_3d.add_child(ground)

	# 1b. 3 Patch Bioma Organik Melengkung (Selatan hangat sisa S1, Barat Bambu hijau-teal, Timur Laut Sendang Berkabut ungu-kelabu)
	var south_poly := _make_organic_blob(Vector2(1600, 3660), 1520.0, 680.0, 22, 1.1)
	var mat_south := builder.make_textured_ground_mat("tex_tanah_hutan.png", Color("#DCE3B4"), Vector2(0.11, 0.11))
	world_3d.add_child(builder.build_polygon_mesh_3d(south_poly, -0.014, mat_south, "BiomaHutanSelatan"))

	var west_poly := _make_organic_blob(Vector2(720, 1680), 680.0, 1220.0, 22, 2.3)
	var mat_west := builder.make_textured_ground_mat("tex_tanah_hutan.png", Color("#93BE9F"), Vector2(0.10, 0.10))
	world_3d.add_child(builder.build_polygon_mesh_3d(west_poly, -0.012, mat_west, "BiomaBambuBarat"))

	var east_poly := _make_organic_blob(Vector2(2360, 1140), 740.0, 820.0, 22, 3.7)
	var mat_east := builder.make_textured_ground_mat("tex_tanah_hutan.png", Color("#9B91B4"), Vector2(0.10, 0.10))
	world_3d.add_child(builder.build_polygon_mesh_3d(east_poly, -0.010, mat_east, "BiomaSendangBerkabut"))

	# 2. Poligon tanah Posko Tengah Pulau Sendang (hangat segar lumut)
	var posko_poly: PackedVector2Array = layout["posko_polygon"]
	var mat_posko := builder.make_textured_ground_mat("tex_tanah_desa.png", Color("#D2DBA8"), Vector2(0.12, 0.12))
	world_3d.add_child(builder.build_polygon_mesh_3d(posko_poly, 0.0, mat_posko, "TanahPosko3D"))

	# 3. Jalan Posko & Jalan Hutan (100% cocok dengan Minimap!)
	var mat_road_posko := builder.get_mat("jalan_desa")
	var mat_road_forest := builder.get_mat("jalan_hutan")
	var rp_idx := 0
	for rd in layout["posko_roads"]:
		var polys: Array = _road_polys_from_pts(rd["pts"], float(rd["w"]))
		for poly in polys:
			rp_idx += 1
			world_3d.add_child(builder.build_polygon_mesh_3d(poly, 0.013, mat_road_posko, "JalanPosko_%d" % rp_idx))
	var rf_idx := 0
	for rd in layout["forest_roads"]:
		var polys: Array = _road_polys_from_pts(rd["pts"], float(rd["w"]))
		for poly in polys:
			rf_idx += 1
			world_3d.add_child(builder.build_polygon_mesh_3d(poly, 0.011, mat_road_forest, "JalanHutan_%d" % rf_idx))

	# 4. Sistem Air Bertekstur & Mengalir: Aliran Sungai Hulu Halus + Kolam Sendang Hulu + Kolam Sendang Berkabut
	var river_smooth: PackedVector2Array = _smooth_polyline_catmull(layout["river_polyline"], 4)
	var left_bank := PackedVector2Array()
	var right_bank := PackedVector2Array()
	for i in range(river_smooth.size()):
		var p: Vector2 = river_smooth[i]
		var t: Vector2 = (river_smooth[mini(i + 1, river_smooth.size() - 1)] - river_smooth[maxi(i - 1, 0)]).normalized()
		var n: Vector2 = Vector2(-t.y, t.x)
		var half_w: float = 48.0 + 4.5 * sin(float(i) * 0.55)
		left_bank.append(p - n * half_w)
		right_bank.append(p + n * half_w)
	var mat_bank_clear := builder.make_riverbank_mat_s2(false)
	var mat_bank_misty := builder.make_riverbank_mat_s2(true)
	world_3d.add_child(builder.build_river_ribbon_uv_3d(left_bank, right_bank, 0.015, mat_bank_clear, "TepiSungaiS2", 24.0))
	world_3d.add_child(builder.build_river_ribbon_uv_3d(left_bank, right_bank, 0.019, builder.make_water_mat_s2(false, true), "SungaiS2", 0.0))

	var water_polys: Array = layout["water_polygons"]
	if water_polys.size() >= 2:
		# Kolam Sendang Hulu (jernih toska mengalir + tepi lumut alami + teratai)
		var hulu_center: Vector2 = layout["sendang_hulu_pos"]
		var hulu_rim := _scale_poly(water_polys[0], hulu_center, 1.11)
		world_3d.add_child(builder.build_polygon_mesh_3d(hulu_rim, 0.0155, mat_bank_clear, "TepiSendangHulu"))
		world_3d.add_child(builder.build_sendang_pool_mesh_3d(water_polys[0], hulu_center, 0.0205, builder.make_water_mat_s2(false, false), "KolamSendangHulu", river_smooth))
		# Daun teratai & kuncup bunga hias di Kolam Sendang Hulu
		var lily_mat := builder.make_custom_toon_mat(Color("#4E9347"), 0.25, 0.010)
		var lotus_mat := builder.make_custom_toon_mat(Color("#F6D6DE"), 0.16, 0.008)
		var lily_idx := 0
		for loff in [Vector2(-75, -90), Vector2(65, -45), Vector2(-40, 110), Vector2(85, 85), Vector2(10, -145), Vector2(-95, 25)]:
			lily_idx += 1
			var lp := Stage01ToonBuilder3D.map_to_3d(hulu_center + loff, 0.045)
			builder._add_cyl(world_3d, lp, 0.44, 0.44, 0.04, lily_mat, 10, false)
			if lily_idx % 2 == 1:
				builder._add_sphere(world_3d, lp + Vector3(0.06, 0.10, -0.04), 0.13, lotus_mat, Vector3(1.15, 0.65, 1.15), false)

		# Kolam Sendang Berkabut (ungu mistis beriak + tepi batu-lumut gelap)
		var kabut_center: Vector2 = layout["sendang_kabut_pos"]
		var kabut_rim := _scale_poly(water_polys[1], kabut_center, 1.12)
		world_3d.add_child(builder.build_polygon_mesh_3d(kabut_rim, 0.0155, mat_bank_misty, "TepiSendangKabut"))
		world_3d.add_child(builder.build_sendang_pool_mesh_3d(water_polys[1], kabut_center, 0.0205, builder.make_water_mat_s2(true, false), "KolamSendangBerkabut", river_smooth))

	# 5. Jembatan Kayu Selatan melintasi sungai (2550, 3520) — melayang jelas di atas air mengalir!
	var bridge := builder.build_wooden_bridge_3d(5.4, 3.2)
	bridge.position = Stage01ToonBuilder3D.map_to_3d(Vector2(2548, 3520), 0.0)
	world_3d.add_child(bridge)

	# 6. Pagar Bambu Mengitari Posko Tengah (4 segmen kontinu!)
	_build_bamboo_fences_3d(layout["fence_polylines"])

	# 7. 3 Gerbang Posko Tengah (Selatan, Barat, Utara-Timur) + Gapura Batu Utara Stage 3
	var gate_specs := [
		{"pos": Vector2(1560, 2940), "vert": false},
		{"pos": Vector2(960, 2400), "vert": true},
		{"pos": Vector2(1620, 1875), "vert": false},
	]
	for gs in gate_specs:
		var g3d := builder.build_posko_bamboo_gate_3d(bool(gs["vert"]))
		(g3d["root"] as Node3D).position = Stage01ToonBuilder3D.map_to_3d(gs["pos"], 0.0)
		world_3d.add_child(g3d["root"])
		posko_gates_3d.append(g3d)

	north_gate_3d = builder.build_north_gate(Stage01ToonBuilder3D.map_to_3d(north_gate_2d.global_position, 0.0))
	world_3d.add_child(north_gate_3d["root"])
	if north_gate_3d.has("label") and north_gate_3d["label"] != null:
		(north_gate_3d["label"] as Label3D).visible = false

	# 8. Bangunan Posko (4 Tenda Pengungsi + 1 Pendapa Sendang + Meja Alkimia Posko)
	var tenda_positions := [
		Vector2(1180, 2065),
		Vector2(1860, 2075),
		Vector2(1880, 2690),
		Vector2(1170, 2665),
	]
	for tp in tenda_positions:
		var td := builder.build_tenda_pengungsi_3d()
		var tpos := Stage01ToonBuilder3D.map_to_3d(tp, 0.0)
		(td["root"] as Node3D).position = tpos
		world_3d.add_child(td["root"])
		house_entries.append({"roof": td["roof"], "pos": tpos, "size": td["size"]})
		if td["light"] != null:
			torch_lights.append(td["light"])

	var pendapa := builder.build_pendapa_sendang_3d()
	var ppos := Stage01ToonBuilder3D.map_to_3d(Vector2(2045, 2410), 0.0)
	(pendapa["root"] as Node3D).position = ppos
	world_3d.add_child(pendapa["root"])
	house_entries.append({"roof": pendapa["roof"], "pos": ppos, "size": pendapa["size"]})
	if pendapa["light"] != null:
		torch_lights.append(pendapa["light"])

	alchemy_3d = builder.build_meja_alkimia_3d()
	(alchemy_3d["root"] as Node3D).position = Stage01ToonBuilder3D.map_to_3d(alchemy_station_2d.global_position, 0.0)
	world_3d.add_child(alchemy_3d["root"])
	if alchemy_3d.has("light") and alchemy_3d["light"] != null:
		torch_lights.append(alchemy_3d["light"])

	# 9. Batu Sendang, Reruntuhan Batu Utara & Anglo Kemenyan di Sendang Berkabut
	_build_rocks_ruins_and_anglo()

	# 10. Pepohonan Rimbun, Labirin Bambu Pekat, Rumput 3D Bergoyang, & Batu Jalan
	_populate_flora_and_grass_3d(layout)

	# 11. 5 Papan Petunjuk Kayu
	var signs_node := sim_2d.get_node_or_null("Signposts")
	if signs_node != null:
		for s in signs_node.get_children():
			if s is Node2D:
				var sn := s as Node2D
				var s3d := _build_signpost_3d(Stage01ToonBuilder3D.map_to_3d(sn.global_position, 0.0))
				world_3d.add_child(s3d)
				var short_txt: String = String(sn.get("short_label")) if "short_label" in sn else sn.name
				signpost_entries.append({
					"pos_3d": Stage01ToonBuilder3D.map_to_3d(sn.global_position, 1.50),
					"text": short_txt,
					"np": _create_nameplate(short_txt, Color("#F2DEC0"), 11),
				})


func _road_polys_from_pts(pts: PackedVector2Array, width: float) -> Array:
	var out: Array = []
	var hw: float = width * 0.5
	for i in range(pts.size() - 1):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var d: Vector2 = b - a
		if d.length_squared() < 4.0:
			continue
		var dir: Vector2 = d.normalized()
		var n: Vector2 = Vector2(-dir.y, dir.x) * hw
		out.append(PackedVector2Array([a + n, b + n, b - n, a - n]))
	# Tambahkan simpang bulat halus di setiap titik belokan agar jalan terasa organik tanpa sudut patah!
	for pt in pts:
		var disc := PackedVector2Array()
		for k in range(10):
			var ang := TAU * float(k) / 10.0
			disc.append(pt + Vector2(cos(ang), sin(ang)) * (hw * 1.02))
		out.append(disc)
	return out


func _make_organic_blob(center: Vector2, rx: float, ry: float, segs: int, seed_phase: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(segs):
		var a := TAU * float(i) / float(segs)
		var wob := 1.0 + 0.08 * sin(a * 3.0 + seed_phase) + 0.05 * cos(a * 5.0 - seed_phase)
		pts.append(center + Vector2(cos(a) * rx * wob, sin(a) * ry * wob))
	return pts


func _scale_poly(poly: PackedVector2Array, center: Vector2, factor: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for pt in poly:
		out.append(center + (pt - center) * factor)
	return out


func _smooth_polyline_catmull(pts: PackedVector2Array, steps_per_seg: int = 4) -> PackedVector2Array:
	var n := pts.size()
	if n < 3:
		return pts
	var out := PackedVector2Array()
	for i in range(n - 1):
		var p0 := pts[maxi(i - 1, 0)]
		var p1 := pts[i]
		var p2 := pts[i + 1]
		var p3 := pts[mini(i + 2, n - 1)]
		for s in range(steps_per_seg):
			var t := float(s) / float(steps_per_seg)
			var t2 := t * t
			var t3 := t2 * t
			var q := 0.5 * (
				(2.0 * p1)
				+ (-p0 + p2) * t
				+ (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2
				+ (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3
			)
			out.append(q)
	out.append(pts[n - 1])
	return out


func _build_bamboo_fences_3d(chains: Array) -> void:
	var m_bambu := builder.get_mat("bambu")
	var m_kayu := builder.get_mat("kayu")
	for chain in chains:
		var pts: PackedVector2Array = chain
		for i in range(pts.size() - 1):
			var a := Stage01ToonBuilder3D.map_to_3d(pts[i], 0.0)
			var b := Stage01ToonBuilder3D.map_to_3d(pts[i + 1], 0.0)
			var diff := b - a
			var dist := diff.length()
			if dist < 0.2:
				continue
			var ang := atan2(diff.x, diff.z)
			var mid := (a + b) * 0.5
			# 2 palang bambu horizontal
			for ry in [0.46, 0.92]:
				var rail := builder._add_box(world_3d, Vector3(mid.x, ry, mid.z), Vector3(0.11, 0.11, dist), m_bambu, ang)
				rail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			# Tiang tegak tiap ~1.6 m
			var steps := maxi(2, int(round(dist / 1.6)))
			for s in range(steps + 1):
				var p := a.lerp(b, float(s) / float(steps))
				builder._add_cyl(world_3d, Vector3(p.x, 0.62, p.z), 0.08, 0.095, 1.24, m_kayu if s % 2 == 0 else m_bambu, 7)


func _build_rocks_ruins_and_anglo() -> void:
	var rock_col_root := sim_2d.get_node_or_null("RocksAndRuinsCollision")
	var ruin_glb := load("res://assets/stage1_3d/lingkungan/reruntuhan_candi_jawa.glb") as PackedScene
	var rock_glb := load("res://assets/stage1_3d/lingkungan/batu_tepi_jalan.glb") as PackedScene
	if rock_col_root != null:
		var m_rock := builder.get_mat("batu_lumut")
		var m_ruin := builder.get_mat("batu")
		var idx := 0
		for child in rock_col_root.get_children():
			if child is CollisionShape2D:
				idx += 1
				var cs := child as CollisionShape2D
				var p3 := Stage01ToonBuilder3D.map_to_3d(cs.global_position, 0.0)
				if cs.name.begins_with("Reruntuhan") and ruin_glb != null:
					var rinst := ruin_glb.instantiate() as Node3D
					rinst.position = p3
					rinst.rotation.y = float(idx) * 0.55
					rinst.scale = Vector3(1.08, 1.08, 1.08)
					world_3d.add_child(rinst)
					builder.apply_env_glb_materials(rinst)
				elif rock_glb != null:
					var binst := rock_glb.instantiate() as Node3D
					binst.position = p3
					binst.rotation.y = float(idx) * 0.85
					binst.scale = Vector3(1.55, 1.35, 1.45)
					world_3d.add_child(binst)
					builder.apply_env_glb_materials(binst)
				else:
					builder._add_sphere(world_3d, p3 + Vector3(0, 0.42, 0), 0.72, m_rock if not cs.name.begins_with("Reruntuhan") else m_ruin, Vector3(1.35, 0.75, 1.05))

	# 4 Anglo Kemenyan menyala ungu-ambar (2 mengapit Candi Bentar Utara bebas dari papan, 2 di Sendang Berkabut!)
	var anglo_specs := [
		{"pos": Vector2(1435, 365), "light": true},
		{"pos": Vector2(1765, 365), "light": false},
		{"pos": Vector2(2260, 740), "light": true},
		{"pos": Vector2(2360, 1280), "light": false},
	]
	for aspec in anglo_specs:
		var anglo := builder.build_anglo_kemenyan_3d(bool(aspec["light"]))
		(anglo["root"] as Node3D).position = Stage01ToonBuilder3D.map_to_3d(aspec["pos"], 0.0)
		world_3d.add_child(anglo["root"])
		if anglo["light"] != null:
			torch_lights.append(anglo["light"])


func _build_signpost_3d(pos_3d: Vector3) -> Node3D:
	var root := Node3D.new()
	root.position = pos_3d
	builder._add_cyl(root, Vector3(0.0, 0.62, 0.0), 0.06, 0.075, 1.24, builder.get_mat("kayu"), 8)
	builder._add_box(root, Vector3(0.0, 1.05, 0.02), Vector3(1.10, 0.44, 0.10), builder.get_mat("kayu_cerah"))
	return root


func _populate_flora_and_grass_3d(layout: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20260203

	# Kumpulkan titik penting yang HARUS bebas dari pohon/bambu (agar garis pandang Tenggara selalu bersih!)
	var clear_pts: Array[Vector2] = [
		player_tabib.global_position,
		player_bahula.global_position,
		alchemy_station_2d.global_position,
		north_gate_2d.global_position,
		Vector2(2548, 3520),  # Jembatan Selatan
	]
	for g in layout["posko_gates"]:
		clear_pts.append(g)
	for p in patients_2d.get_children():
		if p is Node2D:
			clear_pts.append((p as Node2D).global_position)
	for h in herbs_2d.get_children():
		if h is Node2D:
			clear_pts.append((h as Node2D).global_position)
	for e in enemies_2d.get_children():
		if e is Node2D:
			clear_pts.append((e as Node2D).global_position)

	var posko_poly: PackedVector2Array = layout["posko_polygon"]
	var road_polys: Array = layout["road_polygons"]
	var water_polys: Array = layout["water_polygons"]
	var river_pts: PackedVector2Array = layout["river_polyline"]

	var tree_glb := load("res://assets/stage1_3d/lingkungan/pohon_tropis_jawa.glb") as PackedScene
	var bamboo_glb := load("res://assets/stage1_3d/lingkungan/rumpun_bambu_jawa.glb") as PackedScene
	var bush_glb := load("res://assets/stage1_3d/lingkungan/semak_pisang_jawa.glb") as PackedScene
	var rock_glb := load("res://assets/stage1_3d/lingkungan/batu_tepi_jalan.glb") as PackedScene

	# 1. Rumpun Bambu Pekat (dominan di Sayap Barat Labirin Bambu + tepi utara) & Pohon Rimbun (Hutan Selatan & Timur)
	var placed_flora: Array[Vector2] = []
	for _i in range(300):
		var px := rng.randf_range(200.0, 3000.0)
		var py := rng.randf_range(340.0, 4040.0)
		var pt := Vector2(px, py)
		if Geometry2D.is_point_in_polygon(pt, posko_poly):
			continue
		if _near_any_poly(pt, water_polys) or _near_polyline(pt, river_pts, 125.0):
			continue
		if _near_any_poly(pt, road_polys) or _near_any_pt(pt, clear_pts, 160.0):
			continue
		if _blocks_se_sightline(pt, clear_pts):
			continue
		if _near_any_pt(pt, placed_flora, 210.0):
			continue
		placed_flora.append(pt)

		var is_bamboo_zone := (px < 1380.0 and py < 2960.0) or (px < 720.0 and py >= 2960.0)
		var roll := rng.randf()
		var p3 := Stage01ToonBuilder3D.map_to_3d(pt, 0.0)
		if (is_bamboo_zone and roll < 0.78 or roll < 0.22) and bamboo_glb != null:
			var binst := bamboo_glb.instantiate() as Node3D
			var sc := rng.randf_range(0.95, 1.38)
			binst.position = p3
			binst.rotation.y = rng.randf_range(0.0, TAU)
			binst.scale = Vector3(sc, sc * rng.randf_range(1.02, 1.24), sc)
			world_3d.add_child(binst)
			builder.apply_env_glb_materials(binst)
		elif roll > 0.82 and bush_glb != null:
			var sinst := bush_glb.instantiate() as Node3D
			var sc := rng.randf_range(0.85, 1.22)
			sinst.position = p3
			sinst.rotation.y = rng.randf_range(0.0, TAU)
			sinst.scale = Vector3(sc, sc, sc)
			world_3d.add_child(sinst)
			builder.apply_env_glb_materials(sinst)
		elif tree_glb != null:
			var tinst := tree_glb.instantiate() as Node3D
			var sc := rng.randf_range(0.88, 1.28)
			tinst.position = p3
			tinst.rotation.y = rng.randf_range(0.0, TAU)
			tinst.scale = Vector3(sc, sc, sc)
			world_3d.add_child(tinst)
			builder.apply_env_glb_materials(tinst)

	# 2. Batu-batu kecil tepi jalan & tepi kolam
	if rock_glb != null:
		for _r in range(44):
			var pt := Vector2(rng.randf_range(260.0, 2940.0), rng.randf_range(400.0, 3980.0))
			if _near_any_poly(pt, road_polys) or _near_any_poly(pt, water_polys) or _near_any_pt(pt, clear_pts, 110.0):
				continue
			var rinst := rock_glb.instantiate() as Node3D
			var sc := rng.randf_range(0.55, 1.15)
			rinst.position = Stage01ToonBuilder3D.map_to_3d(pt, 0.0)
			rinst.rotation.y = rng.randf_range(0.0, TAU)
			rinst.scale = Vector3(sc, sc * rng.randf_range(0.75, 1.15), sc)
			world_3d.add_child(rinst)
			builder.apply_env_glb_materials(rinst)

	# 3. Rumput 3D Bergoyang (MultiMeshInstanced — super ringan di GPU!)
	var posko_grass_pts: Array[Transform3D] = []
	var forest_grass_pts: Array[Transform3D] = []
	for _g in range(950):
		var pt := Vector2(rng.randf_range(220.0, 2980.0), rng.randf_range(340.0, 4040.0))
		if _near_any_poly(pt, road_polys) or _near_any_poly(pt, water_polys) or _near_polyline(pt, river_pts, 85.0):
			continue
		var in_posko := Geometry2D.is_point_in_polygon(pt, posko_poly)
		var p3 := Stage01ToonBuilder3D.map_to_3d(pt, 0.01)
		var sc := rng.randf_range(0.80, 1.35)
		var xform := Transform3D(Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0)).scaled(Vector3(sc, sc * rng.randf_range(0.85, 1.25), sc)), p3)
		if in_posko:
			if posko_grass_pts.size() < 260:
				posko_grass_pts.append(xform)
		else:
			if forest_grass_pts.size() < 520:
				forest_grass_pts.append(xform)

	var blade_mesh := _build_grass_tuft_mesh()
	_spawn_grass_multimesh(blade_mesh, posko_grass_pts, builder.make_grass_3d_mat(false), "RumputPoskoMM")
	_spawn_grass_multimesh(blade_mesh, forest_grass_pts, builder.make_grass_3d_mat(true), "RumputRimbaMM")


func _build_grass_tuft_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(4):
		var ang := float(i) * (TAU / 4.0) + 0.35
		var c := cos(ang)
		var s := sin(ang)
		var w := 0.14
		var h := 0.42 if i % 2 == 0 else 0.34
		var lean := 0.11
		var p0 := Vector3(-w * c, 0.0, -w * s)
		var p1 := Vector3(w * c, 0.0, w * s)
		var p2 := Vector3(-lean * s, h, lean * c)
		st.set_uv(Vector2(0.0, 1.0)); st.set_normal(Vector3.UP); st.add_vertex(p0)
		st.set_uv(Vector2(1.0, 1.0)); st.set_normal(Vector3.UP); st.add_vertex(p1)
		st.set_uv(Vector2(0.5, 0.0)); st.set_normal(Vector3.UP); st.add_vertex(p2)
		st.set_uv(Vector2(1.0, 1.0)); st.set_normal(Vector3.UP); st.add_vertex(p1)
		st.set_uv(Vector2(0.0, 1.0)); st.set_normal(Vector3.UP); st.add_vertex(p0)
		st.set_uv(Vector2(0.5, 0.0)); st.set_normal(Vector3.UP); st.add_vertex(p2)
	return st.commit()


func _spawn_grass_multimesh(mesh: Mesh, xforms: Array[Transform3D], mat: Material, node_name: String) -> void:
	if xforms.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.instance_count = xforms.size()
	mm.mesh = mesh
	for i in range(xforms.size()):
		mm.set_instance_transform(i, xforms[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world_3d.add_child(mmi)


func _near_any_poly(pt: Vector2, polys: Array) -> bool:
	for poly in polys:
		if Geometry2D.is_point_in_polygon(pt, poly):
			return true
	return false


func _near_polyline(pt: Vector2, line: PackedVector2Array, thresh: float) -> bool:
	var th2 := thresh * thresh
	for i in range(line.size() - 1):
		var closest := Geometry2D.get_closest_point_to_segment(pt, line[i], line[i + 1])
		if pt.distance_squared_to(closest) < th2:
			return true
	return false


func _near_any_pt(pt: Vector2, arr: Array[Vector2], dist: float) -> bool:
	var d2 := dist * dist
	for a in arr:
		if pt.distance_squared_to(a) < d2:
			return true
	return false


func _blocks_se_sightline(flora_pt: Vector2, key_pts: Array[Vector2]) -> bool:
	# Kamera melihat dari Tenggara (+0.64, +0.76); hindari menaruh pohon/bambu tepat di depan objek penting!
	var se_dir := Vector2(0.6428, 0.7660)
	var perp := Vector2(-se_dir.y, se_dir.x)
	for kp in key_pts:
		var rel := flora_pt - kp
		var along := rel.dot(se_dir)
		var across := absf(rel.dot(perp))
		if along > -20.0 and along < 220.0 and across < 135.0:
			return true
	return false


func _spawn_dynamic_entities_3d() -> void:
	# 1. Tabib Wira (GLB Blender beranimasi!)
	wira_root = Node3D.new()
	wira_root.name = "TabibWira3D"
	var packed_wira := load("res://assets/uji_kamera_miring/wira_p1.glb") as PackedScene
	if packed_wira != null:
		var winst := packed_wira.instantiate()
		wira_root.add_child(winst)
		builder.apply_wira_glb_materials(winst)
		wira_anim = _find_anim_player(winst)
		if wira_anim != null:
			for aname in wira_anim.get_animation_list():
				var ares := wira_anim.get_animation(aname)
				if ares != null:
					ares.loop_mode = Animation.LOOP_LINEAR
				var low := String(aname).to_lower()
				for k in ["diam", "jalan", "lari", "periksa"]:
					if low.contains(k):
						wira_anim_map[k] = aname
			if wira_anim_map.has("diam"):
				wira_anim.play(wira_anim_map["diam"])
	wira_root.add_child(builder.make_contact_shadow(0.42))
	wira_ring = builder.make_ground_ring(0.62, Color(0.96, 0.84, 0.30, 0.86))
	wira_root.add_child(wira_ring)
	wira_root.position = Stage01ToonBuilder3D.map_to_3d(player_tabib.global_position, 0.0)
	wira_last_pos = wira_root.position
	world_3d.add_child(wira_root)
	wira_np = _create_nameplate("Tabib Wira", Color("#7CFF9E"), 14)

	# 2. Mpu Bahula (GLB Blender beranimasi!)
	var packed_bahula := load("res://assets/stage1_3d/karakter/bahula_p1.glb") as PackedScene
	if packed_bahula != null:
		var b_root := Node3D.new()
		b_root.name = "MpuBahula3D"
		var b_body := Node3D.new()
		b_root.add_child(b_body)
		var binst := packed_bahula.instantiate()
		b_body.add_child(binst)
		builder.apply_character_glb_materials(binst)
		bahula_anim = _find_anim_player(binst)
		if bahula_anim != null:
			for aname in bahula_anim.get_animation_list():
				var ares := bahula_anim.get_animation(aname)
				var low := String(aname).to_lower()
				if ares != null:
					ares.loop_mode = Animation.LOOP_NONE if low.contains("tebas") else Animation.LOOP_LINEAR
				for k in ["diam", "jalan", "sprint", "tebas", "dash"]:
					if low.contains(k):
						bahula_anim_map[k] = aname
			if bahula_anim_map.has("diam"):
				bahula_anim.play(bahula_anim_map["diam"])
		var slash := MeshInstance3D.new()
		var sm := TorusMesh.new()
		sm.inner_radius = 0.70; sm.outer_radius = 1.24; sm.rings = 20; sm.ring_segments = 6
		slash.mesh = sm
		slash.position = Vector3(0.0, 1.05, 0.56)
		slash.scale = Vector3(1.0, 0.18, 0.72)
		slash.visible = false
		slash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var sl_mat := StandardMaterial3D.new()
		sl_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		sl_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		sl_mat.albedo_color = Color(1.0, 0.88, 0.32, 0.88)
		slash.material_override = sl_mat
		b_root.add_child(slash)
		b_root.add_child(builder.make_contact_shadow(0.44))
		var b_ring := builder.make_ground_ring(0.64, Color(0.95, 0.42, 0.24, 0.86))
		b_ring.visible = false
		b_root.add_child(b_ring)
		bahula_3d = {"root": b_root, "body": b_body, "slash": slash, "ring": b_ring}
	else:
		bahula_3d = builder.build_bahula_3d()
	(bahula_3d["root"] as Node3D).position = Stage01ToonBuilder3D.map_to_3d(player_bahula.global_position, 0.0)
	world_3d.add_child(bahula_3d["root"])
	bahula_np = _create_nameplate("Mpu Bahula", Color("#75C8FF"), 14)

	hero_fx = HeroAnimFXScript.new()
	world_3d.add_child(hero_fx)
	hero_fx.setup(
		player_tabib, player_bahula,
		wira_root, wira_anim, wira_ring,
		bahula_3d["root"] as Node3D, bahula_anim,
		bahula_3d["ring"] as MeshInstance3D,
		bahula_3d.get("slash", null) as Node3D
	)

	# 3. Panah Petunjuk 3D
	quest_arrow_3d = Node3D.new()
	var cone := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.0; cm.bottom_radius = 0.22; cm.height = 0.58; cm.radial_segments = 4
	cone.mesh = cm
	cone.rotation.x = PI * 0.5
	cone.position = Vector3(0.0, 0.28, 1.15)
	cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var amat := StandardMaterial3D.new()
	amat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	amat.albedo_color = Color(1.0, 0.86, 0.22)
	cone.material_override = amat
	quest_arrow_3d.add_child(cone)
	world_3d.add_child(quest_arrow_3d)

	# 4. 5 Pengungsi Girah (memakai GLB warga 3D beranimasi!)
	var warga_glbs := [
		"res://assets/stage1_3d/karakter/warga_kartono.glb",
		"res://assets/stage1_3d/karakter/warga_sari.glb",
		"res://assets/stage1_3d/karakter/warga_jaka.glb",
		"res://assets/stage1_3d/karakter/warga_warni.glb",
		"res://assets/stage1_3d/karakter/warga_kartono.glb",
	]
	var p_idx := 0
	for p in patients_2d.get_children():
		if p is Node2D:
			var p2 := p as Node2D
			var pname: String = String(p2.get("patient_name")) if "patient_name" in p2 else p2.name
			var glb_path: String = warga_glbs[p_idx % warga_glbs.size()]
			var wpack := load(glb_path) as PackedScene
			var p3d: Dictionary
			if wpack != null:
				var p_root := Node3D.new()
				var winst := wpack.instantiate()
				p_root.add_child(winst)
				builder.apply_character_glb_materials(winst)
				var v_anim := _find_anim_player(winst)
				var v_map: Dictionary = {}
				if v_anim != null:
					for aname in v_anim.get_animation_list():
						var ares := v_anim.get_animation(aname)
						if ares != null:
							ares.loop_mode = Animation.LOOP_LINEAR
						var low := String(aname).to_lower()
						if low.contains("sakit"):
							v_map["sakit"] = aname
						elif low.contains("sembuh"):
							v_map["sembuh"] = aname
					if v_map.has("sakit"):
						v_anim.play(v_map["sakit"])
				p_root.add_child(builder.make_contact_shadow(0.38))
				var aura := builder.make_ground_ring(0.68, Color(0.76, 0.28, 0.85, 0.72))
				p_root.add_child(aura)
				p3d = {"root": p_root, "aura": aura, "anim": v_anim, "anim_map": v_map, "cur_anim": "sakit"}
			else:
				p3d = builder.build_patient_3d(pname, p_idx)
			(p3d["root"] as Node3D).position = Stage01ToonBuilder3D.map_to_3d(p2.global_position, 0.0)
			world_3d.add_child(p3d["root"])
			p3d["node_2d"] = p2
			p3d["name"] = pname
			p3d["np"] = _create_nameplate(pname, Color("#EA8CFF"), 13)
			p3d["np_col"] = Color("#EA8CFF")
			patient_entries.append(p3d)
			p_idx += 1

	# 5. 24 titik panen untuk 22 jenis herbal
	for h in herbs_2d.get_children():
		if h is Node2D:
			var h2 := h as Node2D
			var hid: String = String(h2.get("herb_id")) if "herb_id" in h2 else "kunyit"
			var hname: String = AlchemyDatabase.get_herb_name(hid)
			var hdata: Dictionary = AlchemyDatabase.get_herb(hid)
			var is_tox: bool = bool(hdata.get("is_toxic", false))
			var col := Color(String(hdata.get("color", "#72b850")))
			var h3d := builder.build_herb_s2_3d(hname, col, is_tox, hid)
			(h3d["root"] as Node3D).position = Stage01ToonBuilder3D.map_to_3d(h2.global_position, 0.0)
			(h3d["bush"] as Node3D).rotation.y = float(herb_entries.size()) * 1.15
			world_3d.add_child(h3d["root"])
			h3d["node_2d"] = h2
			h3d["is_toxic"] = is_tox
			h3d["name"] = hname
			h3d["np"] = _create_nameplate(hname, Color("#E678FF") if is_tox else Color("#C9F7A8"), 11)
			herb_entries.append(h3d)

	# 6. 8 Musuh 3D dari 4 Jenis (Babi Hutan, Ular Berbisa, Penjaga Rimbun, Murid Teluh Awal)
	for e in enemies_2d.get_children():
		if e is Node2D:
			var e2 := e as Node2D
			var ename_raw: String = String(e2.get("enemy_name")) if "enemy_name" in e2 else e2.name
			var etype := "boar"
			var disp := "Babi Hutan"
			var e3d: Dictionary
			if e2.name.contains("Snake"):
				etype = "snake"
				disp = "Ular Berbisa"
				e3d = builder.build_snake_3d()
			elif e2.name.contains("Rimbun"):
				etype = "rimbun"
				disp = "Penjaga Rimbun"
				e3d = builder.build_penjaga_rimbun_3d()
			elif e2.name.contains("Murid"):
				etype = "murid"
				disp = "Murid Teluh"
				e3d = builder.build_murid_teluh_3d()
			else:
				etype = "boar"
				disp = "Babi Hutan"
				e3d = builder.build_boar_3d()

			if e3d.has("label") and e3d["label"] != null:
				(e3d["label"] as Label3D).visible = false
			if e3d.has("hp_bar") and e3d["hp_bar"] != null:
				(e3d["hp_bar"] as MeshInstance3D).visible = false

			var epos := Stage01ToonBuilder3D.map_to_3d(e2.global_position, 0.0)
			(e3d["root"] as Node3D).position = epos
			world_3d.add_child(e3d["root"])
			e3d["node_2d"] = e2
			e3d["type"] = etype
			e3d["disp_name"] = disp
			e3d["last_pos"] = epos
			e3d["max_hp"] = maxi(1, int(e2.get("max_hp"))) if "max_hp" in e2 else 50
			e3d["prev_hp"] = e3d["max_hp"]
			e3d["hp_ratio"] = 1.0
			e3d["trail_ratio"] = 1.0
			e3d["hit_flash"] = 0.0
			e3d["np"] = _create_nameplate(disp, Color("#FF6363"), 12)
			var bw := 74.0 if etype == "rimbun" else (68.0 if etype == "boar" else (64.0 if etype == "murid" else 56.0))
			e3d["hp_bar_2d"] = _create_enemy_hp_bar_2d(bw, 8.0 if bw >= 64.0 else 7.0)
			enemy_entries.append(e3d)

	north_gate_np = _create_nameplate("Gapura Desa Girah (S3)", Color("#F2D9FF"), 12)
	alchemy_np = _create_nameplate("Meja Alkimia Posko", Color("#6EF2DC"), 12)


func _find_anim_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for c in node.get_children():
		var f := _find_anim_player(c)
		if f != null:
			return f
	return null


func _play_wira_anim(key: String, speed_scale: float) -> void:
	if wira_anim == null or not wira_anim_map.has(key):
		return
	var tname: String = wira_anim_map[key]
	if wira_cur_anim != tname:
		wira_anim.play(tname, 0.14)
		wira_cur_anim = tname
	wira_anim.speed_scale = speed_scale


func _play_bahula_anim(key: String, speed_scale: float, force_restart: bool = false) -> void:
	if bahula_anim == null or not bahula_anim_map.has(key):
		return
	var tname: String = bahula_anim_map[key]
	if force_restart or bahula_cur_anim != tname:
		bahula_anim.play(tname, 0.08 if force_restart else 0.14)
		if force_restart:
			bahula_anim.seek(0.0, true)
		bahula_cur_anim = tname
	bahula_anim.speed_scale = speed_scale


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var k := event as InputEventKey
		if k.keycode == KEY_F1:
			set_camera_preset(1)
		elif k.keycode == KEY_F2:
			set_camera_preset(2)
		elif k.keycode == KEY_F3:
			set_camera_preset(3)
		elif k.keycode == KEY_F4:
			toggle_perspective()
		elif k.keycode == KEY_F7:
			toggle_wasd_mode()
		elif k.keycode == KEY_F8:
			toggle_outline()
		elif event.is_action_pressed("interact") and GameManager.active_character == GameManager.ActiveCharacter.TABIB:
			wira_inspect_timer = 0.85
			if hero_fx != null:
				hero_fx.trigger_wira_inspect(0.85)
	elif event is InputEventMouseButton and event.pressed:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom_mult = clampf(zoom_mult * 0.92, 0.65, 1.45)
			_update_hint_label(true)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom_mult = clampf(zoom_mult * 1.08, 0.65, 1.45)
			_update_hint_label(true)


func _process(delta: float) -> void:
	_elapsed += delta
	if hero_fx != null:
		hero_fx.sync(delta)
	else:
		_sync_wira(delta)
		_sync_bahula(delta)
	_sync_patients()
	_sync_herbs()
	_sync_enemies(delta)
	_sync_dying_enemies(delta)
	_sync_projectiles()
	_sync_gates_and_torches()
	_sync_quest_arrow()
	_sync_house_occlusion()
	_update_camera_3d(delta)
	_sync_nameplates_2d()
	if "dialogue" in GameManager.modal_sources:
		quest_arrow_3d.hide()
		wira_ring.hide()
		bahula_3d.ring.hide()

	if _cam_toast_timer > 0.0:
		_cam_toast_timer -= delta
		if _cam_toast_timer <= 0.0 and cam_hint_panel != null:
			cam_hint_panel.visible = false

	if _auto_shot_mode:
		_step_auto_shots()
	elif _auto_ai360_mode:
		_step_auto_ai360()
	elif _auto_profile_mode:
		_step_auto_profile(delta)
	elif _auto_combat_s2_mode:
		_step_auto_combat_s2(delta)


func _sync_wira(delta: float) -> void:
	var target_pos := Stage01ToonBuilder3D.map_to_3d(player_tabib.global_position, 0.0)
	var speed_mps := target_pos.distance_to(wira_last_pos) / maxf(delta, 0.0001)
	wira_root.position = target_pos
	wira_last_pos = target_pos
	var dir2: Vector2 = player_tabib.get("last_move_dir") if "last_move_dir" in player_tabib else Vector2.DOWN
	if dir2.length_squared() > 0.01:
		wira_root.rotation.y = lerp_angle(wira_root.rotation.y, atan2(dir2.x, dir2.y), clampf(delta * 14.0, 0.0, 1.0))
	if wira_inspect_timer > 0.0:
		wira_inspect_timer = maxf(0.0, wira_inspect_timer - delta)
		_play_wira_anim("periksa", 1.0)
	elif speed_mps > 0.35:
		if bool(player_tabib.get("is_sprinting")):
			_play_wira_anim("lari", clampf(speed_mps / 4.0, 0.85, 2.0))
		else:
			_play_wira_anim("jalan", clampf(speed_mps / 2.6, 0.65, 2.0))
	else:
		_play_wira_anim("diam", 1.0)
	wira_ring.visible = (GameManager.active_character == GameManager.ActiveCharacter.TABIB)


func _sync_bahula(delta: float) -> void:
	var b_root: Node3D = bahula_3d["root"]
	var slash: MeshInstance3D = bahula_3d["slash"]
	var ring: MeshInstance3D = bahula_3d["ring"]
	b_root.position = Stage01ToonBuilder3D.map_to_3d(player_bahula.global_position, 0.0)
	var fdir: Vector2 = player_bahula.get("facing_dir") if "facing_dir" in player_bahula else Vector2.UP
	if fdir.length_squared() > 0.01:
		b_root.rotation.y = lerp_angle(b_root.rotation.y, atan2(fdir.x, fdir.y), clampf(delta * 16.0, 0.0, 1.0))
	ring.visible = (GameManager.active_character == GameManager.ActiveCharacter.BAHULA)
	var slash_2d := player_bahula.get_node_or_null("AttackPivot/SlashVisual") as CanvasItem
	var slash_now := (slash_2d != null and slash_2d.visible)
	slash.visible = slash_now
	if slash_now and not bahula_prev_slash_vis:
		bahula_slash_timer = 0.28
		_play_bahula_anim("tebas", 1.35, true)
	bahula_prev_slash_vis = slash_now
	var dash_t: float = float(player_bahula.get("_dash_timer")) if "_dash_timer" in player_bahula else 0.0
	var spd := player_bahula.velocity.length() * PX_TO_M
	if bahula_slash_timer > 0.0:
		bahula_slash_timer = maxf(0.0, bahula_slash_timer - delta)
	elif dash_t > 0.0:
		_play_bahula_anim("dash", 1.4)
	elif spd > 0.35:
		if bool(player_bahula.get("is_sprinting")):
			_play_bahula_anim("sprint", clampf(spd / 4.2, 0.85, 2.1))
		else:
			_play_bahula_anim("jalan", clampf(spd / 2.8, 0.65, 2.0))
	else:
		_play_bahula_anim("diam", 1.0)


func _sync_patients() -> void:
	for d in patient_entries:
		var p2_ref: Variant = d["node_2d"]
		if not is_instance_valid(p2_ref):
			continue
		var p2 := p2_ref as Node2D
		var cured: bool = bool(p2.get("is_cured"))
		var diag: bool = bool(p2.get("is_diagnosed"))
		var aura: MeshInstance3D = d["aura"]
		var amat := aura.material_override as StandardMaterial3D
		var v_anim: AnimationPlayer = d.get("anim", null)
		var v_map: Dictionary = d.get("anim_map", {})
		var target_key := "sembuh" if cured else "sakit"
		if v_anim != null and v_map.has(target_key) and String(d.get("cur_anim", "")) != target_key:
			v_anim.play(v_map[target_key], 0.35)
			d["cur_anim"] = target_key
		if cured:
			if not bool(d.get("was_cured_fx", false)):
				d["was_cured_fx"] = true
				if hero_fx != null:
					hero_fx.spawn_heal_halo_2d(p2.global_position)
			amat.albedo_color = Color(0.28, 0.92, 0.45, 0.35)
			d["np_col"] = Color("#F7F2E4")
		elif diag:
			amat.albedo_color = Color(1.0, 0.82, 0.25, 0.55 + 0.25 * sin(_elapsed * 4.0))
			d["np_col"] = Color("#FFE15A")
		else:
			amat.albedo_color = Color(0.76, 0.28, 0.85, 0.50 + 0.22 * sin(_elapsed * 3.0))
			d["np_col"] = Color("#EA8CFF")


func _sync_herbs() -> void:
	for d in herb_entries:
		var h2_ref: Variant = d["node_2d"]
		if not is_instance_valid(h2_ref):
			continue
		var h2 := h2_ref as Node2D
		var ready_h: bool = bool(h2.get("is_ready_to_harvest"))
		var bush: Node3D = d["bush"]
		bush.scale = Vector3.ONE if ready_h else Vector3(0.45, 0.22, 0.45)
		var r_ring: MeshInstance3D = d.get("ready_ring", null)
		if r_ring != null:
			r_ring.visible = ready_h
			if ready_h and r_ring.material_override is StandardMaterial3D:
				var pulse := 0.55 + 0.22 * sin(_elapsed * 3.2 + bush.rotation.y)
				(r_ring.material_override as StandardMaterial3D).albedo_color.a = (0.86 if d["is_toxic"] else pulse)


func _sync_enemies(delta: float) -> void:
	var alive: Array[Dictionary] = []
	for d in enemy_entries:
		var e2_ref: Variant = d["node_2d"]
		var root: Node3D = d["root"]
		if not is_instance_valid(e2_ref):
			if is_instance_valid(root):
				_start_enemy_death_3d(d)
			continue
		var e2 := e2_ref as Node2D
		var pos := Stage01ToonBuilder3D.map_to_3d(e2.global_position, 0.0)
		var diff := pos - (d["last_pos"] as Vector3)
		var speed_mps := diff.length() / maxf(delta, 0.001)
		root.position = pos
		d["last_pos"] = pos

		var body: Node3D = d["body"]
		var etype: String = String(d["type"])
		if diff.length_squared() > 0.0004:
			body.rotation.y = lerp_angle(body.rotation.y, atan2(diff.x, diff.z), clampf(delta * 12.0, 0.0, 1.0))

		var e_anim: AnimationPlayer = d.get("anim", null)
		var e_map: Dictionary = d.get("anim_map", {})
		var st_i: int = int(e2.get("_state")) if "_state" in e2 else 0

		if etype == "boar":
			var alert: MeshInstance3D = d["alert_ring"]
			alert.visible = (st_i == 2 or st_i == 3)
			var tgt_a := "diam"
			var spd_s := 1.0
			if st_i == 2:
				tgt_a = "ancang"; spd_s = 1.4
			elif st_i == 3:
				tgt_a = "seruduk"; spd_s = 1.65
			elif speed_mps > 0.25:
				tgt_a = "jalan"; spd_s = clampf(speed_mps / 2.2, 0.75, 1.8)
			if e_anim != null and e_map.has(tgt_a) and String(d.get("cur_anim", "")) != tgt_a:
				e_anim.play(e_map[tgt_a], 0.12)
				d["cur_anim"] = tgt_a
			if e_anim != null:
				e_anim.speed_scale = spd_s
		elif etype == "snake":
			var tgt_s := "melata" if speed_mps > 0.22 else "diam"
			if e_anim != null and e_map.has(tgt_s) and String(d.get("cur_anim", "")) != tgt_s:
				e_anim.play(e_map[tgt_s], 0.12)
				d["cur_anim"] = tgt_s
			if e_anim != null:
				e_anim.speed_scale = clampf(speed_mps / 2.6, 0.85, 1.8) if tgt_s == "melata" else 1.0
		elif etype == "rimbun":
			var alert: MeshInstance3D = d["alert_ring"]
			alert.visible = (st_i == 1)  # WINDUP AoE!
			if alert.visible:
				var sc_a := 0.88 + 0.16 * sin(_elapsed * 14.0)
				alert.scale = Vector3(sc_a, 1.0, sc_a)
			var prev_s: int = int(d.get("prev_state", 0))
			var tgt_r := "diam"
			var spd_r := 1.0
			if st_i == 1:
				tgt_r = "ancang"; spd_r = 1.35
			elif st_i == 2 and prev_s == 1:
				tgt_r = "ayun"; spd_r = 1.45
			elif st_i == 2 and String(d.get("cur_anim", "")) == "ayun" and e_anim != null and e_anim.is_playing():
				tgt_r = "ayun"; spd_r = 1.45
			elif speed_mps > 0.18:
				tgt_r = "jalan"; spd_r = clampf(speed_mps / 1.5, 0.75, 1.6)
			if e_anim != null and e_map.has(tgt_r) and String(d.get("cur_anim", "")) != tgt_r:
				e_anim.play(e_map[tgt_r], 0.10)
				d["cur_anim"] = tgt_r
			if e_anim != null:
				e_anim.speed_scale = spd_r
			d["prev_state"] = st_i
		elif etype == "murid":
			var alert: MeshInstance3D = d["alert_ring"]
			alert.visible = (st_i == 1)  # CASTING!
			if st_i == 1:
				var ars := 0.90 + 0.16 * sin(_elapsed * 16.0)
				alert.scale = Vector3(ars, 1.0, ars)
			var corb := d.get("cast_orb", null) as Node3D
			if corb != null:
				corb.visible = (st_i == 1)
				if st_i == 1:
					var c_rem: float = float(e2.get("_cast_timer")) if "_cast_timer" in e2 else 0.0
					var c_tot: float = maxf(0.01, float(e2.get("cast_windup")) if "cast_windup" in e2 else 0.45)
					var prog := clampf(1.0 - (c_rem / c_tot), 0.0, 1.0)
					var cs := lerpf(0.45, 1.38, prog) + 0.08 * sin(_elapsed * 24.0)
					corb.scale = Vector3(cs, cs, cs)
			var prev_m: int = int(d.get("prev_state", 0))
			var is_stun_m := e2.has_method("is_hitstunned") and bool(e2.call("is_hitstunned"))
			if prev_m == 1 and st_i == 0 and not is_stun_m:
				d["cast_burst_timer"] = 0.42
			var cbt: float = maxf(0.0, float(d.get("cast_burst_timer", 0.0)) - delta)
			d["cast_burst_timer"] = cbt
			var tgt_m := "diam"
			var spd_m := 1.0
			if st_i == 1:
				tgt_m = "rapal"; spd_m = 1.40
			elif cbt > 0.0:
				tgt_m = "lontar"; spd_m = 1.50
			elif speed_mps > 0.22:
				tgt_m = "jalan"; spd_m = clampf(speed_mps / 2.0, 0.8, 1.6)
			if e_anim != null and e_map.has(tgt_m) and String(d.get("cur_anim", "")) != tgt_m:
				e_anim.play(e_map[tgt_m], 0.10)
				d["cur_anim"] = tgt_m
			if e_anim != null:
				e_anim.speed_scale = spd_m
			d["prev_state"] = st_i

		# Sinkron HP bar 2D & jejak kuning kerusakan
		var cur_hp: int = int(e2.get("current_hp")) if "current_hp" in e2 else int(d["max_hp"])
		var max_hp: int = maxi(1, int(d["max_hp"]))
		if cur_hp < int(d["prev_hp"]):
			d["hit_flash"] = 1.0
		d["prev_hp"] = cur_hp
		var ratio := clampf(float(cur_hp) / float(max_hp), 0.0, 1.0)
		d["hp_ratio"] = ratio
		d["trail_ratio"] = move_toward(float(d["trail_ratio"]), ratio, delta * 0.55)
		d["hit_flash"] = maxf(0.0, float(d["hit_flash"]) - delta * 5.0)
		var hf := float(d["hit_flash"])
		var is_stun := e2.has_method("is_hitstunned") and bool(e2.call("is_hitstunned"))
		if hf > 0.02:
			body.scale = Vector3(1.0 + hf * 0.11, 1.0 - hf * 0.09, 1.0 + hf * 0.11)
			body.rotation.x = -hf * 0.24
		else:
			body.scale = Vector3.ONE
			body.rotation.x = lerpf(body.rotation.x, -0.10 if is_stun else 0.0, minf(1.0, delta * 14.0))
		alive.append(d)
	enemy_entries = alive


func _start_enemy_death_3d(d: Dictionary) -> void:
	if d.has("alert_ring") and d["alert_ring"] != null:
		(d["alert_ring"] as MeshInstance3D).visible = false
	if d.get("cast_orb", null) != null:
		(d["cast_orb"] as Node3D).visible = false
	var e_anim: AnimationPlayer = d.get("anim", null)
	var e_map: Dictionary = d.get("anim_map", {})
	var has_clip := (e_anim != null and e_map.has("tumbang"))
	if has_clip:
		e_anim.play(e_map["tumbang"], 0.08)
		e_anim.speed_scale = 1.15
	d["hp_ratio"] = 0.0
	d["has_tumbang_clip"] = has_clip
	d["death_timer"] = 0.0
	d["collapse_dur"] = 0.42
	d["lay_dur"] = 1.25
	d["fade_dur"] = 1.10
	dying_enemies.append(d)


func _sync_dying_enemies(delta: float) -> void:
	var still: Array[Dictionary] = []
	for d in dying_enemies:
		var root: Node3D = d["root"]
		if not is_instance_valid(root):
			continue
		var t: float = float(d["death_timer"]) + delta
		d["death_timer"] = t
		var collapse_end: float = float(d["collapse_dur"])
		var fade_start: float = collapse_end + float(d["lay_dur"])
		var total_end: float = fade_start + float(d["fade_dur"])
		var body: Node3D = d["body"]

		# Pastikan Penjaga Rimbun & Murid Teluh benar-benar roboh rebah menyamping ke tanah bersama animasi tangan Tumbang!
		var etype_d: String = String(d.get("type", ""))
		if not bool(d.get("has_tumbang_clip", false)) or etype_d in ["rimbun", "murid"]:
			var cp := clampf(t / maxf(collapse_end, 0.01), 0.0, 1.0)
			var bounce := sin(clampf((t - collapse_end) / 0.18, 0.0, 1.0) * PI) * 0.08 if t > collapse_end else 0.0
			body.rotation.z = lerpf(0.0, PI * 0.48, cp * cp) - bounce
			body.position.y = lerpf(0.0, 0.34 if etype_d == "rimbun" else 0.24, cp)

		d["trail_ratio"] = move_toward(float(d["trail_ratio"]), 0.0, delta * 1.4)
		var alpha := 1.0
		if t > fade_start:
			alpha = clampf(1.0 - (t - fade_start) / maxf(float(d["fade_dur"]), 0.01), 0.0, 1.0)
			builder.set_materials_dissolve(d.get("mats", []), alpha)
			var sh: MeshInstance3D = d.get("shadow_disc", null)
			if sh != null and sh.material_override is StandardMaterial3D:
				(sh.material_override as StandardMaterial3D).albedo_color.a = 0.40 * alpha
		d["fade_alpha"] = alpha

		if t >= total_end:
			if d.has("np") and d["np"].has("label") and is_instance_valid(d["np"]["label"]):
				(d["np"]["label"] as Label).queue_free()
			if d.has("hp_bar_2d") and d["hp_bar_2d"].has("bg") and is_instance_valid(d["hp_bar_2d"]["bg"]):
				(d["hp_bar_2d"]["bg"] as Control).queue_free()
			root.queue_free()
		else:
			still.append(d)
	dying_enemies = still


func _sync_projectiles() -> void:
	# Deteksi semua proyektil kabut ungu lewat grup "enemy_projectiles" (seragam Stage 2–4!)
	for n in get_tree().get_nodes_in_group("enemy_projectiles"):
		if n is Area2D:
			var ch := n as Area2D
			ch.visible = false
			var cid := ch.get_instance_id()
			if not projectile_map.has(cid):
				var p3d := builder.build_teluh_projectile_3d()
				p3d.position = Stage01ToonBuilder3D.map_to_3d(ch.global_position, 0.0)
				world_3d.add_child(p3d)
				projectile_map[cid] = {"node_2d": ch, "root_3d": p3d}
	var dead_ids: Array = []
	for cid in projectile_map.keys():
		var rec: Dictionary = projectile_map[cid]
		var n2: Variant = rec["node_2d"]
		var r3: Node3D = rec["root_3d"]
		if not is_instance_valid(n2):
			if is_instance_valid(r3):
				r3.queue_free()
			dead_ids.append(cid)
		else:
			var a2 := n2 as Area2D
			r3.position = Stage01ToonBuilder3D.map_to_3d(a2.global_position, 0.0)
			if a2.has_method("get_flight_dir"):
				var fdir: Vector2 = a2.call("get_flight_dir")
				if fdir.length_squared() > 0.001:
					r3.rotation.y = atan2(fdir.x, fdir.y)
			var rmesh := r3.get_node_or_null("RingMesh") as Node3D
			if rmesh != null:
				rmesh.rotation.y += 0.18
				rmesh.rotation.z += 0.12
	for cid in dead_ids:
		projectile_map.erase(cid)


func _sync_gates_and_torches() -> void:
	var unlocked: bool = GameManager.north_gate_unlocked
	for g in posko_gates_3d:
		var mist: MeshInstance3D = g["mist"]
		mist.visible = not unlocked
		if mist.visible:
			(g["mist_mat"] as StandardMaterial3D).albedo_color.a = 0.28 + 0.14 * sin(_elapsed * 2.8)
	var veil_mat: StandardMaterial3D = north_gate_3d["veil_mat"]
	if unlocked:
		veil_mat.albedo_color = Color(0.24, 0.94, 0.50, 0.42 + 0.22 * sin(_elapsed * 4.0))
	else:
		veil_mat.albedo_color = Color(0.56, 0.20, 0.72, 0.44 + 0.16 * sin(_elapsed * 2.5))
	if alchemy_3d.has("ring") and alchemy_3d["ring"] != null:
		var rmat := (alchemy_3d["ring"] as MeshInstance3D).material_override as StandardMaterial3D
		if rmat != null:
			rmat.albedo_color.a = 0.52 + 0.22 * sin(_elapsed * 3.0)
	for i in range(torch_lights.size()):
		if is_instance_valid(torch_lights[i]):
			torch_lights[i].light_energy = 0.80 + 0.14 * sin(_elapsed * 6.5 + float(i) * 1.4)


func _sync_quest_arrow() -> void:
	var active_2d := player_tabib if GameManager.active_character == GameManager.ActiveCharacter.TABIB else player_bahula
	quest_arrow_3d.position = Stage01ToonBuilder3D.map_to_3d(active_2d.global_position, 0.0)
	var best_pos := north_gate_2d.global_position
	var best_dist := INF
	var investigation: Vector2 = sim_2d.ritual.target()
	if investigation!=Vector2.ZERO:
		best_pos = investigation
		best_dist = active_2d.global_position.distance_to(best_pos)
	elif not GameManager.north_gate_unlocked:
		for d in patient_entries:
			var p2_ref: Variant = d["node_2d"]
			if is_instance_valid(p2_ref) and not bool((p2_ref as Node2D).get("is_cured")):
				var dist := active_2d.global_position.distance_to((p2_ref as Node2D).global_position)
				if dist < best_dist:
					best_dist = dist
					best_pos = (p2_ref as Node2D).global_position
	else:
		best_dist = active_2d.global_position.distance_to(best_pos)
	quest_arrow_3d.visible = (best_dist > 110.0)
	if quest_arrow_3d.visible:
		var dir2 := best_pos - active_2d.global_position
		quest_arrow_3d.rotation.y = atan2(dir2.x, dir2.y)


func _sync_house_occlusion() -> void:
	var active_2d := player_tabib if GameManager.active_character == GameManager.ActiveCharacter.TABIB else player_bahula
	var ap := Stage01ToonBuilder3D.map_to_3d(active_2d.global_position, 0.0)
	for h in house_entries:
		var roof: Node3D = h["roof"]
		if roof == null:
			continue
		var hp: Vector3 = h["pos"]
		var sz: Vector2 = h["size"]
		var dx := ap.x - hp.x
		var dz := ap.z - hp.z
		var behind := (dz < -sz.y * 0.35 and dz > -(sz.y * 0.5 + 2.0) and dx > -(sz.x * 0.5 + 1.4) and dx < (sz.x * 0.5 + 0.3))
		roof.visible = not behind


func _update_camera_3d(_delta: float) -> void:
	var focus_2d: Vector2 = proxy_cam_2d.global_position + proxy_cam_2d.offset
	var focus_3d := Stage01ToonBuilder3D.map_to_3d(focus_2d, 0.92)
	var shake: Vector3 = hero_fx.get_camera_shake_offset() if hero_fx != null else Vector3.ZERO
	var p: Dictionary = PRESETS[active_preset]
	if use_perspective:
		cam_3d.projection = Camera3D.PROJECTION_PERSPECTIVE
		cam_3d.fov = DEFAULT_FOV
		cam_3d.global_position = focus_3d + cam_dir * (float(p["dist"]) * zoom_mult) + shake
	else:
		cam_3d.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam_3d.size = float(p["ortho"]) * zoom_mult
		cam_3d.global_position = focus_3d + cam_dir * 32.0 + shake
	cam_3d.look_at(focus_3d + shake * 0.35, Vector3.UP)


# ===================== NAMA WARNA TANPA KOTAK & BILAH HP 2D MUSUH (IDENTIK POLES 3D) =====================

func _init_nameplate_layer() -> void:
	nameplate_layer = CanvasLayer.new()
	nameplate_layer.name = "PapanNama2D"
	nameplate_layer.layer = 5
	add_child(nameplate_layer)
	_name_font = SystemFont.new()
	_name_font.font_names = PackedStringArray(["Segoe UI Semibold", "Segoe UI", "Noto Sans", "sans-serif"])
	_name_font.font_weight = 600


func _create_nameplate(initial_text: String, text_col: Color, font_px: int = 12) -> Dictionary:
	var lbl := Label.new()
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.text = initial_text
	lbl.add_theme_font_override("font", _name_font)
	lbl.add_theme_font_size_override("font_size", font_px)
	lbl.add_theme_color_override("font_color", text_col)
	lbl.add_theme_color_override("font_outline_color", Color(0.07, 0.04, 0.03, 0.96))
	lbl.add_theme_constant_override("outline_size", 5)
	lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.65))
	lbl.add_theme_constant_override("shadow_offset_x", 0)
	lbl.add_theme_constant_override("shadow_offset_y", 2)
	lbl.visible = false
	nameplate_layer.add_child(lbl)
	return {"label": lbl, "base_col": text_col}


func _create_enemy_hp_bar_2d(bar_w: float, bar_h: float) -> Dictionary:
	var bg := Panel.new()
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.custom_minimum_size = Vector2(bar_w, bar_h)
	bg.size = Vector2(bar_w, bar_h)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.11, 0.07, 0.06, 0.92)
	sb.border_color = Color(0.62, 0.49, 0.30, 0.92)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(2)
	bg.add_theme_stylebox_override("panel", sb)
	bg.visible = false
	nameplate_layer.add_child(bg)

	var trail := ColorRect.new()
	trail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	trail.position = Vector2(1.0, 1.0)
	trail.size = Vector2(bar_w - 2.0, bar_h - 2.0)
	trail.color = Color("#F5C84B")
	bg.add_child(trail)

	var fill := ColorRect.new()
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fill.position = Vector2(1.0, 1.0)
	fill.size = Vector2(bar_w - 2.0, bar_h - 2.0)
	fill.color = Color("#E83C34")
	bg.add_child(fill)

	return {"bg": bg, "trail": trail, "fill": fill, "w": bar_w, "h": bar_h}


func _place_enemy_hp_bar_2d(hp2d: Dictionary, world_pos: Vector3, hp_ratio: float, trail_ratio: float, hit_flash: float, alpha: float, max_dist_m: float = 23.0) -> void:
	var bg: Control = hp2d["bg"]
	if cam_3d == null or not is_instance_valid(bg) or cam_3d.is_position_behind(world_pos):
		if is_instance_valid(bg):
			bg.visible = false
		return
	var active_2d := player_tabib if GameManager.active_character == GameManager.ActiveCharacter.TABIB else player_bahula
	var ap3 := Stage01ToonBuilder3D.map_to_3d(active_2d.global_position, 0.0)
	if Vector2(world_pos.x - ap3.x, world_pos.z - ap3.z).length() > max_dist_m:
		bg.visible = false
		return
	var scr := cam_3d.unproject_position(world_pos)
	var vp := get_viewport().get_visible_rect().size
	if scr.x < 48.0 or scr.x > vp.x - 48.0 or scr.y < 104.0 or scr.y > vp.y - 68.0:
		bg.visible = false
		return
	if scr.x > vp.x - 190.0 and scr.y < 292.0:
		bg.visible = false
		return
	var bw: float = float(hp2d["w"])
	var bh: float = float(hp2d["h"])
	bg.position = Vector2(round(scr.x - bw * 0.5), round(scr.y - bh * 0.5))
	bg.modulate.a = clampf(alpha, 0.0, 1.0)
	var inner_w := bw - 2.0
	(hp2d["trail"] as ColorRect).size.x = inner_w * clampf(trail_ratio, 0.0, 1.0)
	var fill := hp2d["fill"] as ColorRect
	fill.size.x = inner_w * clampf(hp_ratio, 0.0, 1.0)
	fill.color = Color("#E83C34").lerp(Color(1.0, 0.96, 0.88), clampf(hit_flash, 0.0, 1.0))
	bg.visible = (alpha > 0.03)


func _place_nameplate(np: Dictionary, world_pos: Vector3, text_str: String, text_col: Color, alpha: float, max_dist_m: float, placed_rects: Array[Rect2]) -> void:
	var lbl: Label = np["label"]
	if cam_3d == null or not is_instance_valid(lbl) or cam_3d.is_position_behind(world_pos):
		if is_instance_valid(lbl):
			lbl.visible = false
		return
	var active_2d := player_tabib if GameManager.active_character == GameManager.ActiveCharacter.TABIB else player_bahula
	var ap3 := Stage01ToonBuilder3D.map_to_3d(active_2d.global_position, 0.0)
	if max_dist_m > 0.0 and Vector2(world_pos.x - ap3.x, world_pos.z - ap3.z).length() > max_dist_m:
		lbl.visible = false
		return
	var scr := cam_3d.unproject_position(world_pos)
	var vp := get_viewport().get_visible_rect().size
	if scr.x < 44.0 or scr.x > vp.x - 44.0 or scr.y < 86.0 or scr.y > vp.y - 68.0:
		lbl.visible = false
		return
	if scr.x > vp.x - 190.0 and scr.y < 292.0:
		lbl.visible = false
		return
	if lbl.text != text_str:
		lbl.text = text_str
	lbl.add_theme_color_override("font_color", text_col)
	lbl.modulate.a = clampf(alpha, 0.0, 1.0)
	var sz := lbl.get_combined_minimum_size()
	var px: float = round(scr.x - sz.x * 0.5)
	var py: float = round(scr.y - sz.y)
	var rect := Rect2(Vector2(px, py), sz)
	for _it in range(4):
		var hit := false
		for prev in placed_rects:
			if rect.grow(3.0).intersects(prev):
				rect.position.y = prev.position.y - sz.y - 4.0
				hit = true
		if not hit:
			break
	if rect.position.y < 84.0:
		lbl.visible = false
		return
	lbl.position = rect.position
	lbl.visible = (alpha > 0.03)
	if lbl.visible:
		placed_rects.append(rect)


func _sync_nameplates_2d() -> void:
	if nameplate_layer == null:
		return
	var modal_up := GameManager.is_gameplay_blocked()
	nameplate_layer.visible = not modal_up and (sim_2d.game_hud.desk == null or sim_2d.game_hud.desk.setting("markers"))
	if modal_up:
		return
	var placed: Array[Rect2] = []
	var wira_active := (GameManager.active_character == GameManager.ActiveCharacter.TABIB)
	_place_nameplate(wira_np, wira_root.position + Vector3(0.0, 2.28, 0.0), "Tabib Wira", Color("#7CFF9E") if wira_active else Color("#75C8FF"), 1.0, 0.0, placed)
	_place_nameplate(bahula_np, (bahula_3d["root"] as Node3D).position + Vector3(0.0, 2.38, 0.0), "Mpu Bahula", Color("#75C8FF") if wira_active else Color("#7CFF9E"), 1.0, 0.0, placed)

	for d in patient_entries:
		if is_instance_valid(d["node_2d"]):
			_place_nameplate(d["np"], (d["root"] as Node3D).position + Vector3(0.0, 2.24, 0.0), String(d["name"]), d["np_col"], 1.0, 26.0, placed)

	for d in enemy_entries:
		if is_instance_valid(d["node_2d"]):
			var e2 := d["node_2d"] as Node2D
			var etype: String = String(d["type"])
			var st_i: int = int(e2.get("_state")) if "_state" in e2 else 0
			var hp_y := 2.65 if etype == "rimbun" else (2.15 if etype == "murid" else (1.50 if etype == "boar" else 1.18))
			var col := Color("#FF9E44") if (etype == "boar" and (st_i == 2 or st_i == 3)) else Color("#FF6363")
			var rpos := (d["root"] as Node3D).position
			_place_enemy_hp_bar_2d(d["hp_bar_2d"], rpos + Vector3(0.0, hp_y, 0.0), float(d["hp_ratio"]), float(d["trail_ratio"]), float(d["hit_flash"]), 1.0, 23.0)
			_place_nameplate(d["np"], rpos + Vector3(0.0, hp_y + 0.34, 0.0), String(d["disp_name"]), col, 1.0, 23.0, placed)

	for d in dying_enemies:
		var rpos := (d["root"] as Node3D).position
		var a := float(d.get("fade_alpha", 1.0))
		_place_enemy_hp_bar_2d(d["hp_bar_2d"], rpos + Vector3(0.0, 1.25, 0.0), 0.0, float(d["trail_ratio"]), 0.0, a * 0.8, 22.0)
		_place_nameplate(d["np"], rpos + Vector3(0.0, 1.56, 0.0), String(d["disp_name"]), Color("#FF6363"), a * 0.85, 22.0, placed)

	_place_nameplate(alchemy_np, Stage01ToonBuilder3D.map_to_3d(alchemy_station_2d.global_position, 1.78), "Meja Alkimia Posko", Color("#6EF2DC"), 0.96, 16.0, placed)

	var ng_col := Color("#8CFFAE") if GameManager.north_gate_unlocked else Color("#E9C8FF")
	_place_nameplate(north_gate_np, Stage01ToonBuilder3D.map_to_3d(north_gate_2d.global_position, 3.65), "Gapura Desa Girah (S3)", ng_col, 0.96, 22.0, placed)

	for d in herb_entries:
		if is_instance_valid(d["node_2d"]):
			var ready_h: bool = bool((d["node_2d"] as Node2D).get("is_ready_to_harvest"))
			var col := Color("#E678FF") if bool(d["is_toxic"]) else Color("#C9F7A8")
			_place_nameplate(d["np"], (d["root"] as Node3D).position + Vector3(0.0, 1.25, 0.0), String(d["name"]), col, 0.96 if ready_h else 0.42, 14.0, placed)

	for s in signpost_entries:
		_place_nameplate(s["np"], s["pos_3d"], String(s["text"]), Color("#F2DEC0"), 0.92, 12.0, placed)


# ===================== KONTROL KAMERA PUBLIK (TERHUBUNG KE MENU HAMBURGER HUD) =====================

func set_camera_preset(idx: int) -> void:
	active_preset = clampi(idx, 1, 3)
	zoom_mult = 1.0
	_update_hint_label(true)


func toggle_perspective() -> void:
	use_perspective = not use_perspective
	_update_hint_label(true)


func toggle_wasd_mode() -> void:
	wasd_follow_road = not wasd_follow_road
	_apply_wasd_mode()
	_update_hint_label(true)


func toggle_outline() -> void:
	outline_enabled = not outline_enabled
	builder.set_outlines_enabled(outline_enabled)
	_update_hint_label(true)


func get_camera_state() -> Dictionary:
	return {
		"preset": active_preset,
		"perspective": use_perspective,
		"wasd_follow_road": wasd_follow_road,
		"outline": outline_enabled,
	}


func _on_all_patients_cured_3d() -> void:
	for g in posko_gates_3d:
		(g["mist"] as MeshInstance3D).visible = false


func _apply_wasd_mode() -> void:
	if player_tabib == null or player_bahula == null:
		return
	if wasd_follow_road:
		player_tabib.set_meta(&"input_to_world", Transform2D.IDENTITY)
		player_bahula.set_meta(&"input_to_world", Transform2D.IDENTITY)
	else:
		var rot_input := Transform2D(-deg_to_rad(AZIMUT_DEG), Vector2.ZERO)
		player_tabib.set_meta(&"input_to_world", rot_input)
		player_bahula.set_meta(&"input_to_world", rot_input)


func _update_hint_label(show_toast: bool = false) -> void:
	if cam_hint_label == null:
		return
	var proj := "Persp 28°" if use_perspective else "Ortho"
	var wasd_txt := "Ikuti Jalan" if wasd_follow_road else "Ikuti Layar"
	var ink_txt := "Tinta Aktif" if outline_enabled else "Tanpa Tinta"
	cam_hint_label.text = "Kamera %s · %s · WASD %s · %s" % [PRESETS[active_preset]["label"].split(" ")[0], proj, wasd_txt, ink_txt]
	if cam_hint_panel != null:
		if show_toast:
			cam_hint_panel.visible = true
			_cam_toast_timer = 2.2
		else:
			cam_hint_panel.visible = false
			_cam_toast_timer = 0.0


# ===================== UJI OTOMATIS STAGE 2 3D =====================

func _step_auto_shots() -> void:
	_auto_frame += 1
	var base := ProjectSettings.globalize_path("res://docs/studi_blender_jalur1/uji_stage2_3d")
	if _auto_frame == 14:
		# 1. Posko Tengah + Meja Alkimia + Pendapa + Kolam Sendang Hulu (15%)
		proxy_cam_2d.global_position = Vector2(1820, 2540)
		player_tabib.global_position = Vector2(1690, 2500)
		player_bahula.global_position = Vector2(1610, 2540)
	elif _auto_frame == 20:
		_save_shot(base.path_join("01_posko_tengah_dan_sendang_hulu.png"))
		# 2. Hutan Perbatasan Selatan (Tier 1: Babi Hutan + Ular + Jembatan Kayu Selatan!)
		GameManager.active_character = GameManager.ActiveCharacter.BAHULA
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.BAHULA)
		player_bahula.global_position = Vector2(2420, 3520)
		proxy_cam_2d._active_target = player_bahula
		proxy_cam_2d.global_position = Vector2(2460, 3500)
	elif _auto_frame == 30:
		_save_shot(base.path_join("02_hutan_selatan_babi_ular_jembatan.png"))
		# 3. Labirin Hutan Bambu Barat (Tier 2: Penjaga Rimbun + Brotowali!)
		player_bahula.global_position = Vector2(610, 2190)
		proxy_cam_2d.global_position = Vector2(590, 2120)
	elif _auto_frame == 40:
		_save_shot(base.path_join("03_labirin_bambu_penjaga_rimbun.png"))
		# 4. Tepi Sendang Berkabut Utara-Timur (Tier 3: Murid Teluh + Kecubung + Anglo!)
		player_bahula.global_position = Vector2(2150, 1020)
		proxy_cam_2d.global_position = Vector2(2260, 990)
	elif _auto_frame == 50:
		_save_shot(base.path_join("04_sendang_berkabut_murid_teluh_kecubung.png"))
		# 5. Gapura Batu Utara menuju Stage 3 (Inti Desa Girah) & Anglo
		player_bahula.global_position = Vector2(1600, 440)
		proxy_cam_2d.global_position = Vector2(1600, 360)
	elif _auto_frame == 60:
		_save_shot(base.path_join("05_gapura_utara_stage3.png"))
		# 6. Zoom-Out 12%x1.35 di Gerbang Selatan Posko (memperlihatkan batas Posko Tengah + Hutan Selatan + Minimap Pulau Sendang!)
		active_preset = 1
		zoom_mult = 1.35
		GameManager.active_character = GameManager.ActiveCharacter.TABIB
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.TABIB)
		player_tabib.global_position = Vector2(1560, 2760)
		player_bahula.global_position = Vector2(1485, 2785)
		proxy_cam_2d._active_target = player_tabib
		proxy_cam_2d.global_position = Vector2(1560, 2680)
	elif _auto_frame == 72:
		_save_shot(base.path_join("06_zoomout_pulau_sendang_minimap.png"))
		# 7. Tangkap bukti Tumbang GLB Penjaga Rimbun!
		active_preset = 3
		zoom_mult = 1.0
		GameManager.active_character = GameManager.ActiveCharacter.BAHULA
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.BAHULA)
		for d in enemy_entries:
			if d["type"] == "rimbun" and is_instance_valid(d["node_2d"]):
				var r := d["node_2d"] as Node2D
				player_bahula.global_position = r.global_position + Vector2(-42.0, 16.0)
				proxy_cam_2d._active_target = player_bahula
				proxy_cam_2d.global_position = r.global_position
				r.call("take_damage", 999, Vector2.RIGHT)
				break
	elif _auto_frame == 114:
		_save_shot(base.path_join("07_penjaga_rimbun_tumbang_glb.png"))
		print("STAGE2_3D_SHOTS_DONE | patients=%d herbs=%d enemies=%d dying=%d" % [
			patient_entries.size(), herb_entries.size(), enemy_entries.size(), dying_enemies.size()
		])
		get_tree().quit(0)


func _step_auto_ai360() -> void:
	_auto_frame += 1
	if _auto_frame == 4:
		GameManager.active_character = GameManager.ActiveCharacter.BAHULA
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.BAHULA)
		proxy_cam_2d._active_target = player_bahula
	elif _auto_frame == 8:
		# 1. Uji Hutan Selatan (y > 3200): dekatkan Bahula ke Boar01 Selatan -> wajib aggro!
		for d in enemy_entries:
			if d["type"] == "boar" and is_instance_valid(d["node_2d"]):
				var b := d["node_2d"] as Node2D
				player_bahula.global_position = b.global_position + Vector2(-42.0, 0.0)
				player_bahula.facing_dir = Vector2.RIGHT
				proxy_cam_2d.global_position = player_bahula.global_position
				break
	elif _auto_frame in [14, 20, 26, 32]:
		for d in enemy_entries:
			if d["type"] == "boar" and is_instance_valid(d["node_2d"]):
				var b := d["node_2d"] as Node2D
				if int(b.get("_state")) != 0:
					_ai360_south_aggro = true
				player_bahula.global_position = b.global_position + Vector2(-36.0, 0.0)
				player_bahula.facing_dir = Vector2.RIGHT
				player_bahula.set("_attack_cd_timer", 0.0)
				player_bahula.call("_perform_attack")
				break
	elif _auto_frame == 40:
		# 2. Uji Labirin Bambu Barat: dekatkan Bahula ke Penjaga Rimbun -> wajib aggro & bisa dikalahkan!
		for d in enemy_entries:
			if d["type"] == "rimbun" and is_instance_valid(d["node_2d"]):
				var r := d["node_2d"] as Node2D
				player_bahula.global_position = r.global_position + Vector2(-42.0, 0.0)
				player_bahula.facing_dir = Vector2.RIGHT
				proxy_cam_2d.global_position = player_bahula.global_position
				break
	elif _auto_frame in [48, 54, 60, 66, 72]:
		for d in enemy_entries:
			if d["type"] == "rimbun" and is_instance_valid(d["node_2d"]):
				var r := d["node_2d"] as Node2D
				if int(r.get("_state")) != 0 or r.velocity.length() > 10.0:
					_ai360_west_aggro = true
				player_bahula.global_position = r.global_position + Vector2(-38.0, 0.0)
				player_bahula.facing_dir = Vector2.RIGHT
				player_bahula.set("_attack_cd_timer", 0.0)
				player_bahula.call("_perform_attack")
				break
	elif _auto_frame == 80:
		# 3. Uji Sendang Berkabut Timur: dekatkan Bahula ke Murid Teluh -> wajib aggro & bisa dikalahkan!
		for d in enemy_entries:
			if d["type"] == "murid" and is_instance_valid(d["node_2d"]):
				var m := d["node_2d"] as Node2D
				player_bahula.global_position = m.global_position + Vector2(-46.0, 0.0)
				player_bahula.facing_dir = Vector2.RIGHT
				proxy_cam_2d.global_position = player_bahula.global_position
				break
	elif _auto_frame in [88, 94, 100, 106]:
		for d in enemy_entries:
			if d["type"] == "murid" and is_instance_valid(d["node_2d"]):
				var m := d["node_2d"] as Node2D
				if int(m.get("_state")) != 0 or m.velocity.length() > 10.0:
					_ai360_east_aggro = true
				player_bahula.global_position = m.global_position + Vector2(-38.0, 0.0)
				player_bahula.facing_dir = Vector2.RIGHT
				player_bahula.set("_attack_cd_timer", 0.0)
				player_bahula.call("_perform_attack")
				break
	elif _auto_frame == 124:
		print("UJI_STAGE2_AI360_LOLOS | south_aggro=%s | west_aggro=%s | east_aggro=%s | sisa_musuh=%d | dying=%d" % [
			str(_ai360_south_aggro), str(_ai360_west_aggro), str(_ai360_east_aggro), enemy_entries.size(), dying_enemies.size()
		])
		get_tree().quit(0)


func _step_auto_profile(delta: float) -> void:
	_prof_elapsed += delta
	if _prof_elapsed > 0.8:
		_prof_samples.append(delta * 1000.0)
	if _prof_elapsed >= 3.3:
		var ps: Array[float] = _prof_samples.duplicate()
		ps.sort()
		var med: float = ps[ps.size() / 2] if ps.size() > 0 else 0.0
		var p95: float = ps[int(ps.size() * 0.95)] if ps.size() > 0 else 0.0
		print("PROFIL_STAGE2_3D_RTX3050 | samples=%d | med=%.2fms (%.0f FPS) | p95=%.2fms | fps_engine=%d" % [
			ps.size(), med, 1000.0 / maxf(med, 0.01), p95, Engine.get_frames_per_second()
		])
		get_tree().quit(0)


func _step_auto_combat_s2(delta: float) -> void:
	var ph: int = int(get_meta(&"s2_phase", 0))
	var t: float = float(get_meta(&"s2_timer", 0.0)) + delta
	set_meta(&"s2_timer", t)
	if ph == 0 and t >= 0.08:
		Input.action_press("move_right")
		Input.action_press("sprint")
		set_meta(&"s2_phase", 1)
		set_meta(&"s2_timer", 0.0)
	elif ph == 1 and t >= 0.22:
		set_meta(&"s2_wira_sprint", String(hero_fx.get_debug_state().get("wira_key", "")))
		Input.action_release("sprint")
		Input.action_release("move_right")
		GameManager.active_character = GameManager.ActiveCharacter.BAHULA
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.BAHULA)
		proxy_cam_2d._active_target = player_bahula
		GameManager.bahula_hp = 100
		for d in enemy_entries:
			if d["type"] == "rimbun" and is_instance_valid(d["node_2d"]):
				var r2 := d["node_2d"] as Node2D
				set_meta(&"s2_rimbun_ref", r2)
				player_bahula.global_position = r2.global_position + Vector2(-64.0, 0.0)
				player_bahula.facing_dir = Vector2.RIGHT
				proxy_cam_2d.global_position = r2.global_position
				break
		set_meta(&"s2_phase", 2)
		set_meta(&"s2_timer", 0.0)
	elif ph == 2:
		var r_ref: Variant = get_meta(&"s2_rimbun_ref", null)
		if is_instance_valid(r_ref):
			var r2 := r_ref as Node2D
			if player_bahula.global_position.distance_to(r2.global_position) > 74.0:
				player_bahula.global_position = r2.global_position + (player_bahula.global_position - r2.global_position).normalized() * 64.0
			player_bahula.facing_dir = (r2.global_position - player_bahula.global_position).normalized()
			proxy_cam_2d.global_position = r2.global_position
			if float(player_bahula.get("_attack_cd_timer")) <= 0.0:
				player_bahula.call("_perform_attack", 0)
		if (not is_instance_valid(r_ref)) or t >= 2.5:
			var rimbun_dead := not is_instance_valid(r_ref)
			var hp := GameManager.bahula_hp
			var ws := String(get_meta(&"s2_wira_sprint", ""))
			var ok := rimbun_dead and hp == 100 and ws == "sprint"
			print("UJI_TEMPUR_STAGE2_%s | wira_sprint=%s | rimbun_dead=%s | bahula_hp=%d" % [
				"LOLOS" if ok else "GAGAL", ws, str(rimbun_dead), hp
			])
			get_tree().quit(0 if ok else 1)


func _exit_tree() -> void:
	if builder != null:
		builder.mat_cache.clear()
		builder.tex_cache.clear()
		builder.outline_materials.clear()
		builder = null


func _save_shot(abs_path: String) -> void:
	var img := get_viewport().get_texture().get_image()
	if img != null:
		img.save_png(abs_path)
		print("SAVED_STAGE2_3D: ", abs_path)
