extends Area2D
## NorthGate — Gerbang Jalan Utara antar-stage (Stage 1 -> Stage 2, Stage 2 -> Stage 3, dst.).
## Terkunci kabut ungu selama pasien belum sembuh semua, lalu terbuka bercahaya hijau setelah seluruh pasien sembuh.

@export var target_stage_label: String = "STAGE 2"
@export var target_stage_name: String = "Hutan Bambu & Sendang Girah"
@export var current_region_name: String = "Desa Girah"

@onready var portal_glow: Polygon2D = $PortalGlow
@onready var seal_mist: Polygon2D = $SealMist
@onready var title_label: Label = $TitleLabel
@onready var state_label: Label = $StateLabel
@onready var enter_trigger: Area2D = $EnterTrigger

signal passage_requested
signal locked_examined

var is_unlocked: bool = false
var _pulse_time: float = 0.0
var _triggered_complete: bool = false


func _ready() -> void:
	EventBus.all_patients_cured.connect(_on_all_patients_cured)
	EventBus.patient_cured.connect(_on_patient_cured)
	EventBus.seal_state_changed.connect(_on_seal_state_changed)
	if enter_trigger != null:
		enter_trigger.body_entered.connect(_on_enter_body_entered)
	_refresh_visual()


func _process(delta: float) -> void:
	_pulse_time += delta
	if is_unlocked and portal_glow != null:
		var pulse: float = 0.55 + 0.35 * sin(_pulse_time * 4.2)
		portal_glow.color = Color(0.22, 0.92, 0.48, pulse)
	elif not is_unlocked and seal_mist != null:
		var mist_pulse: float = 0.52 + 0.22 * sin(_pulse_time * 2.5)
		seal_mist.color = Color(0.52, 0.18, 0.66, mist_pulse)


func can_interact(_actor: Node) -> bool:
	return true


func get_interaction_prompt(_actor: Node) -> String:
	if is_unlocked:
		return "[E] Masuk Gerbang Utara → %s: %s" % [target_stage_label.capitalize(), target_stage_name]
	if GameManager.current_stage == 2 and GameManager.sendang_evidence != GameManager.Evidence.VERIFIED:
		return "[E] Gapura terkunci · Bukti teluh belum ditemukan"
	if GameManager.total_seals > 0:
		return "[E] Periksa Gerbang Utara (Pasien %d/%d • Segel %d/%d)" % [
			GameManager.cured_patients,
			GameManager.total_patients,
			GameManager.deactivated_seals,
			GameManager.total_seals
		]
	return "[E] Periksa Gerbang Utara (Terkunci Kabut — Sembuhkan %d/%d Pasien)" % [
		GameManager.cured_patients,
		GameManager.total_patients
	]


func interact(_actor: Node) -> void:
	if not is_unlocked:
		locked_examined.emit()
		EventBus.audio_cue_requested.emit(&"gerbang_terkunci")
		var msg: String = "Jalan menuju %s (%s) masih tertutup kabut tebal. Sembuhkan seluruh %d pasien di %s terlebih dahulu (%d/%d sembuh)." % [
			target_stage_label.capitalize(),
			target_stage_name,
			GameManager.total_patients,
			current_region_name,
			GameManager.cured_patients,
			GameManager.total_patients
		]
		if GameManager.total_seals > 0:
			msg = "Jalan menuju %s (%s) terkunci kutukan! Sembuhkan %d/%d warga DAN nonaktifkan %d/%d Batu Segel Lipyakara." % [
				target_stage_label.capitalize(),
				target_stage_name,
				GameManager.cured_patients,
				GameManager.total_patients,
				GameManager.deactivated_seals,
				GameManager.total_seals
			]
		if GameManager.current_stage == 2:
			msg = "Pulihkan kelima pengungsi di posko (%d/5)." % GameManager.cured_patients
			if GameManager.sendang_evidence != GameManager.Evidence.VERIFIED:
				if GameManager.sendang_evidence == GameManager.Evidence.UNKNOWN:
					GameManager.sendang_evidence = GameManager.Evidence.SEARCH
					GameManager._schedule_save()
				msg += " Periksa tepian barat Sendang Berkabut bersama Bahula [M]."
		EventBus.feedback_requested.emit(
			"FAIL",
			"GERBANG UTARA TERKUNCI KABUT TELUH",
			msg
		)
		return

	_complete_stage()


func _on_all_patients_cured() -> void:
	is_unlocked = true
	_refresh_visual()


func _on_patient_cured(_pid: String, _cured: int, _total: int) -> void:
	_refresh_visual()


func _on_seal_state_changed(_seal_id: int, _active: bool, _deact: int, _total: int) -> void:
	_refresh_visual()


func _on_enter_body_entered(body: Node2D) -> void:
	if is_unlocked and not _triggered_complete and (body.name == "PlayerTabib" or body.name == "PlayerBahula"):
		_complete_stage()


func _complete_stage() -> void:
	if _triggered_complete:
		return
	if passage_requested.has_connections():
		passage_requested.emit()
		return
	confirm_passage()


func confirm_passage() -> void:
	if _triggered_complete or not is_unlocked:
		return
	_triggered_complete = true
	GameManager.complete_stage_at_gate()


func _refresh_visual() -> void:
	if is_unlocked:
		if seal_mist != null:
			seal_mist.visible = false
		if portal_glow != null:
			portal_glow.visible = true
		if title_label != null:
			title_label.text = "GERBANG UTARA — MENUJU %s" % target_stage_label
			title_label.modulate = Color(0.75, 1.0, 0.8)
		if state_label != null:
			state_label.text = "★ TERBUKA! %s [E / Masuk] ★" % target_stage_name
			state_label.modulate = Color(0.5, 1.0, 0.65)
	else:
		if seal_mist != null:
			seal_mist.visible = true
		if portal_glow != null:
			portal_glow.visible = false
		if title_label != null:
			title_label.text = "GERBANG UTARA — MENUJU %s" % target_stage_label
			title_label.modulate = Color(0.95, 0.82, 1.0)
		if state_label != null:
			state_label.text = "[TERKUNCI KABUT • Sembuhkan %d/%d Pasien]" % [
				GameManager.cured_patients,
				GameManager.total_patients
			]
			state_label.modulate = Color(0.92, 0.62, 0.98)
