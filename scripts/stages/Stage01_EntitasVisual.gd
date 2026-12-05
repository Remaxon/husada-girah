extends Node2D

const KARTONO := [preload("res://assets/stage01/girah/entitas/kartono_sakit.svg"), preload("res://assets/stage01/girah/entitas/kartono_pulih.svg")]
const SARI := [preload("res://assets/stage01/girah/entitas/sari_sakit.svg"), preload("res://assets/stage01/girah/entitas/sari_pulih.svg")]
const WARNI := [preload("res://assets/stage01/girah/entitas/warni_sakit.svg"), preload("res://assets/stage01/girah/entitas/warni_pulih.svg")]
const JAKA := [preload("res://assets/stage01/girah/entitas/jaka_sakit.svg"), preload("res://assets/stage01/girah/entitas/jaka_pulih.svg")]
const PATIENT_ART := {"patient_1": KARTONO, "patient_2": SARI, "patient_3": WARNI, "patient_4": JAKA}
# Order follows EnemyBoar.State.
const BOAR_ART := [
	preload("res://assets/stage01/girah/entitas/babi_patroli.svg"),
	preload("res://assets/stage01/girah/entitas/babi_lari.svg"),
	preload("res://assets/stage01/girah/entitas/babi_siaga.svg"),
	preload("res://assets/stage01/girah/entitas/babi_seruduk.svg"),
	preload("res://assets/stage01/girah/entitas/babi_pulih.svg"),
]
const SNAKE_ART := [
	preload("res://assets/stage01/girah/entitas/ular_patroli.svg"),
	preload("res://assets/stage01/girah/entitas/ular_mengejar.svg"),
	preload("res://assets/stage01/girah/entitas/ular_menerjang.svg"),
]
const FOCUS := preload("res://assets/stage01/girah/entitas/interaksi.svg")
const ACTIVE_FOOT := preload("res://assets/stage01/girah/entitas/pijak_aktif.svg")
const TOXIC_BADGE := preload("res://assets/stage01/girah/ui/toksik.svg")
const SLASH := preload("res://assets/stage01/girah/entitas/tebasan.svg")
const DASH := preload("res://assets/stage01/girah/entitas/dash.svg")
const IMPACT := preload("res://assets/stage01/girah/entitas/kena.svg")
const LEAF := preload("res://assets/stage01/girah/entitas/partikel_daun.svg")
const WARNING := preload("res://assets/stage01/girah/entitas/awas.svg")

var _wira: CharacterBody2D
var _bahula: CharacterBody2D
var _patients: Array[Node]
var _boars: Array[Node]
var _snakes: Array[Node]
var _focus: Sprite2D
var _dash: Sprite2D
var _player_impact: Sprite2D


func install(stage: Node) -> void:
	_wira = stage.get_node("Entities/PlayerTabib")
	_bahula = stage.get_node("Entities/PlayerBahula")
	for actor in [_wira, _bahula]:
		var ring: Polygon2D = actor.get_node("ActiveRing")
		ring.self_modulate.a = 0.0
		_sprite(ring, "PijakAktif", ACTIVE_FOOT, Vector2.ZERO)
		# Potret dan status tokoh sudah terbaca di HUD saat kedua pemain berdekatan.
		actor.get_node("NameLabel").hide()
		actor.get_node("StatusLabel").hide()
	for herb in stage.get_node("Herbs").get_children():
		if herb._is_toxic_herb:
			var aura: Polygon2D = herb.get_node("ToxicAura")
			aura.self_modulate.a = 0.0
			var badge := _sprite(aura, "TandaToksik", TOXIC_BADGE, Vector2(25, -11))
			badge.scale = Vector2(0.48, 0.48)
	for patient in stage.get_node("Patients").get_children():
		if PATIENT_ART.has(patient.patient_id):
			_install_patient(patient)
			_patients.append(patient)
	for enemy in stage.get_node("Enemies").get_children():
		if enemy.has_node("ChargeAlert"):
			_install_enemy(enemy, true)
			_boars.append(enemy)
		elif enemy.has_node("VisualRoot/CoilBody"):
			_install_enemy(enemy, false)
			_snakes.append(enemy)

	_focus = _sprite(self, "SorotInteraksi", FOCUS, Vector2.ZERO)
	_focus.scale = Vector2(0.62, 0.62)
	_focus.z_index = 3
	_focus.hide()

	_dash = _sprite(_bahula, "JejakDash", DASH, Vector2.ZERO)
	_dash.offset = Vector2(-69, 2)
	_dash.z_index = -1
	_dash.hide()
	_player_impact = _sprite(_bahula, "PercikTerkena", IMPACT, Vector2(0, -19))
	_player_impact.hide()

	var slash := _bahula.get_node("AttackPivot/SlashVisual") as Polygon2D
	slash.self_modulate.a = 0.0
	_sprite(slash, "SabitTebasan", SLASH, Vector2(34, 0))
	_sync_patients()


func _install_patient(patient: Node) -> void:
	patient.get_node("BodyVisual").hide()
	patient.get_node("HeadVisual").hide()
	patient.get_node("Shadow").position.y = 1
	patient.get_node("NameLabel").position.y -= 22
	patient.get_node("SymptomLabel").position.y -= 22
	var sprite := _sprite(patient, "IlustrasiWarga", PATIENT_ART[patient.patient_id][0], Vector2(0, -24))
	sprite.scale = Vector2(0.78, 0.78)

	var burst := patient.get_node("BurstParticles") as CPUParticles2D
	burst.texture = LEAF
	burst.scale_amount_min /= LEAF.get_width()
	burst.scale_amount_max /= LEAF.get_width()


func _install_enemy(enemy: Node, is_boar: bool) -> void:
	var visual_root: Node2D = enemy.get_node("VisualRoot")
	for primitive in visual_root.get_children():
		primitive.hide()
	var initial_art: Texture2D = BOAR_ART[0] if is_boar else SNAKE_ART[0]
	var sprite := _sprite(visual_root, "IlustrasiHewan", initial_art, Vector2(0, -5 if is_boar else 0))
	if not is_boar:
		sprite.scale = Vector2(0.68, 0.68)
	var impact := _sprite(enemy, "PercikTerkena", IMPACT, Vector2(0, -4))
	impact.scale = Vector2(0.72, 0.72)
	impact.hide()
	if is_boar:
		enemy.get_node("ChargeAlert").z_index = 2
		var warning := _sprite(enemy, "ArahSeruduk", WARNING, Vector2.ZERO)
		warning.offset.x = 76
		warning.z_index = -1
		warning.hide()


func _process(_delta: float) -> void:
	_sync_patients()
	for enemy in _boars:
		if not is_instance_valid(enemy):
			continue
		var sprite: Sprite2D = enemy.get_node("VisualRoot/IlustrasiHewan")
		sprite.texture = BOAR_ART[enemy._state]
		var warning: Sprite2D = enemy.get_node("ArahSeruduk")
		warning.visible = enemy._state == enemy.State.TELEGRAPH
		warning.rotation = enemy._charge_dir.angle()
		_sync_enemy_hit(enemy, sprite)
	for enemy in _snakes:
		if not is_instance_valid(enemy):
			continue
		var sprite: Sprite2D = enemy.get_node("VisualRoot/IlustrasiHewan")
		var speed: float = (enemy.velocity - enemy._knockback_vel).length()
		var pose := 0
		if speed > enemy.patrol_speed + 1.0:
			pose = 1
		if speed > enemy.chase_speed + 1.0:
			pose = 2
		sprite.texture = SNAKE_ART[pose]
		_sync_enemy_hit(enemy, sprite)
	_sync_player_effects()


func _sync_patients() -> void:
	for patient in _patients:
		patient.get_node("IlustrasiWarga").texture = PATIENT_ART[patient.patient_id][int(patient.is_cured)]


func _sync_enemy_hit(enemy: Node, sprite: Sprite2D) -> void:
	# A hit drives the existing body color to white and tweens it back.
	var light: float = clampf((enemy.body_visual.color.b - enemy._base_color.b) / (1.0 - enemy._base_color.b), 0.0, 1.0)
	sprite.modulate = Color.WHITE.lerp(Color(1.48, 1.35, 1.11), light)
	var impact: Sprite2D = enemy.get_node("PercikTerkena")
	impact.visible = light > 0.08
	impact.modulate.a = light


func _sync_player_effects() -> void:
	# Lift the illustrated arc to Bahula's hand in screen space for every facing.
	if _bahula.slash_visual.visible:
		_bahula.slash_visual.position = Vector2(0, -23).rotated(-_bahula.attack_pivot.rotation)
	var actor: CharacterBody2D = _wira if GameManager.active_character == GameManager.ActiveCharacter.TABIB else _bahula
	var target = actor._current_target
	_focus.visible = is_instance_valid(target) and not GameManager.is_gameplay_blocked() and not GameManager.is_switching_camera
	if _focus.visible:
		_focus.global_position = target.global_position + Vector2(0, 3)

	_dash.visible = _bahula._dash_timer > 0.0
	_dash.rotation = _bahula._dash_dir.angle()
	_dash.modulate.a = clampf(_bahula._dash_timer / _bahula.dash_duration, 0.0, 1.0)
	# Damage raises red more than green. The existing 0.22 s tween drives the fade.
	var tint: Color = _bahula.body_visual.color
	var base: Color = _bahula._base_body_color
	var hit := clampf(((tint.r - tint.g) - (base.r - base.g)) / maxf(0.001, 0.7 - (base.r - base.g)), 0.0, 1.0)
	_player_impact.visible = hit > 0.04 and not _dash.visible
	_player_impact.modulate.a = hit


func _sprite(parent: Node, sprite_name: String, art: Texture2D, location: Vector2) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.name = sprite_name
	sprite.texture = art
	sprite.position = location
	parent.add_child(sprite)
	return sprite
