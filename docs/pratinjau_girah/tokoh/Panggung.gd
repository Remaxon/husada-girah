extends Node

const OUTPUT := "res://docs/pratinjau_girah/tokoh/"
const MARK := Vector2(1590, 3635)
var failures := 0
@onready var stage = $Girah

func _ready() -> void:
	run.call_deferred()

func wait_ticks(n: int) -> void:
	for i in n:
		await get_tree().physics_frame

func run() -> void:
	var args := OS.get_cmdline_user_args()
	var mode := args[0] if args.size() else "sesudah"
	for actor in [stage.player_tabib,stage.player_bahula]:
		if actor == stage.player_bahula:
			GameManager.request_switch_character()
			await wait_ticks(40)
		actor.global_position = MARK
		stage.proxy_camera.global_position = MARK
		# Normalize facing before positioning for the registered still.
		Input.action_press("move_down")
		await wait_ticks(4)
		Input.action_release("move_down")
		actor.global_position = MARK
		if actor.get_node("CharacterSprite").gait_atlas:
			actor.get_node("CharacterSprite")._last_feet = MARK
		await wait_ticks(30)
		var sprite: AnimatedSprite2D = actor.get_node("CharacterSprite")
		sprite.set_frame_and_progress(0,0)
		if mode != "film":
			await RenderingServer.frame_post_draw
			var file := "%s%s-%s-%d.png" % [OUTPUT,mode,actor.name,get_window().size.x]
			print("STILL ",file," ",get_viewport().get_texture().get_image().save_png(file))
		if mode == "sebelum":
			continue
		# Film the strides on the open east lane, clear of the tree beside the still mark.
		actor.global_position = Vector2(2320,3650)
		stage.proxy_camera.global_position = actor.global_position
		await wait_ticks(18)
		for leg in [["right","",false,62],["up","",false,30],["up","left",false,46],["down","left",true,46],["right","",true,55],["up","",true,31]]:
			var keys := ["move_"+str(leg[0])]
			if leg[1] != "":
				keys.append("move_"+str(leg[1]))
			if leg[2]:
				keys.append("sprint")
			for key in keys:
				Input.action_press(key)
			var previous_phase := -1.0
			var preceding_clip: StringName = &""
			var previous_point := Vector2.ZERO
			var max_slip := 0.0
			var samples := 0
			var cycles := 0
			var axis := Input.get_vector("move_left","move_right","move_up","move_down").normalized()
			var stride := (147.0 if leg[2] else 98.0) / Vector2(axis.x,2.0*axis.y).length()
			var support := 0.36 if leg[2] else 0.52
			for tick in leg[3]:
				await wait_ticks(1)
				var phase := sprite.frame / 24.0
				if tick > 2 and phase < previous_phase:
					cycles += 1
				# Reconstruct the planted sole from the baked stance curve and displayed frame.
				var point := sprite.to_global(sprite.offset + axis * stride * (support * 0.5-phase))
				var facing_axis := Vector2.from_angle(PI/2 - sprite._visible_sector*PI/4)
				if tick > 2 and axis.dot(facing_axis) > 0.999 and preceding_clip == sprite.animation and phase < support and phase >= previous_phase and previous_phase >= 0:
					samples += 1
					max_slip = maxf(max_slip,point.distance_to(previous_point))
				previous_point = point
				previous_phase = phase
				preceding_clip = sprite.animation
			print("STANCE ",samples," cycles=",cycles," max_drift_world=",max_slip)
			if samples == 0 or cycles == 0 or max_slip > 0.15 or sprite.flip_h:
				failures += 1
			print(actor.name," ",sprite.animation," ",sprite.frame," ",actor.global_position)
			for key in keys:
				Input.action_release(key)
		await wait_ticks(3)
		if not str(sprite.animation).begins_with("settle_"):
			failures += 1
		await wait_ticks(15)
		if not str(sprite.animation).begins_with("idle_"):
			failures += 1
		if actor == stage.player_bahula:
			Input.action_press("move_right")
			await wait_ticks(3)
			send_action("attack")
			await wait_ticks(3)
			print("SLASH ",actor.slash_visual.visible, " direction ",actor.attack_pivot.rotation)
			if not actor.slash_visual.get_node("SabitTebasan").is_visible_in_tree() or absf(actor.attack_pivot.rotation)>0.01:
				failures += 1
			if mode == "sesudah":
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png(OUTPUT+"tebas-%d.png" % get_window().size.x)
			send_action("dash")
			await wait_ticks(3)
			print("DASH ",actor._dash_timer, " direction ",actor._dash_dir)
			if not actor.get_node("JejakDash").visible or actor._dash_dir != Vector2.RIGHT:
				failures += 1
			if mode == "sesudah":
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png(OUTPUT+"dash-%d.png" % get_window().size.x)
			Input.action_release("move_right")
			await wait_ticks(30)
	print("FAILURES ",failures)
	get_tree().quit(failures)

func send_action(action: StringName) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	get_viewport().push_input(event)
	event.pressed = false
	get_viewport().push_input(event)
