extends CanvasLayer

@export var use_lontar_style := false
const LONTAR_STYLE = preload("res://scripts/ui/LontarStyle.gd")
const HERB_ICON = preload("res://scripts/ui/HerbIcon.gd")

## LontarUsadaUI — Buku Lontar Usada bergaya manuskrip daun lontar Jawa abad XI x Ravenswatch.
## Terbuka penuh sejak awal: 40/40 Herbal Nusantara & 12/12 Gejala Wabah.
## Dilengkapi filter "Stage Ini" agar pemain langsung melihat herbal yang benar-benar tumbuh di peta aktif.

const UI_ART_DIR := "res://assets/stage1_3d/ui/"

var _current_category: String = "stage"
var _selected_herb_id: String = "kunyit"
var _selected_symptom_id: String = "demam_panas"
var _active_tab: int = 0

var _filter_buttons: Dictionary = {}
var _tab_buttons: Array[Button] = []
var _herb_list_vbox: VBoxContainer
var _herb_detail_vbox: VBoxContainer
var _symptom_list_vbox: VBoxContainer
var _symptom_detail_vbox: VBoxContainer
var _tab_container: TabContainer
var _header_count_label: Label


func _ready() -> void:
	visible = false
	_build_ui()


func open_lontar(default_tab: int = 0) -> void:
	if visible:
		return
	visible = true
	GameManager.set_plague_paused("lontar", true)
	GameManager.set_modal_open("lontar", true)
	# Pastikan jika herbal terpilih saat ini tidak ada di filter stage, tetap tampil aman
	select_tab(clampi(default_tab, 0, 1))
	_populate_herb_list()
	_show_herb_detail(_selected_herb_id)
	_populate_symptom_list()
	_show_symptom_detail(_selected_symptom_id)
	EventBus.lontar_toggled.emit(true)


func select_tab(tab_idx: int) -> void:
	_active_tab = clampi(tab_idx, 0, 1)
	if _tab_container != null:
		_tab_container.current_tab = _active_tab
	_refresh_tab_buttons()


func close_lontar() -> void:
	if not visible:
		return
	visible = false
	GameManager.set_plague_paused("lontar", false)
	GameManager.set_modal_open("lontar", false)
	EventBus.lontar_toggled.emit(false)


func toggle_lontar() -> void:
	if visible:
		close_lontar()
	else:
		open_lontar()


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
		tr.custom_minimum_size = Vector2(0, 22)
		tr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return tr
	var sep := HSeparator.new()
	return sep


func _build_ui() -> void:
	var backdrop: ColorRect = ColorRect.new()
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.05, 0.03, 0.02, 0.80)
	add_child(backdrop)

	var main_panel: PanelContainer = PanelContainer.new()
	main_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	main_panel.offset_left = 40.0
	main_panel.offset_top = 24.0
	main_panel.offset_right = -40.0
	main_panel.offset_bottom = -24.0
	main_panel.add_theme_stylebox_override(
		"panel",
		_make_9slice("panel_meja_ukir.png", 24.0, 22.0, 16.0, Color(0.17, 0.11, 0.08, 0.98), Color(0.82, 0.64, 0.24))
	)
	add_child(main_panel)

	var root_vbox: VBoxContainer = VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 10)
	main_panel.add_child(root_vbox)

	# --- HEADER ---
	var header_hbox: HBoxContainer = HBoxContainer.new()
	header_hbox.add_theme_constant_override("separation", 12)
	root_vbox.add_child(header_hbox)

	var book_icon := LONTAR_STYLE.icon("buku", 36.0)
	if book_icon.texture != null:
		header_hbox.add_child(book_icon)

	var title_vbox: VBoxContainer = VBoxContainer.new()
	title_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_vbox.add_theme_constant_override("separation", 1)
	header_hbox.add_child(title_vbox)

	var title_lbl: Label = Label.new()
	title_lbl.text = "Buku Lontar Usada"
	LONTAR_STYLE.heading(title_lbl, 25, Color("#f4dc9e"))
	title_vbox.add_child(title_lbl)

	_header_count_label = Label.new()
	_header_count_label.text = "Kitab 40 Herbal Nusantara & 12 Gejala Wabah · Cocokkan Tag Efek sebelum meracik di Kuali [R]"
	_header_count_label.add_theme_font_size_override("font_size", 12)
	_header_count_label.add_theme_color_override("font_color", Color("#d4c09e"))
	title_vbox.add_child(_header_count_label)

	var pause_badge: PanelContainer = PanelContainer.new()
	pause_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pause_badge.add_theme_stylebox_override("panel", _make_box(Color("#1e3d2a"), Color("#6bb580"), 2, 8, 12, 6))
	header_hbox.add_child(pause_badge)
	var pause_lbl: Label = Label.new()
	pause_lbl.text = "WABAH DIJEDA"
	pause_lbl.add_theme_font_size_override("font_size", 12)
	pause_lbl.add_theme_color_override("font_color", Color("#d6f5dc"))
	pause_badge.add_child(pause_lbl)

	var close_btn: Button = Button.new()
	close_btn.text = "  [X] Tutup (L / Esc)  "
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.add_theme_font_size_override("font_size", 13)
	_apply_btn_style(close_btn, Color("#6e2420"), Color("#8c302a"), Color("#4f1815"), Color("#dfa078"), Color("#fff2e6"), 2, 8)
	close_btn.pressed.connect(close_lontar)
	header_hbox.add_child(close_btn)

	# --- BAR TAB KUSTOM BERUKIR (Mengganti tab abu-abu bawaan Godot) ---
	var tab_bar: HBoxContainer = HBoxContainer.new()
	tab_bar.add_theme_constant_override("separation", 10)
	root_vbox.add_child(tab_bar)

	_tab_buttons.clear()
	var tab_defs: Array = [
		[0, "Ensiklopedia 40 Herbal Nusantara", "buku"],
		[1, "Panduan 12 Gejala Wabah & Resep", "demam_panas"],
	]
	for td in tab_defs:
		var t_idx: int = int(td[0])
		var t_btn: Button = Button.new()
		t_btn.text = "  " + String(td[1])
		t_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t_btn.custom_minimum_size = Vector2(0, 38)
		t_btn.focus_mode = Control.FOCUS_NONE
		t_btn.add_theme_font_size_override("font_size", 14)
		var gtex: Texture2D = LONTAR_STYLE.glyph(String(td[2]))
		if gtex != null:
			LONTAR_STYLE.button_icon(t_btn, gtex, 20)
		t_btn.pressed.connect(func() -> void: select_tab(t_idx))
		tab_bar.add_child(t_btn)
		_tab_buttons.append(t_btn)

	# --- ISI TAB ---
	_tab_container = TabContainer.new()
	_tab_container.tabs_visible = false
	_tab_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var empty_tc := StyleBoxEmpty.new()
	_tab_container.add_theme_stylebox_override("panel", empty_tc)
	root_vbox.add_child(_tab_container)

	_build_tab_herbs()
	_build_tab_symptoms()
	_refresh_tab_buttons()


func _refresh_tab_buttons() -> void:
	for i in range(_tab_buttons.size()):
		var b: Button = _tab_buttons[i]
		if i == _active_tab:
			_apply_btn_style(b, Color("#734922"), Color("#855628"), Color("#5e3a1a"), Color("#efd084"), Color("#fff7df"), 2, 8)
		else:
			_apply_btn_style(b, Color("#291c14"), Color("#3b281c"), Color("#211610"), Color("#785836"), Color("#cbb798"), 1, 8)


func _build_tab_herbs() -> void:
	var tab1: VBoxContainer = VBoxContainer.new()
	tab1.name = "TabHerbs"
	tab1.add_theme_constant_override("separation", 8)
	_tab_container.add_child(tab1)

	# Filter Bar rapi (default: Stage Ini agar fokus ke herbal yang benar-benar ada di peta!)
	var filter_hbox: HFlowContainer = HFlowContainer.new()
	filter_hbox.add_theme_constant_override("h_separation", 6)
	filter_hbox.add_theme_constant_override("v_separation", 5)
	tab1.add_child(filter_hbox)

	var filters: Array = [
		["stage", "★ Di Stage Ini"],
		["owned", "Di Kantong"],
		["all", "Semua (40)"],
		["empon_empon", "Empon-Empon"],
		["daun_berkhasiat", "Daun"],
		["akar_batang_kulit", "Akar & Kayu"],
		["rempah_biji", "Rempah & Biji"],
		["bunga_buah_sakral", "Bunga & Sakral"],
		["toksik", "! Toksik"],
	]
	for f in filters:
		var fid: String = String(f[0])
		var flabel: String = String(f[1])
		var btn: Button = Button.new()
		btn.text = flabel
		btn.focus_mode = Control.FOCUS_NONE
		btn.add_theme_font_size_override("font_size", 12)
		btn.pressed.connect(_on_filter_selected.bind(fid))
		filter_hbox.add_child(btn)
		_filter_buttons[fid] = btn

	# Split Content: Kiri Indeks Kayu Gelap + Kanan Lembar Daun Lontar Hangat
	var split: HBoxContainer = HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 14)
	tab1.add_child(split)

	var left_panel: PanelContainer = PanelContainer.new()
	left_panel.custom_minimum_size = Vector2(365, 0)
	left_panel.add_theme_stylebox_override(
		"panel",
		_make_9slice("panel_batu_gelap.png", 18.0, 10.0, 10.0, Color(0.12, 0.08, 0.06), Color(0.54, 0.39, 0.22))
	)
	split.add_child(left_panel)

	var left_scroll: ScrollContainer = ScrollContainer.new()
	left_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_panel.add_child(left_scroll)

	_herb_list_vbox = VBoxContainer.new()
	_herb_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_herb_list_vbox.add_theme_constant_override("separation", 5)
	left_scroll.add_child(_herb_list_vbox)

	var right_panel: PanelContainer = PanelContainer.new()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.add_theme_stylebox_override(
		"panel",
		_make_9slice("panel_lembar_lontar.png", 22.0, 22.0, 16.0, Color(0.95, 0.90, 0.78), Color(0.68, 0.48, 0.16))
	)
	split.add_child(right_panel)

	var right_scroll: ScrollContainer = ScrollContainer.new()
	right_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.add_child(right_scroll)

	_herb_detail_vbox = VBoxContainer.new()
	_herb_detail_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_herb_detail_vbox.add_theme_constant_override("separation", 10)
	right_scroll.add_child(_herb_detail_vbox)


func _build_tab_symptoms() -> void:
	var tab2: HBoxContainer = HBoxContainer.new()
	tab2.name = "TabSymptoms"
	tab2.add_theme_constant_override("separation", 14)
	_tab_container.add_child(tab2)

	var left_panel: PanelContainer = PanelContainer.new()
	left_panel.custom_minimum_size = Vector2(375, 0)
	left_panel.add_theme_stylebox_override(
		"panel",
		_make_9slice("panel_batu_gelap.png", 18.0, 10.0, 10.0, Color(0.12, 0.08, 0.06), Color(0.54, 0.39, 0.22))
	)
	tab2.add_child(left_panel)

	var left_scroll: ScrollContainer = ScrollContainer.new()
	left_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_panel.add_child(left_scroll)

	_symptom_list_vbox = VBoxContainer.new()
	_symptom_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_symptom_list_vbox.add_theme_constant_override("separation", 5)
	left_scroll.add_child(_symptom_list_vbox)

	var right_panel: PanelContainer = PanelContainer.new()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.add_theme_stylebox_override(
		"panel",
		_make_9slice("panel_lembar_lontar.png", 22.0, 22.0, 16.0, Color(0.95, 0.90, 0.78), Color(0.68, 0.48, 0.16))
	)
	tab2.add_child(right_panel)

	var right_scroll: ScrollContainer = ScrollContainer.new()
	right_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.add_child(right_scroll)

	_symptom_detail_vbox = VBoxContainer.new()
	_symptom_detail_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_symptom_detail_vbox.add_theme_constant_override("separation", 10)
	right_scroll.add_child(_symptom_detail_vbox)


func _on_filter_selected(category_id: String) -> void:
	_current_category = category_id
	_populate_herb_list()


func _herb_in_current_stage(herb: Dictionary) -> bool:
	var st_arr: Array = herb.get("stages", [])
	for v in st_arr:
		if int(v) == GameManager.current_stage:
			return true
	return false


func _populate_herb_list() -> void:
	if _herb_list_vbox == null:
		return
	for child in _herb_list_vbox.get_children():
		child.queue_free()

	var stage_count: int = 0
	for h0 in AlchemyDatabase.get_all_herbs():
		if _herb_in_current_stage(h0):
			stage_count += 1
	if _filter_buttons.has("stage"):
		(_filter_buttons["stage"] as Button).text = "★ Stage %d (%d)" % [GameManager.current_stage, stage_count]

	for fid in _filter_buttons.keys():
		var b: Button = _filter_buttons[fid]
		if String(fid) == _current_category:
			_apply_btn_style(b, Color("#c79332"), Color("#d6a340"), Color("#a67824"), Color("#fff0b5"), Color("#1e1208"), 2, 6, 10, 5)
		else:
			_apply_btn_style(b, Color("#2f1f14"), Color("#422c1d"), Color("#24170f"), Color("#6d5030"), Color("#e8dac0"), 1, 6, 10, 5)

	var all_herbs: Array = AlchemyDatabase.get_all_herbs()
	var filtered: Array = []
	for herb in all_herbs:
		var hid: String = String(herb.get("id", ""))
		var cat: String = String(herb.get("category", ""))
		var tags: Array = herb.get("effect_tags", [])
		if _current_category == "all":
			filtered.append(herb)
		elif _current_category == "stage":
			if _herb_in_current_stage(herb):
				filtered.append(herb)
		elif _current_category == "owned":
			if GameManager.get_herb_count(hid) > 0:
				filtered.append(herb)
		elif _current_category == "toksik":
			if tags.has("toksik"):
				filtered.append(herb)
		elif cat == _current_category:
			filtered.append(herb)

	if filtered.is_empty():
		var empty_lbl: Label = Label.new()
		empty_lbl.text = "Tidak ada herbal pada filter ini."
		empty_lbl.add_theme_color_override("font_color", Color("#c8b698"))
		_herb_list_vbox.add_child(empty_lbl)
		return

	var index_num: int = 1
	for herb in filtered:
		var hid: String = String(herb.get("id", ""))
		var hname: String = String(herb.get("name", hid))
		var tags: Array = herb.get("effect_tags", [])
		var is_toxic: bool = tags.has("toksik")
		var in_stage: bool = _herb_in_current_stage(herb)
		var stock: int = GameManager.get_herb_count(hid)

		var btn: Button = Button.new()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.focus_mode = Control.FOCUS_NONE
		btn.custom_minimum_size = Vector2(0, 36)
		var icon_path: String = String(herb.get("icon_path", ""))
		if ResourceLoader.exists(icon_path, "Texture2D"):
			LONTAR_STYLE.button_icon(btn, load(icon_path), 22)

		var suffix: String = ""
		if stock > 0:
			suffix += "  [×%d]" % stock
		if is_toxic:
			suffix += "  [! TOKSIK]"
		elif in_stage and _current_category != "stage":
			suffix += "  · S%d" % GameManager.current_stage
		btn.text = " %02d. %s%s" % [index_num, hname, suffix]
		btn.add_theme_font_size_override("font_size", 13)

		var is_sel: bool = (hid == _selected_herb_id)
		var bg: Color = Color("#613b1c") if is_sel else (Color("#3b1a42") if is_toxic else Color("#241710"))
		var hov: Color = Color("#744723") if is_sel else (Color("#4d2257") if is_toxic else Color("#352317"))
		var border: Color = Color("#f0ca6c") if is_sel else (Color("#aa58be") if is_toxic else Color("#593f26"))
		var txt_col: Color = Color("#fff6dc") if is_sel else (Color("#f7d4ff") if is_toxic else Color("#efe3cb"))
		_apply_btn_style(btn, bg, hov, bg.darkened(0.15), border, txt_col, 2 if is_sel else 1, 7, 9, 5)
		btn.pressed.connect(func() -> void:
			_selected_herb_id = hid
			_populate_herb_list()
			_show_herb_detail(hid)
		)
		_herb_list_vbox.add_child(btn)
		index_num += 1


func _show_herb_detail(herb_id: String) -> void:
	if _herb_detail_vbox == null:
		return
	for child in _herb_detail_vbox.get_children():
		child.queue_free()

	var herb: Dictionary = AlchemyDatabase.get_herb(herb_id)
	if herb.is_empty():
		return

	var dark_ink: Color = Color("#2b190d")
	var sub_ink: Color = Color("#573a22")
	var tags: Array = herb.get("effect_tags", [])
	var is_toxic: bool = tags.has("toksik")
	var in_stage: bool = _herb_in_current_stage(herb)
	var stock: int = GameManager.get_herb_count(herb_id)

	# Hiasan tali pengikat lontar di puncak halaman
	_herb_detail_vbox.add_child(_make_tali_divider())

	var title_hbox: HBoxContainer = HBoxContainer.new()
	title_hbox.add_theme_constant_override("separation", 14)
	_herb_detail_vbox.add_child(title_hbox)

	# Bingkai medali perkamen untuk ikon botani besar
	var icon_frame: PanelContainer = PanelContainer.new()
	icon_frame.add_theme_stylebox_override("panel", _make_box(Color("#e8d5ad"), Color("#a87b39"), 2, 10, 8, 8))
	icon_frame.add_child(HERB_ICON.make(herb, 56.0))
	title_hbox.add_child(icon_frame)

	var name_vbox: VBoxContainer = VBoxContainer.new()
	name_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_vbox.add_theme_constant_override("separation", 3)
	title_hbox.add_child(name_vbox)

	var name_lbl: Label = Label.new()
	name_lbl.text = "%s (%s)" % [String(herb.get("name", "")), String(herb.get("local_name", ""))]
	LONTAR_STYLE.heading(name_lbl, 25, dark_ink)
	name_vbox.add_child(name_lbl)

	var latin_lbl: Label = Label.new()
	latin_lbl.text = "Nama Latin: %s" % String(herb.get("latin_name", ""))
	latin_lbl.add_theme_font_size_override("font_size", 13)
	latin_lbl.add_theme_color_override("font_color", sub_ink)
	name_vbox.add_child(latin_lbl)

	var badge_row: HFlowContainer = HFlowContainer.new()
	badge_row.add_theme_constant_override("h_separation", 8)
	name_vbox.add_child(badge_row)
	var stock_pill := PanelContainer.new()
	stock_pill.add_theme_stylebox_override("panel", _make_box(Color("#275938") if stock > 0 else Color("#705c44"), Color("#8e6d36"), 1, 6, 8, 3))
	var stock_lbl := Label.new()
	stock_lbl.text = "Stok di Kantong: %d" % stock
	stock_lbl.add_theme_font_size_override("font_size", 12)
	stock_lbl.add_theme_color_override("font_color", Color("#f7f4e6"))
	stock_pill.add_child(stock_lbl)
	badge_row.add_child(stock_pill)

	if in_stage:
		var st_pill := PanelContainer.new()
		st_pill.add_theme_stylebox_override("panel", _make_box(Color("#8c5c1f"), Color("#d4a246"), 1, 6, 8, 3))
		var st_lbl := Label.new()
		st_lbl.text = "★ Tumbuh di Stage %d" % GameManager.current_stage
		st_lbl.add_theme_font_size_override("font_size", 12)
		st_lbl.add_theme_color_override("font_color", Color("#fff6d9"))
		st_pill.add_child(st_lbl)
		badge_row.add_child(st_pill)

	# Kotak Lokasi Tumbuh Akurat + Kategori
	var loc_panel: PanelContainer = PanelContainer.new()
	loc_panel.add_theme_stylebox_override("panel", _make_box(Color("#e8d9b5"), Color("#b3843c"), 2, 8, 12, 8))
	_herb_detail_vbox.add_child(loc_panel)
	var loc_v: VBoxContainer = VBoxContainer.new()
	loc_v.add_theme_constant_override("separation", 3)
	loc_panel.add_child(loc_v)

	var loc_title: Label = Label.new()
	loc_title.text = "LOKASI TUMBUH: %s" % String(herb.get("location_label", "Stage 1"))
	loc_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	loc_title.add_theme_font_size_override("font_size", 14)
	loc_title.add_theme_color_override("font_color", Color("#3a220c"))
	loc_v.add_child(loc_title)

	var cat_label: String = AlchemyDatabase.get_category_label(String(herb.get("category", "")))
	var rarity_text: String = String(herb.get("rarity", "umum")).replace("_", " ").capitalize()
	var meta_lbl: Label = Label.new()
	meta_lbl.text = "Kategori: %s   ·   Kelangkaan: %s" % [cat_label, rarity_text]
	meta_lbl.add_theme_font_size_override("font_size", 12)
	meta_lbl.add_theme_color_override("font_color", sub_ink)
	loc_v.add_child(meta_lbl)

	# Peringatan Toksik jika ada
	if is_toxic:
		var warn_box: PanelContainer = PanelContainer.new()
		warn_box.add_theme_stylebox_override("panel", _make_box(Color("#471754"), Color("#d4576c"), 2, 8, 12, 8))
		_herb_detail_vbox.add_child(warn_box)
		var warning_row := HBoxContainer.new()
		warning_row.add_theme_constant_override("separation", 10)
		warning_row.add_child(LONTAR_STYLE.icon("toksik", 26.0))
		var warn_lbl: Label = Label.new()
		warn_lbl.text = "PERINGATAN BAHAN TOKSIK! Jika diracik TANPA herbal bertag [Penawar Racun / detoks], ramuan akan gagal beracun (Wabah +5%, Skor -50). Padukan dengan Temulawak, Sambiloto, atau Akar Alang-Alang!"
		warn_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		warn_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		warn_lbl.add_theme_font_size_override("font_size", 12)
		warn_lbl.add_theme_color_override("font_color", Color("#ffe8f2"))
		warning_row.add_child(warn_lbl)
		warn_box.add_child(warning_row)

	# Tag Efek
	var tag_header: Label = Label.new()
	tag_header.text = "KHASIAT & TAG EFEK:"
	tag_header.add_theme_font_size_override("font_size", 13)
	tag_header.add_theme_color_override("font_color", dark_ink)
	_herb_detail_vbox.add_child(tag_header)

	var tag_flow: HFlowContainer = HFlowContainer.new()
	tag_flow.add_theme_constant_override("h_separation", 8)
	tag_flow.add_theme_constant_override("v_separation", 6)
	_herb_detail_vbox.add_child(tag_flow)
	for raw_tag in tags:
		tag_flow.add_child(_make_tag_badge(String(raw_tag)))

	for raw_tag in tags:
		var tid: String = String(raw_tag)
		var tinfo: Dictionary = AlchemyDatabase.get_tag_info(tid)
		var tdesc: Label = Label.new()
		tdesc.text = "• %s — %s" % [String(tinfo.get("label", tid)), String(tinfo.get("description", ""))]
		tdesc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tdesc.add_theme_font_size_override("font_size", 12)
		tdesc.add_theme_color_override("font_color", sub_ink)
		_herb_detail_vbox.add_child(tdesc)

	# Catatan Edukatif Ilmu Usada
	var note_panel: PanelContainer = PanelContainer.new()
	note_panel.add_theme_stylebox_override("panel", _make_box(Color("#e3d0a6"), Color("#997036"), 2, 8, 14, 10))
	_herb_detail_vbox.add_child(note_panel)

	var note_vbox: VBoxContainer = VBoxContainer.new()
	note_vbox.add_theme_constant_override("separation", 4)
	note_panel.add_child(note_vbox)

	var note_title: Label = Label.new()
	note_title.text = "CATATAN ILMU USADA & ETNOBOTANI"
	note_title.add_theme_font_size_override("font_size", 12)
	note_title.add_theme_color_override("font_color", Color("#6b4416"))
	note_vbox.add_child(note_title)

	var note_body: Label = Label.new()
	note_body.text = String(herb.get("educational_note", ""))
	note_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note_body.add_theme_font_size_override("font_size", 14)
	note_body.add_theme_color_override("font_color", dark_ink)
	note_vbox.add_child(note_body)


func _get_active_patient_symptoms() -> Dictionary:
	var active_syms: Dictionary = {}
	for pid in GameManager.diagnosed_patients.keys():
		var e: Dictionary = GameManager.diagnosed_patients[pid]
		if not bool(e.get("cured", false)):
			for s in e.get("symptoms", []):
				active_syms[String(s)] = true
	return active_syms


func _populate_symptom_list() -> void:
	if _symptom_list_vbox == null:
		return
	for child in _symptom_list_vbox.get_children():
		child.queue_free()

	var active_syms: Dictionary = _get_active_patient_symptoms()
	var idx: int = 1
	for sym in AlchemyDatabase.get_all_symptoms():
		var sid: String = String(sym.get("id", ""))
		var sname: String = String(sym.get("name", sid))
		var sev: String = String(sym.get("severity", "ringan")).capitalize()
		var min_st: int = int(sym.get("min_stage", 1))
		var needed_now: bool = active_syms.has(sid)

		var btn: Button = Button.new()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.focus_mode = Control.FOCUS_NONE
		btn.custom_minimum_size = Vector2(0, 36)
		btn.text = " %02d. %s%s" % [idx, sname, "  [★ PASIEN]" if needed_now else ("  (S%d · %s)" % [min_st, sev])]
		btn.add_theme_font_size_override("font_size", 13)

		var is_sel: bool = (sid == _selected_symptom_id)
		var bg: Color = Color("#633a1a") if is_sel else (Color("#3b2816") if needed_now else Color("#241710"))
		var hov: Color = Color("#784821") if is_sel else Color("#362317")
		var border: Color = Color("#f0ca6c") if is_sel else (Color("#d99c3b") if needed_now else Color("#593f26"))
		_apply_btn_style(btn, bg, hov, bg.darkened(0.15), border, Color("#fff5d9") if (is_sel or needed_now) else Color("#ede0c7"), 2 if (is_sel or needed_now) else 1, 7, 9, 5)
		btn.pressed.connect(func() -> void:
			_selected_symptom_id = sid
			_populate_symptom_list()
			_show_symptom_detail(sid)
		)
		var sg: Texture2D = LONTAR_STYLE.glyph(sid)
		if sg != null:
			LONTAR_STYLE.button_icon(btn, sg, 19)
		_symptom_list_vbox.add_child(btn)
		idx += 1

	var sep: HSeparator = HSeparator.new()
	_symptom_list_vbox.add_child(sep)

	var combo_btn: Button = Button.new()
	combo_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	combo_btn.focus_mode = Control.FOCUS_NONE
	combo_btn.custom_minimum_size = Vector2(0, 38)
	combo_btn.text = " ★ Panduan Multi-Gejala & Aturan Toksik"
	combo_btn.add_theme_font_size_override("font_size", 13)
	var is_combo_sel: bool = (_selected_symptom_id == "__COMBO_GUIDE__")
	_apply_btn_style(
		combo_btn,
		Color("#245232") if is_combo_sel else Color("#1b3622"),
		Color("#2e663f"),
		Color("#162c1c"),
		Color("#e8c864") if is_combo_sel else Color("#6e9c5a"),
		Color("#f3fadb"),
		2,
		7,
		10,
		6
	)
	combo_btn.pressed.connect(func() -> void:
		_selected_symptom_id = "__COMBO_GUIDE__"
		_populate_symptom_list()
		_show_combo_guides()
	)
	_symptom_list_vbox.add_child(combo_btn)


func _show_symptom_detail(symptom_id: String) -> void:
	if symptom_id == "__COMBO_GUIDE__":
		_show_combo_guides()
		return
	if _symptom_detail_vbox == null:
		return
	for child in _symptom_detail_vbox.get_children():
		child.queue_free()

	var sym: Dictionary = AlchemyDatabase.get_symptom(symptom_id)
	if sym.is_empty():
		return

	var dark_ink: Color = Color("#2b190d")
	var sub_ink: Color = Color("#573a22")

	_symptom_detail_vbox.add_child(_make_tali_divider())

	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 12)
	var sym_frame := PanelContainer.new()
	sym_frame.add_theme_stylebox_override("panel", _make_box(Color("#e8d5ad"), Color("#a87b39"), 2, 10, 6, 6))
	sym_frame.add_child(LONTAR_STYLE.icon(symptom_id, 42.0))
	title_row.add_child(sym_frame)

	var t_v := VBoxContainer.new()
	t_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var name_lbl: Label = Label.new()
	name_lbl.text = String(sym.get("name", symptom_id))
	LONTAR_STYLE.heading(name_lbl, 24, dark_ink)
	t_v.add_child(name_lbl)
	var meta_lbl: Label = Label.new()
	meta_lbl.text = "Tingkat: %s   ·   Muncul Mulai: Stage %d" % [
		String(sym.get("severity", "ringan")).capitalize(),
		int(sym.get("min_stage", 1))
	]
	meta_lbl.add_theme_font_size_override("font_size", 12)
	meta_lbl.add_theme_color_override("font_color", sub_ink)
	t_v.add_child(meta_lbl)
	title_row.add_child(t_v)
	_symptom_detail_vbox.add_child(title_row)

	var desc_lbl: Label = Label.new()
	desc_lbl.text = String(sym.get("description", ""))
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_lbl.add_theme_font_size_override("font_size", 14)
	desc_lbl.add_theme_color_override("font_color", dark_ink)
	_symptom_detail_vbox.add_child(desc_lbl)

	var req_row: HBoxContainer = HBoxContainer.new()
	req_row.add_theme_constant_override("separation", 8)
	var req_hdr: Label = Label.new()
	req_hdr.text = "TAG PENAWAR WAJIB:"
	req_hdr.add_theme_font_size_override("font_size", 13)
	req_hdr.add_theme_color_override("font_color", dark_ink)
	req_row.add_child(req_hdr)
	for raw_tag in sym.get("required_tags", []):
		req_row.add_child(_make_tag_badge(String(raw_tag)))
	_symptom_detail_vbox.add_child(req_row)

	var hint_lbl: Label = Label.new()
	hint_lbl.text = "Petunjuk Usada: %s" % String(sym.get("hint_text", ""))
	hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_lbl.add_theme_font_size_override("font_size", 13)
	hint_lbl.add_theme_color_override("font_color", sub_ink)
	_symptom_detail_vbox.add_child(hint_lbl)

	var rec_hdr: Label = Label.new()
	rec_hdr.text = "CONTOH RESEP KOMBINASI HERBAL VALID (2–3 BAHAN):"
	rec_hdr.add_theme_font_size_override("font_size", 13)
	rec_hdr.add_theme_color_override("font_color", Color("#6b4416"))
	_symptom_detail_vbox.add_child(rec_hdr)

	var recipes: Array = sym.get("example_recipes", [])
	var r_idx: int = 1
	for rec in recipes:
		if typeof(rec) != TYPE_DICTIONARY:
			continue
		var r_herbs: Array = rec.get("herbs", [])
		var r_note: String = String(rec.get("note", ""))

		var all_in_stock: bool = true
		for hid_raw in r_herbs:
			if GameManager.get_herb_count(String(hid_raw)) <= 0:
				all_in_stock = false

		var card: PanelContainer = PanelContainer.new()
		card.add_theme_stylebox_override(
			"panel",
			_make_box(Color("#e6dfbe") if all_in_stock else Color("#e6d5af"), Color("#3e854e") if all_in_stock else Color("#a67c3b"), 2 if all_in_stock else 1, 8, 12, 8)
		)
		_symptom_detail_vbox.add_child(card)

		var cv: VBoxContainer = VBoxContainer.new()
		cv.add_theme_constant_override("separation", 6)
		card.add_child(cv)

		# Baris ikon herbal visual di setiap kartu resep!
		var herb_row: HFlowContainer = HFlowContainer.new()
		herb_row.add_theme_constant_override("h_separation", 8)
		herb_row.add_theme_constant_override("v_separation", 4)
		cv.add_child(herb_row)

		var num_lbl := Label.new()
		num_lbl.text = "Resep #%d:" % r_idx
		num_lbl.add_theme_font_size_override("font_size", 13)
		num_lbl.add_theme_color_override("font_color", Color("#1d612a") if all_in_stock else dark_ink)
		herb_row.add_child(num_lbl)

		for hi in range(r_herbs.size()):
			var hid: String = String(r_herbs[hi])
			var hdict: Dictionary = AlchemyDatabase.get_herb(hid)
			var cnt: int = GameManager.get_herb_count(hid)
			if hi > 0:
				var plus_l := Label.new()
				plus_l.text = "+"
				plus_l.add_theme_font_size_override("font_size", 14)
				plus_l.add_theme_color_override("font_color", sub_ink)
				herb_row.add_child(plus_l)
			var pill := HBoxContainer.new()
			pill.add_theme_constant_override("separation", 4)
			pill.add_child(HERB_ICON.make(hdict, 20.0))
			var hl := Label.new()
			hl.text = "%s (×%d)" % [AlchemyDatabase.get_herb_name(hid), cnt]
			hl.add_theme_font_size_override("font_size", 13)
			hl.add_theme_color_override("font_color", Color("#185e27") if cnt > 0 else dark_ink)
			pill.add_child(hl)
			herb_row.add_child(pill)

		if all_in_stock:
			var ok_lbl := Label.new()
			ok_lbl.text = "  [✓ SIAP DIRACIK!]"
			ok_lbl.add_theme_font_size_override("font_size", 13)
			ok_lbl.add_theme_color_override("font_color", Color("#186629"))
			herb_row.add_child(ok_lbl)

		var comb_tags: Array[String] = AlchemyDatabase.get_combined_tags(r_herbs)
		var cflow: HFlowContainer = HFlowContainer.new()
		cflow.add_theme_constant_override("h_separation", 6)
		cflow.add_theme_constant_override("v_separation", 4)
		cv.add_child(cflow)
		for t in comb_tags:
			cflow.add_child(_make_tag_badge(t))

		var r_note_lbl: Label = Label.new()
		r_note_lbl.text = r_note
		r_note_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r_note_lbl.add_theme_font_size_override("font_size", 12)
		r_note_lbl.add_theme_color_override("font_color", sub_ink)
		cv.add_child(r_note_lbl)
		r_idx += 1


func _show_combo_guides() -> void:
	if _symptom_detail_vbox == null:
		return
	for child in _symptom_detail_vbox.get_children():
		child.queue_free()

	var dark_ink: Color = Color("#2b190d")
	_symptom_detail_vbox.add_child(_make_tali_divider())

	var title_lbl: Label = Label.new()
	title_lbl.text = "Panduan Kombinasi Multi-Gejala & Aturan Toksik"
	LONTAR_STYLE.heading(title_lbl, 22, dark_ink)
	_symptom_detail_vbox.add_child(title_lbl)

	var intro: Label = Label.new()
	intro.text = "Pasien di Desa Girah sering menderita 2–3 gejala sekaligus. Masukkan 2–3 herbal ke Kuali agar gabungan Tag Efeknya memenuhi seluruh gejala pasien (tanpa bahan mubazir untuk USADA UTAMA!)."
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro.add_theme_font_size_override("font_size", 13)
	intro.add_theme_color_override("font_color", Color("#52341c"))
	_symptom_detail_vbox.add_child(intro)

	for guide in AlchemyDatabase.combo_guides:
		if typeof(guide) != TYPE_DICTIONARY:
			continue
		var card: PanelContainer = PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_box(Color("#e6d5af"), Color("#a67c3b"), 2, 8, 12, 8))
		_symptom_detail_vbox.add_child(card)

		var cv: VBoxContainer = VBoxContainer.new()
		cv.add_theme_constant_override("separation", 5)
		card.add_child(cv)

		var g_title: Label = Label.new()
		g_title.text = String(guide.get("title", ""))
		g_title.add_theme_font_size_override("font_size", 14)
		g_title.add_theme_color_override("font_color", dark_ink)
		g_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cv.add_child(g_title)

		var tflow: HFlowContainer = HFlowContainer.new()
		tflow.add_theme_constant_override("h_separation", 6)
		cv.add_child(tflow)
		for raw_t in guide.get("required_tags", []):
			tflow.add_child(_make_tag_badge(String(raw_t)))

		for raw_line in guide.get("recipes", []):
			var line_lbl: Label = Label.new()
			line_lbl.text = "  • " + String(raw_line)
			line_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			line_lbl.add_theme_font_size_override("font_size", 13)
			line_lbl.add_theme_color_override("font_color", Color("#331e10"))
			cv.add_child(line_lbl)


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
