extends Node2D

const TARUNA := [preload("res://assets/stage02/sendang/entitas/taruna_sakit.svg"), preload("res://assets/stage02/sendang/entitas/taruna_pulih.svg")]
const SEKAR := [preload("res://assets/stage02/sendang/entitas/sekar_sakit.svg"), preload("res://assets/stage02/sendang/entitas/sekar_pulih.svg")]
const DARMA := [preload("res://assets/stage02/sendang/entitas/darma_sakit.svg"), preload("res://assets/stage02/sendang/entitas/darma_pulih.svg")]
const RANTI := [preload("res://assets/stage02/sendang/entitas/ranti_sakit.svg"), preload("res://assets/stage02/sendang/entitas/ranti_pulih.svg")]
const JAYA := [preload("res://assets/stage02/sendang/entitas/jaya_sakit.svg"), preload("res://assets/stage02/sendang/entitas/jaya_pulih.svg")]
const PATIENT_ART := {
	"patient_s2_1": TARUNA,
	"patient_s2_2": SEKAR,
	"patient_s2_3": DARMA,
	"patient_s2_4": RANTI,
	"patient_s2_5": JAYA,
}

# Order matches EnemyPenjagaRimbun.State: PATROL_CHASE, WINDUP, COOLDOWN
const RIMBUN_ART := [
	preload("res://assets/stage02/sendang/entitas/rimbun_patroli.svg"),
	preload("res://assets/stage02/sendang/entitas/rimbun_angkat.svg"),
	preload("res://assets/stage02/sendang/entitas/rimbun_ayun.svg"),
]
# Order matches EnemyMuridTeluh.State: PATROL_ENGAGE, CASTING
const MURID_ART := [
	preload("res://assets/stage02/sendang/entitas/murid_patroli.svg"),
	preload("res://assets/stage02/sendang/entitas/murid_rapal.svg"),
]

const FOCUS := preload("res://assets/stage01/girah/entitas/interaksi.svg")
const ACTIVE_FOOT := preload("res://assets/stage01/girah/entitas/pijak_aktif.svg")
const TOXIC_BADGE := preload("res://assets/stage01/girah/ui/toksik.svg")
const SLASH := preload("res://assets/stage01/girah/entitas/tebasan.svg")
const DASH := preload("res://assets/stage01/girah/entitas/dash.svg")
const IMPACT := preload("res://assets/stage01/girah/entitas/kena.svg")
const LEAF := preload("res://assets/stage01/girah/entitas/partikel_daun.svg")
const PROYEKTIL := preload("res://assets/stage02/sendang/entitas/proyektil_kabut.svg")

var _wira: CharacterBody2D
var _bahula: CharacterBody2D
var _patients: Array[Node] = []
var _rimbuns: Array[Node] = []
var _murids: Array[Node] = []
var _focus: Sprite2D
var _dash: Sprite2D
var _player_impact: Sprite2D


func install(stage: Node) -> void:
	_wira = stage.player_tabib
	_bahula = stage.player_bahula

	for actor in [_wira, _bahula]:
		var ring: Polygon2D = actor.get_node("ActiveRing")
		ring.self_modulate.a = 0.0
		_sprite(ring, "PijakAktif", ACTIVE_FOOT, Vector2.ZERO)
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
		if enemy.has_node("SwingArea"):
			_install_rimbun(enemy)
			_rimbuns.append(enemy)
		elif enemy.has_node("CastOrb"):
			_install_murid(enemy)
			_murids.append(enemy)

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


func _install_rimbun(enemy: Node) -> void:
	for part in ["Shadow", "BranchLeft", "BranchRight", "BodyVisual", "TeluhVein", "EyeLeft", "EyeRight"]:
		if enemy.has_node(part):
			enemy.get_node(part).hide()
	var sprite := _sprite(enemy, "IlustrasiRimbun", RIMBUN_ART[0], Vector2(0, -16))
	sprite.scale = Vector2(0.84, 0.84)
	var impact := _sprite(enemy, "PercikTerkena", IMPACT, Vector2(0, -10))
	impact.scale = Vector2(0.80, 0.80)
	impact.hide()
	if enemy.has_node("HpBarBg"):
		enemy.get_node("HpBarBg").position.y = -58
	if enemy.has_node("NameLabel"):
		enemy.get_node("NameLabel").position.y = -78
	if enemy.has_node("StateHintLabel"):
		enemy.get_node("StateHintLabel").position.y = -98


func _install_murid(enemy: Node) -> void:
	for part in ["Shadow", "BodyVisual", "SashVisual", "HoodVisual", "EyeLeft", "EyeRight"]:
		if enemy.has_node(part):
			enemy.get_node(part).hide()
	if enemy.has_node("CastOrb"):
		var orb: Polygon2D = enemy.get_node("CastOrb")
		orb.self_modulate.a = 0.0
		var orb_sp := _sprite(orb, "BolaRapal", PROYEKTIL, Vector2.ZERO)
		orb_sp.scale = Vector2(0.55, 0.55)
	var sprite := _sprite(enemy, "IlustrasiMurid", MURID_ART[0], Vector2(0, -18))
	sprite.scale = Vector2(0.80, 0.80)
	var impact := _sprite(enemy, "PercikTerkena", IMPACT, Vector2(0, -10))
	impact.scale = Vector2(0.72, 0.72)
	impact.hide()
	if enemy.has_node("HpBarBg"):
		enemy.get_node("HpBarBg").position.y = -56
	if enemy.has_node("NameLabel"):
		enemy.get_node("NameLabel").position.y = -76
	if enemy.has_node("StateHintLabel"):
		enemy.get_node("StateHintLabel").position.y = -96


func _process(_delta: float) -> void:
	_sync_patients()
	for enemy in _rimbuns:
		if not is_instance_valid(enemy):
			continue
		var sprite: Sprite2D = enemy.get_node("IlustrasiRimbun")
		var st_idx: int = clampi(int(enemy._state), 0, RIMBUN_ART.size() - 1)
		sprite.texture = RIMBUN_ART[st_idx]
		if absf(enemy.velocity.x) > 6.0:
			sprite.flip_h = enemy.velocity.x < 0.0
		_sync_enemy_hit(enemy, sprite)

	for enemy in _murids:
		if not is_instance_valid(enemy):
			continue
		var sprite: Sprite2D = enemy.get_node("IlustrasiMurid")
		var st_idx: int = clampi(int(enemy._state), 0, MURID_ART.size() - 1)
		sprite.texture = MURID_ART[st_idx]
		if absf(enemy.velocity.x) > 6.0:
			sprite.flip_h = enemy.velocity.x < 0.0
		elif "_aim_dir" in enemy and absf(enemy._aim_dir.x) > 0.15:
			sprite.flip_h = enemy._aim_dir.x < 0.0
		_sync_enemy_hit(enemy, sprite)

	_sync_player_effects()


func _sync_patients() -> void:
	for patient in _patients:
		if is_instance_valid(patient):
			patient.get_node("IlustrasiWarga").texture = PATIENT_ART[patient.patient_id][int(patient.is_cured)]


func _sync_enemy_hit(enemy: Node, sprite: Sprite2D) -> void:
	var light: float = clampf((enemy.body_visual.color.b - enemy._base_color.b) / maxf(0.05, 1.0 - enemy._base_color.b), 0.0, 1.0)
	sprite.modulate = Color.WHITE.lerp(Color(1.48, 1.35, 1.15), light)
	var impact: Sprite2D = enemy.get_node("PercikTerkena")
	impact.visible = light > 0.08
	impact.modulate.a = light


func _sync_player_effects() -> void:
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
