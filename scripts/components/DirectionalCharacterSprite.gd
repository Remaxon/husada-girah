extends AnimatedSprite2D
class_name DirectionalCharacterSprite
## Sprite karakter 8 arah sejati (tanpa mirror asal agar aksesori tetap akurat)
## untuk animasi idle, walk, sprint, serta pose aksi attack & dash (Mpu Bahula).
## Tetap kompatibel dengan mode gait_atlas maupun strip PNG 4 arah lama.

@export_dir var sprite_dir: String = "res://assets/stage01/girah/wira"
@export var prefix: String = "wira"
@export var frame_size: int = 128
@export var walk_fps: float = 10.0
@export var idle_fps: float = 4.0
@export var move_threshold: float = 8.0
## Polygon2D lama (opsional). Jika diisi, warna & alpha-nya dipakai sebagai tint sprite
## sehingga efek flash (dash, terkena serangan, invulnerable) dari script lama tetap terlihat.
@export var tint_source_path: NodePath
## Sprite sheet vektor 8 arah sejati (baris 0..7 idle [+attack/dash], 8..15 walk, 16..23 sprint).
@export var sheet_texture: Texture2D
@export var has_action_poses: bool = false

var gait_atlas: Texture2D
const GIRAH_DIRECTIONS := ["down", "down_right", "right", "up_right", "up", "up_left", "left", "down_left"]
const GAIT_FRAMES := 24
const SHEET_GAIT_FRAMES := 8
const SHEET_WALK_STRIDE := 108.0
const SHEET_RUN_STRIDE := 152.0
# Travel per complete cycle in source pixels before orthographic projection (legacy gait_atlas).
const WALK_STRIDE := 98.0
const RUN_STRIDE := 147.0

var _phase := 0.0
var _last_feet: Vector2
var _settle_time := 0.0
var _settle_group := 0
var _visible_sector := 0
var _turn_wait := 0.0
var _attack_timer := 0.0
var _attack_duration := 0.24

var _facing: String = "down"
var _flip: bool = false
var _tint_source: Polygon2D
var _tint_base: Color = Color.WHITE

const _DIRS := ["down", "up", "right"]


func _ready() -> void:
	_last_feet = get_parent().global_position
	sprite_frames = _build_frames()
	if tint_source_path != NodePath(""):
		_tint_source = get_node_or_null(tint_source_path) as Polygon2D
		if _tint_source != null:
			_tint_base = _tint_source.color
	flip_h = false
	play("idle_down")


func play_attack(dir: Vector2) -> void:
	if sheet_texture == null or not has_action_poses:
		return
	if dir.length_squared() > 0.001:
		var sector := _dir_to_sector(dir.normalized())
		_visible_sector = sector
		_facing = GIRAH_DIRECTIONS[sector]
	_attack_timer = _attack_duration
	var clip := "attack_%s" % _facing
	if sprite_frames != null and sprite_frames.has_animation(clip):
		flip_h = false
		play(clip)
		set_frame_and_progress(0, 0.0)


func _dir_to_sector(dir: Vector2) -> int:
	return posmod(roundi(atan2(dir.x, dir.y) / (PI / 4.0)), 8)


func _build_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	if sf.has_animation("default"):
		sf.remove_animation("default")

	if sheet_texture != null:
		for d in 8:
			var dir_name: String = GIRAH_DIRECTIONS[d]
			# Rows 0..7: idle (cols 0..3)
			var idle_clip := "idle_%s" % dir_name
			sf.add_animation(idle_clip)
			sf.set_animation_loop(idle_clip, true)
			sf.set_animation_speed(idle_clip, idle_fps)
			for col in 4:
				sf.add_frame(idle_clip, _make_tile(sheet_texture, col, d))

			# Optional combat poses on rows 0..7: attack (cols 4..7), dash (cols 8..9)
			if has_action_poses:
				var atk_clip := "attack_%s" % dir_name
				sf.add_animation(atk_clip)
				sf.set_animation_loop(atk_clip, false)
				sf.set_animation_speed(atk_clip, 4.0 / _attack_duration)
				for col in 4:
					sf.add_frame(atk_clip, _make_tile(sheet_texture, 4 + col, d))

				var dash_clip := "dash_%s" % dir_name
				sf.add_animation(dash_clip)
				sf.set_animation_loop(dash_clip, true)
				sf.set_animation_speed(dash_clip, 12.0)
				for col in 2:
					sf.add_frame(dash_clip, _make_tile(sheet_texture, 8 + col, d))

			# Rows 8..15: walk (8 frames)
			var walk_clip := "walk_%s" % dir_name
			sf.add_animation(walk_clip)
			sf.set_animation_loop(walk_clip, true)
			sf.set_animation_speed(walk_clip, 0.0)
			for col in SHEET_GAIT_FRAMES:
				sf.add_frame(walk_clip, _make_tile(sheet_texture, col, 8 + d))

			# Rows 16..23: sprint (8 frames)
			var sprint_clip := "sprint_%s" % dir_name
			sf.add_animation(sprint_clip)
			sf.set_animation_loop(sprint_clip, true)
			sf.set_animation_speed(sprint_clip, 0.0)
			for col in SHEET_GAIT_FRAMES:
				sf.add_frame(sprint_clip, _make_tile(sheet_texture, col, 16 + d))
		return sf

	if gait_atlas:
		var row := 0
		for gait in ["idle", "walk", "sprint", "settle"]:
			for direction in GIRAH_DIRECTIONS:
				var clip := "%s_%s" % [gait, direction]
				sf.add_animation(clip)
				sf.set_animation_speed(clip, 6.0 if gait == "idle" else 0.0)
				for column in (8 if gait == "idle" else GAIT_FRAMES):
					sf.add_frame(clip, _make_tile(gait_atlas, column, row))
				row += 1
		return sf

	for state in ["idle", "walk"]:
		for d in _DIRS:
			var anim: String = "%s_%s" % [state, d]
			var path: String = "%s/%s_%s.png" % [sprite_dir, prefix, anim]
			if not ResourceLoader.exists(path):
				push_warning("DirectionalCharacterSprite: tidak menemukan %s" % path)
				continue
			var tex: Texture2D = load(path)
			sf.add_animation(anim)
			sf.set_animation_loop(anim, true)
			sf.set_animation_speed(anim, walk_fps if state == "walk" else idle_fps)
			var count: int = maxi(1, tex.get_width() / frame_size)
			for i in count:
				sf.add_frame(anim, _make_tile(tex, i, 0))
	return sf


func _make_tile(atlas: Texture2D, col: int, row: int) -> AtlasTexture:
	var tile := AtlasTexture.new()
	tile.atlas = atlas
	tile.region = Rect2(col * frame_size, row * frame_size, frame_size, frame_size)
	tile.filter_clip = true
	return tile


func _physics_process(delta: float) -> void:
	if sheet_texture != null:
		_process_sheet_gait(delta)
		return
	if not gait_atlas:
		return
	_process_legacy_gait(delta)


func _process_sheet_gait(delta: float) -> void:
	var body := get_parent() as CharacterBody2D
	if body == null:
		return
	flip_h = false
	offset = Vector2.ZERO

	var travel := body.global_position - _last_feet
	_last_feet = body.global_position
	var distance := travel.length()

	if _attack_timer > 0.0:
		_attack_timer = maxf(0.0, _attack_timer - delta)
		var atk_clip := "attack_%s" % _facing
		if sprite_frames != null and sprite_frames.has_animation(atk_clip):
			var progress := clampf(1.0 - (_attack_timer / _attack_duration), 0.0, 0.999)
			if animation != atk_clip:
				play(atk_clip)
			set_frame_and_progress(int(progress * 4.0), 0.0)
			return

	if "_dash_timer" in body and float(body.get("_dash_timer")) > 0.0:
		var dash_dir: Vector2 = body.get("_dash_dir") if "_dash_dir" in body else travel
		if dash_dir.length_squared() > 0.001:
			_visible_sector = _dir_to_sector(dash_dir.normalized())
			_facing = GIRAH_DIRECTIONS[_visible_sector]
		var dash_clip := "dash_%s" % _facing
		if sprite_frames != null and sprite_frames.has_animation(dash_clip):
			if animation != dash_clip:
				play(dash_clip)
		else:
			play("sprint_%s" % _facing)
		return

	if distance < move_threshold * delta or distance > 1000.0 * delta:
		var idle_clip := "idle_%s" % _facing
		if animation != idle_clip:
			play(idle_clip)
		_phase = 0.0
		return

	var direction := travel / distance
	var target_sector := _dir_to_sector(direction)
	_turn_wait = maxf(0.0, _turn_wait - delta)
	if target_sector != _visible_sector and _turn_wait <= 0.0:
		var turn := posmod(target_sector - _visible_sector + 4, 8) - 4
		_visible_sector = posmod(_visible_sector + signi(turn), 8)
		_turn_wait = 0.02 if _visible_sector != target_sector else 0.0
	_facing = GIRAH_DIRECTIONS[_visible_sector]

	var is_sprint := false
	if "is_sprinting" in body and bool(body.get("is_sprinting")):
		is_sprint = true
	elif distance > float(body.get("move_speed")) * 1.18 * delta:
		is_sprint = true

	var gait := "sprint" if is_sprint else "walk"
	var stride := (SHEET_RUN_STRIDE if is_sprint else SHEET_WALK_STRIDE) * maxf(0.25, absf(scale.x))
	_phase = fposmod(_phase + distance / stride, 1.0)
	var sample := int(floor(_phase * SHEET_GAIT_FRAMES)) % SHEET_GAIT_FRAMES
	var clip := "%s_%s" % [gait, _facing]
	if animation != clip:
		play(clip)
	set_frame_and_progress(sample, 0.0)


func _process_legacy_gait(delta: float) -> void:
	var body := get_parent() as CharacterBody2D
	var travel := body.global_position - _last_feet
	_last_feet = body.global_position
	var distance := travel.length()
	if distance < move_threshold * delta or distance > 1000.0 * delta:
		offset = Vector2.ZERO
		if distance < move_threshold * delta and str(animation).begins_with("sprint_"):
			_settle_time = 0.12
			_settle_group = roundi(_phase * 6.0) % 6
		if _settle_time > 0.0 and distance < move_threshold * delta:
			play("settle_%s" % _facing)
			set_frame_and_progress(_settle_group * 4 + clampi(int((0.12 - _settle_time) / 0.03), 0, 3), 0.0)
			_settle_time = maxf(0, _settle_time - delta)
		else:
			play("idle_%s" % _facing)
			_phase = 0.25
		return
	_settle_time = 0.0
	var direction := travel / distance
	var target_sector := _dir_to_sector(direction)
	_turn_wait = maxf(0.0, _turn_wait - delta)
	if target_sector != _visible_sector and _turn_wait <= 0.0:
		var turn := posmod(target_sector - _visible_sector + 4, 8) - 4
		_visible_sector = posmod(_visible_sector + signi(turn), 8)
		_turn_wait = 0.024 if _visible_sector != target_sector else 0.0
	var sector := _visible_sector
	_facing = GIRAH_DIRECTIONS[sector]
	if "_dash_timer" in body and body.get("_dash_timer") > 0.0:
		_visible_sector = target_sector
		_facing = GIRAH_DIRECTIONS[target_sector]
		play("sprint_%s" % _facing)
		set_frame_and_progress(10, 0.0)
		offset = Vector2.ZERO
		_phase = 10.0 / GAIT_FRAMES
		return
	var sprint := distance > float(body.get("move_speed")) * 1.18 * delta
	var gait := "sprint" if sprint else "walk"
	var axis := Vector2.from_angle(PI * 0.5 - sector * PI * 0.25)
	var ground_scale := 1.0 / Vector2(axis.x, axis.y * 2.0).length()
	var stride := (RUN_STRIDE if sprint else WALK_STRIDE) * ground_scale
	_phase = fposmod(_phase + distance / (stride * scale.x), 1.0)
	var sample := roundi(_phase * GAIT_FRAMES)
	play("%s_%s" % [gait, _facing])
	set_frame_and_progress(sample % GAIT_FRAMES, 0.0)
	offset = axis * (float(sample) / GAIT_FRAMES - _phase) * stride


func _process(_delta: float) -> void:
	if sheet_texture != null or gait_atlas != null:
		_update_tint()
		return
	var body := get_parent() as CharacterBody2D
	if body == null:
		return
	var v: Vector2 = body.velocity
	var moving: bool = v.length() > move_threshold
	if moving:
		if absf(v.x) > absf(v.y) * 1.1:
			_facing = "right"
			_flip = v.x < 0.0
		else:
			_facing = "down" if v.y > 0.0 else "up"
			_flip = false
	var anim: String = "%s_%s" % ["walk" if moving else "idle", _facing]
	if sprite_frames != null and sprite_frames.has_animation(anim) and animation != anim:
		play(anim)
	flip_h = _flip
	_update_tint()


func _update_tint() -> void:
	if _tint_source == null:
		return
	var c: Color = _tint_source.color
	var tint: Color = Color.WHITE
	if not c.is_equal_approx(_tint_base):
		tint = Color.WHITE.lerp(Color(c.r, c.g, c.b), 0.6)
	tint.a = _tint_source.modulate.a
	modulate = tint
