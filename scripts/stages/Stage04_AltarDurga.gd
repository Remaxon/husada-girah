extends Node2D
## Stage04_AltarDurga — Stage 4: Altar Kuil Durga (Final Boss Fight Calon Arang — 3 Fase Perisai Teluh).
## Mengimplementasikan mekanik Boss Fight GDD Bagian 4.4 & 4.5:
## - Wabah Meter mulai 20%, laju dasar +0.375%/detik (naik menjadi +0.45%/detik di Fase 3; diperlambat 50%).
## - Calon Arang dilindungi Perisai Teluh kebal fisik; Mpu Bahula menghancurkan 2 Pilar Segel
##   untuk membuka celah perisai selama 25 detik (Vulnerable Window).
## - Tabib Wira meracik Penawar Suci sesuai gejala kutukan aktif tiap fase di Posko Mantra Suci
##   Selatan, lalu melontarkannya via Lingkaran Penyalur [E] untuk menghancurkan Perisai per fase.

const MAP_WIDTH: int = 2200
const MAP_HEIGHT: int = 1650
const FOG_BARRIER_Y: float = 1120.0

const ShadowScene = preload("res://scenes/entities/EnemyShadow.tscn")
const MuridScene = preload("res://scenes/entities/EnemyMuridTeluh.tscn")
const RohScene = preload("res://scenes/entities/EnemyRohLipyakara.tscn")

const BOSS_PHASES: Array = [
	{
		"phase": 1,
		"name": "Kabut Amarah",
		"symptoms": ["segel_durga", "batuk_kabut"],
		"pillar_hp": 40,
		"plague_rate": 0.375,
		"minion": "shadow",
		"hint": "Fase 1 — Kabut Amarah: Hancurkan 2 Pilar Segel (HP 40) dengan Mpu Bahula, lalu racik Penawar Suci bertag [Penenang Jiwa, Penawar Suci, Pelega Napas] (mis. Kayu Cendana + Jahe Merah atau Daun Bidara + Kencur).",
	},
	{
		"phase": 2,
		"name": "Bisa Lipyakara",
		"symptoms": ["kutukan_kabut", "nyeri_kepala", "luka_ruam"],
		"pillar_hp": 55,
		"plague_rate": 0.375,
		"minion": "murid",
		"hint": "Fase 2 — Bisa Lipyakara: Waspadai lingkaran kabut beracun (1.5 dtk)! Hancurkan 2 Pilar Segel (HP 55) & racik tag [Detoks, suci_teluh, anti_nyeri, antiseptik] (mis. Daun Bidara + Brotowali atau Wijaya Kusuma + Cengkeh).",
	},
	{
		"phase": 3,
		"name": "Murka Walu Nateng Girah",
		"symptoms": ["segel_durga", "racun_darah", "demam_panas"],
		"pillar_hp": 70,
		"plague_rate": 0.45,
		"minion": "roh",
		"hint": "Fase 3 — Murka Walu Nateng Girah: Wabah makin cepat! Hancurkan 2 Pilar Segel (HP 70) & racik tag [penenang, suci_teluh, detoks, anti_demam] (mis. Wijaya Kusuma + Bunga Melati atau Kayu Cendana + Sambiloto).",
	},
]

@onready var map_visuals: Node2D = $MapVisuals
@onready var player_tabib: CharacterBody2D = $Entities/PlayerTabib
@onready var player_bahula: CharacterBody2D = $Entities/PlayerBahula
@onready var proxy_camera: Camera2D = $ProxyCamera2D
@onready var quest_pointer: Node2D = $QuestPointer
@onready var boss_node: Node2D = $CalonArangBoss
@onready var pillars_container: Node2D = $Pillars
@onready var pilar_barat: Node2D = $Pillars/PilarBarat
@onready var pilar_timur: Node2D = $Pillars/PilarTimur
@onready var minions_container: Node2D = $Minions
@onready var herbs_container: Node2D = $Herbs
@onready var alchemy_station: Area2D = $AlchemyStation
@onready var sacred_sanctuary: Area2D = $SacredSanctuary

@onready var fog_barrier: StaticBody2D = $FogBarrier
@onready var fog_warning_zone: Area2D = $FogBarrier/FogWarningZone

@onready var game_hud: CanvasLayer = $GameHUD
@onready var alchemy_ui: CanvasLayer = $AlchemyTableUI
@onready var lontar_ui: CanvasLayer = $LontarUsadaUI

var _current_phase_idx: int = 0
var _fog_warn_cooldown: float = 0.0
var _vuln_emit_accum: float = 0.0
var _brazier_flames: Array[ColorRect] = []
var _flame_time: float = 0.0
var _layout_cache: Dictionary = {}


func get_layout_data() -> Dictionary:
	if not _layout_cache.is_empty():
		return _layout_cache

	# Poligon Lantai Utama Gua Vulkanik (Aula Altar Dewi Durga di Utara + Serambi Mulut Gua Selatan)
	var cave_arena_poly := PackedVector2Array([
		Vector2(210, 1095), Vector2(160, 790), Vector2(215, 440), Vector2(430, 200),
		Vector2(820, 125), Vector2(1100, 110), Vector2(1380, 125), Vector2(1770, 200),
		Vector2(1985, 440), Vector2(2040, 790), Vector2(1990, 1095),
	])
	var sanctuary_poly := PackedVector2Array([
		Vector2(470, 1120), Vector2(1730, 1120), Vector2(1790, 1380),
		Vector2(1650, 1595), Vector2(550, 1595), Vector2(410, 1380),
	])

	# Dinding Tebing Basalt Gua melingkar 360° (bukaan Lorong Masuk Selatan di x=960..1240, y=1620)
	var cliff_west := PackedVector2Array([
		Vector2(920, 1615), Vector2(520, 1595), Vector2(360, 1380), Vector2(290, 1140),
		Vector2(135, 860), Vector2(145, 510), Vector2(320, 225), Vector2(680, 115), Vector2(1010, 96),
	])
	var cliff_east := PackedVector2Array([
		Vector2(1280, 1615), Vector2(1680, 1595), Vector2(1840, 1380), Vector2(1910, 1140),
		Vector2(2065, 860), Vector2(2055, 510), Vector2(1880, 225), Vector2(1520, 115), Vector2(1190, 96),
	])

	# 2 Saluran Energi Segel dari Pilar Barat & Timur mengalir ke Singgasana Calon Arang (1100, 430)
	var pillar_conduits := {
		1: PackedVector2Array([Vector2(700, 560), Vector2(860, 510), Vector2(1010, 455), Vector2(1100, 430)]),
		2: PackedVector2Array([Vector2(1500, 560), Vector2(1340, 510), Vector2(1190, 455), Vector2(1100, 430)]),
	}

	var braziers: Array[Vector2] = [
		Vector2(890, 320), Vector2(1310, 320),
		Vector2(890, 560), Vector2(1310, 560),
		Vector2(560, 860), Vector2(1640, 860),
		Vector2(860, 1185), Vector2(1340, 1185),
	]

	_layout_cache = {
		"cave_arena_poly": cave_arena_poly,
		"sanctuary_poly": sanctuary_poly,
		"cliff_polylines": [cliff_west, cliff_east],
		"pillar_conduits": pillar_conduits,
		"braziers": braziers,
		"boss_pos": Vector2(1100, 430),
		"durga_niche_pos": Vector2(1100, 278),
		"shrines": [Vector2(420, 410), Vector2(1780, 410)],
		"entrance_pos": Vector2(1100, 1605),
	}
	return _layout_cache


func _ready() -> void:
	GameManager.reset_for_stage(4, 20.0, 0.375, 0, 0)
	GameManager.set_safe_zone_bounds(FOG_BARRIER_Y, false)
	GameManager.register_players(player_tabib, player_bahula)

	_build_altar_details()

	proxy_camera.set_map_limits(MAP_WIDTH, MAP_HEIGHT)
	proxy_camera.setup_targets(player_tabib, player_bahula)

	if player_bahula.has_method("setup_companion"):
		player_bahula.setup_companion(player_tabib, FOG_BARRIER_Y, false)

	if boss_node != null and boss_node.has_method("set_target_bahula"):
		boss_node.set_target_bahula(player_bahula)

	pilar_barat.pillar_destroyed.connect(_on_pillar_destroyed)
	pilar_timur.pillar_destroyed.connect(_on_pillar_destroyed)
	sacred_sanctuary.launch_penawar_requested.connect(attempt_launch_penawar_suci)

	if quest_pointer.has_method("setup"):
		quest_pointer.setup(player_tabib, player_bahula, null, null, pillars_container, sacred_sanctuary)

	var landmark_rects: Array = [
		{"rect": Rect2(190, 140, 1820, 940), "color": Color(0.18, 0.12, 0.26, 0.92)},
		{"rect": Rect2(860, 280, 480, 300), "color": Color(0.32, 0.18, 0.42, 0.95)},
		{"rect": Rect2(760, 1140, 680, 440), "color": Color(0.24, 0.34, 0.24, 0.92)},
	]
	game_hud.setup_minimap({
		"minimap_title": "GUA DURGA (BOSS · U↑)",
		"minimap_legend": "★ Pilar/Boss • Emas:Mantra • Herbal",
		"map_size": Vector2(MAP_WIDTH, MAP_HEIGHT),
		"fog_barrier_y": FOG_BARRIER_Y,
		"safe_bg_color": Color("#3c4637"),
		"danger_bg_color": Color("#191024"),
		"river_rect": Rect2(0, 0, 0, 0),
		"fence_polylines": get_layout_data()["cliff_polylines"],
		"landmark_rects": landmark_rects,
		"house_rects": [],
		"water_rects": [],
		"bridge_rects": [],
		"road_rects": [Rect2(1040, 180, 120, 1340)],
		"bamboo_rects": [],
		"tabib": player_tabib,
		"bahula": player_bahula,
		"patients": null,
		"herbs": herbs_container,
		"enemies": minions_container,
		"seals": pillars_container,
		"boss": boss_node,
		"sanctuary": sacred_sanctuary,
		"north_gate": null,
		"alchemy_station": alchemy_station,
		"camera": proxy_camera,
	})

	fog_warning_zone.body_entered.connect(_on_fog_warning_entered)
	EventBus.alchemy_table_requested.connect(_on_cauldron_requested)
	EventBus.stage_won.connect(_on_stage_ended)
	EventBus.stage_lost.connect(_on_stage_ended)

	alchemy_ui.open_lontar_requested.connect(func() -> void: lontar_ui.open_lontar(1))
	game_hud.lontar_button_pressed.connect(func() -> void: lontar_ui.toggle_lontar())
	game_hud.cauldron_button_pressed.connect(_on_cauldron_requested)
	game_hud.switch_button_pressed.connect(func() -> void: GameManager.request_switch_character())
	game_hud.pause_button_pressed.connect(_toggle_pause)
	game_hud.retry_stage_requested.connect(_on_retry_stage)
	if game_hud.has_signal("boss_sim_pillars_requested"):
		game_hud.boss_sim_pillars_requested.connect(simulate_break_pillars)
	if game_hud.has_signal("boss_sim_phase_requested"):
		game_hud.boss_sim_phase_requested.connect(simulate_break_boss_phase)

	_start_phase(1)
	call_deferred("_open_intro_bharada_briefing")


func _open_intro_bharada_briefing() -> void:
	if game_hud != null and game_hud.has_method("open_bharada_dialog"):
		game_hud.open_bharada_dialog()


func _process(delta: float) -> void:
	if _fog_warn_cooldown > 0.0:
		_fog_warn_cooldown = maxf(0.0, _fog_warn_cooldown - delta)

	_flame_time += delta
	for i in range(_brazier_flames.size()):
		var fl: ColorRect = _brazier_flames[i]
		if is_instance_valid(fl):
			var flicker: float = 0.70 + 0.30 * sin(_flame_time * 9.5 + float(i) * 1.6)
			fl.color = Color(1.0, 0.64 * flicker, 0.25, 0.94)

	if GameManager.is_boss_stage and GameManager.boss_is_vulnerable and not GameManager.is_gameplay_blocked():
		GameManager.boss_vulnerable_timer = maxf(0.0, GameManager.boss_vulnerable_timer - delta)
		_vuln_emit_accum += delta
		if _vuln_emit_accum >= 0.1 or GameManager.boss_vulnerable_timer <= 0.0:
			_vuln_emit_accum = 0.0
			EventBus.boss_shield_state_changed.emit(true, GameManager.boss_vulnerable_timer, 0, 2)
		if GameManager.boss_vulnerable_timer <= 0.0:
			_reseal_current_phase()


func _input(event: InputEvent) -> void:
	if GameManager.stage_ended:
		return

	if event.is_action_pressed("open_lontar"):
		lontar_ui.toggle_lontar()
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("open_cauldron"):
		_on_cauldron_requested()
		get_viewport().set_input_as_handled()
		return

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_I and game_hud.has_method("open_inventory_modal"):
			game_hud.open_inventory_modal()
			get_viewport().set_input_as_handled()
			return

	if event.is_action_pressed("pause"):
		if lontar_ui.visible:
			lontar_ui.close_lontar()
		elif alchemy_ui.visible:
			alchemy_ui.close_alchemy()
		elif game_hud.is_submodal_open():
			game_hud.close_active_submodal()
		else:
			_toggle_pause()
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("switch_character"):
		if not GameManager.is_gameplay_blocked():
			GameManager.request_switch_character()
		get_viewport().set_input_as_handled()
		return


func _start_phase(phase_num: int) -> void:
	_current_phase_idx = clampi(phase_num - 1, 0, BOSS_PHASES.size() - 1)
	var spec: Dictionary = BOSS_PHASES[_current_phase_idx]
	GameManager.plague_rate_per_sec = float(spec["plague_rate"])

	_clear_minions()
	pilar_barat.reset_pillar(int(spec["pillar_hp"]))
	pilar_timur.reset_pillar(int(spec["pillar_hp"]))
	_spawn_phase_minion(String(spec["minion"]))

	if boss_node != null and boss_node.has_method("set_phase_visual"):
		boss_node.set_phase_visual(int(spec["phase"]), false)

	GameManager.set_boss_phase_state(
		int(spec["phase"]),
		String(spec["name"]),
		spec["symptoms"],
		2,
		2
	)
	EventBus.feedback_requested.emit(
		"INFO",
		"CALON ARANG — FASE %d/3: %s" % [int(spec["phase"]), String(spec["name"]).to_upper()],
		String(spec["hint"])
	)


func _reseal_current_phase() -> void:
	if GameManager.stage_ended:
		return
	var spec: Dictionary = BOSS_PHASES[_current_phase_idx]
	var half_hp: int = maxi(25, int(ceilf(float(spec["pillar_hp"]) * 0.5)))
	pilar_barat.reset_pillar(half_hp)
	pilar_timur.reset_pillar(half_hp)
	if boss_node != null and boss_node.has_method("set_vulnerable_state"):
		boss_node.set_vulnerable_state(false)
	GameManager.set_boss_shield_vulnerable(false, 0.0, 2, 2)
	EventBus.feedback_requested.emit(
		"FAIL",
		"PERISAI TELUH PULIH KEMBALI!",
		"Waktu 25 detik habis! Kedua Pilar Segel bangkit lagi — tugaskan Mpu Bahula [Tab] untuk menghancurkannya kembali."
	)


func _on_pillar_destroyed(_pillar_id: int) -> void:
	if GameManager.stage_ended:
		return
	var alive: int = (0 if pilar_barat.is_destroyed else 1) + (0 if pilar_timur.is_destroyed else 1)
	if alive > 0:
		GameManager.set_boss_shield_vulnerable(false, 0.0, alive, 2)
		EventBus.feedback_requested.emit(
			"GOOD",
			"PILAR SEGEL RUNTUH (+150 Skor)",
			"Tersisa %d Pilar Segel lagi untuk membuka celah Perisai Teluh Calon Arang!" % alive
		)
	else:
		_open_vulnerable_window()


func _open_vulnerable_window() -> void:
	_vuln_emit_accum = 0.0
	if boss_node != null and boss_node.has_method("set_vulnerable_state"):
		boss_node.set_vulnerable_state(true)
	GameManager.set_boss_shield_vulnerable(true, GameManager.boss_vulnerable_duration, 0, 2)
	EventBus.feedback_requested.emit(
		"PERFECT",
		"PERISAI TELUH RETAK (CELAH 25 DETIK)!",
		"Kedua Pilar hancur! Tekan [Tab] ke Tabib Wira, racik Penawar Suci [R], lalu tekan [E] di Lingkaran Posko!"
	)


func attempt_launch_penawar_suci() -> void:
	if GameManager.stage_ended:
		return
	if not GameManager.boss_is_vulnerable:
		EventBus.feedback_requested.emit(
			"FAIL",
			"PERISAI TELUH MASIH KOKOH!",
			"KEBAL! Tugaskan Mpu Bahula [Tab] untuk menghancurkan 2 Pilar Segel di kiri & kanan altar terlebih dahulu!"
		)
		return
	if GameManager.ready_potions.is_empty():
		EventBus.feedback_requested.emit(
			"INFO",
			"BELUM ADA PENAWAR SUCI",
			"Tekan [R] (Kuali Portabel) atau [E] di Meja Alkimia Posko untuk meracik Penawar Suci sesuai gejala Fase %d!" % GameManager.boss_phase
		)
		return

	var potion: Dictionary = GameManager.consume_selected_potion()
	if potion.is_empty():
		return
	var herb_ids: Array = potion.get("herb_ids", [])
	var eval_res: Dictionary = AlchemyDatabase.evaluate_potion(herb_ids, GameManager.boss_active_symptoms)
	var status: String = String(eval_res.get("status", "FAIL"))
	var title: String = String(eval_res.get("title", ""))
	var message: String = String(eval_res.get("message", ""))

	if status == "PERFECT" or status == "GOOD":
		var broken_phase: int = GameManager.boss_phase
		_spawn_penawar_beam(sacred_sanctuary.global_position, boss_node.global_position)
		EventBus.boss_penawar_beam_launched.emit(sacred_sanctuary.global_position, boss_node.global_position, broken_phase)
		if boss_node != null and boss_node.has_method("play_shield_shatter_effect"):
			boss_node.play_shield_shatter_effect()
		GameManager.record_boss_phase_broken(broken_phase, GameManager.boss_active_symptoms.size(), status)
		if broken_phase < 3:
			EventBus.feedback_requested.emit(
				status,
				"PERISAI FASE %d HANCUR! (%s)" % [broken_phase, title],
				"Sinar emas Penawar Suci meremukkan 1/3 kekuatan Calon Arang! Bersiap menghadapi Fase %d." % (broken_phase + 1)
			)
			_start_phase(broken_phase + 1)
		else:
			EventBus.feedback_requested.emit(
				"PERFECT",
				"CALON ARANG DITAKLUKKAN!",
				"Seluruh 3 Fase Perisai Teluh hancur! Kutukan Kitab Lipyakara sirna dari Desa Girah!"
			)
	else:
		var is_tox: bool = (status == "TOXIC")
		GameManager.add_plague(5.0)
		ScoreManager.record_brew_failure(is_tox)
		EventBus.feedback_requested.emit(
			status,
			"PENAWAR TIDAK MEMPAN — " + title,
			message + " Cek rujukan gejala Boss di Lontar [L] atau Kuali [R]!"
		)


func simulate_break_pillars() -> void:
	if GameManager.stage_ended:
		return
	if not pilar_barat.is_destroyed:
		pilar_barat.force_destroy()
	if not pilar_timur.is_destroyed:
		pilar_timur.force_destroy()


func simulate_break_boss_phase() -> void:
	if GameManager.stage_ended:
		return
	simulate_break_pillars()
	var broken_phase: int = GameManager.boss_phase
	_spawn_penawar_beam(sacred_sanctuary.global_position, boss_node.global_position)
	EventBus.boss_penawar_beam_launched.emit(sacred_sanctuary.global_position, boss_node.global_position, broken_phase)
	if boss_node != null and boss_node.has_method("play_shield_shatter_effect"):
		boss_node.play_shield_shatter_effect()
	GameManager.record_boss_phase_broken(broken_phase, GameManager.boss_active_symptoms.size(), "PERFECT")
	if broken_phase < 3:
		_start_phase(broken_phase + 1)


func _spawn_phase_minion(kind: String) -> void:
	var enemy_node: Node2D = null
	if kind == "shadow":
		enemy_node = ShadowScene.instantiate()
		enemy_node.position = Vector2(1100, 740)
		enemy_node.set("danger_zone_max_y", 1105.0)
	elif kind == "murid":
		enemy_node = MuridScene.instantiate()
		enemy_node.position = Vector2(1100, 720)
		enemy_node.set("enemy_name", "Murid Teluh Altar")
		enemy_node.set("max_hp", 45)
		enemy_node.set("danger_zone_max_y", 1105.0)
	else:
		enemy_node = RohScene.instantiate()
		enemy_node.position = Vector2(1100, 720)
		enemy_node.set("danger_zone_max_y", 1105.0)

	if enemy_node != null:
		minions_container.add_child(enemy_node)
		if enemy_node.has_method("set_target_bahula"):
			enemy_node.set_target_bahula(player_bahula)


func _clear_minions() -> void:
	for child in minions_container.get_children():
		child.queue_free()


func _spawn_penawar_beam(from_pos: Vector2, to_pos: Vector2) -> void:
	var orb: Polygon2D = Polygon2D.new()
	orb.z_index = 22
	orb.color = Color(1.0, 0.92, 0.28, 0.98)
	orb.polygon = PackedVector2Array([
		Vector2(0, -18), Vector2(14, -10), Vector2(18, 0), Vector2(14, 10),
		Vector2(0, 18), Vector2(-14, 10), Vector2(-18, 0), Vector2(-14, -10)
	])
	orb.global_position = from_pos
	add_child(orb)
	var tw: Tween = create_tween()
	tw.tween_property(orb, "global_position", to_pos, 0.38)
	tw.tween_property(orb, "scale", Vector2(2.6, 2.6), 0.14)
	tw.tween_property(orb, "modulate:a", 0.0, 0.16)
	tw.chain().tween_callback(orb.queue_free)


func _on_cauldron_requested() -> void:
	if GameManager.stage_ended or game_hud.is_pause_overlay_visible():
		return
	if alchemy_ui.visible:
		alchemy_ui.close_alchemy()
		return
	if GameManager.active_character != GameManager.ActiveCharacter.TABIB:
		EventBus.feedback_requested.emit(
			"INFO",
			"MEJA ALKIMIA & KUALI TABIB",
			"Tabib Wira meracik Penawar Suci di Posko Selatan. Tekan [Tab] kembali ke Tabib lalu tekan [R]!"
		)
		return
	if lontar_ui.visible:
		lontar_ui.close_lontar()
	game_hud.close_active_submodal()
	alchemy_ui.open_alchemy()


func _toggle_pause() -> void:
	if GameManager.stage_ended:
		return
	var next_paused: bool = not game_hud.is_pause_overlay_visible()
	game_hud.set_pause_overlay_visible(next_paused)
	GameManager.set_plague_paused("pause_menu", next_paused)
	GameManager.set_modal_open("pause_menu", next_paused)
	EventBus.pause_toggled.emit(next_paused)


func _on_retry_stage() -> void:
	GameManager.prepare_retry_stage()
	get_tree().reload_current_scene()


func _on_stage_ended(_summary: Dictionary) -> void:
	if lontar_ui.visible:
		lontar_ui.close_lontar()
	if alchemy_ui.visible:
		alchemy_ui.close_alchemy()
	game_hud.close_active_submodal()
	game_hud.set_pause_overlay_visible(false)


func _on_fog_warning_entered(body: Node2D) -> void:
	if body == player_tabib and _fog_warn_cooldown <= 0.0:
		_fog_warn_cooldown = 3.5
		EventBus.feedback_requested.emit(
			"FAIL",
			"BATAS LINGKARAN MANTRA SUCI!",
			"Altar Kuil Durga terlalu berbahaya bagi Tabib Wira! Tugas Mpu Bahula [Tab] untuk menghancurkan Pilar Segel & memetik Wijaya Kusuma."
		)


func _build_altar_details() -> void:
	if map_visuals == null:
		return
	var decor: Node2D = Node2D.new()
	decor.name = "AltarPixelDecor"
	decor.z_index = 1
	map_visuals.add_child(decor)

	for gx in range(220, 1960, 130):
		for gy in range(160, 1040, 115):
			var tile: ColorRect = ColorRect.new()
			tile.position = Vector2(float(gx), float(gy))
			tile.size = Vector2(96, 64)
			var checker: bool = ((gx / 130) + (gy / 115)) % 2 == 0
			tile.color = Color(0.20, 0.14, 0.28, 0.55) if checker else Color(0.15, 0.11, 0.22, 0.45)
			decor.add_child(tile)

	var braziers: Array[Vector2] = [
		Vector2(890, 320), Vector2(1310, 320),
		Vector2(890, 560), Vector2(1310, 560),
		Vector2(880, 1185), Vector2(1320, 1185),
	]
	for bp in braziers:
		var stand: ColorRect = ColorRect.new()
		stand.position = bp - Vector2(13, 13)
		stand.size = Vector2(26, 26)
		stand.color = Color(0.28, 0.20, 0.22, 1.0)
		decor.add_child(stand)

		var flame: ColorRect = ColorRect.new()
		flame.position = bp - Vector2(8, 9)
		flame.size = Vector2(16, 16)
		flame.color = Color(1.0, 0.65, 0.24, 0.94)
		decor.add_child(flame)
		_brazier_flames.append(flame)
