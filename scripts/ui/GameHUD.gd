extends CanvasLayer

@export var use_lontar_style := false
const LONTAR_STYLE = preload("res://scripts/ui/LontarStyle.gd")

const HERB_ICON = preload("res://scripts/ui/HerbIcon.gd")
## GameHUD — HUD Adaptif 2 Mode (Tabib Wira vs Mpu Bahula), Wabah Meter, Skor,
## Minimap Ringkas pojok kanan atas, Panel Inventory (item permanen Buku Lontar Usada [L] & Kuali Racik [R]),
## Slot Ramuan Siap Pakai, Catatan Diagnosa, Popup Umpan Balik Instan, serta Pause & Win/Lose Overlay.

signal lontar_button_pressed()
signal cauldron_button_pressed()
signal switch_button_pressed()
signal pause_button_pressed()
signal retry_stage_requested()
signal simulate_patient_requested()
signal boss_sim_pillars_requested()
signal boss_sim_phase_requested()

const MinimapControlScript = preload("res://scripts/ui/MinimapControl.gd")
const PortraitControlScript = preload("res://scripts/ui/CharacterPortraitControl.gd")
const WorldRouteMapScript = preload("res://scripts/ui/WorldRouteMapControl.gd")

var _char_panel: PanelContainer
var _char_portrait: Control
var _char_name_label: Label
var _char_controls_label: Label
var _bahula_hp_bar: ProgressBar
var _bahula_hp_label: Label
var _dash_status_label: Label
var _bahula_pouch_label: Label

var _plague_label: Label
var _plague_bar: ProgressBar
var _plague_bar_fill_style: StyleBoxFlat
var _patient_counter_label: Label
var _seal_counter_label: Label

var _score_label: Label
var _streak_label: Label
var _streak_badge: PanelContainer
var _seal_hud_btn: Button
var _seal_mission_strip: PanelContainer
var _seal_compact_pill: PanelContainer
var _seal_compact_btn: Button
var _seal_strip_expanded: bool = false
var _seal_strip_badges: Array[PanelContainer] = []
var _seal_strip_labels: Array[Label] = []
var _seal_rate_label: Label
var _sim_bar: PanelContainer

var _boss_strip: PanelContainer
var _boss_compact_pill: PanelContainer
var _boss_compact_btn: Button
var _boss_strip_expanded: bool = false
var _boss_phase_label: Label
var _boss_shield_badge: PanelContainer
var _boss_shield_label: Label
var _boss_tags_label: Label
var _boss_sim_bar: PanelContainer

var _minimap_title_label: Label
var _minimap_legend_label: Label
var _minimap_control: Control
var _diag_list_vbox: VBoxContainer
var _prompt_panel: PanelContainer
var _prompt_label: Label

var _feedback_panel: PanelContainer
var _feedback_title_label: Label
var _feedback_msg_label: Label
var _feedback_timer: float = 0.0

var _herbs_flow: HFlowContainer
var _potions_hbox: HBoxContainer

var _pause_overlay: Control
var _pause_retry_btn: Button
var _pause_stage1_btn: Button
var _pause_stage2_btn: Button
var _pause_stage3_btn: Button
var _pause_stage4_btn: Button
var _bharada_dialog_overlay: Control
var _bharada_dialog_label: Label
var _bharada_page_label: Label
var _bharada_next_btn: Button
var _bharada_page_idx: int = 0
const BHARADA_DIALOG_PAGES: Array[String] = [
	"\"Tabib Wira, Mpu Bahula... aku menyusul dari Desa Girah dengan membawa Prasasti & Gulungan Mantra titipan Mpu Bharada dari Lemah Tulis. Lingkaran mantra di serambi selatan ini akan melindungi kalian saat meracik obat.\"",
	"\"Aku mohon... jangan bunuh ibuku. Amarahnya kini dikuasai Kitab Lipyakara. Tugaskan Mpu Bahula [Tab] untuk berduel langsung menebas Calon Arang di aula gua hingga Bilah Amarahnya kosong dan ia tersungkur (Stagger)!\"",
	"\"Begitu ibuku tersungkur, kabut pemisah aula akan PADAM selama 20 detik! Segera tekan [Tab] kembali ke Tabib Wira, berlari masuk ke aula mendekati ibuku, lalu tekan [E] untuk melempar Penawar Suci racikan [R] hingga kutukannya luruh dan ia sadar kembali!\""
]
var _epilog_overlay: Control
var _epilog_text_label: Label
var _epilog_page_label: Label
var _epilog_next_btn: Button
var _epilog_page_idx: int = 0
const EPILOG_PAGES: Array[String] = [
	"Fajar keemasan menyingsing di atas Gua Altar Dewi Durga. Penawar Suci yang dilemparkan Tabib Wira setelah duel tangguh Mpu Bahula meluruhkan amarah Kitab Lipyakara. Calon Arang bersimpuh sadar dan bertobat dalam pelukan Ratna Manggali — kabut kelam sirna dari seluruh penjuru Desa Girah.",
	"Di balai desa yang kembali tenang, Prabu Airlangga dan Mpu Bharada menyambut kepulangan utusan mereka bersama Ratna Manggali. Kemenangan tanpa pertumpahan darah sia-sia ini menegaskan nilai Rwa Bhineda serta melestarikan ilmu Usada Nusantara—dari jamu empon-empon, detoks Kecubung, hingga Wijaya Kusuma—sebagai warisan luhur penyelamat kehidupan.",
	"TAMAT — HUSADA GIRAH (Kisah Calon Arang, Abad ke-11 • Gurah, Kediri).\n\nSelamat! Seluruh 4 Stage telah dituntaskan. Terus lestarikan pengetahuan tanaman obat Nusantara dan kearifan budaya Indonesia!"
]
var _seal_detail_overlay: Control
var _seal_detail_cards_vbox: VBoxContainer
var _seal_detail_rate_label: Label
var _inventory_overlay: Control
var _inventory_list_vbox: VBoxContainer
var _inventory_hint_label: Label
var _end_icon: TextureRect
var _end_frame: PanelContainer
var _feedback_icon: TextureRect
var _ratna_dialog_overlay: Control
var _ratna_dialog_label: Label
var _ratna_page_label: Label
var _ratna_next_btn: Button
var _ratna_page_idx: int = 0
const RATNA_DIALOG_PAGES: Array[String] = [
	"\"Bahula, Tabib Wira... tiga batu segel di pelataran batu utara itu menjadi sumber kutukan yang menyelimuti Desa Girah dan mengunci Mulut Gua Kala Gandamayu menuju Gua Altar Dewi Durga tempat ibuku bersemayam.\"",
	"\"Setiap Batu Segel Lipyakara yang kamu padamkan (ungu -> emas/hijau) akan memperlambat laju Wabah Meter secara permanen! Namun waspadai Murid Teluh Girah dengan proyektil kabut kembarnya serta Roh Penjaga Lipyakara di ngarai mulut gua yang menyala kuning sebelum menerjang lurus.\"",
	"\"Warga yang terbelenggu Kutukan Kabut membutuhkan gabungan [Penawar Racun / detoks] dan herbal sakral [Penawar Suci / suci_teluh] seperti Daun Bidara, Kayu Cendana, dan Bunga Kenanga — dibantu Temu Putih, Pasak Bumi, atau Kulit Pule. Hati-hati terhadap Biji Kecubung yang beracun!\""
]
var _end_overlay: Control
var _end_title_label: Label
var _end_stars_label: Label
var _end_route_map: Control
var _end_body_label: Label
var _end_primary_btn: Button
var _end_secondary_btn: Button
var _end_primary_action: String = "retry"
var _end_secondary_action: String = "retry"

# Elemen HUD minimalis & menu lipat (Stage 1 / mode lontar)
var _stage3d_ctrl: Node = null
var _mini_panel: PanelContainer = null
var _diag_drawer: PanelContainer = null
var _hamburger_drawer: PanelContainer = null
var _diag_toggle_btn: Button = null
var _map_toggle_btn: Button = null
var _menu_toggle_btn: Button = null
var _controls_sub_box: VBoxContainer = null
var _controls_sub_btn: Button = null
var _cam3d_sub_root: VBoxContainer = null
var _cam3d_sub_box: VBoxContainer = null
var _cam3d_sub_btn: Button = null
var _cam_preset_btns: Array[Button] = []
var _cam_wasd_btn: Button = null
var _cam_persp_btn: Button = null
var _cam_ink_btn: Button = null
var _log_list_vbox: VBoxContainer = null
var _recent_messages: Array[Dictionary] = []
var _unread_messages: int = 0
var _diag_drawer_open: bool = false
var _hamburger_open: bool = false
var _minimap_open: bool = true
var _controls_expanded: bool = false
var _cam3d_expanded: bool = false
const UI_ART_DIR := "res://assets/stage1_3d/ui/"


func _ready() -> void:
	_build_hud()
	_connect_signals()
	_refresh_all()


func attach_stage3d_controller(ctrl: Node) -> void:
	_stage3d_ctrl = ctrl
	if _cam3d_sub_root != null:
		_cam3d_sub_root.visible = (_stage3d_ctrl != null)
	_refresh_cam3d_menu_buttons()


func set_drawers_state(menu_open: bool, diag_open: bool, map_open: bool, ctrl_exp: bool = false, cam_exp: bool = false) -> void:
	_hamburger_open = menu_open
	_diag_drawer_open = diag_open
	_minimap_open = map_open
	_controls_expanded = ctrl_exp
	_cam3d_expanded = cam_exp
	if _diag_drawer_open:
		_unread_messages = 0
	_sync_minimal_drawers()


func _load_ui_tex(fname: String) -> Texture2D:
	var p: String = UI_ART_DIR + fname
	return load(p) as Texture2D if ResourceLoader.exists(p, "Texture2D") else null


func _make_9slice(fname: String, margin: float, pad_h: float, pad_v: float, fallback_bg: Color, fallback_border: Color) -> StyleBox:
	var tex: Texture2D = _load_ui_tex(fname)
	if tex != null:
		var sb := StyleBoxTexture.new()
		sb.texture = tex
		for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
			sb.set_texture_margin(side, margin)
			sb.set_content_margin(side, pad_h if side in [SIDE_LEFT, SIDE_RIGHT] else pad_v)
		return sb
	return _make_box(fallback_bg, fallback_border, 2, 8)


func setup_minimap(config: Dictionary) -> void:
	if _minimap_title_label != null and config.has("minimap_title"):
		_minimap_title_label.text = String(config["minimap_title"])
	if _minimap_legend_label != null and config.has("minimap_legend"):
		_minimap_legend_label.text = String(config["minimap_legend"])
	if _minimap_control != null and _minimap_control.has_method("setup_minimap"):
		_minimap_control.setup_minimap(config)


func _process(delta: float) -> void:
	if _feedback_timer > 0.0:
		_feedback_timer -= delta
		if _feedback_timer <= 0.0 and _feedback_panel != null:
			_feedback_panel.visible = false


func _connect_signals() -> void:
	EventBus.active_character_changed.connect(_on_character_changed)
	EventBus.plague_meter_updated.connect(_on_plague_updated)
	EventBus.score_updated.connect(_on_score_updated)
	EventBus.herb_inventory_changed.connect(_refresh_inventory)
	EventBus.bahula_pouch_changed.connect(_on_bahula_pouch_changed)
	EventBus.ready_potions_changed.connect(_refresh_potions)
	EventBus.patient_diagnosed.connect(_on_patient_diagnosed)
	EventBus.patient_cured.connect(_on_patient_cured)
	EventBus.all_patients_cured.connect(_on_all_patients_cured)
	EventBus.seal_state_changed.connect(_on_seal_state_changed)
	EventBus.seal_panel_requested.connect(open_seal_detail_modal)
	EventBus.inventory_panel_requested.connect(open_inventory_modal)
	EventBus.ratna_dialog_requested.connect(open_ratna_dialog)
	EventBus.boss_phase_changed.connect(_on_boss_phase_changed)
	EventBus.boss_shield_state_changed.connect(_on_boss_shield_state_changed)
	EventBus.boss_resolve_changed.connect(_on_boss_resolve_changed)
	EventBus.boss_phase_broken.connect(_on_boss_phase_broken)
	EventBus.bharada_briefing_requested.connect(open_stage4_ratna_dialog)
	EventBus.stage4_ratna_briefing_requested.connect(open_stage4_ratna_dialog)
	EventBus.epilog_requested.connect(open_epilog_overlay)
	EventBus.interaction_prompt_changed.connect(_on_prompt_changed)
	EventBus.feedback_requested.connect(_on_feedback_requested)
	EventBus.bahula_hp_changed.connect(_on_bahula_hp_changed)
	EventBus.bahula_dash_cooldown_updated.connect(_on_dash_cd_updated)
	EventBus.bahula_retreat_cooldown_updated.connect(_on_retreat_cd_updated)
	EventBus.stage_reset.connect(_on_stage_reset)
	EventBus.stage_won.connect(_on_stage_won)
	EventBus.stage_lost.connect(_on_stage_lost)


func set_pause_overlay_visible(is_open: bool) -> void:
	if _pause_overlay != null:
		_pause_overlay.visible = is_open
	if is_open:
		_refresh_pause_buttons()


func is_pause_overlay_visible() -> bool:
	return _pause_overlay != null and _pause_overlay.visible


func is_submodal_open() -> bool:
	return (
		(_seal_detail_overlay != null and _seal_detail_overlay.visible)
		or (_inventory_overlay != null and _inventory_overlay.visible)
		or (_ratna_dialog_overlay != null and _ratna_dialog_overlay.visible)
		or (_bharada_dialog_overlay != null and _bharada_dialog_overlay.visible)
		or (_epilog_overlay != null and _epilog_overlay.visible)
	)


func close_active_submodal() -> void:
	close_seal_detail_modal()
	close_inventory_modal()
	close_ratna_dialog()
	close_bharada_dialog()
	close_epilog_overlay()


func _on_stage_reset(_stage_number: int) -> void:
	_refresh_all()


func _refresh_all() -> void:
	_on_character_changed(GameManager.active_character)
	_on_plague_updated(GameManager.plague_meter, GameManager.is_plague_paused())
	_on_score_updated(ScoreManager.total_score, 0, ScoreManager.current_streak, "")
	_on_bahula_hp_changed(GameManager.bahula_hp, GameManager.bahula_max_hp)
	_on_bahula_pouch_changed(GameManager.get_bahula_pouch_total(), GameManager.bahula_expedition_pouch)
	_on_patient_cured("", GameManager.cured_patients, GameManager.total_patients)
	_refresh_seal_hud()
	_refresh_boss_hud()
	_refresh_inventory()
	_refresh_potions()
	_refresh_diagnosis_panel()
	_refresh_pause_buttons()


func _build_hud() -> void:
	var root: Control = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	if use_lontar_style:
		_build_minimal_lontar_hud(root)
		return

	# ===================== TOP BAR (Memberi ruang bagi Minimap di Pojok Kanan Atas) =====================
	var top_hbox: HBoxContainer = HBoxContainer.new()
	top_hbox.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_hbox.offset_left = 12.0
	top_hbox.offset_top = 8.0
	top_hbox.offset_right = -192.0
	top_hbox.offset_bottom = 102.0
	top_hbox.add_theme_constant_override("separation", 10)
	top_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(top_hbox)

	# --- Kiri Atas: Karakter Aktif, HP Bahula & Kantong Ekspedisi Bahula ---
	_char_panel = PanelContainer.new()
	_char_panel.custom_minimum_size = Vector2(445, 0)
	top_hbox.add_child(_char_panel)

	var char_row: HBoxContainer = HBoxContainer.new()
	char_row.add_theme_constant_override("separation", 8)
	_char_panel.add_child(char_row)

	_char_portrait = PortraitControlScript.new()
	_char_portrait.use_lontar_portrait = use_lontar_style
	_char_portrait.custom_minimum_size = Vector2(54, 54)
	_char_portrait.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	char_row.add_child(_char_portrait)

	var char_vbox: VBoxContainer = VBoxContainer.new()
	char_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	char_vbox.add_theme_constant_override("separation", 2)
	char_row.add_child(char_vbox)

	var char_top: HBoxContainer = HBoxContainer.new()
	char_vbox.add_child(char_top)

	_char_name_label = Label.new()
	_char_name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_char_name_label.add_theme_font_size_override("font_size", 14)
	_char_name_label.add_theme_color_override("font_color", Color(1.0, 0.96, 0.85))
	if use_lontar_style:
		LONTAR_STYLE.heading(_char_name_label, 19)
	char_top.add_child(_char_name_label)

	var switch_btn: Button = Button.new()
	switch_btn.text = "[Tab] Ganti"
	switch_btn.focus_mode = Control.FOCUS_NONE
	switch_btn.add_theme_font_size_override("font_size", 11)
	switch_btn.add_theme_stylebox_override("normal", _make_box(Color(0.28, 0.19, 0.11), Color(0.88, 0.72, 0.22), 1, 5))
	switch_btn.pressed.connect(func() -> void: switch_button_pressed.emit())
	char_top.add_child(switch_btn)

	_char_controls_label = Label.new()
	_char_controls_label.add_theme_font_size_override("font_size", 11)
	_char_controls_label.add_theme_color_override("font_color", Color(0.92, 0.9, 0.8))
	char_vbox.add_child(_char_controls_label)

	var hp_hbox: HBoxContainer = HBoxContainer.new()
	hp_hbox.add_theme_constant_override("separation", 6)
	char_vbox.add_child(hp_hbox)

	_bahula_hp_label = Label.new()
	_bahula_hp_label.text = "HP Bahula: 100/100"
	_bahula_hp_label.add_theme_font_size_override("font_size", 11)
	_bahula_hp_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.82))
	hp_hbox.add_child(_bahula_hp_label)

	_bahula_hp_bar = ProgressBar.new()
	_bahula_hp_bar.custom_minimum_size = Vector2(105, 13)
	_bahula_hp_bar.max_value = 100.0
	_bahula_hp_bar.value = 100.0
	_bahula_hp_bar.show_percentage = false
	_bahula_hp_bar.add_theme_stylebox_override("background", _make_box(Color(0.18, 0.08, 0.08), Color(0.45, 0.2, 0.2), 1, 4))
	_bahula_hp_bar.add_theme_stylebox_override("fill", _make_box(Color(0.82, 0.24, 0.2), Color(1.0, 0.55, 0.4), 0, 4))
	hp_hbox.add_child(_bahula_hp_bar)

	_dash_status_label = Label.new()
	_dash_status_label.text = "Shift: Sprint 1.5x"
	_dash_status_label.add_theme_font_size_override("font_size", 11)
	_dash_status_label.add_theme_color_override("font_color", Color(0.98, 0.88, 0.45))
	hp_hbox.add_child(_dash_status_label)

	_bahula_pouch_label = Label.new()
	_bahula_pouch_label.text = "Kantong Bahula: 0 bahan"
	_bahula_pouch_label.add_theme_font_size_override("font_size", 11)
	_bahula_pouch_label.add_theme_color_override("font_color", Color(0.84, 0.94, 0.82))
	char_vbox.add_child(_bahula_pouch_label)

	# --- Tengah Atas: Wabah Meter & Pasien ---
	var center_panel: PanelContainer = PanelContainer.new()
	center_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center_panel.add_theme_stylebox_override("panel", _make_box(Color(0.17, 0.11, 0.08, 0.92), Color(0.83, 0.63, 0.09), 2, 8))
	if use_lontar_style:
		center_panel.add_theme_stylebox_override("panel", LONTAR_STYLE.frame("kayu", 9, 6))
	top_hbox.add_child(center_panel)

	var center_vbox: VBoxContainer = VBoxContainer.new()
	center_vbox.add_theme_constant_override("separation", 4)
	center_panel.add_child(center_vbox)

	var plague_top: HBoxContainer = HBoxContainer.new()
	center_vbox.add_child(plague_top)

	_plague_label = Label.new()
	_plague_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_plague_label.add_theme_font_size_override("font_size", 13)
	_plague_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.72))
	plague_top.add_child(_plague_label)

	_patient_counter_label = Label.new()
	_patient_counter_label.add_theme_font_size_override("font_size", 13)
	_patient_counter_label.add_theme_color_override("font_color", Color(0.68, 0.96, 0.72))
	plague_top.add_child(_patient_counter_label)

	_seal_counter_label = Label.new()
	_seal_counter_label.visible = false
	_seal_counter_label.add_theme_font_size_override("font_size", 13)
	_seal_counter_label.add_theme_color_override("font_color", Color(0.88, 0.68, 1.0))
	plague_top.add_child(_seal_counter_label)

	_plague_bar = ProgressBar.new()
	_plague_bar.custom_minimum_size = Vector2(0, 20)
	_plague_bar.max_value = 100.0
	_plague_bar.value = 10.0
	_plague_bar.show_percentage = false
	_plague_bar.add_theme_stylebox_override("background", _make_box(Color(0.12, 0.07, 0.14), Color(0.45, 0.3, 0.5), 1, 5))
	_plague_bar_fill_style = _make_box(Color(0.24, 0.65, 0.36), Color(0.6, 0.95, 0.68), 0, 5)
	_plague_bar.add_theme_stylebox_override("fill", _plague_bar_fill_style)
	center_vbox.add_child(_plague_bar)

	# --- Kanan Tengah-Atas: Skor, Streak & Pintasan Utilitas (Gaya Lontar Minimalis) ---
	var right_panel: PanelContainer = PanelContainer.new()
	right_panel.custom_minimum_size = Vector2(246, 0)
	right_panel.add_theme_stylebox_override("panel", _make_box(Color(0.17, 0.11, 0.08, 0.92), Color(0.83, 0.63, 0.09), 2, 8))
	if use_lontar_style:
		right_panel.add_theme_stylebox_override("panel", LONTAR_STYLE.frame("kayu", 15, 10))
	top_hbox.add_child(right_panel)

	var right_vbox: VBoxContainer = VBoxContainer.new()
	right_vbox.add_theme_constant_override("separation", 5)
	right_panel.add_child(right_vbox)

	var score_row: HBoxContainer = HBoxContainer.new()
	score_row.add_theme_constant_override("separation", 6)
	score_row.alignment = BoxContainer.ALIGNMENT_CENTER
	right_vbox.add_child(score_row)

	var score_pair: HBoxContainer = HBoxContainer.new()
	score_pair.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	score_pair.add_theme_constant_override("separation", 6)
	score_row.add_child(score_pair)

	var score_cap: Label = Label.new()
	score_cap.text = "SKOR"
	score_cap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	score_cap.add_theme_font_size_override("font_size", 10)
	score_cap.add_theme_color_override("font_color", Color(0.79, 0.71, 0.54))
	score_pair.add_child(score_cap)

	_score_label = Label.new()
	_score_label.text = "0"
	_score_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if use_lontar_style:
		LONTAR_STYLE.heading(_score_label, 21, Color(0.98, 0.87, 0.46))
	else:
		_score_label.add_theme_font_size_override("font_size", 18)
		_score_label.add_theme_color_override("font_color", Color(0.98, 0.86, 0.38))
	score_pair.add_child(_score_label)

	_streak_badge = PanelContainer.new()
	_streak_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var streak_sb: StyleBoxFlat = _make_box(Color(0.16, 0.14, 0.11, 0.92), Color(0.62, 0.54, 0.36, 0.72), 1, 6)
	streak_sb.content_margin_left = 8
	streak_sb.content_margin_right = 8
	streak_sb.content_margin_top = 2
	streak_sb.content_margin_bottom = 2
	_streak_badge.add_theme_stylebox_override("panel", streak_sb)
	score_row.add_child(_streak_badge)

	_streak_label = Label.new()
	_streak_label.text = "Streak 0x"
	_streak_label.add_theme_font_size_override("font_size", 11)
	_streak_label.add_theme_color_override("font_color", Color(0.84, 0.80, 0.68))
	_streak_badge.add_child(_streak_label)

	var score_sep: ColorRect = ColorRect.new()
	score_sep.custom_minimum_size = Vector2(0, 1)
	score_sep.color = Color(0.85, 0.72, 0.42, 0.28)
	score_sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right_vbox.add_child(score_sep)

	var util_row: HBoxContainer = HBoxContainer.new()
	util_row.add_theme_constant_override("separation", 6)
	right_vbox.add_child(util_row)

	var inv_btn: Button = _make_lontar_util_btn(
		"Kantong [I]",
		Color(0.18, 0.23, 0.16, 0.96),
		Color(0.64, 0.72, 0.46, 0.9),
		"imunitas"
	)
	inv_btn.pressed.connect(open_inventory_modal)
	util_row.add_child(inv_btn)

	_seal_hud_btn = _make_lontar_util_btn(
		"[M] Segel",
		Color(0.24, 0.14, 0.28, 0.96),
		Color(0.76, 0.56, 0.88, 0.92),
		"segel_durga"
	)
	_seal_hud_btn.visible = false
	_seal_hud_btn.pressed.connect(open_seal_detail_modal)
	util_row.add_child(_seal_hud_btn)

	var pause_btn: Button = _make_lontar_util_btn(
		"Jeda [Esc]",
		Color(0.24, 0.17, 0.12, 0.96),
		Color(0.76, 0.62, 0.36, 0.9),
		"jeda"
	)
	pause_btn.pressed.connect(func() -> void: pause_button_pressed.emit())
	util_row.add_child(pause_btn)

	# ===================== POJOK KANAN ATAS: MINIMAP RINGKAS (DESA + HUTAN 4x) =====================
	var mini_panel: PanelContainer = PanelContainer.new()
	mini_panel.anchor_left = 1.0
	mini_panel.anchor_right = 1.0
	mini_panel.offset_left = -182.0
	mini_panel.offset_top = 8.0
	mini_panel.offset_right = -10.0
	mini_panel.offset_bottom = 242.0
	mini_panel.add_theme_stylebox_override("panel", _make_box(Color(0.15, 0.1, 0.07, 0.94), Color(0.83, 0.63, 0.09), 2, 8))
	if use_lontar_style:
		mini_panel.add_theme_stylebox_override("panel", LONTAR_STYLE.frame("kayu", 9, 6))
	root.add_child(mini_panel)

	var mini_vbox: VBoxContainer = VBoxContainer.new()
	mini_vbox.add_theme_constant_override("separation", 3)
	mini_panel.add_child(mini_vbox)

	_minimap_title_label = Label.new()
	_minimap_title_label.text = "PETA GIRAH & HUTAN (U↑)"
	_minimap_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_minimap_title_label.add_theme_font_size_override("font_size", 10)
	_minimap_title_label.add_theme_color_override("font_color", Color(0.98, 0.88, 0.52))
	mini_vbox.add_child(_minimap_title_label)

	_minimap_control = MinimapControlScript.new()
	_minimap_control.use_lontar_style = use_lontar_style
	_minimap_control.custom_minimum_size = Vector2(152, 186)
	_minimap_control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_minimap_control.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mini_vbox.add_child(_minimap_control)

	_minimap_legend_label = Label.new()
	_minimap_legend_label.text = "Hijau:Herbal Merah:Buas Kuning:Warga"
	_minimap_legend_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_minimap_legend_label.add_theme_font_size_override("font_size", 8)
	_minimap_legend_label.add_theme_color_override("font_color", Color(0.88, 0.84, 0.72))
	mini_vbox.add_child(_minimap_legend_label)
	if use_lontar_style:
		LONTAR_STYLE.heading(_minimap_title_label, 13)
		_minimap_title_label.text = "Girah   ↑ U"
		_minimap_legend_label.text = "◆ Warga   • Herbal   ▲ Hewan"
		_minimap_legend_label.add_theme_font_size_override("font_size", 10)

	# ===================== PANEL CATATAN DIAGNOSA (DI BAWAH MINIMAP) =====================
	var diag_panel: PanelContainer = PanelContainer.new()
	diag_panel.anchor_left = 1.0
	diag_panel.anchor_right = 1.0
	diag_panel.offset_left = -266.0
	diag_panel.offset_top = 248.0
	diag_panel.offset_right = -10.0
	diag_panel.offset_bottom = 446.0
	diag_panel.add_theme_stylebox_override("panel", _make_box(Color(0.16, 0.1, 0.07, 0.86), Color(0.68, 0.5, 0.22), 2, 8))
	if use_lontar_style:
		diag_panel.add_theme_stylebox_override("panel", LONTAR_STYLE.frame("kayu", 9, 6))
		diag_panel.offset_left = -283
		diag_panel.offset_bottom = 367
	root.add_child(diag_panel)

	var diag_root: VBoxContainer = VBoxContainer.new()
	diag_root.add_theme_constant_override("separation", 4)
	diag_panel.add_child(diag_root)

	var diag_hdr: Label = Label.new()
	diag_hdr.text = "CATATAN DIAGNOSA WARGA"
	diag_hdr.add_theme_font_size_override("font_size", 11)
	diag_hdr.add_theme_color_override("font_color", Color(0.96, 0.84, 0.48))
	diag_root.add_child(diag_hdr)
	if use_lontar_style:
		LONTAR_STYLE.heading(diag_hdr, 15)
		diag_hdr.text = "Catatan diagnosis"

	var diag_scroll: ScrollContainer = ScrollContainer.new()
	diag_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	diag_root.add_child(diag_scroll)

	_diag_list_vbox = VBoxContainer.new()
	_diag_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_diag_list_vbox.add_theme_constant_override("separation", 5)
	diag_scroll.add_child(_diag_list_vbox)

	# ===================== PROMPT INTERAKSI =====================
	_prompt_panel = PanelContainer.new()
	_prompt_panel.anchor_left = 0.5
	_prompt_panel.anchor_right = 0.5
	_prompt_panel.anchor_top = 1.0
	_prompt_panel.anchor_bottom = 1.0
	_prompt_panel.offset_left = -290.0
	_prompt_panel.offset_right = 290.0
	_prompt_panel.offset_top = -152.0
	_prompt_panel.offset_bottom = -114.0
	_prompt_panel.visible = false
	_prompt_panel.add_theme_stylebox_override("panel", _make_box(Color(0.14, 0.09, 0.05, 0.92), Color(0.92, 0.74, 0.22), 2, 8))
	if use_lontar_style:
		_prompt_panel.offset_left = -334
		_prompt_panel.offset_right = 334
		_prompt_panel.offset_top = -145
		_prompt_panel.offset_bottom = -94
		_prompt_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_prompt_panel.add_theme_stylebox_override("panel", LONTAR_STYLE.frame("kayu", 14, 6))
	root.add_child(_prompt_panel)

	_prompt_label = Label.new()
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_prompt_label.add_theme_font_size_override("font_size", 13)
	_prompt_label.add_theme_color_override("font_color", Color(1.0, 0.96, 0.82))
	if use_lontar_style:
		_prompt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_prompt_label.add_theme_font_size_override("font_size", 16)
		_prompt_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt_panel.add_child(_prompt_label)

	# ===================== POPUP UMPAN BALIK INSTAN =====================
	_feedback_panel = PanelContainer.new()
	_feedback_panel.anchor_left = 0.5
	_feedback_panel.anchor_right = 0.5
	_feedback_panel.anchor_top = 1.0
	_feedback_panel.anchor_bottom = 1.0
	_feedback_panel.offset_left = -395.0
	_feedback_panel.offset_right = 395.0
	_feedback_panel.offset_top = -246.0
	_feedback_panel.offset_bottom = -158.0
	_feedback_panel.visible = false
	if use_lontar_style:
		_feedback_panel.anchor_left = 1
		_feedback_panel.anchor_right = 1
		_feedback_panel.anchor_top = 0
		_feedback_panel.anchor_bottom = 0
		_feedback_panel.offset_left = -283
		_feedback_panel.offset_right = -10
		_feedback_panel.offset_top = 376
		_feedback_panel.offset_bottom = 621
	root.add_child(_feedback_panel)

	var fb_hbox: HBoxContainer = HBoxContainer.new()
	fb_hbox.add_theme_constant_override("separation", 8)
	_feedback_panel.add_child(fb_hbox)

	var fb_vbox: VBoxContainer = VBoxContainer.new()
	fb_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fb_vbox.add_theme_constant_override("separation", 2)
	if use_lontar_style:
		_feedback_icon = LONTAR_STYLE.icon("buku", 22)
		_feedback_icon.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		fb_hbox.add_child(_feedback_icon)
	fb_hbox.add_child(fb_vbox)

	_feedback_title_label = Label.new()
	_feedback_title_label.add_theme_font_size_override("font_size", 14)
	fb_vbox.add_child(_feedback_title_label)

	_feedback_msg_label = Label.new()
	_feedback_msg_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_feedback_msg_label.add_theme_font_size_override("font_size", 12)
	if use_lontar_style:
		var scroll := ScrollContainer.new()
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_feedback_msg_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_feedback_msg_label.add_theme_font_size_override("font_size", 13)
		_feedback_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		LONTAR_STYLE.heading(_feedback_title_label, 15)
		fb_vbox.add_child(scroll)
		scroll.add_child(_feedback_msg_label)
	else:
		fb_vbox.add_child(_feedback_msg_label)

	var fb_close: Button = Button.new()
	fb_close.text = "x"
	fb_close.custom_minimum_size = Vector2(28, 28)
	fb_close.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	fb_close.focus_mode = Control.FOCUS_NONE
	fb_close.pressed.connect(func() -> void: _feedback_panel.visible = false)
	fb_hbox.add_child(fb_close)

	# ===================== PANEL BAWAH: INVENTORY (LONTAR + KUALI PORTABEL + HERBAL + RAMUAN) =====================
	var bottom_panel: PanelContainer = PanelContainer.new()
	bottom_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bottom_panel.offset_left = 12.0
	bottom_panel.offset_right = -12.0
	bottom_panel.offset_top = -106.0
	bottom_panel.offset_bottom = -10.0
	bottom_panel.add_theme_stylebox_override("panel", _make_box(Color(0.16, 0.1, 0.06, 0.94), Color(0.83, 0.63, 0.09), 2, 8))
	if use_lontar_style:
		bottom_panel.add_theme_stylebox_override("panel", LONTAR_STYLE.frame("kayu", 9, 6))
		bottom_panel.offset_top = -86
	root.add_child(bottom_panel)

	var bot_hbox: HBoxContainer = HBoxContainer.new()
	bot_hbox.add_theme_constant_override("separation", 8)
	bottom_panel.add_child(bot_hbox)

	# Item Permanen 1: Buku Lontar Usada (L)
	var lontar_item_btn: Button = Button.new()
	lontar_item_btn.custom_minimum_size = Vector2(152, 0)
	lontar_item_btn.focus_mode = Control.FOCUS_NONE
	lontar_item_btn.text = "BUKU LONTAR\nUSADA (L)\n40 Herbal & Resep"
	lontar_item_btn.add_theme_font_size_override("font_size", 11)
	lontar_item_btn.add_theme_stylebox_override("normal", _make_box(Color(0.36, 0.24, 0.11), Color(0.95, 0.78, 0.22), 2, 7))
	lontar_item_btn.add_theme_color_override("font_color", Color(1.0, 0.94, 0.72))
	lontar_item_btn.pressed.connect(func() -> void: lontar_button_pressed.emit())
	if use_lontar_style:
		lontar_item_btn.text = "Buku Lontar [L]"
		lontar_item_btn.add_theme_font_size_override("font_size", 13)
		LONTAR_STYLE.button_icon(lontar_item_btn, LONTAR_STYLE.glyph("buku"), 24)
	bot_hbox.add_child(lontar_item_btn)

	# Item Permanen 2: Kuali Portabel Tabib Wira (R)
	var cauldron_item_btn: Button = Button.new()
	cauldron_item_btn.custom_minimum_size = Vector2(152, 0)
	cauldron_item_btn.focus_mode = Control.FOCUS_NONE
	cauldron_item_btn.text = "KUALI RACIK (R)\n[Portabel • Kapan Saja]\nRacik 2–3 Herbal"
	cauldron_item_btn.add_theme_font_size_override("font_size", 11)
	cauldron_item_btn.add_theme_stylebox_override("normal", _make_box(Color(0.16, 0.36, 0.32), Color(0.45, 0.9, 0.72), 2, 7))
	cauldron_item_btn.add_theme_color_override("font_color", Color(0.88, 1.0, 0.95))
	cauldron_item_btn.pressed.connect(func() -> void: cauldron_button_pressed.emit())
	if use_lontar_style:
		cauldron_item_btn.text = "Kuali Portabel [R]"
		cauldron_item_btn.add_theme_font_size_override("font_size", 13)
		LONTAR_STYLE.button_icon(cauldron_item_btn, LONTAR_STYLE.glyph("kuali"), 24)
	bot_hbox.add_child(cauldron_item_btn)

	# Kantong Herbal Bersama
	var herbs_vbox: VBoxContainer = VBoxContainer.new()
	herbs_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	herbs_vbox.add_theme_constant_override("separation", 3)
	bot_hbox.add_child(herbs_vbox)

	var herbs_hdr: Label = Label.new()
	herbs_hdr.text = "KANTONG HERBAL BERSAMA (Starter Pack + Panen Ekosistem):"
	herbs_hdr.add_theme_font_size_override("font_size", 11)
	herbs_hdr.add_theme_color_override("font_color", Color(0.92, 0.85, 0.65))
	if use_lontar_style:
		LONTAR_STYLE.heading(herbs_hdr, 14)
		herbs_hdr.text = "Kantong herbal bersama"
	herbs_vbox.add_child(herbs_hdr)

	var herbs_scroll: ScrollContainer = ScrollContainer.new()
	herbs_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	herbs_vbox.add_child(herbs_scroll)

	_herbs_flow = HFlowContainer.new()
	_herbs_flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_herbs_flow.add_theme_constant_override("h_separation", 6)
	_herbs_flow.add_theme_constant_override("v_separation", 4)
	herbs_scroll.add_child(_herbs_flow)

	# Slot Ramuan Siap Pakai (Maks 3)
	var pot_vbox: VBoxContainer = VBoxContainer.new()
	pot_vbox.custom_minimum_size = Vector2(288, 0)
	pot_vbox.add_theme_constant_override("separation", 3)
	bot_hbox.add_child(pot_vbox)

	var pot_hdr: Label = Label.new()
	pot_hdr.text = "RAMUAN SIAP PAKAI (Maks 3 • Beri [E]):"
	pot_hdr.add_theme_font_size_override("font_size", 11)
	pot_hdr.add_theme_color_override("font_color", Color(0.76, 0.96, 0.8))
	if use_lontar_style:
		LONTAR_STYLE.heading(pot_hdr, 14)
		pot_hdr.text = "Ramuan siap pakai [E]"
	pot_vbox.add_child(pot_hdr)

	_potions_hbox = HBoxContainer.new()
	_potions_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_potions_hbox.add_theme_constant_override("separation", 5)
	pot_vbox.add_child(_potions_hbox)

	# ===================== OVERLAY JEDA (PAUSE) & MENANG / KALAH =====================
	_build_seal_mission_strip(root)
	_build_boss_strip(root)
	_build_seal_detail_overlay(root)
	_build_inventory_overlay(root)
	_build_ratna_dialog_overlay(root)
	_build_bharada_dialog_overlay(root)
	_build_epilog_overlay(root)
	_build_pause_overlay(root)
	_build_end_overlay(root)


func _build_minimal_lontar_hud(root: Control) -> void:
	# ===================== 1. KIRI ATAS: KARTU TOKOH RINGKAS =====================
	_char_panel = PanelContainer.new()
	_char_panel.offset_left = 12.0
	_char_panel.offset_top = 10.0
	_char_panel.offset_right = 266.0
	_char_panel.offset_bottom = 72.0
	_char_panel.add_theme_stylebox_override("panel", LONTAR_STYLE.frame("sirih", 9, 6))
	root.add_child(_char_panel)

	var char_row := HBoxContainer.new()
	char_row.add_theme_constant_override("separation", 8)
	_char_panel.add_child(char_row)

	_char_portrait = PortraitControlScript.new()
	_char_portrait.use_lontar_portrait = true
	_char_portrait.custom_minimum_size = Vector2(46, 46)
	_char_portrait.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	char_row.add_child(_char_portrait)

	var char_v := VBoxContainer.new()
	char_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	char_v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	char_v.add_theme_constant_override("separation", 4)
	char_row.add_child(char_v)

	var char_top := HBoxContainer.new()
	char_top.add_theme_constant_override("separation", 6)
	char_v.add_child(char_top)

	_char_name_label = Label.new()
	_char_name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	LONTAR_STYLE.heading(_char_name_label, 16)
	char_top.add_child(_char_name_label)

	var switch_btn := Button.new()
	switch_btn.text = "Tab"
	switch_btn.tooltip_text = "Ganti tokoh aktif [Tab]"
	switch_btn.focus_mode = Control.FOCUS_NONE
	switch_btn.custom_minimum_size = Vector2(40, 22)
	switch_btn.add_theme_font_size_override("font_size", 11)
	_style_min_btn(switch_btn, Color("#3a2819"), Color("#523924"), Color("#d6b260"), Color("#fff3d4"))
	switch_btn.pressed.connect(func() -> void: switch_button_pressed.emit())
	char_top.add_child(switch_btn)

	# Disembunyikan dari layar utama agar minim teks (panduan tombol ada di Menu ≡)
	_char_controls_label = Label.new()
	_char_controls_label.visible = false
	char_v.add_child(_char_controls_label)

	var hp_row := HBoxContainer.new()
	hp_row.add_theme_constant_override("separation", 6)
	char_v.add_child(hp_row)

	_bahula_hp_bar = ProgressBar.new()
	_bahula_hp_bar.custom_minimum_size = Vector2(96, 11)
	_bahula_hp_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_bahula_hp_bar.max_value = 100.0
	_bahula_hp_bar.value = 100.0
	_bahula_hp_bar.show_percentage = false
	_bahula_hp_bar.add_theme_stylebox_override("background", _make_box(Color("#241010"), Color("#63332e"), 1, 4))
	_bahula_hp_bar.add_theme_stylebox_override("fill", _make_box(Color("#d93c34"), Color("#ff8a75"), 0, 4))
	hp_row.add_child(_bahula_hp_bar)

	_bahula_hp_label = Label.new()
	_bahula_hp_label.text = "100"
	_bahula_hp_label.add_theme_font_size_override("font_size", 11)
	_bahula_hp_label.add_theme_color_override("font_color", Color("#f7d5cc"))
	hp_row.add_child(_bahula_hp_label)

	_bahula_pouch_label = Label.new()
	_bahula_pouch_label.visible = false
	_bahula_pouch_label.add_theme_font_size_override("font_size", 11)
	_bahula_pouch_label.add_theme_color_override("font_color", Color("#8ff5a5"))
	hp_row.add_child(_bahula_pouch_label)

	_dash_status_label = Label.new()
	_dash_status_label.visible = false
	_dash_status_label.add_theme_font_size_override("font_size", 10)
	_dash_status_label.add_theme_color_override("font_color", Color("#f5d676"))
	hp_row.add_child(_dash_status_label)

	# ===================== 2. TENGAH ATAS: BILAH WABAH & WARGA RAMPING =====================
	var center_panel := PanelContainer.new()
	center_panel.anchor_left = 0.5
	center_panel.anchor_right = 0.5
	center_panel.offset_left = -152.0
	center_panel.offset_right = 152.0
	center_panel.offset_top = 10.0
	center_panel.offset_bottom = 56.0
	center_panel.add_theme_stylebox_override("panel", LONTAR_STYLE.frame("kayu", 10, 6))
	root.add_child(center_panel)

	var center_v := VBoxContainer.new()
	center_v.add_theme_constant_override("separation", 4)
	center_panel.add_child(center_v)

	var plague_top := HBoxContainer.new()
	plague_top.add_theme_constant_override("separation", 6)
	center_v.add_child(plague_top)

	_plague_label = Label.new()
	_plague_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_plague_label.add_theme_font_size_override("font_size", 12)
	_plague_label.add_theme_color_override("font_color", Color("#f7e7c0"))
	plague_top.add_child(_plague_label)

	_patient_counter_label = Label.new()
	_patient_counter_label.add_theme_font_size_override("font_size", 12)
	_patient_counter_label.add_theme_color_override("font_color", Color("#9ff0aa"))
	plague_top.add_child(_patient_counter_label)

	_seal_counter_label = Label.new()
	_seal_counter_label.visible = false
	_seal_counter_label.add_theme_font_size_override("font_size", 12)
	_seal_counter_label.add_theme_color_override("font_color", Color("#dfa8ff"))
	plague_top.add_child(_seal_counter_label)

	_plague_bar = ProgressBar.new()
	_plague_bar.custom_minimum_size = Vector2(0, 11)
	_plague_bar.max_value = 100.0
	_plague_bar.value = 10.0
	_plague_bar.show_percentage = false
	_plague_bar.add_theme_stylebox_override("background", _make_box(Color("#1d1221"), Color("#63496e"), 1, 4))
	_plague_bar_fill_style = _make_box(Color("#38a65c"), Color("#86e0a0"), 0, 4)
	_plague_bar.add_theme_stylebox_override("fill", _plague_bar_fill_style)
	center_v.add_child(_plague_bar)

	# ===================== 3. KANAN ATAS: SKOR + 3 TOMBOL LIPAT (CATATAN · PETA · MENU ≡) =====================
	var top_right := PanelContainer.new()
	top_right.anchor_left = 1.0
	top_right.anchor_right = 1.0
	top_right.offset_left = -258.0
	top_right.offset_right = -12.0
	top_right.offset_top = 10.0
	top_right.offset_bottom = 52.0
	top_right.add_theme_stylebox_override("panel", LONTAR_STYLE.frame("kayu", 9, 5))
	root.add_child(top_right)

	var tr_row := HBoxContainer.new()
	tr_row.add_theme_constant_override("separation", 6)
	tr_row.alignment = BoxContainer.ALIGNMENT_CENTER
	top_right.add_child(tr_row)

	var score_box := HBoxContainer.new()
	score_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	score_box.add_theme_constant_override("separation", 5)
	tr_row.add_child(score_box)

	_score_label = Label.new()
	_score_label.text = "★ 0"
	LONTAR_STYLE.heading(_score_label, 17, Color("#f7dd88"))
	score_box.add_child(_score_label)

	_streak_badge = PanelContainer.new()
	_streak_badge.visible = false
	_streak_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var st_sb := _make_box(Color("#3b2d12"), Color("#e3be58"), 1, 5)
	st_sb.content_margin_left = 5
	st_sb.content_margin_right = 5
	st_sb.content_margin_top = 1
	st_sb.content_margin_bottom = 1
	_streak_badge.add_theme_stylebox_override("panel", st_sb)
	score_box.add_child(_streak_badge)

	_streak_label = Label.new()
	_streak_label.text = "0x"
	_streak_label.add_theme_font_size_override("font_size", 10)
	_streak_label.add_theme_color_override("font_color", Color("#fff2b5"))
	_streak_badge.add_child(_streak_label)

	_diag_toggle_btn = Button.new()
	_diag_toggle_btn.text = ""
	_diag_toggle_btn.tooltip_text = "Buka/Tutup Catatan Diagnosis & Pesan"
	_diag_toggle_btn.custom_minimum_size = Vector2(36, 28)
	_diag_toggle_btn.focus_mode = Control.FOCUS_NONE
	_diag_toggle_btn.add_theme_font_size_override("font_size", 11)
	LONTAR_STYLE.button_icon(_diag_toggle_btn, LONTAR_STYLE.glyph("buku"), 16)
	_diag_toggle_btn.pressed.connect(func() -> void:
		_diag_drawer_open = not _diag_drawer_open
		if _diag_drawer_open:
			_hamburger_open = false
			_unread_messages = 0
		_sync_minimal_drawers()
	)
	tr_row.add_child(_diag_toggle_btn)

	_map_toggle_btn = Button.new()
	_map_toggle_btn.text = ""
	_map_toggle_btn.tooltip_text = "Tampilkan/Sembunyikan Minimap"
	_map_toggle_btn.custom_minimum_size = Vector2(34, 28)
	_map_toggle_btn.focus_mode = Control.FOCUS_NONE
	LONTAR_STYLE.button_icon(_map_toggle_btn, LONTAR_STYLE.glyph("utara"), 16)
	_map_toggle_btn.pressed.connect(func() -> void:
		_minimap_open = not _minimap_open
		_sync_minimal_drawers()
	)
	tr_row.add_child(_map_toggle_btn)

	_menu_toggle_btn = Button.new()
	_menu_toggle_btn.text = "≡"
	_menu_toggle_btn.tooltip_text = "Menu, Kontrol & Kamera"
	_menu_toggle_btn.custom_minimum_size = Vector2(34, 28)
	_menu_toggle_btn.focus_mode = Control.FOCUS_NONE
	_menu_toggle_btn.add_theme_font_size_override("font_size", 18)
	_menu_toggle_btn.pressed.connect(func() -> void:
		_hamburger_open = not _hamburger_open
		if _hamburger_open:
			_diag_drawer_open = false
		_sync_minimal_drawers()
	)
	tr_row.add_child(_menu_toggle_btn)

	# ===================== 4. MINIMAP RINGKAS (BISA DILIPAT 1 KLIK) =====================
	_mini_panel = PanelContainer.new()
	_mini_panel.anchor_left = 1.0
	_mini_panel.anchor_right = 1.0
	_mini_panel.offset_left = -164.0
	_mini_panel.offset_right = -12.0
	_mini_panel.offset_top = 58.0
	_mini_panel.offset_bottom = 244.0
	_mini_panel.add_theme_stylebox_override("panel", LONTAR_STYLE.frame("kayu", 7, 6))
	root.add_child(_mini_panel)

	var mini_v := VBoxContainer.new()
	mini_v.add_theme_constant_override("separation", 0)
	_mini_panel.add_child(mini_v)

	_minimap_title_label = Label.new()
	_minimap_title_label.visible = false
	mini_v.add_child(_minimap_title_label)

	_minimap_control = MinimapControlScript.new()
	_minimap_control.use_lontar_style = true
	_minimap_control.custom_minimum_size = Vector2(138, 174)
	_minimap_control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_minimap_control.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mini_v.add_child(_minimap_control)

	_minimap_legend_label = Label.new()
	_minimap_legend_label.visible = false
	mini_v.add_child(_minimap_legend_label)

	# ===================== 5. LACI LIPAT: CATATAN DIAGNOSIS & LOG PESAN =====================
	_diag_drawer = PanelContainer.new()
	_diag_drawer.anchor_left = 1.0
	_diag_drawer.anchor_right = 1.0
	_diag_drawer.offset_top = 58.0
	_diag_drawer.offset_bottom = 398.0
	_diag_drawer.visible = false
	_diag_drawer.add_theme_stylebox_override(
		"panel",
		_make_9slice("panel_meja_ukir.png", 22.0, 14.0, 12.0, Color("#1f1510"), Color("#c99d4b"))
	)
	root.add_child(_diag_drawer)

	var dd_v := VBoxContainer.new()
	dd_v.add_theme_constant_override("separation", 7)
	_diag_drawer.add_child(dd_v)

	var dd_hdr := HBoxContainer.new()
	dd_v.add_child(dd_hdr)
	var dd_title := Label.new()
	dd_title.text = "Catatan & Pesan"
	dd_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	LONTAR_STYLE.heading(dd_title, 16, Color("#f4dc9e"))
	dd_hdr.add_child(dd_title)
	var dd_close := Button.new()
	dd_close.text = "×"
	dd_close.custom_minimum_size = Vector2(24, 24)
	dd_close.focus_mode = Control.FOCUS_NONE
	_style_min_btn(dd_close, Color("#4a201c"), Color("#6b2e28"), Color("#c77e63"), Color("#ffece3"))
	dd_close.pressed.connect(func() -> void:
		_diag_drawer_open = false
		_sync_minimal_drawers()
	)
	dd_hdr.add_child(dd_close)

	var dd_scroll := ScrollContainer.new()
	dd_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dd_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	dd_v.add_child(dd_scroll)

	var dd_inner := VBoxContainer.new()
	dd_inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dd_inner.add_theme_constant_override("separation", 8)
	dd_scroll.add_child(dd_inner)

	var d_sec1 := Label.new()
	d_sec1.text = "DIAGNOSIS WARGA"
	d_sec1.add_theme_font_size_override("font_size", 11)
	d_sec1.add_theme_color_override("font_color", Color("#d6b97e"))
	dd_inner.add_child(d_sec1)

	_diag_list_vbox = VBoxContainer.new()
	_diag_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_diag_list_vbox.add_theme_constant_override("separation", 5)
	dd_inner.add_child(_diag_list_vbox)

	var d_sep := HSeparator.new()
	dd_inner.add_child(d_sep)

	var d_sec2 := Label.new()
	d_sec2.text = "PESAN TERAKHIR"
	d_sec2.add_theme_font_size_override("font_size", 11)
	d_sec2.add_theme_color_override("font_color", Color("#d6b97e"))
	dd_inner.add_child(d_sec2)

	_log_list_vbox = VBoxContainer.new()
	_log_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_log_list_vbox.add_theme_constant_override("separation", 5)
	dd_inner.add_child(_log_list_vbox)

	# ===================== 6. LACI LIPAT: MENU HAMBURGER (≡) =====================
	_hamburger_drawer = PanelContainer.new()
	_hamburger_drawer.anchor_left = 1.0
	_hamburger_drawer.anchor_right = 1.0
	_hamburger_drawer.offset_top = 58.0
	_hamburger_drawer.visible = false
	_hamburger_drawer.add_theme_stylebox_override(
		"panel",
		_make_9slice("panel_meja_ukir.png", 22.0, 14.0, 12.0, Color("#1f1510"), Color("#c99d4b"))
	)
	root.add_child(_hamburger_drawer)

	var hm_v := VBoxContainer.new()
	hm_v.add_theme_constant_override("separation", 6)
	_hamburger_drawer.add_child(hm_v)

	var hm_hdr := HBoxContainer.new()
	hm_v.add_child(hm_hdr)
	var hm_title := Label.new()
	hm_title.text = "Menu & Pengaturan"
	hm_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	LONTAR_STYLE.heading(hm_title, 16, Color("#f4dc9e"))
	hm_hdr.add_child(hm_title)
	var hm_close := Button.new()
	hm_close.text = "×"
	hm_close.custom_minimum_size = Vector2(24, 24)
	hm_close.focus_mode = Control.FOCUS_NONE
	_style_min_btn(hm_close, Color("#4a201c"), Color("#6b2e28"), Color("#c77e63"), Color("#ffece3"))
	hm_close.pressed.connect(func() -> void:
		_hamburger_open = false
		_sync_minimal_drawers()
	)
	hm_hdr.add_child(hm_close)

	var inv_btn := _make_lontar_util_btn("Kantong Herbal [I]", Color("#213022"), Color("#7da868"), "imunitas")
	inv_btn.pressed.connect(func() -> void:
		_hamburger_open = false
		_sync_minimal_drawers()
		open_inventory_modal()
	)
	hm_v.add_child(inv_btn)

	_seal_hud_btn = _make_lontar_util_btn("Misi Segel [M]", Color("#331d3b"), Color("#b87de0"), "segel_durga")
	_seal_hud_btn.visible = false
	_seal_hud_btn.pressed.connect(func() -> void:
		_hamburger_open = false
		_sync_minimal_drawers()
		open_seal_detail_modal()
	)
	hm_v.add_child(_seal_hud_btn)

	# Sub-menu lipat: Panduan Kontrol
	_controls_sub_btn = _make_lontar_util_btn("▸ Panduan Kontrol", Color("#2e2116"), Color("#a6844b"))
	_controls_sub_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_controls_sub_btn.pressed.connect(func() -> void:
		_controls_expanded = not _controls_expanded
		_sync_minimal_drawers()
	)
	hm_v.add_child(_controls_sub_btn)

	_controls_sub_box = VBoxContainer.new()
	_controls_sub_box.visible = false
	_controls_sub_box.add_theme_constant_override("separation", 2)
	var ctrl_panel := PanelContainer.new()
	ctrl_panel.add_theme_stylebox_override("panel", _make_box(Color("#17110d"), Color("#695033"), 1, 6))
	var ctrl_lbl := Label.new()
	ctrl_lbl.text = "WASD : Gerak   ·   Shift : Lari\nTab  : Ganti Wira / Bahula\nE    : Periksa / Petik / Obati\nR    : Kuali   ·   L : Buku Lontar\nSpasi: Tebas   ·   RMB : Dash\nScroll / F1–F3 : Atur Zoom"
	ctrl_lbl.add_theme_font_size_override("font_size", 11)
	ctrl_lbl.add_theme_color_override("font_color", Color("#e3d6be"))
	ctrl_panel.add_child(ctrl_lbl)
	_controls_sub_box.add_child(ctrl_panel)
	hm_v.add_child(_controls_sub_box)

	# Sub-menu lipat: Pengaturan Kamera 3D (aktif otomatis saat di Stage 1 3D!)
	_cam3d_sub_root = VBoxContainer.new()
	_cam3d_sub_root.visible = (_stage3d_ctrl != null)
	_cam3d_sub_root.add_theme_constant_override("separation", 5)
	hm_v.add_child(_cam3d_sub_root)

	_cam3d_sub_btn = _make_lontar_util_btn("▸ Kamera 3D", Color("#2e2116"), Color("#a6844b"))
	_cam3d_sub_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_cam3d_sub_btn.pressed.connect(func() -> void:
		_cam3d_expanded = not _cam3d_expanded
		_sync_minimal_drawers()
	)
	_cam3d_sub_root.add_child(_cam3d_sub_btn)

	_cam3d_sub_box = VBoxContainer.new()
	_cam3d_sub_box.visible = false
	_cam3d_sub_box.add_theme_constant_override("separation", 5)
	_cam3d_sub_root.add_child(_cam3d_sub_box)

	var zoom_row := HBoxContainer.new()
	zoom_row.add_theme_constant_override("separation", 4)
	_cam3d_sub_box.add_child(zoom_row)
	_cam_preset_btns.clear()
	for p_pair in [[1, "12%"], [2, "15%"], [3, "18%"]]:
		var pid: int = int(p_pair[0])
		var zb := Button.new()
		zb.text = String(p_pair[1])
		zb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		zb.focus_mode = Control.FOCUS_NONE
		zb.add_theme_font_size_override("font_size", 11)
		zb.pressed.connect(func() -> void:
			if _stage3d_ctrl != null and _stage3d_ctrl.has_method("set_camera_preset"):
				_stage3d_ctrl.call("set_camera_preset", pid)
				_refresh_cam3d_menu_buttons()
		)
		zoom_row.add_child(zb)
		_cam_preset_btns.append(zb)

	_cam_wasd_btn = _make_lontar_util_btn("WASD: Ikuti Jalan [F7]", Color("#241b13"), Color("#876b43"))
	_cam_wasd_btn.pressed.connect(func() -> void:
		if _stage3d_ctrl != null and _stage3d_ctrl.has_method("toggle_wasd_mode"):
			_stage3d_ctrl.call("toggle_wasd_mode")
			_refresh_cam3d_menu_buttons()
	)
	_cam3d_sub_box.add_child(_cam_wasd_btn)

	_cam_persp_btn = _make_lontar_util_btn("Proyeksi: Persp 28° [F4]", Color("#241b13"), Color("#876b43"))
	_cam_persp_btn.pressed.connect(func() -> void:
		if _stage3d_ctrl != null and _stage3d_ctrl.has_method("toggle_perspective"):
			_stage3d_ctrl.call("toggle_perspective")
			_refresh_cam3d_menu_buttons()
	)
	_cam3d_sub_box.add_child(_cam_persp_btn)

	_cam_ink_btn = _make_lontar_util_btn("Garis Tinta: Aktif [F8]", Color("#241b13"), Color("#876b43"))
	_cam_ink_btn.pressed.connect(func() -> void:
		if _stage3d_ctrl != null and _stage3d_ctrl.has_method("toggle_outline"):
			_stage3d_ctrl.call("toggle_outline")
			_refresh_cam3d_menu_buttons()
	)
	_cam3d_sub_box.add_child(_cam_ink_btn)

	var hm_sep := HSeparator.new()
	hm_v.add_child(hm_sep)

	var hm_foot := HBoxContainer.new()
	hm_foot.add_theme_constant_override("separation", 6)
	hm_v.add_child(hm_foot)

	var pause_btn := _make_lontar_util_btn("Jeda [Esc]", Color("#45211c"), Color("#c47c5a"), "jeda")
	pause_btn.pressed.connect(func() -> void:
		_hamburger_open = false
		_sync_minimal_drawers()
		pause_button_pressed.emit()
	)
	hm_foot.add_child(pause_btn)

	var menu_btn := _make_lontar_util_btn("Menu Utama", Color("#2a2219"), Color("#b89558"), "utara")
	menu_btn.pressed.connect(func() -> void:
		_hamburger_open = false
		_sync_minimal_drawers()
		GameManager.go_to_main_menu()
	)
	hm_foot.add_child(menu_btn)

	# ===================== 7. NOTIFIKASI TOAST RAMPING (AUTO-FADE 4,2 DTK) =====================
	_feedback_panel = PanelContainer.new()
	_feedback_panel.anchor_left = 0.5
	_feedback_panel.anchor_right = 0.5
	_feedback_panel.offset_left = -245.0
	_feedback_panel.offset_right = 245.0
	_feedback_panel.offset_top = 62.0
	_feedback_panel.offset_bottom = 114.0
	_feedback_panel.visible = false
	root.add_child(_feedback_panel)

	var fb_h := HBoxContainer.new()
	fb_h.add_theme_constant_override("separation", 8)
	_feedback_panel.add_child(fb_h)

	_feedback_icon = LONTAR_STYLE.icon("buku", 20.0)
	_feedback_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fb_h.add_child(_feedback_icon)

	var fb_v := VBoxContainer.new()
	fb_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fb_v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fb_v.add_theme_constant_override("separation", 1)
	fb_h.add_child(fb_v)

	_feedback_title_label = Label.new()
	_feedback_title_label.clip_text = true
	LONTAR_STYLE.heading(_feedback_title_label, 13)
	fb_v.add_child(_feedback_title_label)

	_feedback_msg_label = Label.new()
	_feedback_msg_label.clip_text = true
	_feedback_msg_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_feedback_msg_label.add_theme_font_size_override("font_size", 11)
	_feedback_msg_label.add_theme_color_override("font_color", Color("#ece2cf"))
	fb_v.add_child(_feedback_msg_label)

	var fb_open := Button.new()
	fb_open.text = "Detail"
	fb_open.focus_mode = Control.FOCUS_NONE
	fb_open.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fb_open.add_theme_font_size_override("font_size", 10)
	_style_min_btn(fb_open, Color("#3a2a1a"), Color("#523b24"), Color("#c9a55b"), Color("#f7e8c4"))
	fb_open.pressed.connect(func() -> void:
		_feedback_panel.visible = false
		_diag_drawer_open = true
		_hamburger_open = false
		_unread_messages = 0
		_sync_minimal_drawers()
	)
	fb_h.add_child(fb_open)

	var fb_close := Button.new()
	fb_close.text = "×"
	fb_close.custom_minimum_size = Vector2(22, 22)
	fb_close.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fb_close.focus_mode = Control.FOCUS_NONE
	_style_min_btn(fb_close, Color("#3d1f1b"), Color("#5c2e28"), Color("#a66753"), Color("#fceae3"))
	fb_close.pressed.connect(func() -> void: _feedback_panel.visible = false)
	fb_h.add_child(fb_close)

	# ===================== 8. PROMPT INTERAKSI RINGKAS =====================
	_prompt_panel = PanelContainer.new()
	_prompt_panel.anchor_left = 0.5
	_prompt_panel.anchor_right = 0.5
	_prompt_panel.anchor_top = 1.0
	_prompt_panel.anchor_bottom = 1.0
	_prompt_panel.offset_left = -240.0
	_prompt_panel.offset_right = 240.0
	_prompt_panel.offset_top = -104.0
	_prompt_panel.offset_bottom = -70.0
	_prompt_panel.visible = false
	_prompt_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt_panel.add_theme_stylebox_override("panel", LONTAR_STYLE.frame("kayu", 12, 5))
	root.add_child(_prompt_panel)

	_prompt_label = Label.new()
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_prompt_label.add_theme_font_size_override("font_size", 13)
	_prompt_label.add_theme_color_override("font_color", Color("#fff4d4"))
	_prompt_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt_panel.add_child(_prompt_label)

	# ===================== 9. DOCK BAWAH TENGAH MENGAMBANG (RINGKAS & IKONIK) =====================
	var dock_anchor := HBoxContainer.new()
	dock_anchor.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	dock_anchor.offset_top = -62.0
	dock_anchor.offset_bottom = -10.0
	dock_anchor.alignment = BoxContainer.ALIGNMENT_CENTER
	dock_anchor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(dock_anchor)

	var dock_panel := PanelContainer.new()
	dock_panel.add_theme_stylebox_override("panel", LONTAR_STYLE.frame("kayu", 10, 6))
	dock_anchor.add_child(dock_panel)

	var dock_row := HBoxContainer.new()
	dock_row.add_theme_constant_override("separation", 8)
	dock_row.alignment = BoxContainer.ALIGNMENT_CENTER
	dock_panel.add_child(dock_row)

	var lontar_btn := Button.new()
	lontar_btn.text = "L"
	lontar_btn.tooltip_text = "Buku Lontar Usada [L]"
	lontar_btn.custom_minimum_size = Vector2(56, 36)
	lontar_btn.focus_mode = Control.FOCUS_NONE
	lontar_btn.add_theme_font_size_override("font_size", 13)
	LONTAR_STYLE.button_icon(lontar_btn, LONTAR_STYLE.glyph("buku"), 20)
	_style_min_btn(lontar_btn, Color("#4f3318"), Color("#6b4621"), Color("#e8c460"), Color("#fff3cf"))
	lontar_btn.pressed.connect(func() -> void: lontar_button_pressed.emit())
	dock_row.add_child(lontar_btn)

	var kuali_btn := Button.new()
	kuali_btn.text = "R"
	kuali_btn.tooltip_text = "Kuali Portabel [R]"
	kuali_btn.custom_minimum_size = Vector2(56, 36)
	kuali_btn.focus_mode = Control.FOCUS_NONE
	kuali_btn.add_theme_font_size_override("font_size", 13)
	LONTAR_STYLE.button_icon(kuali_btn, LONTAR_STYLE.glyph("kuali"), 20)
	_style_min_btn(kuali_btn, Color("#1d453d"), Color("#275c52"), Color("#6adbb8"), Color("#e3fff6"))
	kuali_btn.pressed.connect(func() -> void: cauldron_button_pressed.emit())
	dock_row.add_child(kuali_btn)

	dock_row.add_child(_make_vsep())

	_herbs_flow = HFlowContainer.new()
	_herbs_flow.custom_minimum_size = Vector2(120, 32)
	_herbs_flow.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_herbs_flow.add_theme_constant_override("h_separation", 4)
	_herbs_flow.add_theme_constant_override("v_separation", 2)
	dock_row.add_child(_herbs_flow)

	dock_row.add_child(_make_vsep())

	_potions_hbox = HBoxContainer.new()
	_potions_hbox.add_theme_constant_override("separation", 5)
	_potions_hbox.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dock_row.add_child(_potions_hbox)

	# Tetap bangun seluruh overlay modal Stage 1-4
	_build_seal_mission_strip(root)
	_build_boss_strip(root)
	_build_seal_detail_overlay(root)
	_build_inventory_overlay(root)
	_build_ratna_dialog_overlay(root)
	_build_bharada_dialog_overlay(root)
	_build_epilog_overlay(root)
	_build_pause_overlay(root)
	_build_end_overlay(root)

	_sync_minimal_drawers()


func _make_vsep() -> ColorRect:
	var sep := ColorRect.new()
	sep.custom_minimum_size = Vector2(1, 28)
	sep.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sep.color = Color(0.84, 0.70, 0.42, 0.35)
	sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return sep


func _style_min_btn(btn: Button, bg: Color, hov: Color, border: Color, font_col: Color) -> void:
	var n_sb := _make_box(bg, border, 1, 6)
	n_sb.content_margin_left = 6
	n_sb.content_margin_right = 6
	n_sb.content_margin_top = 3
	n_sb.content_margin_bottom = 3
	var h_sb := _make_box(hov, border.lightened(0.18), 1, 6)
	h_sb.content_margin_left = 6
	h_sb.content_margin_right = 6
	h_sb.content_margin_top = 3
	h_sb.content_margin_bottom = 3
	btn.add_theme_stylebox_override("normal", n_sb)
	btn.add_theme_stylebox_override("hover", h_sb)
	btn.add_theme_stylebox_override("pressed", n_sb)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.add_theme_color_override("font_color", font_col)
	btn.add_theme_color_override("font_hover_color", font_col.lightened(0.08))


func _sync_minimal_drawers() -> void:
	if not use_lontar_style:
		return
	if (_diag_drawer_open or _hamburger_open) and _feedback_panel != null:
		_feedback_panel.visible = false
	if _mini_panel != null:
		_mini_panel.visible = _minimap_open
	var right_edge: float = -172.0 if _minimap_open else -12.0
	if _diag_drawer != null:
		_diag_drawer.visible = _diag_drawer_open
		_diag_drawer.offset_right = right_edge
		_diag_drawer.offset_left = right_edge - 274.0
	if _hamburger_drawer != null:
		_hamburger_drawer.visible = _hamburger_open
		_hamburger_drawer.offset_right = right_edge
		_hamburger_drawer.offset_left = right_edge - 246.0
		_hamburger_drawer.reset_size()
	if _controls_sub_box != null and _controls_sub_btn != null:
		_controls_sub_box.visible = _controls_expanded
		_controls_sub_btn.text = "▾ Panduan Kontrol" if _controls_expanded else "▸ Panduan Kontrol"
	if _cam3d_sub_box != null and _cam3d_sub_btn != null:
		_cam3d_sub_box.visible = _cam3d_expanded
		_cam3d_sub_btn.text = "▾ Kamera 3D" if _cam3d_expanded else "▸ Kamera 3D"
	_refresh_cam3d_menu_buttons()
	_refresh_drawer_toggle_styles()


func _refresh_drawer_toggle_styles() -> void:
	if _diag_toggle_btn != null:
		var active_cnt: int = 0
		for pid in GameManager.diagnosed_patients.keys():
			if not bool(GameManager.diagnosed_patients[pid].get("cured", false)):
				active_cnt += 1
		if active_cnt > 0:
			_diag_toggle_btn.text = str(active_cnt)
		elif _unread_messages > 0:
			_diag_toggle_btn.text = "•"
		else:
			_diag_toggle_btn.text = ""
		var has_alert: bool = (active_cnt > 0 or _unread_messages > 0)
		_style_min_btn(
			_diag_toggle_btn,
			Color("#66441d") if _diag_drawer_open else (Color("#423017") if has_alert else Color("#241b13")),
			Color("#7d5424"),
			Color("#f2cf72") if (_diag_drawer_open or has_alert) else Color("#7a603c"),
			Color("#fff6d4")
		)
	if _map_toggle_btn != null:
		_style_min_btn(
			_map_toggle_btn,
			Color("#274734") if _minimap_open else Color("#241b13"),
			Color("#345e45"),
			Color("#80d19a") if _minimap_open else Color("#7a603c"),
			Color("#e8ffef")
		)
	if _menu_toggle_btn != null:
		_style_min_btn(
			_menu_toggle_btn,
			Color("#66441d") if _hamburger_open else Color("#241b13"),
			Color("#7d5424"),
			Color("#f2cf72") if _hamburger_open else Color("#7a603c"),
			Color("#fff6d4")
		)


func _refresh_cam3d_menu_buttons() -> void:
	if _stage3d_ctrl == null or not _stage3d_ctrl.has_method("get_camera_state"):
		return
	var st: Dictionary = _stage3d_ctrl.call("get_camera_state")
	var pr: int = int(st.get("preset", 2))
	for i in range(_cam_preset_btns.size()):
		var is_cur: bool = (i + 1 == pr)
		_style_min_btn(
			_cam_preset_btns[i],
			Color("#754d1f") if is_cur else Color("#241b13"),
			Color("#8c5e27"),
			Color("#f2cf72") if is_cur else Color("#6e5434"),
			Color("#fff8db") if is_cur else Color("#d9c8ab")
		)
	if _cam_wasd_btn != null:
		_cam_wasd_btn.text = "WASD: Ikuti Jalan [F7]" if bool(st.get("wasd_follow_road", true)) else "WASD: Ikuti Layar [F7]"
	if _cam_persp_btn != null:
		_cam_persp_btn.text = "Proyeksi: Persp 28° [F4]" if bool(st.get("perspective", true)) else "Proyeksi: Orto [F4]"
	if _cam_ink_btn != null:
		_cam_ink_btn.text = "Garis Tinta: Aktif [F8]" if bool(st.get("outline", true)) else "Garis Tinta: Mati [F8]"


func _refresh_message_log() -> void:
	if _log_list_vbox == null:
		return
	for c in _log_list_vbox.get_children():
		c.queue_free()
	if _recent_messages.is_empty():
		var empty_l := Label.new()
		empty_l.text = "Belum ada pesan."
		empty_l.add_theme_font_size_override("font_size", 11)
		empty_l.add_theme_color_override("font_color", Color("#9e8e75"))
		_log_list_vbox.add_child(empty_l)
		return
	for i in range(_recent_messages.size() - 1, -1, -1):
		var m: Dictionary = _recent_messages[i]
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_box(Color("#1b130e"), Color("#6e5334"), 1, 6))
		var mv := VBoxContainer.new()
		mv.add_theme_constant_override("separation", 2)
		card.add_child(mv)
		var mt := Label.new()
		mt.text = String(m.get("title", ""))
		mt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		mt.add_theme_font_size_override("font_size", 11)
		mt.add_theme_color_override("font_color", Color("#f2d58b"))
		mv.add_child(mt)
		var mb := Label.new()
		mb.text = String(m.get("message", ""))
		mb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		mb.add_theme_font_size_override("font_size", 11)
		mb.add_theme_color_override("font_color", Color("#ddd0ba"))
		mv.add_child(mb)
		_log_list_vbox.add_child(card)


func _build_seal_mission_strip(parent: Control) -> void:
	_seal_mission_strip = PanelContainer.new()
	_seal_mission_strip.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_seal_mission_strip.offset_left = 12.0
	_seal_mission_strip.offset_top = 108.0
	_seal_mission_strip.offset_right = -192.0
	_seal_mission_strip.offset_bottom = 150.0
	_seal_mission_strip.visible = false
	_seal_mission_strip.add_theme_stylebox_override("panel", _make_box(Color(0.18, 0.11, 0.24, 0.94), Color(0.76, 0.46, 0.95), 2, 7))
	if use_lontar_style:
		_seal_mission_strip.add_theme_stylebox_override("panel", LONTAR_STYLE.frame("teluh", 12, 6))
	parent.add_child(_seal_mission_strip)

	# Tombol lipat ringkas Stage 3 (rapi di kiri atas bawah kartu tokoh — bebas tabrakan dengan toast tengah atas!)
	_seal_compact_pill = PanelContainer.new()
	_seal_compact_pill.anchor_left = 0.0
	_seal_compact_pill.anchor_right = 0.0
	_seal_compact_pill.offset_left = 14.0
	_seal_compact_pill.offset_top = 74.0
	_seal_compact_pill.offset_right = 216.0
	_seal_compact_pill.offset_bottom = 102.0
	_seal_compact_pill.visible = false
	_seal_compact_pill.add_theme_stylebox_override("panel", _make_box(Color(0.14, 0.09, 0.18, 0.88), Color(0.72, 0.46, 0.90, 0.85), 1, 6))
	parent.add_child(_seal_compact_pill)

	var cp_row := HBoxContainer.new()
	cp_row.alignment = BoxContainer.ALIGNMENT_CENTER
	cp_row.add_theme_constant_override("separation", 6)
	_seal_compact_pill.add_child(cp_row)

	_seal_compact_btn = _make_lontar_util_btn("Segel 0/3 ▾", Color(0.28, 0.14, 0.38, 0.95), Color(0.80, 0.54, 0.96, 0.90))
	_seal_compact_btn.custom_minimum_size = Vector2(0, 22)
	_seal_compact_btn.pressed.connect(func() -> void:
		_seal_strip_expanded = not _seal_strip_expanded
		if _seal_mission_strip != null:
			_seal_mission_strip.visible = _seal_strip_expanded
		if not _seal_strip_expanded and _sim_bar != null:
			_sim_bar.visible = false
		if _seal_compact_btn != null:
			_seal_compact_btn.text = "Segel %d/%d %s" % [GameManager.deactivated_seals, GameManager.total_seals, "▴" if _seal_strip_expanded else "▾"]
	)
	cp_row.add_child(_seal_compact_btn)

	var cp_ratna_btn := _make_lontar_util_btn("Ratna", Color(0.16, 0.28, 0.30, 0.95), Color(0.68, 0.86, 0.84, 0.88))
	cp_ratna_btn.custom_minimum_size = Vector2(0, 22)
	cp_ratna_btn.pressed.connect(open_ratna_dialog)
	cp_row.add_child(cp_ratna_btn)

	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	_seal_mission_strip.add_child(row)

	var hdr: Label = Label.new()
	hdr.text = "SEGEL LIPYAKARA:"
	hdr.add_theme_font_size_override("font_size", 11)
	hdr.add_theme_color_override("font_color", Color(0.95, 0.84, 1.0))
	row.add_child(hdr)

	_seal_strip_badges.clear()
	_seal_strip_labels.clear()
	for idx in range(1, 4):
		var badge: PanelContainer = PanelContainer.new()
		badge.add_theme_stylebox_override("panel", _make_box(Color(0.36, 0.14, 0.48), Color(0.84, 0.45, 1.0), 2, 5))
		var blbl: Label = Label.new()
		blbl.text = "Segel %d: Aktif" % idx
		blbl.add_theme_font_size_override("font_size", 11)
		blbl.add_theme_color_override("font_color", Color(0.98, 0.86, 1.0))
		badge.add_child(blbl)
		row.add_child(badge)
		_seal_strip_badges.append(badge)
		_seal_strip_labels.append(blbl)

	_seal_rate_label = Label.new()
	_seal_rate_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_seal_rate_label.text = "Laju Wabah: 100% (Segel nonaktif melambatkan Wabah!)"
	_seal_rate_label.clip_text = true
	_seal_rate_label.add_theme_font_size_override("font_size", 11)
	_seal_rate_label.add_theme_color_override("font_color", Color(0.98, 0.9, 0.62))
	row.add_child(_seal_rate_label)

	var detail_btn: Button = _make_lontar_util_btn(
		"Misi Segel [M]",
		Color(0.28, 0.14, 0.36, 0.96),
		Color(0.78, 0.56, 0.92, 0.92),
		"segel_durga"
	)
	detail_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	detail_btn.pressed.connect(open_seal_detail_modal)
	row.add_child(detail_btn)

	var ratna_btn: Button = _make_lontar_util_btn(
		"Dialog Ratna",
		Color(0.14, 0.26, 0.28, 0.96),
		Color(0.62, 0.84, 0.82, 0.9),
		"buku"
	)
	ratna_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	ratna_btn.pressed.connect(open_ratna_dialog)
	row.add_child(ratna_btn)

	var sim_toggle_btn: Button = _make_lontar_util_btn(
		"Simulasi ▾",
		Color(0.26, 0.20, 0.11, 0.96),
		Color(0.84, 0.68, 0.34, 0.9)
	)
	sim_toggle_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	sim_toggle_btn.visible = OS.is_debug_build()
	sim_toggle_btn.pressed.connect(func() -> void:
		if _sim_bar != null:
			_sim_bar.visible = not _sim_bar.visible
	)
	row.add_child(sim_toggle_btn)

	# Panel Simulasi Ringkas Stage 3 (bisa dibuka lewat tombol Simulasi)
	_sim_bar = PanelContainer.new()
	_sim_bar.anchor_left = 0.5
	_sim_bar.anchor_right = 0.5
	_sim_bar.offset_left = -295.0
	_sim_bar.offset_top = 146.0
	_sim_bar.offset_right = 295.0
	_sim_bar.offset_bottom = 182.0
	_sim_bar.visible = false
	_sim_bar.add_theme_stylebox_override("panel", _make_box(Color(0.16, 0.11, 0.08, 0.95), Color(0.92, 0.74, 0.24), 2, 7))
	parent.add_child(_sim_bar)

	var sim_row: HBoxContainer = HBoxContainer.new()
	sim_row.add_theme_constant_override("separation", 8)
	_sim_bar.add_child(sim_row)

	var sim_lbl: Label = Label.new()
	sim_lbl.text = "SIMULASI STAGE 3:"
	sim_lbl.add_theme_font_size_override("font_size", 11)
	sim_lbl.add_theme_color_override("font_color", Color(1.0, 0.9, 0.55))
	sim_row.add_child(sim_lbl)

	var sim_pat_btn: Button = Button.new()
	sim_pat_btn.text = "+1 Pasien Sembuh"
	sim_pat_btn.focus_mode = Control.FOCUS_NONE
	sim_pat_btn.add_theme_font_size_override("font_size", 11)
	sim_pat_btn.add_theme_stylebox_override("normal", _make_box(Color(0.18, 0.44, 0.25), Color(0.55, 0.92, 0.62), 1, 5))
	sim_pat_btn.pressed.connect(func() -> void: simulate_patient_requested.emit())
	sim_row.add_child(sim_pat_btn)

	var sim_seal_btn: Button = Button.new()
	sim_seal_btn.text = "+1 Segel Nonaktif"
	sim_seal_btn.focus_mode = Control.FOCUS_NONE
	sim_seal_btn.add_theme_font_size_override("font_size", 11)
	sim_seal_btn.add_theme_stylebox_override("normal", _make_box(Color(0.38, 0.22, 0.5), Color(0.88, 0.66, 1.0), 1, 5))
	sim_seal_btn.pressed.connect(_on_sim_seal_pressed)
	sim_row.add_child(sim_seal_btn)

	var sim_win_btn: Button = Button.new()
	sim_win_btn.text = "Buka Stage Clear"
	sim_win_btn.focus_mode = Control.FOCUS_NONE
	sim_win_btn.add_theme_font_size_override("font_size", 11)
	sim_win_btn.add_theme_stylebox_override("normal", _make_box(Color(0.45, 0.34, 0.1), Color(1.0, 0.86, 0.3), 1, 5))
	sim_win_btn.pressed.connect(func() -> void: GameManager.trigger_stage_clear_simulation())
	sim_row.add_child(sim_win_btn)


func _build_seal_detail_overlay(parent: Control) -> void:
	_seal_detail_overlay = ColorRect.new()
	_seal_detail_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_seal_detail_overlay.color = Color(0.05, 0.03, 0.08, 0.78)
	_seal_detail_overlay.visible = false
	parent.add_child(_seal_detail_overlay)

	var box: PanelContainer = PanelContainer.new()
	box.anchor_left = 0.5
	box.anchor_right = 0.5
	box.anchor_top = 0.5
	box.anchor_bottom = 0.5
	box.offset_left = -360.0
	box.offset_right = 360.0
	box.offset_top = -255.0
	box.offset_bottom = 255.0
	box.add_theme_stylebox_override("panel", _make_box(Color(0.16, 0.1, 0.22, 0.98), Color(0.82, 0.54, 0.96), 3, 12))
	_seal_detail_overlay.add_child(box)

	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	box.add_child(v)

	var hdr_row: HBoxContainer = HBoxContainer.new()
	v.add_child(hdr_row)

	var title_lbl: Label = Label.new()
	title_lbl.text = "MISI BATU SEGEL KITAB LIPYAKARA (STAGE 3)"
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.add_theme_font_size_override("font_size", 19)
	title_lbl.add_theme_color_override("font_color", Color(0.96, 0.86, 1.0))
	hdr_row.add_child(title_lbl)

	var close_btn: Button = Button.new()
	close_btn.text = " [X] Tutup "
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.add_theme_stylebox_override("normal", _make_box(Color(0.5, 0.18, 0.2), Color(0.95, 0.65, 0.6), 1, 6))
	close_btn.pressed.connect(close_seal_detail_modal)
	hdr_row.add_child(close_btn)

	var info_box: PanelContainer = PanelContainer.new()
	info_box.add_theme_stylebox_override("panel", _make_box(Color(0.22, 0.14, 0.28), Color(0.92, 0.76, 0.24), 1, 8))
	v.add_child(info_box)

	_seal_detail_rate_label = Label.new()
	_seal_detail_rate_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_seal_detail_rate_label.add_theme_font_size_override("font_size", 13)
	_seal_detail_rate_label.add_theme_color_override("font_color", Color(1.0, 0.94, 0.72))
	info_box.add_child(_seal_detail_rate_label)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(scroll)

	_seal_detail_cards_vbox = VBoxContainer.new()
	_seal_detail_cards_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_seal_detail_cards_vbox.add_theme_constant_override("separation", 8)
	scroll.add_child(_seal_detail_cards_vbox)

	var sim_footer: HBoxContainer = HBoxContainer.new()
	sim_footer.add_theme_constant_override("separation", 8)
	v.add_child(sim_footer)

	var s_seal_btn: Button = Button.new()
	s_seal_btn.text = "Simulasi +1 Segel Nonaktif"
	s_seal_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s_seal_btn.focus_mode = Control.FOCUS_NONE
	s_seal_btn.add_theme_stylebox_override("normal", _make_box(Color(0.36, 0.2, 0.48), Color(0.88, 0.65, 1.0), 1, 6))
	s_seal_btn.pressed.connect(_on_sim_seal_pressed)
	sim_footer.add_child(s_seal_btn)

	var s_pat_btn: Button = Button.new()
	s_pat_btn.text = "Simulasi +1 Pasien Sembuh"
	s_pat_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s_pat_btn.focus_mode = Control.FOCUS_NONE
	s_pat_btn.add_theme_stylebox_override("normal", _make_box(Color(0.18, 0.44, 0.25), Color(0.55, 0.92, 0.62), 1, 6))
	s_pat_btn.pressed.connect(func() -> void: simulate_patient_requested.emit())
	sim_footer.add_child(s_pat_btn)

	var s_win_btn: Button = Button.new()
	s_win_btn.text = "Simulasi Stage Clear"
	s_win_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s_win_btn.focus_mode = Control.FOCUS_NONE
	s_win_btn.add_theme_stylebox_override("normal", _make_box(Color(0.45, 0.34, 0.1), Color(1.0, 0.85, 0.28), 1, 6))
	s_win_btn.pressed.connect(func() -> void:
		close_seal_detail_modal()
		GameManager.trigger_stage_clear_simulation()
	)
	sim_footer.add_child(s_win_btn)


func _build_inventory_overlay(parent: Control) -> void:
	_inventory_overlay = ColorRect.new()
	_inventory_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_inventory_overlay.color = Color(0.05, 0.04, 0.02, 0.78)
	_inventory_overlay.visible = false
	parent.add_child(_inventory_overlay)

	var box: PanelContainer = PanelContainer.new()
	box.anchor_left = 0.5
	box.anchor_right = 0.5
	box.anchor_top = 0.5
	box.anchor_bottom = 0.5
	box.offset_left = -410.0
	box.offset_right = 410.0
	box.offset_top = -275.0
	box.offset_bottom = 275.0
	box.add_theme_stylebox_override("panel", _make_box(Color(0.17, 0.11, 0.07, 0.98), Color(0.84, 0.66, 0.14), 3, 12))
	if use_lontar_style:
		box.add_theme_stylebox_override("panel", LONTAR_STYLE.frame("kayu", 20, 15))
	_inventory_overlay.add_child(box)

	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	box.add_child(v)

	var hdr: HBoxContainer = HBoxContainer.new()
	v.add_child(hdr)

	var tlbl: Label = Label.new()
	tlbl.text = "INVENTARIS HERBAL & TAG EFEK (STAGE 1–4)"
	tlbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tlbl.add_theme_font_size_override("font_size", 19)
	tlbl.add_theme_color_override("font_color", Color(0.98, 0.88, 0.5))
	if use_lontar_style:
		tlbl.text = "Kantong Herbal"
		LONTAR_STYLE.heading(tlbl, 27)
	hdr.add_child(tlbl)

	var close_btn: Button = Button.new()
	close_btn.text = " [X] Tutup "
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.add_theme_stylebox_override("normal", _make_box(Color(0.52, 0.18, 0.16), Color(0.95, 0.62, 0.5), 1, 6))
	close_btn.pressed.connect(close_inventory_modal)
	hdr.add_child(close_btn)

	_inventory_hint_label = Label.new()
	_inventory_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_inventory_hint_label.add_theme_font_size_override("font_size", 12)
	_inventory_hint_label.add_theme_color_override("font_color", Color(0.92, 0.88, 0.76))
	v.add_child(_inventory_hint_label)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(scroll)

	_inventory_list_vbox = VBoxContainer.new()
	_inventory_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inventory_list_vbox.add_theme_constant_override("separation", 6)
	scroll.add_child(_inventory_list_vbox)

	var footer: HBoxContainer = HBoxContainer.new()
	footer.add_theme_constant_override("separation", 10)
	v.add_child(footer)

	var go_kuali_btn: Button = Button.new()
	go_kuali_btn.text = "Buka Kuali / Meja Alkimia (R)"
	go_kuali_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	go_kuali_btn.focus_mode = Control.FOCUS_NONE
	go_kuali_btn.add_theme_stylebox_override("normal", _make_box(Color(0.18, 0.42, 0.34), Color(0.55, 0.92, 0.78), 1, 6))
	go_kuali_btn.pressed.connect(func() -> void:
		close_inventory_modal()
		cauldron_button_pressed.emit()
	)
	footer.add_child(go_kuali_btn)

	var go_lontar_btn: Button = Button.new()
	go_lontar_btn.text = "Buka Buku Lontar Usada (L)"
	go_lontar_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	go_lontar_btn.focus_mode = Control.FOCUS_NONE
	go_lontar_btn.add_theme_stylebox_override("normal", _make_box(Color(0.32, 0.24, 0.12), Color(0.92, 0.76, 0.24), 1, 6))
	go_lontar_btn.pressed.connect(func() -> void:
		close_inventory_modal()
		lontar_button_pressed.emit()
	)
	footer.add_child(go_lontar_btn)


func _build_ratna_dialog_overlay(parent: Control) -> void:
	_ratna_dialog_overlay = ColorRect.new()
	_ratna_dialog_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ratna_dialog_overlay.color = Color(0.06, 0.04, 0.11, 0.84)
	_ratna_dialog_overlay.visible = false
	parent.add_child(_ratna_dialog_overlay)

	var mist_sky: ColorRect = ColorRect.new()
	mist_sky.anchor_left = 0.5
	mist_sky.anchor_right = 0.5
	mist_sky.anchor_top = 0.5
	mist_sky.anchor_bottom = 0.5
	mist_sky.offset_left = -410.0
	mist_sky.offset_right = 410.0
	mist_sky.offset_top = -230.0
	mist_sky.offset_bottom = 220.0
	mist_sky.color = Color(0.11, 0.09, 0.19, 1.0)
	_ratna_dialog_overlay.add_child(mist_sky)

	var temple_silhouette_left: ColorRect = ColorRect.new()
	temple_silhouette_left.offset_left = 40.0
	temple_silhouette_left.offset_top = 60.0
	temple_silhouette_left.offset_right = 150.0
	temple_silhouette_left.offset_bottom = 250.0
	temple_silhouette_left.color = Color(0.18, 0.14, 0.28, 0.9)
	mist_sky.add_child(temple_silhouette_left)

	var temple_silhouette_mid: ColorRect = ColorRect.new()
	temple_silhouette_mid.offset_left = 290.0
	temple_silhouette_mid.offset_top = 34.0
	temple_silhouette_mid.offset_right = 530.0
	temple_silhouette_mid.offset_bottom = 250.0
	temple_silhouette_mid.color = Color(0.16, 0.12, 0.25, 0.92)
	mist_sky.add_child(temple_silhouette_mid)

	var mist_band_upper: ColorRect = ColorRect.new()
	mist_band_upper.offset_top = 120.0
	mist_band_upper.offset_right = 820.0
	mist_band_upper.offset_bottom = 240.0
	mist_band_upper.color = Color(0.38, 0.22, 0.54, 0.36)
	mist_sky.add_child(mist_band_upper)

	var backdrop_lbl: Label = Label.new()
	backdrop_lbl.offset_left = 20.0
	backdrop_lbl.offset_top = 18.0
	backdrop_lbl.offset_right = 800.0
	backdrop_lbl.offset_bottom = 52.0
	backdrop_lbl.text = "SEKITAR PEDEPOKAN GIRAH — LORONG BERKABUT"
	backdrop_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	backdrop_lbl.add_theme_font_size_override("font_size", 15)
	backdrop_lbl.add_theme_color_override("font_color", Color(0.92, 0.82, 1.0, 0.85))
	mist_sky.add_child(backdrop_lbl)

	var dialog_panel: PanelContainer = PanelContainer.new()
	dialog_panel.anchor_left = 0.5
	dialog_panel.anchor_right = 0.5
	dialog_panel.anchor_top = 0.5
	dialog_panel.anchor_bottom = 0.5
	dialog_panel.offset_left = -390.0
	dialog_panel.offset_right = 390.0
	dialog_panel.offset_top = -135.0
	dialog_panel.offset_bottom = 200.0
	dialog_panel.add_theme_stylebox_override("panel", _make_box(Color(0.17, 0.11, 0.14, 0.98), Color(0.92, 0.76, 0.28), 3, 12))
	if use_lontar_style:
		dialog_panel.add_theme_stylebox_override("panel", LONTAR_STYLE.frame("kayu", 20, 14))
	_ratna_dialog_overlay.add_child(dialog_panel)

	var hbox: HBoxContainer = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 16)
	dialog_panel.add_child(hbox)

	var portrait_col: VBoxContainer = VBoxContainer.new()
	portrait_col.add_theme_constant_override("separation", 6)
	hbox.add_child(portrait_col)

	var ratna_portrait: Control = PortraitControlScript.new()
	ratna_portrait.use_lontar_portrait = true
	ratna_portrait.portrait_id = "ratna"
	ratna_portrait.custom_minimum_size = Vector2(124, 124)
	portrait_col.add_child(ratna_portrait)

	var name_badge: PanelContainer = PanelContainer.new()
	name_badge.add_theme_stylebox_override("panel", _make_box(Color(0.14, 0.34, 0.38), Color(0.92, 0.76, 0.28), 1, 6))
	portrait_col.add_child(name_badge)
	var name_lbl: Label = Label.new()
	name_lbl.text = "RATNA\nMANGGALI"
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.add_theme_font_size_override("font_size", 12)
	name_lbl.add_theme_color_override("font_color", Color(0.98, 0.94, 0.74))
	name_badge.add_child(name_lbl)

	var text_col: VBoxContainer = VBoxContainer.new()
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_col.add_theme_constant_override("separation", 10)
	hbox.add_child(text_col)

	var speaker_hdr: Label = Label.new()
	speaker_hdr.text = "RATNA MANGGALI (Pertemuan Rahasia di Lorong Pedepokan)"
	speaker_hdr.add_theme_font_size_override("font_size", 16)
	speaker_hdr.add_theme_color_override("font_color", Color(0.98, 0.88, 0.48))
	text_col.add_child(speaker_hdr)

	_ratna_dialog_label = Label.new()
	_ratna_dialog_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_ratna_dialog_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ratna_dialog_label.add_theme_font_size_override("font_size", 15)
	_ratna_dialog_label.add_theme_color_override("font_color", Color(0.98, 0.95, 0.88))
	text_col.add_child(_ratna_dialog_label)

	var ctrl_row: HBoxContainer = HBoxContainer.new()
	ctrl_row.add_theme_constant_override("separation", 8)
	text_col.add_child(ctrl_row)

	_ratna_page_label = Label.new()
	_ratna_page_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ratna_page_label.text = "Dialog 1 / 3"
	_ratna_page_label.add_theme_font_size_override("font_size", 12)
	_ratna_page_label.add_theme_color_override("font_color", Color(0.84, 0.78, 0.9))
	ctrl_row.add_child(_ratna_page_label)

	var skip_btn: Button = Button.new()
	skip_btn.text = "Tutup"
	skip_btn.focus_mode = Control.FOCUS_NONE
	skip_btn.add_theme_stylebox_override("normal", _make_box(Color(0.32, 0.2, 0.22), Color(0.75, 0.56, 0.5), 1, 6))
	skip_btn.pressed.connect(close_ratna_dialog)
	ctrl_row.add_child(skip_btn)

	_ratna_next_btn = Button.new()
	_ratna_next_btn.text = "Lanjutkan →"
	_ratna_next_btn.custom_minimum_size = Vector2(150, 40)
	_ratna_next_btn.focus_mode = Control.FOCUS_NONE
	_ratna_next_btn.add_theme_font_size_override("font_size", 14)
	_ratna_next_btn.add_theme_stylebox_override("normal", _make_box(Color(0.2, 0.5, 0.28), Color(0.95, 0.8, 0.24), 2, 6))
	_ratna_next_btn.pressed.connect(_on_ratna_next_pressed)
	ctrl_row.add_child(_ratna_next_btn)


func _build_boss_strip(parent: Control) -> void:
	_boss_strip = PanelContainer.new()
	_boss_strip.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_boss_strip.offset_left = 12.0
	_boss_strip.offset_top = 108.0
	_boss_strip.offset_right = -192.0
	_boss_strip.offset_bottom = 150.0
	_boss_strip.visible = false
	_boss_strip.add_theme_stylebox_override("panel", _make_box(Color(0.22, 0.09, 0.24, 0.96), Color(0.94, 0.44, 0.72), 2, 7))
	if use_lontar_style:
		_boss_strip.add_theme_stylebox_override("panel", LONTAR_STYLE.frame("teluh", 12, 6))
	parent.add_child(_boss_strip)

	# Tombol lipat ringkas Stage 4 (di kiri atas bawah kartu tokoh — bebas tabrakan dengan toast & minimap!)
	_boss_compact_pill = PanelContainer.new()
	_boss_compact_pill.anchor_left = 0.0
	_boss_compact_pill.anchor_right = 0.0
	_boss_compact_pill.offset_left = 14.0
	_boss_compact_pill.offset_top = 74.0
	_boss_compact_pill.offset_right = 274.0
	_boss_compact_pill.offset_bottom = 102.0
	_boss_compact_pill.visible = false
	_boss_compact_pill.add_theme_stylebox_override("panel", _make_box(Color(0.16, 0.08, 0.18, 0.90), Color(0.88, 0.44, 0.72, 0.88), 1, 6))
	parent.add_child(_boss_compact_pill)

	var bp_row := HBoxContainer.new()
	bp_row.alignment = BoxContainer.ALIGNMENT_CENTER
	bp_row.add_theme_constant_override("separation", 6)
	_boss_compact_pill.add_child(bp_row)

	_boss_compact_btn = _make_lontar_util_btn("Fase 1/3 · Pilar 2/2 ▾", Color(0.32, 0.13, 0.34, 0.96), Color(0.94, 0.48, 0.78, 0.92))
	_boss_compact_btn.custom_minimum_size = Vector2(0, 22)
	_boss_compact_btn.pressed.connect(func() -> void:
		_boss_strip_expanded = not _boss_strip_expanded
		if _boss_strip != null:
			_boss_strip.visible = _boss_strip_expanded
		if not _boss_strip_expanded and _boss_sim_bar != null:
			_boss_sim_bar.visible = false
		_refresh_boss_hud()
	)
	bp_row.add_child(_boss_compact_btn)

	var bp_bharada_btn := _make_lontar_util_btn("Ratna", Color(0.24, 0.18, 0.34, 0.95), Color(0.88, 0.78, 0.96, 0.92))
	bp_bharada_btn.custom_minimum_size = Vector2(0, 22)
	bp_bharada_btn.pressed.connect(open_bharada_dialog)
	bp_row.add_child(bp_bharada_btn)

	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	_boss_strip.add_child(row)

	_boss_phase_label = Label.new()
	_boss_phase_label.text = "BOSS: CALON ARANG — FASE 1/3: Kabut Amarah"
	_boss_phase_label.add_theme_font_size_override("font_size", 11)
	_boss_phase_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.95))
	row.add_child(_boss_phase_label)

	_boss_shield_badge = PanelContainer.new()
	_boss_shield_badge.add_theme_stylebox_override("panel", _make_box(Color(0.36, 0.14, 0.48), Color(0.84, 0.45, 1.0), 2, 5))
	row.add_child(_boss_shield_badge)
	_boss_shield_label = Label.new()
	_boss_shield_label.text = "Perisai KEBAL (Pilar: 2/2)"
	_boss_shield_label.add_theme_font_size_override("font_size", 11)
	_boss_shield_label.add_theme_color_override("font_color", Color(0.98, 0.86, 1.0))
	_boss_shield_badge.add_child(_boss_shield_label)

	_boss_tags_label = Label.new()
	_boss_tags_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_boss_tags_label.clip_text = true
	_boss_tags_label.text = "Butuh Tag: [Penenang Jiwa], [Penawar Suci]"
	_boss_tags_label.add_theme_font_size_override("font_size", 11)
	_boss_tags_label.add_theme_color_override("font_color", Color(0.98, 0.9, 0.62))
	row.add_child(_boss_tags_label)

	var bharada_btn: Button = Button.new()
	bharada_btn.text = "Arahan Ratna"
	bharada_btn.focus_mode = Control.FOCUS_NONE
	bharada_btn.add_theme_font_size_override("font_size", 11)
	bharada_btn.add_theme_stylebox_override("normal", _make_box(Color(0.22, 0.36, 0.24), Color(0.75, 0.92, 0.65), 1, 5))
	bharada_btn.pressed.connect(open_bharada_dialog)
	row.add_child(bharada_btn)

	var sim_btn: Button = _make_lontar_util_btn(
		"Simulasi ▾",
		Color(0.26, 0.20, 0.11, 0.96),
		Color(0.84, 0.68, 0.34, 0.9)
	)
	sim_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	sim_btn.visible = OS.is_debug_build()
	sim_btn.pressed.connect(func() -> void:
		if _boss_sim_bar != null:
			_boss_sim_bar.visible = not _boss_sim_bar.visible
	)
	row.add_child(sim_btn)

	_boss_sim_bar = PanelContainer.new()
	_boss_sim_bar.anchor_left = 0.5
	_boss_sim_bar.anchor_right = 0.5
	_boss_sim_bar.offset_left = -310.0
	_boss_sim_bar.offset_top = 146.0
	_boss_sim_bar.offset_right = 310.0
	_boss_sim_bar.offset_bottom = 182.0
	_boss_sim_bar.visible = false
	_boss_sim_bar.add_theme_stylebox_override("panel", _make_box(Color(0.18, 0.1, 0.14, 0.95), Color(0.94, 0.74, 0.24), 2, 7))
	parent.add_child(_boss_sim_bar)

	var bs_row: HBoxContainer = HBoxContainer.new()
	bs_row.add_theme_constant_override("separation", 8)
	_boss_sim_bar.add_child(bs_row)

	var bs_lbl: Label = Label.new()
	bs_lbl.text = "SIMULASI STAGE 4:"
	bs_lbl.add_theme_font_size_override("font_size", 11)
	bs_lbl.add_theme_color_override("font_color", Color(1.0, 0.9, 0.55))
	bs_row.add_child(bs_lbl)

	var b_pil_btn: Button = Button.new()
	b_pil_btn.text = "Buat Boss Goyah"
	b_pil_btn.focus_mode = Control.FOCUS_NONE
	b_pil_btn.add_theme_font_size_override("font_size", 11)
	b_pil_btn.add_theme_stylebox_override("normal", _make_box(Color(0.36, 0.18, 0.48), Color(0.88, 0.64, 1.0), 1, 5))
	b_pil_btn.pressed.connect(func() -> void: boss_sim_pillars_requested.emit())
	bs_row.add_child(b_pil_btn)

	var b_ph_btn: Button = Button.new()
	b_ph_btn.text = "+1 Fase Penawar Kena"
	b_ph_btn.focus_mode = Control.FOCUS_NONE
	b_ph_btn.add_theme_font_size_override("font_size", 11)
	b_ph_btn.add_theme_stylebox_override("normal", _make_box(Color(0.2, 0.46, 0.28), Color(0.55, 0.95, 0.65), 1, 5))
	b_ph_btn.pressed.connect(func() -> void: boss_sim_phase_requested.emit())
	bs_row.add_child(b_ph_btn)

	var b_win_btn: Button = Button.new()
	b_win_btn.text = "Buka Stage Clear"
	b_win_btn.focus_mode = Control.FOCUS_NONE
	b_win_btn.add_theme_font_size_override("font_size", 11)
	b_win_btn.add_theme_stylebox_override("normal", _make_box(Color(0.45, 0.34, 0.1), Color(1.0, 0.86, 0.3), 1, 5))
	b_win_btn.pressed.connect(func() -> void: GameManager.trigger_stage_clear_simulation())
	bs_row.add_child(b_win_btn)


func _build_bharada_dialog_overlay(parent: Control) -> void:
	_bharada_dialog_overlay = ColorRect.new()
	_bharada_dialog_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bharada_dialog_overlay.color = Color(0.05, 0.03, 0.09, 0.86)
	_bharada_dialog_overlay.visible = false
	parent.add_child(_bharada_dialog_overlay)

	var night_sky: ColorRect = ColorRect.new()
	night_sky.anchor_left = 0.5
	night_sky.anchor_right = 0.5
	night_sky.anchor_top = 0.5
	night_sky.anchor_bottom = 0.5
	night_sky.offset_left = -420.0
	night_sky.offset_right = 420.0
	night_sky.offset_top = -235.0
	night_sky.offset_bottom = 225.0
	night_sky.color = Color(0.09, 0.06, 0.16, 1.0)
	_bharada_dialog_overlay.add_child(night_sky)

	var moon_rect: ColorRect = ColorRect.new()
	moon_rect.offset_left = 360.0
	moon_rect.offset_top = 24.0
	moon_rect.offset_right = 460.0
	moon_rect.offset_bottom = 124.0
	moon_rect.color = Color(0.98, 0.94, 0.78, 0.25)
	moon_rect.visible = not use_lontar_style
	night_sky.add_child(moon_rect)

	var hdr_lbl: Label = Label.new()
	hdr_lbl.offset_left = 20.0
	hdr_lbl.offset_top = 18.0
	hdr_lbl.offset_right = 820.0
	hdr_lbl.offset_bottom = 50.0
	hdr_lbl.text = "GUA ALTAR DEWI DURGA — SERAMBI PRASASTI MANTRA TITIPAN MPU BHARADA"
	hdr_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr_lbl.add_theme_font_size_override("font_size", 15)
	hdr_lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.65))
	night_sky.add_child(hdr_lbl)

	var dialog_panel: PanelContainer = PanelContainer.new()
	dialog_panel.anchor_left = 0.5
	dialog_panel.anchor_right = 0.5
	dialog_panel.anchor_top = 0.5
	dialog_panel.anchor_bottom = 0.5
	dialog_panel.offset_left = -400.0
	dialog_panel.offset_right = 400.0
	dialog_panel.offset_top = -140.0
	dialog_panel.offset_bottom = 205.0
	dialog_panel.add_theme_stylebox_override("panel", _make_box(Color(0.16, 0.12, 0.14, 0.98), Color(0.94, 0.78, 0.26), 3, 12))
	if use_lontar_style:
		dialog_panel.add_theme_stylebox_override("panel", LONTAR_STYLE.frame("kayu", 20, 14))
	_bharada_dialog_overlay.add_child(dialog_panel)

	var hbox: HBoxContainer = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 16)
	dialog_panel.add_child(hbox)

	var portrait_col: VBoxContainer = VBoxContainer.new()
	portrait_col.add_theme_constant_override("separation", 6)
	hbox.add_child(portrait_col)

	var p_bharada: Control = PortraitControlScript.new()
	p_bharada.portrait_id = "ratna"
	p_bharada.custom_minimum_size = Vector2(124, 124)
	portrait_col.add_child(p_bharada)

	var badge: PanelContainer = PanelContainer.new()
	badge.add_theme_stylebox_override("panel", _make_box(Color(0.28, 0.18, 0.34), Color(0.94, 0.8, 0.28), 1, 6))
	portrait_col.add_child(badge)
	var bname: Label = Label.new()
	bname.text = "RATNA\nMANGGALI"
	bname.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bname.add_theme_font_size_override("font_size", 12)
	bname.add_theme_color_override("font_color", Color(1.0, 0.96, 0.76))
	badge.add_child(bname)

	var text_col: VBoxContainer = VBoxContainer.new()
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_col.add_theme_constant_override("separation", 10)
	hbox.add_child(text_col)

	var spk_hdr: Label = Label.new()
	spk_hdr.text = "RATNA MANGGALI (Permohonan Menyadarkan Calon Arang)"
	spk_hdr.add_theme_font_size_override("font_size", 16)
	spk_hdr.add_theme_color_override("font_color", Color(0.98, 0.88, 0.48))
	text_col.add_child(spk_hdr)

	_bharada_dialog_label = Label.new()
	_bharada_dialog_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_bharada_dialog_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bharada_dialog_label.add_theme_font_size_override("font_size", 15)
	_bharada_dialog_label.add_theme_color_override("font_color", Color(0.98, 0.95, 0.88))
	text_col.add_child(_bharada_dialog_label)

	var ctrl_row: HBoxContainer = HBoxContainer.new()
	ctrl_row.add_theme_constant_override("separation", 8)
	text_col.add_child(ctrl_row)

	_bharada_page_label = Label.new()
	_bharada_page_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bharada_page_label.add_theme_font_size_override("font_size", 12)
	_bharada_page_label.add_theme_color_override("font_color", Color(0.86, 0.82, 0.92))
	ctrl_row.add_child(_bharada_page_label)

	var close_btn: Button = Button.new()
	close_btn.text = "Tutup"
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.add_theme_stylebox_override("normal", _make_box(Color(0.32, 0.2, 0.22), Color(0.75, 0.56, 0.5), 1, 6))
	close_btn.pressed.connect(close_bharada_dialog)
	ctrl_row.add_child(close_btn)

	_bharada_next_btn = Button.new()
	_bharada_next_btn.text = "Lanjutkan →"
	_bharada_next_btn.custom_minimum_size = Vector2(180, 40)
	_bharada_next_btn.focus_mode = Control.FOCUS_NONE
	_bharada_next_btn.add_theme_font_size_override("font_size", 14)
	_bharada_next_btn.add_theme_stylebox_override("normal", _make_box(Color(0.2, 0.5, 0.28), Color(0.95, 0.8, 0.24), 2, 6))
	_bharada_next_btn.pressed.connect(_on_bharada_next_pressed)
	ctrl_row.add_child(_bharada_next_btn)


func _build_epilog_overlay(parent: Control) -> void:
	_epilog_overlay = ColorRect.new()
	_epilog_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_epilog_overlay.color = Color(0.08, 0.05, 0.03, 0.90)
	_epilog_overlay.visible = false
	parent.add_child(_epilog_overlay)

	var sunrise_bg: PanelContainer = PanelContainer.new()
	sunrise_bg.anchor_left = 0.5
	sunrise_bg.anchor_right = 0.5
	sunrise_bg.anchor_top = 0.5
	sunrise_bg.anchor_bottom = 0.5
	sunrise_bg.offset_left = -445.0
	sunrise_bg.offset_right = 445.0
	sunrise_bg.offset_top = -275.0
	sunrise_bg.offset_bottom = 275.0
	sunrise_bg.add_theme_stylebox_override("panel", _make_box(Color(0.18, 0.14, 0.08, 0.99), Color(0.98, 0.82, 0.24), 3, 14))
	_epilog_overlay.add_child(sunrise_bg)

	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	sunrise_bg.add_child(v)

	var ep_title: Label = Label.new()
	ep_title.text = "EPILOG — DESA GIRAH PULIH (FAJAR KERAJAAN KAHURIPAN)"
	ep_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ep_title.add_theme_font_size_override("font_size", 20)
	ep_title.add_theme_color_override("font_color", Color(1.0, 0.92, 0.45))
	v.add_child(ep_title)

	var dawn_banner: PanelContainer = PanelContainer.new()
	dawn_banner.add_theme_stylebox_override("panel", _make_box(Color(0.32, 0.24, 0.12), Color(0.95, 0.78, 0.25), 2, 10))
	v.add_child(dawn_banner)

	var heroes_row: HBoxContainer = HBoxContainer.new()
	heroes_row.alignment = BoxContainer.ALIGNMENT_CENTER
	heroes_row.add_theme_constant_override("separation", 18)
	dawn_banner.add_child(heroes_row)

	for spec in [
		["tabib", "Tabib Wira"],
		["bahula", "Mpu Bahula"],
		["ratna", "Ratna Manggali"],
		["bharada", "Mpu Bharada"],
		["airlangga", "Prabu Airlangga"],
	]:
		var col: VBoxContainer = VBoxContainer.new()
		col.add_theme_constant_override("separation", 4)
		heroes_row.add_child(col)
		var p: Control = PortraitControlScript.new()
		p.portrait_id = String(spec[0])
		p.custom_minimum_size = Vector2(84, 84)
		col.add_child(p)
		var lbl: Label = Label.new()
		lbl.text = String(spec[1])
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", Color(1.0, 0.95, 0.78))
		col.add_child(lbl)

	_epilog_text_label = Label.new()
	_epilog_text_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_epilog_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_epilog_text_label.add_theme_font_size_override("font_size", 15)
	_epilog_text_label.add_theme_color_override("font_color", Color(0.98, 0.95, 0.88))
	v.add_child(_epilog_text_label)

	var foot: HBoxContainer = HBoxContainer.new()
	foot.add_theme_constant_override("separation", 10)
	v.add_child(foot)

	_epilog_page_label = Label.new()
	_epilog_page_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_epilog_page_label.add_theme_font_size_override("font_size", 12)
	_epilog_page_label.add_theme_color_override("font_color", Color(0.95, 0.86, 0.6))
	foot.add_child(_epilog_page_label)

	var menu_ep_btn: Button = Button.new()
	menu_ep_btn.text = "Menu Utama"
	menu_ep_btn.focus_mode = Control.FOCUS_NONE
	menu_ep_btn.add_theme_stylebox_override("normal", _make_box(Color(0.28, 0.22, 0.16), Color(0.84, 0.68, 0.36), 1, 6))
	menu_ep_btn.pressed.connect(func() -> void: GameManager.go_to_main_menu())
	foot.add_child(menu_ep_btn)

	var stage1_btn: Button = Button.new()
	stage1_btn.text = "Main dari Stage 1"
	stage1_btn.focus_mode = Control.FOCUS_NONE
	stage1_btn.add_theme_stylebox_override("normal", _make_box(Color(0.22, 0.34, 0.44), Color(0.65, 0.85, 0.95), 1, 6))
	stage1_btn.pressed.connect(func() -> void: GameManager.go_to_stage(1))
	foot.add_child(stage1_btn)

	var replay4_btn: Button = Button.new()
	replay4_btn.text = "Ulangi Stage 4"
	replay4_btn.focus_mode = Control.FOCUS_NONE
	replay4_btn.add_theme_stylebox_override("normal", _make_box(Color(0.36, 0.22, 0.14), Color(0.85, 0.65, 0.3), 1, 6))
	replay4_btn.pressed.connect(func() -> void:
		close_epilog_overlay()
		retry_stage_requested.emit()
	)
	foot.add_child(replay4_btn)

	_epilog_next_btn = Button.new()
	_epilog_next_btn.text = "Lanjutkan →"
	_epilog_next_btn.custom_minimum_size = Vector2(180, 42)
	_epilog_next_btn.focus_mode = Control.FOCUS_NONE
	_epilog_next_btn.add_theme_font_size_override("font_size", 14)
	_epilog_next_btn.add_theme_stylebox_override("normal", _make_box(Color(0.22, 0.54, 0.28), Color(0.98, 0.84, 0.25), 2, 6))
	_epilog_next_btn.pressed.connect(_on_epilog_next_pressed)
	foot.add_child(_epilog_next_btn)


func _build_pause_overlay(parent: Control) -> void:
	_pause_overlay = ColorRect.new()
	_pause_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_overlay.color = Color(0.05, 0.03, 0.02, 0.72)
	_pause_overlay.visible = false
	parent.add_child(_pause_overlay)

	var box: PanelContainer = PanelContainer.new()
	box.anchor_left = 0.5
	box.anchor_right = 0.5
	box.anchor_top = 0.5
	box.anchor_bottom = 0.5
	box.offset_left = -245.0
	box.offset_right = 245.0
	box.offset_top = -278.0
	box.offset_bottom = 278.0
	box.add_theme_stylebox_override("panel", _make_box(Color(0.2, 0.13, 0.08, 0.98), Color(0.83, 0.63, 0.09), 3, 12))
	if use_lontar_style:
		box.add_theme_stylebox_override("panel", LONTAR_STYLE.frame("kayu", 22, 14))
	_pause_overlay.add_child(box)

	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 7)
	box.add_child(v)

	var lbl: Label = Label.new()
	lbl.text = "PERMAINAN DIJEDA"
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 22)
	lbl.add_theme_color_override("font_color", Color(0.98, 0.88, 0.52))
	if use_lontar_style:
		var icon := LONTAR_STYLE.icon("jeda", 38)
		icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(icon)
		lbl.text = "Permainan dijeda"
		LONTAR_STYLE.heading(lbl, 27)
	v.add_child(lbl)

	var sub: Label = Label.new()
	sub.text = "Wabah Meter dihentikan sementara."
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 13)
	sub.add_theme_color_override("font_color", Color(0.86, 0.82, 0.72))
	v.add_child(sub)

	var btn_resume: Button = Button.new()
	btn_resume.text = "Lanjutkan Permainan (Esc)"
	btn_resume.custom_minimum_size = Vector2(0, 40)
	btn_resume.focus_mode = Control.FOCUS_NONE
	btn_resume.add_theme_stylebox_override("normal", _make_box(Color(0.2, 0.5, 0.26), Color(0.85, 0.75, 0.25), 2, 6))
	btn_resume.pressed.connect(func() -> void: pause_button_pressed.emit())
	v.add_child(btn_resume)

	var btn_lontar: Button = Button.new()
	btn_lontar.text = "Buka Buku Lontar Usada (L)"
	btn_lontar.custom_minimum_size = Vector2(0, 38)
	btn_lontar.focus_mode = Control.FOCUS_NONE
	btn_lontar.add_theme_stylebox_override("normal", _make_box(Color(0.35, 0.24, 0.12), Color(0.83, 0.63, 0.09), 2, 6))
	btn_lontar.pressed.connect(func() -> void: lontar_button_pressed.emit())
	v.add_child(btn_lontar)

	_pause_retry_btn = Button.new()
	_pause_retry_btn.text = "Ulangi Stage dari Awal"
	_pause_retry_btn.custom_minimum_size = Vector2(0, 38)
	_pause_retry_btn.focus_mode = Control.FOCUS_NONE
	_pause_retry_btn.add_theme_stylebox_override("normal", _make_box(Color(0.5, 0.2, 0.16), Color(0.88, 0.55, 0.42), 2, 6))
	_pause_retry_btn.pressed.connect(func() -> void: retry_stage_requested.emit())
	v.add_child(_pause_retry_btn)

	var nav_hdr: Label = Label.new()
	nav_hdr.text = "Tujuan perjalanan" if use_lontar_style else "PILIH STAGE PROTOTYPE:"
	nav_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nav_hdr.add_theme_font_size_override("font_size", 12)
	nav_hdr.add_theme_color_override("font_color", Color(0.92, 0.84, 0.6))
	v.add_child(nav_hdr)

	_pause_stage1_btn = Button.new()
	_pause_stage1_btn.text = "Stage 1: Desa Girah"
	_pause_stage1_btn.custom_minimum_size = Vector2(0, 35)
	_pause_stage1_btn.focus_mode = Control.FOCUS_NONE
	_pause_stage1_btn.add_theme_stylebox_override("normal", _make_box(Color(0.18, 0.34, 0.44), Color(0.65, 0.85, 0.95), 2, 6))
	_pause_stage1_btn.pressed.connect(func() -> void: GameManager.go_to_stage(1))
	v.add_child(_pause_stage1_btn)

	_pause_stage2_btn = Button.new()
	_pause_stage2_btn.text = "Stage 2: Hutan Bambu & Sendang Girah"
	_pause_stage2_btn.custom_minimum_size = Vector2(0, 35)
	_pause_stage2_btn.focus_mode = Control.FOCUS_NONE
	_pause_stage2_btn.add_theme_stylebox_override("normal", _make_box(Color(0.18, 0.34, 0.44), Color(0.65, 0.85, 0.95), 2, 6))
	_pause_stage2_btn.pressed.connect(func() -> void: GameManager.go_to_stage(2))
	v.add_child(_pause_stage2_btn)

	_pause_stage3_btn = Button.new()
	_pause_stage3_btn.text = "Stage 3: Sekitar Pedepokan Girah"
	_pause_stage3_btn.custom_minimum_size = Vector2(0, 35)
	_pause_stage3_btn.focus_mode = Control.FOCUS_NONE
	_pause_stage3_btn.add_theme_stylebox_override("normal", _make_box(Color(0.34, 0.18, 0.46), Color(0.84, 0.62, 0.98), 2, 6))
	_pause_stage3_btn.pressed.connect(func() -> void: GameManager.go_to_stage(3))
	v.add_child(_pause_stage3_btn)

	_pause_stage4_btn = Button.new()
	_pause_stage4_btn.text = "Stage 4: Altar Kuil Durga (Boss)"
	_pause_stage4_btn.custom_minimum_size = Vector2(0, 35)
	_pause_stage4_btn.focus_mode = Control.FOCUS_NONE
	_pause_stage4_btn.add_theme_stylebox_override("normal", _make_box(Color(0.46, 0.14, 0.24), Color(0.98, 0.62, 0.72), 2, 6))
	_pause_stage4_btn.pressed.connect(func() -> void: GameManager.go_to_stage(4))
	v.add_child(_pause_stage4_btn)

	var btn_pause_menu: Button = Button.new()
	btn_pause_menu.text = "Kembali ke Menu Utama"
	btn_pause_menu.custom_minimum_size = Vector2(0, 36)
	btn_pause_menu.focus_mode = Control.FOCUS_NONE
	btn_pause_menu.add_theme_stylebox_override("normal", _make_box(Color(0.27, 0.20, 0.14), Color(0.86, 0.70, 0.36), 2, 6))
	btn_pause_menu.pressed.connect(func() -> void: GameManager.go_to_main_menu())
	v.add_child(btn_pause_menu)


func _build_end_overlay(parent: Control) -> void:
	_end_overlay = ColorRect.new()
	_end_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_end_overlay.color = Color(0.05, 0.03, 0.03, 0.8)
	_end_overlay.visible = false
	parent.add_child(_end_overlay)

	var box: PanelContainer = PanelContainer.new()
	box.anchor_left = 0.5
	box.anchor_right = 0.5
	box.anchor_top = 0.5
	box.anchor_bottom = 0.5
	box.offset_left = -315.0
	box.offset_right = 315.0
	box.offset_top = -255.0
	box.offset_bottom = 255.0
	box.add_theme_stylebox_override("panel", _make_box(Color(0.2, 0.13, 0.08, 0.98), Color(0.88, 0.68, 0.14), 3, 12))
	if use_lontar_style:
		_end_frame = box
		box.offset_left = -350
		box.offset_right = 350
		box.offset_top = -302
		box.offset_bottom = 302
		box.add_theme_stylebox_override("panel", LONTAR_STYLE.frame("kayu", 26, 17))
	_end_overlay.add_child(box)

	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	box.add_child(v)

	_end_title_label = Label.new()
	_end_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_end_title_label.add_theme_font_size_override("font_size", 21)
	_end_title_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
	if use_lontar_style:
		_end_icon = LONTAR_STYLE.icon("berhasil", 47)
		_end_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(_end_icon)
		_end_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		LONTAR_STYLE.heading(_end_title_label, 26)
	v.add_child(_end_title_label)

	_end_stars_label = Label.new()
	_end_stars_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_end_stars_label.add_theme_font_size_override("font_size", 20)
	_end_stars_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.2))
	v.add_child(_end_stars_label)

	_end_route_map = WorldRouteMapScript.new()
	_end_route_map.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(_end_route_map)

	_end_body_label = Label.new()
	_end_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_end_body_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_end_body_label.add_theme_font_size_override("font_size", 14)
	_end_body_label.add_theme_color_override("font_color", Color(0.95, 0.92, 0.84))
	if use_lontar_style:
		var scroll := ScrollContainer.new()
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_end_body_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_child(scroll)
		scroll.add_child(_end_body_label)
	else:
		v.add_child(_end_body_label)

	_end_primary_btn = Button.new()
	_end_primary_btn.text = "Lanjutkan"
	_end_primary_btn.custom_minimum_size = Vector2(0, 46)
	_end_primary_btn.focus_mode = Control.FOCUS_NONE
	_end_primary_btn.add_theme_font_size_override("font_size", 15)
	_end_primary_btn.add_theme_stylebox_override("normal", _make_box(Color(0.2, 0.54, 0.28), Color(0.95, 0.8, 0.25), 2, 8))
	_end_primary_btn.pressed.connect(_on_end_primary_pressed)
	v.add_child(_end_primary_btn)

	var end_sec_row: HBoxContainer = HBoxContainer.new()
	end_sec_row.add_theme_constant_override("separation", 8)
	v.add_child(end_sec_row)

	_end_secondary_btn = Button.new()
	_end_secondary_btn.text = "Ulangi Stage"
	_end_secondary_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_end_secondary_btn.custom_minimum_size = Vector2(0, 40)
	_end_secondary_btn.focus_mode = Control.FOCUS_NONE
	_end_secondary_btn.add_theme_font_size_override("font_size", 14)
	_end_secondary_btn.add_theme_stylebox_override("normal", _make_box(Color(0.32, 0.21, 0.13), Color(0.75, 0.56, 0.22), 2, 8))
	_end_secondary_btn.pressed.connect(_on_end_secondary_pressed)
	end_sec_row.add_child(_end_secondary_btn)

	var end_menu_btn: Button = Button.new()
	end_menu_btn.text = "Menu Utama"
	end_menu_btn.custom_minimum_size = Vector2(150, 40)
	end_menu_btn.focus_mode = Control.FOCUS_NONE
	end_menu_btn.add_theme_font_size_override("font_size", 14)
	end_menu_btn.add_theme_stylebox_override("normal", _make_box(Color(0.24, 0.19, 0.14), Color(0.84, 0.68, 0.36), 2, 8))
	end_menu_btn.pressed.connect(func() -> void: GameManager.go_to_main_menu())
	end_sec_row.add_child(end_menu_btn)


## --- Signal Handlers ---

func _on_character_changed(character_id: int) -> void:
	if use_lontar_style:
		var is_wira := character_id == GameManager.ActiveCharacter.TABIB
		_char_portrait.portrait_id = "tabib" if is_wira else "bahula"
		_char_panel.add_theme_stylebox_override("panel", LONTAR_STYLE.frame("sirih" if is_wira else "bara", 10, 7))
		_char_name_label.text = "Tabib Wira" if is_wira else "Mpu Bahula"
		_char_controls_label.text = "WASD · E Periksa · R Kuali · L Lontar" if is_wira else "WASD · RMB Dash · Spasi Tebas · E Petik"
		return
	if character_id == GameManager.ActiveCharacter.TABIB:
		if _char_portrait != null:
			_char_portrait.portrait_id = "tabib"
		_char_panel.add_theme_stylebox_override("panel", _make_box(Color(0.14, 0.29, 0.17, 0.94), Color(0.42, 0.82, 0.48), 2, 8))
		if GameManager.current_stage == 4:
			_char_name_label.text = "TABIB WIRA (Lingkaran Aman • Altar Durga)"
			_char_controls_label.text = "WASD + Shift | R: Racik Penawar | E: Lontar Penawar | L: Lontar"
		elif GameManager.current_stage == 3:
			_char_name_label.text = "TABIB WIRA (Zona Aman • Pedepokan)"
			_char_controls_label.text = "WASD + Shift(Sprint) | E: Diagnosa | R: Kuali | L: Lontar"
		elif GameManager.current_stage == 2:
			_char_name_label.text = "TABIB WIRA (Zona Aman • Sendang)"
			_char_controls_label.text = "WASD + Shift(Sprint) | E: Diagnosa | R: Kuali | L: Lontar"
		else:
			_char_name_label.text = "TABIB WIRA (Zona Aman • Desa)"
			_char_controls_label.text = "WASD + Shift(Sprint) | E: Diagnosa | R: Kuali | L: Lontar"
	else:
		if _char_portrait != null:
			_char_portrait.portrait_id = "bahula"
		_char_panel.add_theme_stylebox_override("panel", _make_box(Color(0.36, 0.13, 0.11, 0.94), Color(0.92, 0.45, 0.28), 2, 8))
		if GameManager.current_stage == 4:
			_char_name_label.text = "MPU BAHULA (Arena Altar Kuil Durga)"
			_char_controls_label.text = "WASD + Shift | RMB: Dash | Spasi: Tebas Pilar | E: Panen"
		elif GameManager.current_stage == 3:
			_char_name_label.text = "MPU BAHULA (Pelataran Pedepokan)"
			_char_controls_label.text = "WASD + Shift(Sprint) | RMB: Dash | Spasi: Tebas | E: Segel/Petik"
		elif GameManager.current_stage == 2:
			_char_name_label.text = "MPU BAHULA (Zona Kabut)"
			_char_controls_label.text = "WASD + Shift(Sprint) | RMB: Dash | Spasi: Tebas | E: Petik"
		else:
			_char_name_label.text = "MPU BAHULA (Ekspedisi Hutan)"
			_char_controls_label.text = "WASD + Shift(Sprint) | RMB: Dash | Spasi: Tebas | E: Petik"


func _on_plague_updated(value: float, is_paused: bool) -> void:
	if _plague_bar == null or _plague_label == null:
		return
	_plague_bar.value = value
	var status_tag: String = ""
	if GameManager.north_gate_unlocked:
		status_tag = "  [REDA • KE GERBANG UTARA]"
	elif is_paused:
		status_tag = "  [DIJEDA]"
	_plague_label.text = "WABAH METER: %.0f%%%s" % [value, status_tag]
	if use_lontar_style:
		var label := " · Reda" if GameManager.north_gate_unlocked else (" · Jeda" if is_paused else "")
		_plague_label.text = "Wabah %.0f%%%s" % [value, label]

	if value >= 75.0:
		_plague_bar_fill_style.bg_color = Color(0.84, 0.2, 0.2)
	elif value >= 45.0:
		_plague_bar_fill_style.bg_color = Color(0.88, 0.56, 0.16)
	else:
		_plague_bar_fill_style.bg_color = Color(0.24, 0.66, 0.36)


func _on_score_updated(total_score: int, _delta: int, streak: int, _reason: String) -> void:
	if _score_label != null:
		_score_label.text = ("★ " if use_lontar_style else "") + _format_score_number(total_score)
	if _streak_label != null:
		_streak_label.text = ("%dx" % streak) if use_lontar_style else ("Streak %dx" % streak)
		if streak >= 2:
			_streak_label.add_theme_color_override("font_color", Color(0.98, 0.94, 0.56))
		elif streak == 1:
			_streak_label.add_theme_color_override("font_color", Color(0.76, 0.96, 0.78))
		else:
			_streak_label.add_theme_color_override("font_color", Color(0.78, 0.75, 0.65))
	if _streak_badge != null:
		if use_lontar_style:
			_streak_badge.visible = (streak >= 1)
		var badge_sb: StyleBoxFlat
		if streak >= 2:
			badge_sb = _make_box(Color(0.28, 0.22, 0.08, 0.96), Color(0.95, 0.80, 0.34, 0.95), 1, 6)
		elif streak == 1:
			badge_sb = _make_box(Color(0.15, 0.24, 0.16, 0.95), Color(0.56, 0.84, 0.58, 0.85), 1, 6)
		else:
			badge_sb = _make_box(Color(0.16, 0.14, 0.11, 0.92), Color(0.62, 0.54, 0.36, 0.65), 1, 6)
		badge_sb.content_margin_left = 6
		badge_sb.content_margin_right = 6
		badge_sb.content_margin_top = 1
		badge_sb.content_margin_bottom = 1
		_streak_badge.add_theme_stylebox_override("panel", badge_sb)


func _format_score_number(val: int) -> String:
	var neg: bool = val < 0
	var s: String = str(absi(val))
	var out: String = ""
	var count: int = 0
	for i in range(s.length() - 1, -1, -1):
		if count > 0 and count % 3 == 0:
			out = "." + out
		out = s[i] + out
		count += 1
	return ("-" + out) if neg else out


func _on_bahula_hp_changed(current_hp: int, max_hp: int) -> void:
	if _bahula_hp_bar != null:
		_bahula_hp_bar.max_value = float(max_hp)
		_bahula_hp_bar.value = float(current_hp)
	if _bahula_hp_label != null:
		_bahula_hp_label.text = ("%d" % current_hp) if use_lontar_style else ("HP Bahula: %d/%d" % [current_hp, max_hp])


func _on_dash_cd_updated(remaining: float, _duration: float) -> void:
	if _dash_status_label == null:
		return
	if use_lontar_style:
		_dash_status_label.visible = (remaining > 0.02)
		if remaining > 0.02:
			_dash_status_label.text = "%.1fs" % remaining
			_dash_status_label.add_theme_color_override("font_color", Color("#f2d074"))
		return
	if remaining <= 0.02:
		_dash_status_label.text = "Shift: Sprint 1.5x"
		_dash_status_label.add_theme_color_override("font_color", Color(0.98, 0.88, 0.45))
	else:
		_dash_status_label.text = "Dash(RMB): %.1fs" % remaining
		_dash_status_label.add_theme_color_override("font_color", Color(0.8, 0.72, 0.65))


func _on_retreat_cd_updated(remaining: float) -> void:
	if _dash_status_label == null:
		return
	if use_lontar_style:
		_dash_status_label.visible = (remaining > 0.0)
		if remaining > 0.0:
			_dash_status_label.text = "Pulih %ds" % int(ceilf(remaining))
			_dash_status_label.add_theme_color_override("font_color", Color("#ff887a"))
		return
	if remaining > 0.0:
		_dash_status_label.text = "Pulih: %.0fs" % ceilf(remaining)
		_dash_status_label.add_theme_color_override("font_color", Color(1.0, 0.48, 0.45))
	else:
		_dash_status_label.text = "Shift: Sprint 1.5x"
		_dash_status_label.add_theme_color_override("font_color", Color(0.98, 0.88, 0.45))


func _on_bahula_pouch_changed(total_count: int, _pouch_dict: Dictionary) -> void:
	if _bahula_pouch_label == null:
		return
	if use_lontar_style:
		_bahula_pouch_label.visible = (total_count > 0)
		if total_count > 0:
			_bahula_pouch_label.text = "+%d" % total_count
			_bahula_pouch_label.tooltip_text = "Kantong Bahula membawa %d herbal hutan (kembali ke desa untuk setor)" % total_count
		return
	if total_count > 0:
		_bahula_pouch_label.text = "Kantong Bahula: %d bahan  (Kembali ke Desa/Tabib untuk setor!)" % total_count
		_bahula_pouch_label.add_theme_color_override("font_color", Color(0.55, 1.0, 0.65))
	else:
		_bahula_pouch_label.text = "Kantong Bahula: 0 bahan"
		_bahula_pouch_label.add_theme_color_override("font_color", Color(0.84, 0.82, 0.75))


func _on_patient_diagnosed(_patient_data: Dictionary) -> void:
	_refresh_diagnosis_panel()


func _on_patient_cured(_patient_id: String, cured_count: int, total_count: int) -> void:
	if _patient_counter_label != null:
		if GameManager.is_boss_stage:
			var broken: int = GameManager.boss_max_phases - GameManager.boss_shields_remaining
			if use_lontar_style:
				_patient_counter_label.text = ("Boss %d/%d ✓" % [broken, GameManager.boss_max_phases]) if GameManager.boss_shields_remaining <= 0 else ("Fase %d/%d" % [GameManager.boss_phase, GameManager.boss_max_phases])
			else:
				_patient_counter_label.text = "Fase Boss: %d/%d (%d Perisai Hancur)" % [GameManager.boss_phase, GameManager.boss_max_phases, broken]
			_patient_counter_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.42))
		elif GameManager.north_gate_unlocked:
			_patient_counter_label.text = ("%d/%d ✓ → Utara" % [cured_count, total_count]) if use_lontar_style else ("Warga: %d/%d ✓ → GERBANG UTARA!" % [cured_count, total_count])
			_patient_counter_label.add_theme_color_override("font_color", Color(0.45, 1.0, 0.62))
		else:
			_patient_counter_label.text = ("Warga %d/%d" % [cured_count, total_count]) if use_lontar_style else ("Warga Sembuh: %d / %d" % [cured_count, total_count])
			_patient_counter_label.add_theme_color_override("font_color", Color(0.68, 0.96, 0.72))
	_refresh_diagnosis_panel()


func _on_all_patients_cured() -> void:
	_on_patient_cured("", GameManager.cured_patients, GameManager.total_patients)
	_refresh_seal_hud()
	_refresh_boss_hud()


func _on_boss_phase_changed(_phase: int, _max_phases: int, _phase_name: String, _symptoms: Array) -> void:
	_on_patient_cured("", 0, 0)
	_refresh_boss_hud()


func _on_boss_shield_state_changed(_is_vuln: bool, _vuln_rem: float, _pil_alive: int, _pil_tot: int) -> void:
	_refresh_boss_hud()


func _on_boss_phase_broken(_broken: int, _remaining: int) -> void:
	_on_patient_cured("", 0, 0)
	_refresh_boss_hud()


func _on_boss_resolve_changed(_cur_hp: int, _max_hp: int, _phase: int) -> void:
	_refresh_boss_hud()


func _refresh_boss_hud() -> void:
	if _boss_strip == null:
		return
	var active: bool = GameManager.is_boss_stage
	if _boss_compact_pill != null:
		_boss_compact_pill.visible = active and use_lontar_style
	_boss_strip.visible = active and ((not use_lontar_style) or _boss_strip_expanded)
	if not active:
		_boss_strip_expanded = false
		if _boss_sim_bar != null:
			_boss_sim_bar.visible = false
		return
	if _boss_compact_btn != null:
		var arrow: String = "▴" if _boss_strip_expanded else "▾"
		if GameManager.boss_is_vulnerable:
			_boss_compact_btn.text = "GOYAH %.0fs! Wira [E] %s" % [ceilf(GameManager.boss_vulnerable_timer), arrow]
			_boss_compact_btn.add_theme_stylebox_override("normal", _make_box(Color(0.22, 0.44, 0.18, 0.98), Color(1.0, 0.88, 0.30, 0.98), 2, 5))
			_boss_compact_btn.add_theme_color_override("font_color", Color(1.0, 0.96, 0.62))
		else:
			_boss_compact_btn.text = "Fase %d/%d · Amarah %d/%d %s" % [GameManager.boss_phase, GameManager.boss_max_phases, GameManager.boss_resolve_hp, GameManager.boss_resolve_max, arrow]
			_boss_compact_btn.add_theme_stylebox_override("normal", _make_box(Color(0.32, 0.13, 0.34, 0.96), Color(0.94, 0.48, 0.78, 0.92), 1, 5))
			_boss_compact_btn.add_theme_color_override("font_color", Color(1.0, 0.90, 0.96))
	if _boss_phase_label != null:
		_boss_phase_label.text = "BOSS: CALON ARANG — FASE %d/%d: %s" % [GameManager.boss_phase, GameManager.boss_max_phases, GameManager.boss_phase_name]
	if _boss_shield_badge != null and _boss_shield_label != null:
		if GameManager.boss_is_vulnerable:
			_boss_shield_badge.add_theme_stylebox_override("panel", _make_box(Color(0.18, 0.44, 0.24), Color(0.96, 0.85, 0.24), 2, 5))
			_boss_shield_label.text = "GOYAH %.1fs • [Tab] Wira Maju & Lempar Penawar [E]!" % GameManager.boss_vulnerable_timer
			_boss_shield_label.add_theme_color_override("font_color", Color(1.0, 0.96, 0.56))
		else:
			_boss_shield_badge.add_theme_stylebox_override("panel", _make_box(Color(0.36, 0.14, 0.48), Color(0.84, 0.45, 1.0), 2, 5))
			_boss_shield_label.text = "Amarah: %d/%d • Tebas Bahula!" % [GameManager.boss_resolve_hp, GameManager.boss_resolve_max]
			_boss_shield_label.add_theme_color_override("font_color", Color(0.98, 0.86, 1.0))
	if _boss_tags_label != null:
		var req_tags: Array[String] = AlchemyDatabase.get_required_tags_for_symptoms(GameManager.boss_active_symptoms)
		_boss_tags_label.text = "Penawar Suci Butuh Tag: %s" % AlchemyDatabase.format_tag_list(req_tags)


func open_stage4_ratna_dialog() -> void:
	open_bharada_dialog()


func open_bharada_dialog() -> void:
	if _bharada_dialog_overlay == null or GameManager.stage_ended:
		return
	close_active_submodal()
	_bharada_page_idx = 0
	_bharada_dialog_overlay.visible = true
	GameManager.set_plague_paused("bharada_dialog", true)
	GameManager.set_modal_open("bharada_dialog", true)
	_refresh_bharada_dialog()


func close_bharada_dialog() -> void:
	if _bharada_dialog_overlay == null or not _bharada_dialog_overlay.visible:
		return
	_bharada_dialog_overlay.visible = false
	GameManager.set_plague_paused("bharada_dialog", false)
	GameManager.set_modal_open("bharada_dialog", false)


func _refresh_bharada_dialog() -> void:
	if _bharada_dialog_label == null:
		return
	_bharada_page_idx = clampi(_bharada_page_idx, 0, BHARADA_DIALOG_PAGES.size() - 1)
	_bharada_dialog_label.text = BHARADA_DIALOG_PAGES[_bharada_page_idx]
	if _bharada_page_label != null:
		_bharada_page_label.text = "Arahan %d / %d" % [_bharada_page_idx + 1, BHARADA_DIALOG_PAGES.size()]
	if _bharada_next_btn != null:
		_bharada_next_btn.text = "Mulai Pertarungan Boss ✓" if _bharada_page_idx >= BHARADA_DIALOG_PAGES.size() - 1 else "Lanjutkan →"


func _on_bharada_next_pressed() -> void:
	if _bharada_page_idx < BHARADA_DIALOG_PAGES.size() - 1:
		_bharada_page_idx += 1
		_refresh_bharada_dialog()
	else:
		close_bharada_dialog()


func open_epilog_overlay() -> void:
	if _epilog_overlay == null:
		return
	_epilog_page_idx = 0
	_epilog_overlay.visible = true
	GameManager.set_plague_paused("epilog", true)
	GameManager.set_modal_open("epilog", true)
	_refresh_epilog_overlay()


func close_epilog_overlay() -> void:
	if _epilog_overlay == null or not _epilog_overlay.visible:
		return
	_epilog_overlay.visible = false
	GameManager.set_plague_paused("epilog", false)
	GameManager.set_modal_open("epilog", false)


func _refresh_epilog_overlay() -> void:
	if _epilog_text_label == null:
		return
	_epilog_page_idx = clampi(_epilog_page_idx, 0, EPILOG_PAGES.size() - 1)
	_epilog_text_label.text = EPILOG_PAGES[_epilog_page_idx]
	if _epilog_page_label != null:
		_epilog_page_label.text = "Epilog %d / %d" % [_epilog_page_idx + 1, EPILOG_PAGES.size()]
	if _epilog_next_btn != null:
		_epilog_next_btn.text = "Selesai & Tutup ✓" if _epilog_page_idx >= EPILOG_PAGES.size() - 1 else "Lanjutkan →"


func _on_epilog_next_pressed() -> void:
	if _epilog_page_idx < EPILOG_PAGES.size() - 1:
		_epilog_page_idx += 1
		_refresh_epilog_overlay()
	else:
		close_epilog_overlay()
		if _end_overlay != null:
			_end_overlay.visible = true
	_refresh_boss_hud()


func _on_seal_state_changed(_seal_id: int, _is_active: bool, _deact: int, _total: int) -> void:
	_refresh_seal_hud()
	if _seal_detail_overlay != null and _seal_detail_overlay.visible:
		_refresh_seal_detail_modal()


func _on_sim_seal_pressed() -> void:
	var deactivated_id: int = GameManager.simulate_next_seal()
	if deactivated_id == 0:
		EventBus.feedback_requested.emit("GOOD", "SEMUA SEGEL SUDAH NONAKTIF", "3/3 Batu Segel Lipyakara telah berhasil dinonaktifkan!")


func _refresh_seal_hud() -> void:
	var has_seals: bool = GameManager.total_seals > 0
	if _seal_counter_label != null:
		_seal_counter_label.visible = has_seals
		if has_seals:
			_seal_counter_label.text = "|  Batu Segel: %d/%d" % [GameManager.deactivated_seals, GameManager.total_seals]
			_seal_counter_label.add_theme_color_override(
				"font_color",
				Color(0.55, 1.0, 0.68) if GameManager.deactivated_seals >= GameManager.total_seals else Color(0.88, 0.68, 1.0)
			)
	if _seal_hud_btn != null:
		_seal_hud_btn.visible = has_seals
	if _seal_compact_pill != null:
		_seal_compact_pill.visible = has_seals and use_lontar_style
		if has_seals and _seal_compact_btn != null:
			_seal_compact_btn.text = "Segel %d/%d %s" % [GameManager.deactivated_seals, GameManager.total_seals, "▴" if _seal_strip_expanded else "▾"]
	if _seal_mission_strip != null:
		_seal_mission_strip.visible = has_seals and ((not use_lontar_style) or _seal_strip_expanded)
	if not has_seals:
		_seal_strip_expanded = false
		if _sim_bar != null:
			_sim_bar.visible = false
		return

	for i in range(_seal_strip_badges.size()):
		var seal_idx: int = i + 1
		var active_val: bool = GameManager.is_seal_active(seal_idx)
		var badge: PanelContainer = _seal_strip_badges[i]
		var blbl: Label = _seal_strip_labels[i]
		if active_val:
			badge.add_theme_stylebox_override("panel", _make_box(Color(0.36, 0.14, 0.48), Color(0.84, 0.45, 1.0), 2, 5))
			blbl.text = "Segel %d: Aktif" % seal_idx
			blbl.add_theme_color_override("font_color", Color(0.98, 0.86, 1.0))
		else:
			badge.add_theme_stylebox_override("panel", _make_box(Color(0.16, 0.38, 0.22), Color(0.95, 0.82, 0.24), 2, 5))
			blbl.text = "Segel %d: Nonaktif ✓" % seal_idx
			blbl.add_theme_color_override("font_color", Color(0.82, 1.0, 0.72))

	if _seal_rate_label != null:
		var pct: int = int(round(GameManager.get_seal_plague_factor() * 100.0))
		var eff_rate: float = GameManager.plague_rate_per_sec * GameManager.get_seal_plague_factor()
		_seal_rate_label.text = "Laju Wabah: %d%% (+%.2f%%/dtk) • Nonaktif memperlambat Wabah" % [pct, eff_rate]


func open_seal_detail_modal() -> void:
	if _seal_detail_overlay == null or GameManager.stage_ended:
		return
	close_active_submodal()
	_seal_detail_overlay.visible = true
	GameManager.set_plague_paused("seal_detail", true)
	GameManager.set_modal_open("seal_detail", true)
	_refresh_seal_detail_modal()


func close_seal_detail_modal() -> void:
	if _seal_detail_overlay == null or not _seal_detail_overlay.visible:
		return
	_seal_detail_overlay.visible = false
	GameManager.set_plague_paused("seal_detail", false)
	GameManager.set_modal_open("seal_detail", false)


func _refresh_seal_detail_modal() -> void:
	if _seal_detail_rate_label != null:
		var pct: int = int(round(GameManager.get_seal_plague_factor() * 100.0))
		var eff_rate: float = GameManager.plague_rate_per_sec * GameManager.get_seal_plague_factor()
		_seal_detail_rate_label.text = (
			"Setiap Batu Segel Lipyakara yang dinonaktifkan memperlambat laju Wabah Meter secara permanen "
			+ "(0/3 = 100%%, 1/3 = 75%%, 2/3 = 50%%, 3/3 = 30%%).\n"
			+ "Status Saat Ini: %d/%d Segel Nonaktif  •  Laju Wabah Aktif: %d%% (+%.2f%%/detik)"
		) % [GameManager.deactivated_seals, GameManager.total_seals, pct, eff_rate]

	if _seal_detail_cards_vbox == null:
		return
	for ch in _seal_detail_cards_vbox.get_children():
		ch.queue_free()

	var seal_specs: Array = [
		[1, "Segel 1 — Pelataran Barat Laut Pedepokan", "Dijaga Murid Teluh Girah (proyektil kabut kembar). Di sekitar segel tumbuh Daun Bidara [suci_teluh] dan Temu Putih [detoks]."],
		[2, "Segel 2 — Gerbang Tengah Pelataran Lipyakara", "Dijaga Roh Penjaga Lipyakara (HP 85, charge lurus cahaya kuning). Dekat Kayu Cendana [suci_teluh] dan Kulit Kayu Pule [detoks]."],
		[3, "Segel 3 — Pelataran Timur Laut Pedepokan", "Dijaga Murid Teluh Girah. Dekat Bunga Kenanga [suci_teluh], Pasak Bumi, dan waspadai Kecubung [! TOKSIK]."],
	]
	for spec in seal_specs:
		var sid: int = int(spec[0])
		var sname: String = String(spec[1])
		var sdesc: String = String(spec[2])
		var is_act: bool = GameManager.is_seal_active(sid)

		var card: PanelContainer = PanelContainer.new()
		var bg: Color = Color(0.28, 0.12, 0.38) if is_act else Color(0.14, 0.34, 0.2)
		var border: Color = Color(0.84, 0.45, 1.0) if is_act else Color(0.95, 0.82, 0.24)
		card.add_theme_stylebox_override("panel", _make_box(bg, border, 2, 8))
		_seal_detail_cards_vbox.add_child(card)

		var cv: VBoxContainer = VBoxContainer.new()
		cv.add_theme_constant_override("separation", 4)
		card.add_child(cv)

		var top_r: HBoxContainer = HBoxContainer.new()
		cv.add_child(top_r)

		var title_l: Label = Label.new()
		title_l.text = sname
		title_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title_l.add_theme_font_size_override("font_size", 14)
		title_l.add_theme_color_override("font_color", Color(0.98, 0.92, 1.0) if is_act else Color(0.94, 1.0, 0.72))
		top_r.add_child(title_l)

		var st_lbl: Label = Label.new()
		st_lbl.text = "● AKTIF (Kutukan Ungu)" if is_act else "★ NONAKTIF (Emas / Hijau ✓)"
		st_lbl.add_theme_font_size_override("font_size", 13)
		st_lbl.add_theme_color_override("font_color", Color(0.95, 0.68, 1.0) if is_act else Color(0.65, 1.0, 0.72))
		top_r.add_child(st_lbl)

		var desc_l: Label = Label.new()
		desc_l.text = sdesc
		desc_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_l.add_theme_font_size_override("font_size", 12)
		desc_l.add_theme_color_override("font_color", Color(0.92, 0.88, 0.96) if is_act else Color(0.84, 0.96, 0.86))
		cv.add_child(desc_l)


func open_inventory_modal() -> void:
	if _inventory_overlay == null or GameManager.stage_ended:
		return
	close_active_submodal()
	_inventory_overlay.visible = true
	GameManager.set_plague_paused("inventory_modal", true)
	GameManager.set_modal_open("inventory_modal", true)
	_refresh_inventory_modal()


func close_inventory_modal() -> void:
	if _inventory_overlay == null or not _inventory_overlay.visible:
		return
	_inventory_overlay.visible = false
	GameManager.set_plague_paused("inventory_modal", false)
	GameManager.set_modal_open("inventory_modal", false)


func _refresh_inventory_modal() -> void:
	if _inventory_hint_label != null:
		_inventory_hint_label.text = (
			"Menampilkan stok Kantong Bersama + daftar herbal Stage 3 & pendukung Stage 1–2. "
			+ "Perhatikan tag [Penawar Suci / suci_teluh] untuk menyembuhkan Kutukan Kabut, serta peringatan TOKSIK pada Kecubung Gunung."
		)
		if use_lontar_style:
			_inventory_hint_label.text = "Stok kantong bersama dan tag efek tiap bahan. Kecubung ditandai sebagai bahan beracun."
	if _inventory_list_vbox == null:
		return
	for ch in _inventory_list_vbox.get_children():
		ch.queue_free()

	var priority_ids: Array[String] = [
		"bunga_wijayakusuma", "daun_bidara", "kayu_cendana", "bunga_kenanga", "temu_putih", "pasak_bumi", "kulit_pule", "biji_kecubung",
		"sambiloto", "temulawak", "kunyit", "jahe_merah", "asam_jawa", "daun_sirih", "brotowali", "pegagan", "bunga_melati", "cengkeh", "kayu_secang"
	]
	var displayed: Dictionary = {}
	var ordered_ids: Array[String] = []
	for pid in priority_ids:
		ordered_ids.append(pid)
		displayed[pid] = true
	for k in GameManager.get_available_herbs().keys():
		var ks: String = String(k)
		if not displayed.has(ks):
			ordered_ids.append(ks)
			displayed[ks] = true

	for hid in ordered_ids:
		var herb: Dictionary = AlchemyDatabase.get_herb(hid)
		if herb.is_empty():
			continue
		var stock: int = GameManager.get_herb_count(hid)
		var tags: Array = herb.get("effect_tags", [])
		var is_toxic: bool = tags.has("toksik")
		var is_sacred: bool = tags.has("suci_teluh")

		var card: PanelContainer = PanelContainer.new()
		var bg: Color = Color(0.32, 0.11, 0.36) if is_toxic else (Color(0.28, 0.22, 0.1) if is_sacred else Color(0.22, 0.15, 0.1))
		var border: Color = Color(0.95, 0.36, 0.62) if is_toxic else (Color(0.95, 0.8, 0.22) if is_sacred else AlchemyDatabase.get_herb_color(hid))
		card.add_theme_stylebox_override("panel", _make_box(bg, border, 2, 7))
		_inventory_list_vbox.add_child(card)

		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		card.add_child(row)

		row.add_child(HERB_ICON.make(herb, 22.0))

		var info_v: VBoxContainer = VBoxContainer.new()
		info_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_v.add_theme_constant_override("separation", 2)
		row.add_child(info_v)

		var title_line: String = "%s (%s)  —  Stok: %d  •  %s" % [
			String(herb.get("name", hid)),
			String(herb.get("local_name", "")),
			stock,
			String(herb.get("location_label", ""))
		]
		if is_toxic:
			title_line += "   [⚠ BAHAYA TOKSIK!]"
		elif is_sacred:
			title_line += "   [★ HERBAL SAKRAL: suci_teluh]"

		var t_lbl: Label = Label.new()
		t_lbl.text = title_line
		t_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t_lbl.add_theme_font_size_override("font_size", 13)
		t_lbl.add_theme_color_override("font_color", Color(1.0, 0.82, 0.94) if is_toxic else (Color(1.0, 0.92, 0.54) if is_sacred else Color(0.98, 0.94, 0.84)))
		info_v.add_child(t_lbl)

		var tag_flow: HFlowContainer = HFlowContainer.new()
		tag_flow.add_theme_constant_override("h_separation", 6)
		tag_flow.add_theme_constant_override("v_separation", 4)
		info_v.add_child(tag_flow)
		for tid_raw in tags:
			var tid: String = String(tid_raw)
			if use_lontar_style:
				tag_flow.add_child(LONTAR_STYLE.tag_chip(tid))
				continue
			var tpill: PanelContainer = PanelContainer.new()
			var tcol: Color = AlchemyDatabase.get_tag_color(tid)
			tpill.add_theme_stylebox_override("panel", _make_box(tcol, tcol.lightened(0.28), 1, 4))
			var tpl: Label = Label.new()
			tpl.text = "%s (%s)" % [AlchemyDatabase.get_tag_label(tid), tid]
			tpl.add_theme_font_size_override("font_size", 10)
			tpl.add_theme_color_override("font_color", Color(0.08, 0.06, 0.05) if tcol.get_luminance() > 0.6 else Color(1.0, 1.0, 1.0))
			tpill.add_child(tpl)
			tag_flow.add_child(tpill)

		if is_toxic:
			var wlbl: Label = Label.new()
			wlbl.text = "⚠ PERINGATAN BAHAYA: Beracun jika diracik tanpa herbal bertag [Penawar Racun / detoks] seperti Temu Putih, Kulit Pule, Temulawak, atau Sambiloto!"
			wlbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			wlbl.add_theme_font_size_override("font_size", 11)
			wlbl.add_theme_color_override("font_color", Color(1.0, 0.68, 0.78))
			info_v.add_child(wlbl)


func open_ratna_dialog() -> void:
	if _ratna_dialog_overlay == null or GameManager.stage_ended:
		return
	close_active_submodal()
	_ratna_page_idx = 0
	_ratna_dialog_overlay.visible = true
	GameManager.set_plague_paused("ratna_dialog", true)
	GameManager.set_modal_open("ratna_dialog", true)
	_refresh_ratna_dialog()


func close_ratna_dialog() -> void:
	if _ratna_dialog_overlay == null or not _ratna_dialog_overlay.visible:
		return
	_ratna_dialog_overlay.visible = false
	GameManager.set_plague_paused("ratna_dialog", false)
	GameManager.set_modal_open("ratna_dialog", false)


func _refresh_ratna_dialog() -> void:
	if _ratna_dialog_label == null:
		return
	_ratna_page_idx = clampi(_ratna_page_idx, 0, RATNA_DIALOG_PAGES.size() - 1)
	_ratna_dialog_label.text = RATNA_DIALOG_PAGES[_ratna_page_idx]
	if _ratna_page_label != null:
		_ratna_page_label.text = "Dialog %d / %d" % [_ratna_page_idx + 1, RATNA_DIALOG_PAGES.size()]
	if _ratna_next_btn != null:
		_ratna_next_btn.text = "Mulai Misi Stage 3 ✓" if _ratna_page_idx >= RATNA_DIALOG_PAGES.size() - 1 else "Lanjutkan →"


func _on_ratna_next_pressed() -> void:
	if _ratna_page_idx < RATNA_DIALOG_PAGES.size() - 1:
		_ratna_page_idx += 1
		_refresh_ratna_dialog()
	else:
		close_ratna_dialog()


func _on_prompt_changed(prompt_text: String) -> void:
	if _prompt_panel == null or _prompt_label == null:
		return
	if prompt_text.is_empty():
		_prompt_panel.visible = false
	else:
		_prompt_label.text = prompt_text
		_prompt_panel.visible = true


func _on_feedback_requested(status: String, title: String, message: String) -> void:
	if _feedback_panel == null:
		return
	var bg: Color = Color(0.2, 0.14, 0.09, 0.96)
	var border: Color = Color(0.85, 0.68, 0.22)
	var title_col: Color = Color(1.0, 0.92, 0.56)

	match status:
		"PERFECT":
			bg = Color(0.14, 0.34, 0.18, 0.96)
			border = Color(0.96, 0.82, 0.2)
			title_col = Color(1.0, 0.94, 0.45)
		"GOOD":
			bg = Color(0.14, 0.3, 0.22, 0.96)
			border = Color(0.4, 0.86, 0.52)
			title_col = Color(0.75, 1.0, 0.78)
		"PARTIAL":
			bg = Color(0.36, 0.26, 0.08, 0.96)
			border = Color(0.96, 0.72, 0.2)
			title_col = Color(1.0, 0.88, 0.45)
		"FAIL":
			bg = Color(0.36, 0.14, 0.14, 0.96)
			border = Color(0.9, 0.38, 0.34)
			title_col = Color(1.0, 0.72, 0.68)
		"TOXIC":
			bg = Color(0.32, 0.09, 0.36, 0.96)
			border = Color(0.98, 0.32, 0.55)
			title_col = Color(1.0, 0.68, 0.85)

	_feedback_panel.add_theme_stylebox_override("panel", _make_box(bg, border, 2, 8))
	if use_lontar_style:
		var material := "kayu"
		var glyph := "buku"
		match status:
			"PERFECT", "GOOD":
				material = "sirih"
				glyph = "berhasil"
			"TOXIC":
				material = "teluh"
				glyph = "toksik"
			"FAIL":
				material = "bara"
				glyph = "gagal"
		_feedback_icon.texture = LONTAR_STYLE.glyph(glyph)
		_feedback_panel.add_theme_stylebox_override("panel", LONTAR_STYLE.frame(material, 10, 6))
		_recent_messages.append({"status": status, "title": title, "message": message})
		if _recent_messages.size() > 5:
			_recent_messages.remove_at(0)
		if not _diag_drawer_open:
			_unread_messages += 1
		_refresh_message_log()
		_refresh_drawer_toggle_styles()
	_feedback_title_label.text = title
	_feedback_title_label.add_theme_color_override("font_color", title_col)
	_feedback_msg_label.text = message
	_feedback_msg_label.add_theme_color_override("font_color", Color(0.98, 0.96, 0.92))
	_feedback_panel.visible = true
	_feedback_timer = 4.2 if use_lontar_style else 7.5


func _refresh_inventory() -> void:
	if _herbs_flow == null:
		return
	for child in _herbs_flow.get_children():
		child.queue_free()

	var avail: Dictionary = GameManager.get_available_herbs()
	if avail.is_empty():
		var lbl: Label = Label.new()
		lbl.text = "0 bahan" if use_lontar_style else "(Stok herbal habis — petik di kebun desa, tepi sungai, atau hutan kabut!)"
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", Color(0.86, 0.72, 0.58))
		_herbs_flow.add_child(lbl)
		return

	var sorted_ids: Array = avail.keys()
	sorted_ids.sort()
	var shown_inline: int = 0
	var max_inline: int = 6 if use_lontar_style else 999
	for raw_id in sorted_ids:
		if shown_inline >= max_inline:
			var more_btn := Button.new()
			more_btn.text = "+%d" % (sorted_ids.size() - shown_inline)
			more_btn.tooltip_text = "Buka semua herbal di Kantong [I]"
			more_btn.focus_mode = Control.FOCUS_NONE
			more_btn.custom_minimum_size = Vector2(34, 28)
			more_btn.add_theme_font_size_override("font_size", 11)
			_style_min_btn(more_btn, Color("#362617"), Color("#4d3621"), Color("#c79f54"), Color("#fff0c4"))
			more_btn.pressed.connect(open_inventory_modal)
			_herbs_flow.add_child(more_btn)
			break
		shown_inline += 1
		var hid: String = String(raw_id)
		var count: int = int(avail[hid])
		var herb: Dictionary = AlchemyDatabase.get_herb(hid)
		var tags: Array = herb.get("effect_tags", [])
		var is_toxic: bool = tags.has("toksik")
		var is_sacred: bool = tags.has("suci_teluh")

		var chip: Button = Button.new()
		chip.focus_mode = Control.FOCUS_NONE
		var bg: Color = Color(0.36, 0.12, 0.4) if is_toxic else (Color(0.3, 0.22, 0.08) if is_sacred else Color(0.24, 0.17, 0.1))
		var border: Color = Color(0.95, 0.36, 0.62) if is_toxic else (Color(0.96, 0.82, 0.22) if is_sacred else AlchemyDatabase.get_herb_color(hid))
		chip.add_theme_stylebox_override("normal", _make_box(bg, border, 2, 5))
		var tag_badge_txt: String = " [⚠ TOKSIK]" if is_toxic else (" [★ suci_teluh]" if is_sacred else "")
		chip.text = "%s x%d%s" % [AlchemyDatabase.get_herb_name(hid), count, tag_badge_txt]
		chip.tooltip_text = "%s\nTag Efek: %s%s\nKlik untuk detail inventaris herbal." % [
			AlchemyDatabase.get_herb_name(hid),
			AlchemyDatabase.format_tag_list(tags),
			"\n⚠ BAHAYA: Kecubung bersifat TOKSIK! Padukan dengan [detoks]." if is_toxic else ""
		]
		chip.add_theme_font_size_override("font_size", 11)
		chip.add_theme_color_override("font_color", Color(1.0, 0.85, 1.0) if is_toxic else (Color(1.0, 0.94, 0.62) if is_sacred else Color(0.98, 0.95, 0.86)))
		if use_lontar_style:
			var icon_path := String(AlchemyDatabase.get_herb(hid).get("icon_path", ""))
			if ResourceLoader.exists(icon_path, "Texture2D"):
				# Sisakan ruang ikon saat semua 13 jenis Stage 1 ada di kantong.
				var rim := _make_box(bg, border, 1, 5)
				rim.content_margin_left = 3
				rim.content_margin_right = 3
				rim.content_margin_top = 2
				rim.content_margin_bottom = 2
				chip.add_theme_stylebox_override("normal", rim)
				chip.custom_minimum_size = Vector2(41, 25)
				chip.text = ("!" if is_toxic else "") + str(count)
				chip.add_theme_constant_override("h_separation", 2)
				LONTAR_STYLE.button_icon(chip, load(icon_path), 16)
		chip.pressed.connect(open_inventory_modal)
		_herbs_flow.add_child(chip)


func _refresh_potions() -> void:
	if _potions_hbox == null:
		return
	for child in _potions_hbox.get_children():
		child.queue_free()

	if use_lontar_style:
		var tex_full: Texture2D = _load_ui_tex("ikon_botol_penuh.png")
		var tex_empty: Texture2D = _load_ui_tex("ikon_botol_kosong.png")
		for i in range(GameManager.MAX_READY_POTIONS):
			var has_p: bool = (i < GameManager.ready_potions.size())
			var is_sel: bool = (has_p and i == GameManager.selected_potion_index)
			var btn := Button.new()
			btn.custom_minimum_size = Vector2(36, 36)
			btn.focus_mode = Control.FOCUS_NONE
			var tex_use: Texture2D = tex_full if has_p else tex_empty
			if tex_use != null:
				LONTAR_STYLE.button_icon(btn, tex_use, 24)
			if has_p:
				var p: Dictionary = GameManager.ready_potions[i]
				btn.tooltip_text = "Ramuan #%d: %s\nTag: %s\nKlik pilih · Dekati warga lalu [E]" % [
					i + 1,
					String(p.get("label", "")),
					AlchemyDatabase.format_tag_list(p.get("tags", []))
				]
				_style_min_btn(btn, Color("#245232") if is_sel else Color("#1f2e22"), Color("#2e693f"), Color("#f2cf68") if is_sel else Color("#6ea87a"), Color.WHITE)
				btn.pressed.connect(GameManager.select_potion.bind(i))
			else:
				btn.tooltip_text = "Slot Ramuan kosong · Tekan [R] untuk meracik"
				_style_min_btn(btn, Color("#1c1510"), Color("#261d16"), Color("#52402d"), Color.WHITE)
				btn.pressed.connect(func() -> void: cauldron_button_pressed.emit())
			_potions_hbox.add_child(btn)
		return

	if GameManager.ready_potions.is_empty():
		var empty_lbl: Label = Label.new()
		empty_lbl.text = "(Kosong — Tekan [R] buka Kuali Racik)"
		empty_lbl.add_theme_font_size_override("font_size", 11)
		empty_lbl.add_theme_color_override("font_color", Color(0.76, 0.72, 0.65))
		_potions_hbox.add_child(empty_lbl)
		return

	for i in range(GameManager.ready_potions.size()):
		var p: Dictionary = GameManager.ready_potions[i]
		var is_sel: bool = (i == GameManager.selected_potion_index)

		var btn: Button = Button.new()
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.focus_mode = Control.FOCUS_NONE
		btn.clip_text = true
		btn.text = "%s#%d %s" % ["▶ " if is_sel else "", i + 1, String(p.get("label", "Ramuan"))]
		btn.tooltip_text = "Ramuan #%d: %s\nTag: %s\nKlik untuk jadikan ramuan aktif." % [
			i + 1,
			String(p.get("label", "")),
			AlchemyDatabase.format_tag_list(p.get("tags", []))
		]
		btn.add_theme_font_size_override("font_size", 11)
		btn.add_theme_stylebox_override("normal", _make_box(Color(0.2, 0.5, 0.28) if is_sel else Color(0.22, 0.16, 0.12), Color(0.95, 0.82, 0.25) if is_sel else Color(0.5, 0.4, 0.3), 2 if is_sel else 1, 5))
		btn.pressed.connect(GameManager.select_potion.bind(i))
		_potions_hbox.add_child(btn)


func _refresh_diagnosis_panel() -> void:
	if _diag_list_vbox == null:
		return
	for child in _diag_list_vbox.get_children():
		child.queue_free()

	if GameManager.diagnosed_patients.is_empty():
		var hint: Label = Label.new()
		if GameManager.is_boss_stage:
			hint.text = "Gejala kutukan Calon Arang otomatis tercatat di sini & Kuali [R]."
		else:
			hint.text = "Belum ada warga diperiksa. Dekati warga berwarna ungu lalu tekan [E]."
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hint.add_theme_font_size_override("font_size", 11)
		hint.add_theme_color_override("font_color", Color(0.84, 0.78, 0.68))
		_diag_list_vbox.add_child(hint)
		_refresh_drawer_toggle_styles()
		return

	for pid in GameManager.diagnosed_patients.keys():
		var entry: Dictionary = GameManager.diagnosed_patients[pid]
		var is_cured: bool = bool(entry.get("cured", false))
		var card: PanelContainer = PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_box(Color(0.14, 0.3, 0.18) if is_cured else Color(0.26, 0.16, 0.1), Color(0.42, 0.84, 0.48) if is_cured else Color(0.82, 0.52, 0.24), 1, 5))
		_diag_list_vbox.add_child(card)

		var lbl: Label = Label.new()
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 11)
		if is_cured:
			lbl.text = "[✓] %s — SEMBUH!" % String(entry["name"])
			lbl.add_theme_color_override("font_color", Color(0.75, 1.0, 0.78))
		else:
			var syms: Array = entry.get("symptoms", [])
			var req_tags: Array[String] = AlchemyDatabase.get_required_tags_for_symptoms(syms)
			var snames: PackedStringArray = PackedStringArray()
			for s in syms:
				snames.append(AlchemyDatabase.get_symptom_name(String(s)))
			lbl.text = "%s:\n• %s\nButuh: %s" % [
				String(entry["name"]),
				", ".join(snames),
				AlchemyDatabase.format_tag_list(req_tags)
			]
			lbl.add_theme_color_override("font_color", Color(0.98, 0.92, 0.8))
		card.add_child(lbl)
	_refresh_drawer_toggle_styles()


func _on_stage_won(summary: Dictionary) -> void:
	_end_overlay.visible = true
	if use_lontar_style:
		_end_icon.texture = LONTAR_STYLE.glyph("berhasil")
		_end_frame.add_theme_stylebox_override("panel", LONTAR_STYLE.frame("sirih", 26, 17))
	var stage_num: int = int(summary.get("stage", GameManager.current_stage))
	if _end_route_map != null and _end_route_map.has_method("set_route_state"):
		_end_route_map.set_route_state(stage_num, true)
	_end_stars_label.text = String(summary.get("rank_title", "LULUS (★☆☆)"))

	var intro_line: String = ""
	var seal_line: String = ""
	var lore_fact: String = ""
	var carry_stock: int = int(summary.get("carry_herb_stock", GameManager.get_total_herb_stock()))
	var carry_potions: int = int(summary.get("carry_potion_count", GameManager.ready_potions.size()))
	var disc_count: int = int(summary.get("discovered_count", GameManager.discovered_herbs.size()))
	var carry_line: String = ""
	if stage_num < 4:
		carry_line = "• Bekal Ekspedisi (Carry-Over): %d herbal • %d ramuan • %d/40 Lontar ditemukan\n" % [carry_stock, carry_potions, disc_count]

	if stage_num == 1:
		_end_title_label.text = "STAGE 1 SELESAI — DUKUH WATES PULIH!"
		intro_line = "Seluruh warga (%d / %d) di Dukuh Wates sembuh & perjalanan berlanjut ke Stage 2 (Hutan Bambu & Sendang Hulu)!" % [
			int(summary.get("cured_patients", 0)),
			int(summary.get("total_patients", 0)),
		]
		lore_fact = "Fakta Sejarah: Wilayah Girah pada masa Kerajaan Kahuripan (abad ke-11, Prabu Airlangga) kini dikenal sebagai Kecamatan Gurah, Kabupaten Kediri, Jawa Timur."
		_end_primary_action = "carry_stage_2"
		_end_primary_btn.text = "Lanjut ke Stage 2: Hutan Bambu & Sendang Hulu →"
		_end_secondary_action = "retry"
		_end_secondary_btn.text = "Ulangi Stage 1 (Dukuh Wates)"
		_end_secondary_btn.visible = true
	elif stage_num == 2:
		_end_title_label.text = "STAGE 2 SELESAI — SENDANG HULU PULIH!"
		intro_line = "Seluruh pengungsi (%d / %d) sembuh & jalan batu menuju Stage 3 (Inti Desa Girah & Pedepokan) kini terbuka!" % [
			int(summary.get("cured_patients", 0)),
			int(summary.get("total_patients", 0)),
		]
		lore_fact = "Edukasi Usada: Kecubung Gunung (Datura metel) mengandung alkaloid beracun yang dalam gim wajib dinetralkan herbal bertag [Penawar Racun / detoks] seperti Temu Ireng, Kumis Kucing, atau Brotowali."
		_end_primary_action = "carry_stage_3"
		_end_primary_btn.text = "Lanjut ke Stage 3: Inti Desa Girah & Pedepokan →"
		_end_secondary_action = "retry"
		_end_secondary_btn.text = "Ulangi Stage 2 (Hutan Bambu & Sendang Hulu)"
		_end_secondary_btn.visible = true
	elif stage_num == 3:
		_end_title_label.text = "STAGE 3 SELESAI — INTI DESA GIRAH PULIH!"
		intro_line = "%d/%d warga Desa Girah disembuhkan  •  %d/%d Batu Segel Lipyakara dinonaktifkan!" % [
			int(summary.get("cured_patients", 0)),
			int(summary.get("total_patients", 0)),
			int(summary.get("deactivated_seals", 0)),
			int(summary.get("total_seals", 3)),
		]
		seal_line = "• Bonus Batu Segel Lipyakara : +%d\n" % int(summary.get("seal_bonus_points", 0))
		lore_fact = "Fakta Usada Sakral: Daun Bidara, Kayu Cendana, dan Bunga Kenanga dikenal dalam tradisi Jawa-Bali sebagai unsur pembersihan & penenang (suci_teluh) yang melengkapi penawar racun Temu Putih & Kulit Pule."
		_end_primary_action = "carry_stage_4"
		_end_primary_btn.text = "Lanjut ke Stage 4: Setra Gandamayu & Altar Durga →"
		_end_secondary_action = "retry"
		_end_secondary_btn.text = "Ulangi Stage 3 (Inti Desa Girah & Pedepokan)"
		_end_secondary_btn.visible = true
	else:
		_end_title_label.text = "STAGE 4 SELESAI — CALON ARANG TAKLUK!"
		intro_line = "Seluruh %d/%d Fase Perisai Teluh Calon Arang berhasil dipatahkan!" % [
			int(summary.get("boss_shields_broken", 3)),
			int(summary.get("boss_max_phases", 3)),
		]
		seal_line = "• Bonus Boss Fight Calon Arang: +%d\n• Bonus Pilar Segel Kuil Durga : +%d\n" % [
			int(summary.get("boss_bonus_points", 0)),
			int(summary.get("seal_bonus_points", 0)),
		]
		lore_fact = "Fakta Sejarah & Usada: Dalam tradisi Serat Calon Arang (Kerajaan Kahuripan abad ke-11), kebijaksanaan Mpu Bharada, ketangguhan Mpu Bahula, dan khasiat Wijaya Kusuma memulihkan keharmonisan Desa Girah."
		_end_primary_action = "open_epilog"
		_end_primary_btn.text = "Saksikan Epilog: Desa Girah Pulih →"
		_end_secondary_action = "retry"
		_end_secondary_btn.text = "Ulangi Stage 4 (Setra Gandamayu & Altar Durga)"
		_end_secondary_btn.visible = true

	_end_body_label.text = (
		"%s\n\n"
		+ "• Poin Penyembuhan Pasien : +%d\n"
		+ "• Bonus Akurasi Usada     : +%d\n"
		+ "• Bonus Streak Akurasi    : +%d\n"
		+ "• Bonus Penemuan Herbal   : +%d\n"
		+ "%s"
		+ "• Bonus Efisiensi Wabah   : +%d (Wabah akhir %.0f%%)\n"
		+ "• Penalti Gagal/Toksik    : -%d (%d kali)\n"
		+ "%s"
		+ "-----------------------------------------\n"
		+ "SKOR AKHIR STAGE %d        : %d Poin\n\n"
		+ "%s"
	) % [
		intro_line,
		int(summary.get("cure_points", 0)),
		int(summary.get("accuracy_bonus_points", 0)),
		int(summary.get("streak_bonus_points", 0)),
		int(summary.get("discovery_points", 0)),
		seal_line,
		int(summary.get("plague_efficiency_points", 0)),
		float(summary.get("plague_meter", 0.0)),
		int(summary.get("penalty_points", 0)),
		int(summary.get("wrong_brew_count", 0)),
		carry_line,
		stage_num,
		int(summary.get("total_score", 0)),
		lore_fact,
	]


func _on_stage_lost(summary: Dictionary) -> void:
	_end_overlay.visible = true
	if use_lontar_style:
		_end_icon.texture = LONTAR_STYLE.glyph("gagal")
		_end_frame.add_theme_stylebox_override("panel", LONTAR_STYLE.frame("teluh", 26, 17))
	var stage_num: int = int(summary.get("stage", GameManager.current_stage))
	if _end_route_map != null and _end_route_map.has_method("set_route_state"):
		_end_route_map.set_route_state(stage_num, false)
	_end_title_label.text = "KABUT TELUH MELUAS (WABAH 100%)"
	if stage_num == 4:
		_end_stars_label.text = "Setra Gandamayu & Altar Durga Dikuasai Kutukan Lipyakara"
	elif stage_num == 3:
		_end_stars_label.text = "Inti Desa Girah & Pedepokan Diselimuti Kutukan"
	elif stage_num == 2:
		_end_stars_label.text = "Hutan Bambu & Sendang Hulu Terpaksa Ditinggalkan"
	else:
		_end_stars_label.text = "Dukuh Wates Terpaksa Ditinggalkan Sementara"

	var progress_line: String = "Pasien yang berhasil disembuhkan: %d / %d\n" % [
		int(summary.get("cured_patients", 0)),
		int(summary.get("total_patients", 0)),
	]
	if stage_num == 4:
		progress_line = "Perisai Calon Arang yang berhasil dihancurkan: %d / %d Fase\n" % [
			int(summary.get("boss_shields_broken", 0)),
			int(summary.get("boss_max_phases", 3)),
		]
	var seal_lost_line: String = ""
	var route_tip := "• Di Stage 4, hancurkan 2 Pilar Segel terlebih dahulu lalu lontarkan Penawar Suci dari Lingkaran Posko [E].\n"
	if stage_num == 1:
		route_tip = "• Bawa hasil panen Bahula kembali ke desa agar Wira bisa meraciknya di Kuali [R].\n"
	if int(summary.get("total_seals", 0)) > 0:
		seal_lost_line = "Batu Segel Lipyakara nonaktif: %d / %d\n" % [
			int(summary.get("deactivated_seals", 0)),
			int(summary.get("total_seals", 0)),
		]
	_end_body_label.text = (
		"%s"
		+ "%s"
		+ "Skor sementara: %d poin (Gagal racik: %d kali, Gagal toksik: %d kali)\n\n"
		+ "Tips Usada:\n"
		+ "• Tekan [L] membuka Buku Lontar Usada (Wabah Meter DIJEDA!) untuk melihat 40 herbal & resep valid tiap gejala.\n"
		+ route_tip
		+ "• Selalu netralkan Kecubung Gunung dengan herbal [Penawar Racun / detoks]!"
	) % [
		progress_line,
		seal_lost_line,
		int(summary.get("total_score", 0)),
		int(summary.get("wrong_brew_count", 0)),
		int(summary.get("toxic_fail_count", 0)),
	]
	_end_primary_action = "retry"
	_end_primary_btn.text = "Coba Lagi Stage %d" % stage_num
	if stage_num >= 2:
		_end_secondary_action = "goto_stage_%d" % (stage_num - 1)
		_end_secondary_btn.text = "Kembali ke Stage 3 (Desa Girah & Pedepokan)" if stage_num == 4 else ("Kembali ke Stage 2 (Hutan Bambu & Sendang Hulu)" if stage_num == 3 else "Kembali ke Stage 1 (Dukuh Wates)")
		_end_secondary_btn.visible = true
	else:
		_end_secondary_btn.visible = false


func _refresh_pause_buttons() -> void:
	if _pause_retry_btn != null:
		_pause_retry_btn.text = "Ulangi Stage %d dari Awal" % GameManager.current_stage
	if _pause_stage1_btn != null:
		_pause_stage1_btn.disabled = (GameManager.current_stage == 1)
		_pause_stage1_btn.text = "Stage 1: Dukuh Wates (3D)" + (" (Aktif)" if GameManager.current_stage == 1 else "")
	if _pause_stage2_btn != null:
		_pause_stage2_btn.disabled = (GameManager.current_stage == 2)
		_pause_stage2_btn.text = "Stage 2: Pulau Sendang (3D)" + (" (Aktif)" if GameManager.current_stage == 2 else "")
	if _pause_stage3_btn != null:
		_pause_stage3_btn.disabled = (GameManager.current_stage == 3)
		_pause_stage3_btn.text = "Stage 3: Inti Desa Girah & Pedepokan" + (" (Aktif)" if GameManager.current_stage == 3 else "")
	if _pause_stage4_btn != null:
		_pause_stage4_btn.disabled = (GameManager.current_stage == 4)
		_pause_stage4_btn.text = "Stage 4: Setra Gandamayu & Altar Durga" + (" (Aktif)" if GameManager.current_stage == 4 else "")


func _on_end_primary_pressed() -> void:
	_run_end_action(_end_primary_action)


func _on_end_secondary_pressed() -> void:
	_run_end_action(_end_secondary_action)


func _run_end_action(action_name: String) -> void:
	match action_name:
		"carry_stage_2":
			GameManager.go_to_stage(2, true)
		"carry_stage_3":
			GameManager.go_to_stage(3, true)
		"carry_stage_4":
			GameManager.go_to_stage(4, true)
		"goto_stage_1":
			GameManager.go_to_stage(1, false)
		"goto_stage_2":
			GameManager.go_to_stage(2, false)
		"goto_stage_3":
			GameManager.go_to_stage(3, false)
		"goto_stage_4":
			GameManager.go_to_stage(4, false)
		"open_epilog":
			if _end_overlay != null:
				_end_overlay.visible = false
			open_epilog_overlay()
		_:
			retry_stage_requested.emit()


func _make_lontar_util_btn(label_text: String, bg: Color, border: Color, icon_id: String = "") -> Button:
	var btn: Button = Button.new()
	btn.text = label_text
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(0, 28)
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", 11)
	btn.add_theme_color_override("font_color", Color(0.95, 0.90, 0.78))
	btn.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.84))
	btn.add_theme_color_override("font_pressed_color", Color(0.98, 0.88, 0.62))
	var normal_sb: StyleBoxFlat = _make_box(bg, border, 1, 5)
	normal_sb.content_margin_left = 7
	normal_sb.content_margin_right = 7
	normal_sb.content_margin_top = 3
	normal_sb.content_margin_bottom = 3
	var hover_sb: StyleBoxFlat = _make_box(bg.lightened(0.12), border.lightened(0.15), 1, 5)
	hover_sb.content_margin_left = 7
	hover_sb.content_margin_right = 7
	hover_sb.content_margin_top = 3
	hover_sb.content_margin_bottom = 3
	var pressed_sb: StyleBoxFlat = _make_box(bg.darkened(0.14), border, 1, 5)
	pressed_sb.content_margin_left = 7
	pressed_sb.content_margin_right = 7
	pressed_sb.content_margin_top = 3
	pressed_sb.content_margin_bottom = 3
	btn.add_theme_stylebox_override("normal", normal_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", pressed_sb)
	if not icon_id.is_empty():
		var tex: Texture2D = LONTAR_STYLE.glyph(icon_id)
		if tex != null:
			LONTAR_STYLE.button_icon(btn, tex, 15)
	return btn


func _make_box(bg: Color, border: Color, border_w: int = 2, radius: int = 6) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.border_width_left = border_w
	sb.border_width_top = border_w
	sb.border_width_right = border_w
	sb.border_width_bottom = border_w
	sb.corner_radius_top_left = radius
	sb.corner_radius_top_right = radius
	sb.corner_radius_bottom_left = radius
	sb.corner_radius_bottom_right = radius
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 5
	sb.content_margin_bottom = 5
	return sb
