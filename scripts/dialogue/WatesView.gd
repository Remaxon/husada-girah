extends CanvasLayer
## Same 1280 × 720 design space as the field book. Portrait files are the approved A masters.
const INK := Color("#081916")
const GOLD := Color("#efcd8b")
const PAPER := Color("#f3e9d6")
const DIM := Color("#c9c5ae")
const MATCH := Color("#b1e5ad")
const PATH := "res://assets/dialogue/wates/"
const SENDANG_PATH := "res://assets/dialogue/sendang/"
const SENDANG_ACTORS := ["patient_s2_4", "patient_s2_5"]
const GIRAH_PATH := "res://assets/dialogue/girah/"
const GIRAH_ACTORS := ["ratna"]
const DURGA_PATH := "res://assets/dialogue/durga/"
const DURGA_ACTORS := ["calon_arang"]
const NAMES := {"wira":"Tabib Wira", "bahula":"Mpu Bahula", "patient_1":"Pak Kartono",
	"patient_2":"Mbok Sari", "patient_3":"Nyi Warni", "patient_4":"Kang Jaka",
	"patient_s2_4":"Mbok Ranti", "patient_s2_5":"Ki Jaya",
	"ratna":"Ratna Manggali", "calon_arang":"Calon Arang"}
const SICK := {"patient_1":"lemah", "patient_2":"sakit", "patient_3":"menggigil", "patient_4":"ketakutan",
	"patient_s2_4":"sakit", "patient_s2_5":"sakit"}
const BASE := Vector2(1280,720)
var canvas := Control.new()
var backdrop := ShaderMaterial.new()
var speech := Control.new()
var sheet := Control.new()
var subtitle := Control.new()
var body := RichTextLabel.new()
var speaker: Label
var more: Label
var progress := ColorRect.new()
var knock := AudioStreamPlayer.new()
var portraits := []
var actions := {}
var text_clock := 0.0
var raw := ""
var _serif := SystemFont.new()
var _sans := SystemFont.new()
var _shade_tween: Tween
var bg := ColorRect.new()
var border := Control.new()
var _caption: Label
var _caption_art: TextureRect
var _advance_key: Label
var _textures := {}
var typing_rate := 1.
var typing_sound := true


func _place(parent: Node, control: Control, rect: Rect2) -> void:
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	control.position = rect.position
	control.size = rect.size
	parent.add_child(control)


func _label(parent: Node, rect: Rect2, value: String, pts: int, color := PAPER, title := false, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font",_serif if title else _sans)
	l.add_theme_color_override("font_color",color)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.horizontal_alignment = align
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.clip_text = true
	l.set_meta("box",rect)
	l.text = value
	_place(parent,l,rect)
	var font := l.get_theme_font("font")
	while pts > 14 and font.get_multiline_string_size(value,align,rect.size.x-3,pts).y > rect.size.y-2:
		pts -= 1
	l.add_theme_font_size_override("font_size",pts)
	return l


func _art(parent: Node, rect: Rect2) -> TextureRect:
	var a := TextureRect.new()
	a.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	a.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	a.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_place(parent,a,rect)
	return a


func _texture(actor: String, expression: String) -> Texture2D:
	var base := SENDANG_PATH if actor in SENDANG_ACTORS else (GIRAH_PATH if actor in GIRAH_ACTORS else (DURGA_PATH if actor in DURGA_ACTORS else PATH))
	var file := base+actor+"_"+expression+".png"
	# Keep recent expressions warm without loading every portrait on entering the stage.
	if not _textures.has(file):
		if not ResourceLoader.exists(file):
			return null
		if _textures.size() >= 10:
			_textures.erase(_textures.keys()[0])
		_textures[file] = load(file)
	return _textures[file]


func _ready() -> void:
	layer = 40
	hide()
	_serif.font_names = PackedStringArray(["Georgia","Liberation Serif","serif"])
	_sans.font_names = PackedStringArray(["Segoe UI Semibold","Segoe UI","Liberation Sans","sans-serif"])
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.shader = preload("res://scripts/dialogue/WatesBackdrop.gdshader")
	bg.material = backdrop
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	_place(self,canvas,Rect2(Vector2.ZERO,BASE))
	_place(canvas,speech,Rect2(Vector2.ZERO,BASE))
	for x in [62,866]:
		var actor := Control.new()
		_place(speech,actor,Rect2(x,52,352,528))
		actor.pivot_offset = Vector2(176,460)
		var rect := Rect2(Vector2.ZERO,actor.size)
		portraits.append({"root":actor,"old":_art(actor,rect),"now":_art(actor,rect),"tween":null})
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0,.49,.56,.65,.71,.77,1])
	gradient.colors = PackedColorArray([Color(INK,0),Color(INK,0),Color(INK,.1),Color(INK,.75),Color(INK,.94),INK,Color("#050f0d")])
	var fill := GradientTexture2D.new()
	fill.gradient = gradient
	fill.fill_to = Vector2.DOWN
	fill.height = 720
	fill.width = 4
	var fade := _art(speech,Rect2(Vector2.ZERO,BASE))
	fade.stretch_mode = TextureRect.STRETCH_SCALE
	fade.texture = fill
	speaker = _label(speech,Rect2(102,458,450,54),"",32,GOLD,true)
	_place(speech,border,Rect2(Vector2.ZERO,BASE))
	border.draw.connect(_paint.bind(border))
	body.bbcode_enabled = true
	body.scroll_active = false
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	body.add_theme_font_override("normal_font",_sans)
	body.add_theme_font_size_override("normal_font_size",22)
	body.add_theme_color_override("default_color",PAPER)
	body.add_theme_constant_override("line_separation",3)
	_place(speech,body,Rect2(102,540,1076,104))
	_key(102,42,"Esc")
	_label(speech,Rect2(155,650,280,40),"Tahan untuk lewati",16,DIM)
	_advance_key = _key(928,34,"E")
	more = _label(speech,Rect2(974,649,188,42),"Lanjutkan",18,PAPER,false,HORIZONTAL_ALIGNMENT_RIGHT)
	progress.color = GOLD
	_place(speech,progress,Rect2(102,684,0,3))
	_place(canvas,sheet,Rect2(128,83,1024,554))
	sheet.draw.connect(_frame.bind(sheet))
	_place(self,subtitle,Rect2(0,0,780,112))
	subtitle.draw.connect(_frame.bind(subtitle))
	_caption_art = _art(subtitle,Rect2(12,4,69,104))
	_label(subtitle,Rect2(96,6,540,29),"Mpu Bahula",19,GOLD,true)
	_caption = _label(subtitle,Rect2(96,35,663,70),"",17)
	subtitle.hide()
	knock.bus = &"SFX"
	knock.stream = _wood()
	knock.volume_db = -22
	add_child(knock)
	get_viewport().size_changed.connect(_fit)
	_fit()


func _fit() -> void:
	var screen := get_viewport().get_visible_rect().size
	var ratio := minf(screen.x/BASE.x, screen.y/BASE.y)
	canvas.scale = Vector2.ONE*ratio
	canvas.position = (screen-BASE*ratio)*.5
	subtitle.scale = canvas.scale
	subtitle.position = canvas.position+Vector2(250,465)*ratio


func _wood() -> AudioStreamWAV:
	var sound := AudioStreamWAV.new()
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	sound.mix_rate = 22050
	var samples := PackedByteArray()
	samples.resize(2206)
	for i in 1103:
		var t := i/22050.0
		var hit := sin(TAU*543*t)+.4*sin(TAU*1176*t)+.55*sin(TAU*280*t)
		samples.encode_s16(i*2,roundi(15000*hit*exp(-110*t)*minf(1,t*900)))
	sound.data = samples
	return sound


func _key(x: int, width: int, value: String) -> Label:
	var box := StyleBoxFlat.new()
	box.bg_color = Color("#19231c")
	box.border_color = Color(GOLD,.66)
	box.set_border_width_all(1)
	box.set_corner_radius_all(4)
	var l := _label(speech,Rect2(x,655,width,30),value,15,GOLD,false,HORIZONTAL_ALIGNMENT_CENTER)
	l.add_theme_stylebox_override("normal",box)
	return l


func _frame(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO,c.size),Color("#0c1c17f9"))
	c.draw_rect(Rect2(Vector2.ZERO,c.size),Color(GOLD,.56),false,1.5)
	for x in [8,c.size.x-8]:
		for y in [8,c.size.y-8]:
			var p := Vector2(x,y)
			c.draw_line(p,p+Vector2(26*signf(c.size.x*.5-x),0),GOLD)
			c.draw_line(p,p+Vector2(0,18*signf(c.size.y*.5-y)),GOLD)


func _paint(c: Control) -> void:
	var start := Vector2(120+_serif.get_string_size(speaker.text,HORIZONTAL_ALIGNMENT_LEFT,-1,32).x,499)
	c.draw_line(start,start+Vector2(95,-27),Color(GOLD,.65),1.2,true)
	for i in 7:
		var p := start+Vector2(12+i*10,-3-i*3)
		var v := Vector2(29,-13 if i%2==0 else 6)
		c.draw_colored_polygon(PackedVector2Array([p,p+v*.42+Vector2(0,2),p+v,p+v*.56-Vector2(0,2)]),Color(GOLD,.7))
	for direction in [-1,1]:
		c.draw_line(Vector2(640+direction*48,521),Vector2(640+direction*528,521),Color(GOLD,.55))
		c.draw_line(Vector2(640+direction*8,521),Vector2(640+direction*39,521),GOLD,1.2,true)
	c.draw_polyline(PackedVector2Array([Vector2(640,513),Vector2(648,521),Vector2(640,529),Vector2(632,521),Vector2(640,513)]),GOLD,1.4,true)
	for x in [104,625,655,1176]:
		var r := 3 if x in [104,1176] else 2
		c.draw_colored_polygon(PackedVector2Array([Vector2(x-r,521),Vector2(x,521-r),Vector2(x+r,521),Vector2(x,521+r)]),GOLD)
	c.draw_colored_polygon(PackedVector2Array([Vector2(1166,667),Vector2(1180,667),Vector2(1173,675)]),GOLD)


func portrait(side: int, actor: String, expression: String, lit: bool) -> void:
	var p: Dictionary = portraits[side]
	var root: Control = p.root
	var now: TextureRect = p.now
	var old: TextureRect = p.old
	root.visible = not actor.is_empty()
	if not root.visible:
		now.texture = null
		return
	var tex := _texture(actor,expression)
	if tex == null:
		root.visible = false
		now.texture = null
		return
	if p.tween:
		p.tween.kill()
	var change: bool = now.texture != null and now.texture != tex and p.get("actor","")==actor
	old.texture = now.texture if change else null
	old.flip_h = now.flip_h
	old.modulate.a = 1.
	now.texture = tex
	now.flip_h = actor in ["bahula", "ratna"] and side==0
	now.modulate.a = 0. if change else 1.
	p.actor = actor
	p.tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	if change:
		p.tween.tween_property(old,"modulate:a",0.,.15)
		p.tween.tween_property(now,"modulate:a",1.,.15)
	p.tween.tween_property(root,"modulate",Color.WHITE if lit else Color(.63,.64,.64),.2)
	p.tween.tween_property(root,"scale",Vector2.ONE if lit else Vector2(.97,.97),.2)


func set_line(row: Array, left: String, right: String, faces: Dictionary, action: String) -> void:
	speech.show()
	sheet.hide()
	actions.clear()
	portrait(0,left,faces.get(left,"normal"),row[0]==left)
	portrait(1,right,faces.get(right,"normal"),row[0]==right)
	speaker.text = NAMES[row[0]]
	border.queue_redraw()
	more.text = action
	var width := _sans.get_string_size(action,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
	_advance_key.position.x = more.position.x+more.size.x-width-_advance_key.size.x-12
	body.text = row[2]
	var pts := 22
	body.add_theme_font_size_override("normal_font_size",pts)
	while body.get_content_height() > body.size.y and pts > 16:
		pts -= 1
		body.add_theme_font_size_override("normal_font_size",pts)
	raw = body.get_parsed_text()
	body.visible_characters = 0
	text_clock = 0.


func type_line(delta: float) -> void:
	text_clock -= delta*typing_rate
	while text_clock <= 0 and body.visible_characters < raw.length():
		var i := body.visible_characters
		var c := raw[i]
		body.visible_characters = i+1
		text_clock += .135 if c in ".!?…" else (.07 if c in ",;" else .022)
		if typing_sound and i%5 == 1 and c != " ":
			knock.pitch_scale = 1.0 + .025*sin(i)
			knock.play()


func fade_in() -> void:
	show()
	canvas.show()
	bg.show()
	canvas.modulate.a = 0
	backdrop.set_shader_parameter("focus",0.)
	if _shade_tween:
		_shade_tween.kill()
	_shade_tween = create_tween().set_parallel()
	_shade_tween.tween_property(canvas,"modulate:a",1.,.32)
	_shade_tween.tween_property(backdrop,"shader_parameter/focus",1.,.34)


func caption(row: Array) -> void:
	_caption.text = row[2].replace("[color=#efcd8b]","").replace("[/color]","")
	_caption_art.texture = _texture("bahula",row[1])
	_caption_art.flip_h = true
	subtitle.show()


func card(title: String) -> void:
	speech.hide()
	sheet.show()
	actions.clear()
	for child in sheet.get_children():
		sheet.remove_child(child)
		child.queue_free()
	_label(sheet,Rect2(44,25,660,52),title,33,GOLD,true)
	_label(sheet,Rect2(701,32,211,38),"W A B A H   D I J E D A",14,GOLD,false,HORIZONTAL_ALIGNMENT_RIGHT)
	option("close",Rect2(930,24,55,48),"×")
	for y in [87,455]:
		var line := ColorRect.new()
		line.color = Color(GOLD,.4)
		_place(sheet,line,Rect2(44,y,936,1))


func option(id: String, rect: Rect2, value: String, primary := false) -> void:
	var l := _label(sheet,rect,value,18,GOLD if not primary else PAPER,false,HORIZONTAL_ALIGNMENT_CENTER)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("#28513d") if primary else Color("#18271f")
	bg.set_border_width_all(1)
	bg.set_corner_radius_all(4)
	bg.border_color = Color(GOLD,.56)
	l.add_theme_stylebox_override("normal",bg)
	actions[id] = l


func hit(point: Vector2) -> String:
	for id in actions:
		var l: Label = actions[id]
		if l.get_global_rect().has_point(point):
			return id
	return ""


func patient_card(patient: Node, bottle: int, note: String) -> void:
	var ready := GameManager.ready_potions
	var choosing := bottle >= 0 and bottle < ready.size()
	card("Konfirmasi Pengobatan" if choosing else "Hasil Pemeriksaan")
	var id: String = patient.patient_id
	var has_portrait: bool = SICK.has(id)
	var x0: int = 302 if has_portrait else 56
	var full_w: int = 660 if has_portrait else 912
	var sym_w: int = 330 if has_portrait else 420
	var eff_x: int = 652 if has_portrait else 500
	var eff_w: int = 310 if has_portrait else 468
	if has_portrait:
		var pic := _art(sheet,Rect2(45,105,226,338))
		pic.texture = _texture(id,"penuh_harap" if choosing and id in ["patient_2","patient_3"] else SICK[id])
	_label(sheet,Rect2(x0,100,650 if has_portrait else 912,42),patient.patient_name,29,GOLD,true)
	_label(sheet,Rect2(x0,148,300 if has_portrait else 420,31),"Gejala aktif",18,DIM)
	_label(sheet,Rect2(eff_x,148,309 if has_portrait else 468,31),"Khasiat dibutuhkan",18,DIM)
	var potion: Dictionary = ready[bottle] if choosing else {}
	var y := 185
	for sid in patient.current_symptoms:
		var tags := AlchemyDatabase.get_required_tags_for_symptoms([sid])
		var ok := choosing and tags.all(func(tag): return tag in potion.tags)
		_label(sheet,Rect2(x0,y,sym_w,45),AlchemyDatabase.get_symptom_name(sid),19)
		var tag_labels := PackedStringArray()
		for t in tags:
			tag_labels.append(AlchemyDatabase.get_tag_label(t))
		var effect := " + ".join(tag_labels)
		if choosing:
			effect = ("✓  " if ok else "–  ")+effect
		_label(sheet,Rect2(eff_x,y,eff_w,45),effect,19,MATCH if ok else GOLD)
		y += 46
	if choosing:
		if ready.size()>1:
			option("prev",Rect2(x0,336,48,52),"‹")
			option("next",Rect2(918 if has_portrait else 920,336,48,52),"›")
		_label(sheet,Rect2(360 if has_portrait else 118,330,550 if has_portrait else 788,65),"%d / %d    %s" % [bottle+1,ready.size(),potion.label],18,PAPER,false,HORIZONTAL_ALIGNMENT_CENTER)
		var result := AlchemyDatabase.evaluate_potion(potion.herb_ids,patient.current_symptoms)
		var verdict: String = preload("res://scripts/ui/AlchemyTableUI.gd").VERDICT[result.status]
		_label(sheet,Rect2(x0,399,670 if has_portrait else 912,45),verdict,21,MATCH if result.status in ["GOOD","PERFECT"] else GOLD,true,HORIZONTAL_ALIGNMENT_CENTER)
		option("give",Rect2(726,478,252,51),"Enter   Berikan ramuan",true)
	else:
		_label(sheet,Rect2(x0,334,full_w,107),note,18,PAPER)
		option("brew",Rect2(726,478,252,51),"R   Buka Kuali",true)
	option("back",Rect2(44,478,200,51),"Esc   Kembali")
	option("book",Rect2(315,478,284,51),"L   Lontar Usada")

