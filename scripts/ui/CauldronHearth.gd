extends Control
## Presentation only. The cauldron can be closed at any point in an animation.
const MOUTH := Vector2(185,74)
var _liquid := ShaderMaterial.new()
var _blend: Tween
var _pulse: Tween
var _splash: Tween
var _time := 0.0
var _bubbles := 0
var _danger := false
var _player := AudioStreamPlayer.new()
var _simmer := AudioStreamPlayer.new()
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	size = Vector2(370,235)
	mouse_filter = MOUSE_FILTER_IGNORE
	var painting := ColorRect.new()
	painting.size = size
	painting.mouse_filter = MOUSE_FILTER_IGNORE
	_liquid.shader = preload("res://scripts/ui/FieldCauldron.gdshader")
	for key in ["strength","poison","impact","flash","failed"]:
		_liquid.set_shader_parameter(key,0.0)
	_liquid.set_shader_parameter("painting",preload("res://assets/stage1_3d/ui/menu_hutan_bambu.png"))
	painting.material = _liquid
	add_child(painting)
	var flecks := Control.new()
	flecks.size = size
	flecks.mouse_filter = MOUSE_FILTER_IGNORE
	flecks.draw.connect(_draw_flecks.bind(flecks))
	add_child(flecks)
	_rng.seed = 918
	for player in [_player,_simmer]:
		player.bus = &"SFX"
		add_child(player)
	_player.stream = _sound(false)
	_simmer.stream = _sound(true)
	visibility_changed.connect(_sound_state)
	EventBus.lontar_toggled.connect(_book)


func _book(open: bool) -> void:
	_simmer.stream_paused = open
	if open:
		_player.stop()


func _sound_state() -> void:
	if is_visible_in_tree():
		_simmer.play()
		_book("lontar" in GameManager.modal_sources)
	else:
		_simmer.stop()
		_player.stop()


# A short rising bubble tone with a filtered crackle, generated once per scene.
func _sound(loop: bool) -> AudioStreamWAV:
	var clip := AudioStreamWAV.new()
	clip.mix_rate = 16000
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	var count := 32000 if loop else 3200
	var pcm := PackedByteArray()
	pcm.resize(count*2)
	var crackle := 0.0
	var start := 500 if loop else 0
	var pitch := 290.0
	for i in count:
		var s := float(i-start)/clip.mix_rate
		var wave := 0.0
		if s >= 0:
			wave = sin(TAU*pitch*s*(1.0+2.4*s))*exp(-31*s)*minf(1,s*240)
			if loop and s > .17:
				start = i+_rng.randi_range(170,3150)
				pitch = _rng.randf_range(160,400)
		crackle = .91*crackle+.09*_rng.randf_range(-1,1)
		if loop:
			wave = wave*.25+crackle*.58
		pcm.encode_s16(i*2,int(wave*18700*minf(1,(count-i)/180.0)))
	clip.data = pcm
	if loop:
		clip.loop_mode = AudioStreamWAV.LOOP_FORWARD
		clip.loop_end = count
	return clip


func _process(delta: float) -> void:
	if is_visible_in_tree() and not "lontar" in GameManager.modal_sources:
		_time += delta
		get_child(1).queue_redraw()


func _draw_flecks(c: Control) -> void:
	var hue := Color("#e49afb") if _danger else Color("#c9fb97")
	for i in 17:
		var life := fmod(_time*(.44+.08*(i%4))+i*.38,1.)
		var x := sin(i*37.2)*70+sin(_time*2+i)*4
		if i < _bubbles:
			var p := MOUTH+Vector2(x,3*cos(i)-life*life*28)
			c.draw_arc(p,1.2+life*1.6,0,TAU,10,Color(hue,.84*sin(PI*life)),1,true)
		var a := Vector2(185+x*1.53,206-life*(18+i%5*7))
		c.draw_circle(a,.8+life,Color(Color("#ffbc55"),sin(PI*life)*.8),true,-1,true)


func set_mix(count: int, danger: bool, reset := false) -> void:
	_danger = danger
	_bubbles = 11 if danger or count >= 2 else count*3
	_simmer.volume_db = -24 if _bubbles else -35
	if _blend:
		_blend.kill()
	var power := 1.0 if danger or count >= 2 else .38*count
	if reset:
		_liquid.set_shader_parameter("strength",power)
		_liquid.set_shader_parameter("poison",float(danger))
		_liquid.set_shader_parameter("flash",0.)
		_liquid.set_shader_parameter("impact",0.)
		return
	_blend = create_tween().set_parallel()
	_blend.tween_property(_liquid,"shader_parameter/strength",power,.35)
	_blend.tween_property(_liquid,"shader_parameter/poison",float(danger),.35)


func drop() -> void:
	if _splash:
		_splash.kill()
	_splash = create_tween()
	_splash.tween_property(_liquid,"shader_parameter/impact",0.,.43).from(1.)
	if not "lontar" in GameManager.modal_sources:
		_player.volume_db = -15
		_player.pitch_scale = .69 if _danger else _rng.randf_range(.89,1.15)
		_player.play()


func burst(failed: bool, amount := 1.0) -> void:
	if _pulse:
		_pulse.kill()
	_liquid.set_shader_parameter("failed",float(failed))
	_pulse = create_tween()
	_pulse.tween_property(_liquid,"shader_parameter/flash",amount,.09)
	_pulse.tween_property(_liquid,"shader_parameter/flash",0.,.46 if failed else .56)
