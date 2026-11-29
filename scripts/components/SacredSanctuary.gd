extends Area2D
## SacredSanctuary — Lingkaran Mantra Suci Posko Selatan Stage 4.
## Tabib Wira melontarkan Penawar Suci dari titik ini saat Perisai Teluh Calon Arang retak (Vulnerable 25 detik).

signal launch_penawar_requested()

@onready var outer_ring: Polygon2D = $OuterRing
@onready var core_glow: Polygon2D = $CoreGlow
@onready var title_label: Label = $TitleLabel
@onready var state_label: Label = $StateLabel

var _pulse: float = 0.0


func _process(delta: float) -> void:
	_pulse += delta
	var ready_to_fire: bool = GameManager.boss_is_vulnerable and not GameManager.ready_potions.is_empty()
	if outer_ring != null:
		if ready_to_fire:
			outer_ring.color = Color(1.0, 0.88, 0.22, 0.72 + 0.25 * sin(_pulse * 7.0))
			outer_ring.scale = Vector2.ONE * (0.98 + 0.08 * sin(_pulse * 7.0))
		elif GameManager.boss_is_vulnerable:
			outer_ring.color = Color(0.42, 0.92, 0.62, 0.52 + 0.22 * sin(_pulse * 4.5))
			outer_ring.scale = Vector2.ONE
		else:
			outer_ring.color = Color(0.82, 0.72, 0.38, 0.34 + 0.14 * sin(_pulse * 2.5))
			outer_ring.scale = Vector2.ONE
	if core_glow != null:
		core_glow.color = Color(1.0, 0.95, 0.45, 0.85 if ready_to_fire else 0.42)
	if state_label != null:
		if ready_to_fire:
			state_label.text = "[★ SIAP! Tekan E Lontarkan Penawar Suci!]"
			state_label.modulate = Color(1.0, 0.96, 0.5)
		elif GameManager.boss_is_vulnerable:
			state_label.text = "[Celah Terbuka %.0fs • Racik Penawar [R]]" % ceilf(GameManager.boss_vulnerable_timer)
			state_label.modulate = Color(0.75, 1.0, 0.82)
		else:
			state_label.text = "[Tunggu Bahula Hancurkan 2 Pilar Segel]"
			state_label.modulate = Color(0.92, 0.84, 0.98)


func can_interact(_actor: Node) -> bool:
	return true


func get_interaction_prompt(actor: Node) -> String:
	if actor != null and actor.name == "PlayerBahula":
		if GameManager.boss_is_vulnerable:
			return "[Tab] Kembali ke Tabib Wira untuk Melontarkan Penawar Suci dari Posko!"
		return "[E] Periksa Lingkaran Mantra Suci (Tebas 2 Pilar Segel dulu)"
	if not GameManager.boss_is_vulnerable:
		return "[E] Periksa Lingkaran Mantra — Hancurkan 2 Pilar Segel dengan Bahula [Tab] dulu"
	var potion: Dictionary = GameManager.get_selected_potion()
	if not potion.is_empty():
		return "[E] Lontarkan Penawar Suci (%s) ke Perisai Calon Arang!" % String(potion.get("label", "Penawar Suci"))
	return "[E] Perisai Retak! Tekan [R] racik Penawar Suci lalu tekan [E] di sini"


func interact(actor: Node) -> void:
	if actor != null and actor.name == "PlayerBahula":
		EventBus.feedback_requested.emit(
			"INFO",
			"TUGAS TABIB WIRA",
			"Pelontaran Penawar Suci dipimpin Tabib Wira dari Lingkaran Mantra Posko. Tekan [Tab] kembali ke Tabib!"
		)
		return
	launch_penawar_requested.emit()
