extends CharacterBody2D
## EnemyPenjagaRimbun — Penjaga Rimbun ("Raksasa Akar Teluh") di Zona Berbahaya Barat Laut Stage 2.
## HP 60, bergerak lambat, melancarkan ayunan cabang area pendek (15 damage) dengan telegraph jelas agar mudah di-Dash (Klik Kanan).

enum State {
	PATROL_CHASE,
	WINDUP,
	COOLDOWN,
}

@export var enemy_name: String = "Penjaga Rimbun"
@export var max_hp: int = 60
@export var move_speed: float = 62.0
@export var aggro_radius: float = 350.0
@export var patrol_distance: float = 100.0
@export var swing_trigger_range: float = 74.0
@export var swing_damage: int = 15
@export var windup_duration: float = 0.58
@export var swing_cooldown: float = 1.1
@export var danger_zone_max_y: float = 665.0
@export var use_safe_zone_polygon_only: bool = false

@onready var body_visual: Polygon2D = $BodyVisual
@onready var telegraph_ring: Polygon2D = $TelegraphRing
@onready var swing_arc: Polygon2D = $SwingArc
@onready var swing_area: Area2D = $SwingArea
@onready var name_label: Label = $NameLabel
@onready var state_hint_label: Label = $StateHintLabel
@onready var hp_bar_fill: ColorRect = $HpBarBg/HpBarFill

var current_hp: int = 60
var _state: int = State.PATROL_CHASE
var _spawn_pos: Vector2 = Vector2.ZERO
var _patrol_dir: float = 1.0
var _state_timer: float = 0.0
var _hitstun_timer: float = 0.0
var _knockback_vel: Vector2 = Vector2.ZERO
var _bahula_ref: Node2D = null
var _base_color: Color = Color(0.24, 0.28, 0.18)


func _ready() -> void:
	current_hp = max_hp
	_spawn_pos = global_position
	if name_label != null:
		name_label.text = enemy_name
	if body_visual != null:
		_base_color = body_visual.color
	if telegraph_ring != null:
		telegraph_ring.visible = false
	if swing_arc != null:
		swing_arc.visible = false
	if state_hint_label != null:
		state_hint_label.text = ""
	EventBus.all_patients_cured.connect(_on_all_patients_cured)
	_update_hp_bar()


func _on_all_patients_cured() -> void:
	queue_free()


func set_target_bahula(bahula_node: Node2D) -> void:
	_bahula_ref = bahula_node


func is_hitstunned() -> bool:
	return _hitstun_timer > 0.0


func _physics_process(delta: float) -> void:
	if GameManager.is_gameplay_blocked():
		velocity = Vector2.ZERO
		return

	if _hitstun_timer > 0.0:
		_hitstun_timer = maxf(0.0, _hitstun_timer - delta)
		_knockback_vel = _knockback_vel.move_toward(Vector2.ZERO, 580.0 * delta)
		velocity = _knockback_vel
		move_and_slide()
		return

	_knockback_vel = _knockback_vel.move_toward(Vector2.ZERO, 700.0 * delta)

	match _state:
		State.WINDUP:
			_state_timer -= delta
			var progress: float = clampf(1.0 - (_state_timer / maxf(0.01, windup_duration)), 0.0, 1.0)
			if telegraph_ring != null:
				telegraph_ring.visible = true
				var s: float = lerpf(0.35, 1.0, progress)
				telegraph_ring.scale = Vector2(s, s)
				telegraph_ring.color = Color(0.95, 0.28, 0.22, 0.22 + 0.3 * progress)
			velocity = _knockback_vel
			move_and_slide()
			if _state_timer <= 0.0:
				_execute_branch_swing()
			return

		State.COOLDOWN:
			_state_timer -= delta
			velocity = _knockback_vel
			move_and_slide()
			if _state_timer <= 0.0:
				_state = State.PATROL_CHASE
				if state_hint_label != null:
					state_hint_label.text = ""
			return

		State.PATROL_CHASE:
			var desired_vel: Vector2 = Vector2.ZERO
			var chasing: bool = false
			if (
				_bahula_ref != null
				and is_instance_valid(_bahula_ref)
				and GameManager.active_character == GameManager.ActiveCharacter.BAHULA
				and (use_safe_zone_polygon_only or _bahula_ref.global_position.y < danger_zone_max_y)
				and not GameManager.is_position_in_safe_zone(_bahula_ref.global_position)
			):
				var dist: float = global_position.distance_to(_bahula_ref.global_position)
				if dist <= swing_trigger_range:
					_start_windup()
					return
				elif dist <= aggro_radius:
					chasing = true
					var dir: Vector2 = (_bahula_ref.global_position - global_position).normalized()
					desired_vel = dir * move_speed

			if not chasing:
				var offset_x: float = global_position.x - _spawn_pos.x
				if offset_x >= patrol_distance:
					_patrol_dir = -1.0
				elif offset_x <= -patrol_distance:
					_patrol_dir = 1.0
				desired_vel = Vector2(_patrol_dir * move_speed * 0.55, 0.0)

			if use_safe_zone_polygon_only and GameManager.is_position_in_safe_zone(global_position + desired_vel * maxf(delta, 0.02) * 3.5):
				desired_vel = (_spawn_pos - global_position).normalized() * (move_speed * 0.7)

			velocity = desired_vel + _knockback_vel
			move_and_slide()


func _start_windup() -> void:
	_state = State.WINDUP
	_state_timer = windup_duration
	if state_hint_label != null:
		state_hint_label.text = "! AYUNAN CABANG !"
		state_hint_label.modulate = Color(1.0, 0.65, 0.35)
	if body_visual != null:
		body_visual.color = Color(0.55, 0.3, 0.2)


func _execute_branch_swing() -> void:
	if telegraph_ring != null:
		telegraph_ring.visible = false
	if body_visual != null:
		body_visual.color = _base_color

	if swing_arc != null:
		swing_arc.visible = true
		swing_arc.modulate = Color(1.0, 0.55, 0.3, 0.9)
		swing_arc.rotation = 0.0
		var tw: Tween = create_tween()
		tw.set_parallel(true)
		tw.tween_property(swing_arc, "rotation", TAU * 0.65, 0.2)
		tw.tween_property(swing_arc, "modulate:a", 0.0, 0.22)
		tw.chain().tween_callback(func() -> void: swing_arc.visible = false)

	if swing_area != null:
		for body in swing_area.get_overlapping_bodies():
			if body != null and body.name == "PlayerBahula" and body.has_method("take_damage"):
				body.take_damage(swing_damage, global_position)
				break

	_state = State.COOLDOWN
	_state_timer = swing_cooldown
	if state_hint_label != null:
		state_hint_label.text = ""


func take_damage(amount: int, knockback_dir: Vector2) -> void:
	take_combat_damage(amount, knockback_dir, 0.34, 260.0, false)


func take_combat_damage(amount: int, knockback_dir: Vector2, hitstun_sec: float = 0.34, knockback_force: float = 260.0, interrupt_heavy: bool = false) -> void:
	current_hp = maxi(0, current_hp - amount)
	if _state == State.WINDUP:
		if interrupt_heavy:
			if telegraph_ring != null:
				telegraph_ring.visible = false
			if state_hint_label != null:
				state_hint_label.text = ""
			_state = State.COOLDOWN
			_state_timer = 0.72
			_hitstun_timer = maxf(_hitstun_timer, hitstun_sec)
			_knockback_vel = knockback_dir * (knockback_force * 0.85)
			_spawn_floating_text("TERHENTI!", Color(1.0, 0.95, 0.45))
		else:
			_state_timer = minf(windup_duration + 0.35, _state_timer + 0.22)
			_knockback_vel = knockback_dir * (knockback_force * 0.58)
	else:
		_hitstun_timer = maxf(_hitstun_timer, hitstun_sec * 0.90)
		_knockback_vel = knockback_dir * (knockback_force * 0.78)
	_update_hp_bar()
	_spawn_floating_text("-%d" % amount, Color(1.0, 0.85, 0.35))

	if body_visual != null:
		body_visual.color = Color(1.0, 1.0, 1.0)
		var tw: Tween = create_tween()
		tw.tween_property(body_visual, "color", _base_color if _state != State.WINDUP else Color(0.55, 0.3, 0.2), 0.16)

	if current_hp <= 0:
		EventBus.enemy_defeated.emit(enemy_name)
		EventBus.feedback_requested.emit(
			"GOOD",
			"%s DIKALAHKAN!" % enemy_name.to_upper(),
			"Rumpun bambu barat laut makin aman! Petik Brotowali & Bangle dengan [E] ke Kantong Bahula."
		)
		queue_free()


func _update_hp_bar() -> void:
	if hp_bar_fill == null:
		return
	var ratio: float = clampf(float(current_hp) / float(maxi(1, max_hp)), 0.0, 1.0)
	hp_bar_fill.size.x = 56.0 * ratio


func _spawn_floating_text(text: String, color: Color) -> void:
	var lbl: Label = Label.new()
	lbl.text = text
	lbl.modulate = color
	lbl.position = Vector2(-14, -64)
	lbl.z_index = 25
	add_child(lbl)
	var tw: Tween = create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 26.0, 0.5)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.5)
	tw.chain().tween_callback(lbl.queue_free)
