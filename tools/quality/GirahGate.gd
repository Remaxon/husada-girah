extends Node

const GirahLines = preload("res://scripts/dialogue/GirahLines.gd")
const DIR := "res://.godot/quality_girah/"
const PORTRAITS := ["ratna_prihatin.png", "ratna_serius.png", "ratna_lega.png"]
var tree: SceneTree
var display := false


func _ready() -> void:
	tree = get_tree()
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if not args.has("--uji-girah"):
		tree.quit(2)
		return
	display = DisplayServer.get_name() != "headless"
	if display:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	tree.current_scene = null
	GameManager._checkpoint_path = "res://.godot/girah-test.dat"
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
		var path: String = "res://assets/dialogue/girah/" + fname
		assert(ResourceLoader.exists(path), "Missing portrait: " + path)
		var tex: Texture2D = load(path) as Texture2D
		assert(tex != null, "Failed to load portrait: " + path)
		var img: Image = tex.get_image()
		assert(img != null and img.get_width() == 1024 and img.get_height() == 1536, fname + " wrong size")
		assert(img.get_pixel(0, 0).a == 0.0 and img.get_pixel(1023, 0).a == 0.0, fname + " corners not transparent")
	print("GIRAH_ASSETS_OK")


func _check_lines(dlg: CanvasLayer) -> void:
	var samples: Array = GirahLines.all_samples()
	assert(not samples.is_empty())
	var faces: Dictionary = {"wira": "normal", "bahula": "normal", "ratna": "prihatin"}
	for row in samples:
		var speaker_id: String = String(row[0])
		var expr: String = String(row[1])
		var text: String = String(row[2])
		var left_id: String = String(row[3])
		assert("[color=" not in text and "[/color]" not in text, "BBCode color forbidden: " + text)
		assert(dlg._texture(speaker_id, expr) != null, "Missing texture for %s_%s" % [speaker_id, expr])
		faces[speaker_id] = expr
		if row.size() > 4 and not String(row[4]).is_empty():
			var other: String = left_id if speaker_id == "ratna" else "ratna"
			faces[other] = String(row[4])
		dlg.set_line(row, left_id, "ratna", faces, "Lanjutkan")
		assert(dlg.portraits[0].now.texture != null and dlg.portraits[1].now.texture != null)
		assert(dlg.body.get_content_height() <= dlg.body.size.y, "Dialogue text overflow: " + text)
	print("GIRAH_LINES_OK")


func _has_portrait_tex(dlg: CanvasLayer) -> bool:
	for ch in dlg.sheet.get_children():
		if ch is TextureRect and ch.texture != null:
			return true
	return false


func _check_building_fade(stage: Node) -> void:
	var builder: Stage01ToonBuilder3D = stage.builder
	var cam: Camera3D = stage.cam_3d
	var center: Vector2 = stage.get_node("Simulasi2D/GirahBuildingsCollision/PendapaRatnaCol").global_position
	var back := center - Vector2(0, 86)
	var front := center + Vector2(0, 170)
	var original := cam.global_transform
	var projection := cam.projection
	var focus := Stage01ToonBuilder3D.map_to_3d(back, 0.85)
	cam.look_at_from_position(focus + stage.cam_dir * 18.0, focus, Vector3.UP)
	assert(builder.buildings.size() == 7)
	for mode in [Camera3D.PROJECTION_ORTHOGONAL, Camera3D.PROJECTION_PERSPECTIVE]:
		cam.projection = mode
		builder.update_building_fades(cam, front, 1.0)
		builder.update_building_fades(cam, back, 0.05)
		var faded := builder.buildings.filter(func(b): return b.alpha < 1.0)
		assert(faded.size() == 1 and faded[0].alpha > 0.25)
		builder.update_building_fades(cam, back, 1.0)
		assert(not faded[0].mats.is_empty())
		for building in builder.buildings:
			for slot in building.slots:
				var mat: Material = slot.mesh.get_active_material(maxi(0, slot.surface))
				if building == faded[0]:
					assert(mat == slot.faded and mat.next_pass == null)
					assert(is_equal_approx(slot.faded.get_shader_parameter("dissolve_alpha"), 0.16))
				else:
					assert(mat == slot.solid)
		builder.update_building_fades(cam, front, 1.0)
		assert(faded[0].alpha == 1.0)
		for slot in faded[0].slots:
			assert(slot.mesh.get_active_material(maxi(0, slot.surface)) == slot.solid)
	cam.projection = projection
	cam.global_transform = original
	print("GIRAH_BUILDING_FADE_OK")


func run() -> void:
	_check_assets()

	GameManager.go_to_stage(3)
	await tree.scene_changed
	await _wait_frames(4)
	var sim: Node = tree.current_scene.get_node("Simulasi2D")
	var dlg: CanvasLayer = sim.dialogue
	var audio: Node = sim.get_node("Stage01Audio")
	var hud: CanvasLayer = sim.game_hud
	var meter_before: float = GameManager.plague_meter

	# 1. Verify fresh Stage 3 opens S3-01 in WatesView (not legacy _ratna_dialog_overlay)
	assert(dlg.mode == "speech" and dlg.after == "intro", "Stage 3 must open intro in WatesView")
	assert(GameManager.is_plague_paused() and GameManager.is_gameplay_blocked())
	assert(not hud.visible, "HUD must hide during WatesView dialogue")
	assert(hud._ratna_dialog_overlay == null or not hud._ratna_dialog_overlay.visible, "Legacy Ratna overlay must stay hidden")
	assert(not hud.is_submodal_open(), "WatesView dialogue must not flip legacy is_submodal_open()")
	assert(audio.get_active_bgm_state().primary_db <= -5.5, "Stage 3 intro must duck BGM")
	assert(dlg.portraits[0].now.texture != null and dlg.portraits[1].now.texture != null)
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
	await _shot("girah_intro_p1")

	# Advance pages 1 -> 7 via [E] / [Spasi]
	key(KEY_E) # -> page 2
	await _wait_frames(1)
	assert(dlg.index == 1 and dlg.speaker.text == "Tabib Wira")
	dlg.body.visible_characters = dlg.raw.length()
	key(KEY_SPACE) # -> page 3
	await _wait_frames(1)
	assert(dlg.index == 2 and dlg.speaker.text == "Ratna Manggali")
	dlg.body.visible_characters = dlg.raw.length()
	key(KEY_E) # -> page 4 (Bahula on left flipped toward Ratna)
	await _wait_frames(2)
	assert(dlg.index == 3 and dlg.speaker.text == "Mpu Bahula")
	assert(dlg.portraits[0].now.flip_h, "Bahula on left must flip_h toward Ratna")
	dlg.body.visible_characters = dlg.raw.length()
	await _shot("girah_intro_p4_bahula")

	key(KEY_E) # -> page 5
	await _wait_frames(1)
	dlg.body.visible_characters = dlg.raw.length()
	key(KEY_E) # -> page 6
	await _wait_frames(1)
	dlg.body.visible_characters = dlg.raw.length()
	key(KEY_E) # -> page 7
	await _wait_frames(1)
	assert(dlg.index == 6 and dlg.more.text == "Mulai misi")
	dlg.body.visible_characters = dlg.raw.length()
	key(KEY_E) # finish intro
	await _wait_frames(3)

	assert(dlg.mode.is_empty() and not GameManager.is_gameplay_blocked())
	assert(bool(sim.dialogue_state.get("intro", false)), "dialogue_state.intro must be persisted")
	assert(hud.visible, "HUD must restore after intro")
	assert(audio.get_active_bgm_state().primary_db >= -2.5, "BGM must restore after intro")
	var found_history := false
	for item in hud.alerts.history:
		if String(item[0]) == "Petunjuk Ratna Manggali":
			found_history = true
	assert(found_history, "Ratna clue must be recorded in FieldDesk alerts history")
	print("GIRAH_INTRO_OK")
	_check_building_fade(tree.current_scene)

	# 2. Validate every line & overflow check cleanly after intro finished
	_check_lines(dlg)

	# 3. Revisit via RatnaManggali NPC [E] as Wira, then via HUD open_ratna_dialog() as Bahula + Esc hold skip
	var ratna_npc: Node = sim.get_node("RatnaManggali")
	ratna_npc.interact(sim.player_tabib)
	await _wait_frames(2)
	assert(dlg.mode == "speech" and dlg.after == "ratna" and dlg.pages.size() == 2)
	assert(hud._ratna_dialog_overlay == null or not hud._ratna_dialog_overlay.visible)
	assert(dlg.body.get_parsed_text().contains("3 Batu Segel") and dlg.body.get_parsed_text().contains("6 warga"))
	# Calling open_ratna_dialog while already open must not dismiss/reopen
	hud.open_ratna_dialog()
	assert(dlg.mode == "speech" and dlg.index == 0)
	# Hold Esc for >= 0.7s skips cleanly
	key(KEY_ESCAPE, true)
	await tree.create_timer(0.85).timeout
	key(KEY_ESCAPE, false)
	await _wait_frames(2)
	assert(dlg.mode.is_empty() and not GameManager.is_gameplay_blocked())

	GameManager.complete_switch_character(GameManager.ActiveCharacter.BAHULA)
	hud.open_ratna_dialog()
	await _wait_frames(2)
	assert(dlg.mode == "speech" and dlg.after == "ratna" and dlg.portraits[0].now.flip_h)
	dlg.finish_lines()
	await _wait_frames(2)
	assert(dlg.mode.is_empty())

	# S3-02B: 6/6 warga pulih, segel tersisa
	GameManager.cured_patients = GameManager.total_patients
	GameManager.deactivated_seals = 1
	hud.open_ratna_dialog()
	await _wait_frames(2)
	assert(dlg.body.get_parsed_text().contains("seluruh warga"), "Expected S3-02B text")
	dlg.finish_lines()

	# S3-02C: 3/3 segel padam, warga tersisa
	GameManager.cured_patients = 2
	GameManager.deactivated_seals = GameManager.total_seals
	hud.open_ratna_dialog()
	await _wait_frames(2)
	assert(dlg.body.get_parsed_text().contains("Ketiga batu segel telah padam"), "Expected S3-02C text")
	dlg.finish_lines()

	# S3-02D: 6/6 warga pulih & 3/3 segel padam (Gerbang Gua terbuka)
	GameManager.cured_patients = GameManager.total_patients
	GameManager.deactivated_seals = GameManager.total_seals
	GameManager.complete_switch_character(GameManager.ActiveCharacter.TABIB)
	hud.open_ratna_dialog()
	await _wait_frames(2)
	assert(dlg.body.get_parsed_text().contains("Mulut Gua Kala Gandamayu kini terbuka"), "Expected S3-02D text")
	dlg.body.visible_characters = dlg.raw.length()
	await _shot("girah_revisit_open")
	dlg.finish_lines()
	await _wait_frames(2)
	assert(dlg.mode.is_empty())
	print("GIRAH_REVISIT_OK")

	# 4. Stage 3 patients still open portrait-free examination card directly
	var karto: Node = sim.patients_container.get_children()[0]
	karto.interact(sim.player_tabib)
	await _wait_frames(2)
	assert(dlg.mode == "patient" and not _has_portrait_tex(dlg), "Stage 3 patient card must stay portrait-free")
	key(KEY_ESCAPE)
	await _wait_frames(2)
	assert(dlg.mode.is_empty() and not GameManager.is_gameplay_blocked())

	# 5. Stage 4 uses DurgaDialogue (WatesView) cleanly without legacy overlay
	if display:
		GameManager.complete_switch_character(GameManager.ActiveCharacter.TABIB)
		var center: Vector2 = sim.get_node("GirahBuildingsCollision/PendapaRatnaCol").global_position
		sim.player_tabib.global_position = center - Vector2(0, 86)
		await tree.create_timer(0.65).timeout
		await _shot("pendapa_back")
		sim.player_tabib.global_position = center + Vector2(0, 170)
		await tree.create_timer(0.65).timeout
		await _shot("pendapa_front")
	GameManager.go_to_stage(4)
	await tree.scene_changed
	await _wait_frames(4)
	var sim4: Node = tree.current_scene.get_node("Simulasi2D")
	assert(sim4.dialogue != null and sim4.dialogue.mode == "speech" and sim4.dialogue.after == "intro", "Stage 4 must open DurgaDialogue intro")
	sim4.dialogue.finish_lines()
	await _wait_frames(2)
	assert(not GameManager.is_gameplay_blocked())
	print("GIRAH_STAGE4_SAFE_OK")

	print("GIRAH_GATE_PASSED")
	GameManager.go_to_main_menu()
	await tree.scene_changed
	while GameManager.returning_to_menu:
		await tree.process_frame
	await tree.create_timer(0.3).timeout
	tree.current_scene._quit_game()
