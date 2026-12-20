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

@onready var music: AudioStreamPlayer = $Musik
@onready var effects: Node = $Efek
@onready var interface: AudioStreamPlayer = $Antarmuka

var _ui_roots: Array[Node]
var _pause_open := false
var _book_open := false
var _dialogue_open := false
var _cauldron_open := false
var _stage_over := false
var _voices: Array[AudioStreamPlayer]
var _next_voice := 0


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

	var loop := music.stream.duplicate() as AudioStreamOggVorbis
	loop.loop = true
	music.stream = loop
	music.play()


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
	if not _stage_over:
		music.volume_db = -4.0 if _book_open or _cauldron_open or _dialogue_open else 0.0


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
	_pause_open = false
	music.stream_paused = false
	var tail := create_tween()
	tail.tween_property(music, "volume_db", -55., .65)
	tail.tween_callback(music.stop)
	_play_effect(cue)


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
