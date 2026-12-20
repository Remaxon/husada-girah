extends Node
## GameManager — Mengelola Wabah Meter, Kantong Herbal Bersama (Starter Pack + Buku Lontar Usada permanen),
## Slot Ramuan Siap Pakai, status karakter aktif (Tabib Wira / Mpu Bahula), serta kondisi menang/kalah.

enum ActiveCharacter {
	TABIB,
	BAHULA,
}

const PERMANENT_LONTAR_ID: String = "buku_lontar_usada"
const MAX_READY_POTIONS: int = 3

const MAIN_MENU_SCENE: String = "res://scenes/ui/MainMenu.tscn"
var returning_to_menu := false

const STAGE_SCENES: Dictionary = {
	1: "res://scenes/stages/Stage01_DesaGirah3D.tscn",
	2: "res://scenes/stages/Stage02_HutanSendang3D.tscn",
	3: "res://scenes/stages/Stage03_PedepokanGirah3D.tscn",
	4: "res://scenes/stages/Stage04_AltarDurga3D.tscn",
}

const STAGE_NAMES: Dictionary = {
	1: "Dukuh Wates (Perbatasan Girah)",
	2: "Hutan Bambu & Sendang Hulu",
	3: "Inti Desa Girah & Mulut Gua Gandamayu",
	4: "Gua Altar Kuil Durga (Setra Gandamayu)",
}

## Batas Zona Aman default (Stage 1): Dukuh Wates (poligon pagar kayu)
const SAFE_VILLAGE_MIN_Y: float = 2700.0
const SAFE_CORRIDOR_MIN_X: float = 1516.0
const SAFE_CORRIDOR_MAX_X: float = 1684.0

## Starter Pack per Stage (dipakai saat mulai baru / Pilih Stage langsung;
## saat lanjut normal antar-stage, stok herbal & penemuan dibawa lanjut via Carry-Over).
const STARTER_HERBS: Dictionary = {
	"kunyit": 2,
	"jahe_merah": 2,
}

const STAGE_STARTER_HERBS: Dictionary = {
	1: STARTER_HERBS,
	2: {"kunyit": 2, "asam_jawa": 2, "jahe_merah": 2, "temulawak": 2, "daun_sirih": 2},
	3: {"kunyit": 2, "jahe_merah": 2, "temulawak": 2, "sambiloto": 2, "bunga_melati": 2, "brotowali": 2},
	4: {"jahe_merah": 2, "kencur": 2, "bunga_melati": 2, "brotowali": 2, "sambiloto": 2, "cengkeh": 2},
}

var current_stage: int = 1
var active_character: int = ActiveCharacter.TABIB
var is_switching_camera: bool = false
var tabib_node: Node2D = null
var bahula_node: Node2D = null
var safe_village_min_y: float = SAFE_VILLAGE_MIN_Y
var safe_corridor_min_x: float = SAFE_CORRIDOR_MIN_X
var safe_corridor_max_x: float = SAFE_CORRIDOR_MAX_X
var use_safe_corridor: bool = true
var safe_village_polygon: PackedVector2Array = PackedVector2Array()

## Item permanen, Inventori Tabib (Kuali), & Kantong Ekspedisi Mpu Bahula
var has_lontar_usada: bool = true
var has_portable_cauldron: bool = true
var herbal_inventory: Dictionary = {}
var bahula_expedition_pouch: Dictionary = {}
var discovered_herbs: Dictionary = {}
var ready_potions: Array = []
var selected_potion_index: int = 0
var _next_potion_uid: int = 1
var alchemy_from_station: bool = false

## Status Carry-Over & Checkpoint masuk stage (agar Retry mengembalikan stok masuk stage dengan adil)
var _next_load_mode: String = "fresh" # "fresh" | "carry_over" | "retry"
var _stage_entry_inventory: Dictionary = {}
var _stage_entry_discovered: Dictionary = {}
var _stage_entry_potions: Array = []
const ProgressSave = preload("res://autoload/ProgressSave.gd")
const TutorialSteps = preload("res://scripts/tutorial/TutorialSteps.gd")
const DEFAULT_SAVE := "user://awal_bab.dat"
var tutorial_state: Dictionary = TutorialSteps.make_default(false)
var _checkpoint_path := DEFAULT_SAVE
var _live_stage: Node
var _pending_progress := {}
var _outcome := {}
var _save_elapsed := 0.0
var _save_due := false
var _save_failed := false
var _save_on_entry := false
var _carry_inventory: Dictionary = {}
var _carry_discovered: Dictionary = {}
var _carry_potions: Array = []
var last_load_was_carry_over: bool = false

## Wabah Meter & jeda waktu (diperlambat 50% di semua stage; default Stage 1: 0.1625 * 0.5 = 0.08125%/detik)
var plague_meter: float = 10.0
var plague_rate_per_sec: float = 0.08125
var plague_rate_multiplier: float = 1.0
var seal_plague_factor: float = 1.0
var plague_pause_sources: Array[String] = []
var plague_slow_sources: Dictionary = {}
var modal_sources: Array[String] = []

## Progres Pasien Stage, Batu Segel Lipyakara & Gerbang Utara
var total_patients: int = 0
var cured_patients: int = 0
var total_seals: int = 0
var deactivated_seals: int = 0
var seal_states: Dictionary = {}
var north_gate_unlocked: bool = false
enum Evidence { UNKNOWN, SEARCH, LOCATED, VERIFIED }
var sendang_evidence := Evidence.UNKNOWN
const SENDANG_BONUS := 300
var diagnosed_patients: Dictionary = {}
var last_diagnosed_patient_id: String = ""
var stage_ended: bool = false

## Status Boss Fight Stage 4 (Calon Arang — 3 Fase Duel & Pertaubatan Break & Purify)
var is_boss_stage: bool = false
var boss_phase: int = 0
var boss_max_phases: int = 3
var boss_phase_name: String = ""
var boss_shields_remaining: int = 0
var boss_resolve_hp: int = 0
var boss_resolve_max: int = 180
var boss_is_vulnerable: bool = false
var boss_vulnerable_timer: float = 0.0
var boss_vulnerable_duration: float = 20.0
var boss_active_symptoms: Array[String] = []
var boss_pillars_alive: int = 0
var boss_pillars_total: int = 0

## Status Lini Serang (Mpu Bahula)
var bahula_hp: int = 100
var bahula_max_hp: int = 100
var bahula_retreat_cooldown: float = 0.0
var bahula_retreat_count: int = 0
var unbanked_danger_herbs: Array[String] = []

var _plague_emit_accum: float = 0.0


func _ready() -> void:
	_init_starter_inventory()
	for event in [EventBus.herb_inventory_changed, EventBus.ready_potions_changed,
			EventBus.patient_diagnosed, EventBus.patient_treated, EventBus.patient_cured,
			EventBus.bahula_pouch_changed, EventBus.camera_switch_finished,
			EventBus.enemy_defeated, EventBus.seal_state_changed, EventBus.boss_phase_changed,
			EventBus.pause_toggled, EventBus.bahula_retreated]:
		event.connect(_schedule_save)


func _process(delta: float) -> void:
	if stage_ended:
		return
	if is_instance_valid(_live_stage):
		_save_elapsed += delta
		if _save_due or (_save_elapsed >= 3.0 and not is_gameplay_blocked()):
			_save_checkpoint()

	var modal_active: bool = is_gameplay_blocked()

	# Hitung mundur cooldown pemulihan Mpu Bahula setelah Tactical Retreat
	if bahula_retreat_cooldown > 0.0 and not modal_active:
		bahula_retreat_cooldown = maxf(0.0, bahula_retreat_cooldown - delta)
		EventBus.bahula_retreat_cooldown_updated.emit(bahula_retreat_cooldown)

	# Laju Wabah Meter berhenti total saat dijeda (mis. saat membuka Buku Lontar Usada / Pause / Dialog)
	var remaining_objective: bool = (total_patients > 0 and cured_patients < total_patients) or (total_seals > 0 and deactivated_seals < total_seals) or (is_boss_stage and boss_shields_remaining > 0)
	if not is_plague_paused() and remaining_objective:
		plague_meter = clampf(plague_meter + plague_rate_per_sec * seal_plague_factor * plague_rate_multiplier * delta, 0.0, 100.0)
		_plague_emit_accum += delta
		if _plague_emit_accum >= 0.1 or plague_meter >= 100.0:
			_plague_emit_accum = 0.0
			EventBus.plague_meter_updated.emit(plague_meter, false)
		if plague_meter >= 100.0:
			_trigger_stage_lost()


func reset_for_stage(stage_number: int, initial_plague: float, plague_rate: float, patient_count: int, seal_count: int = 0) -> void:
	_live_stage = null
	_outcome = {}
	current_stage = stage_number
	active_character = ActiveCharacter.TABIB
	is_switching_camera = false
	stage_ended = false
	safe_village_min_y = SAFE_VILLAGE_MIN_Y
	safe_corridor_min_x = SAFE_CORRIDOR_MIN_X
	safe_corridor_max_x = SAFE_CORRIDOR_MAX_X
	use_safe_corridor = true
	safe_village_polygon = PackedVector2Array()

	plague_meter = clampf(initial_plague, 0.0, 99.0)
	plague_rate_per_sec = plague_rate
	plague_rate_multiplier = 1.0
	seal_plague_factor = 1.0
	plague_pause_sources.clear()
	plague_slow_sources.clear()
	modal_sources.clear()
	if stage_number != 1 and bool(tutorial_state.get("enabled", false)):
		tutorial_state["enabled"] = false

	total_patients = patient_count
	cured_patients = 0
	total_seals = seal_count
	deactivated_seals = 0
	seal_states.clear()
	for idx in range(1, seal_count + 1):
		seal_states[idx] = true
	north_gate_unlocked = false
	sendang_evidence = Evidence.UNKNOWN
	diagnosed_patients.clear()
	last_diagnosed_patient_id = ""

	is_boss_stage = (stage_number == 4)
	boss_phase = 1 if is_boss_stage else 0
	boss_max_phases = 3
	boss_phase_name = "Kabut Amarah" if is_boss_stage else ""
	boss_shields_remaining = 3 if is_boss_stage else 0
	boss_resolve_hp = 180 if is_boss_stage else 0
	boss_resolve_max = 180
	boss_is_vulnerable = false
	boss_vulnerable_timer = 0.0
	boss_active_symptoms.clear()
	boss_pillars_alive = 0
	boss_pillars_total = 0

	bahula_hp = bahula_max_hp
	bahula_retreat_cooldown = 0.0
	bahula_retreat_count = 0
	unbanked_danger_herbs.clear()
	bahula_expedition_pouch.clear()
	alchemy_from_station = false

	var load_mode: String = _next_load_mode
	_next_load_mode = "fresh"
	last_load_was_carry_over = false

	if load_mode == "carry_over" and stage_number > 1 and not _carry_inventory.is_empty():
		last_load_was_carry_over = true
		herbal_inventory = _carry_inventory.duplicate(true)
		discovered_herbs = _carry_discovered.duplicate(true)
		ready_potions = _carry_potions.duplicate(true)
		selected_potion_index = 0
		_sync_next_potion_uid()
		# Jaring pengaman: bila stok terbawa terlalu tipis (< 2 bahan), lengkapi Starter Pack minimum stage
		if get_total_herb_stock() < 2:
			_add_minimum_starter_herbs(stage_number)
	elif load_mode == "retry" and not _stage_entry_inventory.is_empty():
		herbal_inventory = _stage_entry_inventory.duplicate(true)
		discovered_herbs = _stage_entry_discovered.duplicate(true)
		ready_potions = _stage_entry_potions.duplicate(true)
		selected_potion_index = 0
		_sync_next_potion_uid()
	else:
		ready_potions.clear()
		selected_potion_index = 0
		_next_potion_uid = 1
		_init_starter_inventory(stage_number)

	_stage_entry_inventory = herbal_inventory.duplicate(true)
	_stage_entry_discovered = discovered_herbs.duplicate(true)
	_stage_entry_potions = ready_potions.duplicate(true)

	ScoreManager.reset_stage_score(stage_number)

	EventBus.active_character_changed.emit(active_character)
	EventBus.herb_inventory_changed.emit()
	EventBus.bahula_pouch_changed.emit(0, bahula_expedition_pouch)
	EventBus.ready_potions_changed.emit()
	EventBus.plague_meter_updated.emit(plague_meter, is_plague_paused())
	EventBus.bahula_hp_changed.emit(bahula_hp, bahula_max_hp)
	EventBus.patient_cured.emit("", cured_patients, total_patients)
	EventBus.seal_state_changed.emit(0, true, deactivated_seals, total_seals)
	EventBus.boss_phase_changed.emit(boss_phase, boss_max_phases, boss_phase_name, boss_active_symptoms)
	EventBus.boss_shield_state_changed.emit(boss_is_vulnerable, boss_vulnerable_timer, boss_pillars_alive, boss_pillars_total)
	EventBus.stage_reset.emit(stage_number)


func register_players(tabib: Node2D, bahula: Node2D) -> void:
	tabib_node = tabib
	bahula_node = bahula


func get_active_player_position() -> Vector2:
	if active_character == ActiveCharacter.BAHULA and bahula_node != null and is_instance_valid(bahula_node):
		return bahula_node.global_position
	if tabib_node != null and is_instance_valid(tabib_node):
		return tabib_node.global_position
	return Vector2.ZERO


func set_safe_zone_bounds(min_y: float, enable_corridor: bool = false, corr_min_x: float = 0.0, corr_max_x: float = 0.0, village_poly: PackedVector2Array = PackedVector2Array()) -> void:
	safe_village_min_y = min_y
	use_safe_corridor = enable_corridor
	safe_corridor_min_x = corr_min_x
	safe_corridor_max_x = corr_max_x
	safe_village_polygon = village_poly


func is_position_in_village(world_pos: Vector2) -> bool:
	if safe_village_polygon.size() >= 3:
		return Geometry2D.is_point_in_polygon(world_pos, safe_village_polygon)
	return world_pos.y >= safe_village_min_y


func is_position_in_safe_corridor(world_pos: Vector2) -> bool:
	return use_safe_corridor and world_pos.x >= safe_corridor_min_x and world_pos.x <= safe_corridor_max_x


func is_position_in_safe_zone(world_pos: Vector2) -> bool:
	return is_position_in_village(world_pos) or is_position_in_safe_corridor(world_pos)


func _init_starter_inventory(stage_number: int = 1) -> void:
	has_lontar_usada = true
	has_portable_cauldron = true
	herbal_inventory.clear()
	discovered_herbs.clear()
	var pack: Dictionary = STAGE_STARTER_HERBS.get(stage_number, STARTER_HERBS)
	for herb_id in pack.keys():
		herbal_inventory[String(herb_id)] = int(pack[herb_id])
		# Starter herbs sudah dimiliki sejak awal, bukan penemuan panen peta baru
		discovered_herbs[String(herb_id)] = true


func _add_minimum_starter_herbs(stage_number: int) -> void:
	var pack: Dictionary = STAGE_STARTER_HERBS.get(stage_number, STARTER_HERBS)
	for herb_id in pack.keys():
		var hid: String = String(herb_id)
		var min_amt: int = int(pack[herb_id])
		if int(herbal_inventory.get(hid, 0)) < min_amt:
			herbal_inventory[hid] = min_amt
		discovered_herbs[hid] = true


func _sync_next_potion_uid() -> void:
	var max_uid: int = 0
	for p in ready_potions:
		if typeof(p) == TYPE_DICTIONARY:
			# Rebuild cached effects for bottles carried from older databases.
			if current_stage >= 2 and p.has("herb_ids"):
				p.tags = AlchemyDatabase.get_combined_tags(p.herb_ids)
			max_uid = maxi(max_uid, int(p.get("uid", 0)))
	_next_potion_uid = max_uid + 1


func get_total_herb_stock() -> int:
	var total: int = 0
	for hid in herbal_inventory.keys():
		total += int(herbal_inventory[hid])
	return total


func get_stage_name(stage_number: int = -1) -> String:
	var num: int = current_stage if stage_number < 0 else stage_number
	return String(STAGE_NAMES.get(num, "Stage %d" % num))


func bank_pouch_silently() -> void:
	if bahula_expedition_pouch.is_empty():
		return
	for raw_id in bahula_expedition_pouch.keys():
		var hid: String = String(raw_id)
		var cnt: int = int(bahula_expedition_pouch[hid])
		if cnt > 0:
			herbal_inventory[hid] = int(herbal_inventory.get(hid, 0)) + cnt
	bahula_expedition_pouch.clear()
	EventBus.bahula_pouch_changed.emit(0, bahula_expedition_pouch)
	EventBus.herb_inventory_changed.emit()


## --- Manajemen Modal & Jeda / Perlambatan Wabah ---

func set_plague_paused(source: String, paused: bool) -> void:
	if paused:
		if not plague_pause_sources.has(source):
			plague_pause_sources.append(source)
	else:
		plague_pause_sources.erase(source)
	var now_paused: bool = is_plague_paused()
	EventBus.plague_paused_changed.emit(now_paused)
	EventBus.plague_meter_updated.emit(plague_meter, now_paused)


func set_plague_slow(source: String, multiplier: float) -> void:
	if multiplier >= 1.0:
		plague_slow_sources.erase(source)
	else:
		plague_slow_sources[source] = clampf(multiplier, 0.0, 1.0)
	var effective: float = 1.0
	for k in plague_slow_sources.keys():
		effective = minf(effective, float(plague_slow_sources[k]))
	plague_rate_multiplier = effective


func is_plague_paused() -> bool:
	return not plague_pause_sources.is_empty() or stage_ended or north_gate_unlocked


func set_modal_open(source: String, is_open: bool) -> void:
	if is_open:
		if not modal_sources.has(source):
			modal_sources.append(source)
	else:
		modal_sources.erase(source)


func is_gameplay_blocked() -> bool:
	return not modal_sources.is_empty() or stage_ended


func add_plague(delta_percent: float) -> void:
	if stage_ended or (current_stage == 2 and cured_patients >= total_patients and total_patients > 0):
		return
	if delta_percent > 0.0 and plague_pause_sources.has("tutorial"):
		return
	plague_meter = clampf(plague_meter + delta_percent, 0.0, 100.0)
	EventBus.plague_meter_updated.emit(plague_meter, is_plague_paused())
	if plague_meter >= 100.0:
		_trigger_stage_lost()


## --- Manajemen Kantong Herbal Bersama ---

func add_herb(herb_id: String, amount: int = 1, from_danger_zone: bool = false) -> bool:
	if amount <= 0:
		return false
	var current_count: int = int(herbal_inventory.get(herb_id, 0))
	herbal_inventory[herb_id] = current_count + amount

	if from_danger_zone:
		for _i in range(amount):
			unbanked_danger_herbs.append(herb_id)

	var is_first_discovery: bool = not discovered_herbs.has(herb_id)
	if is_first_discovery:
		discovered_herbs[herb_id] = true
		ScoreManager.record_new_herb_discovery(herb_id)

	EventBus.herb_collected.emit(herb_id, amount, is_first_discovery)
	EventBus.herb_inventory_changed.emit()
	return is_first_discovery


func get_herb_count(herb_id: String) -> int:
	return int(herbal_inventory.get(herb_id, 0))


func get_available_herbs() -> Dictionary:
	var result: Dictionary = {}
	for hid in herbal_inventory.keys():
		var cnt: int = int(herbal_inventory[hid])
		if cnt > 0:
			result[String(hid)] = cnt
	return result


func can_consume_herbs(herb_ids: Array) -> bool:
	var needed: Dictionary = {}
	for raw_id in herb_ids:
		var hid: String = String(raw_id)
		needed[hid] = int(needed.get(hid, 0)) + 1
	for hid in needed.keys():
		if get_herb_count(String(hid)) < int(needed[hid]):
			return false
	return true


func consume_herbs(herb_ids: Array) -> bool:
	if not can_consume_herbs(herb_ids):
		return false
	for raw_id in herb_ids:
		var hid: String = String(raw_id)
		herbal_inventory[hid] = maxi(0, get_herb_count(hid) - 1)
	EventBus.herb_inventory_changed.emit()
	return true


func clear_unbanked_danger_herbs() -> void:
	unbanked_danger_herbs.clear()


## --- Kantong Ekspedisi Mpu Bahula ---

func add_herb_to_bahula_pouch(herb_id: String, amount: int = 1) -> bool:
	if amount <= 0:
		return false
	var current_count: int = int(bahula_expedition_pouch.get(herb_id, 0))
	bahula_expedition_pouch[herb_id] = current_count + amount
	var is_first_discovery: bool = not discovered_herbs.has(herb_id)
	if is_first_discovery:
		discovered_herbs[herb_id] = true
		ScoreManager.record_new_herb_discovery(herb_id)
	EventBus.herb_collected.emit(herb_id, amount, is_first_discovery)
	EventBus.bahula_pouch_changed.emit(get_bahula_pouch_total(), bahula_expedition_pouch)
	return is_first_discovery


func get_bahula_pouch_total() -> int:
	var total: int = 0
	for hid in bahula_expedition_pouch.keys():
		total += int(bahula_expedition_pouch[hid])
	return total


func transfer_bahula_pouch_to_tabib() -> int:
	var total_moved: int = get_bahula_pouch_total()
	if total_moved <= 0:
		return 0

	var summary_parts: PackedStringArray = PackedStringArray()
	for raw_id in bahula_expedition_pouch.keys():
		var hid: String = String(raw_id)
		var cnt: int = int(bahula_expedition_pouch[hid])
		if cnt <= 0:
			continue
		herbal_inventory[hid] = int(herbal_inventory.get(hid, 0)) + cnt
		summary_parts.append("%s x%d" % [AlchemyDatabase.get_herb_name(hid), cnt])

	bahula_expedition_pouch.clear()
	var summary_text: String = ", ".join(summary_parts)

	EventBus.bahula_pouch_changed.emit(0, bahula_expedition_pouch)
	EventBus.herb_inventory_changed.emit()
	EventBus.bahula_pouch_transferred.emit(total_moved, summary_text)
	EventBus.feedback_requested.emit(
		"GOOD",
		"KANTONG BAHULA DISETOR (+%d BAHAN)!" % total_moved,
		"Mpu Bahula menyerahkan %s ke inventori/Kuali Tabib Wira. Tekan [R] untuk meracik!" % summary_text
	)
	return total_moved


## --- Slot Ramuan Siap Pakai ---

func brew_potion_into_pouch(selected_herb_ids: Array) -> Dictionary:
	## Memeriksa stok & toksisitas langsung saat meracik di Meja Alkimia.
	## Jika TOKSIK tanpa detoks -> bahan terbuang, penalti skor & Wabah Meter +5% langsung terjadi!
	## Jika aman -> masuk ke Slot Ramuan Siap Pakai (maks. 3 botol).
	if selected_herb_ids.size() < 2 or selected_herb_ids.size() > 3:
		return {"ok": false, "reason": "Pilih 2 hingga 3 herbal untuk meracik ramuan."}
	if not can_consume_herbs(selected_herb_ids):
		return {"ok": false, "reason": "Stok herbal di kantong tidak mencukupi."}

	var tox: Dictionary = AlchemyDatabase.check_toxicity(selected_herb_ids)
	if bool(tox["is_dangerous"]):
		consume_herbs(selected_herb_ids)
		add_plague(5.0)
		ScoreManager.record_brew_failure(true)
		var toxic_names: String = ", ".join(PackedStringArray(tox["toxic_herbs"]))
		var msg: String = "Ramuan meledak berasap ungu di lumpang! %s mengandung [Peringatan Toksik]. Padukan dengan herbal [Penawar Racun / detoks] seperti Temulawak, Sambiloto, atau Akar Alang-Alang! (-50 Skor, Wabah +5%%)" % toxic_names
		EventBus.feedback_requested.emit("TOXIC", "BAHAYA TOKSIK!", msg)
		return {"ok": false, "toxic_explosion": true, "reason": msg}

	if ready_potions.size() >= MAX_READY_POTIONS:
		return {"ok": false, "reason": "Slot Ramuan penuh (maks. 3 botol). Berikan ke pasien atau buang salah satu botol dulu."}

	consume_herbs(selected_herb_ids)
	var clean_ids: Array[String] = []
	var names: PackedStringArray = PackedStringArray()
	for raw_id in selected_herb_ids:
		var hid: String = String(raw_id)
		clean_ids.append(hid)
		names.append(AlchemyDatabase.get_herb_name(hid))

	var tags: Array[String] = AlchemyDatabase.get_combined_tags(clean_ids)
	var potion: Dictionary = {
		"uid": _next_potion_uid,
		"herb_ids": clean_ids,
		"label": " + ".join(names),
		"tags": tags,
		"toxic_neutralized": bool(tox["is_neutralized"]),
	}
	_next_potion_uid += 1
	ready_potions.append(potion)
	selected_potion_index = ready_potions.size() - 1
	EventBus.ready_potions_changed.emit()

	var ready_msg: String = "Ramuan (%s) siap dipakai! Dekati warga sakit lalu tekan [E] untuk mengobati." % potion["label"]
	if bool(potion["toxic_neutralized"]):
		ready_msg = "Racun Kecubung berhasil dinetralkan oleh [Penawar Racun]! " + ready_msg
	EventBus.feedback_requested.emit("INFO", "RAMUAN SELESAI DIRACIK", ready_msg)
	return {"ok": true, "potion": potion}


func get_selected_potion() -> Dictionary:
	if ready_potions.is_empty():
		return {}
	selected_potion_index = clampi(selected_potion_index, 0, ready_potions.size() - 1)
	return ready_potions[selected_potion_index]


func select_potion(index: int) -> void:
	if index >= 0 and index < ready_potions.size():
		selected_potion_index = index
		EventBus.ready_potions_changed.emit()


func consume_selected_potion() -> Dictionary:
	if ready_potions.is_empty():
		return {}
	selected_potion_index = clampi(selected_potion_index, 0, ready_potions.size() - 1)
	var potion: Dictionary = ready_potions[selected_potion_index]
	ready_potions.remove_at(selected_potion_index)
	if ready_potions.is_empty():
		selected_potion_index = 0
	else:
		selected_potion_index = clampi(selected_potion_index, 0, ready_potions.size() - 1)
	EventBus.ready_potions_changed.emit()
	return potion


func discard_potion(index: int) -> void:
	if index >= 0 and index < ready_potions.size():
		ready_potions.remove_at(index)
		selected_potion_index = clampi(selected_potion_index, 0, maxi(0, ready_potions.size() - 1))
		EventBus.ready_potions_changed.emit()


## --- Manajemen Pasien ---

func register_patient_diagnosed(patient_id: String, patient_name: String, symptoms: Array) -> void:
	var sym_copy: Array[String] = []
	for s in symptoms:
		sym_copy.append(String(s))
	var entry: Dictionary = {
		"id": patient_id,
		"name": patient_name,
		"symptoms": sym_copy,
		"cured": sym_copy.is_empty(),
	}
	diagnosed_patients[patient_id] = entry
	last_diagnosed_patient_id = patient_id
	EventBus.patient_diagnosed.emit(entry)


func update_patient_symptoms(patient_id: String, remaining_symptoms: Array, is_cured: bool) -> void:
	if diagnosed_patients.has(patient_id):
		var entry: Dictionary = diagnosed_patients[patient_id]
		var sym_copy: Array[String] = []
		for s in remaining_symptoms:
			sym_copy.append(String(s))
		entry["symptoms"] = sym_copy
		entry["cured"] = is_cured
		diagnosed_patients[patient_id] = entry
		EventBus.patient_diagnosed.emit(entry)


func record_patient_cured(patient_id: String, original_symptom_count: int, eval_status: String) -> void:
	cured_patients += 1
	update_patient_symptoms(patient_id, [], true)

	if eval_status == "PERFECT":
		add_plague(-12.0)
	else:
		add_plague(-10.0)

	ScoreManager.record_patient_cured(original_symptom_count, eval_status == "PERFECT")
	EventBus.patient_cured.emit(patient_id, cured_patients, total_patients)
	_check_stage_unlock_conditions(true, false)


func is_seal_active(seal_id: int) -> bool:
	return bool(seal_states.get(seal_id, false))


func get_seal_plague_factor() -> float:
	if total_seals <= 0:
		return 1.0
	match deactivated_seals:
		0:
			return 1.0
		1:
			return 0.75
		2:
			return 0.50
		_:
			return 0.30


func deactivate_seal(seal_id: int, seal_label: String = "") -> bool:
	if total_seals <= 0 or not is_seal_active(seal_id):
		return false
	seal_states[seal_id] = false
	var count_off: int = 0
	for k in seal_states.keys():
		if not bool(seal_states[k]):
			count_off += 1
	deactivated_seals = count_off
	seal_plague_factor = get_seal_plague_factor()

	var clean_name: String = seal_label if not seal_label.is_empty() else "Batu Segel %d" % seal_id
	ScoreManager.record_seal_deactivated(clean_name)
	EventBus.seal_state_changed.emit(seal_id, false, deactivated_seals, total_seals)
	EventBus.plague_meter_updated.emit(plague_meter, is_plague_paused())
	if deactivated_seals >= total_seals:
		EventBus.all_seals_deactivated.emit()

	_check_stage_unlock_conditions(false, true)
	return true


func simulate_next_seal() -> int:
	for idx in range(1, total_seals + 1):
		if is_seal_active(idx):
			deactivate_seal(idx, "Batu Segel %d" % idx)
			return idx
	return 0


func confirm_sendang_evidence() -> void:
	if current_stage != 2 or stage_ended or sendang_evidence != Evidence.LOCATED:
		return
	sendang_evidence = Evidence.VERIFIED
	ScoreManager.total_score += SENDANG_BONUS
	EventBus.score_updated.emit(ScoreManager.total_score, SENDANG_BONUS, ScoreManager.current_streak, "Penyelidikan bejana")
	EventBus.feedback_requested.emit("GOOD", "Bukti teluh ditemukan  +300", "Bahula menemukan sisa ritual di tepi Sendang Berkabut. Jejak cairan hitam mengarah ke air.")
	_check_stage_unlock_conditions(false, false)
	_save_checkpoint()


func _check_stage_unlock_conditions(from_patient: bool, from_seal: bool) -> void:
	var patients_done: bool = (total_patients <= 0) or (cured_patients >= total_patients)
	var seals_done: bool = (total_seals <= 0) or (deactivated_seals >= total_seals)

	if patients_done and seals_done and not north_gate_unlocked and not stage_ended:
		if current_stage == 2 and sendang_evidence != Evidence.VERIFIED:
			if sendang_evidence == Evidence.UNKNOWN:
				sendang_evidence = Evidence.SEARCH
			set_plague_paused("sendang_recovered", true)
			EventBus.feedback_requested.emit("INFO", "5/5 pulih · Selidiki sendang", "Wabah berhenti. Gunakan Bahula [Tab] dan periksa tepian barat Sendang Berkabut di timur laut [M].")
			return
		north_gate_unlocked = true
		EventBus.plague_meter_updated.emit(plague_meter, true)
		EventBus.all_patients_cured.emit()
		var gate_title: String = "SEMUA WARGA DUKUH WATES TELAH SEMBUH! (%d/%d)" % [cured_patients, total_patients]
		var gate_msg: String = "Kabut di Gerbang Dukuh mereda, hewan buas hutan menjauh, dan Gerbang Utara menuju Stage 2 (Hutan Bambu & Sendang Hulu) kini TERBUKA bercahaya hijau! Wira maupun Bahula dapat menuju Gerbang Utara bersama."
		if current_stage == 2:
			gate_title = "SEMUA PENGUNGSI SENDANG HULU TELAH SEMBUH! (%d/%d)" % [cured_patients, total_patients]
			gate_msg = "Kabut hutan mereda dan Gerbang Utara menuju Stage 3 (Inti Desa Girah & Pedepokan) kini TERBUKA bercahaya hijau! Wira dan Bahula dapat melaju bersama menuju Desa Girah."
		elif current_stage == 3:
			gate_title = "WARGA GIRAH PULIH & 3 BATU SEGEL LIPYAKARA RUNTUH!"
			gate_msg = "Seluruh 6/6 warga Desa Girah sembuh & 3/3 Batu Segel Lipyakara dinonaktifkan! Gerbang Belakang Pedepokan menuju Stage 4 (Setra Gandamayu & Altar Kuil Durga) kini TERBUKA hijau!"
		EventBus.feedback_requested.emit("PERFECT", gate_title, gate_msg)
	elif current_stage == 3:
		if from_patient and patients_done and not seals_done:
			EventBus.feedback_requested.emit(
				"GOOD",
				"6/6 WARGA SEMBUH! LANJUTKAN MISI SEGEL",
				"Seluruh warga Pedepokan sudah sembuh! Tugaskan Mpu Bahula [Tab] untuk menonaktifkan %d Batu Segel Lipyakara tersisa agar Gerbang Utara terbuka." % (total_seals - deactivated_seals)
			)
		elif from_seal and seals_done and not patients_done:
			EventBus.feedback_requested.emit(
				"PERFECT",
				"3/3 BATU SEGEL LIPYAKARA NONAKTIF!",
				"Laju Wabah Meter melambat drastis hingga 30%%! Sekarang bantu Tabib Wira menyembuhkan sisa %d warga Pedepokan Girah." % (total_patients - cured_patients)
			)


func complete_stage_at_gate() -> void:
	if north_gate_unlocked and not stage_ended:
		_trigger_stage_won()


func set_boss_phase_state(phase_num: int, phase_name: String, symptoms: Array, pillars_alive: int, pillars_total: int) -> void:
	boss_phase = phase_num
	boss_phase_name = phase_name
	boss_shields_remaining = maxi(0, boss_max_phases - phase_num + 1)
	boss_is_vulnerable = false
	boss_vulnerable_timer = 0.0
	boss_pillars_alive = pillars_alive
	boss_pillars_total = pillars_total
	boss_active_symptoms.clear()
	for s in symptoms:
		boss_active_symptoms.append(String(s))
	register_patient_diagnosed("boss_calon_arang", "Calon Arang — Fase %d (%s)" % [phase_num, phase_name], boss_active_symptoms)
	EventBus.boss_phase_changed.emit(boss_phase, boss_max_phases, boss_phase_name, boss_active_symptoms)
	EventBus.boss_shield_state_changed.emit(false, 0.0, boss_pillars_alive, boss_pillars_total)


func set_boss_shield_vulnerable(vulnerable: bool, remaining_sec: float, pillars_alive: int, pillars_total: int) -> void:
	boss_is_vulnerable = vulnerable
	boss_vulnerable_timer = remaining_sec
	boss_pillars_alive = pillars_alive
	boss_pillars_total = pillars_total
	EventBus.boss_shield_state_changed.emit(boss_is_vulnerable, boss_vulnerable_timer, boss_pillars_alive, boss_pillars_total)
	EventBus.boss_stagger_state_changed.emit(boss_is_vulnerable, boss_vulnerable_timer)


func set_boss_resolve(cur_hp: int, max_hp: int) -> void:
	boss_resolve_max = maxi(1, max_hp)
	boss_resolve_hp = clampi(cur_hp, 0, boss_resolve_max)
	EventBus.boss_resolve_changed.emit(boss_resolve_hp, boss_resolve_max, boss_phase)


func record_boss_phase_broken(phase_num: int, symptom_count: int, eval_status: String) -> void:
	if stage_ended or not is_boss_stage:
		return
	boss_is_vulnerable = false
	boss_vulnerable_timer = 0.0
	boss_shields_remaining = maxi(0, boss_max_phases - phase_num)
	update_patient_symptoms("boss_calon_arang", [], true)
	add_plague(-18.0 if eval_status == "PERFECT" else -14.0)
	ScoreManager.record_boss_phase_cleared(phase_num, symptom_count, eval_status == "PERFECT")
	EventBus.boss_phase_broken.emit(phase_num, boss_shields_remaining)
	EventBus.boss_stagger_state_changed.emit(false, 0.0)
	if boss_shields_remaining <= 0:
		north_gate_unlocked = true
		EventBus.all_patients_cured.emit()
		_trigger_stage_won()


func has_stage_scene(stage_number: int) -> bool:
	return STAGE_SCENES.has(stage_number)


func read_checkpoint() -> Dictionary:
	return ProgressSave.read(_checkpoint_path)


func _schedule_save(_a = null, _b = null, _c = null, _d = null) -> void:
	if is_instance_valid(_live_stage):
		_save_due = true


func _notification(what: int) -> void:
	if what in [NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		_save_checkpoint()


func _save_checkpoint() -> void:
	if not is_instance_valid(_live_stage) or not _live_stage.is_inside_tree():
		return
	if stage_ended and _outcome.is_empty():
		return
	_save_due = false
	_save_elapsed = 0.0
	var data := {
		"stage": current_stage, "inventory": _stage_entry_inventory,
		"discovered": _stage_entry_discovered, "potions": _stage_entry_potions,
		"progress": ProgressSave.capture(_live_stage, _outcome),
	}
	var result := ProgressSave.write(_checkpoint_path, data)
	if result != OK and not _save_failed:
		push_warning("Gagal menyimpan progres: %s" % error_string(result))
		EventBus.feedback_requested.emit("FAIL", "Progres belum tersimpan", "Periksa ruang kosong dan izin penyimpanan.")
	_save_failed = result != OK


func is_restoring_progress() -> bool:
	return not _pending_progress.is_empty()


func opening_boss_phase() -> int:
	return int(_pending_progress.game.boss_phase) if is_restoring_progress() else 1


func activate_stage(sim: Node) -> void:
	# The 2D simulation is ready, but the 3D wrappers haven't copied positions yet.
	if not _save_on_entry:
		return
	_save_on_entry = false
	var restoring := is_restoring_progress()
	if restoring:
		ProgressSave.restore(sim, _pending_progress)
		_sync_next_potion_uid()
		_outcome = _pending_progress.outcome
		_pending_progress = {}
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--uji-") and _checkpoint_path == DEFAULT_SAVE:
			return
	_live_stage = sim
	_save_elapsed = 0.0
	_save_due = false
	if restoring:
		sim.get_parent().ready.connect(_finish_restore, CONNECT_ONE_SHOT)
	else:
		_save_checkpoint()


func _finish_restore() -> void:
	# Rebuild gate collisions, 3D fog and result UI without awarding points twice.
	if north_gate_unlocked and not is_boss_stage:
		EventBus.all_patients_cured.emit()
	if not _outcome.is_empty():
		stage_ended = true
		set_plague_paused("stage_end", true)
		if _outcome.won:
			EventBus.stage_won.emit(_outcome.summary)
		else:
			EventBus.stage_lost.emit(_outcome.summary)
	else:
		EventBus.feedback_requested.emit("INFO", "Perjalanan dilanjutkan", get_stage_name())


func start_journey(first_stage: PackedScene, checkpoint: Dictionary = {}) -> Error:
	var scene := first_stage
	if not checkpoint.is_empty() and checkpoint.stage != 1:
		scene = load(STAGE_SCENES[checkpoint.stage]) as PackedScene
	if scene == null:
		return ERR_CANT_OPEN
	_next_load_mode = "fresh"
	_pending_progress = {}
	if not checkpoint.is_empty():
		_stage_entry_inventory = checkpoint.inventory
		_stage_entry_discovered = checkpoint.discovered
		_stage_entry_potions = checkpoint.potions
		_next_load_mode = "retry"
		_pending_progress = checkpoint.get("progress", {})
		tutorial_state = TutorialSteps.make_default(false)
	else:
		tutorial_state = TutorialSteps.make_default(true)
	_save_on_entry = true
	var result := get_tree().change_scene_to_packed(scene)
	if result != OK:
		_save_on_entry = false
		_pending_progress = {}
		_next_load_mode = "fresh"
	return result


const CutscenePlayer = preload("res://scripts/ui/CutscenePlayer.gd")
var cutscene: CutscenePlayer
var changing_chapter := false


func play_cutscene(paths: Array) -> bool:
	if cutscene != null:
		return false
	var tree := get_tree()
	var was_paused := tree.paused
	tree.paused = true
	cutscene = CutscenePlayer.new()
	add_child(cutscene)
	var ok := await cutscene.play(paths)
	cutscene.hide()
	cutscene.queue_free()
	cutscene = null
	tree.paused = was_paused
	return ok


func advance_chapter(stage_number: int) -> void:
	if changing_chapter or returning_to_menu or cutscene != null or not stage_ended or not STAGE_SCENES.has(stage_number):
		return
	if stage_number == 4 and (current_stage != 3 or not _outcome.get("won", false)):
		return
	changing_chapter = true
	var tree := get_tree()
	var mist := preload("res://scripts/ui/UsadaMist.gd").new()
	add_child(mist)
	await mist.cover_gameplay(tree.current_scene)
	var ready_to_enter := true
	if stage_number == 4:
		ready_to_enter = await mist.play_clips([CutscenePlayer.BEFORE_STAGE_4])
	if not ready_to_enter or go_to_stage(stage_number, true) != OK:
		mist.restore_gameplay()
	else:
		await tree.scene_changed
		var was_paused := tree.paused
		tree.paused = true
		await tree.process_frame
		var reveal := mist.create_tween()
		reveal.tween_method(mist._clear, 0.0, 1.0, 1.5)
		await reveal.finished
		tree.paused = was_paused
	mist.queue_free()
	changing_chapter = false


func go_to_stage(stage_number: int, carry_over: bool = false) -> Error:
	if not STAGE_SCENES.has(stage_number):
		return ERR_INVALID_PARAMETER
	if carry_over:
		bank_pouch_silently()
		_carry_inventory = herbal_inventory.duplicate(true)
		_carry_discovered = discovered_herbs.duplicate(true)
		_carry_potions = ready_potions.duplicate(true)
		_next_load_mode = "carry_over"
	else:
		_next_load_mode = "fresh"
		tutorial_state = TutorialSteps.make_default(false)
	if stage_number != 1:
		tutorial_state["enabled"] = false
		set_plague_paused("tutorial", false)
	var scene_path: String = String(STAGE_SCENES[stage_number])
	_save_on_entry = true
	var result := get_tree().change_scene_to_file(scene_path)
	if result != OK:
		_save_on_entry = false
	return result


func prepare_retry_stage() -> void:
	_next_load_mode = "retry"
	_save_on_entry = is_instance_valid(_live_stage)
	if current_stage == 1 and bool(tutorial_state.get("enabled", false)) and not TutorialSteps.is_terminal(tutorial_state):
		tutorial_state["state"] = TutorialSteps.WAIT_INTRO


func enter_main_menu() -> void:
	_live_stage = null
	## Menghentikan laju Wabah Meter & membersihkan seluruh kunci modal ketika berada di Menu Utama.
	stage_ended = true
	is_switching_camera = false
	plague_pause_sources.clear()
	plague_slow_sources.clear()
	modal_sources.clear()
	tabib_node = null
	bahula_node = null


func go_to_main_menu() -> void:
	var tree := get_tree()
	if returning_to_menu:
		return
	if tree.current_scene == null:
		tree.change_scene_to_file(MAIN_MENU_SCENE)
		return
	if tree.current_scene.scene_file_path == MAIN_MENU_SCENE:
		return
	_save_checkpoint()
	returning_to_menu = true
	var mist := preload("res://scripts/ui/UsadaMist.gd").new()
	add_child(mist)
	var was_paused := tree.paused
	tree.paused = true
	await mist.cover_gameplay(tree.current_scene)
	if tree.change_scene_to_file(MAIN_MENU_SCENE) != OK:
		mist.restore_gameplay()
		tree.paused = was_paused
		push_error("Menu utama gagal dimuat.")
	else:
		await tree.scene_changed
		tree.paused = false
		await tree.current_scene.reveal_main_menu(mist)
	mist.queue_free()
	returning_to_menu = false


## --- Manajemen Proxy Control & HP Mpu Bahula ---

func can_switch_character() -> bool:
	if is_gameplay_blocked() or is_switching_camera:
		return false
	if active_character == ActiveCharacter.TABIB and bahula_retreat_cooldown > 0.0:
		EventBus.feedback_requested.emit(
			"FAIL",
			"MPU BAHULA SEDANG PEMULIHAN",
			"Mpu Bahula sedang memulihkan tenaga di Posko (%.1f detik tersisa)." % bahula_retreat_cooldown
		)
		return false
	return true


func request_switch_character() -> bool:
	if not can_switch_character():
		return false
	var target: int = ActiveCharacter.BAHULA if active_character == ActiveCharacter.TABIB else ActiveCharacter.TABIB
	is_switching_camera = true
	EventBus.interaction_prompt_changed.emit("")
	EventBus.camera_switch_started.emit(target)
	return true


func complete_switch_character(target_character: int) -> void:
	active_character = target_character
	is_switching_camera = false
	EventBus.active_character_changed.emit(active_character)
	EventBus.camera_switch_finished.emit(active_character)


func damage_bahula(amount: int) -> bool:
	if stage_ended or amount <= 0:
		return false
	bahula_hp = maxi(0, bahula_hp - amount)
	EventBus.bahula_hp_changed.emit(bahula_hp, bahula_max_hp)
	if bahula_hp <= 0:
		_trigger_bahula_retreat()
		return true
	return false


func heal_bahula(amount: int) -> void:
	if bahula_hp >= bahula_max_hp or amount <= 0:
		return
	bahula_hp = mini(bahula_max_hp, bahula_hp + amount)
	EventBus.bahula_hp_changed.emit(bahula_hp, bahula_max_hp)


func _trigger_bahula_retreat() -> void:
	bahula_retreat_count += 1
	bahula_retreat_cooldown = 5.0
	bahula_hp = int(bahula_max_hp * 0.5)

	var lost_note: String = ""
	var pouch_keys := bahula_expedition_pouch.keys()
	if current_stage == 2:
		pouch_keys = pouch_keys.filter(func(id):
			return not AlchemyDatabase.is_sendang_herb(id))
	if not pouch_keys.is_empty():
		var lost_id: String = String(pouch_keys.back())
		var new_cnt: int = int(bahula_expedition_pouch[lost_id]) - 1
		if new_cnt <= 0:
			bahula_expedition_pouch.erase(lost_id)
		else:
			bahula_expedition_pouch[lost_id] = new_cnt
		EventBus.bahula_pouch_changed.emit(get_bahula_pouch_total(), bahula_expedition_pouch)
		lost_note = " 1x %s terjatuh dari Kantong Bahula saat mundur." % AlchemyDatabase.get_herb_name(lost_id)
	unbanked_danger_herbs.clear()

	var penalty := 8 if current_stage == 2 else 12
	add_plague(penalty)
	EventBus.bahula_hp_changed.emit(bahula_hp, bahula_max_hp)
	EventBus.bahula_retreated.emit(bahula_retreat_cooldown)
	var enemy_source: String = "antek teluh hutan" if current_stage == 2 else ("Murid Teluh & Roh Lipyakara" if current_stage == 3 else ("Calon Arang & pengawal Altar Durga" if current_stage == 4 else "hewan buas"))
	EventBus.feedback_requested.emit(
		"TOXIC",
		"MUNDUR DARURAT (TACTICAL RETREAT)",
		"HP Mpu Bahula habis akibat serangan %s! Mpu Bahula mundur ke Zona Aman (cooldown 5 dtk, Wabah +%d%%).%s" % [enemy_source, penalty, lost_note]
	)


## --- Menang / Kalah Stage ---

func trigger_stage_clear_simulation() -> void:
	if stage_ended:
		return
	if total_patients > 0:
		cured_patients = total_patients
	if total_seals > 0:
		for k in seal_states.keys():
			seal_states[k] = false
		deactivated_seals = total_seals
		seal_plague_factor = get_seal_plague_factor()
		EventBus.seal_state_changed.emit(0, false, deactivated_seals, total_seals)
	if is_boss_stage:
		boss_phase = boss_max_phases
		boss_shields_remaining = 0
		boss_is_vulnerable = false
		boss_pillars_alive = 0
		EventBus.boss_phase_broken.emit(boss_max_phases, 0)
	north_gate_unlocked = true
	EventBus.patient_cured.emit("", cured_patients, total_patients)
	EventBus.all_patients_cured.emit()
	_trigger_stage_won()


func _trigger_stage_won() -> void:
	if stage_ended:
		return
	stage_ended = true
	bank_pouch_silently()
	set_plague_paused("stage_end", true)
	var summary: Dictionary = ScoreManager.finalize_stage(plague_meter, bahula_retreat_count)
	summary["cured_patients"] = cured_patients
	summary["total_patients"] = total_patients
	summary["deactivated_seals"] = deactivated_seals
	summary["total_seals"] = total_seals
	summary["boss_phase"] = boss_phase
	summary["boss_max_phases"] = boss_max_phases
	summary["boss_shields_broken"] = boss_max_phases - boss_shields_remaining
	summary["plague_meter"] = plague_meter
	summary["carry_herb_stock"] = get_total_herb_stock()
	summary["carry_potion_count"] = ready_potions.size()
	summary["discovered_count"] = discovered_herbs.size()
	_outcome = {"won": true, "summary": summary}
	_save_checkpoint()
	EventBus.stage_won.emit(summary)
	# Hanya kemenangan baru. Memuat hasil tersimpan tidak mengulang film.
	if current_stage == 4 and is_boss_stage and boss_shields_remaining == 0:
		play_cutscene([CutscenePlayer.ENDING])


func _trigger_stage_lost() -> void:
	if stage_ended:
		return
	stage_ended = true
	set_plague_paused("stage_end", true)
	var summary: Dictionary = ScoreManager.get_current_breakdown(plague_meter)
	summary["cured_patients"] = cured_patients
	summary["total_patients"] = total_patients
	summary["deactivated_seals"] = deactivated_seals
	summary["total_seals"] = total_seals
	summary["boss_phase"] = boss_phase
	summary["boss_max_phases"] = boss_max_phases
	summary["boss_shields_broken"] = boss_max_phases - boss_shields_remaining
	summary["plague_meter"] = plague_meter
	_outcome = {"won": false, "summary": summary}
	_save_checkpoint()
	EventBus.stage_lost.emit(summary)
