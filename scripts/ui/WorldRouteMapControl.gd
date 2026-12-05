extends Control
## WorldRouteMapControl — Peta mini progres 4 wilayah terhubung
## (Dukuh Wates -> Sendang Hulu -> Inti Desa Girah -> Setra Gandamayu & Altar Durga)
## ditampilkan pada layar transisi/kemenangan stage.

const NODES := [
	{"stage": 1, "short": "1. Dukuh Wates", "sub": "Perbatasan Luar"},
	{"stage": 2, "short": "2. Sendang Hulu", "sub": "Hutan Bambu"},
	{"stage": 3, "short": "3. Desa Girah", "sub": "Pedepokan & Segel"},
	{"stage": 4, "short": "4. Altar Durga", "sub": "Setra Gandamayu"},
]

var current_stage: int = 1
var is_victory: bool = true
var _pulse: float = 0.0


func _ready() -> void:
	custom_minimum_size = Vector2(540, 74)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_route_state(stage_num: int, won: bool) -> void:
	current_stage = clampi(stage_num, 1, 4)
	is_victory = won
	queue_redraw()


func _process(delta: float) -> void:
	if visible:
		_pulse += delta
		queue_redraw()


func _draw() -> void:
	if size.x < 120.0 or size.y < 40.0:
		return

	var bg_rect := Rect2(Vector2.ZERO, size)
	draw_rect(bg_rect, Color(0.16, 0.11, 0.08, 0.72), true)
	draw_rect(bg_rect, Color(0.76, 0.60, 0.28, 0.78), false, 1.5)

	var margin_x: float = 72.0
	var span_x: float = maxf(60.0, size.x - margin_x * 2.0)
	var line_y: float = 28.0
	var pts: Array[Vector2] = []
	for i in range(4):
		pts.append(Vector2(margin_x + span_x * (float(i) / 3.0), line_y))

	# Jalur penghubung antar wilayah
	for i in range(3):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var stage_i: int = i + 1
		var col: Color = Color(0.42, 0.36, 0.32, 0.75)
		var w: float = 3.0
		if is_victory and stage_i < current_stage:
			col = Color(0.38, 0.78, 0.46, 0.95)
			w = 4.0
		elif is_victory and stage_i == current_stage:
			col = Color(0.95, 0.80, 0.30, 0.95)
			w = 4.5
		elif not is_victory and stage_i < current_stage:
			col = Color(0.38, 0.72, 0.44, 0.82)
			w = 3.5
		draw_line(a, b, col, w, true)
		# Panah kecil di tengah segmen
		var mid: Vector2 = a.lerp(b, 0.5)
		draw_line(mid + Vector2(-5, -4), mid + Vector2(3, 0), col, 2.0, true)
		draw_line(mid + Vector2(-5, 4), mid + Vector2(3, 0), col, 2.0, true)

	var font: Font = ThemeDB.fallback_font
	for i in range(4):
		var p: Vector2 = pts[i]
		var st: int = i + 1
		var fill: Color = Color(0.28, 0.24, 0.22, 1.0)
		var rim: Color = Color(0.58, 0.52, 0.46, 0.9)
		var r: float = 11.0
		var badge: String = str(st)

		if is_victory and st <= current_stage:
			fill = Color(0.24, 0.58, 0.34, 1.0)
			rim = Color(0.94, 0.80, 0.30, 1.0)
			badge = "✓"
		elif is_victory and st == current_stage + 1:
			var glow_a: float = 0.26 + 0.18 * sin(_pulse * 4.5)
			draw_circle(p, r + 6.0, Color(0.96, 0.82, 0.32, glow_a))
			fill = Color(0.68, 0.48, 0.14, 1.0)
			rim = Color(1.0, 0.90, 0.46, 1.0)
			r = 12.5
			badge = "→"
		elif not is_victory and st < current_stage:
			fill = Color(0.24, 0.52, 0.32, 0.95)
			rim = Color(0.75, 0.86, 0.65, 0.95)
			badge = "✓"
		elif not is_victory and st == current_stage:
			fill = Color(0.55, 0.18, 0.32, 1.0)
			rim = Color(0.96, 0.48, 0.52, 1.0)
			r = 12.0
			badge = "!"

		draw_circle(p, r, fill)
		draw_arc(p, r, 0.0, TAU, 24, rim, 2.2, true)
		draw_string(font, p + Vector2(-4.5, 4.5), badge, HORIZONTAL_ALIGNMENT_CENTER, -1, 12, Color(0.98, 0.96, 0.88))

		var title_col: Color = Color(0.98, 0.94, 0.80) if (st <= current_stage + (1 if is_victory else 0)) else Color(0.66, 0.62, 0.56)
		var sub_col: Color = Color(0.80, 0.76, 0.66) if (st <= current_stage + (1 if is_victory else 0)) else Color(0.52, 0.48, 0.44)
		draw_string(font, Vector2(p.x - 62.0, line_y + 24.0), String(NODES[i]["short"]), HORIZONTAL_ALIGNMENT_CENTER, 124.0, 11, title_col)
		draw_string(font, Vector2(p.x - 62.0, line_y + 37.0), String(NODES[i]["sub"]), HORIZONTAL_ALIGNMENT_CENTER, 124.0, 10, sub_col)
