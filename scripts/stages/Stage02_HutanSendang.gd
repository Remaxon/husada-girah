extends Node2D
## Stage02_HutanSendang — Stage 2: Hutan Bambu & Sendang Girah (3200x2200).
## Selaras dengan GDD & arsitektur terbaru main (Kantong Ekspedisi Bahula, Sprint Shift, Dash RMB):
## - Wabah awal 20%, laju +0.50%/detik (Kuali melambatkan wabah jadi 25%).
## - 5 Warga/Pengungsi sakit (masing-masing 2 gejala termasuk racun_darah, nyeri_kepala, igau_resah).
## - 10 Herbal baru Zona Aman + stok dasar posko, serta Brotowali, Bangle, Biji Pala, dan Kecubung [! TOKSIK] di Utara.
## - Zona Berbahaya Barat Laut (2x Penjaga Rimbun) & Timur Laut (1x Murid Teluh Awal).
## - Posko Alkimia Selatan (Meja Alkimia) + Gerbang Patroli Timur + Gerbang Utara menuju Stage 3.

const MAP_WIDTH: int = 3200
const MAP_HEIGHT: int = 2200
const FOG_BARRIER_Y: float = 682.0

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
@onready var fog_strip_outer: ColorRect = $FogBarrier/FogStripOuter
@onready var fog_strip_core: ColorRect = $FogBarrier/FogStripCore
@onready var fog_label: Label = $FogBarrier/FogLabel
@onready var fog_warning_zone: Area2D = $FogBarrier/FogWarningZone

@onready var game_hud: CanvasLayer = $GameHUD
@onready var alchemy_ui: CanvasLayer = $AlchemyTableUI
@onready var lontar_ui: CanvasLayer = $LontarUsadaUI

var _fog_warn_cooldown: float = 0.0
var _fog_cleared: bool = false


func _ready() -> void:
	var patient_count: int = patients_container.get_child_count()
	# Stage 2 (GDD Bagian 4.5): Wabah awal 20%, laju +0.50%/detik
	GameManager.reset_for_stage(2, 20.0, 0.50, patient_count)
	GameManager.set_safe_zone_bounds(700.0, false)
	GameManager.register_players(player_tabib, player_bahula)

	proxy_camera.set_map_limits(MAP_WIDTH, MAP_HEIGHT)
	proxy_camera.setup_targets(player_tabib, player_bahula)

	if player_bahula.has_method("setup_companion"):
		player_bahula.setup_companion(player_tabib, FOG_BARRIER_Y, false)

	if quest_pointer.has_method("setup"):
		quest_pointer.setup(player_tabib, player_bahula, patients_container, north_gate)

	for enemy in enemies_container.get_children():
		if enemy.has_method("set_target_bahula"):
			enemy.set_target_bahula(player_bahula)

	var house_rects: Array = [
		Rect2(430, 1070, 180, 110),
		Rect2(1140, 1060, 180, 110),
		Rect2(1860, 1070, 180, 110),
		Rect2(430, 1710, 180, 110),
		Rect2(2040, 1340, 190, 110),
		Rect2(1420, 1740, 360, 140),
	]
	var water_rects: Array = [
		Rect2(2440, 170, 300, 190),
		Rect2(2460, 1020, 360, 360),
	]
	var road_rects: Array = [
		Rect2(1540, 135, 120, 1885),
		Rect2(420, 920, 1960, 80),
		Rect2(420, 1580, 2440, 80),
		Rect2(640, 1000, 80, 580),
		Rect2(2260, 1000, 80, 580),
	]
	var bamboo_rects: Array = [
		Rect2(80, 90, 240, 110),
		Rect2(80, 390, 160, 220),
		Rect2(680, 90, 200, 110),
		Rect2(80, 740, 180, 260),
		Rect2(80, 1380, 180, 250),
	]
	game_hud.setup_minimap({
		"minimap_title": "PETA SENDANG GIRAH (U↑)",
		"minimap_legend": "Hijau:Herbal Merah:Musuh Kuning:Pasien",
		"map_size": Vector2(MAP_WIDTH, MAP_HEIGHT),
		"fog_barrier_y": FOG_BARRIER_Y,
		"safe_bg_color": Color(0.32, 0.56, 0.34, 0.96),
		"danger_bg_color": Color(0.22, 0.14, 0.34, 0.96),
		"house_rects": house_rects,
		"water_rects": water_rects,
		"bridge_rects": [],
		"road_rects": road_rects,
		"bamboo_rects": bamboo_rects,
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

	EventBus.feedback_requested.emit(
		"INFO",
		"STAGE 2: HUTAN BAMBU & SENDANG GIRAH (WABAH 20%)",
		"5 Pengungsi menderita gejala baru (Racun Darah, Nyeri Kepala, Igau Resah)! Racik di Meja Alkimia [E] / Kuali [R] (Wabah melambat 25%). Tekan [Tab] tugaskan Mpu Bahula ke utara (Shift: Sprint, Klik Kanan: Dash), lalu bawa pulang Kantong Bahula untuk setor!"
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
		fog_barrier.set_deferred("collision_layer", 0)
	if fog_strip_outer != null:
		fog_strip_outer.color = Color(0.24, 0.62, 0.36, 0.32)
	if fog_strip_core != null:
		fog_strip_core.color = Color(0.45, 0.94, 0.58, 0.48)
	if fog_label != null:
		fog_label.text = "~~~~~  KABUT HUTAN MEREDA — JALAN MENUJU GERBANG UTARA (STAGE 3) TERBUKA!  ~~~~~"
		fog_label.modulate = Color(0.82, 1.0, 0.85)


func _on_retry_stage() -> void:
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
			"BATAS KABUT TELUH!",
			"Rumpun bambu barat laut dan tepi sendang berkabut terlalu berbahaya bagi Tabib Wira! Tekan [Tab] untuk menugaskan Mpu Bahula."
		)
