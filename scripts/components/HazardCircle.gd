extends Area2D
## HazardCircle — Lingkaran kabut beracun di lantai Altar Kuil Durga (Boss Fase 2 & Fase 3).
## Memberi telegraph 1.5 detik sebelum meledak agar Mpu Bahula dapat menghindar memakai Dash / Sprint.

@export var telegraph_duration: float = 1.5
@export var blast_damage: int = 16

@onready var outer_ring: Polygon2D = $OuterRing
@onready var fill_telegraph: Polygon2D = $FillTelegraph
@onready var warning_label: Label = $WarningLabel

var _timer: float = 0.0
var _erupted: bool = false


func _ready() -> void:
	_timer = telegraph_duration
	EventBus.boss_phase_broken.connect(_on_clear_requested)
	EventBus.stage_won.connect(_on_stage_ended)
	EventBus.stage_lost.connect(_on_stage_ended)


func _on_clear_requested(_p: int, _r: int) -> void:
	queue_free()


func _on_stage_ended(_s: Dictionary) -> void:
	queue_free()


func _physics_process(delta: float) -> void:
	if _erupted or GameManager.is_gameplay_blocked():
		return

	_timer -= delta
	var progress: float = clampf(1.0 - (_timer / maxf(0.01, telegraph_duration)), 0.0, 1.0)
	if fill_telegraph != null:
		var s: float = lerpf(0.18, 1.0, progress)
		fill_telegraph.scale = Vector2(s, s)
		fill_telegraph.color = Color(0.78, 0.18, 0.88, 0.28 + 0.45 * progress)
	if outer_ring != null:
		outer_ring.color = Color(1.0, 0.42, 0.96, 0.65 + 0.35 * sin(progress * PI * 6.0))
	if warning_label != null:
		warning_label.text = "⚠ AWAS KABUT! %.1fs" % maxf(0.0, _timer)

	if _timer <= 0.0:
		_erupt()


func _erupt() -> void:
	_erupted = true
	if outer_ring != null:
		outer_ring.color = Color(1.0, 0.22, 0.45, 0.95)
	if fill_telegraph != null:
		fill_telegraph.scale = Vector2.ONE
		fill_telegraph.color = Color(0.75, 0.12, 0.68, 0.88)
	if warning_label != null:
		warning_label.text = "LEDUM KABUT TELUH!"

	for body in get_overlapping_bodies():
		if body != null and body.name == "PlayerBahula" and body.has_method("take_damage"):
			if body.has_method("is_invulnerable") and body.is_invulnerable():
				continue
			body.take_damage(blast_damage, global_position)

	var tw: Tween = create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.35)
	tw.chain().tween_callback(queue_free)
