extends CharacterBody2D
## EnemyRohLipyakara — Roh Penjaga Lipyakara di Pelataran Pedepokan Girah Stage 3.
## HP 85, bergerak menjaga Batu Segel Lipyakara & Kayu Cendana, melancarkan serangan charge lurus
## dengan indikator cahaya kuning menyala sebelum menerjang.

enum State {
	PATROL_CHASE,
	TELEGRAPH,
	CHARGING,
	COOLDOWN,
}

@export var enemy_name: String = "Roh Penjaga Lipyakara"
@export var max_hp: int = 85
@export var move_speed: float = 88.0
@export var aggro_radius: float = 430.0
@export var charge_trigger_range: float = 310.0
@export var patrol_distance: float = 125.0
@export var charge_damage: int = 18
@export var charge_speed: float = 470.0
@export var telegraph_duration: float = 0.65
@export var charge_duration: float = 0.42
@export var cooldown_duration: float = 1.35
@export var danger_zone_max_y: float = 695.0
@export var use_safe_zone_polygon_only: bool = false

@onready var body_visual: Polygon2D = $BodyVisual
@onready var yellow_aura: Polygon2D = $YellowAuraGlow
@onready var charge_indicator: Node2D = $ChargeLineIndicator
@onready var charge_beam_core: ColorRect = $ChargeLineIndicator/BeamCore
@onready var charge_hit_area: Area2D = $ChargeHitArea
@onready var name_label: Label = $NameLabel
@onready var state_hint_label: Label = $StateHintLabel
@onready var hp_bar_fill: ColorRect = $HpBarBg/HpBarFill

var current_hp: int = 85
var _state: int = State.PATROL_CHASE
var _spawn_pos: Vector2 = Vector2.ZERO
var _patrol_dir: float = 1.0
var _state_timer: float = 0.0
var _charge_dir: Vector2 = Vector2.DOWN
var _charge_dealt_hit: bool = false
var _hitstun_timer: float = 0.0
var _knockback_vel: Vector2 = Vector2.ZERO
var _bahula_ref: Node2D = null
var _base_color: Color = Color(0.18, 0.22, 0.42)


func _ready() -> void:
	current_hp = max_hp
	_spawn_pos = global_position
	if name_label != null:
		name_label.text = enemy_name
	if body_visual != null:
		_base_color = body_visual.color
	if yellow_aura != null:
		yellow_aura.visible = false
	if charge_indicator != null:
		charge_indicator.visible = false
	if state_hint_label != null:
		state_hint_label.text = ""
	EventBus.all_patients_cured.connect(_on_all_objectives_completed)
	_update_hp_bar()


func _on_all_objectives_completed() -> void:
	queue_free()


func set_target_bahula(bahula_node: Node2D) -> void:
	_bahula_ref = bahula_node


func get_state() -> int:
	return _state


func get_charge_dir() -> Vector2:
	return _charge_dir


func is_hitstunned() -> bool:
	return _hitstun_timer > 0.0


func _physics_process(delta: float) -> void:
	if GameManager.is_gameplay_blocked():
		velocity = Vector2.ZERO
		return

	if _hitstun_timer > 0.0:
		_hitstun_timer = maxf(0.0, _hitstun_timer - delta)
		_knockback_vel = _knockback_vel.move_toward(Vector2.ZERO, 600.0 * delta)
		velocity = _knockback_vel
		move_and_slide()
		return

	_knockback_vel = _knockback_vel.move_toward(Vector2.ZERO, 720.0 * delta)

	match _state:
		State.TELEGRAPH:
			_state_timer -= delta
			var progress: float = clampf(1.0 - (_state_timer / maxf(0.01, telegraph_duration)), 0.0, 1.0)
			if yellow_aura != null:
				yellow_aura.visible = true
				var s: float = lerpf(0.85, 1.28, progress)
				yellow_aura.scale = Vector2(s, s)
				yellow_aura.color = Color(1.0, 0.9, 0.18, 0.42 + 0.38 * sin(progress * PI * 4.0))
			if charge_indicator != null:
				charge_indicator.visible = true
				charge_indicator.rotation = _charge_dir.angle()
			if charge_beam_core != null:
				charge_beam_core.color = Color(1.0, 0.94, 0.28, 0.55 + 0.45 * progress)
			velocity = _knockback_vel * 0.4
			move_and_slide()
			if _state_timer <= 0.0:
				_begin_charge()
			return

		State.CHARGING:
			_state_timer -= delta
			velocity = _charge_dir * charge_speed
			if not use_safe_zone_polygon_only and global_position.y >= danger_zone_max_y and velocity.y > 0.0:
				velocity.y = 0.0
			elif GameManager.is_position_in_safe_zone(global_position + velocity * 0.08):
				velocity = Vector2.ZERO
			move_and_slide()
			_check_charge_hit()
			if _state_timer <= 0.0 or get_slide_collision_count() > 0:
				_finish_charge()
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
				var to_bahula: Vector2 = _bahula_ref.global_position - global_position
				var dist: float = to_bahula.length()
				if dist <= charge_trigger_range:
					_start_telegraph(to_bahula)
					return
				elif dist <= aggro_radius:
					chasing = true
					desired_vel = (to_bahula / maxf(1.0, dist)) * move_speed

			if not chasing:
				var offset_x: float = global_position.x - _spawn_pos.x
				if offset_x >= patrol_distance:
					_patrol_dir = -1.0
				elif offset_x <= -patrol_distance:
					_patrol_dir = 1.0
				desired_vel = Vector2(_patrol_dir * move_speed * 0.6, 0.0)

			velocity = desired_vel + _knockback_vel
			move_and_slide()


func _start_telegraph(to_target: Vector2) -> void:
	_state = State.TELEGRAPH
	_state_timer = telegraph_duration
	_charge_dir = to_target.normalized() if to_target.length_squared() > 0.01 else Vector2.DOWN
	_charge_dealt_hit = false
	if yellow_aura != null:
		yellow_aura.visible = true
	if charge_indicator != null:
		charge_indicator.visible = true
		charge_indicator.rotation = _charge_dir.angle()
	if body_visual != null:
		body_visual.color = Color(0.95, 0.82, 0.24)
	if state_hint_label != null:
		state_hint_label.text = "⚡ CAHAYA KUNING — CHARGE LURUS!"
		state_hint_label.modulate = Color(1.0, 0.94, 0.3)


func _begin_charge() -> void:
	_state = State.CHARGING
	_state_timer = charge_duration
	if charge_indicator != null:
		charge_indicator.visible = false
	if yellow_aura != null:
		yellow_aura.color = Color(1.0, 0.92, 0.28, 0.82)
	if body_visual != null:
		body_visual.color = Color(1.0, 0.88, 0.32)
	if state_hint_label != null:
		state_hint_label.text = "TERJANG!"


func _check_charge_hit() -> void:
	if _charge_dealt_hit or charge_hit_area == null:
		return
	for body in charge_hit_area.get_overlapping_bodies():
		if body != null and body.name == "PlayerBahula" and body.has_method("take_damage"):
			if body.has_method("is_invulnerable") and body.is_invulnerable():
				continue
			body.take_damage(charge_damage, global_position)
			_charge_dealt_hit = true
			break


func _finish_charge() -> void:
	_state = State.COOLDOWN
	_state_timer = cooldown_duration
	if yellow_aura != null:
		yellow_aura.visible = false
	if charge_indicator != null:
		charge_indicator.visible = false
	if body_visual != null:
		body_visual.color = _base_color
	if state_hint_label != null:
		state_hint_label.text = ""


func take_damage(amount: int, knockback_dir: Vector2) -> void:
	take_combat_damage(amount, knockback_dir, 0.34, 260.0, false)


func take_combat_damage(amount: int, knockback_dir: Vector2, hitstun_sec: float = 0.34, knockback_force: float = 260.0, interrupt_heavy: bool = false) -> void:
	current_hp = maxi(0, current_hp - amount)
	if _state == State.TELEGRAPH:
		if interrupt_heavy:
			_finish_charge()
			_state_timer = 0.80
			_hitstun_timer = maxf(_hitstun_timer, hitstun_sec)
			_knockback_vel = knockback_dir * (knockback_force * 0.90)
			_spawn_floating_text("TERHENTI!", Color(1.0, 0.95, 0.45))
		else:
			_state_timer = minf(telegraph_duration + 0.35, _state_timer + 0.24)
			_knockback_vel = knockback_dir * (knockback_force * 0.62)
	elif _state == State.CHARGING:
		if interrupt_heavy:
			_finish_charge()
			_state_timer = 0.85
			_hitstun_timer = maxf(_hitstun_timer, hitstun_sec * 0.85)
			_knockback_vel = knockback_dir * (knockback_force * 0.90)
			_spawn_floating_text("TERHENTI!", Color(1.0, 0.95, 0.45))
		else:
			_knockback_vel = knockback_dir * (knockback_force * 0.45)
	else:
		_hitstun_timer = maxf(_hitstun_timer, hitstun_sec * 0.92)
		_knockback_vel = knockback_dir * (knockback_force * 0.85)
	_update_hp_bar()
	_spawn_floating_text("-%d" % amount, Color(1.0, 0.9, 0.32))

	if body_visual != null:
		body_visual.color = Color(1.0, 1.0, 1.0)
		var tw: Tween = create_tween()
		tw.tween_property(body_visual, "color", Color(0.95, 0.82, 0.24) if _state == State.TELEGRAPH else _base_color, 0.16)

	if current_hp <= 0:
		EventBus.enemy_defeated.emit(enemy_name)
		EventBus.feedback_requested.emit(
			"GOOD",
			"%s DIKALAHKAN!" % enemy_name.to_upper(),
			"Roh Penjaga Lipyakara tumbang! Segera nonaktifkan Batu Segel terdekat [E] atau panen Kayu Cendana & Kulit Pule."
		)
		queue_free()


func _update_hp_bar() -> void:
	if hp_bar_fill == null:
		return
	var ratio: float = clampf(float(current_hp) / float(maxi(1, max_hp)), 0.0, 1.0)
	hp_bar_fill.size.x = 60.0 * ratio


func _spawn_floating_text(text: String, color: Color) -> void:
	var lbl: Label = Label.new()
	lbl.text = text
	lbl.modulate = color
	lbl.position = Vector2(-14, -66)
	lbl.z_index = 25
	add_child(lbl)
	var tw: Tween = create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 26.0, 0.5)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.5)
	tw.chain().tween_callback(lbl.queue_free)
