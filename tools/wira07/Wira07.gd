extends Node
## F6. Pasang visual hanya di scene pembanding ini. Semua koordinat logika tetap milik Stage 1.
const SCALE := 0.415
const CLOSE := 1.76
const ROOT := "res://tools/wira07/seni/"
@onready var stage = $Stage01_DesaGirah
@onready var wira: CharacterBody2D = stage.player_tabib
@onready var hero: AnimatedSprite2D = wira.get_node("CharacterSprite")
@onready var camera: Camera2D = stage.proxy_camera
@onready var penunjuk: Node2D = stage.quest_pointer
@onready var env = stage.get_node("Entities/LingkunganGirah")
var test_sprite := Sprite2D.new()
var original_zoom: Vector2
var sheets := {}
var tegak := {}
var opacity := {}
var original := false
var dekat := true
var tinggi := true
var side := 0
var fase := 0.0
var aksi := "diam"
var last: Vector2
var folder: String
var failed := false
var frames := 0
var video := false
var frozen := false
var ratio := 1.0

func _ready() -> void:
	process_priority = 50
	original_zoom = camera.zoom
	last = wira.global_position
	for angle in [55, 28]:
		for act in ["diam","jalan","lari"]:
			var art := Image.new()
			var key := "%s-%d" % [act,angle]
			var file := ROOT + key + ".png"
			if art.load_png_from_buffer(FileAccess.get_file_as_bytes(file)) != OK or art.get_size() != Vector2i(2048 if act == "diam" else 4096,2560):
				push_error("Periksa " + file)
				get_tree().quit(1)
				return
			sheets[key] = ImageTexture.create_from_image(art)
	test_sprite.name = "Wira07"
	test_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	test_sprite.vframes = 8
	wira.add_child(test_sprite)
	for prop in env._foreground:
		tegak[prop] = prop.transform
		opacity[prop] = prop.modulate.a
	for node in stage.find_children("*","Node2D",true,false):
		if node.name in [&"CharacterSprite",&"IlustrasiWarga",&"IlustrasiHewan",&"IlustrasiPapan"] and node != hero:
			tegak[node] = node.transform
	_camera()
	if "--wira-test" in OS.get_cmdline_user_args():
		video = "--rekam" in OS.get_cmdline_user_args()
		_run.call_deferred()

func _camera() -> void:
	# Lantai dasar dinormalisasi ke elevasi 55 derajat. Tegakkan benda menurut titik kakinya.
	ratio = 1.0 if tinggi or original else sin(deg_to_rad(28.0))/sin(deg_to_rad(55.0))
	var zoom := CLOSE if dekat else original_zoom.x
	camera.zoom = Vector2(zoom,zoom*ratio)
	for node: Node2D in tegak:
		if not is_instance_valid(node):
			continue
		var base: Transform2D = tegak[node]
		var result := base.scaled(Vector2(1.0,1.0/ratio))
		if node.get_parent() == env:
			result.origin = base.origin
			# Pendekatan untuk bagian atap rumah yang turut memendek pada sumbu tanah.
			if node.name.begins_with("Rumah"):
				result.y *= lerpf(ratio,1.0,0.45)
		node.transform = result
	penunjuk.scale.y = 1.0/ratio
	test_sprite.offset = Vector2(0,-51 if tinggi else -91)
	test_sprite.scale = Vector2(SCALE, SCALE/ratio)
	_sync()

func _physics_process(delta: float) -> void:
	var diff := wira.global_position-last
	last = wira.global_position
	if not frozen and not get_tree().paused:
		if diff.length_squared() > 0.001 and diff.length() < 60:
			side = posmod(roundi(atan2(diff.x,diff.y)/(PI/4)),8)
			if aksi == "diam":
				fase = 0
			aksi = "lari" if wira.is_sprinting else "jalan"
			# Jarak satu siklus sesuai tumpuan kaki pada model, dalam unit bidang tanah.
			var step := (710.0 if aksi == "lari" else 535.0) * SCALE * 0.43
			fase = fposmod(fase + Vector2(diff.x,diff.y/sin(deg_to_rad(55.0))).length()/step,1.0)
		else:
			if aksi != "diam":
				fase = 0.0
			aksi = "diam"
			fase = fposmod(fase+delta/1.6,1.0)

func _process(_delta: float) -> void:
	_sync()
	# Stage mengatur self_modulate untuk benda penghalang. Tambahkan reduksi saat bertumpuk.
	for prop: Sprite2D in env._foreground:
		var blend := 0.0
		if not original and GameManager.active_character == GameManager.ActiveCharacter.TABIB:
			blend = 1.0 - smoothstep(0.42,1.0,prop.self_modulate.a)
		prop.modulate.a = float(opacity[prop]) * lerpf(1.0,0.32,blend)
	if not original and penunjuk.visible and GameManager.active_character == GameManager.ActiveCharacter.TABIB:
		var arah := (penunjuk.global_position - wira.global_position).normalized()
		penunjuk.global_position += arah * ((60.0/ratio)*smoothstep(0.05,0.65,-arah.y)+10.0)

func _sync() -> void:
	var key := "%s-%d" % [aksi,55 if tinggi else 28]
	test_sprite.texture = sheets[key]
	test_sprite.hframes = 8 if aksi == "diam" else 16
	test_sprite.frame_coords = Vector2i(floori(fase*test_sprite.hframes),side)
	test_sprite.modulate = hero.modulate
	test_sprite.z_index = hero.z_index
	hero.visible = original
	test_sprite.visible = not original

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_F1: original = not original
			KEY_F2:
				tinggi = not tinggi
				original = false
			KEY_F3: dekat = not dekat
			KEY_F4:
				tinggi = true
				dekat = true
				original = false
			_: return
		_camera()
		get_viewport().set_input_as_handled()

func _check(ok: bool, what: String) -> void:
	print("WIRA07 ", "PASS " if ok else "FAIL ", what)
	if not ok:
		failed = true

func _shot(label: String) -> void:
	var image := get_viewport().get_texture().get_image()
	if image == null or image.is_empty() or image.save_png(folder.path_join(label + ".png")) != OK:
		failed = true
		push_error("Tangkapan gagal " + label)
	if not label.begins_with("gerak"):
		print("WIRA07 ", label, " pos ", wira.global_position, " kamera ", camera.get_screen_center_position(), " zoom ", camera.zoom.x, " layar ", wira.get_global_transform_with_canvas().origin, " pose ", side, " ", aksi, " tinggi ", tinggi)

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
	folder = ProjectSettings.globalize_path("res://.godot/wira07-%dx%d-%d" % [resolution.x, resolution.y, Time.get_ticks_msec()])
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		get_tree().quit(1)
		return
	print("WIRA07 OUTPUT ", folder)
	await _wait(12)
	_check(camera == get_viewport().get_camera_2d() and stage.use_environment_art and stage.game_hud.visible, "Stage 1, kamera dan HUD aktif")
	_check(original_zoom.is_equal_approx(Vector2.ONE * 1.15) and hero.scale.is_equal_approx(Vector2.ONE * 0.76), "zoom dan skala asli")
	frozen = true
	fase = 0
	original = true
	dekat = false
	_camera()
	await _wait(3)
	_shot("01-awal")
	original = false
	_camera()
	await _wait(4)
	_shot("02-wira")
	dekat = true
	tinggi = false
	_camera()
	await _wait(4)
	_shot("03-rendah")
	var dangkal := camera.zoom
	tinggi = true
	_camera()
	await _wait(4)
	_shot("03-dekat")
	_check(is_equal_approx(camera.zoom.x,dangkal.x) and camera.zoom.y > dangkal.y*1.65 and test_sprite.texture == sheets["diam-55"],"dua elevasi, zoom horizontal tetap")
	_check(camera.zoom.x > 1.5 * original_zoom.x and test_sprite.visible and not hero.visible,"zoom dan sprite baru")
	for row in 8:
		side = row
		_sync()
		_check(test_sprite.frame_coords == Vector2i(0,row), "arah %d" % row)
	side = 0
	frozen = false
	await _wait(93,true)
	var start := wira.global_position
	Input.action_press("move_up")
	# Keluar dari garis sumur di (1260, 3330) sebelum sprint lurus.
	Input.action_press("move_left")
	await _wait(14, true)
	_check(side == 5 and aksi == "jalan" and wira.global_position.x < start.x-25, "langkah diagonal kiri atas")
	await _wait(25, true)
	var prev := wira.global_position
	await _wait(1, true)
	var actual := wira.global_position-prev
	Input.action_release("move_left")
	var walk := wira.global_position
	_shot("04-jalan")
	_check(walk.y < start.y - 70 and camera.get_screen_center_position().y < start.y - 50 and actual.y < 0 and side == posmod(roundi(atan2(actual.x, actual.y)/(PI/4)),8) and aksi == "jalan", "kamera mengikuti jalan dan tampak belakang")
	Input.action_press("sprint")
	await _wait(33, true)
	_shot("05-lari")
	_check(wira.is_sprinting and side == 4 and aksi == "lari" and wira.global_position.y < walk.y - 90 and camera.global_position.y < wira.global_position.y, "sprint dan arah pandang mendahului pemain")
	Input.action_release("sprint")
	Input.action_release("move_up")
	await _wait(40, true)
	var drift := camera.get_screen_center_position().distance_to(wira.global_position)
	print("WIRA07 jarak pengamatan setelah 40 frame ", drift)
	var recovery := 40
	while recovery < 90 and camera.get_screen_center_position().distance_to(wira.global_position) >= 3:
		await _wait(1, true)
		recovery += 1
	_check(camera.get_screen_center_position().distance_to(wira.global_position) < 3, "kamera kembali ke pemain pada frame %d" % recovery)
	Input.action_press("move_down")
	Input.action_press("move_left")
	await _wait(50, true)
	Input.action_release("move_down")
	Input.action_release("move_left")
	await _wait(24, true)
	_shot("05-kembali")
	_check(side == 7 and aksi == "diam", "kembali tampak depan")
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
	frozen = true
	fase = 0
	aksi = "diam"
	for label in spots:
		wira.global_position = spots[label]
		stage.player_bahula.global_position = wira.global_position + Vector2(-88,25)
		camera.global_position = wira.global_position
		camera.reset_smoothing()
		side = 4 if label in ["08-gerbang","14-jembatan-selatan","16-utara","17-barat"] else 0
		await _wait(8)
		var feet := wira.get_global_transform_with_canvas().origin
		var view := get_viewport().get_visible_rect()
		_check(view.has_point(feet + Vector2(56,30)) and view.has_point(feet - Vector2(56,118)), label + " dalam viewport")
		_shot(label)
		if label == "19-selatan":
			var faded := 0
			for prop: Sprite2D in env._foreground:
				if prop.self_modulate.a < 0.5 and prop.modulate.a * prop.self_modulate.a <= 0.16:
					faded += 1
			_check(faded > 0, "penghalang selatan memudar hingga alfa gabungan maksimal 0,16 per objek")
		if label == "15-hutan":
			tinggi = false
			_camera()
			await _wait(8)
			_shot("15-rendah")
			tinggi = true
			_camera()
		if label == "07-pusat":
			var teks: Label = penunjuk.get_node("TargetLabel")
			var area_wira := Rect2(wira.global_position - Vector2(32, 68), Vector2(64, 82))
			_check(penunjuk.visible and not teks.get_global_rect().intersects(area_wira), "jarak penunjuk di pusat")
		if label == "08-gerbang":
			env.clear_village_gate_mist()
			await _wait(50)
			_shot("08-tanpa-kabut")
			_check(not env._gate_seal.visible,"segel gerbang desa hilang")
	set_physics_process(false)
	set_process(false)
	set_process_input(false)
	stage.queue_free()
	await _wait(6)
	print("WIRA07 DONE fungsi ", "FAIL" if failed else "PASS")
	get_tree().quit(1 if failed else 0)


