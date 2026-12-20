extends Node

const DIR := "res://.godot/hero-look/"
var tree: SceneTree
var swaps: Array[Dictionary] = []

func _ready() -> void:
	tree = get_tree()
	var args := OS.get_cmdline_user_args()
	if not args.has("--uji-heroes"):
		tree.quit(2)
		return
	tree.current_scene = null
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	GameManager._checkpoint_path = DIR + "scratch.dat"
	run.call_deferred()

func pose(player: AnimationPlayer, clip: String) -> void:
	assert(player.has_animation(clip), clip)
	player.play(clip, 0.0)
	player.seek(player.current_animation_length * 0.35, true)
	player.pause()

func check_model(root: Node3D, path: String, player: AnimationPlayer) -> void:
	var source := (load(path) as PackedScene).instantiate()
	var reference: AnimationPlayer = source.find_children("*", "AnimationPlayer", true, false)[0]
	assert(reference.get_animation_list() == player.get_animation_list())
	for clip in reference.get_animation_list():
		assert(reference.get_animation(clip).length == player.get_animation(clip).length)
	var model := player.get_parent()
	assert(root.is_ancestor_of(model))
	var builder := Stage01ToonBuilder3D.new()
	builder.apply_character_glb_materials(source)
	var finishes := {}
	for original in source.find_children("*", "MeshInstance3D", true, false):
		var current: MeshInstance3D = model.get_node(source.get_path_to(original))
		assert(current.skin == original.skin and current.skeleton == original.skeleton)
		for i in original.mesh.get_surface_count():
			var key: String = original.mesh.surface_get_material(i).resource_name
			if not Stage01ToonBuilder3D.HERO_LOOK.has(key):
				continue
			var mat: ShaderMaterial = current.get_active_material(i)
			swaps.append({"node":current, "surface":i, "before":original.get_active_material(i), "after":mat})
			assert(mat.shader == Stage01ToonBuilder3D.HERO_CEL)
			var finish: int = mat.get_shader_parameter("finish")
			finishes[finish] = true
			if finish == 2:
				var src: Array = original.mesh.surface_get_arrays(i)
				var dst := current.mesh.surface_get_arrays(i)
				assert(dst[Mesh.ARRAY_TEX_UV].size() == src[Mesh.ARRAY_VERTEX].size())
				for channel in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_INDEX, Mesh.ARRAY_BONES, Mesh.ARRAY_WEIGHTS]:
					assert(src[channel] == dst[channel], key + " changed channel " + str(channel))
			else:
				assert(current.mesh == original.mesh)
	assert(finishes.has_all([0, 1, 2, 4, 5]))
	assert(finishes.has(3) == path.contains("bahula"))
	source.free()

func use_look(label: String) -> void:
	for slot in swaps:
		slot.node.set_surface_override_material(slot.surface, slot[label])

func sample_cost() -> void:
	var frames := {"before": [], "after": []}
	for label in ["before", "after", "after", "before"]:
		use_look(label)
		for i in 10:
			await RenderingServer.frame_post_draw
		var tick := Time.get_ticks_usec()
		for i in 60:
			await RenderingServer.frame_post_draw
			var now := Time.get_ticks_usec()
			frames[label].append(now - tick)
			tick = now
	for label in frames:
		frames[label].sort()
		print("HERO_MEDIAN_US ", label, " ", frames[label][60])
	use_look("after")

func run() -> void:
	for chapter in [1, 4, 2, 3]:
		assert(GameManager.go_to_stage(chapter) == OK)
		await tree.scene_changed
		for i in 5:
			await tree.process_frame
		var stage = tree.current_scene
		var sim = stage.get_node("Simulasi2D")
		if sim.dialogue.mode == "speech":
			sim.dialogue.finish_lines()
		await tree.create_timer(0.45).timeout
		stage.process_mode = Node.PROCESS_MODE_DISABLED
		var w: Node3D = stage.wira_root
		var b: Node3D = stage.bahula_3d.root
		var cam: Camera3D = stage.cam_3d
		check_model(w, "res://assets/uji_kamera_miring/wira_p1.glb", stage.wira_anim)
		check_model(b, "res://assets/stage1_3d/karakter/bahula_p1.glb", stage.bahula_anim)
		for player: AnimationPlayer in [stage.wira_anim, stage.bahula_anim]:
			assert(player != null)
			for clip in player.get_animation_list():
				pose(player, clip)
				await tree.process_frame
			pose(player, "Diam")
		var focus := (w.global_position + b.global_position) * 0.5 + Vector3.UP * 0.94
		cam.look_at_from_position(focus + stage.cam_dir * 24.5, focus, Vector3.UP)
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.size = 12.1
		# Match positions, pose, distance and light for reproducible comparisons.
		w.global_position = focus - Vector3.UP * 0.94 - cam.global_basis.x * 0.95
		b.global_position = focus - Vector3.UP * 0.94 + cam.global_basis.x * 0.95
		for layer in stage.find_children("*","CanvasLayer",true,false):
			layer.hide()
		stage.quest_arrow_3d.hide()
		for angle in [0, 180, 90]:
			w.rotation_degrees.y = angle
			b.rotation_degrees.y = angle
			for label in ["before","after"]:
				use_look(label)
				for i in 4:
					await tree.process_frame
				if DisplayServer.get_name() != "headless":
					await RenderingServer.frame_post_draw
					var img := tree.root.get_texture().get_image()
					var path := DIR + "%s_%d_%d.png" % [label,chapter,angle]
					assert(img.save_png(path) == OK)
		if chapter == 1 and DisplayServer.get_name() != "headless":
			await sample_cost()
		swaps.clear()
		print("HERO_STAGE_OK ", chapter)
		stage.process_mode = Node.PROCESS_MODE_INHERIT
	print("HERO_LOOK_PASSED")
	GameManager.go_to_main_menu()
	await tree.scene_changed
	while GameManager.returning_to_menu:
		await tree.process_frame
	await tree.create_timer(0.3).timeout
	tree.current_scene._quit_game()
