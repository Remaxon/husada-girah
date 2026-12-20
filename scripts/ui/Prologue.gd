extends ColorRect
## Satu pemutar per Permainan Baru. Stage belum aktif selama prolog.
signal clip_ended

const CLIPS := [
	"res://assets/cutscenes/P-01.ogv",
	"res://assets/cutscenes/P-02.ogv",
	"res://assets/cutscenes/P-03.ogv",
]

var _video := VideoStreamPlayer.new()
var _skip := Button.new()


func _ready() -> void:
	name = "Prologue"
	color = Color.BLACK
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var frame := AspectRatioContainer.new()
	frame.ratio = 16.0 / 9.0
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(frame)
	_video.expand = true
	_video.bus = &"Master"
	_video.finished.connect(_end_clip)
	frame.add_child(_video)

	_skip.text = "Lewati"
	_skip.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	# Hanya tangani saat ditekan agar pelepasan tidak melewati klip selanjutnya.
	_skip.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	_skip.pressed.connect(_end_clip)
	_skip.add_theme_font_size_override("font_size", 18)
	_skip.add_theme_color_override("font_color", Color("#f2e4ca"))
	_skip.add_theme_color_override("font_focus_color", Color("#ffe39b"))
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color("#111a19cf")
	panel.border_color = Color("#ae925e")
	panel.set_border_width_all(1)
	panel.set_corner_radius_all(5)
	_skip.add_theme_stylebox_override("normal", panel)
	var lit := panel.duplicate() as StyleBoxFlat
	lit.bg_color = Color("#23302cf0")
	lit.border_color = Color("#ffe39b")
	_skip.add_theme_stylebox_override("hover", lit)
	_skip.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	add_child(_skip)
	_skip.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_skip.offset_left = -144
	_skip.offset_top = -66
	_skip.offset_right = -24
	_skip.offset_bottom = -22


func play() -> bool:
	for path in CLIPS:
		if not ResourceLoader.exists(path, "VideoStream"):
			push_error("Video prolog tidak ditemukan: " + path)
			return false
		_video.stream = load(path) as VideoStream
		if _video.stream != null:
			_video.play()
			# Abaikan klik ganda yang tersisa dari klip sebelumnya.
			_skip.disabled = true
			await get_tree().create_timer(0.2).timeout
		if not _video.is_playing():
			push_error("Video prolog gagal diputar: " + path)
			return false
		_skip.disabled = false
		_skip.grab_focus()
		await clip_ended
		# Keluar dari callback finished sebelum melepas decoder dan audio.
		await get_tree().process_frame
		_video.stop()
		_video.stream = null
	return true


func _end_clip() -> void:
	if _skip.disabled:
		return
	_skip.disabled = true
	clip_ended.emit()
