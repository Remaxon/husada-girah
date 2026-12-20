extends "res://scripts/dialogue/WatesView.gd"

const LINES := [
	["bahula","curiga","Bekas pembakaran di bibir bejana… dan cairan hitam merembes dari retakannya."],
	["bahula","waspada","Jejaknya mengalir sampai ke mata air. Seseorang sengaja membawa teluh ke sendang ini."],
	["bahula","serius","Aku harus memberi tahu Wira. Air ini tak boleh dipakai lagi."]
]
var sim
var page := 0
var hold := 0.
var holding := false

func open(stage: Node) -> void:
	sim = stage
	GameManager.set_modal_open("bejana",true)
	GameManager.set_plague_paused("bejana",true)
	sim.game_hud.hide()
	var desk = sim.game_hud.desk
	typing_rate = [.6,1.,2.][desk.setting("speed")]
	typing_sound = desk.setting("typing")
	sim.get_node("AudioSendang").dialogue_volume(true)
	page = 0
	holding = false
	hold = 0.
	fade_in()
	line()

func line() -> void:
	set_line(LINES[page],"","bahula",{"bahula":LINES[page][1]},"Catat bukti" if page==LINES.size()-1 else "Lanjutkan")

func _process(delta: float) -> void:
	if not visible:
		return
	type_line(delta)
	hold = hold+delta if holding else 0.
	progress.size.x = 250.*minf(1.,hold/.7)
	if hold>=.7:
		finish()

func _input(event: InputEvent) -> void:
	if not visible:
		return
	get_viewport().set_input_as_handled()
	if event is InputEventKey:
		if event.echo:
			return
		var key: int = event.keycode if event.keycode else event.physical_keycode
		if key==KEY_ESCAPE:
			holding = event.pressed
			return
		if not event.pressed or not key in [KEY_E,KEY_ENTER,KEY_SPACE,KEY_KP_ENTER]:
			return
	elif not (event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed):
		return
	if body.visible_characters<raw.length():
		body.visible_characters = raw.length()
	elif page<LINES.size()-1:
		page += 1
		line()
	else:
		finish()

func finish() -> void:
	if not visible:
		return
	hide()
	sim.game_hud.show()
	sim.get_node("AudioSendang").dialogue_volume(false)
	sim.player_bahula._invuln_timer = .85
	GameManager.set_modal_open("bejana",false)
	GameManager.set_plague_paused("bejana",false)
	GameManager.confirm_sendang_evidence()
