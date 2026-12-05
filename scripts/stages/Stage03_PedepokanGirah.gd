extends Node2D
## Stage03_PedepokanGirah — Stage 3: Sekitar Pedepokan Girah (3200x2200, gaya 2D Pixel Art).
## Fitur lengkap Stage 3:
## - Wabah Meter mulai 25%, laju dasar +0.65%/detik; setiap Batu Segel nonaktif memperlambat laju Wabah.
## - 6 Warga Sakit (2–3 gejala; minimal 3 membawa gejala kutukan_kabut).
## - 3 Batu Segel Kitab Lipyakara (Aktif ungu -> Nonaktif emas/hijau).
## - NPC & Layar Dialog Ratna Manggali dengan potret, latar pedepokan berkabut, dan tombol Lanjutkan.
## - Herbal Stage 3 (Daun Bidara, Kayu Cendana, Bunga Kenanga, Temu Putih, Pasak Bumi, Kulit Pule,
##   Kecubung [! TOKSIK]) + rak herbal pendukung Stage 1 & Stage 2.
## - Musuh: 2x Murid Teluh Girah (HP 55, proyektil kabut kembar) & Roh Penjaga Lipyakara (HP 85, charge kuning lurus).

const MAP_WIDTH: int = 3200
const MAP_HEIGHT: int = 2200
const FOG_BARRIER_Y: float = 710.0

@onready var map_visuals: Node2D = $MapVisuals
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
@onready var fog_strip_outer: ColorRect = $FogBarrier/FogStripOuter
@onready var fog_strip_core: ColorRect = $FogBarrier/FogStripCore
@onready var fog_label: Label = $FogBarrier/FogLabel
@onready var fog_warning_zone: Area2D = $FogBarrier/FogWarningZone

@onready var game_hud: CanvasLayer = $GameHUD
@onready var alchemy_ui: CanvasLayer = $AlchemyTableUI
@onready var lontar_ui: CanvasLayer = $LontarUsadaUI

var _fog_warn_cooldown: float = 0.0
var _fog_cleared: bool = false
var _brazier_flames: Array[ColorRect] = []
var _flame_time: float = 0.0


func _ready() -> void:
	var patient_count: int = patients_container.get_child_count()
	var seal_count: int = seals_container.get_child_count()
	# Stage 3: Wabah mulai 25%, laju dasar +0.65%/detik, 6 pasien & 3 Batu Segel Lipyakara
	GameManager.reset_for_stage(3, 25.0, 0.65, patient_count, seal_count)
	GameManager.set_safe_zone_bounds(FOG_BARRIER_Y, false)
	GameManager.register_players(player_tabib, player_bahula)

	_build_pixel_art_details()

	proxy_camera.set_map_limits(MAP_WIDTH, MAP_HEIGHT)
	proxy_camera.setup_targets(player_tabib, player_bahula)

	if player_bahula.has_method("setup_companion"):
		player_bahula.setup_companion(player_tabib, FOG_BARRIER_Y, false)

	if quest_pointer.has_method("setup"):
		quest_pointer.setup(player_tabib, player_bahula, patients_container, north_gate, seals_container)

	for enemy in enemies_container.get_children():
		if enemy.has_method("set_target_bahula"):
			enemy.set_target_bahula(player_bahula)

	var house_rects: Array = [
		Rect2(440, 1020, 220, 110),
		Rect2(1060, 1020, 220, 110),
		Rect2(1920, 1020, 220, 110),
		Rect2(2500, 1020, 220, 110),
		Rect2(640, 1510, 220, 110),
		Rect2(2300, 1510, 220, 110),
		Rect2(1330, 1740, 540, 220),
	]
	var road_rects: Array = [
		Rect2(1540, 130, 120, 1910),
		Rect2(360, 900, 2480, 80),
		Rect2(360, 1410, 2480, 80),
		Rect2(580, 980, 80, 430),
		Rect2(2540, 980, 80, 430),
	]
	var courtyard_stone_rects: Array = [
		Rect2(120, 80, 2960, 580),
	]
	game_hud.setup_minimap({
		"minimap_title": "PETA PEDEPOKAN GIRAH (U↑)",
		"minimap_legend": "Hijau:Herbal Merah:Musuh Ungu/Emas:Segel",
		"map_size": Vector2(MAP_WIDTH, MAP_HEIGHT),
		"fog_barrier_y": FOG_BARRIER_Y,
		"safe_bg_color": Color(0.26, 0.38, 0.31, 0.96),
		"danger_bg_color": Color(0.16, 0.11, 0.25, 0.96),
		"river_rect": Rect2(0, 0, 0, 0),
		"landmark_rects": [],
		"house_rects": house_rects,
		"water_rects": [],
		"bridge_rects": [],
		"road_rects": road_rects,
		"bamboo_rects": courtyard_stone_rects,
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

	_flame_time += delta
	for i in range(_brazier_flames.size()):
		var fl: ColorRect = _brazier_flames[i]
		if is_instance_valid(fl):
			var flicker: float = 0.72 + 0.28 * sin(_flame_time * 9.0 + float(i) * 1.7)
			fl.color = Color(1.0, 0.76 * flicker, 0.22, 0.92)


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
	EventBus.feedback_requested.emit("GOOD", "SEMUA PASIEN SUDAH SEMBUH", "6/6 warga Pedepokan Girah telah pulih!")


func _on_all_objectives_cleared() -> void:
	_fog_cleared = true
	if fog_barrier != null:
		fog_barrier.set_deferred("collision_layer", 0)
	if fog_strip_outer != null:
		fog_strip_outer.color = Color(0.24, 0.62, 0.36, 0.32)
	if fog_strip_core != null:
		fog_strip_core.color = Color(0.45, 0.94, 0.58, 0.48)
	if fog_label != null:
		fog_label.text = "~~~~~  3/3 SEGEL RUNTUH & 6/6 WARGA PULIH — GERBANG MENUJU STAGE 4 TERBUKA!  ~~~~~"
		fog_label.modulate = Color(0.82, 1.0, 0.85)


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
			"GERBANG BATU BERKABUT PEKAT!",
			"Pelataran utara dijaga Murid Teluh Girah & Roh Penjaga Lipyakara! Tekan [Tab] untuk menugaskan Mpu Bahula menonaktifkan Batu Segel."
		)


func _build_pixel_art_details() -> void:
	if map_visuals == null:
		return
	var pixel_layer: Node2D = Node2D.new()
	pixel_layer.name = "PixelArtDecor"
	pixel_layer.z_index = 1
	map_visuals.add_child(pixel_layer)

	# Ubin batu piksel di Pelataran Pedepokan Utara (gaya 2D Pixel Art)
	for gx in range(180, 3020, 140):
		for gy in range(100, 650, 110):
			var even_tile: bool = ((gx / 140) + (gy / 110)) % 2 == 0
			var tile: ColorRect = ColorRect.new()
			tile.position = Vector2(float(gx), float(gy))
			tile.size = Vector2(104, 68)
			tile.color = Color(0.18, 0.14, 0.27, 0.52) if even_tile else Color(0.14, 0.11, 0.22, 0.45)
			pixel_layer.add_child(tile)

	# Batu setapak piksel di Lorong Tersembunyi Zona Aman
	for rx in range(390, 2820, 90):
		for ry in [918.0, 1428.0]:
			var step_tile: ColorRect = ColorRect.new()
			step_tile.position = Vector2(float(rx), ry)
			step_tile.size = Vector2(56, 44)
			step_tile.color = Color(0.54, 0.50, 0.42, 0.55)
			pixel_layer.add_child(step_tile)

	# Obor penjaga bergaya pixel art di gerbang & posko
	var brazier_positions: Array[Vector2] = [
		Vector2(1490, 645),
		Vector2(1710, 645),
		Vector2(1490, 775),
		Vector2(1710, 775),
		Vector2(1380, 1770),
		Vector2(1820, 1770),
		Vector2(1490, 1055),
		Vector2(1710, 1055),
	]
	for bp in brazier_positions:
		var stand: ColorRect = ColorRect.new()
		stand.position = bp - Vector2(12, 12)
		stand.size = Vector2(24, 24)
		stand.color = Color(0.28, 0.22, 0.2, 1.0)
		pixel_layer.add_child(stand)

		var ember: ColorRect = ColorRect.new()
		ember.position = bp - Vector2(7, 8)
		ember.size = Vector2(14, 14)
		ember.color = Color(1.0, 0.72, 0.2, 0.95)
		pixel_layer.add_child(ember)
		_brazier_flames.append(ember)
