extends Node2D

const PATIENT_ART := {
	"warga_s3_1": [
		preload("res://assets/stage03/girah_inti/entitas/warga_s3_1_sakit.svg"),
		preload("res://assets/stage03/girah_inti/entitas/warga_s3_1_pulih.svg"),
	],
	"warga_s3_2": [
		preload("res://assets/stage03/girah_inti/entitas/warga_s3_2_sakit.svg"),
		preload("res://assets/stage03/girah_inti/entitas/warga_s3_2_pulih.svg"),
	],
	"warga_s3_3": [
		preload("res://assets/stage03/girah_inti/entitas/warga_s3_3_sakit.svg"),
		preload("res://assets/stage03/girah_inti/entitas/warga_s3_3_pulih.svg"),
	],
	"warga_s3_4": [
		preload("res://assets/stage03/girah_inti/entitas/warga_s3_4_sakit.svg"),
		preload("res://assets/stage03/girah_inti/entitas/warga_s3_4_pulih.svg"),
	],
	"warga_s3_5": [
		preload("res://assets/stage03/girah_inti/entitas/warga_s3_5_sakit.svg"),
		preload("res://assets/stage03/girah_inti/entitas/warga_s3_5_pulih.svg"),
	],
	"warga_s3_6": [
		preload("res://assets/stage03/girah_inti/entitas/warga_s3_6_sakit.svg"),
		preload("res://assets/stage03/girah_inti/entitas/warga_s3_6_pulih.svg"),
	],
}

const RATNA_ART := preload("res://assets/stage03/girah_inti/entitas/ratna_manggali.svg")
const SEGEL_AKTIF := preload("res://assets/stage03/girah_inti/entitas/batu_segel_aktif.svg")
const SEGEL_PADAM := preload("res://assets/stage03/girah_inti/entitas/batu_segel_padam.svg")

const MURID_ART := [
	preload("res://assets/stage02/sendang/entitas/murid_patroli.svg"),
	preload("res://assets/stage02/sendang/entitas/murid_rapal.svg"),
]
# Order matches EnemyRohLipyakara.State: PATROL_CHASE, TELEGRAPH, CHARGING, COOLDOWN
const ROH_ART := [
	preload("res://assets/stage03/girah_inti/entitas/roh_patroli.svg"),
	preload("res://assets/stage03/girah_inti/entitas/roh_siaga.svg"),
	preload("res://assets/stage03/girah_inti/entitas/roh_terjang.svg"),
	preload("res://assets/stage03/girah_inti/entitas/roh_patroli.svg"),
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
var _seals: Array[Node] = []
var _murids: Array[Node] = []
var _rohs: Array[Node] = []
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

	if stage.has_node("RatnaManggali"):
		_install_ratna(stage.get_node("RatnaManggali"))

	if stage.has_node("Seals"):
		for seal in stage.get_node("Seals").get_children():
			_install_seal(seal)
			_seals.append(seal)

	for enemy in stage.get_node("Enemies").get_children():
		if enemy.has_node("CastOrb"):
			_install_murid(enemy)
			_murids.append(enemy)
		elif enemy.has_node("ChargeLineIndicator"):
			_install_roh(enemy)
			_rohs.append(enemy)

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
	_sync_seals()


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


func _install_ratna(ratna: Node) -> void:
	for part in ["Shadow", "BodyVisual", "Selendang", "HeadVisual", "HairVisual", "Hairpin"]:
		if ratna.has_node(part):
			ratna.get_node(part).hide()
	var sp := _sprite(ratna, "IlustrasiRatna", RATNA_ART, Vector2(0, -28))
	sp.scale = Vector2(0.84, 0.84)
	if ratna.has_node("NameLabel"):
		ratna.get_node("NameLabel").position.y = -82
	if ratna.has_node("HintLabel"):
		ratna.get_node("HintLabel").position.y = 14


func _install_seal(seal: Node) -> void:
	for part in ["StoneBase", "StoneBody", "RuneCore"]:
		if seal.has_node(part):
			seal.get_node(part).hide()
	var sp := _sprite(seal, "IlustrasiSegel", SEGEL_AKTIF, Vector2(0, -24))
	sp.scale = Vector2(0.92, 0.92)
	if seal.has_node("TitleLabel"):
		seal.get_node("TitleLabel").position.y = -92
	if seal.has_node("StateLabel"):
		seal.get_node("StateLabel").position.y = 26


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


func _install_roh(enemy: Node) -> void:
	for part in ["Shadow", "BodyVisual", "SpectralRune", "MaskVisual", "CrownVisual", "EyeLeft", "EyeRight"]:
		if enemy.has_node(part):
			enemy.get_node(part).hide()
	var sprite := _sprite(enemy, "IlustrasiRoh", ROH_ART[0], Vector2(0, -24))
	sprite.scale = Vector2(0.86, 0.86)
	var impact := _sprite(enemy, "PercikTerkena", IMPACT, Vector2(0, -14))
	impact.scale = Vector2(0.82, 0.82)
	impact.hide()
	if enemy.has_node("HpBarBg"):
		enemy.get_node("HpBarBg").position.y = -68
	if enemy.has_node("NameLabel"):
		enemy.get_node("NameLabel").position.y = -88
	if enemy.has_node("StateHintLabel"):
		enemy.get_node("StateHintLabel").position.y = -108


func _process(_delta: float) -> void:
	_sync_patients()
	_sync_seals()
	for enemy in _murids:
		if not is_instance_valid(enemy):
			continue
		var sprite: Sprite2D = enemy.get_node("IlustrasiMurid")
		var st_idx: int = clampi(int(enemy._state), 0, MURID_ART.size() - 1)
		sprite.texture = MURID_ART[st_idx]
		if absf(enemy.velocity.x) > 6.0:
			sprite.flip_h = enemy.velocity.x < 0.0
		_sync_enemy_hit(enemy, sprite)

	for enemy in _rohs:
		if not is_instance_valid(enemy):
			continue
		var sprite: Sprite2D = enemy.get_node("IlustrasiRoh")
		var st_idx: int = clampi(int(enemy._state), 0, ROH_ART.size() - 1)
		sprite.texture = ROH_ART[st_idx]
		if absf(enemy.velocity.x) > 6.0:
			sprite.flip_h = enemy.velocity.x < 0.0
		_sync_enemy_hit(enemy, sprite)

	var actor := _bahula if GameManager.active_character == GameManager.ActiveCharacter.BAHULA else _wira
	var target: Node = actor._current_target
	_focus.visible = target != null and is_instance_valid(target)
	if _focus.visible:
		_focus.global_position = target.global_position
		_focus.scale = Vector2.ONE * (0.60 + 0.04 * sin(Time.get_ticks_msec() * 0.008))

	_dash.visible = _bahula._dash_timer > 0.0
	if _dash.visible:
		_dash.rotation = _bahula._dash_dir.angle()
		_dash.modulate.a = clampf(_bahula._dash_timer / _bahula.dash_duration, 0.25, 1.0)

	var player_hit: bool = _bahula._invuln_timer > 0.42
	_player_impact.visible = player_hit
	if player_hit:
		_player_impact.scale = Vector2.ONE * (0.85 + 0.25 * sin(Time.get_ticks_msec() * 0.03))


func _sync_enemy_hit(enemy: Node, sprite: Sprite2D) -> void:
	var body: Polygon2D = enemy.get_node("BodyVisual")
	var flashed: bool = body.color.is_equal_approx(Color.WHITE)
	sprite.modulate = Color(1.75, 1.35, 1.1) if flashed else Color.WHITE
	var impact: Sprite2D = enemy.get_node("PercikTerkena")
	impact.visible = flashed


func _sync_patients() -> void:
	for patient in _patients:
		if not is_instance_valid(patient):
			continue
		var art: Array = PATIENT_ART[patient.patient_id]
		var sp: Sprite2D = patient.get_node("IlustrasiWarga")
		sp.texture = art[1] if patient.is_cured else art[0]


func _sync_seals() -> void:
	for seal in _seals:
		if not is_instance_valid(seal):
			continue
		var sp: Sprite2D = seal.get_node("IlustrasiSegel")
		sp.texture = SEGEL_AKTIF if seal.is_active else SEGEL_PADAM


func _sprite(parent: Node, node_name: String, texture: Texture2D, offset_pos: Vector2) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.name = node_name
	sprite.texture = texture
	sprite.position = offset_pos
	parent.add_child(sprite)
	return sprite
