extends Control
## MainMenu — Menu Utama resmi Husada Girah bergaya Lontar Usada x Ravenswatch 3D.
## Menjadi target tombol [F5] (project.godot) dan menghubungkan langsung ke Stage 1 3D (Stage01_DesaGirah3D.tscn),
## Pilihan Stage 1–4, Buku Lontar Usada (40 Herbal), serta Panduan Singkat.

const LONTAR_STYLE = preload("res://scripts/ui/LontarStyle.gd")
const RouteMapScript = preload("res://scripts/ui/WorldRouteMapControl.gd")
const LontarUIScene = preload("res://scenes/ui/LontarUsadaUI.tscn")

const UI_ART_DIR := "res://assets/stage1_3d/ui/"

var _lontar_ui: CanvasLayer
var _right_drawer: PanelContainer
var _right_drawer_title: Label
var _right_drawer_body: VBoxContainer
var _corner_badge: PanelContainer
var _active_drawer_key: String = ""

var _firefly_layer: Control
var _fireflies: Array[Dictionary] = []
var _elapsed: float = 0.0

var _auto_test_mode: bool = false
var _auto_transisi_mode: bool = false
var _auto_frame: int = 0
var _auto_out_dir: String = ""


func _ready() -> void:
	GameManager.enter_main_menu()
	_build_ui()

	var args := OS.get_cmdline_user_args()
	if args.has("--uji-menu-utama"):
		_auto_test_mode = true
		_auto_out_dir = ProjectSettings.globalize_path("res://docs/studi_blender_jalur1/uji_menu_utama")
		DirAccess.make_dir_recursive_absolute(_auto_out_dir)
	elif args.has("--uji-menu-transisi"):
		_auto_transisi_mode = true
		_auto_out_dir = ProjectSettings.globalize_path("res://docs/studi_blender_jalur1/uji_menu_utama")
		DirAccess.make_dir_recursive_absolute(_auto_out_dir)


func _process(delta: float) -> void:
	_elapsed += delta
	if _firefly_layer != null:
		_firefly_layer.queue_redraw()

	if _auto_test_mode:
		_step_auto_menu_test()
	elif _auto_transisi_mode:
		_step_auto_transisi()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if _lontar_ui != null and _lontar_ui.visible:
			_lontar_ui.call("close_lontar")
			get_viewport().set_input_as_handled()
		elif _right_drawer != null and _right_drawer.visible:
			_close_right_drawer()
			get_viewport().set_input_as_handled()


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


func _make_box(bg: Color, border: Color, bw: int = 2, radius: int = 8, pad_h: int = 12, pad_v: int = 8) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	return sb


func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	# 1. Latar Panorama 3D Dukuh Wates
	var bg := TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var bg_tex := _load_ui_tex("latar_menu_utama.png")
	if bg_tex != null:
		bg.texture = bg_tex
	else:
		var fallback := ColorRect.new()
		fallback.set_anchors_preset(Control.PRESET_FULL_RECT)
		fallback.color = Color(0.14, 0.11, 0.08, 1.0)
		add_child(fallback)
	add_child(bg)

	# 2. Kunang-kunang & serbuk cahaya sore lembut pada sisi panorama 3D
	_init_fireflies()
	_firefly_layer = Control.new()
	_firefly_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_firefly_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_firefly_layer.draw.connect(_draw_fireflies)
	add_child(_firefly_layer)

	# 3. Kolom Menu Utama di Sisi Kiri (Panel Kayu Ukir)
	var menu_panel := PanelContainer.new()
	menu_panel.anchor_left = 0.0
	menu_panel.anchor_top = 0.0
	menu_panel.anchor_right = 0.0
	menu_panel.anchor_bottom = 1.0
	menu_panel.offset_left = 36.0
	menu_panel.offset_top = 28.0
	menu_panel.offset_right = 468.0
	menu_panel.offset_bottom = -28.0
	menu_panel.add_theme_stylebox_override("panel", _make_9slice(
		"panel_meja_ukir.png", 34.0, 26.0, 22.0,
		Color(0.16, 0.11, 0.08, 0.94), Color(0.76, 0.60, 0.30)
	))
	add_child(menu_panel)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	menu_panel.add_child(col)

	# Emblem atas
	var era_lbl := Label.new()
	era_lbl.text = "KERAJAAN KAHURIPAN  ·  ABAD XI"
	era_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	era_lbl.add_theme_font_size_override("font_size", 11)
	era_lbl.add_theme_color_override("font_color", Color("#d8b674"))
	col.add_child(era_lbl)

	# Judul Utama
	var title_lbl := Label.new()
	title_lbl.text = "HUSADA GIRAH"
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	LONTAR_STYLE.heading(title_lbl, 36, Color("#f6dfb0"))
	title_lbl.add_theme_color_override("font_outline_color", Color(0.12, 0.07, 0.04, 0.96))
	title_lbl.add_theme_constant_override("outline_size", 5)
	col.add_child(title_lbl)

	var sub_lbl := Label.new()
	sub_lbl.text = "Tabib Wira & Mpu Bahula Menumpas Wabah Teluh"
	sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub_lbl.add_theme_font_size_override("font_size", 13)
	sub_lbl.add_theme_color_override("font_color", Color("#e6d6b5"))
	col.add_child(sub_lbl)

	# Pemisah tali lontar
	col.add_child(_make_tali_divider())

	# Strip Potret Duo Tokoh Utama
	var duo_row := HBoxContainer.new()
	duo_row.add_theme_constant_override("separation", 10)
	duo_row.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(duo_row)
	duo_row.add_child(_make_hero_badge("potret_wira_p1.png", "Tabib Wira", "Peracik Usada", Color("#7cff9e")))
	duo_row.add_child(_make_hero_badge("potret_bahula_p1.png", "Mpu Bahula", "Lini Serang", Color("#75c8ff")))

	# Spacer kecil
	var sp_top := Control.new()
	sp_top.custom_minimum_size = Vector2(0, 6)
	col.add_child(sp_top)

	# Tombol 1 — Mulai Petualangan (Stage 1 3D Utama)
	var btn_play := _make_menu_btn(
		"Mulai Petualangan",
		"Stage 1: Dukuh Wates (3D)",
		Color("#255a34"), Color("#e8c86a"), 54, "berhasil"
	)
	btn_play.pressed.connect(_on_start_adventure)
	col.add_child(btn_play)

	# Tombol 2 — Pilih Stage (1–4)
	var btn_stages := _make_menu_btn(
		"Pilih Stage (1–4)",
		"",
		Color("#243f48"), Color("#8ac4cf"), 42, "utara"
	)
	btn_stages.pressed.connect(func() -> void: _toggle_right_drawer("stages"))
	col.add_child(btn_stages)

	# Tombol 3 — Buku Lontar Usada
	var btn_lontar := _make_menu_btn(
		"Buku Lontar Usada (40 Herbal)",
		"",
		Color("#4a3319"), Color("#d6aa55"), 42, "buku"
	)
	btn_lontar.pressed.connect(_on_open_lontar)
	col.add_child(btn_lontar)

	# Tombol 4 — Panduan Singkat
	var btn_guide := _make_menu_btn(
		"Panduan Kontrol & Alur",
		"",
		Color("#342820"), Color("#a68c64"), 40, "kuali"
	)
	btn_guide.pressed.connect(func() -> void: _toggle_right_drawer("guide"))
	col.add_child(btn_guide)

	# Spacer fleksibel
	var sp_flex := Control.new()
	sp_flex.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(sp_flex)

	# Tombol 5 — Keluar
	var btn_quit := _make_menu_btn(
		"Keluar Permainan",
		"",
		Color("#481d1c"), Color("#ba6c62"), 36, "gagal"
	)
	btn_quit.pressed.connect(func() -> void: get_tree().quit())
	col.add_child(btn_quit)

	var foot_lbl := Label.new()
	foot_lbl.text = "Tampilan Utama 3D Miring  ·  Tekan [Esc] untuk tutup panel"
	foot_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot_lbl.add_theme_font_size_override("font_size", 11)
	foot_lbl.add_theme_color_override("font_color", Color("#b8a484"))
	col.add_child(foot_lbl)

	# 4. Pil Keterangan Panorama 3D di Pojok Kanan Bawah
	_corner_badge = PanelContainer.new()
	_corner_badge.anchor_left = 1.0
	_corner_badge.anchor_top = 1.0
	_corner_badge.anchor_right = 1.0
	_corner_badge.anchor_bottom = 1.0
	_corner_badge.offset_left = -320.0
	_corner_badge.offset_top = -54.0
	_corner_badge.offset_right = -24.0
	_corner_badge.offset_bottom = -20.0
	_corner_badge.add_theme_stylebox_override("panel", _make_box(
		Color(0.11, 0.08, 0.06, 0.78), Color(0.76, 0.60, 0.30, 0.80), 1, 8, 12, 5
	))
	add_child(_corner_badge)

	var badge_lbl := Label.new()
	badge_lbl.text = "Dukuh Wates — Perbatasan Girah (3D)"
	badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge_lbl.add_theme_font_size_override("font_size", 12)
	badge_lbl.add_theme_color_override("font_color", Color("#f2e4c4"))
	_corner_badge.add_child(badge_lbl)

	# 5. Laci Kanan (Tersembunyi secara bawaan; terbuka saat klik Pilih Stage / Panduan)
	_right_drawer = PanelContainer.new()
	_right_drawer.anchor_left = 0.0
	_right_drawer.anchor_top = 0.0
	_right_drawer.anchor_right = 1.0
	_right_drawer.anchor_bottom = 1.0
	_right_drawer.offset_left = 500.0
	_right_drawer.offset_top = 44.0
	_right_drawer.offset_right = -36.0
	_right_drawer.offset_bottom = -44.0
	_right_drawer.visible = false
	_right_drawer.add_theme_stylebox_override("panel", _make_9slice(
		"panel_batu_gelap.png", 26.0, 24.0, 20.0,
		Color(0.14, 0.11, 0.09, 0.95), Color(0.78, 0.62, 0.32)
	))
	add_child(_right_drawer)

	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 12)
	_right_drawer.add_child(rv)

	var rh := HBoxContainer.new()
	rh.add_theme_constant_override("separation", 8)
	rv.add_child(rh)

	_right_drawer_title = Label.new()
	_right_drawer_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	LONTAR_STYLE.heading(_right_drawer_title, 24, Color("#f4ddb0"))
	rh.add_child(_right_drawer_title)

	var close_btn := Button.new()
	close_btn.text = "Tutup [Esc]"
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.add_theme_font_size_override("font_size", 12)
	close_btn.add_theme_color_override("font_color", Color("#f5e8cc"))
	close_btn.add_theme_stylebox_override("normal", _make_box(Color("#47221f"), Color("#bf7b64"), 1, 6, 10, 5))
	close_btn.add_theme_stylebox_override("hover", _make_box(Color("#5c2c28"), Color("#e0987c"), 1, 6, 10, 5))
	close_btn.pressed.connect(_close_right_drawer)
	rh.add_child(close_btn)

	rv.add_child(_make_tali_divider())

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rv.add_child(scroll)

	_right_drawer_body = VBoxContainer.new()
	_right_drawer_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_right_drawer_body.add_theme_constant_override("separation", 10)
	scroll.add_child(_right_drawer_body)

	# 6. Buku Lontar Usada Terpasang Langsung untuk Diakses dari Menu Utama
	_lontar_ui = LontarUIScene.instantiate() as CanvasLayer
	_lontar_ui.set("use_lontar_style", true)
	add_child(_lontar_ui)


func _make_tali_divider() -> Control:
	var tex: Texture2D = _load_ui_tex("hiasan_tali_lontar.png")
	if tex != null:
		var tr := TextureRect.new()
		tr.texture = tex
		tr.custom_minimum_size = Vector2(0, 18)
		tr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return tr
	var sep := HSeparator.new()
	return sep


func _make_hero_badge(tex_name: String, hero_name: String, role_text: String, name_col: Color) -> PanelContainer:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", _make_box(
		Color(0.12, 0.09, 0.07, 0.86), Color(0.60, 0.47, 0.27, 0.85), 1, 8, 8, 6
	))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	card.add_child(row)

	var p_frame := PanelContainer.new()
	p_frame.custom_minimum_size = Vector2(46, 46)
	p_frame.add_theme_stylebox_override("panel", _make_box(Color(0.18, 0.13, 0.09), name_col.darkened(0.25), 2, 6, 2, 2))
	row.add_child(p_frame)

	var p_tex := TextureRect.new()
	p_tex.texture = _load_ui_tex(tex_name)
	p_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	p_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	p_tex.custom_minimum_size = Vector2(40, 40)
	p_frame.add_child(p_tex)

	var txt_col := VBoxContainer.new()
	txt_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	txt_col.alignment = BoxContainer.ALIGNMENT_CENTER
	txt_col.add_theme_constant_override("separation", 1)
	row.add_child(txt_col)

	var nl := Label.new()
	nl.text = hero_name
	nl.add_theme_font_size_override("font_size", 13)
	nl.add_theme_color_override("font_color", name_col)
	txt_col.add_child(nl)

	var rl := Label.new()
	rl.text = role_text
	rl.add_theme_font_size_override("font_size", 11)
	rl.add_theme_color_override("font_color", Color("#d4c5a8"))
	txt_col.add_child(rl)

	return card


func _make_menu_btn(title: String, subtitle: String, bg: Color, border: Color, min_h: int, icon_id: String) -> Button:
	var btn := Button.new()
	btn.text = title if subtitle.is_empty() else "%s  —  %s" % [title, subtitle]
	btn.custom_minimum_size = Vector2(0, min_h)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.focus_mode = Control.FOCUS_NONE
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.add_theme_font_size_override("font_size", 15 if min_h >= 48 else 13)
	btn.add_theme_color_override("font_color", Color("#faf0d7"))
	btn.add_theme_color_override("font_hover_color", Color("#ffffff"))
	btn.add_theme_color_override("font_pressed_color", Color("#f2d488"))
	btn.add_theme_stylebox_override("normal", _make_box(bg, border, 2, 8, 14, 8))
	btn.add_theme_stylebox_override("hover", _make_box(bg.lightened(0.14), border.lightened(0.18), 2, 8, 14, 8))
	btn.add_theme_stylebox_override("pressed", _make_box(bg.darkened(0.16), border, 2, 8, 14, 8))
	if not icon_id.is_empty():
		var tex: Texture2D = LONTAR_STYLE.glyph(icon_id)
		if tex != null:
			LONTAR_STYLE.button_icon(btn, tex, 20 if min_h >= 48 else 17)
	return btn


func _on_start_adventure() -> void:
	GameManager.go_to_stage(1, false)


func _on_open_lontar() -> void:
	_close_right_drawer()
	if _lontar_ui != null:
		_lontar_ui.set("_current_category", "all")
		_lontar_ui.call("open_lontar", 0)


func _toggle_right_drawer(key: String) -> void:
	if _right_drawer.visible and _active_drawer_key == key:
		_close_right_drawer()
		return
	_active_drawer_key = key
	for child in _right_drawer_body.get_children():
		child.queue_free()

	if key == "stages":
		_right_drawer_title.text = "Pilih Stage Perjalanan"
		_populate_stage_selector()
	elif key == "guide":
		_right_drawer_title.text = "Panduan Singkat Bermain"
		_populate_guide()

	_right_drawer.visible = true
	if _corner_badge != null:
		_corner_badge.visible = false


func _close_right_drawer() -> void:
	_active_drawer_key = ""
	if _right_drawer != null:
		_right_drawer.visible = false
	if _corner_badge != null:
		_corner_badge.visible = true


func _populate_stage_selector() -> void:
	var route_map := RouteMapScript.new() as Control
	route_map.custom_minimum_size = Vector2(0, 78)
	route_map.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	route_map.call("set_route_state", 0, true)
	_right_drawer_body.add_child(route_map)

	var intro := Label.new()
	intro.text = "Pilih babak untuk langsung memulai (dibekali Starter Pack herbal sesuai stage):"
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro.add_theme_font_size_override("font_size", 12)
	intro.add_theme_color_override("font_color", Color("#d8c8a8"))
	_right_drawer_body.add_child(intro)

	var stages: Array[Dictionary] = [
		{
			"num": 1,
			"title": "Stage 1 — Dukuh Wates (Perbatasan Girah)",
			"badge": "3D UTAMA",
			"desc": "4 Warga sakit · Hutan Girah (Babi Hutan & Ular) · 15 Herbal · Tampilan 3D Miring Ravenswatch.",
			"bg": Color("#214c30"),
			"border": Color("#8ce39f"),
		},
		{
			"num": 2,
			"title": "Stage 2 — Pulau Sendang & Hutan Bambu",
			"badge": "3D PULAU SENDANG",
			"desc": "Posko Tengah + Kolam Sendang Hulu · 3 Gerbang · 4 Jenis Musuh (Babi, Ular, Penjaga Rimbun, Murid Teluh) · 22 Herbal.",
			"bg": Color("#1d4548"),
			"border": Color("#7de2d8"),
		},
		{
			"num": 3,
			"title": "Stage 3 — Inti Desa Girah & Mulut Gua Gandamayu",
			"badge": "3D GUA GANDAMAYU",
			"desc": "6 Warga Terkutuk + 3 Batu Segel Lipyakara · Ratna Manggali · Roh Penjaga & Mulut Gua Kala menuju Stage 4.",
			"bg": Color("#382147"),
			"border": Color("#c48cf0"),
		},
		{
			"num": 4,
			"title": "Stage 4 — Gua Altar Kuil Durga (Boss)",
			"badge": "3D GUA DURGA",
			"desc": "Boss Fight 3 Fase di dalam Gua Altar Durga 3D melawan Calon Arang · Mpu Bharada · Wijaya Kusuma (Herbal ke-40).",
			"bg": Color("#4a1b28"),
			"border": Color("#f08a98"),
		},
	]

	for st in stages:
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_box(
			(st["bg"] as Color).darkened(0.35), (st["border"] as Color).darkened(0.15), 1, 8, 12, 10
		))
		_right_drawer_body.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		card.add_child(row)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_constant_override("separation", 3)
		row.add_child(info)

		var hrow := HBoxContainer.new()
		hrow.add_theme_constant_override("separation", 8)
		info.add_child(hrow)

		var tl := Label.new()
		tl.text = String(st["title"])
		tl.add_theme_font_size_override("font_size", 14)
		tl.add_theme_color_override("font_color", Color("#faf0d7"))
		hrow.add_child(tl)

		var bdg := Label.new()
		bdg.text = "[%s]" % String(st["badge"])
		bdg.add_theme_font_size_override("font_size", 11)
		bdg.add_theme_color_override("font_color", st["border"] as Color)
		hrow.add_child(bdg)

		var dl := Label.new()
		dl.text = String(st["desc"])
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.add_theme_font_size_override("font_size", 12)
		dl.add_theme_color_override("font_color", Color("#d2c4a8"))
		info.add_child(dl)

		var go_btn := Button.new()
		go_btn.text = "Mainkan"
		go_btn.custom_minimum_size = Vector2(96, 38)
		go_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		go_btn.focus_mode = Control.FOCUS_NONE
		go_btn.add_theme_font_size_override("font_size", 13)
		go_btn.add_theme_color_override("font_color", Color("#fff8e6"))
		go_btn.add_theme_stylebox_override("normal", _make_box(st["bg"] as Color, st["border"] as Color, 2, 6, 10, 6))
		go_btn.add_theme_stylebox_override("hover", _make_box((st["bg"] as Color).lightened(0.16), (st["border"] as Color).lightened(0.16), 2, 6, 10, 6))
		var snum: int = int(st["num"])
		go_btn.pressed.connect(func() -> void: GameManager.go_to_stage(snum, false))
		row.add_child(go_btn)


func _populate_guide() -> void:
	var sections: Array[Dictionary] = [
		{
			"title": "1. Alur Utama (Tabib Wira & Mpu Bahula)",
			"body": "• Tabib Wira memeriksa warga sakit [E] di desa, membaca resep di Buku Lontar [L], lalu meracik ramuan di Kuali Portabel [R].\n• Tekan [Tab] untuk mengutus Mpu Bahula menembus hutan, menebas hewan buas/musuh, dan memetik herbal langka [E]. Begitu Bahula kembali ke desa atau mendekati Wira, bahan otomatis disetor.\n• Sembuhkan seluruh warga sebelum Wabah Meter mencapai 100%, lalu lewati Gerbang Utara!",
		},
		{
			"title": "2. Kode Warna Nama Tokoh (Tanpa Kotak)",
			"body": "• Hijau: Karakter yang sedang dimainkan  ·  Biru: Sekutu pendamping\n• Ungu: Warga sakit (belum diperiksa)  ·  Kuning Emas: Sudah diperiksa (siap diobati)\n• Putih: Warga sehat/sembuh  ·  Merah (+ Bilah HP): Musuh berbahaya",
		},
		{
			"title": "3. Kontrol & Kamera 3D",
			"body": "• Gerak: WASD / Panah  ·  Lari Cepat: Tahan [Shift]\n• Ganti Tokoh: [Tab]  ·  Periksa / Petik / Obati: [E]\n• Kuali Racik: [R]  ·  Buku Lontar (Wabah Dijeda): [L]  ·  Jeda: [Esc]\n• Tempur Bahula: [Spasi] Tebas Keris  ·  [Klik Kanan] Dash Mengelak\n• Kamera 3D: [Scroll] / [F1–F3] Jarak  ·  [F7] Mode WASD  ·  [F4] Proyeksi  ·  [F8] Garis Tinta (atau atur lewat Menu ≡ di kanan atas HUD).",
		},
	]
	for sec in sections:
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_box(
			Color(0.18, 0.14, 0.10, 0.90), Color(0.65, 0.52, 0.30, 0.82), 1, 8, 14, 10
		))
		_right_drawer_body.add_child(card)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 5)
		card.add_child(v)
		var tl := Label.new()
		tl.text = String(sec["title"])
		tl.add_theme_font_size_override("font_size", 14)
		tl.add_theme_color_override("font_color", Color("#f4d794"))
		v.add_child(tl)
		var bl := Label.new()
		bl.text = String(sec["body"])
		bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bl.add_theme_font_size_override("font_size", 12)
		bl.add_theme_color_override("font_color", Color("#e8dec8"))
		v.add_child(bl)


func _init_fireflies() -> void:
	_fireflies.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 104211
	for i in range(18):
		_fireflies.append({
			"nx": rng.randf_range(0.46, 0.96),
			"ny": rng.randf_range(0.12, 0.88),
			"r": rng.randf_range(2.0, 4.2),
			"phase": rng.randf_range(0.0, TAU),
			"spd": rng.randf_range(0.7, 1.5),
			"drift": rng.randf_range(8.0, 22.0),
		})


func _draw_fireflies() -> void:
	if _firefly_layer == null:
		return
	var sz: Vector2 = _firefly_layer.size
	for f in _fireflies:
		var ph: float = float(f["phase"])
		var spd: float = float(f["spd"])
		var dr: float = float(f["drift"])
		var cx: float = float(f["nx"]) * sz.x + sin(_elapsed * spd + ph) * dr
		var cy: float = float(f["ny"]) * sz.y + cos(_elapsed * spd * 0.78 + ph * 1.3) * (dr * 0.65)
		var pulse: float = 0.35 + 0.55 * (0.5 + 0.5 * sin(_elapsed * spd * 2.1 + ph))
		var r: float = float(f["r"])
		_firefly_layer.draw_circle(Vector2(cx, cy), r * 2.6, Color(1.0, 0.84, 0.44, 0.14 * pulse))
		_firefly_layer.draw_circle(Vector2(cx, cy), r, Color(1.0, 0.93, 0.68, 0.68 * pulse))


func _step_auto_menu_test() -> void:
	_auto_frame += 1
	if _auto_frame == 12:
		_save_shot(_auto_out_dir.path_join("01_menu_utama_default.png"))
		_toggle_right_drawer("stages")
	elif _auto_frame == 20:
		_save_shot(_auto_out_dir.path_join("02_menu_pilih_stage.png"))
		_toggle_right_drawer("guide")
	elif _auto_frame == 28:
		_save_shot(_auto_out_dir.path_join("03_menu_panduan_singkat.png"))
		_on_open_lontar()
	elif _auto_frame == 38:
		_save_shot(_auto_out_dir.path_join("04_menu_buku_lontar.png"))
		print("MENU_UTAMA_UJI_LOLOS | plague_paused=%s | stage1=%s" % [
			str(GameManager.is_plague_paused()),
			String(GameManager.STAGE_SCENES.get(1, "")),
		])
		get_tree().quit(0)


func _step_auto_transisi() -> void:
	_auto_frame += 1
	var step_state: String = String(GameManager.get_meta(&"uji_menu_transisi_step", ""))
	if step_state.is_empty() and _auto_frame == 8:
		GameManager.set_meta(&"uji_menu_transisi_step", "entering_stage1")
		_on_start_adventure()
	elif step_state == "returned_menu" and _auto_frame == 8:
		print("MENU_TRANSISI_ROUNDTRIP_LOLOS | plague_paused=%s | stage_ended=%s" % [
			str(GameManager.is_plague_paused()),
			str(GameManager.stage_ended),
		])
		get_tree().quit(0)


func _save_shot(abs_path: String) -> void:
	var img := get_viewport().get_texture().get_image()
	if img != null:
		img.save_png(abs_path)
		print("SAVED_MENU_SHOT: ", abs_path)
