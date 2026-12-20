extends RefCounted
## Only serialise gameplay values. Never persist nodes, resources or arbitrary objects.
const MAGIC := 0x48470201
const MAX_BYTES := 4194304
const TutorialSteps = preload("res://scripts/tutorial/TutorialSteps.gd")
const GAME := [
	"active_character", "herbal_inventory", "bahula_expedition_pouch", "discovered_herbs",
	"ready_potions", "selected_potion_index", "unbanked_danger_herbs",
	"bahula_hp", "bahula_retreat_count", "bahula_retreat_cooldown",
	"plague_meter", "plague_rate_per_sec", "seal_plague_factor", "cured_patients",
	"deactivated_seals", "seal_states", "north_gate_unlocked", "diagnosed_patients",
	"last_diagnosed_patient_id", "boss_phase", "boss_phase_name", "boss_shields_remaining",
	"boss_resolve_hp", "boss_resolve_max", "boss_is_vulnerable", "boss_vulnerable_timer",
	"boss_active_symptoms", "boss_pillars_alive", "boss_pillars_total"
]
const SCORE := [
	"total_score", "cure_points", "accuracy_bonus_points", "streak_bonus_points",
	"discovery_points", "seal_bonus_points", "boss_bonus_points", "plague_efficiency_points",
	"penalty_points", "current_streak", "wrong_brew_count", "toxic_fail_count"
]
const GROUPS := {
	"Patients": ["current_symptoms", "is_diagnosed", "is_cured"],
	"Herbs": ["is_ready_to_harvest", "_respawn_timer"],
	"Seals": ["is_active", "current_hp"],
	"Enemies": ["position", "current_hp"],
	"Minions": ["position", "current_hp"],
}
const WIRA := ["position", "last_move_dir"]
const BAHULA := ["position", "facing_dir", "_dash_cd_timer", "_attack_cd_timer", "_safe_regen_accum"]
const BOSS := [
	"position", "resolve_hp", "resolve_max", "is_vulnerable", "is_repented", "boss_state",
	"facing_dir", "_attack_timer", "_hazard_timer", "_pulse_cd", "_pulse_windup_t",
	"pulse_windup_ratio", "_blink_timer", "_damage_since_blink", "_orbit_sign"
]


static func _take(node: Node, fields: Array) -> Dictionary:
	var values := {}
	for key in fields:
		values[key] = node.get(key)
	return values


static func _apply(node: Node, fields: Array, values: Dictionary) -> void:
	for key in fields:
		if values.has(key) and typeof(node.get(key)) == typeof(values[key]):
			if node.get(key) is Array:
				node.get(key).assign(values[key])
			else:
				node.set(key, values[key])


static func _id(item: Node, group: String) -> String:
	# Dynamically spawned phase escorts may receive auto-generated node names.
	return item.scene_file_path if group == "Minions" else String(item.name)


static func capture(sim: Node, outcome: Dictionary) -> Dictionary:
	var progress := {
		"game": _take(GameManager, GAME), "score": _take(ScoreManager, SCORE),
		"wira": _take(GameManager.tabib_node, WIRA),
		"bahula": _take(GameManager.bahula_node, BAHULA),
		"outcome": outcome,
		"sendang_revision": 1,
	}
	if GameManager.current_stage == 2:
		progress.sendang_evidence = GameManager.sendang_evidence
	if "dialogue_state" in sim:
		progress.dialogue = sim.dialogue_state.duplicate(true)
	if GameManager.current_stage == 1:
		progress.tutorial = GameManager.tutorial_state.duplicate(true)
	if "game_hud" in sim and sim.game_hud.alerts != null:
		progress.journal = sim.game_hud.alerts.history.duplicate(true)
	for group in GROUPS:
		var container := sim.get_node_or_null(group)
		if container == null:
			continue
		var items := {}
		for item in container.get_children():
			if item.is_queued_for_deletion() or not GROUPS[group][0] in item:
				continue
			if group in ["Enemies", "Minions"] and (not "current_hp" in item or item.current_hp <= 0):
				continue
			items[_id(item, group)] = _take(item, GROUPS[group])
		progress[group] = items
	if GameManager.is_boss_stage:
		progress.boss = _take(sim.get_node("CalonArangBoss"), BOSS)
		progress.altar = _take(sim, ["_repent_finish_timer", "_repent_pending_status"])
	return progress


static func restore(sim: Node, progress: Dictionary) -> void:
	if "dialogue_state" in sim:
		# Older saves already entered the village. Don't replay the opening.
		sim.dialogue_state = progress.get("dialogue", {"intro":true}).duplicate(true)
	if progress.has("tutorial"):
		GameManager.tutorial_state = TutorialSteps.normalize(progress.get("tutorial"))
	else:
		# Autosave lama tanpa data tutorial tidak memaksa tutorial utama.
		GameManager.tutorial_state = TutorialSteps.make_default(false)
	if "game_hud" in sim and sim.game_hud.alerts != null:
		var alerts = sim.game_hud.alerts
		alerts.history.clear()
		if progress.get("journal") is Array:
			for row in progress.journal.slice(0,100):
				if row is Array and row.size()==2 and row[0] is String and row[1] is String:
					alerts.history.append(row)
	# Old checkpoints predate the extra symptoms. Never undo a cure or a partial treatment.
	if GameManager.current_stage == 2 and not progress.has("sendang_revision"):
		progress.game.plague_rate_per_sec = sim.STAGE2_PLAGUE_RATE
		for patient in sim.get_node("Patients").get_children():
			var saved: Dictionary = progress.Patients.get(String(patient.name), {})
			if saved.is_empty() or saved.is_cured:
				continue
			for symptom in patient.initial_symptoms:
				if symptom in ["teluh_urat_hitam", "belenggu_sukma"] and symptom not in saved.current_symptoms:
					saved.current_symptoms.append(symptom)
			if progress.game.diagnosed_patients.has(patient.patient_id):
				progress.game.diagnosed_patients[patient.patient_id].symptoms = saved.current_symptoms.duplicate()
		progress.sendang_revision = 1
	_apply(GameManager, GAME, progress.game)
	if GameManager.current_stage == 2:
		# Keep completed legacy reports intact. An unfinished run still needs evidence.
		if not progress.outcome.is_empty() and progress.game.north_gate_unlocked:
			GameManager.sendang_evidence = GameManager.Evidence.VERIFIED
		else:
			var fallback := GameManager.Evidence.SEARCH if not GameManager.diagnosed_patients.is_empty() else GameManager.Evidence.UNKNOWN
			GameManager.sendang_evidence = clampi(int(progress.get("sendang_evidence",fallback)),0,GameManager.Evidence.VERIFIED)
			var healed := GameManager.cured_patients >= GameManager.total_patients
			GameManager.north_gate_unlocked = healed and GameManager.sendang_evidence == GameManager.Evidence.VERIFIED
			if healed and not GameManager.north_gate_unlocked:
				if GameManager.sendang_evidence == GameManager.Evidence.UNKNOWN:
					GameManager.sendang_evidence = GameManager.Evidence.SEARCH
				GameManager.set_plague_paused("sendang_recovered",true)
	_apply(ScoreManager, SCORE, progress.score)
	_apply(GameManager.tabib_node, WIRA, progress.wira)
	_apply(GameManager.bahula_node, BAHULA, progress.bahula)
	if GameManager.bahula_retreat_cooldown > 0.0:
		GameManager.active_character = GameManager.ActiveCharacter.TABIB
	var proxy := sim.get_node("ProxyCamera2D")
	proxy.setup_targets(GameManager.tabib_node, GameManager.bahula_node)
	for group in GROUPS:
		var container := sim.get_node_or_null(group)
		if container == null or not progress.has(group):
			continue
		for item in container.get_children():
			var id := _id(item, group)
			if not progress[group].has(id):
				if group in ["Enemies", "Minions"] and "current_hp" in item:
					container.remove_child(item)
					item.queue_free()
				continue
			_apply(item, GROUPS[group], progress[group][id])
			if item.has_method("_refresh_visual"):
				item.call("_refresh_visual")
			if item.has_method("_update_hp_bar"):
				item.call("_update_hp_bar")
	if GameManager.is_boss_stage:
		var boss := sim.get_node("CalonArangBoss")
		_apply(boss, BOSS, progress.boss)
		_apply(sim, ["_repent_finish_timer", "_repent_pending_status"], progress.altar)
		# The dialog's victory callback is transient. Re-arm the normal handoff
		# on the first frame, including old saves made inside the final speech.
		if boss.is_repented and progress.outcome.is_empty() and sim._repent_finish_timer <= 0.0:
			sim._repent_finish_timer = 0.001
		boss._refresh_visual()
		if GameManager.boss_is_vulnerable or boss.is_repented:
			sim._set_fog_barrier_open(true)
		else:
			sim._safe_retreat_wira_to_sanctuary("")
	EventBus.active_character_changed.emit(GameManager.active_character)
	EventBus.seal_state_changed.emit(0, true, GameManager.deactivated_seals, GameManager.total_seals)
	EventBus.stage_reset.emit(GameManager.current_stage)


static func _valid_potions(items: Variant) -> bool:
	if not items is Array or items.size() > GameManager.MAX_READY_POTIONS:
		return false
	for item in items:
		if not item is Dictionary or not item.has_all(["uid", "herb_ids", "label", "tags", "toxic_neutralized"]):
			return false
		if not item.uid is int or not item.herb_ids is Array or not item.tags is Array:
			return false
	return true


static func _valid(data: Variant, legacy: bool) -> bool:
	if not data is Dictionary or not data.get("stage") is int or not GameManager.STAGE_SCENES.has(data.stage):
		return false
	if not data.get("inventory") is Dictionary or data.inventory.is_empty() or not data.get("discovered") is Dictionary:
		return false
	if not _valid_potions(data.get("potions")):
		return false
	if legacy:
		return not data.has("progress")
	var p: Variant = data.get("progress")
	if not p is Dictionary:
		return false
	for key in ["game", "score", "wira", "bahula", "outcome", "Herbs"]:
		if not p.get(key) is Dictionary:
			return false
	if p.has("dialogue") and not p.dialogue is Dictionary:
		return false
	if p.has("tutorial") and not p.tutorial is Dictionary:
		return false
	if not p.game.has_all(GAME) or not p.score.has_all(SCORE):
		return false
	for field in GAME:
		if typeof(p.game[field]) != typeof(GameManager.get(field)):
			return false
	if not _valid_potions(p.game.ready_potions) or not p.game.active_character in [0, 1]:
		return false
	for hero in [p.wira, p.bahula]:
		if not hero.get("position") is Vector2 or not hero.position.is_finite():
			return false
	if data.stage == 4:
		if not p.get("boss") is Dictionary or not p.get("altar") is Dictionary or not p.game.boss_phase in [1, 2, 3]:
			return false
	elif not p.get("Patients") is Dictionary or not p.get("Enemies") is Dictionary:
		return false
	return true


static func _read_one(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() < 12 or file.get_length() > MAX_BYTES:
		return {}
	var header := file.get_32()
	var legacy := header != MAGIC
	var data: Variant
	if legacy:
		# The old stage-entry format was a single FileAccess.store_var record.
		if header != file.get_length() - 4:
			return {}
		file.seek(0)
		data = file.get_var(false)
	else:
		var checksum := file.get_32()
		var payload := file.get_buffer(file.get_length() - 8)
		if hash(payload) != checksum:
			return {}
		data = bytes_to_var(payload)
	return data if _valid(data, legacy) else {}


static func read(path: String) -> Dictionary:
	var data := _read_one(path)
	if data.is_empty():
		data = _read_one(path + ".bak")
	return data


static func write(path: String, data: Dictionary) -> Error:
	# Verify a separate file before rotating the last known good generation.
	var temp := path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	var payload := var_to_bytes(data)
	file.store_32(MAGIC)
	file.store_32(hash(payload))
	file.store_buffer(payload)
	file.flush()
	var result := file.get_error()
	file.close()
	if result != OK or _read_one(temp).is_empty():
		return ERR_FILE_CANT_WRITE
	if not _read_one(path).is_empty():
		result = DirAccess.rename_absolute(path, path + ".bak")
		if result != OK:
			return result
	return DirAccess.rename_absolute(temp, path)
