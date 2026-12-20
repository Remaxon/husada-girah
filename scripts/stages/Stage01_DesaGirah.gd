extends Node2D
## Stage01_DesaGirah — Peta Stage 1 Organik (3200x4220):
## Desa Pinggiran Girah berpagar kayu (Zona Aman dengan jalur melingkar dari arah Jam 8 & Gerbang Desa berobor)
## + Hutan Girah berjalur melingkar (Reruntuhan Batu, Rumpun Bambu, Sungai Berkelok & 2 Jembatan, Sarang Babi Hutan).
## Selama wabah aktif, Tabib Wira tertahan di Gerbang Desa; setelah 4/4 pasien sembuh, Gerbang Desa & Gerbang Utara terbuka.

const MAP_WIDTH: int = 3200
const MAP_HEIGHT: int = 4220
const FOREST_BARRIER_Y: float = 2610.0
const VILLAGE_GATE_POS: Vector2 = Vector2(1600.0, 2610.0)
const STAGE1_PLAGUE_RATE: float = 0.08125
const ENTITY_ART = preload("res://scripts/stages/Stage01_EntitasVisual.gd")

@export var use_environment_art: bool = true

@onready var player_tabib: CharacterBody2D = $Entities/PlayerTabib
@onready var player_bahula: CharacterBody2D = $Entities/PlayerBahula
@onready var proxy_camera: Camera2D = $ProxyCamera2D
@onready var quest_pointer: Node2D = $QuestPointer
@onready var patients_container: Node2D = $Patients
@onready var herbs_container: Node2D = $Herbs
@onready var enemies_container: Node2D = $Enemies
@onready var north_gate: Area2D = $NorthGate

@onready var fog_barrier: StaticBody2D = $FogBarrier
@onready var fog_warning_zone: Area2D = $FogBarrier/FogWarningZone

@onready var game_hud: CanvasLayer = $GameHUD
@onready var alchemy_ui: CanvasLayer = $AlchemyTableUI
@onready var lontar_ui: CanvasLayer = $LontarUsadaUI

var dialogue_state := {}
var dialogue: CanvasLayer
var tutorial_manager: Node
var _barrier_warn_cooldown: float = 0.0
var _environment: Node = null


func _enter_tree() -> void:
	if use_environment_art:
		$Entities/PlayerTabib/Shadow.position.y = 0
		$Entities/PlayerBahula/Shadow.position.y = 0
		for actor in [$Entities/PlayerTabib, $Entities/PlayerBahula]:
			var sprite: AnimatedSprite2D = actor.get_node("CharacterSprite")
			sprite.scale = Vector2.ONE * 0.76
			sprite.position.y = (64.0 - 94.0) * sprite.scale.y
		$ProxyCamera2D.zoom = Vector2.ONE * 1.15
		$ProxyCamera2D.sprint_lead = 76.0


func _ready() -> void:
	var patient_count: int = patients_container.get_child_count()
	GameManager.reset_for_stage(1, 10.0, STAGE1_PLAGUE_RATE, patient_count)
	GameManager.register_players(player_tabib, player_bahula)

	_environment = $Entities/LingkunganGirah
	var village_poly: PackedVector2Array = _environment.village_safe_polygon()
	GameManager.set_safe_zone_bounds(FOREST_BARRIER_Y, false, 0.0, 0.0, village_poly)

	proxy_camera.set_map_limits(MAP_WIDTH, MAP_HEIGHT)
	proxy_camera.setup_targets(player_tabib, player_bahula)

	if player_bahula.has_method("setup_companion"):
		player_bahula.setup_companion(player_tabib, FOREST_BARRIER_Y, true, VILLAGE_GATE_POS)

	if player_tabib.has_method("setup_companion"):
		player_tabib.setup_companion(player_bahula, true, VILLAGE_GATE_POS)

	if quest_pointer.has_method("setup"):
		quest_pointer.setup(player_tabib, player_bahula, patients_container, north_gate)

	for enemy in enemies_container.get_children():
		if enemy.has_method("set_target_bahula"):
			enemy.set_target_bahula(player_bahula)

	var house_rects: Array = [
		Rect2(470, 3130, 180, 110),
		Rect2(970, 2790, 180, 110),
		Rect2(1880, 3110, 180, 110),
		Rect2(530, 3530, 180, 110),
		Rect2(1155, 3795, 210, 120),
		Rect2(1880, 3530, 180, 110),
	]
	var bridge_rects: Array = [
		Rect2(2365, 1525, 200, 110),
		Rect2(2365, 2055, 200, 110),
	]
	var landmark_rects: Array = [
		{"rect": Rect2(200, 280, 1080, 860), "color": Color(0.32, 0.36, 0.34, 0.72)},
		{"rect": Rect2(1840, 300, 1080, 880), "color": Color(0.34, 0.24, 0.16, 0.72)},
		{"rect": Rect2(220, 1340, 1120, 1060), "color": Color(0.20, 0.40, 0.22, 0.72)},
		{"rect": Rect2(2020, 1320, 960, 1080), "color": Color(0.18, 0.38, 0.32, 0.72)},
	]

	var road_polygons: Array[PackedVector2Array] = []
	var river_polyline: PackedVector2Array = PackedVector2Array()
	var fence_polylines: Array = []

	_environment.visible = use_environment_art
	if use_environment_art:
		$Entities.y_sort_enabled = true
		_environment.install(self)
		var entity_art := ENTITY_ART.new()
		entity_art.name = "EntitasVisual"
		add_child(entity_art)
		entity_art.install(self)
		road_polygons = _environment.minimap_roads()
		river_polyline = _environment.minimap_river_polyline()
		fence_polylines = _environment.minimap_fence_polylines()

	game_hud.setup_minimap({
		"minimap_title": "DUKUH WATES (U↑)",
		"map_size": Vector2(MAP_WIDTH, MAP_HEIGHT),
		"fog_barrier_y": FOREST_BARRIER_Y,
		"village_polygon": village_poly,
		"river_polyline": river_polyline,
		"fence_polylines": fence_polylines,
		"village_gate_pos": VILLAGE_GATE_POS,
		"bridge_rects": bridge_rects,
		"road_rects": [],
		"road_polygons": road_polygons,
		"house_rects": house_rects,
		"landmark_rects": landmark_rects,
		"tabib": player_tabib,
		"bahula": player_bahula,
		"patients": patients_container,
		"herbs": herbs_container,
		"enemies": enemies_container,
		"north_gate": north_gate,
		"camera": proxy_camera,
	})

	fog_warning_zone.body_entered.connect(_on_forest_barrier_warning)
	EventBus.all_patients_cured.connect(_on_all_patients_cured)
	EventBus.alchemy_table_requested.connect(_on_cauldron_requested)
	EventBus.stage_won.connect(_on_stage_ended)
	EventBus.stage_lost.connect(_on_stage_ended)

	alchemy_ui.open_lontar_requested.connect(func() -> void: lontar_ui.open_lontar(0, alchemy_ui.recipe_reference()))
	game_hud.lontar_button_pressed.connect(func() -> void: lontar_ui.toggle_lontar())
	game_hud.cauldron_button_pressed.connect(_on_cauldron_requested)
	game_hud.switch_button_pressed.connect(func() -> void: GameManager.request_switch_character())
	game_hud.pause_button_pressed.connect(_toggle_pause)
	game_hud.retry_stage_requested.connect(_on_retry_stage)

	dialogue = preload("res://scripts/dialogue/WatesDialogue.gd").new()
	dialogue.name = "DialogDukuhWates"
	add_child(dialogue)
	tutorial_manager = preload("res://scripts/tutorial/TutorialManager.gd").new()
	tutorial_manager.name = "TutorialManager"
	add_child(tutorial_manager)
	if get_tree().current_scene == self:
		dialogue.begin()
		tutorial_manager.begin()


func _process(delta: float) -> void:
	if _barrier_warn_cooldown > 0.0:
		_barrier_warn_cooldown = maxf(0.0, _barrier_warn_cooldown - delta)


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


func _on_all_patients_cured() -> void:
	# Setelah seluruh 4/4 pasien sembuh, kabut Gerbang Desa mereda sehingga Wira pun bebas keluar menuju Gerbang Utara.
	if fog_barrier != null:
		for child in fog_barrier.get_children():
			if child is CollisionShape2D:
				child.set_deferred("disabled", true)
	if fog_warning_zone != null:
		fog_warning_zone.set_deferred("monitoring", false)
	if _environment != null and _environment.has_method("clear_village_gate_mist"):
		_environment.clear_village_gate_mist()


func _on_cauldron_requested() -> void:
	if GameManager.stage_ended or game_hud.is_pause_overlay_visible():
		return
	if alchemy_ui.visible:
		alchemy_ui.close_alchemy()
		return
	if GameManager.active_character != GameManager.ActiveCharacter.TABIB:
		EventBus.feedback_requested.emit(
			"INFO",
			"KUALI PORTABEL TABIB WIRA",
			"Kuali Portabel dibawa oleh Tabib Wira. Tekan [Tab] untuk kembali ke Tabib lalu tekan [R] untuk meracik!"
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


func _on_forest_barrier_warning(body: Node2D) -> void:
	if body == player_tabib and _barrier_warn_cooldown <= 0.0 and not GameManager.north_gate_unlocked:
		_barrier_warn_cooldown = 3.0
		EventBus.feedback_requested.emit(
			"FAIL",
			"GERBANG HUTAN LIAR!",
			"Hutan di luar pagar desa terlalu berbahaya bagi Tabib Wira selama wabah aktif! Tekan [Tab] untuk mengutus Mpu Bahula."
		)
