extends Node2D
## Stage03_PedepokanGirah — Stage 3: Inti Desa Girah & Pedepokan Calon Arang (3200x4220, peta organik terhubung).
## Kontinuitas langsung dari Gerbang Utara Stage 2 (Hutan Bambu & Sendang Hulu):
## - Gapura Selatan (1600, 4065) -> Inti Desa Girah berkabut senja (6 warga sakit, Pendapa Ratna Manggali, Meja Alkimia Posko).
## - Gerbang Pedepokan (1600, 2460) -> Pelataran Batu Pedepokan Calon Arang (3 Batu Segel Lipyakara, 2x Murid Teluh, 2x Roh Penjaga Lipyakara).
## - 6 Herbal Sakral/Langka baru (Daun Bidara, Kayu Cendana, Bunga Kenanga, Temu Putih, Pasak Bumi, Kulit Pule) -> 39/40 herbal!

const MAP_WIDTH: int = 3200
const MAP_HEIGHT: int = 4220
const WALL_BARRIER_Y: float = 2460.0
const PEDEPOKAN_GATE_POS: Vector2 = Vector2(1600.0, 2460.0)
const STAGE3_PLAGUE_RATE: float = 0.58
const ENTITY_ART = preload("res://scripts/stages/Stage03_EntitasVisual.gd")

@export var use_environment_art: bool = true

@onready var player_tabib: CharacterBody2D = $Entities/PlayerTabib
@onready var player_bahula: CharacterBody2D = $Entities/PlayerBahula
@onready var proxy_camera: Camera2D = $ProxyCamera2D
@onready var quest_pointer: Node2D = $QuestPointer
@onready var patients_container: Node2D = $Patients
@onready var seals_container: Node2D = $Seals
@onready var enemies_container: Node2D = $Enemies
@onready var herbs_container: Node2D = $Herbs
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
	var seal_count: int = seals_container.get_child_count()
	GameManager.reset_for_stage(3, 25.0, STAGE3_PLAGUE_RATE, patient_count, seal_count)
	GameManager.register_players(player_tabib, player_bahula)

	_environment = $Entities/LingkunganGirahInti
	var village_poly: PackedVector2Array = _environment.village_safe_polygon()
	GameManager.set_safe_zone_bounds(WALL_BARRIER_Y, false, 0.0, 0.0, village_poly)

	proxy_camera.set_map_limits(MAP_WIDTH, MAP_HEIGHT)
	proxy_camera.setup_targets(player_tabib, player_bahula)

	if player_bahula.has_method("setup_companion"):
		player_bahula.setup_companion(player_tabib, WALL_BARRIER_Y, false, PEDEPOKAN_GATE_POS)

	if player_tabib.has_method("setup_companion"):
		player_tabib.setup_companion(player_bahula, false, PEDEPOKAN_GATE_POS)

	if quest_pointer.has_method("setup"):
		quest_pointer.setup(player_tabib, player_bahula, patients_container, north_gate, seals_container)

	for enemy in enemies_container.get_children():
		if enemy.has_method("set_target_bahula"):
			enemy.set_target_bahula(player_bahula)

	var house_rects: Array = [
		Rect2(544, 2744, 192, 108),
		Rect2(974, 2664, 192, 108),
		Rect2(444, 3484, 192, 108),
		Rect2(2034, 2669, 192, 108),
		Rect2(2464, 2754, 192, 108),
		Rect2(2484, 3479, 192, 108),
		Rect2(1178, 3162, 204, 112),
	]
	var landmark_rects: Array = [
		{"rect": Rect2(320, 1280, 720, 620), "color": Color(0.28, 0.16, 0.42, 0.72)},
		{"rect": Rect2(1200, 660, 800, 560), "color": Color(0.36, 0.22, 0.48, 0.78)},
		{"rect": Rect2(2160, 1280, 720, 620), "color": Color(0.28, 0.16, 0.42, 0.72)},
	]

	var road_polygons: Array[PackedVector2Array] = []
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
		fence_polylines = _environment.minimap_fence_polylines()

	game_hud.setup_minimap({
		"minimap_title": "DESA GIRAH (U↑)",
		"minimap_legend": "◆ Warga • Herbal ▲ Musuh ★ Segel",
		"map_size": Vector2(MAP_WIDTH, MAP_HEIGHT),
		"fog_barrier_y": WALL_BARRIER_Y,
		"safe_bg_color": Color("#55614a"),
		"danger_bg_color": Color("#2d2a3d"),
		"village_polygon": village_poly,
		"river_rect": Rect2(0, 0, 0, 0),
		"river_polyline": PackedVector2Array(),
		"water_polygons": [],
		"fence_polylines": fence_polylines,
		"village_gate_pos": PEDEPOKAN_GATE_POS,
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
		"seals": seals_container,
		"north_gate": north_gate,
		"alchemy_station": alchemy_station,
		"camera": proxy_camera,
	})

	fog_warning_zone.body_entered.connect(_on_fog_warning_entered)
	EventBus.alchemy_table_requested.connect(_on_cauldron_requested)
	EventBus.all_patients_cured.connect(_on_all_objectives_cleared)
	EventBus.stage_won.connect(_on_stage_ended)
	EventBus.stage_lost.connect(_on_stage_ended)

	alchemy_ui.open_lontar_requested.connect(func() -> void: lontar_ui.open_lontar(0))
	game_hud.lontar_button_pressed.connect(func() -> void: lontar_ui.toggle_lontar())
	game_hud.cauldron_button_pressed.connect(_on_cauldron_requested)
	game_hud.switch_button_pressed.connect(func() -> void: GameManager.request_switch_character())
	game_hud.pause_button_pressed.connect(_toggle_pause)
	game_hud.retry_stage_requested.connect(_on_retry_stage)
	game_hud.simulate_patient_requested.connect(_on_simulate_next_patient)

	call_deferred("_open_intro_ratna_dialog")


func _open_intro_ratna_dialog() -> void:
	if game_hud != null and game_hud.has_method("open_ratna_dialog"):
		game_hud.open_ratna_dialog()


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
		GameManager.alchemy_from_station = false
		_on_cauldron_requested()
		get_viewport().set_input_as_handled()
		return

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_M:
			if game_hud.has_method("open_seal_detail_modal"):
				game_hud.open_seal_detail_modal()
			get_viewport().set_input_as_handled()
			return
		elif event.keycode == KEY_I:
			if game_hud.has_method("open_inventory_modal"):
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
			"Peracikan dilakukan oleh Tabib Wira. Tekan [Tab] untuk kembali ke Tabib lalu tekan [R] atau dekati Meja Alkimia Posko [E]."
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


func _on_simulate_next_patient() -> void:
	for child in patients_container.get_children():
		if "is_cured" in child and not bool(child.is_cured):
			var orig_cnt: int = int(child.original_symptom_count) if "original_symptom_count" in child else 3
			var pid: String = String(child.patient_id) if "patient_id" in child else child.name
			var pname: String = String(child.patient_name) if "patient_name" in child else child.name
			if not ("is_diagnosed" in child and bool(child.is_diagnosed)):
				child.is_diagnosed = true
				GameManager.register_patient_diagnosed(pid, pname, child.current_symptoms if "current_symptoms" in child else [])
			child.is_cured = true
			if "current_symptoms" in child:
				child.current_symptoms.clear()
			if child.has_method("_refresh_visual"):
				child._refresh_visual()
			GameManager.record_patient_cured(pid, orig_cnt, "PERFECT")
			EventBus.feedback_requested.emit(
				"PERFECT",
				"SIMULASI: %s SEMBUH!" % pname.to_upper(),
				"Pasien sembuh (%d/%d). Lanjutkan penyembuhan atau nonaktifkan Batu Segel!" % [GameManager.cured_patients, GameManager.total_patients]
			)
			return
	EventBus.feedback_requested.emit("GOOD", "SEMUA PASIEN SUDAH SEMBUH", "6/6 warga Inti Desa Girah telah pulih!")


func _on_all_objectives_cleared() -> void:
	_fog_cleared = true
	if fog_barrier != null:
		fog_barrier.set_deferred("collision_layer", 0)
	EventBus.feedback_requested.emit(
		"PERFECT",
		"DESA GIRAH & SEGEL LIPYAKARA BERSIH!",
		"6/6 warga pulih & 3/3 Batu Segel runtuh! Gerbang Pedepokan dan Gapura Utara menuju Stage 4 (Setra Gandamayu) terbuka!"
	)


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
			"GERBANG PEDEPOKAN BERKABUT PEKAT!",
			"Pelataran Pedepokan dijaga Murid Teluh Girah & Roh Penjaga Lipyakara! Tekan [Tab] untuk mengutus Mpu Bahula menonaktifkan 3 Batu Segel."
		)
