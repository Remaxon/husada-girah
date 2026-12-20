extends TextureRect

# The plate, effects and controls share the same 1280 x 720 canvas.
var _time := 0.0
var _air := Node2D.new()


func _ready() -> void:
	texture = preload("res://assets/stage1_3d/ui/menu_hutan_bambu.png")
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(1280, 720)
	var effect := ShaderMaterial.new()
	effect.shader = preload("res://scripts/ui/BambooMenu.gdshader")
	material = effect
	add_child(_air)
	_air.draw.connect(_draw_air)


func _process(delta: float) -> void:
	_time += delta
	material.set_shader_parameter("seconds", _time)
	_air.queue_redraw()


func _draw_air() -> void:
	for i in 16:
		var seed_angle := i * 2.39996
		var age := fposmod(_time * (0.124 + 0.021 * (i % 4)) + i * 0.618, 1.0)
		var x := 844.0 + 88.0 * sin(seed_angle) + 165.0 * age + 23.0 * sin(_time + seed_angle)
		var point := Vector2(x, 316.0 - age * (242.0 + 60.0 * sin(seed_angle)))
		var light := sin(age * PI) * (0.72 + 0.24 * cos(2.1 * _time + seed_angle))
		_air.draw_circle(point, 3.4, Color(0.52, 1, 0.51, 0.15 * light), true, -1, true)
		_air.draw_circle(point, 1.25, Color(0.79, 1, 0.62, light), true, -1, true)

	# Leaves follow the same gust as the steam and roll edge-on as they fall.
	for i in 3:
		var age := fposmod(_time / (12.0 + i * 2.3) + [0.29, 0.46, 0.86][i], 1.0)
		var swing := age * TAU * 2.6 + 2.2 * i
		var x: float = [596.0, 1110.0, 785.0][i] + age * 111.0 + 48.0 * sin(swing)
		var y: float = -38.0 + age * [543.0, 544.0, 277.0][i] - 8.0 * sin(2.0 * swing)
		var roll := 0.22 + 0.78 * absf(cos(swing * 1.34))
		var opacity := 0.88 * (1.0 - smoothstep(0.69, 0.93, age))
		_air.draw_set_transform(Vector2(x, y), -0.48 + 0.85 * cos(swing), Vector2(1, roll) * (1.0 - i * 0.13))
		_air.draw_colored_polygon(PackedVector2Array([
			Vector2(-32, 7), Vector2(-15, -2), Vector2(-5, -5), Vector2(10, -6),
			Vector2(31, -4), Vector2(14, -2), Vector2(1, 2), Vector2(-13, 4)
		]), Color(0.65, 0.47, 0.25, opacity))
		_air.draw_polyline(PackedVector2Array([Vector2(-32, 7), Vector2(-6, 0), Vector2(10, -3), Vector2(32, -4)]),
			Color(0.91, 0.73, 0.42, opacity * 0.73), 0.85, true)
	_air.draw_set_transform(Vector2.ZERO)
