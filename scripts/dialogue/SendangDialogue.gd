extends "res://scripts/dialogue/WatesView.gd"
## Pengendali dialog pasien Stage 2 (Mbok Ranti & Ki Jaya). Memakai ulang tata letak WatesView.
const Lines = preload("res://scripts/dialogue/SendangLines.gd")
const SOURCE := "dialogue"
const HOLD := 0.7

@onready var sim = get_parent()

var state: Dictionary = {}
var mode := ""
var patient: Node
var bottle := -1
var bottle_uid := -1
var pages := []
var index := 0
var after := ""
var right_id := ""
var faces := {}
var skip_time := 0.0
var holding := false
var _started := false
var _hud_was_visible := false
var _note := ""


func begin() -> void:
	if _started:
		return
	state = sim.dialogue_state if "dialogue_state" in sim else {}
	for p in sim.patients_container.get_children():
		p.conversation_requested.connect(visit)
	EventBus.stage_won.connect(_on_stage_ended)
	EventBus.stage_lost.connect(_on_stage_ended)
	_started = true

	if GameManager.stage_ended or not GameManager._outcome.is_empty():
		return
	if state.has("pending_cured"):
		_resume_pending_cured()


func _resume_pending_cured() -> void:
	var pending: Variant = state.get("pending_cured")
	if not pending is Dictionary:
		state.erase("pending_cured")
		return
	var pid: String = str(pending.get("id", ""))
	if pid not in Lines.DIALOG_PATIENTS:
		state.erase("pending_cured")
		return
	var target: Node = null
	for p in sim.patients_container.get_children():
		if p.patient_id == pid:
			target = p
			break
	if target == null:
		state.erase("pending_cured")
		return
	patient = target
	var ev: int = int(pending.get("evidence", GameManager.sendang_evidence))
	_talk(Lines.cured_reply(pid, ev), pid, "cured")


func _audio_node() -> Node:
	var audio := sim.get_node_or_null("AudioSendang")
	return audio if audio != null else sim.get_node_or_null("Stage01Audio")


func _claim() -> void:
	if not mode.is_empty():
		return
	_hud_was_visible = sim.game_hud.visible
	if sim.game_hud.desk != null:
		typing_rate = [0.6, 1.0, 2.0][sim.game_hud.desk.setting("speed")]
		typing_sound = sim.game_hud.desk.setting("typing")
	sim.game_hud.hide()
	subtitle.hide()
	GameManager.set_modal_open(SOURCE, true)
	GameManager.set_plague_paused(SOURCE, true)
	var audio := _audio_node()
	if audio != null and audio.has_method("dialogue_volume"):
		audio.dialogue_volume(true)
	fade_in()


func _release() -> void:
	_reset_hold()
	mode = ""
	patient = null
	pages = []
	actions.clear()
	hide()
	bg.hide()
	canvas.hide()
	sim.game_hud.visible = _hud_was_visible
	GameManager.set_modal_open(SOURCE, false)
	GameManager.set_plague_paused(SOURCE, false)
	var audio := _audio_node()
	if audio != null and audio.has_method("dialogue_volume"):
		audio.dialogue_volume(false)
	GameManager._schedule_save()


func _talk(rows: Array, partner_id: String, end := "") -> void:
	_claim()
	mode = "speech"
	after = end
	right_id = partner_id
	pages = rows
	index = 0
	faces = {"wira": "ramah" if end == "cured" else "prihatin", partner_id: "sembuh" if end == "cured" else "sakit"}
	_line()


func _line() -> void:
	var row: Array = pages[index]
	var actor: String = row[0]
	faces[actor] = row[1]
	var verb := "Lanjutkan"
	if index == pages.size() - 1:
		verb = {"diagnose": "Mulai pemeriksaan", "review": "Lihat diagnosis", "cured": "Selesai"}.get(after, "Selesai")
	set_line(row, "wira", right_id, faces, verb)


func advance() -> void:
	if mode != "speech":
		return
	if body.visible_characters < raw.length():
		body.visible_characters = raw.length()
		return
	index += 1
	if index >= pages.size():
		finish_lines()
	else:
		_line()


func finish_lines() -> void:
	if mode != "speech":
		return
	_reset_hold()
	match after:
		"diagnose":
			if patient != null:
				if not patient.is_diagnosed:
					patient._diagnose(true)
				state["exam_" + patient.patient_id] = true
				_diagnosis(not GameManager.ready_potions.is_empty())
			else:
				_release()
		"review":
			if patient != null:
				_diagnosis(not GameManager.ready_potions.is_empty())
			else:
				_release()
		"cured":
			if patient != null:
				state["cured_" + patient.patient_id] = true
			state.erase("pending_cured")
			_release()
		_:
			_release()


func _has_herb_or_potion(herb_ids: Array, required_tag: String) -> bool:
	for hid in herb_ids:
		if GameManager.get_herb_count(hid) > 0 or int(GameManager.bahula_expedition_pouch.get(hid, 0)) > 0:
			return true
	for item in GameManager.ready_potions:
		if required_tag in item.get("tags", []):
			return true
	return false


func _needs_west(p: Node) -> bool:
	if "teluh_urat_hitam" not in p.current_symptoms:
		return false
	return not _has_herb_or_potion(["bangle", "kayu_secang"], "peluruh_teluh")


func _needs_east(p: Node) -> bool:
	if "belenggu_sukma" not in p.current_symptoms:
		return false
	return not _has_herb_or_potion(["biji_pala", "kumis_kucing"], "penjernih_sukma")


func visit(p: Node, actor: Node) -> void:
	if not mode.is_empty() or GameManager.is_gameplay_blocked() or GameManager.is_switching_camera or GameManager.returning_to_menu:
		return
	if actor == sim.player_bahula:
		EventBus.feedback_requested.emit(
			"INFO",
			"TUGAS TABIB WIRA",
			"Hanya Tabib Wira yang bisa mendiagnosa dan mengobati %s. Tekan [Tab] untuk kembali ke Tabib." % p.patient_name
		)
		return
	if p.is_cured:
		var greeting: String = (
			Lines.cured_greeting(p.patient_id)
			if p.patient_id in Lines.DIALOG_PATIENTS
			else "%s: \"Terima kasih Tabib Wira! Berkat ilmu Usada, tubuhku sudah segar kembali.\"" % p.patient_name
		)
		EventBus.feedback_requested.emit("GOOD", "WARGA PULIH", greeting)
		return

	patient = p
	if p.patient_id in Lines.DIALOG_PATIENTS:
		if not p.is_diagnosed:
			var rows := Lines.first_exam(p.patient_id, _needs_west(p), _needs_east(p), GameManager.sendang_evidence)
			_talk(rows, p.patient_id, "diagnose")
		else:
			_diagnosis(not GameManager.ready_potions.is_empty())
	else:
		if not p.is_diagnosed:
			p._diagnose(true)
		_diagnosis(not GameManager.ready_potions.is_empty())


func _diagnosis(choose := false) -> void:
	_claim()
	GameManager.last_diagnosed_patient_id = patient.patient_id
	mode = "patient"
	bottle = clampi(GameManager.selected_potion_index, 0, GameManager.ready_potions.size() - 1) if choose and not GameManager.ready_potions.is_empty() else -1
	if patient.current_symptoms.size() < patient.original_symptom_count:
		_note = "Pasien pulih sebagian. Cukup penuhi khasiat untuk gejala yang tersisa."
	elif patient.current_symptoms.size() == 3:
		_note = "Satu herbal dapat memiliki beberapa khasiat. Penuhi ketiga kebutuhan pasien dalam satu ramuan."
	else:
		_note = "Racik satu ramuan yang memenuhi semua khasiat di atas."
	GameManager._save_checkpoint()
	_refresh_card()


func _refresh_card() -> void:
	if bottle >= 0 and bottle < GameManager.ready_potions.size():
		bottle_uid = int(GameManager.ready_potions[bottle].uid)
	else:
		bottle_uid = -1
	patient_card(patient, bottle, _note)


func _give() -> void:
	if mode != "patient" or bottle < 0 or patient == null or patient.is_cured:
		return
	if bottle >= GameManager.ready_potions.size() or int(GameManager.ready_potions[bottle].uid) != bottle_uid:
		_diagnosis(true)
		return
	mode = "applying"
	GameManager.select_potion(bottle)
	var result: Dictionary = patient._apply_selected_potion()
	if GameManager.stage_ended:
		_release()
		return
	var status: String = String(result.get("status", "FAIL"))
	if patient.patient_id in Lines.DIALOG_PATIENTS:
		if patient.is_cured:
			var ev: int = GameManager.sendang_evidence
			state["pending_cured"] = {"id": patient.patient_id, "evidence": ev}
			GameManager._save_checkpoint()
			_talk(Lines.cured_reply(patient.patient_id, ev), patient.patient_id, "cured")
		elif status == "PARTIAL":
			GameManager._save_checkpoint()
			_talk(Lines.partial_reply(patient.patient_id, patient.current_symptoms), patient.patient_id, "review")
		else:
			GameManager._save_checkpoint()
			_release()
	elif status == "PARTIAL":
		GameManager._save_checkpoint()
		_diagnosis(not GameManager.ready_potions.is_empty())
	else:
		GameManager._save_checkpoint()
		_release()


func _on_stage_ended(_summary: Dictionary) -> void:
	if not mode.is_empty():
		_release()


func act(id: String) -> void:
	if mode != "patient" or not actions.has(id):
		return
	match id:
		"back", "close":
			_release()
		"book":
			var selected: String = patient.patient_id
			_release()
			sim.lontar_ui.open_lontar(2, selected)
		"brew":
			_release()
			sim._on_cauldron_requested()
		"prev", "next":
			bottle = posmod(bottle + (1 if id == "next" else -1), GameManager.ready_potions.size())
			_refresh_card()
		"give":
			_give()


func _reset_hold() -> void:
	holding = false
	skip_time = 0.0
	progress.size.x = 0.0


func _input(event: InputEvent) -> void:
	if mode.is_empty():
		return
	get_viewport().set_input_as_handled()
	if mode == "applying":
		return
	if event is InputEventMouseMotion:
		var hovered := hit(event.position)
		for id in actions:
			actions[id].modulate = Color(1.22, 1.22, 1.22) if id == hovered else Color.WHITE
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if not event.pressed:
			_reset_hold()
		elif mode == "speech":
			if Rect2(94, 643, 260, 56).has_point(canvas.get_global_transform().affine_inverse() * event.position):
				holding = true
			else:
				advance()
		else:
			act(hit(event.position))
	if event is InputEventKey and not event.echo:
		var code: int = event.keycode if event.keycode else event.physical_keycode
		if not event.pressed:
			if code == KEY_ESCAPE:
				_reset_hold()
			return
		if mode == "speech":
			if code == KEY_ESCAPE:
				holding = true
			elif code in [KEY_E, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
				advance()
		else:
			match code:
				KEY_ESCAPE:
					act("back")
				KEY_LEFT:
					act("prev")
				KEY_RIGHT:
					act("next")
				KEY_L:
					act("book")
				KEY_R:
					act("brew")
				KEY_ENTER, KEY_KP_ENTER:
					act("give")


func _process(delta: float) -> void:
	if not _started or mode != "speech":
		return
	type_line(delta)
	if holding:
		skip_time += delta
		progress.size.x = minf(skip_time / HOLD, 1.0) * 42.0
		if skip_time >= HOLD:
			finish_lines()
