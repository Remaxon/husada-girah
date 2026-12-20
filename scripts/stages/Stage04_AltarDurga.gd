extends Node2D
## Stage04_AltarDurga — Stage 4: Dalam Gua Altar Kuil Dewi Durga (Final Boss Calon Arang — Opsi B: Break & Purify).
## Alur Hasil /grill-me Terkunci:
## - Tanpa 2 Pilar Segel diam: Calon Arang aktif melayang, Shadow Blink, & menyerang di seluruh aula gua.
## - Mpu Bahula berduel langsung menebas Calon Arang untuk menguras Bilah Amarah (100 / 130 / 160).
## - Saat Bilah Amarah kosong -> Calon Arang tersungkur (Stagger 24 dtk) & Kabut Pemisah PADAM SEMENTARA!
## - Khusus Tabib Wira tekan [Tab], berlari masuk aula mendekati Calon Arang (<= 340 px), & tekan [E]
##   melempar botol Penawar Suci 3D langsung ke tubuh Calon Arang agar kutukan Kitab Lipyakara luruh & ia bertobat!
## - Ratna Manggali menjaga Serambi Selatan bersama Prasasti Mantra Titipan Mpu Bharada (Bharada muncul di Epilog).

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
		"resolve_hp": 180,
		"plague_rate": 0.38,
		"minion": "shadow",
		"hint": "Fase 1 — Kabut Amarah: Siapkan Penawar Suci [R] (Kayu Cendana + Jahe Merah atau Daun Bidara + Kencur). Lalu tekan [Tab] Mpu Bahula duel langsung menebas Calon Arang (Amarah 180) sampai goyah!",
	},
	{
		"phase": 2,
		"name": "Bisa Lipyakara",
		"symptoms": ["kutukan_kabut", "nyeri_kepala", "luka_ruam"],
		"resolve_hp": 230,
		"plague_rate": 0.44,
		"minion": "murid",
		"hint": "Fase 2 — Bisa Lipyakara: Serangan makin cepat & rapat! Racik Penawar [R] (Daun Bidara + Brotowali atau Wijaya Kusuma + Cengkeh), lalu kuras Amarah 230 & lempar dengan Tabib Wira!",
	},
	{
		"phase": 3,
		"name": "Murka Walu Nateng Girah",
		"symptoms": ["segel_durga", "racun_darah", "demam_panas"],
		"resolve_hp": 290,
		"plague_rate": 0.52,
		"minion": "roh",
		"hint": "Fase 3 — Murka Puncak! 7 bola teluh & 2 pengawal! Racik Penawar Suci [R] (Wijaya Kusuma + Melati atau Kayu Cendana + Sambiloto), tebas Amarah 290, lalu lempar Penawar Suci agar ia bertobat!",
	},
]

@onready var map_visuals: Node2D = $MapVisuals
@onready var player_tabib: CharacterBody2D = $Entities/PlayerTabib
@onready var player_bahula: CharacterBody2D = $Entities/PlayerBahula
@onready var proxy_camera: Camera2D = $ProxyCamera2D
@onready var quest_pointer: Node2D = $QuestPointer
@onready var boss_node: Node2D = $CalonArangBoss
@onready var pillars_container: Node2D = $Pillars
@onready var minions_container: Node2D = $Minions
@onready var herbs_container: Node2D = $Herbs
@onready var alchemy_station: Area2D = $AlchemyStation
@onready var sacred_sanctuary: Area2D = $SacredSanctuary
@onready var ratna_npc: Area2D = $RatnaManggali

@onready var fog_barrier: StaticBody2D = $FogBarrier
@onready var fog_warning_zone: Area2D = $FogBarrier/FogWarningZone

@onready var game_hud: CanvasLayer = $GameHUD
@onready var alchemy_ui: CanvasLayer = $AlchemyTableUI
@onready var lontar_ui: CanvasLayer = $LontarUsadaUI

var _current_phase_idx: int = 0
var _fog_warn_cooldown: float = 0.0
var _vuln_emit_accum: float = 0.0
var _fog_barrier_open: bool = false
var _brazier_flames: Array[ColorRect] = []
var _flame_time: float = 0.0
var _layout_cache: Dictionary = {}
var _repent_finish_timer: float = -1.0
var _repent_pending_status: String = "PERFECT"
var dialogue: CanvasLayer
var dialogue_state := {}


func get_layout_data() -> Dictionary:
	if not _layout_cache.is_empty():
		return _layout_cache

	# Poligon Lantai Utama Gua Vulkanik (Aula Altar Dewi Durga di Utara + Serambi Mulut Gua Selatan — menyambung rapat di y = 1120!)
	var cave_arena_poly := PackedVector2Array([
		Vector2(210, 1120), Vector2(160, 790), Vector2(215, 440), Vector2(430, 200),
		Vector2(820, 125), Vector2(1100, 110), Vector2(1380, 125), Vector2(1770, 200),
		Vector2(1985, 440), Vector2(2040, 790), Vector2(1990, 1120),
	])
	var sanctuary_poly := PackedVector2Array([
		Vector2(300, 1120), Vector2(1900, 1120), Vector2(1820, 1380),
		Vector2(1670, 1595), Vector2(530, 1595), Vector2(380, 1380),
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
		"pillar_conduits": {},
		"braziers": braziers,
		"boss_pos": Vector2(1100, 440),
		"durga_niche_pos": Vector2(1100, 278),
		"shrines": [Vector2(420, 410), Vector2(1780, 410)],
		"entrance_pos": Vector2(1100, 1605),
	}
	return _layout_cache


func _ready() -> void:
	GameManager.reset_for_stage(4, 20.0, 0.34, 0, 0)
	GameManager.set_safe_zone_bounds(FOG_BARRIER_Y, false)
	GameManager.register_players(player_tabib, player_bahula)

	_build_altar_details()

	proxy_camera.set_map_limits(MAP_WIDTH, MAP_HEIGHT)
	proxy_camera.setup_targets(player_tabib, player_bahula)

	if player_bahula.has_method("setup_companion"):
		player_bahula.setup_companion(player_tabib, FOG_BARRIER_Y, false)

	if boss_node != null:
		if boss_node.has_method("set_target_bahula"):
			boss_node.set_target_bahula(player_bahula)
		if boss_node.has_signal("boss_staggered"):
			boss_node.boss_staggered.connect(_on_boss_staggered)
		if boss_node.has_signal("purify_throw_requested"):
			boss_node.purify_throw_requested.connect(_on_wira_throw_penawar)

	if quest_pointer.has_method("setup"):
		quest_pointer.setup(player_tabib, player_bahula, null, null, null, sacred_sanctuary, boss_node)

	var landmark_rects: Array = [
		{"rect": Rect2(190, 140, 1820, 940), "color": Color(0.18, 0.12, 0.26, 0.92)},
		{"rect": Rect2(860, 280, 480, 300), "color": Color(0.32, 0.18, 0.42, 0.95)},
		{"rect": Rect2(760, 1140, 680, 440), "color": Color(0.22, 0.17, 0.30, 0.92)},
	]
	game_hud.setup_minimap({
		"minimap_title": "GUA DURGA (BOSS · U↑)",
		"minimap_legend": "★ Boss • Emas:Prasasti • Herbal",
		"map_size": Vector2(MAP_WIDTH, MAP_HEIGHT),
		"fog_barrier_y": FOG_BARRIER_Y,
		"safe_bg_color": Color("#2a2238"),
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
		"seals": null,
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

	alchemy_ui.open_lontar_requested.connect(func() -> void: lontar_ui.open_lontar(1, alchemy_ui.recipe_reference()))
	game_hud.lontar_button_pressed.connect(func() -> void: lontar_ui.toggle_lontar())
	game_hud.cauldron_button_pressed.connect(_on_cauldron_requested)
	game_hud.switch_button_pressed.connect(func() -> void: GameManager.request_switch_character())
	game_hud.pause_button_pressed.connect(_toggle_pause)
	game_hud.retry_stage_requested.connect(_on_retry_stage)
	if game_hud.has_signal("boss_sim_pillars_requested"):
		game_hud.boss_sim_pillars_requested.connect(simulate_break_pillars)
	if game_hud.has_signal("boss_sim_phase_requested"):
		game_hud.boss_sim_phase_requested.connect(simulate_break_boss_phase)

	_start_phase(GameManager.opening_boss_phase(), true)
	dialogue = preload("res://scripts/dialogue/DurgaDialogue.gd").new()
	dialogue.name = "DialogDurga"
	add_child(dialogue)
	if get_tree().current_scene == self:
		dialogue.begin()


func _process(delta: float) -> void:
	if _fog_warn_cooldown > 0.0:
		_fog_warn_cooldown = maxf(0.0, _fog_warn_cooldown - delta)

	_flame_time += delta
	for i in range(_brazier_flames.size()):
		var fl: ColorRect = _brazier_flames[i]
		if is_instance_valid(fl):
			var flicker: float = 0.70 + 0.30 * sin(_flame_time * 9.5 + float(i) * 1.6)
			fl.color = Color(1.0, 0.64 * flicker, 0.25, 0.94)

	if _repent_finish_timer > 0.0:
		_repent_finish_timer -= delta
		if _repent_finish_timer <= 0.0:
			_repent_finish_timer = -1.0
			if dialogue != null and dialogue.has_method("play_repentance"):
				dialogue.play_repentance(func() -> void:
					GameManager.record_boss_phase_broken(3, GameManager.boss_active_symptoms.size(), _repent_pending_status)
				)
			else:
				GameManager.record_boss_phase_broken(3, GameManager.boss_active_symptoms.size(), _repent_pending_status)
		return

	if GameManager.is_boss_stage and GameManager.boss_is_vulnerable and not GameManager.is_gameplay_blocked():
		GameManager.boss_vulnerable_timer = maxf(0.0, GameManager.boss_vulnerable_timer - delta)
		_vuln_emit_accum += delta
		if _vuln_emit_accum >= 0.1 or GameManager.boss_vulnerable_timer <= 0.0:
			_vuln_emit_accum = 0.0
			EventBus.boss_shield_state_changed.emit(true, GameManager.boss_vulnerable_timer, 0, 0)
			EventBus.boss_stagger_state_changed.emit(true, GameManager.boss_vulnerable_timer)
		if GameManager.boss_vulnerable_timer <= 0.0:
			_reseal_current_phase()


func _input(event: InputEvent) -> void:
	if GameManager.stage_ended or "dialogue" in GameManager.modal_sources:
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


func _set_fog_barrier_open(is_open: bool) -> void:
	_fog_barrier_open = is_open
	if fog_barrier != null:
		fog_barrier.collision_layer = 0 if is_open else 2


func _safe_retreat_wira_to_sanctuary(reason_msg: String) -> void:
	## Pengaman Anti-Terjebak: jika Tabib Wira berada di dalam aula gua (y < 1165) saat kabut kembali aktif,
	## mantra pelindung Ratna menarik halus Wira mundur ke batas aman Serambi (y = 1235) sebelum FogBarrier menutup!
	if player_tabib == null or not is_instance_valid(player_tabib):
		_set_fog_barrier_open(false)
		return
	if player_tabib.global_position.y < 1165.0:
		var safe_x: float = clampf(player_tabib.global_position.x, 760.0, 1440.0)
		var target_safe := Vector2(safe_x, 1235.0)
		var tw: Tween = create_tween()
		tw.tween_property(player_tabib, "global_position", target_safe, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func() -> void:
			if not GameManager.boss_is_vulnerable and not GameManager.stage_ended:
				_set_fog_barrier_open(false)
		)
		if reason_msg != "":
			EventBus.feedback_requested.emit("INFO", "MANTRA PELINDUNG SERAMBI", reason_msg)
	else:
		_set_fog_barrier_open(false)


func _clear_active_hazards_and_projectiles() -> void:
	for p in get_tree().get_nodes_in_group("enemy_projectiles"):
		if is_instance_valid(p):
			p.queue_free()
	for child in get_children():
		if child is Area2D and ("radius_px" in child or child.name.contains("Hazard")):
			child.queue_free()


func _start_phase(phase_num: int, reset_boss_pos: bool = false) -> void:
	_current_phase_idx = clampi(phase_num - 1, 0, BOSS_PHASES.size() - 1)
	var spec: Dictionary = BOSS_PHASES[_current_phase_idx]
	GameManager.plague_rate_per_sec = float(spec["plague_rate"])

	_clear_minions()
	_clear_active_hazards_and_projectiles()
	_spawn_phase_minion(String(spec["minion"]))

	if boss_node != null and boss_node.has_method("configure_phase"):
		boss_node.configure_phase(int(spec["phase"]), int(spec["resolve_hp"]), reset_boss_pos)

	GameManager.set_boss_phase_state(
		int(spec["phase"]),
		String(spec["name"]),
		spec["symptoms"],
		0,
		0
	)
	EventBus.feedback_requested.emit(
		"INFO",
		"CALON ARANG — FASE %d/3: %s" % [int(spec["phase"]), String(spec["name"]).to_upper()],
		String(spec["hint"])
	)


func _on_boss_staggered() -> void:
	if GameManager.stage_ended:
		return
	_vuln_emit_accum = 0.0
	_clear_active_hazards_and_projectiles()
	_set_fog_barrier_open(true)
	GameManager.set_boss_shield_vulnerable(true, GameManager.boss_vulnerable_duration, 0, 0)
	var has_potion: bool = not GameManager.ready_potions.is_empty()
	var msg: String = (
		"Kabut pemisah PADAM! Tekan [Tab] ke Tabib Wira, berlari masuk aula mendekati Calon Arang, lalu tekan [E] untuk melempar Penawar Suci!"
		if has_potion
		else "Kabut pemisah PADAM! Tekan [Tab] ke Tabib Wira, racik Penawar Suci [R], lalu berlari masuk aula & tekan [E] dekat Calon Arang!"
	)
	EventBus.feedback_requested.emit("PERFECT", "CALON ARANG GOYAH (20 DETIK)!", msg)


func _reseal_current_phase() -> void:
	if GameManager.stage_ended:
		return
	var spec: Dictionary = BOSS_PHASES[_current_phase_idx]
	var recover_resolve: int = maxi(65, int(ceilf(float(spec["resolve_hp"]) * 0.60)))
	GameManager.set_boss_shield_vulnerable(false, 0.0, 0, 0)
	if boss_node != null and boss_node.has_method("recover_from_stagger"):
		boss_node.recover_from_stagger(recover_resolve)
	_safe_retreat_wira_to_sanctuary("Waktu goyah habis! Mantra Ratna menarik Tabib Wira mundur ke Serambi sebelum kabut menyala kembali.")
	EventBus.feedback_requested.emit(
		"FAIL",
		"AMARAH CALON ARANG BANGKIT LAGI!",
		"Waktu 20 detik habis! Bilah Amarah pulih 60%% — tekan [Tab] Mpu Bahula untuk menebasnya sampai goyah kembali!"
	)


func _on_wira_throw_penawar(_actor: Node2D) -> void:
	attempt_throw_penawar_to_boss()


func attempt_launch_penawar_suci() -> void:
	attempt_throw_penawar_to_boss()


func attempt_throw_penawar_to_boss() -> void:
	if GameManager.stage_ended:
		return
	if not GameManager.boss_is_vulnerable:
		EventBus.feedback_requested.emit(
			"FAIL",
			"CALON ARANG BELUM GOYAH!",
			"Tebas langsung Calon Arang dengan Mpu Bahula [Tab] hingga Bilah Amarahnya kosong!"
		)
		return
	if GameManager.ready_potions.is_empty():
		EventBus.feedback_requested.emit(
			"INFO",
			"BELUM ADA PENAWAR SUCI",
			"Tekan [R] (Kuali Portabel) sekarang untuk meracik Penawar Suci sesuai gejala Fase %d, lalu tekan [E] untuk melempar!" % GameManager.boss_phase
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
	var throw_from: Vector2 = player_tabib.global_position if is_instance_valid(player_tabib) else sacred_sanctuary.global_position
	var throw_to: Vector2 = boss_node.global_position if is_instance_valid(boss_node) else Vector2(1100, 440)

	if status == "PERFECT" or status == "GOOD":
		var broken_phase: int = GameManager.boss_phase
		_spawn_penawar_bottle_2d(throw_from, throw_to, true)
		EventBus.boss_potion_thrown.emit(throw_from, throw_to, broken_phase, true)
		EventBus.boss_penawar_beam_launched.emit(throw_from, throw_to, broken_phase)

		if broken_phase < 3:
			if boss_node != null and boss_node.has_method("play_purify_hit_effect"):
				boss_node.play_purify_hit_effect(false)
			GameManager.record_boss_phase_broken(broken_phase, GameManager.boss_active_symptoms.size(), status)
			_safe_retreat_wira_to_sanctuary("Mantra pelindung Ratna menarik Tabib Wira aman ke Serambi menjelang Fase %d!" % (broken_phase + 1))
			EventBus.feedback_requested.emit(
				status,
				"KUTUKAN FASE %d LURUH! (%s)" % [broken_phase, title],
				"Penawar Suci mengenai Calon Arang dan mengikis 1/3 amarah Lipyakara! Bersiap menghadapi Fase %d." % (broken_phase + 1)
			)
			_start_phase(broken_phase + 1, false)
			if dialogue != null and dialogue.has_method("play_phase_transition"):
				dialogue.play_phase_transition(broken_phase + 1)
		else:
			_clear_minions()
			_clear_active_hazards_and_projectiles()
			_set_fog_barrier_open(true)
			GameManager.set_boss_shield_vulnerable(false, 0.0, 0, 0)
			if boss_node != null and boss_node.has_method("set_repented_state"):
				boss_node.set_repented_state()
			EventBus.boss_repented.emit()
			EventBus.feedback_requested.emit(
				"PERFECT",
				"CALON ARANG BERTOBAT — KUTUKAN LIPYAKARA SIRNA!",
				"Penawar Suci memadamkan murka Dewi Durga! Calon Arang bersimpuh sadar di hadapan Ratna Manggali — Desa Girah & Kahuripan terselamatkan!"
			)
			_repent_pending_status = status
			_repent_finish_timer = 1.05
	else:
		_spawn_penawar_bottle_2d(throw_from, throw_to, false)
		EventBus.boss_potion_thrown.emit(throw_from, throw_to, GameManager.boss_phase, false)
		var is_tox: bool = (status == "TOXIC")
		GameManager.add_plague(5.0)
		ScoreManager.record_brew_failure(is_tox)
		EventBus.feedback_requested.emit(
			status,
			"PENAWAR TIDAK COCOK — " + title,
			message + " Calon Arang masih goyah — cepat tekan [R] racik ramuan yang tepat lalu lempar ulang [E]!"
		)


func simulate_break_pillars() -> void:
	## Kompatibilitas tombol simulasi cepat: langsung membuat Calon Arang Stagger & membuka kabut!
	if GameManager.stage_ended:
		return
	if boss_node != null and boss_node.has_method("force_stagger"):
		boss_node.force_stagger()


func simulate_break_boss_phase() -> void:
	if GameManager.stage_ended:
		return
	simulate_break_pillars()
	var broken_phase: int = GameManager.boss_phase
	var from_p: Vector2 = player_tabib.global_position if is_instance_valid(player_tabib) else sacred_sanctuary.global_position
	var to_p: Vector2 = boss_node.global_position if is_instance_valid(boss_node) else Vector2(1100, 440)
	_spawn_penawar_bottle_2d(from_p, to_p, true)
	EventBus.boss_potion_thrown.emit(from_p, to_p, broken_phase, true)
	EventBus.boss_penawar_beam_launched.emit(from_p, to_p, broken_phase)
	if broken_phase < 3:
		if boss_node != null and boss_node.has_method("play_purify_hit_effect"):
			boss_node.play_purify_hit_effect(false)
		GameManager.record_boss_phase_broken(broken_phase, GameManager.boss_active_symptoms.size(), "PERFECT")
		_safe_retreat_wira_to_sanctuary("")
		_start_phase(broken_phase + 1, false)
	else:
		_clear_minions()
		_clear_active_hazards_and_projectiles()
		_set_fog_barrier_open(true)
		if boss_node != null and boss_node.has_method("set_repented_state"):
			boss_node.set_repented_state()
		EventBus.boss_repented.emit()
		GameManager.record_boss_phase_broken(3, GameManager.boss_active_symptoms.size(), "PERFECT")


func _spawn_phase_minion(kind: String) -> void:
	var enemy_node: Node2D = null
	if kind == "shadow":
		enemy_node = ShadowScene.instantiate()
		enemy_node.position = Vector2(760, 740)
		enemy_node.set("max_hp", 55)
		enemy_node.set("danger_zone_max_y", 1105.0)
	elif kind == "murid":
		enemy_node = MuridScene.instantiate()
		enemy_node.position = Vector2(1440, 740)
		enemy_node.set("enemy_name", "Murid Teluh Altar")
		enemy_node.set("max_hp", 65)
		enemy_node.set("twin_projectiles", true)
		enemy_node.set("danger_zone_max_y", 1105.0)
	else:
		enemy_node = RohScene.instantiate()
		enemy_node.position = Vector2(760, 720)
		enemy_node.set("max_hp", 80)
		enemy_node.set("danger_zone_max_y", 1105.0)
		# Fase 3: tambah 1 Bayangan Kabut pendamping di sayap kanan agar klimaks benar-benar menegangkan!
		var escort: Node2D = ShadowScene.instantiate()
		escort.position = Vector2(1440, 740)
		escort.set("max_hp", 55)
		escort.set("danger_zone_max_y", 1105.0)
		minions_container.add_child(escort)
		if escort.has_method("set_target_bahula"):
			escort.set_target_bahula(player_bahula)

	if enemy_node != null:
		minions_container.add_child(enemy_node)
		if enemy_node.has_method("set_target_bahula"):
			enemy_node.set_target_bahula(player_bahula)


func _clear_minions() -> void:
	for child in minions_container.get_children():
		child.queue_free()


func _spawn_penawar_bottle_2d(from_pos: Vector2, to_pos: Vector2, is_success: bool) -> void:
	var orb: Polygon2D = Polygon2D.new()
	orb.z_index = 22
	orb.color = Color(0.55, 1.0, 0.52, 0.98) if is_success else Color(0.95, 0.42, 0.35, 0.95)
	orb.polygon = PackedVector2Array([
		Vector2(0, -14), Vector2(10, -8), Vector2(12, 4), Vector2(6, 14),
		Vector2(-6, 14), Vector2(-12, 4), Vector2(-10, -8)
	])
	orb.global_position = from_pos
	add_child(orb)
	var tw: Tween = create_tween()
	tw.tween_property(orb, "global_position", to_pos, 0.40)
	tw.tween_property(orb, "scale", Vector2(2.4, 2.4), 0.14)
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
			"Tabib Wira meracik Penawar Suci di Kuali [R]. Tekan [Tab] kembali ke Tabib lalu tekan [R]!"
		)
		return
	game_hud.close_active_submodal()
	alchemy_ui.open_alchemy()
	if lontar_ui.visible:
		lontar_ui.close_lontar()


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
	if _fog_barrier_open or GameManager.boss_is_vulnerable:
		return
	if body == player_tabib and _fog_warn_cooldown <= 0.0:
		_fog_warn_cooldown = 3.5
		EventBus.feedback_requested.emit(
			"INFO",
			"KABUT AULA MASIH PEKAT!",
			"Kabut aura Calon Arang belum mereda! Tugaskan Mpu Bahula [Tab] untuk menebas amarah Calon Arang sampai goyah agar kabut padam!"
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
