extends Node

const DIR := "res://.godot/ratna-look/"
const ORIGINAL := preload("res://assets/stage3_3d/karakter/ratna_manggali_p1.glb")
var tree: SceneTree

func _ready() -> void:
	tree = get_tree()
	if not OS.get_cmdline_user_args().has("--uji-ratna"):
		tree.quit(2)
		return
	tree.current_scene = null
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	GameManager._checkpoint_path = DIR+"scratch.dat"
	run.call_deferred()

func run() -> void:
	for chapter in [3,4]:
		assert(GameManager.go_to_stage(chapter) == OK)
		await tree.scene_changed
		for i in 5:
			await tree.process_frame
		var stage = tree.current_scene
		var sim = stage.get_node("Simulasi2D")
		sim.dialogue.finish_lines()
		var npc: Dictionary = stage.ratna_3d
		var center: Vector2 = stage.ratna_2d.global_position
		for offset in [Vector2(30,60),Vector2(0,320)]:
			sim.player_tabib.global_position = center + offset
			for i in 5:
				await tree.process_frame
			assert(npc.cur_anim == ("sapa" if offset.y == 60 else "diam"))
		stage.process_mode = Node.PROCESS_MODE_DISABLED
		var current: Node3D = npc.body.get_child(0)
		var old := ORIGINAL.instantiate() as Node3D
		old.scale = current.scale
		npc.body.add_child(old)
		stage.builder.apply_s3_character_materials(old)
		var original: AnimationPlayer = old.find_children("*","AnimationPlayer",true,false)[0]
		var anim: AnimationPlayer = npc.anim
		assert(anim.get_animation_list() == original.get_animation_list())
		var rig: Skeleton3D = current.find_children("*","Skeleton3D",true,false)[0]
		var ref: Skeleton3D = old.find_children("*","Skeleton3D",true,false)[0]
		assert(rig.get_bone_count() == ref.get_bone_count())
		for i in rig.get_bone_count():
			assert(rig.get_bone_name(i) == ref.get_bone_name(i))
			assert(rig.get_bone_rest(i).is_equal_approx(ref.get_bone_rest(i)))
		var skirt := current.find_child("Ratna_Kain",true,false) as MeshInstance3D
		assert(skirt.get_active_material(0).get_shader_parameter("finish") == 2)
		for layer in stage.find_children("*","CanvasLayer",true,false):
			layer.hide()
		stage.quest_arrow_3d.hide()
		var cam: Camera3D = stage.cam_3d
		var focus: Vector3 = npc.root.global_position + Vector3.UP * 0.9
		cam.look_at_from_position(focus + stage.cam_dir * 24.5, focus, Vector3.UP)
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		for shot in ["front","back","greeting","detail"]:
			npc.root.rotation_degrees.y = 200 if shot == "back" else 15
			cam.size = 4.0 if shot == "detail" else 12.1
			var clip := "Sapa" if shot == "greeting" else "Diam"
			assert(anim.get_animation(clip).length == original.get_animation(clip).length)
			for player: AnimationPlayer in [anim,original]:
				player.play(clip,0.0)
				player.seek(player.current_animation_length * 0.45,true)
				player.pause()
			for i in rig.get_bone_count():
				assert(rig.get_bone_pose(i).is_equal_approx(ref.get_bone_pose(i)))
			for label in ["before","after"]:
				current.visible = label == "after"
				old.visible = not current.visible
				for i in 3:
					await tree.process_frame
				if DisplayServer.get_name() != "headless":
					await RenderingServer.frame_post_draw
					var img := tree.root.get_texture().get_image()
					assert(img.save_png(DIR+"%s_%d_%s.png" % [label,chapter,shot]) == OK)
		print("RATNA_LOOK_OK ",chapter)
		stage.process_mode = Node.PROCESS_MODE_INHERIT
	GameManager.go_to_main_menu()
	await tree.scene_changed
	while GameManager.returning_to_menu:
		await tree.process_frame
	await tree.create_timer(0.3).timeout
	print("RATNA_GATE_PASSED")
	tree.current_scene._quit_game()
