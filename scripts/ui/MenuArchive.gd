extends RefCounted
## Read-only main menu reference. Does not enter the gameplay modal system.
const Plates = preload("res://scripts/ui/HerbalPlates.gd")
const TABS := ["Herbal", "Gejala", "Racikan"]
const CATEGORIES := ["all","empon_empon","daun_berkhasiat","akar_batang_kulit","rempah_biji","bunga_buah_sakral","toksik"]
const FILTERS := ["Semua Herbal","Empon-Empon","Daun","Akar & Kayu","Rempah & Biji","Bunga & Sakral","Herbal Toksik"]
const Cases = preload("res://scripts/ui/ArchiveCases.gd")
const GUIDES := ["Dasar Peracikan", "Mengatasi Beberapa Gejala", "Bahan Toksik dan Penawar"]
const W := 588
const GOLD := Color("#efcd8b")
const TEXT := Color("#f3e9d6")
const SUB := Color("#c6bda9")
var host
var tab := 0
var category := 0
var first := 0
var detail := -1
var entries: Array
var items: Array[Button] = []
var tabs: Array[Button] = []
var arrows: Array[Button] = []
var filters: Array[Button] = []
var scroll: ScrollContainer
var content: VBoxContainer
var _paper := AudioStreamPlayer.new()
var _italic := SystemFont.new()
var _selection := 0
var _ink := ShaderMaterial.new()


func setup(panel: Control) -> void:
	host = panel
	_ink.shader = preload("res://scripts/ui/HerbalInk.gdshader")
	_paper.stream = preload("res://assets/audio/stage01/lontar.wav")
	_paper.volume_db = -8
	_paper.bus = &"SFX"
	host.add_child(_paper)
	_italic.font_names = PackedStringArray(["Georgia","Liberation Serif","Times New Roman","serif"])
	_italic.font_italic = true


func begin() -> void:
	tab = 0
	category = 0
	_reset()
	_paper.play()


func _reset() -> void:
	detail = -1
	first = 0
	_selection = 0
	match tab:
		0:
			if CATEGORIES[category] == "toksik":
				entries = AlchemyDatabase.herbs_list.filter(func(h): return "toksik" in h.effect_tags)
			else:
				entries = AlchemyDatabase.get_herbs_by_category(CATEGORIES[category])
		1: entries = AlchemyDatabase.get_all_symptoms()
		2:
			entries = GUIDES.duplicate()
			for entry in Cases.ALL:
				entries.append(Cases.title(entry))


func _refresh() -> void:
	_paper.play()
	host._render()


func switch_tab(index: int) -> void:
	tab = index
	_reset()
	_refresh()


func filter_by(direction: int) -> void:
	category = posmod(category + direction, FILTERS.size())
	_reset()
	_refresh()


func choose(index: int) -> void:
	detail = index
	_refresh()


func to_list() -> void:
	_selection = detail - first
	detail = -1
	_refresh()


func _capacity() -> int:
	return 9 if tab == 0 else 6


func turn(direction: int) -> void:
	var per := _capacity()
	if detail >= 0:
		detail = posmod(detail+direction, entries.size())
		first = detail - detail%per
	else:
		var count := ceili(float(entries.size()) / per)
		first = posmod(roundi(float(first)/per)+direction, count)*per
		_selection = 0
	_refresh()


func _button(title: String, bounds: Rect2, action: Callable, points := 19) -> Button:
	var b: Button = host._button(title, bounds, action)
	b.pressed.disconnect(host.clicked.emit)
	b.add_theme_font_size_override("font_size", points)
	host.rows.append(b)
	return b


func render() -> int:
	tabs.clear()
	items.clear()
	arrows.clear()
	filters.clear()
	host._title("Lontar Usada")
	if detail >= 0:
		_read()
		_pager(detail+1,entries.size())
		return 0
	for i in TABS.size():
		var b := _button(TABS[i],Rect2(196*i,108,196,42),switch_tab.bind(i),21)
		b.draw.connect(_tab_ink.bind(b,i))
		if i == tab:
			b.add_theme_color_override("font_color",GOLD)
		tabs.append(b)
	if tab == 0:
		filters.append(_button("‹",Rect2(108,152,50,36),filter_by.bind(-1),27))
		host._label("%s   ·   %d" % [FILTERS[category],entries.size()],Rect2(158,152,272,36),16,SUB,false,HORIZONTAL_ALIGNMENT_CENTER)
		filters.append(_button("›",Rect2(430,152,50,36),filter_by.bind(1),27))
	var start: int = host.rows.size()
	for i in mini(_capacity(),entries.size()-first):
		if tab == 0:
			_tile(i,entries[first+i])
		else:
			_list_item(i,entries[first+i].name if tab == 1 else entries[first+i])
	_pager(roundi(float(first)/_capacity())+1,ceili(float(entries.size())/_capacity()))
	return start + _selection


func _tab_ink(b: Button, i: int) -> void:
	if i == tab:
		b.draw_line(Vector2(55,41),Vector2(141,41),host.DIM,1.0)
	if b.has_focus():
		host._diamond(b,Vector2(28,22),4,GOLD)


func _tile(i: int, herb: Dictionary) -> void:
	var b := _button("",Rect2(196*(i%3),191+123*floori(i/3.0),196,120),choose.bind(first+i))
	b.accessibility_name = herb.name
	items.append(b)
	var art := _illustration(herb.id)
	art.position = Vector2(22,4)
	art.size = Vector2(152,85)
	art.pivot_offset = art.size/2
	b.add_child(art)
	var caption: Label = host._label(herb.name,Rect2(2,90,192,29),17,TEXT,true,HORIZONTAL_ALIGNMENT_CENTER,b)
	b.draw.connect(_tile_ink.bind(b))
	b.focus_entered.connect(_hover.bind(art,caption,true))
	b.focus_exited.connect(_hover.bind(art,caption,false))


func _tile_ink(b: Button) -> void:
	if b.has_focus():
		for r in range(8,68,4):
			b.draw_circle(Vector2(98,51),r, Color(GOLD,.013))
		host._diamond(b,Vector2(98,119),3,GOLD)


func _hover(art: TextureRect, caption: Label, active: bool) -> void:
	caption.add_theme_color_override("font_color",GOLD if active else TEXT)
	if art.is_visible_in_tree():
		art.create_tween().tween_property(art,"scale",Vector2.ONE * (1.055 if active else 1.0),.13)


func _illustration(id: String) -> TextureRect:
	var art := TextureRect.new()
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	art.texture = Plates.specimen(id)
	art.material = _ink
	return art


func _list_item(i: int, title: String) -> void:
	var b := _button("",Rect2(0,170+i*63,W,60),choose.bind(first+i))
	b.accessibility_name = title
	b.draw.connect(host._highlight.bind(b))
	host._label("%02d" % (first+i+1),Rect2(16,0,56,60),18,host.DIM,true,HORIZONTAL_ALIGNMENT_LEFT,b)
	host._label(title,Rect2(78,0,456,60),22,TEXT,true,HORIZONTAL_ALIGNMENT_LEFT,b)
	host._label("›",Rect2(539,0,40,58),28,GOLD,true,HORIZONTAL_ALIGNMENT_CENTER,b)
	items.append(b)


func _pager(number: int, count: int) -> void:
	if detail < 0:
		host._label("Esc   Kembali", Rect2(0,577,160,46),15,SUB)
	else:
		var back := _button("‹   Daftar "+TABS[tab],Rect2(0,577,195,46),to_list,18)
		back.alignment = HORIZONTAL_ALIGNMENT_LEFT
	if count > 1:
		arrows.append(_button("‹",Rect2(198,577,50,46),turn.bind(-1),29))
		arrows.append(_button("›",Rect2(340,577,50,46),turn.bind(1),29))
		arrows[0].tooltip_text = "Sebelumnya (Page Up)"
		arrows[1].tooltip_text = "Berikutnya (Page Down)"
	host._label("%02d  /  %02d" % [number,count],Rect2(248,578,92,46),16,GOLD,false,HORIZONTAL_ALIGNMENT_CENTER)
	host._label("↑ ↓   Gulir" if detail >= 0 else "Enter   Pilih",Rect2(398,577,190,46),15,SUB,false,HORIZONTAL_ALIGNMENT_RIGHT)


func link_focus() -> void:
	var bands := []
	if detail < 0:
		bands.append(tabs)
		if filters:
			bands.append(filters)
		var cols := 3 if tab == 0 else 1
		for i in range(0,items.size(),cols):
			bands.append(items.slice(i,i+cols))
		if arrows:
			bands.append(arrows)
	else:
		bands.append(host.rows)
	for i in bands.size():
		var row: Array = bands[i]
		var above: Array = bands[i-1]
		var below: Array = bands[(i+1)%bands.size()]
		for j in row.size():
			row[j].focus_neighbor_top = above[mini(j,above.size()-1)].get_path()
			row[j].focus_neighbor_bottom = below[mini(j,below.size()-1)].get_path()
			row[j].focus_neighbor_left = row[j-1].get_path()
			row[j].focus_neighbor_right = row[(j+1)%row.size()].get_path()


func handle_key(e: InputEvent) -> bool:
	if not (e is InputEventKey and e.pressed):
		return false
	if e.keycode in [KEY_PAGEUP,KEY_PAGEDOWN]:
		turn(-1 if e.keycode == KEY_PAGEUP else 1)
		return true
	if detail >= 0 and e.keycode in [KEY_UP,KEY_DOWN,KEY_HOME,KEY_END]:
		match e.keycode:
			KEY_UP: scroll.scroll_vertical -= 52
			KEY_DOWN: scroll.scroll_vertical += 52
			KEY_HOME: scroll.scroll_vertical = 0
			KEY_END: scroll.scroll_vertical = int(scroll.get_v_scroll_bar().max_value)
		return true
	return false


func _read() -> void:
	scroll = ScrollContainer.new()
	scroll.position = Vector2(0,119)
	scroll.size = Vector2(W,430)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.get_v_scroll_bar().focus_mode = Control.FOCUS_NONE
	scroll.get_v_scroll_bar().modulate = GOLD
	host._body.add_child(scroll)
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_right",15)
	margin.add_theme_constant_override("margin_bottom",4)
	scroll.add_child(margin)
	content = VBoxContainer.new()
	content.add_theme_constant_override("separation",7)
	margin.add_child(content)
	match tab:
		0: _herb(entries[detail])
		1: _symptom(entries[detail])
		2: _recipe()


func _line(text: String, points := 17, color := TEXT, serif := false, parent: VBoxContainer = content) -> Label:
	var l := Label.new()
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.text = text.replace("�","–")
	l.add_theme_font_size_override("font_size",points)
	l.add_theme_color_override("font_color",color)
	l.add_theme_constant_override("line_spacing",1)
	if serif:
		l.add_theme_font_override("font",host._font)
	parent.add_child(l)
	return l


func _section(title: String, body: String) -> void:
	var space := Control.new()
	space.custom_minimum_size.y = 2
	content.add_child(space)
	_line(title,20,GOLD,true)
	_line(body)


func _tags(ids: Array) -> String:
	var titles := PackedStringArray()
	for id in ids:
		titles.append(AlchemyDatabase.get_tag_label(id))
	return "   ·   ".join(titles)


func _herb(h: Dictionary) -> void:
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation",24)
	content.add_child(header)
	var art := _illustration(h.id)
	art.custom_minimum_size = Vector2(158,158)
	header.add_child(art)
	var heading := VBoxContainer.new()
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.alignment = BoxContainer.ALIGNMENT_CENTER
	header.add_child(heading)
	_line(h.name,28,GOLD,true,heading)
	_line(h.latin_name,18,TEXT,false,heading).add_theme_font_override("font",_italic)
	_line(h.local_name + "   ·   " + String(h.rarity).capitalize(),16,SUB,false,heading)
	_line(AlchemyDatabase.get_category_label(h.category),16,SUB,false,heading)
	if "toksik" in h.effect_tags:
		_section("Peringatan bahan toksik","Dalam permainan, tambahkan herbal berefek Penawar Racun. Tanpanya racikan gagal, wabah naik 5 poin dan skor berkurang 50.")
	_section("Khasiat dalam permainan",_tags(h.effect_tags))
	_section("Lokasi tumbuh",h.location_label)
	if not "toksik" in h.effect_tags:
		_section("Catatan Usada",h.educational_note)
	_line("Informasi untuk permainan. Jangan gunakan sebagai petunjuk pengobatan.",14,SUB)


func _symptom(s: Dictionary) -> void:
	_line(s.name,28,GOLD,true)
	_line(s.description)
	_line("Diagnosis lengkap dalam permainan",20,GOLD,true)
	_line("Cari nama pasien atau fase yang sesuai. Setiap contoh di bawah memenuhi seluruh efek diagnosis awal.",16,SUB)
	for entry in Cases.ALL:
		if s.id in entry.symptoms:
			_section(Cases.title(entry), _tags(Cases.effects(entry)))
			_line("Ramuan  ·  " + Cases.formula(entry.options[0]),17,SUB,true)
	_line("Buka tab Racikan untuk melihat gejala dan pilihan bahan lainnya.",15,SUB)


func _case_detail(entry: Dictionary) -> void:
	var symptoms := PackedStringArray()
	for id in entry.symptoms:
		symptoms.append(AlchemyDatabase.get_symptom_name(id))
	_section("Gejala awal", "  +  ".join(symptoms))
	_section("Semua efek yang dibutuhkan", _tags(Cases.effects(entry)))
	_line("Pilih satu ramuan",20,GOLD,true)
	for i in entry.options.size():
		_line("%d.   %s" % [i+1,Cases.formula(entry.options[i])])
	_line("Setiap pilihan memenuhi seluruh efek di atas. Jika pasien sudah pulih sebagian, ikuti gejala yang tersisa di catatan diagnosis.",15,SUB)


func _recipe() -> void:
	_line(entries[detail],28,GOLD,true)
	if detail >= GUIDES.size():
		_case_detail(Cases.ALL[detail-GUIDES.size()])
		return
	_line("Panduan mekanisme permainan",15,SUB)
	match detail:
		0:
			_section("Kenali gejalanya","Sebagai Wira, dekati warga dan tekan E. Buka tab Racikan dan cari nama warga. Satu ramuan dapat memenuhi beberapa efek sekaligus.")
			_section("Pilih bahan","Tekan R untuk membuka kuali. Pilih dua atau tiga herbal dengan efek yang sesuai. Bahan toksik memerlukan Penawar Racun.")
			_section("Berikan ramuan","Pilih botol yang sudah diracik. Dekati pasien dan tekan E. Wira dapat membawa hingga tiga botol sekaligus.")
		1:
			_section("Gabungkan kebutuhan pasien","Jika pasien memiliki beberapa gejala, kumpulkan semua efek yang dibutuhkan. Satu herbal bisa menyumbang lebih dari satu efek.")
			_section("Pilih kombinasi","Bandingkan khasiat tiap bahan. Usahakan semua efek terpenuhi tanpa memasukkan bahan yang tidak diperlukan.")
			_section("Periksa racun","Jika satu bahan memiliki efek Toksik, sertakan Penawar Racun di antara dua atau tiga bahan tersebut.")
		2:
			_section("Kenali efek Toksik","Periksa efek setiap bahan sebelum meracik. Jika ada bahan Toksik, satu dari dua atau tiga bahan harus memiliki efek Penawar Racun.")
			_section("Periksa diagnosis lengkap","Penawar Racun tidak otomatis memenuhi kebutuhan lain. Pastikan seluruh efek untuk pasien juga ada dalam ramuan.")
			_section("Jika racikan gagal","Tanpa penawar, bahan terbuang, wabah naik 5 poin dan skor berkurang 50.")
			_line("Aturan ini hanya berlaku dalam permainan.",15,SUB)
