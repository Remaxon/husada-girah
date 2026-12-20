extends Node3D

## Stage01_DesaGirah3D — Stage 1 Dukuh Wates & Hutan Girah utuh yang bisa dimainkan penuh
## dalam tampilan 3D miring ala Ravenswatch (Azimut +40°, Elevasi 38°, Zoom-In 15–18%).
##
## Arsitektur: Single-simulation (mempertahankan 100% simulasi 2D, kolisi, AI, herbal, diagnosis,
## kuali racik, buku lontar, minimap, audio & HUD Stage 1 tanpa duplikasi fisika) lalu memetakannya
## 1-ke-1 ke ruang 3D (1 m = 44 px) dengan sumbu input WASD yang diputar persis mengikuti kamera miring.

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
@onready var sun_3d: DirectionalLight3D = $MatahariSore
@onready var cam_hint_panel: PanelContainer = $OverlayKamera3D/PanelHint
@onready var cam_hint_label: Label = $OverlayKamera3D/PanelHint/LabelHint

var _cam_toast_timer: float = 0.0
var _name_font: SystemFont

var builder: Stage01ToonBuilder3D
var cam_dir: Vector3 = Vector3.ZERO
var active_preset: int = 2
var use_perspective: bool = true
var outline_enabled: bool = true
var wasd_follow_road: bool = true  # Default: WASD lurus mengikuti jalan & Minimap U↑ ([F7] tukar ke Ikuti Layar)
var zoom_mult: float = 1.0

# Referensi simulasi 2D
var player_tabib: CharacterBody2D
var player_bahula: CharacterBody2D
var proxy_cam_2d: Camera2D
var patients_2d: Node2D
var herbs_2d: Node2D
var enemies_2d: Node2D
var north_gate_2d: Area2D

# Entitas 3D tersinkron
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
var village_gate_3d: Dictionary = {}
var north_gate_3d: Dictionary = {}
var quest_arrow_3d: Node3D

var patient_entries: Array[Dictionary] = []
var herb_entries: Array[Dictionary] = []
var enemy_entries: Array[Dictionary] = []
var dying_enemies: Array[Dictionary] = []
var house_entries: Array[Dictionary] = []
var signpost_entries: Array[Dictionary] = []
var torch_lights: Array[OmniLight3D] = []

# Papan nama 2D tajam terproyeksi dari 3D (layer = 5, tepat di belakang GameHUD layer = 10)
# Menjaga nama tokoh, warga, herbal & musuh selalu terbaca jernih di semua tingkat zoom (termasuk zoom-out jauh)!
var nameplate_layer: CanvasLayer
var wira_np: Dictionary = {}
var bahula_np: Dictionary = {}
var north_gate_np: Dictionary = {}

var _elapsed: float = 0.0
var _auto_shot_mode: bool = false
var _auto_paket3_mode: bool = false
var _auto_paket3_out: String = ""
var _auto_profile_mode: bool = false
var _auto_combat_test: bool = false
var _auto_tumbang_mode: bool = false
var _auto_tumbang_out: String = ""
var _tumbang_timer: float = 0.0
var _tumbang_stage: int = 0
var _auto_poles3c_mode: bool = false
var _auto_poles3c_out: String = ""
var _poles3c_timer: float = 0.0
var _poles3c_stage: int = 0
var _auto_poles3d_mode: bool = false
var _auto_poles3d_out: String = ""
var _poles3d_timer: float = 0.0
var _poles3d_stage: int = 0
var _auto_menu_bg_mode: bool = false
var _auto_menu_transisi_mode: bool = false
var _auto_frame: int = 0
var _prof_elapsed: float = 0.0
var _prof_samples: Array[float] = []


func _ready() -> void:
	builder = Stage01ToonBuilder3D.new()

	var az := deg_to_rad(AZIMUT_DEG)
	var el := deg_to_rad(ELEVASI_DEG)
	cam_dir = Vector3(cos(el) * sin(az), sin(el), cos(el) * cos(az)).normalized()

	if sun_3d != null:
		# Cahaya matahari sore miring dramatis ala Ravenswatch (bayangan rumah & pepohonan memanjang hangat!)
		sun_3d.global_position = Vector3(-7.0, 8.8, 6.2)
		sun_3d.look_at(Vector3.ZERO, Vector3.UP)

	GameManager.activate_stage(sim_2d)
	_hook_simulation_2d()
	_init_nameplate_layer()
	_build_world_geometry_3d()
	_spawn_dynamic_entities_3d()
	_update_camera_3d(1.0)
	_sync_nameplates_2d()
	_update_hint_label(false)

	EventBus.all_patients_cured.connect(_on_all_patients_cured_3d)

	var args := OS.get_cmdline_user_args()
	if args.has("--uji-stage3d"):
		_auto_shot_mode = true
		var out_dir := ProjectSettings.globalize_path("res://docs/studi_blender_jalur1/stage1_3d_bukti")
		DirAccess.make_dir_recursive_absolute(out_dir)
		print("STAGE1_3D_TEST_START | patients=%d herbs=%d enemies=%d torches=%d" % [
			patient_entries.size(), herb_entries.size(), enemy_entries.size(), torch_lights.size()
		])
	elif args.has("--uji-paket3-sebelum"):
		_auto_paket3_mode = true
		_auto_paket3_out = ProjectSettings.globalize_path("res://docs/studi_blender_jalur1/sebelum_paket3")
		DirAccess.make_dir_recursive_absolute(_auto_paket3_out)
	elif args.has("--uji-paket3-sesudah"):
		_auto_paket3_mode = true
		_auto_paket3_out = ProjectSettings.globalize_path("res://docs/studi_blender_jalur1/sesudah_paket3")
		DirAccess.make_dir_recursive_absolute(_auto_paket3_out)
	elif args.has("--uji-poles-3b"):
		_auto_tumbang_mode = true
		_auto_tumbang_out = ProjectSettings.globalize_path("res://docs/studi_blender_jalur1/sesudah_poles_3b")
		DirAccess.make_dir_recursive_absolute(_auto_tumbang_out)
	elif args.has("--uji-poles-3c-sebelum"):
		_auto_poles3c_mode = true
		_auto_poles3c_out = ProjectSettings.globalize_path("res://docs/studi_blender_jalur1/sebelum_poles_3c")
		DirAccess.make_dir_recursive_absolute(_auto_poles3c_out)
	elif args.has("--uji-poles-3c-sesudah"):
		_auto_poles3c_mode = true
		_auto_poles3c_out = ProjectSettings.globalize_path("res://docs/studi_blender_jalur1/sesudah_poles_3c")
		DirAccess.make_dir_recursive_absolute(_auto_poles3c_out)
	elif args.has("--uji-poles-3d-sesudah"):
		_auto_poles3d_mode = true
		_auto_poles3d_out = ProjectSettings.globalize_path("res://docs/studi_blender_jalur1/sesudah_poles_3d")
		DirAccess.make_dir_recursive_absolute(_auto_poles3d_out)
	elif args.has("--tangkap-latar-menu"):
		_auto_menu_bg_mode = true
	elif args.has("--uji-menu-transisi"):
		_auto_menu_transisi_mode = true
	elif args.has("--uji-profil-stage3d"):
		_auto_profile_mode = true
	elif args.has("--uji-tempur"):
		_auto_combat_test = true
		print("UJI_TEMPUR_MULAI | enemies=", enemy_entries.size())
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

	# Matikan kamera 2D agar viewport merender KameraMiring3D, sementara logika follow/switch/shake tetap berjalan!
	if proxy_cam_2d != null:
		proxy_cam_2d.enabled = false

	# Terapkan mode WASD awal (default: lurus mengikuti arah jalan & Minimap U↑)
	_apply_wasd_mode()

	# Suntikkan potret HUD baru (Wira P1 & Bahula P1) ke GameHUD tanpa mengubah Stage 1 2D lama!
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

	# Sembunyikan seluruh gambar 2D dunia & matikan proses visual 2D yang tidak terpakai di mode 3D
	for child_name in ["Entities", "MapVisuals", "Signposts", "Patients", "Herbs", "Enemies", "NorthGate", "FogBarrier", "QuestPointer", "EntitasVisual"]:
		var n := sim_2d.get_node_or_null(child_name)
		if n is CanvasItem:
			(n as CanvasItem).visible = false
	for proc_name in ["Entities/LingkunganGirah", "EntitasVisual"]:
		var pn := sim_2d.get_node_or_null(proc_name)
		if pn != null:
			pn.set_process(false)


func _build_world_geometry_3d() -> void:
	var ling: Node = sim_2d.get_node_or_null("Entities/LingkunganGirah")

	# 1. Alas rumput Hutan penuh (menutup seluruh peta + tepi jauh)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(180.0, 210.0)
	ground.mesh = pm
	ground.position = Vector3(1600.0 * PX_TO_M, -0.025, 2110.0 * PX_TO_M)
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ground.material_override = builder.get_mat("tanah_hutan")
	world_3d.add_child(ground)

	if ling != null and ling.has_node("Lantai"):
		var lantai := ling.get_node("Lantai")
		# 2. Poligon tanah Desa Dukuh Wates (hangat)
		var td := lantai.get_node_or_null("TanahDesa") as Polygon2D
		if td != null:
			world_3d.add_child(builder.build_polygon_mesh_3d(td.polygon, 0.0, builder.get_mat("tanah_desa"), "TanahDesa3D"))

		# 3. 4 Poligon tanah Landmark hutan (aksen bioma super halus agar menyatu mulus dengan hutan!)
		for i in range(1, 5):
			var lm := lantai.get_node_or_null("TanahLandmark%d" % i) as Polygon2D
			if lm != null:
				var lm_tint := Color(lm.color.r, lm.color.g, lm.color.b, 1.0).lightened(0.55).lerp(Color.WHITE, 0.72)
				var lm_mat := builder.make_textured_ground_mat("tex_tanah_hutan.png", lm_tint, Vector2(0.11, 0.11))
				world_3d.add_child(builder.build_polygon_mesh_3d(lm.polygon, 0.006, lm_mat, "TanahLandmark3D_%d" % i))

		# 4. Poligon jalan Desa & Hutan (100% cocok dengan Minimap!)
		var jd := lantai.get_node_or_null("JalanDesa")
		if jd != null:
			for p in jd.get_children():
				if p is Polygon2D:
					world_3d.add_child(builder.build_polygon_mesh_3d((p as Polygon2D).polygon, 0.015, builder.get_mat("jalan_desa"), "JalanD_" + p.name))
		var jh := lantai.get_node_or_null("JalanHutan")
		if jh != null:
			for p in jh.get_children():
				if p is Polygon2D:
					world_3d.add_child(builder.build_polygon_mesh_3d((p as Polygon2D).polygon, 0.014, builder.get_mat("jalan_hutan"), "JalanH_" + p.name))

		# 5. Sungai Berkelok (pita quad dari TepiSungaiKiri & Kanan — pasti terlihat + tepi batu berlumut!)
		var tk := lantai.get_node_or_null("TepiSungaiKiri") as Line2D
		var tn := lantai.get_node_or_null("TepiSungaiKanan") as Line2D
		if tk != null and tn != null and tk.points.size() >= 2 and tn.points.size() >= 2:
			world_3d.add_child(builder.build_river_ribbon_3d(tk.points, tn.points, 0.011, builder.get_mat("tepi_sungai"), "TepiSungai3D", 28.0))
			world_3d.add_child(builder.build_river_ribbon_3d(tk.points, tn.points, 0.017, builder.get_mat("air_sungai"), "Sungai3D", 0.0))
		else:
			var sg := lantai.get_node_or_null("Sungai") as Polygon2D
			if sg != null:
				world_3d.add_child(builder.build_polygon_mesh_3d(sg.polygon, 0.017, builder.get_mat("air_sungai"), "Sungai3D"))

		# 6. Pagar Kayu Desa otomatis dari PagarGaris polylines (batched MultiMesh!)
		var pg := lantai.get_node_or_null("PagarGaris")
		if pg != null:
			_build_fences_batched(pg)

	# 7. 6 Rumah Desa Jawa (5 rumah warga + Balai Desa) & Sumur Bersama dari kolisi persis Stage 1
	var houses_col := sim_2d.get_node_or_null("VillageHousesCollision")
	if houses_col != null:
		for ch in houses_col.get_children():
			if ch is CollisionShape2D:
				var cs := ch as CollisionShape2D
				if cs.name == "WellCol":
					world_3d.add_child(builder.build_well(Stage01ToonBuilder3D.map_to_3d(cs.position, 0.0)))
				elif cs.shape is RectangleShape2D:
					var sz2: Vector2 = (cs.shape as RectangleShape2D).size * PX_TO_M
					var is_balai: bool = (cs.name == "House05Col")
					var h_pos := Stage01ToonBuilder3D.map_to_3d(cs.position, 0.0)
					var h_node := builder.build_javanese_house(h_pos, sz2, is_balai)
					world_3d.add_child(h_node)
					var roof_node := builder.find_node_recursive(h_node, "AtapGroup")
					house_entries.append({"pos": h_pos, "size": sz2, "roof": roof_node})

	# 8. 2 Jembatan Kayu Penyeberangan Sungai
	world_3d.add_child(builder.build_bridge(Rect2(2365, 1525, 200, 110)))
	world_3d.add_child(builder.build_bridge(Rect2(2365, 2055, 200, 110)))

	# 9. Gerbang Desa (1600, 2610) & Gerbang Utara (1600, 225)
	village_gate_3d = builder.build_village_gate(Stage01ToonBuilder3D.map_to_3d(Vector2(1600.0, 2610.0)))
	world_3d.add_child(village_gate_3d["root"])
	north_gate_3d = builder.build_north_gate(Stage01ToonBuilder3D.map_to_3d(north_gate_2d.global_position))
	if north_gate_3d.has("label") and north_gate_3d["label"] is Label3D:
		(north_gate_3d["label"] as Label3D).visible = false
	north_gate_np = _create_nameplate(13)
	world_3d.add_child(north_gate_3d["root"])

	# 10. Papan Petunjuk Desa & Hutan
	var signs := sim_2d.get_node_or_null("Signposts")
	if signs != null:
		for s in signs.get_children():
			if s is Node2D:
				var s_root := Node3D.new()
				s_root.position = Stage01ToonBuilder3D.map_to_3d((s as Node2D).global_position)
				builder._add_cyl(s_root, Vector3(0.0, 0.65, 0.0), 0.07, 0.08, 1.30, builder.get_mat("kayu"), 8)
				builder._add_box(s_root, Vector3(0.0, 1.15, 0.0), Vector3(1.15, 0.42, 0.08), builder.get_mat("kayu_cerah"))
				var stxt: String = String(s.get("short_label")) if "short_label" in s else String(s.name)
				var s_np: Dictionary = _create_nameplate(11)
				signpost_entries.append({"pos": s_root.position, "text": stxt, "np": s_np})
				world_3d.add_child(s_root)

	# 11. Obor (Pelita*), Reruntuhan Batu, Sarang Babi, & Ratusan Pepohonan/Bambu (MultiMesh!)
	if ling != null:
		_build_props_and_foliage_from_lingkungan(ling)


func _build_fences_batched(pagar_garis: Node) -> void:
	var post_xforms: Array[Transform3D] = []
	var rail_xforms: Array[Transform3D] = []
	for line_node in pagar_garis.get_children():
		if not (line_node is Line2D):
			continue
		var pts: PackedVector2Array = (line_node as Line2D).points
		for i in range(pts.size() - 1):
			var a := Stage01ToonBuilder3D.map_to_3d(pts[i], 0.0)
			var b := Stage01ToonBuilder3D.map_to_3d(pts[i + 1], 0.0)
			var seg_len := a.distance_to(b)
			if seg_len < 0.2:
				continue
			var n_posts := maxi(1, int(round(seg_len / 1.35)))
			for k in range(n_posts):
				var p := a.lerp(b, float(k) / float(n_posts))
				post_xforms.append(Transform3D(Basis.IDENTITY, p + Vector3(0.0, 0.56, 0.0)))
			# Palang pagar horisontal (2 tingkat)
			var mid := (a + b) * 0.5
			var ang := atan2(b.x - a.x, b.z - a.z)
			var b_rot := Basis(Vector3.UP, ang).scaled_local(Vector3(0.09, 0.09, seg_len))
			rail_xforms.append(Transform3D(b_rot, mid + Vector3(0.0, 0.36, 0.0)))
			rail_xforms.append(Transform3D(b_rot, mid + Vector3(0.0, 0.78, 0.0)))

	_add_multimesh("PagarTiangMM", _make_cyl_mesh(0.075, 0.085, 1.12, 8), builder.get_mat("kayu"), post_xforms)
	_add_multimesh("PagarPalangMM", _make_box_mesh(Vector3.ONE), builder.get_mat("kayu_cerah"), rail_xforms)


func _build_props_and_foliage_from_lingkungan(ling: Node) -> void:
	var mesh_tree_trunk := builder.extract_glb_mesh("res://assets/stage1_3d/lingkungan/pohon_tropis_jawa.glb", "BatangPohon")
	var mesh_tree_canopy := builder.extract_glb_mesh("res://assets/stage1_3d/lingkungan/pohon_tropis_jawa.glb", "TajukPohon")
	var mesh_bamboo_stalk := builder.extract_glb_mesh("res://assets/stage1_3d/lingkungan/rumpun_bambu_jawa.glb", "BatangBambu")
	var mesh_bamboo_leaf := builder.extract_glb_mesh("res://assets/stage1_3d/lingkungan/rumpun_bambu_jawa.glb", "DaunBambu")
	var mesh_banana := builder.extract_glb_mesh("res://assets/stage1_3d/lingkungan/semak_pisang_jawa.glb", "SemakPisang")
	var mesh_ruin := builder.extract_glb_mesh("res://assets/stage1_3d/lingkungan/reruntuhan_candi_jawa.glb", "ReruntuhanCandi")
	var use_glb_tree := (mesh_tree_trunk != null and mesh_tree_canopy != null)
	var use_glb_bamboo := (mesh_bamboo_stalk != null and mesh_bamboo_leaf != null)
	var use_glb_banana := (mesh_banana != null)
	var use_glb_ruin := (mesh_ruin != null)

	var trunk_xforms: Array[Transform3D] = []
	var canopy_xforms: Array[Transform3D] = []
	var bamboo_stalks: Array[Transform3D] = []
	var bamboo_tops: Array[Transform3D] = []
	var shrub_xforms: Array[Transform3D] = []
	var ruin_xforms: Array[Transform3D] = []
	var nest_xforms: Array[Transform3D] = []

	# Kumpulkan posisi 3D herbal & warga agar tidak ada tajuk pohon dekoratif yang menutupi garis pandang kamera Tenggara!
	var clear_spots: Array[Vector3] = []
	if herbs_2d != null:
		for h in herbs_2d.get_children():
			if h is Node2D:
				clear_spots.append(Stage01ToonBuilder3D.map_to_3d((h as Node2D).global_position, 0.0))
	if patients_2d != null:
		for p in patients_2d.get_children():
			if p is Node2D:
				clear_spots.append(Stage01ToonBuilder3D.map_to_3d((p as Node2D).global_position, 0.0))

	for ch in ling.get_children():
		if not (ch is Sprite2D):
			continue
		var sp := ch as Sprite2D
		var n := sp.name
		var p3 := Stage01ToonBuilder3D.map_to_3d(sp.position, 0.0)
		var tex_path := sp.texture.resource_path if sp.texture != null else ""

		if n.begins_with("Pelita"):
			# Batasi jumlah OmniLight3D aktif agar ringan & hangat (maks 8 pelita utama)
			var t_node := builder.build_torch(p3, torch_lights.size() < 8)
			world_3d.add_child(t_node)
			var tl := t_node.get_node_or_null("TorchLight") as OmniLight3D
			if tl != null:
				torch_lights.append(tl)
		elif n.begins_with("Reruntuhan"):
			var sc := clampf(sp.scale.x, 0.72, 1.45)
			if use_glb_ruin:
				var yaw_r := fmod(absf(p3.x * 1.31 + p3.z * 2.17), TAU)
				var br := Basis(Vector3.UP, yaw_r).scaled_local(Vector3(sc * 1.15, sc * 1.15, sc * 1.15))
				ruin_xforms.append(Transform3D(br, p3))
			else:
				var b := Basis(Vector3.UP, sp.rotation + 0.3).scaled_local(Vector3(1.4 * sc, 1.7 * sc, 1.1 * sc))
				ruin_xforms.append(Transform3D(b, p3 + Vector3(0.0, 0.85 * sc, 0.0)))
		elif n.begins_with("Sarang"):
			nest_xforms.append(Transform3D(Basis.IDENTITY.scaled(Vector3(1.5, 0.35, 1.5)), p3 + Vector3(0.0, 0.16, 0.0)))
		elif n.begins_with("Tumbuhan"):
			var sc := clampf((absf(sp.scale.x) + absf(sp.scale.y)) * 0.5, 0.58, 1.32)
			var yaw := fmod(absf(p3.x * 1.93 + p3.z * 2.71), TAU)
			var h_var := 0.90 + fmod(absf(p3.x * 0.37 + p3.z * 0.53), 0.24)
			# Saring pohon & bambu tinggi yang menghalangi garis pandang kamera Tenggara (Azimut +40°) ke herbal/warga!
			var is_tall_foliage := not (tex_path.contains("semak") or tex_path.contains("pisang"))
			if is_tall_foliage:
				var blocks_poi := false
				for cs_p in clear_spots:
					var ddx := p3.x - cs_p.x
					var ddz := p3.z - cs_p.z
					var along_cam := ddx * 0.643 + ddz * 0.766
					var across_cam := absf(ddx * 0.766 - ddz * 0.643)
					if along_cam > -0.7 and along_cam < 6.4 and across_cam < 3.10:
						blocks_poi = true
						break
				if blocks_poi:
					continue
			if tex_path.contains("bambu"):
				if use_glb_bamboo:
					var b_xf := Transform3D(Basis(Vector3.UP, yaw).scaled_local(Vector3(sc * 0.92, sc * h_var * 0.95, sc * 0.92)), p3)
					bamboo_stalks.append(b_xf)
					bamboo_tops.append(b_xf)
				else:
					for off in [Vector3(-0.22, 0.0, -0.14), Vector3(0.24, 0.0, 0.12), Vector3(0.02, 0.0, 0.22)]:
						var h_b := (3.6 + fmod(absf(p3.x + off.x * 7.0), 1.4)) * sc
						bamboo_stalks.append(Transform3D(Basis.IDENTITY.scaled(Vector3(0.10, h_b, 0.10)), p3 + off + Vector3(0.0, h_b * 0.5, 0.0)))
					bamboo_tops.append(Transform3D(Basis.IDENTITY.scaled(Vector3(1.15 * sc, 0.72 * sc, 1.15 * sc)), p3 + Vector3(0.0, 3.8 * sc, 0.0)))
			elif tex_path.contains("semak") or tex_path.contains("pisang"):
				if use_glb_banana:
					var s_xf := Transform3D(Basis(Vector3.UP, yaw).scaled_local(Vector3(sc * 0.95, sc * h_var * 0.92, sc * 0.95)), p3)
					shrub_xforms.append(s_xf)
				else:
					shrub_xforms.append(Transform3D(Basis.IDENTITY.scaled(Vector3(0.95 * sc, 0.62 * sc, 0.95 * sc)), p3 + Vector3(0.0, 0.30 * sc, 0.0)))
			else:
				if use_glb_tree:
					var t_xf := Transform3D(Basis(Vector3.UP, yaw).scaled_local(Vector3(sc * 0.98, sc * h_var * 0.96, sc * 0.98)), p3)
					trunk_xforms.append(t_xf)
					canopy_xforms.append(t_xf)
				else:
					var h_t := 2.4 * sc
					trunk_xforms.append(Transform3D(Basis.IDENTITY.scaled(Vector3(0.24 * sc, h_t, 0.24 * sc)), p3 + Vector3(0.0, h_t * 0.5, 0.0)))
					canopy_xforms.append(Transform3D(Basis.IDENTITY.scaled(Vector3(1.38 * sc, 1.02 * sc, 1.38 * sc)), p3 + Vector3(0.0, h_t + 0.65 * sc, 0.0)))

	if use_glb_tree:
		_add_multimesh("BatangPohonMM", mesh_tree_trunk, builder.get_mat("kayu", true), trunk_xforms)
		_add_multimesh("TajukPohonMM", mesh_tree_canopy, builder.get_mat("daun_pohon", true), canopy_xforms)
	else:
		_add_multimesh("BatangPohonMM", _make_cyl_mesh(0.45, 0.65, 1.0, 8), builder.get_mat("kayu"), trunk_xforms)
		_add_multimesh("TajukPohonMM", _make_sphere_mesh(1.0, 10, 6), builder.get_mat("daun_pohon"), canopy_xforms)

	if use_glb_bamboo:
		_add_multimesh("BatangBambuMM", mesh_bamboo_stalk, builder.get_mat("bambu", true), bamboo_stalks)
		_add_multimesh("TajukBambuMM", mesh_bamboo_leaf, builder.get_mat("daun_desa", true), bamboo_tops)
	else:
		_add_multimesh("BatangBambuMM", _make_cyl_mesh(0.5, 0.55, 1.0, 8), builder.get_mat("bambu"), bamboo_stalks)
		_add_multimesh("TajukBambuMM", _make_sphere_mesh(1.0, 10, 6), builder.get_mat("daun_desa"), bamboo_tops)

	if use_glb_banana:
		_add_multimesh("SemakMM", mesh_banana, builder.get_mat("daun_pisang", true), shrub_xforms)
	else:
		_add_multimesh("SemakMM", _make_sphere_mesh(1.0, 8, 5), builder.get_mat("semak"), shrub_xforms)

	if use_glb_ruin:
		_add_multimesh("ReruntuhanMM", mesh_ruin, builder.get_mat("batu_lumut", true), ruin_xforms)
	else:
		_add_multimesh("ReruntuhanMM", _make_box_mesh(Vector3.ONE), builder.get_mat("batu_lumut"), ruin_xforms)
	_add_multimesh("SarangMM", _make_cyl_mesh(0.9, 1.0, 1.0, 12), builder.get_mat("sarang"), nest_xforms)
	_build_ground_grass_and_rocks_3d(ling)


func _build_ground_grass_and_rocks_3d(ling: Node) -> void:
	var mesh_grass := builder.extract_glb_mesh("res://assets/stage1_3d/lingkungan/rumput_klaster_3d.glb", "RumputKlaster3D")
	var mesh_rock := builder.extract_glb_mesh("res://assets/stage1_3d/lingkungan/batu_tepi_jalan.glb", "BatuTepiJalan")
	if mesh_grass == null and mesh_rock == null:
		return

	var lantai := ling.get_node_or_null("Lantai")
	var road_polys: Array[PackedVector2Array] = []
	var village_poly: PackedVector2Array = PackedVector2Array()
	var river_poly: PackedVector2Array = PackedVector2Array()
	if lantai != null:
		var td := lantai.get_node_or_null("TanahDesa") as Polygon2D
		if td != null:
			village_poly = td.polygon
		var sg := lantai.get_node_or_null("Sungai") as Polygon2D
		if sg != null:
			river_poly = sg.polygon
		for rgroup in ["JalanDesa", "JalanHutan"]:
			var rg := lantai.get_node_or_null(rgroup)
			if rg != null:
				for p in rg.get_children():
					if p is Polygon2D:
						road_polys.append((p as Polygon2D).polygon)

	var house_rects: Array[Rect2] = []
	var hcol := sim_2d.get_node_or_null("VillageHousesCollision")
	if hcol != null:
		for ch in hcol.get_children():
			if ch is CollisionShape2D and (ch as CollisionShape2D).shape is RectangleShape2D:
				var cs := ch as CollisionShape2D
				var rsz := (cs.shape as RectangleShape2D).size + Vector2(65.0, 65.0)
				house_rects.append(Rect2(cs.position - rsz * 0.5, rsz))

	var rng := RandomNumberGenerator.new()
	rng.seed = 20261213
	var grass_desa: Array[Transform3D] = []
	var grass_hutan: Array[Transform3D] = []
	var rock_xforms: Array[Transform3D] = []

	# Sebar ~680 rumpun rumput 3D bergoyang & ~105 batu tepi jalan (0% menembus jalan, rumah, atau sungai!)
	var attempts := 0
	while attempts < 2100 and (grass_desa.size() + grass_hutan.size()) < 680:
		attempts += 1
		var p2 := Vector2(rng.randf_range(240.0, 2960.0), rng.randf_range(260.0, 4020.0))
		if _point_blocked_for_ground_detail(p2, road_polys, river_poly, house_rects):
			continue
		var in_desa := (village_poly.size() >= 3 and Geometry2D.is_point_in_polygon(p2, village_poly))
		var p3 := Stage01ToonBuilder3D.map_to_3d(p2, 0.0)
		var yaw := rng.randf_range(0.0, TAU)
		var sc := rng.randf_range(0.80, 1.38)
		var h_sc := sc * rng.randf_range(0.88, 1.26)
		var xf := Transform3D(Basis(Vector3.UP, yaw).scaled_local(Vector3(sc, h_sc, sc)), p3)
		if in_desa:
			if grass_desa.size() < 320:
				grass_desa.append(xf)
		else:
			if grass_hutan.size() < 360:
				grass_hutan.append(xf)

	# Tambahkan barisan rumput & batu halus di sepanjang tepian poligon jalan agar transisi jalan->rumput alami!
	for rpoly in road_polys:
		var step := maxi(2, rpoly.size() / 16)
		for idx in range(0, rpoly.size(), step):
			var pt := rpoly[idx]
			var nxt := rpoly[(idx + 1) % rpoly.size()]
			var dir := (nxt - pt).normalized()
			var perp := Vector2(-dir.y, dir.x)
			for sgn: float in [-1.0, 1.0]:
				var cand: Vector2 = pt + perp * (sgn * rng.randf_range(22.0, 42.0))
				if _point_blocked_for_ground_detail(cand, road_polys, river_poly, house_rects):
					continue
				var p3 := Stage01ToonBuilder3D.map_to_3d(cand, 0.0)
				var yaw := rng.randf_range(0.0, TAU)
				if rng.randf() < 0.24 and rock_xforms.size() < 95:
					var rsc := rng.randf_range(0.75, 1.25)
					rock_xforms.append(Transform3D(Basis(Vector3.UP, yaw).scaled_local(Vector3(rsc, rsc * 0.85, rsc)), p3))
				else:
					var gsc := rng.randf_range(0.72, 1.18)
					var xf := Transform3D(Basis(Vector3.UP, yaw).scaled_local(Vector3(gsc, gsc, gsc)), p3)
					if village_poly.size() >= 3 and Geometry2D.is_point_in_polygon(cand, village_poly):
						grass_desa.append(xf)
					else:
						grass_hutan.append(xf)
				break

	if mesh_grass != null:
		_add_multimesh("RumputDesa3DMM", mesh_grass, builder.make_grass_3d_mat(false), grass_desa, false)
		_add_multimesh("RumputHutan3DMM", mesh_grass, builder.make_grass_3d_mat(true), grass_hutan, false)
	if mesh_rock != null:
		_add_multimesh("BatuTepiJalanMM", mesh_rock, builder.get_mat("batu_lumut", true), rock_xforms, true)


func _point_blocked_for_ground_detail(p2: Vector2, road_polys: Array[PackedVector2Array], river_poly: PackedVector2Array, house_rects: Array[Rect2]) -> bool:
	for hr in house_rects:
		if hr.has_point(p2):
			return true
	if river_poly.size() >= 3 and Geometry2D.is_point_in_polygon(p2, river_poly):
		return true
	for rp in road_polys:
		if rp.size() >= 3 and Geometry2D.is_point_in_polygon(p2, rp):
			return true
	return false


func _make_cyl_mesh(rt: float, rb: float, h: float, segs: int) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = rt
	m.bottom_radius = rb
	m.height = h
	m.radial_segments = segs
	return m


func _make_box_mesh(sz: Vector3) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = sz
	return m


func _make_sphere_mesh(rad: float, segs: int, rings: int) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = rad
	m.height = rad * 2.0
	m.radial_segments = segs
	m.rings = rings
	return m


func _add_multimesh(node_name: String, mesh: Mesh, mat: Material, xforms: Array[Transform3D], cast_sh: bool = true) -> void:
	if xforms.is_empty():
		return
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	if not cast_sh:
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xforms.size()
	for i in range(xforms.size()):
		mm.set_instance_transform(i, xforms[i])
	mmi.multimesh = mm
	mmi.material_override = mat
	world_3d.add_child(mmi)


func _spawn_dynamic_entities_3d() -> void:
	# 1. Tabib Wira — model 3D P1 asli (wira_p1.glb, ~6,24 kepala, 4 klip animasi)
	wira_root = Node3D.new()
	wira_root.name = "TabibWira3D"
	wira_root.position = Stage01ToonBuilder3D.map_to_3d(player_tabib.global_position)
	world_3d.add_child(wira_root)

	var packed_wira := load("res://assets/uji_kamera_miring/wira_p1.glb") as PackedScene
	if packed_wira != null:
		var inst := packed_wira.instantiate()
		wira_root.add_child(inst)
		builder.apply_wira_glb_materials(inst)
		wira_anim = _find_anim_player(inst)
		if wira_anim != null:
			for aname in wira_anim.get_animation_list():
				var ares := wira_anim.get_animation(aname)
				if ares != null:
					ares.loop_mode = Animation.LOOP_LINEAR
				var low := String(aname).to_lower()
				for k in ["diam", "jalan", "sprint", "periksa"]:
					if low.contains(k):
						wira_anim_map[k] = aname
			_play_wira_anim("diam", 1.0)
	wira_root.add_child(builder.make_contact_shadow(0.40))
	wira_ring = builder.make_ground_ring(0.58, Color(0.95, 0.80, 0.22, 0.80))
	wira_root.add_child(wira_ring)
	wira_last_pos = wira_root.position
	wira_np = _create_nameplate(13)

	# 2. Mpu Bahula 3D — model GLB utuh beranimasi (5 klip: Diam, Jalan, Sprint, Tebas, Dash!)
	var b_root := Node3D.new()
	b_root.name = "MpuBahula3D"
	b_root.position = Stage01ToonBuilder3D.map_to_3d(player_bahula.global_position)
	world_3d.add_child(b_root)

	var packed_bahula := load("res://assets/stage1_3d/karakter/bahula_p1.glb") as PackedScene
	if packed_bahula != null:
		var b_inst := packed_bahula.instantiate()
		b_root.add_child(b_inst)
		builder.apply_character_glb_materials(b_inst)
		bahula_anim = _find_anim_player(b_inst)
		if bahula_anim != null:
			for aname in bahula_anim.get_animation_list():
				var ares := bahula_anim.get_animation(aname)
				var low := String(aname).to_lower()
				if ares != null:
					ares.loop_mode = Animation.LOOP_NONE if low.contains("tebas") else Animation.LOOP_LINEAR
				for k in ["diam", "jalan", "sprint", "tebas", "dash"]:
					if low.contains(k):
						bahula_anim_map[k] = aname
			_play_bahula_anim("diam", 1.0)
	else:
		bahula_3d = builder.build_bahula_3d()
		b_root.add_child(bahula_3d["root"])

	# Efek sabit tebasan emas 3D di depan bilah Bahula (+Z)
	var b_slash := MeshInstance3D.new()
	var sm_t := TorusMesh.new()
	sm_t.inner_radius = 0.72
	sm_t.outer_radius = 1.28
	sm_t.rings = 22
	sm_t.ring_segments = 6
	b_slash.mesh = sm_t
	b_slash.position = Vector3(0.0, 1.08, 0.56)
	b_slash.scale = Vector3(1.0, 0.18, 0.74)
	b_slash.visible = false
	b_slash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sl_mat := StandardMaterial3D.new()
	sl_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sl_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sl_mat.albedo_color = Color(1.0, 0.88, 0.32, 0.88)
	b_slash.material_override = sl_mat
	b_root.add_child(b_slash)

	b_root.add_child(builder.make_contact_shadow(0.42))
	var b_ring := builder.make_ground_ring(0.62, Color(0.95, 0.42, 0.24, 0.82))
	b_ring.visible = false
	b_root.add_child(b_ring)

	var b_lbl := Label3D.new()
	b_lbl.position = Vector3(0.0, 2.38, 0.0)
	b_lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	b_lbl.font_size = 28
	b_lbl.outline_size = 8
	b_lbl.text = "Mpu Bahula"
	b_lbl.visible = false
	b_root.add_child(b_lbl)
	bahula_np = _create_nameplate(13)
	bahula_3d = {"root": b_root, "slash": b_slash, "ring": b_ring, "label": b_lbl}

	hero_fx = HeroAnimFXScript.new()
	world_3d.add_child(hero_fx)
	hero_fx.setup(
		player_tabib, player_bahula,
		wira_root, wira_anim, wira_ring,
		b_root, bahula_anim, b_ring, b_slash
	)

	# 3. 4 Warga Pasien — model GLB CC0 utuh beranimasi (`Sakit` & `Sembuh`)!
	var villager_glbs := {
		"patient_1": "res://assets/stage1_3d/karakter/warga_kartono.glb",
		"patient_2": "res://assets/stage1_3d/karakter/warga_sari.glb",
		"patient_3": "res://assets/stage1_3d/karakter/warga_warni.glb",
		"patient_4": "res://assets/stage1_3d/karakter/warga_jaka.glb",
	}
	var p_idx := 0
	for p in patients_2d.get_children():
		if p is Node2D:
			var pid: String = String(p.get("patient_id")) if "patient_id" in p else ("patient_%d" % (p_idx + 1))
			var pname: String = String(p.get("patient_name")) if "patient_name" in p else String(p.name)
			var glb_path: String = String(villager_glbs.get(pid, ""))
			var packed_v := load(glb_path) as PackedScene if glb_path != "" else null
			var d: Dictionary
			if packed_v != null:
				var v_root := Node3D.new()
				v_root.name = "Warga3D_" + pid
				var v_inst := packed_v.instantiate()
				v_root.add_child(v_inst)
				builder.apply_character_glb_materials(v_inst)
				var v_anim := _find_anim_player(v_inst)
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
				v_root.add_child(builder.make_contact_shadow(0.36))
				var v_aura := builder.make_ground_ring(0.68, Color(0.76, 0.28, 0.85, 0.72))
				v_root.add_child(v_aura)
				var v_lbl := Label3D.new()
				v_lbl.position = Vector3(0.0, 2.25, 0.0)
				v_lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
				v_lbl.font_size = 30
				v_lbl.outline_size = 8
				v_lbl.text = pname + "\n[SAKIT — Tekan E]"
				v_lbl.modulate = Color(1.0, 0.88, 0.62)
				v_lbl.visible = false
				v_root.add_child(v_lbl)
				# Hadapkan warga sedikit serong ke jalan/kamera agar wajah & gestur sakit terbaca jelas
				v_root.rotation.y = deg_to_rad(25.0 if p_idx < 3 else -25.0)
				d = {"root": v_root, "aura": v_aura, "label": v_lbl, "anim": v_anim, "anim_map": v_map, "cur_anim": "sakit"}
			else:
				d = builder.build_patient_3d(pname, p_idx)
				if d.has("label") and d["label"] is Label3D:
					(d["label"] as Label3D).visible = false
			d["root"].position = Stage01ToonBuilder3D.map_to_3d((p as Node2D).global_position)
			d["node_2d"] = p
			d["name"] = pname
			d["np"] = _create_nameplate(13)
			d["np_col"] = Color("#EA8CFF")
			world_3d.add_child(d["root"])
			patient_entries.append(d)
			p_idx += 1

	# 4. 15 Titik Herbal (Desa & Hutan)
	for h in herbs_2d.get_children():
		if h is Node2D:
			var hid: String = String(h.get("herb_id")) if "herb_id" in h else "kunyit"
			var hinfo: Dictionary = AlchemyDatabase.get_herb(hid)
			var hname: String = String(hinfo.get("name", hid))
			var tags: Array = hinfo.get("effect_tags", [])
			var is_tox: bool = tags.has("toksik")
			var fcol: Color = AlchemyDatabase.get_herb_color(hid)
			var d: Dictionary = builder.build_herb_3d(hname, fcol, is_tox, hid)
			if d.has("label") and d["label"] is Label3D:
				(d["label"] as Label3D).visible = false
			var hp3 := Stage01ToonBuilder3D.map_to_3d((h as Node2D).global_position)
			d["root"].position = hp3
			(d["bush"] as Node3D).rotation.y = fmod(absf(hp3.x * 2.13 + hp3.z * 3.47), TAU)
			d["node_2d"] = h
			d["name"] = hname
			d["is_toxic"] = is_tox
			d["np"] = _create_nameplate(12)
			d["np_col"] = Color("#E678FF") if is_tox else Color("#C9F7A8")
			d["np_alpha"] = 1.0
			world_3d.add_child(d["root"])
			herb_entries.append(d)

	# 5. 4 Babi Hutan + 4 Ular Berbisa (dengan Bilah HP 2D Tajam di atas kepala!)
	for e in enemies_2d.get_children():
		if e is Node2D:
			var is_boar: bool = e.name.begins_with("Boar")
			var d: Dictionary = builder.build_boar_3d() if is_boar else builder.build_snake_3d()
			if d.has("label") and d["label"] is Label3D:
				(d["label"] as Label3D).visible = false
			if d.has("hp_bar") and d["hp_bar"] is MeshInstance3D:
				(d["hp_bar"] as MeshInstance3D).visible = false
			d["root"].position = Stage01ToonBuilder3D.map_to_3d((e as Node2D).global_position)
			d["node_2d"] = e
			d["is_boar"] = is_boar
			d["np"] = _create_nameplate(12)
			d["hp_2d"] = _create_enemy_hp_bar_2d(68 if is_boar else 56, 8 if is_boar else 7)
			d["np_text"] = "Babi Hutan" if is_boar else "Ular Berbisa"
			d["np_col"] = Color("#FF6363")
			d["hp_ratio_val"] = 1.0
			world_3d.add_child(d["root"])
			enemy_entries.append(d)

	# 6. Panah Penunjuk Sasaran 3D (mengorbit di sekitar kaki tokoh aktif)
	quest_arrow_3d = Node3D.new()
	var cone := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.0
	cm.bottom_radius = 0.24
	cm.height = 0.56
	cm.radial_segments = 4
	cone.mesh = cm
	cone.position = Vector3(0.0, 0.14, 1.05)
	cone.rotation.x = deg_to_rad(90.0)
	cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var amat := StandardMaterial3D.new()
	amat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	amat.albedo_color = Color(1.0, 0.85, 0.22)
	cone.material_override = amat
	quest_arrow_3d.add_child(cone)
	world_3d.add_child(quest_arrow_3d)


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
	_sync_gates_and_torches()
	_sync_quest_arrow()
	_sync_house_occlusion()
	_update_camera_3d(delta)
	_sync_nameplates_2d()
	if "dialogue" in GameManager.modal_sources:
		quest_arrow_3d.hide()
		wira_ring.hide()
		bahula_3d.ring.hide()
		cam_hint_panel.hide()
	if _cam_toast_timer > 0.0:
		_cam_toast_timer -= delta
		if _cam_toast_timer <= 0.0 and cam_hint_panel != null:
			cam_hint_panel.visible = false

	if _auto_shot_mode:
		_step_auto_shots()
	elif _auto_paket3_mode:
		_step_auto_paket3_shots()
	elif _auto_tumbang_mode:
		_step_auto_poles_3b(delta)
	elif _auto_poles3c_mode:
		_step_auto_poles_3c(delta)
	elif _auto_poles3d_mode:
		_step_auto_poles_3d(delta)
	elif _auto_menu_bg_mode:
		_step_auto_menu_bg()
	elif _auto_menu_transisi_mode:
		_step_auto_menu_transisi()
	elif _auto_profile_mode:
		_step_auto_profile(delta)
	elif _auto_combat_test:
		_step_auto_combat_test(delta)


func _sync_wira(delta: float) -> void:
	var target_pos := Stage01ToonBuilder3D.map_to_3d(player_tabib.global_position, 0.0)
	var moved := target_pos.distance_to(wira_last_pos)
	var speed_mps := moved / maxf(delta, 0.0001)
	wira_root.position = target_pos
	wira_last_pos = target_pos

	var is_active := (GameManager.active_character == GameManager.ActiveCharacter.TABIB)
	if wira_ring != null:
		wira_ring.visible = is_active

	var look_v: Vector2 = player_tabib.velocity if player_tabib.velocity.length() > 12.0 else player_tabib.last_move_dir
	if look_v.length() > 0.05:
		var target_yaw := atan2(look_v.x, look_v.y)
		wira_root.rotation.y = lerp_angle(wira_root.rotation.y, target_yaw, 1.0 - exp(-14.0 * delta))

	if wira_inspect_timer > 0.0:
		wira_inspect_timer = maxf(0.0, wira_inspect_timer - delta)
		_play_wira_anim("periksa", 1.0)
	elif speed_mps > 0.35:
		if bool(player_tabib.get("is_sprinting")):
			_play_wira_anim("sprint", clampf(speed_mps / 4.2, 0.85, 2.1))
		else:
			_play_wira_anim("jalan", clampf(speed_mps / 2.8, 0.65, 2.0))
	else:
		_play_wira_anim("diam", 1.0)


func _play_bahula_anim(key: String, speed_scale: float, force_restart: bool = false) -> void:
	if bahula_anim == null or not bahula_anim_map.has(key):
		return
	var tname: String = bahula_anim_map[key]
	if force_restart:
		bahula_anim.stop()
		bahula_anim.play(tname, 0.04)
		bahula_cur_anim = tname
	elif bahula_cur_anim != tname:
		bahula_anim.play(tname, 0.12)
		bahula_cur_anim = tname
	bahula_anim.speed_scale = speed_scale


func _sync_bahula(delta: float) -> void:
	var root: Node3D = bahula_3d["root"]
	var slash: MeshInstance3D = bahula_3d["slash"]
	var ring: MeshInstance3D = bahula_3d["ring"]
	var lbl: Label3D = bahula_3d["label"]

	root.position = Stage01ToonBuilder3D.map_to_3d(player_bahula.global_position, 0.0)
	var fdir: Vector2 = player_bahula.velocity if player_bahula.velocity.length() > 14.0 else player_bahula.facing_dir
	if fdir.length() > 0.05:
		root.rotation.y = lerp_angle(root.rotation.y, atan2(fdir.x, fdir.y), 1.0 - exp(-16.0 * delta))

	var is_active := (GameManager.active_character == GameManager.ActiveCharacter.BAHULA)
	ring.visible = is_active
	var sv2 := player_bahula.get_node_or_null("AttackPivot/SlashVisual") as CanvasItem
	var slash_now := (sv2 != null and sv2.visible)
	slash.visible = slash_now
	if slash_now and not bahula_prev_slash_vis:
		bahula_slash_timer = 0.42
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

	var st_lbl := player_bahula.get_node_or_null("StatusLabel") as Label
	if st_lbl != null:
		lbl.text = "Mpu Bahula\n" + st_lbl.text


func _sync_patients() -> void:
	for d in patient_entries:
		var p2_ref: Variant = d["node_2d"]
		if not is_instance_valid(p2_ref):
			continue
		var p2: Node2D = p2_ref as Node2D
		var cured: bool = bool(p2.get("is_cured"))
		var diag: bool = bool(p2.get("is_diagnosed"))
		var aura: MeshInstance3D = d["aura"]
		var lbl: Label3D = d["label"]
		var pname: String = d["name"]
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
		var h2: Node2D = h2_ref as Node2D
		var ready_h: bool = bool(h2.get("is_ready_to_harvest"))
		var bush: Node3D = d["bush"]
		var lbl: Label3D = d["label"]
		bush.scale = Vector3.ONE if ready_h else Vector3(0.45, 0.22, 0.45)
		var r_ring: MeshInstance3D = d.get("ready_ring", null)
		if r_ring != null:
			r_ring.visible = ready_h
			if ready_h and r_ring.material_override is StandardMaterial3D:
				var pulse := 0.55 + 0.22 * sin(_elapsed * 3.2 + bush.rotation.y)
				(r_ring.material_override as StandardMaterial3D).albedo_color.a = (0.86 if d["is_toxic"] else pulse)
		if d["toxic_ring"] != null:
			(d["toxic_ring"] as MeshInstance3D).visible = ready_h
		var hname: String = d["name"]
		if ready_h:
			d["np_col"] = Color("#E678FF") if d["is_toxic"] else Color("#C9F7A8")
			d["np_alpha"] = 1.0
		else:
			d["np_col"] = Color("#B5AFA6")
			d["np_alpha"] = 0.42


func _sync_enemies(delta: float) -> void:
	for i in range(enemy_entries.size() - 1, -1, -1):
		var d: Dictionary = enemy_entries[i]
		var e2_ref: Variant = d["node_2d"]
		var root_ref: Variant = d["root"]
		# WAJIB cek is_instance_valid() SEBELUM cast ke Node2D agar tidak crash saat musuh kalah (queue_free)!
		if not is_instance_valid(e2_ref):
			if is_instance_valid(root_ref):
				_begin_enemy_collapse(d)
			enemy_entries.remove_at(i)
			continue
		if not is_instance_valid(root_ref):
			enemy_entries.remove_at(i)
			continue
		var e2: Node2D = e2_ref as Node2D
		var root: Node3D = root_ref as Node3D
		root.position = Stage01ToonBuilder3D.map_to_3d(e2.global_position, 0.0)
		d["was_dispersing"] = bool(e2.get("_dispersing")) if "_dispersing" in e2 else false
		var v2: Vector2 = e2.velocity if "velocity" in e2 else Vector2.ZERO
		var look_dir := v2
		if d["is_boar"] and "_state" in e2 and int(e2.get("_state")) == 2 and "_charge_dir" in e2:
			look_dir = e2.get("_charge_dir") as Vector2
		if look_dir.length() > 0.05:
			root.rotation.y = lerp_angle(root.rotation.y, atan2(look_dir.x, look_dir.y), 1.0 - exp(-12.0 * delta))

		var hp: int = int(e2.get("current_hp")) if "current_hp" in e2 else 1
		var max_hp: int = int(e2.get("max_hp")) if "max_hp" in e2 else 1
		var prev_hp: int = int(d.get("prev_hp", max_hp))
		var ratio: float = clampf(float(hp) / float(maxi(1, max_hp)), 0.0, 1.0)
		var trail: float = float(d.get("trail_ratio", ratio))
		var hflash: float = float(d.get("hit_flash", 0.0))
		var recoil: float = float(d.get("recoil_t", 0.0))
		if hp < prev_hp:
			hflash = 1.0
			recoil = 0.16
		d["prev_hp"] = hp
		trail = move_toward(trail, ratio, delta * 0.58)
		hflash = maxf(0.0, hflash - delta * 5.0)
		recoil = maxf(0.0, recoil - delta)
		d["hp_ratio_val"] = ratio
		d["trail_ratio"] = trail
		d["hit_flash"] = hflash
		d["recoil_t"] = recoil

		var hp_mat: ShaderMaterial = d.get("hp_bar_mat", null)
		if hp_mat != null:
			hp_mat.set_shader_parameter("hp_ratio", ratio)
			hp_mat.set_shader_parameter("trail_ratio", maxf(ratio, trail))
			hp_mat.set_shader_parameter("hit_flash", hflash)

		var body_n: Node3D = d["body"]
		var is_stunned: bool = e2.has_method("is_hitstunned") and bool(e2.call("is_hitstunned"))
		if recoil > 0.0:
			var rf: float = recoil / 0.16
			body_n.scale = Vector3(1.0 + rf * 0.13, 1.0 - rf * 0.11, 1.0 + rf * 0.13)
			body_n.rotation.x = -rf * 0.24
		else:
			body_n.scale = Vector3.ONE
			body_n.rotation.x = lerpf(body_n.rotation.x, -0.10 if is_stunned else 0.0, minf(1.0, delta * 14.0))

		var lbl: Label3D = d["label"]
		var e_anim: AnimationPlayer = d.get("anim", null)
		var e_map: Dictionary = d.get("anim_map", {})
		var spd_e: float = v2.length() * PX_TO_M

		if d["is_boar"]:
			var b_state: int = int(e2.get("_state")) if "_state" in e2 else 0
			var ca := e2.get_node_or_null("ChargeAlert") as CanvasItem
			var alerting := (ca != null and ca.visible) or b_state == 2 or b_state == 3
			(d["alert_ring"] as MeshInstance3D).visible = alerting
			d["np_text"] = "Babi Hutan"
			d["np_col"] = Color("#FF9E44") if alerting else Color("#FF6363")
			var target_b: String = "diam"
			var b_spd: float = 1.0
			if b_state == 2:
				target_b = "ancang"
				b_spd = 1.45
			elif b_state == 3:
				target_b = "seruduk"
				b_spd = 1.65
			elif spd_e > 0.25:
				target_b = "jalan"
				b_spd = clampf(spd_e / 1.8, 0.85, 2.0)
			if e_anim != null and e_map.has(target_b):
				if String(d.get("cur_anim", "")) != target_b:
					e_anim.play(e_map[target_b], 0.10)
					d["cur_anim"] = target_b
				e_anim.speed_scale = b_spd
		else:
			d["np_text"] = "Ular Berbisa"
			d["np_col"] = Color("#FF6363")
			var target_s: String = "melata" if spd_e > 0.20 else "diam"
			var s_spd: float = clampf(spd_e / 2.2, 0.90, 2.1) if target_s == "melata" else 1.0
			if player_bahula != null and is_instance_valid(player_bahula):
				var dist_b: float = e2.global_position.distance_to(player_bahula.global_position)
				if dist_b < 96.0 and GameManager.active_character == GameManager.ActiveCharacter.BAHULA:
					target_s = "patuk"
					s_spd = 1.35
			if e_anim != null and e_map.has(target_s):
				if String(d.get("cur_anim", "")) != target_s:
					e_anim.play(e_map[target_s], 0.12)
					d["cur_anim"] = target_s
				e_anim.speed_scale = s_spd
			elif e_anim == null:
				body_n.rotation.y = sin(_elapsed * 7.5 + float(i)) * 0.22


func _begin_enemy_collapse(d: Dictionary) -> void:
	# Saat musuh mati, jangan langsung hilang: jalankan state tumbang (tergeletak) lalu memudar perlahan!
	if d.has("alert_ring") and is_instance_valid(d["alert_ring"]):
		(d["alert_ring"] as MeshInstance3D).visible = false
	var hp_mat: ShaderMaterial = d.get("hp_bar_mat", null)
	if hp_mat != null:
		hp_mat.set_shader_parameter("hp_ratio", 0.0)
		hp_mat.set_shader_parameter("trail_ratio", 0.0)
		hp_mat.set_shader_parameter("hit_flash", 1.0)
	d["hp_ratio_val"] = 0.0
	d["trail_ratio"] = 0.0
	d["hit_flash"] = 1.0
	var body_n: Node3D = d.get("body", null)
	if body_n != null and is_instance_valid(body_n):
		body_n.scale = Vector3.ONE
	var e_anim: AnimationPlayer = d.get("anim", null)
	if e_anim != null and is_instance_valid(e_anim):
		e_anim.pause()
	var root_n: Node3D = d["root"] as Node3D
	d["death_t"] = 0.0
	d["base_y"] = root_n.position.y
	d["hold_end"] = 0.35 if bool(d.get("was_dispersing", false)) else 1.55
	d["fade_end"] = 1.10 if bool(d.get("was_dispersing", false)) else 2.70
	dying_enemies.append(d)


func _sync_dying_enemies(delta: float) -> void:
	for i in range(dying_enemies.size() - 1, -1, -1):
		var d: Dictionary = dying_enemies[i]
		var root_ref: Variant = d["root"]
		if not is_instance_valid(root_ref):
			dying_enemies.remove_at(i)
			continue
		var root_n: Node3D = root_ref as Node3D
		var t: float = float(d["death_t"]) + delta
		d["death_t"] = t
		var hold_end: float = float(d["hold_end"])
		var fade_end: float = float(d["fade_end"])

		# Jatuhkan tubuh musuh menyamping secara tegas di atas pusat bayangan (tergeletak alami + pantulan kecil!)
		var body_n: Node3D = d["body"]
		if body_n != null and is_instance_valid(body_n):
			var fall_p: float = clampf(t / 0.34, 0.0, 1.0)
			var ease_p: float = 1.0 - pow(1.0 - fall_p, 2.3)
			var bounce: float = sin(clampf((t - 0.30) / 0.24, 0.0, 1.0) * PI) * 0.06 if (t > 0.30 and t < 0.54) else 0.0
			if bool(d.get("is_boar", false)):
				# Babi Hutan roboh rata menyamping 86° tepat di atas bayangan tanah (kaki terentang samping!)
				body_n.rotation.z = deg_to_rad(86.0 * ease_p)
				body_n.position = Vector3(0.46 * ease_p, 0.28 * ease_p + bounce, 0.0)
			else:
				# Ular Berbisa ambruk lunglai ke samping & tudung rebah rata di tanah!
				body_n.rotation.z = deg_to_rad(82.0 * ease_p)
				body_n.scale = Vector3(1.0 + 0.10 * ease_p, 1.0 - 0.45 * ease_p, 1.0 + 0.08 * ease_p)
				body_n.position = Vector3(0.24 * ease_p, 0.14 * ease_p + bounce * 0.5, 0.0)

		# Pudarkan hitbar & teks "Tumbang" halus dalam 0.45 detik pertama
		var ui_alpha: float = clampf(1.0 - (t / 0.45), 0.0, 1.0)
		var hp_mat: ShaderMaterial = d.get("hp_bar_mat", null)
		if hp_mat != null:
			hp_mat.set_shader_parameter("bar_alpha", ui_alpha)
			if ui_alpha <= 0.01 and is_instance_valid(d.get("hp_bar", null)):
				(d["hp_bar"] as MeshInstance3D).visible = false
		var lbl: Label3D = d.get("label", null)
		if lbl != null and is_instance_valid(lbl):
			lbl.modulate.a = ui_alpha
			if ui_alpha <= 0.01:
				lbl.visible = false

		# Setelah tergeletak tenang sampai `hold_end`, perlahan memudar (dither dissolve) & turun halus!
		if t > hold_end:
			var f_prog: float = clampf((t - hold_end) / maxf(0.1, fade_end - hold_end), 0.0, 1.0)
			var alpha_rem: float = 1.0 - f_prog
			var mats: Array[ShaderMaterial] = d.get("mats", [])
			builder.set_materials_dissolve(mats, alpha_rem)
			root_n.position.y = float(d["base_y"]) - f_prog * 0.14
			var sh_d: MeshInstance3D = d.get("shadow_disc", null)
			if sh_d != null and is_instance_valid(sh_d) and sh_d.material_override is StandardMaterial3D:
				(sh_d.material_override as StandardMaterial3D).albedo_color.a = 0.40 * alpha_rem

		if t >= fade_end:
			var np_d: Dictionary = d.get("np", {})
			if np_d.has("label") and is_instance_valid(np_d["label"]):
				(np_d["label"] as Control).queue_free()
			var hp_d: Dictionary = d.get("hp_2d", {})
			if hp_d.has("root") and is_instance_valid(hp_d["root"]):
				(hp_d["root"] as Control).queue_free()
			root_n.queue_free()
			dying_enemies.remove_at(i)


func _sync_gates_and_torches() -> void:
	for idx in range(torch_lights.size()):
		var tl := torch_lights[idx]
		if is_instance_valid(tl):
			tl.light_energy = 1.15 + 0.16 * sin(_elapsed * 7.2 + float(idx) * 1.7)

	if village_gate_3d.has("mist_mat") and (village_gate_3d["mist"] as MeshInstance3D).visible:
		(village_gate_3d["mist_mat"] as StandardMaterial3D).albedo_color.a = 0.42 + 0.16 * sin(_elapsed * 2.6)

	if north_gate_3d.has("veil_mat"):
		var unlocked := bool(north_gate_2d.get("is_unlocked"))
		var vmat: StandardMaterial3D = north_gate_3d["veil_mat"]
		var lbl: Label3D = north_gate_3d["label"]
		if unlocked:
			vmat.albedo_color = Color(0.24, 0.92, 0.48, 0.48 + 0.24 * sin(_elapsed * 4.0))
			lbl.text = "GERBANG UTARA TERBUKA — Tekan [E]!"
			lbl.modulate = Color(0.62, 1.0, 0.68)
		else:
			vmat.albedo_color = Color(0.55, 0.20, 0.72, 0.45 + 0.18 * sin(_elapsed * 2.5))
			lbl.text = "GERBANG UTARA (%d/%d Pasien)" % [GameManager.cured_patients, GameManager.total_patients]


func _sync_quest_arrow() -> void:
	if quest_arrow_3d == null:
		return
	var active_2d := player_tabib if GameManager.active_character == GameManager.ActiveCharacter.TABIB else player_bahula
	var from_3d := Stage01ToonBuilder3D.map_to_3d(active_2d.global_position, 0.0)
	quest_arrow_3d.position = from_3d

	var best_pos := Vector2.ZERO
	var best_dist := INF
	for d in patient_entries:
		var p2_ref: Variant = d["node_2d"]
		if is_instance_valid(p2_ref):
			var p2: Node2D = p2_ref as Node2D
			if not bool(p2.get("is_cured")):
				var dist := active_2d.global_position.distance_to(p2.global_position)
				if dist < best_dist:
					best_dist = dist
					best_pos = p2.global_position
	if best_dist == INF and is_instance_valid(north_gate_2d):
		best_pos = north_gate_2d.global_position
		best_dist = active_2d.global_position.distance_to(best_pos)

	quest_arrow_3d.visible = (best_dist > 110.0)
	if quest_arrow_3d.visible:
		var dir2 := best_pos - active_2d.global_position
		quest_arrow_3d.rotation.y = atan2(dir2.x, dir2.y)


func _sync_house_occlusion() -> void:
	# Bila tokoh aktif berdiri tepat di belakang atap rumah (sisi Barat-Laut dari kamera Tenggara),
	# sembunyikan atap sementara agar Wira/Bahula selalu terlihat jelas!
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
		# Hanya sembunyikan atap saat tokoh benar-benar berjalan tepat di balik dinding utara rumah
		var behind := (dz < -sz.y * 0.38 and dz > -(sz.y * 0.5 + 2.10) and dx > -(sz.x * 0.5 + 1.55) and dx < (sz.x * 0.5 + 0.20))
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


func _init_nameplate_layer() -> void:
	nameplate_layer = CanvasLayer.new()
	nameplate_layer.name = "PapanNama2D"
	nameplate_layer.layer = 5
	add_child(nameplate_layer)
	_name_font = SystemFont.new()
	_name_font.font_names = PackedStringArray(["Segoe UI Semibold", "Segoe UI", "Noto Sans", "sans-serif"])
	_name_font.font_weight = 600


func _create_nameplate(font_px: int = 13) -> Dictionary:
	# Teks nama murni melayang tanpa kotak (tepi tinta tebal + bayangan lembut agar tajam di segala zoom!)
	var lbl := Label.new()
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.visible = false
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _name_font != null:
		lbl.add_theme_font_override("font", _name_font)
	lbl.add_theme_font_size_override("font_size", font_px)
	lbl.add_theme_color_override("font_color", Color("#F7F2E4"))
	lbl.add_theme_color_override("font_outline_color", Color(0.07, 0.04, 0.03, 0.96))
	lbl.add_theme_constant_override("outline_size", 5)
	lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.72))
	lbl.add_theme_constant_override("shadow_offset_x", 0)
	lbl.add_theme_constant_override("shadow_offset_y", 2)
	lbl.add_theme_constant_override("shadow_outline_size", 2)
	if nameplate_layer != null:
		nameplate_layer.add_child(lbl)
	return {"label": lbl}


func _create_enemy_hp_bar_2d(bar_w: int = 66, bar_h: int = 8) -> Dictionary:
	# Bilah Hit Point 2D tajam di atas kepala musuh (konsisten di segala zoom + jejak kuning kerusakan!)
	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.custom_minimum_size = Vector2(bar_w, bar_h)
	root.size = Vector2(bar_w, bar_h)
	root.visible = false

	var outer := ColorRect.new()
	outer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outer.set_anchors_preset(Control.PRESET_FULL_RECT)
	outer.color = Color("#160E0B")
	root.add_child(outer)

	var frame := ColorRect.new()
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.position = Vector2(1, 1)
	frame.size = Vector2(bar_w - 2, bar_h - 2)
	frame.color = Color("#C29E56")
	root.add_child(frame)

	var track := ColorRect.new()
	track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track.position = Vector2(2, 2)
	track.size = Vector2(bar_w - 4, bar_h - 4)
	track.color = Color("#2C1313")
	root.add_child(track)

	var inner_w: float = float(bar_w - 4)
	var inner_h: float = float(bar_h - 4)

	var trail := ColorRect.new()
	trail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	trail.position = Vector2(2, 2)
	trail.size = Vector2(inner_w, inner_h)
	trail.color = Color("#F5C953")
	root.add_child(trail)

	var fill := ColorRect.new()
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fill.position = Vector2(2, 2)
	fill.size = Vector2(inner_w, inner_h)
	fill.color = Color("#E23C36")
	root.add_child(fill)

	var shine := ColorRect.new()
	shine.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shine.position = Vector2(2, 2)
	shine.size = Vector2(inner_w, 1.0)
	shine.color = Color(1.0, 0.94, 0.86, 0.28)
	root.add_child(shine)

	if nameplate_layer != null:
		nameplate_layer.add_child(root)
	return {"root": root, "trail": trail, "fill": fill, "shine": shine, "inner_w": inner_w, "w": float(bar_w), "h": float(bar_h)}


func _place_nameplate(np: Dictionary, world_pos: Vector3, text: String, text_col: Color, placed_rects: Array[Rect2], show_ui: bool = true, alpha: float = 1.0, extra_y_px: float = 0.0) -> void:
	if np.is_empty() or not np.has("label"):
		return
	var lbl: Label = np["label"] as Label
	if not is_instance_valid(lbl):
		return
	if not show_ui or alpha <= 0.02 or cam_3d == null or cam_3d.is_position_behind(world_pos):
		lbl.visible = false
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var scr: Vector2 = cam_3d.unproject_position(world_pos)
	if scr.x < 36.0 or scr.x > vp.x - 36.0 or scr.y < 76.0 or scr.y > vp.y - 68.0:
		lbl.visible = false
		return
	if lbl.text != text:
		lbl.text = text
		lbl.reset_size()
	lbl.add_theme_color_override("font_color", text_col)
	lbl.modulate.a = alpha
	var sz: Vector2 = lbl.get_combined_minimum_size()
	var px: float = roundf(scr.x - sz.x * 0.5)
	var py: float = roundf(scr.y - sz.y - extra_y_px)
	var r := Rect2(px, py, sz.x, sz.y)
	for _iter in range(4):
		var hit_any: bool = false
		for prev in placed_rects:
			if r.intersects(prev.grow(2.0)):
				py = roundf(prev.position.y - sz.y - 3.0)
				r = Rect2(px, py, sz.x, sz.y)
				hit_any = true
				break
		if not hit_any:
			break
	if py < 66.0:
		lbl.visible = false
		return
	lbl.position = Vector2(px, py)
	lbl.visible = true
	placed_rects.append(r)


func _place_enemy_hp_bar_2d(hp_d: Dictionary, world_pos: Vector3, hp_ratio: float, trail_ratio: float, hit_flash: float, placed_rects: Array[Rect2], show_ui: bool = true, alpha: float = 1.0) -> bool:
	if hp_d.is_empty() or not hp_d.has("root"):
		return false
	var root: Control = hp_d["root"] as Control
	if not is_instance_valid(root):
		return false
	if not show_ui or alpha <= 0.02 or cam_3d == null or cam_3d.is_position_behind(world_pos):
		root.visible = false
		return false
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var scr: Vector2 = cam_3d.unproject_position(world_pos)
	if scr.x < 44.0 or scr.x > vp.x - 44.0 or scr.y < 104.0 or scr.y > vp.y - 76.0:
		root.visible = false
		return false
	# Hindari menabrak area Minimap pojok kanan atas
	if scr.x > vp.x - 196.0 and scr.y < 258.0:
		root.visible = false
		return false
	var bw: float = float(hp_d["w"])
	var bh: float = float(hp_d["h"])
	var iw: float = float(hp_d["inner_w"])
	var fill_w: float = clampf(hp_ratio, 0.0, 1.0) * iw
	var trail_w: float = clampf(maxf(hp_ratio, trail_ratio), 0.0, 1.0) * iw
	(hp_d["trail"] as ColorRect).size.x = trail_w
	var fill_r: ColorRect = hp_d["fill"] as ColorRect
	fill_r.size.x = fill_w
	fill_r.color = Color("#E23C36").lerp(Color(1.0, 0.96, 0.88), clampf(hit_flash * 0.85, 0.0, 0.85))
	(hp_d["shine"] as ColorRect).size.x = fill_w
	root.modulate.a = alpha
	var px: float = roundf(scr.x - bw * 0.5)
	var py: float = roundf(scr.y - bh)
	root.position = Vector2(px, py)
	root.visible = true
	placed_rects.append(Rect2(px, py, bw, bh))
	return true


func _sync_nameplates_2d() -> void:
	if nameplate_layer == null:
		return
	var blocked: bool = GameManager.is_gameplay_blocked()
	nameplate_layer.visible = not blocked and (sim_2d.game_hud.desk == null or sim_2d.game_hud.desk.setting("markers"))
	if blocked:
		return

	var focus_3d: Vector3 = Stage01ToonBuilder3D.map_to_3d(proxy_cam_2d.global_position, 0.0)
	var wira_active: bool = (GameManager.active_character == GameManager.ActiveCharacter.TABIB)
	var placed_rects: Array[Rect2] = []

	# Kode warna semantik tanpa kotak & tanpa teks status:
	# Hijau = Aktif dimainkan | Biru = Sekutu | Putih = NPC Sehat/Sembuh | Ungu = Sakit | Kuning = Terdiagnosa | Merah = Musuh
	const COL_ACTIVE := Color("#7CFF9E")
	const COL_ALLY := Color("#75C8FF")

	# 1. Tabib Wira
	if wira_root != null:
		_place_nameplate(wira_np, wira_root.position + Vector3(0.0, 2.22, 0.0), "Tabib Wira", COL_ACTIVE if wira_active else COL_ALLY, placed_rects, true, 1.0)

	# 2. Mpu Bahula
	if bahula_3d.has("root"):
		var b_root: Node3D = bahula_3d["root"] as Node3D
		_place_nameplate(bahula_np, b_root.position + Vector3(0.0, 2.34, 0.0), "Mpu Bahula", COL_ACTIVE if not wira_active else COL_ALLY, placed_rects, true, 1.0)

	# 3. 4 Warga Pasien (nama saja — warna membedakan Ungu=Sakit, Kuning=Sudah Dicek, Putih=Sembuh)
	for d in patient_entries:
		var r: Node3D = d["root"] as Node3D
		_place_nameplate(
			d.get("np", {}),
			r.position + Vector3(0.0, 2.24, 0.0),
			String(d.get("name", "")),
			Color(d.get("np_col", Color("#EA8CFF"))),
			placed_rects,
			true
		)

	# 4. Musuh hidup: Bilah HP 2D tajam di atas kepala + Nama Merah tepat di atas bilah HP!
	for d in enemy_entries:
		var r: Node3D = d["root"] as Node3D
		var in_range: bool = r.position.distance_to(focus_3d) < 23.0
		var h_bar: float = 1.66 if bool(d.get("is_boar", false)) else 1.24
		var bar_pos := r.position + Vector3(0.0, h_bar, 0.0)
		var bar_ok: bool = _place_enemy_hp_bar_2d(
			d.get("hp_2d", {}),
			bar_pos,
			float(d.get("hp_ratio_val", 1.0)),
			float(d.get("trail_ratio", 1.0)),
			float(d.get("hit_flash", 0.0)),
			placed_rects,
			in_range
		)
		_place_nameplate(
			d.get("np", {}),
			bar_pos,
			String(d.get("np_text", "Musuh")),
			Color(d.get("np_col", Color("#FF6363"))),
			placed_rects,
			bar_ok,
			1.0,
			11.0
		)

	# 5. Musuh Tumbang (bilah HP & nama merah memudar halus tanpa teks tambahan)
	for d in dying_enemies:
		var r: Node3D = d["root"] as Node3D
		var ui_alpha: float = clampf(1.0 - (float(d.get("death_t", 0.0)) / 0.45), 0.0, 1.0)
		var bar_pos := r.position + Vector3(0.0, 1.22, 0.0)
		var bar_ok: bool = _place_enemy_hp_bar_2d(d.get("hp_2d", {}), bar_pos, 0.0, 0.0, 0.0, placed_rects, ui_alpha > 0.02, ui_alpha)
		_place_nameplate(d.get("np", {}), bar_pos, String(d.get("np_text", "Musuh")), Color("#FF6363"), placed_rects, bar_ok, ui_alpha, 11.0)

	# 6. 15 Titik Herbal (nama bersih tanpa kotak saat dekat kamera)
	for d in herb_entries:
		var r: Node3D = d["root"] as Node3D
		var dist_h: float = r.position.distance_to(focus_3d)
		_place_nameplate(
			d.get("np", {}),
			r.position + Vector3(0.0, 1.22, 0.0),
			String(d.get("name", "")),
			Color(d.get("np_col", Color("#C9F7A8"))),
			placed_rects,
			dist_h < 22.0,
			float(d.get("np_alpha", 1.0))
		)

	# 7. Papan Petunjuk (teks ringkas tanpa kotak saat dekat)
	for sp in signpost_entries:
		var p3: Vector3 = sp["pos"] as Vector3
		_place_nameplate(sp["np"], p3 + Vector3(0.0, 1.62, 0.0), String(sp["text"]), Color("#F5E6C4"), placed_rects, p3.distance_to(focus_3d) < 16.0)

	# 8. Gerbang Utara (Candi Bentar)
	if north_gate_3d.has("root") and north_gate_2d != null:
		var ng_root: Node3D = north_gate_3d["root"] as Node3D
		var unlocked: bool = bool(north_gate_2d.get("is_unlocked"))
		_place_nameplate(
			north_gate_np,
			ng_root.position + Vector3(0.0, 3.65, 0.0),
			"Gerbang Utara",
			Color("#7CFF9E") if unlocked else Color("#D9A8FF"),
			placed_rects,
			ng_root.position.distance_to(focus_3d) < 26.0
		)


func set_camera_preset(preset_id: int) -> void:
	active_preset = clampi(preset_id, 1, 3)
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
	if village_gate_3d.has("mist"):
		(village_gate_3d["mist"] as MeshInstance3D).visible = false


func _apply_wasd_mode() -> void:
	if player_tabib == null or player_bahula == null:
		return
	if wasd_follow_road:
		# Lurus mengikuti jalan & mata angin Minimap (W=Utara ↗, A=Barat ↖, D=Timur ↘, S=Selatan ↙)
		player_tabib.set_meta(&"input_to_world", Transform2D.IDENTITY)
		player_bahula.set_meta(&"input_to_world", Transform2D.IDENTITY)
	else:
		# Mengikuti sumbu layar monitor (W=lurus atas ↑, D=lurus kanan →)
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


func _step_auto_shots() -> void:
	_auto_frame += 1
	var base := ProjectSettings.globalize_path("res://docs/studi_blender_jalur1/stage1_3d_bukti")
	if _auto_frame == 18:
		_save_shot(base.path_join("01_desa_awal_15pct.png"))
	elif _auto_frame == 28:
		# Pindah dekat Pak Kartono + zoom-in 18%
		player_tabib.global_position = Vector2(1060, 3035)
		proxy_cam_2d.global_position = player_tabib.global_position
		active_preset = 3
		wira_inspect_timer = 1.0
		_update_hint_label()
	elif _auto_frame == 38:
		_save_shot(base.path_join("02_kartono_18pct_periksa.png"))
	elif _auto_frame == 48:
		# Tinjau Mbok Sari (wanita kemben/kain GLB) di rumah barat pada 18%!
		active_preset = 3
		player_tabib.global_position = Vector2(735, 3335)
		proxy_cam_2d.global_position = player_tabib.global_position
		_update_hint_label()
	elif _auto_frame == 58:
		_save_shot(base.path_join("03_gerbang_desa_kabut.png"))
	elif _auto_frame == 68:
		# Tinjau Mpu Bahula GLB + Potret HUD Bahula baru saat menebas di Hutan Jembatan!
		active_preset = 3
		GameManager.active_character = GameManager.ActiveCharacter.BAHULA
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.BAHULA)
		player_bahula.global_position = Vector2(2365, 2080)
		player_bahula.facing_dir = Vector2(0.8, 0.5).normalized()
		proxy_cam_2d._active_target = player_bahula
		proxy_cam_2d.global_position = player_bahula.global_position
		_play_bahula_anim("tebas", 1.0, true)
		_update_hint_label()
	elif _auto_frame == 74:
		_save_shot(base.path_join("04_hutan_jembatan_sungai.png"))
	elif _auto_frame == 82:
		# Tinjau Balai Desa (House05) & Gerbang Desa pada skala 15% Ravenswatch!
		active_preset = 2
		GameManager.active_character = GameManager.ActiveCharacter.TABIB
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.TABIB)
		player_tabib.global_position = Vector2(1435, 3765)
		proxy_cam_2d._active_target = player_tabib
		proxy_cam_2d.global_position = player_tabib.global_position
		_update_hint_label()
	elif _auto_frame == 92:
		_save_shot(base.path_join("05_balai_dan_lingkungan_desa.png"))
	elif _auto_frame == 100:
		print("STAGE1_3D_TEST_DONE")
		get_tree().quit(0)


func _step_auto_paket3_shots() -> void:
	_auto_frame += 1
	var base := _auto_paket3_out
	if _auto_frame == 10:
		# 1. Babi Hutan + Herbal Jahe Merah di Rumpun Bambu (18% close-up)
		active_preset = 3
		GameManager.active_character = GameManager.ActiveCharacter.BAHULA
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.BAHULA)
		player_bahula.global_position = Vector2(495, 1745)
		player_bahula.facing_dir = Vector2(0.8, 0.2).normalized()
		proxy_cam_2d._active_target = player_bahula
		proxy_cam_2d.global_position = Vector2(525, 1735)
		_update_hint_label()
	elif _auto_frame == 20:
		_save_shot(base.path_join("01_babi_hutan_bambu.png"))
	elif _auto_frame == 28:
		# 2. Ular Berbisa + Herbal Meniran dekat Sungai (18% close-up)
		active_preset = 3
		player_bahula.global_position = Vector2(2680, 1930)
		player_bahula.facing_dir = Vector2(0.7, -0.4).normalized()
		proxy_cam_2d.global_position = Vector2(2760, 1940)
		_update_hint_label()
	elif _auto_frame == 38:
		_save_shot(base.path_join("02_ular_sungai_herbal.png"))
	elif _auto_frame == 46:
		# 3. Gerbang Desa & Tabir Kabut Teluh (15% Ravenswatch)
		active_preset = 2
		GameManager.active_character = GameManager.ActiveCharacter.TABIB
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.TABIB)
		player_tabib.global_position = Vector2(1600, 2735)
		proxy_cam_2d._active_target = player_tabib
		proxy_cam_2d.global_position = Vector2(1600, 2670)
		_update_hint_label()
	elif _auto_frame == 56:
		_save_shot(base.path_join("03_gerbang_desa_kabut.png"))
	elif _auto_frame == 64:
		# 4. Gapura Candi Bentar Utara (15% Ravenswatch)
		active_preset = 2
		GameManager.active_character = GameManager.ActiveCharacter.BAHULA
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.BAHULA)
		player_bahula.global_position = Vector2(1600, 410)
		proxy_cam_2d._active_target = player_bahula
		proxy_cam_2d.global_position = Vector2(1600, 310)
		_update_hint_label()
	elif _auto_frame == 74:
		_save_shot(base.path_join("04_gapura_candi_bentar.png"))
	elif _auto_frame == 82:
		# 5. Herbal Kecubung Beracun (!TOKSIK) + Babi Hutan Sarang Timur (18% close-up)
		active_preset = 3
		player_bahula.global_position = Vector2(2690, 685)
		proxy_cam_2d.global_position = Vector2(2690, 695)
		_update_hint_label()
	elif _auto_frame == 92:
		_save_shot(base.path_join("05_kecubung_toksik_dan_sarang.png"))
	elif _auto_frame == 100:
		print("PAKET3_SHOTS_DONE")
		get_tree().quit(0)


func _step_auto_poles_3b(delta: float) -> void:
	_tumbang_timer += delta
	var base := _auto_tumbang_out
	if _tumbang_stage == 0 and _tumbang_timer >= 0.30:
		# 1. Desa Awal 15% (bukti rumput 3D bergoyang + cahaya matahari sore + tekstur Rev 3!)
		_save_shot(base.path_join("01_desa_awal_poles3b.png"))
		# Pindah ke Hutan & Jembatan Sungai 18%
		active_preset = 3
		GameManager.active_character = GameManager.ActiveCharacter.BAHULA
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.BAHULA)
		player_bahula.global_position = Vector2(2680, 1930)
		player_bahula.facing_dir = Vector2(0.7, -0.4).normalized()
		proxy_cam_2d._active_target = player_bahula
		proxy_cam_2d.global_position = Vector2(2745, 1935)
		_update_hint_label()
		_tumbang_stage = 1
	elif _tumbang_stage == 1 and _tumbang_timer >= 0.65:
		# 2. Hutan, Sungai, Jembatan, Rumput 3D & Hitbar Ular Berbisa!
		_save_shot(base.path_join("02_sungai_ular_hitbar.png"))
		# Pindah ke Babi Hutan 01 untuk uji hitbar + animasi Tumbang + memudar perlahan!
		for d in enemy_entries:
			if d["is_boar"] and is_instance_valid(d["node_2d"]):
				var b: Node2D = d["node_2d"] as Node2D
				player_bahula.global_position = b.global_position + Vector2(-42.0, 10.0)
				player_bahula.facing_dir = Vector2(1.0, -0.2).normalized()
				proxy_cam_2d.global_position = b.global_position + Vector2(-10.0, 0.0)
				break
		_tumbang_stage = 2
	elif _tumbang_stage == 2 and _tumbang_timer >= 0.95:
		# Serang Babi Hutan 2 kali agar HP berkurang ~50% (bukti Hitbar + jejak kuning!)
		for d in enemy_entries:
			if d["is_boar"] and is_instance_valid(d["node_2d"]):
				var b: Node2D = d["node_2d"] as Node2D
				b.call("take_damage", 24, Vector2.RIGHT)
				proxy_cam_2d.global_position = b.global_position
				break
		_tumbang_stage = 3
	elif _tumbang_stage == 3 and _tumbang_timer >= 1.18:
		# 3. Tangkap bukti Hitbar berkurang (~52% merah + jejak kuning kerusakan!)
		_save_shot(base.path_join("03_babi_hitbar_aktif.png"))
		# Tebasan penutup -> Babi Hutan mati dan masuk state TUMBANG (tergeletak)!
		for d in enemy_entries:
			if d["is_boar"] and is_instance_valid(d["node_2d"]):
				var b: Node2D = d["node_2d"] as Node2D
				b.call("take_damage", 40, Vector2.RIGHT)
				break
		_tumbang_stage = 4
	elif _tumbang_stage == 4 and _tumbang_timer >= 2.00:
		# 4. Tangkap bukti Babi Hutan TERGELETAK (Tumbang diam di tanah, ~0.82s setelah mati!)
		_save_shot(base.path_join("04_babi_tumbang_tergeletak.png"))
		_tumbang_stage = 5
	elif _tumbang_stage == 5 and _tumbang_timer >= 3.25:
		# 5. Tangkap bukti Babi Hutan MEMUDAR PERLAHAN (~2.07s setelah mati, tengah dither dissolve!)
		_save_shot(base.path_join("05_babi_memudar_perlahan.png"))
		_tumbang_stage = 6
	elif _tumbang_stage == 6 and _tumbang_timer >= 4.25:
		print("POLES_3B_DONE | dying_remaining=", dying_enemies.size())
		get_tree().quit(0)


func _step_auto_poles_3c(delta: float) -> void:
	_poles3c_timer += delta
	var base := _auto_poles3c_out
	var lontar_ui: Node = sim_2d.get_node_or_null("LontarUsadaUI")
	var alchemy_ui: Node = sim_2d.get_node_or_null("AlchemyTableUI")
	if _poles3c_stage == 0 and _poles3c_timer >= 0.25:
		# 1. Zoom-out penuh (12% + scroll out 1.38x) di pekarangan barat desa (Wira, Bahula, Kartono, Sari, Daun Sirih Desa)
		active_preset = 1
		zoom_mult = 1.38
		player_tabib.global_position = Vector2(920, 3230)
		player_bahula.global_position = Vector2(1010, 3260)
		proxy_cam_2d.global_position = Vector2(920, 3220)
		_update_hint_label()
		_poles3c_stage = 1
	elif _poles3c_stage == 1 and _poles3c_timer >= 0.55:
		_save_shot(base.path_join("01_zoomout_nama_karakter.png"))
		# 2. Cek Daun Sirih Hijau di Hutan Rumpun Bambu (1040, 1720) pada 15%
		active_preset = 2
		zoom_mult = 1.0
		GameManager.active_character = GameManager.ActiveCharacter.BAHULA
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.BAHULA)
		player_bahula.global_position = Vector2(1090, 1790)
		proxy_cam_2d._active_target = player_bahula
		proxy_cam_2d.global_position = Vector2(1040, 1745)
		_update_hint_label()
		_poles3c_stage = 2
	elif _poles3c_stage == 2 and _poles3c_timer >= 0.85:
		_save_shot(base.path_join("02_daun_sirih_bambu.png"))
		# 3. Buka Buku Lontar Usada [L] Tab 1 fokus pada Daun Sirih Hijau
		GameManager.active_character = GameManager.ActiveCharacter.TABIB
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.TABIB)
		GameManager.add_herb("daun_sirih", 2, false)
		GameManager.add_herb("jahe_merah", 2, false)
		GameManager.add_herb("biji_kecubung", 1, false)
		if lontar_ui != null:
			lontar_ui.set("_selected_herb_id", "daun_sirih")
			lontar_ui.call("open_lontar", 0)
		_poles3c_stage = 3
	elif _poles3c_stage == 3 and _poles3c_timer >= 1.15:
		_save_shot(base.path_join("03_buku_lontar_herbal.png"))
		# 4. Pindah ke Tab 2 Buku Lontar (Gejala Batuk Kabut & Resep)
		if lontar_ui != null:
			lontar_ui.set("_selected_symptom_id", "batuk_kabut")
			if lontar_ui.has_method("select_tab"):
				lontar_ui.call("select_tab", 1)
			elif "_tab_container" in lontar_ui and lontar_ui.get("_tab_container") != null:
				(lontar_ui.get("_tab_container") as TabContainer).current_tab = 1
		_poles3c_stage = 4
	elif _poles3c_stage == 4 and _poles3c_timer >= 1.45:
		_save_shot(base.path_join("04_buku_lontar_gejala.png"))
		# 5. Tutup Lontar, diagnosa Pak Kartono & Mbok Sari, lalu buka Kuali Portabel [R] dengan 2 bahan terpilih!
		if lontar_ui != null:
			lontar_ui.call("close_lontar")
		GameManager.register_patient_diagnosed("patient_1", "Pak Kartono", ["demam_panas", "mual_perut"])
		GameManager.register_patient_diagnosed("patient_2", "Mbok Sari", ["batuk_kabut", "luka_ruam"])
		if alchemy_ui != null:
			alchemy_ui.call("open_alchemy")
			var slots: Array[String] = ["daun_sirih", "kunyit"]
			alchemy_ui.set("_selected_slots", slots)
			alchemy_ui.call("_refresh_all")
		_poles3c_stage = 5
	elif _poles3c_stage == 5 and _poles3c_timer >= 1.75:
		_save_shot(base.path_join("05_kuali_portabel_R.png"))
		print("POLES_3C_SHOTS_DONE | herbs_in_stage=", herb_entries.size())
		get_tree().quit(0)


func _step_auto_poles_3d(delta: float) -> void:
	_poles3d_timer += delta
	var base := _auto_poles3d_out
	var hud: Node = sim_2d.get_node_or_null("GameHUD")
	if _poles3d_stage == 0 and _poles3d_timer >= 0.25:
		# 1. Desa Zoom-Out (12% x 1.38): uji semua 5 warna nama sekaligus tanpa kotak & HUD super bersih!
		# Pak Kartono -> Sembuh (Putih), Mbok Sari -> Terdiagnosa (Kuning Emas), Nyi Warni -> Sakit belum dicek (Ungu)
		for d in patient_entries:
			var p2: Node2D = d["node_2d"] as Node2D
			var pid: String = String(p2.get("patient_id"))
			if pid == "patient_1":
				p2.set("is_cured", true)
				p2.set("is_diagnosed", true)
			elif pid == "patient_2":
				p2.set("is_diagnosed", true)
				GameManager.register_patient_diagnosed("patient_2", "Mbok Sari", ["batuk_kabut", "luka_ruam"])
		active_preset = 1
		zoom_mult = 1.38
		player_tabib.global_position = Vector2(920, 3230)
		player_bahula.global_position = Vector2(1010, 3260)
		proxy_cam_2d.global_position = Vector2(920, 3220)
		if hud != null and hud.has_method("set_drawers_state"):
			hud.call("set_drawers_state", false, false, true)
		_poles3d_stage = 1
	elif _poles3d_stage == 1 and _poles3d_timer >= 0.55:
		_save_shot(base.path_join("01_desa_hud_minimalis_dan_warna_nama.png"))
		# 2. Hutan & Tempur: Bahula aktif (Hijau) menebas Babi Hutan (Merah + Bilah HP 2D tajam + jejak kuning!)
		active_preset = 2
		zoom_mult = 1.10
		GameManager.active_character = GameManager.ActiveCharacter.BAHULA
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.BAHULA)
		for d in enemy_entries:
			if d["is_boar"] and is_instance_valid(d["node_2d"]):
				var b: Node2D = d["node_2d"] as Node2D
				player_bahula.global_position = b.global_position + Vector2(-46.0, 26.0)
				player_bahula.facing_dir = Vector2(1.0, -0.3).normalized()
				proxy_cam_2d._active_target = player_bahula
				proxy_cam_2d.global_position = b.global_position + Vector2(-10.0, 0.0)
				b.call("take_damage", 24, Vector2.RIGHT)
				break
		_poles3d_stage = 2
	elif _poles3d_stage == 2 and _poles3d_timer >= 0.85:
		_save_shot(base.path_join("02_hutan_musuh_hpbar_2d.png"))
		# 3. Kembali ke Desa 15% & buka Menu Hamburger (☰) termasuk sub-menu Kontrol & Kamera 3D!
		active_preset = 2
		zoom_mult = 1.0
		GameManager.active_character = GameManager.ActiveCharacter.TABIB
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.TABIB)
		player_tabib.global_position = Vector2(920, 3230)
		proxy_cam_2d._active_target = player_tabib
		proxy_cam_2d.global_position = Vector2(920, 3220)
		if hud != null and hud.has_method("set_drawers_state"):
			hud.call("set_drawers_state", true, false, true, true, true)
		_poles3d_stage = 3
	elif _poles3d_stage == 3 and _poles3d_timer >= 1.15:
		_save_shot(base.path_join("03_menu_hamburger_terbuka.png"))
		# 4. Buka Laci Catatan Diagnosis & Pesan (📋)
		if hud != null and hud.has_method("set_drawers_state"):
			hud.call("set_drawers_state", false, true, true)
		_poles3d_stage = 4
	elif _poles3d_stage == 4 and _poles3d_timer >= 1.45:
		_save_shot(base.path_join("04_laci_catatan_diagnosis_terbuka.png"))
		# 5. Tutup semua laci + lipat Minimap (🗺 off) -> layar paling lega!
		if hud != null and hud.has_method("set_drawers_state"):
			hud.call("set_drawers_state", false, false, false)
		_poles3d_stage = 5
	elif _poles3d_stage == 5 and _poles3d_timer >= 1.75:
		_save_shot(base.path_join("05_minimap_dilipat_layar_lega.png"))
		print("POLES_3D_SHOTS_DONE | herbs=", herb_entries.size(), " enemies=", enemy_entries.size())
		get_tree().quit(0)


func _step_auto_menu_bg() -> void:
	_auto_frame += 1
	var hud := sim_2d.get_node_or_null("GameHUD") as CanvasLayer
	if hud != null:
		hud.visible = false
	if nameplate_layer != null:
		nameplate_layer.visible = false
	if cam_hint_panel != null:
		cam_hint_panel.visible = false
	if quest_arrow_3d != null:
		quest_arrow_3d.visible = false
	if wira_ring != null:
		wira_ring.visible = false
	if bahula_3d.has("ring") and bahula_3d["ring"] != null:
		(bahula_3d["ring"] as MeshInstance3D).visible = false
	if _auto_frame == 4:
		active_preset = 2
		zoom_mult = 0.94
		# Posisikan Wira & Bahula di kanan-tengah jalan Dukuh Wates (agar kiri lega untuk panel Menu Utama!)
		player_tabib.global_position = Vector2(1290, 3260)
		player_bahula.global_position = Vector2(1375, 3210)
		proxy_cam_2d.global_position = Vector2(1140, 3255)
		wira_root.rotation.y = deg_to_rad(25.0)
		if bahula_3d.has("root"):
			(bahula_3d["root"] as Node3D).rotation.y = deg_to_rad(-18.0)
	elif _auto_frame == 18:
		var out_path := ProjectSettings.globalize_path("res://assets/stage1_3d/ui/latar_menu_utama_mentah.png")
		_save_shot(out_path)
		print("LATAR_MENU_CAPTURED")
		get_tree().quit(0)


func _step_auto_menu_transisi() -> void:
	_auto_frame += 1
	if _auto_frame == 16:
		var out_dir := ProjectSettings.globalize_path("res://docs/studi_blender_jalur1/uji_menu_utama")
		DirAccess.make_dir_recursive_absolute(out_dir)
		_save_shot(out_dir.path_join("05_transisi_masuk_stage1_3d.png"))
		# Uji juga klik Pause Overlay terbuka agar terlihat tombol Kembali ke Menu Utama!
		var hud := sim_2d.get_node_or_null("GameHUD")
		if hud != null and hud.has_method("set_pause_overlay_visible"):
			hud.call("set_pause_overlay_visible", true)
	elif _auto_frame == 22:
		var out_dir := ProjectSettings.globalize_path("res://docs/studi_blender_jalur1/uji_menu_utama")
		_save_shot(out_dir.path_join("06_menu_jeda_tombol_menu_utama.png"))
		GameManager.set_meta(&"uji_menu_transisi_step", "returned_menu")
		GameManager.go_to_main_menu()


func _step_auto_profile(delta: float) -> void:
	_prof_elapsed += delta
	if _prof_elapsed > 0.8:
		_prof_samples.append(delta * 1000.0)
	if _prof_elapsed >= 3.3:
		var ps: Array[float] = _prof_samples.duplicate()
		ps.sort()
		var med: float = ps[ps.size() / 2] if ps.size() > 0 else 0.0
		var p95: float = ps[int(ps.size() * 0.95)] if ps.size() > 0 else 0.0
		print("PROFIL_STAGE1_3D_RTX3050 | samples=%d | med=%.2fms (%.0f FPS) | p95=%.2fms | fps_engine=%d" % [
			ps.size(), med, 1000.0 / maxf(med, 0.01), p95, Engine.get_frames_per_second()
		])
		get_tree().quit(0)


func _step_auto_combat_test(delta: float) -> void:
	var out_dir := ProjectSettings.globalize_path("res://docs/studi_blender_jalur1/uji_tempur_stage3")
	var ph: int = int(get_meta(&"s1_phase", 0))
	var t: float = float(get_meta(&"s1_timer", 0.0)) + delta
	set_meta(&"s1_timer", t)
	if ph == 0:
		DirAccess.make_dir_recursive_absolute(out_dir)
		Input.action_press("move_right")
		set_meta(&"s1_phase", 1)
		set_meta(&"s1_timer", 0.0)
	elif ph == 1 and t >= 0.22:
		set_meta(&"s1_wira_walk", String(hero_fx.get_debug_state().get("wira_key", "")))
		Input.action_release("move_right")
		GameManager.active_character = GameManager.ActiveCharacter.BAHULA
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.BAHULA)
		proxy_cam_2d._active_target = player_bahula
		GameManager.bahula_hp = 100
		active_preset = 3
		zoom_mult = 0.95
		for d in enemy_entries:
			if d["is_boar"] and is_instance_valid(d["node_2d"]):
				var b: Node2D = d["node_2d"] as Node2D
				set_meta(&"s1_boar_ref", b)
				player_bahula.global_position = b.global_position + Vector2(-62.0, 0.0)
				player_bahula.facing_dir = Vector2.RIGHT
				proxy_cam_2d.global_position = b.global_position + Vector2(-24.0, 0.0)
				break
		set_meta(&"s1_shot", false)
		set_meta(&"s1_phase", 2)
		set_meta(&"s1_timer", 0.0)
	elif ph == 2:
		var b_ref: Variant = get_meta(&"s1_boar_ref", null)
		if is_instance_valid(b_ref):
			var b2 := b_ref as Node2D
			if player_bahula.global_position.distance_to(b2.global_position) > 74.0:
				player_bahula.global_position = b2.global_position + (player_bahula.global_position - b2.global_position).normalized() * 64.0
			player_bahula.facing_dir = (b2.global_position - player_bahula.global_position).normalized()
			proxy_cam_2d.global_position = b2.global_position.lerp(player_bahula.global_position, 0.5)
			if float(player_bahula.get("_attack_cd_timer")) <= 0.0:
				player_bahula.call("_perform_attack", 0)
				if int(player_bahula.get("combo_step")) == 3:
					set_meta(&"s1_combo3_key", String(hero_fx.get_debug_state().get("bahula_key", "")))
			if not bool(get_meta(&"s1_shot", false)) and t >= 0.65:
				set_meta(&"s1_shot", true)
				_save_shot(out_dir.path_join("07_duel_babi_100hp_stage1.png"))
		if (not is_instance_valid(b_ref)) or t >= 2.5:
			var boar_alive := is_instance_valid(b_ref)
			var hp_after := GameManager.bahula_hp
			var w_walk := String(get_meta(&"s1_wira_walk", ""))
			var c3 := String(get_meta(&"s1_combo3_key", ""))
			var ok := (not boar_alive) and (hp_after == 100) and (w_walk == "jalan") and (c3 == "tusuk_diam")
			print("UJI_TEMPUR_STAGE1_%s | wira_walk=%s | combo3=%s | boar_dead=%s | bahula_hp=%d | sisa_musuh=%d" % [
				"LOLOS" if ok else "GAGAL", w_walk, c3, str(not boar_alive), hp_after, enemy_entries.size()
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
		print("SAVED_STAGE1_3D: ", abs_path)
