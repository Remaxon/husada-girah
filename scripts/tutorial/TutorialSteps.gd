extends RefCounted
## Konstanta state, skema autosave berversi, dan helper query live AlchemyDatabase
## untuk Interactive Tutorial System Stage 1 (Dukuh Wates).

const SAVE_VERSION: int = 1
const MBOK_SARI_ID: String = "patient_2"
const MBOK_SARI_NODE: String = "Patient02_Sari"

const INACTIVE := "INACTIVE"
const WAIT_INTRO := "WAIT_INTRO"
const MOVE_TO_SARI := "MOVE_TO_SARI"
const INTERACT_SARI := "INTERACT_SARI"
const WAIT_EXAM_DIALOGUE := "WAIT_EXAM_DIALOGUE"
const EXPLAIN_DIAGNOSIS := "EXPLAIN_DIAGNOSIS"
const OPEN_LONTAR := "OPEN_LONTAR"
const EXPLAIN_RECIPE := "EXPLAIN_RECIPE"
const OPEN_CAULDRON := "OPEN_CAULDRON"
const SELECT_HERB := "SELECT_HERB"
const COMPLETE_FORMULA := "COMPLETE_FORMULA"
const BREW_POTION := "BREW_POTION"
const RETURN_TO_SARI := "RETURN_TO_SARI"
const GIVE_POTION := "GIVE_POTION"
const WAIT_HEAL_DIALOGUE := "WAIT_HEAL_DIALOGUE"
const HEAL_SUCCESS := "HEAL_SUCCESS"
const EXPLAIN_PLAGUE := "EXPLAIN_PLAGUE"
const EXPLAIN_MINIMAP := "EXPLAIN_MINIMAP"
const COMPLETED := "COMPLETED"
const SKIPPED := "SKIPPED"

const ALL_STATES: Array[String] = [
	INACTIVE,
	WAIT_INTRO,
	MOVE_TO_SARI,
	INTERACT_SARI,
	WAIT_EXAM_DIALOGUE,
	EXPLAIN_DIAGNOSIS,
	OPEN_LONTAR,
	EXPLAIN_RECIPE,
	OPEN_CAULDRON,
	SELECT_HERB,
	COMPLETE_FORMULA,
	BREW_POTION,
	RETURN_TO_SARI,
	GIVE_POTION,
	WAIT_HEAL_DIALOGUE,
	HEAL_SUCCESS,
	EXPLAIN_PLAGUE,
	EXPLAIN_MINIMAP,
	COMPLETED,
	SKIPPED,
]

const MAIN_ACTIVE_STATES: Array[String] = [
	WAIT_INTRO,
	MOVE_TO_SARI,
	INTERACT_SARI,
	WAIT_EXAM_DIALOGUE,
	EXPLAIN_DIAGNOSIS,
	OPEN_LONTAR,
	EXPLAIN_RECIPE,
	OPEN_CAULDRON,
	SELECT_HERB,
	COMPLETE_FORMULA,
	BREW_POTION,
	RETURN_TO_SARI,
	GIVE_POTION,
	WAIT_HEAL_DIALOGUE,
	HEAL_SUCCESS,
	EXPLAIN_PLAGUE,
	EXPLAIN_MINIMAP,
]


static func make_default(enabled: bool = false) -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"enabled": enabled,
		"state": WAIT_INTRO if enabled else INACTIVE,
		"completed": false,
		"skipped": false,
		"lontar_introduced": false,
		"hud_plague_seen": false,
		"hud_minimap_seen": false,
		"bahula_switch_seen": false,
		"herb_pickup_seen": false,
		"combat_seen": false,
	}


static func normalize(raw: Variant) -> Dictionary:
	if not (raw is Dictionary):
		return make_default(false)
	var src: Dictionary = raw
	var enabled: bool = bool(src.get("enabled", false))
	var completed: bool = bool(src.get("completed", false))
	var skipped: bool = bool(src.get("skipped", false))
	var state_str: String = String(src.get("state", INACTIVE))
	if not ALL_STATES.has(state_str):
		state_str = COMPLETED if completed else (SKIPPED if skipped else (WAIT_INTRO if enabled else INACTIVE))
	if completed:
		enabled = false
		state_str = COMPLETED
	elif skipped:
		enabled = false
		state_str = SKIPPED
	return {
		"version": SAVE_VERSION,
		"enabled": enabled,
		"state": state_str,
		"completed": completed,
		"skipped": skipped,
		"lontar_introduced": bool(src.get("lontar_introduced", false)),
		"hud_plague_seen": bool(src.get("hud_plague_seen", false)),
		"hud_minimap_seen": bool(src.get("hud_minimap_seen", false)),
		"bahula_switch_seen": bool(src.get("bahula_switch_seen", false)),
		"herb_pickup_seen": bool(src.get("herb_pickup_seen", false)),
		"combat_seen": bool(src.get("combat_seen", false)),
	}


static func is_main_active(t: Dictionary) -> bool:
	if t.is_empty():
		return false
	if not bool(t.get("enabled", false)) or bool(t.get("completed", false)) or bool(t.get("skipped", false)):
		return false
	return MAIN_ACTIVE_STATES.has(String(t.get("state", INACTIVE)))


static func is_terminal(t: Dictionary) -> bool:
	return bool(t.get("completed", false)) or bool(t.get("skipped", false))


static func is_contextual_enabled(t: Dictionary) -> bool:
	return bool(t.get("completed", false)) and not bool(t.get("skipped", false))


static func get_patient_symptoms(patient_node: Node) -> Array[String]:
	var result: Array[String] = []
	if patient_node == null:
		return result
	if "current_symptoms" in patient_node:
		for raw_s in patient_node.current_symptoms:
			result.append(String(raw_s))
	return result


static func get_missing_tags(target_symptoms: Array, selected_herb_ids: Array) -> Array[String]:
	var required: Array[String] = AlchemyDatabase.get_required_tags_for_symptoms(target_symptoms)
	var combined: Array[String] = AlchemyDatabase.get_combined_tags(selected_herb_ids)
	var missing: Array[String] = []
	for tag in required:
		if not combined.has(tag):
			missing.append(tag)
	return missing


static func get_tag_label(tag_id: String) -> String:
	return AlchemyDatabase.get_tag_label(tag_id)


static func format_tags_natural(tags: Array) -> String:
	if tags.is_empty():
		return ""
	var labels: PackedStringArray = PackedStringArray()
	for t in tags:
		labels.append(AlchemyDatabase.get_tag_label(String(t)))
	if labels.size() == 1:
		return labels[0]
	if labels.size() == 2:
		return "%s dan %s" % [labels[0], labels[1]]
	var head: PackedStringArray = labels.slice(0, labels.size() - 1)
	return "%s, serta %s" % [", ".join(head), labels[labels.size() - 1]]


static func find_best_herb_for_tag(tag_id: String, selected_herb_ids: Array, missing_tags: Array = [], prefer_non_toxic: bool = true) -> String:
	var best_id: String = ""
	var best_score: int = -999
	for h in AlchemyDatabase.herbs_list:
		var hid: String = String(h.get("id", ""))
		if hid.is_empty():
			continue
		var left: int = GameManager.get_herb_count(hid) - selected_herb_ids.count(hid)
		if left <= 0:
			continue
		var tags: Array = h.get("effect_tags", [])
		if not tags.has(tag_id):
			continue
		var toxic: bool = tags.has("toksik")
		if prefer_non_toxic and toxic:
			continue
		var score: int = 10
		if not toxic:
			score += 20
		for mt in missing_tags:
			if tags.has(String(mt)):
				score += 5
		if left > 1:
			score += 1
		if score > best_score:
			best_score = score
			best_id = hid
	if best_id.is_empty() and prefer_non_toxic:
		return find_best_herb_for_tag(tag_id, selected_herb_ids, missing_tags, false)
	return best_id


static func find_any_safe_herb(selected_herb_ids: Array) -> String:
	for h in AlchemyDatabase.herbs_list:
		var hid: String = String(h.get("id", ""))
		var left: int = GameManager.get_herb_count(hid) - selected_herb_ids.count(hid)
		if left <= 0:
			continue
		var tags: Array = h.get("effect_tags", [])
		if not tags.has("toksik"):
			return hid
	return ""


static func find_detox_herb(selected_herb_ids: Array) -> String:
	return find_best_herb_for_tag("detoks", selected_herb_ids, ["detoks"], true)


static func find_potion_index_for_symptoms(symptoms: Array, allow_partial: bool = false) -> int:
	var best_idx: int = -1
	var best_rank: int = -1
	for i in range(GameManager.ready_potions.size()):
		var potion: Dictionary = GameManager.ready_potions[i]
		var res: Dictionary = AlchemyDatabase.evaluate_potion(potion.get("herb_ids", []), symptoms)
		var status: String = String(res.get("status", "FAIL"))
		var rank: int = -1
		if status == "PERFECT":
			rank = 3
		elif status == "GOOD":
			rank = 2
		elif allow_partial and status == "PARTIAL":
			rank = 1
		if rank > best_rank:
			best_rank = rank
			best_idx = i
	return best_idx


static func has_sufficient_stock_for_brew() -> bool:
	return GameManager.get_total_herb_stock() >= 2


static func can_inventory_treat(symptoms: Array, ready_potions: Array = []) -> bool:
	if symptoms.is_empty():
		return true
	for potion in ready_potions:
		if potion is Dictionary:
			var status: String = String(AlchemyDatabase.evaluate_potion(potion.get("herb_ids", []), symptoms).get("status", "FAIL"))
			if status in ["GOOD", "PERFECT"]:
				return true
	var stock: Array = GameManager.get_available_herbs().keys()
	for a in stock.size():
		for b in range(a, stock.size()):
			var pair := [String(stock[a]), String(stock[b])]
			if GameManager.can_consume_herbs(pair):
				var p_status: String = String(AlchemyDatabase.evaluate_potion(pair, symptoms).get("status", "FAIL"))
				if p_status in ["GOOD", "PERFECT"]:
					return true
			for c in range(b, stock.size()):
				var trio := [String(stock[a]), String(stock[b]), String(stock[c])]
				if GameManager.can_consume_herbs(trio):
					var t_status: String = String(AlchemyDatabase.evaluate_potion(trio, symptoms).get("status", "FAIL"))
					if t_status in ["GOOD", "PERFECT"]:
						return true
	return false
