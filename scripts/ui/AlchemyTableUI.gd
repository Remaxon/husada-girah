extends CanvasLayer
## Only stage scripts open the cauldron. GameManager owns inventory, timers and brewing.
@export var use_lontar_style := false
signal open_lontar_requested()
signal selection_changed()

const Plates = preload("res://scripts/ui/HerbalPlates.gd")
const Hearth = preload("res://scripts/ui/CauldronHearth.gd")
const SIZE := Vector2(1184,660)
const GOLD := Color("#efcd8b")
const DIM := Color("#c3a776")
const PAPER := Color("#f3e9d6")
const SUB := Color("#cec4af")
const LINE := Color("#dcb97765")
const MINT := Color("#b1e5ad")
const WARN := Color("#ffb59f")
const TOXIC := Color("#f6afe2")
const FILTERS := ["Semua Herbal","Sesuai Kebutuhan","Penawar Racun"]
const VERDICT := {"PERFECT":"Usada Utama · Sempurna","GOOD":"Usada Madya · Cocok",
	"PARTIAL":"Sebagian cocok","FAIL":"Tidak cocok","TOXIC":"Beracun"}
var _selected_slots: Array[String] = []
var _reference_patient_id := ""
var _patients: Array = []
var _required: Array[String] = []
var _missing: Array[String] = []
var _combined: Array[String] = []
var _danger := false
var _brewing := false
var _page := 0
var _filter := 0
var _entries: Array = []
var _cursor := -1
var _hover := -1
var _panel := Control.new()
var _serif := SystemFont.new()
var _ink := ShaderMaterial.new()
var _hearth := Hearth.new()
var _pouch_vbox := Control.new()
var _cards: Array[Dictionary] = []
var _slots: Array[Dictionary] = []
var _bottles: Array[Control] = []
var _filter_label: Label
var _page_label: Label
var _pager := Control.new()
var _empty: Label
var _hint: Label
var _effects: Label
var _note: Label
var _brew_btn: Button
var _clear_btn: Button
var _close_btn: Button
var _filter_prev_btn: Button
var _filter_next_btn: Button
var _patient_name: Label
var _patient_prev: Button
var _patient_next: Button
var _diagnosis := Control.new()
var _progress: Label
var _bar := ColorRect.new()
var _prediction: Label
var _lontar: Button
var _plague: Label
var _stock: Label
var _detail := Panel.new()
var _detail_text: Label
var _flights := Control.new()
var _fade: Tween


func _ready() -> void:
	hide()
	_serif.font_names = PackedStringArray(["Georgia","Liberation Serif","Times New Roman","serif"])
	_ink.shader = preload("res://scripts/ui/HerbalInk.gdshader")
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.material = ShaderMaterial.new()
	shade.material.shader = preload("res://scripts/ui/FieldBackdrop.gdshader")
	add_child(shade)
	_panel.size = SIZE
	add_child(_panel)
	var glass := ColorRect.new()
	glass.size = SIZE
	glass.material = ShaderMaterial.new()
	glass.material.shader = preload("res://scripts/ui/MenuGlass.gdshader")
	_panel.add_child(glass)
	var frame := Control.new()
	_place(_panel,frame,Rect2(Vector2.ZERO,SIZE))
	frame.draw.connect(_paint.bind(frame))
	_label(_panel,Rect2(43,10,305,56),36,GOLD,"Kuali Racik",true,HORIZONTAL_ALIGNMENT_LEFT)
	_plague = _label(_panel,Rect2(655,15,422,44),14,GOLD,"",false,HORIZONTAL_ALIGNMENT_RIGHT)
	_close_btn = _button(_panel,Rect2(1102,13,48,48),"×",close_alchemy,31)
	_close_btn.accessibility_name = "Tutup Kuali"
	_build_pouch()
	_build_hearth()
	_build_patient()
	_label(_panel,Rect2(42,605,210,42),16,SUB,"Esc / R   Tutup",false,HORIZONTAL_ALIGNMENT_LEFT)
	_label(_panel,Rect2(243,605,698,42),15,SUB,"Q / E   Filter     ·     Panah   Pilih     ·     Spasi   Tambah     ·     Enter   Racik")
	_button(_panel,Rect2(957,605,183,42),"L   Lontar Usada",_open_book,19).alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_place(_panel,_flights,Rect2(Vector2.ZERO,SIZE))
	get_viewport().size_changed.connect(_fit)
	_fit()
	EventBus.herb_inventory_changed.connect(_on_inventory_changed)
	EventBus.ready_potions_changed.connect(_on_inventory_changed)
	EventBus.patient_diagnosed.connect(_on_inventory_changed.unbind(1))


func _fit() -> void:
	var area := get_viewport().get_visible_rect().size
	_panel.scale = Vector2.ONE*minf(area.x/1280,area.y/720)
	_panel.position = (area-SIZE*_panel.scale)*.5


func _place(parent: Control, child: Control, rect: Rect2) -> void:
	child.position = rect.position
	child.size = rect.size
	child.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(child)


func _label(parent: Control, rect: Rect2, pts: int, color: Color, value := "", serif := false, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new()
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.horizontal_alignment = align
	l.clip_text = true
	l.set_meta("area",rect.size)
	if serif:
		l.add_theme_font_override("font",_serif)
	l.add_theme_font_size_override("font_size",pts)
	l.add_theme_color_override("font_color",color)
	_place(parent,l,rect)
	l.text = value
	return l


# Wrap at whole words using the actual font. Reserve a few pixels for rounding
# when canvas_items scales up to a non-integer display size.
func _write(l: Label, value: String, pts: int, color: Color) -> void:
	var font := l.get_theme_font("font")
	var area: Vector2 = l.get_meta("area")
	var lines := PackedStringArray()
	for px in range(pts,10,-1):
		lines.clear()
		var fits := true
		for paragraph in value.split("\n"):
			var line := ""
			var separator := " · " if " · " in paragraph else " "
			for word in paragraph.split(separator,false):
				var test := word if line.is_empty() else line+separator+word
				if font.get_string_size(test,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x > area.x-4:
					if line.is_empty() or font.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x > area.x-4:
						fits = false
					lines.append(line)
					line = word
				else:
					line = test
			lines.append(line)
		var h := ceili(font.get_height(px))*lines.size()+l.get_theme_constant("line_spacing")*(lines.size()-1)
		if fits and h <= area.y:
			l.add_theme_font_size_override("font_size",px)
			break
	l.text = "\n".join(lines)
	l.size = area
	l.add_theme_color_override("font_color",color)


func _button(parent: Control, rect: Rect2, title: String, action: Callable, pts := 22) -> Button:
	var b := Button.new()
	_place(parent,b,rect)
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font",_serif)
	b.add_theme_font_size_override("font_size",pts)
	for state in ["normal","hover","pressed","disabled","focus"]:
		b.add_theme_stylebox_override(state,StyleBoxEmpty.new())
	b.add_theme_color_override("font_color",PAPER)
	b.add_theme_color_override("font_hover_color",GOLD)
	b.add_theme_color_override("font_pressed_color",GOLD)
	b.add_theme_color_override("font_disabled_color",Color(SUB,.45))
	b.text = title
	b.pressed.connect(action)
	return b


func _box(fill: Color, edge: Color, radius := 3) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = edge
	s.set_border_width_all(1)
	s.set_corner_radius_all(radius)
	return s


func _outline(b: Button, fill: Color, edge: Color, radius := 3) -> void:
	b.add_theme_stylebox_override("normal",_box(fill,edge,radius))
	b.add_theme_stylebox_override("hover",_box(fill.lightened(.10),GOLD,radius))
	b.add_theme_stylebox_override("pressed",_box(fill.darkened(.24),GOLD,radius))
	b.add_theme_stylebox_override("disabled",_box(Color("#121e1a75"),Color(LINE,.22),radius))


func _art(parent: Control, rect: Rect2, herb := true) -> TextureRect:
	var a := TextureRect.new()
	a.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	a.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	a.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if herb:
		a.material = _ink
	_place(parent,a,rect)
	return a


func _diamond(c: Control, p: Vector2, r: float) -> void:
	c.draw_colored_polygon(PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r]),GOLD)


func _paint(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO,SIZE),LINE,false,2)
	for p in [Vector2.ZERO,Vector2(SIZE.x,0),SIZE,Vector2(0,SIZE.y)]:
		var d: Vector2 = (SIZE/2-p).sign()
		var o: Vector2 = p+d*9
		c.draw_polyline(PackedVector2Array([o+Vector2(d.x*42,0),o,o+Vector2(0,d.y*42)]),DIM,1,true)
		_diamond(c,o+d*6,3)
	for y in [75,600]:
		c.draw_line(Vector2(37,y),Vector2(1147,y),LINE)
		for x in [405,779]:
			_diamond(c,Vector2(x,y),4)
	for x in [405,779]:
		c.draw_line(Vector2(x,92),Vector2(x,581),LINE)
	for i in 3:
		var branch := Vector2(282+i*37,53-i*9)
		c.draw_line(Vector2(446,8),branch,Color(GOLD,.28),1,true)
		for j in 4:
			var a := branch.lerp(Vector2(446,8),j*.17)
			var v := Vector2(-42,23 if j%2==0 else -10)
			c.draw_colored_polygon(PackedVector2Array([a,a+v*.4+Vector2(0,4),a+v,a+v*.58-Vector2(0,2)]),Color(GOLD,.20))
	c.draw_line(Vector2(40,519),Vector2(378,519),LINE)
	c.draw_line(Vector2(807,493),Vector2(1144,493),LINE)


func _build_pouch() -> void:
	_label(_panel,Rect2(32,84,354,40),24,GOLD,"Kantong Herbal",true)
	_filter_prev_btn = _button(_panel,Rect2(33,122,50,38),"‹",_cycle_filter.bind(-1),27)
	_filter_label = _label(_panel,Rect2(83,122,252,38),16,PAPER)
	_filter_next_btn = _button(_panel,Rect2(335,122,50,38),"›",_cycle_filter.bind(1),27)
	_place(_panel,_pouch_vbox,Rect2(29,163,360,309))
	for i in 9:
		var b := _button(_pouch_vbox,Rect2(120*(i%3),103*floori(i/3.),119,102),"",_pick.bind(i))
		b.mouse_entered.connect(_hover_card.bind(i))
		b.mouse_exited.connect(_leave_card.bind(i))
		b.draw.connect(_highlight.bind(b,i))
		_cards.append({"button":b,"art":_art(b,Rect2(23,7,73,62)),
			"title":_label(b,Rect2(1,69,117,32),15,PAPER,"",true),
			"stock":_label(b,Rect2(71,1,45,24),13,GOLD,"",false,HORIZONTAL_ALIGNMENT_RIGHT),
			"mark":_label(b,Rect2(8,2,21,25),16,GOLD)})
	_empty = _label(_panel,Rect2(48,211,322,161),17,SUB)
	_place(_panel,_pager,Rect2(99,474,220,40))
	_button(_pager,Rect2(0,0,50,40),"‹",_paginate.bind(-1),26)
	_button(_pager,Rect2(170,0,50,40),"›",_paginate.bind(1),26)
	_page_label = _label(_pager,Rect2(50,0,120,40),15,GOLD)
	_hint = _label(_panel,Rect2(38,523,342,69),14,SUB)


func _build_hearth() -> void:
	_place(_panel,_hearth,Rect2(407,78,370,235))
	for i in 3:
		var x := 474+118*i
		var b := _button(_panel,Rect2(x-32,302,64,64),"",_remove.bind(i))
		_outline(b,Color("#252c20"),DIM,32)
		var art := _art(b,Rect2(7,7,50,50))
		var cross := _label(b,Rect2(43,0,20,28),19,WARN,"×")
		cross.hide()
		b.mouse_entered.connect(func() -> void: cross.visible = not b.disabled)
		b.mouse_exited.connect(cross.hide)
		_slots.append({"button":b,"art":art,"cross":cross,
			"title":_label(_panel,Rect2(x-58,367,116,34),15,SUB,"",true)})
	_effects = _label(_panel,Rect2(421,405,342,78),14,PAPER)
	_note = _label(_panel,Rect2(421,485,342,51),14,MINT)
	_clear_btn = _button(_panel,Rect2(425,542,105,43),"Kosongkan",_clear,16)
	_brew_btn = _button(_panel,Rect2(539,542,217,43),"Racik Ramuan",_on_brew_pressed,20)


func _build_patient() -> void:
	_label(_panel,Rect2(804,84,340,40),24,GOLD,"Rujukan Racikan",true)
	_patient_prev = _button(_panel,Rect2(798,128,39,46),"‹",_cycle_patient.bind(-1),27)
	_patient_next = _button(_panel,Rect2(1111,128,39,46),"›",_cycle_patient.bind(1),27)
	_patient_name = _label(_panel,Rect2(837,124,274,52),21,PAPER,"",true)
	_place(_panel,_diagnosis,Rect2(809,181,330,176))
	_progress = _label(_panel,Rect2(810,358,328,28),14,GOLD)
	var track := ColorRect.new()
	track.color = Color(LINE,.27)
	_place(_panel,track,Rect2(815,392,318,3))
	_bar.color = MINT
	_place(track,_bar,Rect2(0,0,0,3))
	_prediction = _label(_panel,Rect2(804,400,340,39),19,SUB,"",true)
	_lontar = _button(_panel,Rect2(817,441,314,40),"Lihat Lontar Usada",_open_book,18)
	_outline(_lontar,Color("#b9984f0d"),LINE)
	_stock = _label(_panel,Rect2(805,501,338,31),19,GOLD,"",true)
	for i in GameManager.MAX_READY_POTIONS:
		var bottle := Control.new()
		_place(_panel,bottle,Rect2(862+i*84,532,56,55))
		bottle.draw.connect(_draw_bottle.bind(bottle,i))
		bottle.mouse_filter = Control.MOUSE_FILTER_STOP
		bottle.mouse_entered.connect(_show_bottle.bind(i))
		bottle.mouse_exited.connect(_detail.hide)
		_bottles.append(bottle)
	_place(_panel,_detail,Rect2(800,348,350,144))
	_detail.add_theme_stylebox_override("panel",_box(Color("#101e19"),DIM))
	_detail_text = _label(_detail,Rect2(12,8,326,128),15,PAPER)
	_detail.hide()


func _draw_bottle(c: Control, index: int) -> void:
	var full := index < GameManager.ready_potions.size()
	var center := Vector2(28,33)
	var rim := GOLD if full else Color(DIM,.67)
	c.draw_rect(Rect2(23,5,10,7),DIM if full else Color(DIM,.24))
	c.draw_rect(Rect2(22,12,12,8),rim,false,1.)
	c.draw_line(Vector2(20,12),Vector2(36,12),rim,2.,true)
	c.draw_circle(center,15,Color("#152720"),true,-1,true)
	if full:
		var fluid := PackedVector2Array()
		for i in 33:
			fluid.append(center+Vector2.from_angle(lerpf(-.22,PI+.22,i/32.))*12.5)
		c.draw_colored_polygon(fluid,Color("#36835d"))
		c.draw_line(Vector2(16,30),Vector2(40,30),MINT,1.5,true)
		c.draw_arc(center,11,.7,2.1,12,Color(MINT,.55),2.,true)
		c.draw_circle(center+Vector2(4,4),1.5,MINT,true,-1,true)
		if index == GameManager.selected_potion_index:
			_diamond(c,Vector2(28,52),3)
	c.draw_arc(center,15,0,TAU,48,rim,1.4,true)
	c.draw_arc(center,11,3.4,4.22,10,Color(PAPER,.55),2.,true)


func toggle_alchemy() -> void:
	if visible:
		close_alchemy()
	else:
		open_alchemy()


func open_alchemy() -> void:
	if visible or GameManager.stage_ended or GameManager.active_character != GameManager.ActiveCharacter.TABIB:
		return
	_selected_slots.clear()
	_reference_patient_id = GameManager.last_diagnosed_patient_id
	_filter = 0
	_page = 0
	_cursor = -1
	_hover = -1
	var station := GameManager.alchemy_from_station
	GameManager.alchemy_from_station = false
	if station or GameManager.current_stage == 1:
		GameManager.set_plague_paused("cauldron",true)
		_plague.text = "P O S K O    ·    W A B A H   D I J E D A" if station else "W A B A H   D I J E D A"
	else:
		GameManager.set_plague_slow("cauldron",.25)
		_plague.text = "L A J U   W A B A H     25%"
	GameManager.set_modal_open("cauldron",true)
	show()
	_refresh_all()
	_hearth.set_mix(0,false,true)
	_panel.modulate.a = 0
	_fade = create_tween()
	_fade.tween_property(_panel,"modulate:a",1.,.25)
	EventBus.cauldron_toggled.emit(true)


func close_alchemy() -> void:
	if not visible:
		return
	hide()
	_fade.kill()
	_detail.hide()
	for child in _flights.get_children():
		child.queue_free()
	_selected_slots.clear()
	GameManager.set_plague_paused("cauldron",false)
	GameManager.set_plague_slow("cauldron",1.)
	GameManager.set_modal_open("cauldron",false)
	EventBus.cauldron_toggled.emit(false)


func _interactive() -> bool:
	return visible and not _brewing and not GameManager.stage_ended and not "lontar" in GameManager.modal_sources


func _open_book() -> void:
	if _interactive():
		_detail.hide()
		open_lontar_requested.emit()


func recipe_reference() -> String:
	if _reference_patient_id == "boss_calon_arang":
		return "phase_%d" % GameManager.boss_phase
	return _reference_patient_id


func _input(event: InputEvent) -> void:
	if not _interactive() or not event is InputEventKey:
		return
	# R and Esc remain under stage control.
	if event.is_action_pressed("open_cauldron") or event.is_action_pressed("pause"):
		return
	get_viewport().set_input_as_handled()
	if not event.pressed:
		return
	if event.is_action_pressed("open_lontar"):
		_open_book()
	elif event.keycode in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN] and not _entries.is_empty():
		var offset: int = {KEY_LEFT:-1,KEY_RIGHT:1,KEY_UP:-3,KEY_DOWN:3}[event.keycode]
		_cursor = _page*9 if _cursor < 0 else posmod(_cursor+offset,_entries.size())
		_page = floori(_cursor/9.)
		_hover = -1
		_refresh_pouch()
	elif not event.echo:
		match event.keycode:
			KEY_ENTER, KEY_KP_ENTER: _on_brew_pressed()
			KEY_SPACE: _pick(_cursor%9 if _cursor >= 0 else 0)
			KEY_BACKSPACE: _remove(_selected_slots.size()-1)
			KEY_Q, KEY_E: _cycle_filter(-1 if event.keycode == KEY_Q else 1)
			KEY_PAGEUP, KEY_PAGEDOWN: _paginate(-1 if event.keycode == KEY_PAGEUP else 1)
			KEY_BRACKETLEFT, KEY_BRACKETRIGHT: _cycle_patient(-1 if event.keycode == KEY_BRACKETLEFT else 1)


func _on_inventory_changed() -> void:
	if visible and not _brewing:
		_refresh_all()


func _refresh_all() -> void:
	_combined = AlchemyDatabase.get_combined_tags(_selected_slots)
	_danger = AlchemyDatabase.check_toxicity(_selected_slots).is_dangerous
	_refresh_patient()
	_refresh_pouch()
	_refresh_mix()
	_detail.hide()
	var count := GameManager.ready_potions.size()
	_stock.text = "Botol Ramuan    %d / %d" % [count,GameManager.MAX_READY_POTIONS]
	for bottle in _bottles:
		bottle.queue_redraw()
	selection_changed.emit()


func _cycle_filter(step: int) -> void:
	_filter = posmod(_filter+step,FILTERS.size())
	_page = 0
	_cursor = -1
	_refresh_pouch()


func _paginate(step: int) -> void:
	_page = posmod(_page+step,maxi(1,ceili(_entries.size()/9.)))
	_cursor = -1
	_refresh_pouch()


func _helps(h: Dictionary) -> bool:
	if _danger and "detoks" in h.effect_tags:
		return true
	for tag in _missing:
		if tag in h.effect_tags:
			return true
	return false


func _refresh_pouch() -> void:
	_entries.clear()
	for h in AlchemyDatabase.herbs_list:
		if GameManager.get_herb_count(h.id) <= 0:
			continue
		if _filter == 0 or (_filter == 1 and _helps(h)) or (_filter == 2 and "detoks" in h.effect_tags):
			_entries.append(h)
	var pages := ceili(_entries.size()/9.)
	_page = clampi(_page,0,maxi(0,pages-1))
	_cursor = mini(_cursor,_entries.size()-1)
	_filter_label.text = "%s   ·   %d" % [FILTERS[_filter],_entries.size()]
	_pager.visible = pages > 1
	_page_label.text = "%02d   /   %02d" % [_page+1,pages]
	_empty.visible = _entries.is_empty()
	var visible_count := mini(9,_entries.size()-_page*9)
	_pouch_vbox.position.x = 29+60*maxi(0,3-visible_count)
	if _empty.visible:
		var message := "Kantong kosong.\nPetik herbal atau utus Bahula untuk mencari bahan."
		if _filter == 1:
			message = "Belum ada pasien yang diperiksa." if _patients.is_empty() else "Tidak ada bahan yang sesuai di kantong."
			if not _required.is_empty() and _missing.is_empty() and not _danger:
				message = "Semua efek terpenuhi.\nPilih Semua Herbal untuk melihat bahan lain."
		elif _filter == 2:
			message = "Belum ada herbal dengan efek Penawar Racun di kantong."
		_write(_empty,message,17,SUB)
	for i in 9:
		var card := _cards[i]
		var b: Button = card.button
		var index := _page*9+i
		b.visible = index < _entries.size()
		if not b.visible:
			continue
		var h: Dictionary = _entries[index]
		var left := GameManager.get_herb_count(h.id)-_selected_slots.count(h.id)
		var toxic: bool = "toksik" in h.effect_tags
		b.accessibility_name = h.name
		b.disabled = left <= 0 or _selected_slots.size() >= 3
		b.modulate.a = .42 if left <= 0 else 1.
		card.art.texture = Plates.specimen(h.id)
		_write(card.title,h.name,15,TOXIC if toxic else PAPER)
		_write(card.stock,"×%d" % maxi(0,left),13,GOLD)
		_write(card.mark,"!" if toxic else ("◆" if _helps(h) else ""),16,TOXIC if toxic else GOLD)
		b.queue_redraw()
	_hint_text()
	selection_changed.emit()


func _hover_card(i: int) -> void:
	_cursor = -1
	_hover = i
	_scale_card(i,1.09)
	for card in _cards:
		card.button.queue_redraw()
	_hint_text()


func _leave_card(i: int) -> void:
	_scale_card(i,1.)
	if _hover == i:
		_hover = -1
		_cards[i].button.queue_redraw()
		_hint_text()


func _scale_card(i: int, zoom: float) -> void:
	var card := _cards[i]
	var art: TextureRect = card.art
	if card.has("animation"):
		card.animation.kill()
	art.pivot_offset = art.size*.5
	card.animation = art.create_tween()
	card.animation.tween_property(art,"scale",Vector2.ONE*zoom,.12)


func _highlight(b: Button, i: int) -> void:
	if i == _hover or _cursor == _page*9+i:
		b.draw_rect(Rect2(Vector2.ZERO,b.size),Color(GOLD,.12))
		b.draw_line(Vector2(19,100),Vector2(100,100),LINE,1.)


func _tag_names(tags: Array) -> String:
	var names := PackedStringArray()
	for t in tags:
		names.append(AlchemyDatabase.get_tag_label(t))
	return " · ".join(names)


func _hint_text() -> void:
	var index := _page*9+_hover if _hover >= 0 else _cursor
	if index >= 0 and index < _entries.size():
		var h: Dictionary = _entries[index]
		_write(_hint,h.name+"\n"+_tag_names(h.effect_tags),14,TOXIC if "toksik" in h.effect_tags else PAPER)
	else:
		_write(_hint,"◆ Sesuai kebutuhan     ! Toksik\nArahkan kursor untuk melihat khasiat.",14,SUB)


func _cycle_patient(step: int) -> void:
	if _patients.size() < 2:
		return
	_reference_patient_id = _patients[posmod(_patients.find(_reference_patient_id)+step,_patients.size())]
	_page = 0
	_cursor = -1
	_refresh_all()


func _refresh_patient() -> void:
	_patients.clear()
	for id in GameManager.diagnosed_patients:
		if not GameManager.diagnosed_patients[id].cured:
			_patients.append(id)
	if not _reference_patient_id in _patients:
		_reference_patient_id = "" if _patients.is_empty() else _patients[0]
	_patient_prev.visible = _patients.size() > 1
	_patient_next.visible = _patient_prev.visible
	var record: Dictionary = GameManager.diagnosed_patients.get(_reference_patient_id,{})
	var symptoms: Array = record.get("symptoms",[])
	_required = AlchemyDatabase.get_required_tags_for_symptoms(symptoms)
	_missing.clear()
	for tag in _required:
		if tag not in _combined:
			_missing.append(tag)
	for child in _diagnosis.get_children():
		_diagnosis.remove_child(child)
		child.queue_free()
	if record.is_empty():
		_patient_name.text = "Belum ada pasien aktif"
		_label(_diagnosis,Rect2(8,20,314,124),15,SUB,"Dekati warga yang sakit dan tekan E\nuntuk memeriksa gejalanya.\n\nKamu tetap bisa meracik ramuan.")
		_progress.text = ""
		_bar.size.x = 0
		_prediction.text = ""
		return
	_write(_patient_name,record.name,21,PAPER)
	for i in symptoms.size():
		var sym := AlchemyDatabase.get_symptom(symptoms[i])
		var y := i*58
		_label(_diagnosis,Rect2(0,y,330,26),16,PAPER,sym.name,false,HORIZONTAL_ALIGNMENT_LEFT)
		var width: float = 330./sym.required_tags.size()
		for j in sym.required_tags.size():
			var tag: String = sym.required_tags[j]
			var met := tag in _combined
			var line := _label(_diagnosis,Rect2(j*width,y+25,width,26),14,SUB,"",false,HORIZONTAL_ALIGNMENT_LEFT)
			_write(line,("✓ " if met else "○ ")+AlchemyDatabase.get_tag_label(tag),14,MINT if met else DIM)
	var covered := _required.size()-_missing.size()
	_progress.text = "Efek terpenuhi    %d / %d" % [covered,_required.size()]
	_bar.size.x = 318.*covered/maxi(1,_required.size())
	if _selected_slots.size() >= 2:
		var outcome: String = AlchemyDatabase.evaluate_potion(_selected_slots,symptoms).status
		var tint := MINT if outcome in ["PERFECT","GOOD"] else (GOLD if outcome == "PARTIAL" else WARN)
		_write(_prediction,"Prediksi · "+VERDICT[outcome],19,tint)
	else:
		_write(_prediction,"Pilih dua bahan untuk prediksi",17,SUB)


func _show_bottle(i: int) -> void:
	if i < GameManager.ready_potions.size():
		var potion: Dictionary = GameManager.ready_potions[i]
		_write(_detail_text,potion.label+"\n"+_tag_names(potion.tags),15,PAPER)
		_detail.show()


func _refresh_mix() -> void:
	var count := _selected_slots.size()
	_hearth.set_mix(count,_danger)
	for i in 3:
		var slot := _slots[i]
		var filled := i < count
		slot.button.disabled = not filled
		slot.art.visible = filled
		slot.cross.visible = filled and slot.button.is_hovered()
		slot.button.text = "" if filled else "+"
		var title := "Opsional" if i == 2 else "Bahan %d" % (i+1)
		if filled:
			var id := _selected_slots[i]
			title = AlchemyDatabase.get_herb_name(id)
			slot.art.texture = Plates.specimen(id)
		_write(slot.title,title,15,PAPER if filled else SUB)
		slot.button.accessibility_name = "Lepas "+title if filled else title
	_clear_btn.disabled = count == 0
	_brew_btn.disabled = count < 2
	_brew_btn.text = "Racik Berisiko" if _danger else "Racik Ramuan"
	_outline(_brew_btn,Color("#622b47") if _danger else Color("#27513b"),TOXIC if _danger else GOLD)
	_write(_effects,_tag_names(_combined) if count else "Pilih dua atau tiga herbal dari kantong.",15,PAPER)
	if _danger:
		_write(_note,"Tambahkan Penawar Racun.\nTanpanya, wabah +5% dan skor −50.",14,TOXIC)
	elif "toksik" in _combined:
		_write(_note,"Racun dinetralkan · Aman diracik",15,MINT)
	elif count >= 2:
		_write(_note,"Aman diracik",16,MINT)
	else:
		_write(_note,"Tambahkan satu herbal lagi." if count else "",14,SUB)


func _pick(i: int) -> void:
	var index := _page*9+i
	if not _interactive() or index < 0 or index >= _entries.size() or _selected_slots.size() >= 3:
		return
	var id: String = _entries[index].id
	if _selected_slots.count(id) >= GameManager.get_herb_count(id):
		return
	var start: Vector2 = _pouch_vbox.position+_cards[i].button.position+Vector2(59,38)
	var was_danger := _danger
	_selected_slots.append(id)
	_refresh_all()
	_fly(Plates.specimen(id),start,_hearth.position+Hearth.MOUTH,.25,true)
	if was_danger and not _danger:
		_hearth.burst(false,.48)


func _remove(index: int) -> void:
	if not _interactive() or index < 0 or index >= _selected_slots.size():
		return
	var art: TextureRect = _slots[index].art
	var ghost := _art(_flights,Rect2(art.get_parent().position+art.position,art.size))
	ghost.texture = art.texture
	var tween := ghost.create_tween()
	tween.tween_property(ghost,"modulate:a",0.,.15)
	tween.tween_callback(ghost.queue_free)
	_selected_slots.remove_at(index)
	_refresh_all()


func _clear() -> void:
	_selected_slots.clear()
	_refresh_all()


func _fly(texture: Texture2D, start: Vector2, target: Vector2, duration: float, herb: bool) -> void:
	var sprite: Control
	var bounds := Rect2(start-Vector2(29,29),Vector2(58,58))
	if herb:
		var sprig := _art(_flights,bounds)
		sprig.texture = texture
		sprite = sprig
	else:
		sprite = Control.new()
		_place(_flights,sprite,bounds)
		sprite.draw.connect(_draw_bottle.bind(sprite,-1))
	sprite.pivot_offset = sprite.size*.5
	var tween := sprite.create_tween()
	tween.tween_method(func(t: float) -> void:
		sprite.position = start.lerp(target,t)-sprite.pivot_offset-Vector2(0,58*sin(t*PI))
		sprite.scale = Vector2.ONE*(1.-.8*t if herb else .6+.4*t)
		sprite.rotation = .6*sin(t*PI)
	,0.,1.,duration)
	if herb:
		tween.tween_callback(_hearth.drop)
	tween.tween_callback(sprite.queue_free)


func _on_brew_pressed() -> void:
	if not _interactive() or _selected_slots.size() < 2:
		return
	# Inventory signals fire synchronously during consumption. Only redraw once
	# the transaction has finished, independently of the animation lifetime.
	_brewing = true
	var result := GameManager.brew_potion_into_pouch(_selected_slots.duplicate())
	_brewing = false
	if result.ok:
		EventBus.audio_cue_requested.emit(&"racik_berhasil")
		_selected_slots.clear()
		_refresh_all()
		_hearth.burst(false)
		var bottle := _bottles[GameManager.ready_potions.size()-1]
		_fly(null,_hearth.position+Hearth.MOUTH,bottle.position+bottle.size*.5,.65,false)
		_write(_note,"Ramuan siap. Dekati pasien dan tekan E." if not GameManager.is_boss_stage else "Ramuan siap untuk menghadapi Calon Arang.",14,MINT)
	elif result.get("toxic_explosion",false):
		EventBus.audio_cue_requested.emit(&"racik_toksik")
		_selected_slots.clear()
		_refresh_all()
		_hearth.burst(true)
		_write(_note,"Racikan beracun! Bahan terbuang.\nWabah +5% · Skor −50",14,TOXIC)
	else:
		EventBus.audio_cue_requested.emit(&"racik_gagal")
		_write(_note,result.reason,14,WARN)
