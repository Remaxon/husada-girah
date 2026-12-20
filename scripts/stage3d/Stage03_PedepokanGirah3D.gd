extends Node3D

## Stage03_PedepokanGirah3D — Stage 3 "Inti Desa Girah, Pedepokan & Ngarai Mulut Gua Gandamayu" (Opsi B Terkunci).
## Tampilan 3D miring ala Ravenswatch (+40°, 38°, FOV 28°):
## - Babak 1 (Selatan): Inti Desa Girah senja kelam (6 warga sakit, Pendapa Ratna Manggali, Meja Alkimia Posko).
## - Babak 2 (Tengah): Pelataran Batu Pedepokan (3 Batu Segel Lipyakara + Saluran Rune, 2x Murid Teluh GLB 5 NLA).
## - Babak 3 (Utara): Ngarai Tebing Vulkanik & Mulut Gua Kala Gandamayu (2x Roh Penjaga Lipyakara + telegraph kuning 3D -> Stage 4 di Dalam Gua).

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
@onready var sun_3d: DirectionalLight3D = $MatahariSenjaGirah
@onready var cam_hint_panel: PanelContainer = $OverlayKamera3D/PanelHint
@onready var cam_hint_label: Label = $OverlayKamera3D/PanelHint/LabelHint

var _cam_toast_timer: float = 0.0
var _name_font: SystemFont

var builder: Stage03ToonBuilder3D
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
var seals_2d: Node2D
var herbs_2d: Node2D
var enemies_2d: Node2D
var north_gate_2d: Area2D
var alchemy_station_2d: Area2D
var ratna_2d: Area2D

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

var pedepokan_gate_3d: Dictionary = {}
var cave_mouth_3d: Dictionary = {}
var alchemy_3d: Dictionary = {}
var ratna_3d: Dictionary = {}
var quest_arrow_3d: Node3D

var patient_entries: Array[Dictionary] = []
var seal_entries: Array[Dictionary] = []
var seal_conduit_map: Dictionary = {}  # seal_id -> {"mesh", "mat"}
var herb_entries: Array[Dictionary] = []
var enemy_entries: Array[Dictionary] = []
var dying_enemies: Array[Dictionary] = []
var projectile_map: Dictionary = {}
var house_entries: Array[Dictionary] = []
var signpost_entries: Array[Dictionary] = []
var torch_lights: Array[OmniLight3D] = []

var nameplate_layer: CanvasLayer
var wira_np: Dictionary = {}
var bahula_np: Dictionary = {}
var ratna_np: Dictionary = {}
var north_gate_np: Dictionary = {}
var alchemy_np: Dictionary = {}

var _elapsed: float = 0.0
var _auto_shot_mode: bool = false
var _auto_segel_mode: bool = false
var _auto_profile_mode: bool = false
var _auto_combat_s3_mode: bool = false
var _auto_proj_s3_mode: bool = false
var _auto_border_s3_mode: bool = false
var _auto_frame: int = 0
var _prof_elapsed: float = 0.0
var _prof_samples: Array[float] = []
var _segel_rates: Array[int] = []
var _roh_telegraphed: bool = false


func _ready() -> void:
	builder = Stage03ToonBuilder3D.new()

	var az := deg_to_rad(AZIMUT_DEG)
	var el := deg_to_rad(ELEVASI_DEG)
	cam_dir = Vector3(cos(el) * sin(az), sin(el), cos(el) * cos(az)).normalized()

	if sun_3d != null:
		sun_3d.global_position = Vector3(-8.2, 7.6, 5.4)
		sun_3d.look_at(Vector3.ZERO, Vector3.UP)

	GameManager.activate_stage(sim_2d)
	_hook_simulation_2d()
	_init_nameplate_layer()
	_build_world_geometry_3d()
	_spawn_dynamic_entities_3d()
	_update_camera_3d(1.0)
	_sync_nameplates_2d()
	_update_hint_label(false)

	EventBus.all_patients_cured.connect(_on_all_objectives_cleared_3d)

	var args := OS.get_cmdline_user_args()
	if args.has("--uji-stage3-3d"):
		_auto_shot_mode = true
		var out_dir := ProjectSettings.globalize_path("res://docs/studi_blender_jalur1/uji_stage3_3d")
		DirAccess.make_dir_recursive_absolute(out_dir)
		print("STAGE3_3D_TEST_START | patients=%d seals=%d herbs=%d enemies=%d" % [
			patient_entries.size(), seal_entries.size(), herb_entries.size(), enemy_entries.size()
		])
	elif args.has("--uji-stage3-segel"):
		_auto_segel_mode = true
		print("UJI_STAGE3_SEGEL_MULAI | seals=%d enemies=%d" % [seal_entries.size(), enemy_entries.size()])
	elif args.has("--uji-profil-stage3"):
		_auto_profile_mode = true
	elif args.has("--uji-tempur-stage3"):
		_auto_combat_s3_mode = true
		var out_dir_c := ProjectSettings.globalize_path("res://docs/studi_blender_jalur1/uji_tempur_stage3")
		DirAccess.make_dir_recursive_absolute(out_dir_c)
		print("UJI_TEMPUR_STAGE3_MULAI | seals=%d enemies=%d" % [seal_entries.size(), enemy_entries.size()])
	elif args.has("--uji-proyektil-stage3"):
		_auto_proj_s3_mode = true
		var out_dir_p := ProjectSettings.globalize_path("res://docs/studi_blender_jalur1/uji_proyektil_stage3")
		DirAccess.make_dir_recursive_absolute(out_dir_p)
		print("UJI_PROYEKTIL_STAGE3_MULAI | enemies=%d" % enemy_entries.size())
	elif args.has("--uji-border-stage3"):
		_auto_border_s3_mode = true
		var out_dir_b := ProjectSettings.globalize_path("res://docs/studi_blender_jalur1/uji_border_stage3")
		DirAccess.make_dir_recursive_absolute(out_dir_b)
		print("UJI_BORDER_STAGE3_MULAI")
	else:
		sim_2d.dialogue.begin()


func _hook_simulation_2d() -> void:
	player_tabib = sim_2d.get_node("Entities/PlayerTabib") as CharacterBody2D
	player_bahula = sim_2d.get_node("Entities/PlayerBahula") as CharacterBody2D
	proxy_cam_2d = sim_2d.get_node("ProxyCamera2D") as Camera2D
	patients_2d = sim_2d.get_node("Patients") as Node2D
	seals_2d = sim_2d.get_node("Seals") as Node2D
	herbs_2d = sim_2d.get_node("Herbs") as Node2D
	enemies_2d = sim_2d.get_node("Enemies") as Node2D
	north_gate_2d = sim_2d.get_node("NorthGate") as Area2D
	alchemy_station_2d = sim_2d.get_node("AlchemyStation") as Area2D
	ratna_2d = sim_2d.get_node("RatnaManggali") as Area2D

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

	for child_name in ["Entities", "MapVisuals", "Signposts", "Patients", "Seals", "Herbs", "Enemies", "NorthGate", "AlchemyStation", "RatnaManggali", "FogBarrier", "QuestPointer"]:
		var n := sim_2d.get_node_or_null(child_name)
		if n is CanvasItem:
			(n as CanvasItem).visible = false


func _build_world_geometry_3d() -> void:
	var layout: Dictionary = sim_2d.call("get_layout_data")

	# 1. Alas dasar tanah batu vulkanik kelabu-ungu Pedepokan (organik, bukan lantai bata seragam!)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(180.0, 210.0)
	ground.mesh = pm
	ground.position = Vector3(1600.0 * PX_TO_M, -0.030, 2110.0 * PX_TO_M)
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ground.material_override = builder.make_textured_ground_mat("tex_jalan_hutan.png", Color("#645D73"), Vector2(0.11, 0.11))
	world_3d.add_child(ground)

	# 1b. Babak 1 (Selatan): Lantai Inti Desa Girah (tanah dusun senja hangat-redup)
	var village_poly: PackedVector2Array = layout["village_polygon"]
	var mat_village := builder.make_textured_ground_mat("tex_tanah_desa.png", Color("#B3A782"), Vector2(0.12, 0.12))
	world_3d.add_child(builder.build_polygon_mesh_3d(village_poly, -0.004, mat_village, "TanahDesaGirah3D"))

	# 1c. Babak 3 (Utara): Lantai Ngarai Tebing & Mulut Gua (tanah batu vulkanik gelap lembap!)
	var ravine_poly: PackedVector2Array = layout["ravine_floor_polygon"]
	var mat_ravine := builder.make_textured_ground_mat("tex_jalan_hutan.png", Color("#4B425B"), Vector2(0.13, 0.13))
	world_3d.add_child(builder.build_polygon_mesh_3d(ravine_poly, -0.008, mat_ravine, "LantaiNgaraiGua3D"))

	# 1d. Pelataran Bundar 3 Batu Segel (ubin batu candi lebar khusus altar ritual!)
	var mat_plaza := builder.make_textured_ground_mat("tex_batu_candi.png", Color("#877D98"), Vector2(0.085, 0.085))
	for spt in [Vector2(680, 1580), Vector2(1600, 940), Vector2(2520, 1580)]:
		var disc := _make_organic_blob(spt, 230.0, 195.0, 18, spt.x * 0.01)
		world_3d.add_child(builder.build_polygon_mesh_3d(disc, 0.004, mat_plaza, "PelataranSegel_%d" % int(spt.x)))

	# 2. Jalan Inti Desa (tanah dusun) & Jalan Batu Pedepokan / Ngarai Gua
	var mat_road_v := builder.make_textured_ground_mat("tex_jalan_desa.png", Color("#C9B48E"), Vector2(0.15, 0.15))
	var mat_road_p := builder.make_textured_ground_mat("tex_batu_candi.png", Color("#7C738B"), Vector2(0.09, 0.09))
	var rv_idx := 0
	for rd in layout["village_roads"]:
		for poly in _road_polys_from_pts(rd["pts"], float(rd["w"])):
			rv_idx += 1
			world_3d.add_child(builder.build_polygon_mesh_3d(poly, 0.012, mat_road_v, "JalanDesaS3_%d" % rv_idx))
	var rp_idx := 0
	for rd in layout["pedepokan_roads"]:
		for poly in _road_polys_from_pts(rd["pts"], float(rd["w"])):
			rp_idx += 1
			world_3d.add_child(builder.build_polygon_mesh_3d(poly, 0.0126, mat_road_p, "JalanPedepokanS3_%d" % rp_idx))

	# 3. 3 Saluran Garis Energi Segel (Batu Segel 1/2/3 -> Mulut Gua Kala)
	var conduits: Dictionary = layout["seal_conduits"]
	for sid in conduits.keys():
		var c3d := builder.build_seal_conduit_3d(conduits[sid])
		world_3d.add_child(c3d["mesh"])
		seal_conduit_map[int(sid)] = c3d

	# 4. Tembok Batu Candi Pemisah Desa <-> Pedepokan + Gerbang Utama Pedepokan + Gapura Selatan
	world_3d.add_child(builder.build_pedepokan_stone_wall_3d(layout["wall_polylines"]))
	pedepokan_gate_3d = builder.build_pedepokan_gate_3d(Stage01ToonBuilder3D.map_to_3d(Vector2(1600, 2460), 0.0))
	world_3d.add_child(pedepokan_gate_3d["root"])

	# Gapura Selatan masuk dari Stage 2 (Candi Bentar tanpa kabut)
	var south_gate := builder.build_pedepokan_gate_3d(Stage01ToonBuilder3D.map_to_3d(Vector2(1600, 4050), 0.0))
	(south_gate["mist"] as MeshInstance3D).visible = false
	world_3d.add_child(south_gate["root"])

	# 5. Babak 3: Dinding Tebing Ngarai Vulkanik (Barat & Timur) + Retakan Bara Teluh + MULUT GUA KALA GANDAMAYU!
	var cliffs: Array = layout["cliff_polylines"]
	if cliffs.size() >= 2:
		world_3d.add_child(builder.build_ravine_cliff_wall_3d(cliffs[0], false))
		world_3d.add_child(builder.build_ravine_cliff_wall_3d(cliffs[1], true))

	cave_mouth_3d = builder.build_mulut_gua_kala_3d(Stage01ToonBuilder3D.map_to_3d(north_gate_2d.global_position, 0.0))
	world_3d.add_child(cave_mouth_3d["root"])
	if cave_mouth_3d["light"] != null:
		torch_lights.append(cave_mouth_3d["light"])

	# Retakan bara ungu-merah di lantai Ngarai Mulut Gua
	var fissure_specs := [
		[Vector2(1380, 680), 0.42, 2.8],
		[Vector2(1820, 650), -0.38, 2.8],
		[Vector2(1460, 420), 0.18, 2.4],
		[Vector2(1740, 420), -0.20, 2.4],
		[Vector2(1290, 990), 0.65, 2.5],
		[Vector2(1910, 990), -0.62, 2.5],
	]
	for fs in fissure_specs:
		world_3d.add_child(builder.build_teluh_fissure_3d(Stage01ToonBuilder3D.map_to_3d(fs[0], 0.0), float(fs[1]), float(fs[2])))

	# 6. Bangunan Inti Desa Girah (6 Rumah Warga Jawa + Pendapa Ratna Manggali + Meja Alkimia Posko)
	var bldg_col := sim_2d.get_node_or_null("GirahBuildingsCollision")
	if bldg_col != null:
		for ch in bldg_col.get_children():
			if not (ch is CollisionShape2D):
				continue
			var cs := ch as CollisionShape2D
			var bpos := Stage01ToonBuilder3D.map_to_3d(cs.global_position, 0.0)
			if cs.name == "PendapaRatnaCol":
				var pend := builder.build_pendapa_sendang_3d()
				(pend["root"] as Node3D).position = bpos
				world_3d.add_child(pend["root"])
				house_entries.append({"roof": pend["roof"], "pos": bpos, "size": pend["size"]})
				if pend["light"] != null:
					torch_lights.append(pend["light"])
			elif cs.name.begins_with("RumahGirah") and cs.shape is RectangleShape2D:
				var sz2: Vector2 = (cs.shape as RectangleShape2D).size * PX_TO_M
				var h_node := builder.build_javanese_house(bpos, sz2, false)
				world_3d.add_child(h_node)
				var roof_node := builder.find_node_recursive(h_node, "AtapGroup")
				house_entries.append({"pos": bpos, "size": sz2, "roof": roof_node})

	alchemy_3d = builder.build_meja_alkimia_3d()
	(alchemy_3d["root"] as Node3D).position = Stage01ToonBuilder3D.map_to_3d(alchemy_station_2d.global_position, 0.0)
	world_3d.add_child(alchemy_3d["root"])
	if alchemy_3d.has("light") and alchemy_3d["light"] != null:
		torch_lights.append(alchemy_3d["light"])

	# 7. Reruntuhan Candi, Batu Pedepokan & Anglo Kemenyan (kuota OmniLight dijaga <= 6!)
	_build_ruins_rocks_and_anglo()

	# 8. Pohon Kamboja Meranggas Senja & Semak Kering di dalam peta + Pembatas Dunia Luar 3 Zona!
	_populate_dusk_flora_3d(layout)
	_build_outer_world_borders_3d(layout)

	# 9. 4 Papan Petunjuk Kayu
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


func _build_ruins_rocks_and_anglo() -> void:
	var rock_col_root := sim_2d.get_node_or_null("RocksAndRuinsCollision")
	var ruin_glb := load("res://assets/stage1_3d/lingkungan/reruntuhan_candi_jawa.glb") as PackedScene
	var rock_glb := load("res://assets/stage1_3d/lingkungan/batu_tepi_jalan.glb") as PackedScene
	if rock_col_root != null:
		var idx := 0
		for child in rock_col_root.get_children():
			if child is CollisionShape2D:
				idx += 1
				var cs := child as CollisionShape2D
				var p3 := Stage01ToonBuilder3D.map_to_3d(cs.global_position, 0.0)
				if cs.name.begins_with("Reruntuhan") and ruin_glb != null:
					var rinst := ruin_glb.instantiate() as Node3D
					rinst.position = p3
					rinst.rotation.y = float(idx) * 0.58
					rinst.scale = Vector3(1.12, 1.12, 1.12)
					world_3d.add_child(rinst)
					builder.apply_env_glb_materials(rinst)
				elif rock_glb != null:
					var binst := rock_glb.instantiate() as Node3D
					binst.position = p3
					binst.rotation.y = float(idx) * 0.85
					binst.scale = Vector3(1.62, 1.40, 1.52)
					world_3d.add_child(binst)
					builder.apply_env_glb_materials(binst)

	# 4 Anglo Kemenyan menyala (tanpa lampu tambahan di sisi luar agar kuota <= 6 OmniLight terjaga!)
	var anglo_positions := [
		Vector2(1415, 2320),
		Vector2(1785, 2320),
		Vector2(1380, 960),
		Vector2(1820, 960),
	]
	for apos in anglo_positions:
		var anglo := builder.build_anglo_kemenyan_3d(false)
		(anglo["root"] as Node3D).position = Stage01ToonBuilder3D.map_to_3d(apos, 0.0)
		world_3d.add_child(anglo["root"])


func _populate_dusk_flora_3d(layout: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20260303

	var clear_pts: Array[Vector2] = [
		player_tabib.global_position,
		player_bahula.global_position,
		alchemy_station_2d.global_position,
		ratna_2d.global_position,
		north_gate_2d.global_position,
		Vector2(1600, 2460),
		Vector2(1600, 4050),
	]
	for p in patients_2d.get_children():
		if p is Node2D:
			clear_pts.append((p as Node2D).global_position)
	for s in seals_2d.get_children():
		if s is Node2D:
			clear_pts.append((s as Node2D).global_position)
	for h in herbs_2d.get_children():
		if h is Node2D:
			clear_pts.append((h as Node2D).global_position)
	for e in enemies_2d.get_children():
		if e is Node2D:
			clear_pts.append((e as Node2D).global_position)

	var road_polys: Array = layout["road_polygons"]
	var house_rects: Array = layout["house_rects"]
	var placed: Array[Vector2] = []

	# Pohon Kamboja Meranggas Senja di tepi desa & sudut pelataran (tidak menghalangi Ngarai Gua!)
	for i in range(140):
		var px := rng.randf_range(240.0, 2960.0)
		var py := rng.randf_range(1220.0, 3960.0)
		if absf(py - 2460.0) < 170.0:
			continue
		var pt := Vector2(px, py)
		if _near_any_poly(pt, road_polys) or _near_any_rect(pt, house_rects, 95.0):
			continue
		if _near_any_pt(pt, clear_pts, 185.0) or _blocks_se_sightline(pt, clear_pts):
			continue
		if _near_any_pt(pt, placed, 270.0):
			continue
		placed.append(pt)
		var tree := builder.build_withered_kamboja_tree_3d(i)
		tree.position = Stage01ToonBuilder3D.map_to_3d(pt, 0.0)
		tree.rotation.y = rng.randf_range(0.0, TAU)
		var sc := rng.randf_range(0.86, 1.24)
		tree.scale = Vector3(sc, sc, sc)
		world_3d.add_child(tree)

	# Batu-batu kecil tepi jalan & ngarai
	var rock_glb := load("res://assets/stage1_3d/lingkungan/batu_tepi_jalan.glb") as PackedScene
	if rock_glb != null:
		for _r in range(34):
			var px := rng.randf_range(340.0, 2860.0)
			var py := rng.randf_range(440.0, 3920.0)
			var pt := Vector2(px, py)
			if py < 1200.0 and (px < 1080.0 or px > 2120.0):
				continue
			if _near_any_poly(pt, road_polys) or _near_any_rect(pt, house_rects, 70.0) or _near_any_pt(pt, clear_pts, 125.0):
				continue
			var rinst := rock_glb.instantiate() as Node3D
			rinst.position = Stage01ToonBuilder3D.map_to_3d(pt, 0.0)
			rinst.rotation.y = rng.randf_range(0.0, TAU)
			var rsc := rng.randf_range(0.65, 1.15)
			rinst.scale = Vector3(rsc, rsc * 0.85, rsc)
			world_3d.add_child(rinst)
			builder.apply_env_glb_materials(rinst)

	# Rumput 3D senja (khusus area Desa Girah Selatan — di Pelataran Batu & Ngarai Gua tetap batu bersih!)
	var grass_pos: Array[Vector3] = []
	for _g in range(180):
		var px := rng.randf_range(240.0, 2960.0)
		var py := rng.randf_range(2560.0, 3980.0)
		var pt := Vector2(px, py)
		if _near_any_poly(pt, road_polys) or _near_any_rect(pt, house_rects, 45.0):
			continue
		grass_pos.append(Stage01ToonBuilder3D.map_to_3d(pt, 0.0))
	if not grass_pos.is_empty():
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _build_grass_tuft_mesh()
		mm.instance_count = grass_pos.size()
		for i in range(grass_pos.size()):
			var b := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3.ONE * rng.randf_range(0.75, 1.20))
			mm.set_instance_transform(i, Transform3D(b, grass_pos[i]))
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var gmat := builder.make_grass_3d_mat(true)
		gmat.set_shader_parameter("base_color", Color("#4B513D"))
		gmat.set_shader_parameter("tip_color", Color("#878C61"))
		mmi.material_override = gmat
		world_3d.add_child(mmi)


func _build_outer_world_borders_3d(_layout: Dictionary) -> void:
	## Pembatas Dunia Luar 3 Zona Bertahap (Keputusan Final /grill-me):
	## - Zona 1 (Babak 1 — Desa Girah, Barat/Timur/Selatan): Pagar desa rendah + karpet tanah hutan senja +
	##   sabuk hutan tropis & rumpun bambu berlapis (menyambung alami dari hutan Stage 2).
	## - Zona 2 (Babak 2 — Pelataran Pedepokan, Barat/Timur): Tembok batu candi tua runtuh +
	##   punggung tebing vulkanik & pohon kamboja gelap berkabut menyambung rapat ke Tebing Ngarai Babak 3.
	## - Zona 3 (Belakang Tebing Ngarai Utara): Tebing lapis belakang & kamboja meranggas menutup sudut atas peta.
	## Kamera-aman (+40° SE): Sisi Selatan & Timur berprofil bertingkat (pagar/semak/tembok rendah di bibir map,
	## pohon & tebing tinggi mundur 4–16 m ke luar batas berjalan).
	var borders_root := Node3D.new()
	borders_root.name = "PembatasDunia3Zona3D"
	world_3d.add_child(borders_root)

	var rng := RandomNumberGenerator.new()
	rng.seed = 20260319

	# 1. Karpet lantai hutan senja di luar perimeter Babak 1 (Barat, Timur, Selatan) agar menyambung dari hutan Stage 2
	var mat_forest_floor := builder.make_textured_ground_mat("tex_jalan_hutan.png", Color("#4B5541"), Vector2(0.11, 0.11))
	var forest_strips: Array[PackedVector2Array] = [
		PackedVector2Array([Vector2(-920, 2500), Vector2(160, 2525), Vector2(150, 4080), Vector2(-920, 4960)]),
		PackedVector2Array([Vector2(3040, 2525), Vector2(4120, 2500), Vector2(4120, 4960), Vector2(3050, 4080)]),
		PackedVector2Array([Vector2(-920, 4050), Vector2(4120, 4050), Vector2(4120, 4960), Vector2(-920, 4960)]),
	]
	for si in range(forest_strips.size()):
		borders_root.add_child(builder.build_polygon_mesh_3d(forest_strips[si], -0.014, mat_forest_floor, "LantaiHutanTepi_%d" % si))

	# 2. ZONA 1 (Babak 1 — Inti Desa Girah): Pagar kayu-bambu rendah & sabuk hutan-bambu senja
	var fence_chains: Array[PackedVector2Array] = [
		PackedVector2Array([Vector2(138, 2548), Vector2(132, 3300), Vector2(132, 4056)]),
		PackedVector2Array([Vector2(3062, 2548), Vector2(3068, 3300), Vector2(3068, 4056)]),
		PackedVector2Array([Vector2(132, 4056), Vector2(780, 4056), Vector2(1432, 4056)]),
		PackedVector2Array([Vector2(1768, 4056), Vector2(2420, 4056), Vector2(3068, 4056)]),
	]
	for fpts in fence_chains:
		borders_root.add_child(builder.build_border_low_village_fence_3d(fpts))

	# 2a. Sabuk Barat Babak 1 (tinggi penuh, latar belakang kaya kamera +40°)
	var band_x_west := [64.0, -78.0, -245.0, -435.0, -645.0]
	for bi in range(band_x_west.size()):
		var bx: float = band_x_west[bi]
		var step_y: float = 165.0 if bi < 2 else 210.0
		var y_cur := 2530.0
		while y_cur <= 4660.0:
			var pt := Vector2(bx + rng.randf_range(-42.0, 42.0), y_cur + rng.randf_range(-46.0, 46.0))
			var kind := "semak" if (bi == 0 and rng.randf() < 0.35) else ("bambu" if rng.randf() < 0.44 else "pohon")
			var prop := builder.build_border_dusk_prop_3d(kind, bi == 0)
			prop.position = Stage01ToonBuilder3D.map_to_3d(pt, 0.0)
			prop.rotation.y = rng.randf_range(0.0, TAU)
			var sc := rng.randf_range(0.95, 1.32) if bi == 0 else rng.randf_range(1.12, 1.54)
			prop.scale = Vector3(sc, sc * rng.randf_range(0.94, 1.12), sc)
			borders_root.add_child(prop)
			y_cur += step_y

	# 2b. Sabuk Timur Babak 1 (bertingkat rendah di bibir map -> pohon/bambu mundur agar 100% aman kamera +40°!)
	var band_x_east := [3130.0, 3260.0, 3435.0, 3630.0, 3840.0]
	for bi in range(band_x_east.size()):
		var bx: float = band_x_east[bi]
		var step_y: float = 165.0 if bi < 2 else 215.0
		var y_cur := 2535.0
		while y_cur <= 4680.0:
			var pt := Vector2(bx + rng.randf_range(-38.0, 38.0), y_cur + rng.randf_range(-44.0, 44.0))
			var kind := "semak"
			var sc_h := 0.85
			if bi == 0:
				kind = "batu" if rng.randf() < 0.28 else "semak"
				sc_h = rng.randf_range(0.68, 0.90)
			elif bi == 1:
				kind = "semak" if rng.randf() < 0.45 else "bambu"
				sc_h = rng.randf_range(0.76, 0.96)
			else:
				kind = "bambu" if rng.randf() < 0.46 else "pohon"
				sc_h = rng.randf_range(0.94, 1.32)
			var prop := builder.build_border_dusk_prop_3d(kind, false)
			prop.position = Stage01ToonBuilder3D.map_to_3d(pt, 0.0)
			prop.rotation.y = rng.randf_range(0.0, TAU)
			var sc_w := sc_h * rng.randf_range(0.96, 1.14)
			prop.scale = Vector3(sc_w, sc_h, sc_w)
			borders_root.add_child(prop)
			y_cur += step_y

	# 2c. Sabuk Selatan Babak 1 (menutup ruang bawah di luar Gapura Selatan, menyisakan lorong jalan x=1440..1760)
	var band_y_south := [4130.0, 4265.0, 4440.0, 4640.0]
	for bi in range(band_y_south.size()):
		var by: float = band_y_south[bi]
		var step_x: float = 175.0 if bi < 2 else 215.0
		var x_cur := 120.0
		while x_cur <= 3080.0:
			# Celah jalan masuk dari Stage 2 (diapit pepohonan rimbun di kiri & kanan jalan)
			if x_cur > 1430.0 and x_cur < 1770.0:
				x_cur += step_x
				continue
			var pt := Vector2(x_cur + rng.randf_range(-40.0, 40.0), by + rng.randf_range(-34.0, 34.0))
			var kind := "semak"
			var sc_h := 0.85
			if bi == 0:
				kind = "batu" if rng.randf() < 0.25 else "semak"
				sc_h = rng.randf_range(0.68, 0.90)
			elif bi == 1:
				kind = "bambu" if rng.randf() < 0.55 else "semak"
				sc_h = rng.randf_range(0.80, 1.02)
			else:
				kind = "bambu" if rng.randf() < 0.44 else "pohon"
				sc_h = rng.randf_range(0.96, 1.34)
			var prop := builder.build_border_dusk_prop_3d(kind, false)
			prop.position = Stage01ToonBuilder3D.map_to_3d(pt, 0.0)
			prop.rotation.y = rng.randf_range(0.0, TAU)
			var sc_w := sc_h * rng.randf_range(0.98, 1.15)
			prop.scale = Vector3(sc_w, sc_h, sc_w)
			borders_root.add_child(prop)
			x_cur += step_x

	# 3. ZONA 2 (Babak 2 — Pelataran Pedepokan, y = 1340..2535):
	# Tembok batu candi tua runtuh menyambung dari ujung tembok desa ke pangkal Tebing Ngarai Utara!
	var ped_wall_w := PackedVector2Array([
		Vector2(142, 2534), Vector2(138, 2240), Vector2(138, 1920), Vector2(140, 1620), Vector2(145, 1340),
	])
	var ped_wall_e := PackedVector2Array([
		Vector2(3058, 2538), Vector2(3062, 2240), Vector2(3062, 1920), Vector2(3060, 1620), Vector2(3055, 1340),
	])
	borders_root.add_child(builder.build_border_ruined_perimeter_wall_3d(ped_wall_w, false))
	borders_root.add_child(builder.build_border_ruined_perimeter_wall_3d(ped_wall_e, true))

	# Lapisan luar Barat Pedepokan: reruntuhan candi + punggung tebing batu + hutan kamboja gelap berkabut
	var y_p2 := 1340.0
	var idx_p2 := 0
	while y_p2 <= 2460.0:
		idx_p2 += 1
		# Reruntuhan candi / batu tepat di balik tembok Barat
		var ruin_w := builder.build_border_dusk_prop_3d("reruntuhan" if idx_p2 % 2 == 0 else "tebing", false)
		ruin_w.position = Stage01ToonBuilder3D.map_to_3d(Vector2(-35.0 if idx_p2 % 2 == 0 else -135.0, y_p2), 0.0)
		ruin_w.rotation.y = PI * 0.5 + rng.randf_range(-0.35, 0.35)
		ruin_w.scale = Vector3(1.18, 0.86 if idx_p2 % 2 == 0 else 0.96, 1.12)
		borders_root.add_child(ruin_w)

		# Pohon kamboja gelap & tebing jauh di Barat
		for dx in [-190.0, -395.0, -610.0]:
			var k_kind := "tebing" if (dx < -450.0 and rng.randf() < 0.50) else "kamboja"
			var kw := builder.build_border_dusk_prop_3d(k_kind, false)
			kw.position = Stage01ToonBuilder3D.map_to_3d(Vector2(dx + rng.randf_range(-42.0, 42.0), y_p2 + rng.randf_range(-52.0, 52.0)), 0.0)
			kw.rotation.y = rng.randf_range(0.0, TAU)
			var ksc := rng.randf_range(0.95, 1.38) if k_kind == "kamboja" else rng.randf_range(0.88, 1.18)
			kw.scale = Vector3(ksc, ksc * (0.95 if k_kind == "kamboja" else 0.88), ksc)
			borders_root.add_child(kw)

		# Sisi Timur Pedepokan (profil lebih rendah di depan, kamboja & tebing mundur -> aman kamera +40°)
		var ruin_e := builder.build_border_dusk_prop_3d("reruntuhan" if idx_p2 % 2 == 1 else "batu", false)
		ruin_e.position = Stage01ToonBuilder3D.map_to_3d(Vector2(3195.0, y_p2 + rng.randf_range(-30.0, 30.0)), 0.0)
		ruin_e.rotation.y = -PI * 0.5 + rng.randf_range(-0.4, 0.4)
		ruin_e.scale = Vector3(0.98, 0.72, 0.98)
		borders_root.add_child(ruin_e)

		for dx_e in [3355.0, 3570.0, 3790.0]:
			var ke_kind := "tebing" if (dx_e > 3650.0 and rng.randf() < 0.45) else "kamboja"
			var ke := builder.build_border_dusk_prop_3d(ke_kind, false)
			ke.position = Stage01ToonBuilder3D.map_to_3d(Vector2(dx_e + rng.randf_range(-44.0, 44.0), y_p2 + rng.randf_range(-52.0, 52.0)), 0.0)
			ke.rotation.y = rng.randf_range(0.0, TAU)
			var kesc := rng.randf_range(0.84, 1.15) if ke_kind == "kamboja" else rng.randf_range(0.70, 0.92)
			ke.scale = Vector3(kesc * 1.08, kesc * 0.82, kesc * 1.08)
			borders_root.add_child(ke)

		y_p2 += 220.0

	# 4. ZONA 3 (Belakang Tebing Ngarai Utara, y = -180..1260):
	# Tutup ruang luar di belakang tebing Barat, Timur, dan puncak Utara di belakang Mulut Gua Kala!
	var y_n := 120.0
	while y_n <= 1220.0:
		var t_n := clampf((y_n - 210.0) / 1130.0, 0.0, 1.0)
		var west_edge_x := lerpf(1180.0, 80.0, t_n)
		var east_edge_x := lerpf(2020.0, 3120.0, t_n)
		for step_k in [1, 2, 3]:
			var wx := west_edge_x - float(step_k) * 245.0
			var pw := builder.build_border_dusk_prop_3d("tebing" if step_k == 1 else ("kamboja" if step_k == 2 else "tebing"), false)
			pw.position = Stage01ToonBuilder3D.map_to_3d(Vector2(wx + rng.randf_range(-38.0, 38.0), y_n + rng.randf_range(-40.0, 40.0)), 0.0)
			pw.rotation.y = rng.randf_range(0.0, TAU)
			var wsc := rng.randf_range(1.05, 1.42)
			pw.scale = Vector3(wsc, wsc * 1.05, wsc)
			borders_root.add_child(pw)

			var ex := east_edge_x + float(step_k) * 245.0
			var pe := builder.build_border_dusk_prop_3d("tebing" if step_k == 1 else "kamboja", false)
			pe.position = Stage01ToonBuilder3D.map_to_3d(Vector2(ex + rng.randf_range(-38.0, 38.0), y_n + rng.randf_range(-40.0, 40.0)), 0.0)
			pe.rotation.y = rng.randf_range(0.0, TAU)
			var esc := rng.randf_range(0.82, 1.12)
			pe.scale = Vector3(esc * 1.15, esc * 0.72, esc * 1.15)
			borders_root.add_child(pe)
		y_n += 230.0

	# Tebing gunung di balik puncak Mulut Gua Kala Gandamayu (Utara y = -160..60)
	for gx in [1020.0, 1300.0, 1600.0, 1900.0, 2180.0]:
		var cap_cliff := builder.build_border_dusk_prop_3d("tebing", false)
		cap_cliff.position = Stage01ToonBuilder3D.map_to_3d(Vector2(gx, -45.0), 0.0)
		cap_cliff.rotation.y = 0.0
		cap_cliff.scale = Vector3(1.55, 1.48, 1.35)
		borders_root.add_child(cap_cliff)


func _spawn_dynamic_entities_3d() -> void:
	# 1. Tabib Wira GLB
	wira_root = Node3D.new()
	wira_root.name = "TabibWira3D"
	var packed_w := load("res://assets/uji_kamera_miring/wira_p1.glb") as PackedScene
	if packed_w != null:
		var winst := packed_w.instantiate() as Node3D
		winst.scale = Vector3(1.04, 1.04, 1.04)
		wira_root.add_child(winst)
		builder.apply_wira_glb_materials(winst)
		wira_anim = _find_anim_player(winst)
		if wira_anim != null:
			for aname in wira_anim.get_animation_list():
				var ares := wira_anim.get_animation(aname)
				var low := String(aname).to_lower()
				if ares != null:
					ares.loop_mode = Animation.LOOP_NONE if low.contains("periksa") else Animation.LOOP_LINEAR
				for k in ["diam", "jalan", "lari", "periksa"]:
					if low.contains(k):
						wira_anim_map[k] = aname
			if wira_anim_map.has("diam"):
				wira_anim.play(wira_anim_map["diam"])
				wira_cur_anim = "diam"
	wira_root.add_child(builder.make_contact_shadow(0.44))
	wira_ring = builder.make_ground_ring(0.58, Color(0.95, 0.80, 0.22, 0.80))
	wira_root.add_child(wira_ring)
	wira_root.position = Stage01ToonBuilder3D.map_to_3d(player_tabib.global_position, 0.0)
	wira_last_pos = wira_root.position
	world_3d.add_child(wira_root)
	wira_np = _create_nameplate("Tabib Wira", Color("#7CFF9E"), 13)

	# 2. Mpu Bahula (GLB Blender beranimasi penuh!)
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
				bahula_cur_anim = "diam"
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
	bahula_np = _create_nameplate("Mpu Bahula", Color("#75C8FF"), 13)

	hero_fx = HeroAnimFXScript.new()
	world_3d.add_child(hero_fx)
	hero_fx.setup(
		player_tabib, player_bahula,
		wira_root, wira_anim, wira_ring,
		bahula_3d["root"] as Node3D, bahula_anim,
		bahula_3d["ring"] as MeshInstance3D,
		bahula_3d.get("slash", null) as Node3D
	)

	# 3. Panah Penunjuk Misi 3D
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

	# 4. NPC Khusus: Ratna Manggali 3D
	ratna_3d = builder.build_ratna_manggali_3d()
	(ratna_3d["root"] as Node3D).position = Stage01ToonBuilder3D.map_to_3d(ratna_2d.global_position, 0.0)
	world_3d.add_child(ratna_3d["root"])
	ratna_np = _create_nameplate("Ratna Manggali", Color("#FFE078"), 13)

	# 5. 6 Pasien Inti Desa Girah (GLB Warga 3D beranimasi Sakit <-> Sembuh!)
	var warga_glbs := [
		"res://assets/stage1_3d/karakter/warga_kartono.glb",
		"res://assets/stage1_3d/karakter/warga_sari.glb",
		"res://assets/stage1_3d/karakter/warga_jaka.glb",
		"res://assets/stage1_3d/karakter/warga_warni.glb",
		"res://assets/stage1_3d/karakter/warga_kartono.glb",
		"res://assets/stage1_3d/karakter/warga_sari.glb",
	]
	var p_idx := 0
	for p in patients_2d.get_children():
		if not (p is Node2D):
			continue
		var pn := p as Node2D
		var pname: String = String(pn.get("patient_name")) if "patient_name" in pn else pn.name
		var wpack := load(warga_glbs[p_idx % warga_glbs.size()]) as PackedScene
		var p_root: Node3D
		var p_body: Node3D
		var p_ring: MeshInstance3D
		var v_anim: AnimationPlayer = null
		var v_map: Dictionary = {}
		if wpack != null:
			p_root = Node3D.new()
			p_body = Node3D.new()
			p_root.add_child(p_body)
			var winst := wpack.instantiate()
			p_body.add_child(winst)
			builder.apply_character_glb_materials(winst)
			v_anim = _find_anim_player(winst)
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
			p_ring = builder.make_ground_ring(0.68, Color(0.76, 0.28, 0.85, 0.72))
			p_root.add_child(p_ring)
		else:
			var pd := builder.build_patient_3d(pname, p_idx)
			p_root = pd["root"]
			p_body = pd["root"]
			p_ring = pd["aura"]
		p_root.position = Stage01ToonBuilder3D.map_to_3d(pn.global_position, 0.0)
		world_3d.add_child(p_root)
		patient_entries.append({
			"node_2d": pn,
			"root": p_root,
			"body": p_body,
			"ring": p_ring,
			"anim": v_anim,
			"anim_map": v_map,
			"cur_anim": "sakit",
			"name": pname,
			"np": _create_nameplate(pname, Color("#E97DFF"), 12),
			"np_col": Color("#E97DFF"),
			"phase": float(p_idx) * 1.15,
		})
		p_idx += 1

	# 6. 3 Batu Segel Kitab Lipyakara (Monolit interaktif + lampu ungu->emas-hijau + HP bar saat ditebas!)
	var s_idx := 0
	for s in seals_2d.get_children():
		if not (s is Node2D):
			continue
		var sn := s as Node2D
		var sid: int = int(sn.get("seal_id")) if "seal_id" in sn else (s_idx + 1)
		var sname: String = String(sn.get("seal_name")) if "seal_name" in sn else ("Segel %d" % sid)
		var with_l: bool = (s_idx < 3)  # 3 lampu segel + 1 Pendapa Ratna + 1 Meja Alkimia + 1 Mulut Gua = 6 OmniLight!
		var sd := builder.build_batu_segel_3d(sid, with_l)
		(sd["root"] as Node3D).position = Stage01ToonBuilder3D.map_to_3d(sn.global_position, 0.0)
		world_3d.add_child(sd["root"])
		if sd["light"] != null:
			torch_lights.append(sd["light"])
		seal_entries.append({
			"node_2d": sn,
			"root": sd["root"],
			"core": sd["core"],
			"core_base_y": float(sd.get("core_base_y", 0.0)),
			"core_mats": sd.get("core_mats", []),
			"shards": sd["shards"],
			"ring": sd["ring"],
			"ring_mat": sd["ring_mat"],
			"light": sd["light"],
			"seal_id": sid,
			"name": sname,
			"np": _create_nameplate(sname, Color("#DC8EFF"), 12),
			"hp_bar_2d": _create_enemy_hp_bar_2d(54.0, 6.0),
			"prev_hp": int(sn.get("current_hp")) if "current_hp" in sn else 30,
			"hit_flash": 0.0,
		})
		s_idx += 1

	# 7. 19 Tanaman Herbal Stage 3 (termasuk 6 herbal sakral/langka baru!)
	var h_idx := 0
	for h in herbs_2d.get_children():
		if not (h is Node2D):
			continue
		var hn := h as Node2D
		var hid: String = String(hn.get("herb_id")) if "herb_id" in hn else "temu_putih"
		var hinfo: Dictionary = AlchemyDatabase.get_herb(hid)
		var hname: String = String(hinfo.get("name", hid.capitalize()))
		var is_tox: bool = bool(hinfo.get("is_toxic", false))
		var hcol := Color(String(hinfo.get("color", "#62B85E")))
		var hd := builder.build_herb_s3_3d(hname, hcol, is_tox, hid)
		(hd["root"] as Node3D).position = Stage01ToonBuilder3D.map_to_3d(hn.global_position, 0.0)
		world_3d.add_child(hd["root"])
		herb_entries.append({
			"node_2d": hn,
			"root": hd["root"],
			"bush": hd["bush"],
			"ready_ring": hd["ready_ring"],
			"name": hname,
			"is_toxic": is_tox,
			"np": _create_nameplate(hname, Color("#E678FF") if is_tox else Color("#C9F7A8"), 11),
			"phase": float(h_idx) * 0.72,
		})
		h_idx += 1

	# 8. 4 Musuh Stage 3 (2x Murid Teluh GLB 5 NLA + 2x Roh Penjaga Lipyakara dengan telegraph kuning 3D!)
	var e_idx := 0
	for e in enemies_2d.get_children():
		if not (e is Node2D):
			continue
		var en := e as Node2D
		var ename: String = String(en.get("enemy_name")) if "enemy_name" in en else en.name
		var is_roh := en.name.begins_with("Roh") or ename.to_lower().contains("roh")
		var etype := "roh" if is_roh else "murid"
		var ed := builder.build_roh_lipyakara_3d() if is_roh else builder.build_murid_teluh_3d()
		(ed["root"] as Node3D).position = Stage01ToonBuilder3D.map_to_3d(en.global_position, 0.0)
		world_3d.add_child(ed["root"])
		var max_hp_i: int = int(en.get("max_hp")) if "max_hp" in en else (85 if is_roh else 65)
		enemy_entries.append({
			"node_2d": en,
			"type": etype,
			"disp_name": ename,
			"root": ed["root"],
			"body": ed["body"],
			"anim": ed.get("anim", null),
			"anim_map": ed.get("anim_map", {}),
			"cur_anim": "diam",
			"prev_state": 0,
			"cast_burst_timer": 0.0,
			"core_mats": ed.get("core_mats", []),
			"beam_pivot": ed.get("beam_pivot", null),
			"beam_mat": ed.get("beam_mat", null),
			"alert_ring": ed["alert_ring"],
			"cast_orb": ed.get("cast_orb", null),
			"shadow_disc": ed["shadow_disc"],
			"mats": ed["mats"],
			"max_hp": max_hp_i,
			"prev_hp": max_hp_i,
			"hp_ratio": 1.0,
			"trail_ratio": 1.0,
			"hit_flash": 0.0,
			"last_pos": (ed["root"] as Node3D).position,
			"np": _create_nameplate(ename, Color("#FF6363"), 12),
			"hp_bar_2d": _create_enemy_hp_bar_2d(56.0 if is_roh else 48.0, 6.0),
			"phase": float(e_idx) * 1.3,
		})
		e_idx += 1

	# 9. Nameplate landmark
	alchemy_np = _create_nameplate("Meja Alkimia Posko", Color("#6EF2DC"), 12)
	north_gate_np = _create_nameplate("Mulut Gua Kala (Stage 4)", Color("#E9C8FF"), 13)


func _process(delta: float) -> void:
	_elapsed += delta
	if _cam_toast_timer > 0.0:
		_cam_toast_timer = maxf(0.0, _cam_toast_timer - delta)
		if _cam_toast_timer <= 0.0 and cam_hint_panel != null:
			cam_hint_panel.visible = false

	_sync_characters_3d(delta)
	_sync_patients_3d()
	_sync_seals_3d(delta)
	_sync_herbs_3d()
	_sync_enemies_3d(delta)
	_sync_dying_enemies(delta)
	_sync_projectiles_3d()
	_sync_gates_and_lights(delta)
	_sync_roof_occlusion(delta)
	_update_camera_3d(delta)
	_sync_nameplates_2d()
	if "dialogue" in GameManager.modal_sources:
		quest_arrow_3d.hide()
		wira_ring.hide()
		bahula_3d.ring.hide()
	if ratna_3d.has("ring") and ratna_3d["ring"] != null:
		(ratna_3d["ring"] as Node3D).visible = not ("dialogue" in GameManager.modal_sources)

	if _auto_shot_mode:
		_step_auto_shots()
	elif _auto_segel_mode:
		_step_auto_segel()
	elif _auto_profile_mode:
		_step_auto_profile(delta)
	elif _auto_combat_s3_mode:
		_step_auto_combat_s3(delta)
	elif _auto_proj_s3_mode:
		_step_auto_proj_s3(delta)
	elif _auto_border_s3_mode:
		_step_auto_border_s3()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom_mult = clampf(zoom_mult - 0.10, 0.68, 1.55)
			_update_hint_label(true)
			get_viewport().set_input_as_handled()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom_mult = clampf(zoom_mult + 0.10, 0.68, 1.55)
			_update_hint_label(true)
			get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo:
		var kc := (event as InputEventKey).keycode
		if kc == KEY_F1:
			set_camera_preset(1)
		elif kc == KEY_F2:
			set_camera_preset(2)
		elif kc == KEY_F3:
			set_camera_preset(3)
		elif kc == KEY_F4:
			toggle_perspective()
		elif kc == KEY_F7:
			toggle_wasd_mode()
		elif kc == KEY_F8:
			toggle_outline()
		elif kc == KEY_E and GameManager.active_character == GameManager.ActiveCharacter.TABIB:
			wira_inspect_timer = 0.62
			if hero_fx != null:
				hero_fx.trigger_wira_inspect(0.68)


func _sync_characters_3d(delta: float) -> void:
	var wira_active := (GameManager.active_character == GameManager.ActiveCharacter.TABIB)
	if hero_fx != null:
		hero_fx.sync(delta)
		wira_cur_anim = hero_fx.wira_cur_key
		bahula_cur_anim = hero_fx.bahula_cur_key

	# Ratna Manggali: putar klip NLA Sapa saat Wira/Bahula mendekat, sonst Diam!
	if ratna_3d.has("body"):
		var ran := ratna_3d.get("anim", null) as AnimationPlayer
		var rmap: Dictionary = ratna_3d.get("anim_map", {})
		var active_p := player_tabib if wira_active else player_bahula
		var near_ratna := is_instance_valid(ratna_2d) and active_p.global_position.distance_to(ratna_2d.global_position) < 185.0
		if near_ratna:
			var to_p := active_p.global_position - ratna_2d.global_position
			var rroot := ratna_3d["root"] as Node3D
			rroot.rotation.y = lerp_angle(rroot.rotation.y, atan2(to_p.x, to_p.y), minf(1.0, delta * 6.0))
		if ran != null:
			var target_r := "sapa" if near_ratna else "diam"
			if target_r != String(ratna_3d.get("cur_anim", "")) and rmap.has(target_r):
				ran.play(rmap[target_r], 0.20)
				ratna_3d["cur_anim"] = target_r
		var rring := ratna_3d["ring"] as MeshInstance3D
		if rring != null:
			var rs := 0.96 + 0.06 * sin(_elapsed * 3.0)
			rring.scale = Vector3(rs, 1.0, rs)

	# Panah Misi 3D di bawah tokoh aktif
	var active_2d := player_tabib if wira_active else player_bahula
	var target_2d := _pick_quest_target_2d(wira_active)
	if target_2d != Vector2.ZERO:
		var diff2 := target_2d - active_2d.global_position
		if diff2.length() > 95.0:
			quest_arrow_3d.visible = true
			var dir2 := diff2.normalized()
			quest_arrow_3d.position = Stage01ToonBuilder3D.map_to_3d(active_2d.global_position + dir2 * 48.0, 0.16)
			quest_arrow_3d.rotation.y = atan2(dir2.x, dir2.y)
		else:
			quest_arrow_3d.visible = false
	else:
		quest_arrow_3d.visible = false


func _pick_quest_target_2d(wira_active: bool) -> Vector2:
	if GameManager.north_gate_unlocked:
		return north_gate_2d.global_position
	if wira_active:
		var best_p := Vector2.ZERO
		var best_d := INF
		for d in patient_entries:
			if is_instance_valid(d["node_2d"]):
				var p2 := d["node_2d"] as Node2D
				if not bool(p2.get("is_cured")):
					var dd := player_tabib.global_position.distance_to(p2.global_position)
					if dd < best_d:
						best_d = dd
						best_p = p2.global_position
		return best_p
	# Bahula -> arahkan ke Batu Segel aktif terdekat!
	var best_s := Vector2.ZERO
	var best_sd := INF
	for s in seal_entries:
		if is_instance_valid(s["node_2d"]):
			var s2 := s["node_2d"] as Node2D
			if bool(s2.get("is_active")):
				var dd := player_bahula.global_position.distance_to(s2.global_position)
				if dd < best_sd:
					best_sd = dd
					best_s = s2.global_position
	return best_s


func _sync_patients_3d() -> void:
	for d in patient_entries:
		if not is_instance_valid(d["node_2d"]):
			continue
		var p2 := d["node_2d"] as Node2D
		var cured: bool = bool(p2.get("is_cured"))
		var ring := d["ring"] as MeshInstance3D
		var rmat := ring.material_override as StandardMaterial3D
		if cured:
			if not bool(d.get("was_cured_fx", false)):
				d["was_cured_fx"] = true
				if hero_fx != null:
					hero_fx.spawn_heal_halo_2d(p2.global_position)
			d["np_col"] = Color("#F0E8D4")
			if rmat != null:
				rmat.albedo_color = Color(0.45, 0.94, 0.62, 0.36)
		else:
			d["np_col"] = Color("#E97DFF")
			if rmat != null:
				rmat.albedo_color = Color(0.86, 0.34, 0.96, 0.56 + 0.24 * sin(_elapsed * 4.2 + float(d["phase"])))
		var van := d.get("anim", null) as AnimationPlayer
		var vmap: Dictionary = d.get("anim_map", {})
		var target_v := "sembuh" if cured else "sakit"
		if van != null and target_v != String(d.get("cur_anim", "")) and vmap.has(target_v):
			van.play(vmap[target_v], 0.20)
			d["cur_anim"] = target_v


func _sync_seals_3d(delta: float) -> void:
	for s in seal_entries:
		if not is_instance_valid(s["node_2d"]):
			continue
		var s2 := s["node_2d"] as Node2D
		var active_s: bool = bool(s2.get("is_active"))
		var cur_hp: int = int(s2.get("current_hp")) if "current_hp" in s2 else 30
		if cur_hp < int(s["prev_hp"]):
			s["hit_flash"] = 1.0
		s["prev_hp"] = cur_hp
		s["hit_flash"] = maxf(0.0, float(s["hit_flash"]) - delta * 4.5)

		var cmats: Array = s.get("core_mats", [])
		var rmat := s["ring_mat"] as StandardMaterial3D
		var shards := s["shards"] as Node3D
		var core := s["core"] as Node3D
		var core_by: float = float(s.get("core_base_y", 0.0))
		var lgt := s["light"] as OmniLight3D
		var sid: int = int(s["seal_id"])

		if active_s:
			if shards != null:
				shards.rotation.y += delta * 1.45
			if core != null:
				core.position.y = core_by + 0.09 * sin(_elapsed * 3.4 + float(sid))
			var flash: float = float(s["hit_flash"])
			var active_col := Color("#E080FF").lerp(Color.WHITE, flash)
			for cm in cmats:
				if cm is ShaderMaterial:
					(cm as ShaderMaterial).set_shader_parameter("lit_color", active_col)
			if rmat != null:
				rmat.albedo_color = Color(0.82, 0.34, 1.0, 0.64 + 0.26 * sin(_elapsed * 4.2 + float(sid)))
			if lgt != null:
				lgt.light_color = Color(0.82, 0.42, 1.0)
				lgt.light_energy = 1.15 + 0.20 * sin(_elapsed * 3.8 + float(sid))
			if seal_conduit_map.has(sid):
				var con_m := seal_conduit_map[sid]["mat"] as StandardMaterial3D
				con_m.albedo_color = Color(0.76, 0.34, 0.98, 0.40 + 0.16 * sin(_elapsed * 3.6 + float(sid)))
		else:
			if shards != null:
				shards.rotation.y += delta * 0.45
			if core != null:
				core.position.y = core_by
			for cm in cmats:
				if cm is ShaderMaterial:
					(cm as ShaderMaterial).set_shader_parameter("lit_color", Color("#FFE866"))
			if rmat != null:
				rmat.albedo_color = Color(0.38, 0.96, 0.56, 0.62)
			if lgt != null:
				lgt.light_color = Color(0.55, 0.96, 0.62)
				lgt.light_energy = 0.85
			if seal_conduit_map.has(sid):
				var con_m := seal_conduit_map[sid]["mat"] as StandardMaterial3D
				con_m.albedo_color = Color(0.45, 0.95, 0.62, 0.48)


func _sync_herbs_3d() -> void:
	for d in herb_entries:
		if not is_instance_valid(d["node_2d"]):
			continue
		var h2 := d["node_2d"] as Node2D
		var ready_h: bool = bool(h2.get("is_ready_to_harvest"))
		(d["bush"] as Node3D).scale = Vector3.ONE if ready_h else Vector3(0.45, 0.35, 0.45)
		(d["ready_ring"] as MeshInstance3D).visible = ready_h


func _sync_enemies_3d(delta: float) -> void:
	var kept: Array[Dictionary] = []
	for d in enemy_entries:
		if not is_instance_valid(d["node_2d"]):
			# Masuk animasi Tumbang -> Memudar!
			d["die_t"] = 0.0
			d["fade_alpha"] = 1.0
			d["hp_ratio"] = 0.0
			(d["alert_ring"] as MeshInstance3D).visible = false
			if d.get("cast_orb", null) != null:
				(d["cast_orb"] as Node3D).visible = false
			if d["beam_pivot"] != null:
				(d["beam_pivot"] as Node3D).visible = false
			var an := d["anim"] as AnimationPlayer
			var amap: Dictionary = d["anim_map"]
			if an != null and amap.has("tumbang"):
				an.play(amap["tumbang"], 0.10)
			dying_enemies.append(d)
			continue
		var e2 := d["node_2d"] as Node2D

		kept.append(d)
		var root := d["root"] as Node3D
		var body := d["body"] as Node3D
		var etype: String = String(d["type"])
		var pos3 := Stage01ToonBuilder3D.map_to_3d(e2.global_position, 0.0)
		var vel3 := (pos3 - (d["last_pos"] as Vector3)) / maxf(delta, 0.001)
		d["last_pos"] = pos3
		root.position = pos3

		var cur_hp: int = int(e2.get("current_hp")) if "current_hp" in e2 else int(d["max_hp"])
		if cur_hp < int(d["prev_hp"]):
			d["hit_flash"] = 1.0
		d["prev_hp"] = cur_hp
		d["hit_flash"] = maxf(0.0, float(d["hit_flash"]) - delta * 5.0)
		var ratio := clampf(float(cur_hp) / float(maxi(1, int(d["max_hp"]))), 0.0, 1.0)
		d["hp_ratio"] = ratio
		d["trail_ratio"] = move_toward(float(d["trail_ratio"]), ratio, delta * 0.55)
		var hf := float(d["hit_flash"])
		var is_stun := e2.has_method("is_hitstunned") and bool(e2.call("is_hitstunned"))
		if hf > 0.02:
			body.scale = Vector3(1.0 + hf * 0.12, 1.0 - hf * 0.10, 1.0 + hf * 0.12)
			body.rotation.x = -hf * 0.25
		else:
			body.scale = Vector3.ONE
			body.rotation.x = lerpf(body.rotation.x, -0.11 if is_stun else 0.0, minf(1.0, delta * 14.0))

		var st_i: int = int(e2.get("_state")) if "_state" in e2 else 0
		var spd := Vector2(vel3.x, vel3.z).length()

		if etype == "roh":
			# Roh Penjaga Lipyakara GLB (5 klip NLA: Diam, Jalan, Ancang, Terjang, Tumbang + telegraph kuning!)
			var cdir: Vector2 = e2.call("get_charge_dir") if e2.has_method("get_charge_dir") else Vector2.DOWN
			if st_i == 1 or st_i == 2:
				root.rotation.y = atan2(cdir.x, cdir.y)
			elif spd > 0.3:
				root.rotation.y = lerp_angle(root.rotation.y, atan2(vel3.x, vel3.z), minf(1.0, delta * 10.0))

			var ring := d["alert_ring"] as MeshInstance3D
			var beam := d["beam_pivot"] as Node3D
			var cmats: Array = d.get("core_mats", [])
			var target_roh := "diam"
			if st_i == 1:
				_roh_telegraphed = true
				target_roh = "ancang"
				ring.visible = true
				var rs := 0.92 + 0.18 * sin(_elapsed * 16.0)
				ring.scale = Vector3(rs, 1.0, rs)
				beam.visible = true
				for cm in cmats:
					if cm is ShaderMaterial:
						(cm as ShaderMaterial).set_shader_parameter("lit_color", Color("#FFF052"))
			elif st_i == 2:
				target_roh = "terjang"
				ring.visible = true
				beam.visible = false
				for cm in cmats:
					if cm is ShaderMaterial:
						(cm as ShaderMaterial).set_shader_parameter("lit_color", Color("#FFE030"))
			else:
				target_roh = "jalan" if spd > 0.3 else "diam"
				ring.visible = false
				beam.visible = false
				for cm in cmats:
					if cm is ShaderMaterial:
						(cm as ShaderMaterial).set_shader_parameter("lit_color", Color("#D68EFF"))
			var an_r := d["anim"] as AnimationPlayer
			var amap_r: Dictionary = d["anim_map"]
			if an_r != null and target_roh != String(d["cur_anim"]) and amap_r.has(target_roh):
				an_r.play(amap_r[target_roh], 0.14)
				d["cur_anim"] = target_roh
		else:
			# Murid Teluh Awal / Girah (GLB 5 klip NLA: Diam, Jalan, Rapal, Lontar, Tumbang + Bola Rapal 3D!)
			if st_i == 1 and "_aim_dir" in e2:
				var adir: Vector2 = e2.get("_aim_dir")
				if adir.length_squared() > 0.01:
					root.rotation.y = lerp_angle(root.rotation.y, atan2(adir.x, adir.y), minf(1.0, delta * 14.0))
			elif spd > 0.25:
				root.rotation.y = lerp_angle(root.rotation.y, atan2(vel3.x, vel3.z), minf(1.0, delta * 10.0))
			elif is_instance_valid(player_bahula):
				var to_b := player_bahula.global_position - e2.global_position
				if to_b.length() < 460.0:
					root.rotation.y = lerp_angle(root.rotation.y, atan2(to_b.x, to_b.y), minf(1.0, delta * 8.0))

			var prev_st: int = int(d["prev_state"])
			if prev_st == 1 and st_i == 0 and not is_stun:
				d["cast_burst_timer"] = 0.42
			d["prev_state"] = st_i
			if float(d["cast_burst_timer"]) > 0.0:
				d["cast_burst_timer"] = maxf(0.0, float(d["cast_burst_timer"]) - delta)

			var ar_m := d["alert_ring"] as MeshInstance3D
			ar_m.visible = (st_i == 1)
			if st_i == 1:
				var ars := 0.90 + 0.16 * sin(_elapsed * 16.0)
				ar_m.scale = Vector3(ars, 1.0, ars)
			var corb := d.get("cast_orb", null) as Node3D
			if corb != null:
				corb.visible = (st_i == 1)
				if st_i == 1:
					var c_rem: float = float(e2.get("_cast_timer")) if "_cast_timer" in e2 else 0.0
					var c_tot: float = maxf(0.01, float(e2.get("cast_windup")) if "cast_windup" in e2 else 0.45)
					var prog := clampf(1.0 - (c_rem / c_tot), 0.0, 1.0)
					var cs := lerpf(0.45, 1.38, prog) + 0.08 * sin(_elapsed * 24.0)
					corb.scale = Vector3(cs, cs, cs)
			var an := d["anim"] as AnimationPlayer
			var amap: Dictionary = d["anim_map"]
			if an != null:
				var target_m := "lontar" if float(d["cast_burst_timer"]) > 0.0 else ("rapal" if st_i == 1 else ("jalan" if spd > 0.3 else "diam"))
				if target_m != String(d["cur_anim"]) and amap.has(target_m):
					an.play(amap[target_m], 0.12)
					d["cur_anim"] = target_m

	enemy_entries = kept


func _sync_dying_enemies(delta: float) -> void:
	var still_dying: Array[Dictionary] = []
	for d in dying_enemies:
		var t: float = float(d["die_t"]) + delta
		d["die_t"] = t
		d["trail_ratio"] = move_toward(float(d["trail_ratio"]), 0.0, delta * 0.9)
		var body := d["body"] as Node3D
		var root := d["root"] as Node3D
		var fall_p := clampf(t / 0.48, 0.0, 1.0)
		var ease_f := 1.0 - pow(1.0 - fall_p, 2.2)
		body.rotation.z = PI * 0.48 * ease_f
		body.position.y = lerpf(0.0, 0.14, ease_f)

		var alpha_rem := 1.0
		if t > 1.15:
			alpha_rem = clampf(1.0 - (t - 1.15) / 0.85, 0.0, 1.0)
			builder.set_materials_dissolve(d["mats"], alpha_rem)
			var sh_d := d["shadow_disc"] as MeshInstance3D
			if sh_d != null and sh_d.material_override is StandardMaterial3D:
				(sh_d.material_override as StandardMaterial3D).albedo_color.a = 0.36 * alpha_rem
		d["fade_alpha"] = alpha_rem

		if t >= 2.05:
			if is_instance_valid(root):
				root.queue_free()
			_free_nameplate(d["np"])
			_free_hp_bar_2d(d["hp_bar_2d"])
		else:
			still_dying.append(d)
	dying_enemies = still_dying


func _sync_projectiles_3d() -> void:
	# Deteksi SEMUA proyektil musuh lewat grup "enemy_projectiles" (baik anak Enemies maupun sim_2d!)
	var seen: Dictionary = {}
	for n in get_tree().get_nodes_in_group("enemy_projectiles"):
		if not (n is Area2D):
			continue
		var ch := n as Area2D
		ch.visible = false
		var iid := ch.get_instance_id()
		seen[iid] = true
		if not projectile_map.has(iid):
			var p3 := builder.build_teluh_projectile_3d()
			world_3d.add_child(p3)
			projectile_map[iid] = {"node_2d": ch, "root_3d": p3}
		var p3d := projectile_map[iid]["root_3d"] as Node3D
		p3d.position = Stage01ToonBuilder3D.map_to_3d(ch.global_position, 0.0)
		if ch.has_method("get_flight_dir"):
			var fdir: Vector2 = ch.call("get_flight_dir")
			if fdir.length_squared() > 0.001:
				p3d.rotation.y = atan2(fdir.x, fdir.y)
		var rmesh := p3d.get_node_or_null("RingMesh") as Node3D
		if rmesh != null:
			rmesh.rotation.y += 0.18
			rmesh.rotation.z += 0.12
	for iid in projectile_map.keys():
		if not seen.has(iid) or not is_instance_valid(projectile_map[iid]["node_2d"]):
			var p3d := projectile_map[iid]["root_3d"] as Node3D
			if is_instance_valid(p3d):
				p3d.queue_free()
			projectile_map.erase(iid)


func _sync_gates_and_lights(delta: float) -> void:
	if pedepokan_gate_3d.has("mist"):
		var m := pedepokan_gate_3d["mist"] as MeshInstance3D
		if m.visible:
			(pedepokan_gate_3d["mist_mat"] as StandardMaterial3D).albedo_color.a = 0.32 + 0.14 * sin(_elapsed * 3.1)

	if cave_mouth_3d.has("seal_mesh"):
		var unlocked := GameManager.north_gate_unlocked
		(cave_mouth_3d["seal_mesh"] as MeshInstance3D).visible = not unlocked
		(cave_mouth_3d["open_glow"] as MeshInstance3D).visible = unlocked
		if not unlocked:
			(cave_mouth_3d["seal_mat"] as StandardMaterial3D).albedo_color.a = 0.38 + 0.16 * sin(_elapsed * 3.4)
		var ig := cave_mouth_3d["inner_glow"] as Node3D
		if ig != null:
			var sc := 1.0 + 0.08 * sin(_elapsed * 4.5)
			ig.scale = Vector3(1.4 * sc, 0.95 * sc, 0.32)

	if alchemy_3d.has("ring"):
		var ar := alchemy_3d["ring"] as MeshInstance3D
		var asc := 0.96 + 0.06 * sin(_elapsed * 2.8)
		ar.scale = Vector3(asc, 1.0, asc)


func _sync_roof_occlusion(delta: float) -> void:
	var active_2d := player_tabib if GameManager.active_character == GameManager.ActiveCharacter.TABIB else player_bahula
	var ap := Stage01ToonBuilder3D.map_to_3d(active_2d.global_position, 0.0)
	for h in house_entries:
		var roof := h.get("roof", null) as Node3D
		if roof == null or not is_instance_valid(roof):
			continue
		var hp: Vector3 = h["pos"]
		var sz: Vector2 = h["size"]
		var behind: bool = (ap.z < hp.z + sz.y * 0.25 and ap.z > hp.z - sz.y * 1.45 and absf(ap.x - hp.x) < sz.x * 0.85)
		var target_s := 0.08 if behind else 1.0
		roof.scale.y = lerpf(roof.scale.y, target_s, minf(1.0, delta * 10.0))
		roof.visible = (roof.scale.y > 0.12)


func _update_camera_3d(delta: float) -> void:
	if cam_3d == null or proxy_cam_2d == null:
		return
	var target_2d := proxy_cam_2d.global_position
	var look_at_pt := Stage01ToonBuilder3D.map_to_3d(target_2d, 0.85)
	var pcfg: Dictionary = PRESETS[active_preset]
	if use_perspective:
		cam_3d.projection = Camera3D.PROJECTION_PERSPECTIVE
		cam_3d.fov = DEFAULT_FOV
	else:
		cam_3d.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam_3d.size = float(pcfg["ortho"]) * zoom_mult
	var dist := float(pcfg["dist"]) * zoom_mult
	var shake: Vector3 = hero_fx.get_camera_shake_offset() if hero_fx != null else Vector3.ZERO
	var desired := look_at_pt + cam_dir * dist + shake
	cam_3d.position = desired if delta >= 0.99 else cam_3d.position.lerp(desired, minf(1.0, delta * 12.0))
	cam_3d.look_at(look_at_pt + shake * 0.35, Vector3.UP)


# ===================== NAMEPLATE WARNA TANPA KOTAK & BILAH HP 2D =====================

func _init_nameplate_layer() -> void:
	_name_font = SystemFont.new()
	_name_font.font_names = PackedStringArray(["Segoe UI Semibold", "Segoe UI", "Noto Sans", "Arial"])
	nameplate_layer = CanvasLayer.new()
	nameplate_layer.name = "NameplateLayer3D"
	nameplate_layer.layer = 6
	add_child(nameplate_layer)


func _create_nameplate(text_str: String, color: Color, font_size: int = 12) -> Dictionary:
	var lbl := Label.new()
	lbl.text = text_str
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.add_theme_font_override("font", _name_font)
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_color_override("font_outline_color", Color("#171015"))
	lbl.add_theme_constant_override("outline_size", 5)
	lbl.visible = false
	nameplate_layer.add_child(lbl)
	return {"label": lbl}


func _free_nameplate(np: Dictionary) -> void:
	if np.has("label") and is_instance_valid(np["label"]):
		(np["label"] as Node).queue_free()


func _create_enemy_hp_bar_2d(w: float = 48.0, h: float = 6.0) -> Dictionary:
	var bg := ColorRect.new()
	bg.size = Vector2(w, h)
	bg.color = Color("#181016")
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.visible = false
	var trail := ColorRect.new()
	trail.position = Vector2(1.0, 1.0)
	trail.size = Vector2(w - 2.0, h - 2.0)
	trail.color = Color("#F5C451")
	trail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.add_child(trail)
	var fill := ColorRect.new()
	fill.position = Vector2(1.0, 1.0)
	fill.size = Vector2(w - 2.0, h - 2.0)
	fill.color = Color("#E83C34")
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.add_child(fill)
	nameplate_layer.add_child(bg)
	return {"bg": bg, "trail": trail, "fill": fill, "w": w, "h": h}


func _free_hp_bar_2d(hp2d: Dictionary) -> void:
	if hp2d.has("bg") and is_instance_valid(hp2d["bg"]):
		(hp2d["bg"] as Node).queue_free()


func _place_hp_bar_2d(hp2d: Dictionary, world_pos: Vector3, hp_ratio: float, trail_ratio: float, hit_flash: float, alpha: float, max_dist_m: float, base_col: Color = Color("#E83C34")) -> void:
	var bg := hp2d["bg"] as ColorRect
	if cam_3d == null or not is_instance_valid(bg) or cam_3d.is_position_behind(world_pos):
		if is_instance_valid(bg):
			bg.visible = false
		return
	var active_2d := player_tabib if GameManager.active_character == GameManager.ActiveCharacter.TABIB else player_bahula
	var ap3 := Stage01ToonBuilder3D.map_to_3d(active_2d.global_position, 0.0)
	if max_dist_m > 0.0 and Vector2(world_pos.x - ap3.x, world_pos.z - ap3.z).length() > max_dist_m:
		bg.visible = false
		return
	var scr := cam_3d.unproject_position(world_pos)
	var vp := get_viewport().get_visible_rect().size
	if scr.x < 36.0 or scr.x > vp.x - 36.0 or scr.y < 84.0 or scr.y > vp.y - 68.0:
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
	fill.color = base_col.lerp(Color(1.0, 0.96, 0.88), clampf(hit_flash, 0.0, 1.0))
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
	var rect := Rect2(Vector2(round(scr.x - sz.x * 0.5), round(scr.y - sz.y)), sz)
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
	_place_nameplate(ratna_np, (ratna_3d["root"] as Node3D).position + Vector3(0.0, 2.20, 0.0), "Ratna Manggali", Color("#FFE078"), 1.0, 24.0, placed)

	for d in patient_entries:
		if is_instance_valid(d["node_2d"]):
			_place_nameplate(d["np"], (d["root"] as Node3D).position + Vector3(0.0, 2.24, 0.0), String(d["name"]), d["np_col"], 1.0, 26.0, placed)

	for s in seal_entries:
		if is_instance_valid(s["node_2d"]):
			var s2 := s["node_2d"] as Node2D
			var active_s: bool = bool(s2.get("is_active"))
			var spos := (s["root"] as Node3D).position
			var cur_hp: int = int(s2.get("current_hp")) if "current_hp" in s2 else 30
			var max_hp_s: int = int(s2.get("max_hp")) if "max_hp" in s2 else 30
			if active_s and cur_hp < max_hp_s:
				_place_hp_bar_2d(s["hp_bar_2d"], spos + Vector3(0.0, 2.75, 0.0), float(cur_hp) / float(maxi(1, max_hp_s)), float(cur_hp) / float(maxi(1, max_hp_s)), float(s["hit_flash"]), 1.0, 24.0, Color("#C468FF"))
			else:
				(s["hp_bar_2d"]["bg"] as ColorRect).visible = false
			var scol := Color("#DC8EFF") if active_s else Color("#7BFF9E")
			_place_nameplate(s["np"], spos + Vector3(0.0, 3.05, 0.0), String(s["name"]), scol, 1.0, 26.0, placed)

	for d in enemy_entries:
		if is_instance_valid(d["node_2d"]):
			var e2 := d["node_2d"] as Node2D
			var etype: String = String(d["type"])
			var st_i: int = int(e2.get("_state")) if "_state" in e2 else 0
			var hp_y := 2.65 if etype == "roh" else 2.15
			var col := Color("#FFE852") if (etype == "roh" and (st_i == 1 or st_i == 2)) else Color("#FF6363")
			var rpos := (d["root"] as Node3D).position
			_place_hp_bar_2d(d["hp_bar_2d"], rpos + Vector3(0.0, hp_y, 0.0), float(d["hp_ratio"]), float(d["trail_ratio"]), float(d["hit_flash"]), 1.0, 24.0)
			_place_nameplate(d["np"], rpos + Vector3(0.0, hp_y + 0.34, 0.0), String(d["disp_name"]), col, 1.0, 24.0, placed)

	for d in dying_enemies:
		var rpos := (d["root"] as Node3D).position
		var a := float(d.get("fade_alpha", 1.0))
		_place_hp_bar_2d(d["hp_bar_2d"], rpos + Vector3(0.0, 1.25, 0.0), 0.0, float(d["trail_ratio"]), 0.0, a * 0.8, 22.0)
		_place_nameplate(d["np"], rpos + Vector3(0.0, 1.56, 0.0), String(d["disp_name"]), Color("#FF6363"), a * 0.85, 22.0, placed)

	_place_nameplate(alchemy_np, Stage01ToonBuilder3D.map_to_3d(alchemy_station_2d.global_position, 1.78), "Meja Alkimia Posko", Color("#6EF2DC"), 0.96, 18.0, placed)

	var ng_col := Color("#8CFFAE") if GameManager.north_gate_unlocked else Color("#E9C8FF")
	var ng_txt := "Mulut Gua Altar Durga (TERBUKA)" if GameManager.north_gate_unlocked else "Mulut Gua Kala (Stage 4)"
	_place_nameplate(north_gate_np, Stage01ToonBuilder3D.map_to_3d(north_gate_2d.global_position, 5.25), ng_txt, ng_col, 0.98, 26.0, placed)

	for d in herb_entries:
		if is_instance_valid(d["node_2d"]):
			var ready_h: bool = bool((d["node_2d"] as Node2D).get("is_ready_to_harvest"))
			var col := Color("#E678FF") if bool(d["is_toxic"]) else Color("#C9F7A8")
			_place_nameplate(d["np"], (d["root"] as Node3D).position + Vector3(0.0, 1.25, 0.0), String(d["name"]), col, 0.96 if ready_h else 0.42, 14.0, placed)

	for s in signpost_entries:
		_place_nameplate(s["np"], s["pos_3d"], String(s["text"]), Color("#F2DEC0"), 0.92, 12.0, placed)


# ===================== KONTROL KAMERA PUBLIK =====================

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


func _on_all_objectives_cleared_3d() -> void:
	if pedepokan_gate_3d.has("mist"):
		(pedepokan_gate_3d["mist"] as MeshInstance3D).visible = false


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
		cam_hint_panel.visible = show_toast
		_cam_toast_timer = 2.2 if show_toast else 0.0


# ===================== HELPER GEOMETRI =====================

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
		var wob := 1.0 + 0.07 * sin(a * 3.0 + seed_phase) + 0.04 * cos(a * 5.0 - seed_phase)
		pts.append(center + Vector2(cos(a) * rx * wob, sin(a) * ry * wob))
	return pts


func _build_grass_tuft_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(4):
		var ang := float(i) * (TAU / 4.0) + 0.35
		var c := cos(ang)
		var s := sin(ang)
		var w := 0.14
		var h := 0.40 if i % 2 == 0 else 0.32
		var lean := 0.10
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


func _build_signpost_3d(pos_3d: Vector3) -> Node3D:
	var root := Node3D.new()
	root.position = pos_3d
	builder._add_cyl(root, Vector3(0.0, 0.62, 0.0), 0.06, 0.075, 1.24, builder.get_mat("kayu"), 8)
	builder._add_box(root, Vector3(0.0, 1.05, 0.02), Vector3(1.10, 0.44, 0.10), builder.get_mat("kayu_cerah"))
	return root


func _find_anim_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for c in node.get_children():
		var f := _find_anim_player(c)
		if f != null:
			return f
	return null


func _near_any_poly(pt: Vector2, polys: Array) -> bool:
	for poly in polys:
		if Geometry2D.is_point_in_polygon(pt, poly):
			return true
	return false


func _near_any_rect(pt: Vector2, rects: Array, pad: float) -> bool:
	for r in rects:
		if (r as Rect2).grow(pad).has_point(pt):
			return true
	return false


func _near_any_pt(pt: Vector2, pts: Array[Vector2], rad: float) -> bool:
	var r2 := rad * rad
	for p in pts:
		if pt.distance_squared_to(p) < r2:
			return true
	return false


func _blocks_se_sightline(pt: Vector2, targets: Array[Vector2]) -> bool:
	for t in targets:
		var d := pt - t
		if d.x > 0.0 and d.y > 0.0 and d.length() < 260.0 and absf(d.x - d.y) < 110.0:
			return true
	return false


# ===================== UJI OTOMATIS STAGE 3 3D =====================

func _dismiss_intro_modal() -> void:
	if sim_2d != null and "dialogue" in sim_2d and sim_2d.dialogue != null and sim_2d.dialogue.has_method("finish_lines"):
		sim_2d.dialogue.finish_lines()
	var hud := sim_2d.get_node_or_null("GameHUD")
	if hud != null and hud.has_method("close_ratna_dialog"):
		hud.call("close_ratna_dialog")


func _save_shot(abs_path: String) -> void:
	var img := get_viewport().get_texture().get_image()
	if img != null:
		img.save_png(abs_path)
		print("SAVED_STAGE3_3D: ", abs_path)


func _step_auto_shots() -> void:
	_auto_frame += 1
	var base := ProjectSettings.globalize_path("res://docs/studi_blender_jalur1/uji_stage3_3d")
	if _auto_frame == 4:
		_dismiss_intro_modal()
	elif _auto_frame == 12:
		# 1. Babak 1: Inti Desa Girah + Pendapa Ratna Manggali + Meja Alkimia Posko
		player_tabib.global_position = Vector2(1540, 3380)
		player_bahula.global_position = Vector2(1465, 3405)
		proxy_cam_2d.global_position = Vector2(1560, 3360)
	elif _auto_frame == 20:
		_save_shot(base.path_join("01_inti_desa_ratna_alkimia.png"))
		# 2. Babak 2: Gerbang Tembok Batu Pedepokan + Sayap Barat (Batu Segel 1 + Murid Teluh GLB!)
		GameManager.active_character = GameManager.ActiveCharacter.BAHULA
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.BAHULA)
		player_bahula.global_position = Vector2(960, 1620)
		proxy_cam_2d._active_target = player_bahula
		proxy_cam_2d.global_position = Vector2(820, 1580)
	elif _auto_frame == 30:
		_save_shot(base.path_join("02_pelataran_barat_segel1_murid.png"))
		# 3. Babak 2: Sayap Timur (Batu Segel 3 + Murid Teluh Timur + Bunga Kenanga!)
		player_bahula.global_position = Vector2(2260, 1610)
		proxy_cam_2d.global_position = Vector2(2400, 1580)
	elif _auto_frame == 40:
		_save_shot(base.path_join("03_pelataran_timur_segel3.png"))
		# 4. Babak 3: Ngarai Tebing Batu + Batu Segel 2 + Roh Penjaga Lipyakara (picu telegraph kuning!)
		player_bahula.global_position = Vector2(1600, 1340)
		proxy_cam_2d.global_position = Vector2(1600, 1080)
	elif _auto_frame == 54:
		_save_shot(base.path_join("04_ngarai_segel2_roh_telegraph.png"))
		# 5. Babak 3: MULUT GUA KALA GANDAMAYU — bingkai penuh kepala Kala, bara dalam gua & 3 saluran segel!
		active_preset = 1
		zoom_mult = 1.10
		player_bahula.global_position = Vector2(1600, 440)
		proxy_cam_2d.global_position = Vector2(1600, 275)
	elif _auto_frame == 64:
		_save_shot(base.path_join("05_mulut_gua_kala_gandamayu.png"))
		# 6. Zoom-out 3 Babak di Gerbang Tembok Batu Pedepokan + Minimap (Desa -> Pedepokan -> Ngarai Gua!)
		active_preset = 1
		zoom_mult = 1.38
		GameManager.active_character = GameManager.ActiveCharacter.TABIB
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.TABIB)
		player_tabib.global_position = Vector2(1600, 2600)
		player_bahula.global_position = Vector2(1520, 2625)
		proxy_cam_2d._active_target = player_tabib
		proxy_cam_2d.global_position = Vector2(1600, 2460)
	elif _auto_frame == 74:
		_save_shot(base.path_join("06_zoomout_tembok_pedepokan_minimap.png"))
		# 7. Tangkap bukti Tumbang GLB Roh Penjaga Lipyakara!
		active_preset = 3
		zoom_mult = 1.0
		GameManager.active_character = GameManager.ActiveCharacter.BAHULA
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.BAHULA)
		for d in enemy_entries:
			if d["type"] == "roh" and is_instance_valid(d["node_2d"]):
				var r := d["node_2d"] as Node2D
				player_bahula.global_position = r.global_position + Vector2(-46.0, 22.0)
				proxy_cam_2d._active_target = player_bahula
				proxy_cam_2d.global_position = r.global_position
				r.call("take_damage", 999, Vector2.RIGHT)
				break
	elif _auto_frame == 112:
		_save_shot(base.path_join("07_roh_lipyakara_tumbang_glb.png"))
		print("STAGE3_3D_SHOTS_DONE | patients=%d seals=%d herbs=%d enemies=%d dying=%d" % [
			patient_entries.size(), seal_entries.size(), herb_entries.size(), enemy_entries.size(), dying_enemies.size()
		])
		get_tree().quit(0)


func _step_auto_segel() -> void:
	_auto_frame += 1
	if _auto_frame == 4:
		_dismiss_intro_modal()
		_segel_rates.append(int(round(GameManager.get_seal_plague_factor() * 100.0)))
		GameManager.active_character = GameManager.ActiveCharacter.BAHULA
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.BAHULA)
		proxy_cam_2d._active_target = player_bahula
	elif _auto_frame == 10:
		# Nonaktifkan 3/3 Batu Segel satu per satu dan catat penurunan laju wabah (100 -> 75 -> 50 -> 30%)
		for s in seal_entries:
			var sn := s["node_2d"] as Node2D
			if is_instance_valid(sn) and sn.has_method("interact"):
				sn.call("interact", player_bahula)
				_segel_rates.append(int(round(GameManager.get_seal_plague_factor() * 100.0)))
	elif _auto_frame == 16:
		# Dekatkan Bahula ke Roh Penjaga Lipyakara -> picu telegraph kuning lalu kalahkan!
		for d in enemy_entries:
			if d["type"] == "roh" and is_instance_valid(d["node_2d"]):
				var r := d["node_2d"] as Node2D
				player_bahula.global_position = r.global_position + Vector2(0.0, 180.0)
				proxy_cam_2d.global_position = r.global_position
				break
	elif _auto_frame == 28:
		for d in enemy_entries:
			if d["type"] == "roh" and is_instance_valid(d["node_2d"]):
				(d["node_2d"] as Node2D).call("take_damage", 999, Vector2.UP)
				break
		for d in enemy_entries:
			if d["type"] == "murid" and is_instance_valid(d["node_2d"]):
				(d["node_2d"] as Node2D).call("take_damage", 999, Vector2.RIGHT)
				break
	elif _auto_frame == 36:
		# Sembuhkan seluruh 6 pasien via simulasi agar Mulut Gua Kala terbuka!
		for _k in range(6):
			sim_2d.call("_on_simulate_next_patient")
	elif _auto_frame == 44:
		var ok: bool = (
			GameManager.deactivated_seals == 3
			and _segel_rates == [100, 75, 50, 30]
			and _roh_telegraphed
			and GameManager.north_gate_unlocked
		)
		print("UJI_STAGE3_SEGEL_%s | rates=%s | roh_telegraph=%s | gate_open=%s | dying=%d" % [
			"LOLOS" if ok else "GAGAL",
			str(_segel_rates),
			str(_roh_telegraphed),
			str(GameManager.north_gate_unlocked),
			dying_enemies.size(),
		])
		get_tree().quit(0 if ok else 1)


func _step_auto_profile(delta: float) -> void:
	_auto_frame += 1
	if _auto_frame == 4:
		_dismiss_intro_modal()
		GameManager.active_character = GameManager.ActiveCharacter.BAHULA
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.BAHULA)
		player_bahula.global_position = Vector2(1600, 940)
		proxy_cam_2d._active_target = player_bahula
		proxy_cam_2d.global_position = Vector2(1600, 820)
	if _auto_frame > 18:
		_prof_elapsed += delta
		_prof_samples.append(delta * 1000.0)
	if _prof_elapsed >= 2.6:
		_prof_samples.sort()
		var n := _prof_samples.size()
		var med := _prof_samples[n / 2] if n > 0 else 0.0
		var p95 := _prof_samples[mini(n - 1, int(float(n) * 0.95))] if n > 0 else 0.0
		print("PROFIL_STAGE3_3D_RTX3050 | samples=%d | med=%.2fms (%d FPS) | p95=%.2fms | fps_engine=%d" % [
			n, med, int(round(1000.0 / maxf(med, 0.1))), p95, int(Engine.get_frames_per_second())
		])
		get_tree().quit(0)


func _step_auto_combat_s3(delta: float) -> void:
	_auto_frame += 1
	var out_dir := ProjectSettings.globalize_path("res://docs/studi_blender_jalur1/uji_tempur_stage3")
	var st_phase: int = int(get_meta(&"s3_phase", 0))
	var st_t: float = float(get_meta(&"s3_timer", 0.0)) + delta
	set_meta(&"s3_timer", st_t)

	if st_phase == 0 and st_t >= 0.08:
		_dismiss_intro_modal()
		active_preset = 3
		zoom_mult = 0.95
		player_tabib.global_position = Vector2(1580, 3560)
		proxy_cam_2d._active_target = player_tabib
		proxy_cam_2d.global_position = player_tabib.global_position
		Input.action_press("move_right")
		set_meta(&"s3_phase", 1)
		set_meta(&"s3_timer", 0.0)
	elif st_phase == 1 and st_t >= 0.25:
		var st1: Dictionary = hero_fx.get_debug_state()
		set_meta(&"qg1_wira_key", String(st1.get("wira_key", "")))
		set_meta(&"qg1_wira_spd", float(st1.get("wira_speed", 0.0)))
		set_meta(&"qg1_wira_yaw", float(st1.get("wira_yaw", 0.0)))
		_save_shot(out_dir.path_join("01_wira_jalan_stage3.png"))
		Input.action_press("sprint")
		set_meta(&"s3_phase", 2)
		set_meta(&"s3_timer", 0.0)
	elif st_phase == 2 and st_t >= 0.18:
		set_meta(&"qg1_wira_sprint", String(hero_fx.get_debug_state().get("wira_key", "")))
		Input.action_release("sprint")
		Input.action_release("move_right")
		GameManager.active_character = GameManager.ActiveCharacter.BAHULA
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.BAHULA)
		proxy_cam_2d._active_target = player_bahula
		player_bahula.global_position = Vector2(1600, 1840)
		proxy_cam_2d.global_position = player_bahula.global_position
		Input.action_press("move_up")
		set_meta(&"s3_phase", 3)
		set_meta(&"s3_timer", 0.0)
	elif st_phase == 3 and st_t >= 0.20:
		set_meta(&"qg2_bahula_walk", String(hero_fx.get_debug_state().get("bahula_key", "")))
		Input.action_press("sprint")
		set_meta(&"s3_phase", 4)
		set_meta(&"s3_timer", 0.0)
	elif st_phase == 4 and st_t >= 0.16:
		set_meta(&"qg2_bahula_sprint", String(hero_fx.get_debug_state().get("bahula_key", "")))
		Input.action_release("sprint")
		Input.action_release("move_up")
		player_bahula.facing_dir = Vector2(0.85, 0.52).normalized()
		player_bahula.set("_attack_cd_timer", 0.0)
		player_bahula.set("combo_step", 0)
		player_bahula.call("_perform_attack", 0)
		set_meta(&"qg3_hit1", String(hero_fx.get_debug_state().get("bahula_key", "")))
		set_meta(&"s3_phase", 5)
		set_meta(&"s3_timer", 0.0)
	elif st_phase == 5 and st_t >= 0.06:
		_save_shot(out_dir.path_join("02_bahula_tebaskiri_diam.png"))
		set_meta(&"s3_phase", 6)
		set_meta(&"s3_timer", 0.0)
	elif st_phase == 6 and st_t >= 0.28:
		player_bahula.call("_perform_attack", 0)
		set_meta(&"qg3_hit2", String(hero_fx.get_debug_state().get("bahula_key", "")))
		set_meta(&"s3_phase", 7)
		set_meta(&"s3_timer", 0.0)
	elif st_phase == 7 and st_t >= 0.06:
		_save_shot(out_dir.path_join("03_bahula_tebaskanan_diam.png"))
		set_meta(&"s3_phase", 8)
		set_meta(&"s3_timer", 0.0)
	elif st_phase == 8 and st_t >= 0.28:
		player_bahula.call("_perform_attack", 0)
		set_meta(&"qg3_hit3", String(hero_fx.get_debug_state().get("bahula_key", "")))
		set_meta(&"s3_phase", 9)
		set_meta(&"s3_timer", 0.0)
	elif st_phase == 9 and st_t >= 0.07:
		_save_shot(out_dir.path_join("04_bahula_tusuk_diam.png"))
		set_meta(&"s3_phase", 10)
		set_meta(&"s3_timer", 0.0)
	elif st_phase == 10 and st_t >= 0.40:
		Input.action_press("move_right")
		player_bahula.call("_perform_attack", 1)
		set_meta(&"qg3_hit4_loop", String(hero_fx.get_debug_state().get("bahula_key", "")))
		set_meta(&"qg3_hit4_step", int(hero_fx.get_debug_state().get("combo_step", 0)))
		set_meta(&"s3_phase", 11)
		set_meta(&"s3_timer", 0.0)
	elif st_phase == 11 and st_t >= 0.06:
		_save_shot(out_dir.path_join("05_bahula_tebaskiri_gerak.png"))
		Input.action_release("move_right")
		# QG-4A: Duel waktu-nyata 100% HP melawan Murid Teluh Barat (45 HP) dengan jeda cooldown asli!
		GameManager.bahula_hp = 100
		player_bahula.set("combo_step", 0)
		player_bahula.set("_attack_cd_timer", 0.0)
		for d in enemy_entries:
			if d["type"] == "murid" and is_instance_valid(d["node_2d"]):
				var m2 := d["node_2d"] as Node2D
				set_meta(&"qg4_murid_ref", m2)
				player_bahula.global_position = m2.global_position + Vector2(-62.0, 0.0)
				player_bahula.facing_dir = Vector2.RIGHT
				proxy_cam_2d.global_position = m2.global_position
				break
		set_meta(&"s3_phase", 12)
		set_meta(&"s3_timer", 0.0)
	elif st_phase == 12:
		var m_ref: Variant = get_meta(&"qg4_murid_ref", null)
		if is_instance_valid(m_ref):
			var m2 := m_ref as Node2D
			if player_bahula.global_position.distance_to(m2.global_position) > 74.0:
				player_bahula.global_position = m2.global_position + (player_bahula.global_position - m2.global_position).normalized() * 64.0
			player_bahula.facing_dir = (m2.global_position - player_bahula.global_position).normalized()
			proxy_cam_2d.global_position = m2.global_position.lerp(player_bahula.global_position, 0.5)
			if float(player_bahula.get("_attack_cd_timer")) <= 0.0:
				player_bahula.call("_perform_attack", 0)
		if (not is_instance_valid(m_ref)) or st_t >= 2.2:
			set_meta(&"qg4_murid_dead", not is_instance_valid(m_ref))
			set_meta(&"qg4_hp_after_murid", GameManager.bahula_hp)
			# QG-4B: Duel waktu-nyata 100% HP melawan Roh Penjaga Lipyakara (85 HP, musuh berat)!
			player_bahula.set("combo_step", 0)
			player_bahula.set("_attack_cd_timer", 0.0)
			for d in enemy_entries:
				if d["type"] == "roh" and is_instance_valid(d["node_2d"]):
					var r2 := d["node_2d"] as Node2D
					set_meta(&"qg4_roh_ref", r2)
					player_bahula.global_position = r2.global_position + Vector2(-64.0, 12.0)
					player_bahula.facing_dir = (r2.global_position - player_bahula.global_position).normalized()
					proxy_cam_2d.global_position = r2.global_position
					break
			set_meta(&"s3_roh_shot", false)
			set_meta(&"s3_phase", 13)
			set_meta(&"s3_timer", 0.0)
	elif st_phase == 13:
		var r_ref: Variant = get_meta(&"qg4_roh_ref", null)
		if is_instance_valid(r_ref):
			var r2 := r_ref as Node2D
			if player_bahula.global_position.distance_to(r2.global_position) > 76.0:
				player_bahula.global_position = r2.global_position + (player_bahula.global_position - r2.global_position).normalized() * 64.0
			player_bahula.facing_dir = (r2.global_position - player_bahula.global_position).normalized()
			proxy_cam_2d.global_position = r2.global_position.lerp(player_bahula.global_position, 0.5)
			if float(player_bahula.get("_attack_cd_timer")) <= 0.0:
				player_bahula.call("_perform_attack", 0)
			if not bool(get_meta(&"s3_roh_shot", false)) and st_t >= 0.72:
				set_meta(&"s3_roh_shot", true)
				_save_shot(out_dir.path_join("06_duel_roh_100hp_stage3.png"))
		if (not is_instance_valid(r_ref)) or st_t >= 3.0:
			set_meta(&"qg4_roh_dead", not is_instance_valid(r_ref))
			set_meta(&"qg4_hp_after_roh", GameManager.bahula_hp)
			for s in seal_entries:
				var sn := s["node_2d"] as Node2D
				if is_instance_valid(sn) and bool(sn.get("is_active")):
					set_meta(&"qg5_seal_ref", sn)
					player_bahula.global_position = sn.global_position + Vector2(-52.0, 0.0)
					player_bahula.facing_dir = Vector2.RIGHT
					proxy_cam_2d.global_position = sn.global_position
					break
			set_meta(&"s3_phase", 14)
			set_meta(&"s3_timer", 0.0)
	elif st_phase == 14:
		var s_ref: Variant = get_meta(&"qg5_seal_ref", null)
		if is_instance_valid(s_ref) and bool((s_ref as Node2D).get("is_active")):
			if float(player_bahula.get("_attack_cd_timer")) <= 0.0:
				player_bahula.call("_perform_attack", 0)
		if (not is_instance_valid(s_ref)) or (not bool((s_ref as Node2D).get("is_active"))) or st_t >= 1.5:
			var seal_down := is_instance_valid(s_ref) and (not bool((s_ref as Node2D).get("is_active")))
			var qg1_ok := String(get_meta(&"qg1_wira_key", "")) == "jalan" and float(get_meta(&"qg1_wira_spd", 0.0)) > 1.0 and absf(float(get_meta(&"qg1_wira_yaw", 0.0))) > 0.35 and String(get_meta(&"qg1_wira_sprint", "")) == "sprint"
			var qg2_ok := String(get_meta(&"qg2_bahula_walk", "")) == "jalan" and String(get_meta(&"qg2_bahula_sprint", "")) == "sprint"
			var qg3_ok := String(get_meta(&"qg3_hit1", "")) == "tebaskiri_diam" and String(get_meta(&"qg3_hit2", "")) == "tebaskanan_diam" and String(get_meta(&"qg3_hit3", "")) == "tusuk_diam" and String(get_meta(&"qg3_hit4_loop", "")) == "tebaskiri_gerak" and int(get_meta(&"qg3_hit4_step", 0)) == 1
			var qg4_ok := bool(get_meta(&"qg4_murid_dead", false)) and bool(get_meta(&"qg4_roh_dead", false)) and int(get_meta(&"qg4_hp_after_murid", 0)) == 100 and int(get_meta(&"qg4_hp_after_roh", 0)) == 100
			var all_ok := qg1_ok and qg2_ok and qg3_ok and qg4_ok and seal_down
			print("UJI_TEMPUR_STAGE3_%s | QG1_wira=%s(%s/%s,yaw=%.2f) | QG2_walk=%s(%s/%s) | QG3_combo=%s(%s->%s->%s->%s) | QG4_100HP=%s(murid=%s,roh=%s,hp=%d/%d) | QG5_segel=%s" % [
				"LOLOS" if all_ok else "GAGAL",
				str(qg1_ok), String(get_meta(&"qg1_wira_key", "")), String(get_meta(&"qg1_wira_sprint", "")), float(get_meta(&"qg1_wira_yaw", 0.0)),
				str(qg2_ok), String(get_meta(&"qg2_bahula_walk", "")), String(get_meta(&"qg2_bahula_sprint", "")),
				str(qg3_ok), String(get_meta(&"qg3_hit1", "")), String(get_meta(&"qg3_hit2", "")), String(get_meta(&"qg3_hit3", "")), String(get_meta(&"qg3_hit4_loop", "")),
				str(qg4_ok), str(get_meta(&"qg4_murid_dead", false)), str(get_meta(&"qg4_roh_dead", false)), int(get_meta(&"qg4_hp_after_murid", 0)), int(get_meta(&"qg4_hp_after_roh", 0)),
				str(seal_down)
			])
			get_tree().quit(0 if all_ok else 1)


func _step_auto_proj_s3(delta: float) -> void:
	var out_dir := ProjectSettings.globalize_path("res://docs/studi_blender_jalur1/uji_proyektil_stage3")
	var ph: int = int(get_meta(&"p3_phase", 0))
	var t: float = float(get_meta(&"p3_timer", 0.0)) + delta
	set_meta(&"p3_timer", t)

	if ph == 0 and t >= 0.12:
		_dismiss_intro_modal()
		active_preset = 2
		zoom_mult = 0.98
		GameManager.active_character = GameManager.ActiveCharacter.BAHULA
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.BAHULA)
		GameManager.bahula_hp = 100
		proxy_cam_2d._active_target = player_bahula
		for d in enemy_entries:
			if d["type"] == "murid" and is_instance_valid(d["node_2d"]):
				var m2 := d["node_2d"] as Node2D
				set_meta(&"p3_murid_entry", d)
				m2.set("_cooldown_timer", 0.05)
				# Letakkan Bahula di pelataran batu terbuka (bebas pohon!) agar kombo & proyektil kembar terlihat 100% jelas!
				player_bahula.global_position = m2.global_position + Vector2(-35.0, 240.0)
				player_bahula.facing_dir = (m2.global_position - player_bahula.global_position).normalized()
				proxy_cam_2d.global_position = m2.global_position.lerp(player_bahula.global_position, 0.45)
				break
		set_meta(&"p3_phase", 1)
		set_meta(&"p3_timer", 0.0)
	elif ph == 1:
		var md: Dictionary = get_meta(&"p3_murid_entry", {})
		var m2: Node2D = md.get("node_2d", null)
		var corb: Node3D = md.get("cast_orb", null)
		if is_instance_valid(m2) and int(m2.get("_state")) == 1 and corb != null and corb.visible and t >= 0.24:
			set_meta(&"p3_cast_orb_ok", true)
			set_meta(&"p3_cast_anim", String(md.get("cur_anim", "")))
			_save_shot(out_dir.path_join("01_murid_rapal_bola_tongkat_3d.png"))
			set_meta(&"p3_phase", 2)
			set_meta(&"p3_timer", 0.0)
		elif t >= 2.0:
			set_meta(&"p3_phase", 2)
			set_meta(&"p3_timer", 0.0)
	elif ph == 2:
		if projectile_map.size() >= 2:
			var md: Dictionary = get_meta(&"p3_murid_entry", {})
			set_meta(&"p3_lontar_anim", String(md.get("cur_anim", "")))
			set_meta(&"p3_phase", 3)
			set_meta(&"p3_timer", 0.0)
		elif t >= 2.0:
			set_meta(&"p3_phase", 3)
			set_meta(&"p3_timer", 0.0)
	elif ph == 3 and t >= 0.42:
		# Biarkan kedua proyektil kembar melesat ~90 px di pelataran agar ekor komet & cincin 3D terbaca tegas!
		set_meta(&"p3_proj_3d_count", projectile_map.size())
		_save_shot(out_dir.path_join("02_proyektil_kabut_kembar_3d.png"))
		# Tebas langsung proyektil kembar yang datang dengan sapuan Mpu Bahula (TEBAS KABUT!)
		var avg_p := Vector2.ZERO
		var cnt := 0
		for iid in projectile_map.keys():
			var p2 := projectile_map[iid]["node_2d"] as Node2D
			if is_instance_valid(p2):
				avg_p += p2.global_position
				cnt += 1
		if cnt > 0:
			avg_p /= float(cnt)
			player_bahula.global_position = avg_p + Vector2(0.0, 56.0)
			player_bahula.facing_dir = Vector2.UP
			player_bahula.set("_attack_cd_timer", 0.0)
			player_bahula.call("_perform_attack", 0)
		set_meta(&"p3_phase", 4)
		set_meta(&"p3_timer", 0.0)
	elif ph == 4 and t >= 0.08:
		var cast_ok: bool = bool(get_meta(&"p3_cast_orb_ok", false))
		var proj_cnt: int = int(get_meta(&"p3_proj_3d_count", 0))
		var cleaved_ok: bool = projectile_map.size() < proj_cnt and GameManager.bahula_hp == 100
		var ok: bool = cast_ok and proj_cnt >= 2 and cleaved_ok
		print("UJI_PROYEKTIL_STAGE3_%s | cast_orb=%s(anim=%s) | proj3d=%d(lontar=%s) | after_cleave=%d | hp=%d" % [
			"LOLOS" if ok else "GAGAL",
			str(cast_ok), String(get_meta(&"p3_cast_anim", "")),
			proj_cnt, String(get_meta(&"p3_lontar_anim", "")),
			projectile_map.size(), GameManager.bahula_hp
		])
		get_tree().quit(0 if ok else 1)


func _step_auto_border_s3() -> void:
	_auto_frame += 1
	var out_dir := ProjectSettings.globalize_path("res://docs/studi_blender_jalur1/uji_border_stage3")
	if _auto_frame == 4:
		_dismiss_intro_modal()
		active_preset = 1
		zoom_mult = 1.12
		# 1. Sudut Barat-Selatan Desa Girah (Babak 1 — pagar + sabuk hutan & bambu senja)
		player_tabib.global_position = Vector2(360, 3860)
		player_bahula.global_position = Vector2(440, 3880)
		proxy_cam_2d.global_position = Vector2(360, 3860)
	elif _auto_frame == 14:
		_save_shot(out_dir.path_join("01_tepi_barat_selatan_desa.png"))
		# 2. Sudut Timur-Selatan Desa Girah (uji profil bertingkat rendah agar tidak menutup kamera +40°!)
		player_tabib.global_position = Vector2(2840, 3840)
		player_bahula.global_position = Vector2(2760, 3860)
		proxy_cam_2d.global_position = Vector2(2840, 3840)
	elif _auto_frame == 24:
		_save_shot(out_dir.path_join("02_tepi_timur_selatan_desa.png"))
		# 3. Tepi Barat Babak 2 (Pedepokan: tembok candi runtuh + kamboja gelap berkabut)
		GameManager.active_character = GameManager.ActiveCharacter.BAHULA
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.BAHULA)
		player_bahula.global_position = Vector2(360, 1880)
		proxy_cam_2d._active_target = player_bahula
		proxy_cam_2d.global_position = Vector2(360, 1880)
	elif _auto_frame == 34:
		_save_shot(out_dir.path_join("03_tepi_barat_pedepokan_babak2.png"))
		# 4. Tepi Timur Babak 2 -> sambungan Tebing Ngarai Babak 3
		player_bahula.global_position = Vector2(2820, 1520)
		proxy_cam_2d.global_position = Vector2(2820, 1520)
	elif _auto_frame == 44:
		_save_shot(out_dir.path_join("04_tepi_timur_sambungan_ngarai.png"))
		var b_root := world_3d.get_node_or_null("PembatasDunia3Zona3D")
		var child_cnt: int = b_root.get_child_count() if b_root != null else 0
		print("UJI_BORDER_STAGE3_LOLOS | border_nodes=%d" % child_cnt)
		get_tree().quit(0 if child_cnt > 120 else 1)
