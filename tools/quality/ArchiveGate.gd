extends "res://tools/quality/PanelsGate.gd"

var book
var display: bool
var checked := 0


func _capture(title: String) -> void:
	if not display:
		return
	await tree.create_timer(.32).timeout
	await RenderingServer.frame_post_draw
	tree.root.get_texture().get_image().save_png(OUT+title+".png")


func _bounds() -> void:
	await tree.process_frame
	await tree.process_frame
	var safe: Rect2 = panel.get_global_rect().grow(-12)
	assert(tree.root.get_visible_rect().encloses(safe))
	assert(menu._music.playing and menu._music.get_stream_playback() == music)
	assert(menu._navigation.visible and not menu._right_drawer.visible)
	for b in panel.rows:
		assert(safe.encloses(b.get_global_rect()),b.text)
	for l in panel._body.find_children("*","Label",true,false):
		if not l.is_visible_in_tree():
			continue
		var rect: Rect2 = l.get_global_rect()
		if book.detail >= 0 and book.scroll.is_ancestor_of(l):
			var area: Rect2 = book.scroll.get_global_rect()
			assert(safe.encloses(area) and book.scroll.clip_contents)
			assert(rect.position.x >= area.position.x-1 and rect.end.x <= area.end.x+1,l.text)
			assert(book.content.get_global_rect().grow(1).encloses(rect),l.text)
			assert(l.get_line_count()*l.get_line_height() <= l.size.y + 1, l.text)
		else:
			assert(safe.encloses(rect),l.text)
			if l.get_parent() is Button and l.get_parent() in book.items:
				assert(l.get_parent().get_global_rect().grow(1).encloses(rect),l.text)
		assert(not "�" in l.text)
	if book.detail >= 0:
		book.scroll.scroll_vertical = 10000
		await tree.process_frame
		assert(book.content.get_global_rect().end.y <= book.scroll.get_global_rect().end.y+2)
		book.scroll.scroll_vertical = 0
		checked += 1


func _check_recipes() -> void:
	var cases := {}
	for entry in book.Cases.ALL:
		assert(not cases.has(entry.id))
		cases[entry.id] = entry
	var count := 0
	for chapter in range(1,5):
		var available: Array = GameManager.STAGE_STARTER_HERBS[chapter].keys()
		var patients := {}
		var path: String = ["","Stage01_DesaGirah","Stage02_HutanSendang","Stage03_PedepokanGirah","Stage04_AltarDurga"][chapter]
		var scene := load("res://scenes/stages/"+path+".tscn") as PackedScene
		var state := scene.get_state()
		for i in state.get_node_count():
			var props := {}
			for j in state.get_node_property_count(i):
				var key := state.get_node_property_name(i,j)
				if key in [&"herb_id",&"patient_id",&"patient_name",&"initial_symptoms"]:
					props[key] = state.get_node_property_value(i,j)
			if props.has("herb_id"):
				available.append(props.herb_id)
			if props.has("patient_id"):
				patients[props.patient_id] = [props.patient_name,Array(props.initial_symptoms)]
		if chapter == 4:
			for phase in load("res://scripts/stages/Stage04_AltarDurga.gd").BOSS_PHASES:
				patients["phase_%d" % phase.phase] = ["Fase %d · %s" % [phase.phase,phase.name],phase.symptoms]
		for id in patients:
			var entry: Dictionary = cases[id]
			assert(entry.chapter == chapter and entry.name == patients[id][0])
			assert(entry.symptoms == patients[id][1],id)
			assert(entry.options.size() == 2)
			for ids in entry.options:
				assert(ids.size() in [2,3])
				for herb in ids:
					assert(available.has(herb) and AlchemyDatabase.herbs_by_id.has(herb),id+" "+herb)
				var result := AlchemyDatabase.evaluate_potion(ids,patients[id][1])
				assert(result.status == "PERFECT" and result.remaining_symptoms.is_empty(),id+" "+str(ids))
				assert(result.matched_tags == book.Cases.effects(entry) and result.matched_tags.size() >= 2)
				count += 1
			cases.erase(id)
	assert(cases.is_empty() and count == 36)
	print("FULL_DIAGNOSIS_RECIPES_OK ",count)


func _check_content(t: int, i: int) -> void:
	if t == 0 or (t == 2 and i < book.GUIDES.size()):
		return
	var labels := []
	for child in book.content.get_children():
		if child is Label:
			labels.append(child.text)
	var page := "\n".join(labels)
	var found := false
	for entry in book.Cases.ALL:
		if t == 1 and not book.entries[i].id in entry.symptoms:
			continue
		if t == 2 and book.entries[i] != book.Cases.title(entry):
			continue
		assert(page.contains(book.Cases.title(entry)))
		assert(page.contains(book._tags(book.Cases.effects(entry))))
		assert(page.contains(book.Cases.formula(entry.options[0])))
		if t == 2:
			assert(page.contains(book.Cases.formula(entry.options[1])))
		found = true
	assert(found)


func _inspect() -> void:
	for t in 3:
		_click(book.tabs[t])
		var total: int = [40,12,21][t]
		assert(book.entries.size() == total)
		var i := 0
		while i < total:
			await _bounds()
			if tree.root.size.x == 1280:
				await _capture("archive_%d_%02d" % [t,i])
			for j in book.items.size():
				if t == 0:
					assert(book.items[j].accessibility_name == AlchemyDatabase.herbs_list[i].name)
					assert(book.items[j].get_child(0).texture is AtlasTexture)
				_click(book.items[j])
				assert(book.detail == i)
				await _bounds()
				_check_content(t,i)
				if tree.root.size.x == 1280 and i in [0,1,4,14,20,38,39]:
					await _capture("entry_%d_%02d" % [t,i])
				_key(KEY_ESCAPE)
				assert(book.detail == -1 and book.first+j == i)
				assert(book.items[j].has_focus())
				i += 1
			if i < total:
				_click(book.arrows[1])
		print("ARCHIVE_ENTRIES_OK ",t," ",total," ",tree.root.size)


func run() -> void:
	display = DisplayServer.get_name() != "headless"
	GameManager.go_to_main_menu()
	await tree.scene_changed
	menu = tree.current_scene
	panel = menu._side
	book = panel.archive
	_check_recipes()
	await tree.create_timer(.35).timeout
	music = menu._music.get_stream_playback()
	var inventory: Dictionary = GameManager.herbal_inventory.duplicate(true)
	var paused := GameManager.is_plague_paused()
	_click(menu._menu[3])
	await tree.create_timer(.36).timeout
	assert(panel.page == "archive" and book.Plates.IDS.size() == 40)
	for id in AlchemyDatabase.herbs_by_id:
		assert(book.Plates.IDS.count(id) == 1)
	await _inspect()
	_click(book.tabs[0])
	for i in 7:
		_click(book.filters[1])
		await _bounds()
		assert(book.category == (i+1)%7)
		for h in book.entries:
			assert(book.category == 0 or (book.category == 6 and "toksik" in h.effect_tags) or h.category == book.CATEGORIES[book.category])
	_click(book.items[0])
	_key(KEY_PAGEUP)
	assert(book.detail == 39)
	_key(KEY_PAGEDOWN)
	assert(book.detail == 0)
	_click(panel.rows[0])
	assert(book.detail == -1)
	_key(KEY_TAB)
	assert(menu._menu[3].has_focus())
	_key(KEY_TAB)
	assert(book.items[0].has_focus())
	_key(KEY_RIGHT)
	_key(KEY_ENTER)
	assert(book.detail == 1)
	_click(panel._close)
	assert(panel.page.is_empty())
	_click(menu._menu[3])
	if display:
		for resolution in [Vector2i(1920,1080),Vector2i(2560,1440)]:
			tree.root.size = resolution
			await tree.create_timer(.4).timeout
			await _inspect()
		tree.root.mode = Window.MODE_FULLSCREEN
		await tree.create_timer(.5).timeout
		assert(tree.root.mode == Window.MODE_FULLSCREEN)
		await _inspect()
	_click(menu._menu[2])
	assert(panel.page == "guide")
	_click(menu._menu[3])
	_click(menu._menu[4])
	assert(panel.page == "settings")
	assert(inventory == GameManager.herbal_inventory and paused == GameManager.is_plague_paused())
	assert(not FileAccess.file_exists(GameManager._checkpoint_path))
	music = null
	await tree.create_timer(1.0).timeout
	assert(checked == (292 if display else 73))
	print("ARCHIVE_GATE_PASSED ",checked)
	menu._quit_game()
