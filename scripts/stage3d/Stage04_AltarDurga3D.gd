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
var ratna_2d: Area2D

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
var ratna_3d: Dictionary = {}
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
var _beam_is_success: bool = true
var _boss_shatter_flash: float = 0.0
var _boss_resolve_trail: float = 1.0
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
var boss_resolve_bar_2d: Dictionary = {}
var ratna_np: Dictionary = {}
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
	builder.light_stage = 4

	var az := deg_to_rad(AZIMUT_DEG)
	var el := deg_to_rad(ELEVASI_DEG)
	cam_dir = Vector3(cos(el) * sin(az), sin(el), cos(el) * cos(az)).normalized()

	if moon_3d != null:
		moon_3d.global_position = Vector3(-7.6, 11.5, 4.2)
		moon_3d.look_at(Vector3.ZERO, Vector3.UP)

	GameManager.activate_stage(sim_2d)
	_hook_simulation_2d()
	_init_nameplate_layer()
	_build_world_geometry_3d()
	_spawn_dynamic_entities_3d()
	_sync_minions_3d(0.016)
	_update_camera_3d(1.0)
	_sync_nameplates_2d()
	_update_hint_label(false)

	EventBus.boss_potion_thrown.connect(_on_potion_thrown_3d)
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
	else:
		sim_2d.dialogue.begin()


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

	for child_name in [
		"Entities", "MapVisuals", "CalonArangBoss", "Pillars",
		"SacredSanctuary", "AlchemyStation", "RatnaManggali",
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

	# 2b. Pelataran Ubin Batu Candi Bundar di Altar Utara (arena tengah lega tanpa 2 pilar!)
	var mat_plaza: ShaderMaterial = builder.make_textured_ground_mat("tex_batu_candi.png", Color("#74688E"), Vector2(0.085, 0.085))
	var altar_pt := Vector2(1100, 440)
	var pdisc := PackedVector2Array()
	for k in range(18):
		var a := TAU * float(k) / 18.0
		pdisc.append(altar_pt + Vector2(cos(a) * 320.0, sin(a) * 245.0))
	var pmesh: Node3D = builder.build_polygon_mesh_3d(pdisc, 0.002, mat_plaza, "PelataranAltarUtara")
	world_3d.add_child(pmesh)

	# 3. Lantai Serambi Selatan (zona aman disamakan persis dengan batu vulkanik aula agar menyatu dalam gua!)
	var sanc_poly: PackedVector2Array = layout["sanctuary_poly"]
	var sanc_mesh: Node3D = builder.build_polygon_mesh_3d(sanc_poly, -0.008, mat_cave, "LantaiPoskoMantra3D")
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
		builder.ground_glow(anglo["root"], 2.1, Color(1.0, 0.48, 0.17, 0.34))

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
	builder.ground_glow(sanctuary_3d["root"], 3.2, Color(1.0, 0.70, 0.32, 0.22))

	alchemy_3d = builder.build_meja_alkimia_3d()
	(alchemy_3d["root"] as Node3D).position = Stage01ToonBuilder3D.map_to_3d(alchemy_station_2d.global_position, 0.0)
	world_3d.add_child(alchemy_3d["root"] as Node3D)
	builder.ground_glow(alchemy_3d["root"], 2.1, Color(1.0, 0.54, 0.20, 0.21))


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
		builder.apply_character_glb_materials(binst, true)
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

	# 4. Final Boss: Calon Arang aktif + Bilah Amarah 2D + Zona Lempar & Pulse 3D!
	boss_3d = builder.build_calon_arang_boss_3d()
	(boss_3d["root"] as Node3D).position = Stage01ToonBuilder3D.map_to_3d(boss_2d.global_position, 0.36)
	world_3d.add_child(boss_3d["root"] as Node3D)
	boss_np = _create_nameplate("Calon Arang — Fase 1/3", Color("#FF79B8"), 14)
	boss_resolve_bar_2d = _create_enemy_hp_bar_2d(86.0, 8.0)

	# 5. (2 Pilar Segel dihapus — aula tengah 100% lega untuk duel langsung Break & Purify!)

	# 6. NPC Serambi Selatan: Ratna Manggali 3D (GLB 2 klip NLA: Diam & Sapa!)
	ratna_3d = builder.build_ratna_manggali_3d()
	(ratna_3d["root"] as Node3D).position = Stage01ToonBuilder3D.map_to_3d(ratna_2d.global_position, 0.0)
	world_3d.add_child(ratna_3d["root"] as Node3D)
	ratna_np = _create_nameplate("Ratna Manggali", Color("#FFE57A"), 13)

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
	sanctuary_np = _create_nameplate("Prasasti Mantra Mpu Bharada", Color("#FFE66E"), 12)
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
	if "dialogue" in GameManager.modal_sources:
		quest_arrow_3d.hide()
		wira_ring.hide()
		bahula_3d.ring.hide()
	if ratna_3d.has("ring") and ratna_3d["ring"] != null:
		(ratna_3d["ring"] as Node3D).visible = not ("dialogue" in GameManager.modal_sources)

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

	# Ratna Manggali menghadap tokoh terdekat + putar klip NLA `Sapa` saat tokoh dekat / boss goyah!
	if ratna_3d.has("root") and ratna_2d != null:
		var active_p := player_tabib if wira_active else player_bahula
		var to_p := active_p.global_position - ratna_2d.global_position
		var near_r := to_p.length() < 220.0
		if to_p.length() < 420.0:
			var rroot := ratna_3d["root"] as Node3D
			rroot.rotation.y = lerp_angle(rroot.rotation.y, atan2(to_p.x, to_p.y), minf(1.0, delta * 5.0))
		var r_anim := ratna_3d.get("anim", null) as AnimationPlayer
		var r_map: Dictionary = ratna_3d.get("anim_map", {})
		if r_anim != null:
			var target_r := "sapa" if (GameManager.boss_is_vulnerable or near_r) else "diam"
			if target_r != String(ratna_3d.get("cur_anim", "")) and r_map.has(target_r):
				r_anim.play(r_map[target_r], 0.20)
				ratna_3d["cur_anim"] = target_r
		var rring := ratna_3d["ring"] as MeshInstance3D
		if rring != null:
			var rs := 0.96 + 0.06 * sin(_elapsed * 3.0)
			rring.scale = Vector3(rs, 1.0, rs)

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
	if GameManager.stage_ended or boss_2d == null or not is_instance_valid(boss_2d):
		return Vector2.ZERO
	if wira_active:
		if GameManager.boss_is_vulnerable:
			return boss_2d.global_position if not GameManager.ready_potions.is_empty() else alchemy_station_2d.global_position
		return alchemy_station_2d.global_position
	# Mpu Bahula -> arahkan langsung ke Calon Arang yang aktif bergerak!
	return boss_2d.global_position


func _sync_boss_and_atmosphere_3d(delta: float) -> void:
	var phase: int = maxi(1, GameManager.boss_phase)
	var vuln: bool = GameManager.boss_is_vulnerable
	var repented: bool = bool(boss_2d.get("is_repented")) if (boss_2d != null and "is_repented" in boss_2d) else false
	var hit_fl: float = float(boss_2d.get("hit_flash_timer")) if (boss_2d != null and "hit_flash_timer" in boss_2d) else 0.0
	var blink_fl: float = float(boss_2d.get("blink_flash_timer")) if (boss_2d != null and "blink_flash_timer" in boss_2d) else 0.0
	var pulse_ratio: float = float(boss_2d.get("pulse_windup_ratio")) if (boss_2d != null and "pulse_windup_ratio" in boss_2d) else 0.0
	var b_state: String = String(boss_2d.get("boss_state")) if (boss_2d != null and "boss_state" in boss_2d) else "hover"
	if _boss_shatter_flash > 0.0:
		_boss_shatter_flash = maxf(0.0, _boss_shatter_flash - delta * 2.2)

	var resolve_ratio := clampf(float(GameManager.boss_resolve_hp) / float(maxi(1, GameManager.boss_resolve_max)), 0.0, 1.0)
	_boss_resolve_trail = move_toward(_boss_resolve_trail, resolve_ratio, delta * 0.55)

	# Calon Arang GLB — posisi dinamis (melayang -> tersungkur saat Stagger -> bersimpuh saat Bertobat!)
	if _boss_rapal_timer > 0.0:
		_boss_rapal_timer = maxf(0.0, _boss_rapal_timer - delta)
	if boss_3d.has("root") and boss_2d != null and is_instance_valid(boss_2d):
		var broot := boss_3d["root"] as Node3D
		var target_h: float = 0.0 if (vuln or repented) else 0.36
		var target_pos3 := Stage01ToonBuilder3D.map_to_3d(boss_2d.global_position, target_h)
		if blink_fl > 0.36:
			broot.position = target_pos3
		else:
			broot.position = broot.position.lerp(target_pos3, minf(1.0, delta * 14.0))

		var look_target_2d: Vector2 = player_tabib.global_position if (vuln or repented) else player_bahula.global_position
		var face_v: Vector2 = look_target_2d - boss_2d.global_position
		if face_v.length_squared() > 9.0:
			var body := boss_3d["body"] as Node3D
			body.rotation.y = lerp_angle(body.rotation.y, atan2(face_v.x, face_v.y), minf(1.0, delta * 7.5))

		var ca_anim := boss_3d.get("anim", null) as AnimationPlayer
		var ca_map: Dictionary = boss_3d.get("anim_map", {})
		if ca_anim != null:
			var target_ca := "melayang"
			if repented or (GameManager.stage_ended and GameManager.boss_shields_remaining <= 0):
				target_ca = "kalah"
			elif vuln:
				target_ca = "retak"
			elif b_state == "cast" or b_state == "pulse_windup" or _boss_rapal_timer > 0.0:
				target_ca = "rapal"
			if target_ca != String(boss_3d.get("cur_anim", "")) and ca_map.has(target_ca):
				ca_anim.play(ca_map[target_ca], 0.16)
				boss_3d["cur_anim"] = target_ca

		var dome := boss_3d["shield_dome"] as MeshInstance3D
		var s_mat := boss_3d["shield_mat"] as StandardMaterial3D
		var ring := boss_3d["shield_ring"] as MeshInstance3D
		var r_mat := boss_3d["ring_mat"] as StandardMaterial3D
		var lgt := boss_3d["light"] as OmniLight3D
		var prabha_mats: Array = boss_3d.get("prabha_mats", [])
		var prabha_node := boss_3d.get("prabha_node", null) as Node3D
		var kitab_nodes: Array = boss_3d.get("kitab_nodes", [])

		ring.rotation.y -= delta * (2.8 if vuln else (1.5 + float(phase) * 0.45))
		var flash_amt: float = maxf(_boss_shatter_flash, clampf(hit_fl * 4.0, 0.0, 1.0))
		var prabha_col := Color("#D65BFF")
		if repented or (GameManager.stage_ended and GameManager.boss_shields_remaining <= 0):
			dome.visible = false
			ring.visible = false
			prabha_col = Color("#A8FF9A")
			lgt.light_color = Color("#A8FF9A")
			lgt.light_energy = 2.8
			if prabha_node != null:
				prabha_node.visible = false
			for kn in kitab_nodes:
				if is_instance_valid(kn):
					(kn as Node3D).visible = false
		elif vuln:
			dome.visible = true
			ring.visible = true
			var fl := 0.16 + 0.14 * sin(_elapsed * 13.0)
			s_mat.albedo_color = Color(1.0, 0.88, 0.26, fl)
			dome.scale = Vector3.ONE * (0.96 + 0.05 * sin(_elapsed * 11.0))
			r_mat.albedo_color = Color(1.0, 0.94, 0.42, 0.94)
			prabha_col = Color("#FFE860")
			lgt.light_color = Color("#FFE36E")
			lgt.light_energy = 3.2 + 0.6 * sin(_elapsed * 10.0)
			if prabha_node != null:
				prabha_node.visible = true
				prabha_node.scale = Vector3.ONE * (0.92 + 0.04 * sin(_elapsed * 14.0))
		elif phase == 3:
			dome.visible = true
			ring.visible = true
			var a3 := 0.18 + 0.09 * sin(_elapsed * 5.2)
			s_mat.albedo_color = Color(0.92, 0.16, 0.46, a3).lerp(Color(1.0, 0.96, 0.72, 0.55), flash_amt)
			dome.scale = Vector3.ONE * (1.04 + 0.04 * sin(_elapsed * 5.2))
			r_mat.albedo_color = Color(1.0, 0.30, 0.56, 0.92)
			prabha_col = Color("#FF345E").lerp(Color("#FFF5A8"), flash_amt * 0.7)
			lgt.light_color = Color("#FF4674")
			lgt.light_energy = 3.1 + flash_amt * 2.2
			if prabha_node != null:
				prabha_node.visible = true
				var p3s := 1.10 + 0.06 * sin(_elapsed * 6.0)
				prabha_node.scale = Vector3(p3s, p3s, p3s)
		elif phase == 2:
			dome.visible = true
			ring.visible = true
			var a2 := 0.15 + 0.08 * sin(_elapsed * 4.2)
			s_mat.albedo_color = Color(0.78, 0.20, 0.86, a2).lerp(Color(1.0, 0.96, 0.72, 0.55), flash_amt)
			dome.scale = Vector3.ONE * (1.0 + 0.035 * sin(_elapsed * 4.2))
			r_mat.albedo_color = Color(0.95, 0.38, 0.96, 0.88)
			prabha_col = Color("#EE48C4").lerp(Color("#FFF5A8"), flash_amt * 0.7)
			lgt.light_color = Color("#E454D4")
			lgt.light_energy = 2.7 + flash_amt * 2.2
			if prabha_node != null:
				prabha_node.visible = true
				var p2s := 1.04 + 0.04 * sin(_elapsed * 4.5)
				prabha_node.scale = Vector3(p2s, p2s, p2s)
		else:
			dome.visible = true
			ring.visible = true
			var a1 := 0.12 + 0.06 * sin(_elapsed * 3.4)
			s_mat.albedo_color = Color(0.62, 0.18, 0.92, a1).lerp(Color(1.0, 0.96, 0.72, 0.55), flash_amt)
			dome.scale = Vector3.ONE * (0.98 + 0.03 * sin(_elapsed * 3.4))
			r_mat.albedo_color = Color(0.86, 0.42, 1.0, 0.84)
			prabha_col = Color("#CE58FF").lerp(Color("#FFF5A8"), flash_amt * 0.7)
			lgt.light_color = Color("#C45EFF")
			lgt.light_energy = 2.4 + flash_amt * 2.2
			if prabha_node != null:
				prabha_node.visible = true
				prabha_node.scale = Vector3.ONE

		for pm in prabha_mats:
			if pm is ShaderMaterial:
				(pm as ShaderMaterial).set_shader_parameter("lit_color", prabha_col)

		# Telegrap Abyssal Pulse 3D
		var p_ring := boss_3d.get("pulse_ring", null) as MeshInstance3D
		var p_fill := boss_3d.get("pulse_fill", null) as MeshInstance3D
		var p_fmat := boss_3d.get("pulse_fill_mat", null) as StandardMaterial3D
		if p_ring != null and p_fill != null:
			var show_pulse := (pulse_ratio > 0.01 and not vuln and not repented)
			p_ring.visible = show_pulse
			p_fill.visible = show_pulse
			if show_pulse:
				var psc := lerpf(0.18, 1.0, pulse_ratio)
				p_fill.scale = Vector3(psc, 1.0, psc)
				if p_fmat != null:
					p_fmat.albedo_color = Color(0.95, 0.22, 0.78, 0.22 + 0.48 * pulse_ratio)

		# Cincin jarak lempar Penawar Suci Tabib Wira (hanya tampil saat Calon Arang Stagger!)
		var t_ring := boss_3d.get("throw_zone_ring", null) as MeshInstance3D
		if t_ring != null:
			t_ring.visible = vuln and not repented
			if t_ring.visible:
				var tsc := 0.98 + 0.025 * sin(_elapsed * 6.5)
				t_ring.scale = Vector3(tsc, 1.0, tsc)

		# Kilau cincin asap Shadow Blink
		var b_burst := boss_3d.get("blink_burst", null) as MeshInstance3D
		var b_mat := boss_3d.get("blink_mat", null) as StandardMaterial3D
		if b_burst != null:
			b_burst.visible = blink_fl > 0.02
			if b_burst.visible:
				var bu := 1.0 - clampf(blink_fl / 0.48, 0.0, 1.0)
				var bsc := lerpf(0.65, 2.35, bu)
				b_burst.scale = Vector3(bsc, 1.0, bsc)
				if b_mat != null:
					b_mat.albedo_color = Color(0.84, 0.40, 1.0, (1.0 - bu) * 0.85)

	# Prasasti Mantra Titipan Mpu Bharada di Serambi Selatan
	if sanctuary_3d.has("beacon_mat"):
		var bmat := sanctuary_3d["beacon_mat"] as StandardMaterial3D
		var slgt := sanctuary_3d["light"] as OmniLight3D
		var oring := sanctuary_3d["outer_ring"] as MeshInstance3D
		var iring := sanctuary_3d["inner_ring"] as MeshInstance3D
		if vuln or repented:
			bmat.albedo_color = Color(0.62, 1.0, 0.58, 0.20 + 0.08 * sin(_elapsed * 6.0))
			slgt.light_energy = 3.2 + 0.5 * sin(_elapsed * 6.0)
			var os := 1.0 + 0.06 * sin(_elapsed * 5.0)
			oring.scale = Vector3(os, 1.0, os)
			iring.scale = Vector3(1.06, 1.0, 1.06)
		else:
			bmat.albedo_color = Color(1.0, 0.92, 0.40, 0.0)
			slgt.light_energy = 1.65 + 0.15 * sin(_elapsed * 2.5)
			oring.scale = Vector3.ONE
			iring.scale = Vector3.ONE

	# Batas Kabut Aula: memudar halus hampir hilang total saat Calon Arang Stagger / Bertobat!
	if mantra_barrier_3d.has("fog_mats"):
		var target_d: float = 0.0 if (vuln or repented) else 1.0
		var cur_d: float = move_toward(float(mantra_barrier_3d.get("density", 1.0)), target_d, delta * 3.0)
		mantra_barrier_3d["density"] = cur_d
		var broot := mantra_barrier_3d["root"] as Node3D
		broot.visible = (cur_d > 0.005)
		var deep_t := Color("#34114E")
		var mist_t := Color("#9B4BE0")
		if phase == 2:
			deep_t = Color("#3D104C")
			mist_t = Color("#BC3CD6")
		elif phase == 3:
			deep_t = Color("#460E36")
			mist_t = Color("#DB346E")
		for fm in (mantra_barrier_3d["fog_mats"] as Array):
			var sm := fm as ShaderMaterial
			sm.set_shader_parameter("density", cur_d)
			var cur_deep: Color = sm.get_shader_parameter("deep_color")
			var cur_mist: Color = sm.get_shader_parameter("mist_color")
			sm.set_shader_parameter("deep_color", cur_deep.lerp(deep_t, minf(1.0, delta * 3.0)))
			sm.set_shader_parameter("mist_color", cur_mist.lerp(mist_t, minf(1.0, delta * 3.0)))

	if altar_dais_3d.has("rune_mat"):
		var rcol := Color(0.56, 1.0, 0.62, 0.78) if repented else (Color(1.0, 0.88, 0.34, 0.78) if vuln else (Color(1.0, 0.32, 0.56, 0.74) if phase == 3 else Color(0.84, 0.42, 1.0, 0.62)))
		(altar_dais_3d["rune_mat"] as StandardMaterial3D).albedo_color = rcol
	if altar_niche_3d.has("halo_mats"):
		var hcol := Color("#AEFF9E") if repented else (Color("#FFF080") if vuln else (Color("#FF78B4") if phase == 3 else Color("#D4C0FF")))
		for hm in (altar_niche_3d["halo_mats"] as Array):
			if hm is ShaderMaterial:
				(hm as ShaderMaterial).set_shader_parameter("lit_color", hcol)

	if world_env != null and world_env.environment != null:
		var target_fog := Color(0.24, 0.17, 0.34)
		var target_moon := Color(0.77, 0.81, 1.0)
		if repented:
			target_fog = Color(0.32, 0.34, 0.26)
			target_moon = Color(1.0, 0.94, 0.74)
		elif phase == 2:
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
			if not (ch is Node2D) or (ch is Area2D) or ch.is_in_group("enemy_projectiles"):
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
					"cast_orb": ed.get("cast_orb", null),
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
	for n in get_tree().get_nodes_in_group("enemy_projectiles"):
		if not (n is Area2D):
			continue
		var pch := n as Area2D
		pch.visible = false
		var iid := pch.get_instance_id()
		seen_proj[iid] = true
		if not projectile_map.has(iid):
			var p3: Node3D = builder.build_teluh_projectile_3d()
			world_3d.add_child(p3)
			projectile_map[iid] = {"node_2d": pch, "root_3d": p3}
			if pch.get_parent() == sim_2d:
				_boss_rapal_timer = 0.72
		var p3d := projectile_map[iid]["root_3d"] as Node3D
		p3d.position = Stage01ToonBuilder3D.map_to_3d(pch.global_position, 0.0)
		if pch.has_method("get_flight_dir"):
			var fdir: Vector2 = pch.call("get_flight_dir")
			if fdir.length_squared() > 0.001:
				p3d.rotation.y = atan2(fdir.x, fdir.y)
		var rmesh := p3d.get_node_or_null("RingMesh") as Node3D
		if rmesh != null:
			rmesh.rotation.y += 0.18
			rmesh.rotation.z += 0.12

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


func _on_potion_thrown_3d(from_pos: Vector2, to_pos: Vector2, _phase: int, is_success: bool) -> void:
	_beam_events_seen += 1
	_beam_active = true
	_beam_t = 0.0
	_beam_is_success = is_success
	_beam_from = Stage01ToonBuilder3D.map_to_3d(from_pos, 1.30)
	_beam_to = Stage01ToonBuilder3D.map_to_3d(to_pos, 1.45)
	if hero_fx != null:
		hero_fx.trigger_wira_inspect(0.55)
	if penawar_beam_3d.has("root"):
		var broot := penawar_beam_3d["root"] as Node3D
		broot.visible = true
		broot.position = _beam_from
		if penawar_beam_3d.has("bottle"):
			(penawar_beam_3d["bottle"] as Node3D).visible = true
		(penawar_beam_3d["orb_mat"] as StandardMaterial3D).albedo_color = Color(0.58, 1.0, 0.62, 0.96) if is_success else Color(1.0, 0.44, 0.36, 0.96)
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
	var bottle := penawar_beam_3d.get("bottle", null) as Node3D
	var halo := penawar_beam_3d["halo"] as MeshInstance3D
	var trail := penawar_beam_3d.get("trail", null) as MeshInstance3D
	var shock := penawar_beam_3d["shock"] as MeshInstance3D
	var shock_mat := penawar_beam_3d["shock_mat"] as StandardMaterial3D

	if _beam_t <= 0.44:
		var u := clampf(_beam_t / 0.44, 0.0, 1.0)
		var pos := _beam_from.lerp(_beam_to, u)
		pos.y += sin(u * PI) * 2.45
		broot.position = pos
		var flight_v := _beam_to - _beam_from
		if flight_v.length_squared() > 0.01:
			broot.rotation.y = atan2(flight_v.x, flight_v.z)
		if bottle != null:
			bottle.visible = true
			bottle.rotation.x += delta * 12.5
			var sc := 0.95 + 0.35 * sin(u * PI)
			bottle.scale = Vector3(sc, sc, sc)
		halo.rotation.y += delta * 12.0
		halo.rotation.x += delta * 6.0
		if trail != null:
			trail.visible = true
		shock.visible = false
	elif _beam_t <= 1.05:
		var v := clampf((_beam_t - 0.44) / 0.61, 0.0, 1.0)
		broot.position = _beam_to
		if bottle != null:
			bottle.visible = false
		halo.visible = false
		if trail != null:
			trail.visible = false
		shock.visible = true
		shock.rotation = Vector3.ZERO
		var s_sc := lerpf(0.85, 3.85, v)
		shock.scale = Vector3(s_sc, 1.0, s_sc)
		shock_mat.albedo_color = (
			Color(0.68, 1.0, 0.56, (1.0 - v) * 0.94) if _beam_is_success
			else Color(1.0, 0.42, 0.34, (1.0 - v) * 0.90)
		)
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
	nameplate_layer.visible = not modal_up and (sim_2d.game_hud.desk == null or sim_2d.game_hud.desk.setting("markers"))
	if modal_up:
		return
	var placed: Array[Rect2] = []
	var wira_active := (GameManager.active_character == GameManager.ActiveCharacter.TABIB)
	_place_nameplate(wira_np, wira_root.position + Vector3(0.0, 2.28, 0.0), "Tabib Wira", Color("#7CFF9E") if wira_active else Color("#75C8FF"), 1.0, 0.0, placed)
	_place_nameplate(bahula_np, (bahula_3d["root"] as Node3D).position + Vector3(0.0, 2.38, 0.0), "Mpu Bahula", Color("#75C8FF") if wira_active else Color("#7CFF9E"), 1.0, 0.0, placed)
	if ratna_3d.has("root"):
		_place_nameplate(ratna_np, (ratna_3d["root"] as Node3D).position + Vector3(0.0, 2.18, 0.0), "Ratna Manggali", Color("#FFE57A"), 1.0, 26.0, placed)

	# Calon Arang Boss nameplate + Bilah Amarah 2D
	if boss_3d.has("root"):
		var bpos := (boss_3d["root"] as Node3D).position
		var repented: bool = bool(boss_2d.get("is_repented")) if (boss_2d != null and "is_repented" in boss_2d) else false
		var hit_fl: float = float(boss_2d.get("hit_flash_timer")) if (boss_2d != null and "hit_flash_timer" in boss_2d) else 0.0
		var b_txt := "Calon Arang — BERTOBAT ✓" if repented else (
			"GOYAH %.0fs! [Tab] Wira → Lempar [E]" % ceilf(GameManager.boss_vulnerable_timer) if GameManager.boss_is_vulnerable
			else ("Calon Arang — Fase %d/3" % maxi(1, GameManager.boss_phase))
		)
		var b_col := Color("#9CFF9A") if repented else (Color("#FFE866") if GameManager.boss_is_vulnerable else Color("#FF79B8"))
		if not repented and not GameManager.boss_is_vulnerable:
			var res_ratio := clampf(float(GameManager.boss_resolve_hp) / float(maxi(1, GameManager.boss_resolve_max)), 0.0, 1.0)
			_place_hp_bar_2d(boss_resolve_bar_2d, bpos + Vector3(0.0, 3.05, 0.0), res_ratio, _boss_resolve_trail, hit_fl * 3.5, 1.0, 34.0, Color("#D654FF"))
		elif boss_resolve_bar_2d.has("bg"):
			(boss_resolve_bar_2d["bg"] as ColorRect).visible = false
		_place_nameplate(boss_np, bpos + Vector3(0.0, 3.45 if not GameManager.boss_is_vulnerable else 2.85, 0.0), b_txt, b_col, 1.0, 34.0, placed)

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

	var sanc_txt := "KABUT TERBUKA! Wira Maju ke Aula!" if GameManager.boss_is_vulnerable else "Prasasti Mantra Mpu Bharada"
	_place_nameplate(sanctuary_np, Stage01ToonBuilder3D.map_to_3d(sacred_sanctuary_2d.global_position, 1.95), sanc_txt, Color("#9EFF9A") if GameManager.boss_is_vulnerable else Color("#FFE66E"), 1.0, 24.0, placed)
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
	if sim_2d != null and "dialogue" in sim_2d and sim_2d.dialogue != null and sim_2d.dialogue.has_method("finish_lines"):
		sim_2d.dialogue.finish_lines()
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
		_save_shot(out_dir.path_join("00_dialog_ratna_manggali_stage4.png"))
		_dismiss_bharada_modal()
		active_preset = 2
		zoom_mult = 1.05
		player_tabib.global_position = Vector2(1060, 1385)
		player_bahula.global_position = Vector2(980, 1405)
		proxy_cam_2d._active_target = player_tabib
		proxy_cam_2d.global_position = Vector2(1045, 1315)
		set_meta(&"shot_phase", 1)
		set_meta(&"shot_t", 0.0)
	elif ph == 1 and t >= 0.28:
		# 1. Serambi Selatan: Ratna Manggali GLB + Batu Prasasti Mantra Titipan Mpu Bharada + Meja Alkimia!
		_save_shot(out_dir.path_join("01_serambi_ratna_prasasti_bharada.png"))
		# 2. Duel Langsung Mpu Bahula vs Calon Arang (tanpa 2 pilar! + Bilah Amarah 2D!)
		active_preset = 2
		zoom_mult = 1.05
		GameManager.active_character = GameManager.ActiveCharacter.BAHULA
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.BAHULA)
		boss_2d.global_position = Vector2(1100, 620)
		player_bahula.global_position = Vector2(1025, 640)
		player_bahula.facing_dir = Vector2.RIGHT
		proxy_cam_2d._active_target = player_bahula
		proxy_cam_2d.global_position = Vector2(1070, 610)
		player_bahula.set("_attack_cd_timer", 0.0)
		player_bahula.call("_perform_attack", 0)
		set_meta(&"shot_phase", 2)
		set_meta(&"shot_t", 0.0)
	elif ph == 2 and t >= 0.18:
		_save_shot(out_dir.path_join("02_duel_langsung_bahula_calon_arang.png"))
		# 3. Calon Arang Tersungkur (Stagger — Retak) + Kabut Pemisah Padam + Tabib Wira berlari masuk aula!
		active_preset = 1
		zoom_mult = 1.08
		sim_2d.call("simulate_break_pillars")
		GameManager.active_character = GameManager.ActiveCharacter.TABIB
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.TABIB)
		player_tabib.global_position = Vector2(1070, 860)
		proxy_cam_2d._active_target = player_tabib
		proxy_cam_2d.global_position = Vector2(1090, 740)
		set_meta(&"shot_phase", 3)
		set_meta(&"shot_t", 0.0)
	elif ph == 3 and t >= 0.25:
		_save_shot(out_dir.path_join("03_stagger_kabut_padam_wira_masuk.png"))
		# 4. Tabib Wira melempar Botol Penawar Suci 3D melengkung langsung ke Calon Arang!
		_on_potion_thrown_3d(player_tabib.global_position, boss_2d.global_position, 1, true)
		set_meta(&"shot_phase", 4)
		set_meta(&"shot_t", 0.0)
	elif ph == 4 and t >= 0.20:
		_save_shot(out_dir.path_join("04_lempar_botol_penawar_suci_3d.png"))
		print("STAGE4_3D_SHOTS_DONE | pillars=%d herbs=%d hazards_seen=%d throws=%d phase=%d" % [
			pillar_entries.size(), herb_entries.size(), _hazard_seen_count, _beam_events_seen, GameManager.boss_phase
		])
		get_tree().quit(0)


func _step_auto_boss(delta: float) -> void:
	var ph: int = int(get_meta(&"boss_phase_test", 0))
	var t: float = float(get_meta(&"boss_t", 0.0)) + delta
	set_meta(&"boss_t", t)

	if ph == 0 and t >= 0.12:
		_dismiss_bharada_modal()
		# QG-1: Wira berjalan + 0 Pilar Segel + Ratna Manggali GLB hadir di serambi!
		Input.action_press("move_right")
		set_meta(&"boss_phase_test", 1)
		set_meta(&"boss_t", 0.0)
	elif ph == 1 and t >= 0.24:
		var st_w: Dictionary = hero_fx.get_debug_state()
		set_meta(&"qg1_wira", String(st_w.get("wira_key", "")))
		Input.action_release("move_right")
		# QG-2: Mpu Bahula duel langsung menebas Calon Arang sampai Bilah Amarah == 0 -> STAGGER!
		GameManager.active_character = GameManager.ActiveCharacter.BAHULA
		EventBus.active_character_changed.emit(GameManager.ActiveCharacter.BAHULA)
		GameManager.bahula_hp = 100
		proxy_cam_2d._active_target = player_bahula
		boss_2d.global_position = Vector2(1100, 620)
		player_bahula.global_position = boss_2d.global_position + Vector2(-58.0, 0.0)
		player_bahula.facing_dir = Vector2.RIGHT
		player_bahula.set("combo_step", 0)
		player_bahula.set("_attack_cd_timer", 0.0)
		set_meta(&"qg2_start_resolve", GameManager.boss_resolve_hp)
		set_meta(&"boss_phase_test", 2)
		set_meta(&"boss_t", 0.0)
	elif ph == 2:
		if not GameManager.boss_is_vulnerable:
			player_bahula.global_position = boss_2d.global_position + Vector2(-58.0, 0.0)
			player_bahula.facing_dir = Vector2.RIGHT
			proxy_cam_2d.global_position = boss_2d.global_position
			if float(player_bahula.get("_attack_cd_timer")) <= 0.0:
				player_bahula.call("_perform_attack", 0)
		if GameManager.boss_is_vulnerable or t >= 8.5:
			var fog_b := sim_2d.get_node_or_null("FogBarrier") as StaticBody2D
			set_meta(&"qg2_staggered", GameManager.boss_is_vulnerable)
			set_meta(&"qg2_fog_open", fog_b != null and fog_b.collision_layer == 0)
			# QG-3: Tabib Wira racik Penawar Suci Fase 1, berlari masuk aula (y < 1120, dist <= 340), & interact [E] langsung ke Calon Arang!
			GameManager.add_herb("kayu_cendana", 2, false)
			GameManager.add_herb("jahe_merah", 2, false)
			var brew_res: Dictionary = GameManager.brew_potion_into_pouch(["kayu_cendana", "jahe_merah"])
			set_meta(&"qg3_brew_ok", bool(brew_res.get("ok", false)))
			GameManager.active_character = GameManager.ActiveCharacter.TABIB
			EventBus.active_character_changed.emit(GameManager.ActiveCharacter.TABIB)
			player_tabib.global_position = boss_2d.global_position + Vector2(0.0, 210.0)
			proxy_cam_2d._active_target = player_tabib
			proxy_cam_2d.global_position = boss_2d.global_position
			set_meta(&"qg3_can_interact", bool(boss_2d.call("can_interact", player_tabib)))
			boss_2d.call("interact", player_tabib)
			set_meta(&"boss_phase_test", 3)
			set_meta(&"boss_t", 0.0)
	elif ph == 3 and t >= 0.50:
		# Cek Safe Auto-Retreat Wira setelah lemparan Fase 1 + FogBarrier kembali aktif (layer 2)!
		var fog_b := sim_2d.get_node_or_null("FogBarrier") as StaticBody2D
		set_meta(&"qg3_phase_after", GameManager.boss_phase)
		set_meta(&"qg3_wira_retreat_y", player_tabib.global_position.y)
		set_meta(&"qg3_fog_reclosed", fog_b != null and fog_b.collision_layer == 2)
		set_meta(&"qg3_throws", _beam_events_seen)
		# QG-4: Uji kasus Timer Stagger habis saat Wira berada di dalam aula (y = 820) -> WAJIB Safe Auto-Retreat!
		_dismiss_bharada_modal()
		sim_2d.call("simulate_break_pillars")
		player_tabib.global_position = Vector2(1100, 820)
		GameManager.boss_vulnerable_timer = 0.05
		set_meta(&"boss_phase_test", 4)
		set_meta(&"boss_t", 0.0)
	elif ph == 4 and t >= 0.55:
		var fog_b := sim_2d.get_node_or_null("FogBarrier") as StaticBody2D
		set_meta(&"qg4_timeout_wira_y", player_tabib.global_position.y)
		set_meta(&"qg4_timeout_fog_closed", fog_b != null and fog_b.collision_layer == 2)
		set_meta(&"qg4_resolve_recovered", GameManager.boss_resolve_hp > 0)
		# QG-5: Tuntaskan Fase 2 & Fase 3 -> Calon Arang BERTOBAT (is_repented == true) & Stage 4 Menang!
		sim_2d.call("simulate_break_boss_phase")
		set_meta(&"boss_phase_test", 5)
		set_meta(&"boss_t", 0.0)
	elif ph == 5 and t >= 0.20:
		var p3_seen := (GameManager.boss_phase == 3)
		sim_2d.call("simulate_break_boss_phase")
		var repented_ok: bool = bool(boss_2d.get("is_repented")) if "is_repented" in boss_2d else false
		var qg1: bool = String(get_meta(&"qg1_wira", "")) == "jalan" and pillar_entries.is_empty() and ratna_2d != null
		var qg2: bool = bool(get_meta(&"qg2_staggered", false)) and bool(get_meta(&"qg2_fog_open", false))
		var qg3: bool = (
			bool(get_meta(&"qg3_brew_ok", false))
			and bool(get_meta(&"qg3_can_interact", false))
			and int(get_meta(&"qg3_phase_after", 0)) == 2
			and float(get_meta(&"qg3_wira_retreat_y", 0.0)) >= 1180.0
			and bool(get_meta(&"qg3_fog_reclosed", false))
			and int(get_meta(&"qg3_throws", 0)) >= 1
		)
		var qg4: bool = (
			float(get_meta(&"qg4_timeout_wira_y", 0.0)) >= 1180.0
			and bool(get_meta(&"qg4_timeout_fog_closed", false))
			and bool(get_meta(&"qg4_resolve_recovered", false))
		)
		var qg5: bool = p3_seen and repented_ok and GameManager.stage_ended and GameManager.boss_shields_remaining == 0
		var ca_clips: int = (boss_3d.get("anim_map", {}) as Dictionary).size()
		var ratna_clips: int = (ratna_3d.get("anim_map", {}) as Dictionary).size()
		var glb_ok: bool = (
			bool(boss_3d.get("is_glb", false))
			and bool(altar_niche_3d.get("is_glb", false))
			and _glb_wijaya_loaded
			and ca_clips == 4
			and ratna_clips == 2
		)
		var ok: bool = qg1 and qg2 and qg3 and qg4 and qg5 and glb_ok
		print("UJI_STAGE4_BOSS_%s | GLB(ok=%s ca=%d ratna=%d wk=%s durga=%s) | QG1(wira=%s pil=%d)=%s | QG2(stag=%s fogOpen=%s)=%s | QG3(int=%s p=%d y=%.0f fogCls=%s thr=%d)=%s | QG4(toY=%.0f fogCls=%s rec=%s)=%s | QG5(p3=%s rep=%s won=%s)=%s" % [
			"LOLOS" if ok else "GAGAL",
			str(glb_ok), ca_clips, ratna_clips, str(_glb_wijaya_loaded), str(bool(altar_niche_3d.get("is_glb", false))),
			String(get_meta(&"qg1_wira", "")), pillar_entries.size(), str(qg1),
			str(get_meta(&"qg2_staggered", false)), str(get_meta(&"qg2_fog_open", false)), str(qg2),
			str(get_meta(&"qg3_can_interact", false)), int(get_meta(&"qg3_phase_after", 0)), float(get_meta(&"qg3_wira_retreat_y", 0.0)), str(get_meta(&"qg3_fog_reclosed", false)), int(get_meta(&"qg3_throws", 0)), str(qg3),
			float(get_meta(&"qg4_timeout_wira_y", 0.0)), str(get_meta(&"qg4_timeout_fog_closed", false)), str(get_meta(&"qg4_resolve_recovered", false)), str(qg4),
			str(p3_seen), str(repented_ok), str(GameManager.stage_ended), str(qg5),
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
