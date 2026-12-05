extends Node2D
## Stage02_HutanSendang — Stage 2: Hutan Bambu & Sendang Hulu (3200x4220, peta organik terhubung).
## Kontinuitas langsung dari Gerbang Utara Stage 1 (Dukuh Wates):
## - Gerbang Selatan (x=1600) -> Posko Pengungsi Girah berpagar bambu + Kolam Sendang Hulu (sumber sungai Stage 1).
## - Gerbang Posko Bambu (1600, 2480) -> Labirin Hutan Bambu Pekat (2x Penjaga Rimbun) & Sendang Berkabut (2x Murid Teluh).
## - 5 Pengungsi Girah, 22 Herbal Nusantara (termasuk 20 herbal baru + Kecubung), Meja Alkimia Posko (jeda wabah 0%).

const MAP_WIDTH: int = 3200
const MAP_HEIGHT: int = 4220
const POSKO_BARRIER_Y: float = 2480.0
const POSKO_GATE_POS: Vector2 = Vector2(1600.0, 2480.0)
const STAGE2_PLAGUE_RATE: float = 0.42
const ENTITY_ART = preload("res://scripts/stages/Stage02_EntitasVisual.gd")

@export var use_environment_art: bool = true

@onready var player_tabib: CharacterBody2D = $Entities/PlayerTabib
@onready var player_bahula: CharacterBody2D = $Entities/PlayerBahula
@onready var proxy_camera: Camera2D = $ProxyCamera2D
@onready var quest_pointer: Node2D = $QuestPointer
@onready var patients_container: Node2D = $Patients
@onready var herbs_container: Node2D = $Herbs
@onready var enemies_container: Node2D = $Enemies
@onready var north_gate: Area2D = $NorthGate
@onready var alchemy_station: Area2D = $AlchemyStation

@onready var fog_barrier: StaticBody2D = $FogBarrier
@onready var fog_warning_zone: Area2D = $FogBarrier/FogWarningZone

@onready var game_hud: CanvasLayer = $GameHUD
@onready var alchemy_ui: CanvasLayer = $AlchemyTableUI
@onready var lontar_ui: CanvasLayer = $LontarUsadaUI

var _fog_warn_cooldown: float = 0.0
var _fog_cleared: bool = false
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
	GameManager.reset_for_stage(2, 20.0, STAGE2_PLAGUE_RATE, patient_count)
	GameManager.register_players(player_tabib, player_bahula)

	_environment = $Entities/LingkunganSendang
	var posko_poly: PackedVector2Array = _environment.posko_safe_polygon()
	GameManager.set_safe_zone_bounds(POSKO_BARRIER_Y, false, 0.0, 0.0, posko_poly)

	proxy_camera.set_map_limits(MAP_WIDTH, MAP_HEIGHT)
	proxy_camera.setup_targets(player_tabib, player_bahula)

	if player_bahula.has_method("setup_companion"):
		player_bahula.setup_companion(player_tabib, POSKO_BARRIER_Y, false, POSKO_GATE_POS)

	if player_tabib.has_method("setup_companion"):
		player_tabib.setup_companion(player_bahula, false, POSKO_GATE_POS)

	if quest_pointer.has_method("setup"):
		quest_pointer.setup(player_tabib, player_bahula, patients_container, north_gate)

	for enemy in enemies_container.get_children():
		if enemy.has_method("set_target_bahula"):
			enemy.set_target_bahula(player_bahula)

	var house_rects: Array = [
		Rect2(670, 2885, 180, 110),
		Rect2(1150, 2725, 180, 110),
		Rect2(1890, 3565, 180, 110),
		Rect2(670, 3545, 180, 110),
		Rect2(1945, 2960, 190, 120),
	]
	var landmark_rects: Array = [
		{"rect": Rect2(240, 440, 1140, 1820), "color": Color(0.16, 0.34, 0.24, 0.72)},
		{"rect": Rect2(1840, 460, 1080, 1780), "color": Color(0.26, 0.18, 0.38, 0.68)},
	]

	var road_polygons: Array[PackedVector2Array] = []
	var river_polyline: PackedVector2Array = PackedVector2Array()
	var water_polygons: Array[PackedVector2Array] = []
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
		water_polygons = _environment.minimap_water_polygons()
		fence_polylines = _environment.minimap_fence_polylines()

	game_hud.setup_minimap({
		"minimap_title": "SENDANG HULU (U↑)",
		"minimap_legend": "◆ Warga • Herbal ▲ Musuh",
		"map_size": Vector2(MAP_WIDTH, MAP_HEIGHT),
		"fog_barrier_y": POSKO_BARRIER_Y,
		"safe_bg_color": Color("#6e7e56"),
		"danger_bg_color": Color("#2d443c"),
		"village_polygon": posko_poly,
		"river_polyline": river_polyline,
		"water_polygons": water_polygons,
		"fence_polylines": fence_polylines,
		"village_gate_pos": POSKO_GATE_POS,
		"bridge_rects": [],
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
		"alchemy_station": alchemy_station,
		"camera": proxy_camera,
	})

	fog_warning_zone.body_entered.connect(_on_fog_warning_entered)
	EventBus.alchemy_table_requested.connect(_on_cauldron_requested)
	EventBus.all_patients_cured.connect(_on_all_patients_cured)
	EventBus.stage_won.connect(_on_stage_ended)
	EventBus.stage_lost.connect(_on_stage_ended)

	alchemy_ui.open_lontar_requested.connect(func() -> void: lontar_ui.open_lontar(0))
	game_hud.lontar_button_pressed.connect(func() -> void: lontar_ui.toggle_lontar())
	game_hud.cauldron_button_pressed.connect(_on_cauldron_requested)
	game_hud.switch_button_pressed.connect(func() -> void: GameManager.request_switch_character())
	game_hud.pause_button_pressed.connect(_toggle_pause)
	game_hud.retry_stage_requested.connect(_on_retry_stage)

	var carry_note: String = (
		" Bekal ekspedisi dari Dukuh Wates terbawa utuh (%d herbal)!" % GameManager.get_total_herb_stock()
		if GameManager.last_load_was_carry_over
		else ""
	)
	EventBus.feedback_requested.emit(
		"INFO",
		"STAGE 2: HUTAN BAMBU & SENDANG HULU (WABAH 20%)",
		"5 Pengungsi dari Desa Girah berlindung di Posko Sendang Hulu.%s Gunakan Meja Alkimia Posko [E] (Wabah Dijeda 0%%) atau Kuali [R] (25%%). Tekan [Tab] mengutus Mpu Bahula ke Hutan Bambu & Sendang Berkabut!" % carry_note
	)


func _process(delta: float) -> void:
	if _fog_warn_cooldown > 0.0:
		_fog_warn_cooldown = maxf(0.0, _fog_warn_cooldown - delta)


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


func _on_cauldron_requested() -> void:
	if GameManager.stage_ended or game_hud.is_pause_overlay_visible():
		return
	if alchemy_ui.visible:
		alchemy_ui.close_alchemy()
		return
	if GameManager.active_character != GameManager.ActiveCharacter.TABIB:
		GameManager.alchemy_from_station = false
		EventBus.feedback_requested.emit(
			"INFO",
			"MEJA ALKIMIA & KUALI TABIB",
			"Peracikan dilakukan oleh Tabib Wira. Tekan [Tab] untuk kembali ke Tabib lalu tekan [R] atau dekati Meja Alkimia [E]."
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


func _on_all_patients_cured() -> void:
	_fog_cleared = true
	if fog_barrier != null:
		for child in fog_barrier.get_children():
			if child is CollisionShape2D:
				child.set_deferred("disabled", true)
	if fog_warning_zone != null:
		fog_warning_zone.set_deferred("monitoring", false)
	if _environment != null and _environment.has_method("clear_posko_gate_mist"):
		_environment.clear_posko_gate_mist()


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
	if _fog_cleared:
		return
	if body == player_tabib and _fog_warn_cooldown <= 0.0:
		_fog_warn_cooldown = 3.5
		EventBus.feedback_requested.emit(
			"FAIL",
			"GERBANG POSKO HUTAN BAMBU!",
			"Hutan Bambu Pekat & Sendang Berkabut di utara dijaga Penjaga Rimbun & Murid Teluh! Tekan [Tab] untuk mengutus Mpu Bahula."
		)
