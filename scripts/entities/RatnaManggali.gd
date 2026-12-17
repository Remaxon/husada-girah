extends Area2D
## RatnaManggali — NPC Ratna Manggali di Lorong Tersembunyi Stage 3 (Zona Aman).
## Memberikan petunjuk rahasia tentang 3 Batu Segel Kitab Lipyakara & herbal sakral Nusantara.

@onready var aura_ring: Polygon2D = $AuraRing
var _pulse: float = 0.0


func _process(delta: float) -> void:
	_pulse += delta
	if aura_ring != null:
		aura_ring.color = Color(0.92, 0.78, 0.34, 0.3 + 0.2 * sin(_pulse * 3.0))


func can_interact(_actor: Node) -> bool:
	return true


func get_interaction_prompt(_actor: Node) -> String:
	if GameManager.current_stage == 4:
		return "[E] Bicara dengan Ratna Manggali (Misi Menyadarkan Calon Arang)"
	return "[E] Bicara dengan Ratna Manggali (Petunjuk Segel Lipyakara)"


func interact(_actor: Node) -> void:
	if GameManager.current_stage == 4:
		EventBus.stage4_ratna_briefing_requested.emit()
		return
	EventBus.ratna_dialog_requested.emit()
