extends Node2D
## BatuSegel — Salah satu dari 3 Batu Segel Kitab Lipyakara di Stage 3 (Pedepokan Girah).
## Aktif = efek aura ungu menyala (mempercepat wabah), Nonaktif = efek emas & hijau bercahaya
## (memperlambat laju Wabah Meter). Bisa dinonaktifkan Mpu Bahula via [E] atau tebasan [Spasi].

@export var seal_id: int = 1
@export var seal_name: String = "Segel 1 — Pelataran Barat"
@export var max_hp: int = 30

@onready var aura_ring: Polygon2D = $AuraRing
@onready var rune_core: Polygon2D = $RuneCore
@onready var stone_body: Polygon2D = $StoneBody
@onready var seal_hit_body: StaticBody2D = $SealHitBody
@onready var burst_particles: CPUParticles2D = $BurstParticles
@onready var title_label: Label = $TitleLabel
@onready var state_label: Label = $StateLabel

var is_active: bool = true
var current_hp: int = 30
var _pulse: float = 0.0


func _ready() -> void:
	current_hp = max_hp
	is_active = GameManager.is_seal_active(seal_id) if GameManager.total_seals > 0 else true
	if title_label != null:
		title_label.text = seal_name
	EventBus.seal_state_changed.connect(_on_seal_state_changed)
	_refresh_visual()


func _process(delta: float) -> void:
	_pulse += delta
	if aura_ring != null:
		if is_active:
			var a: float = 0.52 + 0.34 * sin(_pulse * 4.2 + float(seal_id))
			aura_ring.color = Color(0.64, 0.22, 0.92, a)
			aura_ring.scale = Vector2.ONE * (0.95 + 0.08 * sin(_pulse * 4.2))
		else:
			var g: float = 0.48 + 0.22 * sin(_pulse * 2.8)
			aura_ring.color = Color(0.32, 0.92, 0.48, g)
			aura_ring.scale = Vector2.ONE


func can_interact(_actor: Node) -> bool:
	return true


func get_interaction_prompt(actor: Node) -> String:
	if not is_active:
		return "%s sudah NONAKTIF (Laju Wabah melambat)" % seal_name
	if actor != null and actor.name == "PlayerTabib":
		return "[Tab] Tugaskan Mpu Bahula untuk menonaktifkan %s" % seal_name
	return "[E] atau [Spasi] Nonaktifkan %s" % seal_name


func interact(actor: Node) -> void:
	if not is_active:
		EventBus.feedback_requested.emit(
			"GOOD",
			"%s NONAKTIF" % seal_name.to_upper(),
			"Energi emas-hijau menjaga batu segel ini tetap padam sehingga laju Wabah Meter terus melambat."
		)
		return
	if actor != null and actor.name == "PlayerTabib":
		EventBus.feedback_requested.emit(
			"INFO",
			"TUGAS MPU BAHULA",
			"Hanya Mpu Bahula yang sanggup menembus kutukan dan menonaktifkan %s. Tekan [Tab] untuk beralih ke Mpu Bahula." % seal_name
		)
		return
	_deactivate_now()


func take_seal_damage(amount: int, _kb_dir: Vector2) -> void:
	if not is_active:
		return
	current_hp = maxi(0, current_hp - amount)
	_spawn_floating_text("-%d" % amount, Color(0.95, 0.72, 1.0))
	if rune_core != null:
		rune_core.color = Color(1.0, 1.0, 1.0)
	if current_hp <= 0:
		_deactivate_now()
	else:
		_refresh_visual()


func _deactivate_now() -> void:
	if not is_active:
		return
	is_active = false
	if seal_hit_body != null:
		seal_hit_body.set_deferred("collision_layer", 0)
	_refresh_visual()
	if burst_particles != null:
		burst_particles.restart()
		burst_particles.emitting = true
	_spawn_floating_text("SEGEL NONAKTIF!", Color(0.96, 0.88, 0.25))

	var ok: bool = GameManager.deactivate_seal(seal_id, seal_name)
	if ok:
		var pct: int = int(round(GameManager.get_seal_plague_factor() * 100.0))
		EventBus.feedback_requested.emit(
			"PERFECT",
			"%s DINONAKTIFKAN! (+150 Skor)" % seal_name.to_upper(),
			"Batu segel berubah emas-hijau! Laju Wabah Meter melambat menjadi %d%% dari kecepatan dasar (%d/%d segel selesai)." % [
				pct,
				GameManager.deactivated_seals,
				GameManager.total_seals
			]
		)


func _on_seal_state_changed(changed_id: int, active_val: bool, _deact: int, _total: int) -> void:
	if changed_id == 0 or changed_id == seal_id:
		is_active = active_val if changed_id == seal_id else GameManager.is_seal_active(seal_id)
		if not is_active and seal_hit_body != null:
			seal_hit_body.set_deferred("collision_layer", 0)
		_refresh_visual()


func _refresh_visual() -> void:
	if is_active:
		if stone_body != null:
			stone_body.color = Color(0.32, 0.24, 0.42)
		if rune_core != null:
			rune_core.color = Color(0.84, 0.42, 1.0)
		if state_label != null:
			state_label.text = "[AKTIF • Tekan E / Tebas]"
			state_label.modulate = Color(0.95, 0.72, 1.0)
	else:
		if stone_body != null:
			stone_body.color = Color(0.36, 0.46, 0.34)
		if rune_core != null:
			rune_core.color = Color(0.96, 0.85, 0.22)
		if state_label != null:
			state_label.text = "[✓ NONAKTIF — Emas/Hijau]"
			state_label.modulate = Color(0.65, 1.0, 0.72)


func _spawn_floating_text(text: String, color: Color) -> void:
	var lbl: Label = Label.new()
	lbl.text = text
	lbl.modulate = color
	lbl.position = Vector2(-58, -74)
	lbl.z_index = 25
	add_child(lbl)
	var tw: Tween = create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 30.0, 0.75)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.75)
	tw.chain().tween_callback(lbl.queue_free)
