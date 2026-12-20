extends Node3D
## Low-poly fired clay. The hairline splits follow the jar profile.
var glow := StandardMaterial3D.new()
var wisps: Array[MeshInstance3D] = []
var clock := 0.

func clay(bottom: float, top: float, y: float, height: float, tint: Color) -> MeshInstance3D:
	var shell := CylinderMesh.new()
	shell.radial_segments = 16
	shell.top_radius = top
	shell.bottom_radius = bottom
	shell.height = height
	var part := MeshInstance3D.new()
	part.mesh = shell
	part.position.y = y
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = .94
	part.material_override = mat
	add_child(part)
	return part

func _ready() -> void:
	name = "BejanaRitual"
	var heights := [0.,.14,.48,.78,1.04,1.13,1.24]
	var radii := [.33,.38,.58,.59,.36,.27,.29]
	for i in 6:
		clay(radii[i],radii[i+1],(heights[i]+heights[i+1])*.5,heights[i+1]-heights[i],Color("#743f30") if i>0 else Color("#352024"))
	for y in [1.11,1.16,1.21]:
		clay(.32,.32,y,.043,Color("#c19054"))
	clay(.36,.37,1.27,.1,Color("#47272a"))
	clay(.297,.297,1.324,.01,Color("#182323"))
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	clay(.23,.23,1.333,.01,Color.WHITE).material_override = glow
	for offset in [.32,1.6,3.6]:
		var previous := Vector3.ZERO
		for i in 6:
			var a: float = offset+[0.,.14,-.1,.18,-.12,.25][i]
			var point: Vector3 = Vector3(sin(a),0,cos(a))*(radii[i]+.018)+Vector3.UP*heights[i]
			if i>0:
				var split := clay(.022,.012,0.,point.distance_to(previous),Color.WHITE)
				split.material_override = glow
				split.position = (previous+point)*.5
				split.quaternion = Quaternion(Vector3.UP,(point-previous).normalized())
			previous = point
	for i in 13:
		var w := MeshInstance3D.new()
		w.mesh = SphereMesh.new()
		w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mist := ShaderMaterial.new()
		mist.shader = preload("res://scripts/stage3d/SendangSmoke.gdshader")
		mist.set_shader_parameter("tint",Color("#714082") if i%4==0 else Color("#48bf91"))
		w.material_override = mist
		add_child(w)
		wisps.append(w)

func _process(delta: float) -> void:
	clock += delta
	glow.albedo_color = Color("#83fac0").lerp(Color("#46ad87"),.5+.5*sin(clock*2.))
	for i in wisps.size():
		var t := fmod(clock*.33+float(i)/wisps.size(),1.)
		var w := wisps[i]
		w.position = Vector3(t*t*2.6+.18*sin(t*11.-clock),1.34+sin(t*2.6)*1.6,.18*sin(clock+t*9.))
		w.scale = Vector3.ONE*(.33+.75*t)
		w.material_override.set_shader_parameter("opacity",.45*(1.-t))
