extends Node

const AUDIO := {
	"volume": [&"Master", -2.0, "Volume Utama"],
	"music": [&"BGM", -11.0, "Volume Musik"],
	"sfx": [&"SFX", -7.0, "Volume Efek Suara"],
}
const TEST_PATH := "res://.godot/quality_panels/menu.cfg"
var path := "user://menu.cfg"
var config := ConfigFile.new()
var background: Control
var _save_timer := Timer.new()


func initialize(plate: Control) -> void:
	background = plate
	if OS.get_cmdline_user_args().has("--uji-panels"):
		path = TEST_PATH
	elif OS.get_cmdline_user_args().has("--uji-hud"):
		path = "res://.godot/quality_hud/"+("headless.cfg" if DisplayServer.get_name()=="headless" else "display.cfg")
	_save_timer.one_shot = true
	_save_timer.wait_time = 0.25
	_save_timer.timeout.connect(_save)
	add_child(_save_timer)
	config.load(path)
	for key in AUDIO:
		_apply_audio(key, read(key))
	if background==null:
		return
	background.set_process(read("motion"))
	if config.has_section_key("menu", "fullscreen"):
		_set_fullscreen(config.get_value("menu", "fullscreen"))


func read(key: String) -> Variant:
	if key == "fullscreen":
		return get_window().mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]
	if key == "motion":
		return config.get_value("menu", key, true)
	return clampf(config.get_value("menu", key, 100.0), 0, 100)


func change(key: String, value: Variant) -> void:
	if key == "motion":
		background.set_process(value)
	elif key == "fullscreen":
		_set_fullscreen(value)
		value = read(key)
	else:
		_apply_audio(key, value)
	config.set_value("menu", key, value)
	_save_timer.start()


func _set_fullscreen(enabled: bool) -> void:
	if enabled != read("fullscreen"):
		get_window().mode = Window.MODE_FULLSCREEN if enabled else Window.MODE_WINDOWED


func _apply_audio(key: String, value: float) -> void:
	var bus := AudioServer.get_bus_index(AUDIO[key][0])
	AudioServer.set_bus_volume_db(bus, AUDIO[key][1] + linear_to_db(maxf(value, 0.001) / 100.0))
	AudioServer.set_bus_mute(bus, value == 0)


func reset() -> void:
	for key in AUDIO:
		change(key, 100.0)
	change("motion", true)
	change("fullscreen", false)


func _save() -> void:
	if config.save(path) != OK:
		push_warning("Pengaturan tidak dapat disimpan.")


func flush() -> void:
	if not _save_timer.is_stopped():
		_save_timer.stop()
		_save()


func _exit_tree() -> void:
	flush()
