extends Area2D
## SacredSanctuary — Batu Prasasti Mantra Pelindung Titipan Mpu Bharada di Serambi Selatan Stage 4.
## Menjaga zona aman serambi & memulihkan tenaga saat duel, serta menampilkan status peluang lempar Penawar Suci.

signal launch_penawar_requested()

@onready var outer_ring: Polygon2D = $OuterRing
@onready var core_glow: Polygon2D = $CoreGlow
@onready var title_label: Label = $TitleLabel
@onready var state_label: Label = $StateLabel

var _pulse: float = 0.0


func _process(delta: float) -> void:
	_pulse += delta
	var ready_to_throw: bool = GameManager.boss_is_vulnerable and not GameManager.ready_potions.is_empty()
	if outer_ring != null:
		if ready_to_throw:
			outer_ring.color = Color(1.0, 0.88, 0.22, 0.70 + 0.24 * sin(_pulse * 7.0))
			outer_ring.scale = Vector2.ONE * (0.98 + 0.07 * sin(_pulse * 7.0))
		elif GameManager.boss_is_vulnerable:
			outer_ring.color = Color(0.42, 0.92, 0.62, 0.50 + 0.20 * sin(_pulse * 4.5))
			outer_ring.scale = Vector2.ONE
		else:
			outer_ring.color = Color(0.84, 0.74, 0.40, 0.36 + 0.14 * sin(_pulse * 2.5))
			outer_ring.scale = Vector2.ONE
	if core_glow != null:
		core_glow.color = Color(1.0, 0.95, 0.48, 0.82 if ready_to_throw else 0.46)
	if title_label != null:
		title_label.text = "Prasasti Mantra Mpu Bharada"
	if state_label != null:
		if ready_to_throw:
			state_label.text = "[KABUT TERBUKA! Maju ke Aula & Lempar [E] ke Calon Arang!]"
			state_label.modulate = Color(1.0, 0.96, 0.5)
		elif GameManager.boss_is_vulnerable:
			state_label.text = "[Goyah %.0fs • Racik Penawar [R] lalu Maju ke Aula!]" % ceilf(GameManager.boss_vulnerable_timer)
			state_label.modulate = Color(0.75, 1.0, 0.82)
		else:
			state_label.text = "[Prasasti Pelindung Serambi • Duel Bahula Kuras Amarah Boss]"
			state_label.modulate = Color(0.95, 0.90, 0.72)


func can_interact(_actor: Node) -> bool:
	return true


func get_interaction_prompt(actor: Node) -> String:
	if actor != null and actor.name == "PlayerBahula":
		if GameManager.boss_is_vulnerable:
			return "[Tab] Ganti ke Tabib Wira untuk Masuk Aula & Lempar Penawar Suci!"
		return "[E] Baca Prasasti Titipan Mpu Bharada"
	if GameManager.boss_is_vulnerable:
		if not GameManager.ready_potions.is_empty():
			return "[E] Kabut Padam! Berlari Masuk Aula & Tekan [E] Dekat Calon Arang!"
		return "[E] Calon Arang Goyah! Tekan [R] Racik Penawar Suci Lalu Maju ke Aula!"
	return "[E] Periksa Prasasti Mantra Titipan Mpu Bharada (Petunjuk Fase)"


func interact(actor: Node) -> void:
	if actor != null and actor.name == "PlayerBahula":
		EventBus.feedback_requested.emit(
			"INFO",
			"PRASASTI MANTRA TITIPAN MPU BHARADA",
			"Gulungan mantra dari Lemah Tulis menjaga Serambi ini tetap aman. Tebas langsung Calon Arang di aula sampai Bilah Amarahnya kosong!"
		)
		return
	if GameManager.boss_is_vulnerable:
		var msg: String = (
			"Kabut pemisah sedang PADAM! Berlarilah masuk ke aula mendekati Calon Arang yang tersungkur, lalu tekan [E] untuk melempar Penawar Suci langsung kepadanya!"
			if not GameManager.ready_potions.is_empty()
			else "Calon Arang sedang goyah! Tekan [R] untuk meracik Penawar Suci sekarang, lalu berlari masuk ke aula & tekan [E] di dekatnya!"
		)
		EventBus.feedback_requested.emit("PERFECT", "KABUT TERBUKA — MAJU LEMPAR PENAWAR!", msg)
	else:
		EventBus.feedback_requested.emit(
			"INFO",
			"PRASASTI MANTRA TITIPAN MPU BHARADA",
			"Siapkan Penawar Suci untuk gejala Fase %d di Kuali [R]. Lalu tekan [Tab] agar Mpu Bahula menebas Calon Arang sampai tersungkur (Stagger)!" % GameManager.boss_phase
		)
