extends Node2D

const PAPAN = preload("res://assets/stage01/girah/lingkungan/papan.svg")
const GERBANG = preload("res://assets/stage01/girah/lingkungan/gerbang.svg")
const SEGEL = preload("res://assets/stage01/girah/lingkungan/segel.svg")
const CAHAYA = preload("res://assets/stage01/girah/lingkungan/cahaya.svg")
const SERASAH = preload("res://assets/stage01/girah/lingkungan/serasah.svg")
const TEPI_SUNGAI = preload("res://assets/stage01/girah/lingkungan/tepi_sungai.svg")
const NAUNGAN = preload("res://assets/stage01/girah/lingkungan/naungan.gdshader")
const ARUS = preload("res://assets/stage01/girah/lingkungan/arus.gdshader")

var _foreground: Array[Sprite2D] = []
var _animals: Node
var _wira: Node2D
var _bahula: Node2D
var _gate_seal: Polygon2D
var _gate_seal_time: float = 0.0


func install(stage: Node) -> void:
	_wira = stage.player_tabib
	_bahula = stage.player_bahula
	_animals = stage.enemies_container

	for prop in get_children():
		if prop is Sprite2D and (
			prop.name.begins_with("Rumah")
			or prop.name.begins_with("TumbuhanHutan")
			or prop.name.begins_with("TumbuhanDesa")
			or prop.name.begins_with("TumbuhanTepi")
			or prop.name.begins_with("Reruntuhan")
			or prop.name.begins_with("PagarDesa")
			or prop.name.begins_with("GerbangDesa")
			or prop.name == "SumurBersama"
		):
			_foreground.append(prop)

	var shade := ShaderMaterial.new()
	shade.shader = NAUNGAN
	var road_edges := Node2D.new()
	road_edges.name = "TepiJalanAuto"
	var first_road_idx := -1
	for i in $Lantai.get_child_count():
		var c := $Lantai.get_child(i)
		if c.name == "JalanHutan" or c.name == "JalanDesa":
			first_road_idx = i
			break
	$Lantai.add_child(road_edges)
	if first_road_idx >= 0:
		$Lantai.move_child(road_edges, first_road_idx)

	for patch in $Lantai.find_children("*", "Polygon2D", true, false):
		if patch.name == "Sungai" or patch.name == "ZonaDesaRef":
			continue
		patch.material = shade
		if patch.name.begins_with("Jalan"):
			var edge := Line2D.new()
			edge.points = patch.polygon
			edge.closed = true
			edge.width = 28.0
			edge.texture = SERASAH
			edge.texture_mode = Line2D.LINE_TEXTURE_TILE
			edge.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
			edge.material = shade
			road_edges.add_child(edge)

	if has_node("Lantai/Sungai"):
		var current := ShaderMaterial.new()
		current.shader = ARUS
		var river_poly: Polygon2D = $Lantai/Sungai
		river_poly.material = current
		river_poly.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED

	for bank_name in ["TepiSungaiKiri", "TepiSungaiKanan"]:
		if has_node("Lantai/" + bank_name):
			var bank_line: Line2D = get_node("Lantai/" + bank_name)
			bank_line.texture = TEPI_SUNGAI
			bank_line.texture_mode = Line2D.LINE_TEXTURE_TILE
			bank_line.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
			bank_line.material = shade

	if has_node("Lantai/TransisiBioma"):
		var bio_line: Line2D = $Lantai/TransisiBioma
		bio_line.texture = SERASAH
		bio_line.texture_mode = Line2D.LINE_TEXTURE_TILE
		bio_line.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		bio_line.material = shade

	var glow := GradientTexture2D.new()
	glow.width = 192
	glow.height = 192
	glow.fill = GradientTexture2D.FILL_RADIAL
	glow.fill_from = Vector2(0.5, 0.5)
	glow.fill_to = Vector2(1.0, 0.5)
	glow.gradient = Gradient.new()
	glow.gradient.offsets = PackedFloat32Array([0.0, 0.32, 1.0])
	glow.gradient.colors = PackedColorArray([Color.WHITE, Color(0.62, 0.62, 0.62), Color.BLACK])
	for lamp in find_children("Pelita*", "Sprite2D", false, false):
		var light := PointLight2D.new()
		light.texture = glow
		light.color = Color("#ffc182")
		light.energy = 0.88
		light.texture_scale = 1.65
		light.position = Vector2(0, -42)
		lamp.add_child(light)

	if stage.has_node("MapVisuals"):
		var map_visuals := stage.get_node("MapVisuals")
		for child in map_visuals.get_children():
			if child is Label:
				child.hide()
				continue
			for label in child.get_children():
				if label is Label and (child.name.begins_with("Landmark_") or child.name.begins_with("Bridge")):
					var world_position: Vector2 = label.global_position
					label.reparent(map_visuals)
					label.global_position = world_position
					label.z_index = 1
					if child.name.begins_with("Bridge"):
						label.position.y -= 70
			child.hide()

	for signpost in stage.get_node("Signposts").get_children():
		for part in ["Post", "Board", "BoardTrim"]:
			if signpost.has_node(part):
				signpost.get_node(part).hide()
		_add_sprite(signpost, "IlustrasiPapan", PAPAN, Vector2(-43, -47))
		var board_label: Label = signpost.get_node("BoardLabel")
		board_label.position.y -= 17

	var fog := stage.get_node("FogBarrier")
	for child in fog.get_children():
		if child is ColorRect or child is Label:
			child.hide()
	# Subtle purple curse-mist shimmer across the village gate opening (clears when all patients cured)
	_gate_seal = Polygon2D.new()
	_gate_seal.name = "SegelGerbangDesa"
	_gate_seal.polygon = PackedVector2Array([
		Vector2(-74, -22), Vector2(74, -22), Vector2(74, 24), Vector2(-74, 24)
	])
	_gate_seal.uv = PackedVector2Array([
		Vector2(0, 0), Vector2(136, 0), Vector2(136, 72), Vector2(0, 72)
	])
	_gate_seal.texture = SEGEL
	_gate_seal.color = Color(0.66, 0.34, 0.82, 0.56)
	_gate_seal.z_index = 4
	fog.add_child(_gate_seal)

	var gate := stage.get_node("NorthGate")
	for part in ["StoneFloor", "PillarLeft", "PillarRight", "GateRoof", "GoldOrnament"]:
		if gate.has_node(part):
			gate.get_node(part).hide()
	var frame := _add_sprite(gate, "IlustrasiGerbang", GERBANG, Vector2(-84, -64))
	frame.scale = Vector2(0.70, 0.70)
	gate.move_child(frame, 0)
	if gate.has_node("TitleLabel"):
		gate.get_node("TitleLabel").hide()
	var state_label: Label = gate.get_node("StateLabel")
	state_label.z_index = 12
	state_label.position = Vector2(-170, 56)
	state_label.size = Vector2(340, 28)
	state_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texture_gate_effect(gate.get_node("PortalGlow"), CAHAYA)
	_texture_gate_effect(gate.get_node("SealMist"), SEGEL)


func clear_village_gate_mist() -> void:
	if _gate_seal != null and is_instance_valid(_gate_seal):
		var tw := create_tween()
		tw.tween_property(_gate_seal, "modulate:a", 0.0, 0.75)
		tw.tween_callback(_gate_seal.hide)


func minimap_roads() -> Array[PackedVector2Array]:
	var roads: Array[PackedVector2Array] = []
	if has_node("Lantai/JalanDesa"):
		for node in $Lantai/JalanDesa.get_children():
			if node is Polygon2D:
				roads.append(node.polygon)
	if has_node("Lantai/JalanHutan"):
		for node in $Lantai/JalanHutan.get_children():
			if node is Polygon2D:
				roads.append(node.polygon)
	return roads


func minimap_river_polyline() -> PackedVector2Array:
	if has_node("Lantai/SungaiGaris"):
		return $Lantai/SungaiGaris.points
	return PackedVector2Array()


func village_safe_polygon() -> PackedVector2Array:
	if has_node("Lantai/ZonaDesaRef"):
		return $Lantai/ZonaDesaRef.polygon
	return PackedVector2Array()


func minimap_fence_polylines() -> Array:
	var lines: Array = []
	if has_node("Lantai/PagarGaris"):
		for node in $Lantai/PagarGaris.get_children():
			if node is Line2D:
				lines.append(node.points)
	return lines


func _process(delta: float) -> void:
	if _gate_seal != null and is_instance_valid(_gate_seal) and _gate_seal.visible:
		_gate_seal_time += delta
		_gate_seal.color.a = 0.44 + 0.18 * sin(_gate_seal_time * 2.6)
	if not _wira:
		return
	var actor := _wira if GameManager.active_character == GameManager.ActiveCharacter.TABIB else _bahula
	var subjects: Array[Vector2] = [actor.global_position]
	if actor == _bahula:
		for animal in _animals.get_children():
			if is_instance_valid(animal) and actor.global_position.distance_squared_to(animal.global_position) < 350.0 * 350.0:
				subjects.append(animal.global_position)
	for prop in _foreground:
		var opacity := 1.0
		for feet in subjects:
			if feet.y > prop.global_position.y or feet.distance_squared_to(prop.global_position) > 300.0 * 300.0:
				continue
			var body_height := 42.0 if feet == actor.global_position else 16.0
			if prop.get_rect().has_point(prop.to_local(feet - Vector2(0, body_height))):
				opacity = 0.42
				break
		prop.self_modulate.a = move_toward(prop.self_modulate.a, opacity, delta * 6.0)


func _texture_gate_effect(effect: Polygon2D, texture: Texture2D) -> void:
	effect.texture = texture
	effect.scale = Vector2(0.74, 0.74)
	effect.position.y = 14
	effect.uv = PackedVector2Array([Vector2.ZERO, Vector2(136, 0), Vector2(136, 72), Vector2(0, 72)])


func _add_sprite(parent: Node, sprite_name: String, texture: Texture2D, location: Vector2) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.name = sprite_name
	sprite.centered = false
	sprite.position = location
	sprite.texture = texture
	parent.add_child(sprite)
	return sprite
