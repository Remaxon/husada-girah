extends Node

const CUES := {
	&"klik": preload("res://assets/audio/stage01/klik.wav"),
	&"lontar": preload("res://assets/audio/stage01/lontar.wav"),
	&"alih_tokoh": preload("res://assets/audio/stage01/alih_tokoh.wav"),
	&"diagnosis": preload("res://assets/audio/stage01/diagnosis.wav"),
	&"panen": preload("res://assets/audio/stage01/panen.wav"),
	&"panen_baru": preload("res://assets/audio/stage01/panen_baru.wav"),
	&"lumpang": preload("res://assets/audio/stage01/lumpang.wav"),
	&"racik_berhasil": preload("res://assets/audio/stage01/racik_berhasil.wav"),
	&"racik_gagal": preload("res://assets/audio/stage01/racik_gagal.wav"),
	&"racik_toksik": preload("res://assets/audio/stage01/racik_toksik.wav"),
	&"sembuh": preload("res://assets/audio/stage01/sembuh.wav"),
	&"pulih_sebagian": preload("res://assets/audio/stage01/pulih_sebagian.wav"),
	&"tebas": preload("res://assets/audio/stage01/tebas.wav"),
	&"kena": preload("res://assets/audio/stage01/kena.wav"),
	&"dash": preload("res://assets/audio/stage01/dash.wav"),
	&"hewan_kalah": preload("res://assets/audio/stage01/hewan_kalah.wav"),
	&"gerbang_terkunci": preload("res://assets/audio/stage01/gerbang_terkunci.wav"),
	&"gerbang_terbuka": preload("res://assets/audio/stage01/gerbang_terbuka.wav"),
	&"gerbang_lewat": preload("res://assets/audio/stage01/gerbang_lewat.wav"),
	&"wabah_penuh": preload("res://assets/audio/stage01/wabah_penuh.wav"),
}

const BGM_SAFE: AudioStreamOggVorbis = preload("res://assets/audio/bgm/zona_aman.ogg")
const BGM_FOREST: AudioStreamOggVorbis = preload("res://assets/audio/bgm/zona_hutan.ogg")
const BGM_BOSS_F12: AudioStreamOggVorbis = preload("res://assets/audio/bgm/boss_fase12.ogg")
const BGM_BOSS_F3: AudioStreamOggVorbis = preload("res://assets/audio/bgm/boss_fase3.ogg")
const SFX_BOSS_GONG: AudioStream = preload("res://assets/audio/bgm/gong_fase3.wav")

const SAFE_BASE_DB: float = -2.0
const FOREST_BASE_DB: float = 2.5
const BOSS_F12_BASE_DB: float = -1.5
const BOSS_F3_BASE_DB: float = -1.5
const DUCK_OFFSET_DB: float = -4.0
const SILENT_DB: float = -80.0
const ZONE_CROSSFADE_SEC: float = 1.25
const ZONE_DEBOUNCE_SEC: float = 0.25
const BOSS_PHASE3_CROSSFADE_SEC: float = 1.5

@onready var music: AudioStreamPlayer = $Musik
@onready var effects: Node = $Efek
@onready var interface: AudioStreamPlayer = $Antarmuka

var _music_alt: AudioStreamPlayer
var _transition_cue: AudioStreamPlayer
var _ui_roots: Array[Node]
var _pause_open := false
var _book_open := false
var _dialogue_open := false
var _cauldron_open := false
var _stage_over := false
var _repent_fading := false
var _voices: Array[AudioStreamPlayer]
var _next_voice := 0

var _configured_stage: int = 0
var _is_boss_mode := false
var _boss_ready := false
var _boss_phase: int = 0
var _gong_triggered := false
var _base_db_a: float = SAFE_BASE_DB
var _base_db_b: float = FOREST_BASE_DB
var _primary_path: String = ""
var _alt_path: String = ""
var _blend: float = 0.0
var _target_blend: float = 0.0
var _fade_sec: float = ZONE_CROSSFADE_SEC
var _zone_pending_danger := false
var _zone_debounce_timer: float = 0.0
var _instant_zone_check := false
var _fade_tween: Tween


func _ready() -> void:
	var stage := get_parent()
	_ui_roots.assign([stage.get_node("GameHUD"), stage.get_node("LontarUsadaUI"), stage.get_node("AlchemyTableUI")])
	for ui_root in _ui_roots:
		for button in ui_root.find_children("*", "BaseButton", true, false):
			_watch_button(button)
	get_tree().node_added.connect(_watch_button)
	for index in range(6):
		var voice := AudioStreamPlayer.new()
		voice.name = "Kanal%d" % (index + 1)
		voice.bus = &"SFX"
		effects.add_child(voice)
		_voices.append(voice)

	_music_alt = AudioStreamPlayer.new()
	_music_alt.name = "MusikLapis"
	_music_alt.bus = &"BGM"
	_music_alt.volume_db = SILENT_DB
	add_child(_music_alt)

	_transition_cue = AudioStreamPlayer.new()
	_transition_cue.name = "Transisi"
	_transition_cue.bus = &"BGM"
	_transition_cue.stream = SFX_BOSS_GONG
	_transition_cue.volume_db = -2.0
	add_child(_transition_cue)

	EventBus.audio_cue_requested.connect(_play_effect)
	EventBus.camera_switch_started.connect(func(_actor: int) -> void: _play_effect(&"alih_tokoh"))
	EventBus.patient_diagnosed.connect(func(_patient: Dictionary) -> void: _play_effect(&"diagnosis"))
	EventBus.herb_collected.connect(_on_herb_collected)
	EventBus.patient_treated.connect(_on_patient_treated)
	EventBus.enemy_defeated.connect(func(_enemy: String) -> void: _play_effect(&"hewan_kalah"))
	EventBus.all_patients_cured.connect(func() -> void: _play_effect(&"gerbang_terbuka"))
	EventBus.stage_won.connect(func(_summary: Dictionary) -> void: _finish(&"gerbang_lewat"))
	EventBus.stage_lost.connect(func(_summary: Dictionary) -> void: _finish(&"wabah_penuh"))
	EventBus.pause_toggled.connect(_on_pause)
	EventBus.lontar_toggled.connect(_on_book)
	EventBus.cauldron_toggled.connect(_on_cauldron)
	EventBus.stage_reset.connect(_on_stage_reset)
	EventBus.boss_phase_changed.connect(_on_boss_phase_changed)
	EventBus.boss_repented.connect(_on_boss_repented)
	EventBus.active_character_changed.connect(_on_character_changed)

	_ensure_configured.call_deferred()


func _exit_tree() -> void:
	_kill_fade_tween()
	var tree := get_tree()
	if tree != null and tree.node_added.is_connected(_watch_button):
		tree.node_added.disconnect(_watch_button)


func _process(delta: float) -> void:
	if _pause_open or _stage_over or _repent_fading or _configured_stage <= 0:
		return

	if not _is_boss_mode:
		var want_danger: bool = (not GameManager.north_gate_unlocked) and (not _is_active_in_safe_zone())
		var desired_target: float = 1.0 if want_danger else 0.0
		if _instant_zone_check:
			_instant_zone_check = false
			_zone_pending_danger = want_danger
			_zone_debounce_timer = 0.0
			_target_blend = desired_target
			_fade_sec = ZONE_CROSSFADE_SEC
		elif want_danger != _zone_pending_danger:
			_zone_pending_danger = want_danger
			_zone_debounce_timer = ZONE_DEBOUNCE_SEC
		elif _zone_debounce_timer > 0.0:
			_zone_debounce_timer = maxf(0.0, _zone_debounce_timer - delta)
			if _zone_debounce_timer <= 0.0:
				_target_blend = desired_target
				_fade_sec = ZONE_CROSSFADE_SEC

	if not is_equal_approx(_blend, _target_blend):
		_blend = move_toward(_blend, _target_blend, delta / maxf(_fade_sec, 0.05))
		_apply_mix()


func _on_stage_reset(stage_number: int) -> void:
	_configure_for_stage(stage_number)
	_ensure_configured.call_deferred()


func _configure_for_stage(stage_number: int) -> void:
	_kill_fade_tween()
	_configured_stage = stage_number
	_is_boss_mode = (stage_number == 4)
	_stage_over = false
	_repent_fading = false
	_pause_open = false
	_boss_ready = false
	_gong_triggered = false
	_zone_debounce_timer = 0.0
	_instant_zone_check = true

	var stream_a: AudioStreamOggVorbis
	var stream_b: AudioStreamOggVorbis
	if _is_boss_mode:
		stream_a = BGM_BOSS_F12.duplicate() as AudioStreamOggVorbis
		stream_b = BGM_BOSS_F3.duplicate() as AudioStreamOggVorbis
		_primary_path = BGM_BOSS_F12.resource_path
		_alt_path = BGM_BOSS_F3.resource_path
		_base_db_a = BOSS_F12_BASE_DB
		_base_db_b = BOSS_F3_BASE_DB
		_boss_phase = GameManager.boss_phase
		_blend = 1.0 if _boss_phase >= 3 else 0.0
		_target_blend = _blend
		_fade_sec = BOSS_PHASE3_CROSSFADE_SEC
	else:
		stream_a = BGM_SAFE.duplicate() as AudioStreamOggVorbis
		stream_b = BGM_FOREST.duplicate() as AudioStreamOggVorbis
		_primary_path = BGM_SAFE.resource_path
		_alt_path = BGM_FOREST.resource_path
		_base_db_a = SAFE_BASE_DB
		_base_db_b = FOREST_BASE_DB
		_boss_phase = 0
		_blend = 0.0
		_target_blend = 0.0
		_fade_sec = ZONE_CROSSFADE_SEC
		_zone_pending_danger = false

	stream_a.loop = true
	stream_b.loop = true
	music.stop()
	_music_alt.stop()
	_transition_cue.stop()
	music.stream = stream_a
	_music_alt.stream = stream_b
	music.stream_paused = false
	_music_alt.stream_paused = false
	_transition_cue.stream_paused = false
	_apply_mix()
	music.play(0.0)
	_music_alt.play(0.0)


func _ensure_configured() -> void:
	if not is_inside_tree() or _stage_over:
		return
	if _configured_stage <= 0:
		_configure_for_stage(GameManager.current_stage)
	if _is_boss_mode:
		_boss_phase = GameManager.boss_phase
		_blend = 1.0 if _boss_phase >= 3 else 0.0
		_target_blend = _blend
		_boss_ready = true
	else:
		var want_danger: bool = (not GameManager.north_gate_unlocked) and (not _is_active_in_safe_zone())
		_zone_pending_danger = want_danger
		_zone_debounce_timer = 0.0
		_instant_zone_check = false
		_blend = 1.0 if want_danger else 0.0
		_target_blend = _blend
	_apply_mix()


func _is_active_in_safe_zone() -> bool:
	var has_actor: bool = (
		(GameManager.active_character == GameManager.ActiveCharacter.BAHULA and is_instance_valid(GameManager.bahula_node))
		or is_instance_valid(GameManager.tabib_node)
	)
	if not has_actor:
		return true
	return GameManager.is_position_in_safe_zone(GameManager.get_active_player_position())


func _on_character_changed(_character_id: int) -> void:
	if not _is_boss_mode:
		_instant_zone_check = true
		_zone_debounce_timer = 0.0


func _on_boss_phase_changed(phase: int, _max_phases: int, _phase_name: String, _symptoms: Array) -> void:
	if not _is_boss_mode or phase <= 0:
		return
	if not _boss_ready:
		_boss_phase = phase
		_blend = 1.0 if phase >= 3 else 0.0
		_target_blend = _blend
		_apply_mix()
		return
	if phase >= 3 and _boss_phase < 3:
		var pos_a: float = music.get_playback_position()
		var pos_b: float = _music_alt.get_playback_position()
		if absf(pos_a - pos_b) > 0.03:
			_music_alt.seek(pos_a)
		_target_blend = 1.0
		_fade_sec = BOSS_PHASE3_CROSSFADE_SEC
		_gong_triggered = true
		if not _pause_open and not _stage_over:
			_transition_cue.play()
	_boss_phase = phase


func _on_boss_repented() -> void:
	if _stage_over or _repent_fading:
		return
	_repent_fading = true
	_kill_fade_tween()
	_fade_tween = create_tween()
	_fade_tween.set_parallel(true)
	_fade_tween.tween_property(music, "volume_db", -42.0, 0.9)
	_fade_tween.tween_property(_music_alt, "volume_db", -42.0, 0.9)


func get_active_bgm_state() -> Dictionary:
	var stream_a := music.stream as AudioStreamOggVorbis
	var stream_b := _music_alt.stream as AudioStreamOggVorbis
	return {
		"stage": _configured_stage,
		"is_boss_mode": _is_boss_mode,
		"boss_phase": _boss_phase,
		"blend": _blend,
		"target_blend": _target_blend,
		"gong_triggered": _gong_triggered,
		"primary_db": music.volume_db,
		"alt_db": _music_alt.volume_db,
		"primary_playing": music.playing,
		"alt_playing": _music_alt.playing,
		"primary_paused": music.stream_paused,
		"alt_paused": _music_alt.stream_paused,
		"primary_loop": stream_a.loop if stream_a != null else false,
		"alt_loop": stream_b.loop if stream_b != null else false,
		"primary_path": _primary_path,
		"alt_path": _alt_path,
	}


func _kill_fade_tween() -> void:
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = null


func _watch_button(node: Node) -> void:
	if not node is BaseButton:
		return
	for ui_root in _ui_roots:
		if ui_root.is_ancestor_of(node):
			node.pressed.connect(_on_button_pressed)
			return


func _on_button_pressed() -> void:
	# A retry or stage change can remove the scene before this signal callback.
	if not is_inside_tree():
		return
	# Lontar and kuali transitions have their own sound.
	if interface.playing and interface.stream != CUES[&"klik"] and interface.get_playback_position() < 0.09:
		return
	_play_ui(&"klik")


func _on_pause(open: bool) -> void:
	_pause_open = open
	music.stream_paused = open
	_music_alt.stream_paused = open
	_transition_cue.stream_paused = open
	if open:
		for voice in _voices:
			voice.stop()
	_play_ui(&"klik")


func _on_book(open: bool) -> void:
	_book_open = open
	if not _stage_over:
		_play_ui(&"lontar")
	_update_music_level()


func _on_cauldron(open: bool) -> void:
	_cauldron_open = open
	if not _stage_over:
		_play_ui(&"lumpang" if open else &"klik")
	_update_music_level()


func dialogue_volume(active: bool) -> void:
	_dialogue_open = active
	_update_music_level()


func _update_music_level() -> void:
	if not _stage_over and not _repent_fading:
		_apply_mix()


func _apply_mix() -> void:
	var w_a: float = cos(_blend * PI * 0.5)
	var w_b: float = sin(_blend * PI * 0.5)
	var duck: float = DUCK_OFFSET_DB if (_book_open or _cauldron_open or _dialogue_open) else 0.0
	music.volume_db = (_base_db_a + duck + linear_to_db(w_a)) if w_a > 0.0005 else SILENT_DB
	_music_alt.volume_db = (_base_db_b + duck + linear_to_db(w_b)) if w_b > 0.0005 else SILENT_DB


func _on_herb_collected(_herb: String, _count: int, first: bool) -> void:
	_play_effect(&"panen")
	if first:
		_play_effect(&"panen_baru")


func _on_patient_treated(_patient: String, evaluation: Dictionary) -> void:
	match String(evaluation.get("status", "")):
		"PERFECT", "GOOD":
			_play_effect(&"sembuh")
		"PARTIAL":
			_play_effect(&"pulih_sebagian")
		"FAIL":
			_play_effect(&"racik_gagal")
		"TOXIC":
			_play_effect(&"racik_toksik")


func _finish(cue: StringName) -> void:
	_stage_over = true
	_repent_fading = false
	_pause_open = false
	music.stream_paused = false
	_music_alt.stream_paused = false
	_transition_cue.stream_paused = false
	_transition_cue.stop()
	_kill_fade_tween()
	_fade_tween = create_tween()
	if _is_boss_mode and GameManager.boss_shields_remaining == 0:
		# Selesaikan fade saat Ending menjeda dunia agar musik bos tidak kembali.
		_fade_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_fade_tween.set_parallel(true)
	_fade_tween.tween_property(music, "volume_db", -55.0, 0.65)
	_fade_tween.tween_property(_music_alt, "volume_db", -55.0, 0.65)
	_fade_tween.chain().tween_callback(_stop_all_music)
	_play_effect(cue)


func _stop_all_music() -> void:
	music.stop()
	_music_alt.stop()
	_transition_cue.stop()


func _play_effect(cue: StringName) -> void:
	if _pause_open or not CUES.has(cue):
		return
	for offset in range(_voices.size()):
		var index := (_next_voice + offset) % _voices.size()
		if not _voices[index].playing:
			_next_voice = index
			break
	var voice := _voices[_next_voice]
	voice.stream = CUES[cue]
	voice.play()
	_next_voice = (_next_voice + 1) % _voices.size()


func _play_ui(cue: StringName) -> void:
	interface.stream = CUES[cue]
	interface.play()
