extends Node

const OUT := "res://.godot/quality_panels/"
const Prefs = preload("res://scripts/ui/MenuPreferences.gd")
var tree: SceneTree
var menu
var panel
var music: AudioStreamPlayback


func _ready() -> void:
	if not OS.get_cmdline_user_args().has("--uji-panels"):
		get_tree().quit(2)
		return
	tree = get_tree()
	tree.current_scene = null
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	GameManager._checkpoint_path = OUT + "untouched.dat"
	var old := ConfigFile.new()
	old.set_value("menu","volume",83.0)
	old.set_value("menu","motion",false)
	old.save(Prefs.TEST_PATH)
	run.call_deferred()


func _key(code: Key) -> void:
	for down in [true,false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.pressed = down
		tree.root.push_input(e,true)


func _click(button: Control, fraction := .5) -> void:
	var pos := button.get_global_rect().position + button.get_global_rect().size * Vector2(fraction,.5)
	for down in [true,false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = pos
		e.pressed = down
		tree.root.push_input(e,true)


func _shot(title: String) -> void:
	await tree.create_timer(.36).timeout
	assert(menu == tree.current_scene and menu._navigation.visible)
	assert(menu._music.playing and menu._music.get_stream_playback() == music)
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var frame := tree.root.get_texture().get_image()
		print("PANEL_FRAME ",title," ",frame.get_size())
		frame.save_png(OUT + title + ".png")
	_check_bounds()


func _check_bounds() -> void:
	var safe: Rect2 = panel.get_global_rect().grow(-12)
	assert(tree.root.get_visible_rect().encloses(safe))
	var last_end := 0.0
	for label in panel._body.find_children("*","Label",true,false):
		if not label.is_visible_in_tree():
			continue
		assert(safe.encloses(label.get_global_rect()), label.text)
		if label.autowrap_mode != TextServer.AUTOWRAP_OFF:
			assert(label.position.y >= last_end - 0.1, label.text)
			assert(label.position.x + label.size.x <= panel.WIDTH + 1, label.text)
			assert(label.get_line_count()*label.get_line_height() <= label.size.y + 1, label.text)
			last_end = label.position.y + label.size.y
			assert(last_end < 568, label.text)
	for b in panel.rows:
		assert(safe.encloses(b.get_global_rect()))
	for b in menu._menu:
		assert(not b.get_global_rect().intersects(panel.get_global_rect()))


func _check_topics() -> void:
	_click(menu._menu[2])
	await tree.create_timer(.32).timeout
	_check_bounds()
	for i in 8:
		_click(panel.rows[i])
		await tree.create_timer(.24).timeout
		assert(panel.topic == i)
		_check_bounds()
		_key(KEY_ESCAPE)
	_click(menu._menu[4])
	await tree.create_timer(.3).timeout
	_check_bounds()


func run() -> void:
	GameManager.go_to_main_menu()
	await tree.scene_changed
	menu = tree.current_scene
	panel = menu._side
	await tree.create_timer(.35).timeout
	music = menu._music.get_stream_playback()
	assert(menu._menu.size() == 7 and menu._menu[2].text == "Panduan Bermain")
	_click(menu._menu[4])
	assert(panel.page == "settings" and panel.rows[0].value == 83 and not menu._background.is_processing())
	_click(panel.rows[4])
	await _shot("settings")
	assert(menu._background.is_processing())
	_click(menu._menu[2])
	assert(panel.page == "guide" and panel.rows.size() == 8)
	await _shot("guide")
	for i in 8:
		_click(panel.rows[i])
		assert(panel.topic == i)
		await _shot("topic_%d" % i)
		if i%2 == 0:
			_key(KEY_ESCAPE)
		else:
			_click(panel.rows[0])
		assert(panel.topic == -1 and panel.rows[i].has_focus())
	_key(KEY_TAB)
	assert(menu._menu[2].has_focus())
	_key(KEY_TAB)
	assert(panel.rows[7].has_focus())
	_key(KEY_UP)
	_key(KEY_ENTER)
	assert(panel.topic == 6)
	_click(panel._close)
	assert(panel.page == "" and menu._menu[2].has_focus())
	_click(menu._menu[4])
	await tree.create_timer(.4).timeout
	_click(panel.rows[1],.35)
	assert(panel.rows[1].value < 40 and panel.rows[1].value > 30)
	var prev: float = panel.rows[1].value
	_key(KEY_RIGHT)
	assert(panel.rows[1].value > prev)
	panel.rows[2].value = 0
	assert(AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")))
	assert(not AudioServer.is_bus_mute(AudioServer.get_bus_index("BGM")))
	assert(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("BGM")) < -18)
	assert(not AudioServer.is_bus_mute(0))
	_click(panel.rows[5])
	assert(panel.page == "reset")
	_key(KEY_ESCAPE)
	assert(panel.page == "settings" and panel.rows[2].value == 0)
	_click(menu._menu[4])
	assert(panel.page == "")
	music = null
	tree.reload_current_scene()
	await tree.scene_changed
	menu = tree.current_scene
	panel = menu._side
	music = menu._music.get_stream_playback()
	_click(menu._menu[4])
	await tree.create_timer(.4).timeout
	assert(panel.rows[1].value > prev and panel.rows[1].value < 45 and panel.rows[2].value == 0)
	_click(panel.rows[5])
	await _shot("reset")
	_click(panel.rows[1])
	assert(panel.rows[0].value == 100 and panel.rows[1].value == 100 and panel.rows[2].value == 100)
	assert(not AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")))
	if OS.get_cmdline_user_args().has("--uji-panel-sizes"):
		await tree.create_timer(.4).timeout
		_click(panel.rows[3])
		await _shot("full")
		assert(tree.root.mode == Window.MODE_FULLSCREEN)
		await _check_topics()
		_click(panel.rows[3])
		await tree.create_timer(.45).timeout
		assert(tree.root.mode == Window.MODE_WINDOWED)
		for resolution in [Vector2i(1920,1080),Vector2i(2560,1440)]:
			tree.root.size = resolution
			await tree.create_timer(.35).timeout
			_click(menu._menu[2])
			await _shot("guide_%d" % resolution.x)
			assert(panel.page == "guide" and tree.root.size == resolution)
			_click(menu._menu[4])
			await _shot("settings_%d" % resolution.x)
			await _check_topics()
	_click(menu._menu[2])
	_click(menu._menu[3])
	assert(panel.page == "archive" and panel.visible)
	_key(KEY_ESCAPE)
	_click(menu._menu[4])
	_click(menu._menu[5])
	assert(menu._credits != null and not panel.visible)
	_key(KEY_ESCAPE)
	await tree.process_frame
	await tree.process_frame
	assert(not FileAccess.file_exists(GameManager._checkpoint_path))
	music = null
	await tree.create_timer(.6).timeout
	print("PANELS_GATE_PASSED")
	menu._quit_game()
