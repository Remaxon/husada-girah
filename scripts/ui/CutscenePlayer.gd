extends CanvasLayer
## Pemutar bersama. Teks dan suara dialog sudah menyatu dengan setiap video.
signal clip_ended

const PROLOGUE := [
	"res://assets/cutscenes/P-01.ogv",
	"res://assets/cutscenes/P-02.ogv",
	"res://assets/cutscenes/P-03.ogv",
]
const BEFORE_STAGE_4 := "res://assets/cutscenes/Stage04.ogv"
const ENDING := "res://assets/cutscenes/Ending.ogv"
const HOLD_SECONDS := 0.7
const GOLD := Color("#efcd8b")
const PAPER := Color("#f3e9d6")

var video := VideoStreamPlayer.new()
var next_button := Button.new()
var _progress := ColorRect.new()
var _holding := false
var _held := 0.0


func _ready() -> void:
	name = "CutscenePlayer"
	layer = 130 # Di atas kabut transisi.
	process_mode = Node.PROCESS_MODE_ALWAYS
	var screen := ColorRect.new()
	screen.color = Color.BLACK
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(screen)
	var frame := AspectRatioContainer.new()
	frame.ratio = 16.0 / 9.0
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.add_child(frame)
	video.expand = true
	video.bus = &"Master"
	video.finished.connect(_end_clip)
	frame.add_child(video)
	_build_controls(screen)


func _build_controls(screen: Control) -> void:
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Segoe UI Semibold", "Segoe UI", "Liberation Sans", "sans-serif"])
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color("#081916c9")
	panel.set_corner_radius_all(6)
	var lit := panel.duplicate() as StyleBoxFlat
	lit.bg_color = Color("#233b32ef")
	next_button.name = "Lanjutkan"
	next_button.text = "Lanjutkan  ▼"
	next_button.alignment = HORIZONTAL_ALIGNMENT_RIGHT
	panel.content_margin_right = 14
	lit.content_margin_right = 14
	next_button.add_theme_stylebox_override("normal", panel)
	next_button.add_theme_stylebox_override("disabled", panel)
	next_button.add_theme_stylebox_override("hover", lit)
	next_button.add_theme_stylebox_override("pressed", lit)
	next_button.add_theme_font_override("font", font)
	next_button.add_theme_font_size_override("font_size", 18)
	next_button.add_theme_color_override("font_color", PAPER)
	next_button.add_theme_color_override("font_hover_color", GOLD)
	next_button.focus_mode = Control.FOCUS_NONE
	next_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	next_button.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	next_button.pressed.connect(_end_clip)
	screen.add_child(next_button)
	next_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	next_button.offset_left = -211
	next_button.offset_top = -72
	next_button.offset_right = -22
	next_button.offset_bottom = -18

	var key := Label.new()
	key.text = "E"
	key.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	key.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	key.position = Vector2(12, 11)
	key.size = Vector2(34, 32)
	key.mouse_filter = Control.MOUSE_FILTER_IGNORE
	key.add_theme_font_override("font", font)
	key.add_theme_font_size_override("font_size", 17)
	key.add_theme_color_override("font_color", GOLD)
	var border := StyleBoxFlat.new()
	border.draw_center = false
	border.border_color = GOLD
	border.set_border_width_all(1)
	border.set_corner_radius_all(4)
	key.add_theme_stylebox_override("normal", border)
	next_button.add_child(key)

	var hint := Label.new()
	hint.text = "Tahan Esc untuk lewati"
	hint.add_theme_font_override("font", font)
	hint.add_theme_font_size_override("font_size", 15)
	hint.add_theme_color_override("font_color", PAPER)
	hint.add_theme_color_override("font_outline_color", Color("#081916"))
	hint.add_theme_constant_override("outline_size", 4)
	screen.add_child(hint)
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	hint.offset_left = 26
	hint.offset_top = -58
	hint.offset_right = 216
	hint.offset_bottom = -32
	_progress.color = GOLD
	_progress.position = Vector2(0, 28)
	_progress.size = Vector2(0, 3)
	hint.add_child(_progress)


func play(paths: Array) -> bool:
	for path in paths:
		if not ResourceLoader.exists(path, "VideoStream"):
			push_error("Video tidak ditemukan: " + path)
			return false
		video.stream = load(path) as VideoStream
		if video.stream == null:
			return false
		video.play()
		if not video.is_playing():
			push_error("Video gagal diputar: " + path)
			return false
		next_button.disabled = false
		await clip_ended
		# Tunggu input dan callback finished selesai sebelum mengganti decoder.
		await get_tree().process_frame
		video.stop()
		video.stream = null
	return true


func _end_clip() -> void:
	if next_button.disabled:
		return
	next_button.disabled = true
	_reset_hold()
	clip_ended.emit()


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		get_viewport().set_input_as_handled()
		if event.echo or next_button.disabled:
			return
		var code: int = event.keycode if event.keycode else event.physical_keycode
		if code == KEY_ESCAPE:
			if event.pressed:
				_holding = true
			else:
				_reset_hold()
		elif event.pressed and code in [KEY_E, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			_end_clip()
	elif event is InputEventScreenTouch:
		get_viewport().set_input_as_handled()
		if event.pressed and not event.double_tap and next_button.get_global_rect().has_point(event.position):
			_end_clip()
	elif event is InputEventMouseButton and (event.double_click or event.device == InputEvent.DEVICE_ID_EMULATION):
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if _holding:
		_held += delta
		_progress.size.x = 160.0 * minf(_held / HOLD_SECONDS, 1.0)
		if _held >= HOLD_SECONDS:
			_end_clip()


func _reset_hold() -> void:
	_holding = false
	_held = 0.0
	_progress.size.x = 0.0


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_reset_hold()
