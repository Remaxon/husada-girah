extends Node

const DurgaLines = preload("res://scripts/dialogue/DurgaLines.gd")
const DIR := "res://.godot/quality_durga/"
const PORTRAITS := ["calon_arang_murka.png", "calon_arang_sadar.png"]
var tree: SceneTree
var display := false


func _ready() -> void:
	tree = get_tree()
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if not args.has("--uji-durga"):
		tree.quit(2)
		return
	display = DisplayServer.get_name() != "headless"
	if display:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	tree.current_scene = null
	GameManager._checkpoint_path = "res://.godot/durga-test.dat"
	run.call_deferred()


func key(code: Key, down := true) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = down
	tree.root.push_input(ev)


func _wait_frames(count: int) -> void:
	for _i in count:
		await tree.process_frame


func _shot(name_id: String) -> void:
	await _wait_frames(4)
	if display:
		await tree.create_timer(0.32).timeout
		await RenderingServer.frame_post_draw
		var img: Image = tree.root.get_texture().get_image()
		assert(img.save_png(DIR + name_id + ".png") == OK)


func _check_assets() -> void:
	for fname in PORTRAITS:
		var path: String = "res://assets/dialogue/durga/" + fname
		assert(ResourceLoader.exists(path), "Missing portrait: " + path)
		var tex: Texture2D = load(path) as Texture2D
		assert(tex != null, "Failed to load portrait: " + path)
		var img: Image = tex.get_image()
		assert(img != null and img.get_width() == 1024 and img.get_height() == 1536, fname + " wrong size")
		assert(img.get_pixel(0, 0).a == 0.0 and img.get_pixel(1023, 0).a == 0.0, fname + " corners not transparent")
	print("DURGA_ASSETS_OK")


func _check_lines(dlg: CanvasLayer) -> void:
	var samples: Array = DurgaLines.all_samples()
	assert(not samples.is_empty())
	var faces: Dictionary = {"wira": "serius", "bahula": "serius", "ratna": "prihatin", "calon_arang": "murka"}
	for row in samples:
		var speaker_id: String = String(row[0])
		var expr: String = String(row[1])
		var text: String = String(row[2])
		var left_id: String = String(row[3])
		var right_id: String = String(row[4])
		assert("[color=" not in text and "[/color]" not in text, "BBCode color forbidden: " + text)
		assert(dlg._texture(speaker_id, expr) != null, "Missing texture for %s_%s" % [speaker_id, expr])
		faces[speaker_id] = expr
		if row.size() > 5 and not String(row[5]).is_empty():
			var other: String = left_id if speaker_id == right_id else right_id
			faces[other] = String(row[5])
		dlg.set_line(row, left_id, right_id, faces, "Lanjutkan")
		assert(dlg.portraits[0].now.texture != null and dlg.portraits[1].now.texture != null, "Missing slot tex: L=%s_%s R=%s_%s" % [left_id, faces.get(left_id, "normal"), right_id, faces.get(right_id, "normal")])
		if left_id in ["bahula", "ratna"]:
			assert(dlg.portraits[0].now.flip_h, left_id + " on left must flip_h")
		assert(dlg.body.get_content_height() <= dlg.body.size.y, "Dialogue text overflow: " + text)
	print("DURGA_LINES_OK")


func run() -> void:
	_check_assets()

	GameManager.go_to_stage(4)
	await tree.scene_changed
	await _wait_frames(4)
	var sim: Node = tree.current_scene.get_node("Simulasi2D")
	var dlg: CanvasLayer = sim.dialogue
	var audio: Node = sim.get_node("Stage01Audio")
	var hud: CanvasLayer = sim.game_hud
	var meter_before: float = GameManager.plague_meter

	# 1. Verify fresh Stage 4 opens S4-01 in WatesView (not legacy _bharada_dialog_overlay)
	assert(dlg.mode == "speech" and dlg.after == "intro" and dlg.pages.size() == 8)
	assert(GameManager.is_plague_paused() and GameManager.is_gameplay_blocked())
	assert(not hud.visible, "HUD must hide during WatesView dialogue")
	assert(hud._bharada_dialog_overlay == null or not hud._bharada_dialog_overlay.visible)
	assert(audio.get_active_bgm_state().primary_db <= -4.5, "Stage 4 intro must duck boss BGM")
	assert(dlg.speaker.text == "Ratna Manggali")

	# Shortcuts must be blocked during dialogue
	key(KEY_L)
	assert(not sim.lontar_ui.visible)
	key(KEY_R)
	assert(not sim.alchemy_ui.visible)
	key(KEY_I)
	assert(hud._inventory_overlay == null or not hud._inventory_overlay.visible)
	key(KEY_TAB)
	assert(GameManager.active_character == GameManager.ActiveCharacter.TABIB)
	assert(is_equal_approx(GameManager.plague_meter, meter_before))

	dlg.body.visible_characters = dlg.raw.length()
	await _shot("durga_intro_p1")

	# Advance to page 7 (Bahula left flip_h vs Calon Arang murka)
	for expected_idx in range(1, 7):
		key(KEY_E)
		await _wait_frames(1)
		assert(dlg.index == expected_idx)
		dlg.body.visible_characters = dlg.raw.length()
	assert(dlg.speaker.text == "Calon Arang" and dlg.portraits[0].now.flip_h)
	await _shot("durga_intro_p7_boss")

	key(KEY_SPACE) # -> page 8
	await _wait_frames(1)
	assert(dlg.index == 7 and dlg.more.text == "Hadapi Calon Arang")
	dlg.body.visible_characters = dlg.raw.length()
	key(KEY_E) # finish intro
	await _wait_frames(3)

	assert(dlg.mode.is_empty() and not GameManager.is_gameplay_blocked())
	assert(bool(sim.dialogue_state.get("intro", false)), "dialogue_state.intro must persist")
	assert(hud.visible, "HUD must restore after intro")
	assert(audio.get_active_bgm_state().primary_db >= -2.5, "Boss BGM must restore after intro")
	var found_history := false
	for item in hud.alerts.history:
		if String(item[0]) == "Permohonan Ratna Manggali":
			found_history = true
	assert(found_history, "Ratna briefing must record into alerts history")
	print("DURGA_INTRO_OK")

	# 2. Check all lines & overflow cleanly after intro closed
	_check_lines(dlg)

	# 2b. Verify unified cave floor & pure billowing fog barrier (active -> stagger open -> reseal)
	var s4_root: Node = tree.current_scene
	assert(s4_root.mantra_barrier_3d.has("fog_mats") and not s4_root.mantra_barrier_3d.has("strip_mat"), "Barrier must be pure fog without golden strip")
	assert((s4_root.mantra_barrier_3d["fog_mats"] as Array).size() == 4, "Expected 3 curtains + 1 ground ribbon")
	assert(float(s4_root.mantra_barrier_3d["density"]) >= 0.95 and (s4_root.mantra_barrier_3d["root"] as Node3D).visible)
	var old_tabib_pos: Vector2 = sim.player_tabib.global_position
	sim.player_tabib.global_position = Vector2(1060, 1280)
	s4_root.proxy_cam_2d.global_position = Vector2(1060, 1210)
	s4_root.call("_update_camera_3d", 1.0)
	await _shot("durga_serambi_fog_active")

	sim.simulate_break_pillars()
	await tree.create_timer(0.55).timeout
	assert(float(s4_root.mantra_barrier_3d["density"]) <= 0.05 and not (s4_root.mantra_barrier_3d["root"] as Node3D).visible, "Fog barrier must fade out during stagger")
	await _shot("durga_serambi_fog_open")

	sim._reseal_current_phase()
	await tree.create_timer(0.55).timeout
	assert(float(s4_root.mantra_barrier_3d["density"]) >= 0.95 and (s4_root.mantra_barrier_3d["root"] as Node3D).visible, "Fog barrier must return after reseal")
	sim.player_tabib.global_position = old_tabib_pos
	sim._start_phase(1, true)
	await _wait_frames(2)

	# 3. Revisit via Ratna NPC [E] as Wira & HUD button as Bahula + Esc hold skip
	var ratna_npc: Node = sim.get_node("RatnaManggali")
	ratna_npc.interact(sim.player_tabib)
	await _wait_frames(2)
	assert(dlg.mode == "speech" and dlg.after == "ratna" and dlg.pages.size() == 2)
	assert(hud._bharada_dialog_overlay == null or not hud._bharada_dialog_overlay.visible)
	assert(dlg.body.get_parsed_text().contains("Kabut Amarah"))
	hud.open_stage4_ratna_dialog()
	assert(dlg.mode == "speech" and dlg.index == 0)
	key(KEY_ESCAPE, true)
	await tree.create_timer(0.85).timeout
	key(KEY_ESCAPE, false)
	await _wait_frames(2)
	assert(dlg.mode.is_empty() and not GameManager.is_gameplay_blocked())

	GameManager.complete_switch_character(GameManager.ActiveCharacter.BAHULA)
	hud.open_stage4_ratna_dialog()
	await _wait_frames(2)
	assert(dlg.mode == "speech" and dlg.portraits[0].now.flip_h)
	dlg.finish_lines()

	# Check vulnerable without & with potion
	GameManager.boss_is_vulnerable = true
	GameManager.ready_potions.clear()
	hud.open_stage4_ratna_dialog()
	await _wait_frames(2)
	assert(dlg.body.get_parsed_text().contains("belum memegang Penawar Suci"))
	dlg.finish_lines()
	GameManager.add_herb("kayu_cendana", 2)
	GameManager.add_herb("jahe_merah", 2)
	assert(GameManager.brew_potion_into_pouch(["kayu_cendana", "jahe_merah"]).ok)
	hud.open_stage4_ratna_dialog()
	await _wait_frames(2)
	assert(dlg.body.get_parsed_text().contains("Penawar Suci kalian sudah siap"))
	dlg.finish_lines()
	GameManager.boss_is_vulnerable = false
	GameManager.complete_switch_character(GameManager.ActiveCharacter.TABIB)
	print("DURGA_REVISIT_OK")

	# 4. Real throw Penawar Suci progression: Phase 1->2 (S4-03), Phase 2->3 (S4-04), Phase 3 repentance (S4-05) -> Epilog
	sim.simulate_break_pillars()
	assert(GameManager.boss_is_vulnerable)
	sim.attempt_throw_penawar_to_boss()
	await _wait_frames(2)
	assert(GameManager.boss_phase == 2)
	assert(dlg.mode == "speech" and dlg.after == "phase" and dlg.portraits[0].now.flip_h)
	assert(dlg.body.get_parsed_text().contains("Bisa Lipyakara"))
	dlg.finish_lines()

	GameManager.add_herb("daun_bidara", 2)
	GameManager.add_herb("brotowali", 2)
	assert(GameManager.brew_potion_into_pouch(["daun_bidara", "brotowali"]).ok)
	sim.simulate_break_pillars()
	sim.attempt_throw_penawar_to_boss()
	await _wait_frames(2)
	assert(GameManager.boss_phase == 3)
	assert(dlg.mode == "speech" and dlg.after == "phase" and dlg.left_id == "ratna" and dlg.portraits[0].now.flip_h)
	assert(dlg.body.get_parsed_text().contains("Walu Nateng Girah"))
	dlg.finish_lines()

	GameManager.add_herb("bunga_wijayakusuma", 2)
	GameManager.add_herb("bunga_melati", 2)
	assert(GameManager.brew_potion_into_pouch(["bunga_wijayakusuma", "bunga_melati"]).ok)
	sim.simulate_break_pillars()
	sim.attempt_throw_penawar_to_boss()
	await tree.create_timer(1.25).timeout
	await _wait_frames(2)
	assert(dlg.mode == "speech" and dlg.after == "repent" and dlg.pages.size() == 4)
	assert(dlg.left_id == "ratna" and dlg.portraits[0].now.flip_h and dlg.speaker.text == "Calon Arang")
	dlg.body.visible_characters = dlg.raw.length()
	await _shot("durga_repent_p1")

	# Restore from inside the speech, when the original callback no longer exists.
	var pre_win_score := ScoreManager.total_score
	GameManager._save_checkpoint()
	var mid := GameManager.read_checkpoint()
	assert(mid.progress.boss.is_repented and mid.progress.altar._repent_finish_timer <= 0.0)
	assert(GameManager.start_journey(load(GameManager.STAGE_SCENES[4]), mid) == OK)
	await tree.scene_changed
	await _wait_frames(5)
	sim = tree.current_scene.get_node("Simulasi2D")
	dlg = sim.dialogue
	hud = sim.game_hud
	assert(dlg.mode == "speech" and dlg.after == "repent" and dlg.index == 0)
	assert(GameManager.is_gameplay_blocked() and ScoreManager.total_score == pre_win_score)
	dlg.body.visible_characters = dlg.raw.length()

	for expected_idx in range(1, 4):
		key(KEY_E)
		await _wait_frames(1)
		assert(dlg.index == expected_idx)
		dlg.body.visible_characters = dlg.raw.length()
	assert(dlg.left_id == "wira" and dlg.speaker.text == "Tabib Wira" and dlg.more.text == "Lihat hasil")
	await _shot("durga_repent_p4")

	assert(GameManager.cutscene == null)
	key(KEY_E) # Finish repentance before showing the ending.
	await _wait_frames(4)
	var ending := GameManager.cutscene
	assert(ending != null and ending.video.stream.resource_path.ends_with("Ending.ogv"))
	assert(GameManager.stage_ended and tree.paused and not hud._end_overlay.started)
	key(KEY_ESCAPE)
	await tree.create_timer(0.12).timeout
	key(KEY_ESCAPE, false)
	assert(GameManager.cutscene == ending)
	key(KEY_ESCAPE)
	await tree.create_timer(0.85).timeout
	key(KEY_ESCAPE, false)
	assert(GameManager.cutscene == null and not tree.paused)
	assert(GameManager.stage_ended and hud._end_overlay.visible and hud._end_overlay.started)
	print("DURGA_ENDING_HOLD_OK")
	assert(hud._end_primary_action == "open_epilog")
	hud._on_end_primary_pressed()
	await _wait_frames(2)
	assert(hud._epilog_overlay.visible)
	for _i in hud.EPILOG_PAGES.size():
		hud._on_epilog_next_pressed()
	assert(not hud._epilog_overlay.visible and hud._end_overlay.visible)
	var won_score := ScoreManager.total_score
	var won := GameManager.read_checkpoint()
	assert(won.progress.outcome.won)
	assert(GameManager.start_journey(load(GameManager.STAGE_SCENES[4]), won) == OK)
	await tree.scene_changed
	await _wait_frames(5)
	sim = tree.current_scene.get_node("Simulasi2D")
	assert(GameManager.cutscene == null)
	assert(GameManager.stage_ended and sim.game_hud._end_overlay.visible)
	assert(sim.dialogue.mode.is_empty() and ScoreManager.total_score == won_score)
	print("DURGA_REPENT_RESUME_OK")
	print("DURGA_PHASES_REPENT_OK")

	print("DURGA_GATE_PASSED")
	GameManager.go_to_main_menu()
	await tree.scene_changed
	while GameManager.returning_to_menu:
		await tree.process_frame
	await tree.create_timer(0.3).timeout
	tree.current_scene._quit_game()
