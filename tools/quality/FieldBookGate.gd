extends Node

const DIR := "res://.godot/quality_field/"
var tree: SceneTree
var book
var kettle
var sim
var display := false
var checks := 0


func _ready() -> void:
	if not OS.get_cmdline_user_args().has("--uji-field-book"):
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
		await tree.create_timer(.35).timeout
		await RenderingServer.frame_post_draw
		var frame := tree.root.get_texture().get_image()
		frame.save_png(DIR+label+".png")
		print("SHOT ",label," ",frame.get_size())


func contents() -> String:
	var words := PackedStringArray()
	for node in book._body.find_children("*","Label",true,false):
		words.append(node.text)
	return " ".join(words)


func bounds() -> void:
	await tree.process_frame
	await tree.process_frame
	await tree.process_frame
	assert(GameManager.is_plague_paused() and GameManager.is_gameplay_blocked())
	var safe: Rect2 = book._panel.get_global_rect().grow(-6)
	assert(tree.root.get_visible_rect().encloses(safe))
	var viewport: Rect2 = book._scroll.get_global_rect()
	assert(safe.encloses(viewport) and book._scroll.clip_contents)
	for node in book._panel.find_children("*","Control",true,false):
		if not node.is_visible_in_tree() or not (node is Label or node is Button or node is TextureRect):
			continue
		var rect: Rect2 = node.get_global_rect()
		var desc: String = node.text if node is Label or node is Button else "art"
		assert("�" not in desc,desc)
		if book._body.is_ancestor_of(node):
			assert(book._body.get_global_rect().grow(2).encloses(rect),desc)
			assert(rect.position.x >= viewport.position.x-1 and rect.end.x <= viewport.end.x+1,desc)
		else:
			assert(safe.encloses(rect),desc)
		if node.get_parent() is Button:
			assert(node.get_parent().get_global_rect().grow(1).encloses(rect),desc)
		if node is Label:
			assert(node.size.y >= node.get_line_count()*node.get_line_height()-1,desc)
	book._scroll.scroll_vertical = 10000
	await tree.process_frame
	assert(book._body.get_global_rect().end.y <= viewport.end.y+2)
	book._scroll.scroll_vertical = 0
	checks += 1


func inspect_all() -> void:
	for filter in book.Data.FILTERS:
		book._current_category = filter
		book.select_tab(0)
		await bounds()
		if filter == "all":
			assert(book._entries.size() == 40)
			for i in 40:
				book._choose(i)
				await bounds()
	book._current_category = "stage"
	for tab in [1,2,3]:
		book.select_tab(tab)
		for i in book._entries.size():
			book._choose(i)
			await bounds()
	print("FIELD_BOUNDS_OK ",tree.root.size," ",checks)


func handoff() -> void:
	var old: Dictionary = GameManager.herbal_inventory.duplicate()
	var level := GameManager.plague_meter
	key(KEY_L)
	assert(book.visible and "lontar" in GameManager.modal_sources)
	await tree.create_timer(.33).timeout
	key(KEY_SPACE)
	key(KEY_I)
	key(KEY_M)
	assert(GameManager.plague_meter == level and GameManager.modal_sources == ["lontar"])
	key(KEY_R)
	assert(not book.visible and kettle.visible)
	assert(GameManager.modal_sources == ["cauldron"])
	var btn = kettle._pouch_vbox.get_child(0)
	btn.pressed.emit()
	var chosen: Array = kettle._selected_slots.duplicate()
	assert(chosen.size() == 1)
	for code in [KEY_ESCAPE,KEY_R,KEY_L]:
		if code == KEY_ESCAPE:
			kettle.open_lontar_requested.emit()
		else:
			key(KEY_L)
		assert(kettle.visible and book.visible and GameManager.is_plague_paused())
		key(code)
		assert(not book.visible and kettle.visible and kettle._selected_slots == chosen)
		assert(GameManager.modal_sources == ["cauldron"])
		if GameManager.current_stage > 1:
			assert(is_equal_approx(GameManager.plague_rate_multiplier,.25))
	key(KEY_ESCAPE)
	assert(not GameManager.is_gameplay_blocked() and not GameManager.is_plague_paused())
	assert(old == GameManager.herbal_inventory)
	print("FIELD_HANDOFF_OK ",GameManager.current_stage)


func check_open_recipes() -> void:
	book.select_tab(2)
	for i in book._records.size():
		var r: Dictionary = book._records[i]
		book._choose(i)
		await bounds()
		if r.known and not r.done:
			assert(contents().contains(book.Data.effects(r.symptoms)))
			for ids in r.options:
				var result := AlchemyDatabase.evaluate_potion(ids,r.symptoms)
				assert(result.status in ["PERFECT","GOOD"] and result.remaining_symptoms.is_empty())
				assert(contents().contains(book.Data.missing(ids)))
		elif not r.known:
			assert(r.options.is_empty() and not contents().contains("Gejala aktif"))


func chapter(n: int) -> void:
	GameManager.go_to_stage(n)
	await tree.scene_changed
	await tree.process_frame
	sim = tree.current_scene.get_node("Simulasi2D")
	if n in [1, 3, 4]:
		sim.dialogue.finish_lines()
	book = sim.get_node("LontarUsadaUI")
	kettle = sim.get_node("AlchemyTableUI")
	if n == 3:
		sim.game_hud.open_seal_detail_modal()
	if sim.game_hud.is_submodal_open():
		var previous: Array = GameManager.modal_sources.duplicate()
		key(KEY_L)
		assert(book.visible)
		key(KEY_ESCAPE)
		assert(GameManager.modal_sources == previous and sim.game_hud.is_submodal_open())
		sim.game_hud.close_active_submodal()
	await handoff()
	sim.game_hud.lontar_button_pressed.emit()
	assert(book.visible)
	assert(book._entries.size() == [0,13,33,33,16][n])
	for h in book._entries:
		assert(n in PackedInt32Array(h.stages))
	await bounds()
	if n == 1:
		await shot("herbal")
		click(book._tabs[2])
		assert(book._active_tab == 2)
		click(book._items[1])
		assert(book._records[1].options.is_empty() and not contents().contains("Pelega Napas"))
		await shot("locked")
		var saved: Dictionary = GameManager.herbal_inventory.duplicate()
		GameManager.herbal_inventory.clear()
		book._current_category = "owned"
		book.select_tab(0)
		await bounds()
		assert(book._entries.is_empty())
		GameManager.herbal_inventory = saved
		book._current_category = "stage"
		assert(book.Data.missing(["daun_sirih","kunyit"]).contains("Kurang"))
		assert(book.Data.missing(["daun_sirih","asam_jawa"]).contains("Asam Jawa"))
		assert(book.Data.missing(["kunyit","jahe_merah"]) == "Siap diracik")
	book.close_lontar()
	if n != 4:
		for p in sim.get_node("Patients").get_children():
			p._diagnose()
		book.open_lontar(3)
		for r in book._records:
			assert(r.known and r.options.size() == 2)
		await check_open_recipes()
		book.select_tab(3)
		if n == 1:
			click(book._items[1])
			await bounds()
			assert(contents().contains("Pelega Napas") and contents().contains("Antiseptik Luka"))
			await shot("patients")
			key(KEY_ENTER)
			await bounds()
			assert(book._active_tab == 2 and contents().contains("Kurang"))
			await shot("recipes")
			book.select_tab(1)
			await shot("symptoms")
			await inspect_all()
			if display:
				for size in [Vector2i(1920,1080),Vector2i(2560,1440)]:
					tree.root.size = size
					await tree.create_timer(.45).timeout
					await inspect_all()
					await shot("patients_%d" % size.x)
				tree.root.mode = Window.MODE_FULLSCREEN
				await tree.create_timer(.5).timeout
				await inspect_all()
				await shot("fullscreen")
				tree.root.mode = Window.MODE_WINDOWED
				tree.root.size = Vector2i(1280,720)
				await tree.create_timer(.5).timeout
			book.close_lontar()
			var p = sim.get_node("Patients").get_child(1)
			GameManager.add_herb("asam_jawa")
			assert(GameManager.brew_potion_into_pouch(["kunyit","asam_jawa"]).ok)
			p._apply_selected_potion()
			book.open_lontar(3)
			book._choose(1)
			assert(contents().contains("Pulih sebagian") and not contents().contains("Antiseptik Luka"))
			await shot("partial")
			await check_open_recipes()
			book.close_lontar()
			GameManager.add_herb("jahe_merah")
			assert(GameManager.brew_potion_into_pouch(["jahe_merah","kunyit"]).ok)
			p._apply_selected_potion()
			book.open_lontar(3)
			book._choose(1)
			assert(contents().contains("Sembuh"))
	else:
		book.open_lontar(3)
		assert(book._records[0].known and not book._records[1].known)
		await shot("boss")
		await check_open_recipes()
		for phase in [2,3]:
			book.close_lontar()
			sim.simulate_break_boss_phase()
			book.open_lontar(3)
			assert(book._records[phase-2].done and book._records[phase-1].known)
			assert(book._selected == phase-1)
			await bounds()
			await check_open_recipes()
			print("FIELD_PHASE_OK ",phase)
	if n > 1:
		for tab in [2,3]:
			book.select_tab(tab)
			for i in book._entries.size():
				book._choose(i)
				await bounds()
	click(book._close)
	assert(not book.visible and not GameManager.is_gameplay_blocked())
	GameManager.complete_switch_character(GameManager.ActiveCharacter.BAHULA)
	book.open_lontar()
	key(KEY_R)
	assert(book.visible and not kettle.visible)
	book.close_lontar()
	print("FIELD_CHAPTER_OK ",n)


func run() -> void:
	for n in range(1,5):
		await chapter(n)
	GameManager.go_to_main_menu()
	await tree.scene_changed
	while GameManager.returning_to_menu:
		await tree.process_frame
	await tree.create_timer(.55).timeout
	print("FIELD_BOOK_GATE_PASSED ",checks)
	tree.current_scene._quit_game()
