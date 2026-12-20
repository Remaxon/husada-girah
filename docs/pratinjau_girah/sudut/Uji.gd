extends Node

const OUT := "res://docs/pratinjau_girah/sudut/"
@onready var stage = $Girah
@onready var wira: CharacterBody2D = stage.player_tabib
@onready var bahula: CharacterBody2D = stage.player_bahula
var failures := 0
var landing_error := INF
var landing_visible := false

func ticks(n: int) -> void:
	for i in n:
		await get_tree().physics_frame

func _ready() -> void:
	EventBus.camera_switch_finished.connect(sample_landing)
	run.call_deferred()

func sample_landing(id: int) -> void:
	var destination := wira if id == 0 else bahula
	landing_error = stage.proxy_camera.global_position.distance_to(destination.global_position)
	landing_visible = free_view(destination.global_position)

func snap(label: String) -> void:
	await RenderingServer.frame_post_draw
	var im := get_viewport().get_texture().get_image()
	check(label+" PNG",im.save_png(OUT+label+"-%d.png"%get_window().size.x)==OK)

func check(label: String,passed: bool) -> void:
	print("CHECK ",label," ",passed)
	failures += int(not passed)

func tap(action: StringName) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	get_viewport().push_input(event)
	event.pressed = false
	get_viewport().push_input(event)

func keypress(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	get_viewport().push_input(event)
	event.pressed = false
	get_viewport().push_input(event)

func pose_strip(actor: Node2D) -> void:
	var sprite: AnimatedSprite2D = actor.get_node("CharacterSprite")
	var strip := Image.create_empty(128*8,128*3,false,Image.FORMAT_RGBA8)
	strip.fill(Color("#c7b698"))
	for row in 3:
		for sector in 8:
			var gait := "idle" if row==0 else "walk"
			var clip := "%s_%s"%[gait,sprite.GIRAH_DIRECTIONS[sector]]
			var frame_index := 0 if row!=2 else sprite.sprite_frames.get_frame_count(clip)/2
			var tile := sprite.sprite_frames.get_frame_texture(clip,frame_index) as AtlasTexture
			strip.blend_rect(tile.atlas.get_image(),Rect2i(tile.region),Vector2i(128*sector,128*row))
	check("lembar pose "+str(actor.name),strip.save_png(OUT+str(actor.name)+"-pose.png")==OK)

func drive(screen: Vector2,count: int,sprint := false) -> void:
	var v := screen.normalized()
	for pair in [["move_right",v.x],["move_left",-v.x],["move_down",v.y],["move_up",-v.y]]:
		if pair[1] > 0.0001:
			Input.action_press(pair[0],pair[1])
	if sprint:
		Input.action_press("sprint")
	await ticks(count)
	for action in ["move_left","move_right","move_up","move_down","sprint"]:
		Input.action_release(action)
	await ticks(2)

func place(actor: Node2D,p: Vector2) -> void:
	actor.global_position = p
	stage.proxy_camera.global_position = p
	stage.proxy_camera._lead = Vector2.ZERO
	actor.get_node("CharacterSprite")._last_feet = p
	await ticks(4)

func switch_to(id: int) -> void:
	if GameManager.active_character != id:
		landing_error = INF
		tap("switch_character")
		await ticks(42)
		print("Tab id=",id," error saat kendali kembali=",landing_error)
		check("Tab landing %d"%id,GameManager.active_character==id and not GameManager.is_switching_camera and landing_error<0.1 and landing_visible)

func free_view(p: Vector2) -> bool:
	var screen := get_viewport().canvas_transform*p/get_viewport().get_visible_rect().size
	return Rect2(.04,.19,.73,.65).has_point(screen)

func run() -> void:
	seed(218)
	await ticks(14)
	if "film" in OS.get_cmdline_user_args():
		await film()
		get_tree().quit()
		return
	await ticks(220)
	for actor in [wira,bahula]:
		await switch_to(0 if actor == wira else 1)
		if actor == bahula:
			wira.global_position = Vector2(1510,3900)
		await place(actor,Vector2(1640,3815))
		actor.get_node("CharacterSprite").facing_world = Vector2.DOWN
		for polish in [false,true]:
			keypress(KEY_P)
			check("P sprite",stage.polished==polish)
			await ticks(3)
			actor.get_node("CharacterSprite").frame = 0
			print("SPRITE ",actor.name," sole_px=",actor.get_global_transform_with_canvas().origin*Vector2(get_window().size)/get_viewport().get_visible_rect().size)
			await snap("%s-%s"%[actor.name,"poles" if polish else "asli"])
		if get_window().size.x==1280:
			pose_strip(actor)
		for heading: Vector2 in [Vector2.RIGHT,Vector2(1,1),Vector2(-1,-1)]:
			await place(actor,Vector2(1740,3680))
			var actions := ["move_right" if heading.x>0 else "move_left"]
			if heading.y!=0:
				actions.append("move_down" if heading.y>0 else "move_up")
			for action in actions:
				Input.action_press(action)
			var samples := {}
			var sprite: AnimatedSprite2D = actor.get_node("CharacterSprite")
			for step in 60:
				await ticks(1)
				if String(sprite.animation).begins_with("walk_"):
					samples[sprite.frame]=true
			for action in actions:
				Input.action_release(action)
			check("%s siklus %s"%[actor.name,heading],samples.size()==12 and not sprite.flip_h)
			await ticks(2)
	# Fixed world positions and facing for all three orientations.
	for i in 3:
		await switch_to(1 if i == 2 else 0)
		var actor := bahula if i == 2 else wira
		await place(actor,stage.MARKS[i])
		actor.get_node("CharacterSprite").facing_world = Vector2.DOWN
		for a in 3:
			var fixed_pos := actor.global_position
			keypress(KEY_1+a)
			check("sudut di posisi sama",stage.angle_index==a and fixed_pos.is_equal_approx(actor.global_position))
			await ticks(3)
			await snap("%s-%02d"%[["balai","koridor","jembatan"][i],stage.ANGLES[a]])
	for a in 3:
		stage.set_angle(a)
		var label := str(stage.ANGLES[a])
		await switch_to(1)
		await place(bahula,Vector2(2325,1560))
		var start := bahula.global_position
		await drive(Vector2.UP,9)
		var heading: Vector2 = stage.projection.basis_xform(bahula.global_position-start).normalized()
		check(label+" W menuju atas",heading.dot(Vector2.UP)>0.98)
		await place(bahula,Vector2(2325,1560))
		await drive(stage.projection.basis_xform(Vector2.RIGHT),59,true)
		check(label+" seberang timur",bahula.position.x>2580 and absf(bahula.position.y-1560)<6)
		await drive(stage.projection.basis_xform(Vector2.LEFT),60,true)
		check(label+" seberang barat",bahula.position.x<2385 and absf(bahula.position.y-1560)<6)
		await place(bahula,Vector2(2350,1480))
		await drive(stage.projection.basis_xform(Vector2.RIGHT),40,true)
		check(label+" tepi air menahan di luar dek",bahula.position.x>2380 and bahula.position.x<2420)
		var arrow: Node2D = stage.quest_pointer.arrow_pivot
		var arrow_on_screen := arrow.get_global_transform_with_canvas().x.normalized()
		var target_dir: Vector2 = stage.projection.basis_xform(stage.quest_pointer.global_position-bahula.global_position).normalized()
		check(label+" arah panah",stage.quest_pointer.visible and arrow_on_screen.dot(target_dir)>.99)
		await place(bahula,Vector2(2350,1560))
		await drive(Vector2.RIGHT,5)
		tap("attack")
		check(label+" tebas kanan",stage.projection.basis_xform(bahula.facing_dir).normalized().dot(Vector2.RIGHT)>.99)
		Input.action_press("move_up")
		tap("dash")
		start = bahula.global_position
		await ticks(11)
		Input.action_release("move_up")
		heading = stage.projection.basis_xform(bahula.global_position-start).normalized()
		check(label+" dash atas",heading.dot(Vector2.UP)>.98)
		await switch_to(0)
		for front in [false,true]:
			await place(wira,Vector2(1190,3936 if front else 3750))
			await drive(stage.projection.basis_xform(Vector2.RIGHT),20)
			check(label+" urutan balai "+str(front),(wira.z_index>stage.hall.z_index)==front)
			var sprite: Node2D = wira.get_node("CharacterSprite")
			check(label+" pijak",sprite.to_global(Vector2(0,28)).distance_to(wira.global_position)<0.01)
		await place(wira,Vector2(1600,3850))
		await drive(stage.projection.basis_xform(Vector2.UP),21,true)
		var after_turn := Vector2(1700,3680)
		check(label+" jalan sesudah tikungan",free_view(after_turn))
		start = wira.global_position
		await drive(stage.projection.basis_xform(Vector2.RIGHT),16,true)
		check(label+" belok timur",wira.global_position.x-start.x>70)
		await place(wira,Vector2(1350,2780))
		await drive(stage.projection.basis_xform(Vector2.UP),33,true)
		check(label+" batas luar Wira",wira.position.y>=2700)
		await place(wira,Vector2(1600,2780))
		await drive(stage.projection.basis_xform(Vector2.UP),33,true)
		check(label+" koridor Wira",wira.position.y<2700)
		bahula.global_position=Vector2(2480,1560)
		await switch_to(1)
		check(label+" tokoh tujuan dalam HUD",free_view(bahula.global_position))
	var mini = stage.game_hud._minimap_control
	check("minimap lokasi gerbang dan dua dek",mini.north_gate_node==stage.north_gate and mini.bridge_rects.size()==2 and mini.bridge_rects[0].has_point(stage.MARKS[2]))
	check("utara minimap",mini._to_mini(Vector2(1600,1500)).y<mini._to_mini(Vector2(1600,2000)).y)
	for herb in stage.herbs_container.get_children():
		if herb.is_danger_zone:
			bahula.global_position=herb.global_position
			herb.interact(bahula)
	check("panen",GameManager.get_bahula_pouch_total()>0)
	await place(bahula,Vector2(1610,2735))
	check("setor",GameManager.get_bahula_pouch_total()==0)
	await switch_to(0)
	var recipes := [["kunyit","asam_jawa"],["jahe_merah","daun_sirih"],["jahe_merah","kencur"],["akar_alang_alang","bunga_melati"]]
	for i in 4:
		var p = stage.patients_container.get_child(i)
		wira.global_position=p.global_position+Vector2(25,0)
		p.interact(wira)
		check("racik %d"%i, GameManager.brew_potion_into_pouch(recipes[i]).ok)
		p.interact(wira)
		check("gerbang %d/4"%(i+1),GameManager.cured_patients==i+1 and stage.north_gate.is_unlocked==(i==3))
	print("TOTAL FAILURES ",failures)
	get_tree().quit(int(failures>0))

func film() -> void:
	await place(wira,Vector2(1450,3915))
	await ticks(32)
	await drive(Vector2.RIGHT,44)
	await drive(Vector2(1,-1),42)
	stage.set_angle(1)
	await ticks(24)
	await drive(Vector2.UP,38,true)
	await drive(Vector2.RIGHT,24,true)
	await ticks(18)
	bahula.global_position = Vector2(2320,1560)
	tap("switch_character")
	await ticks(46)
	await drive(stage.projection.basis_xform(Vector2.RIGHT),43)
	await drive(stage.projection.basis_xform(Vector2.RIGHT),30,true)
	await drive(Vector2(1,1),30)
	await drive(Vector2.DOWN,14)
	await ticks(24)
	tap("switch_character")
	await ticks(46)
