extends Control
## Pointer animasi prosedural bermotif ujung panah daun lontar emas.
## Bergerak lembut 6-10 px (siklus ~1.25 dtk) dengan transisi fade ~0.22 dtk.

const GOLD_BASE := Color("#efcd8b")
const GOLD_LIGHT := Color("#f9e6b8")
const GOLD_DARK := Color("#b88d42")
const MIDRIB := Color("#fff6d9")
const RIM := Color("#4f3512")
const SHADOW := Color(0.03, 0.02, 0.01, 0.45)

var point_dir: Vector2 = Vector2.DOWN
var bob_amp: float = 8.0
var cycle_sec: float = 1.25
var _phase: float = 0.0
var _shown: bool = false
var _fade_tween: Tween
var _tip_pos: Vector2 = Vector2.ZERO
var _tip_gap: float = 8.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(48, 56)
	size = Vector2(48, 56)
	pivot_offset = Vector2(24, 28)
	modulate.a = 0.0
	visible = false


func set_active(active: bool) -> void:
	if active == _shown:
		return
	_shown = active
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	if active:
		visible = true
		_fade_tween = create_tween()
		_fade_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_fade_tween.tween_property(self, "modulate:a", 1.0, 0.22)
	else:
		_fade_tween = create_tween()
		_fade_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		_fade_tween.tween_property(self, "modulate:a", 0.0, 0.20)
		_fade_tween.tween_callback(func() -> void:
			if not _shown:
				visible = false
		)


func set_target(tip_world_pos: Vector2, direction: Vector2, gap_px: float = 8.0, vp_scale: float = 1.0) -> void:
	_tip_pos = tip_world_pos
	point_dir = direction.normalized() if direction.length_squared() > 0.0001 else Vector2.DOWN
	_tip_gap = gap_px
	bob_amp = clampf(8.0 * vp_scale, 6.0, 10.0)
	_apply_transform()


func _process(delta: float) -> void:
	if not visible:
		return
	_phase = fmod(_phase + delta * (TAU / maxf(cycle_sec, 0.4)), TAU)
	_apply_transform()
	queue_redraw()


func _apply_transform() -> void:
	var bob: float = sin(_phase) * bob_amp
	# Ujung mata panah lokal berada di (pivot_offset.x, 48.0) saat point_dir == DOWN.
	# Rotasi membawa +Y lokal ke point_dir.
	var tip_offset: float = 20.0
	var center_pos: Vector2 = _tip_pos - point_dir * (_tip_gap + tip_offset - bob)
	position = center_pos - pivot_offset
	rotation = point_dir.angle() - PI * 0.5


func _draw() -> void:
	var glow: float = 0.85 + 0.15 * (0.5 + 0.5 * sin(_phase))
	var cx: float = pivot_offset.x

	# Ujung daun lontar emas (mengarah ke +Y lokal)
	var blade_left := PackedVector2Array([
		Vector2(cx, 48.0),
		Vector2(cx - 10.5, 29.0),
		Vector2(cx - 13.5, 19.0),
		Vector2(cx - 5.5, 24.5),
		Vector2(cx, 20.0),
	])
	var blade_right := PackedVector2Array([
		Vector2(cx, 48.0),
		Vector2(cx + 10.5, 29.0),
		Vector2(cx + 13.5, 19.0),
		Vector2(cx + 5.5, 24.5),
		Vector2(cx, 20.0),
	])
	var silhouette := PackedVector2Array([
		Vector2(cx, 48.0),
		Vector2(cx + 10.5, 29.0),
		Vector2(cx + 13.5, 19.0),
		Vector2(cx + 5.5, 24.5),
		Vector2(cx, 20.0),
		Vector2(cx - 5.5, 24.5),
		Vector2(cx - 13.5, 19.0),
		Vector2(cx - 10.5, 29.0),
	])
	var shadow_poly := PackedVector2Array()
	for pt in silhouette:
		shadow_poly.append(pt + Vector2(0.0, 2.8))

	# Bayangan halus & pendaran tipis
	draw_colored_polygon(shadow_poly, SHADOW)
	draw_circle(Vector2(cx, 35.0), 13.0, Color(GOLD_BASE.r, GOLD_BASE.g, GOLD_BASE.b, 0.14 * glow))

	# Belahan daun lontar dua nada agar berdimensi tanpa norak
	draw_colored_polygon(blade_left, GOLD_LIGHT.lerp(Color.WHITE, 0.15 * glow))
	draw_colored_polygon(blade_right, GOLD_BASE.lerp(GOLD_DARK, 0.25))

	# Tepi tinta gelap tipis
	var closed := PackedVector2Array()
	closed.append_array(silhouette)
	closed.append(silhouette[0])
	draw_polyline(closed, RIM, 1.5, true)

	# Tulang tengah daun lontar
	draw_line(Vector2(cx, 45.5), Vector2(cx, 13.5), MIDRIB, 1.4, true)
	# Urat daun halus simetris
	draw_line(Vector2(cx, 38.0), Vector2(cx - 6.0, 31.0), Color(MIDRIB, 0.55), 0.9, true)
	draw_line(Vector2(cx, 38.0), Vector2(cx + 6.0, 31.0), Color(RIM, 0.32), 0.9, true)

	# Permata wajik kecil di pangkal tangkai
	var d_pts := PackedVector2Array([
		Vector2(cx, 6.0),
		Vector2(cx + 4.5, 10.5),
		Vector2(cx, 15.0),
		Vector2(cx - 4.5, 10.5),
	])
	draw_colored_polygon(d_pts, GOLD_LIGHT)
	var d_closed := PackedVector2Array()
	d_closed.append_array(d_pts)
	d_closed.append(d_pts[0])
	draw_polyline(d_closed, RIM, 1.2, true)
