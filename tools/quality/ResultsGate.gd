extends Node
const DIR := "res://.godot/quality_results/"
var tree: SceneTree
var sim
var hud
var bag
var result
var display := false
var labels := 0
var n := 0

func _ready() -> void:
	if not OS.get_cmdline_user_args().has("--uji-results"):
		get_tree().quit(2)
		return
	tree = get_tree()
	tree.current_scene = null
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	display = DisplayServer.get_name()!="headless"
	GameManager._checkpoint_path = DIR+("display.dat" if display else "headless.dat")
	run.call_deferred()

func key(code: Key) -> void:
	for down in [true,false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = down
		tree.root.push_input(e,true)

func click(item: Control, code:=MOUSE_BUTTON_LEFT) -> void:
	for down in [true,false]:
		var e := InputEventMouseButton.new()
		e.position = item.get_global_rect().get_center()
		e.button_index = code
		e.pressed = down
		tree.root.push_input(e,true)

func bounds(parent: Control) -> void:
	for item in parent.get_children():
		if item is Label:
			var r: Rect2 = item.get_meta("bounds")
			assert(Rect2(Vector2.ZERO,parent.size).grow(.1).encloses(r),item.text)
			assert(item.size.y<=r.size.y+1 and item.get_line_count()<=item.get_visible_line_count(),item.text)
			labels += 1
		elif item is Control:
			bounds(item)

func shot(id: String) -> void:
	await tree.process_frame
	if display:
		await tree.create_timer(.28).timeout
		await RenderingServer.frame_post_draw
		assert(tree.root.get_texture().get_image().save_png(DIR+str(n)+"_"+id+".png")==OK)
	bounds(bag.screen if bag.visible else result.screen)

func bind_scene() -> void:
	await tree.process_frame
	sim = tree.current_scene.get_node("Simulasi2D")
	hud = sim.game_hud
	bag = hud._inventory_overlay
	result = hud._end_overlay
	if n in [1, 3, 4]:
		sim.dialogue.finish_lines()
	hud.close_active_submodal()
	await tree.process_frame
	assert(not GameManager.is_gameplay_blocked() and GameManager.current_stage==n)

func inventory() -> void:
	if n==1:
		key(KEY_I)
		assert(bag.entries.size()==2 and bag.total==4)
		await shot("starting")
		click(bag.actions.tab2)
		assert(bag.entries.is_empty() and not bag.actions.has("activate"))
		key(KEY_ESCAPE)
		assert(GameManager.brew_potion_into_pouch(["jahe_merah","kunyit"]).ok)
		assert(bag.matches(GameManager.ready_potions[0]).is_empty())
		sim.get_node("Patients").get_child(1)._diagnose()
		assert("Mbok Sari" in bag.matches(GameManager.ready_potions[0]))
		for herb in AlchemyDatabase.herbs_list:
			GameManager.herbal_inventory[herb.id] = 15
		for recipe in [["kunyit","daun_sirih"],["temulawak","jahe_merah","kunyit"]]:
			assert(GameManager.brew_potion_into_pouch(recipe).ok)
	key(KEY_I)
	assert(bag.visible and GameManager.is_plague_paused() and not hud._hud_surface.visible)
	var meter := GameManager.plague_meter
	await shot("herbs")
	if n==1:
		assert(bag.entries.size()==40)
		for i in bag.entries.size():
			bag.selected = i
			bag.render()
			bounds(bag.screen)
			if "toksik" in bag.entries[i].effect_tags:
				await shot("toxic")
		bag.act("next")
		assert(bag.selected==0)
		for i in bag.categories.size():
			click(bag.actions.nextcat)
			for herb in bag.entries:
				assert(bag.stock(herb)>0 and (bag.category==0 or herb.category==bag.categories[bag.category]))
		click(bag.actions.tab1)
		assert(bag.entries.is_empty())
		await shot("empty")
		GameManager.bahula_expedition_pouch["kunyit"] = 1
		bag.refresh()
		assert(bag.entries.size()==1)
		await shot("pouch")
		key(KEY_RIGHT)
		assert(bag.tab==2 and bag.entries.size()==3)
		click(bag.actions.pick0)
		key(KEY_ENTER)
		assert(GameManager.selected_potion_index==0)
		await shot("bottles")
		key(KEY_RIGHT)
		if display:
			for size in [Vector2i(1920,1080),Vector2i(2560,1440),Vector2i(1280,720)]:
				tree.root.size = size
				await tree.create_timer(.4).timeout
				await shot("herbs_"+str(size.x))
				click(bag.actions.tab2)
				assert(bag.tab==2)
				bounds(bag.screen)
				click(bag.actions.tab0)
				assert(tree.root.size==size)
	assert(meter==GameManager.plague_meter)
	key(KEY_L)
	assert(sim.lontar_ui.visible and not bag.visible)
	key(KEY_ESCAPE)
	assert(not GameManager.is_gameplay_blocked(),str(GameManager.modal_sources))
	key(KEY_I)
	key(KEY_R)
	assert(sim.alchemy_ui.visible and not bag.visible)
	key(KEY_ESCAPE)
	assert(not GameManager.is_gameplay_blocked())
	key(KEY_I)
	key(KEY_ESCAPE)
	assert(hud._hud_surface.visible and not GameManager.is_gameplay_blocked())

func report(win: bool) -> void:
	if win:
		if n==1:
			ScoreManager.total_score = 3650
			ScoreManager.cure_points = 1800
			ScoreManager.accuracy_bonus_points = 450
			ScoreManager.discovery_points = 900
			ScoreManager.streak_bonus_points = 500
		GameManager.trigger_stage_clear_simulation()
		if n == 4:
			var ending := GameManager.cutscene
			assert(ending != null and ending.video.stream.resource_path.ends_with("Ending.ogv"))
			GameManager.trigger_stage_clear_simulation()
			assert(GameManager.cutscene == ending and not result.started)
			await tree.process_frame
			key(KEY_E)
			while GameManager.cutscene != null:
				await tree.process_frame
			print("ENDING_ONCE_OK")
		else:
			assert(GameManager.cutscene == null)
	else:
		GameManager.add_plague(100.)
		if n==1:
			await tree.process_frame
			assert(not hud.visible and not result.started)
			sim.dialogue.finish_lines()
	await tree.process_frame
	await tree.process_frame
	assert(GameManager.cutscene == null and not tree.paused)
	assert(hud.visible and result.visible and result.started and result.won==win)
	assert(result.duration==(3. if win else 2.))
	if n==1:
		await tree.create_timer(result.duration+.1).timeout
	elif n==2:
		click(result.actions.primary)
	else:
		key(KEY_ENTER)
	assert(result.elapsed==result.duration and not GameManager.changing_chapter and GameManager.current_stage==n)
	assert(result.number.text==hud._format_score_number(ScoreManager.total_score))
	assert(result.actions.has("secondary")== (win or n>1))
	assert(result.music.playing and result.music.stream.loop)
	await shot("win" if win else "lost")
	if display and n==1 and win:
		for size in [Vector2i(1920,1080),Vector2i(2560,1440),Vector2i(1280,720)]:
			tree.root.size = size
			await tree.create_timer(.4).timeout
			assert(tree.root.size==size)
			await shot("win_"+str(size.x))
			click(result.actions.detail)
			assert(result.details)
			bounds(result.screen)
			click(result.actions.close)
			assert(not result.details)
			print("RESULTS_SIZE_OK ",tree.root.size)
	click(result.actions.detail)
	assert(result.details)
	await shot("detail" if win else "failure")
	key(KEY_ESCAPE)
	assert(not result.details and result.elapsed==result.duration)
	if win and n==4:
		click(result.actions.primary)
		assert(hud._epilog_overlay.visible and not result.visible)
		for i in hud.EPILOG_PAGES.size():
			hud._on_epilog_next_pressed()
		assert(result.visible and not hud._epilog_overlay.visible)

func run() -> void:
	GameManager.go_to_stage(1)
	await tree.scene_changed
	for stage in range(1,5):
		n = stage
		await bind_scene()
		if n>1:
			assert(GameManager.last_load_was_carry_over and GameManager.ready_potions.size()==3)
		await inventory()
		await report(true)
		if n<4:
			click(result.actions.primary)
			assert(GameManager.changing_chapter)
			if n == 3:
				while GameManager.cutscene == null:
					await tree.process_frame
				var film := GameManager.cutscene
				assert(film.video.stream.resource_path.ends_with("Stage04.ogv"))
				assert(GameManager.current_stage == 3 and tree.paused)
				GameManager.advance_chapter(4)
				assert(GameManager.cutscene == film)
				await tree.process_frame
				click(film.next_button)
				assert(film.next_button.disabled)
				print("STAGE4_TRANSITION_OK")
			await tree.scene_changed
			while GameManager.changing_chapter:
				await tree.process_frame
			assert(not tree.paused)
	for stage in range(4,0,-1):
		n = stage
		if n==4:
			GameManager.go_to_stage(4)
		await tree.scene_changed
		await bind_scene()
		await report(false)
		print("RESULTS_CHAPTER_OK ",n)
		if n>1:
			click(result.actions.secondary)
		else:
			click(result.actions.primary)
	await tree.scene_changed
	await bind_scene()
	assert(not GameManager.stage_ended)
	GameManager.trigger_stage_clear_simulation()
	await tree.process_frame
	key(KEY_ENTER)
	click(result.actions.menu)
	await tree.scene_changed
	while GameManager.returning_to_menu:
		await tree.process_frame
	await tree.create_timer(.6).timeout
	print("RESULTS_GATE_PASSED ",labels)
	tree.current_scene._quit_game()
