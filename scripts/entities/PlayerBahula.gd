extends CharacterBody2D
## PlayerBahula — Mpu Bahula (Karakter Pendamping, Pemetik Herbal Hutan & Lini Serang).
## - Saat Tabib aktif: mengikuti Tabib (~70 px), berhenti sebelum batas hutan.
## - Saat tekan Tab: dikendalikan menembus hutan 4x luas, tahan Shift untuk Sprint 1.5x,
##   Spasi menebas hewan buas, Klik Kanan Dash, dan E memetik herbal ke Kantong Bahula.
## - Begitu kembali ke Zona Aman atau mendekati Tabib, Kantong Bahula otomatis disetor ke Tabib!

@export var move_speed: float = 275.0
@export var sprint_multiplier: float = 1.5
@export var dash_speed: float = 660.0
@export var dash_duration: float = 0.18
@export var dash_cooldown: float = 1.2
@export var attack_damage: int = 18
@export var attack_cooldown: float = 0.35
@export var safe_zone_y_threshold: float = 2728.0
@export var follow_distance: float = 70.0
@export var follow_speed: float = 285.0
@export var catchup_speed: float = 460.0
@export var fog_stop_y: float = 2746.0
@export var use_river_bridges: bool = true
@export var river_x_left: float = 2365.0
@export var river_x_right: float = 2565.0
@export var river_min_y: float = 1260.0
@export var bridge_north_y: float = 1580.0
@export var bridge_south_y: float = 2110.0
@export var village_gate_waypoint: Vector2 = Vector2.ZERO
@export var village_gate_waypoints: Array[Vector2] = []
@export var use_polygon_safe_zone: bool = false
@export var safe_zone_center: Vector2 = Vector2(1520.0, 2440.0)

@onready var body_visual: Polygon2D = $BodyVisual
@onready var active_ring: Polygon2D = $ActiveRing
@onready var status_label: Label = $StatusLabel
@onready var interact_area: Area2D = $InteractArea
@onready var attack_pivot: Node2D = $AttackPivot
@onready var attack_area: Area2D = $AttackPivot/AttackArea
@onready var slash_visual: Polygon2D = $AttackPivot/SlashVisual

var tabib_ref: Node2D = null
var home_position: Vector2 = Vector2.ZERO
var facing_dir: Vector2 = Vector2.UP
var is_sprinting: bool = false
var fog_cleared: bool = false
var combo_step: int = 0
var last_attack_is_moving: bool = false

var _dash_timer: float = 0.0
var _dash_cd_timer: float = 0.0
var _dash_dir: Vector2 = Vector2.UP
var _attack_cd_timer: float = 0.0
var _attack_anim_timer: float = 0.0
var _attack_buffer_timer: float = 0.0
var _combo_reset_timer: float = 0.0
var _lunge_timer: float = 0.0
var _lunge_vel: Vector2 = Vector2.ZERO
var _invuln_timer: float = 0.0
var _knockback_vel: Vector2 = Vector2.ZERO
var _safe_regen_accum: float = 0.0
var _is_moving_follow: bool = false
var _stuck_timer: float = 0.0
var _last_follow_pos: Vector2 = Vector2.ZERO
var _avoid_sign: float = 1.0

var _current_target: Node = null
var _last_prompt: String = ""
var _base_body_color: Color = Color(0.69, 0.23, 0.18)


func _ready() -> void:
	home_position = global_position
	_last_follow_pos = global_position
	if slash_visual != null:
		slash_visual.visible = false
	if body_visual != null:
		_base_body_color = body_visual.color
	EventBus.active_character_changed.connect(_on_active_character_changed)
	EventBus.bahula_retreated.connect(_on_bahula_retreated)
	EventBus.bahula_retreat_cooldown_updated.connect(_on_retreat_cd_updated)
	EventBus.all_patients_cured.connect(_on_all_patients_cured)
	_refresh_visual_state()


func setup_companion(tabib: Node2D, barrier_y: float, river_bridges_enabled: bool = true, gate_pos: Vector2 = Vector2.ZERO, extra_gates: Array[Vector2] = [], polygon_safe_mode: bool = false, zone_center: Vector2 = Vector2(1520.0, 2440.0)) -> void:
	tabib_ref = tabib
	safe_zone_y_threshold = barrier_y + 28.0
	fog_stop_y = barrier_y + 46.0
	use_river_bridges = river_bridges_enabled
	village_gate_waypoint = gate_pos
	village_gate_waypoints = extra_gates.duplicate()
	use_polygon_safe_zone = polygon_safe_mode
	safe_zone_center = zone_center


func is_invulnerable() -> bool:
	return _dash_timer > 0.0 or _invuln_timer > 0.0


func _on_all_patients_cured() -> void:
	fog_cleared = true


func _physics_process(delta: float) -> void:
	if GameManager.is_gameplay_blocked():
		velocity = Vector2.ZERO
		return

	if _attack_cd_timer > 0.0:
		_attack_cd_timer = maxf(0.0, _attack_cd_timer - delta)
	if _attack_anim_timer > 0.0:
		_attack_anim_timer = maxf(0.0, _attack_anim_timer - delta)
	if _attack_buffer_timer > 0.0:
		_attack_buffer_timer = maxf(0.0, _attack_buffer_timer - delta)
	if _combo_reset_timer > 0.0:
		_combo_reset_timer = maxf(0.0, _combo_reset_timer - delta)
		if _combo_reset_timer <= 0.0:
			combo_step = 0
	if _lunge_timer > 0.0:
		_lunge_timer = maxf(0.0, _lunge_timer - delta)

	if _dash_cd_timer > 0.0:
		_dash_cd_timer = maxf(0.0, _dash_cd_timer - delta)
		EventBus.bahula_dash_cooldown_updated.emit(_dash_cd_timer, dash_cooldown)

	if _invuln_timer > 0.0:
		_invuln_timer = maxf(0.0, _invuln_timer - delta)
		if body_visual != null:
			body_visual.modulate.a = 0.55 if int(_invuln_timer * 18.0) % 2 == 0 else 1.0
	elif body_visual != null:
		body_visual.modulate.a = 1.0

	# Zona Aman = Desa Pinggiran ATAU Koridor Jalan Setapak Utama
	var in_village: bool = GameManager.is_position_in_village(global_position)
	var in_safe_zone: bool = GameManager.is_position_in_safe_zone(global_position)
	var near_tabib: bool = (
		tabib_ref != null
		and is_instance_valid(tabib_ref)
		and global_position.distance_to(tabib_ref.global_position) <= 155.0
	)
	# Transfer otomatis Kantong Ekspedisi Bahula begitu masuk Desa atau mendekati Tabib Wira (termasuk di jalan setapak)
	if (in_village or near_tabib) and GameManager.get_bahula_pouch_total() > 0:
		var moved: int = GameManager.transfer_bahula_pouch_to_tabib()
		if moved > 0:
			_spawn_floating_text("+%d Bahan Disetor!" % moved, Color(0.55, 1.0, 0.65))

	# Pemulihan HP pelan ketika Mpu Bahula berada di Zona Aman (Desa atau Jalan Setapak Utama)
	if in_safe_zone and GameManager.bahula_hp < GameManager.bahula_max_hp:
		_safe_regen_accum += delta
		if _safe_regen_accum >= 0.5:
			_safe_regen_accum = 0.0
			GameManager.heal_bahula(6)

	if _is_controlled():
		_process_player_control(delta)
	elif GameManager.active_character == GameManager.ActiveCharacter.TABIB and not GameManager.is_switching_camera:
		_process_follow_companion(delta)
	else:
		velocity = Vector2.ZERO


func _process_player_control(delta: float) -> void:
	var input_vec: Vector2 = preload("res://scripts/components/ArahGerak.gd").baca(self)
	var moving: bool = input_vec.length_squared() > 0.01
	if moving:
		facing_dir = input_vec.normalized()
		if attack_pivot != null:
			attack_pivot.rotation = facing_dir.angle()

	var now_sprint: bool = moving and _dash_timer <= 0.0 and Input.is_action_pressed("sprint")
	if now_sprint != is_sprinting:
		is_sprinting = now_sprint
		_refresh_visual_state()

	# Eksekusi input buffer Spasi begitu jeda serang selesai agar kombo 1->2->3 terasa mulus!
	if _attack_buffer_timer > 0.0 and _attack_cd_timer <= 0.0 and _dash_timer <= 0.0:
		_attack_buffer_timer = 0.0
		_perform_attack()

	if _dash_timer > 0.0:
		_dash_timer = maxf(0.0, _dash_timer - delta)
		velocity = _dash_dir * dash_speed
		if _dash_timer <= 0.0 and body_visual != null:
			body_visual.color = _base_body_color
	elif _lunge_timer > 0.0:
		_knockback_vel = _knockback_vel.move_toward(Vector2.ZERO, 900.0 * delta)
		# Langkah dorong aman saat menyerang diam — berhenti otomatis bila sudah rapat dengan musuh!
		var lunge_step := _lunge_vel
		if _is_enemy_too_close_ahead(44.0):
			lunge_step = Vector2.ZERO
			_lunge_timer = 0.0
		velocity = lunge_step + _knockback_vel
	else:
		_knockback_vel = _knockback_vel.move_toward(Vector2.ZERO, 900.0 * delta)
		var eff_speed: float = move_speed * (sprint_multiplier if is_sprinting else 1.0)
		if _attack_anim_timer > 0.0:
			eff_speed *= (0.84 if last_attack_is_moving else 0.36)
		velocity = input_vec * eff_speed + _knockback_vel

	move_and_slide()
	_update_nearest_interactable()


func _process_follow_companion(delta: float) -> void:
	if tabib_ref == null or not is_instance_valid(tabib_ref):
		velocity = Vector2.ZERO
		return

	if GameManager.bahula_retreat_cooldown > 0.0:
		velocity = Vector2.ZERO
		return

	var tabib_pos: Vector2 = tabib_ref.global_position
	var behind_dir: Vector2 = Vector2.DOWN
	if "last_move_dir" in tabib_ref:
		var d: Vector2 = tabib_ref.last_move_dir
		if d.length_squared() > 0.01:
			behind_dir = -d.normalized()

	var desired_pos: Vector2 = tabib_pos + behind_dir * follow_distance
	var corr_min_x: float = GameManager.safe_corridor_min_x + 26.0
	var corr_max_x: float = GameManager.safe_corridor_max_x - 26.0

	# Jaga agar Mpu Bahula tetap di dalam Zona Aman saat mengikuti Tabib
	if use_polygon_safe_zone:
		if not fog_cleared and GameManager.is_position_in_village(global_position) and not GameManager.is_position_in_village(desired_pos):
			desired_pos = tabib_pos.lerp(safe_zone_center, 0.22)
	elif GameManager.use_safe_corridor and tabib_pos.y < GameManager.safe_village_min_y:
		# Stage 1: Tabib sedang berjalan di koridor jalan setapak utama -> Bahula ikut sepanjang koridor
		desired_pos.x = clampf(desired_pos.x, corr_min_x, corr_max_x)
	elif not fog_cleared and global_position.y >= fog_stop_y - 4.0:
		# Tabib di zona aman di luar jalur koridor -> Bahula berhenti sopan sebelum batas kabut/hutan
		if not GameManager.use_safe_corridor or desired_pos.x < corr_min_x or desired_pos.x > corr_max_x:
			desired_pos.y = maxf(desired_pos.y, fog_stop_y)

	var dist_to_tabib: float = global_position.distance_to(tabib_pos)
	var dist_to_desired: float = global_position.distance_to(desired_pos)

	if dist_to_tabib < 44.0:
		var away: Vector2 = (global_position - tabib_pos).normalized()
		if away.length_squared() < 0.01:
			away = behind_dir
		if GameManager.use_safe_corridor and tabib_pos.y < GameManager.safe_village_min_y:
			away.x = 0.0
			if absf(away.y) < 0.2:
				away.y = 1.0
			away = away.normalized()
		elif not fog_cleared and global_position.y <= fog_stop_y + 4.0 and (not GameManager.use_safe_corridor or global_position.x < corr_min_x or global_position.x > corr_max_x) and away.y < 0.0:
			away.y = 0.25
			away = away.normalized()
		velocity = away * 145.0
		move_and_slide()
		return

	if not _is_moving_follow:
		if dist_to_tabib > follow_distance + 14.0 or (dist_to_desired > 28.0 and dist_to_tabib > follow_distance - 4.0):
			_is_moving_follow = true
	else:
		if dist_to_tabib <= follow_distance + 4.0 and dist_to_desired <= 18.0:
			_is_moving_follow = false

	if not _is_moving_follow:
		velocity = Vector2.ZERO
		_stuck_timer = 0.0
		_update_follow_label(false)
		return

	var nav_target: Vector2 = _resolve_bridge_waypoint(desired_pos)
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

	var tabib_sprinting: bool = ("is_sprinting" in tabib_ref and bool(tabib_ref.is_sprinting))
	var base_follow: float = follow_speed * 1.4 if tabib_sprinting else follow_speed
	var speed: float = catchup_speed if dist_to_tabib > 240.0 else base_follow
	if dist_nav < 50.0:
		speed = lerpf(115.0, base_follow, dist_nav / 50.0)

	velocity = move_dir * speed
	if use_polygon_safe_zone:
		if not fog_cleared and GameManager.is_position_in_village(global_position) and not GameManager.is_position_in_village(global_position + velocity * delta * 2.0):
			velocity = (safe_zone_center - global_position).normalized() * minf(speed, 140.0)
	elif not fog_cleared and tabib_pos.y >= GameManager.safe_village_min_y and (not GameManager.use_safe_corridor or global_position.x < corr_min_x or global_position.x > corr_max_x):
		if global_position.y >= fog_stop_y - 2.0 and velocity.y < 0.0 and global_position.y + velocity.y * delta < fog_stop_y:
			velocity.y = 0.0

	facing_dir = move_dir
	if attack_pivot != null:
		attack_pivot.rotation = facing_dir.angle()

	move_and_slide()
	_update_follow_label(dist_to_tabib > 160.0)


func _resolve_bridge_waypoint(target_pos: Vector2) -> Vector2:
	var me_in_village: bool = GameManager.is_position_in_village(global_position)
	var tgt_in_village: bool = GameManager.is_position_in_village(target_pos)

	if use_river_bridges and not me_in_village and global_position.y >= river_min_y:
		var my_east: bool = global_position.x > river_x_right
		var my_west: bool = global_position.x < river_x_left
		var on_river_band: bool = not my_east and not my_west
		var tgt_west: bool = target_pos.x < river_x_left or tgt_in_village
		var tgt_east: bool = target_pos.x > river_x_right and not tgt_in_village
		if (my_east or on_river_band) and tgt_west:
			var d_north: float = absf(global_position.y - bridge_north_y)
			var d_south: float = absf(global_position.y - bridge_south_y)
			var bridge_y: float = bridge_north_y if d_north < d_south else bridge_south_y
			if my_east and absf(global_position.y - bridge_y) > 36.0:
				return Vector2(river_x_right + 36.0, bridge_y)
			return Vector2(river_x_left - 42.0, bridge_y)
		elif (my_west or on_river_band) and tgt_east and target_pos.y >= river_min_y and fog_cleared:
			var d_north_e: float = absf(global_position.y - bridge_north_y)
			var d_south_e: float = absf(global_position.y - bridge_south_y)
			var bridge_y_e: float = bridge_north_y if d_north_e < d_south_e else bridge_south_y
			if my_west and absf(global_position.y - bridge_y_e) > 36.0:
				return Vector2(river_x_left - 36.0, bridge_y_e)
			return Vector2(river_x_right + 42.0, bridge_y_e)

	# Jika Bahula berada di hutan dan menyusul Tabib di dalam desa/posko (terpagar), arahkan lewat Gerbang terdekat
	if use_polygon_safe_zone and (village_gate_waypoint != Vector2.ZERO or not village_gate_waypoints.is_empty()):
		if me_in_village != tgt_in_village and (tgt_in_village or fog_cleared):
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
			if not me_in_village and tgt_in_village:
				if global_position.distance_to(outside_pt) > 54.0 and global_position.distance_to(best_gate) > 64.0:
					return outside_pt
				return inside_pt
			elif me_in_village and not tgt_in_village and fog_cleared:
				if global_position.distance_to(inside_pt) > 54.0 and global_position.distance_to(best_gate) > 64.0:
					return inside_pt
				return outside_pt
	elif village_gate_waypoint != Vector2.ZERO:
		var near_gate_corridor: bool = absf(global_position.x - village_gate_waypoint.x) <= 85.0 and absf(global_position.y - village_gate_waypoint.y) <= 55.0
		if (not me_in_village or near_gate_corridor) and tgt_in_village:
			if absf(global_position.x - village_gate_waypoint.x) > 48.0 and global_position.y < village_gate_waypoint.y + 20.0:
				return Vector2(village_gate_waypoint.x, village_gate_waypoint.y - 64.0)
			if global_position.y < village_gate_waypoint.y + 52.0 and target_pos.y > village_gate_waypoint.y + 35.0:
				return Vector2(village_gate_waypoint.x, village_gate_waypoint.y + 70.0)
		elif (me_in_village or near_gate_corridor) and not tgt_in_village and fog_cleared:
			if absf(global_position.x - village_gate_waypoint.x) > 48.0 and global_position.y > village_gate_waypoint.y - 10.0:
				return Vector2(village_gate_waypoint.x, village_gate_waypoint.y + 72.0)
			if global_position.y > village_gate_waypoint.y - 54.0 and target_pos.y < village_gate_waypoint.y - 35.0:
				return Vector2(village_gate_waypoint.x, village_gate_waypoint.y - 68.0)

	return target_pos


func _update_follow_label(is_catching_up: bool) -> void:
	if status_label == null or GameManager.active_character == GameManager.ActiveCharacter.BAHULA:
		return
	if GameManager.bahula_retreat_cooldown > 0.0:
		return
	var pouch_cnt: int = GameManager.get_bahula_pouch_total()
	if pouch_cnt > 0:
		status_label.text = "[MENYETOR %d BAHAN]" % pouch_cnt
		status_label.modulate = Color(0.65, 1.0, 0.72)
	else:
		status_label.text = "[MENYUSUL TABIB]" if is_catching_up else "[MENGIKUTI • Tab]"
		status_label.modulate = Color(0.95, 0.85, 0.62)


func _unhandled_input(event: InputEvent) -> void:
	if not _is_controlled():
		return

	if event.is_action_pressed("attack"):
		if _attack_cd_timer <= 0.0 and _dash_timer <= 0.0:
			_perform_attack()
		else:
			_attack_buffer_timer = 0.14
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("dash"):
		_perform_dash()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact"):
		if _current_target != null and is_instance_valid(_current_target) and _current_target.has_method("interact"):
			_current_target.interact(self)
			get_viewport().set_input_as_handled()


func _is_controlled() -> bool:
	return (
		GameManager.active_character == GameManager.ActiveCharacter.BAHULA
		and not GameManager.is_switching_camera
		and not GameManager.is_gameplay_blocked()
	)


func _perform_dash() -> void:
	if _dash_cd_timer > 0.0 or _dash_timer > 0.0:
		return
	var input_vec: Vector2 = preload("res://scripts/components/ArahGerak.gd").baca(self)
	_dash_dir = input_vec.normalized() if input_vec.length_squared() > 0.01 else facing_dir
	facing_dir = _dash_dir
	_dash_timer = dash_duration
	_lunge_timer = 0.0
	_attack_anim_timer = 0.0
	combo_step = 0
	_combo_reset_timer = 0.0
	EventBus.audio_cue_requested.emit(&"dash")
	EventBus.bahula_dash_performed.emit(_dash_dir)
	_dash_cd_timer = dash_cooldown
	_invuln_timer = maxf(_invuln_timer, dash_duration + 0.08)
	if body_visual != null:
		body_visual.color = Color(0.95, 0.78, 0.25)
	EventBus.bahula_dash_cooldown_updated.emit(_dash_cd_timer, dash_cooldown)


func _is_enemy_too_close_ahead(min_dist: float) -> bool:
	var space := get_world_2d().direct_space_state
	if space == null:
		return false
	var q := PhysicsShapeQueryParameters2D.new()
	var cs := CircleShape2D.new()
	cs.radius = min_dist
	q.shape = cs
	q.transform = Transform2D(0.0, global_position)
	q.collision_mask = 16
	q.collide_with_bodies = true
	q.collide_with_areas = false
	for hit in space.intersect_shape(q, 8):
		var col: Node = hit.get("collider") as Node
		if col is Node2D and col.has_method("take_combat_damage"):
			var to_c: Vector2 = (col as Node2D).global_position - global_position
			if to_c.length() <= min_dist and (to_c.length() < 16.0 or facing_dir.dot(to_c.normalized()) > 0.2):
				return true
	return false


func _perform_attack(force_moving: int = -1) -> void:
	if _attack_cd_timer > 0.0:
		return

	var input_vec: Vector2 = preload("res://scripts/components/ArahGerak.gd").baca(self)
	if input_vec.length_squared() > 0.01:
		facing_dir = input_vec.normalized()
	var is_moving_atk: bool = (input_vec.length_squared() > 0.04) if force_moving < 0 else (force_moving > 0)
	last_attack_is_moving = is_moving_atk

	# Kombo 3 tahap berulang: 1 = Tebas Kiri, 2 = Tebas Kanan, 3 = Tusuk Depan
	combo_step = (combo_step % 3) + 1
	_combo_reset_timer = 0.95

	var dmg: int = attack_damage
	var cd_sec: float = 0.30
	var anim_dur: float = 0.25
	var reach_px: float = 78.0
	var half_angle: float = deg_to_rad(72.0)
	var kb_force: float = 285.0
	var hitstun_sec: float = 0.36
	var interrupt_heavy: bool = false
	var lunge_spd: float = 115.0
	var lunge_dur: float = 0.08
	var hit_tag: String = "TEBAS KIRI!"
	var hit_col: Color = Color(1.0, 0.90, 0.36)

	if combo_step == 2:
		dmg = attack_damage + 2
		cd_sec = 0.30
		anim_dur = 0.25
		reach_px = 78.0
		half_angle = deg_to_rad(72.0)
		kb_force = 300.0
		hitstun_sec = 0.38
		lunge_spd = 120.0
		lunge_dur = 0.08
		hit_tag = "TEBAS KANAN!"
		hit_col = Color(1.0, 0.78, 0.26)
	elif combo_step == 3:
		dmg = attack_damage + 8
		cd_sec = 0.42
		anim_dur = 0.31
		reach_px = 102.0
		half_angle = deg_to_rad(38.0)
		kb_force = 380.0
		hitstun_sec = 0.50
		interrupt_heavy = true
		lunge_spd = 185.0
		lunge_dur = 0.10
		hit_tag = "TUSUK!"
		hit_col = Color(1.0, 0.96, 0.62)

	_attack_cd_timer = cd_sec
	_attack_anim_timer = anim_dur
	if not is_moving_atk and not _is_enemy_too_close_ahead(44.0):
		_lunge_timer = lunge_dur
		_lunge_vel = facing_dir * lunge_spd
	else:
		_lunge_timer = 0.0
		_lunge_vel = Vector2.ZERO

	EventBus.audio_cue_requested.emit(&"tebas")

	if attack_pivot != null:
		attack_pivot.rotation = facing_dir.angle()

	var char_sprite := get_node_or_null("CharacterSprite")
	if char_sprite != null and char_sprite.has_method("play_attack"):
		char_sprite.play_attack(facing_dir)

	if slash_visual != null:
		slash_visual.visible = true
		slash_visual.modulate = hit_col
		slash_visual.scale = Vector2(1.15, 0.58) if combo_step == 3 else Vector2(0.78, -0.78 if combo_step == 2 else 0.78)
		var tw: Tween = create_tween()
		tw.set_parallel(true)
		tw.tween_property(slash_visual, "scale", Vector2(1.55, 0.48) if combo_step == 3 else Vector2(1.25, -1.25 if combo_step == 2 else 1.25), 0.14)
		tw.tween_property(slash_visual, "modulate:a", 0.0, 0.16)
		tw.chain().tween_callback(func() -> void: slash_visual.visible = false)

	# Kumpulkan sasaran akurat seketika (Direct Physics Query + kipas/tusuk -> bebas bug meleset 1 frame saat berbalik!)
	var targets: Array[Node] = []
	var space := get_world_2d().direct_space_state
	if space != null:
		var q := PhysicsShapeQueryParameters2D.new()
		var cs := CircleShape2D.new()
		cs.radius = reach_px + 22.0
		q.shape = cs
		q.transform = Transform2D(0.0, global_position)
		q.collision_mask = 16
		q.collide_with_bodies = true
		q.collide_with_areas = false
		for hit in space.intersect_shape(q, 20):
			var col: Node = hit.get("collider") as Node
			if col == null or targets.has(col):
				continue
			if not (col.has_method("take_combat_damage") or col.has_method("take_damage")):
				continue
			if col is Node2D:
				var to_t: Vector2 = (col as Node2D).global_position - global_position
				var dist_t: float = to_t.length()
				if dist_t <= 36.0 or (dist_t <= reach_px + 22.0 and absf(facing_dir.angle_to(to_t.normalized())) <= half_angle):
					targets.append(col)

	if attack_area != null:
		for body in attack_area.get_overlapping_bodies():
			if body != null and not targets.has(body) and (body.has_method("take_combat_damage") or body.has_method("take_damage")):
				targets.append(body)

	var hit_positions: Array = []
	# Bonus taktis: tebasan/tusukan Mpu Bahula juga dapat membelah proyektil kabut teluh musuh di udara!
	var deflected_proj: bool = false
	var parent_sim: Node = get_parent().get_parent() if get_parent() != null else null
	if parent_sim != null:
		for ch in parent_sim.get_children():
			if ch is Area2D and is_instance_valid(ch) and ch.get_script() != null and String(ch.get_script().resource_path).contains("EnemyProjectile"):
				var to_p: Vector2 = (ch as Node2D).global_position - global_position
				var dist_p: float = to_p.length()
				if dist_p <= reach_px + 26.0 and (dist_p <= 34.0 or absf(facing_dir.angle_to(to_p.normalized())) <= half_angle + 0.25):
					hit_positions.append((ch as Node2D).global_position)
					ch.queue_free()
					deflected_proj = true
	if deflected_proj:
		_spawn_floating_text("TEBAS KABUT!", Color(0.86, 0.96, 1.0))

	var hit_any: bool = deflected_proj
	for body in targets:
		if not is_instance_valid(body):
			continue
		var bpos: Vector2 = (body as Node2D).global_position if body is Node2D else (global_position + facing_dir * 42.0)
		var kb_dir: Vector2 = (bpos - global_position).normalized()
		if kb_dir.length_squared() < 0.01:
			kb_dir = facing_dir
		if body.has_method("take_combat_damage"):
			body.take_combat_damage(dmg, kb_dir, hitstun_sec, kb_force, interrupt_heavy)
		else:
			body.take_damage(dmg, kb_dir)
		hit_positions.append(bpos)
		hit_any = true

	EventBus.bahula_attack_performed.emit(combo_step, is_moving_atk, facing_dir, hit_positions, hit_any)

	if hit_any:
		EventBus.audio_cue_requested.emit(&"kena")
		_spawn_floating_text(hit_tag, hit_col)


func take_damage(amount: int, from_pos: Vector2) -> void:
	if _dash_timer > 0.0 or _invuln_timer > 0.0 or GameManager.stage_ended:
		return
	if GameManager.active_character != GameManager.ActiveCharacter.BAHULA:
		return

	_invuln_timer = 0.75
	EventBus.audio_cue_requested.emit(&"kena")
	var push: Vector2 = (global_position - from_pos).normalized()
	_knockback_vel = push * 260.0
	_spawn_floating_text("-%d HP" % amount, Color(1.0, 0.35, 0.35))

	if body_visual != null:
		body_visual.color = Color(1.0, 0.3, 0.3)
		var tw: Tween = create_tween()
		tw.tween_property(body_visual, "color", _base_body_color, 0.22)

	GameManager.damage_bahula(amount)


func _on_bahula_retreated(_cooldown_sec: float) -> void:
	_dash_timer = 0.0
	is_sprinting = false
	_knockback_vel = Vector2.ZERO
	if tabib_ref != null and is_instance_valid(tabib_ref):
		var safe_retreat: Vector2 = tabib_ref.global_position + Vector2(0.0, 56.0)
		if GameManager.use_safe_corridor and tabib_ref.global_position.y < GameManager.safe_village_min_y:
			safe_retreat.x = clampf(tabib_ref.global_position.x, GameManager.safe_corridor_min_x + 28.0, GameManager.safe_corridor_max_x - 28.0)
		else:
			safe_retreat = tabib_ref.global_position + Vector2(-64.0, 24.0)
			safe_retreat.y = maxf(safe_retreat.y, fog_stop_y + 12.0)
		global_position = safe_retreat
	else:
		global_position = home_position
	_refresh_visual_state()
	if GameManager.active_character == GameManager.ActiveCharacter.BAHULA and not GameManager.is_switching_camera:
		GameManager.is_switching_camera = true
		EventBus.camera_switch_started.emit(GameManager.ActiveCharacter.TABIB)


func _on_retreat_cd_updated(_remaining: float) -> void:
	_refresh_visual_state()


func _on_active_character_changed(_character_id: int) -> void:
	is_sprinting = false
	_refresh_visual_state()
	if GameManager.active_character != GameManager.ActiveCharacter.BAHULA:
		_current_target = null
		_last_prompt = ""
		_stuck_timer = 0.0


func _refresh_visual_state() -> void:
	var is_active: bool = GameManager.active_character == GameManager.ActiveCharacter.BAHULA
	if active_ring != null:
		active_ring.visible = is_active
		active_ring.color = Color(1.0, 0.78, 0.24, 0.74) if (is_active and is_sprinting) else Color(0.9, 0.36, 0.22, 0.48)
	if status_label != null:
		if GameManager.bahula_retreat_cooldown > 0.0:
			status_label.text = "[PULIH %.0f dtk]" % ceilf(GameManager.bahula_retreat_cooldown)
			status_label.modulate = Color(1.0, 0.55, 0.45)
		elif is_active:
			status_label.text = "[SPRINT 1.5x — BAHULA]" if is_sprinting else "[AKTIF — TEMPUR]"
			status_label.modulate = Color(1.0, 0.94, 0.45) if is_sprinting else Color(1.0, 0.85, 0.45)
		else:
			status_label.text = "[MENGIKUTI • Tab]"
			status_label.modulate = Color(0.95, 0.85, 0.62)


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


func _spawn_floating_text(text: String, color: Color) -> void:
	var lbl: Label = Label.new()
	lbl.text = text
	lbl.modulate = color
	lbl.position = Vector2(-44, -54)
	lbl.z_index = 20
	add_child(lbl)
	var tw: Tween = create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 28.0, 0.65)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.65)
	tw.chain().tween_callback(lbl.queue_free)
