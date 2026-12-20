extends Node
## Run in two processes via Test-Autosave.ps1. Never touch user progress.
const DIR := "res://.godot/quality_autosave/"
var tree: SceneTree


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	tree = get_tree()
	tree.current_scene = null
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	GameManager._checkpoint_path = DIR + "scratch.dat"
	run.call_deferred()


func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.has("--uji-save-write"):
		for chapter in range(1, 5):
			await write_stage(chapter)
		print("AUTOSAVE_WRITE_OK")
	elif args.has("--uji-save-read"):
		for chapter in range(1, 5):
			await read_stage(chapter)
		print("AUTOSAVE_READ_OK")
	elif args.has("--uji-save-regression"):
		await regression()
		print("AUTOSAVE_REGRESSION_OK")
	else:
		tree.quit(2)
		return
	GameManager._checkpoint_path = DIR + "scratch.dat"
	GameManager.go_to_main_menu()
	await tree.scene_changed
	while GameManager.returning_to_menu:
		await tree.process_frame
	await tree.create_timer(0.6).timeout
	tree.current_scene._quit_game()


func write_stage(chapter: int) -> void:
	GameManager._checkpoint_path = DIR + str(chapter) + ".dat"
	GameManager.go_to_stage(chapter)
	await tree.scene_changed
	await tree.process_frame
	var sim := tree.current_scene.get_node("Simulasi2D")
	if chapter in [1, 3, 4]:
		sim.dialogue.finish_lines()
	if chapter == 1:
		GameManager.add_herb("asam_jawa",2)
	sim.game_hud.alerts.record("Penanda uji","Bab %d" % chapter)
	var first := GameManager.read_checkpoint()
	assert(first.stage == chapter and first.progress.game.cured_patients == 0)
	var herb := sim.get_node("Herbs").get_child(0)
	herb.is_ready_to_harvest = false
	herb._respawn_timer = 57.0
	if chapter < 4:
		var patient := sim.get_node("Patients").get_child(0)
		patient._diagnose()
		if chapter == 1:
			assert(GameManager.brew_potion_into_pouch(["kunyit","asam_jawa"]).ok)
			patient._apply_selected_potion()
			assert(patient.is_cured)
			assert(GameManager.brew_potion_into_pouch(["kunyit","asam_jawa"]).ok)
		sim.get_node("Enemies").get_child(0).queue_free()
		sim.get_node("Enemies").get_child(1).current_hp = 7
	if chapter == 3:
		sim.get_node("Seals").get_child(0).take_seal_damage(999, Vector2.ZERO)
		sim.get_node("Seals").get_child(1).take_seal_damage(4, Vector2.ZERO)
	if chapter == 4:
		sim.simulate_break_boss_phase()
		sim.simulate_break_pillars()
		assert(GameManager.boss_phase == 2 and GameManager.boss_is_vulnerable)
	GameManager.complete_switch_character(GameManager.ActiveCharacter.BAHULA)
	GameManager.bahula_hp = 61
	GameManager.plague_meter = 38.25
	GameManager.tabib_node.position += Vector2(11, 8)
	GameManager.bahula_node.position += Vector2(-12, 14)
	await tree.process_frame
	await tree.process_frame
	assert(GameManager.read_checkpoint().progress.game.bahula_hp == 61)
	if chapter == 1:
		sim.dialogue.finish_lines()
		GameManager.plague_meter = 42.0
		await tree.create_timer(3.2).timeout
		assert(GameManager.read_checkpoint().progress.game.plague_meter >= 42.0)
	GameManager.plague_meter = 47.75
	GameManager.bahula_hp = 64
	# In the village, Bahula hands the pouch to Wira on the next physics tick.
	GameManager.add_herb_to_bahula_pouch("kunyit", 7)
	GameManager._notification(NOTIFICATION_WM_CLOSE_REQUEST)
	var saved := GameManager.read_checkpoint()
	assert(saved.progress.game.plague_meter == 47.75)
	assert(saved.progress.wira.position == GameManager.tabib_node.position)
	assert(saved.progress.bahula.position == GameManager.bahula_node.position)
	assert(saved.progress.score.total_score == ScoreManager.total_score)
	assert(saved.progress.game.bahula_expedition_pouch.kunyit == 7)
	assert(saved.progress.Herbs.size() == sim.get_node("Herbs").get_child_count())
	GameManager._checkpoint_path = DIR + "scratch.dat"
	print("WRITE_CHAPTER_OK ", chapter)


func read_stage(chapter: int) -> void:
	GameManager.go_to_main_menu()
	GameManager._checkpoint_path = DIR + str(chapter) + ".dat"
	await tree.scene_changed
	while GameManager.returning_to_menu:
		await tree.process_frame
	var menu = tree.current_scene
	var saved := GameManager.read_checkpoint()
	assert(saved.stage == chapter and saved.progress.game.plague_meter == 47.75)
	assert(menu._menu.size() == 7 and menu._menu[0].has_focus())
	menu._menu[0].pressed.emit()
	assert(menu._departing)
	await tree.create_timer(1.6).timeout
	check_mist_sound()
	assert(menu._background.scale.x > 1.2)
	await tree.scene_changed
	await tree.process_frame
	assert(tree.paused and GameManager.current_stage == chapter)
	var sim := tree.current_scene.get_node("Simulasi2D")
	assert(["Penanda uji","Bab %d" % chapter] in sim.game_hud.alerts.history)
	assert(GameManager.tabib_node.position == saved.progress.wira.position)
	assert(GameManager.bahula_node.position == saved.progress.bahula.position)
	assert(GameManager.active_character == GameManager.ActiveCharacter.BAHULA)
	assert(GameManager.bahula_hp == 64 and GameManager.bahula_expedition_pouch.kunyit == 7)
	assert(GameManager.plague_meter == 47.75 and ScoreManager.total_score == saved.progress.score.total_score)
	assert(not sim.get_node("Herbs").get_child(0).is_ready_to_harvest)
	assert(sim.get_node("Herbs").get_child(0)._respawn_timer > 0.0)
	if chapter < 4:
		assert(sim.get_node("Patients").get_child(0).is_diagnosed)
		assert(sim.get_node("Enemies").get_child_count() == saved.progress.Enemies.size())
		assert(sim.get_node("Enemies").get_child(0).current_hp == 7)
	if chapter == 1:
		assert(GameManager.cured_patients == 1 and sim.get_node("Patients").get_child(0).is_cured)
		assert(GameManager.ready_potions.size() == 1 and GameManager.get_herb_count("kunyit") == 0)
	if chapter == 3:
		assert(GameManager.deactivated_seals == 1 and not sim.get_node("Seals").get_child(0).is_active)
		assert(sim.get_node("Seals").get_child(1).current_hp == saved.progress.Seals.BatuSegel02.current_hp)
	if chapter == 4:
		assert(GameManager.boss_phase == 2 and GameManager.boss_is_vulnerable)
		assert(sim.get_node("CalonArangBoss").current_phase == 2 and sim._fog_barrier_open)
		assert(sim.get_node("Minions").get_child_count() == 1)
	while tree.paused:
		await tree.process_frame
	assert(not GameManager.is_gameplay_blocked())
	var book := sim.get_node("LontarUsadaUI")
	var stock: Dictionary = GameManager.herbal_inventory.duplicate()
	book.open_lontar()
	assert(book.visible and GameManager.is_plague_paused() and book._current_category == "stage")
	book.select_tab(1)
	assert(book._active_tab == 1)
	book.close_lontar()
	assert(not book.visible and not GameManager.is_gameplay_blocked())
	assert(GameManager.herbal_inventory == stock)
	print("READ_CHAPTER_OK ", chapter)
	GameManager._checkpoint_path = DIR + "scratch.dat"
	if chapter == 1:
		sim._on_retry_stage()
		await tree.scene_changed
		assert(GameManager.cured_patients == 0 and GameManager.get_herb_count("kunyit") == 2)
		assert(GameManager.read_checkpoint().progress.game.cured_patients == 0)
		print("RETRY_OK")


func check_mist_sound() -> void:
	var mist = GameManager.get_child(-1)
	assert(mist.DIVE == 2.55 and mist.REVEAL == 1.85)
	assert(mist._suction.playing and mist._suction.bus == &"SFX" and not mist._suction.stream_paused)


func load_from_menu() -> void:
	GameManager.go_to_main_menu()
	await tree.scene_changed
	while GameManager.returning_to_menu:
		await tree.process_frame
	tree.current_scene._menu[0].pressed.emit()
	await tree.scene_changed
	await tree.process_frame
	while tree.paused:
		await tree.process_frame


func regression() -> void:
	var path := DIR + "regression.dat"
	GameManager._checkpoint_path = path
	var original := GameManager.ProgressSave.read(DIR + "1.dat")
	var result := GameManager.ProgressSave.write(path, original)
	assert(result == OK)
	result = GameManager.ProgressSave.write(path, original)
	assert(result == OK)
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_32(45)
	file.close()
	assert(GameManager.read_checkpoint().progress.game.plague_meter == 47.75)
	print("RECOVERY_OK")
	file = FileAccess.open(path, FileAccess.WRITE)
	file.store_var({"stage": 1, "inventory":{"kunyit":11}, "discovered":{"kunyit":true}, "potions":[]})
	file.close()
	await load_from_menu()
	assert(GameManager.get_herb_count("kunyit") == 11)
	assert(GameManager.read_checkpoint().has("progress"))
	print("LEGACY_OK")
	GameManager.add_herb("kunyit", 3)
	GameManager.go_to_main_menu()
	await tree.create_timer(1.1).timeout
	check_mist_sound()
	await tree.scene_changed
	while GameManager.returning_to_menu:
		await tree.process_frame
	var menu = tree.current_scene
	assert(GameManager.read_checkpoint().progress.game.herbal_inventory.kunyit == 14)
	menu._menu[3].pressed.emit()
	assert(menu._side.page == "archive")
	menu._side.dismiss()
	menu._menu[4].pressed.emit()
	assert(menu._side.page == "settings")
	menu._menu[6].pressed.emit()
	assert(menu._right_drawer.visible and not menu._side.visible)
	menu._close_right_drawer()
	menu._menu[5].pressed.emit()
	await menu._credit_tween.finished
	assert(menu._credits.running and menu._music.playing)
	menu._credits._close.pressed.emit()
	await menu._credit_tween.finished
	assert(menu._credits == null and GameManager.read_checkpoint().progress.game.herbal_inventory.kunyit == 14)
	print("MENU_OK")
	menu._menu[1].pressed.emit()
	assert(menu._active_drawer_key == "replace" and not menu._departing)
	menu._back.pressed.emit()
	assert(GameManager.read_checkpoint().progress.game.herbal_inventory.kunyit == 14)
	menu._menu[1].pressed.emit()
	menu._right_drawer_body.get_child(-1).pressed.emit()
	await tree.create_timer(1.6).timeout
	check_mist_sound()
	while GameManager.cutscene == null:
		await tree.process_frame
	var prologue := GameManager.cutscene
	for clip in ["P-01.ogv", "P-02.ogv", "P-03.ogv"]:
		while prologue.next_button.disabled:
			await tree.process_frame
		await tree.process_frame
		assert(prologue.video.stream.resource_path.get_file() == clip)
		assert(prologue.video.is_playing() and not menu._music.playing)
		assert(GameManager.read_checkpoint().progress.game.herbal_inventory.kunyit == 14)
		var center := prologue.next_button.get_global_rect().get_center()
		for down in [true, false]:
			if clip == "P-01.ogv":
				var key := InputEventKey.new()
				key.keycode = KEY_E
				key.pressed = down
				tree.root.push_input(key, true)
			elif clip == "P-02.ogv":
				var click := InputEventMouseButton.new()
				click.button_index = MOUSE_BUTTON_LEFT
				click.position = center
				click.pressed = down
				tree.root.push_input(click, true)
			else:
				var touch := InputEventScreenTouch.new()
				touch.position = center
				touch.pressed = down
				tree.root.push_input(touch, true)
		assert(prologue.next_button.disabled)
		# A simultaneous finish must not skip the next clip.
		prologue.video.finished.emit()
	await tree.scene_changed
	await tree.process_frame
	assert(not is_instance_valid(prologue))
	print("PROLOGUE_SKIP_OK")
	while tree.paused:
		await tree.process_frame
	assert(GameManager.get_herb_count("kunyit") == 2)
	print("NEW_GAME_OK")
	GameManager.add_herb("kunyit", 9)
	GameManager.trigger_stage_clear_simulation()
	var points := ScoreManager.total_score
	await load_from_menu()
	assert(GameManager.stage_ended and ScoreManager.total_score == points)
	var hud := tree.current_scene.get_node("Simulasi2D/GameHUD")
	assert(hud._end_overlay.visible and hud._end_primary_action == "carry_stage_2")
	print("VICTORY_OK")
	hud._on_end_primary_pressed()
	await tree.scene_changed
	while GameManager.changing_chapter:
		await tree.process_frame
	assert(GameManager.current_stage == 2 and GameManager.last_load_was_carry_over)
	assert(GameManager.get_herb_count("kunyit") == 11)
	print("CARRY_OK")
	GameManager.add_plague(100.0)
	await load_from_menu()
	assert(GameManager.stage_ended and tree.current_scene.get_node("Simulasi2D/GameHUD")._end_overlay.visible)
	assert(not GameManager.read_checkpoint().progress.outcome.won)
	print("DEFEAT_OK")
