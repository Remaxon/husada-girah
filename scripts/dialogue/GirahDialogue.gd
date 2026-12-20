extends "res://scripts/dialogue/SendangDialogue.gd"
## Pengendali dialog Ratna Manggali & kartu pemeriksaan 6 pasien Stage 3 dalam satu CanvasLayer.
const GirahLines = preload("res://scripts/dialogue/GirahLines.gd")


func begin() -> void:
	super.begin()
	if GameManager.stage_ended or not GameManager._outcome.is_empty():
		return
	if mode.is_empty() and not state.has("intro"):
		_talk_ratna(GirahLines.intro(), "intro")


func _talk_ratna(rows: Array, end_action: String) -> void:
	patient = null
	_claim()
	mode = "speech"
	after = end_action
	right_id = "ratna"
	pages = rows
	index = 0
	faces = {"wira": "prihatin", "bahula": "serius", "ratna": "prihatin"}
	_line()


func open_ratna() -> void:
	if not mode.is_empty() or GameManager.is_gameplay_blocked() or GameManager.is_switching_camera or GameManager.returning_to_menu or GameManager.stage_ended:
		return
	var left_actor: String = "bahula" if GameManager.active_character == GameManager.ActiveCharacter.BAHULA else "wira"
	var rem_seals: int = maxi(0, GameManager.total_seals - GameManager.deactivated_seals)
	var rem_patients: int = maxi(0, GameManager.total_patients - GameManager.cured_patients)
	_talk_ratna(GirahLines.revisit(left_actor, rem_seals, rem_patients), "ratna")


func close_ratna() -> void:
	if mode == "speech" and after in ["intro", "ratna"]:
		finish_lines()


func _line() -> void:
	if right_id == "ratna":
		var row: Array = pages[index]
		var actor: String = String(row[0])
		var left_id: String = String(row[3]) if row.size() > 3 else "wira"
		faces[actor] = String(row[1])
		if row.size() > 4 and not String(row[4]).is_empty():
			var other: String = left_id if actor == right_id else right_id
			faces[other] = String(row[4])
		var verb: String = "Lanjutkan"
		if index == pages.size() - 1:
			verb = "Mulai misi" if after == "intro" else "Selesai"
		set_line(row, left_id, right_id, faces, verb)
		return
	super._line()


func finish_lines() -> void:
	if mode != "speech":
		return
	if after == "intro":
		_reset_hold()
		state["intro"] = true
		_release()
		EventBus.feedback_requested.emit(
			"INFO",
			"BAB III   ·   PEDEPOKAN GIRAH",
			"Sembuhkan 6 warga desa & utus Mpu Bahula [Tab] memadamkan 3 Batu Segel Lipyakara."
		)
		if sim.game_hud.alerts != null:
			sim.game_hud.alerts.record(
				"Petunjuk Ratna Manggali",
				"Padamkan 3 Batu Segel Lipyakara di pelataran dan ngarai utara. Warga dengan Kutukan Kabut butuh paduan penawar racun dan herbal suci (Daun Bidara, Kayu Cendana, Bunga Kenanga)."
			)
		return
	if after == "ratna":
		_reset_hold()
		_release()
		return
	super.finish_lines()
