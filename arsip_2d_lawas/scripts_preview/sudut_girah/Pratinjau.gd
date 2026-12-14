extends "res://scripts/stages/Stage01_DesaGirah.gd"

const TOKOH = preload("res://scripts/preview/sudut_girah/TokohIlustrasi.gd")
const BALAI = preload("res://scripts/preview/sudut_girah/Balai.gd")
const ANGLES := [0,30,45]
const DEPTH := 0.78
const MARKS := [Vector2(1450,3915),Vector2(1600,2748),Vector2(2476,1560)]
var angle_index := 0
var polished := true
var projection := Transform2D.IDENTITY
var uprights := {}
var text_items := {}
var sorted_items: Array[Node2D] = []
var rail_sections: Array[Sprite2D] = []
var border_details: Array[Sprite2D] = []
var hall_mesh: MeshInstance2D
var caption := Label.new()
@onready var env := $Entities/LingkunganGirah
@onready var hall: Sprite2D = $Entities/LingkunganGirah/Rumah05

func _enter_tree() -> void:
	super()
	for actor in [$Entities/PlayerTabib,$Entities/PlayerBahula]:
		var art: AnimatedSprite2D = actor.get_node("CharacterSprite")
		art.set_script(TOKOH)
		art.prefix = "wira" if actor.name == &"PlayerTabib" else "bahula"
		art.scale = Vector2.ONE * 0.76
		art.position = Vector2(0,-28) * 0.76

func _ready() -> void:
	super()
	process_priority = 90
	proxy_camera.enabled = false
	game_hud._minimap_control.projected_footprint = true
	EventBus.camera_switch_finished.connect(func(_id: int) -> void: update_camera())
	for prop in env.get_children():
		if prop is Sprite2D:
			if prop.name.begins_with("PagarJembatan"):
				split_rail(prop)
			elif prop != hall:
				uprights[prop] = prop.transform
				sorted_items.append(prop)
	hall_mesh = BALAI.new()
	env.add_child(hall_mesh)
	hall_mesh.position = hall.position
	sorted_items.append(hall)
	split_border()
	for actor in [player_tabib,player_bahula]:
		var art := actor.get_node("CharacterSprite") as Node2D
		uprights[art] = art.transform
		sorted_items.append(actor)
	for patient in patients_container.get_children():
		var art: Node2D = patient.get_node("IlustrasiWarga")
		uprights[art] = art.transform
		sorted_items.append(patient)
	for enemy in enemies_container.get_children():
		var art: Node2D = enemy.get_node("VisualRoot/IlustrasiHewan")
		uprights[art] = art.transform
		sorted_items.append(enemy)
	for signpost in $Signposts.get_children():
		var sign: Node2D = signpost.get_node("IlustrasiPapan")
		uprights[sign] = sign.transform
		sorted_items.append(signpost)
	for parent in [$Signposts,$Patients,$MapVisuals,herbs_container,enemies_container,north_gate]:
		for label: Label in parent.find_children("*","Label",true,false):
			if label.is_visible_in_tree():
				text_items[label] = label.get_transform()
	quest_pointer.z_index = 3950
	# The arrow still targets a world coordinate. Its caption stays horizontal.
	text_items[quest_pointer.target_label] = quest_pointer.target_label.get_transform()
	var bar := CanvasLayer.new()
	bar.layer = 8
	add_child(bar)
	bar.add_child(caption)
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.position = Vector2(20,103)
	caption.add_theme_font_size_override("font_size",15)
	caption.add_theme_constant_override("outline_size",5)
	player_tabib.global_position = MARKS[0]
	player_bahula.global_position = MARKS[0] + Vector2(-70,20)
	proxy_camera.global_position = MARKS[0]
	set_angle(0)

func split_rail(source: Sprite2D) -> void:
	# Sort sections independently so a player can pass either end of an oblique rail.
	var width := source.texture.get_width()
	for x in range(0,width,12):
		var part := Sprite2D.new()
		part.texture = source.texture
		part.region_enabled = true
		part.region_rect = Rect2(x,0,mini(12,width-x),source.texture.get_height())
		part.centered = false
		part.offset = Vector2(0,source.offset.y)
		part.position = source.position + Vector2(x,0)
		env.add_child(part)
		rail_sections.append(part)
		sorted_items.append(part)
	source.hide()

func add_border_detail(tex: Texture2D,foot: Vector2,pivot: Vector2) -> Sprite2D:
	var part := Sprite2D.new()
	part.texture = tex
	part.centered = false
	part.offset = -pivot
	part.position = foot
	env.add_child(part)
	border_details.append(part)
	sorted_items.append(part)
	return part

func split_border() -> void:
	# Keep the painted fog on the ground; its plants and posts rise from individual feet.
	var reeds := preload("res://assets/preview/sudut_girah/buluh.svg")
	var post := preload("res://assets/preview/sudut_girah/patok.svg")
	var ys := [191,165,193,175,155,151,199,152,157,165,176,201,178,191,183]
	var scales := [1.06,1.06,.67,1.06,.70,.74,1.10,.99,1.00,1.06,.80,.83,.94,1.05,.75]
	for border: Sprite2D in [$FogBarrier/PatokBarat,$FogBarrier/PatokTimur]:
		for i in 15:
			var base := border.global_position + Vector2(55+i*100,ys[i])
			var plant := add_border_detail(reeds,base,Vector2(96,217))
			plant.region_enabled = true
			plant.region_rect = Rect2((i%5)*192,floori(i/5.0)*240,192,240)
			plant.scale = Vector2.ONE * float(scales[i])
			plant.self_modulate = Color(0.77,0.75,0.80,0.60)
			uprights[plant] = plant.transform
		for i in 12:
			var foot := border.global_position + Vector2(31+i*132,225)
			var peg := add_border_detail(post,foot,Vector2(9,37))
			uprights[peg] = peg.transform

func set_angle(index: int) -> void:
	angle_index = index
	var a := deg_to_rad(ANGLES[index])
	projection = Transform2D(Vector2(cos(a),sin(a)*DEPTH),Vector2(-sin(a)/DEPTH,cos(a)),Vector2.ZERO)
	var inverse := projection.affine_inverse()
	for item: Node2D in uprights:
		var base: Transform2D = uprights[item]
		var corrected := inverse * base
		if item.get_parent() == env:
			corrected.origin = base.origin
		item.transform = corrected
	for actor in [player_tabib,player_bahula]:
		actor.set_meta(&"input_to_world",inverse)
		actor.get_node("CharacterSprite").projection = projection
	for part in rail_sections:
		part.transform = Transform2D(Vector2.RIGHT,inverse.basis_xform(Vector2.DOWN),part.position)
	for border: Sprite2D in [$FogBarrier/PatokBarat,$FogBarrier/PatokTimur]:
		border.texture = preload("res://assets/stage01/girah/ambang_teluh.svg") if index == 0 else preload("res://assets/preview/sudut_girah/kabut.svg")
	for part in border_details:
		part.visible = index != 0
	hall.visible = index == 0
	hall_mesh.visible = index != 0
	if index != 0:
		hall_mesh.rebuild(hall,projection)
	for item in sorted_items:
		depth_sort(item)
	update_camera()
	update_caption()

func depth_sort(item: Node2D) -> void:
	item.z_index = 16 + clampi(roundi(projection.basis_xform(item.global_position).y * 0.60),0,3800)

func update_camera() -> void:
	var view := projection.scaled(Vector2.ONE*1.15)
	var half_size := get_viewport_rect().size*0.5
	var inverse := view.affine_inverse()
	var diagonal := inverse.basis_xform(half_size).abs()
	var other := inverse.basis_xform(Vector2(half_size.x,-half_size.y)).abs()
	var margin := diagonal.max(other)
	var center := (proxy_camera.global_position + proxy_camera.offset).clamp(margin, Vector2(MAP_WIDTH,MAP_HEIGHT)-margin)
	view.origin = half_size - view.basis_xform(center)
	get_viewport().canvas_transform = view

func _process(delta: float) -> void:
	super(delta)
	update_camera()
	for actor in [player_tabib,player_bahula]:
		depth_sort(actor)
	for enemy in enemies_container.get_children():
		depth_sort(enemy)
	var actor := player_tabib if GameManager.active_character == GameManager.ActiveCharacter.TABIB else player_bahula
	# Compare feet to the balai's front corner nearest the player.
	var edge_x := clampf(actor.global_position.x,1140,1350)
	var edge_depth := projection.basis_xform(Vector2(edge_x,3900)).y
	hall.z_index = 16 + roundi(edge_depth*0.60)
	hall_mesh.z_index = hall.z_index
	var behind := actor.z_index < hall.z_index and hall.get_rect().grow(8).has_point(hall.to_local(actor.global_position-Vector2(0,28)))
	hall_mesh.modulate.a = move_toward(hall_mesh.modulate.a,0.48 if behind else 1.0,delta*6.0)
	var inverse := projection.affine_inverse()
	if player_bahula.slash_visual.visible:
		var lift := inverse.basis_xform(Vector2(0,-23))
		player_bahula.slash_visual.position = lift.rotated(-player_bahula.attack_pivot.rotation)
	for label: Control in text_items:
		var base: Transform2D = text_items[label]
		if label == quest_pointer.target_label and quest_pointer.visible:
			var heading := projection.basis_xform(quest_pointer.global_position-actor.global_position).normalized()
			# Place the text on the outer side of the arrow, clear of the face.
			if absf(heading.x)>0.35:
				label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if heading.x>0 else HORIZONTAL_ALIGNMENT_RIGHT
				base.origin = Vector2(14 if heading.x>0 else -label.size.x-14,-0.5*label.size.y)
			else:
				label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				base.origin = Vector2(-0.5*label.size.x,14 if heading.y>0 else -label.size.y-14)
		var corrected := inverse * base
		if label.get_parent() == $MapVisuals:
			corrected.origin = base.origin
		RenderingServer.canvas_item_set_transform(label.get_canvas_item(),corrected)

func update_caption() -> void:
	caption.text = "%d°  ·  %s   |   1–3 sudut   P sprite   4 balai   5 koridor   6 jembatan" % [ANGLES[angle_index],"Poles" if polished else "Asli"]

func set_polish(value: bool) -> void:
	polished = value
	for actor in [player_tabib,player_bahula]:
		actor.get_node("CharacterSprite").polished = value
	update_caption()

func go_to_mark(i: int) -> void:
	if i == 2 and GameManager.active_character == GameManager.ActiveCharacter.TABIB:
		player_bahula.global_position = MARKS[i]
		GameManager.request_switch_character()
		return
	var actor := player_tabib if GameManager.active_character == GameManager.ActiveCharacter.TABIB else player_bahula
	actor.global_position = MARKS[i]
	proxy_camera.global_position = MARKS[i]
	update_camera()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and is_node_ready() and not GameManager.is_gameplay_blocked() and not GameManager.is_switching_camera:
		match event.keycode:
			KEY_1,KEY_2,KEY_3:
				set_angle(event.keycode-KEY_1)
			KEY_F7,KEY_P:
				set_polish(not polished)
			KEY_4,KEY_5,KEY_6:
				go_to_mark(event.keycode-KEY_4)
			_:
				super(event)
				return
		get_viewport().set_input_as_handled()
	else:
		super(event)
