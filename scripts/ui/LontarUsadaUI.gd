extends CanvasLayer
## Lontar during gameplay. Only the stage owns opening and closing the cauldron.
@export var use_lontar_style := true
const Data = preload("res://scripts/ui/FieldLontarData.gd")
const Plates = preload("res://scripts/ui/HerbalPlates.gd")
const GOLD := Color("#efcd8b")
const DIM := Color("#c3a776")
const PAPER := Color("#f3e9d6")
const SUB := Color("#cec4af")
const LINE := Color("#dcb97765")
const WARN := Color("#ffb59f")
const SIZE := Vector2(1140,648)
const HERBS := 0
const SYMPTOMS := 1
const RECIPES := 2
const PATIENTS := 3
var _current_category := "stage"
var _selected_herb_id := "kunyit"
var _selected_symptom_id := "batuk_kabut"
var _active_tab := 0
var _selected_case := ""
var _guide := -1
var _page := 0
var _panel := Control.new()
var _left := Control.new()
var _scroll := ScrollContainer.new()
var _body := VBoxContainer.new()
var _tabs: Array[Button] = []
var _items: Array[Button] = []
var _cauldron: Button
var _close: Button
var _serif := SystemFont.new()
var _italic := SystemFont.new()
var _ink := ShaderMaterial.new()
var _turn := AudioStreamPlayer.new()
var _records: Array = []
var _entries: Array = []
var _selected := 0
var _fade: Tween
var _flip: Tween
var _update_pending := false
var _previous_focus: Control


func _ready() -> void:
	hide()
	_serif.font_names = PackedStringArray(["Georgia","Liberation Serif","Times New Roman","serif"])
	_italic.font_names = _serif.font_names
	_italic.font_italic = true
	_ink.shader = preload("res://scripts/ui/HerbalInk.gdshader")
	_turn.stream = preload("res://assets/audio/stage01/lontar.wav")
	_turn.bus = &"SFX"
	_turn.volume_db = -10
	add_child(_turn)
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var blur := ShaderMaterial.new()
	blur.shader = preload("res://scripts/ui/FieldBackdrop.gdshader")
	shade.material = blur
	add_child(shade)
	_panel.size = SIZE
	add_child(_panel)
	var glass := ColorRect.new()
	glass.size = SIZE
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://scripts/ui/MenuGlass.gdshader")
	glass.material = mat
	_panel.add_child(glass)
	var frame := Control.new()
	frame.size = SIZE
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.draw.connect(_paint_frame.bind(frame))
	_panel.add_child(frame)
	_text(_panel,"Lontar Usada",Rect2(46,12,430,59),36,GOLD)
	_text(_panel,"W A B A H   D I J E D A",Rect2(812,16,220,46),14,GOLD,HORIZONTAL_ALIGNMENT_RIGHT,false)
	_close = _button(_panel,"×",Rect2(1063,14,49,49),close_lontar,31)
	_close.tooltip_text = "Tutup Lontar"
	for i in 4:
		var b := _button(_panel,["Herbal","Gejala","Racikan","Pasien"][i],Rect2(102+i*234,74,234,51),_change_tab.bind(i),23)
		b.draw.connect(_draw_tab.bind(b,i))
		_tabs.append(b)
	_left.position = Vector2(43,142)
	_left.size = Vector2(471,420)
	_panel.add_child(_left)
	_scroll.position = Vector2(574,146)
	_scroll.size = Vector2(526,418)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.get_v_scroll_bar().modulate = DIM
	_panel.add_child(_scroll)
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_right",16)
	margin.add_theme_constant_override("margin_bottom",10)
	_scroll.add_child(margin)
	_body.add_theme_constant_override("separation",9)
	margin.add_child(_body)
	_text(_panel,"Esc / L   Tutup",Rect2(46,585,204,48),16,SUB,HORIZONTAL_ALIGNMENT_LEFT,false)
	_text(_panel,"Tab   Ganti tab      ·      ↑ ↓   Pilih      ·      PgUp / PgDn   Gulir",Rect2(239,585,632,48),15,SUB,HORIZONTAL_ALIGNMENT_CENTER,false)
	_cauldron = _button(_panel,"R   Buka Kuali",Rect2(864,584,232,50),_open_kettle,19)
	_cauldron.alignment = HORIZONTAL_ALIGNMENT_RIGHT
	get_viewport().size_changed.connect(_fit)
	_fit()
	EventBus.herb_inventory_changed.connect(_request_update)
	EventBus.patient_diagnosed.connect(_request_update.unbind(1))


func _fit() -> void:
	var area := get_viewport().get_visible_rect().size
	_panel.scale = Vector2.ONE * minf(area.x/1280, area.y/720)
	_panel.position = (area-SIZE*_panel.scale)*.5


func _request_update() -> void:
	if visible and not _update_pending:
		_update_pending = true
		_update.call_deferred()


func _update() -> void:
	_update_pending = false
	if visible:
		_records = Data.records()
		select_tab(_active_tab)


func open_lontar(default_tab := 0, recipe_id := "") -> void:
	if visible or GameManager.stage_ended or "pause_menu" in GameManager.modal_sources:
		return
	_previous_focus = get_viewport().gui_get_focus_owner()
	if _previous_focus:
		_previous_focus.release_focus()
	GameManager.set_plague_paused("lontar", true)
	GameManager.set_modal_open("lontar", true)
	show()
	_records = Data.records()
	_selected_case = "phase_%d" % GameManager.boss_phase if GameManager.is_boss_stage else GameManager.last_diagnosed_patient_id
	for record in _records:
		if record.id == recipe_id and record.known and not record.done:
			_selected_case = recipe_id
			default_tab = RECIPES
			break
	_guide = -1
	_tabs[PATIENTS].text = "Fase Pertempuran" if GameManager.is_boss_stage else "Pasien"
	_cauldron.disabled = GameManager.active_character != GameManager.ActiveCharacter.TABIB
	_cauldron.text = "Kuali khusus Wira" if _cauldron.disabled else ("R   Kembali ke Kuali" if "cauldron" in GameManager.modal_sources else "R   Buka Kuali")
	select_tab(default_tab)
	if _fade:
		_fade.kill()
	_panel.modulate.a = 0
	_fade = create_tween()
	_fade.tween_property(_panel,"modulate:a",1.0,.24)
	EventBus.lontar_toggled.emit(true)


func close_lontar() -> void:
	if not visible:
		return
	hide()
	GameManager.set_plague_paused("lontar",false)
	GameManager.set_modal_open("lontar",false)
	if is_instance_valid(_previous_focus) and _previous_focus.is_visible_in_tree():
		_previous_focus.grab_focus()
	EventBus.lontar_toggled.emit(false)


func toggle_lontar() -> void:
	if visible:
		close_lontar()
	else:
		open_lontar()


func _open_kettle() -> void:
	if _cauldron.disabled:
		return
	if "cauldron" in GameManager.modal_sources:
		close_lontar()
	else:
		GameManager.alchemy_from_station = false
		EventBus.alchemy_table_requested.emit()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		get_viewport().set_input_as_handled()
		if not event.pressed:
			return
		if event.is_action_pressed("open_lontar") or event.is_action_pressed("pause") or event.keycode == KEY_ESCAPE:
			close_lontar()
		elif event.is_action_pressed("open_cauldron"):
			_open_kettle()
		elif event.keycode == KEY_TAB and not event.echo:
			_change_tab(posmod(_active_tab + (-1 if event.shift_pressed else 1),4))
		elif event.keycode in [KEY_PAGEUP,KEY_PAGEDOWN,KEY_HOME,KEY_END]:
			match event.keycode:
				KEY_PAGEUP: _scroll.scroll_vertical -= 190
				KEY_PAGEDOWN: _scroll.scroll_vertical += 190
				KEY_HOME: _scroll.scroll_vertical = 0
				KEY_END: _scroll.scroll_vertical = int(_scroll.get_v_scroll_bar().max_value)
		elif _active_tab == HERBS and event.keycode in [KEY_Q,KEY_E]:
			_filter(-1 if event.keycode == KEY_Q else 1)
		elif not _entries.is_empty():
			match event.keycode:
				KEY_LEFT: _move(-1)
				KEY_RIGHT: _move(1)
				KEY_UP: _move(-3 if _active_tab == HERBS else -1)
				KEY_DOWN: _move(3 if _active_tab == HERBS else 1)
				KEY_ENTER,KEY_KP_ENTER:
					if _active_tab == PATIENTS and _entries[_selected].known:
						_open_recipe(_entries[_selected].id)
	elif event is InputEventMouseButton and event.button_index in [MOUSE_BUTTON_RIGHT,MOUSE_BUTTON_MIDDLE]:
		get_viewport().set_input_as_handled()


func _paint_frame(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO,SIZE),LINE,false,2)
	for p in [Vector2.ZERO,Vector2(SIZE.x,0),SIZE,Vector2(0,SIZE.y)]:
		var d: Vector2 = (SIZE/2-p).sign()
		var origin: Vector2 = p+d*9
		c.draw_polyline(PackedVector2Array([origin+Vector2(d.x*42,0),origin,origin+Vector2(0,d.y*42)]),DIM,1,true)
		_diamond(c,origin+d*6,3)
	for y in [126,581]:
		c.draw_line(Vector2(41,y),Vector2(535,y),LINE)
		c.draw_line(Vector2(555,y),Vector2(1099,y),LINE)
		_diamond(c,Vector2(545,y),5)
	c.draw_line(Vector2(545,145),Vector2(545,563),LINE)
	for i in 3:
		var branch := Vector2(380+i*37,56-i*9)
		c.draw_line(Vector2(544,8),branch, Color(GOLD,.28),1,true)
		for j in 4:
			var a := branch.lerp(Vector2(544,8),j*.17)
			var v := Vector2(-42,23 if j%2==0 else -10)
			c.draw_colored_polygon(PackedVector2Array([a,a+v*.4+Vector2(0,4),a+v,a+v*.58-Vector2(0,2)]),Color(GOLD,.20))


func _diamond(c: Control, p: Vector2, r: float) -> void:
	c.draw_colored_polygon(PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r]),GOLD)


func _draw_tab(b: Button,i: int) -> void:
	if i == _active_tab:
		b.draw_line(Vector2(38,50),Vector2(196,50),GOLD,2)
		_diamond(b,Vector2(117,50),4)


func _button(parent: Control, title: String, bounds: Rect2, action: Callable, points := 20) -> Button:
	var b := Button.new()
	b.text = title
	b.position = bounds.position
	b.size = bounds.size
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font",_serif)
	b.add_theme_font_size_override("font_size",points)
	for style in ["normal","hover","pressed","disabled","focus"]:
		b.add_theme_stylebox_override(style,StyleBoxEmpty.new())
	b.add_theme_color_override("font_color",PAPER)
	b.add_theme_color_override("font_hover_color",GOLD)
	b.add_theme_color_override("font_pressed_color",GOLD)
	b.add_theme_color_override("font_disabled_color",DIM)
	b.pressed.connect(action)
	parent.add_child(b)
	return b


func _text(parent: Control, title: String, rect: Rect2, points: int, tint: Color, align := HORIZONTAL_ALIGNMENT_LEFT, serif := true) -> Label:
	var l := Label.new()
	l.position = rect.position
	l.text = title
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if serif:
		l.add_theme_font_override("font",_serif)
	l.add_theme_font_size_override("font_size",points)
	l.add_theme_color_override("font_color",tint)
	l.size = rect.size
	parent.add_child(l)
	return l


func _art(id: String) -> TextureRect:
	var a := TextureRect.new()
	a.texture = Plates.specimen(id)
	a.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	a.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	a.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	a.material = _ink
	return a

func _clear(parent: Control) -> void:
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()


func _change_tab(index: int) -> void:
	_turn.play()
	select_tab(index)


func select_tab(index: int) -> void:
	_active_tab = clampi(index,HERBS,PATIENTS)
	for i in _tabs.size():
		_tabs[i].add_theme_color_override("font_color",GOLD if i == _active_tab else SUB)
		_tabs[i].queue_redraw()
	var key := ""
	match _active_tab:
		HERBS:
			_entries = Data.herbs(_current_category)
			key = _selected_herb_id
		SYMPTOMS:
			_entries = AlchemyDatabase.symptoms_list
			key = _selected_symptom_id
		RECIPES, PATIENTS:
			_entries = _records.duplicate()
			key = _selected_case
			if _active_tab == RECIPES:
				for i in Data.GUIDES.size():
					_entries.append({"id":"guide_%d" % i,"name":Data.GUIDES[i][0],"guide":i})
				if _guide >= 0:
					key = "guide_%d" % _guide
	_selected = 0
	for i in _entries.size():
		if _entries[i].id == key:
			_selected = i
	_page = floori(float(_selected)/_capacity())
	_list()
	_detail()


func _capacity() -> int:
	return 9 if _active_tab == HERBS else 6


func _filter(direction: int) -> void:
	var keys := Data.FILTERS.keys()
	_current_category = keys[posmod(keys.find(_current_category)+direction,keys.size())]
	_selected_herb_id = ""
	_change_tab(HERBS)


func _move(step: int) -> void:
	_choose(posmod(_selected+step,_entries.size()))


func _paginate(step: int) -> void:
	var count := ceili(float(_entries.size())/_capacity())
	_choose(posmod(_page+step,count)*_capacity())


func _choose(i: int) -> void:
	_selected = i
	var entry: Dictionary = _entries[i]
	match _active_tab:
		HERBS: _selected_herb_id = entry.id
		SYMPTOMS: _selected_symptom_id = entry.id
		PATIENTS,RECIPES:
			_guide = entry.get("guide",-1)
			if _guide < 0:
				_selected_case = entry.id
	var page := floori(float(i)/_capacity())
	if page != _page:
		_page = page
		_turn.play()
		_list()
	else:
		for b in _items:
			b.queue_redraw()
	_detail()


func _list() -> void:
	_items.clear()
	_clear(_left)
	var count := _entries.size()
	var label := ""
	match _active_tab:
		HERBS:
			label = "%s   ·   %d" % [Data.FILTERS[_current_category],count]
			_button(_left,"‹",Rect2(25,0,54,41),_filter.bind(-1),28).tooltip_text = "Filter sebelumnya  [Q]"
			_button(_left,"›",Rect2(392,0,54,41),_filter.bind(1),28).tooltip_text = "Filter berikutnya  [E]"
		SYMPTOMS: label = "Gejala   ·   %d" % count
		RECIPES: label = "Racikan   ·   Bab %d" % GameManager.current_stage
		PATIENTS:
			label = "Bab %d   ·   %d dari %d warga sembuh" % [GameManager.current_stage,GameManager.cured_patients,GameManager.total_patients]
			if GameManager.is_boss_stage:
				label = "Calon Arang   ·   Fase %d dari 3" % GameManager.boss_phase
	_text(_left,label,Rect2(50,0,371,41),19,GOLD,HORIZONTAL_ALIGNMENT_CENTER)
	if not count:
		_text(_left,"Belum ada herbal di kantong.",Rect2(0,158,471,55),19,SUB,HORIZONTAL_ALIGNMENT_CENTER)
	var first := _page*_capacity()
	for i in range(first,mini(first+_capacity(),count)):
		var j := i-first
		var h: Dictionary = _entries[i]
		var rect := Rect2(0,49+54*j,471,52)
		if _active_tab == HERBS:
			rect = Rect2((j%3)*157,46+111*floori(j/3.0),157,109)
		var b := _button(_left,"",rect,_choose.bind(i))
		b.accessibility_name = h.name
		b.draw.connect(_highlight.bind(b,i))
		b.mouse_entered.connect(b.queue_redraw)
		b.mouse_exited.connect(b.queue_redraw)
		_items.append(b)
		if _active_tab == HERBS:
			var icon := _art(h.id)
			icon.position = Vector2(30,4)
			icon.size = Vector2(97,70)
			var stock := GameManager.get_herb_count(h.id)
			if stock == 0:
				icon.modulate = Color(.78,.78,.76,.75)
			b.add_child(icon)
			_text(b,h.name,Rect2(1,76,155,27),15,PAPER,HORIZONTAL_ALIGNMENT_CENTER)
			_text(b,"×%d" % stock,Rect2(97,3,53,23),14,GOLD if stock else SUB,HORIZONTAL_ALIGNMENT_RIGHT,false)
		else:
			var status := ""
			if _active_tab == SYMPTOMS:
				for r in _records:
					if h.id in r.symptoms:
						status = "Pasien aktif"
			elif h.has("guide"):
				status = "Panduan"
			else:
				status = h.status if _active_tab == PATIENTS or h.known else "Terkunci"
			var points := 19
			while points > 14 and _serif.get_string_size(h.name,HORIZONTAL_ALIGNMENT_LEFT,-1,points).x > 290:
				points -= 1
			_text(b,h.name,Rect2(22,0,290,52),points,PAPER)
			_text(b,status,Rect2(319,0,140,52),14,DIM if status in ["Terkunci","Belum diperiksa","Panduan"] else GOLD,HORIZONTAL_ALIGNMENT_RIGHT,false)
	var pages := ceili(float(count)/_capacity())
	if pages > 1:
		_button(_left,"‹",Rect2(125,379,60,41),_paginate.bind(-1),26)
		_button(_left,"›",Rect2(286,379,60,41),_paginate.bind(1),26)
		_text(_left,"%02d   /   %02d" % [_page+1,pages],Rect2(185,380,101,40),15,GOLD,HORIZONTAL_ALIGNMENT_CENTER,false)
	elif _active_tab == HERBS:
		_text(_left,"Q / E   Ganti filter",Rect2(0,380,471,40),14,SUB,HORIZONTAL_ALIGNMENT_CENTER,false)


func _highlight(b: Button, index: int) -> void:
	if index == _selected or b.is_hovered():
		b.draw_rect(Rect2(1,1,b.size.x-2,b.size.y-2), Color(GOLD,.105 if index == _selected else .052))
	if index == _selected:
		_diamond(b,Vector2(8,b.size.y/2),4)


func _line(caption: String, points := 17, tint := PAPER, serif := false, parent: Container = _body) -> Label:
	var l := Label.new()
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.text = caption.replace("�","–")
	if serif:
		l.add_theme_font_override("font",_serif)
	l.add_theme_font_size_override("font_size",points)
	l.add_theme_color_override("font_color",tint)
	l.add_theme_constant_override("line_spacing",1)
	parent.add_child(l)
	return l


func _section(title: String, desc: String) -> void:
	_line(title,20,GOLD,true)
	_line(desc)


func _detail() -> void:
	_clear(_body)
	_scroll.scroll_vertical = 0
	if _entries.is_empty():
		_line("Kantong kosong",29,GOLD,true)
		_line("Pilih filter Herbal di Bab Ini untuk mencari lokasi tumbuh. Tekan E di dekat tanaman untuk memetiknya.")
		return
	var entry: Dictionary = _entries[_selected]
	match _active_tab:
		HERBS: _herb(entry)
		SYMPTOMS: _symptom(entry)
		PATIENTS,RECIPES:
			if entry.has("guide"):
				_line(entry.name,28,GOLD,true)
				_line(Data.GUIDES[entry.guide][1])
			else:
				_patient(entry)
	if _flip:
		_flip.kill()
	_body.modulate.a = .3
	_flip = create_tween()
	_flip.tween_property(_body,"modulate:a",1.0,.14)


func _herb(h: Dictionary) -> void:
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation",16)
	_body.add_child(header)
	var icon := _art(h.id)
	icon.custom_minimum_size = Vector2(144,144)
	header.add_child(icon)
	var names := VBoxContainer.new()
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.alignment = BoxContainer.ALIGNMENT_CENTER
	header.add_child(names)
	_line(h.name,29,GOLD,true,names)
	_line(h.latin_name,18,PAPER,false,names).add_theme_font_override("font",_italic)
	_line("%s   ·   %s" % [h.local_name,String(h.rarity).capitalize()],16,SUB,false,names)
	_line(AlchemyDatabase.get_category_label(h.category),15,SUB,false,names)
	var stock := "Stok di kantong   ×%d" % GameManager.get_herb_count(h.id)
	if Data.in_chapter(h):
		stock += "     ·     Tumbuh di Bab %d" % GameManager.current_stage
	_line(stock,17,GOLD)
	if "toksik" in h.effect_tags:
		_line("Peringatan bahan toksik",20,WARN,true)
		_line(Data.GUIDES[2][1])
	_section("Lokasi tumbuh",h.location_label)
	_line("Khasiat dalam permainan",20,GOLD,true)
	for tag in h.effect_tags:
		var info := AlchemyDatabase.get_tag_info(tag)
		_line(info.label+"  ·  "+info.description,16)
	_section("Catatan Usada",h.educational_note)
	_line("Keterangan dalam permainan ini bukan panduan pengobatan.",14,SUB)


func _link(caption: String, action: Callable) -> void:
	var b := _button(_body,caption+"   ›",Rect2(),action,18)
	b.custom_minimum_size.y = 40
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_color_override("font_color",GOLD)


func _open_recipe(id: String) -> void:
	_selected_case = id
	_guide = -1
	_change_tab(RECIPES)


func _open_herb(id: String) -> void:
	_selected_herb_id = id
	_current_category = "all"
	_change_tab(HERBS)


func _symptom(s: Dictionary) -> void:
	_line(s.name,28,GOLD,true)
	_line("%s   ·   Mulai Bab %d" % [String(s.severity).capitalize(),s.min_stage],15,SUB)
	_line(s.description)
	_section("Efek untuk gejala ini",Data.effects([s.id]))
	for r in _records:
		if s.id in r.symptoms:
			_section("Diagnosis lengkap  ·  "+r.name,Data.effects(r.symptoms))
			_line("Contoh ramuan  ·  "+Data.Cases.formula(r.options[0]),16,SUB)
			_line(Data.missing(r.options[0]),16,GOLD)
			_link("Lihat racikan",_open_recipe.bind(r.id))
	_section("Petunjuk Usada",s.hint_text)
	_line("Herbal terkait",20,GOLD,true)
	for h in AlchemyDatabase.herbs_list:
		for tag in s.required_tags:
			if tag in h.effect_tags:
				_link("%s   ×%d" % [h.name,GameManager.get_herb_count(h.id)],_open_herb.bind(h.id))
				break


func _patient(r: Dictionary) -> void:
	_line(r.name,29,GOLD,true)
	_line("Bab %d   ·   %s" % [GameManager.current_stage,r.status],16,SUB)
	if not r.known:
		_line("Racikan akan terbuka saat fase ini dimulai." if GameManager.is_boss_stage else "Periksa warga ini dengan Tabib Wira menggunakan E untuk membuka diagnosis dan panduan racikan.")
		return
	if r.done:
		_line("Fase telah dilewati." if GameManager.is_boss_stage else "Warga ini sudah sembuh dan tidak membutuhkan ramuan lagi.")
	else:
		var names := PackedStringArray()
		for id in r.symptoms:
			names.append(AlchemyDatabase.get_symptom_name(id))
		_section("Gejala aktif","   +   ".join(names))
		_section("Efek yang dibutuhkan",Data.effects(r.symptoms))
	if _active_tab == PATIENTS:
		_link("Lihat panduan racikan",_open_recipe.bind(r.id))
		return
	_line("Pilihan ramuan sebelumnya" if r.done else "Pilih satu ramuan di Kuali",20,GOLD,true)
	for option in r.options:
		_formula(option,r)


func _formula(ids: Array, patient: Dictionary) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",6)
	_body.add_child(row)
	for i in ids.size():
		if i:
			var plus := _line("+",18,DIM,true,row)
			plus.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var id: String = ids[i]
		var b := _button(row,"",Rect2(),_open_herb.bind(id))
		b.custom_minimum_size.y = 106
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.tooltip_text = "Lihat lokasi dan khasiat"
		var art := _art(id)
		art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		art.offset_bottom = -36
		b.add_child(art)
		var l := _text(b,"%s  ×%d" % [AlchemyDatabase.get_herb_name(id),GameManager.get_herb_count(id)],Rect2(),14,PAPER,HORIZONTAL_ALIGNMENT_CENTER)
		l.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		l.offset_top = -35
		l.offset_bottom = 0
	if not patient.done:
		var status := Data.missing(ids)
		_line(status,16,GOLD if GameManager.can_consume_herbs(ids) else SUB)

