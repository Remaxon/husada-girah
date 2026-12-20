class_name Stage3DHeroAnimFX
extends Node3D
## Stage3DHeroAnimFX — Modul bersama sinkronisasi animasi 3D Tabib Wira & Mpu Bahula + Efek Visual Game Feel (Stage 1, 2, dan 3).
## Menjamin konsistensi 100% antar stage:
## - Tabib Wira: arah dari `last_move_dir`, klip `Diam / Jalan / Sprint / Periksa` + `speed_scale` proporsional.
## - Mpu Bahula: 6 klip kombo NLA (Tebas Kiri -> Tebas Kanan -> Tusuk Depan x postur Diam Menunduk / Gerak Tegak) + `Diam / Jalan / Sprint / Dash`.
## - Efek Game Feel 3D: 3 jejak bilah 3D berbeda, pool percikan benturan, micro hit-stop, micro camera punch, cincin Dash & kilau sembuh pasien.

const PX_TO_M: float = Stage01ToonBuilder3D.PX_TO_M

var player_tabib: CharacterBody2D
var player_bahula: CharacterBody2D
var wira_root: Node3D
var wira_anim: AnimationPlayer
var wira_ring: MeshInstance3D
var bahula_root: Node3D
var bahula_anim: AnimationPlayer
var bahula_ring: MeshInstance3D

var wira_anim_map: Dictionary = {}
var wira_cur_anim: String = ""
var wira_cur_key: String = "diam"
var wira_last_pos: Vector3 = Vector3.ZERO
var wira_inspect_timer: float = 0.0

var bahula_anim_map: Dictionary = {}
var bahula_cur_anim: String = ""
var bahula_cur_key: String = "diam"
var _bahula_last_pos: Vector3 = Vector3.ZERO
var _bahula_attack_timer: float = 0.0
var _bahula_attack_speed: float = 1.45
var _bahula_combo_step: int = 0
var _bahula_attack_moving: bool = false
var _total_attacks_seen: int = 0

var _hitstop_timer: float = 0.0
var _shake_timer: float = 0.0
var _shake_duration: float = 0.13
var _shake_dir: Vector3 = Vector3.ZERO
var _shake_mag: float = 0.0

# Efek Jejak Serangan 3D pada bahula_root
var _slash_left_pivot: Node3D
var _slash_left_mat: StandardMaterial3D
var _slash_right_pivot: Node3D
var _slash_right_mat: StandardMaterial3D
var _thrust_pivot: Node3D
var _thrust_spear_mat: StandardMaterial3D
var _thrust_ring_mesh: MeshInstance3D
var _thrust_ring_mat: StandardMaterial3D
var _fx_kind: int = 0  # 0=none, 1=left, 2=right, 3=thrust
var _fx_timer: float = 0.0
var _fx_duration: float = 0.18

# Pool percikan benturan 3D (tanpa alokasi node saat bertarung!)
var _sparks: Array[Dictionary] = []
var _spark_cursor: int = 0

# Efek cincin Dash & kilau sembuh pasien
var _dash_ring: MeshInstance3D
var _dash_ring_mat: StandardMaterial3D
var _dash_ring_timer: float = 0.0
var _heal_halo: MeshInstance3D
var _heal_halo_mat: StandardMaterial3D
var _heal_halo_timer: float = 0.0
var _heal_halo_base_pos: Vector3 = Vector3.ZERO


func setup(
	p_tabib: CharacterBody2D,
	p_bahula: CharacterBody2D,
	p_wira_root: Node3D,
	p_wira_anim: AnimationPlayer,
	p_wira_ring: MeshInstance3D,
	p_bahula_root: Node3D,
	p_bahula_anim: AnimationPlayer,
	p_bahula_ring: MeshInstance3D,
	p_old_slash_node: Node3D = null
) -> void:
	name = "Stage3DHeroAnimFX"
	player_tabib = p_tabib
	player_bahula = p_bahula
	wira_root = p_wira_root
	wira_anim = p_wira_anim
	wira_ring = p_wira_ring
	bahula_root = p_bahula_root
	bahula_anim = p_bahula_anim
	bahula_ring = p_bahula_ring

	if wira_root != null:
		wira_last_pos = wira_root.position
	if bahula_root != null:
		_bahula_last_pos = bahula_root.position

	_index_wira_animations()
	_index_bahula_animations()

	if p_old_slash_node != null:
		p_old_slash_node.visible = false

	_build_combat_vfx()

	if not EventBus.bahula_attack_performed.is_connected(_on_bahula_attack_performed):
		EventBus.bahula_attack_performed.connect(_on_bahula_attack_performed)
	if not EventBus.bahula_dash_performed.is_connected(_on_bahula_dash_performed):
		EventBus.bahula_dash_performed.connect(_on_bahula_dash_performed)


func _exit_tree() -> void:
	if EventBus.bahula_attack_performed.is_connected(_on_bahula_attack_performed):
		EventBus.bahula_attack_performed.disconnect(_on_bahula_attack_performed)
	if EventBus.bahula_dash_performed.is_connected(_on_bahula_dash_performed):
		EventBus.bahula_dash_performed.disconnect(_on_bahula_dash_performed)


func _index_wira_animations() -> void:
	wira_anim_map.clear()
	if wira_anim == null:
		return
	for aname in wira_anim.get_animation_list():
		var ares := wira_anim.get_animation(aname)
		var low := String(aname).to_lower()
		if ares != null:
			ares.loop_mode = Animation.LOOP_NONE if low.contains("periksa") else Animation.LOOP_LINEAR
		for k in ["diam", "jalan", "sprint", "periksa"]:
			if low.contains(k):
				wira_anim_map[k] = aname
	if wira_anim_map.has("sprint") and not wira_anim_map.has("lari"):
		wira_anim_map["lari"] = wira_anim_map["sprint"]
	if wira_anim_map.has("diam"):
		_play_wira_anim("diam", 1.0, true)


func _index_bahula_animations() -> void:
	bahula_anim_map.clear()
	if bahula_anim == null:
		return
	for aname in bahula_anim.get_animation_list():
		var ares := bahula_anim.get_animation(aname)
		var low := String(aname).to_lower()
		var is_attack := low.contains("tebas") or low.contains("tusuk")
		if ares != null:
			ares.loop_mode = Animation.LOOP_NONE if is_attack else Animation.LOOP_LINEAR
		if low.contains("tebaskiri") and low.contains("gerak"):
			bahula_anim_map["tebaskiri_gerak"] = aname
		elif low.contains("tebaskiri"):
			bahula_anim_map["tebaskiri_diam"] = aname
		elif low.contains("tebaskanan") and low.contains("gerak"):
			bahula_anim_map["tebaskanan_gerak"] = aname
		elif low.contains("tebaskanan"):
			bahula_anim_map["tebaskanan_diam"] = aname
		elif low.contains("tusuk") and low.contains("gerak"):
			bahula_anim_map["tusuk_gerak"] = aname
		elif low.contains("tusuk"):
			bahula_anim_map["tusuk_diam"] = aname
		elif low.contains("tebas"):
			bahula_anim_map["tebas"] = aname
		elif low.contains("dash"):
			bahula_anim_map["dash"] = aname
		elif low.contains("sprint"):
			bahula_anim_map["sprint"] = aname
		elif low.contains("jalan"):
			bahula_anim_map["jalan"] = aname
		elif low.contains("diam"):
			bahula_anim_map["diam"] = aname

	# Alias cadangan bila GLB lama masih memakai satu klip `tebas`
	if bahula_anim_map.has("tebaskiri_diam") and not bahula_anim_map.has("tebas"):
		bahula_anim_map["tebas"] = bahula_anim_map["tebaskiri_diam"]
	for ck in ["tebaskiri_diam", "tebaskanan_diam", "tusuk_diam", "tebaskiri_gerak", "tebaskanan_gerak", "tusuk_gerak"]:
		if not bahula_anim_map.has(ck) and bahula_anim_map.has("tebas"):
			bahula_anim_map[ck] = bahula_anim_map["tebas"]

	if bahula_anim_map.has("diam"):
		_play_bahula_anim("diam", 1.0, true)


func _build_combat_vfx() -> void:
	if bahula_root != null:
		# 1. Busur Tebas Kiri (emas-krem hangat menyapu kanan -> kiri)
		_slash_left_pivot = Node3D.new()
		_slash_left_pivot.name = "SlashLeftFX"
		_slash_left_pivot.position = Vector3(0.0, 1.04, 0.08)
		_slash_left_pivot.visible = false
		_slash_left_mat = _make_unshaded_fx_mat(Color(1.0, 0.92, 0.45, 0.92))
		var sl_mi := MeshInstance3D.new()
		sl_mi.mesh = _build_crescent_ribbon_mesh(0.76, 1.52, -74.0, 74.0, 14)
		sl_mi.material_override = _slash_left_mat
		sl_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_slash_left_pivot.add_child(sl_mi)
		bahula_root.add_child(_slash_left_pivot)

		# 2. Busur Tebas Kanan (emas-oranye menyapu balik kiri -> kanan)
		_slash_right_pivot = Node3D.new()
		_slash_right_pivot.name = "SlashRightFX"
		_slash_right_pivot.position = Vector3(0.0, 1.02, 0.08)
		_slash_right_pivot.visible = false
		_slash_right_mat = _make_unshaded_fx_mat(Color(1.0, 0.74, 0.28, 0.92))
		var sr_mi := MeshInstance3D.new()
		sr_mi.mesh = _build_crescent_ribbon_mesh(0.78, 1.56, -74.0, 74.0, 14)
		sr_mi.scale = Vector3(-1.0, 1.0, 1.0)
		sr_mi.material_override = _slash_right_mat
		sr_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_slash_right_pivot.add_child(sr_mi)
		bahula_root.add_child(_slash_right_pivot)

		# 3. Kilat Tusuk Depan (jarum tombak cahaya ramping tajam memanjang ke depan + cincin kejut tipis di ujung!)
		_thrust_pivot = Node3D.new()
		_thrust_pivot.name = "ThrustFX"
		_thrust_pivot.position = Vector3(0.0, 1.04, 0.30)
		_thrust_pivot.visible = false
		_thrust_spear_mat = _make_unshaded_fx_mat(Color(1.0, 0.97, 0.72, 0.95))
		var spear := MeshInstance3D.new()
		spear.mesh = _build_thrust_lance_mesh(1.95, 0.14)
		spear.material_override = _thrust_spear_mat
		spear.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_thrust_pivot.add_child(spear)

		_thrust_ring_mesh = MeshInstance3D.new()
		var tr_m := TorusMesh.new()
		tr_m.inner_radius = 0.28
		tr_m.outer_radius = 0.36
		tr_m.rings = 18
		tr_m.ring_segments = 6
		_thrust_ring_mesh.mesh = tr_m
		_thrust_ring_mesh.rotation.x = PI * 0.5
		_thrust_ring_mesh.position = Vector3(0.0, 0.0, 1.25)
		_thrust_ring_mat = _make_unshaded_fx_mat(Color(1.0, 0.88, 0.36, 0.86))
		_thrust_ring_mesh.material_override = _thrust_ring_mat
		_thrust_ring_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_thrust_pivot.add_child(_thrust_ring_mesh)
		bahula_root.add_child(_thrust_pivot)

	# 4. Pool 18 Percikan Benturan 3D (berpencar saat menebas musuh atau Batu Segel)
	var spark_mesh := BoxMesh.new()
	spark_mesh.size = Vector3(0.11, 0.11, 0.28)
	for i in range(18):
		var smi := MeshInstance3D.new()
		smi.mesh = spark_mesh
		var smat := _make_unshaded_fx_mat(Color(1.0, 0.92, 0.44, 0.96))
		smi.material_override = smat
		smi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		smi.visible = false
		add_child(smi)
		_sparks.append({
			"node": smi,
			"mat": smat,
			"vel": Vector3.ZERO,
			"life": 0.0,
			"max_life": 0.26,
		})

	# 5. Cincin Debu Dash Emas
	_dash_ring = MeshInstance3D.new()
	var dm := TorusMesh.new()
	dm.inner_radius = 0.48
	dm.outer_radius = 0.68
	dm.rings = 18
	dm.ring_segments = 6
	_dash_ring.mesh = dm
	_dash_ring_mat = _make_unshaded_fx_mat(Color(1.0, 0.86, 0.38, 0.78))
	_dash_ring.material_override = _dash_ring_mat
	_dash_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_dash_ring.visible = false
	add_child(_dash_ring)

	# 6. Cincin Kilau Sembuh Pasien (hijau-emas naik lembut)
	_heal_halo = MeshInstance3D.new()
	var hm := TorusMesh.new()
	hm.inner_radius = 0.52
	hm.outer_radius = 0.74
	hm.rings = 20
	hm.ring_segments = 6
	_heal_halo.mesh = hm
	_heal_halo_mat = _make_unshaded_fx_mat(Color(0.55, 1.0, 0.68, 0.86))
	_heal_halo.material_override = _heal_halo_mat
	_heal_halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_heal_halo.visible = false
	add_child(_heal_halo)


func _make_unshaded_fx_mat(col: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.no_depth_test = false
	m.albedo_color = col
	return m


func _build_crescent_ribbon_mesh(r_inner: float, r_outer: float, deg_start: float, deg_end: float, segs: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var a0 := deg_to_rad(deg_start)
	var a1 := deg_to_rad(deg_end)
	for i in range(segs):
		var t0 := float(i) / float(segs)
		var t1 := float(i + 1) / float(segs)
		var ang0 := lerpf(a0, a1, t0)
		var ang1 := lerpf(a0, a1, t1)
		# Tebal pita memuncak di tengah busur dan meruncing di kedua ujung sabit!
		var w0 := sin(t0 * PI)
		var w1 := sin(t1 * PI)
		var ro0 := lerpf(r_inner, r_outer, maxf(0.10, w0))
		var ro1 := lerpf(r_inner, r_outer, maxf(0.10, w1))
		var ri0 := lerpf(r_inner + 0.14, r_inner, w0)
		var ri1 := lerpf(r_inner + 0.14, r_inner, w1)
		var p_in0 := Vector3(sin(ang0) * ri0, 0.0, cos(ang0) * ri0)
		var p_out0 := Vector3(sin(ang0) * ro0, 0.06 * w0, cos(ang0) * ro0)
		var p_in1 := Vector3(sin(ang1) * ri1, 0.0, cos(ang1) * ri1)
		var p_out1 := Vector3(sin(ang1) * ro1, 0.06 * w1, cos(ang1) * ro1)
		st.set_normal(Vector3.UP)
		st.add_vertex(p_in0); st.add_vertex(p_out0); st.add_vertex(p_out1)
		st.add_vertex(p_in0); st.add_vertex(p_out1); st.add_vertex(p_in1)
	return st.commit()


func _build_thrust_lance_mesh(length_z: float, max_r: float) -> ArrayMesh:
	# Kilat tombak silang tajam (meruncing di pangkal DAN meruncing seperti jarum di ujung +Z!)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var planes: Array[Vector3] = [
		Vector3(max_r, 0.0, 0.0),
		Vector3(0.0, max_r * 0.85, 0.0),
	]
	for wv: Vector3 in planes:
		var p_back := Vector3(0.0, 0.0, 0.0)
		var p_mid_a: Vector3 = Vector3(0.0, 0.0, length_z * 0.32) + wv
		var p_mid_b: Vector3 = Vector3(0.0, 0.0, length_z * 0.32) - wv
		var p_tip := Vector3(0.0, 0.0, length_z)
		st.set_normal(Vector3.UP)
		st.add_vertex(p_back); st.add_vertex(p_mid_a); st.add_vertex(p_tip)
		st.add_vertex(p_back); st.add_vertex(p_tip); st.add_vertex(p_mid_b)
	return st.commit()


func _on_bahula_attack_performed(combo_step: int, is_moving: bool, fdir: Vector2, hit_positions: Array, hit_any: bool) -> void:
	_total_attacks_seen += 1
	_bahula_combo_step = combo_step
	_bahula_attack_moving = is_moving

	if bahula_root != null and fdir.length_squared() > 0.01:
		bahula_root.rotation.y = atan2(fdir.x, fdir.y)

	var prefix := "tebaskiri" if combo_step == 1 else ("tebaskanan" if combo_step == 2 else "tusuk")
	var suffix := "gerak" if is_moving else "diam"
	var clip_key := "%s_%s" % [prefix, suffix]
	_bahula_attack_speed = 1.48 if combo_step != 3 else 1.38
	_bahula_attack_timer = 0.27 if combo_step != 3 else 0.34
	_play_bahula_anim(clip_key, _bahula_attack_speed, true)

	# Aktifkan 3D blade trail sesuai jenis serangan!
	_fx_kind = combo_step
	_fx_duration = 0.17 if combo_step != 3 else 0.22
	_fx_timer = _fx_duration
	if _slash_left_pivot != null:
		_slash_left_pivot.visible = (combo_step == 1)
		_slash_left_pivot.rotation = Vector3(deg_to_rad(8.0), deg_to_rad(-34.0), deg_to_rad(-12.0))
		_slash_left_pivot.scale = Vector3.ONE * (0.94 if is_moving else 1.06)
	if _slash_right_pivot != null:
		_slash_right_pivot.visible = (combo_step == 2)
		_slash_right_pivot.rotation = Vector3(deg_to_rad(8.0), deg_to_rad(34.0), deg_to_rad(12.0))
		_slash_right_pivot.scale = Vector3.ONE * (0.94 if is_moving else 1.06)
	if _thrust_pivot != null:
		_thrust_pivot.visible = (combo_step == 3)
		_thrust_pivot.scale = Vector3(0.85, 0.85, 0.45)

	if hit_any:
		_hitstop_timer = 0.050 if combo_step == 3 else 0.036
		_shake_duration = 0.14 if combo_step == 3 else 0.11
		_shake_timer = _shake_duration
		_shake_mag = 0.14 if combo_step == 3 else 0.085
		_shake_dir = Vector3(fdir.x, 0.22, fdir.y).normalized()
		var spark_col := Color(1.0, 0.97, 0.72, 0.98) if combo_step == 3 else Color(1.0, 0.84, 0.34, 0.96)
		var per_target := 9 if combo_step == 3 else 6
		for hp2 in hit_positions:
			if hp2 is Vector2:
				_spawn_sparks(Stage01ToonBuilder3D.map_to_3d(hp2 as Vector2, 1.05), fdir, per_target, spark_col, combo_step == 3)


func _on_bahula_dash_performed(_dash_dir: Vector2) -> void:
	_bahula_attack_timer = 0.0
	if bahula_root != null and _dash_ring != null:
		_dash_ring.position = bahula_root.position + Vector3(0.0, 0.24, 0.0)
		_dash_ring.scale = Vector3(0.65, 1.0, 0.65)
		_dash_ring.visible = true
		_dash_ring_timer = 0.24


func _spawn_sparks(origin_3d: Vector3, atk_dir: Vector2, count: int, col: Color, is_finisher: bool) -> void:
	if _sparks.is_empty():
		return
	var base_dir := Vector3(atk_dir.x, 0.35, atk_dir.y).normalized()
	for i in range(count):
		var s: Dictionary = _sparks[_spark_cursor % _sparks.size()]
		_spark_cursor += 1
		var smi := s["node"] as MeshInstance3D
		var smat := s["mat"] as StandardMaterial3D
		var spread := Vector3(randf_range(-1.0, 1.0), randf_range(0.15, 1.15), randf_range(-1.0, 1.0)).normalized()
		var vel: Vector3 = (base_dir * 0.55 + spread * 0.85).normalized() * randf_range(3.8, 7.2 if is_finisher else 5.6)
		smi.position = origin_3d + Vector3(randf_range(-0.18, 0.18), randf_range(-0.15, 0.22), randf_range(-0.18, 0.18))
		smi.scale = Vector3.ONE * (1.28 if is_finisher else 0.95)
		smi.look_at(smi.position + vel, Vector3.UP)
		smi.visible = true
		smat.albedo_color = col
		s["vel"] = vel
		s["max_life"] = 0.28 if is_finisher else 0.22
		s["life"] = float(s["max_life"])


func trigger_wira_inspect(dur: float = 0.78) -> void:
	wira_inspect_timer = maxf(wira_inspect_timer, dur)


func spawn_heal_halo_2d(pos_2d: Vector2) -> void:
	if _heal_halo == null:
		return
	_heal_halo_base_pos = Stage01ToonBuilder3D.map_to_3d(pos_2d, 0.18)
	_heal_halo.position = _heal_halo_base_pos
	_heal_halo.scale = Vector3(0.75, 1.0, 0.75)
	_heal_halo.visible = true
	_heal_halo_timer = 0.65


func get_camera_shake_offset() -> Vector3:
	if _shake_timer <= 0.0:
		return Vector3.ZERO
	var t := _shake_timer / maxf(0.01, _shake_duration)
	var pulse := sin(t * PI * 3.0) * t
	return _shake_dir * (_shake_mag * pulse)


func get_debug_state() -> Dictionary:
	return {
		"wira_key": wira_cur_key,
		"wira_anim": wira_cur_anim,
		"wira_speed": wira_anim.speed_scale if wira_anim != null else 0.0,
		"wira_yaw": wira_root.rotation.y if wira_root != null else 0.0,
		"bahula_key": bahula_cur_key,
		"bahula_anim": bahula_cur_anim,
		"bahula_speed": bahula_anim.speed_scale if bahula_anim != null else 0.0,
		"bahula_yaw": bahula_root.rotation.y if bahula_root != null else 0.0,
		"combo_step": _bahula_combo_step,
		"attack_moving": _bahula_attack_moving,
		"attack_count": _total_attacks_seen,
	}


func sync(delta: float) -> void:
	_sync_wira(delta)
	_sync_bahula(delta)
	_update_vfx(delta)


func _sync_wira(delta: float) -> void:
	if player_tabib == null or wira_root == null:
		return
	var target_pos := Stage01ToonBuilder3D.map_to_3d(player_tabib.global_position, 0.0)
	var moved_spd := target_pos.distance_to(wira_last_pos) / maxf(delta, 0.0001)
	var vel_spd := player_tabib.velocity.length() * PX_TO_M
	var speed_mps := maxf(vel_spd, moved_spd)
	wira_root.position = target_pos
	wira_last_pos = target_pos

	if wira_ring != null:
		wira_ring.visible = (GameManager.active_character == GameManager.ActiveCharacter.TABIB)

	var look_v: Vector2 = player_tabib.velocity if player_tabib.velocity.length() > 12.0 else (
		player_tabib.get("last_move_dir") if "last_move_dir" in player_tabib else Vector2.DOWN
	)
	if look_v.length_squared() > 0.01:
		var target_yaw := atan2(look_v.x, look_v.y)
		wira_root.rotation.y = lerp_angle(wira_root.rotation.y, target_yaw, 1.0 - exp(-14.0 * delta))

	if wira_inspect_timer > 0.0:
		wira_inspect_timer = maxf(0.0, wira_inspect_timer - delta)
		_play_wira_anim("periksa", 1.0)
	elif speed_mps > 0.35:
		if bool(player_tabib.get("is_sprinting")):
			_play_wira_anim("sprint", clampf(speed_mps / 4.2, 0.85, 2.1))
		else:
			_play_wira_anim("jalan", clampf(speed_mps / 2.8, 0.65, 2.0))
	else:
		_play_wira_anim("diam", 1.0)


func _sync_bahula(delta: float) -> void:
	if player_bahula == null or bahula_root == null:
		return
	var target_pos := Stage01ToonBuilder3D.map_to_3d(player_bahula.global_position, 0.0)
	var moved_spd := target_pos.distance_to(_bahula_last_pos) / maxf(delta, 0.0001)
	var vel_spd := player_bahula.velocity.length() * PX_TO_M
	var spd := maxf(vel_spd, moved_spd)
	bahula_root.position = target_pos
	_bahula_last_pos = target_pos

	if bahula_ring != null:
		bahula_ring.visible = (GameManager.active_character == GameManager.ActiveCharacter.BAHULA)

	var fdir: Vector2 = player_bahula.get("facing_dir") if "facing_dir" in player_bahula else Vector2.UP
	if _bahula_attack_timer <= 0.0 and player_bahula.velocity.length() > 14.0:
		fdir = player_bahula.velocity
	if fdir.length_squared() > 0.01:
		var rot_rate := 24.0 if _bahula_attack_timer > 0.0 else 16.0
		bahula_root.rotation.y = lerp_angle(bahula_root.rotation.y, atan2(fdir.x, fdir.y), 1.0 - exp(-rot_rate * delta))

	# Micro hit-stop visual (hanya memperlambat klip animasi sejenak saat hantaman masuk!)
	if _hitstop_timer > 0.0:
		_hitstop_timer = maxf(0.0, _hitstop_timer - delta)
		if bahula_anim != null:
			bahula_anim.speed_scale = 0.06
		return

	var dash_t: float = float(player_bahula.get("_dash_timer")) if "_dash_timer" in player_bahula else 0.0
	if _bahula_attack_timer > 0.0:
		_bahula_attack_timer = maxf(0.0, _bahula_attack_timer - delta)
		if bahula_anim != null:
			bahula_anim.speed_scale = _bahula_attack_speed
	elif dash_t > 0.0:
		_play_bahula_anim("dash", 1.45)
	elif spd > 0.35:
		if bool(player_bahula.get("is_sprinting")):
			_play_bahula_anim("sprint", clampf(spd / 4.2, 0.85, 2.1))
		else:
			_play_bahula_anim("jalan", clampf(spd / 2.8, 0.65, 2.0))
	else:
		_play_bahula_anim("diam", 1.0)


func _update_vfx(delta: float) -> void:
	if _shake_timer > 0.0:
		_shake_timer = maxf(0.0, _shake_timer - delta)

	if _fx_timer > 0.0:
		_fx_timer = maxf(0.0, _fx_timer - delta)
		var p := 1.0 - (_fx_timer / maxf(0.01, _fx_duration))
		var alpha := clampf(1.0 - p * p, 0.0, 1.0)
		if _fx_kind == 1 and _slash_left_pivot != null:
			_slash_left_pivot.rotation.y = lerpf(deg_to_rad(-38.0), deg_to_rad(44.0), p)
			_slash_left_mat.albedo_color.a = alpha * 0.94
		elif _fx_kind == 2 and _slash_right_pivot != null:
			_slash_right_pivot.rotation.y = lerpf(deg_to_rad(38.0), deg_to_rad(-44.0), p)
			_slash_right_mat.albedo_color.a = alpha * 0.94
		elif _fx_kind == 3 and _thrust_pivot != null:
			var ext := clampf(p * 2.4, 0.0, 1.0)
			_thrust_pivot.scale = Vector3(lerpf(0.9, 1.18, p), lerpf(0.9, 1.18, p), lerpf(0.42, 1.28, ext))
			_thrust_spear_mat.albedo_color.a = alpha * 0.96
			if _thrust_ring_mesh != null:
				var rs := lerpf(0.55, 1.85, p)
				_thrust_ring_mesh.scale = Vector3(rs, rs, 1.0)
				_thrust_ring_mat.albedo_color.a = alpha * 0.85
		if _fx_timer <= 0.0:
			if _slash_left_pivot != null:
				_slash_left_pivot.visible = false
			if _slash_right_pivot != null:
				_slash_right_pivot.visible = false
			if _thrust_pivot != null:
				_thrust_pivot.visible = false
			_fx_kind = 0

	for s in _sparks:
		var lf := float(s["life"])
		if lf <= 0.0:
			continue
		lf = maxf(0.0, lf - delta)
		s["life"] = lf
		var smi := s["node"] as MeshInstance3D
		if lf <= 0.0:
			smi.visible = false
			continue
		var v: Vector3 = s["vel"]
		v.y -= 9.5 * delta
		s["vel"] = v
		smi.position += v * delta
		var ratio := lf / maxf(0.01, float(s["max_life"]))
		smi.scale = Vector3.ONE * lerpf(0.22, 1.05, ratio)
		(s["mat"] as StandardMaterial3D).albedo_color.a = ratio

	if _dash_ring_timer > 0.0 and _dash_ring != null:
		_dash_ring_timer = maxf(0.0, _dash_ring_timer - delta)
		var dp := 1.0 - (_dash_ring_timer / 0.24)
		var ds := lerpf(0.65, 1.85, dp)
		_dash_ring.scale = Vector3(ds, 1.0, ds)
		_dash_ring_mat.albedo_color.a = (1.0 - dp) * 0.72
		if _dash_ring_timer <= 0.0:
			_dash_ring.visible = false

	if _heal_halo_timer > 0.0 and _heal_halo != null:
		_heal_halo_timer = maxf(0.0, _heal_halo_timer - delta)
		var hp := 1.0 - (_heal_halo_timer / 0.65)
		_heal_halo.position = _heal_halo_base_pos + Vector3(0.0, hp * 1.95, 0.0)
		var hs := lerpf(0.75, 1.55, hp)
		_heal_halo.scale = Vector3(hs, 1.0, hs)
		_heal_halo_mat.albedo_color.a = sin(hp * PI) * 0.85
		if _heal_halo_timer <= 0.0:
			_heal_halo.visible = false


func _play_wira_anim(key: String, spd: float, force_restart: bool = false) -> void:
	if wira_anim == null or not wira_anim_map.has(key):
		return
	var tname: String = wira_anim_map[key]
	if force_restart:
		wira_anim.stop()
		wira_anim.play(tname, 0.04)
		wira_cur_anim = tname
		wira_cur_key = key
	elif wira_cur_anim != tname:
		wira_anim.play(tname, 0.14)
		wira_cur_anim = tname
		wira_cur_key = key
	wira_anim.speed_scale = spd


func _play_bahula_anim(key: String, spd: float, force_restart: bool = false) -> void:
	if bahula_anim == null or not bahula_anim_map.has(key):
		return
	var tname: String = bahula_anim_map[key]
	if force_restart:
		bahula_anim.stop()
		bahula_anim.play(tname, 0.03)
		bahula_cur_anim = tname
		bahula_cur_key = key
	elif bahula_cur_anim != tname:
		bahula_anim.play(tname, 0.11)
		bahula_cur_anim = tname
		bahula_cur_key = key
	bahula_anim.speed_scale = spd
