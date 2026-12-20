extends Node

const DIR := "res://.godot/quality_herbs/"
const Plates = preload("res://scripts/ui/HerbalPlates.gd")
const SPECIMEN_SHADER_PATH := "res://scripts/stage3d/HerbSpecimen3D.gdshader"
const EXPECTED_COUNTS := {1: 15, 2: 24, 3: 19, 4: 14}

var tree: SceneTree
var display: bool = false


func _ready() -> void:
	tree = get_tree()
	if not OS.get_cmdline_user_args().has("--uji-herbs"):
		tree.quit(2)
		return
	display = DisplayServer.get_name() != "headless"
	tree.current_scene = null
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	GameManager._checkpoint_path = DIR + "scratch.dat"
	GameManager.set_plague_paused("herb_gate", true)
	run.call_deferred()


func _dismiss_dialogue(sim: Node) -> void:
	if not ("dialogue" in sim) or sim.dialogue == null:
		return
	var guard := 0
	while not String(sim.dialogue.mode).is_empty() and guard < 12:
		if sim.dialogue.has_method("close_ratna") and String(sim.dialogue.after) in ["intro", "ratna"]:
			sim.dialogue.close_ratna()
		elif sim.dialogue.has_method("finish_lines"):
			sim.dialogue.finish_lines()
		else:
			break
		guard += 1
	await tree.process_frame
	await tree.process_frame


func _focus_stage_on(stage: Node, sim: Node, target_2d: Vector2) -> void:
	if "player_tabib" in sim and is_instance_valid(sim.player_tabib):
		sim.player_tabib.global_position = target_2d + Vector2(-95.0, -25.0)
	if "proxy_cam_2d" in stage and is_instance_valid(stage.proxy_cam_2d):
		stage.proxy_cam_2d.global_position = target_2d
	if stage.has_method("set_camera_preset"):
		stage.set_camera_preset(1)
	if stage.has_method("_update_camera_3d"):
		stage._update_camera_3d(1.0)
	for i in 6:
		await tree.process_frame


func _capture(filename: String) -> void:
	if not display:
		return
	await tree.create_timer(0.18).timeout
	await RenderingServer.frame_post_draw
	var img: Image = tree.root.get_texture().get_image()
	assert(img != null and not img.is_empty(), "Empty screenshot: " + filename)
	assert(img.save_png(ProjectSettings.globalize_path(DIR + filename)) == OK, "Failed save: " + filename)


func _check_assets() -> void:
	assert(Plates.IDS.size() == 40, "Expected 40 herb IDs")
	assert(HerbSpecimen3D.SHEETS.size() == 4, "Expected 4 cutout sheets")
	for i in 4:
		var tex: Texture2D = HerbSpecimen3D.SHEETS[i]
		assert(tex != null, "Missing sheet %d" % i)
		assert(tex.get_width() == 1600 and tex.get_height() == 640, "Sheet %d wrong size: %dx%d" % [i, tex.get_width(), tex.get_height()])
	var unique_cells := {}
	for i in Plates.IDS.size():
		var hid: String = Plates.IDS[i]
		var info: Dictionary = HerbSpecimen3D.get_cell_info(hid)
		var key := "%d_%d_%d" % [int(info["sheet"]), int(info["col"]), int(info["row"])]
		assert(not unique_cells.has(key), "Duplicate cell for %s: %s" % [hid, key])
		unique_cells[key] = hid
		assert(int(info["index"]) == i)
		assert(int(info["sheet"]) == int(i / 10))
		assert(int(info["col"]) == (i % 10) % 5)
		assert(int(info["row"]) == int((i % 10) / 5))
	assert(unique_cells.size() == 40)
	print("HERB_ASSETS_OK")


func _verify_harvest_sync(stage: Node, sim: Node, entry: Dictionary, label: String, do_capture_after: bool = false) -> void:
	var h2 := entry["node_2d"] as Node2D
	var bush := entry["bush"] as Node3D
	var mat := entry["specimen_mat"] as ShaderMaterial
	var ring := entry["ready_ring"] as MeshInstance3D
	assert(bool(h2.get("is_ready_to_harvest")), label + " not initially ready")
	h2.call("interact", sim.player_tabib)
	for i in 4:
		await tree.process_frame
	assert(not bool(h2.get("is_ready_to_harvest")), label + " should be harvested")
	assert(bush.scale.x < 0.5 and absf(bush.scale.x - bush.scale.y) < 0.01, label + " non-uniform/missing shrink: " + str(bush.scale))
	assert(float(mat.get_shader_parameter("harvested_dim")) >= 0.99, label + " harvested_dim not set")
	assert(not ring.visible, label + " ready_ring should be hidden when harvested")
	if do_capture_after:
		await _capture("stage1_herb_harvested.png")
	# Restore ready state cleanly
	h2.set("is_ready_to_harvest", true)
	h2.set("_respawn_timer", 0.0)
	h2.call("_refresh_visual")
	for i in 4:
		await tree.process_frame
	assert(bool(h2.get("is_ready_to_harvest")), label + " should be ready again")
	assert(absf(bush.scale.x - 1.0) < 0.08 and absf(bush.scale.x - bush.scale.y) < 0.01, label + " did not recover scale: " + str(bush.scale))
	assert(float(mat.get_shader_parameter("harvested_dim")) <= 0.01, label + " harvested_dim did not reset")
	assert(ring.visible, label + " ready_ring should reappear")


func run() -> void:
	_check_assets()
	var seen_herbs := {}
	var harvest_checks := 0

	for chapter in [1, 2, 3, 4]:
		assert(GameManager.go_to_stage(chapter) == OK, "go_to_stage failed %d" % chapter)
		await tree.scene_changed
		for i in 6:
			await tree.process_frame
		var stage: Node = tree.current_scene
		var sim: Node = stage.get_node("Simulasi2D")
		await _dismiss_dialogue(sim)
		if "game_hud" in sim and sim.game_hud != null:
			sim.game_hud.visible = true

		var entries: Array = stage.herb_entries
		assert(entries.size() == EXPECTED_COUNTS[chapter], "Stage %d herb count mismatch: %d" % [chapter, entries.size()])
		assert(sim.herbs_container.get_child_count() == EXPECTED_COUNTS[chapter])

		for entry in entries:
			var hid: String = String(entry.get("herb_id", ""))
			assert(not hid.is_empty(), "Missing herb_id in stage %d" % chapter)
			var idx: int = Plates.IDS.find(hid)
			assert(idx >= 0, "Unknown herb_id '%s' in stage %d" % [hid, chapter])
			var smesh := entry.get("specimen_mesh", null) as MeshInstance3D
			var smat := entry.get("specimen_mat", null) as ShaderMaterial
			var mound := entry.get("mound", null) as MeshInstance3D
			var ring := entry.get("ready_ring", null) as MeshInstance3D
			assert(smesh != null and is_instance_valid(smesh), "Missing specimen_mesh for " + hid)
			assert(smat != null and smat.shader != null and smat.shader.resource_path == SPECIMEN_SHADER_PATH, "Wrong shader for " + hid)
			assert(smat.get_shader_parameter("atlas_tex") == HerbSpecimen3D.SHEETS[int(idx / 10)], "Wrong atlas_tex for " + hid)
			assert(is_equal_approx(float(smat.get_shader_parameter("cell_col")), float((idx % 10) % 5)), "Wrong cell_col for " + hid)
			assert(is_equal_approx(float(smat.get_shader_parameter("cell_row")), float(int((idx % 10) / 5))), "Wrong cell_row for " + hid)
			assert(is_equal_approx(float(smat.get_shader_parameter("harvested_dim")), 0.0), "Initial harvested_dim not 0 for " + hid)
			assert(mound != null and mound.visible, "Missing/hidden mound for " + hid)
			assert(ring != null and ring.visible, "Missing/hidden ready_ring for " + hid)
			seen_herbs[hid] = true

		print("HERB_STAGE_OK %d (%d nodes)" % [chapter, entries.size()])

		if chapter == 1:
			var target_entry: Dictionary = entries[0]
			for e in entries:
				if String(e["herb_id"]) == "daun_sirih":
					target_entry = e
					break
			var hpos := (target_entry["node_2d"] as Node2D).global_position
			await _focus_stage_on(stage, sim, hpos)
			await _capture("stage1_herbs_village.png")
			await _verify_harvest_sync(stage, sim, target_entry, "Stage1_" + String(target_entry["herb_id"]), true)
			harvest_checks += 1
		elif chapter == 2:
			var target_s2: Dictionary = entries[0]
			for e in entries:
				if String(e["herb_id"]) == "kumis_kucing":
					target_s2 = e
					break
			await _focus_stage_on(stage, sim, (target_s2["node_2d"] as Node2D).global_position)
			await _capture("stage2_herbs_sendang.png")
		elif chapter == 3:
			var target_s3: Dictionary = entries[0]
			for e in entries:
				if String(e["herb_id"]) == "bunga_kenanga":
					target_s3 = e
					break
			await _focus_stage_on(stage, sim, (target_s3["node_2d"] as Node2D).global_position)
			await _capture("stage3_herbs_girah.png")
		elif chapter == 4:
			var wijaya_entry: Dictionary = entries[0]
			for e in entries:
				if String(e["herb_id"]) == "bunga_wijayakusuma":
					wijaya_entry = e
					break
			assert(String(wijaya_entry["herb_id"]) == "bunga_wijayakusuma", "Missing bunga_wijayakusuma in Stage 4")
			await _focus_stage_on(stage, sim, (wijaya_entry["node_2d"] as Node2D).global_position)
			await _capture("stage4_herbs_wijaya.png")
			await _verify_harvest_sync(stage, sim, wijaya_entry, "Stage4_bunga_wijayakusuma", false)
			harvest_checks += 1

	assert(seen_herbs.size() == 40, "Expected 40 unique herbs across Stages 1-4, got %d" % seen_herbs.size())
	print("HERB_COVERAGE_40_OK")
	assert(harvest_checks == 2)
	print("HERB_HARVEST_SYNC_OK")
	print("HERB_LOOK_GATE_PASSED")

	GameManager.set_plague_paused("herb_gate", false)
	if FileAccess.file_exists(GameManager._checkpoint_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(GameManager._checkpoint_path))
	var cur := tree.current_scene
	if cur != null:
		for p in cur.find_children("*", "AudioStreamPlayer", true, false):
			(p as AudioStreamPlayer).stop()
	GameManager.go_to_main_menu()
	await tree.scene_changed
	for p in tree.root.find_children("*", "AudioStreamPlayer", true, false):
		(p as AudioStreamPlayer).stop()
	await tree.create_timer(0.15).timeout
	tree.quit(0)
