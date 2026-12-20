extends Node

const DIR := "res://.godot/quality_cauldron/"
const Data = preload("res://scripts/ui/FieldLontarData.gd")
var tree: SceneTree
var sim
var k
var book
var display := false
var checks := 0
var recipes := 0
var outcomes := {}


func _ready() -> void:
	if not OS.get_cmdline_user_args().has("--uji-kuali"):
		get_tree().quit(2)
		return
	tree = get_tree()
	tree.current_scene = null
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	GameManager._checkpoint_path = DIR+"scratch.dat"
	display = DisplayServer.get_name() != "headless"
	run.call_deferred()


func key(code: Key) -> void:
	for down in [true,false]:
		var e := InputEventKey.new()
		e.physical_keycode = code
		e.keycode = code
		e.pressed = down
		tree.root.push_input(e,true)


func click(btn: Control) -> void:
	for down in [true,false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = btn.get_global_rect().get_center()
		e.pressed = down
		tree.root.push_input(e,true)


func shot(label: String) -> void:
	if display:
		await tree.create_timer(.72).timeout
		await RenderingServer.frame_post_draw
		var frame := tree.root.get_texture().get_image()
		frame.save_png(DIR+label+".png")
		print("SHOT ",label," ",frame.get_size())


func bounds() -> void:
	await tree.process_frame
	await tree.process_frame
	assert(k.visible and GameManager.is_gameplay_blocked())
	var safe: Rect2 = k._panel.get_global_rect().grow(-5)
	assert(tree.root.get_visible_rect().encloses(safe))
	for node in k._panel.find_children("*","Control",true,false):
		if not node.is_visible_in_tree() or not (node is Label or node is Button):
			continue
		var rect: Rect2 = node.get_global_rect()
		var desc: String = node.text
		assert(safe.encloses(rect) and "�" not in desc,desc)
		if node.get_parent() is Button or node.get_parent() is Panel:
			assert(node.get_parent().get_global_rect().grow(1).encloses(rect),desc)
		var font: Font = node.get_theme_font("font")
		var pts: int = node.get_theme_font_size("font_size")
		if node is Label:
			var desired: Vector2 = node.get_meta("area",node.size)
			assert(node.size.y <= desired.y+.1,desc+" grew to "+str(node.size))
			assert(node.get_line_count()*node.get_line_height() <= desired.y+1,desc)
			for line in desc.split("\n"):
				var w := font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,pts).x
				assert(w <= desired.x+1,"%s (%d > %d)" % [line,w,desired.x])
		else:
			assert(node.get_minimum_size().x <= node.size.x+1,desc)
	checks += 1


func stock_all() -> void:
	for h in AlchemyDatabase.herbs_list:
		GameManager.herbal_inventory[h.id] = 5
	k._filter = 0
	k._page = 0
	k._clear()


func text_combinations() -> void:
	# Include repeat ingredients. Exercise the actual UI typesetting for every
	# two- and three-herb set, including mixtures outside the recipe guide.
	var herbs: Array = AlchemyDatabase.herbs_list
	var count := 0
	for a in herbs.size():
		for b in range(a,herbs.size()):
			for c in range(b,herbs.size()+1):
				var ids := [herbs[a].id,herbs[b].id]
				if c < herbs.size():
					ids.append(herbs[c].id)
				var tags: String = k._tag_names(AlchemyDatabase.get_combined_tags(ids))
				k._write(k._effects,tags,15,k.PAPER)
				var title := Data.Cases.formula(ids)
				k._write(k._detail_text,title+"\n"+tags,15,k.PAPER)
				for label in [k._effects,k._detail_text]:
					var area: Vector2 = label.get_meta("area")
					var font: Font = label.get_theme_font("font")
					var pts: int = label.get_theme_font_size("font_size")
					var lines: PackedStringArray = label.text.split("\n")
					var h: int = lines.size()*ceili(font.get_height(pts))+(lines.size()-1)*label.get_theme_constant("line_spacing")
					assert(h <= area.y,str(ids)+" height "+str(h)+" "+label.text)
					for line in lines:
						assert(font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,pts).x <= area.x,str(ids))
				count += 1
	# 820 pairs and 11,480 triples (combinations with repetition).
	assert(count == 12300,str(count))
	print("CAULDRON_TEXT_OK ",count)


func pick(id: String) -> void:
	var idx: int = k._entries.find(AlchemyDatabase.get_herb(id))
	assert(idx >= 0,id)
	k._page = floori(idx/9.)
	k._refresh_pouch()
	k._pick(idx%9)


func mix(ids: Array) -> void:
	k._clear()
	for id in ids:
		pick(id)
	assert(k._selected_slots == ids)
	if not k._patients.is_empty():
		var symptoms: Array = GameManager.diagnosed_patients[k._reference_patient_id].symptoms
		var status: String = AlchemyDatabase.evaluate_potion(ids,symptoms).status
		assert(k._prediction.text.replace("\n"," ").contains(k.VERDICT[status]))
		outcomes[status] = true


func inspect() -> void:
	k._clear()
	k._page = 0
	k._refresh_pouch()
	assert(k._entries.size() == 40)
	for i in 40:
		if i > 0 and i%9 == 0:
			key(KEY_PAGEDOWN)
		assert(k._page == floori(i/9.))
		k._hover_card(i%9)
		assert(k._cards[i%9].art.texture != null)
		await bounds()
		k._leave_card(i%9)
	mix(["jahe_merah","kunyit"])
	await bounds()
	await shot("racik_%d" % tree.root.size.x)
	mix(["bunga_melati","temulawak","jahe_merah"])
	await bounds()
	mix(["biji_kecubung","kunyit"])
	assert(k._danger and k._brew_btn.text == "Racik Berisiko")
	await bounds()
	k._clear()
	print("CAULDRON_BOUNDS_OK ",tree.root.size," ",checks)


func check_cases() -> void:
	for r in Data.records():
		if not r.known or r.done:
			continue
		for n in k._patients.size():
			if k.recipe_reference() == r.id:
				break
			click(k._patient_next)
		assert(k.recipe_reference() == r.id,r.id)
		for ids in r.options:
			mix(ids)
			await bounds()
			assert(k._missing.is_empty())
			var chosen: Array = k._selected_slots.duplicate()
			click(k._lontar)
			assert(book.visible and book._active_tab == 2 and book._entries[book._selected].id == r.id,r.id)
			assert(GameManager.is_plague_paused())
			key(KEY_ENTER)
			assert(k._selected_slots == chosen)
			key(KEY_R)
			assert(k.visible and not book.visible and k._selected_slots == chosen)
			recipes += 1
	if GameManager.is_boss_stage:
		await shot("fase_%d" % GameManager.boss_phase)


func transactions() -> void:
	var before: Dictionary = GameManager.herbal_inventory.duplicate()
	var first_id: String = k._entries[0].id
	click(k._cards[0].button)
	key(KEY_SPACE)
	assert(k._selected_slots == [first_id,first_id] and k._cards[0].button.disabled)
	key(KEY_SPACE)
	assert(k._selected_slots.size() == 2)
	click(k._slots[1].button)
	assert(k._selected_slots.size() == 1 and k._brew_btn.disabled)
	click(k._clear_btn)
	assert(k._selected_slots.is_empty() and before == GameManager.herbal_inventory)
	GameManager.herbal_inventory.clear()
	k._refresh_all()
	await bounds()
	GameManager.herbal_inventory = before
	GameManager.add_herb("asam_jawa",2)
	k._refresh_all()
	mix(["kunyit","asam_jawa"])
	key(KEY_ENTER)
	key(KEY_ENTER)
	assert(GameManager.ready_potions.size() == 1 and GameManager.get_herb_count("kunyit") == 1)
	assert(GameManager.get_herb_count("asam_jawa") == 1)
	key(KEY_ESCAPE)
	assert(not k.visible and not GameManager.is_gameplay_blocked())
	for p in sim.get_node("Patients").get_children():
		p._diagnose()
	sim.get_node("Patients").get_child(1)._apply_selected_potion()
	key(KEY_R)
	assert(GameManager.ready_potions.is_empty())
	k._reference_patient_id = "patient_2"
	k._refresh_all()
	assert(k._required == ["anti_batuk"])
	key(KEY_L)
	assert(book._selected_case == "patient_2" and book._active_tab == 2)
	key(KEY_ESCAPE)
	sim.get_node("Patients").get_child(1)._diagnose()
	GameManager.register_patient_diagnosed("patient_2","Mbok Sari",["batuk_kabut","luka_ruam"])
	stock_all()
	await inspect()
	if display:
		for size in [Vector2i(1920,1080),Vector2i(2560,1440)]:
			tree.root.size = size
			await tree.create_timer(.4).timeout
			await inspect()
		tree.root.mode = Window.MODE_FULLSCREEN
		await tree.create_timer(.55).timeout
		await inspect()
		tree.root.mode = Window.MODE_WINDOWED
		tree.root.size = Vector2i(1280,720)
		await tree.create_timer(.5).timeout
	key(KEY_E)
	assert(k._filter == 1)
	pick("kunyit")
	assert(k._missing == ["anti_batuk"])
	for h in k._entries:
		assert("anti_batuk" in h.effect_tags)
	pick("jahe_merah")
	assert(k._entries.is_empty())
	key(KEY_E)
	for h in k._entries:
		assert("detoks" in h.effect_tags)
	key(KEY_E)
	mix(["daun_sirih","temulawak"])
	mix(["kunyit","asam_jawa"])
	mix(["temulawak","sambiloto"])
	mix(["biji_kecubung","jahe_merah"])
	await shot("toksik")
	var plague := GameManager.plague_meter
	ScoreManager.total_score = 150
	click(k._brew_btn)
	assert(ScoreManager.total_score == 100 and is_equal_approx(GameManager.plague_meter,plague+5))
	assert(GameManager.get_herb_count("biji_kecubung") == 4 and GameManager.ready_potions.is_empty())
	await bounds()
	mix(["biji_kecubung","jahe_merah","temulawak"])
	assert(not k._danger)
	await shot("penawar")
	key(KEY_ENTER)
	assert(GameManager.ready_potions[0].toxic_neutralized)
	for ids in [["jahe_merah","temulawak","bunga_melati"],["kunyit","asam_jawa"]]:
		mix(ids)
		click(k._brew_btn)
	assert(GameManager.ready_potions.size() == 3)
	mix(["kunyit","asam_jawa"])
	before = GameManager.herbal_inventory.duplicate()
	key(KEY_ENTER)
	assert(GameManager.ready_potions.size() == 3 and before == GameManager.herbal_inventory)
	assert(k._note.text.contains("penuh") and k._selected_slots.size() == 2)
	await bounds()
	k._show_bottle(1)
	await bounds()
	await shot("botol")
	k._detail.hide()
	assert(outcomes.size() == 5,str(outcomes))
	print("CAULDRON_ACTIONS_OK ",outcomes)


func chapter(n: int) -> void:
	GameManager.go_to_stage(n)
	await tree.scene_changed
	await tree.process_frame
	sim = tree.current_scene.get_node("Simulasi2D")
	if n in [1, 3, 4]:
		sim.dialogue.finish_lines()
	k = sim.get_node("AlchemyTableUI")
	book = sim.get_node("LontarUsadaUI")
	if sim.game_hud.is_submodal_open():
		sim.game_hud.close_active_submodal()
	GameManager.alchemy_from_station = true
	EventBus.alchemy_table_requested.emit()
	assert(k.visible and GameManager.is_plague_paused() and not GameManager.alchemy_from_station)
	key(KEY_R)
	assert(not k.visible and not GameManager.is_gameplay_blocked())
	key(KEY_R)
	assert(k.visible)
	if n > 1:
		assert(is_equal_approx(GameManager.plague_rate_multiplier,.25))
	else:
		assert(GameManager.is_plague_paused())
	key(KEY_TAB)
	key(KEY_I)
	assert(GameManager.modal_sources == ["cauldron"])
	await bounds()
	if n == 1:
		await shot("awal")
		if not display:
			text_combinations()
		await transactions()
	elif n != 4:
		for p in sim.get_node("Patients").get_children():
			p._diagnose()
	stock_all()
	await check_cases()
	if n == 4:
		for phase in [2,3]:
			k.close_alchemy()
			sim.simulate_break_boss_phase()
			key(KEY_R)
			assert(GameManager.boss_phase == phase)
			await check_cases()
	key(KEY_ESCAPE)
	assert(not GameManager.is_gameplay_blocked() and not GameManager.is_plague_paused())
	GameManager.complete_switch_character(GameManager.ActiveCharacter.BAHULA)
	key(KEY_R)
	assert(not k.visible)
	print("CAULDRON_CHAPTER_OK ",n)


func run() -> void:
	for n in range(1,5):
		await chapter(n)
	assert(recipes == 36,str(recipes))
	GameManager.go_to_main_menu()
	await tree.scene_changed
	while GameManager.returning_to_menu:
		await tree.process_frame
	await tree.create_timer(.55).timeout
	print("CAULDRON_GATE_PASSED ",recipes," recipes / ",checks," bounds")
	tree.current_scene._quit_game()
