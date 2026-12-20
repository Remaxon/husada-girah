extends Area2D
## EnemyProjectile — Proyektil kabut ungu lambat dari Murid Teluh Awal (12 damage).
## Menghilang jika mengenai tembok/batas kabut, atau memberi damage ke Mpu Bahula (kecuali saat Dash).

@export var speed: float = 215.0
@export var damage: int = 12
@export var lifetime: float = 3.2

var _direction: Vector2 = Vector2.DOWN
var _age: float = 0.0

@onready var outer_glow: Polygon2D = $OuterGlow
@onready var core_orb: Polygon2D = $CoreOrb


func _ready() -> void:
	add_to_group("enemy_projectiles")
	body_entered.connect(_on_body_entered)
	EventBus.all_patients_cured.connect(queue_free)


func get_flight_dir() -> Vector2:
	return _direction


func setup(direction: Vector2, speed_px: float = 215.0, dmg: int = 12) -> void:
	_direction = direction.normalized() if direction.length_squared() > 0.001 else Vector2.DOWN
	speed = speed_px
	damage = dmg


func _physics_process(delta: float) -> void:
	if GameManager.is_gameplay_blocked():
		return

	_age += delta
	if _age >= lifetime:
		queue_free()
		return

	global_position += _direction * speed * delta
	if outer_glow != null:
		outer_glow.rotation += delta * 4.5
	if core_orb != null:
		var pulse: float = 0.9 + 0.15 * sin(_age * 14.0)
		core_orb.scale = Vector2(pulse, pulse)


func _on_body_entered(body: Node2D) -> void:
	if body == null:
		return
	if body.name == "PlayerBahula":
		if body.has_method("is_invulnerable") and body.is_invulnerable():
			return
		if body.has_method("take_damage"):
			body.take_damage(damage, global_position)
		queue_free()
		return

	queue_free()
