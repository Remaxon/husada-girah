extends Node2D

const PAPAN = preload("res://assets/stage01/girah/lingkungan/papan.svg")
const GAPURA = preload("res://assets/stage03/girah_inti/lingkungan/gapura_girah.svg")
const SEGEL = preload("res://assets/stage01/girah/lingkungan/segel.svg")
const CAHAYA = preload("res://assets/stage01/girah/lingkungan/cahaya.svg")
const SERASAH = preload("res://assets/stage01/girah/lingkungan/serasah.svg")
const MEJA_ALKIMIA = preload("res://assets/stage02/sendang/lingkungan/meja_alkimia.svg")
const NAUNGAN_S3 = preload("res://assets/stage03/girah_inti/lingkungan/naungan_s3.gdshader")

var _foreground: Array[Sprite2D] = []
var _enemies: Node
var _wira: Node2D
var _bahula: Node2D
var _gate_seal: Polygon2D
var _gate_seal_time: float = 0.0


func install(stage: Node) -> void:
	_wira = stage.player_tabib
	_bahula = stage.player_bahula
	_enemies = stage.enemies_container

	for prop in get_children():
		if prop is Sprite2D and (
			prop.name.begins_with("RumahGirah")
			or prop.name.begins_with("Pendapa")
			or prop.name.begins_with("Tumbuhan")
			or prop.name.begins_with("Reruntuhan")
			or prop.name.begins_with("Tembok")
			or prop.name.begins_with("Gerbang")
			or prop.name.begins_with("BatuCandi")
			or prop.name.begins_with("RakHerbal")
		):
			_foreground.append(prop)

	var shade := ShaderMaterial.new()
	shade.shader = NAUNGAN_S3
	var road_edges := Node2D.new()
	road_edges.name = "TepiJalanAuto"
	var first_road_idx := -1
	for i in $Lantai.get_child_count():
		var c := $Lantai.get_child(i)
		if c.name == "JalanPedepokan" or c.name == "JalanDesa":
			first_road_idx = i
			break
	$Lantai.add_child(road_edges)
	if first_road_idx >= 0:
		$Lantai.move_child(road_edges, first_road_idx)

	for patch in $Lantai.find_children("*", "Polygon2D", true, false):
		if patch.name == "ZonaDesaRef":
			continue
		patch.material = shade
		if patch.name.begins_with("JalanDesa"):
			var edge := Line2D.new()
			edge.points = patch.polygon
			edge.closed = true
			edge.width = 26.0
			edge.texture = SERASAH
			edge.texture_mode = Line2D.LINE_TEXTURE_TILE
			edge.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
			edge.material = shade
			road_edges.add_child(edge)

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
	glow.gradient.offsets = PackedFloat32Array([0.0, 0.34, 1.0])
	glow.gradient.colors = PackedColorArray([Color.WHITE, Color(0.62, 0.62, 0.62), Color.BLACK])

	for lamp in find_children("AngloHangat*", "Sprite2D", false, false):
		var light := PointLight2D.new()
		light.texture = glow
		light.color = Color("#ffc478")
		light.energy = 0.95
		light.texture_scale = 1.85
		light.position = Vector2(0, -46)
		lamp.add_child(light)

	for lamp in find_children("AngloTeluh*", "Sprite2D", false, false):
		var light := PointLight2D.new()
		light.texture = glow
		light.color = Color("#c87aff")
		light.energy = 0.92
		light.texture_scale = 1.95
		light.position = Vector2(0, -46)
		lamp.add_child(light)

	if stage.has_node("MapVisuals"):
		var map_visuals := stage.get_node("MapVisuals")
		for child in map_visuals.get_children():
			if child is Label:
				child.reparent($Lantai)
		map_visuals.visible = true

	if stage.has_node("Signposts"):
		for sign_node in stage.get_node("Signposts").get_children():
			_dress_sign(sign_node)

	if stage.has_node("AlchemyStation"):
		_dress_alchemy_station(stage.get_node("AlchemyStation"))

	if stage.has_node("NorthGate"):
		_dress_north_gate(stage.get_node("NorthGate"))

	if stage.has_node("FogBarrier"):
		_dress_pedepokan_gate_seal(stage.get_node("FogBarrier"))

	EventBus.all_patients_cured.connect(_on_all_cleared)


func _dress_sign(sign_node: Node) -> void:
	for part in ["Post", "Board", "BoardTrim", "PostVisual", "BoardVisual", "ArrowVisual"]:
		if sign_node.has_node(part):
			sign_node.get_node(part).hide()
	var sp := Sprite2D.new()
	sp.name = "IlustrasiPapan"
	sp.texture = PAPAN
	sp.position = Vector2(0, -14)
	sp.scale = Vector2(0.84, 0.84)
	sign_node.add_child(sp)
	if sign_node.has_node("BoardLabel"):
		var lbl: Label = sign_node.get_node("BoardLabel")
		lbl.offset_top = -86.0
		lbl.offset_bottom = -42.0
		lbl.z_index = 2


func _dress_alchemy_station(station: Node) -> void:
	for part in ["TableShadow", "TableBase", "TableTop", "LumpangVisual", "AluVisual", "HerbBowlVisual"]:
		if station.has_node(part):
			station.get_node(part).hide()
	var sp := Sprite2D.new()
	sp.name = "IlustrasiMejaAlkimia"
	sp.texture = MEJA_ALKIMIA
	sp.position = Vector2(0, -14)
	sp.scale = Vector2(0.95, 0.95)
	station.add_child(sp)
	if station.has_node("NameLabel"):
		var lbl: Label = station.get_node("NameLabel")
		lbl.text = "Meja Alkimia Posko\n[E] Racik (Wabah Dijeda)"
		lbl.position.y = -76


func _dress_north_gate(gate: Node) -> void:
	for part in ["LeftPillar", "RightPillar", "ArchTop", "SealBarrier", "OpenGlow"]:
		if gate.has_node(part):
			gate.get_node(part).hide()
	var sp := Sprite2D.new()
	sp.name = "IlustrasiGapuraUtara"
	sp.texture = GAPURA
	sp.position = Vector2(0, -28)
	sp.scale = Vector2(0.98, 0.98)
	gate.add_child(sp)

	var seal_sp := Sprite2D.new()
	seal_sp.name = "IlustrasiSegelUtara"
	seal_sp.texture = SEGEL
	seal_sp.position = Vector2(0, -10)
	seal_sp.scale = Vector2(0.92, 0.92)
	gate.add_child(seal_sp)

	var glow_sp := Sprite2D.new()
	glow_sp.name = "IlustrasiCahayaUtara"
	glow_sp.texture = CAHAYA
	glow_sp.position = Vector2(0, -12)
	glow_sp.visible = false
	gate.add_child(glow_sp)

	if gate.has_node("TitleLabel"):
		gate.get_node("TitleLabel").position.y = -114
	if gate.has_node("StatusLabel"):
		gate.get_node("StatusLabel").position.y = 32


func _dress_pedepokan_gate_seal(fog_barrier: Node) -> void:
	_gate_seal = Polygon2D.new()
	_gate_seal.name = "SegelKabutPedepokan"
	_gate_seal.polygon = PackedVector2Array([-76, -12, 76, -12, 76, 12, -76, 12])
	_gate_seal.color = Color(0.70, 0.34, 0.94, 0.44)
	fog_barrier.add_child(_gate_seal)

	var ribbon := Sprite2D.new()
	ribbon.name = "PitaSegelPedepokan"
	ribbon.texture = SEGEL
	ribbon.scale = Vector2(0.76, 0.65)
	ribbon.modulate = Color(0.92, 0.72, 1.0, 0.86)
	fog_barrier.add_child(ribbon)


func _on_all_cleared() -> void:
	if _gate_seal != null and is_instance_valid(_gate_seal):
		_gate_seal.visible = false
	var parent_stage := get_parent().get_parent()
	if parent_stage != null and parent_stage.has_node("FogBarrier/PitaSegelPedepokan"):
		parent_stage.get_node("FogBarrier/PitaSegelPedepokan").visible = false
	if parent_stage != null and parent_stage.has_node("NorthGate"):
		var ng := parent_stage.get_node("NorthGate")
		if ng.has_node("IlustrasiSegelUtara"):
			ng.get_node("IlustrasiSegelUtara").visible = false
		if ng.has_node("IlustrasiCahayaUtara"):
			ng.get_node("IlustrasiCahayaUtara").visible = true


func _process(delta: float) -> void:
	if _gate_seal != null and _gate_seal.visible:
		_gate_seal_time += delta
		_gate_seal.color.a = 0.34 + 0.16 * sin(_gate_seal_time * 3.1)

	var movers: Array[Vector2] = []
	if _wira != null and is_instance_valid(_wira):
		movers.append(_wira.global_position)
	if _bahula != null and is_instance_valid(_bahula):
		movers.append(_bahula.global_position)
	if _enemies != null and is_instance_valid(_enemies):
		for e in _enemies.get_children():
			if e is Node2D and is_instance_valid(e):
				movers.append(e.global_position)

	for prop in _foreground:
		if not is_instance_valid(prop):
			continue
		var rect := prop.get_rect()
		var pos := prop.global_position
		var sc := prop.scale
		var world_rect := Rect2(pos + rect.position * sc, rect.size * sc)
		var behind := false
		for m in movers:
			if m.y < pos.y and world_rect.grow(10.0).has_point(m):
				behind = true
				break
		var target_a := 0.56 if behind else 1.0
		prop.modulate.a = lerpf(prop.modulate.a, target_a, minf(1.0, delta * 9.0))


func village_safe_polygon() -> PackedVector2Array:
	if has_node("Lantai/ZonaDesaRef"):
		return $Lantai/ZonaDesaRef.polygon
	return PackedVector2Array()


func minimap_roads() -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	for group_name in ["JalanDesa", "JalanPedepokan"]:
		if has_node("Lantai/" + group_name):
			for child in get_node("Lantai/" + group_name).get_children():
				if child is Polygon2D:
					out.append(child.polygon)
	return out


func minimap_fence_polylines() -> Array:
	var out: Array = []
	if has_node("Lantai/PagarGaris"):
		for child in $Lantai/PagarGaris.get_children():
			if child is Line2D:
				out.append(child.points)
	return out
