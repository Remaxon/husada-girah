extends Node

const Save = preload("res://autoload/ProgressSave.gd")
const Cases = preload("res://scripts/ui/ArchiveCases.gd")
var tree: SceneTree
var sim

func _ready() -> void:
	tree = get_tree()
	if not OS.get_cmdline_user_args().has("--uji-sendang"):
		tree.quit(2)
		return
	tree.current_scene = null
	GameManager._checkpoint_path = "res://.godot/sendang-test.dat"
	run.call_deferred()

func check_path(points: Array) -> void:
	var actor: CharacterBody2D = sim.player_bahula
	for i in range(1, points.size()):
		var start := Transform2D(0., points[i-1])
		assert(not actor.test_move(start, points[i]-points[i-1]), str(points[i]))

func run() -> void:
	GameManager.go_to_stage(2)
	await tree.scene_changed
	await tree.physics_frame
	sim = tree.current_scene.get_node("Simulasi2D")
	assert(is_equal_approx(GameManager.plague_rate_per_sec, .125))
	assert(absf(GameManager.plague_meter-20.)<1.)
	var plants = sim.herbs_container.get_children()
	assert(plants.size()==24 and tree.current_scene.herb_entries.size()==24)
	var types := {}
	for i in plants.size():
		var h = plants[i]
		types[h.herb_id] = true
		assert(h.harvest_amount == (3 if i in range(12,16) else 2))
		assert(h.respawn_time == (65. if i<12 else (75. if h.herb_id=="biji_kecubung" else 60.)))
		assert(h.is_danger_zone == (i>=12))
		if i<12:
			assert(not AlchemyDatabase.is_sendang_herb(h.herb_id))
	assert(types.size()==22)
	check_path([Vector2(960,2400),Vector2(640,2360),Vector2(560,2060),Vector2(440,1740),plants[22].position])
	check_path([Vector2(1620,1875),Vector2(1620,1440),plants[23].position])
	for i in [22,23]:
		var herb = plants[i]
		assert(herb.can_interact(sim.player_bahula))
		herb.interact(sim.player_bahula)
		assert(GameManager.bahula_expedition_pouch[herb.herb_id]==2 and not herb.is_ready_to_harvest)
	print("SENDANG_ROUTES_OK")
	GameManager.add_herb_to_bahula_pouch("lengkuas",1)
	GameManager.add_herb_to_bahula_pouch("kayu_secang",1)
	GameManager.add_herb_to_bahula_pouch("kumis_kucing",1)
	var meter := GameManager.plague_meter
	GameManager._trigger_bahula_retreat()
	assert(is_equal_approx(GameManager.plague_meter, meter+8.))
	assert(GameManager.get_bahula_pouch_total()==6 and not GameManager.bahula_expedition_pouch.has("lengkuas"))
	GameManager._trigger_bahula_retreat()
	assert(GameManager.get_bahula_pouch_total()==6)
	GameManager.transfer_bahula_pouch_to_tabib()
	var patients = sim.patients_container.get_children()
	for p in patients:
		p._diagnose(true)
	var old := Save.capture(sim,{}).duplicate(true)
	old.erase("sendang_revision")
	old.game.plague_rate_per_sec = .2
	old.Patients[patients[3].name].current_symptoms.assign(["batuk_kabut"])
	old.Patients[patients[4].name].current_symptoms.clear()
	old.Patients[patients[4].name].is_cured = true
	var fresh := Save.capture(sim,{}).duplicate(true)
	Save.restore(sim,old)
	assert(patients[3].current_symptoms==["batuk_kabut","teluh_urat_hitam"])
	assert(GameManager.diagnosed_patients.patient_s2_4.symptoms==patients[3].current_symptoms)
	assert(patients[4].is_cured and patients[4].current_symptoms.is_empty())
	assert(GameManager.plague_rate_per_sec==.125)
	Save.restore(sim,fresh)
	print("SENDANG_RESTORE_OK")
	for i in [3,4]:
		var patient = patients[i]
		for mask in range(1,8):
			var remaining := []
			for j in 3:
				if mask & (1 << j):
					remaining.append(patient.initial_symptoms[j])
			GameManager.update_patient_symptoms(patient.patient_id,remaining,false)
			var row = preload("res://scripts/ui/FieldLontarData.gd").records()[i]
			assert(row.options.size()>=2)
			for recipe in row.options:
				assert(AlchemyDatabase.evaluate_potion(recipe,remaining).status in ["GOOD","PERFECT"])
	for herb in AlchemyDatabase.herbs_list:
		if 1 in herb.stages:
			assert(not AlchemyDatabase.is_sendang_herb(herb.id))
	print("SENDANG_RECIPES_OK")
	for id in types:
		GameManager.add_herb(id,3)
	for i in 5:
		var p = patients[i]
		if i>=3:
			var dose := ["temulawak","jahe_merah"] if i==3 else ["cengkeh","pegagan"]
			assert(GameManager.brew_potion_into_pouch(dose).ok)
			assert(p._apply_selected_potion().status=="PARTIAL")
			assert(p.current_symptoms==[p.initial_symptoms[2]])
			var partial := Save.capture(sim,{}).duplicate(true)
			Save.restore(sim,partial)
			assert(p.current_symptoms.size()==1)
		var recipe = Cases.ALL[i+4].options[0]
		assert(GameManager.brew_potion_into_pouch(recipe).ok)
		assert(p._apply_selected_potion().status in ["GOOD","PERFECT"] and p.is_cured)
	assert(GameManager.cured_patients==5 and GameManager.is_plague_paused())
	assert(not GameManager.north_gate_unlocked and not sim.north_gate.is_unlocked)
	assert(GameManager.sendang_evidence==GameManager.Evidence.SEARCH)
	assert(sim.ritual.target()!=Vector2.ZERO)
	var frozen := GameManager.plague_meter
	GameManager.add_plague(8.)
	assert(GameManager.plague_meter==frozen)
	await examine(true)
	assert(GameManager.north_gate_unlocked and sim.north_gate.is_unlocked)
	GameManager.go_to_stage(2)
	await tree.scene_changed
	await tree.physics_frame
	sim = tree.current_scene.get_node("Simulasi2D")
	assert(GameManager.sendang_evidence==GameManager.Evidence.UNKNOWN)
	await examine(false)
	assert(not GameManager.north_gate_unlocked)
	for p in sim.patients_container.get_children():
		GameManager.record_patient_cured(p.patient_id,p.initial_symptoms.size(), "PERFECT")
	assert(GameManager.north_gate_unlocked and sim.north_gate.is_unlocked)
	sim.north_gate.confirm_passage()
	assert(GameManager._outcome.summary.investigation_points==300)
	sim.game_hud._end_overlay.breakdown()
	await shot("score")
	await dialogue_checks()
	GameManager.go_to_main_menu()
	await tree.scene_changed
	while GameManager.returning_to_menu:
		await tree.process_frame
	await tree.create_timer(.6).timeout
	print("SENDANG_GATE_PASSED")
	tree.current_scene._quit_game()

func key(code: Key) -> void:
	for pressed in [true,false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = pressed
		tree.root.push_input(event,true)

func shot(id: String) -> void:
	if DisplayServer.get_name()=="headless":
		return
	await tree.create_timer(.5).timeout
	await RenderingServer.frame_post_draw
	assert(tree.root.get_texture().get_image().save_png("res://.godot/sendang_"+id+".png")==OK)

func examine(last: bool) -> void:
	var vessel = sim.ritual
	var actor = sim.player_bahula
	assert(not vessel.can_interact(sim.player_tabib))
	if last:
		if DisplayServer.get_name()!="headless":
			await tree.create_timer(5.1).timeout
		key(KEY_J)
		await shot("journal")
		key(KEY_ESCAPE)
		key(KEY_M)
		await shot("map")
		key(KEY_ESCAPE)
	GameManager.bahula_retreat_cooldown = 0.
	GameManager.active_character = GameManager.ActiveCharacter.BAHULA
	actor.global_position = vessel.global_position+Vector2(-60,0)
	sim.proxy_camera.setup_targets(sim.player_tabib,actor)
	EventBus.active_character_changed.emit(GameManager.active_character)
	for enemy in sim.enemies_container.get_children():
		enemy.set_physics_process(false)
	for i in 5:
		await tree.physics_frame
	await tree.process_frame
	await tree.process_frame
	actor._invuln_timer = 0.
	actor._update_nearest_interactable()
	assert(actor._current_target==vessel and not vessel.unsafe())
	var proj: Node2D = preload("res://scenes/entities/EnemyProjectile.tscn").instantiate()
	proj.set_physics_process(false)
	sim.enemies_container.add_child(proj)
	proj.global_position = actor.global_position + Vector2(300, 0)
	assert(not vessel.unsafe())
	assert(vessel.get_interaction_prompt(actor) == "[E] Periksa Bejana Mencurigakan")
	proj.global_position = actor.global_position + Vector2(40, 0)
	assert(vessel.unsafe())
	assert(vessel.get_interaction_prompt(actor) == "Tunggu hingga aman untuk memeriksa bejana")
	sim.enemies_container.remove_child(proj)
	proj.free()
	assert(not vessel.unsafe())
	actor._invuln_timer = .2
	key(KEY_E)
	assert(not vessel.dialogue.visible)
	actor._invuln_timer = 0.
	assert(GameManager.sendang_evidence==GameManager.Evidence.LOCATED,str([GameManager.sendang_evidence,GameManager.modal_sources,GameManager.is_switching_camera,actor.global_position]))
	var score := ScoreManager.total_score
	if last:
		await shot("vessel")
	key(KEY_E)
	assert(vessel.dialogue.visible and GameManager.is_gameplay_blocked() and GameManager.is_plague_paused())
	var before := GameManager.plague_meter
	for i in 3:
		vessel.dialogue.body.visible_characters = vessel.dialogue.raw.length()
		if last and i==0:
			await shot("dialogue")
		assert(vessel.dialogue.body.get_content_height()<=vessel.dialogue.body.size.y)
		key(KEY_E)
	assert(not vessel.dialogue.visible and not GameManager.is_gameplay_blocked())
	assert(GameManager.plague_meter==before and actor.is_invulnerable())
	var saved := GameManager.read_checkpoint()
	assert(saved.progress.sendang_evidence==GameManager.Evidence.VERIFIED)
	assert(saved.progress.score.total_score==score+300)
	GameManager.sendang_evidence = GameManager.Evidence.UNKNOWN
	Save.restore(sim,saved.progress)
	assert(GameManager.sendang_evidence==GameManager.Evidence.VERIFIED)
	vessel.interact(actor)
	GameManager.confirm_sendang_evidence()
	assert(ScoreManager.total_score==score+300 and not vessel.dialogue.visible)
	if not last:
		key(KEY_J)
		await shot("confirmed")
		key(KEY_ESCAPE)
	print("SENDANG_EVIDENCE_OK ",last)


func _dlg_shot(label: String) -> void:
	if DisplayServer.get_name()=="headless":
		return
	var out_dir := "res://.godot/quality_sendang/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir))
	await tree.create_timer(.45).timeout
	await RenderingServer.frame_post_draw
	assert(tree.root.get_texture().get_image().save_png(out_dir+label+".png")==OK)


func _has_portrait_tex(d: CanvasLayer) -> bool:
	for child in d.sheet.get_children():
		if child is TextureRect:
			return true
	return false


func _check_card_bounds(d: CanvasLayer) -> void:
	for child in d.sheet.get_children():
		if child is Label:
			var box: Rect2 = child.get_meta("box")
			assert(Rect2(Vector2.ZERO, d.sheet.size).grow(.1).encloses(box), child.text)
			assert(child.get_line_count() <= child.get_visible_line_count(), child.text)
			assert(child.size.y <= box.size.y + 1.0, child.text)


func _check_all_lines_bounds(d: CanvasLayer, resolution: Vector2i) -> void:
	const SendangLines = preload("res://scripts/dialogue/SendangLines.gd")
	var samples: Array = SendangLines.all_samples()
	var seen_tex := {}
	for item in samples:
		var row: Array = item[0]
		var partner: String = item[1]
		var text: String = row[2]
		assert("[color=" not in text and "[/color]" not in text, "Forbidden color tag in: " + text)
		var tex: Texture2D = d._texture(row[0], row[1])
		assert(tex != null, "Missing portrait for %s_%s" % [row[0], row[1]])
		seen_tex[row[0] + "_" + row[1]] = true
		var faces := {"wira": "normal", partner: "sakit"}
		faces[row[0]] = row[1]
		d.set_line(row, "wira", partner, faces, "Lanjutkan")
		d.body.visible_characters = d.raw.length()
		assert(d.body.get_content_height() > 0 and d.body.get_content_height() <= d.body.size.y, "Height overflow at %s: %s" % [str(resolution), text])
		assert(d.body.get_content_width() <= d.body.size.x, "Width overflow at %s: %s" % [str(resolution), text])
		if partner == "patient_s2_5" and row[0] == "patient_s2_5":
			assert(d.speaker.text == "Ki Jaya", "Expected speaker Ki Jaya, got " + d.speaker.text)
		elif partner == "patient_s2_4" and row[0] == "patient_s2_4":
			assert(d.speaker.text == "Mbok Ranti", "Expected speaker Mbok Ranti, got " + d.speaker.text)
	for pid in ["patient_s2_4", "patient_s2_5"]:
		for expr in ["sakit", "serius", "sembuh"]:
			assert(seen_tex.has(pid + "_" + expr), "Sample missing expression %s_%s" % [pid, expr])
	d.hide()
	d.bg.hide()
	d.canvas.hide()


func dialogue_checks() -> void:
	const SendangLines = preload("res://scripts/dialogue/SendangLines.gd")
	var display := DisplayServer.get_name() != "headless"
	GameManager.go_to_stage(2)
	await tree.scene_changed
	await tree.process_frame
	await tree.process_frame
	sim = tree.current_scene.get_node("Simulasi2D")
	var d: CanvasLayer = sim.dialogue
	var patients: Array = sim.patients_container.get_children()
	var p_taruna: Node = patients[0]
	var p_sekar: Node = patients[1]
	var p_darma: Node = patients[2]
	var p_ranti: Node = patients[3]
	var p_jaya: Node = patients[4]

	# 1. Verify plain text, portraits, speaker names & bounds at 1280x720 (and 1920x1080 in display mode)
	var orig_size := tree.root.size
	_check_all_lines_bounds(d, orig_size)
	if display:
		tree.root.size = Vector2i(1920, 1080)
		await tree.create_timer(.35).timeout
		_check_all_lines_bounds(d, Vector2i(1920, 1080))
		tree.root.size = orig_size
		await tree.create_timer(.25).timeout

	# 2. Verify all 4 evidence branches & needs_west/needs_east text logic
	var jaya_u: Array = SendangLines.first_exam("patient_s2_5", false, true, GameManager.Evidence.UNKNOWN)
	var jaya_s: Array = SendangLines.first_exam("patient_s2_5", false, true, GameManager.Evidence.SEARCH)
	var jaya_l: Array = SendangLines.first_exam("patient_s2_5", false, true, GameManager.Evidence.LOCATED)
	var jaya_v: Array = SendangLines.first_exam("patient_s2_5", false, false, GameManager.Evidence.VERIFIED)
	assert("jalur timur laut" in jaya_u[2][2] and "sudah memeriksa" not in jaya_u[2][2])
	assert("Kabar warga" in jaya_s[2][2])
	assert("melihat kepulan asap" in jaya_l[2][2] and "sudah memeriksa" not in jaya_l[2][2])
	assert("sudah memeriksa sumber asap" in jaya_v[2][2])
	var ranti_w: Array = SendangLines.first_exam("patient_s2_4", true, false, GameManager.Evidence.UNKNOWN)
	var ranti_nw: Array = SendangLines.first_exam("patient_s2_4", false, false, GameManager.Evidence.UNKNOWN)
	assert("hutan bambu barat" in ranti_w[2][2])
	assert("hutan bambu barat" not in ranti_nw[2][2])

	# 3. Verify Bahula near Wira & interacting directly never opens dialogue, and prompt is accurate
	sim.player_bahula.global_position = p_ranti.global_position + Vector2(20, 0)
	sim.player_tabib.global_position = p_ranti.global_position + Vector2(12, 0)
	assert(p_ranti.get_interaction_prompt(sim.player_bahula) == "[Tab] Kembalikan ke Tabib Wira untuk memeriksa Mbok Ranti")
	assert(p_taruna.get_interaction_prompt(sim.player_bahula) == "[Tab] Kembalikan ke Tabib Wira untuk memeriksa Ki Taruna")
	p_ranti.interact(sim.player_bahula)
	p_jaya.interact(sim.player_bahula)
	assert(d.mode.is_empty() and not GameManager.is_gameplay_blocked())

	# 4. Reverse order: examine Ki Jaya FIRST while sendang_evidence == UNKNOWN
	assert(GameManager.sendang_evidence == GameManager.Evidence.UNKNOWN)
	var plague_before := GameManager.plague_meter
	var audio_s2: Node = sim.get_node("AudioSendang")
	p_jaya.interact(sim.player_tabib)
	assert(d.mode == "speech" and d.speaker.text == "Ki Jaya")
	assert(GameManager.is_gameplay_blocked() and GameManager.is_plague_paused())
	assert(not sim.game_hud.visible)
	assert(audio_s2.get_active_bgm_state().primary_db <= -5.5)
	# Blocked gameplay hotkeys must not leak
	key(KEY_R)
	key(KEY_L)
	key(KEY_TAB)
	assert(not sim.alchemy_ui.visible and not sim.lontar_ui.visible and GameManager.active_character == GameManager.ActiveCharacter.TABIB)
	d.body.visible_characters = d.raw.length()
	await _dlg_shot("jaya_sakit")
	d.index = 2
	d._line()
	d.body.visible_characters = d.raw.length()
	await _dlg_shot("jaya_serius")
	# Hold Escape for 0.78s to skip dialogue and confirm clean diagnosis + card
	var esc_down := InputEventKey.new()
	esc_down.keycode = KEY_ESCAPE
	esc_down.physical_keycode = KEY_ESCAPE
	esc_down.pressed = true
	tree.root.push_input(esc_down, true)
	await tree.create_timer(.82).timeout
	var esc_up := InputEventKey.new()
	esc_up.keycode = KEY_ESCAPE
	esc_up.physical_keycode = KEY_ESCAPE
	esc_up.pressed = false
	tree.root.push_input(esc_up, true)
	assert(d.mode == "patient" and p_jaya.is_diagnosed)
	assert(GameManager.sendang_evidence == GameManager.Evidence.SEARCH)
	assert(is_equal_approx(GameManager.plague_meter, plague_before))
	_check_card_bounds(d)
	var card_text := ""
	for c in d.sheet.get_children():
		if c is Label:
			card_text += c.text + " | "
	for expected_tag in ["Pereda Nyeri", "Penenang Jiwa", "Penjernih Sukma"]:
		assert(expected_tag in card_text, "Missing tag on Ki Jaya card: " + expected_tag)
	await _dlg_shot("jaya_card")
	if display:
		tree.root.size = Vector2i(1920, 1080)
		await tree.create_timer(.35).timeout
		_check_card_bounds(d)
		await _dlg_shot("jaya_card_1920")
		tree.root.size = orig_size
		await tree.create_timer(.25).timeout

	# Test Lontar & Cauldron handoff from card, and revisit without repeating dialogue
	key(KEY_L)
	assert(sim.lontar_ui.visible and d.mode.is_empty())
	key(KEY_ESCAPE)
	assert(not GameManager.is_gameplay_blocked())
	p_jaya.interact(sim.player_tabib)
	assert(d.mode == "patient", "Revisit without potion should open card directly")
	key(KEY_R)
	assert(sim.alchemy_ui.visible and d.mode.is_empty())
	key(KEY_ESCAPE)
	assert(not GameManager.is_gameplay_blocked())

	# 5. Ordinary patients open portrait-free examination card directly (no speech modal)
	for ord_p in [p_taruna, p_sekar, p_darma]:
		ord_p.interact(sim.player_tabib)
		assert(d.mode == "patient" and ord_p.is_diagnosed and GameManager.is_gameplay_blocked())
		assert(not _has_portrait_tex(d), "Non-dialog patient card must not show portrait: " + ord_p.patient_id)
		_check_card_bounds(d)
		if ord_p == p_taruna:
			await _dlg_shot("taruna_card")
			if display:
				tree.root.size = Vector2i(1920, 1080)
				await tree.create_timer(.35).timeout
				_check_card_bounds(d)
				await _dlg_shot("taruna_card_1920")
				tree.root.size = orig_size
				await tree.create_timer(.25).timeout
		key(KEY_ESCAPE)
		assert(d.mode.is_empty() and not GameManager.is_gameplay_blocked())

	# 6. Mbok Ranti: first exam (needs_west == true), FAIL, PARTIAL, GOOD/PERFECT + pending_cured autosave reload
	p_ranti.interact(sim.player_tabib)
	assert(d.mode == "speech" and d.speaker.text == "Mbok Ranti")
	d.body.visible_characters = d.raw.length()
	await _dlg_shot("ranti_sakit")
	d.index = 2
	d._line()
	assert("hutan bambu barat" in d.pages[2][2])
	d.body.visible_characters = d.raw.length()
	await _dlg_shot("ranti_serius")
	d.finish_lines()
	assert(d.mode == "patient" and p_ranti.is_diagnosed)
	_check_card_bounds(d)
	await _dlg_shot("ranti_card")
	key(KEY_ESCAPE)
	assert(d.mode.is_empty() and not GameManager.is_gameplay_blocked())

	# FAIL potion closes modal cleanly so feedback banner isn't hidden & adds +5 plague
	for h_id in ["kunyit", "asam_jawa", "temulawak", "jahe_merah", "bangle", "kayu_secang", "biji_pala", "cengkeh", "pegagan", "daun_saga", "jeruk_nipis"]:
		GameManager.add_herb(h_id, 4)
	assert(GameManager.brew_potion_into_pouch(["kunyit", "asam_jawa"]).ok)
	var p_fail := GameManager.plague_meter
	p_ranti.interact(sim.player_tabib)
	assert(d.mode == "patient")
	d.act("give")
	assert(d.mode.is_empty() and not GameManager.is_gameplay_blocked() and not p_ranti.is_cured)
	assert(is_equal_approx(GameManager.plague_meter, p_fail + 5.0))

	# PARTIAL potion opens 1-page reply -> updated card showing only remaining symptom
	assert(GameManager.brew_potion_into_pouch(["temulawak", "jahe_merah"]).ok)
	p_ranti.interact(sim.player_tabib)
	assert(d.mode == "patient")
	d.act("give")
	assert(d.mode == "speech" and d.pages.size() == 1 and d.after == "review" and p_ranti.current_symptoms == ["teluh_urat_hitam"])
	d.finish_lines()
	assert(d.mode == "patient")
	_check_card_bounds(d)
	key(KEY_ESCAPE)

	# Full cure Mbok Ranti -> 2-page cured dialogue -> reload mid-pending_cured -> no double reward!
	assert(GameManager.brew_potion_into_pouch(["bangle", "kayu_secang"]).ok)
	p_ranti.interact(sim.player_tabib)
	d.act("give")
	assert(d.mode == "speech" and d.after == "cured" and p_ranti.is_cured)
	d.body.visible_characters = d.raw.length()
	await _dlg_shot("ranti_sembuh")
	if display:
		tree.root.size = Vector2i(1920, 1080)
		await tree.create_timer(.35).timeout
		await _dlg_shot("ranti_sembuh_1920")
		tree.root.size = orig_size
		await tree.create_timer(.25).timeout
	var score_after_ranti := ScoreManager.total_score
	var saved_mid := GameManager.read_checkpoint()
	assert(saved_mid.progress.dialogue.has("pending_cured"))
	assert(GameManager.start_journey(load(GameManager.STAGE_SCENES[2]), saved_mid) == OK)
	await tree.scene_changed
	await tree.process_frame
	await tree.process_frame
	sim = tree.current_scene.get_node("Simulasi2D")
	d = sim.dialogue
	patients = sim.patients_container.get_children()
	p_taruna = patients[0]
	p_sekar = patients[1]
	p_darma = patients[2]
	p_ranti = patients[3]
	p_jaya = patients[4]
	assert(d.mode == "speech" and d.after == "cured" and p_ranti.is_cured and ScoreManager.total_score == score_after_ranti)
	d.finish_lines()
	assert(d.mode.is_empty() and not d.state.has("pending_cured"))
	# Legacy save without dialogue key restores cleanly
	var legacy_save := Save.capture(sim, {}).duplicate(true)
	legacy_save.erase("dialogue")
	Save.restore(sim, legacy_save)
	assert(p_ranti.is_cured and not GameManager.is_gameplay_blocked())
	# Cured greeting stays non-modal
	p_ranti.interact(sim.player_tabib)
	assert(d.mode.is_empty() and not GameManager.is_gameplay_blocked())

	# 7. Cure ordinary patients via portrait-free card (PARTIAL on Ki Taruna first), then cure Ki Jaya as 5th (LAST) patient
	assert(GameManager.brew_potion_into_pouch(["kunyit", "jahe_merah"]).ok)
	p_taruna.interact(sim.player_tabib)
	assert(d.mode == "patient" and not _has_portrait_tex(d))
	_check_card_bounds(d)
	await _dlg_shot("taruna_confirm")
	d.act("give")
	assert(d.mode == "patient" and not _has_portrait_tex(d) and p_taruna.current_symptoms == ["racun_darah"])
	_check_card_bounds(d)
	key(KEY_ESCAPE)
	for idx in [0, 1, 2]:
		var ord_p: Node = patients[idx]
		var rec: Array = Cases.ALL[idx + 4].options[0]
		assert(GameManager.brew_potion_into_pouch(rec).ok)
		ord_p.interact(sim.player_tabib)
		assert(d.mode == "patient" and not _has_portrait_tex(d))
		d.act("give")
		assert(d.mode.is_empty() and ord_p.is_cured)
	assert(GameManager.cured_patients == 4 and GameManager.sendang_evidence == GameManager.Evidence.SEARCH)
	assert(GameManager.brew_potion_into_pouch(["biji_pala", "cengkeh"]).ok)
	p_jaya.interact(sim.player_tabib)
	assert(d.mode == "patient")
	d.act("give")
	assert(d.mode == "speech" and d.after == "cured" and p_jaya.is_cured and GameManager.cured_patients == 5)
	d.body.visible_characters = d.raw.length()
	await _dlg_shot("jaya_sembuh")
	d.finish_lines()
	assert(d.mode.is_empty() and not GameManager.is_gameplay_blocked())
	assert(GameManager.is_plague_paused(), "sendang_recovered pause must stay active after closing cured dialogue")
	assert(not GameManager.north_gate_unlocked)
	# Cured greeting on Ki Jaya stays non-modal
	p_jaya.interact(sim.player_tabib)
	assert(d.mode.is_empty() and not GameManager.is_gameplay_blocked())

	# Verify Bahula vessel dialogue still finishes, unlocks gate, and awards +300 once
	var vessel = sim.ritual
	var actor = sim.player_bahula
	var score_before_vessel := ScoreManager.total_score
	GameManager.active_character = GameManager.ActiveCharacter.BAHULA
	actor.global_position = vessel.global_position + Vector2(-60, 0)
	for e in sim.enemies_container.get_children():
		e.set_physics_process(false)
	for _i in 5:
		await tree.physics_frame
	actor._invuln_timer = 0.
	actor._update_nearest_interactable()
	assert(actor._current_target == vessel)
	key(KEY_E)
	assert(vessel.dialogue.visible)
	for _i in 3:
		vessel.dialogue.body.visible_characters = vessel.dialogue.raw.length()
		key(KEY_E)
	assert(not vessel.dialogue.visible and GameManager.sendang_evidence == GameManager.Evidence.VERIFIED)
	assert(GameManager.north_gate_unlocked and sim.north_gate.is_unlocked)
	assert(ScoreManager.total_score == score_before_vessel + 300)

	# 8. Verify Stage 2 FieldDesk "Warga" tab displays Mbok Ranti portrait when cured
	GameManager.active_character = GameManager.ActiveCharacter.TABIB
	key(KEY_J)
	await tree.process_frame
	var desk: Control = sim.game_hud.desk
	desk.act("tab1")
	desk.act("select3")
	await tree.process_frame
	var desk_has_ranti := false
	for ch in desk.screen.get_children():
		if ch is TextureRect and ch.texture != null:
			desk_has_ranti = true
	assert(desk_has_ranti, "FieldDesk Stage 2 Warga tab should display Mbok Ranti portrait")
	await _dlg_shot("fielddesk_ranti")
	key(KEY_ESCAPE)
	assert(not GameManager.is_gameplay_blocked())

	# 9. Verify Stage 3 patients use portrait-free card directly with full multi-tag effects & audio ducking
	GameManager.go_to_stage(3)
	await tree.scene_changed
	await tree.process_frame
	await tree.process_frame
	sim = tree.current_scene.get_node("Simulasi2D")
	sim.dialogue.finish_lines()
	sim.game_hud.close_active_submodal()
	await tree.process_frame
	await tree.process_frame
	var d3: CanvasLayer = sim.dialogue
	var audio_s3: Node = sim.get_node("Stage01Audio")
	var karto: Node = sim.patients_container.get_children()[0]
	assert(karto.get_interaction_prompt(sim.player_bahula) == "[Tab] Kembalikan ke Tabib Wira untuk memeriksa Mbah Karto")
	karto.interact(sim.player_tabib)
	assert(d3.mode == "patient" and karto.is_diagnosed and GameManager.is_gameplay_blocked())
	assert(not _has_portrait_tex(d3), "Stage 3 patient card must not show portrait")
	assert(audio_s3.get_active_bgm_state().primary_db <= -5.5, "Stage 3 card must duck BGM")
	_check_card_bounds(d3)
	var karto_text := ""
	for c in d3.sheet.get_children():
		if c is Label:
			karto_text += c.text + " | "
	assert("Penawar Racun + Penawar Suci" in karto_text, "Stage 3 card missing combined tag: " + karto_text)
	assert("Penurun Panas" in karto_text, "Stage 3 card missing Penurun Panas: " + karto_text)
	await _dlg_shot("stage3_karto_card")
	key(KEY_ESCAPE)
	assert(d3.mode.is_empty() and not GameManager.is_gameplay_blocked())
	assert(audio_s3.get_active_bgm_state().primary_db >= -2.5, "Stage 3 BGM should restore after closing card")
	GameManager.add_herb("daun_bidara", 2)
	GameManager.add_herb("sambiloto", 2)
	assert(GameManager.brew_potion_into_pouch(["daun_bidara", "sambiloto"]).ok)
	karto.interact(sim.player_tabib)
	assert(d3.mode == "patient" and not _has_portrait_tex(d3))
	d3.act("give")
	assert(d3.mode.is_empty() and karto.is_cured and not GameManager.is_gameplay_blocked())
	print("SENDANG_DIALOGUE_OK")
