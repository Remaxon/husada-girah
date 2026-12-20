extends Node2D
## Stage03_PedepokanGirah — Stage 3: Inti Desa Girah, Pedepokan & Ngarai Mulut Gua Gandamayu (3200x4220, Opsi B).
## Kontinuitas langsung dari Gerbang Utara Stage 2 (Pulau Sendang) menuju Gua Altar Kuil Durga (Stage 4):
## - Babak 1 (Selatan): Inti Desa Girah senja kelam (6 warga sakit, Pendapa Ratna Manggali, Meja Alkimia Posko).
## - Babak 2 (Tengah): Pelataran Batu Pedepokan Calon Arang (Sayap Segel 1 Barat & Segel 3 Timur, Murid Teluh).
## - Babak 3 (Utara): Ngarai Tebing Batu Vulkanik & Mulut Gua Kala Gandamayu (Segel 2, 2x Roh Penjaga Lipyakara -> Stage 4 di Dalam Gua).
## - 6 Herbal Sakral/Langka baru (Daun Bidara, Kayu Cendana, Bunga Kenanga, Temu Putih, Pasak Bumi, Kulit Pule) -> 39/40 herbal!

const MAP_WIDTH: int = 3200
const MAP_HEIGHT: int = 4220
const WALL_BARRIER_Y: float = 2460.0
const PEDEPOKAN_GATE_POS: Vector2 = Vector2(1600.0, 2460.0)
const STAGE3_PLAGUE_RATE: float = 0.29
const ENTITY_ART = preload("res://scripts/stages/Stage03_EntitasVisual.gd")

@export var use_environment_art: bool = false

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
var dialogue: CanvasLayer
var dialogue_state := {}
var _layout_cache: Dictionary = {}


func get_layout_data() -> Dictionary:
	if not _layout_cache.is_empty():
		return _layout_cache

	# Babak 1 — Poligon Zona Aman Inti Desa Girah (mengikuti lekuk tembok batu candi utara y~2460..2538)
	var village_poly := PackedVector2Array([
		Vector2(150, 2535),
		Vector2(540, 2510),
		Vector2(950, 2480),
		Vector2(1430, 2460),
		Vector2(1770, 2460),
		Vector2(2250, 2480),
		Vector2(2660, 2512),
		Vector2(3050, 2538),
		Vector2(3060, 4050),
		Vector2(140, 4050),
	])

	# Tembok Batu Candi pemisah Inti Desa Girah <-> Pelataran Pedepokan (terbuka di Gerbang Utama 1600, 2460)
	var wall_polylines: Array = [
		PackedVector2Array([
			Vector2(145, 2534), Vector2(410, 2519), Vector2(680, 2500),
			Vector2(945, 2481), Vector2(1185, 2468), Vector2(1460, 2460),
		]),
		PackedVector2Array([
			Vector2(1740, 2460), Vector2(1935, 2466), Vector2(2185, 2478),
			Vector2(2440, 2495), Vector2(2700, 2516), Vector2(3055, 2538),
		]),
	]

	# Babak 3 — Dinding Tebing Ngarai Vulkanik Utara menyempit ke Mulut Gua Kala Gandamayu (1600, 225)!
	var cliff_west := PackedVector2Array([
		Vector2(145, 1340), Vector2(360, 1140), Vector2(640, 960),
		Vector2(880, 770), Vector2(1010, 560), Vector2(1130, 340), Vector2(1340, 210),
	])
	var cliff_east := PackedVector2Array([
		Vector2(3055, 1340), Vector2(2840, 1140), Vector2(2560, 960),
		Vector2(2320, 770), Vector2(2190, 560), Vector2(2070, 340), Vector2(1860, 210),
	])
	var cliff_polylines: Array = [cliff_west, cliff_east]

	# Poligon area lantai Ngarai Tebing & Mulut Gua (Babak 3 — batu gelap lembap + bara teluh!)
	var ravine_floor_poly := PackedVector2Array([
		Vector2(220, 1280), Vector2(960, 1160), Vector2(1600, 1100), Vector2(2240, 1160), Vector2(2980, 1280),
		Vector2(2840, 1140), Vector2(2560, 960), Vector2(2320, 770), Vector2(2190, 560),
		Vector2(2070, 340), Vector2(1860, 210), Vector2(1340, 210), Vector2(1130, 340),
		Vector2(1010, 560), Vector2(880, 770), Vector2(640, 960), Vector2(360, 1140),
	])

	# Jaringan Jalan Babak 1 (Inti Desa Girah — tanah dusun senja organik)
	var village_roads: Array = [
		# Poros Gapura Selatan -> Alun-Alun Tengah -> Gerbang Pedepokan
		{"pts": PackedVector2Array([Vector2(1600, 4050), Vector2(1600, 3675), Vector2(1600, 3360), Vector2(1600, 2940), Vector2(1600, 2460)]), "w": 152.0},
		# Jalan Lingkar Barat (menuju Pendapa Ratna, Karto, Laksmi, Suro)
		{"pts": PackedVector2Array([Vector2(1600, 3360), Vector2(1280, 3365), Vector2(920, 3360), Vector2(640, 3550), Vector2(640, 2960), Vector2(1070, 2880), Vector2(1600, 2900)]), "w": 124.0},
		# Jalan Lingkar Timur (menuju Meja Alkimia Posko, Darmi, Wiro, Endang)
		{"pts": PackedVector2Array([Vector2(1600, 3360), Vector2(1860, 3440), Vector2(2220, 3480), Vector2(2520, 3580), Vector2(2560, 2960), Vector2(2130, 2890), Vector2(1600, 2900)]), "w": 124.0},
		# Lingkar Selatan penghubung herbal aman (Kulit Pule, Melati, Cengkeh)
		{"pts": PackedVector2Array([Vector2(640, 3580), Vector2(1150, 3820), Vector2(1600, 3760), Vector2(2080, 3810), Vector2(2520, 3600)]), "w": 106.0},
	]

	# Jaringan Jalan Babak 2 & 3 (Ubin Batu Pedepokan -> Ngarai Tebing -> Mulut Gua Kala Gandamayu!)
	var pedepokan_roads: Array = [
		# Poros Utama Batu Pedepokan: Gerbang -> Simpang -> Segel 2 -> Pelataran Roh Utara -> Mulut Gua Kala
		{"pts": PackedVector2Array([Vector2(1600, 2460), Vector2(1600, 1980), Vector2(1600, 1480), Vector2(1600, 940), Vector2(1600, 560), Vector2(1600, 225)]), "w": 154.0},
		# Sayap Barat: Simpang -> Pelataran Segel 1 -> Lingkar Barat menuju Ngarai Segel 2
		{"pts": PackedVector2Array([Vector2(1600, 1980), Vector2(1160, 1940), Vector2(720, 1740), Vector2(680, 1580), Vector2(820, 1260), Vector2(1180, 1040), Vector2(1600, 960)]), "w": 130.0},
		# Sayap Timur: Simpang -> Pelataran Segel 3 -> Lingkar Timur menuju Ngarai Segel 2
		{"pts": PackedVector2Array([Vector2(1600, 1980), Vector2(2040, 1940), Vector2(2480, 1740), Vector2(2520, 1580), Vector2(2380, 1260), Vector2(2020, 1040), Vector2(1600, 960)]), "w": 130.0},
	]

	# 3 Saluran Garis Energi Segel (dari masing-masing Batu Segel mengalir ke Mulut Gua Kala di 1600, 225!)
	var seal_conduits: Dictionary = {
		1: PackedVector2Array([Vector2(680, 1580), Vector2(860, 1280), Vector2(1180, 1020), Vector2(1420, 640), Vector2(1545, 255)]),
		2: PackedVector2Array([Vector2(1600, 940), Vector2(1600, 620), Vector2(1600, 255)]),
		3: PackedVector2Array([Vector2(2520, 1580), Vector2(2340, 1280), Vector2(2020, 1020), Vector2(1780, 640), Vector2(1655, 255)]),
	}

	var road_polygons: Array[PackedVector2Array] = []
	for rd in village_roads:
		road_polygons.append_array(_polyline_to_polygons(rd["pts"], float(rd["w"])))
	for rd in pedepokan_roads:
		road_polygons.append_array(_polyline_to_polygons(rd["pts"], float(rd["w"])))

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
		{"rect": Rect2(360, 1280, 660, 600), "color": Color(0.28, 0.16, 0.42, 0.72)},
		{"rect": Rect2(2180, 1280, 660, 600), "color": Color(0.28, 0.16, 0.42, 0.72)},
		{"rect": Rect2(1040, 220, 1120, 920), "color": Color(0.22, 0.10, 0.30, 0.86)},
	]

	_layout_cache = {
		"village_polygon": village_poly,
		"wall_polylines": wall_polylines,
		"cliff_polylines": cliff_polylines,
		"ravine_floor_polygon": ravine_floor_poly,
		"village_roads": village_roads,
		"pedepokan_roads": pedepokan_roads,
		"road_polygons": road_polygons,
		"seal_conduits": seal_conduits,
		"house_rects": house_rects,
		"landmark_rects": landmark_rects,
		"cave_mouth_pos": Vector2(1600, 225),
	}
	return _layout_cache


func _polyline_to_polygons(pts: PackedVector2Array, width: float) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	var hw: float = width * 0.5
	for i in range(pts.size() - 1):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var d: Vector2 = b - a
		if d.length_squared() < 4.0:
			continue
		var dir: Vector2 = d.normalized()
		var n: Vector2 = Vector2(-dir.y, dir.x) * hw
		var ext: Vector2 = dir * (hw * 0.40)
		out.append(PackedVector2Array([a - ext + n, b + ext + n, b + ext - n, a - ext - n]))
	return out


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

	_environment = get_node_or_null("Entities/LingkunganGirahInti")
	var layout: Dictionary = get_layout_data()
	var village_poly: PackedVector2Array = layout["village_polygon"]
	if use_environment_art and _environment != null and _environment.has_method("village_safe_polygon"):
		var env_poly: PackedVector2Array = _environment.village_safe_polygon()
		if env_poly.size() >= 3:
			village_poly = env_poly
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

	var house_rects: Array = layout["house_rects"]
	var landmark_rects: Array = layout["landmark_rects"]
	var road_polygons: Array[PackedVector2Array] = layout["road_polygons"]
	var fence_polylines: Array = []
	fence_polylines.append_array(layout["wall_polylines"])
	fence_polylines.append_array(layout["cliff_polylines"])

	if _environment != null:
		_environment.visible = use_environment_art
	if use_environment_art and _environment != null:
		$Entities.y_sort_enabled = true
		_environment.install(self)
		var entity_art := ENTITY_ART.new()
		entity_art.name = "EntitasVisual"
		add_child(entity_art)
		entity_art.install(self)
		road_polygons = _environment.minimap_roads()
		fence_polylines = _environment.minimap_fence_polylines()

	game_hud.setup_minimap({
		"minimap_title": "GIRAH & GUA (U↑)",
		"minimap_legend": "◆ Warga • Herbal ▲ Musuh ★ Segel",
		"map_size": Vector2(MAP_WIDTH, MAP_HEIGHT),
		"fog_barrier_y": WALL_BARRIER_Y,
		"safe_bg_color": Color("#696a54"),
		"danger_bg_color": Color("#2b2338"),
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

	alchemy_ui.open_lontar_requested.connect(func() -> void: lontar_ui.open_lontar(0, alchemy_ui.recipe_reference()))
	game_hud.lontar_button_pressed.connect(func() -> void: lontar_ui.toggle_lontar())
	game_hud.cauldron_button_pressed.connect(_on_cauldron_requested)
	game_hud.switch_button_pressed.connect(func() -> void: GameManager.request_switch_character())
	game_hud.pause_button_pressed.connect(_toggle_pause)
	game_hud.retry_stage_requested.connect(_on_retry_stage)
	game_hud.simulate_patient_requested.connect(_on_simulate_next_patient)

	dialogue = preload("res://scripts/dialogue/GirahDialogue.gd").new()
	dialogue.name = "DialogGirah"
	add_child(dialogue)
	if get_tree().current_scene == self:
		dialogue.begin()


func _process(delta: float) -> void:
	if _fog_warn_cooldown > 0.0:
		_fog_warn_cooldown = maxf(0.0, _fog_warn_cooldown - delta)


func _input(event: InputEvent) -> void:
	if GameManager.stage_ended or "dialogue" in GameManager.modal_sources:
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
		if event.keycode == KEY_G:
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
		"6/6 warga pulih & 3/3 Batu Segel runtuh! Gerbang Pedepokan dan Mulut Gua Kala Gandamayu menuju Stage 4 (Gua Altar Kuil Durga) kini terbuka!"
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
