extends CanvasLayer

@export var use_lontar_style := false
const LONTAR_STYLE = preload("res://scripts/ui/LontarStyle.gd")
const HERB_ICON = preload("res://scripts/ui/HerbIcon.gd")

## AlchemyTableUI — Kuali Portabel & Lumpang Pipisan Tabib Wira bergaya Jawa Abad XI x Ravenswatch.
## Menampilkan kartu herbal dengan tag efek langsung terlihat, 3 slot medali kuningan,
## ilustrasi Kuali tanah liat dinamis (kosong / aman / toksik), rak 3 botol ramuan visual,
## dan gulungan daun lontar rujukan pasien terdiagnosa.

signal open_lontar_requested()

const UI_ART_DIR := "res://assets/stage1_3d/ui/"

var _selected_slots: Array[String] = []
var _reference_patient_id: String = ""

var _pouch_vbox: VBoxContainer
var _slot_buttons: Array[Button] = []
var _slot_icons: Array[TextureRect] = []
var _slot_labels: Array[Label] = []
var _kuali_art: TextureRect
var _kuali_caption: Label
var _preview_tags_flow: HFlowContainer
var _toxic_banner_panel: PanelContainer
var _toxic_banner_label: Label
var _toxic_icon: TextureRect
var _brew_btn: Button
var _potion_rack_hbox: HBoxContainer
var _potion_count_label: Label
var _status_note_label: Label
var _status_icon: TextureRect
var _status_card: PanelContainer
var _plague_mode_label: Label
var _patient_tabs_hbox: HFlowContainer
var _patient_info_vbox: VBoxContainer


func _ready() -> void:
	visible = false
	_build_ui()
	EventBus.herb_inventory_changed.connect(_on_inventory_changed)
	EventBus.ready_potions_changed.connect(_on_inventory_changed)


func toggle_alchemy() -> void:
	if visible:
		close_alchemy()
	else:
		open_alchemy()


func open_alchemy() -> void:
	if visible:
		return
	visible = true
	_selected_slots.clear()
	_reference_patient_id = GameManager.last_diagnosed_patient_id
	var at_station: bool = GameManager.alchemy_from_station
	GameManager.alchemy_from_station = false
	if GameManager.current_stage == 1 or at_station:
		GameManager.set_plague_paused("cauldron", true)
		if _plague_mode_label != null:
			_plague_mode_label.text = "WABAH DIJEDA (Posko)" if at_station else "WABAH DIJEDA (Stage 1)"
	else:
		GameManager.set_plague_slow("cauldron", 0.25)
		if _plague_mode_label != null:
			_plague_mode_label.text = "WABAH MELAMBAT (25%)"
	GameManager.set_modal_open("cauldron", true)
	_set_result_style("idle", "kuali")
	_status_note_label.text = (
		"Meja Alkimia Posko aktif! Pilih 2–3 herbal di kiri untuk meracik ramuan."
		if at_station
		else "Pilih 2–3 herbal di kantong kiri lalu klik RACIK RAMUAN!"
	)
	_status_note_label.add_theme_color_override("font_color", Color("#e8dcc4"))
	_refresh_all()
	EventBus.cauldron_toggled.emit(true)


func close_alchemy() -> void:
	if not visible:
		return
	visible = false
	_selected_slots.clear()
	GameManager.set_plague_paused("cauldron", false)
	GameManager.set_plague_slow("cauldron", 1.0)
	GameManager.set_modal_open("cauldron", false)
	EventBus.cauldron_toggled.emit(false)


func _on_inventory_changed() -> void:
	if visible:
		_refresh_all()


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
	return _make_box(fallback_bg, fallback_border, 2, 10, int(pad_h), int(pad_v))


func _make_tali_divider() -> Control:
	var tex: Texture2D = _load_ui_tex("hiasan_tali_lontar.png")
	if tex != null:
		var tr := TextureRect.new()
		tr.texture = tex
		tr.custom_minimum_size = Vector2(0, 20)
		tr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return tr
	return HSeparator.new()


func _build_ui() -> void:
	var backdrop: ColorRect = ColorRect.new()
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.04, 0.03, 0.02, 0.78)
	add_child(backdrop)

	var main_panel: PanelContainer = PanelContainer.new()
	main_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	main_panel.offset_left = 36.0
	main_panel.offset_top = 24.0
	main_panel.offset_right = -36.0
	main_panel.offset_bottom = -24.0
	main_panel.add_theme_stylebox_override(
		"panel",
		_make_9slice("panel_meja_ukir.png", 24.0, 20.0, 15.0, Color(0.17, 0.11, 0.07, 0.98), Color(0.83, 0.64, 0.22))
	)
	add_child(main_panel)

	var root_vbox: VBoxContainer = VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 10)
	main_panel.add_child(root_vbox)

	# --- HEADER ---
	var header: HBoxContainer = HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	root_vbox.add_child(header)

	var kuali_emblem := LONTAR_STYLE.icon("kuali", 34.0)
	if kuali_emblem.texture != null:
		header.add_child(kuali_emblem)

	var title_v := VBoxContainer.new()
	title_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_v.add_theme_constant_override("separation", 0)
	header.add_child(title_v)

	var title_lbl: Label = Label.new()
	title_lbl.text = "Kuali Portabel Tabib Wira"
	LONTAR_STYLE.heading(title_lbl, 25, Color("#f4dc9e"))
	title_v.add_child(title_lbl)

	var sub_lbl: Label = Label.new()
	sub_lbl.text = "Lumpang, Pipisan & Tungku Racik Usada · Padukan 2–3 herbal sesuai tag penawar warga"
	sub_lbl.add_theme_font_size_override("font_size", 11)
	sub_lbl.add_theme_color_override("font_color", Color("#cdb894"))
	title_v.add_child(sub_lbl)

	var mode_badge: PanelContainer = PanelContainer.new()
	mode_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mode_badge.add_theme_stylebox_override("panel", _make_box(Color("#1e3d2a"), Color("#6bb580"), 2, 8, 11, 6))
	header.add_child(mode_badge)
	_plague_mode_label = Label.new()
	_plague_mode_label.text = "WABAH DIJEDA (Stage 1)"
	_plague_mode_label.add_theme_font_size_override("font_size", 12)
	_plague_mode_label.add_theme_color_override("font_color", Color("#d6f5dc"))
	mode_badge.add_child(_plague_mode_label)

	var lontar_btn: Button = Button.new()
	lontar_btn.text = " [L] Buku Lontar "
	lontar_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lontar_btn.focus_mode = Control.FOCUS_NONE
	lontar_btn.add_theme_font_size_override("font_size", 13)
	var btex: Texture2D = LONTAR_STYLE.glyph("buku")
	if btex != null:
		LONTAR_STYLE.button_icon(lontar_btn, btex, 18)
	_apply_btn_style(lontar_btn, Color("#5c3d1c"), Color("#785126"), Color("#472e14"), Color("#e3be68"), Color("#fff3d4"), 2, 8)
	lontar_btn.pressed.connect(func() -> void: open_lontar_requested.emit())
	header.add_child(lontar_btn)

	var close_btn: Button = Button.new()
	close_btn.text = " [X] Tutup (R / Esc) "
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.add_theme_font_size_override("font_size", 13)
	_apply_btn_style(close_btn, Color("#6e2420"), Color("#8c302a"), Color("#4f1815"), Color("#dfa078"), Color("#fff2e6"), 2, 8)
	close_btn.pressed.connect(close_alchemy)
	header.add_child(close_btn)

	# --- 3 KOLOM UTAMA ---
	var cols: HBoxContainer = HBoxContainer.new()
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cols.add_theme_constant_override("separation", 12)
	root_vbox.add_child(cols)

	# KOLOM 1: Kantong Herbal Bersama (Kartu lengkap dgn ikon + tag warna!)
	var col1_panel: PanelContainer = PanelContainer.new()
	col1_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col1_panel.size_flags_stretch_ratio = 1.18
	col1_panel.add_theme_stylebox_override(
		"panel",
		_make_9slice("panel_batu_gelap.png", 18.0, 12.0, 10.0, Color(0.12, 0.08, 0.05), Color(0.55, 0.38, 0.2))
	)
	cols.add_child(col1_panel)

	var col1_v: VBoxContainer = VBoxContainer.new()
	col1_v.add_theme_constant_override("separation", 6)
	col1_panel.add_child(col1_v)

	var c1_hdr: Label = Label.new()
	c1_hdr.text = "1. KANTONG HERBAL BERSAMA"
	LONTAR_STYLE.heading(c1_hdr, 15, Color("#f0d394"))
	col1_v.add_child(c1_hdr)

	var c1_sub: Label = Label.new()
	c1_sub.text = "Klik bahan untuk dimasukkan ke Kuali · ★ menandakan cocok dengan pasien terpilih"
	c1_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	c1_sub.add_theme_font_size_override("font_size", 11)
	c1_sub.add_theme_color_override("font_color", Color("#bfa986"))
	col1_v.add_child(c1_sub)

	var c1_scroll: ScrollContainer = ScrollContainer.new()
	c1_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col1_v.add_child(c1_scroll)

	_pouch_vbox = VBoxContainer.new()
	_pouch_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pouch_vbox.add_theme_constant_override("separation", 6)
	c1_scroll.add_child(_pouch_vbox)

	# KOLOM 2: Tungku Kuali & 3 Slot Medali Kuningan (Pusat Visual!)
	var col2_panel: PanelContainer = PanelContainer.new()
	col2_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col2_panel.size_flags_stretch_ratio = 1.14
	col2_panel.add_theme_stylebox_override(
		"panel",
		_make_9slice("panel_batu_gelap.png", 18.0, 14.0, 10.0, Color(0.18, 0.12, 0.08), Color(0.83, 0.63, 0.18))
	)
	cols.add_child(col2_panel)

	var col2_v: VBoxContainer = VBoxContainer.new()
	col2_v.add_theme_constant_override("separation", 7)
	col2_panel.add_child(col2_v)

	var c2_hdr: Label = Label.new()
	c2_hdr.text = "2. TUNGKU KUALI & LUMPANG (2–3 Bahan)"
	c2_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	LONTAR_STYLE.heading(c2_hdr, 15, Color("#f2d590"))
	col2_v.add_child(c2_hdr)

	# 3 Slot Medali Kuningan Berjajar Horisontal
	var slots_row: HBoxContainer = HBoxContainer.new()
	slots_row.alignment = BoxContainer.ALIGNMENT_CENTER
	slots_row.add_theme_constant_override("separation", 10)
	col2_v.add_child(slots_row)

	_slot_buttons.clear()
	_slot_icons.clear()
	_slot_labels.clear()
	for i in range(3):
		var slot_btn: Button = Button.new()
		slot_btn.custom_minimum_size = Vector2(106, 94)
		slot_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slot_btn.focus_mode = Control.FOCUS_NONE
		slot_btn.pressed.connect(_on_slot_clicked.bind(i))
		slots_row.add_child(slot_btn)

		var sv := VBoxContainer.new()
		sv.set_anchors_preset(Control.PRESET_FULL_RECT)
		sv.offset_left = 7
		sv.offset_top = 8
		sv.offset_right = -7
		sv.offset_bottom = -8
		sv.alignment = BoxContainer.ALIGNMENT_CENTER
		sv.add_theme_constant_override("separation", 2)
		sv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot_btn.add_child(sv)

		var sic := TextureRect.new()
		sic.custom_minimum_size = Vector2(34, 34)
		sic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		sic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sv.add_child(sic)

		var slb := Label.new()
		slb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		slb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		slb.add_theme_font_size_override("font_size", 10)
		slb.add_theme_constant_override("line_spacing", -1)
		slb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sv.add_child(slb)

		_slot_buttons.append(slot_btn)
		_slot_icons.append(sic)
		_slot_labels.append(slb)

	# Ilustrasi Kuali Lukis Tangan Dinamis (Kosong / Aman / Toksik!)
	var kuali_wrap := VBoxContainer.new()
	kuali_wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	kuali_wrap.add_theme_constant_override("separation", 2)
	col2_v.add_child(kuali_wrap)

	_kuali_art = TextureRect.new()
	_kuali_art.custom_minimum_size = Vector2(228, 132)
	_kuali_art.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_kuali_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_kuali_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_kuali_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kuali_art.texture = _load_ui_tex("kuali_kosong.png")
	kuali_wrap.add_child(_kuali_art)

	_kuali_caption = Label.new()
	_kuali_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_kuali_caption.add_theme_font_size_override("font_size", 11)
	_kuali_caption.add_theme_color_override("font_color", Color("#d1be9a"))
	kuali_wrap.add_child(_kuali_caption)

	# Gabungan Tag Efek
	var prev_hdr: Label = Label.new()
	prev_hdr.text = "GABUNGAN TAG EFEK DI KUALI:"
	prev_hdr.add_theme_font_size_override("font_size", 11)
	prev_hdr.add_theme_color_override("font_color", Color("#d6c29a"))
	col2_v.add_child(prev_hdr)

	_preview_tags_flow = HFlowContainer.new()
	_preview_tags_flow.custom_minimum_size = Vector2(0, 44)
	_preview_tags_flow.add_theme_constant_override("h_separation", 6)
	_preview_tags_flow.add_theme_constant_override("v_separation", 5)
	col2_v.add_child(_preview_tags_flow)

	# Banner Status Keamanan / Toksik
	_toxic_banner_panel = PanelContainer.new()
	col2_v.add_child(_toxic_banner_panel)
	var warning_row := HBoxContainer.new()
	warning_row.add_theme_constant_override("separation", 8)
	_toxic_icon = LONTAR_STYLE.icon("berhasil", 20.0)
	_toxic_banner_label = Label.new()
	_toxic_banner_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toxic_banner_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_toxic_banner_label.add_theme_font_size_override("font_size", 12)
	warning_row.add_child(_toxic_icon)
	warning_row.add_child(_toxic_banner_label)
	_toxic_banner_panel.add_child(warning_row)

	# Tombol Aksi Racik & Kosongkan
	var action_hbox: HBoxContainer = HBoxContainer.new()
	action_hbox.add_theme_constant_override("separation", 8)
	col2_v.add_child(action_hbox)

	_brew_btn = Button.new()
	_brew_btn.text = "RACIK RAMUAN!"
	_brew_btn.custom_minimum_size = Vector2(0, 44)
	_brew_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_brew_btn.focus_mode = Control.FOCUS_NONE
	_brew_btn.add_theme_font_size_override("font_size", 15)
	_brew_btn.pressed.connect(_on_brew_pressed)
	action_hbox.add_child(_brew_btn)

	var clear_btn: Button = Button.new()
	clear_btn.text = "Kosongkan"
	clear_btn.custom_minimum_size = Vector2(96, 44)
	clear_btn.focus_mode = Control.FOCUS_NONE
	clear_btn.add_theme_font_size_override("font_size", 13)
	_apply_btn_style(clear_btn, Color("#3d281c"), Color("#523626"), Color("#2e1e14"), Color("#8c6a43"), Color("#eddcc0"), 1, 8)
	clear_btn.pressed.connect(func() -> void:
		_selected_slots.clear()
		_refresh_all()
	)
	action_hbox.add_child(clear_btn)

	# Rak 3 Botol Ramuan Siap Pakai (Visual!)
	var rack_row := HBoxContainer.new()
	rack_row.add_theme_constant_override("separation", 10)
	rack_row.alignment = BoxContainer.ALIGNMENT_CENTER
	col2_v.add_child(rack_row)

	_potion_rack_hbox = HBoxContainer.new()
	_potion_rack_hbox.add_theme_constant_override("separation", 4)
	rack_row.add_child(_potion_rack_hbox)

	_potion_count_label = Label.new()
	_potion_count_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_potion_count_label.add_theme_font_size_override("font_size", 12)
	_potion_count_label.add_theme_color_override("font_color", Color("#d7e6c3"))
	rack_row.add_child(_potion_count_label)

	# Kartu Umpan Balik Ringkas
	_status_card = PanelContainer.new()
	var status_row := HBoxContainer.new()
	status_row.add_theme_constant_override("separation", 8)
	_status_icon = LONTAR_STYLE.icon("kuali", 20.0)
	_status_note_label = Label.new()
	_status_note_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_note_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status_note_label.add_theme_font_size_override("font_size", 12)
	status_row.add_child(_status_icon)
	status_row.add_child(_status_note_label)
	_status_card.add_child(status_row)
	col2_v.add_child(_status_card)

	# KOLOM 3: Gulungan Daun Lontar — Rujukan Pasien Terdiagnosa
	var col3_panel: PanelContainer = PanelContainer.new()
	col3_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col3_panel.size_flags_stretch_ratio = 1.04
	col3_panel.add_theme_stylebox_override(
		"panel",
		_make_9slice("panel_lembar_lontar.png", 22.0, 18.0, 14.0, Color(0.94, 0.89, 0.77), Color(0.66, 0.46, 0.16))
	)
	cols.add_child(col3_panel)

	var col3_v: VBoxContainer = VBoxContainer.new()
	col3_v.add_theme_constant_override("separation", 8)
	col3_panel.add_child(col3_v)

	col3_v.add_child(_make_tali_divider())

	var c3_hdr: Label = Label.new()
	c3_hdr.text = "3. Catatan Pasien Terdiagnosa"
	LONTAR_STYLE.heading(c3_hdr, 18, Color("#2b190d"))
	col3_v.add_child(c3_hdr)

	_patient_tabs_hbox = HFlowContainer.new()
	_patient_tabs_hbox.add_theme_constant_override("h_separation", 6)
	_patient_tabs_hbox.add_theme_constant_override("v_separation", 5)
	col3_v.add_child(_patient_tabs_hbox)

	var c3_scroll: ScrollContainer = ScrollContainer.new()
	c3_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col3_v.add_child(c3_scroll)

	_patient_info_vbox = VBoxContainer.new()
	_patient_info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_patient_info_vbox.add_theme_constant_override("separation", 7)
	c3_scroll.add_child(_patient_info_vbox)


func _refresh_all() -> void:
	_refresh_patient_reference()
	_refresh_pouch_list()
	_refresh_slots_and_preview()


func _get_used_in_slots(herb_id: String) -> int:
	var c: int = 0
	for s in _selected_slots:
		if s == herb_id:
			c += 1
	return c


func _get_missing_tags_for_selected_patient() -> Array[String]:
	var out: Array[String] = []
	if _reference_patient_id.is_empty() or not GameManager.diagnosed_patients.has(_reference_patient_id):
		return out
	var target: Dictionary = GameManager.diagnosed_patients[_reference_patient_id]
	if bool(target.get("cured", false)):
		return out
	var req_tags: Array[String] = AlchemyDatabase.get_required_tags_for_symptoms(target.get("symptoms", []))
	var cur_tags: Array[String] = AlchemyDatabase.get_combined_tags(_selected_slots)
	for rt in req_tags:
		if not cur_tags.has(rt):
			out.append(rt)
	return out


func _refresh_pouch_list() -> void:
	for child in _pouch_vbox.get_children():
		child.queue_free()

	var avail: Dictionary = GameManager.get_available_herbs()
	if avail.is_empty():
		var empty_lbl: Label = Label.new()
		empty_lbl.text = "Kantong herbal kosong!\nPetik tanaman obat di Desa atau utus Mpu Bahula [Tab] ke hutan."
		empty_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty_lbl.add_theme_color_override("font_color", Color("#e8c39b"))
		_pouch_vbox.add_child(empty_lbl)
		return

	var missing_tags: Array[String] = _get_missing_tags_for_selected_patient()
	var sorted_ids: Array = avail.keys()
	sorted_ids.sort()

	for raw_id in sorted_ids:
		var hid: String = String(raw_id)
		var total_stock: int = int(avail[hid])
		var remaining: int = total_stock - _get_used_in_slots(hid)
		var herb: Dictionary = AlchemyDatabase.get_herb(hid)
		var hname: String = String(herb.get("name", hid))
		var tags: Array = herb.get("effect_tags", [])
		var is_toxic: bool = tags.has("toksik")
		var is_sacred: bool = tags.has("suci_teluh")
		var helps_patient: bool = false
		for mt in missing_tags:
			if tags.has(mt):
				helps_patient = true
				break

		# Kartu tombol kaya: Ikon + Nama + Stok + Baris Tag Efek langsung terlihat tanpa perlu hover!
		var card_btn: Button = Button.new()
		card_btn.focus_mode = Control.FOCUS_NONE
		card_btn.custom_minimum_size = Vector2(0, 62)
		card_btn.disabled = (remaining <= 0 or _selected_slots.size() >= 3)

		var bg: Color = Color("#3a1640") if is_toxic else (Color("#332814") if (helps_patient or is_sacred) else Color("#241811"))
		var hov: Color = Color("#4d1e54") if is_toxic else (Color("#47371b") if (helps_patient or is_sacred) else Color("#352419"))
		var border: Color = Color("#bd57d1") if is_toxic else (Color("#e8c058") if (helps_patient or is_sacred) else Color("#63472a"))
		_apply_btn_style(card_btn, bg, hov, bg.darkened(0.12), border, Color("#f4e8d1"), 2 if (helps_patient or is_toxic) else 1, 8, 8, 6)
		card_btn.add_theme_stylebox_override("disabled", _make_box(bg.darkened(0.32), border.darkened(0.35), 1, 8, 8, 6))
		card_btn.pressed.connect(func() -> void:
			if _selected_slots.size() < 3 and (GameManager.get_herb_count(hid) - _get_used_in_slots(hid)) > 0:
				_selected_slots.append(hid)
				_refresh_all()
		)

		var pad := MarginContainer.new()
		pad.set_anchors_preset(Control.PRESET_FULL_RECT)
		pad.add_theme_constant_override("margin_left", 9)
		pad.add_theme_constant_override("margin_right", 9)
		pad.add_theme_constant_override("margin_top", 6)
		pad.add_theme_constant_override("margin_bottom", 6)
		pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card_btn.add_child(pad)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 9)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pad.add_child(row)

		var ic := HERB_ICON.make(herb, 34.0)
		row.add_child(ic)

		var info_v := VBoxContainer.new()
		info_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_v.add_theme_constant_override("separation", 3)
		info_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(info_v)

		var top_line := HBoxContainer.new()
		top_line.add_theme_constant_override("separation", 6)
		top_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info_v.add_child(top_line)

		var nm_lbl := Label.new()
		nm_lbl.text = hname + (" [! TOKSIK]" if is_toxic else "")
		nm_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nm_lbl.add_theme_font_size_override("font_size", 13)
		nm_lbl.add_theme_color_override("font_color", Color("#f8d2ff") if is_toxic else (Color("#fff2c2") if helps_patient else Color("#f2e4cc")))
		nm_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_line.add_child(nm_lbl)

		if helps_patient and not is_toxic:
			var star_l := Label.new()
			star_l.text = "★ Cocok"
			star_l.add_theme_font_size_override("font_size", 11)
			star_l.add_theme_color_override("font_color", Color("#f7d465"))
			star_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			top_line.add_child(star_l)

		var cnt_lbl := Label.new()
		cnt_lbl.text = "×%d" % remaining
		cnt_lbl.add_theme_font_size_override("font_size", 13)
		cnt_lbl.add_theme_color_override("font_color", Color("#9ee09f") if remaining > 0 else Color("#9e8372"))
		cnt_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_line.add_child(cnt_lbl)

		# Baris tag efek mini langsung di kartu!
		var tag_line := HFlowContainer.new()
		tag_line.add_theme_constant_override("h_separation", 4)
		tag_line.add_theme_constant_override("v_separation", 2)
		tag_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info_v.add_child(tag_line)

		for raw_t in tags:
			var tid: String = String(raw_t)
			var tcol: Color = AlchemyDatabase.get_tag_color(tid)
			var is_needed_tag: bool = missing_tags.has(tid)
			var chip := PanelContainer.new()
			chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
			chip.add_theme_stylebox_override(
				"panel",
				_make_box(Color("#2e261f").lerp(tcol, 0.28), tcol.lightened(0.25) if is_needed_tag else tcol, 1, 4, 5, 1)
			)
			var tl := Label.new()
			tl.text = AlchemyDatabase.get_tag_label(tid)
			tl.add_theme_font_size_override("font_size", 10)
			tl.add_theme_color_override("font_color", Color("#fff9e8") if is_needed_tag else Color("#e6dac4"))
			tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			chip.add_child(tl)
			tag_line.add_child(chip)

		_pouch_vbox.add_child(card_btn)


func _on_slot_clicked(slot_idx: int) -> void:
	if slot_idx >= 0 and slot_idx < _selected_slots.size():
		_selected_slots.remove_at(slot_idx)
		_refresh_all()


func _refresh_slots_and_preview() -> void:
	var slot_empty_sb: StyleBox = _make_9slice("slot_medali_kosong.png", 18.0, 6.0, 6.0, Color("#241a13"), Color("#6e5030"))
	var slot_fill_sb: StyleBox = _make_9slice("slot_medali_terisi.png", 18.0, 6.0, 6.0, Color("#24422c"), Color("#e8c05c"))

	for i in range(3):
		var btn: Button = _slot_buttons[i]
		var sic: TextureRect = _slot_icons[i]
		var slb: Label = _slot_labels[i]
		if i < _selected_slots.size():
			var hid: String = _selected_slots[i]
			var hdict: Dictionary = AlchemyDatabase.get_herb(hid)
			var hname: String = AlchemyDatabase.get_herb_name(hid)
			var icon_path: String = String(hdict.get("icon_path", ""))
			sic.texture = load(icon_path) as Texture2D if ResourceLoader.exists(icon_path, "Texture2D") else null
			sic.visible = (sic.texture != null)
			slb.text = hname + "\n(lepas ×)"
			slb.add_theme_color_override("font_color", Color("#f7f4dc"))
			btn.add_theme_stylebox_override("normal", slot_fill_sb)
			btn.add_theme_stylebox_override("hover", slot_fill_sb)
			btn.add_theme_stylebox_override("pressed", slot_fill_sb)
		else:
			sic.texture = null
			sic.visible = false
			slb.text = "Slot %d\n(Kosong)" % (i + 1)
			slb.add_theme_color_override("font_color", Color("#9e8b72"))
			btn.add_theme_stylebox_override("normal", slot_empty_sb)
			btn.add_theme_stylebox_override("hover", slot_empty_sb)
			btn.add_theme_stylebox_override("pressed", slot_empty_sb)

	for child in _preview_tags_flow.get_children():
		child.queue_free()

	var combined: Array[String] = AlchemyDatabase.get_combined_tags(_selected_slots)
	if combined.is_empty():
		var none_lbl: Label = Label.new()
		none_lbl.text = "(Masukkan 2–3 herbal untuk melihat gabungan khasiat)"
		none_lbl.add_theme_font_size_override("font_size", 11)
		none_lbl.add_theme_color_override("font_color", Color("#a8957b"))
		_preview_tags_flow.add_child(none_lbl)
	else:
		for tid in combined:
			_preview_tags_flow.add_child(_make_tag_badge(tid))

	var tox: Dictionary = AlchemyDatabase.check_toxicity(_selected_slots)
	if bool(tox["is_dangerous"]):
		_kuali_art.texture = _load_ui_tex("kuali_toksik.png")
		_kuali_caption.text = "Awas! Asap racun mengepul — tambahkan [Penawar Racun]!"
		_kuali_caption.add_theme_color_override("font_color", Color("#f5a4d0"))
		_toxic_banner_panel.add_theme_stylebox_override("panel", _make_box(Color("#47143d"), Color("#eb546b"), 2, 8, 10, 6))
		_toxic_banner_label.text = "BAHAYA TOKSIK! Bahan beracun tanpa [Penawar Racun]. Meracik sekarang memicu gagal beracun (Wabah +5%, Skor -50)!"
		_toxic_banner_label.add_theme_color_override("font_color", Color("#ffe8f0"))
		_toxic_icon.texture = LONTAR_STYLE.glyph("toksik")
	elif bool(tox["is_neutralized"]):
		_kuali_art.texture = _load_ui_tex("kuali_aman.png")
		_kuali_caption.text = "Kuah Usada mendidih bersih — racun telah dinetralkan!"
		_kuali_caption.add_theme_color_override("font_color", Color("#a8f0b8"))
		_toxic_banner_panel.add_theme_stylebox_override("panel", _make_box(Color("#194228"), Color("#68cc82"), 2, 8, 10, 6))
		_toxic_banner_label.text = "TOKSIK DINETRALKAN! Herbal [Penawar Racun] menetralkan racun — aman diracik!"
		_toxic_banner_label.add_theme_color_override("font_color", Color("#e2fce7"))
		_toxic_icon.texture = LONTAR_STYLE.glyph("berhasil")
	elif _selected_slots.size() >= 2:
		_kuali_art.texture = _load_ui_tex("kuali_aman.png")
		_kuali_caption.text = "Ramuan herbal hangat siap digerus & disaring ke botol!"
		_kuali_caption.add_theme_color_override("font_color", Color("#ccebb6"))
		_toxic_banner_panel.add_theme_stylebox_override("panel", _make_box(Color("#1b3020"), Color("#4b7d53"), 1, 8, 10, 6))
		_toxic_banner_label.text = "Status Keamanan: Aman (Bebas zat toksik)"
		_toxic_banner_label.add_theme_color_override("font_color", Color("#ccebd0"))
		_toxic_icon.texture = LONTAR_STYLE.glyph("berhasil")
	else:
		_kuali_art.texture = _load_ui_tex("kuali_kosong.png")
		_kuali_caption.text = "Tungku hangat menyala · Menunggu 2–3 bahan herbal"
		_kuali_caption.add_theme_color_override("font_color", Color("#c7b28f"))
		_toxic_banner_panel.add_theme_stylebox_override("panel", _make_box(Color("#1e261f"), Color("#465e49"), 1, 8, 10, 6))
		_toxic_banner_label.text = "Status Keamanan: Aman (Pilih minimal 2 bahan)"
		_toxic_banner_label.add_theme_color_override("font_color", Color("#c2d6c4"))
		_toxic_icon.texture = LONTAR_STYLE.glyph("berhasil")

	var can_brew: bool = _selected_slots.size() >= 2 and _selected_slots.size() <= 3
	_brew_btn.disabled = not can_brew
	if not can_brew:
		_brew_btn.text = "Pilih Minimal 2 Herbal (%d/2)" % _selected_slots.size()
		_apply_btn_style(_brew_btn, Color("#332922"), Color("#332922"), Color("#332922"), Color("#5c4c3e"), Color("#a69582"), 1, 8)
		_brew_btn.add_theme_stylebox_override("disabled", _make_box(Color("#2b231d"), Color("#4d4034"), 1, 8, 10, 6))
	elif bool(tox["is_dangerous"]):
		_brew_btn.text = "⚠ RACIK (BERISIKO TOKSIK!)"
		_apply_btn_style(_brew_btn, Color("#7d1c2e"), Color("#99243a"), Color("#5c1321"), Color("#f57a8a"), Color("#fff0f2"), 2, 8)
	else:
		_brew_btn.text = "RACIK RAMUAN! (%d Bahan)" % _selected_slots.size()
		_apply_btn_style(_brew_btn, Color("#266b3a"), Color("#318248"), Color("#1b522b"), Color("#e8c666"), Color("#fffce8"), 2, 8)

	# Rak 3 Botol Visual
	for c in _potion_rack_hbox.get_children():
		c.queue_free()
	var tex_full: Texture2D = _load_ui_tex("ikon_botol_penuh.png")
	var tex_empty: Texture2D = _load_ui_tex("ikon_botol_kosong.png")
	var ready_cnt: int = GameManager.ready_potions.size()
	for bi in range(GameManager.MAX_READY_POTIONS):
		var bt := TextureRect.new()
		bt.custom_minimum_size = Vector2(30, 30)
		bt.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bt.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		bt.texture = tex_full if bi < ready_cnt else tex_empty
		_potion_rack_hbox.add_child(bt)

	_potion_count_label.text = "Botol Ramuan Siap Pakai: %d / %d" % [ready_cnt, GameManager.MAX_READY_POTIONS]


func _refresh_patient_reference() -> void:
	for child in _patient_tabs_hbox.get_children():
		child.queue_free()
	for child in _patient_info_vbox.get_children():
		child.queue_free()

	var dark_ink: Color = Color("#2b190d")
	var sub_ink: Color = Color("#573a22")

	var active_entries: Array = []
	for pid in GameManager.diagnosed_patients.keys():
		var entry: Dictionary = GameManager.diagnosed_patients[pid]
		if not bool(entry.get("cured", false)):
			active_entries.append(entry)

	if active_entries.is_empty():
		var info: Label = Label.new()
		info.text = "Belum ada pasien sakit yang terdiagnosa.\n\nPetunjuk:\n• Dekati warga sakit di Desa Dukuh Wates lalu tekan [E] untuk memeriksa gejalanya.\n• Gejala & daftar tag penawar wajib akan tampil otomatis di gulungan ini!"
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_theme_font_size_override("font_size", 13)
		info.add_theme_color_override("font_color", sub_ink)
		_patient_info_vbox.add_child(info)
		return

	var found: bool = false
	for e in active_entries:
		if String(e["id"]) == _reference_patient_id:
			found = true
			break
	if not found:
		_reference_patient_id = String(active_entries[0]["id"])

	for e in active_entries:
		var eid: String = String(e["id"])
		var btn: Button = Button.new()
		btn.text = String(e["name"])
		btn.focus_mode = Control.FOCUS_NONE
		btn.add_theme_font_size_override("font_size", 12)
		var is_sel: bool = (eid == _reference_patient_id)
		_apply_btn_style(
			btn,
			Color("#6e3e1b") if is_sel else Color("#dfd0ab"),
			Color("#854c22") if is_sel else Color("#d1be92"),
			Color("#573014") if is_sel else Color("#c4af80"),
			Color("#b88232") if is_sel else Color("#9e7a48"),
			Color("#fff6de") if is_sel else dark_ink,
			2 if is_sel else 1,
			6,
			10,
			4
		)
		btn.pressed.connect(func() -> void:
			_reference_patient_id = eid
			_refresh_all()
		)
		_patient_tabs_hbox.add_child(btn)

	var target: Dictionary = GameManager.diagnosed_patients[_reference_patient_id]
	var symptoms: Array = target.get("symptoms", [])
	var req_tags: Array[String] = AlchemyDatabase.get_required_tags_for_symptoms(symptoms)
	var current_tags: Array[String] = AlchemyDatabase.get_combined_tags(_selected_slots)

	var p_hdr: Label = Label.new()
	p_hdr.text = "%s — %d Gejala Aktif" % [String(target["name"]), symptoms.size()]
	p_hdr.add_theme_font_size_override("font_size", 15)
	p_hdr.add_theme_color_override("font_color", dark_ink)
	_patient_info_vbox.add_child(p_hdr)

	for sid_raw in symptoms:
		var sid: String = String(sid_raw)
		var sym: Dictionary = AlchemyDatabase.get_symptom(sid)
		var scard := PanelContainer.new()
		scard.add_theme_stylebox_override("panel", _make_box(Color("#e8d9b5"), Color("#bd9659"), 1, 6, 8, 5))
		var symptom_row := HBoxContainer.new()
		symptom_row.add_theme_constant_override("separation", 7)
		symptom_row.add_child(LONTAR_STYLE.icon(sid, 22.0))
		var slbl: Label = Label.new()
		slbl.text = "%s\nButuh: %s" % [String(sym.get("name", sid)), AlchemyDatabase.format_tag_list(sym.get("required_tags", []))]
		slbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		slbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slbl.add_theme_font_size_override("font_size", 12)
		slbl.add_theme_color_override("font_color", Color("#6e1f1a"))
		symptom_row.add_child(slbl)
		scard.add_child(symptom_row)
		_patient_info_vbox.add_child(scard)

	var chk_hdr: Label = Label.new()
	chk_hdr.text = "CHECKLIST TAG PENAWAR WAJIB:"
	chk_hdr.add_theme_font_size_override("font_size", 12)
	chk_hdr.add_theme_color_override("font_color", Color("#664117"))
	_patient_info_vbox.add_child(chk_hdr)

	for rtag in req_tags:
		var covered: bool = current_tags.has(rtag)
		var crow := PanelContainer.new()
		crow.add_theme_stylebox_override(
			"panel",
			_make_box(Color("#d3e8c8") if covered else Color("#ebd8c3"), Color("#3e8a4e") if covered else Color("#bd6b4b"), 1, 6, 8, 4)
		)
		var clbl: Label = Label.new()
		clbl.text = ("✓  %s — TERPENUHI" if covered else "○  %s — Belum masuk Kuali") % AlchemyDatabase.get_tag_label(rtag)
		clbl.add_theme_font_size_override("font_size", 12)
		clbl.add_theme_color_override("font_color", Color("#175924") if covered else Color("#8a2a1e"))
		crow.add_child(clbl)
		_patient_info_vbox.add_child(crow)

	if _selected_slots.size() >= 2:
		var preview_eval: Dictionary = AlchemyDatabase.evaluate_potion(_selected_slots, symptoms)
		var st: String = String(preview_eval["status"])
		var pred_box: PanelContainer = PanelContainer.new()
		var pbg: Color = Color("#215e32")
		var pbd: Color = Color("#e3c164")
		if st == "TOXIC":
			pbg = Color("#6b1745")
			pbd = Color("#f06c85")
		elif st == "FAIL":
			pbg = Color("#7a2c24")
			pbd = Color("#e09675")
		elif st == "PARTIAL":
			pbg = Color("#855a19")
			pbd = Color("#ebd178")
		elif st == "GOOD":
			pbg = Color("#2e6644")
			pbd = Color("#b3de99")
		pred_box.add_theme_stylebox_override("panel", _make_box(pbg, pbd, 2, 8, 10, 8))
		_patient_info_vbox.add_child(pred_box)

		var plbl: Label = Label.new()
		plbl.text = "Pratinjau untuk %s:\n★ %s" % [String(target["name"]), String(preview_eval["title"])]
		plbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		plbl.add_theme_font_size_override("font_size", 12)
		plbl.add_theme_color_override("font_color", Color("#fffbe8"))
		pred_box.add_child(plbl)


func _on_brew_pressed() -> void:
	var result: Dictionary = GameManager.brew_potion_into_pouch(_selected_slots)
	if bool(result.get("ok", false)):
		EventBus.audio_cue_requested.emit(&"racik_berhasil")
		_set_result_style("ok", "berhasil")
		_selected_slots.clear()
		_status_note_label.text = "Racikan berhasil masuk botol! Tutup Kuali [R/Esc], dekati warga sakit, lalu tekan [E]."
		_status_note_label.add_theme_color_override("font_color", Color("#b8f7bc"))
		_refresh_all()
	elif bool(result.get("toxic_explosion", false)):
		EventBus.audio_cue_requested.emit(&"racik_toksik")
		_set_result_style("toksik", "toksik")
		_selected_slots.clear()
		_status_note_label.text = "GAGAL TOKSIK! Bahan terbuang, Wabah +5%, Skor -50. Padukan dengan [Penawar Racun]!"
		_status_note_label.add_theme_color_override("font_color", Color("#ff9eb2"))
		_refresh_all()
	else:
		EventBus.audio_cue_requested.emit(&"racik_gagal")
		_set_result_style("gagal", "gagal")
		_status_note_label.text = String(result.get("reason", "Gagal meracik."))
		_status_note_label.add_theme_color_override("font_color", Color("#ffd08a"))


func _set_result_style(mode: String, glyph: String) -> void:
	if _status_card == null:
		return
	var bg := Color("#261c14")
	var bd := Color("#6b5234")
	if mode == "ok":
		bg = Color("#1c3d26")
		bd = Color("#63ba77")
	elif mode == "toksik":
		bg = Color("#45183e")
		bd = Color("#d9577c")
	elif mode == "gagal":
		bg = Color("#472619")
		bd = Color("#d48a46")
	_status_card.add_theme_stylebox_override("panel", _make_box(bg, bd, 1, 8, 10, 6))
	if _status_icon != null:
		_status_icon.texture = LONTAR_STYLE.glyph(glyph)


func _make_tag_badge(tag_id: String) -> PanelContainer:
	return LONTAR_STYLE.tag_chip(tag_id)


func _apply_btn_style(btn: Button, bg: Color, hover_bg: Color, press_bg: Color, border: Color, font_col: Color, bw: int = 2, rad: int = 7, ph: int = 10, pv: int = 6) -> void:
	btn.add_theme_stylebox_override("normal", _make_box(bg, border, bw, rad, ph, pv))
	btn.add_theme_stylebox_override("hover", _make_box(hover_bg, border.lightened(0.18), bw, rad, ph, pv))
	btn.add_theme_stylebox_override("pressed", _make_box(press_bg, border, bw, rad, ph, pv))
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.add_theme_color_override("font_color", font_col)
	btn.add_theme_color_override("font_hover_color", font_col.lightened(0.08))
	btn.add_theme_color_override("font_pressed_color", font_col)


func _make_box(bg: Color, border: Color, border_w: int = 2, radius: int = 6, pad_h: int = 10, pad_v: int = 6) -> StyleBoxFlat:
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
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	return sb
