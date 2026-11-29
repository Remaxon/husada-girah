extends Area2D
## MpuBharada — NPC Mpu Bharada di Posko Aman Selatan Stage 4 (Altar Kuil Durga).
## Membantu menjaga Lingkaran Mantra Suci dan memberi arahan strategi mengalahkan Calon Arang.

@onready var aura_ring: Polygon2D = $AuraRing
var _pulse: float = 0.0


func _process(delta: float) -> void:
	_pulse += delta
	if aura_ring != null:
		aura_ring.color = Color(0.95, 0.85, 0.36, 0.34 + 0.18 * sin(_pulse * 3.0))


func can_interact(_actor: Node) -> bool:
	return true


func get_interaction_prompt(_actor: Node) -> String:
	return "[E] Bicara dengan Mpu Bharada (Arahan Penawar Suci Boss)"


func interact(_actor: Node) -> void:
	EventBus.bharada_briefing_requested.emit()
