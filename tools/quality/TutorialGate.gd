extends Node

const DIR := "res://.godot/quality_tutorial/"
const Steps = preload("res://scripts/tutorial/TutorialSteps.gd")
const ProgressSave = preload("res://autoload/ProgressSave.gd")

var tree: SceneTree
var display: bool = false
var save_path: String = DIR + "test_save.dat"


func _ready() -> void:
	tree = get_tree()
	if not OS.get_cmdline_user_args().has("--uji-tutorial"):
		tree.quit(2)
		return
	display = DisplayServer.get_name() != "headless"
	tree.current_scene = null
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	GameManager._checkpoint_path = save_path
	run.call_deferred()


func _frames(count: int = 3) -> void:
	for _i in count:
		await tree.process_frame


func _capture(filename: String) -> void:
	if not display:
		return
	await tree.create_timer(0.32).timeout
	await RenderingServer.frame_post_draw
	var img: Image = tree.root.get_texture().get_image()
	assert(img != null and not img.is_empty(), "Empty screenshot: " + filename)
	var err := img.save_png(ProjectSettings.globalize_path(DIR + filename))
	assert(err == OK, "Failed saving screenshot %s: %s" % [filename, error_string(err)])


func _finish_dialogue_speech(sim: Node) -> void:
	var guard := 0
	while sim.dialogue != null and String(sim.dialogue.mode) == "speech" and guard < 12:
		sim.dialogue.finish_lines()
		guard += 1
		await _frames(2)


func _load_new_game_stage1() -> Array:
	var packed := load(GameManager.STAGE_SCENES[1]) as PackedScene
	assert(packed != null, "Stage 1 packed scene missing")
	var err := GameManager.start_journey(packed, {})
	assert(err == OK, "start_journey failed: %s" % error_string(err))
	await tree.scene_changed
	await _frames(5)
	var stage3d := tree.current_scene
	var sim := stage3d.get_node("Simulasi2D")
	var tm := sim.get("tutorial_manager") as Node
	assert(tm != null, "TutorialManager missing on Stage 1")
	return [stage3d, sim, tm]


func _load_from_checkpoint(cp: Dictionary) -> Array:
	var packed := load(GameManager.STAGE_SCENES[1]) as PackedScene
	var err := GameManager.start_journey(packed, cp)
	assert(err == OK, "start_journey restore failed: %s" % error_string(err))
	await tree.scene_changed
	await _frames(5)
	var stage3d := tree.current_scene
	var sim := stage3d.get_node("Simulasi2D")
	var tm := sim.get("tutorial_manager") as Node
	assert(tm != null, "TutorialManager missing on restore")
	return [stage3d, sim, tm]


func _find_sari(sim: Node) -> Node2D:
	return sim.patients_container.get_node(Steps.MBOK_SARI_NODE) as Node2D


func _move_wira_to_sari(stage3d: Node, sim: Node, sari: Node2D, offset: Vector2) -> void:
	sim.player_tabib.global_position = sari.global_position + offset
	if "proxy_cam_2d" in stage3d and is_instance_valid(stage3d.proxy_cam_2d):
		stage3d.proxy_cam_2d.global_position = sari.global_position + Vector2(0.0, -35.0)
	if stage3d.has_method("_update_camera_3d"):
		stage3d._update_camera_3d(1.0)
	await _frames(4)


func _assert_panel_inside_vp(panel: Control, label: String) -> void:
	if panel == null or not panel.visible:
		return
	var vp := panel.get_viewport().get_visible_rect().size
	var r := panel.get_global_rect()
	assert(r.position.x >= -1.0 and r.position.y >= -1.0, "%s left/top clipped: %s in %s" % [label, str(r), str(vp)])
	assert(r.end.x <= vp.x + 1.0 and r.end.y <= vp.y + 1.0, "%s right/bottom clipped: %s in %s" % [label, str(r), str(vp)])


func _pick_herb_in_cauldron(alc: Node, herb_id: String) -> void:
	var entries: Array = alc.get("_entries")
	for i in entries.size():
		if String(entries[i].get("id", "")) == herb_id:
			var page_i: int = int(floor(float(i) / 9.0))
			alc.set("_page", page_i)
			alc.call("_refresh_pouch")
			var slot_i := i - page_i * 9
			alc.call("_pick", slot_i)
			return
	assert(false, "Herb not found in cauldron entries: " + herb_id)


func _clear_save_files() -> void:
	for p in [save_path, save_path + ".bak", save_path + ".tmp"]:
		var gp := ProjectSettings.globalize_path(p)
		if FileAccess.file_exists(gp):
			DirAccess.remove_absolute(gp)


func run() -> void:
	_clear_save_files()

	# =========================================================
	# 1. FUNCTIONAL & MAIN FLOW + SCREENSHOTS 01–08
	# =========================================================
	var ctx := await _load_new_game_stage1()
	var stage3d = ctx[0]
	var sim = ctx[1]
	var tm = ctx[2]
	var ov = tm.overlay
	var sari := _find_sari(sim)

	# New game starts WAIT_INTRO while intro dialogue runs
	assert(bool(GameManager.tutorial_state.get("enabled", false)), "New game must enable tutorial")
	assert(String(GameManager.tutorial_state.get("state", "")) == Steps.WAIT_INTRO, "Expected WAIT_INTRO, got " + str(GameManager.tutorial_state.get("state", "")))
	assert(GameManager.plague_pause_sources.has("tutorial"), "Tutorial pause source missing during WAIT_INTRO")
	assert(not ov.is_pointer_visible(), "Pointer must stay hidden during intro dialogue")

	# Finish opening Wira & Bahula dialogue
	await _finish_dialogue_speech(sim)
	await _frames(4)
	assert(String(GameManager.tutorial_state.get("state", "")) == Steps.MOVE_TO_SARI, "Expected MOVE_TO_SARI after intro")
	assert(ov.is_pointer_visible(), "Pointer must appear over Mbok Sari in MOVE_TO_SARI")
	assert(ov.get_pause_badge().visible, "Tutorial · Dijeda badge must be visible")
	assert(ov.get_skip_button().visible, "Skip button must be visible")
	_assert_panel_inside_vp(ov.get_coach_panel(), "MOVE_TO_SARI coach")

	# Wabah check during MOVE_TO_SARI
	var plague_before := GameManager.plague_meter
	GameManager.add_plague(5.0)
	assert(is_equal_approx(GameManager.plague_meter, plague_before), "Plague must not rise during tutorial add_plague")
	await tree.create_timer(0.35).timeout
	assert(is_equal_approx(GameManager.plague_meter, plague_before), "Plague must not tick during MOVE_TO_SARI")

	# Focus camera so Mbok Sari, golden lontar pointer & Wira are clearly framed for screenshot 01
	if sim.game_hud.alerts != null and not sim.game_hud.alerts.banner.is_empty():
		var bnode := sim.game_hud.alerts.banner.get("node") as Control
		if is_instance_valid(bnode):
			bnode.queue_free()
		sim.game_hud.alerts.banner = {}
	await _move_wira_to_sari(stage3d, sim, sari, Vector2(160.0, 70.0))
	await _capture("01_move_to_sari.png")

	# Visual check across presets 1/2/3 & perspective/ortho
	for preset in [1, 2, 3]:
		stage3d.set_camera_preset(preset)
		stage3d._update_camera_3d(1.0)
		await _frames(2)
		assert(ov.is_pointer_visible(), "Pointer lost at preset %d" % preset)
		_assert_panel_inside_vp(ov.get_coach_panel(), "Preset %d coach" % preset)
	stage3d.use_perspective = false
	stage3d._update_camera_3d(1.0)
	await _frames(2)
	assert(ov.is_pointer_visible(), "Pointer lost in orthographic camera")
	stage3d.use_perspective = true
	stage3d.set_camera_preset(2)
	stage3d._update_camera_3d(1.0)
	await _frames(2)

	# Walk near Mbok Sari -> INTERACT_SARI
	await _move_wira_to_sari(stage3d, sim, sari, Vector2(36.0, 20.0))
	await _frames(3)
	assert(String(GameManager.tutorial_state.get("state", "")) == Steps.INTERACT_SARI, "Expected INTERACT_SARI when near Sari")

	# Walk away -> back to MOVE_TO_SARI (recovery test)
	await _move_wira_to_sari(stage3d, sim, sari, Vector2(220.0, 30.0))
	await _frames(3)
	assert(String(GameManager.tutorial_state.get("state", "")) == Steps.MOVE_TO_SARI, "Expected revert to MOVE_TO_SARI on walk away")
	await _move_wira_to_sari(stage3d, sim, sari, Vector2(36.0, 20.0))

	# Switch to Bahula mid-tutorial -> shows return hint without breaking
	GameManager.active_character = GameManager.ActiveCharacter.BAHULA
	EventBus.active_character_changed.emit(GameManager.ActiveCharacter.BAHULA)
	await _frames(2)
	assert(ov.get_coach_title_text() == "Kembali ke Wira", "Expected Kembali ke Wira hint when switched")
	GameManager.active_character = GameManager.ActiveCharacter.TABIB
	EventBus.active_character_changed.emit(GameManager.ActiveCharacter.TABIB)
	await _frames(2)

	# Recovery: interact with another villager (Kartono) mid-tutorial
	var other_patient := sim.patients_container.get_node("Patient01_Kartono") as Node2D
	sim.dialogue.visit(other_patient, sim.player_tabib)
	await _frames(2)
	await _finish_dialogue_speech(sim)
	await _frames(3)
	assert(String(sim.dialogue.mode) == "patient", "Kartono diagnosis card should open")
	assert(ov.get_coach_title_text() == "Fokus ke Mbok Sari", "Expected Fokus ke Mbok Sari when viewing another villager")
	assert(ov.is_spotlight_visible(), "Expected spotlight on back button for other villager card")
	sim.dialogue.act("back")
	await _frames(3)
	await _finish_dialogue_speech(sim)
	await _frames(2)

	# Interact with Mbok Sari -> exam speech hides tutorial -> diagnosis card opens
	sim.dialogue.visit(sari, sim.player_tabib)
	await _frames(3)
	assert(String(sim.dialogue.mode) == "speech", "Expected exam speech")
	assert(not ov.is_spotlight_visible(), "Spotlight hidden during speech")
	await _finish_dialogue_speech(sim)
	await _frames(4)
	assert(bool(sari.is_diagnosed), "Sari must be diagnosed")
	assert(String(GameManager.tutorial_state.get("state", "")) == Steps.EXPLAIN_DIAGNOSIS, "Expected EXPLAIN_DIAGNOSIS, got " + str(GameManager.tutorial_state.get("state", "")))
	assert(ov.is_spotlight_visible(), "Spotlight must be visible on diagnosis")
	_assert_panel_inside_vp(ov.get_coach_panel(), "EXPLAIN_DIAGNOSIS coach")
	await _capture("02_spotlight_diagnosis.png")

	# Regression: klik mouse nyata pada Lewati Tutorial », Kembali, dan Lanjut saat WatesDialogue mode == "patient"
	var push_click := func(ctrl: Control) -> void:
		var pos := ctrl.get_global_rect().get_center()
		for down in [true, false]:
			var ev := InputEventMouseButton.new()
			ev.button_index = MOUSE_BUTTON_LEFT
			ev.position = pos
			ev.pressed = down
			tree.root.push_input(ev, true)
	push_click.call(ov.get_skip_button())
	await _frames(2)
	assert(ov.is_confirm_visible(), "Clicking Lewati Tutorial » must open confirm modal during patient diagnosis")
	push_click.call(ov.get("_confirm_cancel_btn") as Control)
	await _frames(2)
	assert(not ov.is_confirm_visible(), "Clicking Kembali must close confirm modal")
	assert(String(GameManager.tutorial_state.get("state", "")) == Steps.EXPLAIN_DIAGNOSIS, "Cancel skip stays on EXPLAIN_DIAGNOSIS")
	push_click.call(ov.get_action_button())
	await _frames(3)
	assert(String(GameManager.tutorial_state.get("state", "")) == Steps.OPEN_LONTAR, "Clicking Lanjut during EXPLAIN_DIAGNOSIS must advance to OPEN_LONTAR")

	# Recovery: close diagnosis card without softlock -> stays cleanly in OPEN_LONTAR
	sim.dialogue.act("back")
	await _frames(3)
	assert(String(GameManager.tutorial_state.get("state", "")) == Steps.OPEN_LONTAR, "Closing diagnosis should advance cleanly to OPEN_LONTAR")

	# Recovery: open cauldron BEFORE Lontar -> shows Lontar prompt inside cauldron (no lock!)
	sim._on_cauldron_requested()
	await _frames(3)
	assert(sim.alchemy_ui.visible, "Cauldron should open")
	assert(String(GameManager.tutorial_state.get("state", "")) == Steps.OPEN_LONTAR, "Opening cauldron before Lontar stays in OPEN_LONTAR guidance")
	assert(ov.get_coach_title_text() == "Mempelajari Racikan", "Expected Lontar guidance inside cauldron")
	sim.alchemy_ui.close_alchemy()
	await _frames(3)

	# Open Lontar -> EXPLAIN_RECIPE
	sim.lontar_ui.open_lontar(2, Steps.MBOK_SARI_ID)
	await _frames(4)
	assert(bool(GameManager.tutorial_state.get("lontar_introduced", false)), "lontar_introduced must be true")
	assert(String(GameManager.tutorial_state.get("state", "")) == Steps.EXPLAIN_RECIPE, "Expected EXPLAIN_RECIPE")
	_assert_panel_inside_vp(ov.get_coach_panel(), "EXPLAIN_RECIPE coach")
	await _capture("03_spotlight_lontar.png")

	# Click Lanjut in Lontar -> points to Buka Kuali button
	tm._on_coach_action_pressed()
	await _frames(3)
	assert(String(ov.get_coach_body_raw()).contains("[R]"), "Expected [R] cauldron instruction after Lanjut")

	# Recovery: close Lontar before cauldron -> OPEN_CAULDRON
	sim.lontar_ui.close_lontar()
	await _frames(3)
	assert(String(GameManager.tutorial_state.get("state", "")) == Steps.OPEN_CAULDRON, "Closing Lontar goes to OPEN_CAULDRON")

	# Open Kuali -> SELECT_HERB
	sim._on_cauldron_requested()
	await _frames(4)
	assert(String(GameManager.tutorial_state.get("state", "")) == Steps.SELECT_HERB, "Expected SELECT_HERB")
	assert(GameManager.plague_pause_sources.has("tutorial"), "Tutorial pause active inside Kuali")
	_assert_panel_inside_vp(ov.get_coach_panel(), "SELECT_HERB coach")
	await _capture("04_cauldron_select_herb.png")

	# Recovery: test toxic herb warning + remove recovery
	GameManager.add_herb("biji_kecubung", 1)
	await _frames(2)
	_pick_herb_in_cauldron(sim.alchemy_ui, "biji_kecubung")
	await _frames(3)
	assert(ov.get_coach_title_text() == "Herbal Beracun", "Expected toxic warning for biji_kecubung")
	sim.alchemy_ui.call("_remove", 0)
	await _frames(2)
	assert(String(GameManager.tutorial_state.get("state", "")) == Steps.SELECT_HERB, "Removing toxic herb returns to SELECT_HERB")

	# Reversed order test: pick kunyit (antiseptik) FIRST, then jahe_merah (anti_batuk)
	_pick_herb_in_cauldron(sim.alchemy_ui, "kunyit")
	await _frames(3)
	assert(String(GameManager.tutorial_state.get("state", "")) == Steps.COMPLETE_FORMULA, "Expected COMPLETE_FORMULA after first herb")
	assert(String(ov.get_coach_body_raw()).contains("Pelega Napas"), "Expected Pelega Napas prompt when kunyit picked first")

	# Alternative valid combo check: add daun_sirih alongside kunyit (also cures Sari!)
	GameManager.add_herb("daun_sirih", 1)
	await _frames(2)
	_pick_herb_in_cauldron(sim.alchemy_ui, "daun_sirih")
	await _frames(3)
	assert(ov.get_coach_title_text() == "Ramuan Sesuai", "Alternative combo kunyit+daun_sirih must satisfy Sari")
	# Remove daun_sirih and test standard jahe_merah too
	sim.alchemy_ui.call("_remove", 1)
	await _frames(2)
	_pick_herb_in_cauldron(sim.alchemy_ui, "jahe_merah")
	await _frames(3)
	assert(ov.get_coach_title_text() == "Ramuan Sesuai", "kunyit+jahe_merah must satisfy Sari")

	# Press Lanjut -> BREW_POTION (spotlights Racik Ramuan)
	tm._on_coach_action_pressed()
	await _frames(3)
	assert(String(GameManager.tutorial_state.get("state", "")) == Steps.BREW_POTION, "Expected BREW_POTION")
	_assert_panel_inside_vp(ov.get_coach_panel(), "BREW_POTION coach")
	await _capture("05_cauldron_brew_btn.png")

	# Close cauldron before brewing -> recovers to OPEN_CAULDRON
	sim.alchemy_ui.close_alchemy()
	await _frames(2)
	assert(String(GameManager.tutorial_state.get("state", "")) == Steps.OPEN_CAULDRON, "Closing cauldron before brew recovers cleanly")

	# Re-open cauldron, verify zero-stock check (temporarily empty, then restore)
	var saved_inv := GameManager.herbal_inventory.duplicate(true)
	GameManager.herbal_inventory.clear()
	EventBus.herb_inventory_changed.emit()
	sim._on_cauldron_requested()
	await _frames(3)
	assert(ov.get_coach_title_text() == "Stok Herbal Kurang", "Zero stock must show Stok Herbal Kurang without free herbs")
	assert(GameManager.get_total_herb_stock() == 0, "Tutorial must NEVER give free herbs")
	GameManager.herbal_inventory = saved_inv
	EventBus.herb_inventory_changed.emit()
	await _frames(3)

	# Brew valid potion (reversed order)
	_pick_herb_in_cauldron(sim.alchemy_ui, "kunyit")
	_pick_herb_in_cauldron(sim.alchemy_ui, "jahe_merah")
	await _frames(2)
	sim.alchemy_ui.call("_on_brew_pressed")
	await _frames(4)
	assert(GameManager.ready_potions.size() == 1, "Potion should be brewed")
	assert(String(GameManager.tutorial_state.get("state", "")) == Steps.RETURN_TO_SARI, "Expected RETURN_TO_SARI after brew")

	# Close Kuali -> RETURN_TO_SARI
	sim.alchemy_ui.close_alchemy()
	await _frames(3)
	await _move_wira_to_sari(stage3d, sim, sari, Vector2(36.0, 20.0))

	# Talk to Sari -> choose speech -> GIVE_POTION
	sim.dialogue.visit(sari, sim.player_tabib)
	await _finish_dialogue_speech(sim)
	await _frames(4)
	assert(String(GameManager.tutorial_state.get("state", "")) == Steps.GIVE_POTION, "Expected GIVE_POTION")
	_assert_panel_inside_vp(ov.get_coach_panel(), "GIVE_POTION coach")
	await _capture("06_give_potion.png")

	# Give potion -> Mbok Sari cured -> heal speech -> HEAL_SUCCESS toast -> EXPLAIN_PLAGUE
	sim.dialogue.act("give")
	await _frames(3)
	assert(bool(sari.is_cured), "Mbok Sari must be cured after giving potion")
	await _finish_dialogue_speech(sim)
	await _frames(4)
	assert(String(GameManager.tutorial_state.get("state", "")) == Steps.HEAL_SUCCESS, "Expected HEAL_SUCCESS")
	assert(ov.get_complete_toast().visible, "Completion toast must be visible")

	# Wait toast duration -> EXPLAIN_PLAGUE
	tm._toast_countdown = 0.01
	await _frames(4)
	assert(String(GameManager.tutorial_state.get("state", "")) == Steps.EXPLAIN_PLAGUE, "Expected EXPLAIN_PLAGUE")
	assert(GameManager.plague_pause_sources.has("tutorial"), "Plague remains paused during EXPLAIN_PLAGUE")
	_assert_panel_inside_vp(ov.get_coach_panel(), "EXPLAIN_PLAGUE coach")
	await _capture("07_hud_plague.png")

	# Also capture 09_skip_confirm.png cleanly while in EXPLAIN_PLAGUE and verify cancel returns
	ov.skip_requested.emit()
	await _frames(3)
	assert(ov.is_confirm_visible(), "Skip confirm modal must open")
	await _capture("09_skip_confirm.png")
	ov.set_confirm_visible(false)
	ov.skip_cancelled.emit()
	await _frames(3)
	assert(String(GameManager.tutorial_state.get("state", "")) == Steps.EXPLAIN_PLAGUE, "Cancel skip must resume EXPLAIN_PLAGUE")

	# Confirm Mengerti -> EXPLAIN_MINIMAP
	tm._on_coach_action_pressed()
	await _frames(4)
	assert(String(GameManager.tutorial_state.get("state", "")) == Steps.EXPLAIN_MINIMAP, "Expected EXPLAIN_MINIMAP")
	assert(bool(GameManager.tutorial_state.get("hud_plague_seen", false)), "hud_plague_seen must be true")
	_assert_panel_inside_vp(ov.get_coach_panel(), "EXPLAIN_MINIMAP coach")
	await _capture("08_hud_minimap.png")

	# Pause-menu preservation test: adding another pause source must NOT be erased on completion
	GameManager.set_plague_paused("pause_menu", true)
	tm._on_coach_action_pressed()
	await _frames(3)
	assert(String(GameManager.tutorial_state.get("state", "")) == Steps.COMPLETED, "Expected COMPLETED")
	assert(not GameManager.plague_pause_sources.has("tutorial"), "tutorial pause must be released on completion")
	assert(GameManager.plague_pause_sources.has("pause_menu"), "pause_menu pause must remain intact!")
	GameManager.set_plague_paused("pause_menu", false)
	assert(not GameManager.is_plague_paused(), "Wabah resumes normally once no pause sources remain")

	# Multi-resolution bounds verification (using fresh state temporarily for layout check)
	for res in [Vector2i(1280, 720), Vector2i(1366, 768), Vector2i(1600, 900), Vector2i(1920, 1080)]:
		tree.root.content_scale_size = res
		ov.show_coach("Memahami Diagnosis", "Setiap gejala membutuhkan khasiat tertentu. Penuhi kedua kebutuhan Mbok Sari dalam satu ramuan.", "Lanjut", Rect2(res.x * 0.3, res.y * 0.25, 420, 120), [], "bottom")
		await _frames(2)
		_assert_panel_inside_vp(ov.get_coach_panel(), "Resolution %s" % str(res))
	tree.root.content_scale_size = Vector2i(1280, 720)
	ov.hide_all()
	await _frames(2)

	# Bahula contextual hints A, B, C (shown once each, non-blocking)
	# Mulai dari flag bersih agar tidak terdahului timer selama screenshot multi-res
	GameManager.tutorial_state["bahula_switch_seen"] = false
	GameManager.tutorial_state["herb_pickup_seen"] = false
	GameManager.tutorial_state["combat_seen"] = false
	tm._hint_queue.clear()
	tm._hint_check_timer = 1.0
	await _frames(2)
	# A: supply shortage
	GameManager.herbal_inventory.clear()
	var kartono := sim.patients_container.get_node("Patient01_Kartono") as Node2D
	kartono._diagnose(true)
	tm._check_bahula_supply_hint()
	await _frames(3)
	assert(bool(GameManager.tutorial_state.get("bahula_switch_seen", false)), "Contextual hint A must trigger")
	assert(ov.get_bahula_panel().visible, "Bahula hint panel visible for A")
	ov.hide_bahula_hint()
	await _frames(2)
	# Ensure A does not repeat
	tm._check_bahula_supply_hint()
	assert(tm._hint_queue.is_empty(), "Hint A must not re-queue")
	await tree.create_timer(0.28).timeout

	# B: herb pickup near Bahula
	GameManager.active_character = GameManager.ActiveCharacter.BAHULA
	var first_herb := sim.herbs_container.get_child(0) as Node2D
	sim.player_bahula.global_position = first_herb.global_position + Vector2(30.0, 0.0)
	if "proxy_cam_2d" in stage3d and is_instance_valid(stage3d.proxy_cam_2d):
		stage3d.proxy_cam_2d.global_position = sim.player_bahula.global_position
	stage3d._update_camera_3d(1.0)
	tm._check_herb_pickup_hint()
	await _frames(4)
	assert(bool(GameManager.tutorial_state.get("herb_pickup_seen", false)), "Contextual hint B must trigger")
	ov.hide_bahula_hint()
	await tree.create_timer(0.28).timeout

	# C: combat near enemy as Bahula (capture screenshot 10!)
	GameManager.active_character = GameManager.ActiveCharacter.BAHULA
	EventBus.active_character_changed.emit(GameManager.ActiveCharacter.BAHULA)
	if sim.dialogue != null:
		sim.dialogue.subtitles.clear()
		sim.dialogue.subtitle.hide()
		for k in ["07A", "07B", "07D", "07E", "07G"]:
			sim.dialogue.state[k] = true
	var enemy := sim.enemies_container.get_child(0) as Node2D
	sim.player_bahula.global_position = enemy.global_position + Vector2(130.0, 40.0)
	if "proxy_cam_2d" in stage3d and is_instance_valid(stage3d.proxy_cam_2d):
		stage3d.proxy_cam_2d.global_position = sim.player_bahula.global_position
		if stage3d.proxy_cam_2d.has_method("reset_smoothing"):
			stage3d.proxy_cam_2d.reset_smoothing()
	stage3d._update_camera_3d(1.0)
	tm._check_combat_hint()
	await _frames(4)
	assert(bool(GameManager.tutorial_state.get("combat_seen", false)), "Contextual hint C must trigger")
	assert(ov.get_bahula_panel().visible, "Bahula hint panel visible for C")
	await _capture("10_bahula_contextual.png")

	print("TUTORIAL_FUNCTIONAL_OK")
	print("TUTORIAL_WABAH_OK")
	print("TUTORIAL_RECOVERY_OK")
	print("TUTORIAL_VISUAL_OK")

	# =========================================================
	# 2. SKIP FLOW & AUTOSAVE MATRIX
	# =========================================================
	var ctx_skip := await _load_new_game_stage1()
	var sim_s = ctx_skip[1]
	var tm_s = ctx_skip[2]
	await _finish_dialogue_speech(sim_s)
	await _frames(3)
	var pre_skip_inv := GameManager.herbal_inventory.duplicate(true)
	GameManager.set_plague_paused("dialogue", true)
	tm_s._on_skip_confirmed()
	await _frames(2)
	assert(bool(GameManager.tutorial_state.get("skipped", false)), "Skipped flag must be true")
	assert(not GameManager.plague_pause_sources.has("tutorial"), "Tutorial pause released on skip")
	assert(GameManager.plague_pause_sources.has("dialogue"), "Other pause source preserved on skip")
	assert(GameManager.herbal_inventory == pre_skip_inv, "Skip must not change inventory")
	assert(not bool(_find_sari(sim_s).is_cured), "Skip must not heal Sari")
	GameManager.set_plague_paused("dialogue", false)

	# Restore skipped save -> stays skipped
	var saved_skip := ProgressSave.read(save_path)
	assert(not saved_skip.is_empty(), "Skipped save must exist")
	var _ctx_skip_r := await _load_from_checkpoint(saved_skip)
	await _frames(2)
	assert(bool(GameManager.tutorial_state.get("skipped", false)), "Restore must stay skipped")
	assert(not GameManager.plague_pause_sources.has("tutorial"), "Skipped restore must not pause Wabah")

	# Legacy autosave (no progress.tutorial key) -> tutorial disabled & Wabah not paused
	var legacy_cp := saved_skip.duplicate(true)
	legacy_cp.progress.erase("tutorial")
	var _ctx_leg := await _load_from_checkpoint(legacy_cp)
	await _frames(2)
	assert(not bool(GameManager.tutorial_state.get("enabled", false)), "Legacy save must disable tutorial")
	assert(not GameManager.plague_pause_sources.has("tutorial"), "Legacy save must not pause Wabah")

	# Restore before exam (intro done, Sari not diagnosed) -> MOVE_TO_SARI
	var pre_exam_cp := saved_skip.duplicate(true)
	pre_exam_cp.progress.tutorial = Steps.make_default(true)
	pre_exam_cp.progress.tutorial.state = Steps.MOVE_TO_SARI
	pre_exam_cp.progress.dialogue = {"intro": true}
	pre_exam_cp.progress.Patients[Steps.MBOK_SARI_NODE].is_diagnosed = false
	pre_exam_cp.progress.Patients[Steps.MBOK_SARI_NODE].is_cured = false
	pre_exam_cp.progress.game.ready_potions = []
	var expected_score: int = int(pre_exam_cp.progress.score.total_score)
	var expected_inv: Dictionary = pre_exam_cp.progress.game.herbal_inventory.duplicate(true)
	var _ctx_pre := await _load_from_checkpoint(pre_exam_cp)
	await _frames(3)
	assert(String(GameManager.tutorial_state.get("state", "")) == Steps.MOVE_TO_SARI, "Restore before exam must go to MOVE_TO_SARI")
	assert(ScoreManager.total_score == expected_score, "Restore before exam must not duplicate score")
	assert(GameManager.herbal_inventory == expected_inv, "Restore before exam must not duplicate herbs")
	assert(GameManager.ready_potions.is_empty(), "Restore before exam must not duplicate potions")

	# Restore after diagnosis (lontar not introduced) -> OPEN_LONTAR
	var post_diag_cp := pre_exam_cp.duplicate(true)
	post_diag_cp.progress.Patients[Steps.MBOK_SARI_NODE].is_diagnosed = true
	post_diag_cp.progress.tutorial.lontar_introduced = false
	var _ctx_diag := await _load_from_checkpoint(post_diag_cp)
	await _frames(3)
	assert(String(GameManager.tutorial_state.get("state", "")) == Steps.OPEN_LONTAR, "Restore after diagnosis must go to OPEN_LONTAR")

	# Restore after opening Lontar (lontar introduced) -> OPEN_CAULDRON
	var post_lontar_cp := post_diag_cp.duplicate(true)
	post_lontar_cp.progress.tutorial.lontar_introduced = true
	post_lontar_cp.progress.tutorial.state = Steps.EXPLAIN_RECIPE
	var _ctx_lont := await _load_from_checkpoint(post_lontar_cp)
	await _frames(3)
	assert(String(GameManager.tutorial_state.get("state", "")) == Steps.OPEN_CAULDRON, "Restore after Lontar must go to OPEN_CAULDRON")

	# Restore after brew (valid potion ready) -> RETURN_TO_SARI
	var brewed_cp := saved_skip.duplicate(true)
	brewed_cp.progress.tutorial = Steps.make_default(true)
	brewed_cp.progress.tutorial.state = Steps.BREW_POTION
	brewed_cp.progress.tutorial.lontar_introduced = true
	brewed_cp.progress.Patients[Steps.MBOK_SARI_NODE].is_diagnosed = true
	brewed_cp.progress.Patients[Steps.MBOK_SARI_NODE].is_cured = false
	brewed_cp.progress.game.ready_potions = [{"uid": 1, "herb_ids": ["kunyit", "jahe_merah"], "label": "Kunyit + Jahe Merah", "tags": ["anti_radang", "pencernaan", "antiseptik", "sirkulasi", "anti_batuk"], "toxic_neutralized": false}]
	var _ctx_brew_r := await _load_from_checkpoint(brewed_cp)
	await _frames(3)
	assert(String(GameManager.tutorial_state.get("state", "")) == Steps.RETURN_TO_SARI, "Restore with valid potion must reconcile to RETURN_TO_SARI")
	assert(GameManager.ready_potions.size() == 1, "Restore after brew must not duplicate potions")
	assert(ScoreManager.total_score == expected_score, "Restore after brew must not duplicate score")

	# Restore after Sari cured, HUD not seen -> EXPLAIN_PLAGUE
	var cured_cp := brewed_cp.duplicate(true)
	cured_cp.progress.Patients[Steps.MBOK_SARI_NODE].is_cured = true
	cured_cp.progress.game.ready_potions = []
	cured_cp.progress.tutorial.hud_plague_seen = false
	cured_cp.progress.tutorial.hud_minimap_seen = false
	var _ctx_cured_r := await _load_from_checkpoint(cured_cp)
	await _frames(3)
	assert(String(GameManager.tutorial_state.get("state", "")) == Steps.EXPLAIN_PLAGUE, "Restore cured Sari without HUD must go to EXPLAIN_PLAGUE")

	# Restore after HUD plague seen -> EXPLAIN_MINIMAP
	cured_cp.progress.tutorial.hud_plague_seen = true
	var _ctx_mini_r := await _load_from_checkpoint(cured_cp)
	await _frames(3)
	assert(String(GameManager.tutorial_state.get("state", "")) == Steps.EXPLAIN_MINIMAP, "Restore with plague seen must go to EXPLAIN_MINIMAP")

	# Restore completed -> COMPLETED
	cured_cp.progress.tutorial.hud_minimap_seen = true
	cured_cp.progress.tutorial.completed = true
	cured_cp.progress.tutorial.enabled = false
	cured_cp.progress.tutorial.state = Steps.COMPLETED
	var _ctx_done_r := await _load_from_checkpoint(cured_cp)
	await _frames(3)
	assert(bool(GameManager.tutorial_state.get("completed", false)), "Restore completed must stay completed")
	assert(not GameManager.plague_pause_sources.has("tutorial"), "Completed restore must not pause Wabah")

	# Direct go_to_stage(1) used by legacy tests -> must NOT activate tutorial
	GameManager.go_to_stage(1, false)
	await tree.scene_changed
	await _frames(4)
	assert(not bool(GameManager.tutorial_state.get("enabled", false)), "Direct go_to_stage(1) must not activate tutorial")
	assert(not GameManager.plague_pause_sources.has("tutorial"), "Direct go_to_stage(1) must not pause Wabah with tutorial")

	# Stage 2 must not have tutorial active
	GameManager.go_to_stage(2, false)
	await tree.scene_changed
	await _frames(3)
	assert(not bool(GameManager.tutorial_state.get("enabled", false)), "Stage 2 must not enable tutorial")
	assert(not GameManager.plague_pause_sources.has("tutorial"), "Stage 2 must not have tutorial pause")

	print("TUTORIAL_AUTOSAVE_OK")
	print("TUTORIAL_GATE_PASSED")

	_clear_save_files()
	var cur := tree.current_scene
	if cur != null:
		for p in cur.find_children("*", "AudioStreamPlayer", true, false):
			(p as AudioStreamPlayer).stop()
	GameManager.go_to_main_menu()
	await tree.scene_changed
	while GameManager.returning_to_menu:
		await tree.process_frame
	for p in tree.root.find_children("*", "AudioStreamPlayer", true, false):
		var ap := p as AudioStreamPlayer
		ap.stop()
		ap.stream = null
	await tree.create_timer(0.25).timeout
	tree.quit(0)
