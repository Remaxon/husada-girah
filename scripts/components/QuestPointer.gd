extends Node2D
## QuestPointer — Panah penunjuk arah dinamis di sekitar karakter aktif.
## Mengarah ke warga sakit terdekat (warna kuning emas) atau ke Gerbang Utara menuju Stage 2 (hijau zamrud)
## setelah seluruh warga Desa Girah sembuh.

@export var orbit_radius: float = 68.0
@export var hide_distance: float = 125.0
@export var use_lontar_style := false

const LONTAR_STYLE = preload("res://scripts/ui/LontarStyle.gd")
var _illustrated_arrow: Sprite2D

@onready var arrow_pivot: Node2D = $ArrowPivot
@onready var arrow_poly: Polygon2D = $ArrowPivot/ArrowPoly
@onready var target_label: Label = $TargetLabel

var tabib_node: Node2D = null
var bahula_node: Node2D = null
var patients_container: Node2D = null
var seals_container: Node2D = null
var north_gate_node: Node2D = null
var sanctuary_node: Node2D = null
var boss_target_node: Node2D = null
var _pulse: float = 0.0


func _ready() -> void:
	if use_lontar_style:
		$ArrowPivot/ArrowOutline.hide()
		arrow_poly.hide()
		_illustrated_arrow = Sprite2D.new()
		_illustrated_arrow.name = "PenunjukLontar"
		_illustrated_arrow.texture = LONTAR_STYLE.glyph("penunjuk")
		arrow_pivot.add_child(_illustrated_arrow)


func setup(tabib: Node2D, bahula: Node2D, patients: Node2D, gate: Node2D, seals: Node2D = null, sanctuary: Node2D = null, boss_node: Node2D = null) -> void:
	tabib_node = tabib
	bahula_node = bahula
	patients_container = patients
	north_gate_node = gate
	seals_container = seals
	sanctuary_node = sanctuary
	boss_target_node = boss_node


func _process(delta: float) -> void:
	_pulse += delta
	if GameManager.stage_ended:
		visible = false
		return

	var active_actor: Node2D = tabib_node if GameManager.active_character == GameManager.ActiveCharacter.TABIB else bahula_node
	if active_actor == null or not is_instance_valid(active_actor):
		visible = false
		return

	var target_pos: Vector2 = Vector2.ZERO
	var target_text: String = ""
	var is_gate_target: bool = false
	var is_seal_target: bool = false
	var has_target: bool = false

	if GameManager.is_boss_stage and boss_target_node != null and is_instance_valid(boss_target_node):
		if GameManager.boss_is_vulnerable:
			if GameManager.active_character == GameManager.ActiveCharacter.TABIB:
				if not GameManager.ready_potions.is_empty():
					target_pos = boss_target_node.global_position
					target_text = "★ Lempar Penawar Suci [E]!"
					is_gate_target = true
					has_target = true
				elif sanctuary_node != null and is_instance_valid(sanctuary_node):
					target_pos = sanctuary_node.global_position
					target_text = "[R] Racik Penawar Suci!"
					is_gate_target = true
					has_target = true
			else:
				target_pos = boss_target_node.global_position
				target_text = "[Tab] Wira → Lempar Penawar!"
				is_gate_target = true
				has_target = true
		elif GameManager.active_character == GameManager.ActiveCharacter.BAHULA:
			target_pos = boss_target_node.global_position
			target_text = "Tebas Calon Arang (Amarah %d/%d)" % [GameManager.boss_resolve_hp, GameManager.boss_resolve_max]
			is_seal_target = true
			has_target = true
		elif sanctuary_node != null and is_instance_valid(sanctuary_node):
			target_pos = sanctuary_node.global_position
			target_text = "[Tab] Bahula Duel / [R] Siapkan Penawar"
			has_target = true
	elif GameManager.north_gate_unlocked and north_gate_node != null and is_instance_valid(north_gate_node):
		target_pos = north_gate_node.global_position
		var gate_lbl: String = "★ Gerbang Stage %d" % (GameManager.current_stage + 1)
		if "target_stage_label" in north_gate_node:
			gate_lbl = "★ Gerbang %s" % String(north_gate_node.target_stage_label).capitalize()
		target_text = gate_lbl
		is_gate_target = true
		has_target = true
	elif GameManager.active_character == GameManager.ActiveCharacter.BAHULA and seals_container != null:
		var best_seal: Node2D = _find_nearest_active_seal(active_actor.global_position)
		if best_seal != null:
			target_pos = best_seal.global_position
			var sname: String = String(best_seal.seal_name) if "seal_name" in best_seal else "Batu Segel"
			target_text = sname
			is_seal_target = true
			has_target = true

	if not has_target and patients_container != null:
		var best_patient: Node2D = _find_priority_patient(active_actor.global_position)
		if best_patient != null:
			target_pos = best_patient.global_position
			var pname: String = String(best_patient.patient_name) if "patient_name" in best_patient else "Warga Sakit"
			target_text = pname
			has_target = true
		elif seals_container != null:
			var rem_seal: Node2D = _find_nearest_active_seal(active_actor.global_position)
			if rem_seal != null:
				target_pos = rem_seal.global_position
				target_text = "[Tab] Mpu Bahula → %s" % (String(rem_seal.seal_name) if "seal_name" in rem_seal else "Batu Segel")
				is_seal_target = true
				has_target = true

	if not has_target:
		visible = false
		return

	var diff: Vector2 = target_pos - active_actor.global_position
	var dist: float = diff.length()
	if dist <= hide_distance:
		visible = false
		return

	visible = true
	var dir: Vector2 = diff / dist
	var bob: float = sin(_pulse * 5.5) * 4.0
	global_position = active_actor.global_position + dir * (orbit_radius + bob)

	if arrow_pivot != null:
		arrow_pivot.rotation = dir.angle()
	if arrow_poly != null:
		if is_gate_target:
			arrow_poly.color = Color(0.28, 0.96, 0.54, 0.95)
		elif is_seal_target:
			arrow_poly.color = Color(0.84, 0.44, 1.0, 0.96)
		else:
			arrow_poly.color = Color(0.98, 0.82, 0.22, 0.95)
	if _illustrated_arrow != null:
		_illustrated_arrow.modulate = Color("#a0d7ae") if is_gate_target else Color.WHITE
	if target_label != null:
		var meters: int = maxi(1, int(round(dist / 32.0)))
		target_label.text = "%s (%dm)" % [target_text, meters]
		if is_gate_target:
			target_label.modulate = Color(0.68, 1.0, 0.78)
		elif is_seal_target:
			target_label.modulate = Color(0.94, 0.78, 1.0)
		else:
			target_label.modulate = Color(1.0, 0.95, 0.65)


func _find_nearest_active_seal(origin: Vector2) -> Node2D:
	if seals_container == null:
		return null
	var nearest: Node2D = null
	var nearest_dist: float = INF
	for child in seals_container.get_children():
		if not (child is Node2D):
			continue
		if "is_destroyed" in child and bool(child.is_destroyed):
			continue
		if "is_active" in child and not bool(child.is_active):
			continue
		var d: float = origin.distance_squared_to(child.global_position)
		if d < nearest_dist:
			nearest_dist = d
			nearest = child
	return nearest


func _find_priority_patient(origin: Vector2) -> Node2D:
	var nearest_any: Node2D = null
	var nearest_any_dist: float = INF
	var nearest_diag: Node2D = null
	var nearest_diag_dist: float = INF
	var carrying_potion: bool = (
		GameManager.active_character == GameManager.ActiveCharacter.TABIB
		and not GameManager.ready_potions.is_empty()
	)

	for child in patients_container.get_children():
		if not (child is Node2D):
			continue
		if "is_cured" in child and bool(child.is_cured):
			continue
		var d: float = origin.distance_squared_to(child.global_position)
		if d < nearest_any_dist:
			nearest_any_dist = d
			nearest_any = child
		if carrying_potion and "is_diagnosed" in child and bool(child.is_diagnosed):
			if d < nearest_diag_dist:
				nearest_diag_dist = d
				nearest_diag = child

	if carrying_potion and nearest_diag != null:
		return nearest_diag
	return nearest_any
