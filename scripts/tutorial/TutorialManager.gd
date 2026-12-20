extends Node
## Pengontrol FSM berbasis event untuk Interactive Tutorial System Stage 1 (Dukuh Wates).
## Tidak memodifikasi naskah dialog, portrait, balancing, inventory, maupun mekanisme penyembuhan.

const Steps = preload("res://scripts/tutorial/TutorialSteps.gd")
const OverlayScene = preload("res://scenes/tutorial/TutorialOverlay.tscn")

const PAUSE_SOURCE := "tutorial"
const INTERACT_DISTANCE_PX: float = 112.0
const HERB_HINT_DISTANCE_PX: float = 96.0
const TOAST_DURATION_SEC: float = 3.4
const OFF_SCREEN_MARGIN: float = 44.0

var sim: Node2D
var overlay: CanvasLayer
var _started: bool = false
var _signals_connected: bool = false
var _mbok_sari: Node2D = null
var _sari_3d_entry: Dictionary = {}

# Sub-state transient (tidak disimpan ke autosave)
var _recipe_ready_for_cauldron: bool = false
var _formula_confirmed: bool = false
var _opened_cauldron_before_lontar: bool = false
var _toast_countdown: float = 0.0
var _prev_dialogue_mode: String = ""
var _hint_check_timer: float = 0.0
var _hint_queue: Array[Dictionary] = []
var _last_saved_state: String = ""
var _was_in_confirm: bool = false
var _cauldron_was_visible: bool = false
var _lontar_was_visible: bool = false


func _ready() -> void:
	sim = get_parent() as Node2D
	overlay = OverlayScene.instantiate() as CanvasLayer
	overlay.name = "TutorialOverlay"
	add_child(overlay)
	overlay.action_pressed.connect(_on_coach_action_pressed)
	overlay.skip_requested.connect(_on_skip_requested)
	overlay.skip_confirmed.connect(_on_skip_confirmed)
	overlay.skip_cancelled.connect(_on_skip_cancelled)


func begin() -> void:
	if _started:
		return
	_started = true
	if GameManager.current_stage != 1:
		GameManager.set_plague_paused(PAUSE_SOURCE, false)
		overlay.hide_all()
		return

	_mbok_sari = _find_mbok_sari()
	_cache_sari_3d_entry()
	_connect_signals()

	GameManager.tutorial_state = Steps.normalize(GameManager.tutorial_state)
	var t: Dictionary = GameManager.tutorial_state
	if not bool(t.get("enabled", false)) or Steps.is_terminal(t):
		GameManager.set_plague_paused(PAUSE_SOURCE, false)
		overlay.hide_all()
		return

	_reconcile_state(true)
	_apply_pause_state()
	_refresh_visuals()


func _exit_tree() -> void:
	_disconnect_signals()
	GameManager.set_plague_paused(PAUSE_SOURCE, false)


func _connect_signals() -> void:
	if _signals_connected:
		return
	_signals_connected = true
	EventBus.lontar_toggled.connect(_on_lontar_toggled)
	EventBus.cauldron_toggled.connect(_on_cauldron_toggled)
	EventBus.ready_potions_changed.connect(_on_ready_potions_changed)
	EventBus.herb_inventory_changed.connect(_on_inventory_changed)
	EventBus.patient_cured.connect(_on_patient_cured)
	EventBus.patient_diagnosed.connect(_on_patient_diagnosed)
	EventBus.active_character_changed.connect(_on_active_character_changed)
	EventBus.stage_won.connect(_on_stage_ended)
	EventBus.stage_lost.connect(_on_stage_ended)
	if sim != null and sim.alchemy_ui != null and sim.alchemy_ui.has_signal("selection_changed"):
		if not sim.alchemy_ui.selection_changed.is_connected(_on_cauldron_selection_changed):
			sim.alchemy_ui.selection_changed.connect(_on_cauldron_selection_changed)


func _disconnect_signals() -> void:
	if not _signals_connected:
		return
	_signals_connected = false
	if EventBus.lontar_toggled.is_connected(_on_lontar_toggled):
		EventBus.lontar_toggled.disconnect(_on_lontar_toggled)
	if EventBus.cauldron_toggled.is_connected(_on_cauldron_toggled):
		EventBus.cauldron_toggled.disconnect(_on_cauldron_toggled)
	if EventBus.ready_potions_changed.is_connected(_on_ready_potions_changed):
		EventBus.ready_potions_changed.disconnect(_on_ready_potions_changed)
	if EventBus.herb_inventory_changed.is_connected(_on_inventory_changed):
		EventBus.herb_inventory_changed.disconnect(_on_inventory_changed)
	if EventBus.patient_cured.is_connected(_on_patient_cured):
		EventBus.patient_cured.disconnect(_on_patient_cured)
	if EventBus.patient_diagnosed.is_connected(_on_patient_diagnosed):
		EventBus.patient_diagnosed.disconnect(_on_patient_diagnosed)
	if EventBus.active_character_changed.is_connected(_on_active_character_changed):
		EventBus.active_character_changed.disconnect(_on_active_character_changed)
	if EventBus.stage_won.is_connected(_on_stage_ended):
		EventBus.stage_won.disconnect(_on_stage_ended)
	if EventBus.stage_lost.is_connected(_on_stage_ended):
		EventBus.stage_lost.disconnect(_on_stage_ended)
	if sim != null and is_instance_valid(sim) and sim.alchemy_ui != null and is_instance_valid(sim.alchemy_ui):
		if sim.alchemy_ui.has_signal("selection_changed") and sim.alchemy_ui.selection_changed.is_connected(_on_cauldron_selection_changed):
			sim.alchemy_ui.selection_changed.disconnect(_on_cauldron_selection_changed)


func _find_mbok_sari() -> Node2D:
	if sim == null or sim.patients_container == null:
		return null
	var by_name: Node = sim.patients_container.get_node_or_null(Steps.MBOK_SARI_NODE)
	if by_name is Node2D:
		return by_name as Node2D
	for p in sim.patients_container.get_children():
		if "patient_id" in p and String(p.patient_id) == Steps.MBOK_SARI_ID and p is Node2D:
			return p as Node2D
	return null


func _cache_sari_3d_entry() -> void:
	_sari_3d_entry = {}
	var stage3d := _get_stage3d_ctrl()
	if stage3d == null or not ("patient_entries" in stage3d):
		return
	for entry in stage3d.patient_entries:
		if entry is Dictionary and entry.get("node_2d") == _mbok_sari:
			_sari_3d_entry = entry
			return


func _get_stage3d_ctrl() -> Node:
	if sim == null or sim.game_hud == null or not ("_stage3d_ctrl" in sim.game_hud):
		return null
	return sim.game_hud.get("_stage3d_ctrl") as Node


func _state() -> String:
	return String(GameManager.tutorial_state.get("state", Steps.INACTIVE))


func _set_state(next_state: String, persist: bool = true) -> void:
	var prev: String = _state()
	GameManager.tutorial_state["state"] = next_state
	if next_state == Steps.COMPLETED:
		GameManager.tutorial_state["completed"] = true
		GameManager.tutorial_state["enabled"] = false
	elif next_state == Steps.SKIPPED:
		GameManager.tutorial_state["skipped"] = true
		GameManager.tutorial_state["enabled"] = false

	if next_state != Steps.EXPLAIN_RECIPE:
		_recipe_ready_for_cauldron = false
	if next_state != Steps.COMPLETE_FORMULA and next_state != Steps.BREW_POTION:
		_formula_confirmed = false
	if next_state != Steps.OPEN_CAULDRON and next_state != Steps.SELECT_HERB:
		_opened_cauldron_before_lontar = false
	if next_state != Steps.HEAL_SUCCESS and overlay != null:
		overlay.hide_complete_toast()

	_apply_pause_state()
	if persist and (next_state != prev or next_state != _last_saved_state):
		_last_saved_state = next_state
		if next_state in [
			Steps.MOVE_TO_SARI,
			Steps.EXPLAIN_DIAGNOSIS,
			Steps.OPEN_LONTAR,
			Steps.EXPLAIN_RECIPE,
			Steps.OPEN_CAULDRON,
			Steps.RETURN_TO_SARI,
			Steps.HEAL_SUCCESS,
			Steps.EXPLAIN_PLAGUE,
			Steps.EXPLAIN_MINIMAP,
			Steps.COMPLETED,
			Steps.SKIPPED,
		]:
			GameManager._save_checkpoint()


func _apply_pause_state() -> void:
	var active := Steps.is_main_active(GameManager.tutorial_state)
	GameManager.set_plague_paused(PAUSE_SOURCE, active)


func _is_sari_diagnosed() -> bool:
	return _mbok_sari != null and "is_diagnosed" in _mbok_sari and bool(_mbok_sari.is_diagnosed)


func _is_sari_cured() -> bool:
	return _mbok_sari != null and "is_cured" in _mbok_sari and bool(_mbok_sari.is_cured)


func _sari_symptoms() -> Array[String]:
	return Steps.get_patient_symptoms(_mbok_sari)


func _dialogue_mode() -> String:
	if sim == null or sim.dialogue == null:
		return ""
	return String(sim.dialogue.mode)


func _dialogue_patient_is_sari() -> bool:
	if sim == null or sim.dialogue == null or sim.dialogue.patient == null:
		return false
	var p: Node = sim.dialogue.patient
	return "patient_id" in p and String(p.patient_id) == Steps.MBOK_SARI_ID


func _reconcile_state(is_restore: bool) -> void:
	var t: Dictionary = GameManager.tutorial_state
	if not bool(t.get("enabled", false)) or Steps.is_terminal(t):
		return

	var dmode := _dialogue_mode()
	var sari_cured := _is_sari_cured()
	var sari_diag := _is_sari_diagnosed()
	var has_valid_potion := Steps.find_potion_index_for_symptoms(_sari_symptoms(), false) >= 0

	if sari_cured:
		if bool(t.get("hud_plague_seen", false)) and bool(t.get("hud_minimap_seen", false)):
			_set_state(Steps.COMPLETED, is_restore)
		elif bool(t.get("hud_plague_seen", false)):
			_set_state(Steps.EXPLAIN_MINIMAP, false)
		elif dmode in ["speech", "applying"]:
			_set_state(Steps.WAIT_HEAL_DIALOGUE, false)
		elif is_restore:
			_set_state(Steps.EXPLAIN_PLAGUE, false)
		else:
			_set_state(Steps.HEAL_SUCCESS, false)
		return

	if has_valid_potion:
		if dmode == "patient" and _dialogue_patient_is_sari():
			_set_state(Steps.GIVE_POTION, false)
		else:
			_set_state(Steps.RETURN_TO_SARI, false)
		return

	if sari_diag:
		var st := _state()
		if sim.lontar_ui != null and sim.lontar_ui.visible:
			t["lontar_introduced"] = true
			_set_state(Steps.EXPLAIN_RECIPE, false)
		elif sim.alchemy_ui != null and sim.alchemy_ui.visible:
			_reevaluate_cauldron_state()
		elif dmode == "patient" and _dialogue_patient_is_sari():
			if st in [Steps.WAIT_INTRO, Steps.MOVE_TO_SARI, Steps.INTERACT_SARI, Steps.WAIT_EXAM_DIALOGUE, Steps.EXPLAIN_DIAGNOSIS]:
				_set_state(Steps.EXPLAIN_DIAGNOSIS, false)
			else:
				_set_state(Steps.OPEN_LONTAR if not bool(t.get("lontar_introduced", false)) else Steps.OPEN_CAULDRON, false)
		else:
			if not bool(t.get("lontar_introduced", false)):
				_set_state(Steps.OPEN_LONTAR, false)
			else:
				_set_state(Steps.OPEN_CAULDRON, false)
		return

	# Mbok Sari belum didiagnosis
	if not bool(sim.dialogue_state.get("intro", false)):
		_set_state(Steps.WAIT_INTRO, false)
	elif dmode == "speech":
		_set_state(Steps.WAIT_EXAM_DIALOGUE, false)
	else:
		_set_state(Steps.MOVE_TO_SARI, false)


func _process(delta: float) -> void:
	if not _started or GameManager.current_stage != 1:
		return

	if GameManager.stage_ended or GameManager.returning_to_menu:
		overlay.hide_all()
		return

	# Pantau konfirmasi lewati tutorial agar visual utama tetap rapi
	var in_confirm: bool = bool(overlay.is_confirm_visible())
	if in_confirm != _was_in_confirm:
		_was_in_confirm = in_confirm
		if in_confirm:
			overlay.hide_step_visuals()
			overlay.set_chrome_visible(Steps.is_main_active(GameManager.tutorial_state), false)
		else:
			_refresh_visuals()
	if in_confirm:
		return

	var dmode := _dialogue_mode()
	if dmode != _prev_dialogue_mode:
		_on_dialogue_mode_changed(_prev_dialogue_mode, dmode)
		_prev_dialogue_mode = dmode

	var t: Dictionary = GameManager.tutorial_state
	if Steps.is_main_active(t):
		_process_main_tutorial(delta, dmode)
	elif Steps.is_contextual_enabled(t):
		_process_contextual_hints(delta, dmode)


func _process_main_tutorial(delta: float, dmode: String) -> void:
	if _mbok_sari == null or not is_instance_valid(_mbok_sari):
		_mbok_sari = _find_mbok_sari()
		_cache_sari_3d_entry()

	var st := _state()

	# Transisi otomatis berbasis jarak/kondisi dunia nyata (tanpa timer yang menyelesaikan aksi)
	match st:
		Steps.WAIT_INTRO:
			if bool(sim.dialogue_state.get("intro", false)) and dmode.is_empty():
				_set_state(Steps.MOVE_TO_SARI)
		Steps.MOVE_TO_SARI:
			if _is_sari_cured():
				_reconcile_state(false)
			elif _is_sari_diagnosed():
				_reconcile_state(false)
			elif dmode.is_empty() and GameManager.active_character == GameManager.ActiveCharacter.TABIB and _is_wira_near_sari():
				_set_state(Steps.INTERACT_SARI, false)
		Steps.INTERACT_SARI:
			if _is_sari_cured():
				_reconcile_state(false)
			elif _is_sari_diagnosed():
				_reconcile_state(false)
			elif dmode.is_empty() and not _is_wira_near_sari():
				_set_state(Steps.MOVE_TO_SARI, false)
		Steps.WAIT_EXAM_DIALOGUE:
			if _is_sari_diagnosed() and dmode == "patient" and _dialogue_patient_is_sari():
				_set_state(Steps.EXPLAIN_DIAGNOSIS)
			elif dmode.is_empty() and not _is_sari_diagnosed():
				_set_state(Steps.MOVE_TO_SARI, false)
		Steps.WAIT_HEAL_DIALOGUE:
			if dmode.is_empty() and _is_sari_cured():
				_enter_heal_success()
		Steps.HEAL_SUCCESS:
			_toast_countdown -= delta
			if _toast_countdown <= 0.0:
				_set_state(Steps.EXPLAIN_PLAGUE)
		Steps.RETURN_TO_SARI:
			if _is_sari_cured():
				_reconcile_state(false)
			elif dmode == "patient" and _dialogue_patient_is_sari():
				_set_state(Steps.GIVE_POTION, false)

	_refresh_visuals()


func _enter_heal_success() -> void:
	_set_state(Steps.HEAL_SUCCESS)
	_toast_countdown = TOAST_DURATION_SEC
	var title := "Dasar Usada Dikuasai"
	var msg := "Mbok Sari telah disembuhkan. Periksa warga lainnya dan temukan racikan yang sesuai untuk mereka."
	overlay.show_complete_toast(title, msg, TOAST_DURATION_SEC)
	if sim != null and sim.game_hud != null and sim.game_hud.alerts != null:
		sim.game_hud.alerts.record(title, msg)


func _on_dialogue_mode_changed(_prev: String, cur: String) -> void:
	if not Steps.is_main_active(GameManager.tutorial_state):
		return
	var st := _state()
	if cur == "speech":
		if st in [Steps.MOVE_TO_SARI, Steps.INTERACT_SARI]:
			if _dialogue_patient_is_sari():
				_set_state(Steps.WAIT_EXAM_DIALOGUE, false)
		elif st in [Steps.RETURN_TO_SARI, Steps.GIVE_POTION]:
			if _is_sari_cured():
				_set_state(Steps.WAIT_HEAL_DIALOGUE, false)
	elif cur == "patient":
		if _dialogue_patient_is_sari():
			if Steps.find_potion_index_for_symptoms(_sari_symptoms(), false) >= 0:
				_set_state(Steps.GIVE_POTION, false)
			elif st in [Steps.WAIT_EXAM_DIALOGUE, Steps.MOVE_TO_SARI, Steps.INTERACT_SARI]:
				_set_state(Steps.EXPLAIN_DIAGNOSIS)
			elif st in [Steps.RETURN_TO_SARI]:
				_set_state(Steps.GIVE_POTION, false)
	elif cur == "":
		if st == Steps.WAIT_INTRO and bool(sim.dialogue_state.get("intro", false)):
			_set_state(Steps.MOVE_TO_SARI)
		elif st == Steps.WAIT_EXAM_DIALOGUE and not _is_sari_diagnosed():
			_set_state(Steps.MOVE_TO_SARI, false)
		elif st == Steps.EXPLAIN_DIAGNOSIS:
			# Pemain menutup panel diagnosis: tidak softlock, arahkan kembali ke Lontar / Kuali
			if not bool(GameManager.tutorial_state.get("lontar_introduced", false)):
				_set_state(Steps.OPEN_LONTAR, false)
			else:
				_set_state(Steps.OPEN_CAULDRON, false)
		elif st == Steps.GIVE_POTION and not _is_sari_cured():
			_set_state(Steps.RETURN_TO_SARI, false)
		elif st == Steps.WAIT_HEAL_DIALOGUE and _is_sari_cured():
			_enter_heal_success()
		elif st == Steps.WAIT_HEAL_DIALOGUE and not _is_sari_cured():
			_reconcile_state(false)


func _on_patient_diagnosed(patient_data: Dictionary) -> void:
	if not Steps.is_main_active(GameManager.tutorial_state):
		return
	if String(patient_data.get("patient_id", "")) == Steps.MBOK_SARI_ID:
		if _dialogue_mode() == "patient":
			_set_state(Steps.EXPLAIN_DIAGNOSIS)


func _on_patient_cured(patient_id: String, _cured: int, _total: int) -> void:
	if not Steps.is_main_active(GameManager.tutorial_state):
		return
	if patient_id == Steps.MBOK_SARI_ID:
		if _dialogue_mode() in ["speech", "applying"]:
			_set_state(Steps.WAIT_HEAL_DIALOGUE, false)
		else:
			_enter_heal_success()


func _on_lontar_toggled(is_open: bool) -> void:
	if not Steps.is_main_active(GameManager.tutorial_state):
		return
	_lontar_was_visible = is_open
	if is_open:
		GameManager.tutorial_state["lontar_introduced"] = true
		_opened_cauldron_before_lontar = false
		if _state() in [Steps.EXPLAIN_DIAGNOSIS, Steps.OPEN_LONTAR, Steps.OPEN_CAULDRON, Steps.SELECT_HERB, Steps.COMPLETE_FORMULA, Steps.BREW_POTION]:
			_recipe_ready_for_cauldron = false
			_set_state(Steps.EXPLAIN_RECIPE)
	else:
		if _state() == Steps.EXPLAIN_RECIPE:
			if sim.alchemy_ui != null and sim.alchemy_ui.visible:
				_reevaluate_cauldron_state()
			elif Steps.find_potion_index_for_symptoms(_sari_symptoms(), false) >= 0:
				_set_state(Steps.RETURN_TO_SARI, false)
			elif _is_sari_diagnosed():
				_set_state(Steps.OPEN_CAULDRON)
			else:
				_set_state(Steps.MOVE_TO_SARI, false)


func _on_cauldron_toggled(is_open: bool) -> void:
	if not Steps.is_main_active(GameManager.tutorial_state):
		return
	_cauldron_was_visible = is_open
	if is_open:
		_formula_confirmed = false
		if not bool(GameManager.tutorial_state.get("lontar_introduced", false)):
			_opened_cauldron_before_lontar = true
			if _state() in [Steps.EXPLAIN_DIAGNOSIS, Steps.OPEN_LONTAR]:
				_set_state(Steps.OPEN_LONTAR, false)
				_refresh_visuals()
				return
		if _state() in [Steps.EXPLAIN_DIAGNOSIS, Steps.OPEN_LONTAR, Steps.EXPLAIN_RECIPE, Steps.OPEN_CAULDRON, Steps.SELECT_HERB, Steps.COMPLETE_FORMULA, Steps.BREW_POTION, Steps.RETURN_TO_SARI]:
			if not _is_sari_cured():
				_reevaluate_cauldron_state()
	else:
		if _state() in [Steps.SELECT_HERB, Steps.COMPLETE_FORMULA, Steps.BREW_POTION]:
			if Steps.find_potion_index_for_symptoms(_sari_symptoms(), false) >= 0:
				_set_state(Steps.RETURN_TO_SARI)
			elif _is_sari_diagnosed():
				if not bool(GameManager.tutorial_state.get("lontar_introduced", false)):
					_set_state(Steps.OPEN_LONTAR, false)
				else:
					_set_state(Steps.OPEN_CAULDRON, false)
			else:
				_set_state(Steps.MOVE_TO_SARI, false)


func _on_cauldron_selection_changed() -> void:
	if not Steps.is_main_active(GameManager.tutorial_state):
		return
	if sim.alchemy_ui == null or not sim.alchemy_ui.visible:
		return
	if _state() in [Steps.SELECT_HERB, Steps.COMPLETE_FORMULA, Steps.BREW_POTION, Steps.OPEN_CAULDRON, Steps.OPEN_LONTAR]:
		if _state() == Steps.OPEN_LONTAR and not bool(GameManager.tutorial_state.get("lontar_introduced", false)) and _selected_slots().is_empty():
			return
		_reevaluate_cauldron_state()


func _reevaluate_cauldron_state() -> void:
	if _is_sari_cured():
		_reconcile_state(false)
		return
	if Steps.find_potion_index_for_symptoms(_sari_symptoms(), false) >= 0 and _selected_slots().is_empty():
		_set_state(Steps.RETURN_TO_SARI)
		return
	var selected := _selected_slots()
	var missing := Steps.get_missing_tags(_sari_symptoms(), selected)
	var danger := _cauldron_is_dangerous()
	if danger:
		_formula_confirmed = false
		_set_state(Steps.COMPLETE_FORMULA, false)
	elif missing.is_empty() and selected.size() >= 2:
		if _formula_confirmed:
			_set_state(Steps.BREW_POTION, false)
		else:
			_set_state(Steps.COMPLETE_FORMULA, false)
	elif selected.is_empty():
		_formula_confirmed = false
		_set_state(Steps.SELECT_HERB, false)
	else:
		_formula_confirmed = false
		_set_state(Steps.COMPLETE_FORMULA, false)


func _on_ready_potions_changed() -> void:
	if not Steps.is_main_active(GameManager.tutorial_state):
		return
	if _is_sari_cured():
		return
	if Steps.find_potion_index_for_symptoms(_sari_symptoms(), false) >= 0:
		if sim.alchemy_ui != null and sim.alchemy_ui.visible:
			_set_state(Steps.RETURN_TO_SARI)
		elif _dialogue_mode() == "patient" and _dialogue_patient_is_sari():
			_set_state(Steps.GIVE_POTION, false)
		else:
			_set_state(Steps.RETURN_TO_SARI)
	elif _state() in [Steps.RETURN_TO_SARI, Steps.GIVE_POTION]:
		# Pemain menghabiskan botol yang salah / belum sembuh penuh
		_reconcile_state(false)


func _on_inventory_changed() -> void:
	if not _started:
		return
	var t: Dictionary = GameManager.tutorial_state
	if Steps.is_main_active(t) and sim.alchemy_ui != null and sim.alchemy_ui.visible:
		_reevaluate_cauldron_state()
	elif Steps.is_contextual_enabled(t):
		_check_bahula_supply_hint()


func _on_active_character_changed(_cid: int) -> void:
	if not _started:
		return
	if Steps.is_main_active(GameManager.tutorial_state):
		_refresh_visuals()


func _on_stage_ended(_summary: Dictionary) -> void:
	overlay.hide_all()
	GameManager.set_plague_paused(PAUSE_SOURCE, false)


func _on_coach_action_pressed() -> void:
	if not Steps.is_main_active(GameManager.tutorial_state):
		return
	match _state():
		Steps.EXPLAIN_DIAGNOSIS:
			_set_state(Steps.OPEN_LONTAR)
		Steps.EXPLAIN_RECIPE:
			_recipe_ready_for_cauldron = true
		Steps.COMPLETE_FORMULA:
			var selected := _selected_slots()
			var missing := Steps.get_missing_tags(_sari_symptoms(), selected)
			if not _cauldron_is_dangerous() and missing.is_empty() and selected.size() >= 2:
				_formula_confirmed = true
				_set_state(Steps.BREW_POTION, false)
		Steps.EXPLAIN_PLAGUE:
			GameManager.tutorial_state["hud_plague_seen"] = true
			_set_state(Steps.EXPLAIN_MINIMAP)
		Steps.EXPLAIN_MINIMAP:
			GameManager.tutorial_state["hud_minimap_seen"] = true
			_set_state(Steps.COMPLETED)
			overlay.hide_all()
			_hint_check_timer = 0.4
	_refresh_visuals()


func _on_skip_requested() -> void:
	if not Steps.is_main_active(GameManager.tutorial_state):
		return
	overlay.set_confirm_visible(true)


func _on_skip_cancelled() -> void:
	_refresh_visuals()


func _on_skip_confirmed() -> void:
	GameManager.tutorial_state["enabled"] = false
	GameManager.tutorial_state["skipped"] = true
	GameManager.tutorial_state["completed"] = false
	GameManager.tutorial_state["state"] = Steps.SKIPPED
	_hint_queue.clear()
	overlay.hide_all()
	GameManager.set_plague_paused(PAUSE_SOURCE, false)
	GameManager._save_checkpoint()


func _selected_slots() -> Array[String]:
	var out: Array[String] = []
	if sim != null and sim.alchemy_ui != null and "_selected_slots" in sim.alchemy_ui:
		for x in sim.alchemy_ui.get("_selected_slots"):
			out.append(String(x))
	return out


func _cauldron_is_dangerous() -> bool:
	if sim == null or sim.alchemy_ui == null:
		return false
	return bool(sim.alchemy_ui.get("_danger"))


func _is_wira_near_sari() -> bool:
	if _mbok_sari == null or sim == null or sim.player_tabib == null:
		return false
	return sim.player_tabib.global_position.distance_to(_mbok_sari.global_position) <= INTERACT_DISTANCE_PX


func _is_pause_menu_or_submodal_open() -> bool:
	if sim == null or sim.game_hud == null:
		return false
	if get_tree().paused:
		return true
	if sim.game_hud.has_method("is_pause_overlay_visible") and sim.game_hud.is_pause_overlay_visible():
		return true
	if sim.game_hud.has_method("is_submodal_open") and sim.game_hud.is_submodal_open():
		return true
	return false


func _plague_panel_rect() -> Rect2:
	if sim != null and sim.game_hud != null and "_plague_panel" in sim.game_hud:
		var p = sim.game_hud.get("_plague_panel")
		if p is Control and (p as Control).visible:
			return (p as Control).get_global_rect()
	return Rect2()


func _get_world_target_info(node_2d: Node2D, entry_3d: Dictionary) -> Dictionary:
	var vp := get_viewport().get_visible_rect().size
	var stage3d := _get_stage3d_ctrl()
	var on_screen := true
	var tip := vp * 0.5
	var dir := Vector2.DOWN

	if stage3d != null and "cam_3d" in stage3d and stage3d.cam_3d is Camera3D:
		var cam := stage3d.cam_3d as Camera3D
		var root_3d: Node3D = entry_3d.get("root") as Node3D if not entry_3d.is_empty() else null
		var world_pos := Vector3.ZERO
		if root_3d != null and is_instance_valid(root_3d):
			world_pos = root_3d.global_position + Vector3(0.0, 2.35, 0.0)
		elif node_2d != null:
			world_pos = Stage01ToonBuilder3D.map_to_3d(node_2d.global_position) + Vector3(0.0, 2.35, 0.0)
		var behind := cam.is_position_behind(world_pos)
		var proj := cam.unproject_position(world_pos)
		if behind:
			proj = vp - proj
		# Hindari tumpukan dengan nameplate tajam 2D jika terlihat
		if not entry_3d.is_empty() and entry_3d.has("np"):
			var np_obj = entry_3d["np"]
			if np_obj is Dictionary and np_obj.has("panel") and np_obj["panel"] is Control:
				var np_ctrl := np_obj["panel"] as Control
				if np_ctrl.visible:
					var npr := np_ctrl.get_global_rect()
					proj.y = minf(proj.y, npr.position.y - 6.0)
			elif np_obj is Dictionary and np_obj.has("label") and np_obj["label"] is Control:
				var nl := np_obj["label"] as Control
				if nl.visible:
					proj.y = minf(proj.y, nl.get_global_rect().position.y - 8.0)
		var safe_rect := Rect2(OFF_SCREEN_MARGIN, 84.0, vp.x - OFF_SCREEN_MARGIN * 2.0, vp.y - 168.0)
		if not behind and safe_rect.has_point(proj):
			tip = proj - Vector2(0.0, 4.0)
			dir = Vector2.DOWN
		else:
			on_screen = false
			var center := vp * 0.5
			var v := (proj - center)
			if v.length_squared() < 1.0:
				v = Vector2.UP
			v = v.normalized()
			var tx: float = (safe_rect.end.x - center.x) / v.x if v.x > 0.001 else ((safe_rect.position.x - center.x) / v.x if v.x < -0.001 else 1e9)
			var ty: float = (safe_rect.end.y - center.y) / v.y if v.y > 0.001 else ((safe_rect.position.y - center.y) / v.y if v.y < -0.001 else 1e9)
			var dist := maxf(0.0, minf(tx, ty))
			tip = center + v * dist
			dir = v
	elif node_2d != null:
		var screen_pt: Vector2 = node_2d.get_global_transform_with_canvas().origin + Vector2(0.0, -90.0)
		var safe_rect_2d := Rect2(OFF_SCREEN_MARGIN, 84.0, vp.x - OFF_SCREEN_MARGIN * 2.0, vp.y - 168.0)
		if safe_rect_2d.has_point(screen_pt):
			tip = screen_pt
			dir = Vector2.DOWN
		else:
			on_screen = false
			var c := vp * 0.5
			var v2 := (screen_pt - c).normalized()
			tip = Vector2(
				clampf(screen_pt.x, safe_rect_2d.position.x, safe_rect_2d.end.x),
				clampf(screen_pt.y, safe_rect_2d.position.y, safe_rect_2d.end.y)
			)
			dir = v2

	return {"tip": tip, "dir": dir, "on_screen": on_screen}


func _sheet_rect_to_global(local_rect: Rect2) -> Rect2:
	if sim == null or sim.dialogue == null or sim.dialogue.sheet == null:
		return Rect2()
	var xf: Transform2D = sim.dialogue.sheet.get_global_transform_with_canvas()
	var p1 := xf * local_rect.position
	var p2 := xf * local_rect.end
	return Rect2(p1, p2 - p1)


func _hud_avoid_rects() -> Array:
	var out: Array = []
	if sim == null or sim.game_hud == null:
		return out
	for fname in ["_char_panel", "_plague_panel", "_mini_panel"]:
		if fname in sim.game_hud:
			var ctrl = sim.game_hud.get(fname)
			if ctrl is Control and (ctrl as Control).visible:
				out.append((ctrl as Control).get_global_rect())
	if "alerts" in sim.game_hud and sim.game_hud.alerts != null and "banner" in sim.game_hud.alerts:
		var bn: Dictionary = sim.game_hud.alerts.banner
		if not bn.is_empty() and bn.has("node") and is_instance_valid(bn["node"]):
			var bnode := bn["node"] as Control
			if bnode.visible:
				out.append(bnode.get_global_rect())
	if overlay != null and overlay.get_pause_badge().visible:
		out.append(overlay.get_pause_badge().get_global_rect())
	return out


func _refresh_visuals() -> void:
	if overlay.is_confirm_visible():
		return
	var t: Dictionary = GameManager.tutorial_state
	if not Steps.is_main_active(t):
		overlay.hide_all()
		return
	if _is_pause_menu_or_submodal_open() or GameManager.is_switching_camera:
		overlay.hide_step_visuals()
		overlay.set_chrome_visible(true, false, false, _plague_panel_rect())
		return

	var dmode := _dialogue_mode()
	var in_modal: bool = (sim.alchemy_ui != null and sim.alchemy_ui.visible) or (sim.lontar_ui != null and sim.lontar_ui.visible) or dmode == "patient"
	var show_skip: bool = dmode not in ["speech", "gate", "applying"] and _state() != Steps.WAIT_INTRO and _state() != Steps.HEAL_SUCCESS
	var show_badge: bool = not in_modal and dmode not in ["speech", "gate", "applying"] and bool(sim.game_hud.visible)
	overlay.set_chrome_visible(show_badge, show_skip, in_modal, _plague_panel_rect())

	if dmode in ["speech", "gate", "applying"]:
		overlay.hide_step_visuals()
		return

	if dmode == "patient" and not _dialogue_patient_is_sari():
		if sim.dialogue.actions.has("back"):
			var bbtn := sim.dialogue.actions["back"] as Control
			var br := bbtn.get_global_rect()
			overlay.show_spotlight(br, 8.0, 8.0, 0.50)
			overlay.show_pointer(Vector2(br.get_center().x, br.position.y - 4.0), Vector2.DOWN, 8.0)
			overlay.show_coach(
				"Fokus ke Mbok Sari",
				"Tutup panel ini [Esc], lalu dekati Mbok Sari untuk menyelesaikan panduan pertama.",
				"",
				br,
				[],
				"top"
			)
		else:
			overlay.hide_step_visuals()
		return

	var st := _state()
	match st:
		Steps.WAIT_INTRO, Steps.WAIT_EXAM_DIALOGUE, Steps.WAIT_HEAL_DIALOGUE, Steps.HEAL_SUCCESS:
			overlay.hide_step_visuals()

		Steps.MOVE_TO_SARI:
			_show_world_sari_step("Langkah Pertama", "Gunakan [W] [A] [S] [D] atau tombol arah untuk bergerak. Dekati Mbok Sari di depan rumahnya.")

		Steps.INTERACT_SARI:
			if GameManager.active_character == GameManager.ActiveCharacter.BAHULA:
				overlay.hide_spotlight()
				overlay.hide_pointer()
				overlay.show_coach("Kembali ke Wira", "Tekan [Tab] untuk kembali ke Tabib Wira sebelum memeriksa Mbok Sari.", "", Rect2(), _hud_avoid_rects(), "bottom")
			else:
				_show_world_sari_step("Memeriksa Warga", "Tekan [E] untuk memeriksa keadaan Mbok Sari.")

		Steps.EXPLAIN_DIAGNOSIS:
			if dmode == "patient" and _dialogue_patient_is_sari():
				var req_rect := _sheet_rect_to_global(Rect2(302, 148, 660, 145))
				var avoid := [_sheet_rect_to_global(Rect2(45, 105, 226, 338))]
				overlay.show_spotlight(req_rect, 10.0, 10.0, 0.50)
				overlay.hide_pointer()
				overlay.show_coach(
					"Memahami Diagnosis",
					"Setiap gejala membutuhkan khasiat tertentu. Penuhi kedua kebutuhan Mbok Sari dalam satu ramuan.",
					"Lanjut",
					req_rect,
					avoid,
					"bottom"
				)
			else:
				overlay.hide_step_visuals()

		Steps.OPEN_LONTAR:
			if dmode == "patient" and sim.dialogue.actions.has("book"):
				var btn_r: Rect2 = (sim.dialogue.actions["book"] as Control).get_global_rect()
				overlay.show_spotlight(btn_r, 8.0, 8.0, 0.50)
				overlay.show_pointer(Vector2(btn_r.get_center().x, btn_r.position.y - 4.0), Vector2.DOWN, 8.0)
				overlay.show_coach(
					"Mempelajari Racikan",
					"Buka [L] Lontar Usada untuk mengetahui herbal yang sesuai dengan kebutuhan pasien.",
					"",
					btn_r,
					[_sheet_rect_to_global(Rect2(45, 105, 226, 338))],
					"top"
				)
			elif sim.alchemy_ui != null and sim.alchemy_ui.visible:
				_show_open_lontar_from_cauldron()
			elif sim.game_hud != null and "_lontar_btn" in sim.game_hud and sim.game_hud.get("_lontar_btn") is Control:
				var lb: Rect2 = (sim.game_hud.get("_lontar_btn") as Control).get_global_rect()
				overlay.show_spotlight(lb, 8.0, 8.0, 0.50)
				overlay.show_pointer(Vector2(lb.get_center().x, lb.position.y - 4.0), Vector2.DOWN, 8.0)
				overlay.show_coach(
					"Mempelajari Racikan",
					"Buka [L] Lontar Usada untuk mengetahui herbal yang sesuai dengan kebutuhan pasien.",
					"",
					lb,
					_hud_avoid_rects(),
					"top"
				)
			else:
				overlay.hide_step_visuals()

		Steps.EXPLAIN_RECIPE:
			if sim.lontar_ui != null and sim.lontar_ui.visible:
				_show_lontar_recipe_step()
			else:
				overlay.hide_step_visuals()

		Steps.OPEN_CAULDRON:
			_show_open_cauldron_step()

		Steps.SELECT_HERB, Steps.COMPLETE_FORMULA:
			if sim.alchemy_ui != null and sim.alchemy_ui.visible:
				_show_cauldron_herb_step()
			else:
				_show_open_cauldron_step()

		Steps.BREW_POTION:
			if sim.alchemy_ui != null and sim.alchemy_ui.visible:
				var brew_btn := sim.alchemy_ui.get("_brew_btn") as Control
				var br := brew_btn.get_global_rect()
				overlay.show_spotlight(br, 8.0, 8.0, 0.50)
				overlay.show_pointer(Vector2(br.get_center().x, br.position.y - 4.0), Vector2.DOWN, 8.0)
				overlay.show_coach(
					"Ramuan Sesuai",
					"Tekan [Enter] atau pilih Racik untuk membuat ramuan.",
					"",
					br,
					[],
					"top"
				)
			else:
				_show_open_cauldron_step()

		Steps.RETURN_TO_SARI:
			if sim.alchemy_ui != null and sim.alchemy_ui.visible:
				var close_btn := sim.alchemy_ui.get("_close_btn") as Control
				if close_btn != null:
					var cr := close_btn.get_global_rect()
					overlay.show_spotlight(cr, 8.0, 8.0, 0.50)
					overlay.show_pointer(Vector2(cr.position.x - 4.0, cr.get_center().y), Vector2.RIGHT, 8.0)
					overlay.show_coach(
						"Memberikan Ramuan",
						"Ramuan selesai diracik. Tekan [Esc] atau [R] untuk kembali ke Mbok Sari.",
						"",
						cr,
						[],
						"left"
					)
			elif GameManager.active_character == GameManager.ActiveCharacter.BAHULA:
				overlay.hide_spotlight()
				overlay.hide_pointer()
				overlay.show_coach("Kembali ke Wira", "Tekan [Tab] untuk kembali ke Tabib Wira dan berikan ramuan ke Mbok Sari.", "", Rect2(), _hud_avoid_rects(), "bottom")
			else:
				_show_world_sari_step("Memberikan Ramuan", "Dekati Mbok Sari dan tekan [E] untuk memberikan ramuan yang telah dibuat.")

		Steps.GIVE_POTION:
			_show_give_potion_step()

		Steps.EXPLAIN_PLAGUE:
			var pr := _plague_panel_rect()
			overlay.show_spotlight(pr, 8.0, 10.0, 0.50)
			overlay.show_pointer(Vector2(pr.end.x + 12.0, pr.get_center().y), Vector2.LEFT, 8.0)
			overlay.show_coach(
				"Ancaman Wabah",
				"Wabah akan terus meningkat seiring berjalannya waktu. Sembuhkan seluruh warga sebelum mencapai 100%.",
				"Mengerti",
				pr,
				_hud_avoid_rects(),
				"bottom"
			)

		Steps.EXPLAIN_MINIMAP:
			var mr := Rect2()
			if sim.game_hud != null and "_mini_panel" in sim.game_hud:
				var mp := sim.game_hud.get("_mini_panel") as Control
				if mp != null:
					mr = mp.get_global_rect()
			overlay.show_spotlight(mr, 8.0, 10.0, 0.50)
			overlay.show_pointer(Vector2(mr.position.x - 4.0, mr.get_center().y), Vector2.RIGHT, 8.0)
			overlay.show_coach(
				"Menemukan Warga",
				"Gunakan minimap untuk menemukan warga yang membutuhkan pertolongan. Klik minimap untuk membuka peta wilayah.",
				"Mulai Bermain",
				mr,
				_hud_avoid_rects(),
				"left"
			)


func _show_world_sari_step(title_text: String, body_text: String) -> void:
	overlay.hide_spotlight()
	var info := _get_world_target_info(_mbok_sari, _sari_3d_entry)
	var tip: Vector2 = info["tip"]
	var dir: Vector2 = info["dir"]
	overlay.show_pointer(tip, dir, 6.0)
	var focus_rect := Rect2(tip - Vector2(30, 30), Vector2(60, 60))
	overlay.show_coach(title_text, body_text, "", focus_rect, _hud_avoid_rects(), "bottom")


func _show_open_lontar_from_cauldron() -> void:
	var btn := sim.alchemy_ui.get("_lontar") as Control
	var br := btn.get_global_rect()
	overlay.show_spotlight(br, 8.0, 8.0, 0.50)
	overlay.show_pointer(Vector2(br.position.x - 4.0, br.get_center().y), Vector2.RIGHT, 8.0)
	overlay.show_coach(
		"Mempelajari Racikan",
		"Buka [L] Lontar Usada terlebih dahulu agar kamu dapat melihat khasiat herbal untuk Mbok Sari.",
		"",
		br,
		[],
		"left"
	)


func _show_lontar_recipe_step() -> void:
	if _recipe_ready_for_cauldron:
		var cbtn := sim.lontar_ui.get("_cauldron") as Control
		var cr := cbtn.get_global_rect()
		overlay.show_spotlight(cr, 8.0, 8.0, 0.50)
		overlay.show_pointer(Vector2(cr.get_center().x, cr.position.y - 4.0), Vector2.DOWN, 8.0)
		overlay.show_coach(
			"Menentukan Bahan",
			"Tekan [R] untuk mulai meracik ramuan.",
			"",
			cr,
			[],
			"top"
		)
		return

	var active_tab := int(sim.lontar_ui.get("_active_tab"))
	if active_tab != 2 and active_tab != 3:
		var tabs: Array = sim.lontar_ui.get("_tabs")
		if tabs.size() > 2:
			var tr := (tabs[2] as Control).get_global_rect()
			overlay.show_spotlight(tr, 6.0, 8.0, 0.50)
			overlay.show_pointer(Vector2(tr.get_center().x, tr.end.y + 4.0), Vector2.UP, 8.0)
			overlay.show_coach(
				"Menentukan Bahan",
				"Pilih tab Racikan untuk melihat contoh kombinasi herbal yang sesuai bagi Mbok Sari.",
				"Lanjut",
				tr,
				[],
				"bottom"
			)
			return

	var scroll := sim.lontar_ui.get("_scroll") as Control
	var sr := scroll.get_global_rect()
	overlay.show_spotlight(sr, 8.0, 10.0, 0.50)
	overlay.hide_pointer()
	overlay.show_coach(
		"Menentukan Bahan",
		"Perhatikan khasiat setiap herbal. Pilih kombinasi yang dapat memenuhi seluruh kebutuhan Mbok Sari.",
		"Lanjut",
		sr,
		[],
		"left"
	)


func _show_open_cauldron_step() -> void:
	if GameManager.active_character == GameManager.ActiveCharacter.BAHULA:
		overlay.hide_spotlight()
		overlay.hide_pointer()
		overlay.show_coach("Kembali ke Wira", "Kuali dibawa Tabib Wira. Tekan [Tab] untuk beralih ke Wira lalu tekan [R].", "", Rect2(), _hud_avoid_rects(), "bottom")
		return
	var dmode := _dialogue_mode()
	if dmode == "patient" and sim.dialogue.actions.has("brew"):
		var br: Rect2 = (sim.dialogue.actions["brew"] as Control).get_global_rect()
		overlay.show_spotlight(br, 8.0, 8.0, 0.50)
		overlay.show_pointer(Vector2(br.get_center().x, br.position.y - 4.0), Vector2.DOWN, 8.0)
		overlay.show_coach("Membuka Kuali", "Tekan [R] untuk mulai meracik ramuan bagi Mbok Sari.", "", br, [], "top")
	elif dmode == "patient" and _dialogue_patient_is_sari() and not sim.dialogue.actions.has("brew"):
		if sim.dialogue.actions.has("back"):
			var back_r: Rect2 = (sim.dialogue.actions["back"] as Control).get_global_rect()
			overlay.show_spotlight(back_r, 8.0, 8.0, 0.50)
			overlay.show_pointer(Vector2(back_r.get_center().x, back_r.position.y - 4.0), Vector2.DOWN, 8.0)
			overlay.show_coach("Ramuan Belum Sesuai", "Ramuan yang dibawa belum memenuhi kebutuhan Mbok Sari. Tekan [Esc] untuk kembali, lalu buka Kuali [R].", "", back_r, [], "top")
		else:
			overlay.hide_spotlight()
			overlay.hide_pointer()
			overlay.show_coach("Ramuan Belum Sesuai", "Ramuan yang dibawa belum memenuhi kebutuhan Mbok Sari. Tekan [Esc] untuk kembali, lalu buka Kuali [R].", "", Rect2(), _hud_avoid_rects(), "bottom")
	elif sim.game_hud != null and "_cauldron_btn" in sim.game_hud and sim.game_hud.get("_cauldron_btn") is Control:
		var cb: Rect2 = (sim.game_hud.get("_cauldron_btn") as Control).get_global_rect()
		overlay.show_spotlight(cb, 8.0, 8.0, 0.50)
		overlay.show_pointer(Vector2(cb.get_center().x, cb.position.y - 4.0), Vector2.DOWN, 8.0)
		overlay.show_coach("Membuka Kuali", "Tekan [R] untuk mulai meracik ramuan bagi Mbok Sari.", "", cb, _hud_avoid_rects(), "top")
	else:
		overlay.hide_spotlight()
		overlay.hide_pointer()
		overlay.show_coach("Membuka Kuali", "Tekan [R] untuk membuka Kuali Racik.", "", Rect2(), _hud_avoid_rects(), "bottom")


func _find_card_rect_for_herb(herb_id: String) -> Dictionary:
	var entries: Array = sim.alchemy_ui.get("_entries")
	var page: int = int(sim.alchemy_ui.get("_page"))
	var cards: Array = sim.alchemy_ui.get("_cards")
	var idx := -1
	for i in entries.size():
		if String(entries[i].get("id", "")) == herb_id:
			idx = i
			break
	if idx < 0:
		return {"status": "filtered_out"}
	var slot := idx - page * 9
	if slot >= 0 and slot < 9:
		var b := cards[slot].button as Control
		return {"status": "visible", "rect": b.get_global_rect()}
	return {"status": "other_page"}


func _show_cauldron_herb_step() -> void:
	var selected := _selected_slots()
	var sari_syms := _sari_symptoms()
	var missing := Steps.get_missing_tags(sari_syms, selected)
	var danger := _cauldron_is_dangerous()

	# Jika pemain memilih herbal beracun tanpa penawar
	if danger:
		var detox_id := Steps.find_detox_herb(selected)
		if not detox_id.is_empty():
			var d_info := _find_card_rect_for_herb(detox_id)
			if d_info.status == "visible":
				var dr: Rect2 = d_info.rect
				overlay.show_spotlight(dr, 6.0, 8.0, 0.50)
				overlay.show_pointer(Vector2(dr.get_center().x, dr.position.y - 4.0), Vector2.DOWN, 8.0)
				overlay.show_coach("Herbal Beracun", "Tambahkan herbal Penawar Racun agar ramuan aman diracik, atau kosongkan Kuali.", "", dr, [], "right")
				return
		var clr := sim.alchemy_ui.get("_clear_btn") as Control
		var cr := clr.get_global_rect()
		overlay.show_spotlight(cr, 6.0, 8.0, 0.50)
		overlay.show_pointer(Vector2(cr.get_center().x, cr.position.y - 4.0), Vector2.DOWN, 8.0)
		overlay.show_coach("Herbal Beracun", "Bahan beracun tanpa penawar berbahaya. Kosongkan Kuali atau lepas bahan tersebut.", "", cr, [], "top")
		return

	# Semua khasiat sudah terpenuhi dan minimal 2 bahan terisi
	if missing.is_empty() and selected.size() >= 2:
		var prog := sim.alchemy_ui.get("_progress") as Control
		var pr := prog.get_global_rect()
		var bar := sim.alchemy_ui.get("_bar") as Control
		if bar != null:
			pr = pr.merge(Rect2(pr.position, Vector2(pr.size.x, pr.size.y + 18.0)))
		overlay.show_spotlight(pr, 8.0, 8.0, 0.50)
		overlay.hide_pointer()
		overlay.show_coach(
			"Ramuan Sesuai",
			"Seluruh kebutuhan Mbok Sari telah terpenuhi. Ramuan siap diracik.",
			"Lanjut",
			pr,
			[],
			"left"
		)
		return

	# Semua khasiat terpenuhi hanya dari 1 herbal (butuh bahan ke-2 untuk bisa meracik)
	if missing.is_empty() and selected.size() == 1:
		var second_id := Steps.find_any_safe_herb(selected)
		if second_id.is_empty():
			_show_out_of_stock_in_cauldron()
			return
		_spotlight_herb_card(second_id, "Lengkapi Jumlah Bahan", "Khasiat utama sudah tercakup. Tambahkan satu herbal aman lagi agar ramuan dapat diracik.")
		return

	# Slot penuh (3) tapi khasiat masih kurang
	if selected.size() >= 3:
		var clr3 := sim.alchemy_ui.get("_clear_btn") as Control
		var cr3 := clr3.get_global_rect()
		overlay.show_spotlight(cr3, 6.0, 8.0, 0.50)
		overlay.show_pointer(Vector2(cr3.get_center().x, cr3.position.y - 4.0), Vector2.DOWN, 8.0)
		overlay.show_coach(
			"Khasiat Belum Lengkap",
			"Ramuan ini masih membutuhkan %s. Lepas salah satu bahan atau kosongkan Kuali." % Steps.format_tags_natural(missing),
			"",
			cr3,
			[],
			"top"
		)
		return

	# Cek stok tersedia untuk tag yang masih kurang
	var target_tag := missing[0]
	var best_id := Steps.find_best_herb_for_tag(target_tag, selected, missing, true)
	if best_id.is_empty() or (selected.is_empty() and not Steps.has_sufficient_stock_for_brew()):
		_show_out_of_stock_in_cauldron()
		return

	var tag_lbl := Steps.get_tag_label(target_tag)
	var title_txt := "Memilih Herbal" if selected.is_empty() else "Memadukan Khasiat"
	var body_txt := ""
	if selected.is_empty():
		if target_tag == "anti_batuk":
			body_txt = "Pilih herbal yang memiliki khasiat %s untuk mengatasi sesak Mbok Sari." % tag_lbl
		else:
			body_txt = "Pilih herbal yang memiliki khasiat %s untuk mengatasi gejala Mbok Sari." % tag_lbl
	else:
		# Jika bahan sebelumnya belum memenuhi salah satu kebutuhan Mbok Sari
		var prev_tags := AlchemyDatabase.get_combined_tags(selected)
		var req_tags := AlchemyDatabase.get_required_tags_for_symptoms(sari_syms)
		var helped := false
		for rt in req_tags:
			if prev_tags.has(rt):
				helped = true
				break
		if helped:
			body_txt = "Tambahkan herbal dengan khasiat %s untuk melengkapi ramuan." % tag_lbl
		else:
			title_txt = "Khasiat Belum Lengkap"
			body_txt = "Ramuan ini masih membutuhkan %s. Periksa kembali bahan yang dipilih." % tag_lbl

	_spotlight_herb_card(best_id, title_txt, body_txt)


func _spotlight_herb_card(herb_id: String, title_txt: String, body_txt: String) -> void:
	var card_info := _find_card_rect_for_herb(herb_id)
	match String(card_info.status):
		"visible":
			var r: Rect2 = card_info.rect
			overlay.show_spotlight(r, 6.0, 8.0, 0.50)
			overlay.show_pointer(Vector2(r.end.x + 4.0, r.get_center().y), Vector2.LEFT, 8.0)
			overlay.show_coach(title_txt, body_txt, "", r, [], "right")
		"other_page":
			var pager := sim.alchemy_ui.get("_pager") as Control
			var pr := pager.get_global_rect()
			overlay.show_spotlight(pr, 6.0, 8.0, 0.50)
			overlay.show_pointer(Vector2(pr.get_center().x, pr.position.y - 4.0), Vector2.DOWN, 8.0)
			overlay.show_coach(title_txt, "Buka halaman kantong berikutnya untuk menemukan herbal yang dibutuhkan.", "", pr, [], "top")
		_:
			var fbtn := sim.alchemy_ui.get("_filter_next_btn") as Control
			if fbtn == null:
				fbtn = sim.alchemy_ui.get("_filter_label") as Control
			var fr := fbtn.get_global_rect()
			overlay.show_spotlight(fr, 6.0, 8.0, 0.50)
			overlay.show_pointer(Vector2(fr.get_center().x, fr.end.y + 4.0), Vector2.UP, 8.0)
			overlay.show_coach(title_txt, "Tekan [Q] atau [E] untuk mengubah filter ke Semua Herbal.", "", fr, [], "right")


func _show_out_of_stock_in_cauldron() -> void:
	var close_btn := sim.alchemy_ui.get("_close_btn") as Control
	var cr := close_btn.get_global_rect() if close_btn != null else Rect2()
	overlay.show_spotlight(cr, 8.0, 8.0, 0.50)
	overlay.show_pointer(Vector2(cr.position.x - 4.0, cr.get_center().y), Vector2.RIGHT, 8.0)
	overlay.show_coach(
		"Stok Herbal Kurang",
		"Bahan di kantong belum cukup. Tutup Kuali [Esc], lalu tekan [Tab] untuk mencari herbal bersama Bahula.",
		"",
		cr,
		[],
		"left"
	)


func _show_give_potion_step() -> void:
	if _dialogue_mode() != "patient" or not _dialogue_patient_is_sari():
		_show_world_sari_step("Memberikan Ramuan", "Dekati Mbok Sari dan tekan [E] untuk memberikan ramuan yang telah dibuat.")
		return
	var valid_idx := Steps.find_potion_index_for_symptoms(_sari_symptoms(), false)
	var cur_bottle: int = int(sim.dialogue.bottle)
	if valid_idx >= 0 and cur_bottle != valid_idx and sim.dialogue.actions.has("next"):
		var nbtn := sim.dialogue.actions["next"] as Control
		var nr := nbtn.get_global_rect()
		overlay.show_spotlight(nr, 8.0, 8.0, 0.50)
		overlay.show_pointer(Vector2(nr.get_center().x, nr.position.y - 4.0), Vector2.DOWN, 8.0)
		overlay.show_coach(
			"Pilih Ramuan Sesuai",
			"Gunakan [←] atau [→] untuk memilih botol ramuan yang memenuhi kebutuhan Mbok Sari.",
			"",
			nr,
			[],
			"top"
		)
	elif sim.dialogue.actions.has("give"):
		var gbtn := sim.dialogue.actions["give"] as Control
		var gr := gbtn.get_global_rect()
		overlay.show_spotlight(gr, 8.0, 8.0, 0.50)
		overlay.show_pointer(Vector2(gr.get_center().x, gr.position.y - 4.0), Vector2.DOWN, 8.0)
		overlay.show_coach(
			"Memberikan Ramuan",
			"Pilih Berikan Ramuan untuk mengobati Mbok Sari.",
			"",
			gr,
			[_sheet_rect_to_global(Rect2(45, 105, 226, 338))],
			"top"
		)
	else:
		overlay.hide_step_visuals()


# === Tutorial Kontekstual Bahula (muncul sekali, non-blocking, tidak aktif jika tutorial di-skip) ===

func _process_contextual_hints(delta: float, dmode: String) -> void:
	_hint_check_timer -= delta
	if _hint_check_timer <= 0.0:
		_hint_check_timer = 0.16
		_check_bahula_supply_hint()
		_check_herb_pickup_hint()
		_check_combat_hint()

	if overlay.get_bahula_panel().visible:
		if GameManager.is_gameplay_blocked() or not dmode.is_empty() or _subtitle_visible():
			overlay.hide_bahula_hint()
		return

	if _hint_queue.is_empty():
		return
	if GameManager.is_gameplay_blocked() or GameManager.is_switching_camera or not dmode.is_empty() or _subtitle_visible() or _is_pause_menu_or_submodal_open():
		return

	var item: Dictionary = _hint_queue.pop_front()
	var flag: String = String(item["flag"])
	if bool(GameManager.tutorial_state.get(flag, false)):
		return
	GameManager.tutorial_state[flag] = true
	overlay.show_bahula_hint(String(item["title"]), String(item["body"]), 4.8)
	GameManager._schedule_save()


func _subtitle_visible() -> bool:
	return sim != null and sim.dialogue != null and sim.dialogue.subtitle != null and sim.dialogue.subtitle.visible


func _queue_contextual(flag: String, title_txt: String, body_txt: String) -> void:
	if bool(GameManager.tutorial_state.get(flag, false)):
		return
	for q in _hint_queue:
		if String(q["flag"]) == flag:
			return
	_hint_queue.append({"flag": flag, "title": title_txt, "body": body_txt})


func _check_bahula_supply_hint() -> void:
	if bool(GameManager.tutorial_state.get("bahula_switch_seen", false)):
		return
	if sim == null or sim.patients_container == null:
		return
	for p in sim.patients_container.get_children():
		if "is_diagnosed" in p and "is_cured" in p and bool(p.is_diagnosed) and not bool(p.is_cured):
			var syms := Steps.get_patient_symptoms(p)
			if not Steps.can_inventory_treat(syms, GameManager.ready_potions):
				_queue_contextual("bahula_switch_seen", "Mpu Bahula", "Tekan [Tab] untuk beralih ke Bahula dan mencari herbal di hutan.")
				return


func _check_herb_pickup_hint() -> void:
	if bool(GameManager.tutorial_state.get("herb_pickup_seen", false)):
		return
	if GameManager.active_character != GameManager.ActiveCharacter.BAHULA:
		return
	if sim == null or sim.player_bahula == null or sim.herbs_container == null:
		return
	var bpos: Vector2 = sim.player_bahula.global_position
	for h in sim.herbs_container.get_children():
		if h is Node2D and "is_ready_to_harvest" in h and bool(h.is_ready_to_harvest):
			if bpos.distance_to((h as Node2D).global_position) <= HERB_HINT_DISTANCE_PX:
				_queue_contextual("herb_pickup_seen", "Memetik Herbal", "Tekan [E] untuk mengambil herbal.")
				return


func _check_combat_hint() -> void:
	if bool(GameManager.tutorial_state.get("combat_seen", false)):
		return
	if GameManager.active_character != GameManager.ActiveCharacter.BAHULA:
		return
	if sim == null or sim.player_bahula == null or sim.enemies_container == null:
		return
	var bpos: Vector2 = sim.player_bahula.global_position
	for e in sim.enemies_container.get_children():
		if e is Node2D and "current_hp" in e and int(e.current_hp) > 0:
			var radius: float = float(e.get("aggro_radius")) if "aggro_radius" in e else 180.0
			if bpos.distance_to((e as Node2D).global_position) <= radius + 120.0:
				_queue_contextual("combat_seen", "Pertempuran", "[Spasi] Tebas keris · [Klik Kanan] Hindari serangan.")
				return
