extends CanvasLayer
## Lives under GameManager across the scene swap in either direction.
signal failed

const Prologue = preload("res://scripts/ui/Prologue.gd")
const DIVE := 2.55
const REVEAL := 1.85
const SURFACE := Vector2(846, 318)
const CENTER := Vector2(640, 360)

var _mist := ShaderMaterial.new()
var _veil := ColorRect.new()
var _clock := 0.0
var _hud_colors: Dictionary = {}
var _suction := AudioStreamPlayer.new()


func _ready() -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_mist.shader = preload("res://scripts/ui/UsadaMist.gdshader")
	_veil.material = _mist
	add_child(_veil)
	_suction.stream = preload("res://assets/audio/stage01/isapan_kabut.wav")
	_suction.bus = &"SFX"
	_suction.volume_db = -6.0
	add_child(_suction)


func cue_suction(motion: Tween, cover_seconds: float) -> void:
	# The gulp peaks 0.78 s into the sample, just as the mist fills the frame.
	# Reversing mid-zoom cancels the pending cue or fades the one already playing.
	if _suction.playing:
		motion.parallel().tween_property(_suction, "volume_db", -60.0, 0.18)
	elif cover_seconds > 0.0:
		motion.parallel().tween_callback(_suction.play).set_delay(maxf(0.0, cover_seconds * 0.82 - 0.78))


func _input(_event: InputEvent) -> void:
	get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	_clock += minf(delta, 0.05)
	_mist.set_shader_parameter("seconds", _clock)


func start(background: TextureRect, music: AudioStreamPlayer, first_stage: PackedScene, checkpoint: Dictionary) -> void:
	var tree := get_tree()
	var dive := create_tween().set_parallel()
	dive.tween_method(_approach.bind(background), 0.0, 1.0, DIVE)
	cue_suction(dive, DIVE)
	dive.tween_property(music, "volume_db", -50.0, DIVE).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await dive.finished
	# Let a completely opaque frame reach the screen before instantiating the world.
	await tree.process_frame
	var ready_to_start := true
	if checkpoint.is_empty():
		# Hanya Permainan Baru. Lanjutkan tetap memakai checkpoint secara langsung.
		music.stop()
		_suction.stop()
		_veil.hide()
		background.hide()
		set_process_input(false)
		var prologue := Prologue.new()
		add_child(prologue)
		ready_to_start = await prologue.play()
		prologue.hide()
		prologue.queue_free()
		set_process_input(true)
		background.show()
		_veil.show()

	if not ready_to_start or GameManager.start_journey(first_stage, checkpoint) != OK:
		_approach(0.0, background)
		music.volume_db = -7.0
		if not music.playing:
			music.play()
		failed.emit()
		queue_free()
		return

	await tree.scene_changed
	# Freeze the plague clock and input until the village is visible.
	tree.paused = true
	await tree.process_frame
	await tree.process_frame
	var reveal := create_tween()
	reveal.tween_method(_clear, 0.0, 1.0, REVEAL)
	await reveal.finished
	tree.paused = false
	queue_free()


func cover_gameplay(stage: Node) -> void:
	_mist.set_shader_parameter("source", Vector2(0.5, 0.5))
	var cover := create_tween().set_parallel()
	# Fade the pause panel, HUD and nameplates without resuming the simulation.
	for canvas in stage.find_children("*", "CanvasLayer", true, false):
		for item in canvas.get_children():
			if item is CanvasItem and item.visible:
				_hud_colors[item] = item.modulate
				cover.tween_property(item, "modulate:a", 0.0, 0.33)
	cover.tween_method(_spread, 0.0, 1.0, REVEAL).set_trans(Tween.TRANS_SINE)
	cue_suction(cover, REVEAL)
	await cover.finished
	await get_tree().process_frame


func _spread(amount: float) -> void:
	_mist.set_shader_parameter("spread", amount)


func restore_gameplay() -> void:
	for item in _hud_colors:
		if is_instance_valid(item):
			item.modulate = _hud_colors[item]


func pull_back(background: TextureRect, music: AudioStreamPlayer, navigation: Control) -> void:
	_hud_colors.clear()
	_approach(1.0, background)
	var retreat := create_tween().set_parallel()
	retreat.tween_method(_approach.bind(background), 1.0, 0.0, DIVE)
	retreat.tween_property(music, "volume_db", -7.0, DIVE).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	retreat.tween_property(navigation, "modulate:a", 1.0, 0.4).set_delay(DIVE - 0.4)
	await retreat.finished


func _approach(progress: float, background: TextureRect) -> void:
	var zoom := 1.0 + 2.15 * smoothstep(.035, 1.0, progress)
	var target := SURFACE.lerp(CENTER, smoothstep(.04, .71, progress))
	background.scale = Vector2.ONE * zoom
	background.position = target - SURFACE * zoom
	background.material.set_shader_parameter("approach", progress)
	var origin := background.get_global_transform_with_canvas() * SURFACE
	_mist.set_shader_parameter("source", origin / get_viewport().get_visible_rect().size)
	_spread(smoothstep(.29, 1.0, progress))


func _clear(progress: float) -> void:
	_mist.set_shader_parameter("clearing", progress)


# Reversible in-place transition. The main menu keeps its music player.
func allow_menu_input() -> void:
	set_process_input(false)
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE


func credits_frame(seconds: float, background: TextureRect) -> void:
	_approach(minf(seconds / DIVE, 1.0), background)
	_clear(clampf((seconds - DIVE) / REVEAL, 0.0, 1.0))
