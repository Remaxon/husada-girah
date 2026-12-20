extends Area2D
## Placed on the dry western bank, away from the herb and incense interactions.
const E = GameManager.Evidence
const BANK := Vector2(2280,960)
const SEARCH_CENTER := Vector2(2400,970)
const WEST := Vector2(640,1450)
var sim
var dialogue

func _ready() -> void:
	sim = get_parent()
	position = BANK
	collision_layer = 32
	collision_mask = 0
	monitoring = false
	var shape := CollisionShape2D.new()
	shape.shape = CircleShape2D.new()
	shape.shape.radius = 36.
	add_child(shape)
	dialogue = preload("res://scripts/dialogue/SendangExamination.gd").new()
	add_child(dialogue)
	EventBus.patient_diagnosed.connect(_diagnosed)

func _diagnosed(record: Dictionary) -> void:
	if record.cured:
		return
	if "teluh_urat_hitam" in record.symptoms:
		EventBus.feedback_requested.emit("INFO","Peluruh Teluh · Hutan Bambu","Cari Bangle atau Kayu Secang di barat posko.")
	if record.id in ["patient_s2_3","patient_s2_5"] and GameManager.sendang_evidence==E.UNKNOWN:
		GameManager.sendang_evidence = E.SEARCH
		EventBus.feedback_requested.emit("INFO","Jejak teluh di hulu  [M]","Cari asal asap di tepi barat Sendang Berkabut.")
		GameManager._schedule_save()

func _process(_delta: float) -> void:
	if GameManager.sendang_evidence>=E.LOCATED or GameManager.is_gameplay_blocked() or GameManager.is_switching_camera:
		return
	if GameManager.active_character==GameManager.ActiveCharacter.BAHULA and global_position.distance_to(sim.player_bahula.global_position)<315.:
		GameManager.sendang_evidence = E.LOCATED
		GameManager._schedule_save()
		EventBus.feedback_requested.emit("INFO","Asap dari bejana retak","Periksa bejana [E] saat aman.")

func can_interact(actor: Node) -> bool:
	return actor==sim.player_bahula and GameManager.active_character==GameManager.ActiveCharacter.BAHULA

func unsafe() -> bool:
	if sim.player_bahula.is_invulnerable():
		return true
	for enemy in sim.enemies_container.get_children():
		if not is_instance_valid(enemy) or enemy.is_queued_for_deletion():
			continue
		if "current_hp" in enemy:
			if enemy.current_hp > 0 and enemy.global_position.distance_to(sim.player_bahula.global_position) < 125.:
				return true
		elif enemy is Node2D and enemy.global_position.distance_to(sim.player_bahula.global_position) < 125.:
			return true
	return false

func get_interaction_prompt(_actor: Node) -> String:
	if GameManager.sendang_evidence==E.VERIFIED:
		return "Bejana ritual sudah diperiksa"
	if unsafe():
		return "Tunggu hingga aman untuk memeriksa bejana"
	return "[E] Periksa Bejana Mencurigakan"

func interact(actor: Node) -> void:
	if not can_interact(actor) or GameManager.is_gameplay_blocked() or GameManager.is_switching_camera or GameManager.returning_to_menu:
		return
	if GameManager.sendang_evidence==E.VERIFIED or unsafe() or not overlaps_interactor(actor):
		return
	GameManager.sendang_evidence = E.LOCATED
	dialogue.open(sim)

func overlaps_interactor(actor: Node) -> bool:
	return actor.interact_area.overlaps_area(self)

func needs_west() -> bool:
	var r: Dictionary = GameManager.diagnosed_patients.get("patient_s2_4",{})
	if "teluh_urat_hitam" not in r.get("symptoms",[]):
		return false
	for id in ["bangle","kayu_secang"]:
		if GameManager.get_herb_count(id)>0 or GameManager.bahula_expedition_pouch.get(id,0)>0:
			return false
	for bottle in GameManager.ready_potions:
		if "peluruh_teluh" in bottle.tags:
			return false
	return true

func target() -> Vector2:
	if GameManager.north_gate_unlocked:
		return Vector2.ZERO
	var investigating := GameManager.sendang_evidence in [E.SEARCH,E.LOCATED]
	if GameManager.active_character==GameManager.ActiveCharacter.BAHULA:
		if needs_west() and (not investigating or sim.player_bahula.global_position.x<1300):
			return WEST
		if investigating:
			return BANK if GameManager.sendang_evidence==E.LOCATED else SEARCH_CENTER
		if "belenggu_sukma" in GameManager.diagnosed_patients.get("patient_s2_5",{}).get("symptoms",[]):
			var stocked := false
			for id in ["biji_pala","kumis_kucing"]:
				stocked = stocked or GameManager.get_herb_count(id)>0 or GameManager.bahula_expedition_pouch.get(id,0)>0
			if not stocked and not GameManager.ready_potions.any(func(p): return "penjernih_sukma" in p.tags):
				return Vector2(1960,1440)
		if GameManager.get_bahula_pouch_total()>0:
			return sim.player_tabib.global_position
	elif investigating and GameManager.cured_patients>=GameManager.total_patients:
		return BANK if GameManager.sendang_evidence==E.LOCATED else SEARCH_CENTER
	return Vector2.ZERO
