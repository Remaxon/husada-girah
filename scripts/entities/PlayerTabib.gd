extends CharacterBody2D
## PlayerTabib — Tabib Wira (Karakter Non-Combat, khusus Zona Aman / Desa Pinggiran).
## Bergerak dengan WASD/Panah, tahan Shift untuk Sprint 1.5x, tekan E untuk diagnosa/obati warga & panen herbal desa.
## Secara fisik ditahan oleh barrier hutan (Collision Layer 2).

@export var move_speed: float = 245.0
@export var sprint_multiplier: float = 1.5
@export var follow_distance: float = 72.0
@export var follow_speed: float = 260.0
@export var catchup_speed: float = 440.0
@export var use_river_bridges: bool = false
@export var river_x_left: float = 2365.0
@export var river_x_right: float = 2565.0
@export var river_min_y: float = 1260.0
@export var bridge_north_y: float = 1580.0
@export var bridge_south_y: float = 2110.0
@export var village_gate_waypoint: Vector2 = Vector2.ZERO
@export var village_gate_waypoints: Array[Vector2] = []
@export var use_polygon_safe_zone: bool = false
@export var safe_zone_center: Vector2 = Vector2(1520.0, 2440.0)

@onready var interact_area: Area2D = $InteractArea
@onready var active_ring: Polygon2D = $ActiveRing
@onready var status_label: Label = $StatusLabel

var bahula_ref: Node2D = null
var last_move_dir: Vector2 = Vector2.DOWN
var is_sprinting: bool = false
var _current_target: Node = null
var _last_prompt: String = ""
var _is_moving_follow: bool = false
var _stuck_timer: float = 0.0
var _last_follow_pos: Vector2 = Vector2.ZERO
var _avoid_sign: float = 1.0


func _ready() -> void:
	_last_follow_pos = global_position
	EventBus.active_character_changed.connect(_on_active_character_changed)
	EventBus.all_patients_cured.connect(_on_all_patients_cured)
	_refresh_visual_state()


func setup_companion(bahula: Node2D, river_bridges_enabled: bool = false, gate_pos: Vector2 = Vector2.ZERO, extra_gates: Array[Vector2] = [], polygon_safe_mode: bool = false, zone_center: Vector2 = Vector2(1520.0, 2440.0)) -> void:
	bahula_ref = bahula
	use_river_bridges = river_bridges_enabled
	village_gate_waypoint = gate_pos
	village_gate_waypoints = extra_gates.duplicate()
	use_polygon_safe_zone = polygon_safe_mode
	safe_zone_center = zone_center


func _physics_process(delta: float) -> void:
	if GameManager.is_gameplay_blocked():
		velocity = Vector2.ZERO
		if is_sprinting:
			is_sprinting = false
			_refresh_visual_state()
		return

	if _is_controlled():
		_is_moving_follow = false
		_stuck_timer = 0.0
		var input_vec: Vector2 = preload("res://scripts/components/ArahGerak.gd").baca(self)
		var moving: bool = input_vec.length_squared() > 0.01
		if moving:
			last_move_dir = input_vec.normalized()

		var now_sprint: bool = moving and Input.is_action_pressed("sprint")
		if now_sprint != is_sprinting:
			is_sprinting = now_sprint
			_refresh_visual_state()

		var effective_speed: float = move_speed * (sprint_multiplier if is_sprinting else 1.0)
		velocity = input_vec * effective_speed
		move_and_slide()

		_update_nearest_interactable()
	elif (
		GameManager.active_character == GameManager.ActiveCharacter.BAHULA
		and not GameManager.is_switching_camera
		and GameManager.north_gate_unlocked
	):
		if is_sprinting:
			is_sprinting = false
		_process_follow_bahula(delta)
	else:
		velocity = Vector2.ZERO
		_is_moving_follow = false
		_stuck_timer = 0.0
		if is_sprinting:
			is_sprinting = false
			_refresh_visual_state()


func _process_follow_bahula(delta: float) -> void:
	var target_bahula: Node2D = bahula_ref if (bahula_ref != null and is_instance_valid(bahula_ref)) else GameManager.bahula_node
	if target_bahula == null or not is_instance_valid(target_bahula):
		velocity = Vector2.ZERO
		return

	var bahula_pos: Vector2 = target_bahula.global_position
	var behind_dir: Vector2 = Vector2.DOWN
	if "facing_dir" in target_bahula:
		var d: Vector2 = target_bahula.facing_dir
		if d.length_squared() > 0.01:
			behind_dir = -d.normalized()

	var desired_pos: Vector2 = bahula_pos + behind_dir * follow_distance
	var dist_to_bahula: float = global_position.distance_to(bahula_pos)
	var dist_to_desired: float = global_position.distance_to(desired_pos)

	if dist_to_bahula < 44.0:
		var away: Vector2 = (global_position - bahula_pos).normalized()
		if away.length_squared() < 0.01:
			away = behind_dir
		velocity = away * 145.0
		move_and_slide()
		return

	if not _is_moving_follow:
		if dist_to_bahula > follow_distance + 14.0 or (dist_to_desired > 28.0 and dist_to_bahula > follow_distance - 4.0):
			_is_moving_follow = true
	else:
		if dist_to_bahula <= follow_distance + 4.0 and dist_to_desired <= 18.0:
			_is_moving_follow = false

	if not _is_moving_follow:
		velocity = Vector2.ZERO
		_stuck_timer = 0.0
		_update_follow_label(false)
		return

	var nav_target: Vector2 = _resolve_follow_waypoint(desired_pos)
	var to_target: Vector2 = nav_target - global_position
	var dist_nav: float = to_target.length()
	if dist_nav <= 6.0:
		velocity = Vector2.ZERO
		_update_follow_label(false)
		return

	var move_dir: Vector2 = to_target / dist_nav

	if global_position.distance_to(_last_follow_pos) < 12.0 * delta:
		_stuck_timer += delta
		if _stuck_timer > 0.35:
			var perp: Vector2 = Vector2(-move_dir.y, move_dir.x) * _avoid_sign
			move_dir = (move_dir * 0.45 + perp * 0.85).normalized()
		if _stuck_timer > 1.3:
			_avoid_sign = -_avoid_sign
			_stuck_timer = 0.36
	else:
		_stuck_timer = 0.0
	_last_follow_pos = global_position

	var bahula_sprinting: bool = ("is_sprinting" in target_bahula and bool(target_bahula.is_sprinting))
	var base_follow: float = follow_speed * 1.45 if bahula_sprinting else follow_speed
	var speed: float = catchup_speed if dist_to_bahula > 240.0 else base_follow
	if dist_nav < 50.0:
		speed = lerpf(115.0, base_follow, dist_nav / 50.0)

	velocity = move_dir * speed
	last_move_dir = move_dir
	move_and_slide()
	_update_follow_label(dist_to_bahula > 160.0)


func _resolve_follow_waypoint(target_pos: Vector2) -> Vector2:
	var me_in_village: bool = GameManager.is_position_in_village(global_position)
	var tgt_in_village: bool = GameManager.is_position_in_village(target_pos)

	# 1. Jika berada di timur sungai dan target di barat (atau di dalam desa), seberangi jembatan dulu
	if use_river_bridges and not me_in_village and global_position.y >= river_min_y:
		var my_east: bool = global_position.x > river_x_right
		var my_west: bool = global_position.x < river_x_left
		var on_river_band: bool = not my_east and not my_west
		var tgt_west: bool = target_pos.x < river_x_left or tgt_in_village
		var tgt_east: bool = target_pos.x > river_x_right and not tgt_in_village

		if (my_east or on_river_band) and tgt_west:
			var bridge_y: float = bridge_north_y if absf(global_position.y - bridge_north_y) < absf(global_position.y - bridge_south_y) else bridge_south_y
			if my_east and absf(global_position.y - bridge_y) > 36.0:
				return Vector2(river_x_right + 36.0, bridge_y)
			return Vector2(river_x_left - 42.0, bridge_y)
		elif (my_west or on_river_band) and tgt_east and target_pos.y >= river_min_y:
			var bridge_y_e: float = bridge_north_y if absf(global_position.y - bridge_north_y) < absf(global_position.y - bridge_south_y) else bridge_south_y
			if my_west and absf(global_position.y - bridge_y_e) > 36.0:
				return Vector2(river_x_left - 36.0, bridge_y_e)
			return Vector2(river_x_right + 42.0, bridge_y_e)

	# 2. Arahkan keluar/masuk Desa/Posko melalui Gerbang terdekat (mendukung multi-gerbang 360° pada Stage 2)
	if use_polygon_safe_zone and (village_gate_waypoint != Vector2.ZERO or not village_gate_waypoints.is_empty()):
		if me_in_village != tgt_in_village:
			var gates: Array[Vector2] = []
			if village_gate_waypoint != Vector2.ZERO:
				gates.append(village_gate_waypoint)
			for g in village_gate_waypoints:
				if g != Vector2.ZERO:
					gates.append(g)
			var best_gate: Vector2 = gates[0]
			var best_cost: float = INF
			for g in gates:
				var c: float = global_position.distance_to(g) + target_pos.distance_to(g)
				if c < best_cost:
					best_cost = c
					best_gate = g
			var out_dir: Vector2 = (best_gate - safe_zone_center).normalized()
			if out_dir.length_squared() < 0.01:
				out_dir = Vector2.UP
			var outside_pt: Vector2 = best_gate + out_dir * 72.0
			var inside_pt: Vector2 = best_gate - out_dir * 72.0
			if me_in_village and not tgt_in_village:
				if global_position.distance_to(inside_pt) > 54.0 and global_position.distance_to(best_gate) > 64.0:
					return inside_pt
				return outside_pt
			elif not me_in_village and tgt_in_village:
				if global_position.distance_to(outside_pt) > 54.0 and global_position.distance_to(best_gate) > 64.0:
					return outside_pt
				return inside_pt
	elif village_gate_waypoint != Vector2.ZERO:
		var near_gate_corridor: bool = absf(global_position.x - village_gate_waypoint.x) <= 85.0 and absf(global_position.y - village_gate_waypoint.y) <= 55.0
		if (me_in_village or near_gate_corridor) and not tgt_in_village:
			if absf(global_position.x - village_gate_waypoint.x) > 48.0 and global_position.y > village_gate_waypoint.y - 10.0:
				return Vector2(village_gate_waypoint.x, village_gate_waypoint.y + 72.0)
			if global_position.y > village_gate_waypoint.y - 54.0 and target_pos.y < village_gate_waypoint.y - 35.0:
				return Vector2(village_gate_waypoint.x, village_gate_waypoint.y - 68.0)
		elif (not me_in_village or near_gate_corridor) and tgt_in_village:
			if absf(global_position.x - village_gate_waypoint.x) > 48.0 and global_position.y < village_gate_waypoint.y + 20.0:
				return Vector2(village_gate_waypoint.x, village_gate_waypoint.y - 64.0)
			if global_position.y < village_gate_waypoint.y + 52.0 and target_pos.y > village_gate_waypoint.y + 35.0:
				return Vector2(village_gate_waypoint.x, village_gate_waypoint.y + 70.0)

	return target_pos


func _update_follow_label(is_catching_up: bool) -> void:
	if status_label == null or GameManager.active_character == GameManager.ActiveCharacter.TABIB:
		return
	status_label.text = "[MENYUSUL BAHULA]" if is_catching_up else "[MENGIKUTI • Tab]"
	status_label.modulate = Color(0.85, 1.0, 0.72)


func _on_all_patients_cured() -> void:
	_refresh_visual_state()


func _unhandled_input(event: InputEvent) -> void:
	if not _is_controlled():
		return
	if event.is_action_pressed("interact"):
		if _current_target != null and is_instance_valid(_current_target) and _current_target.has_method("interact"):
			_current_target.interact(self)
			get_viewport().set_input_as_handled()


func _is_controlled() -> bool:
	return (
		GameManager.active_character == GameManager.ActiveCharacter.TABIB
		and not GameManager.is_switching_camera
		and not GameManager.is_gameplay_blocked()
	)


func _on_active_character_changed(_character_id: int) -> void:
	is_sprinting = false
	_stuck_timer = 0.0
	_last_follow_pos = global_position
	_refresh_visual_state()
	if GameManager.active_character != GameManager.ActiveCharacter.TABIB:
		_current_target = null
		_last_prompt = ""


func _refresh_visual_state() -> void:
	var is_active: bool = GameManager.active_character == GameManager.ActiveCharacter.TABIB
	if active_ring != null:
		active_ring.visible = is_active
		active_ring.color = Color(1.0, 0.88, 0.25, 0.72) if (is_active and is_sprinting) else Color(0.83, 0.63, 0.09, 0.45)
	if status_label != null:
		if is_active:
			status_label.text = "[SPRINT 1.5x — TABIB]" if is_sprinting else "[AKTIF — TABIB]"
			status_label.modulate = Color(1.0, 0.96, 0.55) if is_sprinting else Color(0.85, 1.0, 0.72)
		elif GameManager.north_gate_unlocked:
			status_label.text = "[MENGIKUTI • Tab]"
			status_label.modulate = Color(0.85, 1.0, 0.72)
		else:
			status_label.text = "[SIAGA AMAN]"
			status_label.modulate = Color(0.95, 0.88, 0.62)


func _update_nearest_interactable() -> void:
	var best: Node = null
	var best_dist: float = INF

	for area in interact_area.get_overlapping_areas():
		var candidate: Node = area
		if not candidate.has_method("interact") and area.get_parent() != null and area.get_parent().has_method("interact"):
			candidate = area.get_parent()
		if candidate.has_method("can_interact") and not candidate.can_interact(self):
			continue
		if candidate.has_method("interact"):
			var dist: float = global_position.distance_squared_to(area.global_position)
			if dist < best_dist:
				best_dist = dist
				best = candidate

	_current_target = best
	var prompt: String = ""
	if _current_target != null and _current_target.has_method("get_interaction_prompt"):
		prompt = String(_current_target.get_interaction_prompt(self))

	if prompt != _last_prompt:
		_last_prompt = prompt
		EventBus.interaction_prompt_changed.emit(prompt)
