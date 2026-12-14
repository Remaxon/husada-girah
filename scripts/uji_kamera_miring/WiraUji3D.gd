extends CharacterBody3D
class_name WiraUji3D

## Pengendali uji 3D Tabib Wira (Proporsi P1 ~6,24 kepala, Opsi T1 ala Ravenswatch)
## Gerak 360 derajat relatif terhadap kamera miring, kecepatan animasi terkunci ke jarak tempuh nyata.

const WALK_SPEED := 2.75
const SPRINT_SPEED := 4.45
const TURN_RATE := 12.0
const WALK_STRIDE_DIST := 1.65   # meter per 1 siklus penuh klip Jalan (1.0 detik)
const SPRINT_STRIDE_DIST := 2.75 # meter per 1 siklus penuh klip Sprint (0.67 detik)

var camera_ref: Camera3D = null
var model_root: Node3D = null
var anim_player: AnimationPlayer = null
var anim_map: Dictionary = {}
var current_anim: String = ""
var is_inspecting: bool = false
var is_sprinting: bool = false
var external_pose_override: bool = false
var actual_speed: float = 0.0
var last_pos_xz: Vector2 = Vector2.ZERO


func setup_wira_model(toon_applier: Callable) -> void:
	var packed := load("res://assets/uji_kamera_miring/wira_p1.glb") as PackedScene
	if packed == null:
		push_error("Gagal memuat res://assets/uji_kamera_miring/wira_p1.glb — pastikan Godot sudah selesai mengimpor aset.")
		return

	model_root = packed.instantiate()
	model_root.name = "WiraModelP1"
	add_child(model_root)
	toon_applier.call(model_root, true)

	anim_player = _find_animation_player(model_root)
	if anim_player != null:
		for anim_name in anim_player.get_animation_list():
			var lower := String(anim_name).to_lower()
			var anim_res := anim_player.get_animation(anim_name)
			if anim_res != null:
				anim_res.loop_mode = Animation.LOOP_LINEAR
			for key in ["diam", "jalan", "sprint", "periksa"]:
				if lower.contains(key):
					anim_map[key] = anim_name
		_play_clip("diam", 1.0)
	else:
		push_warning("AnimationPlayer tidak ditemukan di dalam wira_p1.glb")

	# Bayangan kontak halus di bawah telapak kaki Wira
	var shadow_mesh := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.38
	cyl.bottom_radius = 0.38
	cyl.height = 0.012
	cyl.radial_segments = 24
	shadow_mesh.mesh = cyl
	shadow_mesh.position = Vector3(0.0, 0.014, 0.0)
	shadow_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var smat := StandardMaterial3D.new()
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.albedo_color = Color(0.18, 0.14, 0.10, 0.42)
	shadow_mesh.material_override = smat
	add_child(shadow_mesh)

	# Hadap serong ke kanan-bawah layar saat awal mulai agar wajah & selempang langsung terbaca
	rotation.y = deg_to_rad(24.0)
	last_pos_xz = Vector2(global_position.x, global_position.z)


func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null


func _play_clip(key: String, speed_scale: float = 1.0) -> void:
	if anim_player == null or not anim_map.has(key):
		return
	var target_name: String = anim_map[key]
	if current_anim != target_name:
		anim_player.play(target_name, 0.14)
		current_anim = target_name
	anim_player.speed_scale = speed_scale


func _physics_process(delta: float) -> void:
	if external_pose_override:
		return
	# Tahan [E] atau [Spasi] untuk menguji Pose Periksa Pasien
	is_inspecting = Input.is_key_pressed(KEY_E) or Input.is_key_pressed(KEY_SPACE)

	var in_x := 0.0
	var in_y := 0.0
	if Input.is_action_pressed("move_right") or Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		in_x += 1.0
	if Input.is_action_pressed("move_left") or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		in_x -= 1.0
	if Input.is_action_pressed("move_up") or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		in_y += 1.0
	if Input.is_action_pressed("move_down") or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		in_y -= 1.0

	var input_vec := Vector2(in_x, in_y)
	if input_vec.length() > 1.0:
		input_vec = input_vec.normalized()

	var move_dir := Vector3.ZERO
	if not is_inspecting and input_vec.length() > 0.05 and camera_ref != null:
		# Proyeksi sumbu gerak persis mengikuti arah pandang kamera miring (+40 derajat)
		var cam_basis := camera_ref.global_transform.basis
		var cam_forward := -cam_basis.z
		cam_forward.y = 0.0
		cam_forward = cam_forward.normalized()
		var cam_right := cam_basis.x
		cam_right.y = 0.0
		cam_right = cam_right.normalized()
		move_dir = (cam_right * input_vec.x + cam_forward * input_vec.y).normalized()

	is_sprinting = Input.is_key_pressed(KEY_SHIFT) and move_dir.length() > 0.1
	var target_speed := SPRINT_SPEED if is_sprinting else WALK_SPEED
	velocity.x = move_dir.x * target_speed
	velocity.z = move_dir.z * target_speed
	velocity.y = 0.0

	move_and_slide()
	global_position.y = 0.0

	# Hitung jarak tempuh nyata di lantai agar animasi selaras dengan langkah (cegah foot-slide!)
	var cur_xz := Vector2(global_position.x, global_position.z)
	actual_speed = cur_xz.distance_to(last_pos_xz) / max(delta, 0.0001)
	last_pos_xz = cur_xz

	if move_dir.length() > 0.08:
		# Wajah Wira di GLB menghadap +Z lokal -> atan2(x, z)
		var target_yaw := atan2(move_dir.x, move_dir.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, 1.0 - exp(-TURN_RATE * delta))

	if is_inspecting:
		_play_clip("periksa", 1.0)
	elif actual_speed > 0.30:
		if is_sprinting:
			var sp_scale := clampf(actual_speed / SPRINT_STRIDE_DIST, 0.75, 2.0)
			_play_clip("sprint", sp_scale)
		else:
			var wk_scale := clampf(actual_speed / WALK_STRIDE_DIST, 0.55, 2.0)
			_play_clip("jalan", wk_scale)
	else:
		_play_clip("diam", 1.0)
