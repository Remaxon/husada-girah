extends Node2D
## CalonArangBoss — Final Boss Stage 4 di Altar Kuil Durga (3 Fase Perisai Teluh).
## Fase 1 (Kabut Amarah), Fase 2 (Bisa Lipyakara), Fase 3 (Murka Walu Nateng Girah).
## Kebal senjata fisik biasa saat Perisai Teluh utuh; retak 25 detik setelah 2 Pilar Segel hancur,
## lalu hanya bisa ditembus oleh Penawar Suci racikan Tabib Wira.

const ProjectileScene = preload("res://scenes/entities/EnemyProjectile.tscn")
const HazardCircleScene = preload("res://scenes/components/HazardCircle.tscn")

@export var altar_danger_max_y: float = 1110.0

@onready var shield_dome: Polygon2D = $ShieldDome
@onready var shield_core_ring: Polygon2D = $ShieldCoreRing
@onready var body_visual: Polygon2D = $BodyVisual
@onready var book_visual: Polygon2D = $BookLipyakara
@onready var shatter_particles: CPUParticles2D = $ShatterParticles
@onready var name_label: Label = $NameLabel
@onready var state_label: Label = $StateLabel

var current_phase: int = 1
var is_vulnerable: bool = false
var _attack_timer: float = 2.0
var _hazard_timer: float = 3.2
var _pulse: float = 0.0
var _bahula_ref: Node2D = null
var _feedback_cd: float = 0.0


func _ready() -> void:
	_refresh_visual()


func set_target_bahula(bahula_node: Node2D) -> void:
	_bahula_ref = bahula_node


func set_phase_visual(phase_num: int, vulnerable: bool) -> void:
	current_phase = phase_num
	is_vulnerable = vulnerable
	_attack_timer = 1.6
	_hazard_timer = 2.4
	_refresh_visual()


func set_vulnerable_state(vulnerable: bool) -> void:
	is_vulnerable = vulnerable
	_refresh_visual()


func play_shield_shatter_effect() -> void:
	if shatter_particles != null:
		shatter_particles.restart()
		shatter_particles.emitting = true
	if body_visual != null:
		body_visual.color = Color(1.0, 0.94, 0.52)
		var tw: Tween = create_tween()
		tw.tween_property(body_visual, "color", Color(0.42, 0.08, 0.22), 0.35)
	_spawn_floating_text("PERISAI HANCUR!", Color(1.0, 0.9, 0.26))


func take_boss_damage(_amount: int, _kb_dir: Vector2) -> void:
	if GameManager.stage_ended:
		return
	if is_vulnerable:
		_spawn_floating_text("CELAH TERBUKA! Lontarkan Penawar Suci!", Color(1.0, 0.92, 0.36))
		if _feedback_cd <= 0.0:
			_feedback_cd = 2.0
			EventBus.feedback_requested.emit(
				"INFO",
				"PERISAI RETAK — BUTUH PENAWAR SUCI!",
				"Celah Perisai sudah terbuka! Beralih ke Tabib Wira [Tab], racik Penawar Suci [R], lalu tekan [E] di Lingkaran Posko!"
			)
		return

	if shield_dome != null:
		shield_dome.color = Color(0.95, 0.55, 1.0, 0.85)
		var tw: Tween = create_tween()
		tw.tween_property(shield_dome, "color", Color(0.58, 0.16, 0.84, 0.44), 0.2)
	_spawn_floating_text("KEBAL! (0 DMG)", Color(0.95, 0.65, 1.0))
	if _feedback_cd <= 0.0:
		_feedback_cd = 1.8
		EventBus.feedback_requested.emit(
			"FAIL",
			"PERISAI TELUH KEBAL!",
			"KEBAL! Buka celah Pilar Segel & gunakan Penawar Suci!"
		)


func _physics_process(delta: float) -> void:
	_pulse += delta
	if _feedback_cd > 0.0:
		_feedback_cd = maxf(0.0, _feedback_cd - delta)

	if book_visual != null:
		book_visual.position.y = -18.0 + sin(_pulse * 3.0) * 5.0

	if shield_dome != null:
		if is_vulnerable:
			var flicker: float = 0.25 + 0.22 * sin(_pulse * 12.0)
			shield_dome.color = Color(0.98, 0.78, 0.2, flicker)
			shield_dome.scale = Vector2.ONE * (0.96 + 0.04 * sin(_pulse * 9.0))
		else:
			var a: float = 0.36 + 0.16 * sin(_pulse * 3.4)
			shield_dome.color = Color(0.58, 0.16, 0.84, a)
			shield_dome.scale = Vector2.ONE * (0.98 + 0.03 * sin(_pulse * 3.4))

	if GameManager.is_gameplay_blocked() or GameManager.stage_ended or not GameManager.is_boss_stage:
		return

	var bahula_in_arena: bool = (
		_bahula_ref != null
		and is_instance_valid(_bahula_ref)
		and GameManager.active_character == GameManager.ActiveCharacter.BAHULA
		and _bahula_ref.global_position.y < altar_danger_max_y
		and not GameManager.is_position_in_safe_zone(_bahula_ref.global_position)
	)
	if not bahula_in_arena:
		return

	_attack_timer -= delta
	if _attack_timer <= 0.0:
		if current_phase == 1:
			_fire_orb_wave(3, 0.34, 200.0, 12)
			_attack_timer = 2.6
		elif current_phase == 2:
			_fire_orb_wave(2, 0.26, 215.0, 13)
			_attack_timer = 2.9
		else:
			_fire_orb_wave(5, 0.26, 225.0, 14)
			_attack_timer = 2.3

	if current_phase >= 2:
		_hazard_timer -= delta
		if _hazard_timer <= 0.0:
			_spawn_hazard_circle()
			_hazard_timer = 3.8 if current_phase == 2 else 2.8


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
		proj.global_position = global_position + dir * 46.0
		if get_parent() != null:
			get_parent().add_child(proj)
		else:
			get_tree().current_scene.add_child(proj)
		if proj.has_method("setup"):
			proj.setup(dir, speed_px, dmg)


func _spawn_hazard_circle() -> void:
	if _bahula_ref == null or not is_instance_valid(_bahula_ref):
		return
	var hz: Area2D = HazardCircleScene.instantiate()
	var target_pos: Vector2 = _bahula_ref.global_position
	target_pos.y = minf(target_pos.y, altar_danger_max_y - 90.0)
	hz.global_position = target_pos
	if get_parent() != null:
		get_parent().add_child(hz)
	else:
		get_tree().current_scene.add_child(hz)


func _refresh_visual() -> void:
	if name_label != null:
		name_label.text = "Calon Arang — Fase %d/3" % current_phase
	if shield_core_ring != null:
		shield_core_ring.color = Color(0.98, 0.84, 0.25, 0.92) if is_vulnerable else Color(0.84, 0.44, 1.0, 0.88)
	if state_label != null:
		if is_vulnerable:
			state_label.text = "[PERISAI RETAK — Lontarkan Penawar Suci!]"
			state_label.modulate = Color(1.0, 0.94, 0.42)
		else:
			state_label.text = "[PERISAI TELUH AKTIF — KEBAL FISIK]"
			state_label.modulate = Color(0.95, 0.68, 1.0)


func _spawn_floating_text(text: String, color: Color) -> void:
	var lbl: Label = Label.new()
	lbl.text = text
	lbl.modulate = color
	lbl.position = Vector2(-86, -104)
	lbl.z_index = 28
	add_child(lbl)
	var tw: Tween = create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 32.0, 0.85)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.85)
	tw.chain().tween_callback(lbl.queue_free)
