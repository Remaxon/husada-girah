extends Node

const OUT := "res://.godot/quality_credits/"
var tree: SceneTree
var menu
var music: AudioStreamPlayback


func _ready() -> void:
	tree = get_tree()
	tree.current_scene = null
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	GameManager._checkpoint_path = OUT + "untouched.dat"
	run.call_deferred()


func _key(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = down
		tree.root.push_input(event, true)


func _mouse(code: MouseButton, at: Vector2) -> void:
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = code
		event.position = at
		event.pressed = down
		tree.root.push_input(event, true)


func _shot(title: String) -> void:
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var frame := tree.root.get_texture().get_image()
		print("CREDIT_FRAME ", title, " ", frame.get_size())
		frame.save_png(OUT + title + ".png")


func _check_audio() -> void:
	assert(menu._music.playing and menu._music.get_stream_playback() == music)
	assert(menu._music.volume_db == -7.0)


func _check_transition() -> void:
	var motion: Tween = menu._credit_tween
	var sound: AudioStreamPlayer = menu._curtain._suction
	await tree.create_timer(1.0).timeout
	assert(sound.playing and sound.bus == &"SFX" and not sound.stream_paused)
	_check_audio()
	await motion.finished
	var elapsed := motion.get_total_elapsed_time()
	print("CREDIT_TRANSITION_SECONDS ", elapsed)
	assert(absf(elapsed - 4.4 / 1.5) < 0.1)


func run() -> void:
	GameManager.go_to_main_menu()
	await tree.scene_changed
	menu = tree.current_scene
	await tree.create_timer(.55).timeout
	music = menu._music.get_stream_playback()
	var count: int = menu._canvas.get_child_count()
	menu._menu[4].pressed.emit()
	_check_audio()
	assert(menu._side.page == "settings")
	menu._menu[3].pressed.emit()
	assert(menu._side.page == "archive")
	_check_audio()
	_key(KEY_ESCAPE)
	assert(menu._side.page.is_empty())
	menu._menu[5].grab_focus()
	menu._menu[5].pressed.emit()
	await _check_transition()
	await tree.process_frame
	var roll = menu._credits
	assert(roll.running and roll.visible and not menu._right_drawer.visible)
	_check_audio()
	await _shot("opening")
	print("CREDIT_LENGTH ", roll.limit, "   SECONDS ", roll.limit/roll.SPEED + 4.0)
	assert(roll.Content.SECTIONS.size() == 19)
	assert(roll.Content.TEAM == ["Ahmad Khoirul Anam", "Dino Andriano", "Febrian Abdulloh Jamil"])
	var last := -100.0
	for entry in roll._lines:
		assert(entry.y - last >= 26.0)
		last = entry.y
		if entry.points > 0:
			assert(roll._font.get_string_size(entry.caption,0,-1,entry.points).x <= 820)
	for fps in [30,60,120]:
		roll.begin()
		for i in range(10*fps):
			roll._advance(1.0/fps)
		assert(absf(roll.offset-180.0) < 1.1)
	roll._seek(548.0)
	roll.offset = 548.0
	await tree.process_frame
	await _shot("roles")
	if OS.get_cmdline_user_args().has("--uji-credit-sizes"):
		roll.paused = true
		for resolution in [Vector2i(1920,1080),Vector2i(2560,1440)]:
			tree.root.size = resolution
			await tree.create_timer(.35).timeout
			assert(tree.root.size == resolution)
			await _shot("roles_%d" % resolution.x)
		tree.root.mode = Window.MODE_FULLSCREEN
		await tree.create_timer(.5).timeout
		assert(tree.root.mode == Window.MODE_FULLSCREEN)
		await _shot("roles_fullscreen")
		tree.root.mode = Window.MODE_WINDOWED
		tree.root.size = Vector2i(1280,720)
		await tree.create_timer(.4).timeout
		roll.paused = false
	_mouse(MOUSE_BUTTON_WHEEL_DOWN, Vector2(620,370))
	assert(roll._target > 548.0)
	for i in 60:
		roll._advance(.016)
	assert(roll.offset > 600 and roll._hold > 0.0)
	_mouse(MOUSE_BUTTON_WHEEL_UP, Vector2(620,370))
	assert(roll._target < 600)
	_key(KEY_DOWN)
	assert(roll._target > 590)
	_key(KEY_UP)
	assert(roll._target < 590)
	_key(KEY_SPACE)
	assert(roll.paused)
	var before: float = roll.offset
	roll._advance(10.0)
	assert(roll.offset == before)
	_key(KEY_SPACE)
	roll._advance(1.0)
	assert(roll.offset > before)
	roll._advance(500.0)
	roll._advance(60.0)
	assert(roll.offset == roll.limit and roll.running)
	assert(menu._credits == roll and menu._credit_time == menu.CREDIT_DURATION)
	await tree.process_frame
	await _shot("closing")
	_key(KEY_UP)
	roll._advance(.3)
	assert(roll.offset < roll.limit)
	_key(KEY_END)
	assert(roll.offset == roll.limit)
	_check_audio()
	var at: Vector2 = roll._close.get_global_rect().get_center()
	_mouse(MOUSE_BUTTON_LEFT, at)
	assert(menu._closing_credits)
	await _check_transition()
	await tree.process_frame
	assert(menu._credits == null and menu._menu[5].has_focus())
	for i in 9:
		menu._menu[5].pressed.emit()
		menu._menu[5].pressed.emit()
		menu._credit_tween.custom_step(0.9 if i == 0 else 5.0)
		_key(KEY_ESCAPE)
		assert(menu._closing_credits)
		menu._credit_tween.custom_step(5.0)
		await tree.process_frame
		await tree.process_frame
		assert(menu._credits == null and menu._canvas.get_child_count() == count)
		assert(menu._background.scale == Vector2.ONE and menu._navigation.modulate.a == 1.0)
		_check_audio()
	assert(not FileAccess.file_exists(GameManager._checkpoint_path))
	print("CREDITS_GATE_PASSED")
	music = null
	await tree.create_timer(.55).timeout
	menu._quit_game()
