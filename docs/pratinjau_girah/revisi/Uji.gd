extends Node

const OUTPUT := "res://docs/pratinjau_girah/revisi/"
@onready var stage = $Girah
@onready var wira = stage.player_tabib
@onready var bahula = stage.player_bahula
@onready var camera = stage.proxy_camera

func frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame

func save_view(label: String) -> void:
	await RenderingServer.frame_post_draw
	var result := get_viewport().get_texture().get_image().save_png(OUTPUT + label + ".png")
	print(label, " save=", result)

func _ready() -> void:
	test.call_deferred()

func test() -> void:
	seed(314)
	var args := OS.get_cmdline_user_args()
	var phase := args[0] if args.size() else "sesudah"
	if phase == "film":
		await record_route()
		get_tree().quit()
		return
	if phase == "pijakan":
		await test_footing()
		get_tree().quit(int(failures > 0))
		return
	var width := get_window().size.x
	var zooms := [1.0] if phase == "sebelum" else [1.0, 1.15, 1.22]
	var points := [Vector2(1330,3830), Vector2(818,2060), Vector2(2480,1560)]
	for i in points.size():
		if i == 1:
			GameManager.request_switch_character()
			await frames(40)
		var actor = wira if i == 0 else bahula
		actor.global_position = points[i]
		camera.global_position = points[i]
		await frames(12)
		for z in zooms:
			camera.zoom = Vector2.ONE * z
			await frames(3)
			await save_view("%s-%s-%d-%.2f" % [phase, ["desa","hutan","jembatan"][i], width, z])
	if phase == "sesudah":
		await regressions()
		await test_footing()
	get_tree().quit(int(failures > 0))

var failures := 0

func check(label: String, ok: bool) -> void:
	print("CHECK ", label, " ", ok)
	failures += int(not ok)

func stride(actions: Array, ticks: int) -> void:
	for action in actions:
		Input.action_press(action)
	await frames(ticks)
	for action in actions:
		Input.action_release(action)
	await frames(1)

func tap(action: StringName) -> void:
	var key := InputEventAction.new()
	key.action = action
	key.pressed = true
	get_viewport().push_input(key)
	key.pressed = false
	get_viewport().push_input(key)

func record_route() -> void:
	wira.global_position = Vector2(1300,3925)
	bahula.global_position = wira.global_position + Vector2(-70, 35)
	camera.global_position = wira.global_position
	await frames(24)
	await stride(["move_right"], 68)
	await stride(["move_up", "sprint"], 198)
	await frames(12)
	tap("switch_character")
	await frames(40)
	await stride(["move_up","sprint"], 99)
	await stride(["move_right","sprint"], 129)
	await stride(["move_right"], 23)
	tap("switch_character")
	await frames(65)

# Sample the part of the HUD-free gameplay rectangle shared by both window sizes.
func visible_playfield(world_pos: Vector2) -> bool:
	var p: Vector2 = (camera.get_canvas_transform() * world_pos) / get_viewport().get_visible_rect().size
	return Rect2(.02,.15,.75,.72).has_point(p)

func regressions() -> void:
	for z in [1.0,1.15,1.22]:
		camera.zoom = Vector2.ONE * z
		bahula.global_position = Vector2(777,1680)
		camera.global_position = bahula.global_position
		await stride(["move_down","sprint"], 28)
		check("tikungan 0,5 s zoom %.2f" % z, visible_playfield(Vector2(830,2090)))
		for id in ["Boar03_SarangBarat","Snake03_ReruntuhanUtara"]:
			var enemy = stage.get_node("Enemies/" + id)
			bahula.global_position = enemy.global_position + Vector2(-215, 0)
			camera.global_position = bahula.global_position
			var sign_seen := false
			for tick in 100:
				await frames(1)
				var cue: bool = enemy._state == enemy.State.TELEGRAPH if id.begins_with("Boar") else enemy.velocity.length() > enemy.chase_speed
				if cue:
					sign_seen = visible_playfield(enemy.global_position - Vector2(0,20)) and visible_playfield(bahula.global_position + Vector2.DOWN*119)
					if is_equal_approx(z,1.15):
						await save_view("%s-%d" % [id,get_window().size.x])
					break
			check("%s isyarat dan tujuan dash %.2f" % [id,z], sign_seen)
			Input.action_press("move_down")
			var dash_start: Vector2 = bahula.global_position
			tap("dash")
			await frames(14)
			check("dash mendarat %.2f" % z,bahula.global_position.y - dash_start.y > 90.0 and visible_playfield(bahula.global_position))
			Input.action_release("move_down")
			tap("attack")
			bahula.global_position = Vector2(1600,2060)
			await frames(80)
	camera.zoom = Vector2.ONE * 1.15
	for y in [1560,2090]:
		bahula.global_position = Vector2(2340,y)
		await stride(["move_right","sprint"], 46)
		check("jembatan %d" % y, bahula.global_position.x > 2560.0)
	var mini = stage.game_hud._minimap_control
	for rect in mini.bridge_rects:
		check("ikon jembatan",mini._rect_to_mini(rect).has_point(mini._to_mini(rect.get_center())))
	check("pemain dan kamera minimap", mini.tabib_node == wira and mini.bahula_node == bahula and mini.camera_node == camera)
	for herb in stage.herbs_container.get_children():
		if herb.is_danger_zone:
			bahula.global_position = herb.global_position
			herb.interact(bahula)
	check("kantong berisi",GameManager.get_bahula_pouch_total() > 0)
	bahula.global_position = Vector2(1610,2735)
	await frames(3)
	check("setor",GameManager.get_bahula_pouch_total() == 0)
	bahula.global_position = Vector2(2480,1560)
	camera.global_position = bahula.global_position
	tap("switch_character")
	await frames(38)
	check("Tab jauh mendarat",camera.global_position.distance_to(wira.global_position) < 5.0)
	wira.global_position = Vector2(1350,2770)
	await stride(["move_up","sprint"], 28)
	check("batas Wira",wira.global_position.y >= 2700)
	wira.global_position = Vector2(1600,2770)
	await stride(["move_up","sprint"], 28)
	check("koridor Wira",wira.global_position.y < 2700)
	var recipes := [["kunyit","asam_jawa"],["jahe_merah","daun_sirih"],["jahe_merah","kencur"],["akar_alang_alang","bunga_melati"]]
	for i in 4:
		var patient = stage.patients_container.get_child(i)
		wira.global_position = patient.global_position + Vector2(25,0)
		patient.interact(wira)
		check("racik %d" % i,GameManager.brew_potion_into_pouch(recipes[i]).ok)
		patient.interact(wira)
		check("gerbang %d/4" % (i+1),GameManager.cured_patients == i+1 and stage.north_gate.is_unlocked == (i == 3))

func test_footing() -> void:
	for actor in [wira, bahula]:
		if actor == bahula:
			tap("switch_character")
			await frames(38)
		for y in [3278,3109]:
			actor.global_position = Vector2(1175,y)
			camera.global_position = actor.global_position
			Input.action_press("move_right")
			await frames(16)
			var sprite: AnimatedSprite2D = actor.get_node("CharacterSprite")
			check("%s %d pose jalan" % [actor.name,y],sprite.animation == &"walk_right")
			var foot := sprite.to_global(Vector2(0,28))
			check("pijak dan bayang",foot.distance_to(actor.get_node("Shadow").global_position)<0.1)
			await save_view("pijak-%s-%d-%d" % [actor.name,y,get_window().size.x])
			Input.action_release("move_right")
			await frames(4)
		for v in ["move_up","move_down"]:
			actor.global_position = Vector2(1600,3650)
			Input.action_press(v)
			Input.action_press("move_left")
			Input.action_press("sprint")
			await frames(12)
			var clip: String = actor.get_node("CharacterSprite").animation
			check(clip,clip == ("sprint_up_left" if v == "move_up" else "sprint_down_left") and not actor.get_node("CharacterSprite").flip_h)
			for action in [v,"move_left","sprint"]:
				Input.action_release(action)
