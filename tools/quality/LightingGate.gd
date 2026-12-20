extends Node

const DIR := "res://.godot/lighting/"
var tree: SceneTree
var prefix := "after"

func _ready() -> void:
	tree = get_tree()
	var args := OS.get_cmdline_user_args()
	if not args.has("--uji-light"):
		tree.quit(2)
		return
	if args.has("--baseline"):
		prefix = "before"
	tree.current_scene = null
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	GameManager._checkpoint_path = DIR+"scratch.dat"
	run.call_deferred()

func run() -> void:
	for chapter in range(1,5):
		seed(8500+chapter)
		assert(GameManager.go_to_stage(chapter) == OK)
		await tree.scene_changed
		for i in 5:
			await tree.process_frame
		var stage = tree.current_scene
		var sim = stage.get_node("Simulasi2D")
		if sim.dialogue.mode == "speech":
			sim.dialogue.finish_lines()
		for i in 25:
			await tree.process_frame
		stage.process_mode = Node.PROCESS_MODE_DISABLED
		for layer in stage.find_children("*","CanvasLayer",true,false):
			layer.hide()
		stage.quest_arrow_3d.hide()
		var cam: Camera3D = stage.cam_3d
		var origin: Vector2 = stage.player_tabib.global_position
		var sun: DirectionalLight3D = stage.moon_3d if chapter == 4 else stage.sun_3d
		assert(sun.shadow_enabled and sun.light_energy > 0)
		if prefix == "after":
			assert(stage.builder.light_stage == chapter)
			assert((stage.builder._canopy != null) == (chapter < 4))
			assert(sun.shadow_blur >= 1.5 and sun.shadow_normal_bias < 0.85)
			assert(stage.builder._falloff != null)
		var points := [Vector2(0,0),Vector2(1280,2850),Vector2(610,2190),Vector2(1280,3218),Vector2(1100,440)]
		for shot in ["normal","wide","near","area"]:
			stage.use_perspective = shot != "wide"
			stage.active_preset = {"normal":2,"wide":1,"near":3,"area":2}[shot]
			stage.proxy_cam_2d.global_position = points[chapter] if shot == "area" else origin
			stage._update_camera_3d(1.0)
			assert(cam.projection == (Camera3D.PROJECTION_ORTHOGONAL if shot == "wide" else Camera3D.PROJECTION_PERSPECTIVE))
			for i in 8:
				await tree.process_frame
			if DisplayServer.get_name() != "headless":
				await RenderingServer.frame_post_draw
				var img := tree.root.get_texture().get_image()
				assert(img.get_size() == Vector2i(1280,720))
				assert(img.save_png(DIR+"%s_%d_%s.png" % [prefix,chapter,shot]) == OK)
				if shot == "normal":
					var samples := []
					var tick := Time.get_ticks_usec()
					for i in 100:
						await RenderingServer.frame_post_draw
						var now := Time.get_ticks_usec()
						if i >= 10:
							samples.append(now-tick)
						tick = now
					samples.sort()
					print("LIGHT_MEDIAN_US ",chapter," ",samples[45])
		stage.process_mode = Node.PROCESS_MODE_INHERIT
		print("LIGHT_STAGE_OK ",chapter)
	GameManager.go_to_main_menu()
	await tree.scene_changed
	while GameManager.returning_to_menu:
		await tree.process_frame
	await tree.create_timer(0.3).timeout
	print("LIGHT_GATE_PASSED")
	tree.current_scene._quit_game()
