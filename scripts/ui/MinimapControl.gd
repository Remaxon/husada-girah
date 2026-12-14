extends Control
const LONTAR_STYLE = preload("res://scripts/ui/LontarStyle.gd")

var use_lontar_style := false
var _north_symbol: Texture2D
## MinimapControl — Minimap ringkas custom _draw() untuk peta luas Stage 1 (Desa + Hutan 4x = 3200x4220).
## Menampilkan 4 landmark hutan, desa pinggiran, klaster herbal hutan (titik hijau),
## wilayah hewan buas (titik merah), warga sakit berkedip (kuning), Tabib Wira, Mpu Bahula, & Gerbang Utara.

var map_size: Vector2 = Vector2(3200.0, 4220.0)
var fog_barrier_y: float = 2700.0
var safe_bg_color: Color = Color(0.45, 0.72, 0.43, 0.96)
var danger_bg_color: Color = Color(0.14, 0.30, 0.19, 0.96)
var river_rect: Rect2 = Rect2(2420.0, 1280.0, 130.0, 1400.0)
var river_polyline: PackedVector2Array = PackedVector2Array()
var village_polygon: PackedVector2Array = PackedVector2Array()
var fence_polylines: Array = []
var village_gate_pos: Vector2 = Vector2.ZERO
var village_gate_positions: Array = []
var water_rects: Array = []
var water_polygons: Array[PackedVector2Array] = []
var bridge_rects: Array = []
var road_rects: Array = []
var road_polygons: Array[PackedVector2Array] = []
var house_rects: Array = []
var bamboo_rects: Array = []
var landmark_rects: Array = []

var tabib_node: Node2D = null
var bahula_node: Node2D = null
var patients_container: Node2D = null
var seals_container: Node2D = null
var boss_node: Node2D = null
var sanctuary_node: Node2D = null
var herbs_container: Node2D = null
var enemies_container: Node2D = null
var north_gate_node: Node2D = null
var alchemy_station_node: Node2D = null
var camera_node: Camera2D = null
var projected_footprint := false

var _blink_time: float = 0.0


func _ready() -> void:
	custom_minimum_size = Vector2(152, 192)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func setup_minimap(config: Dictionary) -> void:
	if use_lontar_style:
		safe_bg_color = Color("#827956")
		danger_bg_color = Color("#43483e")
		_north_symbol = LONTAR_STYLE.glyph("utara")
	if config.has("map_size"):
		map_size = config["map_size"]
	if config.has("fog_barrier_y"):
		fog_barrier_y = float(config["fog_barrier_y"])
	if config.has("safe_bg_color"):
		safe_bg_color = config["safe_bg_color"]
	if config.has("danger_bg_color"):
		danger_bg_color = config["danger_bg_color"]
	if config.has("river_rect"):
		river_rect = config["river_rect"]
	if config.has("river_polyline"):
		river_polyline = config["river_polyline"]
	if config.has("village_polygon"):
		village_polygon = config["village_polygon"]
	if config.has("fence_polylines"):
		fence_polylines = config["fence_polylines"]
	if config.has("village_gate_pos"):
		village_gate_pos = config["village_gate_pos"]
	village_gate_positions = config.get("village_gate_positions", [])
	if config.has("water_rects"):
		water_rects = config["water_rects"]
	water_polygons.assign(config.get("water_polygons", []))
	if config.has("bridge_rects"):
		bridge_rects = config["bridge_rects"]
	if config.has("road_rects"):
		road_rects = config["road_rects"]
	road_polygons.assign(config.get("road_polygons", []))
	if config.has("house_rects"):
		house_rects = config["house_rects"]
	if config.has("bamboo_rects"):
		bamboo_rects = config["bamboo_rects"]
	if config.has("landmark_rects"):
		landmark_rects = config["landmark_rects"]
	tabib_node = config.get("tabib", null)
	bahula_node = config.get("bahula", null)
	patients_container = config.get("patients", null)
	seals_container = config.get("seals", null)
	boss_node = config.get("boss", null)
	sanctuary_node = config.get("sanctuary", null)
	herbs_container = config.get("herbs", null)
	enemies_container = config.get("enemies", null)
	north_gate_node = config.get("north_gate", null)
	alchemy_station_node = config.get("alchemy_station", null)
	camera_node = config.get("camera", null)
	queue_redraw()


func _process(delta: float) -> void:
	_blink_time += delta
	queue_redraw()


func _to_mini(world_pos: Vector2) -> Vector2:
	var sx: float = size.x / maxf(1.0, map_size.x)
	var sy: float = size.y / maxf(1.0, map_size.y)
	return Vector2(clampf(world_pos.x * sx, 0.0, size.x), clampf(world_pos.y * sy, 0.0, size.y))


func _rect_to_mini(world_rect: Rect2) -> Rect2:
	var tl: Vector2 = _to_mini(world_rect.position)
	var br: Vector2 = _to_mini(world_rect.position + world_rect.size)
	return Rect2(tl, br - tl)


func _draw() -> void:
	if size.x <= 2.0 or size.y <= 2.0:
		return

	# 1. Latar Zona Hutan & Zona Aman Desa
	var barrier_y_px: float = _to_mini(Vector2(0.0, fog_barrier_y)).y
	var north_col: Color = danger_bg_color
	if not GameManager.use_safe_corridor and GameManager.north_gate_unlocked:
		north_col = Color(0.24, 0.44, 0.30, 0.96) if not use_lontar_style else Color("#4b5848")

	if village_polygon.size() >= 3:
		draw_rect(Rect2(Vector2.ZERO, size), north_col, true)
		var vpts := PackedVector2Array()
		for pt in village_polygon:
			vpts.append(_to_mini(pt))
		draw_colored_polygon(vpts, safe_bg_color)
	else:
		draw_rect(Rect2(Vector2.ZERO, size), safe_bg_color, true)
		draw_rect(Rect2(0.0, 0.0, size.x, barrier_y_px), north_col, true)

	# 3. Sub-Area / Landmark & Rumpun Bambu
	for bm in bamboo_rects:
		draw_rect(_rect_to_mini(bm), Color(0.14, 0.32, 0.19, 0.85), true)
	for lm in landmark_rects:
		if typeof(lm) == TYPE_DICTIONARY and lm.has("rect") and lm.has("color"):
			draw_rect(_rect_to_mini(lm["rect"]), lm["color"], true)

	# 4. Jalan Setapak Tanah (Desa & Hutan)
	for r in road_rects:
		draw_rect(_rect_to_mini(r), Color(0.76, 0.66, 0.48, 0.85), true)
	for polygon in road_polygons:
		var points := PackedVector2Array()
		for point in polygon:
			points.append(_to_mini(point))
		draw_colored_polygon(points, Color(0.76, 0.66, 0.48))

	# 5. Sungai / Sendang & Jembatan Kayu
	var water_col: Color = Color("#297772") if use_lontar_style else Color(0.22, 0.56, 0.86, 0.95)
	if river_polyline.size() >= 2 or not water_polygons.is_empty():
		if river_polyline.size() >= 2:
			var rpts := PackedVector2Array()
			for pt in river_polyline:
				var mp: Vector2 = _to_mini(pt)
				if rpts.is_empty() or rpts[rpts.size() - 1].distance_squared_to(mp) > 0.25:
					rpts.append(mp)
			if rpts.size() >= 2:
				draw_polyline(rpts, water_col, 5.5, true)
		for wp in water_polygons:
			var wpts := PackedVector2Array()
			for pt in wp:
				var mp: Vector2 = _to_mini(pt)
				if wpts.is_empty() or wpts[wpts.size() - 1].distance_squared_to(mp) > 0.5:
					wpts.append(mp)
			if wpts.size() >= 3:
				draw_colored_polygon(wpts, water_col)
	elif water_rects.is_empty():
		if river_rect.size.x > 1.0 and river_rect.size.y > 1.0:
			draw_rect(_rect_to_mini(river_rect), water_col, true)
	else:
		for wr in water_rects:
			draw_rect(_rect_to_mini(wr), water_col, true)
	for br in bridge_rects:
		draw_rect(_rect_to_mini(br), Color(0.64, 0.43, 0.22, 1.0), true)

	# 6. Rumah-rumah / Tenda Pengungsi / Posko
	for hr in house_rects:
		draw_rect(_rect_to_mini(hr), Color(0.48, 0.29, 0.16, 0.96), true)

	if alchemy_station_node != null and is_instance_valid(alchemy_station_node):
		var apos: Vector2 = _to_mini(alchemy_station_node.global_position)
		draw_rect(Rect2(apos - Vector2(3.0, 3.0), Vector2(6.0, 6.0)), Color(0.35, 0.9, 0.82, 0.95), true)

	# 7. Garis Batas Hutan/Kabut atau Pagar Kayu Desa (& Gerbang Desa)
	if not fence_polylines.is_empty():
		var fence_col: Color = Color("#593f2b") if use_lontar_style else Color(0.66, 0.42, 0.22, 0.95)
		for line_pts in fence_polylines:
			var mpts := PackedVector2Array()
			for pt in line_pts:
				mpts.append(_to_mini(pt))
			if mpts.size() >= 2:
				draw_polyline(mpts, fence_col, 2.2)
		if not village_gate_positions.is_empty():
			var vg_col_m: Color = Color("#6be696") if GameManager.north_gate_unlocked else Color("#dfaa52")
			for gp in village_gate_positions:
				var vgp: Vector2 = _to_mini(gp)
				draw_rect(Rect2(vgp - Vector2(3.5, 3.5), Vector2(7.0, 7.0)), vg_col_m, true)
		elif village_gate_pos != Vector2.ZERO:
			var vg: Vector2 = _to_mini(village_gate_pos)
			var vg_col: Color = Color("#6be696") if GameManager.north_gate_unlocked else Color("#dfaa52")
			draw_rect(Rect2(vg - Vector2(4.0, 2.2), Vector2(8.0, 4.4)), vg_col, true)
	elif GameManager.use_safe_corridor:
		var corr_left_px: float = _to_mini(Vector2(GameManager.safe_corridor_min_x, 0.0)).x
		var corr_right_px: float = _to_mini(Vector2(GameManager.safe_corridor_max_x, 0.0)).x
		var border_col: Color = Color("#c7a8ca") if use_lontar_style else Color(0.92, 0.44, 0.24, 0.95)
		draw_line(Vector2(0.0, barrier_y_px), Vector2(corr_left_px, barrier_y_px), border_col, 2.0)
		draw_line(Vector2(corr_right_px, barrier_y_px), Vector2(size.x, barrier_y_px), border_col, 2.0)
		draw_line(Vector2(corr_left_px, 0.0), Vector2(corr_left_px, barrier_y_px), border_col, 1.5)
		draw_line(Vector2(corr_right_px, 0.0), Vector2(corr_right_px, barrier_y_px), border_col, 1.5)
	else:
		var barrier_col: Color = Color(0.42, 0.92, 0.56, 0.85) if GameManager.north_gate_unlocked else Color(0.76, 0.36, 0.92, 0.95)
		draw_line(Vector2(0.0, barrier_y_px), Vector2(size.x, barrier_y_px), barrier_col, 2.0)

	# 8. Klaster Herbal Hutan (Titik Hijau)
	if herbs_container != null:
		for child in herbs_container.get_children():
			if not (child is Node2D):
				continue
			var is_forest: bool = ("is_danger_zone" in child and bool(child.is_danger_zone))
			if not is_forest and not use_lontar_style:
				continue
			var hpos: Vector2 = _to_mini(child.global_position)
			var ready_h: bool = ("is_ready_to_harvest" in child and bool(child.is_ready_to_harvest))
			if use_lontar_style and ready_h:
				draw_circle(hpos, 4.1, Color("#26312a"))
				draw_circle(hpos, 2.7, Color("#b3d497"))
			elif ready_h:
				draw_circle(hpos, 3.0, Color(0.24, 0.98, 0.45, 0.95))
			else:
				draw_circle(hpos, 1.8, Color(0.3, 0.62, 0.36, 0.45))

	# 9. Wilayah / Posisi Hewan Buas (Titik Merah)
	if enemies_container != null:
		for child in enemies_container.get_children():
			if not (child is Node2D) or not is_instance_valid(child):
				continue
			var epos: Vector2 = _to_mini(child.global_position)
			if use_lontar_style:
				var tip := PackedVector2Array([epos + Vector2(0, -4), epos + Vector2(4, 3), epos + Vector2(-4, 3)])
				draw_colored_polygon(tip, Color("#e2a188"))
			else:
				draw_circle(epos, 4.6, Color(0.95, 0.18, 0.18, 0.3))
				draw_circle(epos, 2.7, Color(1.0, 0.22, 0.22, 0.98))

	# 10. Kotak Bidang Pandang Kamera
	if is_instance_valid(camera_node) and projected_footprint:
		var viewport_size := camera_node.get_viewport_rect().size
		var to_world := camera_node.get_canvas_transform().affine_inverse()
		var footprint := PackedVector2Array()
		for corner: Vector2 in [Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN, Vector2.ZERO]:
			footprint.append(_to_mini(to_world * (corner * viewport_size)))
		draw_polyline(footprint, Color(1.0, 0.98, 0.85, 0.55), 1.0)
	elif is_instance_valid(camera_node):
		var world_view := camera_node.get_viewport_rect().size / camera_node.zoom
		var cam_center: Vector2 = camera_node.get_screen_center_position()
		draw_rect(_rect_to_mini(Rect2(cam_center - world_view * 0.5, world_view)), Color(1.0, 0.98, 0.85, 0.38), false, 1.0)

	# 11. Ikon Gerbang Utara (Stage 2)
	if north_gate_node != null and is_instance_valid(north_gate_node):
		var gpos: Vector2 = _to_mini(north_gate_node.global_position)
		var gcol: Color = Color(0.28, 1.0, 0.55, 1.0) if GameManager.north_gate_unlocked else Color(0.76, 0.44, 0.96, 1.0)
		var gsize: float = 5.2 + (1.4 * sin(_blink_time * 5.0) if GameManager.north_gate_unlocked else 0.0)
		var diamond: PackedVector2Array = PackedVector2Array([
			gpos + Vector2(0, -gsize),
			gpos + Vector2(gsize, 0),
			gpos + Vector2(0, gsize),
			gpos + Vector2(-gsize, 0),
		])
		draw_colored_polygon(diamond, gcol)
		draw_polyline(PackedVector2Array([diamond[0], diamond[1], diamond[2], diamond[3], diamond[0]]), Color.WHITE, 1.0)

	# 12. Titik Warga Sakit (Kuning berkedip) / Sembuh (Hijau kecil)
	if patients_container != null:
		var blink_alpha: float = 0.55 + 0.45 * sin(_blink_time * 6.5)
		for child in patients_container.get_children():
			if not (child is Node2D):
				continue
			var ppos: Vector2 = _to_mini(child.global_position)
			var cured: bool = ("is_cured" in child and bool(child.is_cured))
			if cured:
				draw_circle(ppos, 2.3, Color(0.65, 1.0, 0.72, 0.85))
			else:
				if use_lontar_style:
					var mark := PackedVector2Array([ppos + Vector2(0, -4.6), ppos + Vector2(4, 0), ppos + Vector2(0, 4.6), ppos + Vector2(-4, 0)])
					draw_colored_polygon(mark, Color(0.98, 0.86, 0.57, 0.64 + 0.36 * blink_alpha))
				else:
					draw_circle(ppos, 4.6, Color(1.0, 0.88, 0.16, blink_alpha * 0.5))
					draw_circle(ppos, 3.0, Color(1.0, 0.92, 0.2, blink_alpha))

	# 12b. Titik Batu Segel / Pilar Segel (Ungu = Aktif, Emas/Hijau = Nonaktif/Hancur)
	if seals_container != null:
		var seal_pulse: float = 0.65 + 0.35 * sin(_blink_time * 5.2)
		for child in seals_container.get_children():
			if not (child is Node2D):
				continue
			var spos: Vector2 = _to_mini(child.global_position)
			var active_seal: bool = (not bool(child.is_destroyed)) if ("is_destroyed" in child) else ("is_active" in child and bool(child.is_active))
			if active_seal:
				draw_circle(spos, 5.2, Color(0.76, 0.32, 0.98, seal_pulse * 0.55))
				draw_circle(spos, 3.4, Color(0.84, 0.44, 1.0, 0.96))
			else:
				draw_circle(spos, 4.0, Color(0.95, 0.82, 0.24, 0.95))
				draw_circle(spos, 2.2, Color(0.32, 0.92, 0.48, 1.0))

	# 12c. Lingkaran Mantra Posko & Boss Calon Arang (Stage 4)
	if sanctuary_node != null and is_instance_valid(sanctuary_node):
		var scpos: Vector2 = _to_mini(sanctuary_node.global_position)
		draw_circle(scpos, 4.2, Color(1.0, 0.92, 0.34, 0.92))
	if boss_node != null and is_instance_valid(boss_node):
		var b_pos: Vector2 = _to_mini(boss_node.global_position)
		var b_col: Color = Color(1.0, 0.84, 0.25, 1.0) if GameManager.boss_is_vulnerable else Color(0.9, 0.2, 0.72, 1.0)
		draw_circle(b_pos, 6.2, Color(b_col.r, b_col.g, b_col.b, 0.35))
		draw_circle(b_pos, 4.0, b_col)

	# 13. Penanda Mpu Bahula (Kotak Oranye-Merah Berbingkai Putih)
	if bahula_node != null and is_instance_valid(bahula_node):
		var bpos: Vector2 = _to_mini(bahula_node.global_position)
		draw_rect(Rect2(bpos - Vector2(4.2, 4.2), Vector2(8.4, 8.4)), Color.WHITE, true)
		draw_rect(Rect2(bpos - Vector2(3.0, 3.0), Vector2(6.0, 6.0)), Color(1.0, 0.42, 0.14, 1.0), true)

	# 14. Penanda Tabib Wira (Lingkaran Cyan-Hijau Berbingkai Putih)
	if tabib_node != null and is_instance_valid(tabib_node):
		var tpos: Vector2 = _to_mini(tabib_node.global_position)
		draw_circle(tpos, 4.6, Color.WHITE)
		draw_circle(tpos, 3.3, Color(0.15, 0.94, 0.76, 1.0))

	# 15. Bingkai luar minimap
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.88, 0.72, 0.22, 0.92), false, 1.5)
	if _north_symbol != null:
		draw_texture_rect(_north_symbol, Rect2(5, 5, 18, 18), false)
