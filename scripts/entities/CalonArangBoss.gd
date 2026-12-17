extends Node2D
## CalonArangBoss — Final Boss Stage 4 di Dalam Gua Altar Kuil Dewi Durga (Opsi B — Break & Purify, 3 Fase).
## - Tanpa Pilar Segel diam: Calon Arang aktif melayang, mengorbit, Shadow Blink, & menyerang di seluruh aula gua.
## - Tebasan Mpu Bahula menguras Bilah Amarah (resolve_hp) hingga 0 -> Calon Arang tersungkur (Stagger 24 detik).
## - Saat Stagger, kabut pemisah padam: khusus Tabib Wira berlari masuk aula (jarak <= 340 px) dan menekan [E]
##   untuk melempar botol Penawar Suci 3D langsung ke Calon Arang agar kutukan Kitab Lipyakara luruh & ia bertobat!

signal boss_staggered()
signal boss_blinked(from_pos: Vector2, to_pos: Vector2)
signal boss_pulse_exploded(center_pos: Vector2, radius_px: float)
signal purify_throw_requested(actor: Node2D)

const ProjectileScene = preload("res://scenes/entities/EnemyProjectile.tscn")
const HazardCircleScene = preload("res://scenes/components/HazardCircle.tscn")

const ARENA_MIN := Vector2(360.0, 290.0)
const ARENA_MAX := Vector2(1840.0, 940.0)
const BLINK_ANCHORS: Array[Vector2] = [
	Vector2(1100.0, 420.0),
	Vector2(640.0, 470.0),
	Vector2(1560.0, 470.0),
	Vector2(560.0, 790.0),
	Vector2(1640.0, 790.0),
	Vector2(1100.0, 730.0),
]

@export var altar_danger_max_y: float = 1110.0

@onready var shield_dome: Polygon2D = $ShieldDome
@onready var shield_core_ring: Polygon2D = $ShieldCoreRing
@onready var body_visual: Polygon2D = $BodyVisual
@onready var book_visual: Polygon2D = $BookLipyakara
@onready var shatter_particles: CPUParticles2D = $ShatterParticles
@onready var name_label: Label = $NameLabel
@onready var state_label: Label = $StateLabel

var current_phase: int = 1
var resolve_hp: int = 180
var resolve_max: int = 180
var is_vulnerable: bool = false
var is_repented: bool = false
var boss_state: String = "hover"  # "hover" | "cast" | "pulse_windup" | "staggered" | "repented"
var pulse_windup_ratio: float = 0.0
var pulse_radius_px: float = 205.0
var hit_flash_timer: float = 0.0
var blink_flash_timer: float = 0.0
var cast_anim_timer: float = 0.0
var facing_dir: Vector2 = Vector2.DOWN

var _attack_timer: float = 1.35
var _hazard_timer: float = 2.6
var _pulse_cd: float = 3.2
var _pulse_windup_t: float = 0.0
var _blink_timer: float = 4.6
var _damage_since_blink: int = 0
var _orbit_sign: float = 1.0
var _pulse: float = 0.0
var _bahula_ref: Node2D = null
var _feedback_cd: float = 0.0


func _ready() -> void:
	_refresh_visual()


func set_target_bahula(bahula_node: Node2D) -> void:
	_bahula_ref = bahula_node


func configure_phase(phase_num: int, max_resolve: int, reset_position: bool = false) -> void:
	current_phase = phase_num
	resolve_max = maxi(40, max_resolve)
	resolve_hp = resolve_max
	is_vulnerable = false
	is_repented = false
	boss_state = "hover"
	pulse_windup_ratio = 0.0
	_pulse_windup_t = 0.0
	_attack_timer = 1.25 if phase_num == 1 else (1.05 if phase_num == 2 else 0.90)
	_hazard_timer = 2.6 if phase_num == 1 else (2.1 if phase_num == 2 else 1.65)
	_pulse_cd = 3.2 if phase_num == 1 else (2.8 if phase_num == 2 else 2.3)
	_blink_timer = 4.6 if phase_num == 1 else (3.9 if phase_num == 2 else 3.2)
	_damage_since_blink = 0
	if reset_position:
		global_position = Vector2(1100.0, 440.0)
	GameManager.set_boss_resolve(resolve_hp, resolve_max)
	_refresh_visual()


func set_phase_visual(phase_num: int, vulnerable: bool) -> void:
	current_phase = phase_num
	is_vulnerable = vulnerable
	if not is_repented:
		boss_state = "staggered" if vulnerable else "hover"
	_refresh_visual()


func set_vulnerable_state(vulnerable: bool) -> void:
	is_vulnerable = vulnerable
	if not is_repented:
		boss_state = "staggered" if vulnerable else "hover"
	pulse_windup_ratio = 0.0
	_pulse_windup_t = 0.0
	_refresh_visual()


func recover_from_stagger(new_resolve_hp: int) -> void:
	if is_repented:
		return
	resolve_hp = clampi(new_resolve_hp, 20, resolve_max)
	is_vulnerable = false
	boss_state = "hover"
	pulse_windup_ratio = 0.0
	_pulse_windup_t = 0.0
	_attack_timer = 1.6
	_blink_timer = 4.5
	GameManager.set_boss_resolve(resolve_hp, resolve_max)
	_spawn_floating_text("AMARAH PULIH!", Color(0.95, 0.56, 1.0))
	_refresh_visual()


func force_stagger() -> void:
	if is_repented or is_vulnerable:
		return
	resolve_hp = 0
	GameManager.set_boss_resolve(0, resolve_max)
	_enter_staggered_state()


func set_repented_state() -> void:
	is_repented = true
	is_vulnerable = false
	resolve_hp = 0
	boss_state = "repented"
	pulse_windup_ratio = 0.0
	_pulse_windup_t = 0.0
	GameManager.set_boss_resolve(0, resolve_max)
	play_purify_hit_effect(true)
	_refresh_visual()


func play_shield_shatter_effect() -> void:
	play_purify_hit_effect(false)


func play_purify_hit_effect(is_final_repentance: bool) -> void:
	if shatter_particles != null:
		shatter_particles.restart()
		shatter_particles.emitting = true
	if body_visual != null:
		body_visual.color = Color(0.96, 1.0, 0.62)
		var tw: Tween = create_tween()
		tw.tween_property(
			body_visual,
			"color",
			Color(0.86, 0.78, 0.58) if is_final_repentance else Color(0.42, 0.08, 0.22),
			0.45
		)
	_spawn_floating_text(
		"KUTUKAN SIRNA — SADAR!" if is_final_repentance else "KUTUKAN LURUH!",
		Color(1.0, 0.94, 0.42)
	)


func take_boss_damage(amount: int, kb_dir: Vector2) -> void:
	if GameManager.stage_ended or is_repented:
		return
	if is_vulnerable:
		_spawn_floating_text("GOYAH! [Tab] Tabib Wira → Lempar [E]!", Color(1.0, 0.94, 0.42))
		if _feedback_cd <= 0.0:
			_feedback_cd = 2.0
			EventBus.feedback_requested.emit(
				"INFO",
				"CALON ARANG SEDANG GOYAH!",
				"Amarahnya sudah luruh! Tekan [Tab] ke Tabib Wira, berlari masuk aula mendekatinya, lalu tekan [E] untuk melempar Penawar Suci!"
			)
		return

	var dmg: int = maxi(1, amount)
	resolve_hp = maxi(0, resolve_hp - dmg)
	hit_flash_timer = 0.22
	_damage_since_blink += dmg
	GameManager.set_boss_resolve(resolve_hp, resolve_max)

	# Dorongan halus saat ditebas Mpu Bahula agar duel terasa responsif!
	if kb_dir.length_squared() > 0.01:
		var pushed: Vector2 = global_position + kb_dir.normalized() * 24.0
		global_position = _clamp_to_arena(pushed)

	if body_visual != null:
		body_visual.color = Color(1.0, 0.78, 0.96)
		var tw: Tween = create_tween()
		tw.tween_property(body_visual, "color", Color(0.42, 0.08, 0.22), 0.18)
	_spawn_floating_text("-%d AMARAH" % dmg, Color(1.0, 0.80, 0.98))

	if resolve_hp <= 0:
		_enter_staggered_state()
	elif _damage_since_blink >= 55 and boss_state != "pulse_windup":
		_perform_shadow_blink()


func _enter_staggered_state() -> void:
	is_vulnerable = true
	boss_state = "staggered"
	pulse_windup_ratio = 0.0
	_pulse_windup_t = 0.0
	cast_anim_timer = 0.0
	_spawn_floating_text("GOYAH! LEMPAR PENAWAR!", Color(1.0, 0.92, 0.30))
	_refresh_visual()
	boss_staggered.emit()


## --- Interaksi Khusus Tabib Wira (Lempar Penawar Suci [E] dari Jarak <= 340 px) ---

func can_interact(actor: Node) -> bool:
	return is_vulnerable and not is_repented and actor != null and actor.name == "PlayerTabib"


func get_interaction_prompt(actor: Node) -> String:
	if not can_interact(actor):
		return ""
	var potion: Dictionary = GameManager.get_selected_potion()
	if not potion.is_empty():
		return "[E] Lempar Penawar Suci (%s) ke Calon Arang!" % String(potion.get("label", "Penawar Suci"))
	return "[E] Calon Arang Goyah! Tekan [R] Racik Penawar Suci Lalu Tekan [E]!"


func interact(actor: Node) -> void:
	if not can_interact(actor):
		return
	purify_throw_requested.emit(actor as Node2D)


## --- Loop AI Pertarungan Aktif 3 Fase ---

func _physics_process(delta: float) -> void:
	_pulse += delta
	if _feedback_cd > 0.0:
		_feedback_cd = maxf(0.0, _feedback_cd - delta)
	if hit_flash_timer > 0.0:
		hit_flash_timer = maxf(0.0, hit_flash_timer - delta)
	if blink_flash_timer > 0.0:
		blink_flash_timer = maxf(0.0, blink_flash_timer - delta)
	if cast_anim_timer > 0.0:
		cast_anim_timer = maxf(0.0, cast_anim_timer - delta)
		if cast_anim_timer <= 0.0 and boss_state == "cast":
			boss_state = "hover"

	if book_visual != null:
		book_visual.visible = not is_repented
		book_visual.position.y = -18.0 + sin(_pulse * 3.0) * 5.0

	if shield_dome != null:
		if is_repented:
			shield_dome.color = Color(0.95, 0.88, 0.42, 0.24)
			shield_dome.scale = Vector2.ONE * 1.05
		elif is_vulnerable:
			var flicker: float = 0.26 + 0.22 * sin(_pulse * 11.0)
			shield_dome.color = Color(0.98, 0.82, 0.22, flicker)
			shield_dome.scale = Vector2.ONE * (0.96 + 0.05 * sin(_pulse * 9.0))
		else:
			var a: float = 0.34 + 0.16 * sin(_pulse * 3.6)
			shield_dome.color = Color(0.58, 0.16, 0.84, a)
			shield_dome.scale = Vector2.ONE * (0.98 + 0.03 * sin(_pulse * 3.6))

	if GameManager.is_gameplay_blocked() or GameManager.stage_ended or not GameManager.is_boss_stage:
		return
	if is_vulnerable or is_repented:
		return

	var bahula_in_arena: bool = (
		_bahula_ref != null
		and is_instance_valid(_bahula_ref)
		and GameManager.active_character == GameManager.ActiveCharacter.BAHULA
		and _bahula_ref.global_position.y < altar_danger_max_y
		and not GameManager.is_position_in_safe_zone(_bahula_ref.global_position)
	)
	if not bahula_in_arena:
		pulse_windup_ratio = 0.0
		_pulse_windup_t = 0.0
		if boss_state == "pulse_windup":
			boss_state = "hover"
		return

	var to_b: Vector2 = _bahula_ref.global_position - global_position
	var dist_b: float = to_b.length()
	if dist_b > 4.0:
		facing_dir = to_b / dist_b

	# 1. Sedang mengisi telegrap Gelombang Tolak Kabut (Abyssal Pulse)?
	if boss_state == "pulse_windup":
		_pulse_windup_t += delta
		var windup_dur: float = 0.78 if current_phase == 1 else (0.70 if current_phase == 2 else 0.62)
		pulse_windup_ratio = clampf(_pulse_windup_t / windup_dur, 0.0, 1.0)
		if _pulse_windup_t >= windup_dur:
			_execute_abyssal_pulse()
		return

	# 2. Gerakan melayang dinamis dan gesit menjaga ritme duel di aula gua
	var move_speed: float = 138.0 if current_phase == 1 else (164.0 if current_phase == 2 else 192.0)
	var tang: Vector2 = Vector2(-facing_dir.y, facing_dir.x) * _orbit_sign
	var move_vec: Vector2 = tang * 0.80
	if dist_b < 200.0:
		move_vec += -facing_dir * 0.62
	elif dist_b > 350.0:
		move_vec += facing_dir * 0.65
	if move_vec.length_squared() > 0.01:
		global_position = _clamp_to_arena(global_position + move_vec.normalized() * move_speed * delta)

	# 3. Cek pemicu Gelombang Tolak Kabut (menghukum pemain yang menempel terlalu lama!)
	if _pulse_cd > 0.0:
		_pulse_cd = maxf(0.0, _pulse_cd - delta)
	elif dist_b < 180.0:
		boss_state = "pulse_windup"
		_pulse_windup_t = 0.0
		pulse_windup_ratio = 0.02
		_spawn_floating_text("GELOMBANG KABUT!", Color(0.96, 0.45, 1.0))
		return

	# 4. Siklus Shadow Blink lincah di seluruh aula gua
	_blink_timer -= delta
	if _blink_timer <= 0.0:
		_perform_shadow_blink()
		return

	# 5. Pola serangan Kipas Teluh cepat & rapat (tetap bisa ditebas Mpu Bahula!)
	_attack_timer -= delta
	if _attack_timer <= 0.0:
		boss_state = "cast"
		cast_anim_timer = 0.48
		if current_phase == 1:
			_fire_orb_wave(4, 0.27, 265.0, 14)
			_attack_timer = 2.05
		elif current_phase == 2:
			_fire_orb_wave(5, 0.24, 290.0, 16)
			_attack_timer = 1.80
		else:
			_fire_orb_wave(7, 0.21, 315.0, 18)
			_attack_timer = 1.55

	# 6. Pola Lingkaran Kutukan bertelegrap (eskalasi khas 3 fase: Tunggal -> Silang -> Segitiga!)
	_hazard_timer -= delta
	if _hazard_timer <= 0.0:
		boss_state = "cast"
		cast_anim_timer = 0.44
		if current_phase == 1:
			_spawn_hazard_circle(Vector2.ZERO, 1.35)
			_hazard_timer = 3.40
		elif current_phase == 2:
			# Fase 2 (Bisa Lipyakara): pola silang kanan-kiri mengapit jalur dash Bahula
			var side_v := Vector2(-facing_dir.y, facing_dir.x)
			_spawn_hazard_circle(side_v * 82.0, 1.20)
			_spawn_hazard_circle(-side_v * 82.0, 1.20)
			_hazard_timer = 2.75
		else:
			# Fase 3 (Murka Walu Nateng Girah): pola segitiga mengepung di sekitar Bahula
			for k in range(3):
				var ang: float = _pulse + float(k) * (TAU / 3.0)
				_spawn_hazard_circle(Vector2(cos(ang) * 112.0, sin(ang) * 96.0), 1.08)
			_hazard_timer = 2.20


func _execute_abyssal_pulse() -> void:
	boss_state = "cast"
	cast_anim_timer = 0.42
	pulse_windup_ratio = 0.0
	_pulse_windup_t = 0.0
	_pulse_cd = 3.8 if current_phase == 1 else (3.4 if current_phase == 2 else 2.9)
	boss_pulse_exploded.emit(global_position, pulse_radius_px)
	if _bahula_ref != null and is_instance_valid(_bahula_ref):
		var dist_b: float = global_position.distance_to(_bahula_ref.global_position)
		if dist_b <= pulse_radius_px:
			var push_dir: Vector2 = (_bahula_ref.global_position - global_position).normalized()
			var pulse_dmg: int = 18 if current_phase == 1 else (20 if current_phase == 2 else 23)
			if _bahula_ref.has_method("take_hit"):
				_bahula_ref.call("take_hit", pulse_dmg, push_dir)
			else:
				GameManager.damage_bahula(pulse_dmg)


func _perform_shadow_blink() -> void:
	var old_pos: Vector2 = global_position
	var best_pt: Vector2 = BLINK_ANCHORS[0]
	var best_score: float = -1.0
	for pt in BLINK_ANCHORS:
		var d_self: float = pt.distance_to(old_pos)
		if d_self < 300.0:
			continue
		var d_b: float = pt.distance_to(_bahula_ref.global_position) if (_bahula_ref != null and is_instance_valid(_bahula_ref)) else 400.0
		var score: float = d_self * 0.5 + absf(d_b - 360.0) * -0.4 + randf() * 90.0
		if score > best_score:
			best_score = score
			best_pt = pt
	global_position = _clamp_to_arena(best_pt)
	_damage_since_blink = 0
	_orbit_sign = -_orbit_sign
	_blink_timer = 4.6 if current_phase == 1 else (3.9 if current_phase == 2 else 3.2)
	_attack_timer = minf(_attack_timer, 0.42)
	blink_flash_timer = 0.48
	_spawn_floating_text("PINDAH KABUT!", Color(0.84, 0.56, 1.0))
	boss_blinked.emit(old_pos, global_position)


func _clamp_to_arena(pos: Vector2) -> Vector2:
	return Vector2(clampf(pos.x, ARENA_MIN.x, ARENA_MAX.x), clampf(pos.y, ARENA_MIN.y, ARENA_MAX.y))


func _fire_orb_wave(orb_count: int, spread_step: float, speed_px: float, dmg: int) -> void:
	if _bahula_ref == null or not is_instance_valid(_bahula_ref):
		return
	var base_dir: Vector2 = (_bahula_ref.global_position - global_position).normalized()
	if base_dir.length_squared() < 0.01:
		base_dir = Vector2.DOWN
	var half: float = float(orb_count - 1) * 0.5
	for i in range(orb_count):
		var angle_off: float = (float(i) - half) * spread_step
		var dir: Vector2 = base_dir.rotated(angle_off)
		var proj: Area2D = ProjectileScene.instantiate()
		proj.global_position = global_position + dir * 48.0
		if get_parent() != null:
			get_parent().add_child(proj)
		else:
			get_tree().current_scene.add_child(proj)
		if proj.has_method("setup"):
			proj.setup(dir, speed_px, dmg)


func _spawn_hazard_circle(offset_px: Vector2 = Vector2.ZERO, telegraph_sec: float = 1.35) -> void:
	if _bahula_ref == null or not is_instance_valid(_bahula_ref):
		return
	var hz: Area2D = HazardCircleScene.instantiate()
	if "telegraph_duration" in hz:
		hz.set("telegraph_duration", telegraph_sec)
	var target_pos: Vector2 = _bahula_ref.global_position + offset_px
	target_pos.x = clampf(target_pos.x, 260.0, 1940.0)
	target_pos.y = clampf(target_pos.y, 240.0, altar_danger_max_y - 95.0)
	hz.global_position = target_pos
	if get_parent() != null:
		get_parent().add_child(hz)
	else:
		get_tree().current_scene.add_child(hz)


func _refresh_visual() -> void:
	if name_label != null:
		name_label.text = "Calon Arang — Bertobat" if is_repented else ("Calon Arang — Fase %d/3" % current_phase)
	if shield_core_ring != null:
		shield_core_ring.color = Color(0.55, 0.96, 0.65, 0.92) if is_repented else (
			Color(0.98, 0.84, 0.25, 0.92) if is_vulnerable else Color(0.84, 0.44, 1.0, 0.88)
		)
	if state_label != null:
		if is_repented:
			state_label.text = "[KUTUKAN SIRNA — BERSIMPUH SADAR]"
			state_label.modulate = Color(0.76, 1.0, 0.72)
		elif is_vulnerable:
			state_label.text = "[GOYAH! Tabib Wira Maju & Tekan E Lempar Penawar!]"
			state_label.modulate = Color(1.0, 0.94, 0.42)
		else:
			state_label.text = "[AMARAH %d/%d — Tebas Langsung dengan Mpu Bahula!]" % [resolve_hp, resolve_max]
			state_label.modulate = Color(0.95, 0.68, 1.0)


func _spawn_floating_text(text: String, color: Color) -> void:
	var lbl: Label = Label.new()
	lbl.text = text
	lbl.modulate = color
	lbl.position = Vector2(-92, -104)
	lbl.z_index = 28
	add_child(lbl)
	var tw: Tween = create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 32.0, 0.85)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.85)
	tw.chain().tween_callback(lbl.queue_free)
