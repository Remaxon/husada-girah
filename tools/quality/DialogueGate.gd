extends Node

const DIR := "res://.godot/quality_dialogue/"
const Lines = preload("res://scripts/dialogue/WatesLines.gd")
var tree: SceneTree
var sim
var d
var patients: Array
var display := false
var checks := 0


func _ready() -> void:
	if not OS.get_cmdline_user_args().has("--uji-dialog"):
		get_tree().quit(2)
		return
	tree = get_tree()
	tree.current_scene = null
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	GameManager._checkpoint_path = DIR+"scratch.dat"
	display = DisplayServer.get_name() != "headless"
	run.call_deferred()


func stage() -> void:
	await tree.scene_changed
	await tree.process_frame
	sim = tree.current_scene.get_node("Simulasi2D")
	patients = sim.patients_container.get_children()
	d = sim.dialogue


func key(code: Key, down := true, up := true) -> void:
	for pressed in [true,false]:
		if (pressed and not down) or (not pressed and not up):
			continue
		var e := InputEventKey.new()
		e.physical_keycode = code
		e.keycode = code
		e.pressed = pressed
		tree.root.push_input(e,true)


func click(action: String) -> void:
	var point: Vector2 = d.actions[action].get_global_rect().get_center()
	for down in [true,false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = point
		e.pressed = down
		tree.root.push_input(e,true)


func bounds(parent: Control) -> void:
	for l in parent.get_children():
		if l is Label:
			var box: Rect2 = l.get_meta("box")
			assert(Rect2(Vector2.ZERO,parent.size).encloses(box),l.text)
			assert(l.get_line_count() <= l.get_visible_line_count(),l.text)
			assert(l.size.y <= box.size.y+1,l.text)
			checks += 1


func shot(label: String) -> void:
	if d.mode == "speech":
		d.body.visible_characters = d.raw.length()
	await tree.process_frame
	if display:
		await tree.create_timer(.46).timeout
		await RenderingServer.frame_post_draw
		assert(tree.root.get_texture().get_image().save_png(DIR+label+".png") == OK)
	if d.mode == "speech":
		bounds(d.speech)
	elif d.mode in ["patient","gate"]:
		bounds(d.sheet)


func text_bounds() -> void:
	var total := 0
	var pictures := {}
	for id in Lines.SCENES:
		for row in Lines.SCENES[id]:
			var resource: String = d.PATH+row[0]+"_"+row[1]+".png"
			if not pictures.has(resource):
				var texture = d._texture(row[0],row[1])
				assert(texture != null and texture.resource_path == resource,str(row))
				pictures[resource] = texture
			d.body.text = row[2]
			d.body.visible_characters = -1
			assert(d.body.get_content_height() > 0 and d.body.get_content_height() <= d.body.size.y,str(row))
			assert(d.body.get_content_width() <= d.body.size.x,str(row))
			if id.begins_with("07") and id != "07H":
				d.caption(row)
				bounds(d.subtitle)
			total += 1
	for sentence in Lines.JAKA_PARTIAL.values():
		d.body.text = sentence
		assert(d.body.get_content_height() <= d.body.size.y,sentence)
		total += 1
	d.subtitle.hide()
	d._line()
	var screen := Rect2(Vector2.ZERO,tree.root.get_visible_rect().size)
	assert(screen.grow(1.).encloses(d.canvas.get_global_rect()))
	assert(screen.grow(1.).encloses(d.subtitle.get_global_rect()))
	print("DIALOGUE_BOUNDS_OK ",total," lines / ",pictures.size()," portraits / ",tree.root.size)


func card_bounds() -> void:
	var owned := GameManager.ready_potions
	GameManager.ready_potions = [{"uid":42,"tags":[],"herb_ids":["kunyit","kunyit"],
		"label":"Daun Belimbing Wuluh + Daun Belimbing Wuluh + Daun Belimbing Wuluh"}]
	for p in patients:
		d.patient_card(p,0,"")
		bounds(d.sheet)
		d.patient_card(p,-1,"Setiap gejala membutuhkan khasiat tertentu. Padukan dua atau tiga herbal dalam satu ramuan untuk memenuhi seluruh kebutuhan pasien.")
		bounds(d.sheet)
	GameManager.ready_potions = owned
	d._line()


func visit(i: int) -> void:
	patients[i].interact(sim.player_tabib)
	d.finish_lines()
	assert(d.mode == "patient" and patients[i].is_diagnosed)
	bounds(d.sheet)


func mix(herbs: Array) -> void:
	for herb in herbs:
		GameManager.add_herb(herb)
	assert(GameManager.brew_potion_into_pouch(herbs).ok)


func cure(i: int, herbs: Array) -> void:
	visit(i)
	key(KEY_ESCAPE)
	mix(herbs)
	visit(i)
	key(KEY_ENTER)
	assert(patients[i].is_cured and d.after == "saved")
	d.finish_lines()
	assert(not GameManager.is_gameplay_blocked())


func run() -> void:
	GameManager.go_to_stage(1)
	await stage()
	assert(d.mode == "speech" and d.after == "intro" and d.pages.size()==10)
	assert(GameManager.get_herb_count("jahe_merah")==2 and GameManager.get_herb_count("kunyit")==2)
	assert(GameManager.herbal_inventory.size()==2)
	assert(sim.player_tabib.position.distance_to(patients[1].position)<175)
	var initial := GameManager.plague_meter
	key(KEY_TAB)
	key(KEY_R)
	key(KEY_L)
	assert(not sim.lontar_ui.visible and not sim.alchemy_ui.visible)
	assert(GameManager.modal_sources == ["dialogue"] and GameManager.is_plague_paused())
	await shot("01_pembuka")
	text_bounds()
	card_bounds()
	if display:
		for size in [Vector2i(1920,1080),Vector2i(2560,1440),Vector2i(1280,720)]:
			tree.root.size = size
			await tree.create_timer(.4).timeout
			text_bounds()
			card_bounds()
	key(KEY_E)
	assert(d.index==0 and d.body.visible_characters==d.raw.length())
	key(KEY_SPACE)
	assert(d.index==1)
	key(KEY_ESCAPE,true,false)
	await tree.create_timer(.45).timeout
	assert(GameManager.plague_meter==initial and d.mode=="speech")
	await tree.create_timer(.43).timeout
	key(KEY_ESCAPE,false,true)
	assert(not GameManager.is_gameplay_blocked())
	assert(not GameManager.is_plague_paused() and sim.game_hud.visible)
	# Exercise the actual interaction key as well as direct NPC callbacks.
	sim.player_tabib.position = patients[1].position + Vector2(40,0)
	for i in 5:
		await tree.physics_frame
	key(KEY_E)
	assert(d.after=="diagnose" and d.patient==patients[1])
	d.index = 2
	d._line()
	await shot("02_sari")
	d.finish_lines()
	assert(d.mode=="patient" and GameManager.is_plague_paused())
	await shot("03_diagnosis")
	key(KEY_L)
	assert(sim.lontar_ui.visible and sim.lontar_ui._selected_case=="patient_2")
	key(KEY_ESCAPE)
	visit(1)
	key(KEY_R)
	assert(sim.alchemy_ui.visible and sim.alchemy_ui._reference_patient_id=="patient_2")
	key(KEY_ESCAPE)
	assert(GameManager.brew_potion_into_pouch(["jahe_merah","kunyit"]).ok)
	visit(1)
	await shot("04_obat")
	key(KEY_E)
	click("close")
	assert(d.mode.is_empty())
	assert(GameManager.ready_potions.size()==1 and not patients[1].is_cured)
	visit(1)
	click("give")
	assert(d.after=="saved" and patients[1].is_cured and GameManager.ready_potions.is_empty())
	var score := ScoreManager.total_score
	var save := GameManager.read_checkpoint()
	assert(save.progress.dialogue.has("pending"))
	assert(GameManager.start_journey(load(GameManager.STAGE_SCENES[1]),save)==OK)
	await stage()
	assert(d.after=="saved" and GameManager.cured_patients==1 and GameManager.ready_potions.is_empty())
	d.finish_lines()
	assert(not d.state.has("pending") and ScoreManager.total_score==score)
	patients[1].interact(sim.player_tabib)
	assert(d.mode=="speech" and d.pages.size()==1)
	d.finish_lines()
	print("DIALOGUE_RESUME_OK")
	sim.north_gate.interact(sim.player_tabib)
	assert(d.pages==Lines.SCENES["12A"])
	d.finish_lines()
	GameManager.complete_switch_character(GameManager.ActiveCharacter.BAHULA)
	await tree.process_frame
	await tree.process_frame
	assert(d.after=="tutorial")
	d.finish_lines()
	patients[2].interact(sim.player_bahula)
	assert(d.after=="bahula" and not patients[2].is_diagnosed)
	d.finish_lines()
	sim.player_bahula.position = Vector2(640,1500)
	d._explore()
	assert(d.state.has("07A") and not GameManager.is_gameplay_blocked())
	GameManager.add_herb_to_bahula_pouch("kunyit",1)
	assert(d.state.has("07C"))
	sim.player_bahula.position = sim.player_tabib.position
	await tree.physics_frame
	await tree.physics_frame
	await tree.process_frame
	await tree.process_frame
	assert(d.after=="saved" and d.state.has("transfer"),str(d.state))
	d.finish_lines()
	GameManager.complete_switch_character(GameManager.ActiveCharacter.TABIB)
	print("DIALOGUE_BAHULA_OK")
	cure(2,["jahe_merah","kunyit","asam_jawa"])
	cure(0,["asam_jawa","kunyit"])
	visit(3)
	await shot("05_jaka")
	key(KEY_ESCAPE)
	mix(["kunyit","kunyit"])
	mix(["asam_jawa","asam_jawa"])
	visit(3)
	key(KEY_LEFT)
	assert(d.bottle==0)
	var before := GameManager.plague_meter
	key(KEY_ENTER)
	assert(GameManager.plague_meter==before+5 and patients[3].current_symptoms.size()==3)
	d.finish_lines()
	key(KEY_ESCAPE)
	visit(3)
	key(KEY_ENTER)
	assert(patients[3].current_symptoms.size()==2)
	d.finish_lines()
	await shot("06_sebagian")
	key(KEY_ESCAPE)
	cure(3,["sambiloto","pegagan"])
	assert(d.state.has("clues") and GameManager.north_gate_unlocked and GameManager.cured_patients==4)
	sim.north_gate.interact(sim.player_tabib)
	await shot("07_gerbang")
	key(KEY_ESCAPE)
	assert(not GameManager.stage_ended)
	sim.north_gate.interact(sim.player_tabib)
	key(KEY_ENTER)
	assert(d.after=="depart" and not GameManager.stage_ended)
	d.finish_lines()
	assert(GameManager.stage_ended and GameManager._outcome.won)
	print("DIALOGUE_GATE_EXIT_OK")
	sim._on_retry_stage()
	await stage()
	assert(d.after=="intro")
	d.finish_lines()
	visit(0)
	key(KEY_ESCAPE)
	await tree.process_frame
	await tree.process_frame
	assert(d.pages == Lines.SCENES["06A"])
	d.finish_lines()
	assert(d.state.bahula)
	GameManager.add_plague(100.)
	assert(d.after=="lost")
	d.finish_lines()
	assert(GameManager.stage_ended and not GameManager._outcome.won and sim.game_hud.visible)
	GameManager.go_to_main_menu()
	await tree.scene_changed
	while GameManager.returning_to_menu:
		await tree.process_frame
	await tree.create_timer(.6).timeout
	print("DIALOGUE_GATE_PASSED ",checks," labels")
	tree.current_scene._quit_game()
