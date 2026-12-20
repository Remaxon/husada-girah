extends CanvasLayer
## Overlay visual untuk Interactive Tutorial System Stage 1.
## Layer 50 (di atas GameHUD 10, Kuali 20, Lontar 30, Dialog 40; di bawah UsadaMist 120).

signal action_pressed()
signal skip_confirmed()
signal skip_cancelled()
signal skip_requested()

const PointerScript = preload("res://scripts/tutorial/TutorialPointer.gd")
const SpotlightShader = preload("res://assets/shaders/tutorial_spotlight.gdshader")
const ClickSfx = preload("res://assets/audio/stage01/klik.wav")

const INK := Color("#0b1d19")
const INK_TRANSLUCENT := Color(0.043, 0.114, 0.098, 0.94)
const GOLD := Color("#edcb88")
const PAPER := Color("#f5ecda")
const MUTED := Color("#c6cfc0")
const KEY_BG := Color("#19231c")
const KEY_BORDER := Color(0.929, 0.796, 0.533, 0.75)
const BTN_PRIMARY_BG := Color("#28513d")
const BTN_SECONDARY_BG := Color("#18271f")
const SAFE_MARGIN: float = 16.0

var _serif := SystemFont.new()
var _sans := SystemFont.new()
var _sfx := AudioStreamPlayer.new()

var _spotlight: ColorRect
var _spotlight_mat: ShaderMaterial
var _pointer: Control

var _coach_panel: PanelContainer
var _coach_ornament: Control
var _coach_title: Label
var _coach_body_flow: HFlowContainer
var _coach_action_btn: Button
var _coach_action_text: String = ""

var _pause_badge: PanelContainer
var _pause_label: Label
var _skip_btn: Button

var _confirm_root: Control
var _confirm_panel: PanelContainer
var _confirm_cancel_btn: Button
var _confirm_skip_btn: Button

var _complete_toast: PanelContainer
var _complete_title: Label
var _complete_body: Label
var _toast_timer: float = 0.0

var _bahula_panel: PanelContainer
var _bahula_title: Label
var _bahula_body_flow: HFlowContainer
var _bahula_timer: float = 0.0
var _bahula_fade: Tween

var _coach_shown: bool = false
var _coach_fade: Tween
var _spotlight_enabled: bool = false
var _spotlight_active_rect: Rect2 = Rect2()
var _dim_alpha: float = 0.50
var _pulse_phase: float = 0.0
var _has_target_rect: bool = false
var _last_target_rect: Rect2 = Rect2()
var _last_avoid_rects: Array = []
var _last_prefer_side: String = "auto"
var _skip_in_modal: bool = false


func _ready() -> void:
	layer = 50
	_serif.font_names = PackedStringArray(["Georgia", "Liberation Serif", "serif"])
	_sans.font_names = PackedStringArray(["Segoe UI Semibold", "Segoe UI", "Liberation Sans", "sans-serif"])

	_sfx.stream = ClickSfx
	_sfx.bus = &"SFX"
	_sfx.volume_db = -9.0
	add_child(_sfx)

	_build_spotlight()
	_build_pointer()
	_build_coach_panel()
	_build_hud_chrome()
	_build_complete_toast()
	_build_bahula_hint()
	_build_confirm_modal()

	get_viewport().size_changed.connect(_on_viewport_resized)
	hide_all()


func _make_panel_style(bg: Color, edge: Color, border_w: int = 1, radius: int = 6, pad_h: float = 14.0, pad_v: float = 10.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = edge
	s.set_border_width_all(border_w)
	s.set_corner_radius_all(radius)
	s.content_margin_left = pad_h
	s.content_margin_right = pad_h
	s.content_margin_top = pad_v
	s.content_margin_bottom = pad_v
	return s


func _make_btn_style(b: Button, bg: Color, edge: Color, txt_color: Color) -> void:
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", _sans)
	b.add_theme_color_override("font_color", txt_color)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_pressed_color", GOLD)
	b.add_theme_stylebox_override("normal", _make_panel_style(bg, edge, 1, 4, 14.0, 6.0))
	b.add_theme_stylebox_override("hover", _make_panel_style(bg.lightened(0.14), GOLD, 1, 4, 14.0, 6.0))
	b.add_theme_stylebox_override("pressed", _make_panel_style(bg.darkened(0.18), GOLD, 1, 4, 14.0, 6.0))
	b.add_theme_stylebox_override("focus", _make_panel_style(bg, GOLD, 1, 4, 14.0, 6.0))


func _build_spotlight() -> void:
	_spotlight = ColorRect.new()
	_spotlight.name = "SpotlightOverlay"
	_spotlight.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_spotlight.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_spotlight_mat = ShaderMaterial.new()
	_spotlight_mat.shader = SpotlightShader
	_spotlight_mat.set_shader_parameter("dim_alpha", _dim_alpha)
	_spotlight_mat.set_shader_parameter("use_hole", 0.0)
	_spotlight_mat.set_shader_parameter("border_color", Color(GOLD.r, GOLD.g, GOLD.b, 0.94))
	_spotlight_mat.set_shader_parameter("border_width", 2.0)
	_spotlight_mat.set_shader_parameter("glow_width", 10.0)
	_spotlight.material = _spotlight_mat
	_spotlight.visible = false
	add_child(_spotlight)


func _build_coach_panel() -> void:
	_coach_panel = PanelContainer.new()
	_coach_panel.name = "CoachMarkPanel"
	_coach_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_coach_panel.add_theme_stylebox_override("panel", _make_panel_style(INK_TRANSLUCENT, Color(GOLD, 0.85), 1, 6, 16.0, 11.0))
	_coach_panel.visible = false
	_coach_panel.modulate.a = 0.0
	add_child(_coach_panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coach_panel.add_child(v)

	_coach_title = Label.new()
	_coach_title.add_theme_font_override("font", _serif)
	_coach_title.add_theme_font_size_override("font_size", 18)
	_coach_title.add_theme_color_override("font_color", GOLD)
	_coach_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(_coach_title)

	var sep := ColorRect.new()
	sep.custom_minimum_size = Vector2(0, 1)
	sep.color = Color(GOLD, 0.36)
	sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(sep)

	_coach_body_flow = HFlowContainer.new()
	_coach_body_flow.add_theme_constant_override("h_separation", 4)
	_coach_body_flow.add_theme_constant_override("v_separation", 3)
	_coach_body_flow.custom_minimum_size = Vector2(260, 0)
	_coach_body_flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(_coach_body_flow)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_END
	btn_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(btn_row)

	_coach_action_btn = Button.new()
	_coach_action_btn.name = "CoachActionButton"
	_coach_action_btn.add_theme_font_size_override("font_size", 13)
	_make_btn_style(_coach_action_btn, BTN_PRIMARY_BG, Color(GOLD, 0.85), PAPER)
	_coach_action_btn.pressed.connect(func() -> void:
		_play_click()
		action_pressed.emit()
	)
	_coach_action_btn.visible = false
	btn_row.add_child(_coach_action_btn)

	_coach_ornament = Control.new()
	_coach_ornament.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_coach_ornament.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coach_ornament.draw.connect(_draw_corner_ornaments.bind(_coach_ornament))
	_coach_panel.add_child(_coach_ornament)


func _draw_corner_ornaments(c: Control) -> void:
	var s := c.size
	if s.x < 30.0 or s.y < 30.0:
		return
	var arm := 9.0
	var inset := 4.0
	var col := Color(GOLD, 0.65)
	c.draw_polyline(PackedVector2Array([Vector2(inset, inset + arm), Vector2(inset, inset), Vector2(inset + arm, inset)]), col, 1.0, true)
	c.draw_polyline(PackedVector2Array([Vector2(s.x - inset - arm, inset), Vector2(s.x - inset, inset), Vector2(s.x - inset, inset + arm)]), col, 1.0, true)
	c.draw_polyline(PackedVector2Array([Vector2(inset, s.y - inset - arm), Vector2(inset, s.y - inset), Vector2(inset + arm, s.y - inset)]), col, 1.0, true)
	c.draw_polyline(PackedVector2Array([Vector2(s.x - inset - arm, s.y - inset), Vector2(s.x - inset, s.y - inset), Vector2(s.x - inset, s.y - inset - arm)]), col, 1.0, true)


func _build_pointer() -> void:
	_pointer = PointerScript.new()
	_pointer.name = "TutorialPointer"
	add_child(_pointer)


func _build_hud_chrome() -> void:
	_pause_badge = PanelContainer.new()
	_pause_badge.name = "TutorialPauseBadge"
	_pause_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pause_badge.add_theme_stylebox_override("panel", _make_panel_style(Color(INK.r, INK.g, INK.b, 0.90), Color(GOLD, 0.65), 1, 10, 10.0, 3.0))
	_pause_badge.visible = false
	add_child(_pause_badge)

	_pause_label = Label.new()
	_pause_label.text = "Tutorial · Dijeda"
	_pause_label.add_theme_font_override("font", _sans)
	_pause_label.add_theme_font_size_override("font_size", 11)
	_pause_label.add_theme_color_override("font_color", GOLD)
	_pause_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pause_badge.add_child(_pause_label)

	_skip_btn = Button.new()
	_skip_btn.name = "SkipTutorialButton"
	_skip_btn.text = "Lewati Tutorial »"
	_skip_btn.add_theme_font_size_override("font_size", 12)
	_make_btn_style(_skip_btn, Color(INK.r, INK.g, INK.b, 0.88), Color(GOLD, 0.58), GOLD)
	_skip_btn.pressed.connect(func() -> void:
		_play_click()
		skip_requested.emit()
	)
	_skip_btn.visible = false
	add_child(_skip_btn)


func _build_complete_toast() -> void:
	_complete_toast = PanelContainer.new()
	_complete_toast.name = "TutorialCompleteToast"
	_complete_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_complete_toast.add_theme_stylebox_override("panel", _make_panel_style(INK_TRANSLUCENT, GOLD, 1, 6, 20.0, 12.0))
	_complete_toast.visible = false
	add_child(_complete_toast)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_complete_toast.add_child(v)

	_complete_title = Label.new()
	_complete_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_complete_title.add_theme_font_override("font", _serif)
	_complete_title.add_theme_font_size_override("font_size", 20)
	_complete_title.add_theme_color_override("font_color", GOLD)
	_complete_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(_complete_title)

	var rule := ColorRect.new()
	rule.custom_minimum_size = Vector2(120, 1)
	rule.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	rule.color = Color(GOLD, 0.45)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(rule)

	_complete_body = Label.new()
	_complete_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_complete_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_complete_body.custom_minimum_size = Vector2(360, 0)
	_complete_body.add_theme_font_override("font", _sans)
	_complete_body.add_theme_font_size_override("font_size", 14)
	_complete_body.add_theme_color_override("font_color", PAPER)
	_complete_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(_complete_body)


func _build_bahula_hint() -> void:
	_bahula_panel = PanelContainer.new()
	_bahula_panel.name = "BahulaContextualHint"
	_bahula_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bahula_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(INK.r, INK.g, INK.b, 0.90), Color(GOLD, 0.72), 1, 6, 13.0, 8.0))
	_bahula_panel.visible = false
	_bahula_panel.modulate.a = 0.0
	add_child(_bahula_panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bahula_panel.add_child(v)

	_bahula_title = Label.new()
	_bahula_title.add_theme_font_override("font", _serif)
	_bahula_title.add_theme_font_size_override("font_size", 15)
	_bahula_title.add_theme_color_override("font_color", GOLD)
	_bahula_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(_bahula_title)

	_bahula_body_flow = HFlowContainer.new()
	_bahula_body_flow.add_theme_constant_override("h_separation", 4)
	_bahula_body_flow.add_theme_constant_override("v_separation", 3)
	_bahula_body_flow.custom_minimum_size = Vector2(240, 0)
	_bahula_body_flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(_bahula_body_flow)


func _build_confirm_modal() -> void:
	_confirm_root = Control.new()
	_confirm_root.name = "SkipConfirmOverlay"
	_confirm_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_confirm_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_confirm_root.visible = false
	add_child(_confirm_root)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.05, 0.04, 0.62)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_confirm_root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_confirm_root.add_child(center)

	_confirm_panel = PanelContainer.new()
	_confirm_panel.name = "SkipConfirmPanel"
	_confirm_panel.custom_minimum_size = Vector2(400, 0)
	_confirm_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_confirm_panel.add_theme_stylebox_override("panel", _make_panel_style(INK_TRANSLUCENT, GOLD, 1, 8, 24.0, 20.0))
	center.add_child(_confirm_panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	_confirm_panel.add_child(v)

	var title := Label.new()
	title.text = "Lewati Tutorial?"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", _serif)
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", GOLD)
	v.add_child(title)

	var sep := ColorRect.new()
	sep.custom_minimum_size = Vector2(0, 1)
	sep.color = Color(GOLD, 0.38)
	v.add_child(sep)

	var body := Label.new()
	body.text = "Seluruh panduan interaktif akan diakhiri. Panduan Bermain tetap dapat diakses melalui menu permainan."
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.custom_minimum_size = Vector2(348, 0)
	body.add_theme_font_override("font", _sans)
	body.add_theme_font_size_override("font_size", 14)
	body.add_theme_color_override("font_color", PAPER)
	v.add_child(body)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	v.add_child(row)

	_confirm_cancel_btn = Button.new()
	_confirm_cancel_btn.name = "SkipCancelButton"
	_confirm_cancel_btn.text = "Kembali"
	_confirm_cancel_btn.custom_minimum_size = Vector2(128, 36)
	_confirm_cancel_btn.add_theme_font_size_override("font_size", 14)
	_make_btn_style(_confirm_cancel_btn, BTN_SECONDARY_BG, Color(GOLD, 0.7), PAPER)
	_confirm_cancel_btn.pressed.connect(func() -> void:
		_play_click()
		set_confirm_visible(false)
		skip_cancelled.emit()
	)
	row.add_child(_confirm_cancel_btn)

	_confirm_skip_btn = Button.new()
	_confirm_skip_btn.name = "SkipConfirmButton"
	_confirm_skip_btn.text = "Lewati"
	_confirm_skip_btn.custom_minimum_size = Vector2(128, 36)
	_confirm_skip_btn.add_theme_font_size_override("font_size", 14)
	_make_btn_style(_confirm_skip_btn, BTN_PRIMARY_BG, GOLD, PAPER)
	_confirm_skip_btn.pressed.connect(func() -> void:
		_play_click()
		set_confirm_visible(false)
		skip_confirmed.emit()
	)
	row.add_child(_confirm_skip_btn)


func _populate_keycap_flow(flow: HFlowContainer, raw_text: String, font_size: int = 14) -> void:
	for child in flow.get_children():
		flow.remove_child(child)
		child.queue_free()

	var i := 0
	var n := raw_text.length()
	while i < n:
		var open_idx := raw_text.find("[", i)
		var seg_end := open_idx if open_idx >= 0 else n
		if seg_end > i:
			var plain := raw_text.substr(i, seg_end - i)
			for word in plain.split(" ", false):
				var lbl := Label.new()
				lbl.text = word
				lbl.add_theme_font_override("font", _sans)
				lbl.add_theme_font_size_override("font_size", font_size)
				lbl.add_theme_color_override("font_color", PAPER)
				lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
				flow.add_child(lbl)
		if open_idx < 0:
			break
		var close_idx := raw_text.find("]", open_idx + 1)
		if close_idx < 0:
			break
		var token := raw_text.substr(open_idx + 1, close_idx - open_idx - 1)
		flow.add_child(_make_keycap(token, font_size - 2))
		i = close_idx + 1


func _make_keycap(text: String, font_size: int) -> PanelContainer:
	var cap := PanelContainer.new()
	cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var sb := StyleBoxFlat.new()
	sb.bg_color = KEY_BG
	sb.border_color = KEY_BORDER
	sb.set_border_width_all(1)
	sb.border_width_bottom = 2
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 5.0
	sb.content_margin_right = 5.0
	sb.content_margin_top = 0.0
	sb.content_margin_bottom = 1.0
	cap.add_theme_stylebox_override("panel", sb)

	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", _sans)
	l.add_theme_font_size_override("font_size", maxi(11, font_size))
	l.add_theme_color_override("font_color", GOLD)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cap.add_child(l)
	return cap


func _play_click() -> void:
	if _sfx.stream != null and is_inside_tree():
		_sfx.play()


func _on_viewport_resized() -> void:
	var vp := get_viewport().get_visible_rect().size
	_spotlight_mat.set_shader_parameter("viewport_size", vp)
	_layout_chrome()
	if _coach_shown:
		_position_coach_panel(_last_target_rect, _last_avoid_rects, _last_prefer_side)
	if _complete_toast.visible:
		_position_toast()
	if _bahula_panel.visible:
		_position_bahula_hint()


func _process(delta: float) -> void:
	if _spotlight.visible:
		_pulse_phase = fmod(_pulse_phase + delta * 3.0, TAU)
		_spotlight_mat.set_shader_parameter("pulse", 0.5 + 0.5 * sin(_pulse_phase))
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.45:
			_complete_toast.modulate.a = clampf(_toast_timer / 0.45, 0.0, 1.0)
		if _toast_timer <= 0.0:
			_complete_toast.visible = false
	if _bahula_timer > 0.0:
		_bahula_timer -= delta
		if _bahula_timer <= 0.0:
			hide_bahula_hint()


func _input(event: InputEvent) -> void:
	if _confirm_root.visible:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				var pt := (event as InputEventMouseButton).position
				if _confirm_cancel_btn.get_global_rect().has_point(pt):
					_play_click()
					set_confirm_visible(false)
					skip_cancelled.emit()
				elif _confirm_skip_btn.get_global_rect().has_point(pt):
					_play_click()
					set_confirm_visible(false)
					skip_confirmed.emit()
			get_viewport().set_input_as_handled()
			return
		if event is InputEventKey and event.pressed and not event.echo:
			var code: int = event.keycode if event.keycode else event.physical_keycode
			if code == KEY_ESCAPE:
				_play_click()
				set_confirm_visible(false)
				skip_cancelled.emit()
				get_viewport().set_input_as_handled()
			elif code == KEY_ENTER or code == KEY_KP_ENTER:
				_play_click()
				set_confirm_visible(false)
				skip_confirmed.emit()
				get_viewport().set_input_as_handled()
		return

	# Tangani klik mouse langsung pada tombol tutorial di _input agar tidak ditelan oleh
	# WatesDialogue._input() saat panel diagnosis (mode == "patient") sedang terbuka.
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var pt := (event as InputEventMouseButton).position
		if _skip_btn.is_visible_in_tree() and _skip_btn.get_global_rect().has_point(pt):
			_play_click()
			skip_requested.emit()
			get_viewport().set_input_as_handled()
			return
		if _coach_shown and _coach_panel.is_visible_in_tree():
			if not _coach_action_text.is_empty() and _coach_action_btn.is_visible_in_tree() and _coach_action_btn.get_global_rect().has_point(pt):
				_play_click()
				action_pressed.emit()
				get_viewport().set_input_as_handled()
				return
			if _coach_panel.get_global_rect().has_point(pt):
				get_viewport().set_input_as_handled()
				return

	if _coach_shown and not _coach_action_text.is_empty() and _coach_action_btn.visible:
		if event is InputEventKey and event.pressed and not event.echo:
			var code: int = event.keycode if event.keycode else event.physical_keycode
			if code == KEY_ENTER or code == KEY_KP_ENTER:
				_play_click()
				action_pressed.emit()
				get_viewport().set_input_as_handled()


func set_chrome_visible(show_badge: bool, show_skip: bool, in_modal: bool = false, plague_panel_rect: Rect2 = Rect2()) -> void:
	_pause_badge.visible = show_badge
	_skip_btn.visible = show_skip
	_skip_in_modal = in_modal
	if show_badge:
		_pause_badge.reset_size()
		var vp := get_viewport().get_visible_rect().size
		var sz := _pause_badge.get_combined_minimum_size()
		_pause_badge.size = sz
		var px: float = (vp.x - sz.x) * 0.5
		var py: float = 61.0
		if plague_panel_rect.size.x > 0.0:
			px = plague_panel_rect.position.x + (plague_panel_rect.size.x - sz.x) * 0.5
			py = plague_panel_rect.end.y + 5.0
		_pause_badge.position = Vector2(clampf(px, SAFE_MARGIN, vp.x - sz.x - SAFE_MARGIN), clampf(py, 4.0, vp.y - sz.y - SAFE_MARGIN))
	_layout_chrome()


func _layout_chrome() -> void:
	if not _skip_btn.visible:
		return
	var vp := get_viewport().get_visible_rect().size
	_skip_btn.reset_size()
	var sz := _skip_btn.get_combined_minimum_size()
	_skip_btn.size = sz
	if _skip_in_modal:
		_skip_btn.position = Vector2(clampf(vp.x * 0.5 - sz.x * 0.5, SAFE_MARGIN, vp.x - sz.x - SAFE_MARGIN), 4.0)
	else:
		_skip_btn.position = Vector2(SAFE_MARGIN, vp.y - sz.y - 14.0)


func show_coach(title_text: String, body_text: String, action_label: String = "", target_rect: Rect2 = Rect2(), avoid_rects: Array = [], prefer_side: String = "auto") -> void:
	var content_changed: bool = (_coach_title.text != title_text or _coach_action_text != action_label or String(_coach_body_flow.get_meta("raw_text", "")) != body_text)
	if content_changed:
		_coach_title.text = title_text
		_coach_body_flow.set_meta("raw_text", body_text)
		_populate_keycap_flow(_coach_body_flow, body_text, 14)
		_coach_action_text = action_label
		_coach_action_btn.text = action_label
		_coach_action_btn.visible = not action_label.is_empty()
	_last_target_rect = target_rect
	_last_avoid_rects = avoid_rects
	_last_prefer_side = prefer_side
	_has_target_rect = target_rect.size.x > 0.0 and target_rect.size.y > 0.0
	_position_coach_panel(target_rect, avoid_rects, prefer_side)
	if not _coach_shown:
		_coach_shown = true
		_coach_panel.visible = true
		if _coach_fade != null and _coach_fade.is_valid():
			_coach_fade.kill()
		_coach_fade = create_tween()
		_coach_fade.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_coach_fade.tween_property(_coach_panel, "modulate:a", 1.0, 0.22)
	_coach_ornament.queue_redraw()


func hide_coach() -> void:
	if not _coach_shown:
		_coach_panel.visible = false
		return
	_coach_shown = false
	_coach_action_text = ""
	if _coach_fade != null and _coach_fade.is_valid():
		_coach_fade.kill()
	_coach_fade = create_tween()
	_coach_fade.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_coach_fade.tween_property(_coach_panel, "modulate:a", 0.0, 0.18)
	_coach_fade.tween_callback(func() -> void:
		if not _coach_shown:
			_coach_panel.visible = false
	)


func _position_coach_panel(target_rect: Rect2, avoid_rects: Array, prefer_side: String) -> void:
	var vp := get_viewport().get_visible_rect().size
	var target_w: float = clampf(350.0, 260.0, vp.x - SAFE_MARGIN * 2.0)
	_coach_body_flow.custom_minimum_size = Vector2(target_w - 34.0, 0.0)
	_coach_panel.custom_minimum_size = Vector2(target_w, 0.0)
	_coach_panel.size = Vector2(target_w, 80.0)
	_coach_panel.reset_size()
	var sz := _coach_panel.get_combined_minimum_size()
	sz.x = maxf(sz.x, target_w)
	_coach_panel.size = sz

	var candidates: Array[Vector2] = []
	var has_ptr: bool = _pointer != null and _pointer.visible
	var gap := 64.0 if has_ptr else 22.0
	if _has_target_rect:
		var cx := target_rect.position.x + (target_rect.size.x - sz.x) * 0.5
		var cy := target_rect.position.y + (target_rect.size.y - sz.y) * 0.5
		var c_bottom := Vector2(cx, target_rect.end.y + gap)
		var c_top := Vector2(cx, target_rect.position.y - sz.y - gap)
		var c_left := Vector2(target_rect.position.x - sz.x - gap, cy)
		var c_right := Vector2(target_rect.end.x + gap, cy)
		match prefer_side:
			"left":
				candidates = [c_left, c_bottom, c_top, c_right]
			"right":
				candidates = [c_right, c_bottom, c_top, c_left]
			"top":
				candidates = [c_top, c_bottom, c_left, c_right]
			"bottom":
				candidates = [c_bottom, c_top, c_left, c_right]
			_:
				candidates = [c_bottom, c_top, c_left, c_right]
	# Cadangan sudut aman viewport
	candidates.append(Vector2(SAFE_MARGIN, 88.0))
	candidates.append(Vector2(vp.x - sz.x - SAFE_MARGIN, vp.y - sz.y - 76.0))
	candidates.append(Vector2(SAFE_MARGIN, vp.y - sz.y - 76.0))
	candidates.append(Vector2((vp.x - sz.x) * 0.5, vp.y - sz.y - 84.0))

	var best_pos := Vector2(SAFE_MARGIN, 88.0)
	var best_penalty := 1e12
	var idx := 0
	for raw_p in candidates:
		var p := Vector2(
			clampf(raw_p.x, SAFE_MARGIN, vp.x - sz.x - SAFE_MARGIN),
			clampf(raw_p.y, SAFE_MARGIN, vp.y - sz.y - SAFE_MARGIN)
		)
		var r := Rect2(p, sz)
		var penalty := float(idx) * 200.0
		if _has_target_rect:
			var inter := r.intersection(target_rect.grow(10.0))
			penalty += inter.get_area() * 100.0
		for av in avoid_rects:
			if av is Rect2 and av.size.x > 0.0 and av.size.y > 0.0:
				var inter_a := r.intersection((av as Rect2).grow(4.0))
				penalty += inter_a.get_area() * 5.0
		if penalty < best_penalty:
			best_penalty = penalty
			best_pos = p
		idx += 1
	_coach_panel.position = best_pos
	_coach_ornament.queue_redraw()


func show_spotlight(rect: Rect2, pad: float = 8.0, radius: float = 10.0, dim: float = 0.50) -> void:
	var vp := get_viewport().get_visible_rect().size
	_spotlight_enabled = true
	_dim_alpha = dim
	_spotlight_mat.set_shader_parameter("viewport_size", vp)
	_spotlight_mat.set_shader_parameter("dim_alpha", dim)
	_spotlight_mat.set_shader_parameter("hole_radius", radius)
	if rect.size.x > 0.0 and rect.size.y > 0.0:
		var g := rect.grow(pad)
		_spotlight_active_rect = g
		_spotlight_mat.set_shader_parameter("use_hole", 1.0)
		_spotlight_mat.set_shader_parameter("hole_rect", Vector4(g.position.x, g.position.y, g.size.x, g.size.y))
	else:
		_spotlight_active_rect = Rect2()
		_spotlight_mat.set_shader_parameter("use_hole", 0.0)
	_spotlight.visible = true


func hide_spotlight() -> void:
	_spotlight_enabled = false
	_spotlight_active_rect = Rect2()
	_spotlight.visible = false


func show_pointer(tip_pos: Vector2, direction: Vector2, gap_px: float = 8.0) -> void:
	var vp := get_viewport().get_visible_rect().size
	var sc := clampf(vp.y / 720.0, 0.9, 1.3)
	_pointer.set_target(tip_pos, direction, gap_px, sc)
	_pointer.set_active(true)


func hide_pointer() -> void:
	_pointer.set_active(false)


func set_confirm_visible(shown: bool) -> void:
	_confirm_root.visible = shown
	if shown:
		hide_complete_toast()
		_play_click()


func is_confirm_visible() -> bool:
	return _confirm_root.visible


func show_complete_toast(title_text: String, body_text: String, duration: float = 3.6) -> void:
	_complete_title.text = title_text
	_complete_body.text = body_text
	_complete_toast.modulate.a = 1.0
	_complete_toast.visible = true
	_toast_timer = duration
	_position_toast()


func hide_complete_toast() -> void:
	_complete_toast.visible = false
	_toast_timer = 0.0


func _position_toast() -> void:
	var vp := get_viewport().get_visible_rect().size
	_complete_toast.reset_size()
	var sz := _complete_toast.get_combined_minimum_size()
	_complete_toast.size = sz
	_complete_toast.position = Vector2((vp.x - sz.x) * 0.5, 96.0)


func show_bahula_hint(title_text: String, body_text: String, duration: float = 4.6) -> void:
	_bahula_title.text = title_text
	_populate_keycap_flow(_bahula_body_flow, body_text, 13)
	_bahula_timer = duration
	_bahula_panel.visible = true
	_position_bahula_hint()
	if _bahula_fade != null and _bahula_fade.is_valid():
		_bahula_fade.kill()
	_bahula_fade = create_tween()
	_bahula_fade.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_bahula_fade.tween_property(_bahula_panel, "modulate:a", 1.0, 0.22)


func hide_bahula_hint() -> void:
	_bahula_timer = 0.0
	if not _bahula_panel.visible:
		return
	if _bahula_fade != null and _bahula_fade.is_valid():
		_bahula_fade.kill()
	_bahula_fade = create_tween()
	_bahula_fade.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_bahula_fade.tween_property(_bahula_panel, "modulate:a", 0.0, 0.20)
	_bahula_fade.tween_callback(func() -> void:
		if _bahula_timer <= 0.0:
			_bahula_panel.visible = false
	)


func _position_bahula_hint() -> void:
	var vp := get_viewport().get_visible_rect().size
	var w := clampf(290.0, 230.0, vp.x * 0.32)
	_bahula_body_flow.custom_minimum_size = Vector2(w - 28.0, 0.0)
	_bahula_panel.custom_minimum_size = Vector2(w, 0.0)
	_bahula_panel.reset_size()
	var sz := _bahula_panel.get_combined_minimum_size()
	sz.x = maxf(sz.x, w)
	_bahula_panel.size = sz
	# Pojok kiri atas tepat di bawah panel tokoh agar tidak menutup Bahula, musuh, maupun subtitle.
	_bahula_panel.position = Vector2(SAFE_MARGIN, 108.0)


func hide_step_visuals() -> void:
	hide_spotlight()
	hide_pointer()
	hide_coach()


func hide_all() -> void:
	hide_step_visuals()
	_pause_badge.visible = false
	_skip_btn.visible = false
	_confirm_root.visible = false
	_complete_toast.visible = false
	_toast_timer = 0.0
	_bahula_panel.visible = false
	_bahula_timer = 0.0


# Getter inspeksi untuk quality gate otomatis (TutorialGate)
func get_coach_panel() -> PanelContainer:
	return _coach_panel


func get_coach_title_text() -> String:
	return _coach_title.text


func get_coach_body_raw() -> String:
	return String(_coach_body_flow.get_meta("raw_text", ""))


func get_spotlight_rect() -> Rect2:
	return _spotlight_active_rect


func is_spotlight_visible() -> bool:
	return _spotlight.visible


func is_pointer_visible() -> bool:
	return _pointer.visible


func get_pointer() -> Control:
	return _pointer


func get_skip_button() -> Button:
	return _skip_btn


func get_pause_badge() -> PanelContainer:
	return _pause_badge


func get_action_button() -> Button:
	return _coach_action_btn


func get_bahula_panel() -> PanelContainer:
	return _bahula_panel


func get_complete_toast() -> PanelContainer:
	return _complete_toast
