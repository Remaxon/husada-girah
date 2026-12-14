extends DirectionalCharacterSprite

var projection := Transform2D.IDENTITY
var polished := true
var facing_world := Vector2.DOWN
var _sets: Array[SpriteFrames] = []
var _idle_time := 0.0

func _ready() -> void:
	for revised in [false, true]:
		var sheet: Texture2D = load("res://assets/preview/sudut_girah/%s.svg" % prefix if revised else "res://assets/stage01/girah/%s/langkah.svg" % prefix)
		var clips := SpriteFrames.new()
		for gait in ["idle", "walk", "sprint"]:
			for sector in 8:
				var dir_row := sector if revised else mini(sector, 8-sector)
				var row := ["idle","walk","sprint"].find(gait) * (8 if revised else 5) + dir_row
				var clip := "%s_%s" % [gait,GIRAH_DIRECTIONS[sector]]
				clips.add_animation(clip)
				var count := 2 if gait == "idle" else 6
				if revised and gait == "walk" and sector % 4 != 0:
					count = 12
				for column in count:
					var tile := AtlasTexture.new()
					tile.atlas = sheet
					tile.region = Rect2(column*128, row*128, 128,128)
					tile.filter_clip = true
					clips.add_frame(clip, tile)
		_sets.append(clips)
	_last_feet = get_parent().global_position
	_tint_source = get_parent().get_node("BodyVisual")
	_tint_base = _tint_source.color
	sprite_frames = _sets[1]

func _physics_process(delta: float) -> void:
	var body := get_parent() as CharacterBody2D
	var travel := body.global_position - _last_feet
	_last_feet = body.global_position
	var moving := travel.length() > move_threshold * delta and travel.length() < 900.0 * delta
	if moving:
		facing_world = travel.normalized()
	var screen_facing := projection.basis_xform(facing_world)
	var sector := posmod(roundi(atan2(screen_facing.x,screen_facing.y)/(PI/4.0)),8)
	var gait := "idle"
	var sample := 0
	if moving:
		gait = "sprint" if travel.length() > float(body.get("move_speed")) * 1.18 * delta else "walk"
		var phase_step := travel.length() / (115.0 if gait == "sprint" else 78.0)
		var count := 6
		if polished and gait == "walk" and sector % 4 != 0:
			var stride_px := 90.0 if sector % 4 == 2 else 72.0
			phase_step = projection.basis_xform(travel).length() / (stride_px * 0.76)
			count = 12
		_phase = fposmod(_phase + phase_step, 1.0)
		sample = floori(_phase * count)
	else:
		_idle_time += delta
		sample = floori(_idle_time * 2.0) % 2
	sprite_frames = _sets[int(polished)]
	animation = "%s_%s" % [gait,GIRAH_DIRECTIONS[sector]]
	frame = sample
	flip_h = not polished and sector > 4

func _process(_delta: float) -> void:
	_update_tint()
