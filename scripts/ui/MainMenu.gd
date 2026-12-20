extends Control
## Menu Hutan Bambu. Semua koordinat mengikuti bidang acuan 16:9.
const BambooMenu = preload("res://scripts/ui/BambooMenu.gd")
const UsadaMist = preload("res://scripts/ui/UsadaMist.gd")
const CreditRoll = preload("res://scripts/ui/CreditRoll.gd")
const CREDIT_DURATION := UsadaMist.DIVE + UsadaMist.REVEAL
const CREDIT_TRANSITION_SPEED := 1.5
const PANEL_KEYS := {2:"guide", 3:"archive", 4:"settings"}
const GOLD := Color("#ffe39b")
const IVORY := Color("#f2e4ca")
const MenuPreferences = preload("res://scripts/ui/MenuPreferences.gd")
const SidePanel = preload("res://scripts/ui/MenuSidePanel.gd")
const DESIGN := Vector2(1280, 720)
const OPTIONS := ["Lanjutkan", "Permainan Baru", "Panduan Bermain", "Lontar Usada", "Pengaturan", "Kredit", "Keluar"]

var _canvas := Control.new()
var _background := BambooMenu.new()
# Keep the packed scene ready, but build the village only once the mist is opaque.
var _first_stage := load(GameManager.STAGE_SCENES[1]) as PackedScene
var _navigation := Control.new()
var _credits: CreditRoll
var _curtain: UsadaMist
var _credit_tween: Tween
var _credit_time := 0.0
var _closing_credits := false
var _departing := false
var _arriving := false
var _font := SystemFont.new()
var _menu: Array[Button] = []
var _diamond := ColorRect.new()
var _line := TextureRect.new()
var _selection: int
var _checkpoint: Dictionary
var _preferences := MenuPreferences.new()
var _side := SidePanel.new()
var _click := AudioStreamPlayer.new()
var _music := AudioStreamPlayer.new()
var _right_drawer := ColorRect.new()
var _right_drawer_body: VBoxContainer
var _back: Button
var _active_drawer_key := ""
var _focus_tween: Tween
var _auto_test_mode := false
var _auto_transisi_mode := false
var _auto_frame := 0
var _auto_out_dir := ""


func _ready() -> void:
	GameManager.enter_main_menu()
	_arriving = GameManager.returning_to_menu
	_checkpoint = GameManager.read_checkpoint()
	_font.font_names = PackedStringArray(["Georgia", "Liberation Serif", "Times New Roman", "serif"])
	_canvas.size = DESIGN
	add_child(_canvas)
	resized.connect(_fit_canvas)
	_fit_canvas()
	_canvas.add_child(_background)
	add_child(_preferences)
	_preferences.initialize(_background)
	var loop := preload("res://assets/audio/stage01/desa_girah.ogg").duplicate() as AudioStreamOggVorbis
	loop.loop = true
	_music.stream = loop
	_music.volume_db = -50 if _arriving else -7
	_music.bus = &"BGM"
	add_child(_music)
	_music.play()
	_click.stream = preload("res://assets/audio/stage01/klik.wav")
	_click.bus = &"SFX"
	_click.volume_db = -6
	add_child(_click)
	_build_menu()
	_canvas.add_child(_side)
	_side.setup(_preferences, _font)
	_side.dismissed.connect(_sync_focus)
	_side.clicked.connect(_click.play)
	_build_drawer()
	if _arriving:
		_navigation.modulate.a = 0.0
		_sync_focus()
	else:
		_menu[_selection].grab_focus()

	var args := OS.get_cmdline_user_args()
	if args.has("--uji-menu-utama"):
		_auto_test_mode = true
		_auto_out_dir = ProjectSettings.globalize_path("res://.godot/uji_menu_bambu")
		DirAccess.make_dir_recursive_absolute(_auto_out_dir)
	elif args.has("--uji-menu-transisi"):
		_auto_transisi_mode = true
		_auto_out_dir = ProjectSettings.globalize_path("res://.godot/uji_menu_bambu")
		DirAccess.make_dir_recursive_absolute(_auto_out_dir)


func _process(_delta: float) -> void:
	if _arriving:
		return
	if _auto_test_mode:
		_step_auto_menu_test()
	elif _auto_transisi_mode:
		_step_auto_transisi()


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


func _fit_canvas() -> void:
	var factor := minf(size.x / DESIGN.x, size.y / DESIGN.y)
	_canvas.scale = Vector2.ONE * factor
	_canvas.position = (size - DESIGN * factor) * 0.5


func _build_menu() -> void:
	_navigation.size = DESIGN
	_navigation.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.add_child(_navigation)
	_diamond.size = Vector2(12, 12)
	_diamond.pivot_offset = Vector2(6, 6)
	_diamond.rotation = PI / 4.0
	_diamond.color = GOLD
	_diamond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_navigation.add_child(_diamond)
	var fade := GradientTexture1D.new()
	fade.gradient = Gradient.new()
	fade.gradient.colors = PackedColorArray([GOLD, Color(GOLD, 0)])
	_line.texture = fade
	_line.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_line.size = Vector2(110, 2)
	_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_navigation.add_child(_line)

	var empty := StyleBoxEmpty.new()
	empty.content_margin_left = 48.0
	for i in OPTIONS.size():
		var btn := Button.new()
		btn.text = OPTIONS[i]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.position = Vector2(64, 250 + 50 * i)
		btn.size = Vector2(330, 50)
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.add_theme_font_override("font", _font)
		btn.add_theme_font_size_override("font_size", 29)
		for state in ["normal", "hover", "pressed", "disabled"]:
			btn.add_theme_stylebox_override(state, empty)
		btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		btn.add_theme_color_override("font_disabled_color", Color("#988f7f"))
		btn.add_theme_color_override("font_pressed_color", Color.WHITE)
		btn.focus_entered.connect(_select.bind(i))
		btn.mouse_entered.connect(_hover.bind(btn))
		btn.pressed.connect(_activate.bind(i))
		_navigation.add_child(btn)
		_menu.append(btn)
	_menu[0].disabled = _checkpoint.is_empty()
	if _menu[0].disabled:
		_selection = 1
		_menu[0].focus_mode = Control.FOCUS_NONE
		_menu[0].mouse_default_cursor_shape = Control.CURSOR_ARROW
		_menu[0].tooltip_text = "Tersedia setelah memulai perjalanan."
	else:
		_menu[0].tooltip_text = "Bab %d — %s" % [_checkpoint.stage, GameManager.STAGE_NAMES[_checkpoint.stage]]
	_menu[_selection].focus_neighbor_top = _menu[-1].get_path()
	_menu[-1].focus_neighbor_bottom = _menu[_selection].get_path()


func _hover(btn: Button) -> void:
	if not btn.disabled and btn.focus_mode != Control.FOCUS_NONE:
		btn.grab_focus()


func _select(index: int) -> void:
	_selection = index
	for i in _menu.size():
		var color := GOLD if i == index else IVORY
		for state in ["font_color", "font_focus_color", "font_hover_color"]:
			_menu[i].add_theme_color_override(state, color)
	var btn := _menu[index]
	var y := btn.position.y + btn.size.y * 0.5
	var width := _font.get_string_size(btn.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 29).x
	_diamond.position = Vector2(77, y - 6)
	_line.position = Vector2(124 + width, y)
	if _focus_tween:
		_focus_tween.kill()
	_line.scale.x = 0.25
	_focus_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_focus_tween.tween_property(_line, "scale:x", 1.0, 0.19)


func _activate(index: int) -> void:
	if _departing or _arriving or _credits != null:
		return
	_select(index)
	_click.play()
	if PANEL_KEYS.has(index):
		var key: String = PANEL_KEYS[index]
		if _side.page == key or (key == "settings" and _side.page == "reset"):
			_side.dismiss()
		else:
			_side.open(key)
		return
	_side.shut()
	match index:
		0:
			var latest := GameManager.read_checkpoint()
			if latest.is_empty():
				_toggle_right_drawer("failed")
			else:
				_start_journey(latest)
		1:
			if _checkpoint.is_empty():
				_start_journey()
			else:
				_toggle_right_drawer("replace")
		5: _open_credits()
		6: _toggle_right_drawer("exit")


func _open_credits() -> void:
	_credits = CreditRoll.new()
	_credits.motion = _background.is_processing()
	_credits.hide()
	_canvas.add_child(_credits)
	_credits.close_requested.connect(_close_credits)
	_sync_focus()
	_curtain = UsadaMist.new()
	add_child(_curtain)
	_curtain.allow_menu_input()
	_credit_tween = create_tween()
	_credit_tween.tween_method(_credits_frame, 0.0, CREDIT_DURATION, CREDIT_DURATION / CREDIT_TRANSITION_SPEED)
	_curtain.cue_suction(_credit_tween, UsadaMist.DIVE / CREDIT_TRANSITION_SPEED)
	_credit_tween.tween_callback(func() -> void:
		_curtain.hide()
		_credits.begin()
	)


func _credits_frame(seconds: float) -> void:
	_credit_time = seconds
	_navigation.modulate.a = 1.0 - smoothstep(0.0, .35, seconds)
	_background.visible = seconds < UsadaMist.DIVE
	_credits.visible = not _background.visible
	_curtain.credits_frame(seconds, _background)


func _close_credits() -> void:
	if _closing_credits or _credits == null:
		return
	_closing_credits = true
	_credits.running = false
	_credit_tween.kill()
	_curtain.show()
	_credit_tween = create_tween()
	_credit_tween.tween_method(_credits_frame, _credit_time, 0.0, _credit_time / CREDIT_TRANSITION_SPEED)
	_curtain.cue_suction(_credit_tween, (_credit_time - UsadaMist.DIVE) / CREDIT_TRANSITION_SPEED)
	_credit_tween.tween_callback(func() -> void:
		_credits.queue_free()
		_credits = null
		_curtain.queue_free()
		_curtain = null
		_closing_credits = false
		_sync_focus()
	)


func reveal_main_menu(mist: UsadaMist) -> void:
	await mist.pull_back(_background, _music, _navigation)
	_arriving = false
	_sync_focus()


func _start_journey(checkpoint: Dictionary = {}) -> void:
	if _departing:
		return
	_departing = true
	_right_drawer.hide()
	_active_drawer_key = ""
	_sync_focus()
	create_tween().tween_property(_navigation, "modulate:a", 0.0, 0.34)
	var transition := UsadaMist.new()
	GameManager.add_child(transition)
	transition.failed.connect(func() -> void:
		_departing = false
		_navigation.modulate.a = 1.0
		_toggle_right_drawer("load_error")
	)
	transition.start(_background, _music, _first_stage, checkpoint)


func _input(event: InputEvent) -> void:
	if _side.page.is_empty():
		return
	if _side.page == "archive" and get_viewport().gui_get_focus_owner() in _side.rows and _side.archive.handle_key(event):
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_focus_next") or event.is_action_pressed("ui_focus_prev"):
		if get_viewport().gui_get_focus_owner() in _menu:
			_side.refocus()
		else:
			_menu[PANEL_KEYS.find_key(_side.page) if _side.page != "reset" else 4].grab_focus()
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if _departing or _arriving:
		return
	if _credits != null:
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
			_close_credits()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		if not _side.page.is_empty():
			_side.back()
		elif _right_drawer.visible:
			_close_right_drawer()
		else:
			_toggle_right_drawer("exit")
	elif event.is_action_pressed("open_lontar") and not _right_drawer.visible:
		_activate(3)
	else:
		return
	get_viewport().set_input_as_handled()


func _sync_focus() -> void:
	var blocked := _departing or _arriving or _credits != null or _right_drawer.visible
	for btn in _menu:
		btn.focus_mode = Control.FOCUS_NONE if blocked or btn.disabled else Control.FOCUS_ALL
		btn.mouse_filter = Control.MOUSE_FILTER_IGNORE if blocked else Control.MOUSE_FILTER_STOP
	if not blocked:
		_menu[_selection].grab_focus()


func _build_drawer() -> void:
	_right_drawer.color = Color(0, 0, 0, 0.35)
	_right_drawer.size = DESIGN
	_right_drawer.hide()
	_canvas.add_child(_right_drawer)
	var center := CenterContainer.new()
	center.position = Vector2(462, 0)
	center.size = Vector2(792, 720)
	_right_drawer.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = 684
	panel.add_theme_stylebox_override("panel", _make_box(Color("#111a19f8"), Color("#ae925e"), 1, 6, 34, 28))
	center.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 22)
	panel.add_child(stack)
	_right_drawer_body = VBoxContainer.new()
	_right_drawer_body.add_theme_constant_override("separation", 14)
	stack.add_child(_right_drawer_body)
	_back = _action("Kembali", _close_right_drawer, stack)


func _action(caption: String, callback: Callable, parent: Control = null) -> Button:
	var btn := Button.new()
	btn.text = caption
	btn.custom_minimum_size.y = 43
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_font_override("font", _font)
	btn.add_theme_font_size_override("font_size", 20)
	btn.add_theme_color_override("font_color", IVORY)
	btn.add_theme_color_override("font_focus_color", GOLD)
	btn.add_theme_stylebox_override("normal", _make_box(Color("#23302c"), Color("#574e39"), 1, 3))
	var lit := _make_box(Color("#374039"), Color("#c5ab70"), 1, 3)
	btn.add_theme_stylebox_override("hover", lit)
	btn.add_theme_stylebox_override("focus", lit)
	btn.mouse_entered.connect(_hover.bind(btn))
	btn.pressed.connect(callback)
	(parent if parent else _right_drawer_body).add_child(btn)
	return btn


func _label(caption: String, heading := false) -> Label:
	var label := Label.new()
	label.text = caption
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 30 if heading else 17)
	label.add_theme_color_override("font_color", GOLD if heading else IVORY)
	if heading:
		label.add_theme_font_override("font", _font)
	_right_drawer_body.add_child(label)
	return label


func _toggle_right_drawer(key: String) -> void:
	_active_drawer_key = key
	for child in _right_drawer_body.get_children():
		_right_drawer_body.remove_child(child)
		child.queue_free()
	_right_drawer.show()
	_sync_focus()
	match key:
		"replace":
			_label("Mulai permainan baru?", true)
			_label("Perjalanan akan dimulai dari Dukuh Wates dan menggantikan progres tersimpan Bab %d." % _checkpoint.stage)
			_action("Mulai", _start_journey)
		"load_error":
			_label("Permainan gagal dimuat", true)
			_label("Kembali ke menu lalu coba lagi. Simpanan sebelumnya tetap aman.")
		"failed":
			_label("Simpanan tidak dapat dibuka", true)
			_label("Pilih Permainan Baru untuk memulai perjalanan dari Dukuh Wates.")
		"exit":
			_label("Keluar dari permainan?", true)
			_action("Keluar", _quit_game)
	_back.grab_focus()


func _quit_game() -> void:
	# Allow the mixer to finish its last audio buffer before shutting down.
	_music.stop()
	_click.stop()
	await get_tree().create_timer(0.15).timeout
	get_tree().quit()


func _close_right_drawer() -> void:
	_right_drawer.hide()
	_active_drawer_key = ""
	_sync_focus()


func _step_auto_menu_test() -> void:
	_auto_frame += 1
	if _auto_frame == 12:
		_save_shot(_auto_out_dir.path_join("01_menu_utama_default.png"))
	elif _auto_frame == 172:
		_save_shot(_auto_out_dir.path_join("01b_menu_idle.png"))
		_menu[4].pressed.emit()
	elif _auto_frame == 188:
		_save_shot(_auto_out_dir.path_join("02b_pengaturan.png"))
		_menu[2].pressed.emit()
	elif _auto_frame == 202:
		_save_shot(_auto_out_dir.path_join("03_menu_panduan_singkat.png"))
		_menu[3].pressed.emit()
	elif _auto_frame == 206:
		if _side._animation.is_running():
			_auto_frame -= 1
			return
		_save_shot(_auto_out_dir.path_join("04_menu_buku_lontar.png"))
		_side.dismiss()
		_menu[5].pressed.emit()
	elif _auto_frame == 214:
		if not _credits.running:
			_auto_frame -= 1
			return
		_save_shot(_auto_out_dir.path_join("05_kredit.png"))
		_close_credits()
	elif _auto_frame == 218:
		if _credits != null:
			_auto_frame -= 1
			return
		_menu[6].pressed.emit()
	elif _auto_frame == 222:
		_save_shot(_auto_out_dir.path_join("06_keluar.png"))
		_close_right_drawer()
		print("MENU_UTAMA_UJI_LOLOS | plague_paused=%s | stage1=%s" % [
			str(GameManager.is_plague_paused()),
			String(GameManager.STAGE_SCENES.get(1, "")),
		])
		_quit_game()


func _step_auto_transisi() -> void:
	_auto_frame += 1
	var step_state: String = String(GameManager.get_meta(&"uji_menu_transisi_step", ""))
	if step_state.is_empty() and _auto_frame == 8:
		GameManager.set_meta(&"uji_menu_transisi_step", "entering_stage1")
		_start_journey()
	elif step_state == "returned_menu" and _auto_frame == 8:
		print("MENU_TRANSISI_ROUNDTRIP_LOLOS | plague_paused=%s | stage_ended=%s" % [
			str(GameManager.is_plague_paused()),
			str(GameManager.stage_ended),
		])
		_quit_game()


func _save_shot(abs_path: String) -> void:
	var img := get_viewport().get_texture().get_image()
	if img != null:
		img.save_png(abs_path)
		print("SAVED_MENU_SHOT: ", abs_path)
