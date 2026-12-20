extends "res://scripts/dialogue/WatesView.gd"
## Pengendali dialog Stage 4 (Gua Altar Dewi Durga): Ratna Manggali & Final Boss Calon Arang.
const Lines = preload("res://scripts/dialogue/DurgaLines.gd")
const SOURCE := "dialogue"
const HOLD := 0.7

@onready var sim = get_parent()

var state: Dictionary = {}
var mode := ""
var pages := []
var index := 0
var after := ""
var left_id := "wira"
var right_id := "ratna"
var faces := {}
var skip_time := 0.0
var holding := false
var _started := false
var _hud_was_visible := false
var _repent_callback: Callable = Callable()


func begin() -> void:
	if _started:
		return
	state = sim.dialogue_state if "dialogue_state" in sim else {}
	EventBus.stage_won.connect(_on_stage_ended)
	EventBus.stage_lost.connect(_on_stage_ended)
	_started = true
	if GameManager.stage_ended or not GameManager._outcome.is_empty():
		return
	if mode.is_empty() and not state.has("intro"):
		_talk(Lines.intro(), "intro")


func _audio_node() -> Node:
	return sim.get_node_or_null("Stage01Audio")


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
	var audio: Node = _audio_node()
	if audio != null and audio.has_method("dialogue_volume"):
		audio.dialogue_volume(true)
	fade_in()


func _release() -> void:
	_reset_hold()
	mode = ""
	pages = []
	actions.clear()
	hide()
	bg.hide()
	canvas.hide()
	sim.game_hud.visible = _hud_was_visible
	GameManager.set_modal_open(SOURCE, false)
	GameManager.set_plague_paused(SOURCE, false)
	var audio: Node = _audio_node()
	if audio != null and audio.has_method("dialogue_volume"):
		audio.dialogue_volume(false)
	GameManager._schedule_save()


func _talk(rows: Array, end_action: String) -> void:
	_claim()
	mode = "speech"
	after = end_action
	pages = rows
	index = 0
	faces = {"wira": "serius", "bahula": "serius", "ratna": "prihatin", "calon_arang": "murka"}
	_line()


func open_ratna() -> void:
	if not mode.is_empty() or GameManager.is_gameplay_blocked() or GameManager.is_switching_camera or GameManager.returning_to_menu or GameManager.stage_ended:
		return
	var left_actor: String = "bahula" if GameManager.active_character == GameManager.ActiveCharacter.BAHULA else "wira"
	_talk(Lines.revisit(left_actor, GameManager.boss_phase, GameManager.boss_is_vulnerable, not GameManager.ready_potions.is_empty()), "ratna")


func close_ratna() -> void:
	if mode == "speech" and after in ["intro", "ratna"]:
		finish_lines()


func play_phase_transition(next_phase: int) -> void:
	if GameManager.stage_ended:
		return
	var key: String = "phase_%d" % next_phase
	if state.has(key):
		return
	state[key] = true
	if not mode.is_empty():
		return
	if sim.lontar_ui.visible:
		sim.lontar_ui.close_lontar()
	if sim.alchemy_ui.visible:
		sim.alchemy_ui.close_alchemy()
	sim.game_hud.close_seal_detail_modal()
	sim.game_hud.close_inventory_modal()
	_talk(Lines.phase_transition(next_phase), "phase")


func play_repentance(on_done: Callable) -> void:
	if GameManager.stage_ended:
		return
	if sim.lontar_ui.visible:
		sim.lontar_ui.close_lontar()
	if sim.alchemy_ui.visible:
		sim.alchemy_ui.close_alchemy()
	sim.game_hud.close_seal_detail_modal()
	sim.game_hud.close_inventory_modal()
	_repent_callback = on_done
	if not mode.is_empty():
		_release()
	_talk(Lines.repentance(), "repent")


func _line() -> void:
	var row: Array = pages[index]
	var actor: String = String(row[0])
	left_id = String(row[3])
	right_id = String(row[4])
	faces[actor] = String(row[1])
	if row.size() > 5 and not String(row[5]).is_empty():
		var other: String = left_id if actor == right_id else right_id
		faces[other] = String(row[5])
	var verb: String = "Lanjutkan"
	if index == pages.size() - 1:
		verb = {
			"intro": "Hadapi Calon Arang",
			"repent": "Lihat hasil",
			"phase": "Lanjutkan duel",
			"ratna": "Selesai",
		}.get(after, "Selesai")
	set_line(row, left_id, right_id, faces, verb)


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
		"intro":
			state["intro"] = true
			_release()
			EventBus.feedback_requested.emit(
				"INFO",
				"BAB IV   ·   GUA ALTAR DEWI DURGA",
				"Siapkan Penawar Suci [R] lalu utus Mpu Bahula [Tab] menguras amarah Calon Arang hingga goyah!"
			)
			if sim.game_hud.alerts != null:
				sim.game_hud.alerts.record(
					"Permohonan Ratna Manggali",
					"Jangan bunuh Calon Arang. Kuras Bilah Amarahnya dengan Mpu Bahula hingga ia goyah (20 dtk), lalu Tabib Wira maju melempar Penawar Suci [E]."
				)
		"repent":
			state["repented"] = true
			var cb: Callable = _repent_callback
			_repent_callback = Callable()
			_release()
			if cb.is_valid():
				cb.call()
		_:
			_release()


func _on_stage_ended(_summary: Dictionary) -> void:
	_repent_callback = Callable()
	if not mode.is_empty():
		_release()


func _reset_hold() -> void:
	holding = false
	skip_time = 0.0
	progress.size.x = 0.0


func _input(event: InputEvent) -> void:
	if mode.is_empty():
		return
	get_viewport().set_input_as_handled()
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if not event.pressed:
			_reset_hold()
		elif Rect2(94, 643, 260, 56).has_point(canvas.get_global_transform().affine_inverse() * event.position):
			holding = true
		else:
			advance()
	if event is InputEventKey and not event.echo:
		var code: int = event.keycode if event.keycode else event.physical_keycode
		if not event.pressed:
			if code == KEY_ESCAPE:
				_reset_hold()
			return
		if code == KEY_ESCAPE:
			holding = true
		elif code in [KEY_E, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			advance()


func _process(delta: float) -> void:
	if not _started or mode != "speech":
		return
	type_line(delta)
	if holding:
		skip_time += delta
		progress.size.x = minf(skip_time / HOLD, 1.0) * 42.0
		if skip_time >= HOLD:
			finish_lines()
