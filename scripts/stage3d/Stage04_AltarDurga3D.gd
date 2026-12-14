extends Node3D

## Stage04_AltarDurga3D — Stage 4 "Dalam Gua Altar Kuil Dewi Durga & Final Boss Calon Arang" (Opsi A — Oculus Purnama).
## Tampilan 3D miring ala Ravenswatch (+40°, 38°, FOV 28°):
## - Bagian Selatan: Lorong Masuk sisi dalam Mulut Gua Kala Gandamayu + Posko Lingkaran Mantra Suci Mpu Bharada
##   (Mpu Bharada, Meja Alkimia, Lingkaran Penyalur Penawar Suci Emas, & 8 herbal aman).
## - Bagian Utara: Kubah Gua Kawah Berlubang Langit (Oculus Purnama), Relung Arca Dewi Durga 4-lengan,
##   Undakan Altar 2 tingkat, Final Boss Calon Arang + Perisai Teluh 3D + Kitab Lipyakara mengorbit,
##   2 Pilar Segel Kuil Durga + 2 Saluran Energi, Bunga Wijaya Kusuma bersinar emas, HazardCircle 3D,
##   Minion 3 Fase (Bayangan Kabut -> Murid Teluh GLB -> Roh Penjaga GLB), & Sinar Emas Penawar Suci 3D!

const AZIMUT_DEG: float = 40.0
const ELEVASI_DEG: float = 38.0
const DEFAULT_FOV: float = 28.0
const PX_TO_M: float = Stage01ToonBuilder3D.PX_TO_M
const Stage04BuilderScript = preload("res://scripts/stage3d/Stage04_ToonBuilder3D.gd")
const HeroAnimFXScript = preload("res://scripts/stage3d/Stage3D_HeroAnimFX.gd")

const PRESETS := {
	1: {"label": "12% (86 px)", "ortho": 15.2, "dist": 30.8},
	2: {"label": "15% (108 px · Ravenswatch)", "ortho": 12.1, "dist": 24.5},
	3: {"label": "18% (130 px · Lebih Dekat)", "ortho": 10.1, "dist": 20.2},
}

@onready var sim_2d: Node2D = $Simulasi2D
@onready var world_3d: Node3D = $Dunia3D
@onready var cam_3d: Camera3D = $KameraMiring3D
@onready var moon_3d: DirectionalLight3D = $CahayaPurnamaGua
@onready var world_env: WorldEnvironment = $WorldEnvironment
@onready var cam_hint_panel: PanelContainer = $OverlayKamera3D/PanelHint
@onready var cam_hint_label: Label = $OverlayKamera3D/PanelHint/LabelHint

var _cam_toast_timer: float = 0.0
var _name_font: SystemFont

var builder: Stage04BuilderScript
var cam_dir: Vector3 = Vector3.ZERO
var active_preset: int = 2
var use_perspective: bool = true
var outline_enabled: bool = true
var wasd_follow_road: bool = true
var zoom_mult: float = 1.0

var player_tabib: CharacterBody2D
var player_bahula: CharacterBody2D
var proxy_cam_2d: Camera2D
var boss_2d: Node2D
var pillars_2d: Node2D
var minions_2d: Node2D
var herbs_2d: Node2D
var sacred_sanctuary_2d: Area2D
var alchemy_station_2d: Area2D
var bharada_2d: Area2D

var wira_root: Node3D
var wira_anim: AnimationPlayer
var wira_anim_map: Dictionary = {}
var wira_cur_anim: String = ""
var wira_ring: MeshInstance3D

var bahula_3d: Dictionary = {}
var bahula_anim: AnimationPlayer
var bahula_anim_map: Dictionary = {}
var bahula_cur_anim: String = ""
var hero_fx: HeroAnimFXScript

var altar_niche_3d: Dictionary = {}
var altar_dais_3d: Dictionary = {}
var oculus_beam_3d: Dictionary = {}
var mantra_barrier_3d: Dictionary = {}
var boss_3d: Dictionary = {}
var bharada_3d: Dictionary = {}
var sanctuary_3d: Dictionary = {}
var alchemy_3d: Dictionary = {}
var penawar_beam_3d: Dictionary = {}
var quest_arrow_3d: Node3D

var pillar_entries: Array[Dictionary] = []
var pillar_conduit_map: Dictionary = {}
var herb_entries: Array[Dictionary] = []
var minion_map: Dictionary = {}       # instance_id -> Dictionary
var dying_enemies: Array[Dictionary] = []
var projectile_map: Dictionary = {}   # instance_id -> {"node_2d", "root_3d"}
var hazard_map: Dictionary = {}       # instance_id -> {"node_2d", "h3d", "np"}

var _beam_active: bool = false
var _beam_t: float = 0.0
var _beam_from: Vector3 = Vector3.ZERO
var _beam_to: Vector3 = Vector3.ZERO
var _boss_shatter_flash: float = 0.0
var _beam_events_seen: int = 0
var _hazard_seen_count: int = 0
var _last_boss_phase_seen: int = 1
var _boss_rapal_timer: float = 0.0
var _prev_proj_count: int = 0
var _glb_wijaya_loaded: bool = false
var _glb_bk_loaded: bool = false
var _bk_clips_count: int = 0

var nameplate_layer: CanvasLayer
var wira_np: Dictionary = {}
var bahula_np: Dictionary = {}
var boss_np: Dictionary = {}
var bharada_np: Dictionary = {}
var sanctuary_np: Dictionary = {}
var alchemy_np: Dictionary = {}

var _elapsed: float = 0.0
var _auto_shot_mode: bool = false
var _auto_boss_mode: bool = false
var _auto_profile_mode: bool = false
var _auto_frame: int = 0
var _prof_elapsed: float = 0.0
var _prof_samples: Array[float] = []


func _ready() -> void:
	builder = Stage04BuilderScript.new()

	var az := deg_to_rad(AZIMUT_DEG)
	var el := deg_to_rad(ELEVASI_DEG)
	cam_dir = Vector3(cos(el) * sin(az), sin(el), cos(el) * cos(az)).normalized()

	if moon_3d != null:
		moon_3d.global_position = Vector3(-7.6, 11.5, 4.2)
		moon_3d.look_at(Vector3.ZERO, Vector3.UP)

	_hook_simulation_2d()
	_init_nameplate_layer()
	_build_world_geometry_3d()
	_spawn_dynamic_entities_3d()
	_sync_minions_3d(0.016)
	_update_camera_3d(1.0)
	_sync_nameplates_2d()
	_update_hint_label(false)

	EventBus.boss_penawar_beam_launched.connect(_on_penawar_beam_launched)
	EventBus.boss_phase_broken.connect(_on_boss_phase_broken_3d)

	var args := OS.get_cmdline_user_args()
	if args.has("--uji-stage4-3d"):
		_auto_shot_mode = true
		var out_dir := ProjectSettings.globalize_path("res://docs/studi_blender_jalur1/uji_stage4_3d")
		DirAccess.make_dir_recursive_absolute(out_dir)
		print("STAGE4_3D_TEST_START | pillars=%d herbs=%d minions=%d" % [
			pillar_entries.size(), herb_entries.size(), minion_map.size()
		])
	elif args.has("--uji-stage4-boss"):
		_auto_boss_mode = true
		print("UJI_STAGE4_BOSS_MULAI | pillars=%d herbs=%d minions=%d" % [
			pillar_entries.size(), herb_entries.size(), minion_map.size()
		])
	elif args.has("--uji-profil-stage4"):
		_auto_profile_mode = true


func _hook_simulation_2d() -> void:
	player_tabib = sim_2d.get_node("Entities/PlayerTabib") as CharacterBody2D
	player_bahula = sim_2d.get_node("Entities/PlayerBahula") as CharacterBody2D
	proxy_cam_2d = sim_2d.get_node("ProxyCamera2D") as Camera2D
	boss_2d = sim_2d.get_node("CalonArangBoss") as Node2D
	pillars_2d = sim_2d.get_node("Pillars") as Node2D
	minions_2d = sim_2d.get_node("Minions") as Node2D
	herbs_2d = sim_2d.get_node("Herbs") as Node2D
	sacred_sanctuary_2d = sim_2d.get_node("SacredSanctuary") as Area2D
	alchemy_station_2d = sim_2d.get_node("AlchemyStation") as Area2D
	bharada_2d = sim_2d.get_node("MpuBharada") as Area2D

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

	for child_name in [
		"Entities", "MapVisuals", "CalonArangBoss", "Pillars",
		"SacredSanctuary", "AlchemyStation", "MpuBharada",
		"Herbs", "Minions", "FogBarrier", "QuestPointer"
	]:
		var n := sim_2d.get_node_or_null(child_name)
		if n is CanvasItem:
			(n as CanvasItem).visible = false
		if child_name == "QuestPointer" and n != null:
			n.set_process(false)
			n.set_physics_process(false)


func _build_world_geometry_3d() -> void:
	var layout: Dictionary = sim_2d.call("get_layout_data")

	# 1. Alas dasar tanah batu vulkanik gelap gua (menutup horizon 360°)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(140.0, 120.0)
	ground.mesh = pm
	ground.position = Vector3(1100.0 * PX_TO_M, -0.032, 825.0 * PX_TO_M)
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat_outer: ShaderMaterial = builder.make_textured_ground_mat("tex_jalan_hutan.png", Color("#322940"), Vector2(0.11, 0.11))
	ground.material_override = mat_outer
	world_3d.add_child(ground)

	# 2. Lantai Utama Aula Gua Altar Kuil Dewi Durga (batu vulkanik alami organik — kontras dgn ubin altar!)
	var cave_poly: PackedVector2Array = layout["cave_arena_poly"]
	var mat_cave: ShaderMaterial = builder.make_textured_ground_mat("tex_jalan_hutan.png", Color("#4B4062"), Vector2(0.11, 0.11))
	var cave_mesh: Node3D = builder.build_polygon_mesh_3d(cave_poly, -0.008, mat_cave, "LantaiGuaAltar3D")
	world_3d.add_child(cave_mesh)

	# 2b. Pelataran Ubin Batu Candi Bundar di bawah 2 Pilar Segel (Barat & Timur) & Altar Utara
	var mat_plaza: ShaderMaterial = builder.make_textured_ground_mat("tex_batu_candi.png", Color("#74688E"), Vector2(0.085, 0.085))
	for ppt in [Vector2(700, 560), Vector2(1500, 560), Vector2(1100, 430)]:
		var rx: float = 285.0 if ppt.x == 1100.0 else 165.0
		var ry: float = 220.0 if ppt.x == 1100.0 else 145.0
		var pdisc := PackedVector2Array()
		for k in range(16):
			var a := TAU * float(k) / 16.0
			pdisc.append(ppt + Vector2(cos(a) * rx, sin(a) * ry))
		var pmesh: Node3D = builder.build_polygon_mesh_3d(pdisc, 0.002, mat_plaza, "PelataranPilar_%d" % int(ppt.x))
		world_3d.add_child(pmesh)

	# 3. Lantai Posko Mantra Suci Mpu Bharada di Selatan (hangat lumut-batu suci — kontras jelas!)
	var sanc_poly: PackedVector2Array = layout["sanctuary_poly"]
	var mat_sanc: ShaderMaterial = builder.make_textured_ground_mat("tex_tanah_desa.png", Color("#8E9C74"), Vector2(0.12, 0.12))
	var sanc_mesh: Node3D = builder.build_polygon_mesh_3d(sanc_poly, -0.004, mat_sanc, "LantaiPoskoMantra3D")
	world_3d.add_child(sanc_mesh)

	# 4. Pelataran Jalan Prosesi Batu Tengah (Lorong Masuk Gua Selatan -> Posko -> Altar Calon Arang)
	var walkway_poly := PackedVector2Array([
		Vector2(1020, 1595), Vector2(1180, 1595), Vector2(1170, 260), Vector2(1030, 260)
	])
	var mat_walk: ShaderMaterial = builder.make_textured_ground_mat("tex_batu_candi.png", Color("#85779E"), Vector2(0.10, 0.10))
	var walk_mesh: Node3D = builder.build_polygon_mesh_3d(walkway_poly, 0.008, mat_walk, "JalanProsesiAltar3D")
	world_3d.add_child(walk_mesh)

	# 5. Undakan Batu Altar 2 Tingkat + Lingkaran Rune di bawah Calon Arang (1100, 430)
	var boss_pos3: Vector3 = Stage01ToonBuilder3D.map_to_3d(layout["boss_pos"] as Vector2, 0.0)
	altar_dais_3d = builder.build_altar_dais_3d(boss_pos3)
	world_3d.add_child(altar_dais_3d["root"] as Node3D)

	# 6. Sorot Cahaya Bulan Oculus Purnama dari lubang kubah gua ke Altar Durga
	oculus_beam_3d = builder.build_oculus_moonbeam_3d(boss_pos3)
	world_3d.add_child(oculus_beam_3d["root"] as Node3D)

	# 7. Dinding Tebing Basalt Gua melingkar 360° (Utara/Barat megah, Selatan/SE cutaway bersih!)
	var cliffs_node: Node3D = builder.build_cave_ring_cliffs_3d(layout["cliff_polylines"] as Array)
	world_3d.add_child(cliffs_node)

	# 8. 2 Lengkung Tulang Batu Gua di sayap Utara (bingkai kubah gua dramatis tanpa menutup kamera!)
	var arch_w: Node3D = builder.build_cave_arch_rib_3d(Stage01ToonBuilder3D.map_to_3d(Vector2(620, 200), 0.0), 0.42, 6.2, 6.4)
	var arch_e: Node3D = builder.build_cave_arch_rib_3d(Stage01ToonBuilder3D.map_to_3d(Vector2(1580, 200), 0.0), -0.42, 6.2, 6.4)
	world_3d.add_child(arch_w)
	world_3d.add_child(arch_e)

	# 9. Sisi Dalam Mulut Gua Kala Gandamayu di Selatan (kontinuitas langsung dari Stage 3!)
	var ent_node: Node3D = builder.build_southern_cave_entrance_3d(Stage01ToonBuilder3D.map_to_3d(layout["entrance_pos"] as Vector2, 0.0))
	world_3d.add_child(ent_node)

	# 10. Relung Candi Batu & Arca Dewi Durga 4-Lengan (Utara 1100, 278 — OmniLight #1!)
	altar_niche_3d = builder.build_altar_durga_niche_3d(Stage01ToonBuilder3D.map_to_3d(layout["durga_niche_pos"] as Vector2, 0.0))
	world_3d.add_child(altar_niche_3d["root"] as Node3D)

	# 11. 2 Relung Samping Barat & Timur (420, 410 & 1780, 410)
	for spos in layout["shrines"]:
		var sh_node: Node3D = builder.build_side_shrine_3d(Stage01ToonBuilder3D.map_to_3d(spos as Vector2, 0.0))
		world_3d.add_child(sh_node)

	# 12. Batas Lingkaran Mantra Suci Emas (y = 1120)
	mantra_barrier_3d = builder.build_mantra_barrier_3d(1120.0)
	world_3d.add_child(mantra_barrier_3d["root"] as Node3D)

	# 13. 2 Saluran Energi dari Pilar Segel Barat & Timur -> Singgasana Calon Arang
	var conduits: Dictionary = layout["pillar_conduits"]
	for pid in conduits.keys():
		var c3d: Dictionary = builder.build_seal_conduit_3d(conduits[pid] as PackedVector2Array)
		world_3d.add_child(c3d["mesh"] as Node3D)
		pillar_conduit_map[int(pid)] = c3d

	# 14. 8 Anglo Kemenyan & Pedupaan Menyala (with_light = false agar total OmniLight <= 6!)
	for bpos in layout["braziers"]:
		var anglo: Dictionary = builder.build_anglo_kemenyan_3d(false)
		(anglo["root"] as Node3D).position = Stage01ToonBuilder3D.map_to_3d(bpos as Vector2, 0.0)
		world_3d.add_child(anglo["root"] as Node3D)

	# 15. Retakan Bara Teluh di lantai gua & bongkahan batu vulkanik dekoratif
	var fissure_specs := [
		[Vector2(620, 740), 0.38, 2.6],
		[Vector2(1580, 740), -0.36, 2.6],
		[Vector2(820, 430), 0.22, 2.2],
		[Vector2(1380, 430), -0.22, 2.2],
		[Vector2(540, 960), 0.55, 2.4],
		[Vector2(1660, 960), -0.55, 2.4],
	]
	for fs in fissure_specs:
		var fn: Node3D = builder.build_teluh_fissure_3d(Stage01ToonBuilder3D.map_to_3d(fs[0] as Vector2, 0.0), float(fs[1]), float(fs[2]))
		world_3d.add_child(fn)

	var rock_glb := load("res://assets/stage1_3d/lingkungan/batu_tepi_jalan.glb") as PackedScene
	if rock_glb != null:
		var rock_pts := [
			Vector2(290, 560), Vector2(310, 880), Vector2(1900, 560), Vector2(1890, 880),
			Vector2(580, 190), Vector2(1620, 190), Vector2(530, 1460), Vector2(1670, 1460),
		]
		for ri in range(rock_pts.size()):
			var rinst := rock_glb.instantiate() as Node3D
			rinst.position = Stage01ToonBuilder3D.map_to_3d(rock_pts[ri], 0.0)
			rinst.rotation.y = float(ri) * 0.92
			rinst.scale = Vector3(1.18, 0.92, 1.12)
			world_3d.add_child(rinst)
			builder.apply_env_glb_materials(rinst)

	# 16. Lingkaran Penyalur Emas SacredSanctuary (OmniLight #5!) & Meja Alkimia Posko (OmniLight #6!)
	sanctuary_3d = builder.build_sacred_sanctuary_3d(Stage01ToonBuilder3D.map_to_3d(sacred_sanctuary_2d.global_position, 0.0))
	world_3d.add_child(sanctuary_3d["root"] as Node3D)

	alchemy_3d = builder.build_meja_alkimia_3d()
	(alchemy_3d["root"] as Node3D).position = Stage01ToonBuilder3D.map_to_3d(alchemy_station_2d.global_position, 0.0)
	world_3d.add_child(alchemy_3d["root"] as Node3D)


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
	var w_sh: Node3D = builder.make_contact_shadow(0.44)
	wira_root.add_child(w_sh)
	wira_ring = builder.make_ground_ring(0.58, Color(0.95, 0.80, 0.22, 0.82))
	wira_root.add_child(wira_ring)
	wira_root.position = Stage01ToonBuilder3D.map_to_3d(player_tabib.global_position, 0.0)
	world_3d.add_child(wira_root)
	wira_np = _create_nameplate("Tabib Wira", Color("#7CFF9E"), 13)

	# 2. Mpu Bahula GLB (10 klip NLA kombo tempur penuh!)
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
					ares.loop_mode = Animation.LOOP_NONE if (low.contains("tebas") or low.contains("tusuk")) else Animation.LOOP_LINEAR
				for k in ["diam", "jalan", "sprint", "tebas", "dash"]:
					if low.contains(k):
						bahula_anim_map[k] = aname
			if bahula_anim_map.has("diam"):
				bahula_anim.play(bahula_anim_map["diam"])
				bahula_cur_anim = "diam"
		var b_sh: Node3D = builder.make_contact_shadow(0.44)
		b_root.add_child(b_sh)
		var b_ring: MeshInstance3D = builder.make_ground_ring(0.64, Color(0.95, 0.42, 0.24, 0.86))
		b_ring.visible = false
		b_root.add_child(b_ring)
		bahula_3d = {"root": b_root, "body": b_body, "ring": b_ring}
	else:
		bahula_3d = builder.build_bahula_3d()
	(bahula_3d["root"] as Node3D).position = Stage01ToonBuilder3D.map_to_3d(player_bahula.global_position, 0.0)
	world_3d.add_child(bahula_3d["root"] as Node3D)
	bahula_np = _create_nameplate("Mpu Bahula", Color("#75C8FF"), 13)

	hero_fx = HeroAnimFXScript.new()
	world_3d.add_child(hero_fx)
	hero_fx.setup(
		player_tabib, player_bahula,
		wira_root, wira_anim, wira_ring,
		bahula_3d["root"] as Node3D, bahula_anim,
		bahula_3d["ring"] as MeshInstance3D,
		null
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
	amat.albedo_color = Color(1.0, 0.88, 0.24)
	cone.material_override = amat
	quest_arrow_3d.add_child(cone)
	world_3d.add_child(quest_arrow_3d)

	# 4. Final Boss: Calon Arang + Perisai Teluh 3D + Kitab Lipyakara (OmniLight #2!)
	boss_3d = builder.build_calon_arang_boss_3d()
	(boss_3d["root"] as Node3D).position = Stage01ToonBuilder3D.map_to_3d(boss_2d.global_position, 0.34)
	world_3d.add_child(boss_3d["root"] as Node3D)
	boss_np = _create_nameplate("Calon Arang — Fase 1/3", Color("#FF79B8"), 14)

	# 5. 2 Pilar Segel Kuil Durga (Barat & Timur — OmniLights #3 & #4!)
	for p in pillars_2d.get_children():
		if not (p is Node2D):
			continue
		var pn := p as Node2D
		var pid: int = int(pn.get("pillar_id")) if "pillar_id" in pn else 1
		var pname: String = String(pn.get("pillar_name")) if "pillar_name" in pn else ("Pilar Segel %d" % pid)
		var pd: Dictionary = builder.build_pilar_segel_durga_3d(pid)
		(pd["root"] as Node3D).position = Stage01ToonBuilder3D.map_to_3d(pn.global_position, 0.0)
		world_3d.add_child(pd["root"] as Node3D)
		var max_hp_i: int = int(pn.get("max_hp")) if "max_hp" in pn else 40
		pillar_entries.append({
			"node_2d": pn,
			"root": pd["root"],
			"core": pd["core"],
			"core_base_y": float(pd.get("core_base_y", 0.0)),
			"core_mats": pd.get("core_mats", []),
			"shards": pd["shards"],
			"ring": pd["ring"],
			"ring_mat": pd["ring_mat"],
			"light": pd["light"],
			"pillar_id": pid,
			"name": pname,
			"np": _create_nameplate(pname, Color("#E194FF"), 12),
			"hp_bar_2d": _create_enemy_hp_bar_2d(60.0, 7.0),
			"prev_hp": max_hp_i,
			"trail_ratio": 1.0,
			"hit_flash": 0.0,
		})

	# 6. NPC Khusus: Mpu Bharada 3D
	bharada_3d = builder.build_mpu_bharada_3d()
	(bharada_3d["root"] as Node3D).position = Stage01ToonBuilder3D.map_to_3d(bharada_2d.global_position, 0.0)
	world_3d.add_child(bharada_3d["root"] as Node3D)
	bharada_np = _create_nameplate("Mpu Bharada", Color("#FFE57A"), 13)

	# 7. 14 Tanaman Herbal Stage 4 (termasuk 2x Bunga Wijaya Kusuma bersinar emas!)
	var h_idx := 0
	for h in herbs_2d.get_children():
		if not (h is Node2D):
			continue
		var hn := h as Node2D
		var hid: String = String(hn.get("herb_id")) if "herb_id" in hn else "jahe_merah"
		var hinfo: Dictionary = AlchemyDatabase.get_herb(hid)
		var hname: String = String(hinfo.get("name", hid.capitalize()))
		var is_tox: bool = bool(hinfo.get("is_toxic", false))
		var is_wijaya: bool = (hid == "bunga_wijayakusuma")
		var hcol := Color(String(hinfo.get("color", "#62B85E")))
		var hd: Dictionary = builder.build_herb_s4_3d(hname, hcol, is_tox, hid)
		if is_wijaya and bool(hd.get("is_glb", false)):
			_glb_wijaya_loaded = true
		(hd["root"] as Node3D).position = Stage01ToonBuilder3D.map_to_3d(hn.global_position, 0.0)
		world_3d.add_child(hd["root"] as Node3D)
		var np_col := Color("#FFF080") if is_wijaya else (Color("#E678FF") if is_tox else Color("#C9F7A8"))
		herb_entries.append({
			"node_2d": hn,
			"root": hd["root"],
			"bush": hd["bush"],
			"ready_ring": hd["ready_ring"],
			"name": hname,
			"is_toxic": is_tox,
			"is_wijaya": is_wijaya,
			"np": _create_nameplate(hname, np_col, 12 if is_wijaya else 11),
			"phase": float(h_idx) * 0.72,
		})
		h_idx += 1

	# 8. Meteor & Gelombang Kejut Emas Penawar Suci 3D
	penawar_beam_3d = builder.build_penawar_beam_3d()
	world_3d.add_child(penawar_beam_3d["root"] as Node3D)

	# 9. Nameplate landmark Posko Selatan
	sanctuary_np = _create_nameplate("Lingkaran Penyalur [E]", Color("#FFE66E"), 12)
	alchemy_np = _create_nameplate("Meja Alkimia Posko", Color("#6EF2DC"), 12)


func _process(delta: float) -> void:
	_elapsed += delta
	if _cam_toast_timer > 0.0:
		_cam_toast_timer = maxf(0.0, _cam_toast_timer - delta)
		if _cam_toast_timer <= 0.0 and cam_hint_panel != null:
			cam_hint_panel.visible = false

	_sync_characters_3d(delta)
	_sync_boss_and_atmosphere_3d(delta)
	_sync_pillars_3d(delta)
	_sync_herbs_3d()
	_sync_minions_3d(delta)
	_sync_dying_enemies(delta)
	_sync_projectiles_and_hazards_3d(delta)
	_sync_penawar_beam_3d(delta)
	_update_camera_3d(delta)
	_sync_nameplates_2d()

	if _auto_shot_mode:
		_step_auto_shots(delta)
	elif _auto_boss_mode:
		_step_auto_boss(delta)
	elif _auto_profile_mode:
		_step_auto_profile(delta)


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
			if hero_fx != null:
				hero_fx.trigger_wira_inspect(0.68)


func _sync_characters_3d(delta: float) -> void:
	var wira_active := (GameManager.active_character == GameManager.ActiveCharacter.TABIB)
	if hero_fx != null:
		hero_fx.sync(delta)
		wira_cur_anim = hero_fx.wira_cur_key
		bahula_cur_anim = hero_fx.bahula_cur_key

	# Mpu Bharada menghadap tokoh terdekat + putar klip NLA `Restu` saat Celah 25s terbuka / tokoh mendekat!
	if bharada_3d.has("root"):
		var active_p := player_tabib if wira_active else player_bahula
		var to_p := active_p.global_position - bharada_2d.global_position
		var near_bh := to_p.length() < 210.0
		if to_p.length() < 360.0:
			var broot := bharada_3d["root"] as Node3D
			broot.rotation.y = lerp_angle(broot.rotation.y, atan2(to_p.x, to_p.y), minf(1.0, delta * 5.0))
		var b_anim := bharada_3d.get("anim", null) as AnimationPlayer
		var b_map: Dictionary = bharada_3d.get("anim_map", {})
		if b_anim != null:
			var target_bh := "restu" if (GameManager.boss_is_vulnerable or near_bh) else "diam"
			if target_bh != String(bharada_3d.get("cur_anim", "")) and b_map.has(target_bh):
				b_anim.play(b_map[target_bh], 0.20)
				bharada_3d["cur_anim"] = target_bh
		var bring := bharada_3d["ring"] as MeshInstance3D
		if bring != null:
			var rs := 0.96 + 0.06 * sin(_elapsed * 3.0)
			bring.scale = Vector3(rs, 1.0, rs)

	# Panah Misi 3D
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
	if GameManager.stage_ended:
		return Vector2.ZERO
	if wira_active:
		if GameManager.boss_is_vulnerable and not GameManager.ready_potions.is_empty():
			return sacred_sanctuary_2d.global_position
		return alchemy_station_2d.global_position
	# Mpu Bahula -> arahkan ke Pilar Segel yang masih berdiri; jika kedua pilar hancur, arahkan ke Posko!
	var best_p := Vector2.ZERO
	var best_d := INF
	for pe in pillar_entries:
		if is_instance_valid(pe["node_2d"]):
			var pn := pe["node_2d"] as Node2D
			if not bool(pn.get("is_destroyed")):
				var dd := player_bahula.global_position.distance_to(pn.global_position)
				if dd < best_d:
					best_d = dd
					best_p = pn.global_position
	if best_p != Vector2.ZERO:
		return best_p
	return sacred_sanctuary_2d.global_position


func _sync_boss_and_atmosphere_3d(delta: float) -> void:
	var phase: int = maxi(1, GameManager.boss_phase)
	var vuln: bool = GameManager.boss_is_vulnerable
	if _boss_shatter_flash > 0.0:
		_boss_shatter_flash = maxf(0.0, _boss_shatter_flash - delta * 2.2)

	# Calon Arang GLB — 4 klip NLA (Melayang, Rapal, Retak, Kalah) + Kubah Perisai Teluh 3D!
	if _boss_rapal_timer > 0.0:
		_boss_rapal_timer = maxf(0.0, _boss_rapal_timer - delta)
	if boss_3d.has("body"):
		var body := boss_3d["body"] as Node3D
		var ca_anim := boss_3d.get("anim", null) as AnimationPlayer
		var ca_map: Dictionary = boss_3d.get("anim_map", {})
		if ca_anim != null:
			var target_ca := "melayang"
			if GameManager.stage_ended and GameManager.boss_shields_remaining <= 0:
				target_ca = "kalah"
			elif vuln:
				target_ca = "retak"
			elif _boss_rapal_timer > 0.0:
				target_ca = "rapal"
			if target_ca != String(boss_3d.get("cur_anim", "")) and ca_map.has(target_ca):
				ca_anim.play(ca_map[target_ca], 0.18)
				boss_3d["cur_anim"] = target_ca
		else:
			body.position.y = 0.14 * sin(_elapsed * (2.2 + float(phase) * 0.45))
		var dome := boss_3d["shield_dome"] as MeshInstance3D
		var s_mat := boss_3d["shield_mat"] as StandardMaterial3D
		var ring := boss_3d["shield_ring"] as MeshInstance3D
		var r_mat := boss_3d["ring_mat"] as StandardMaterial3D
		var lgt := boss_3d["light"] as OmniLight3D

		ring.rotation.y -= delta * (2.6 if vuln else 1.2)
		if vuln:
			var fl := 0.22 + 0.18 * sin(_elapsed * 13.0)
			s_mat.albedo_color = Color(1.0, 0.84, 0.24, fl)
			var ds := 0.96 + 0.05 * sin(_elapsed * 11.0)
			dome.scale = Vector3(ds, ds, ds)
			r_mat.albedo_color = Color(1.0, 0.94, 0.42, 0.92)
			lgt.light_color = Color("#FFE36E")
			lgt.light_energy = 3.2 + 0.6 * sin(_elapsed * 10.0)
		elif phase == 3:
			var a3 := 0.30 + 0.12 * sin(_elapsed * 4.8)
			s_mat.albedo_color = Color(0.84, 0.16, 0.52, a3).lerp(Color(1.0, 0.96, 0.72, 0.72), _boss_shatter_flash)
			dome.scale = Vector3.ONE * (1.0 + 0.035 * sin(_elapsed * 4.8))
			r_mat.albedo_color = Color(1.0, 0.34, 0.62, 0.92)
			lgt.light_color = Color("#FF4C7C")
			lgt.light_energy = 3.0 + _boss_shatter_flash * 2.5
		else:
			var a1 := 0.26 + 0.10 * sin(_elapsed * 3.4)
			s_mat.albedo_color = Color(0.62, 0.18, 0.92, a1).lerp(Color(1.0, 0.96, 0.72, 0.72), _boss_shatter_flash)
			dome.scale = Vector3.ONE * (0.98 + 0.03 * sin(_elapsed * 3.4))
			r_mat.albedo_color = Color(0.86, 0.42, 1.0, 0.86)
			lgt.light_color = Color("#C45EFF")
			lgt.light_energy = 2.4 + _boss_shatter_flash * 2.5

		if GameManager.stage_ended and GameManager.boss_shields_remaining <= 0:
			dome.visible = false
			ring.visible = false

	# Lingkaran Penyalur Emas SacredSanctuary menyala vertikal saat Celah 25 Detik terbuka!
	if sanctuary_3d.has("beacon_mat"):
		var bmat := sanctuary_3d["beacon_mat"] as StandardMaterial3D
		var slgt := sanctuary_3d["light"] as OmniLight3D
		var oring := sanctuary_3d["outer_ring"] as MeshInstance3D
		var iring := sanctuary_3d["inner_ring"] as MeshInstance3D
		if vuln:
			bmat.albedo_color = Color(1.0, 0.92, 0.40, 0.24 + 0.10 * sin(_elapsed * 7.5))
			slgt.light_energy = 3.6 + 0.7 * sin(_elapsed * 7.5)
			var os := 1.0 + 0.07 * sin(_elapsed * 6.0)
			oring.scale = Vector3(os, 1.0, os)
			iring.scale = Vector3(1.08, 1.0, 1.08)
		else:
			bmat.albedo_color = Color(1.0, 0.92, 0.40, 0.0)
			slgt.light_energy = 1.65 + 0.15 * sin(_elapsed * 2.5)
			oring.scale = Vector3.ONE
			iring.scale = Vector3.ONE

	# Batas Mantra Suci + Rune Altar + Atmosfer Gua per Fase (Fase 1 Purnama -> Fase 2 Bisa -> Fase 3 Murka!)
	if mantra_barrier_3d.has("curtain_mat"):
		(mantra_barrier_3d["curtain_mat"] as StandardMaterial3D).albedo_color.a = 0.13 + 0.05 * sin(_elapsed * 3.2)
	if altar_dais_3d.has("rune_mat"):
		var rcol := Color(1.0, 0.88, 0.34, 0.78) if vuln else (Color(1.0, 0.32, 0.56, 0.74) if phase == 3 else Color(0.84, 0.42, 1.0, 0.62))
		(altar_dais_3d["rune_mat"] as StandardMaterial3D).albedo_color = rcol
	if altar_niche_3d.has("halo_mats"):
		var hcol := Color("#FFF080") if vuln else (Color("#FF78B4") if phase == 3 else Color("#D4C0FF"))
		for hm in (altar_niche_3d["halo_mats"] as Array):
			if hm is ShaderMaterial:
				(hm as ShaderMaterial).set_shader_parameter("lit_color", hcol)

	if world_env != null and world_env.environment != null:
		var target_fog := Color(0.24, 0.17, 0.34)
		var target_moon := Color(0.84, 0.86, 1.0)
		if phase == 2:
			target_fog = Color(0.28, 0.14, 0.38)
			target_moon = Color(0.88, 0.78, 1.0)
		elif phase == 3:
			target_fog = Color(0.36, 0.13, 0.28)
			target_moon = Color(0.98, 0.74, 0.84)
		world_env.environment.fog_light_color = world_env.environment.fog_light_color.lerp(target_fog, minf(1.0, delta * 2.5))
		if moon_3d != null:
			moon_3d.light_color = moon_3d.light_color.lerp(target_moon, minf(1.0, delta * 2.5))

	if alchemy_3d.has("ring"):
		var ar := alchemy_3d["ring"] as MeshInstance3D
		var asc := 0.96 + 0.06 * sin(_elapsed * 2.8)
		ar.scale = Vector3(asc, 1.0, asc)


func _sync_pillars_3d(delta: float) -> void:
	for pe in pillar_entries:
		if not is_instance_valid(pe["node_2d"]):
			continue
		var pn := pe["node_2d"] as Node2D
		var destroyed: bool = bool(pn.get("is_destroyed"))
		var cur_hp: int = int(pn.get("current_hp")) if "current_hp" in pn else 40
		var max_hp_i: int = int(pn.get("max_hp")) if "max_hp" in pn else 40
		if cur_hp < int(pe["prev_hp"]):
			pe["hit_flash"] = 1.0
		pe["prev_hp"] = cur_hp
		pe["hit_flash"] = maxf(0.0, float(pe["hit_flash"]) - delta * 4.8)
		var ratio := clampf(float(cur_hp) / float(maxi(1, max_hp_i)), 0.0, 1.0)
		pe["trail_ratio"] = move_toward(float(pe["trail_ratio"]), ratio, delta * 0.65)

		var root := pe["root"] as Node3D
		var cmats: Array = pe.get("core_mats", [])
		var rmat := pe["ring_mat"] as StandardMaterial3D
		var shards := pe["shards"] as Node3D
		var core := pe["core"] as Node3D
		var core_by: float = float(pe.get("core_base_y", 0.0))
		var lgt := pe["light"] as OmniLight3D
		var pid: int = int(pe["pillar_id"])

		var target_sy := 0.48 if destroyed else 1.0
		root.scale.y = lerpf(root.scale.y, target_sy, minf(1.0, delta * 8.0))

		if not destroyed:
			if shards != null:
				shards.visible = true
				shards.rotation.y += delta * 1.65
			if core != null:
				core.position.y = core_by + 0.10 * sin(_elapsed * 3.8 + float(pid))
			var flash: float = float(pe["hit_flash"])
			var active_col := Color("#E282FF").lerp(Color.WHITE, flash)
			for cm in cmats:
				if cm is ShaderMaterial:
					(cm as ShaderMaterial).set_shader_parameter("lit_color", active_col)
			if rmat != null:
				rmat.albedo_color = Color(0.84, 0.34, 1.0, 0.68 + 0.24 * sin(_elapsed * 4.5 + float(pid)))
			if lgt != null:
				lgt.light_color = Color(0.84, 0.42, 1.0)
				lgt.light_energy = 1.35 + 0.24 * sin(_elapsed * 3.8 + float(pid))
			if pillar_conduit_map.has(pid):
				var con_m := pillar_conduit_map[pid]["mat"] as StandardMaterial3D
				con_m.albedo_color = Color(0.82, 0.34, 1.0, 0.48 + 0.18 * sin(_elapsed * 4.0 + float(pid)))
		else:
			if shards != null:
				shards.visible = false
			if core != null:
				core.position.y = core_by - 0.12
			for cm in cmats:
				if cm is ShaderMaterial:
					(cm as ShaderMaterial).set_shader_parameter("lit_color", Color("#F5D860"))
			if rmat != null:
				rmat.albedo_color = Color(0.96, 0.84, 0.32, 0.42)
			if lgt != null:
				lgt.light_color = Color(1.0, 0.86, 0.42)
				lgt.light_energy = 0.55
			if pillar_conduit_map.has(pid):
				var con_m := pillar_conduit_map[pid]["mat"] as StandardMaterial3D
				con_m.albedo_color = Color(0.95, 0.82, 0.34, 0.18)


func _sync_herbs_3d() -> void:
	for d in herb_entries:
		if not is_instance_valid(d["node_2d"]):
			continue
		var h2 := d["node_2d"] as Node2D
		var ready_h: bool = bool(h2.get("is_ready_to_harvest"))
		var bush := d["bush"] as Node3D
		if bool(d.get("is_wijaya", false)) and ready_h:
			var pulse := 1.0 + 0.06 * sin(_elapsed * 3.6 + float(d["phase"]))
			bush.scale = Vector3(pulse, pulse, pulse)
			bush.rotation.y += 0.008
		else:
			bush.scale = Vector3.ONE if ready_h else Vector3(0.45, 0.35, 0.45)
		(d["ready_ring"] as MeshInstance3D).visible = ready_h


func _sync_minions_3d(delta: float) -> void:
	var phase_changed := (GameManager.boss_phase != _last_boss_phase_seen)
	_last_boss_phase_seen = GameManager.boss_phase

	var seen: Dictionary = {}
	if minions_2d != null:
		for ch in minions_2d.get_children():
			if not (ch is Node2D):
				continue
			var en := ch as Node2D
			en.visible = false
			var iid := en.get_instance_id()
			seen[iid] = true
			if not minion_map.has(iid):
				var ename: String = String(en.get("enemy_name")) if "enemy_name" in en else en.name
				var low := ename.to_lower()
				var etype := "roh" if (en.name.begins_with("Roh") or low.contains("roh")) else ("murid" if (en.name.begins_with("Murid") or low.contains("murid")) else "shadow")
				var ed: Dictionary
				if etype == "roh":
					ed = builder.build_roh_lipyakara_3d()
				elif etype == "murid":
					ed = builder.build_murid_teluh_3d()
				else:
					ed = builder.build_bayangan_kabut_3d()
					if bool(ed.get("is_glb", false)):
						_glb_bk_loaded = true
						var bk_am: Dictionary = ed.get("anim_map", {})
						_bk_clips_count = bk_am.size()
				var eroot := ed["root"] as Node3D
				eroot.position = Stage01ToonBuilder3D.map_to_3d(en.global_position, 0.0)
				world_3d.add_child(eroot)
				var max_hp_i: int = int(en.get("max_hp")) if "max_hp" in en else (85 if etype == "roh" else (45 if etype == "murid" else 35))
				minion_map[iid] = {
					"node_2d": en,
					"type": etype,
					"disp_name": ename,
					"root": eroot,
					"body": ed["body"],
					"anim": ed.get("anim", null),
					"anim_map": ed.get("anim_map", {}),
					"cur_anim": "diam",
					"prev_state": 0,
					"cast_burst_timer": 0.0,
					"core_mats": ed.get("core_mats", []),
					"beam_pivot": ed.get("beam_pivot", null),
					"alert_ring": ed["alert_ring"],
					"shadow_disc": ed["shadow_disc"],
					"mats": ed["mats"],
					"max_hp": max_hp_i,
					"prev_hp": max_hp_i,
					"hp_ratio": 1.0,
					"trail_ratio": 1.0,
					"hit_flash": 0.0,
					"last_pos": eroot.position,
					"np": _create_nameplate(ename, Color("#FF6363"), 12),
					"hp_bar_2d": _create_enemy_hp_bar_2d(56.0 if etype == "roh" else 48.0, 6.0),
				}

	for iid in minion_map.keys():
		var d: Dictionary = minion_map[iid]
		if not seen.has(iid) or not is_instance_valid(d["node_2d"]):
			minion_map.erase(iid)
			if phase_changed:
				var er := d["root"] as Node3D
				if is_instance_valid(er):
					er.queue_free()
				_free_nameplate(d["np"] as Dictionary)
				_free_hp_bar_2d(d["hp_bar_2d"] as Dictionary)
			else:
				d["die_t"] = 0.0
				d["fade_alpha"] = 1.0
				d["hp_ratio"] = 0.0
				(d["alert_ring"] as MeshInstance3D).visible = false
				if d["beam_pivot"] != null:
					(d["beam_pivot"] as Node3D).visible = false
				var an := d["anim"] as AnimationPlayer
				var amap: Dictionary = d["anim_map"]
				if an != null and amap.has("tumbang"):
					an.play(amap["tumbang"], 0.10)
				dying_enemies.append(d)
			continue

		var e2 := d["node_2d"] as Node2D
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
				target_roh = "ancang"
				ring.visible = true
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
		elif etype == "murid":
			if spd > 0.25:
				root.rotation.y = lerp_angle(root.rotation.y, atan2(vel3.x, vel3.z), minf(1.0, delta * 10.0))
			elif is_instance_valid(player_bahula):
				var to_b := player_bahula.global_position - e2.global_position
				if to_b.length() < 460.0:
					root.rotation.y = lerp_angle(root.rotation.y, atan2(to_b.x, to_b.y), minf(1.0, delta * 8.0))
			var prev_st: int = int(d["prev_state"])
			if prev_st == 1 and st_i == 2:
				d["cast_burst_timer"] = 0.42
			d["prev_state"] = st_i
			if float(d["cast_burst_timer"]) > 0.0:
				d["cast_burst_timer"] = maxf(0.0, float(d["cast_burst_timer"]) - delta)
			(d["alert_ring"] as MeshInstance3D).visible = (st_i == 1)
			var an := d["anim"] as AnimationPlayer
			var amap: Dictionary = d["anim_map"]
			if an != null:
				var target_m := "lontar" if float(d["cast_burst_timer"]) > 0.0 else ("rapal" if st_i == 1 else ("jalan" if spd > 0.3 else "diam"))
				if target_m != String(d["cur_anim"]) and amap.has(target_m):
					an.play(amap[target_m], 0.14)
					d["cur_anim"] = target_m
		else:
			# Bayangan Kabut GLB (4 klip NLA: Diam, Kejar, Serang, Tumbang!)
			if spd > 0.2:
				root.rotation.y = lerp_angle(root.rotation.y, atan2(vel3.x, vel3.z), minf(1.0, delta * 10.0))
			var an_bk := d["anim"] as AnimationPlayer
			var amap_bk: Dictionary = d["anim_map"]
			if an_bk != null:
				var near_b := is_instance_valid(player_bahula) and e2.global_position.distance_to(player_bahula.global_position) < 92.0
				var target_bk := "serang" if near_b else ("kejar" if spd > 0.35 else "diam")
				if target_bk != String(d["cur_anim"]) and amap_bk.has(target_bk):
					an_bk.play(amap_bk[target_bk], 0.14)
					d["cur_anim"] = target_bk
			else:
				body.position.y = 0.12 * sin(_elapsed * 4.2)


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
			builder.set_materials_dissolve(d["mats"] as Array, alpha_rem)
			var sh_d := d["shadow_disc"] as MeshInstance3D
			if sh_d != null and sh_d.material_override is StandardMaterial3D:
				(sh_d.material_override as StandardMaterial3D).albedo_color.a = 0.36 * alpha_rem
		d["fade_alpha"] = alpha_rem

		if t >= 2.05:
			if is_instance_valid(root):
				root.queue_free()
			_free_nameplate(d["np"] as Dictionary)
			_free_hp_bar_2d(d["hp_bar_2d"] as Dictionary)
		else:
			still_dying.append(d)
	dying_enemies = still_dying


func _sync_projectiles_and_hazards_3d(_delta: float) -> void:
	var seen_proj: Dictionary = {}
	var seen_haz: Dictionary = {}
	for ch in sim_2d.get_children():
		if ch is Polygon2D:
			(ch as Polygon2D).visible = false
			continue
		if not (ch is Area2D):
			continue
		var spath := String(ch.get_script().resource_path) if ch.get_script() != null else ""
		if spath.contains("HazardCircle") or ch.name.contains("HazardCircle"):
			(ch as Area2D).visible = false
			var hid := ch.get_instance_id()
			seen_haz[hid] = true
			if not hazard_map.has(hid):
				var h3d: Dictionary = builder.build_hazard_circle_3d()
				var hroot := h3d["root"] as Node3D
				hroot.position = Stage01ToonBuilder3D.map_to_3d((ch as Node2D).global_position, 0.0)
				world_3d.add_child(hroot)
				hazard_map[hid] = {
					"node_2d": ch,
					"h3d": h3d,
					"np": _create_nameplate("⚠ AWAS KABUT!", Color("#FF79E6"), 12),
				}
				_hazard_seen_count += 1
				_boss_rapal_timer = 0.95
			var entry: Dictionary = hazard_map[hid]
			var h3: Dictionary = entry["h3d"]
			var erupted: bool = bool(ch.get("_erupted")) if "_erupted" in ch else false
			var timer_v: float = float(ch.get("_timer")) if "_timer" in ch else 0.0
			var dur_v: float = float(ch.get("telegraph_duration")) if "telegraph_duration" in ch else 1.5
			var prog := clampf(1.0 - (timer_v / maxf(0.01, dur_v)), 0.0, 1.0)
			var fill := h3["fill"] as MeshInstance3D
			var fill_mat := h3["fill_mat"] as StandardMaterial3D
			var outer_mat := h3["outer_mat"] as StandardMaterial3D
			var plume := h3["plume"] as MeshInstance3D
			var plume_mat := h3["plume_mat"] as StandardMaterial3D
			if erupted:
				fill.scale = Vector3(1.0, 1.0, 1.0)
				fill_mat.albedo_color = Color(0.95, 0.22, 0.62, 0.72 * (ch as CanvasItem).modulate.a)
				outer_mat.albedo_color = Color(1.0, 0.28, 0.50, 0.90 * (ch as CanvasItem).modulate.a)
				plume.visible = true
				plume_mat.albedo_color = Color(0.94, 0.24, 0.72, 0.68 * (ch as CanvasItem).modulate.a)
			else:
				var sc := lerpf(0.18, 1.0, prog)
				fill.scale = Vector3(sc, 1.0, sc)
				fill_mat.albedo_color = Color(0.78, 0.16, 0.88, 0.26 + 0.44 * prog)
				outer_mat.albedo_color = Color(1.0, 0.42, 0.96, 0.65 + 0.35 * sin(prog * PI * 6.0))
				plume.visible = false
		elif spath.contains("Projectile") or ch.name.contains("Projectile") or ch.name.contains("Teluh"):
			(ch as Area2D).visible = false
			var iid := ch.get_instance_id()
			seen_proj[iid] = true
			if not projectile_map.has(iid):
				var p3: Node3D = builder.build_teluh_projectile_3d()
				world_3d.add_child(p3)
				projectile_map[iid] = {"node_2d": ch, "root_3d": p3}
				_boss_rapal_timer = 0.72
			(projectile_map[iid]["root_3d"] as Node3D).position = Stage01ToonBuilder3D.map_to_3d((ch as Node2D).global_position, 0.0)

	for iid in projectile_map.keys():
		if not seen_proj.has(iid) or not is_instance_valid(projectile_map[iid]["node_2d"]):
			var p3d := projectile_map[iid]["root_3d"] as Node3D
			if is_instance_valid(p3d):
				p3d.queue_free()
			projectile_map.erase(iid)

	for hid in hazard_map.keys():
		if not seen_haz.has(hid) or not is_instance_valid(hazard_map[hid]["node_2d"]):
			var hroot := hazard_map[hid]["h3d"]["root"] as Node3D
			if is_instance_valid(hroot):
				hroot.queue_free()
			_free_nameplate(hazard_map[hid]["np"] as Dictionary)
			hazard_map.erase(hid)


func _on_penawar_beam_launched(from_pos: Vector2, to_pos: Vector2, _broken_phase: int) -> void:
	_beam_events_seen += 1
	_beam_active = true
	_beam_t = 0.0
	_beam_from = Stage01ToonBuilder3D.map_to_3d(from_pos, 1.35)
	_beam_to = Stage01ToonBuilder3D.map_to_3d(to_pos, 1.85)
	if penawar_beam_3d.has("root"):
		var broot := penawar_beam_3d["root"] as Node3D
		broot.visible = true
		broot.position = _beam_from
		(penawar_beam_3d["orb"] as MeshInstance3D).visible = true
		(penawar_beam_3d["halo"] as MeshInstance3D).visible = true
		if penawar_beam_3d.has("trail"):
			(penawar_beam_3d["trail"] as MeshInstance3D).visible = true
		(penawar_beam_3d["shock"] as MeshInstance3D).visible = false


func _on_boss_phase_broken_3d(_broken_phase: int, _remaining: int) -> void:
	_boss_shatter_flash = 1.0


func _sync_penawar_beam_3d(delta: float) -> void:
	if not _beam_active or not penawar_beam_3d.has("root"):
		return
	_beam_t += delta
	var broot := penawar_beam_3d["root"] as Node3D
	var orb := penawar_beam_3d["orb"] as MeshInstance3D
	var halo := penawar_beam_3d["halo"] as MeshInstance3D
	var trail := penawar_beam_3d.get("trail", null) as MeshInstance3D
	var shock := penawar_beam_3d["shock"] as MeshInstance3D
	var shock_mat := penawar_beam_3d["shock_mat"] as StandardMaterial3D

	if _beam_t <= 0.50:
		var u := clampf(_beam_t / 0.50, 0.0, 1.0)
		var pos := _beam_from.lerp(_beam_to, u)
		pos.y += sin(u * PI) * 2.55
		broot.position = pos
		var sc := 0.96 + 0.42 * sin(u * PI)
		orb.scale = Vector3(sc, sc, sc)
		halo.rotation.y += delta * 12.0
		halo.rotation.x += delta * 6.0
		if trail != null:
			trail.visible = true
		shock.visible = false
	elif _beam_t <= 1.08:
		var v := clampf((_beam_t - 0.50) / 0.58, 0.0, 1.0)
		broot.position = _beam_to
		orb.visible = false
		halo.visible = false
		if trail != null:
			trail.visible = false
		shock.visible = true
		shock.rotation = Vector3.ZERO
		var s_sc := lerpf(0.85, 3.85, v)
		shock.scale = Vector3(s_sc, 1.0, s_sc)
		shock_mat.albedo_color = Color(1.0, 0.92, 0.42, (1.0 - v) * 0.92)
	else:
		_beam_active = false
		broot.visible = false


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
	if _boss_shatter_flash > 0.05:
		shake += Vector3(sin(_elapsed * 64.0), cos(_elapsed * 53.0) * 0.6, sin(_elapsed * 71.0)) * (_boss_shatter_flash * 0.34)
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
	nameplate_layer.visible = not modal_up
	if modal_up:
		return
	var placed: Array[Rect2] = []
	var wira_active := (GameManager.active_character == GameManager.ActiveCharacter.TABIB)
	_place_nameplate(wira_np, wira_root.position + Vector3(0.0, 2.28, 0.0), "Tabib Wira", Color("#7CFF9E") if wira_active else Color("#75C8FF"), 1.0, 0.0, placed)
	_place_nameplate(bahula_np, (bahula_3d["root"] as Node3D).position + Vector3(0.0, 2.38, 0.0), "Mpu Bahula", Color("#75C8FF") if wira_active else Color("#7CFF9E"), 1.0, 0.0, placed)
	_place_nameplate(bharada_np, (bharada_3d["root"] as Node3D).position + Vector3(0.0, 2.24, 0.0), "Mpu Bharada", Color("#FFE57A"), 1.0, 26.0, placed)

	# Calon Arang Boss nameplate
	if boss_3d.has("root"):
		var bpos := (boss_3d["root"] as Node3D).position
		var b_txt := "Calon Arang — CELAH RETAK!" if GameManager.boss_is_vulnerable else ("Calon Arang — Fase %d/3" % maxi(1, GameManager.boss_phase))
		var b_col := Color("#FFE866") if GameManager.boss_is_vulnerable else Color("#FF79B8")
		_place_nameplate(boss_np, bpos + Vector3(0.0, 3.42, 0.0), b_txt, b_col, 1.0, 34.0, placed)

	# 2 Pilar Segel + HP bar 2D
	for pe in pillar_entries:
		if is_instance_valid(pe["node_2d"]):
			var pn := pe["node_2d"] as Node2D
			var destroyed: bool = bool(pn.get("is_destroyed"))
			var ppos := (pe["root"] as Node3D).position
			var cur_hp: int = int(pn.get("current_hp")) if "current_hp" in pn else 40
			var max_hp_i: int = int(pn.get("max_hp")) if "max_hp" in pn else 40
			if not destroyed:
				_place_hp_bar_2d(pe["hp_bar_2d"] as Dictionary, ppos + Vector3(0.0, 3.05, 0.0), float(cur_hp) / float(maxi(1, max_hp_i)), float(pe["trail_ratio"]), float(pe["hit_flash"]), 1.0, 28.0, Color("#D66CFF"))
			else:
				(pe["hp_bar_2d"]["bg"] as ColorRect).visible = false
			var pcol := Color("#FFE672") if destroyed else Color("#E194FF")
			var ptxt := "%s ✓" % String(pe["name"]) if destroyed else String(pe["name"])
			_place_nameplate(pe["np"] as Dictionary, ppos + Vector3(0.0, 3.42 if not destroyed else 2.25, 0.0), ptxt, pcol, 1.0, 28.0, placed)

	# Minion aktif + HP bar 2D
	for iid in minion_map.keys():
		var d: Dictionary = minion_map[iid]
		if is_instance_valid(d["node_2d"]):
			var etype: String = String(d["type"])
			var hp_y := 2.65 if etype == "roh" else 2.15
			var rpos := (d["root"] as Node3D).position
			_place_hp_bar_2d(d["hp_bar_2d"] as Dictionary, rpos + Vector3(0.0, hp_y, 0.0), float(d["hp_ratio"]), float(d["trail_ratio"]), float(d["hit_flash"]), 1.0, 26.0)
			_place_nameplate(d["np"] as Dictionary, rpos + Vector3(0.0, hp_y + 0.34, 0.0), String(d["disp_name"]), Color("#FF6363"), 1.0, 26.0, placed)

	for d in dying_enemies:
		var rpos := (d["root"] as Node3D).position
		var a := float(d.get("fade_alpha", 1.0))
		_place_hp_bar_2d(d["hp_bar_2d"] as Dictionary, rpos + Vector3(0.0, 1.25, 0.0), 0.0, float(d["trail_ratio"]), 0.0, a * 0.8, 22.0)
		_place_nameplate(d["np"] as Dictionary, rpos + Vector3(0.0, 1.56, 0.0), String(d["disp_name"]), Color("#FF6363"), a * 0.85, 22.0, placed)

	# HazardCircle peringatan di atas lingkaran kabut beracun!
	for hid in hazard_map.keys():
		var he: Dictionary = hazard_map[hid]
		if is_instance_valid(he["node_2d"]):
			var h2 := he["node_2d"] as Node2D
			var timer_v: float = float(h2.get("_timer")) if "_timer" in h2 else 0.0
			var hpos := (he["h3d"]["root"] as Node3D).position
			_place_nameplate(he["np"] as Dictionary, hpos + Vector3(0.0, 1.25, 0.0), "⚠ KABUT %.1fs" % maxf(0.0, timer_v), Color("#FF79E6"), 0.96, 26.0, placed)

	var sanc_txt := "★ LONTARKAN PENAWAR [E] ★" if GameManager.boss_is_vulnerable else "Lingkaran Penyalur [E]"
	_place_nameplate(sanctuary_np, Stage01ToonBuilder3D.map_to_3d(sacred_sanctuary_2d.global_position, 1.85), sanc_txt, Color("#FFF278") if GameManager.boss_is_vulnerable else Color("#FFE66E"), 1.0, 24.0, placed)
	_place_nameplate(alchemy_np, Stage01ToonBuilder3D.map_to_3d(alchemy_station_2d.global_position, 1.78), "Meja Alkimia Posko", Color("#6EF2DC"), 0.96, 18.0, placed)

	for d in herb_entries:
		if is_instance_valid(d["node_2d"]):
			var ready_h: bool = bool((d["node_2d"] as Node2D).get("is_ready_to_harvest"))
			var is_w: bool = bool(d.get("is_wijaya", false))
			var col := Color("#FFF080") if is_w else (Color("#E678FF") if bool(d["is_toxic"]) else Color("#C9F7A8"))
			_place_nameplate(d["np"] as Dictionary, (d["root"] as Node3D).position + Vector3(0.0, 1.25, 0.0), String(d["name"]), col, 0.98 if ready_h else 0.40, 22.0 if is_w else 14.0, placed)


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


func _find_anim_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for c in node.get_children():
		var f := _find_anim_player(c)
		if f != null:
			return f
	return null


# ===================== UJI OTOMATIS QUALITY GATE STAGE 4 3D =====================

func _dismiss_bharada_modal() -> void:
	var hud := sim_2d.get_node_or_null("GameHUD")
	if hud != null and hud.has_method("close_bharada_dialog"):
		hud.call("close_bharada_dialog")


func _save_shot(abs_path: String) -> void:
	var img := get_viewport().get_texture().get_image()
	if img != null:
		img.save_png(abs_path)
		print("SAVED_STAGE4_3D: ", abs_path)


func _step_auto_shots(delta: float) -> void:
	var out_dir := ProjectSettings.globalize_path("res://docs/studi_blender_jalur1/uji_stage4_3d")
	var ph: int = int(get_meta(&"shot_phase", 0))
	var t: float = float(get_meta(&"shot_t", 0.0)) + delta
	set_meta(&"shot_t", t)

	if ph == 0 and t >= 0.16:
		_save_shot(out_dir.path_join("00_dialog_potret_bharada_3d.png"))
		_dismiss_bharada_modal()
		active_preset = 2
		zoom_mult = 1.05
		player_tabib.global_position = Vector2(1060, 1385)
		player_bahula.global_position = Vector2(980, 1405)
		proxy_cam_2d._active_target = player_tabib
		proxy_cam_2d.global_position = Vector2(1065, 1340)
		set_meta(&"shot_phase", 1)
		set_meta(&"shot_t", 0.0)
	elif ph == 1 and t >= 0.28:
		# 1. Posko Mantra Suci Selatan: Mpu Bharada, Wira, Bahula, Meja Alkimia, Lingkaran Penyalur, Lorong Masuk Gua Selatan!
		_save_shot(out_dir.path_join("01_posko_bharada_mulut_gua.png"))
		# 2. Altar Kuil Dewi Durga + Calon Arang Fase 1 + 2 Pilar Segel + Relung Arca Durga + Bayangan Kabut!
		active_preset = 1
		zoom_mult = 1.06
		GameManager.active_character = GameManager.ActiveCharacter.BAHULA
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.BAHULA)
		player_bahula.global_position = Vector2(1100, 860)
		proxy_cam_2d._active_target = player_bahula
		proxy_cam_2d.global_position = Vector2(1100, 520)
		set_meta(&"shot_phase", 2)
		set_meta(&"shot_t", 0.0)
	elif ph == 2 and t >= 0.30:
		_save_shot(out_dir.path_join("02_altar_durga_calon_arang_fase1.png"))
		# 3. Mpu Bahula tebas Pilar Barat di samping Bunga Wijaya Kusuma bersinar emas!
		active_preset = 2
		zoom_mult = 0.96
		player_bahula.global_position = Vector2(615, 585)
		player_bahula.facing_dir = Vector2(0.95, -0.30).normalized()
		proxy_cam_2d.global_position = Vector2(585, 610)
		player_bahula.set("_attack_cd_timer", 0.0)
		player_bahula.call("_perform_attack", 0)
		set_meta(&"shot_phase", 3)
		set_meta(&"shot_t", 0.0)
	elif ph == 3 and t >= 0.14:
		_save_shot(out_dir.path_join("03_bahula_kombo_pilar_wijayakusuma.png"))
		# 4. Kedua Pilar Hancur -> Perisai Retak Emas + Sinar Emas Penawar Suci 3D melesat ke Calon Arang!
		active_preset = 1
		zoom_mult = 1.16
		sim_2d.call("simulate_break_pillars")
		GameManager.active_character = GameManager.ActiveCharacter.TABIB
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.TABIB)
		player_tabib.global_position = Vector2(1100, 1235)
		proxy_cam_2d._active_target = player_tabib
		proxy_cam_2d.global_position = Vector2(1100, 825)
		_on_penawar_beam_launched(sacred_sanctuary_2d.global_position, boss_2d.global_position, 1)
		set_meta(&"shot_phase", 4)
		set_meta(&"shot_t", 0.0)
	elif ph == 4 and t >= 0.20:
		_save_shot(out_dir.path_join("04_perisai_retak_sinar_penawar_emas.png"))
		# 5. Masuk Fase 2: HazardCircle 3D di lantai gua + Murid Teluh Altar GLB!
		player_tabib.global_position = Vector2(1060, 1385)
		sim_2d.call("simulate_break_boss_phase")
		_beam_active = false
		if penawar_beam_3d.has("root"):
			(penawar_beam_3d["root"] as Node3D).visible = false
		active_preset = 2
		zoom_mult = 1.02
		GameManager.active_character = GameManager.ActiveCharacter.BAHULA
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.BAHULA)
		player_bahula.global_position = Vector2(960, 740)
		proxy_cam_2d._active_target = player_bahula
		proxy_cam_2d.global_position = Vector2(1040, 680)
		if boss_2d != null and boss_2d.has_method("_spawn_hazard_circle"):
			boss_2d.call("_spawn_hazard_circle")
		set_meta(&"shot_phase", 5)
		set_meta(&"shot_t", 0.0)
	elif ph == 5 and t >= 0.45:
		_save_shot(out_dir.path_join("05_fase2_hazard_circle_murid.png"))
		# 6. Fase 3 Murka Walu Nateng Girah (atmosfer gua merah-ungu + Roh Penjaga Lipyakara + zoom-out Minimap!)
		sim_2d.call("simulate_break_boss_phase")
		_beam_active = false
		if penawar_beam_3d.has("root"):
			(penawar_beam_3d["root"] as Node3D).visible = false
		active_preset = 1
		zoom_mult = 1.24
		player_bahula.global_position = Vector2(1100, 920)
		proxy_cam_2d.global_position = Vector2(1100, 700)
		set_meta(&"shot_phase", 6)
		set_meta(&"shot_t", 0.0)
	elif ph == 6 and t >= 0.50:
		_save_shot(out_dir.path_join("06_fase3_murka_roh_zoomout.png"))
		print("STAGE4_3D_SHOTS_DONE | pillars=%d herbs=%d hazards_seen=%d beams=%d phase=%d" % [
			pillar_entries.size(), herb_entries.size(), _hazard_seen_count, _beam_events_seen, GameManager.boss_phase
		])
		get_tree().quit(0)


func _step_auto_boss(delta: float) -> void:
	var ph: int = int(get_meta(&"boss_phase_test", 0))
	var t: float = float(get_meta(&"boss_t", 0.0)) + delta
	set_meta(&"boss_t", t)

	if ph == 0 and t >= 0.12:
		_dismiss_bharada_modal()
		# QG-1: Wira walk check
		Input.action_press("move_right")
		set_meta(&"boss_phase_test", 1)
		set_meta(&"boss_t", 0.0)
	elif ph == 1 and t >= 0.24:
		var st_w: Dictionary = hero_fx.get_debug_state()
		set_meta(&"qg1_wira", String(st_w.get("wira_key", "")))
		Input.action_release("move_right")
		# QG-2: Switch ke Bahula & duel waktu-nyata Bayangan Kabut Fase 1 (target: mati & HP Bahula == 100!)
		GameManager.active_character = GameManager.ActiveCharacter.BAHULA
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.BAHULA)
		GameManager.bahula_hp = 100
		proxy_cam_2d._active_target = player_bahula
		for ch in minions_2d.get_children():
			if ch is Node2D:
				set_meta(&"qg2_shadow_ref", ch)
				set_meta(&"qg2_shadow_max_y", float(ch.get("danger_zone_max_y")))
				player_bahula.global_position = (ch as Node2D).global_position + Vector2(-58.0, 0.0)
				player_bahula.facing_dir = Vector2.RIGHT
				proxy_cam_2d.global_position = (ch as Node2D).global_position
				break
		player_bahula.set("combo_step", 0)
		player_bahula.set("_attack_cd_timer", 0.0)
		set_meta(&"boss_phase_test", 2)
		set_meta(&"boss_t", 0.0)
	elif ph == 2:
		var s_ref: Variant = get_meta(&"qg2_shadow_ref", null)
		if is_instance_valid(s_ref):
			var s2 := s_ref as Node2D
			if player_bahula.global_position.distance_to(s2.global_position) > 72.0:
				player_bahula.global_position = s2.global_position + (player_bahula.global_position - s2.global_position).normalized() * 58.0
			player_bahula.facing_dir = (s2.global_position - player_bahula.global_position).normalized()
			if float(player_bahula.get("_attack_cd_timer")) <= 0.0:
				player_bahula.call("_perform_attack", 0)
		if (not is_instance_valid(s_ref)) or t >= 2.2:
			set_meta(&"qg2_shadow_dead", not is_instance_valid(s_ref))
			set_meta(&"qg2_bahula_hp", GameManager.bahula_hp)
			# QG-3: Tebas Pilar Barat & Pilar Timur sampai runtuh (cek kombo 1->2->3 & boss_is_vulnerable!)
			var pb := pillars_2d.get_node("PilarBarat") as Node2D
			player_bahula.global_position = pb.global_position + Vector2(-60.0, 0.0)
			player_bahula.facing_dir = Vector2.RIGHT
			player_bahula.set("combo_step", 0)
			player_bahula.set("_attack_cd_timer", 0.0)
			set_meta(&"qg3_hits", [])
			set_meta(&"boss_phase_test", 3)
			set_meta(&"boss_t", 0.0)
	elif ph == 3:
		var pb := pillars_2d.get_node("PilarBarat") as Node2D
		var pt := pillars_2d.get_node("PilarTimur") as Node2D
		var target_pil: Node2D = pb if not bool(pb.get("is_destroyed")) else (pt if not bool(pt.get("is_destroyed")) else null)
		if target_pil != null:
			player_bahula.global_position = target_pil.global_position + Vector2(-60.0, 0.0)
			player_bahula.facing_dir = Vector2.RIGHT
			proxy_cam_2d.global_position = target_pil.global_position
			if float(player_bahula.get("_attack_cd_timer")) <= 0.0:
				player_bahula.call("_perform_attack", 0)
				var hits: Array = get_meta(&"qg3_hits", [])
				var st_b: Dictionary = hero_fx.get_debug_state()
				if hits.size() < 4:
					hits.append(String(st_b.get("bahula_key", "")))
					set_meta(&"qg3_hits", hits)
		if GameManager.boss_is_vulnerable or t >= 3.5:
			set_meta(&"qg3_vulnerable", GameManager.boss_is_vulnerable)
			# QG-4: Racik Penawar Suci Fase 1 (kayu_cendana + jahe_merah) & lontarkan dari Posko!
			GameManager.add_herb("kayu_cendana", 2, false)
			GameManager.add_herb("jahe_merah", 2, false)
			var brew_res: Dictionary = GameManager.brew_potion_into_pouch(["kayu_cendana", "jahe_merah"])
			set_meta(&"qg4_brew_ok", bool(brew_res.get("ok", false)))
			GameManager.active_character = GameManager.ActiveCharacter.TABIB
			EventBus.active_character_changed.emit(GameManager.ActiveCharacter.TABIB)
			player_tabib.global_position = sacred_sanctuary_2d.global_position + Vector2(0.0, 26.0)
			proxy_cam_2d._active_target = player_tabib
			proxy_cam_2d.global_position = Vector2(1100, 820)
			sim_2d.call("attempt_launch_penawar_suci")
			set_meta(&"boss_phase_test", 4)
			set_meta(&"boss_t", 0.0)
	elif ph == 4 and t >= 0.45:
		set_meta(&"qg4_phase_after_p1", GameManager.boss_phase)
		set_meta(&"qg4_beams_seen", _beam_events_seen)
		# Cek HazardCircle 3D di Fase 2
		GameManager.active_character = GameManager.ActiveCharacter.BAHULA
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.BAHULA)
		player_bahula.global_position = Vector2(1020, 740)
		if boss_2d != null and boss_2d.has_method("_spawn_hazard_circle"):
			boss_2d.call("_spawn_hazard_circle")
		set_meta(&"boss_phase_test", 5)
		set_meta(&"boss_t", 0.0)
	elif ph == 5 and t >= 0.25:
		set_meta(&"qg5_hazards", _hazard_seen_count)
		# QG-5: Pecahkan Fase 2 & Fase 3 -> Stage 4 MENANG!
		sim_2d.call("simulate_break_boss_phase")
		set_meta(&"boss_phase_test", 6)
		set_meta(&"boss_t", 0.0)
	elif ph == 6 and t >= 0.25:
		var phase3_seen := (GameManager.boss_phase == 3)
		sim_2d.call("simulate_break_boss_phase")
		var qg1: bool = String(get_meta(&"qg1_wira", "")) == "jalan"
		var qg2: bool = bool(get_meta(&"qg2_shadow_dead", false)) and int(get_meta(&"qg2_bahula_hp", 0)) == 100 and float(get_meta(&"qg2_shadow_max_y", 0.0)) >= 1100.0
		var qg3_hits: Array = get_meta(&"qg3_hits", [])
		var qg3: bool = bool(get_meta(&"qg3_vulnerable", false)) and qg3_hits.size() >= 3 and qg3_hits[0] == "tebaskiri_diam" and qg3_hits[1] == "tebaskanan_diam" and qg3_hits[2] == "tusuk_diam"
		var qg4: bool = bool(get_meta(&"qg4_brew_ok", false)) and int(get_meta(&"qg4_phase_after_p1", 0)) == 2 and int(get_meta(&"qg4_beams_seen", 0)) >= 1
		var qg5: bool = int(get_meta(&"qg5_hazards", 0)) >= 1 and phase3_seen and GameManager.stage_ended and GameManager.boss_shields_remaining == 0
		var ca_clips: int = (boss_3d.get("anim_map", {}) as Dictionary).size()
		var bh_clips: int = (bharada_3d.get("anim_map", {}) as Dictionary).size()
		var pil_glb: bool = pillar_entries.size() >= 2 and bool(pillar_entries[0]["node_2d"] != null)
		var glb_ok: bool = (
			bool(boss_3d.get("is_glb", false))
			and bool(bharada_3d.get("is_glb", false))
			and bool(altar_niche_3d.get("is_glb", false))
			and _glb_wijaya_loaded
			and _glb_bk_loaded
			and ca_clips == 4
			and bh_clips == 2
			and _bk_clips_count == 4
			and pil_glb
		)
		var ok: bool = qg1 and qg2 and qg3 and qg4 and qg5 and glb_ok
		print("UJI_STAGE4_BOSS_%s | GLB6(ok=%s ca=%d bh=%d bk=%d wk=%s durga=%s) | QG1(wira=%s)=%s | QG2(shadow=%s hp=%d maxY=%.0f)=%s | QG3(vuln=%s hits=%s)=%s | QG4(brew=%s p=%d beam=%d)=%s | QG5(haz=%d p3=%s won=%s)=%s" % [
			"LOLOS" if ok else "GAGAL",
			str(glb_ok), ca_clips, bh_clips, _bk_clips_count, str(_glb_wijaya_loaded), str(bool(altar_niche_3d.get("is_glb", false))),
			String(get_meta(&"qg1_wira", "")), str(qg1),
			str(get_meta(&"qg2_shadow_dead", false)), int(get_meta(&"qg2_bahula_hp", 0)), float(get_meta(&"qg2_shadow_max_y", 0.0)), str(qg2),
			str(get_meta(&"qg3_vulnerable", false)), str(qg3_hits), str(qg3),
			str(get_meta(&"qg4_brew_ok", false)), int(get_meta(&"qg4_phase_after_p1", 0)), int(get_meta(&"qg4_beams_seen", 0)), str(qg4),
			int(get_meta(&"qg5_hazards", 0)), str(phase3_seen), str(GameManager.stage_ended), str(qg5),
		])
		get_tree().quit(0 if ok else 1)


func _step_auto_profile(delta: float) -> void:
	_auto_frame += 1
	if _auto_frame == 4:
		_dismiss_bharada_modal()
		active_preset = 1
		zoom_mult = 1.05
		GameManager.active_character = GameManager.ActiveCharacter.BAHULA
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.BAHULA)
		player_bahula.global_position = Vector2(1100, 760)
		proxy_cam_2d._active_target = player_bahula
		proxy_cam_2d.global_position = Vector2(1100, 560)
	if _auto_frame > 18:
		_prof_elapsed += delta
		_prof_samples.append(delta * 1000.0)
	if _prof_elapsed >= 2.6:
		_prof_samples.sort()
		var n := _prof_samples.size()
		var med := _prof_samples[n / 2] if n > 0 else 0.0
		var p95 := _prof_samples[mini(n - 1, int(float(n) * 0.95))] if n > 0 else 0.0
		print("PROFIL_STAGE4_3D_RTX3050 | samples=%d | med=%.2fms (%d FPS) | p95=%.2fms | fps_engine=%d" % [
			n, med, int(round(1000.0 / maxf(med, 0.1))), p95, int(Engine.get_frames_per_second())
		])
		get_tree().quit(0)
