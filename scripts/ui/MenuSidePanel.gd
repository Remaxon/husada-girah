extends Control

signal dismissed
signal clicked
const Preferences = preload("res://scripts/ui/MenuPreferences.gd")
const TOPICS = preload("res://scripts/ui/GuideTopics.gd").TOPICS
const ORIGIN := Vector2(518, 38)
const GOLD := Color("#efcd8b")
const TEXT := Color("#f3e9d6")
const SUB := Color("#c6bda9")
const DIM := Color("#b89e71")
const RULE := Color("#dbb97a63")
const WIDTH := 588.0
var archive := preload("res://scripts/ui/MenuArchive.gd").new()
var page := ""
var topic := -1
var prefs: Preferences
var _font: Font
var _body := Control.new()
var _close: Button
var _animation: Tween
var _page_animation: Tween
var rows: Array[Control] = []
var _last := 0


func setup(settings: Preferences, serif: Font) -> void:
	archive.setup(self)
	prefs = settings
	_font = serif
	size = Vector2(700, 644)
	position = ORIGIN
	hide()
	var shade := ColorRect.new()
	shade.size = size
	shade.mouse_filter = MOUSE_FILTER_IGNORE
	var glass := ShaderMaterial.new()
	glass.shader = preload("res://scripts/ui/MenuGlass.gdshader")
	shade.material = glass
	add_child(shade)
	var frame := Control.new()
	frame.size = size
	frame.mouse_filter = MOUSE_FILTER_IGNORE
	frame.draw.connect(_frame.bind(frame))
	add_child(frame)
	_body.position = Vector2(56, 0)
	_body.size = Vector2(WIDTH, size.y)
	add_child(_body)
	_close = _button("×", Rect2(633, 19, 46, 46), dismiss, self)
	_close.add_theme_font_size_override("font_size", 30)
	_close.tooltip_text = "Tutup"
	_close.focus_mode = FOCUS_NONE


func _frame(c: Control) -> void:
	var border := StyleBoxFlat.new()
	border.bg_color = Color.TRANSPARENT
	border.shadow_color = Color(0,0,0,.34)
	border.shadow_size = 18
	border.set_border_width_all(1)
	border.border_color = Color(GOLD, .32)
	c.draw_style_box(border, Rect2(Vector2.ZERO, size))
	for origin in [Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]:
		var d: Vector2 = (size/2 - origin).sign()
		var corner: Vector2 = origin + d*8
		c.draw_polyline(PackedVector2Array([corner+Vector2(d.x*36,0),corner,corner+Vector2(0,d.y*36)]), DIM, 1, true)
		_diamond(c, corner + d*5, 3, GOLD)
	# A bamboo sprig above the title rule.
	for branch in [Vector2(468, 65), Vector2(528, 38), Vector2(566, 70)]:
		c.draw_line(Vector2(609, 13), branch, Color(GOLD,.32), 1,true)
		for j in 4:
			var at: Vector2 = branch.lerp(Vector2(609,13), j*.18)
			var v := Vector2(-34 - 4*j, 24 if j%2 == 0 else -10)
			var normal := v.orthogonal().normalized()
			c.draw_colored_polygon(PackedVector2Array([at,at+v*.42+normal*4,at+v,at+v*.62-normal*2]),Color(GOLD,.23))
	for y in [102, 568]:
		c.draw_line(Vector2(56,y), Vector2(338,y), RULE)
		c.draw_line(Vector2(362,y),Vector2(644,y), RULE)
		_diamond(c, Vector2(350,y), 5, DIM)


func _diamond(c: Control, at: Vector2, radius: float, color: Color) -> void:
	var points := PackedVector2Array()
	for direction in [Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT]:
		points.append(at+direction*radius)
	c.draw_colored_polygon(points, color)


func open(key: String) -> void:
	var entering := page.is_empty()
	page = key
	if page == "archive":
		archive.begin()
	topic = -1
	_last = 0
	if _animation:
		_animation.kill()
	mouse_behavior_recursive = MOUSE_BEHAVIOR_INHERITED
	show()
	if entering:
		position.x = ORIGIN.x + 28
		modulate.a = 0
		_animation = create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_animation.tween_property(self, "position", ORIGIN, .30)
		_animation.tween_property(self, "modulate:a", 1.0, .24)
	else:
		position = ORIGIN
		modulate.a = 1
	_render()


func dismiss() -> void:
	shut(true)
	dismissed.emit()


func shut(animate := false) -> void:
	prefs.flush()
	page = ""
	mouse_behavior_recursive = MOUSE_BEHAVIOR_DISABLED
	if _animation:
		_animation.kill()
	if not animate:
		hide()
		return
	_animation = create_tween().set_parallel()
	_animation.tween_property(self, "position:x", ORIGIN.x + 20, .18)
	_animation.tween_property(self, "modulate:a", 0.0, .18)
	_animation.chain().tween_callback(hide)


func back() -> void:
	if page == "archive" and archive.detail >= 0:
		archive.to_list()
	elif page == "reset":
		page = "settings"
		_render(5)
	elif topic >= 0:
		var previous := topic
		topic = -1
		_render(previous)
	else:
		dismiss()


func refocus() -> void:
	rows[_last].grab_focus()


func _render(selected := 0) -> void:
	if _page_animation:
		_page_animation.kill()
	for node in _body.get_children():
		node.hide()
		node.queue_free()
	rows.clear()
	match page:
		"archive": selected = archive.render()
		"guide":
			if topic < 0:
				_index()
			else:
				_detail()
		"settings": _settings()
		"reset": _confirmation()
	for i in rows.size():
		rows[i].focus_neighbor_top = rows[i-1].get_path()
		rows[i].focus_neighbor_bottom = rows[(i+1)%rows.size()].get_path()
		rows[i].focus_entered.connect(_remember.bind(i))
	if page == "archive":
		archive.link_focus()
	_last = selected
	refocus()
	_body.modulate.a = 0
	_body.position.x = 68
	_page_animation = create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_page_animation.tween_property(_body, "modulate:a", 1.0, .20)
	_page_animation.tween_property(_body, "position:x", 56, .22)


func _remember(index: int) -> void:
	_last = index


func _label(caption: String, rect: Rect2, points: int, color: Color, serif := false, align := HORIZONTAL_ALIGNMENT_LEFT, parent: Control = _body, wrap := false) -> Label:
	var label := Label.new()
	if wrap:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_constant_override("line_spacing", 0)
	label.text = caption
	label.position = rect.position
	label.size = rect.size
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.horizontal_alignment = align
	label.mouse_filter = MOUSE_FILTER_IGNORE
	if serif:
		label.add_theme_font_override("font", _font)
	label.add_theme_font_size_override("font_size", points)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label


func _button(caption: String, rect: Rect2, callback: Callable, parent: Control = _body) -> Button:
	var b := Button.new()
	b.position = rect.position
	b.size = rect.size
	b.text = caption
	b.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	b.add_theme_font_override("font", _font)
	b.add_theme_font_size_override("font_size", 20)
	for state in ["normal","hover","pressed","focus","hover_pressed"]:
		b.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	b.add_theme_color_override("font_color", TEXT)
	for state in ["focus","hover","pressed"]:
		b.add_theme_color_override("font_"+state+"_color", GOLD)
	parent.add_child(b)
	b.pressed.connect(clicked.emit)
	b.pressed.connect(callback)
	b.mouse_entered.connect(func() -> void:
		if b.focus_mode != FOCUS_NONE and not page.is_empty():
			b.grab_focus()
	)
	return b


func _title(caption: String) -> void:
	_label(caption, Rect2(0, 24, 450, 62), 37, GOLD, true)


func _footer(hint: String) -> void:
	_label("Esc   Kembali", Rect2(0, 576, 164, 46), 15, SUB)
	_label(hint, Rect2(150, 576, 438, 46), 15, SUB, false, HORIZONTAL_ALIGNMENT_RIGHT)


func _highlight(b: Control) -> void:
	if b.has_focus():
		b.draw_rect(Rect2(-12, 1, WIDTH+24, b.size.y-2), Color(GOLD,.085))
		_diamond(b,Vector2(-12,b.size.y/2),5,GOLD)


func _index() -> void:
	_title("Panduan Bermain")
	for i in TOPICS.size():
		var b := _button("", Rect2(0,119+i*54,WIDTH,54),_choose.bind(i))
		b.accessibility_name = TOPICS[i][0]
		b.draw.connect(_highlight.bind(b))
		_label("%02d" % (i+1),Rect2(14,0,50,54),18,DIM,true,HORIZONTAL_ALIGNMENT_LEFT,b)
		_label(TOPICS[i][0],Rect2(76,0,460,54),23,TEXT,true,HORIZONTAL_ALIGNMENT_LEFT,b)
		_label("›",Rect2(540,0,38,51),30,GOLD,true,HORIZONTAL_ALIGNMENT_CENTER,b)
		rows.append(b)
	_footer("↑ ↓   Pilih topik       Enter   Buka       Tab   Menu")


func _choose(index: int) -> void:
	topic = index
	_render()


func _paragraph(text: String, bounds: Rect2, points: int, color: Color) -> void:
	_label(text, bounds, points, color, false, HORIZONTAL_ALIGNMENT_LEFT, _body, true)


func _detail() -> void:
	var entry: Array = TOPICS[topic]
	_title(entry[0])
	_paragraph(entry[1], Rect2(0, 115, WIDTH, 60), 18, TEXT)
	var step := minf(100, 369.0 / entry[2].size())
	for i in entry[2].size():
		var item: Array = entry[2][i]
		var y: float = 182 + i * step
		var tint := Color(item[2]) if item.size() == 3 else GOLD
		_label(item[0], Rect2(0, y, 156, step), 19, tint, true)
		_paragraph(item[1], Rect2(164, y, WIDTH-164, step), 17, TEXT)
	var list := _button("‹   Daftar Panduan", Rect2(0, 576, 240, 46), back)
	list.alignment = HORIZONTAL_ALIGNMENT_LEFT
	rows.append(list)
	_label("Esc   Kembali", Rect2(390, 576, 198, 46), 15, SUB, false, HORIZONTAL_ALIGNMENT_RIGHT)


func _settings() -> void:
	_title("Pengaturan")
	_label("A U D I O", Rect2(0,115,WIDTH,34),14,DIM)
	for key in Preferences.AUDIO:
		_add_slider(key, 150+rows.size()*64)
	_label("T A M P I L A N", Rect2(0,350,WIDTH,32),14,DIM)
	_toggle("fullscreen","Layar Penuh",386)
	_toggle("motion","Animasi Latar Menu",438)
	var reset := _button("Pulihkan Pengaturan Awal",Rect2(0,504,WIDTH,46),_ask_reset)
	reset.draw.connect(_highlight.bind(reset))
	rows.append(reset)
	_footer("↑ ↓   Pilih         ← →   Ubah         Tab   Menu")


func _add_slider(key: String, y: int) -> void:
	var slider := HSlider.new()
	slider.position = Vector2(0,y)
	slider.size = Vector2(WIDTH,62)
	slider.accessibility_name = Preferences.AUDIO[key][2]
	slider.step = 1
	slider.value = prefs.read(key)
	slider.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	for style in ["slider","grabber_area","grabber_area_highlight","focus"]:
		slider.add_theme_stylebox_override(style,StyleBoxEmpty.new())
	var invisible := GradientTexture1D.new()
	invisible.width = 16
	invisible.gradient = Gradient.new()
	invisible.gradient.colors = PackedColorArray([Color.TRANSPARENT, Color.TRANSPARENT])
	for icon in ["grabber","grabber_highlight","grabber_disabled"]:
		slider.add_theme_icon_override(icon,invisible)
	_body.add_child(slider)
	rows.append(slider)
	var value := _label("%d%%" % slider.value,Rect2(456,0,124,32),18,GOLD,true,HORIZONTAL_ALIGNMENT_RIGHT,slider)
	_label(slider.accessibility_name,Rect2(8,0,445,32),21,TEXT,true,HORIZONTAL_ALIGNMENT_LEFT,slider)
	slider.draw.connect(_paint_slider.bind(slider))
	slider.focus_entered.connect(slider.queue_redraw)
	slider.focus_exited.connect(slider.queue_redraw)
	slider.mouse_entered.connect(slider.grab_focus)
	slider.value_changed.connect(func(n: float) -> void:
		value.text = "%d%%" % n
		prefs.change(key, n)
	)
	slider.drag_ended.connect(func(changed: bool) -> void:
		if changed and key == "sfx":
			clicked.emit()
	)


func _paint_slider(slider: HSlider) -> void:
	_highlight(slider)
	var center := Vector2(8 + slider.ratio * (WIDTH-16),44)
	var ink := GOLD if slider.has_focus() else DIM
	slider.draw_line(Vector2(8,44),Vector2(WIDTH-8,44), Color(TEXT,.23), 2)
	slider.draw_line(Vector2(8,44),center,ink, 3)
	_diamond(slider,center,9,ink)
	_diamond(slider,center,4,Color("#25302a"))


func _toggle(key: String, title: String, y: int) -> void:
	var b := _button("",Rect2(0,y,WIDTH,50),_flip.bind(key))
	b.accessibility_name = title
	_label(title,Rect2(8,0,380,50),21,TEXT,true,HORIZONTAL_ALIGNMENT_LEFT,b)
	b.draw.connect(_highlight.bind(b))
	var state := _label("",Rect2(397,0,WIDTH-397,50),20,GOLD,true,HORIZONTAL_ALIGNMENT_CENTER,b)
	_label("‹",Rect2(404,0,25,47),27,DIM,true,HORIZONTAL_ALIGNMENT_CENTER,b)
	_label("›",Rect2(556,0,25,47),27,DIM,true,HORIZONTAL_ALIGNMENT_CENTER,b)
	var refresh := func() -> void:
		state.text = "Aktif" if prefs.read(key) else "Nonaktif"
	refresh.call()
	b.pressed.connect(refresh)
	if key == "fullscreen":
		get_window().size_changed.connect(refresh)
		b.tree_exiting.connect(get_window().size_changed.disconnect.bind(refresh))
	b.gui_input.connect(func(e: InputEvent) -> void:
		if e.is_action_pressed("ui_left") or e.is_action_pressed("ui_right"):
			b.accept_event()
			b.pressed.emit()
	)
	rows.append(b)


func _flip(key: String) -> void:
	prefs.change(key, not prefs.read(key))


func _ask_reset() -> void:
	page = "reset"
	_render()


func _confirmation() -> void:
	_title("Pulihkan Pengaturan")
	_label("Kembalikan semua pengaturan ke nilai awal?",Rect2(0,146,WIDTH,44),23,TEXT,true)
	_paragraph("Semua volume akan kembali ke 100%, animasi latar diaktifkan, dan layar penuh dinonaktifkan. Progres permainan tetap tersimpan.",Rect2(0,198,WIDTH,88),18,SUB)
	rows.append(_button("Batal",Rect2(0,344,WIDTH,55),back))
	rows.append(_button("Pulihkan",Rect2(0,408,WIDTH,55),_restore))
	for b in rows:
		b.draw.connect(_highlight.bind(b))
	_footer("↑ ↓   Pilih         Enter   Konfirmasi")


func _restore() -> void:
	prefs.reset()
	open("settings")
