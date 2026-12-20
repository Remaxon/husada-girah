extends TextureRect

signal close_requested

const Content = preload("res://scripts/ui/CreditContent.gd")
const GOLD := Color("#ebc580")
const PALE := Color("#d7c098")
const IVORY := Color("#fff2db")
const SPEED := 30.0
const RESUME_DELAY := 2.5

var running := false
var motion := true
var paused := false
var offset := 0.0
var limit := 0.0
var _target := 0.0
var _hold := 0.0
var _hint_time := 0.0
var _time := 0.0
var _font := SystemFont.new()
var _page := Control.new()
var _logo := TextureRect.new()
var _close := Button.new()
var _hint := Label.new()
var _lines: Array[Dictionary] = []
var _cursor := 0.0


func _ready() -> void:
	size = Vector2(1280, 720)
	texture = preload("res://assets/stage1_3d/ui/kredit_bambu.png")
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	var forest := ShaderMaterial.new()
	forest.shader = preload("res://scripts/ui/CreditForest.gdshader")
	material = forest
	_font.font_names = PackedStringArray(["Georgia", "Liberation Serif", "Times New Roman", "serif"])
	_page.size = size
	_page.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_page)
	_page.draw.connect(_paint)
	_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_logo.texture = preload("res://assets/stage1_3d/ui/menu_hutan_bambu.png")
	var ink := ShaderMaterial.new()
	ink.shader = preload("res://scripts/ui/CreditTitle.gdshader")
	_logo.material = ink
	_logo.mouse_filter = MOUSE_FILTER_IGNORE
	_logo.size = Vector2(338, 151)
	add_child(_logo)
	_build_content()
	_build_controls()
	_update_page()


func _build_controls() -> void:
	_close.name = "CloseCredits"
	_close.text = "×"
	_close.tooltip_text = "Tutup kredit (Esc)"
	_close.position = Vector2(1200, 28)
	_close.size = Vector2(48,48)
	_close.focus_mode = FOCUS_NONE
	_close.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	_close.add_theme_font_size_override("font_size", 29)
	_close.add_theme_color_override("font_color", IVORY)
	_close.add_theme_color_override("font_hover_color", GOLD)
	for state in ["normal","hover","pressed"]:
		var ring := StyleBoxFlat.new()
		ring.bg_color = Color("#091619a6") if state == "normal" else Color("#283a36")
		ring.set_corner_radius_all(24)
		ring.set_border_width_all(1)
		ring.border_color = Color(GOLD, .66 if state == "normal" else 1.0)
		_close.add_theme_stylebox_override(state, ring)
	_close.pressed.connect(close_requested.emit)
	add_child(_close)
	_hint.position = Vector2(0, 674)
	_hint.size = Vector2(1280, 26)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.mouse_filter = MOUSE_FILTER_IGNORE
	_hint.add_theme_font_size_override("font_size", 14)
	_hint.add_theme_color_override("font_color", Color("#ddd4be"))
	_hint.add_theme_color_override("font_shadow_color", Color.BLACK)
	add_child(_hint)


func _line(caption: String, points: int, color: Color, spacing: float) -> void:
	_lines.append({"caption":caption, "points":points, "color":color, "y":_cursor})
	_cursor += spacing


func _rule() -> void:
	_line("", 0, GOLD, 40)


func _team() -> void:
	_line("A Game Developed by", 20, PALE, 51)
	for person in Content.TEAM:
		_line(person, 28, IVORY, 42)


func _build_content() -> void:
	_cursor = 312
	_rule()
	_team()
	_cursor = 768
	for section in Content.SECTIONS:
		_line(section[0].to_upper(), 27, GOLD, 39)
		_rule()
		for i in range(1, section.size()):
			var group: Array = section[i]
			for role in group[0]:
				_line(role, 19, PALE, 27)
			_cursor += 9
			for person in group[1]:
				_line(person, 25, IVORY, 35)
			_cursor += 36
		_cursor += 58
	_cursor += 210
	limit = _cursor
	_cursor += 252
	_rule()
	_team()
	_cursor += 28
	_line("Inspired by the Legend of Calon Arang", 18, PALE, 26)
	_line("and the Traditional Healing Heritage of Nusantara", 18, PALE, 56)
	_line("Terima kasih telah bermain.", 25, GOLD, 0)


func begin() -> void:
	offset = 0.0
	_target = 0.0
	_hold = 4.0
	_hint_time = 5.0
	paused = false
	running = true
	_update_page()


func _input(event: InputEvent) -> void:
	if not running:
		return
	_hint_time = 4.0
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		close_requested.emit()
	elif event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		var direction := 1 if event.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1
		_seek(_target + direction * 86.0 * (event.factor if event.factor > 0 else 1.0))
	elif event is InputEventPanGesture:
		_seek(_target + event.delta.y * 38.0)
	elif event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_SPACE:
				if not event.echo:
					paused = not paused
					_hold = 0.0
					_target = offset
			KEY_UP, KEY_DOWN:
				_seek(_target + (52.0 if event.keycode == KEY_DOWN else -52.0))
			KEY_PAGEUP, KEY_PAGEDOWN:
				_seek(_target + (400.0 if event.keycode == KEY_PAGEDOWN else -400.0))
			KEY_HOME, KEY_END:
				_seek(0.0 if event.keycode == KEY_HOME else limit)
				offset = _target
			_:
				return
	else:
		return
	get_viewport().set_input_as_handled()


func _seek(value: float) -> void:
	_target = clampf(value, 0, limit)
	_hold = RESUME_DELAY


func _process(delta: float) -> void:
	if not visible:
		return
	if motion:
		_time += delta
		material.set_shader_parameter("seconds", _time)
	if running:
		_hint_time = maxf(0.0, _hint_time - delta)
		_advance(delta)
	_update_page()


func _advance(delta: float) -> void:
	if _hold > 0.0:
		_hold = maxf(0.0, _hold - delta)
		offset = lerpf(offset, _target, 1.0 - exp(-13.0 * delta))
		if absf(offset - _target) < .2 or _hold == 0:
			offset = _target
	elif not paused and offset < limit:
		offset = minf(offset + SPEED * delta, limit)
		_target = offset


func _update_page() -> void:
	var logo_y := 197.0 - offset if offset < limit * .5 else limit - offset + 147.0
	_logo.position = Vector2(471, logo_y - 75.5)
	_logo.modulate.a = smoothstep(-34, 133, logo_y) * (1.0 - smoothstep(560, 720, logo_y))
	_logo.visible = _logo.modulate.a > 0
	_hint.text = "↑ ↓  Gulir      ·      Spasi  %s      ·      Esc  Kembali" % ("Lanjutkan" if paused else "Jeda")
	if offset >= limit:
		_hint.text = "↑  Gulir ke atas      ·      Esc  Kembali"
	_hint.modulate.a = .94 if paused or offset >= limit else .76 * smoothstep(0.0, .8, _hint_time)
	_page.queue_redraw()


func _paint() -> void:
	for i in 4:
		var age := fposmod(_time/(15.0+i*2.4) + .247*i, 1.0)
		var sway := age*TAU*2.6 + i
		var x := (110.0 if i%2 == 0 else 1090.0) + 90.0*age + 65.0*sin(sway)
		_page.draw_set_transform(Vector2(x, age*780-30), -.4+.85*cos(sway), Vector2(.8,.15+.6*absf(sin(sway))))
		_page.draw_colored_polygon(PackedVector2Array([Vector2(-25,6),Vector2(-10,-2),Vector2(6,-4),Vector2(22,-3),Vector2(0,2)]),
			Color(.70,.52,.28,.69*sin(PI*age)))
	_page.draw_set_transform(Vector2.ZERO)
	for entry in _lines:
		var y: float = entry.y - offset
		if y < 0 or y > 668:
			continue
		var alpha := smoothstep(20, 116, y) * (1.0-smoothstep(580, 663, y))
		if entry.caption == "":
			_ornament(y, alpha)
		else:
			var baseline := Vector2(0, roundf(y + entry.points * .32))
			_page.draw_string(_font, baseline + Vector2(0,2), entry.caption, HORIZONTAL_ALIGNMENT_CENTER,
				1280, entry.points, Color(0,0,0,alpha*.58))
			_page.draw_string(_font, baseline, entry.caption, HORIZONTAL_ALIGNMENT_CENTER,
				1280, entry.points, Color(entry.color, alpha))


func _ornament(y: float, alpha: float) -> void:
	var gold := Color(GOLD, alpha)
	for side in [-1,1]:
		for i in 8:
			var x: int = 640 + side*(14+14*i)
			_page.draw_line(Vector2(x,y), Vector2(x+14*side,y), Color(GOLD,alpha*(8-i)/9.0), 1.0, true)
		_page.draw_circle(Vector2(640+side*14,y),1.6,gold,true,-1,true)
	_page.draw_set_transform(Vector2(640, y), PI/4)
	_page.draw_rect(Rect2(-5,-5,10,10), gold, false, 1.0, true)
	_page.draw_rect(Rect2(-2,-2,4,4), gold)
	_page.draw_set_transform(Vector2.ZERO)
