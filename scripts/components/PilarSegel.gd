extends Node2D
## PilarSegel — Pilar Segel Kuil Durga yang menjaga Perisai Teluh Calon Arang (Stage 4).
## Mpu Bahula menghancurkan kedua Pilar Segel (Barat & Timur) untuk membuka celah Perisai Teluh 25 detik.

signal pillar_destroyed(pillar_id: int)

@export var pillar_id: int = 1
@export var pillar_name: String = "Pilar Segel Barat"
@export var max_hp: int = 40

@onready var aura_ring: Polygon2D = $AuraRing
@onready var pillar_body: Polygon2D = $PillarBody
@onready var crystal_core: Polygon2D = $CrystalCore
@onready var hit_body: StaticBody2D = $PillarHitBody
@onready var burst_particles: CPUParticles2D = $BurstParticles
@onready var hp_bar_bg: ColorRect = $HpBarBg
@onready var hp_bar_fill: ColorRect = $HpBarBg/HpBarFill
@onready var title_label: Label = $TitleLabel
@onready var state_label: Label = $StateLabel

var current_hp: int = 40
var is_destroyed: bool = false
var _pulse: float = 0.0


func _ready() -> void:
	reset_pillar(max_hp)


func _process(delta: float) -> void:
	_pulse += delta
	if aura_ring != null:
		if not is_destroyed:
			var a: float = 0.48 + 0.34 * sin(_pulse * 4.5 + float(pillar_id))
			aura_ring.color = Color(0.68, 0.22, 0.96, a)
			aura_ring.scale = Vector2.ONE * (0.94 + 0.08 * sin(_pulse * 4.5))
		else:
			aura_ring.color = Color(0.95, 0.78, 0.22, 0.22)
			aura_ring.scale = Vector2.ONE


func reset_pillar(new_max_hp: int) -> void:
	max_hp = new_max_hp
	current_hp = max_hp
	is_destroyed = false
	if hit_body != null:
		hit_body.set_deferred("collision_layer", 17)
	if title_label != null:
		title_label.text = pillar_name
	_refresh_visual()
	EventBus.boss_pillar_updated.emit(pillar_id, current_hp, max_hp)


func take_pillar_damage(amount: int, _kb_dir: Vector2) -> void:
	if is_destroyed or amount <= 0:
		return
	current_hp = maxi(0, current_hp - amount)
	_spawn_floating_text("-%d" % amount, Color(0.96, 0.76, 1.0))
	if pillar_body != null:
		pillar_body.color = Color(0.95, 0.88, 1.0)
		var tw: Tween = create_tween()
		tw.tween_property(pillar_body, "color", Color(0.28, 0.21, 0.38) if current_hp > 0 else Color(0.32, 0.3, 0.26), 0.16)
	EventBus.boss_pillar_updated.emit(pillar_id, current_hp, max_hp)

	if current_hp <= 0:
		_break_now()
	else:
		_refresh_visual()


func force_destroy() -> void:
	if is_destroyed:
		return
	current_hp = 0
	EventBus.boss_pillar_updated.emit(pillar_id, 0, max_hp)
	_break_now()


func _break_now() -> void:
	if is_destroyed:
		return
	is_destroyed = true
	if hit_body != null:
		hit_body.set_deferred("collision_layer", 0)
	if burst_particles != null:
		burst_particles.restart()
		burst_particles.emitting = true
	_spawn_floating_text("PILAR RUNTUH!", Color(0.98, 0.86, 0.24))
	ScoreManager.record_seal_deactivated(pillar_name)
	_refresh_visual()
	pillar_destroyed.emit(pillar_id)


func _refresh_visual() -> void:
	if hp_bar_fill != null:
		var ratio: float = clampf(float(current_hp) / float(maxi(1, max_hp)), 0.0, 1.0)
		hp_bar_fill.size.x = 64.0 * ratio
		hp_bar_fill.color = Color(0.86, 0.42, 1.0) if not is_destroyed else Color(0.45, 0.42, 0.36)
	if is_destroyed:
		if pillar_body != null:
			pillar_body.color = Color(0.32, 0.3, 0.28)
		if crystal_core != null:
			crystal_core.color = Color(0.96, 0.82, 0.25, 0.45)
		if state_label != null:
			state_label.text = "[HANCUR • Celah Terbuka]"
			state_label.modulate = Color(0.75, 1.0, 0.72)
	else:
		if pillar_body != null:
			pillar_body.color = Color(0.28, 0.21, 0.38)
		if crystal_core != null:
			crystal_core.color = Color(0.86, 0.42, 1.0, 1.0)
		if state_label != null:
			state_label.text = "[HP %d/%d • Tebas Spasi]" % [current_hp, max_hp]
			state_label.modulate = Color(0.96, 0.76, 1.0)


func _spawn_floating_text(text: String, color: Color) -> void:
	var lbl: Label = Label.new()
	lbl.text = text
	lbl.modulate = color
	lbl.position = Vector2(-54, -84)
	lbl.z_index = 25
	add_child(lbl)
	var tw: Tween = create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 28.0, 0.7)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.7)
	tw.chain().tween_callback(lbl.queue_free)
