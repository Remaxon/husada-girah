extends "res://scripts/dialogue/WatesView.gd"
## Stage 1 owns its dialogue state. Only the existing patient and gate perform transactions.
const Lines = preload("res://scripts/dialogue/WatesLines.gd")
const SEQ = Lines.SCENES
const SOURCE := "dialogue"
const HOLD := .7
@onready var sim = get_parent()
var state: Dictionary
var mode := ""
var patient: Node
var bottle := -1
var bottle_uid := -1
var pages := []
var index := 0
var after := ""
var faces := {}
var skip_time := 0.
var holding := false
var subtitles := []
var subtitle_time := 0.
var _started := false
var _restoring_outcome := false
var _hud_was_visible := false
var _check_time := 0.
var _previous := ""
var _note := ""


func begin() -> void:
	state = sim.dialogue_state
	for p in sim.patients_container.get_children():
		p.conversation_requested.connect(visit)
	sim.north_gate.passage_requested.connect(_gate)
	sim.north_gate.locked_examined.connect(_locked)
	EventBus.camera_switch_finished.connect(_switched)
	EventBus.herb_collected.connect(_herb)
	EventBus.bahula_pouch_transferred.connect(_transfer)
	EventBus.stage_lost.connect(_lost)
	EventBus.stage_won.connect(_won)
	_started = true
	_restoring_outcome = not GameManager._outcome.is_empty()
	if _restoring_outcome or GameManager.stage_ended:
		return
	if state.has("pending") and state.pending is Array:
		_resume_lines()
	if mode.is_empty() and not state.has("intro"):
		_talk(SEQ["01"],"intro")


# Save scene IDs, never live references, text or a treatment action.
func _resume_lines() -> void:
	var chain := []
	for key in state.pending:
		if not key is String or not SEQ.has(key):
			continue
		var id = Lines.PATIENTS.find_key(key.left(2))
		if id != null:
			chain.append_array(_pair(SEQ[key],id))
		elif key=="10" and GameManager.north_gate_unlocked:
			# Avoid asking the player to heal the village if the last witness was patient four.
			chain.append_array(SEQ[key].slice(0,2))
		else:
			chain.append_array(SEQ[key])
	if chain.is_empty():
		state.erase("pending")
		return
	_talk(chain,"saved")


func _claim() -> void:
	if not mode.is_empty():
		return
	_hud_was_visible = sim.game_hud.visible
	if sim.game_hud.desk:
		typing_rate = [.6,1.,2.][sim.game_hud.desk.setting("speed")]
		typing_sound = sim.game_hud.desk.setting("typing")
	sim.game_hud.hide()
	subtitle.hide()
	subtitle_time = 0.
	GameManager.set_modal_open(SOURCE,true)
	GameManager.set_plague_paused(SOURCE,true)
	sim.get_node("AudioGirah").dialogue_volume(true)
	fade_in()


func _release() -> void:
	_reset_hold()
	mode = ""
	patient = null
	pages = []
	actions.clear()
	hide()
	bg.hide()
	canvas.hide()
	sim.game_hud.visible = _hud_was_visible
	GameManager.set_modal_open(SOURCE,false)
	GameManager.set_plague_paused(SOURCE,false)
	sim.get_node("AudioGirah").dialogue_volume(false)
	GameManager._schedule_save()


func _talk(rows: Array, end := "") -> void:
	_claim()
	mode = "speech"
	after = end
	pages = rows
	index = 0
	_previous = ""
	faces = {"wira":"prihatin","bahula":"normal"}
	_line()


func _line() -> void:
	var row: Array = pages[index]
	var actor: String = row[0]
	var partner: String = row[3] if row.size()>3 else "bahula"
	var left := "bahula" if partner.begins_with("visit:") else "wira"
	var right := partner.trim_prefix("visit:")
	if right != _previous:
		faces[right] = SICK.get(right,"normal")
		if right == "bahula" and left=="wira":
			faces.wira = "normal"
		_previous = right
	if index == 2 and after == "diagnose" and right == "patient_2":
		faces.wira = "prihatin"
	if index == 3 and after == "diagnose" and right == "patient_2":
		faces[right] = "kesakitan"
	faces[actor] = row[1]
	var verb := "Lanjutkan"
	if index == pages.size()-1:
		verb = {"diagnose":"Mulai pemeriksaan","review":"Lihat diagnosis","choose":"Pilih ramuan",
			"depart":"Lewati gerbang","lost":"Lihat hasil"}.get(after,"Selesai")
	set_line(row,left,right,faces,verb)


func _pair(rows: Array, id: String, bahula := false) -> Array:
	var result := []
	for line in rows:
		result.append([line[0],line[1],line[2],("visit:" if bahula else "")+id])
	return result


func advance() -> void:
	if mode != "speech":
		return
	if body.visible_characters < raw.length():
		body.visible_characters = raw.length()
		return
	index += 1
	if index >= pages.size():
		finish_lines()
	else:
		_line()


func finish_lines() -> void:
	if mode != "speech":
		return
	_reset_hold()
	match after:
		"diagnose":
			if not patient.is_diagnosed:
				patient._diagnose(true)
			_diagnosis()
		"review":
			_diagnosis()
		"choose":
			_diagnosis(true)
		"intro":
			state.intro = true
			_release()
			EventBus.feedback_requested.emit("INFO","BAB I   ·   DUKUH WATES","Periksa keadaan Mbok Sari di depan rumahnya. Dekati warga dan tekan [E].")
		"saved":
			state.erase("pending")
			_release()
			if GameManager.north_gate_unlocked:
				EventBus.feedback_requested.emit("GOOD","DUKUH WATES   ·   4 / 4","Seluruh warga telah pulih. Pergilah ke Gerbang Utara.")
		"tutorial":
			state.bahula = true
			_release()
			EventBus.feedback_requested.emit("INFO","MPU BAHULA","[Tab] Ganti tokoh  ·  [E] Petik herbal  ·  [Spasi] Tebas  ·  [Klik kanan] Mengelak")
		"bahula":
			_release()
			EventBus.feedback_requested.emit("INFO","PEMERIKSAAN WARGA","Tekan [Tab] untuk beralih ke Tabib Wira.")
		"depart":
			_release()
			sim.north_gate.confirm_passage()
		_:
			_release()


func visit(p: Node, actor: Node) -> void:
	if GameManager.is_gameplay_blocked() or GameManager.is_switching_camera:
		return
	patient = p
	var id: String = p.patient_id
	var key: String = Lines.PATIENTS[id]
	var bahula: bool = actor == sim.player_bahula
	if p.is_cured:
		var greetings: Array = SEQ[key+("I" if key in ["05","09"] else "H")]
		var count := int(state.get("greet"+id,0))
		state["greet"+id] = count+1
		var row: Array = greetings[count%greetings.size()]
		if bahula:
			row = [id,"bahagia" if id=="patient_2" else "lega","Terima kasih atas pertolonganmu, Mpu Bahula."]
		_talk(_pair([row],id,bahula))
	elif bahula:
		var branch: String = {"02":"08A","04":"08B","05":"08C","09":"08D"}[key]
		_talk(_pair(SEQ[branch],id,true),"bahula")
	elif not p.is_diagnosed:
		_talk(_pair(SEQ[key+"A"],id),"diagnose")
	elif not GameManager.ready_potions.is_empty():
		_talk(_pair(SEQ[key+"C"],id),"choose")
	elif not state.has("revisit"+id):
		state["revisit"+id] = true
		_talk(_pair(SEQ[key+"B"],id),"review")
	else:
		_diagnosis()


func _diagnosis(choose := false) -> void:
	_claim()
	GameManager.last_diagnosed_patient_id = patient.patient_id
	mode = "patient"
	bottle = clampi(GameManager.selected_potion_index,0,GameManager.ready_potions.size()-1) if choose and not GameManager.ready_potions.is_empty() else -1
	_note = "Racik satu ramuan yang memenuhi semua khasiat di atas."
	if not state.has("examined"):
		_note = "Setiap gejala membutuhkan khasiat tertentu. Padukan dua atau tiga herbal dalam satu ramuan untuk memenuhi seluruh kebutuhan pasien."
	elif patient.current_symptoms.size() == 3:
		_note = "Satu herbal dapat memiliki beberapa khasiat. Penuhi ketiga kebutuhan pasien dalam satu ramuan."
	elif patient.current_symptoms.size() < patient.original_symptom_count:
		_note = "Pasien pulih sebagian. Cukup penuhi khasiat untuk gejala yang tersisa."
	state.examined = true
	if not state.has("bahula") and not _can_treat(patient.current_symptoms):
		state.supply = patient.patient_id
	GameManager._save_checkpoint()
	_refresh_card()


func _refresh_card() -> void:
	if bottle >= 0:
		bottle_uid = GameManager.ready_potions[bottle].uid
	patient_card(patient,bottle,_note)


func _can_treat(symptoms: Array) -> bool:
	for potion in GameManager.ready_potions:
		if AlchemyDatabase.evaluate_potion(potion.herb_ids,symptoms).status in ["GOOD","PERFECT"]:
			return true
	var stock := GameManager.get_available_herbs().keys()
	for a in stock.size():
		for b in range(a,stock.size()):
			for c in range(b-1,stock.size()):
				var ids := [stock[a],stock[b]]
				if c >= b:
					ids.append(stock[c])
				if GameManager.can_consume_herbs(ids) and AlchemyDatabase.evaluate_potion(ids,symptoms).status in ["GOOD","PERFECT"]:
					return true
	return false


func _give() -> void:
	if mode != "patient" or bottle < 0 or patient.is_cured:
		return
	if bottle >= GameManager.ready_potions.size() or GameManager.ready_potions[bottle].uid != bottle_uid:
		_diagnosis(true)
		return
	var id: String = patient.patient_id
	var key: String = Lines.PATIENTS[id]
	mode = "applying"
	GameManager.select_potion(bottle)
	var result: Dictionary = patient._apply_selected_potion()
	if GameManager.stage_ended:
		return
	var status: String = result.get("status","FAIL")
	var rows: Array
	var suffix: String = {"PERFECT":"D","GOOD":"E"}.get(status,"G")
	if status == "PARTIAL":
		if id == "patient_4":
			var remain := "+".join(patient.current_symptoms)
			rows = [[id,"ketakutan",Lines.JAKA_PARTIAL.get(remain,"Masih ada yang terasa sakit, Ki Tabib.")]] + SEQ["09F"]
		else:
			var offset := 0 if patient.initial_symptoms[0] in patient.current_symptoms else 2
			rows = SEQ[key+"F"].slice(offset,offset+2)
	else:
		rows = SEQ[key+suffix]
	if not patient.is_cured:
		_talk(_pair(rows,id),"review")
	else:
		var scenes := [key+suffix]
		if key in ["05","09"]:
			scenes.append(key+"H")
		if GameManager.cured_patients == 1:
			scenes.append("03")
		var records := GameManager.diagnosed_patients
		if not state.has("clues") and records.get("patient_1",{}).get("cured",false) and records.get("patient_4",{}).get("cured",false):
			state.clues = true
			scenes.append("10")
		if GameManager.north_gate_unlocked:
			scenes.append("11")
		if sim.game_hud.alerts:
			if key=="05":
				sim.game_hud.alerts.record("Kesaksian Pak Kartono","Kabut tebal datang dari utara. Rerumputan yang dilewatinya menghitam sebelum fajar.")
			if key=="09":
				sim.game_hud.alerts.record("Kesaksian Kang Jaka","Jaka mendengar kidung seorang perempuan dan melihat bayangan di tengah hutan.")
		state.pending = scenes
		_resume_lines()
	GameManager._save_checkpoint()


func _gate() -> void:
	if GameManager.is_gameplay_blocked() or GameManager.is_switching_camera:
		return
	_claim()
	mode = "gate"
	card("Meninggalkan Dukuh Wates")
	_label(sheet,Rect2(90,164,844,80),"Gerbang Utara",34,GOLD,true,HORIZONTAL_ALIGNMENT_CENTER)
	_label(sheet,Rect2(90,253,844,100),"Perjalanan berikutnya akan membawamu menuju\nHutan Bambu dan Sendang Hulu.",23,PAPER,false,HORIZONTAL_ALIGNMENT_CENTER)
	option("back",Rect2(44,478,244,51),"Esc   Kembali")
	option("leave",Rect2(628,478,350,51),"Enter   Lanjutkan perjalanan",true)


func _locked() -> void:
	if not state.has("locked") and not GameManager.is_gameplay_blocked():
		state.locked = true
		_talk(SEQ["12A"])


func _lost(_summary: Dictionary) -> void:
	if not _restoring_outcome:
		_talk(SEQ.lost,"lost")


func _won(_summary: Dictionary) -> void:
	if not mode.is_empty():
		_release()


func act(id: String) -> void:
	if mode not in ["patient","gate"] or not actions.has(id):
		return
	match id:
		"back","close":
			_release()
		"book":
			var selected: String = patient.patient_id
			_release()
			sim.lontar_ui.open_lontar(2,selected)
		"brew":
			_release()
			sim._on_cauldron_requested()
		"prev","next":
			bottle = posmod(bottle+(1 if id=="next" else -1),GameManager.ready_potions.size())
			_refresh_card()
		"give":
			_give()
		"leave":
			_talk(SEQ["12B"],"depart")


func _reset_hold() -> void:
	holding = false
	skip_time = 0.
	progress.size.x = 0.


func _input(event: InputEvent) -> void:
	if mode.is_empty():
		return
	get_viewport().set_input_as_handled()
	if event is InputEventMouseMotion:
		var hovered := hit(event.position)
		for id in actions:
			actions[id].modulate = Color(1.22,1.22,1.22) if id==hovered else Color.WHITE
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if not event.pressed:
			_reset_hold()
		elif mode=="speech":
			if Rect2(94,643,260,56).has_point(canvas.get_global_transform().affine_inverse()*event.position):
				holding = true
			else:
				advance()
		else:
			act(hit(event.position))
	if event is InputEventKey and not event.echo:
		var code: int = event.keycode if event.keycode else event.physical_keycode
		if not event.pressed:
			if code == KEY_ESCAPE:
				_reset_hold()
			return
		if mode=="speech":
			if code==KEY_ESCAPE:
				holding = true
			elif code in [KEY_E,KEY_SPACE]:
				advance()
		else:
			match code:
				KEY_ESCAPE: act("back")
				KEY_LEFT: act("prev")
				KEY_RIGHT: act("next")
				KEY_L: act("book")
				KEY_R: act("brew")
				KEY_ENTER, KEY_KP_ENTER: act("leave" if mode=="gate" else "give")


func _switched(target: int) -> void:
	if target == GameManager.ActiveCharacter.BAHULA and not state.has("bahula"):
		state.switch_intro = true


func _herb(id: String, _amount: int, _first: bool) -> void:
	if GameManager.active_character != GameManager.ActiveCharacter.BAHULA:
		return
	if not GameManager.is_position_in_safe_zone(sim.player_bahula.position):
		_enqueue("07C")
	if id == "biji_kecubung":
		_enqueue("07F")


func _transfer(_count: int, _message: String) -> void:
	if not state.has("transfer") and state.has("07C"):
		state.returned = true


func _enqueue(key: String) -> void:
	if state.has(key):
		return
	state[key] = true
	subtitles.append_array(SEQ[key])
	match key:
		"07C": subtitles.append(["bahula","normal","Kembali ke desa atau dekati Wira untuk menyerahkan herbal."])
		"07D","07E":
			if not state.has("combat"):
				subtitles.append(["bahula","serius","[Spasi] Tebas dengan keris     ·     [Klik kanan] Mengelak"])
				state.combat = true
		"07F": subtitles.append(["bahula","waspada","Herbal toksik memerlukan penawar. Periksa khasiatnya di Lontar Usada."])
	GameManager._schedule_save()


func _explore() -> void:
	var pos: Vector2 = sim.player_bahula.global_position
	if pos.y >= sim.FOREST_BARRIER_Y:
		return
	_enqueue("07A")
	if Rect2(220,1340,1120,1060).has_point(pos):
		_enqueue("07B")
	if Rect2(200,280,1080,860).has_point(pos):
		_enqueue("07G")
	for e in sim.enemies_container.get_children():
		if pos.distance_to(e.global_position) <= e.aggro_radius+95:
			var id := "07D" if e.name.begins_with("Boar") else "07E"
			if not state.has(id):
				_enqueue(id)
				subtitles.erase(SEQ[id][0])
				subtitles.push_front(SEQ[id][0])
				subtitle_time = 0.


func _process(delta: float) -> void:
	if not _started:
		return
	if mode == "speech":
		type_line(delta)
		if holding:
			skip_time += delta
			progress.size.x = minf(skip_time/HOLD,1.)*42
			if skip_time >= HOLD:
				finish_lines()
		return
	if not mode.is_empty():
		return
	if GameManager.is_gameplay_blocked() or GameManager.is_switching_camera or GameManager.returning_to_menu:
		subtitle.hide()
		return
	if state.has("returned"):
		state.erase("returned")
		state.transfer = true
		state.bahula = true
		state.pending = ["07H"]
		subtitles.clear()
		_resume_lines()
		GameManager._schedule_save()
		return
	if not state.has("bahula") and state.has("supply"):
		var record: Dictionary = GameManager.diagnosed_patients.get(state.supply,{})
		if record.get("cured",false) or _can_treat(record.get("symptoms",[])):
			state.erase("supply")
	if not state.has("bahula") and (state.has("switch_intro") or state.has("supply")):
		_talk(SEQ["06B" if state.has("switch_intro") else "06A"],"tutorial")
		return
	if GameManager.active_character != GameManager.ActiveCharacter.BAHULA:
		subtitle.hide()
		return
	_check_time -= delta
	if _check_time <= 0.:
		_check_time = .1
		_explore()
	subtitle_time -= delta
	if subtitle_time <= 0.:
		if subtitles.is_empty():
			subtitle.hide()
		else:
			bg.hide()
			canvas.hide()
			show()
			caption(subtitles.pop_front())
			subtitle_time = 3.7

