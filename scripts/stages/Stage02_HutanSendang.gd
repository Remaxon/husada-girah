extends Node2D
## Stage02_HutanSendang — Stage 2: "Pulau Sendang di Tengah Rimba" (3200x4220, Denah Pilihan 3 Terkunci).
## - Posko Tengah Asimetris (Zona Aman): 5 Pengungsi Girah, Meja Alkimia Posko (jeda Wabah 0%), 12 Herbal Aman,
##   dibatasi alami oleh Kolam Sendang Hulu di Tenggara & Pagar Bambu dengan 3 Gerbang Terarah.
## - Gerbang Selatan -> Hutan Perbatasan Selatan (Tier 1, sambungan Stage 1: 2x Babi Hutan + 2x Ular + 4 Herbal).
## - Gerbang Barat -> Labirin Hutan Bambu Pekat (Tier 2: 2x Penjaga Rimbun + 4 titik herbal).
## - Gerbang Utara -> Sendang Berkabut & Jalur Lingkar Utara (Tier 3: 2x Murid Teluh + 4 titik herbal + Gapura Stage 3).

const MAP_WIDTH: int = 3200
const MAP_HEIGHT: int = 4220
const POSKO_CENTER: Vector2 = Vector2(1560.0, 2420.0)
const POSKO_GATE_SOUTH: Vector2 = Vector2(1560.0, 2940.0)
const POSKO_GATE_WEST: Vector2 = Vector2(960.0, 2400.0)
const POSKO_GATE_NORTH: Vector2 = Vector2(1620.0, 1875.0)
const STAGE2_PLAGUE_RATE: float = 0.125

@export var use_environment_art: bool = false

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
var dialogue_state := {}
var dialogue: CanvasLayer
var ritual := preload("res://scripts/stages/SendangEvidence.gd").new()
var _layout_cache: Dictionary = {}


func get_layout_data() -> Dictionary:
	if not _layout_cache.is_empty():
		return _layout_cache

	var posko_poly := PackedVector2Array([
		Vector2(960, 2115),
		Vector2(1085, 1915),
		Vector2(1300, 1885),
		Vector2(1620, 1875),
		Vector2(1960, 1895),
		Vector2(2155, 1945),
		Vector2(2265, 2145),
		Vector2(2290, 2365),
		Vector2(2235, 2610),
		Vector2(2195, 2835),
		Vector2(2025, 2915),
		Vector2(1845, 2935),
		Vector2(1560, 2940),
		Vector2(1245, 2925),
		Vector2(1065, 2875),
		Vector2(965, 2685),
		Vector2(960, 2400),
	])

	var fence_polylines: Array = [
		PackedVector2Array([Vector2(960, 2290), Vector2(960, 2115), Vector2(1085, 1915), Vector2(1300, 1885), Vector2(1505, 1875)]),
		PackedVector2Array([Vector2(1735, 1875), Vector2(1960, 1895), Vector2(2155, 1945), Vector2(2265, 2145), Vector2(2290, 2365)]),
		PackedVector2Array([Vector2(2195, 2835), Vector2(2025, 2915), Vector2(1845, 2935), Vector2(1675, 2940)]),
		PackedVector2Array([Vector2(1445, 2940), Vector2(1245, 2925), Vector2(1065, 2875), Vector2(965, 2685), Vector2(960, 2510)]),
	]

	var river_polyline := PackedVector2Array([
		Vector2(2580, 960), Vector2(2675, 1085), Vector2(2795, 1275), Vector2(2865, 1500),
		Vector2(2885, 1745), Vector2(2865, 1995), Vector2(2795, 2225), Vector2(2670, 2435),
		Vector2(2460, 2680), Vector2(2460, 2975), Vector2(2495, 3170), Vector2(2525, 3365),
		Vector2(2550, 3520), Vector2(2575, 3675), Vector2(2625, 3895), Vector2(2675, 4220),
	])

	var sendang_hulu_poly := _make_ellipse_poly(Vector2(2435, 2675), 220.0, 310.0, 20)
	var sendang_kabut_poly := _make_ellipse_poly(Vector2(2540, 940), 235.0, 185.0, 20)

	# Jaringan jalan utama (dipakai bersama oleh Minimap dan geometri 3D!)
	var posko_roads: Array = [
		# Poros Tengah Utara-Selatan Posko
		{"pts": PackedVector2Array([Vector2(1560, 2940), Vector2(1560, 2660), Vector2(1560, 2390), Vector2(1585, 2120), Vector2(1620, 1875)]), "w": 148.0},
		# Poros Barat-Timur Posko (Gerbang Barat -> Meja Alkimia -> Pendapa Sendang)
		{"pts": PackedVector2Array([Vector2(960, 2400), Vector2(1250, 2400), Vector2(1560, 2390), Vector2(1910, 2435)]), "w": 134.0},
		# Lingkar dalam Posko menyambung ke 4 tenda pengungsi
		{"pts": PackedVector2Array([Vector2(1180, 2195), Vector2(1570, 2165), Vector2(1860, 2205), Vector2(1895, 2450), Vector2(1875, 2765), Vector2(1560, 2785), Vector2(1180, 2750), Vector2(1145, 2410), Vector2(1180, 2195)]), "w": 112.0},
	]

	var forest_roads: Array = [
		# 1. Hutan Selatan — Poros masuk dari Stage 1 -> Gerbang Selatan Posko
		{"pts": PackedVector2Array([Vector2(1600, 4120), Vector2(1590, 3820), Vector2(1575, 3440), Vector2(1560, 2940)]), "w": 152.0},
		# Cabang Barat Selatan (Babi Hutan Barat, Lengkuas & Temu Kunci)
		{"pts": PackedVector2Array([Vector2(1575, 3480), Vector2(1160, 3510), Vector2(780, 3535), Vector2(960, 3810), Vector2(1240, 3845), Vector2(1590, 3780)]), "w": 124.0},
		# Cabang Timur Selatan (Babi Hutan Timur, Daun Kelor & Jembatan Kayu Selatan -> Lada Hitam!)
		{"pts": PackedVector2Array([Vector2(1575, 3490), Vector2(2040, 3530), Vector2(2545, 3520), Vector2(2835, 3440), Vector2(2850, 3260)]), "w": 126.0},
		{"pts": PackedVector2Array([Vector2(2060, 3535), Vector2(2150, 3760), Vector2(1860, 3810), Vector2(1590, 3790)]), "w": 112.0},
		# 2. Labirin Hutan Bambu Barat (Gerbang Barat -> Penjaga Rimbun 1 & 2 -> Brotowali, Bangle, Kayu Secang)
		{"pts": PackedVector2Array([Vector2(960, 2400), Vector2(640, 2360), Vector2(560, 2060), Vector2(440, 1740), Vector2(560, 1360), Vector2(680, 1080), Vector2(520, 920), Vector2(760, 680)]), "w": 134.0},
		{"pts": PackedVector2Array([Vector2(560, 1480), Vector2(940, 1360), Vector2(1280, 1440), Vector2(1620, 1440)]), "w": 118.0},
		# 3. Poros Utara (Gerbang Utara Posko -> Simpang Rimba -> Gapura Batu Stage 3)
		{"pts": PackedVector2Array([Vector2(1620, 1875), Vector2(1620, 1440), Vector2(1600, 960), Vector2(1600, 620), Vector2(1600, 225)]), "w": 146.0},
		# 4. Jalan Lingkar Utara (Menghubungkan Sayap Bambu Barat <-> Utara <-> Sendang Berkabut Timur!)
		{"pts": PackedVector2Array([Vector2(760, 680), Vector2(1180, 635), Vector2(1600, 620), Vector2(2140, 640), Vector2(2360, 820)]), "w": 128.0},
		# 5. Sayap Sendang Berkabut Timur (Murid Teluh 1 & 2 -> Biji Pala, Kumis Kucing, Kecubung)
		{"pts": PackedVector2Array([Vector2(1620, 1440), Vector2(2060, 1480), Vector2(2420, 1510), Vector2(2260, 1180), Vector2(2060, 880), Vector2(2140, 640)]), "w": 126.0},
	]

	var road_polygons: Array[PackedVector2Array] = []
	for rd in posko_roads:
		road_polygons.append_array(_polyline_to_polygons(rd["pts"], float(rd["w"])))
	for rd in forest_roads:
		road_polygons.append_array(_polyline_to_polygons(rd["pts"], float(rd["w"])))

	var house_rects: Array = [
		Rect2(1090, 2015, 180, 102),
		Rect2(1770, 2025, 180, 102),
		Rect2(1790, 2640, 180, 102),
		Rect2(1080, 2615, 180, 102),
		Rect2(1950, 2355, 190, 110),
	]

	var bridge_rects: Array = [
		Rect2(2445, 3450, 210, 140),
	]

	var landmark_rects: Array = [
		# Selatan: Hutan Perbatasan Selatan (hangat sisa S1)
		{"rect": Rect2(320, 3120, 2600, 920), "color": Color(0.27, 0.36, 0.22, 0.58)},
		# Barat: Labirin Hutan Bambu Pekat (hijau-teal)
		{"rect": Rect2(220, 560, 1040, 2140), "color": Color(0.15, 0.34, 0.25, 0.68)},
		# Timur Laut: Tepi Sendang Berkabut (ungu kelabu teluh)
		{"rect": Rect2(1820, 440, 1120, 1340), "color": Color(0.28, 0.18, 0.38, 0.66)},
	]

	_layout_cache = {
		"posko_polygon": posko_poly,
		"posko_center": POSKO_CENTER,
		"posko_gates": [POSKO_GATE_SOUTH, POSKO_GATE_WEST, POSKO_GATE_NORTH],
		"fence_polylines": fence_polylines,
		"river_polyline": river_polyline,
		"water_polygons": [sendang_hulu_poly, sendang_kabut_poly],
		"sendang_hulu_pos": Vector2(2435, 2675),
		"sendang_kabut_pos": Vector2(2540, 940),
		"posko_roads": posko_roads,
		"forest_roads": forest_roads,
		"road_polygons": road_polygons,
		"house_rects": house_rects,
		"bridge_rects": bridge_rects,
		"landmark_rects": landmark_rects,
	}
	return _layout_cache


func _make_ellipse_poly(center: Vector2, rx: float, ry: float, segs: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(segs):
		var a: float = TAU * float(i) / float(segs)
		var wob: float = 1.0 + 0.06 * sin(a * 3.0 + 0.5)
		pts.append(center + Vector2(cos(a) * rx * wob, sin(a) * ry * wob))
	return pts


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
		var ext: Vector2 = dir * (hw * 0.42)
		out.append(PackedVector2Array([
			a - ext + n,
			b + ext + n,
			b + ext - n,
			a - ext - n,
		]))
	return out


func _ready() -> void:
	var patient_count: int = patients_container.get_child_count()
	GameManager.reset_for_stage(2, 20.0, STAGE2_PLAGUE_RATE, patient_count)
	GameManager.register_players(player_tabib, player_bahula)
	ritual.name = "BejanaRitual"
	add_child(ritual)

	var layout: Dictionary = get_layout_data()
	var posko_poly: PackedVector2Array = layout["posko_polygon"]
	GameManager.set_safe_zone_bounds(1875.0, false, 0.0, 0.0, posko_poly)

	proxy_camera.set_map_limits(MAP_WIDTH, MAP_HEIGHT)
	proxy_camera.setup_targets(player_tabib, player_bahula)

	var extra_gates: Array[Vector2] = [POSKO_GATE_WEST, POSKO_GATE_NORTH]
	if player_bahula.has_method("setup_companion"):
		player_bahula.setup_companion(player_tabib, 1875.0, false, POSKO_GATE_SOUTH, extra_gates, true, POSKO_CENTER)

	if player_tabib.has_method("setup_companion"):
		player_tabib.setup_companion(player_bahula, false, POSKO_GATE_SOUTH, extra_gates, true, POSKO_CENTER)

	if quest_pointer.has_method("setup"):
		quest_pointer.setup(player_tabib, player_bahula, patients_container, north_gate)

	for enemy in enemies_container.get_children():
		if enemy.has_method("set_target_bahula"):
			enemy.set_target_bahula(player_bahula)

	game_hud.setup_minimap({
		"minimap_title": "PULAU SENDANG (U↑)",
		"ritual": ritual,
		"minimap_legend": "◆ Warga • Herbal ▲ Musuh",
		"map_size": Vector2(MAP_WIDTH, MAP_HEIGHT),
		"fog_barrier_y": 1875.0,
		"safe_bg_color": Color("#7d8b5d"),
		"danger_bg_color": Color("#2e453b"),
		"village_polygon": posko_poly,
		"river_polyline": layout["river_polyline"],
		"water_polygons": layout["water_polygons"],
		"fence_polylines": layout["fence_polylines"],
		"village_gate_pos": POSKO_GATE_NORTH,
		"village_gate_positions": layout["posko_gates"],
		"bridge_rects": layout["bridge_rects"],
		"road_rects": [],
		"road_polygons": layout["road_polygons"],
		"house_rects": layout["house_rects"],
		"landmark_rects": layout["landmark_rects"],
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

	alchemy_ui.open_lontar_requested.connect(func() -> void: lontar_ui.open_lontar(0, alchemy_ui.recipe_reference()))
	game_hud.lontar_button_pressed.connect(func() -> void: lontar_ui.toggle_lontar())
	game_hud.cauldron_button_pressed.connect(_on_cauldron_requested)
	game_hud.switch_button_pressed.connect(func() -> void: GameManager.request_switch_character())
	game_hud.pause_button_pressed.connect(_toggle_pause)
	game_hud.retry_stage_requested.connect(_on_retry_stage)

	var carry_note: String = (
		" Bekal Dukuh Wates terbawa utuh (%d herbal)!" % GameManager.get_total_herb_stock()
		if GameManager.last_load_was_carry_over
		else ""
	)
	EventBus.feedback_requested.emit(
		"INFO",
		"Pulau Sendang — Posko Pengungsi Girah",
		"Pulihkan lima pengungsi dan selidiki asal teluh.%s Periksa warga [E]. Buka Catatan Perjalanan [J] untuk melihat petunjuk Bahula." % carry_note
	)

	dialogue = preload("res://scripts/dialogue/SendangDialogue.gd").new()
	dialogue.name = "DialogSendang"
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


func _on_all_patients_cured() -> void:
	_fog_cleared = true
	if fog_barrier != null:
		for child in fog_barrier.get_children():
			if child is CollisionShape2D:
				child.set_deferred("disabled", true)
	if fog_warning_zone != null:
		fog_warning_zone.set_deferred("monitoring", false)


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
		_fog_warn_cooldown = 3.2
		EventBus.feedback_requested.emit(
			"FAIL",
			"BATAS KABUT POSKO SENDANG!",
			"Hutan di sekeliling Posko dijaga Babi/Ular (Selatan), Penjaga Rimbun (Barat), & Murid Teluh (Utara-Timur). Tekan [Tab] untuk mengutus Mpu Bahula!"
		)
