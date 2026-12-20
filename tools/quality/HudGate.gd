extends Node
const DIR := "res://.godot/quality_hud/"
var tree: SceneTree
var sim
var hud
var desk
var display := false
var labels := 0
var n := 0

func _ready() -> void:
	if not OS.get_cmdline_user_args().has("--uji-hud"):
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
		await tree.create_timer(.35).timeout
		await RenderingServer.frame_post_draw
		assert(tree.root.get_texture().get_image().save_png(DIR+str(n)+"_"+id+".png")==OK)
	bounds(desk.screen)
	bounds(hud.alerts)

func chapter() -> void:
	GameManager.go_to_stage(n)
	await tree.scene_changed
	await tree.process_frame
	sim = tree.current_scene.get_node("Simulasi2D")
	hud = sim.game_hud
	desk = hud.desk
	if n in [1, 3, 4]:
		sim.dialogue.finish_lines()
	hud.close_active_submodal()
	await tree.process_frame
	assert(not GameManager.is_gameplay_blocked())
	var mini = hud._minimap_control
	assert(mini.size.x==mini.size.y and mini.size.x>=170,str(mini.size))
	assert(mini._to_mini(mini.center).distance_to(mini.size*.5)<.1)
	assert(mini.size.x/mini.factor < mini.map_size.x*.25)
	if n==1:
		for id in ["temulawak","temulawak","jahe_merah","jahe_merah","jahe_merah"]:
			GameManager.add_herb(id,2)
		assert(hud.alerts.stack.size()==2 and hud.alerts.stack[0].amount==6)
		for id in ["kunyit","daun_sirih"]:
			GameManager.add_herb(id)
		assert(hud.alerts.stack.size()==3)
		GameManager.add_plague(80.)
		assert(hud.alerts.critical)
		hud.alerts.record("Uji riwayat","Petunjuk perjalanan yang panjang. ".repeat(35))
	if n==4:
		for herb in AlchemyDatabase.herbs_list:
			GameManager.herbal_inventory[herb.id] = 20
		hud._refresh_inventory()
		await tree.process_frame
		await tree.process_frame
	await shot("hud")
	for chip in hud._herbs_flow.get_children():
		assert(chip.get_global_rect().end.y<=tree.root.get_visible_rect().size.y)
	click(mini)
	assert(desk.page=="map" and GameManager.is_plague_paused(),str(GameManager.modal_sources))
	var at := GameManager.plague_meter
	await shot("map")
	var view = desk.map_view
	assert(view.full and view.factor*mini.map_size.y<=view.size.y+.1)
	click(view,MOUSE_BUTTON_WHEEL_UP)
	assert(view.zoom_level>1.)
	var center: Vector2 = view.center
	view.pan(Vector2(23,12))
	assert(center!=view.center)
	click(desk.actions.filterherbs)
	assert(not view.filters.herbs)
	key(KEY_F)
	assert(view.center==mini.active().global_position)
	if n==1:
		await shot("focus")
	click(desk.actions.reset)
	assert(view.zoom_level==1 and GameManager.plague_meter==at)
	key(KEY_M)
	assert(not GameManager.is_gameplay_blocked())
	key(KEY_J)
	assert(desk.page=="journal")
	await shot("objective")
	click(desk.actions.tab1)
	bounds(desk.screen)
	if n<4:
		assert(not desk.actions.has("brew"))
		key(KEY_ESCAPE)
		for p in sim.get_node("Patients").get_children():
			p._diagnose()
		key(KEY_J)
		desk.act("tab1")
		for i in desk.Data.records().size():
			desk.act("select"+str(i))
			bounds(desk.screen)
		await shot("patients")
		key(KEY_L)
		assert(sim.lontar_ui.visible and not desk.visible)
		key(KEY_ESCAPE)
		key(KEY_J)
		desk.act("tab1")
		key(KEY_R)
		assert(sim.alchemy_ui.visible and not desk.visible)
		key(KEY_ESCAPE)
		key(KEY_J)
	desk.act("tab2")
	await shot("history")
	for i in ceili(hud.alerts.history.size()/3.):
		desk.act("next")
		bounds(desk.screen)
	key(KEY_ESCAPE)
	assert(not GameManager.is_gameplay_blocked())
	click(hud._menu_toggle_btn)
	assert(desk.visible and desk.page=="pause")
	assert(not desk.actions.has("chapters"), "Pindah Bab harus dihapus dari menu jeda Esc")
	assert(desk.actions.has("retry") and desk.actions.has("menu"))
	desk.act("chapters")
	assert(desk.page=="pause")
	await shot("pause")
	desk.act("settings")
	for i in 4:
		desk.act("tab"+str(i))
		bounds(desk.screen)
		if i==0:
			click(desk.actions.sfx)
			assert(desk.prefs.read("sfx")==50.)
			desk.prefs.change("sfx",100.)
		if i==1:
			await shot("settings")
			desk.act("preset3")
			assert(hud._stage3d_ctrl.get_camera_state().preset==3)
			desk.act("preset2")
			assert(hud._stage3d_ctrl.get_camera_state().preset==2)
	desk.act("speed2")
	assert(desk.setting("speed")==2)
	desk.act("speed1")
	desk.act("tab2")
	desk.act("minimap")
	assert(not hud._mini_panel.visible)
	desk.act("minimap")
	desk.act("guide")
	bounds(desk.screen)
	desk.act("retry")
	assert(desk.page=="confirm")
	key(KEY_ESCAPE)
	assert(desk.page=="pause")
	key(KEY_ESCAPE)
	assert(not GameManager.is_gameplay_blocked())
	key(KEY_I)
	assert(hud._inventory_overlay.visible)
	key(KEY_ESCAPE)
	if n==3:
		key(KEY_G)
		assert(hud._seal_detail_overlay.visible)
		key(KEY_ESCAPE)
	assert(not GameManager.is_gameplay_blocked())
	key(KEY_M)
	assert(desk.page=="map")
	if display and n==1:
		for size in [Vector2i(1920,1080),Vector2i(2560,1440),Vector2i(1280,720)]:
			tree.root.size=size
			await tree.create_timer(.4).timeout
			for screen in ["pause","guide","settings","journal","map"]:
				desk.navigate(screen)
				await tree.process_frame
				bounds(desk.screen)
				assert(Rect2(Vector2.ZERO,tree.root.get_visible_rect().size).grow(1.).encloses(desk.screen.get_global_rect()))
			print("HUD_SIZE_OK ",tree.root.size)
	key(KEY_ESCAPE)
	assert(not GameManager.is_gameplay_blocked())
	GameManager.complete_switch_character(GameManager.ActiveCharacter.BAHULA)
	if n==1:
		await tree.process_frame
		await tree.process_frame
		sim.dialogue.finish_lines()
	assert(mini.active()==GameManager.bahula_node)
	print("HUD_CHAPTER_OK ",n)

func run() -> void:
	for chapter_id in range(1,5):
		n = chapter_id
		await chapter()
	GameManager.go_to_main_menu()
	await tree.scene_changed
	while GameManager.returning_to_menu:
		await tree.process_frame
	await tree.create_timer(.6).timeout
	print("HUD_GATE_PASSED ",labels)
	tree.current_scene._quit_game()
