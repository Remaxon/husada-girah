extends "res://scripts/ui/FieldStyle.gd"
## Shared responsive surface for the satchel and chapter report.
var hud
var screen := Control.new()
var dim := ColorRect.new()
var actions := {}
var hover := ""

func _ready() -> void:
	hud = get_parent()
	hide()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	dim.material = ShaderMaterial.new()
	dim.material.shader = preload("res://scripts/dialogue/WatesBackdrop.gdshader")
	add_child(dim)
	place(self,screen,Rect2(0,0,1280,720))
	get_viewport().size_changed.connect(resize_design.bind(screen))
	resize_design(screen)

func reset_page() -> void:
	actions.clear()
	hover = ""
	clear_children(screen)

func button(id: String, rect: Rect2, caption: String, active:=false, plain:=false, pts:=18) -> Panel:
	var fill := Color("#28523f") if active else (Color.TRANSPARENT if plain else Color("#152b24"))
	var edge := Color(GOLD,.6) if active else (Color.TRANSPARENT if plain else Color(GOLD,.27))
	var box := panel(screen,rect,fill,edge)
	if caption!="":
		label(box,Rect2(8,1,rect.size.x-16,rect.size.y-2),caption,pts,GOLD if active or plain else PAPER,false,CENTER)
	actions[id] = box
	return box

func art(parent: Node, r: Rect2, tex: Texture2D) -> TextureRect:
	var pic := TextureRect.new()
	pic.texture = tex
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.texture_filter = TEXTURE_FILTER_LINEAR
	place(parent,pic,r)
	return pic

func pointer(event: InputEventMouse) -> String:
	var id := ""
	for key in actions:
		if actions[key].get_global_rect().has_point(event.position):
			id = key
			break
	if id!=hover:
		hover = id
		for key in actions:
			actions[key].modulate = Color(1.35,1.35,1.35) if key==hover else Color.WHITE
	return id

func frame(title: String) -> void:
	panel(screen,Rect2(65,38,1150,644),Color(INK,.99))
	label(screen,Rect2(109,66,740,52),title,34,GOLD,true)
	rule(screen,109,134,1060)
	rule(screen,109,596,1060)
	button("back",Rect2(110,614,185,48),"Esc   Kembali")
	button("close",Rect2(1116,66,54,47),"×",false,false,24)

