extends CharacterBody2D
## EnemyMuridTeluh — Murid Teluh Awal ("Cantrik Girah") di Zona Berbahaya Timur Laut Stage 2.
## HP 45, menembakkan proyektil kabut ungu lambat jarak menengah (12 damage) dengan sinyal rapal jelas.

enum State {
	PATROL_ENGAGE,
	CASTING,
}

const ProjectileScene = preload("res://scenes/entities/EnemyProjectile.tscn")

@export var enemy_name: String = "Murid Teluh Awal"
@export var max_hp: int = 45
@export var move_speed: float = 82.0
@export var aggro_radius: float = 410.0
@export var preferred_min_dist: float = 155.0
@export var preferred_max_dist: float = 285.0
@export var patrol_distance: float = 115.0
@export var projectile_damage: int = 12
@export var projectile_speed: float = 215.0
@export var twin_projectiles: bool = false
@export var twin_spread_rad: float = 0.22
@export var cast_windup: float = 0.45
@export var cast_cooldown: float = 2.0
@export var danger_zone_max_y: float = 665.0
@export var use_safe_zone_polygon_only: bool = false

@onready var body_visual: Polygon2D = $BodyVisual
@onready var cast_orb: Polygon2D = $CastOrb
@onready var name_label: Label = $NameLabel
@onready var state_hint_label: Label = $StateHintLabel
@onready var hp_bar_fill: ColorRect = $HpBarBg/HpBarFill

var current_hp: int = 45
var _state: int = State.PATROL_ENGAGE
var _spawn_pos: Vector2 = Vector2.ZERO
var _patrol_dir: float = 1.0
var _cast_timer: float = 0.0
var _cooldown_timer: float = 0.6
var _aim_dir: Vector2 = Vector2.DOWN
var _hitstun_timer: float = 0.0
var _knockback_vel: Vector2 = Vector2.ZERO
var _bahula_ref: Node2D = null
var _base_color: Color = Color(0.28, 0.14, 0.42)


func _ready() -> void:
	current_hp = max_hp
	_spawn_pos = global_position
	if name_label != null:
		name_label.text = enemy_name
	if body_visual != null:
		_base_color = body_visual.color
	if cast_orb != null:
		cast_orb.visible = false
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

	if _cooldown_timer > 0.0:
		_cooldown_timer = maxf(0.0, _cooldown_timer - delta)

	if _hitstun_timer > 0.0:
		_hitstun_timer = maxf(0.0, _hitstun_timer - delta)
		_knockback_vel = _knockback_vel.move_toward(Vector2.ZERO, 620.0 * delta)
		velocity = _knockback_vel
		move_and_slide()
		return

	_knockback_vel = _knockback_vel.move_toward(Vector2.ZERO, 750.0 * delta)

	if _state == State.CASTING:
		_cast_timer -= delta
		if _bahula_ref != null and is_instance_valid(_bahula_ref):
			_aim_dir = (_bahula_ref.global_position - global_position).normalized()
		if cast_orb != null:
			cast_orb.visible = true
			cast_orb.position = _aim_dir * 26.0
			var progress: float = clampf(1.0 - (_cast_timer / maxf(0.01, cast_windup)), 0.0, 1.0)
			var orb_scale: float = lerpf(0.4, 1.3, progress)
			cast_orb.scale = Vector2(orb_scale, orb_scale)
		velocity = _knockback_vel
		move_and_slide()
		if _cast_timer <= 0.0:
			_fire_projectile()
		return

	var desired_vel: Vector2 = Vector2.ZERO
	var engaging: bool = false
	if (
		_bahula_ref != null
		and is_instance_valid(_bahula_ref)
		and GameManager.active_character == GameManager.ActiveCharacter.BAHULA
		and (use_safe_zone_polygon_only or _bahula_ref.global_position.y < danger_zone_max_y)
		and not GameManager.is_position_in_safe_zone(_bahula_ref.global_position)
	):
		var to_bahula: Vector2 = _bahula_ref.global_position - global_position
		var dist: float = to_bahula.length()
		if dist <= aggro_radius:
			engaging = true
			_aim_dir = to_bahula.normalized() if dist > 1.0 else Vector2.DOWN
			if _cooldown_timer <= 0.0 and dist <= aggro_radius * 0.92:
				_start_casting()
				return
			elif dist > preferred_max_dist:
				desired_vel = _aim_dir * move_speed
			elif dist < preferred_min_dist:
				desired_vel = -_aim_dir * (move_speed * 0.7)

	if not engaging:
		var offset_x: float = global_position.x - _spawn_pos.x
		if offset_x >= patrol_distance:
			_patrol_dir = -1.0
		elif offset_x <= -patrol_distance:
			_patrol_dir = 1.0
		desired_vel = Vector2(_patrol_dir * move_speed * 0.55, 0.0)

	if use_safe_zone_polygon_only and GameManager.is_position_in_safe_zone(global_position + desired_vel * maxf(delta, 0.02) * 3.5):
		desired_vel = (_spawn_pos - global_position).normalized() * (move_speed * 0.75)

	velocity = desired_vel + _knockback_vel
	move_and_slide()


func _start_casting() -> void:
	_state = State.CASTING
	_cast_timer = cast_windup
	if state_hint_label != null:
		state_hint_label.text = "RAPAL KABUT KEMBAR!" if twin_projectiles else "RAPAL TELUH!"
		state_hint_label.modulate = Color(0.95, 0.68, 1.0)


func _fire_projectile() -> void:
	_state = State.PATROL_ENGAGE
	_cooldown_timer = cast_cooldown
	if cast_orb != null:
		cast_orb.visible = false
	if state_hint_label != null:
		state_hint_label.text = ""

	if twin_projectiles:
		var perp: Vector2 = Vector2(-_aim_dir.y, _aim_dir.x)
		var dir_a: Vector2 = _aim_dir.rotated(-twin_spread_rad * 0.5)
		var dir_b: Vector2 = _aim_dir.rotated(twin_spread_rad * 0.5)
		_spawn_single_projectile(global_position + _aim_dir * 24.0 - perp * 10.0, dir_a)
		_spawn_single_projectile(global_position + _aim_dir * 24.0 + perp * 10.0, dir_b)
	else:
		_spawn_single_projectile(global_position + _aim_dir * 26.0, _aim_dir)


func _spawn_single_projectile(spawn_pos: Vector2, dir: Vector2) -> void:
	var proj: Area2D = ProjectileScene.instantiate()
	proj.global_position = spawn_pos
	if get_parent() != null:
		get_parent().add_child(proj)
	else:
		get_tree().current_scene.add_child(proj)
	if proj.has_method("setup"):
		proj.setup(dir, projectile_speed, projectile_damage)


func take_damage(amount: int, knockback_dir: Vector2) -> void:
	take_combat_damage(amount, knockback_dir, 0.36, 285.0, false)


func take_combat_damage(amount: int, knockback_dir: Vector2, hitstun_sec: float = 0.36, knockback_force: float = 285.0, _interrupt_heavy: bool = false) -> void:
	current_hp = maxi(0, current_hp - amount)
	_knockback_vel = knockback_dir * knockback_force
	_hitstun_timer = maxf(_hitstun_timer, hitstun_sec)
	if _state == State.CASTING:
		_state = State.PATROL_ENGAGE
		_cast_timer = 0.0
		_cooldown_timer = maxf(_cooldown_timer, 0.85)
		if cast_orb != null:
			cast_orb.visible = false
		if state_hint_label != null:
			state_hint_label.text = ""
		_spawn_floating_text("RAPAL BATAL!", Color(1.0, 0.92, 0.48))
	else:
		_cooldown_timer = maxf(_cooldown_timer, _hitstun_timer + 0.35)
	_update_hp_bar()
	_spawn_floating_text("-%d" % amount, Color(1.0, 0.85, 0.35))

	if body_visual != null:
		body_visual.color = Color(1.0, 1.0, 1.0)
		var tw: Tween = create_tween()
		tw.tween_property(body_visual, "color", _base_color, 0.16)

	if current_hp <= 0:
		EventBus.enemy_defeated.emit(enemy_name)
		var win_desc: String = "Tepi Sendang Berkabut aman! Petik Biji Pala & waspadai Kecubung [! TOKSIK] dengan [E]."
		if GameManager.current_stage == 3:
			win_desc = "Pelataran Pedepokan Girah lebih aman! Dekati Batu Segel [E] atau panen herbal sakral."
		EventBus.feedback_requested.emit(
			"GOOD",
			"%s DIKALAHKAN!" % enemy_name.to_upper(),
			win_desc
		)
		queue_free()


func _update_hp_bar() -> void:
	if hp_bar_fill == null:
		return
	var ratio: float = clampf(float(current_hp) / float(maxi(1, max_hp)), 0.0, 1.0)
	hp_bar_fill.size.x = 50.0 * ratio


func _spawn_floating_text(text: String, color: Color) -> void:
	var lbl: Label = Label.new()
	lbl.text = text
	lbl.modulate = color
	lbl.position = Vector2(-14, -60)
	lbl.z_index = 25
	add_child(lbl)
	var tw: Tween = create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 26.0, 0.5)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.5)
	tw.chain().tween_callback(lbl.queue_free)
