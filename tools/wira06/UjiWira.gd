extends Node
## F6 dari UjiWira.tscn. Tidak mengganti scene utama, sprite asli atau kontrol Stage 1.
@onready var stage = $Stage01_DesaGirah
@onready var wira: CharacterBody2D = stage.player_tabib
@onready var hero: AnimatedSprite2D = wira.get_node("CharacterSprite")
@onready var camera: Camera2D = stage.proxy_camera
var test_sprite := Sprite2D.new()
var poses: Array[Texture2D] = []
var original_zoom: Vector2
var show_original := false
var forced := -1
var side := 0
var folder: String
var failed := false
var frames := 0
var video := false
var jarak_uji := false
@onready var penunjuk: Node2D = stage.quest_pointer

func _ready() -> void:
	# Jalankan setelah QuestPointer menghitung posisi standar tiap frame.
	process_priority = 50
	original_zoom = camera.zoom
	for direction in ["depan", "belakang"]:
		var art := Image.new()
		var file := "res://tools/wira06/seni/mini/Wira-%s.png" % direction
		if art.load_png_from_buffer(FileAccess.get_file_as_bytes(file)) != OK or art.get_size() != Vector2i(128, 128):
			push_error("Periksa " + file)
			get_tree().quit(1)
			return
		poses.append(ImageTexture.create_from_image(art))
	test_sprite.name = "StudiWira06"
	test_sprite.texture_filter = hero.texture_filter
	wira.add_child(test_sprite)
	_sync()
	if "--wira-test" in OS.get_cmdline_user_args():
		video = "--rekam" in OS.get_cmdline_user_args()
		_run.call_deferred()

func _process(_delta: float) -> void:
	_sync()
	if jarak_uji and penunjuk.visible and GameManager.active_character == GameManager.ActiveCharacter.TABIB:
		var selisih := penunjuk.global_position - wira.global_position
		var arah := selisih.normalized()
		# Pertahankan sudut penunjuk. Beri ruang bagi teks saat target berada di utara.
		var ekstra := 60.0 * smoothstep(0.05, 0.65, -arah.y)
		penunjuk.global_position += arah * ekstra

func _sync() -> void:
	if absf(wira.velocity.y) > 1:
		side = int(wira.velocity.y < 0)
	test_sprite.texture = poses[side if forced == -1 else forced]
	test_sprite.transform = hero.transform
	test_sprite.modulate = hero.modulate
	test_sprite.z_index = hero.z_index
	hero.visible = show_original
	test_sprite.visible = not show_original

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_F1: show_original = not show_original
			KEY_F2: forced = (forced + 2) % 3 - 1
			KEY_F3: camera.zoom = Vector2.ONE * 1.35 if camera.zoom == original_zoom else original_zoom
			KEY_F4: jarak_uji = not jarak_uji
			_: return
		_sync()
		get_viewport().set_input_as_handled()

func _check(ok: bool, what: String) -> void:
	print("WIRA06 ", "PASS " if ok else "FAIL ", what)
	if not ok:
		failed = true

func _shot(label: String) -> void:
	var image := get_viewport().get_texture().get_image()
	if image == null or image.is_empty() or image.save_png(folder.path_join(label + ".png")) != OK:
		failed = true
		push_error("Tangkapan gagal " + label)
	if not label.begins_with("gerak"):
		print("WIRA06 ", label, " pos ", wira.global_position, " kamera ", camera.get_screen_center_position(), " zoom ", camera.zoom.x, " layar ", wira.get_global_transform_with_canvas().origin, " pose ", side if forced == -1 else forced)

func _wait(n: int, record := false) -> void:
	for i in n:
		await RenderingServer.frame_post_draw
		if record and video:
			if frames % 3 == 0:
				_shot("gerak%04d" % floori(frames / 3.0))
			frames += 1

func _run() -> void:
	stage.get_node("AudioGirah/Musik").stop()
	await _wait(2)
	var resolution := get_viewport().get_texture().get_image().get_size()
	folder = ProjectSettings.globalize_path("res://.godot/wira06-%dx%d-%d" % [resolution.x, resolution.y, Time.get_ticks_msec()])
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		get_tree().quit(1)
		return
	print("WIRA06 OUTPUT ", folder)
	await _wait(12)
	_check(camera == get_viewport().get_camera_2d() and stage.use_environment_art and stage.game_hud.visible, "Stage 1, kamera dan HUD aktif")
	_check(original_zoom.is_equal_approx(Vector2.ONE * 1.15) and hero.scale.is_equal_approx(Vector2.ONE * 0.76), "zoom dan skala asli")
	show_original = true
	await _wait(3)
	_shot("01-awal")
	show_original = false
	await _wait(3)
	_shot("02-wira")
	camera.zoom = Vector2.ONE * 1.35
	await _wait(4)
	_shot("03-dekat")
	camera.zoom = original_zoom
	await _wait(14, true)
	var start := wira.global_position
	Input.action_press("move_up")
	# Keluar dari garis sumur di (1260, 3330) sebelum sprint lurus.
	Input.action_press("move_left")
	await _wait(40, true)
	Input.action_release("move_left")
	var walk := wira.global_position
	_shot("04-jalan")
	_check(walk.y < start.y - 70 and camera.get_screen_center_position().y < start.y - 50 and test_sprite.texture == poses[1], "kamera mengikuti jalan dan tampak belakang")
	Input.action_press("sprint")
	await _wait(33, true)
	_shot("05-lari")
	_check(wira.is_sprinting and wira.global_position.y < walk.y - 90 and camera.global_position.y < wira.global_position.y, "sprint dan arah pandang mendahului pemain")
	Input.action_release("sprint")
	Input.action_release("move_up")
	await _wait(40, true)
	var drift := camera.get_screen_center_position().distance_to(wira.global_position)
	print("WIRA06 ", "PASS" if drift < 3 else "FAIL", " sisa setelah 40 frame < 3 unit, aktual ", drift)
	var recovery := 40
	while recovery < 90 and camera.get_screen_center_position().distance_to(wira.global_position) >= 3:
		await _wait(1, true)
		recovery += 1
	_check(camera.get_screen_center_position().distance_to(wira.global_position) < 3, "kamera kembali ke pemain pada frame %d" % recovery)
	Input.action_press("move_down")
	Input.action_press("move_left")
	await _wait(37, true)
	Input.action_release("move_down")
	Input.action_release("move_left")
	await _wait(24, true)
	_check(side == 0 and test_sprite.texture == poses[0], "kembali tampak depan")
	_check(GameManager.request_switch_character(), "permintaan pindah ke Bahula")
	await _wait(48, true)
	_shot("06-bahula")
	_check(GameManager.active_character == GameManager.ActiveCharacter.BAHULA and camera.global_position.distance_to(stage.player_bahula.global_position) < 5, "kamera pada Bahula")
	_check(GameManager.request_switch_character(), "permintaan kembali ke Wira")
	await _wait(49, true)
	_check(GameManager.active_character == GameManager.ActiveCharacter.TABIB and camera.global_position.distance_to(wira.global_position) < 5, "kamera pada Wira")
	# Inspeksi sudut peta secara terpisah. Tidak menulis progres, tidak membuka gerbang.
	var spots := {
		"07-pusat": Vector2(1150,3330), "08-gerbang": Vector2(1600,2710),
		"09-rumah-1": Vector2(1150,3020), "10-rumah-2": Vector2(740,3350),
		"11-rumah-3": Vector2(799,3710), "12-rumah-4": Vector2(1790,3350),
		"13-jembatan-utara": Vector2(2465,1580), "14-jembatan-selatan": Vector2(2465,2110),
		"15-hutan": Vector2(1600,2100), "16-utara": Vector2(1600,240),
		"17-barat": Vector2(390,1700), "18-timur": Vector2(2800,1520),
		"19-selatan": Vector2(1270,4010)
	}
	wira.set_physics_process(false)
	stage.player_bahula.set_physics_process(false)
	stage.enemies_container.process_mode = Node.PROCESS_MODE_DISABLED
	for label in spots:
		wira.global_position = spots[label]
		stage.player_bahula.global_position = wira.global_position + Vector2(-88,25)
		camera.global_position = wira.global_position
		camera.reset_smoothing()
		forced = 1 if label in ["08-gerbang","14-jembatan-selatan","16-utara","17-barat"] else 0
		await _wait(5)
		var feet := wira.get_global_transform_with_canvas().origin
		_check(get_viewport().get_visible_rect().has_point(feet) and get_viewport().get_visible_rect().has_point(feet - Vector2(0,78)), label + " dalam viewport")
		_shot(label)
		if label == "07-pusat":
			jarak_uji = true
			await _wait(2)
			_shot("07-usulan")
			var teks: Label = penunjuk.get_node("TargetLabel")
			var area_wira := Rect2(wira.global_position - Vector2(29, 66), Vector2(58, 67))
			_check(penunjuk.visible and not teks.get_global_rect().intersects(area_wira), "usulan jarak penunjuk di pusat")
			jarak_uji = false
	set_process(false)
	set_process_input(false)
	stage.queue_free()
	await _wait(6)
	print("WIRA06 DONE fungsi ", "FAIL" if failed else "PASS")
	get_tree().quit(1 if failed else 0)
