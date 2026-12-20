extends Stage01ToonBuilder3D
class_name Stage02ToonBuilder3D

## Pembangun aset & material 3D khusus Stage 2 ("Pulau Sendang di Tengah Rimba" — Tahap 2 Lock-In Blender GLB).
## Memuat 6 model Blender GLB baru (Penjaga Rimbun 5 klip NLA, Murid Teluh Awal 5 klip NLA,
## Tenda Pengungsi, Pendapa Sendang Joglo-Limasan, Meja Alkimia Posko, & Anglo Kemenyan)
## dengan pemetaan material lukis tangan + toon + garis tinta #231815 serasi penuh dengan Stage 1 3D!

const HERB_GLB_MAP_S2 := {
	"temu_ireng": "res://assets/stage1_3d/herbal/herbal_rimpang.glb",
	"lempuyang": "res://assets/stage1_3d/herbal/herbal_rimpang.glb",
	"lengkuas": "res://assets/stage1_3d/herbal/herbal_rimpang.glb",
	"temu_kunci": "res://assets/stage1_3d/herbal/herbal_rimpang.glb",
	"bangle": "res://assets/stage1_3d/herbal/herbal_rimpang.glb",
	"daun_salam": "res://assets/stage1_3d/herbal/herbal_daun_jantung.glb",
	"daun_jambu_biji": "res://assets/stage1_3d/herbal/herbal_daun_jantung.glb",
	"pegagan": "res://assets/stage1_3d/herbal/herbal_daun_jantung.glb",
	"daun_saga": "res://assets/stage1_3d/herbal/herbal_bunga_semak.glb",
	"daun_kelor": "res://assets/stage1_3d/herbal/herbal_bunga_semak.glb",
	"kumis_kucing": "res://assets/stage1_3d/herbal/herbal_bunga_semak.glb",
	"adas_manis": "res://assets/stage1_3d/herbal/herbal_rumput_tinggi.glb",
	"ketumbar": "res://assets/stage1_3d/herbal/herbal_rumput_tinggi.glb",
	"kapulaga": "res://assets/stage1_3d/herbal/herbal_rumput_tinggi.glb",
	"kayu_manis": "res://assets/stage1_3d/herbal/herbal_asam_jawa.glb",
	"kayu_secang": "res://assets/stage1_3d/herbal/herbal_asam_jawa.glb",
	"brotowali": "res://assets/stage1_3d/herbal/herbal_asam_jawa.glb",
	"cengkeh": "res://assets/stage1_3d/herbal/herbal_bunga_semak.glb",
	"lada_hitam": "res://assets/stage1_3d/herbal/herbal_bunga_semak.glb",
	"biji_pala": "res://assets/stage1_3d/herbal/herbal_asam_jawa.glb",
	"jeruk_nipis": "res://assets/stage1_3d/herbal/herbal_asam_jawa.glb",
	"biji_kecubung": "res://assets/stage1_3d/herbal/herbal_kecubung_toksik.glb",
}

const PALETTE_S2 := {
	# Penjaga Rimbun (Raksasa Akar Teluh)
	"M_Rimbun_KulitKayu": ["#5B4430", "#35261A", 0.20, false, 0.018],
	"M_Rimbun_AkarGelap": ["#422F20", "#241810", 0.22, false, 0.017],
	"M_Rimbun_Lumut": ["#4B7E43", "#2A4C29", 0.20, false, 0.016],
	"M_Rimbun_DaunMuda": ["#7EB052", "#476C2F", 0.18, false, 0.014],
	"M_Rimbun_IntiTeluh": ["#DA7BFF", "#9E3ED4", 0.10, true, 0.0],
	"M_Rimbun_Mata": ["#FFE666", "#D9A426", 0.10, true, 0.0],
	# Murid Teluh Awal (Cantrik Girah)
	"M_Teluh_Jubah": ["#4C2D6C", "#2A1642", 0.20, false, 0.016],
	"M_Teluh_JubahGelap": ["#301B47", "#1A0D2A", 0.22, false, 0.015],
	"M_Teluh_Selendang": ["#B552E6", "#6E2898", 0.18, false, 0.012],
	"M_Teluh_Emas": ["#E6BF5E", "#9C7A2D", 0.18, false, 0.010],
	"M_Teluh_Tudung": ["#3A2C4A", "#1E1629", 0.22, false, 0.016],
	"M_Teluh_Kulit": ["#C59B7B", "#8D674B", 0.18, false, 0.012],
	"M_Teluh_KayuTongkat": ["#6B4527", "#3D2412", 0.22, false, 0.013],
	"M_Teluh_Bola": ["#F28CFF", "#B442DB", 0.10, true, 0.0],
	"M_Teluh_Mata": ["#F7AEFF", "#B85CD4", 0.10, true, 0.0],
	# Properti bercahaya Stage 2
	"M_ApiObor": ["#FFD052", "#E38B24", 0.10, true, 0.0],
	"M_CairanUsada": ["#5CE8C0", "#2A9C86", 0.10, true, 0.0],
	"M_BaraTeluh": ["#EF80FF", "#A83CD4", 0.10, true, 0.0],
}


var water_shader_s2: Shader


func _init() -> void:
	super._init()
	water_shader_s2 = load("res://assets/uji_kamera_miring/air_sendang_tinta.gdshader") as Shader


func apply_s2_character_materials(node: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for s_idx in range(mi.mesh.get_surface_count()):
				var orig := mi.get_active_material(s_idx)
				var mname := orig.resource_name if orig != null else ""
				var cfg: Variant = null
				for k in PALETTE_S2.keys():
					if mname.begins_with(k):
						cfg = PALETTE_S2[k]
						break
				if cfg != null:
					var sm := _make_toon_mat(Color(cfg[0]), Color(cfg[1]), float(cfg[2]), bool(cfg[3]), float(cfg[4]), true)
					mi.set_surface_override_material(s_idx, sm)
				elif orig is StandardMaterial3D:
					var c := (orig as StandardMaterial3D).albedo_color
					var ow := 0.0 if (mname.contains("Mata") or mname.contains("Bola") or mname.contains("Inti")) else 0.015
					mi.set_surface_override_material(s_idx, make_custom_toon_mat(c, 0.34, ow, false, true))
	for child in node.get_children():
		apply_s2_character_materials(child)


func apply_s2_env_materials(node: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for s_idx in range(mi.mesh.get_surface_count()):
				var orig := mi.get_active_material(s_idx)
				var mname := orig.resource_name if orig != null else ""
				var handled := false
				for k in ["M_ApiObor", "M_CairanUsada", "M_BaraTeluh"]:
					if mname.begins_with(k):
						var cfg: Array = PALETTE_S2[k]
						mi.set_surface_override_material(s_idx, _make_toon_mat(Color(cfg[0]), Color(cfg[1]), float(cfg[2]), bool(cfg[3]), float(cfg[4]), true))
						handled = true
						break
				if not handled:
					var mapped_key := ""
					for prefix in ENV_GLB_MAT_MAP.keys():
						if mname.begins_with(prefix):
							mapped_key = String(ENV_GLB_MAT_MAP[prefix])
							break
					if mapped_key != "":
						mi.set_surface_override_material(s_idx, get_mat(mapped_key, true))
					elif orig is StandardMaterial3D:
						var c := (orig as StandardMaterial3D).albedo_color
						mi.set_surface_override_material(s_idx, make_custom_toon_mat(c, 0.32, 0.015, false, true))
	for child in node.get_children():
		apply_s2_env_materials(child)


func build_herb_s2_3d(herb_name: String, flower_col: Color, is_toxic: bool, herb_id: String) -> Dictionary:
	var root := Node3D.new()
	var bush := Node3D.new()
	root.add_child(bush)
	var glb_path: String = String(HERB_GLB_MAP_S2.get(herb_id, HERB_GLB_MAP.get(herb_id, "res://assets/stage1_3d/herbal/herbal_rimpang.glb")))
	var packed := load(glb_path) as PackedScene
	if packed != null:
		var inst := packed.instantiate()
		var sc_h := 1.28 if is_toxic else 1.22
		inst.scale = Vector3(sc_h, sc_h, sc_h)
		bush.add_child(inst)
		apply_herb_glb_materials(inst, flower_col, is_toxic)
	else:
		var m_leaf := get_mat("daun_desa")
		var m_fl := make_custom_toon_mat(flower_col, 0.25, 0.010)
		_add_sphere(bush, Vector3(0.0, 0.22, 0.0), 0.24, m_leaf, Vector3(1.2, 0.72, 1.2))
		_add_sphere(bush, Vector3(0.0, 0.42, 0.0), 0.12, m_fl)

	root.add_child(make_contact_shadow(0.48, 0.30))
	var ready_ring := make_ground_ring(
		0.76 if is_toxic else 0.62,
		Color(0.86, 0.28, 0.96, 0.90) if is_toxic else Color(0.72, 0.96, 0.50, 0.66)
	)
	root.add_child(ready_ring)
	var toxic_ring: MeshInstance3D = ready_ring if is_toxic else null

	var lbl := Label3D.new()
	lbl.position = Vector3(0.0, 1.24, 0.0)
	lbl.visible = false
	root.add_child(lbl)
	return {"root": root, "bush": bush, "ready_ring": ready_ring, "toxic_ring": toxic_ring, "label": lbl}


func make_water_mat_s2(is_misty: bool, use_flow_uv: bool = true) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	var tex := _load_env_tex("tex_sungai_air.png")
	if water_shader_s2 != null and tex != null:
		sm.shader = water_shader_s2
		sm.set_shader_parameter("water_tex", tex)
		sm.set_shader_parameter("use_flow_uv", use_flow_uv)
		if use_flow_uv:
			sm.set_shader_parameter("uv_scale", Vector2(0.85, 0.22))
			sm.set_shader_parameter("scroll_a", Vector2(0.0, -0.105))
			sm.set_shader_parameter("scroll_b", Vector2(0.032, -0.060))
		else:
			sm.set_shader_parameter("uv_scale", Vector2(0.16, 0.16))
			sm.set_shader_parameter("scroll_a", Vector2(0.014, -0.038) if not is_misty else Vector2(-0.018, 0.024))
			sm.set_shader_parameter("scroll_b", Vector2(-0.020, -0.022) if not is_misty else Vector2(0.022, -0.018))
		if is_misty:
			sm.set_shader_parameter("deep_color", Color("#3E336A"))
			sm.set_shader_parameter("shallow_color", Color("#6B5DA3"))
			sm.set_shader_parameter("foam_color", Color("#CDB8F5"))
			sm.set_shader_parameter("highlight_color", Color("#B99CE8"))
			sm.set_shader_parameter("foam_width", 0.105)
			sm.set_shader_parameter("foam_strength", 0.44)
			sm.set_shader_parameter("ripple_strength", 0.36)
		else:
			sm.set_shader_parameter("deep_color", Color("#256A76"))
			sm.set_shader_parameter("shallow_color", Color("#4B9C9A"))
			sm.set_shader_parameter("foam_color", Color("#D4F2E8"))
			sm.set_shader_parameter("highlight_color", Color("#9FE4DC"))
			sm.set_shader_parameter("foam_width", 0.098)
			sm.set_shader_parameter("foam_strength", 0.46)
			sm.set_shader_parameter("ripple_strength", 0.40)
		return sm
	# Fallback aman bila shader khusus belum termuat (memakai uniform toon_tinta yang benar!)
	sm.shader = toon_shader
	if tex != null:
		sm.set_shader_parameter("albedo_tex", tex)
		sm.set_shader_parameter("use_texture", true)
		sm.set_shader_parameter("use_world_uv", true)
		sm.set_shader_parameter("uv_scale", Vector2(0.18, 0.16))
		sm.set_shader_parameter("uv_scroll", Vector2(0.012, -0.045) if not is_misty else Vector2(-0.015, 0.025))
		sm.set_shader_parameter("tex_lit_tint", Color("#8C82C2") if is_misty else Color("#9DE6DE"))
		sm.set_shader_parameter("tex_shadow_tint", Color("#564F7D") if is_misty else Color("#5A8E96"))
	sm.set_shader_parameter("lit_color", Color("#645C99") if is_misty else Color("#3E8F96"))
	sm.set_shader_parameter("shadow_color", Color("#3E3960") if is_misty else Color("#285D68"))
	sm.set_shader_parameter("shadow_threshold", 0.14)
	sm.set_shader_parameter("is_unshaded", true)
	return sm


func make_riverbank_mat_s2(is_misty: bool) -> ShaderMaterial:
	var tint := Color("#6E6884") if is_misty else Color("#808866")
	return make_textured_ground_mat("tex_jalan_hutan.png", tint, Vector2(0.18, 0.18))


func _add_up_tri_uv(st: SurfaceTool, p0: Vector3, uv0: Vector2, p1: Vector3, uv1: Vector2, p2: Vector3, uv2: Vector2) -> void:
	if (p1 - p0).cross(p2 - p0).y > 0.0:
		var tmp_p := p1
		var tmp_u := uv1
		p1 = p2
		uv1 = uv2
		p2 = tmp_p
		uv2 = tmp_u
	st.set_normal(Vector3.UP)
	st.set_uv(uv0)
	st.add_vertex(p0)
	st.set_normal(Vector3.UP)
	st.set_uv(uv1)
	st.add_vertex(p1)
	st.set_normal(Vector3.UP)
	st.set_uv(uv2)
	st.add_vertex(p2)


func build_river_ribbon_uv_3d(left_pts: PackedVector2Array, right_pts: PackedVector2Array, y_height: float, mat: Material, node_name: String, expand_px: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var n := mini(left_pts.size(), right_pts.size())
	if n < 2:
		return mi
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var dist_m: float = 0.0
	for i in range(n - 1):
		var l0 := left_pts[i]
		var r0 := right_pts[i]
		var l1 := left_pts[i + 1]
		var r1 := right_pts[i + 1]
		var seg_m := ((l0 + r0) * 0.5).distance_to((l1 + r1) * 0.5) * PX_TO_M
		if expand_px > 0.0:
			var d0 := (r0 - l0).normalized() * expand_px
			var d1 := (r1 - l1).normalized() * expand_px
			l0 -= d0
			r0 += d0
			l1 -= d1
			r1 += d1
		var a := Vector3(l0.x * PX_TO_M, y_height, l0.y * PX_TO_M)
		var b := Vector3(r0.x * PX_TO_M, y_height, r0.y * PX_TO_M)
		var c := Vector3(r1.x * PX_TO_M, y_height, r1.y * PX_TO_M)
		var d := Vector3(l1.x * PX_TO_M, y_height, l1.y * PX_TO_M)
		var next_dist_m := dist_m + seg_m
		_add_up_tri_uv(st, a, Vector2(0.0, dist_m), b, Vector2(1.0, dist_m), c, Vector2(1.0, next_dist_m))
		_add_up_tri_uv(st, a, Vector2(0.0, dist_m), c, Vector2(1.0, next_dist_m), d, Vector2(0.0, next_dist_m))
		dist_m = next_dist_m
	mi.mesh = st.commit()
	mi.material_override = mat
	return mi


func _point_dist_to_polyline(pt: Vector2, line: PackedVector2Array) -> float:
	var best: float = INF
	for i in range(line.size() - 1):
		var cp := Geometry2D.get_closest_point_to_segment(pt, line[i], line[i + 1])
		best = minf(best, pt.distance_to(cp))
	return best


func build_sendang_pool_mesh_3d(poly: PackedVector2Array, center: Vector2, y_height: float, mat: Material, node_name: String, river_pts: PackedVector2Array = PackedVector2Array()) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var count := poly.size()
	if count < 3:
		return mi
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c3 := Vector3(center.x * PX_TO_M, y_height, center.y * PX_TO_M)
	var rim_u := PackedFloat32Array()
	rim_u.resize(count)
	for i in range(count):
		var u_val: float = 0.0
		if river_pts.size() >= 2:
			var d_riv := _point_dist_to_polyline(poly[i], river_pts)
			if d_riv < 95.0:
				# Buka buih pantai di muara sungai agar air kolam mengalir menyatu mulus ke sungai!
				u_val = clampf((95.0 - d_riv) / 55.0, 0.0, 1.0) * 0.38
		rim_u[i] = u_val
	for i in range(count):
		var j := (i + 1) % count
		var o0 := poly[i]
		var o1 := poly[j]
		var m0 := center.lerp(o0, 0.72)
		var m1 := center.lerp(o1, 0.72)
		var p_o0 := Vector3(o0.x * PX_TO_M, y_height, o0.y * PX_TO_M)
		var p_o1 := Vector3(o1.x * PX_TO_M, y_height, o1.y * PX_TO_M)
		var p_m0 := Vector3(m0.x * PX_TO_M, y_height, m0.y * PX_TO_M)
		var p_m1 := Vector3(m1.x * PX_TO_M, y_height, m1.y * PX_TO_M)
		var u0: float = rim_u[i]
		var u1: float = rim_u[j]
		var um0: float = maxf(0.28, u0)
		var um1: float = maxf(0.28, u1)
		_add_up_tri_uv(st, c3, Vector2(0.50, 0.50), p_m0, Vector2(um0, 0.0), p_m1, Vector2(um1, 1.0))
		_add_up_tri_uv(st, p_m0, Vector2(um0, 0.0), p_o0, Vector2(u0, 0.0), p_o1, Vector2(u1, 1.0))
		_add_up_tri_uv(st, p_m0, Vector2(um0, 0.0), p_o1, Vector2(u1, 1.0), p_m1, Vector2(um1, 1.0))
	mi.mesh = st.commit()
	mi.material_override = mat
	return mi


func build_tenda_pengungsi_3d() -> Dictionary:
	## Tenda Pengungsi Bambu Jawa — GLB Blender bertekstur lukis tangan + AtapGroup terpisah!
	var root := Node3D.new()
	var roof: Node3D = null
	var packed := load("res://assets/stage2_3d/lingkungan/tenda_pengungsi_jawa.glb") as PackedScene
	if packed != null:
		var inst := packed.instantiate() as Node3D
		root.add_child(inst)
		apply_s2_env_materials(inst)
		roof = find_node_recursive(inst, "AtapGroup")
	else:
		_add_box(root, Vector3(0.0, 0.95, 0.0), Vector3(4.1, 1.9, 2.5), get_mat("dinding"))
	return {"root": root, "roof": roof, "light": null, "size": Vector2(4.4, 2.7)}


func build_pendapa_sendang_3d() -> Dictionary:
	## Pendapa Sendang Joglo-Limasan — GLB Blender bertekstur + AtapGroup terpisah + cahaya pelita!
	var root := Node3D.new()
	var roof: Node3D = null
	var packed := load("res://assets/stage2_3d/lingkungan/pendapa_sendang_jawa.glb") as PackedScene
	if packed != null:
		var inst := packed.instantiate() as Node3D
		root.add_child(inst)
		apply_s2_env_materials(inst)
		roof = find_node_recursive(inst, "AtapGroup")
	else:
		_add_box(root, Vector3(0.0, 1.1, 0.0), Vector3(4.8, 2.2, 3.2), get_mat("kayu"))

	var light := OmniLight3D.new()
	light.position = Vector3(-1.92, 2.25, 1.25)
	light.light_color = Color(1.0, 0.80, 0.46)
	light.light_energy = 0.92
	light.omni_range = 7.4
	light.shadow_enabled = false
	root.add_child(light)
	return {"root": root, "roof": roof, "light": light, "size": Vector2(4.9, 3.4)}


func build_meja_alkimia_3d() -> Dictionary:
	## Meja Alkimia Posko — GLB Blender (Lumpang/Alu, Kuali Usada, Jemuran Herbal, Lontar) + aura!
	var root := Node3D.new()
	var packed := load("res://assets/stage2_3d/lingkungan/meja_alkimia_posko.glb") as PackedScene
	if packed != null:
		var inst := packed.instantiate() as Node3D
		root.add_child(inst)
		apply_s2_env_materials(inst)
	else:
		_add_box(root, Vector3(0.0, 0.5, 0.0), Vector3(2.4, 1.0, 1.3), get_mat("kayu"))

	var ring := make_ground_ring(1.70, Color(0.35, 0.94, 0.82, 0.72))
	root.add_child(ring)
	var light := OmniLight3D.new()
	light.position = Vector3(0.35, 1.85, 0.0)
	light.light_color = Color(0.55, 0.98, 0.85)
	light.light_energy = 0.85
	light.omni_range = 5.8
	light.shadow_enabled = false
	root.add_child(light)
	return {"root": root, "ring": ring, "light": light}


func build_anglo_kemenyan_3d(with_light: bool = true) -> Dictionary:
	## Anglo Kemenyan — GLB Blender Pedestal Batu Candi + Wadah Terakota + Bara Teluh!
	var root := Node3D.new()
	var packed := load("res://assets/stage2_3d/lingkungan/anglo_kemenyan_jawa.glb") as PackedScene
	if packed != null:
		var inst := packed.instantiate() as Node3D
		root.add_child(inst)
		apply_s2_env_materials(inst)
	else:
		_add_cyl(root, Vector3(0.0, 0.5, 0.0), 0.36, 0.44, 1.0, get_mat("batu_lumut"), 10)
	var light: OmniLight3D = null
	if with_light:
		light = OmniLight3D.new()
		light.position = Vector3(0.0, 1.38, 0.0)
		light.light_color = Color(0.84, 0.44, 1.0)
		light.light_energy = 0.95
		light.omni_range = 6.8
		light.shadow_enabled = false
		root.add_child(light)
	return {"root": root, "light": light}


func build_posko_bamboo_gate_3d(vertical_gate: bool = false) -> Dictionary:
	var root := Node3D.new()
	var m_bambu := get_mat("bambu")
	var m_kayu := get_mat("kayu")
	for sx in [-2.35, 2.35]:
		_add_cyl(root, Vector3(sx, 1.35, 0.0), 0.16, 0.20, 2.70, m_kayu, 8)
		_add_cyl(root, Vector3(sx * 0.88, 1.15, 0.0), 0.09, 0.10, 2.30, m_bambu, 8)
		_add_sphere(root, Vector3(sx, 2.82, 0.0), 0.17, get_mat("api_obor"))
	_add_cyl(root, Vector3(0.0, 2.52, 0.0), 0.12, 0.12, 5.20, m_bambu, 8).rotation.z = PI * 0.5
	_add_cyl(root, Vector3(0.0, 2.82, 0.0), 0.09, 0.09, 5.45, m_bambu, 8).rotation.z = PI * 0.5

	var mist := MeshInstance3D.new()
	var qm := BoxMesh.new()
	qm.size = Vector3(4.35, 2.15, 0.18)
	mist.mesh = qm
	mist.position = Vector3(0.0, 1.12, 0.0)
	mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m_mat := StandardMaterial3D.new()
	m_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m_mat.albedo_color = Color(0.68, 0.34, 0.92, 0.36)
	mist.material_override = m_mat
	root.add_child(mist)

	if vertical_gate:
		root.rotation.y = PI * 0.5
	return {"root": root, "mist": mist, "mist_mat": m_mat}


func build_wooden_bridge_3d(width_m: float = 5.4, depth_m: float = 3.2) -> Node3D:
	var root := Node3D.new()
	var m_kayu := get_mat("kayu")
	var m_cerah := get_mat("kayu_cerah")
	# Tiang pancang menancap ke dasar air sungai agar jembatan jelas melayang di atas arus
	for sz in [-depth_m * 0.42, depth_m * 0.42]:
		for sx in [-width_m * 0.40, 0.0, width_m * 0.40]:
			_add_cyl(root, Vector3(sx, 0.08, sz), 0.11, 0.13, 0.36, m_kayu, 8)
	_add_box(root, Vector3(0.0, 0.18, 0.0), Vector3(width_m, 0.14, depth_m), m_cerah)
	for i in range(-4, 5):
		_add_box(root, Vector3(float(i) * (width_m / 9.2), 0.27, 0.0), Vector3(0.44, 0.06, depth_m * 0.96), m_kayu)
	for sz in [-depth_m * 0.46, depth_m * 0.46]:
		_add_box(root, Vector3(0.0, 0.74, sz), Vector3(width_m, 0.10, 0.12), m_kayu)
		for sx in [-width_m * 0.46, 0.0, width_m * 0.46]:
			_add_cyl(root, Vector3(sx, 0.48, sz), 0.08, 0.09, 0.88, m_kayu, 8)
	return root


func build_penjaga_rimbun_3d() -> Dictionary:
	## Penjaga Rimbun (Raksasa Akar Teluh) — GLB Blender ber-rig penuh 5 klip NLA (Diam, Jalan, Ancang, Ayun, Tumbang)!
	var root := Node3D.new()
	var vis := Node3D.new()
	root.add_child(vis)
	var anim: AnimationPlayer = null
	var anim_map: Dictionary = {}
	var packed := load("res://assets/stage2_3d/musuh/penjaga_rimbun_p1.glb") as PackedScene
	if packed != null:
		var inst := packed.instantiate() as Node3D
		inst.scale = Vector3(1.06, 1.06, 1.06)
		vis.add_child(inst)
		apply_s2_character_materials(inst)
		anim = _find_anim_player_recursive(inst)
		if anim != null:
			for aname in anim.get_animation_list():
				var ares := anim.get_animation(aname)
				var low := String(aname).to_lower()
				if ares != null:
					ares.loop_mode = Animation.LOOP_NONE if (low.contains("tumbang") or low.contains("ayun")) else Animation.LOOP_LINEAR
				for k in ["diam", "jalan", "ancang", "ayun", "tumbang"]:
					if low.contains(k):
						anim_map[k] = aname
			if anim_map.has("diam"):
				anim.play(anim_map["diam"])
	else:
		_add_cyl(vis, Vector3(0.0, 1.1, 0.0), 0.56, 0.40, 2.0, get_mat("kayu"), 12)

	var shadow_disc := make_contact_shadow(0.92)
	root.add_child(shadow_disc)

	var alert_ring := make_ground_ring(1.92, Color(1.0, 0.32, 0.20, 0.88))
	alert_ring.visible = false
	root.add_child(alert_ring)

	var lbl := Label3D.new()
	lbl.visible = false
	root.add_child(lbl)

	return {
		"root": root,
		"body": vis,
		"anim": anim,
		"anim_map": anim_map,
		"cur_anim": "diam",
		"prev_state": 0,
		"alert_ring": alert_ring,
		"shadow_disc": shadow_disc,
		"mats": collect_node_materials(vis),
		"label": lbl,
	}


func build_murid_teluh_3d() -> Dictionary:
	## Murid Teluh Awal (Cantrik Girah) — GLB Blender ber-rig penuh 5 klip NLA (Diam, Jalan, Rapal, Lontar, Tumbang)!
	var root := Node3D.new()
	var vis := Node3D.new()
	root.add_child(vis)
	var anim: AnimationPlayer = null
	var anim_map: Dictionary = {}
	var packed := load("res://assets/stage2_3d/musuh/murid_teluh_p1.glb") as PackedScene
	if packed != null:
		var inst := packed.instantiate() as Node3D
		inst.scale = Vector3(1.04, 1.04, 1.04)
		vis.add_child(inst)
		apply_s2_character_materials(inst)
		anim = _find_anim_player_recursive(inst)
		if anim != null:
			for aname in anim.get_animation_list():
				var ares := anim.get_animation(aname)
				var low := String(aname).to_lower()
				if ares != null:
					ares.loop_mode = Animation.LOOP_NONE if (low.contains("tumbang") or low.contains("lontar")) else Animation.LOOP_LINEAR
				for k in ["diam", "jalan", "rapal", "lontar", "tumbang"]:
					if low.contains(k):
						anim_map[k] = aname
			if anim_map.has("diam"):
				anim.play(anim_map["diam"])
	else:
		_add_cyl(vis, Vector3(0.0, 0.8, 0.0), 0.26, 0.36, 1.6, get_mat("bahula_kain"), 12)

	var shadow_disc := make_contact_shadow(0.52)
	root.add_child(shadow_disc)

	var alert_ring := make_ground_ring(0.98, Color(0.84, 0.38, 1.0, 0.84))
	alert_ring.visible = false
	root.add_child(alert_ring)

	# Bola rapal menyala di ujung tongkat saat Murid Teluh ancang-ancang (st_i == 1)!
	var cast_orb := Node3D.new()
	cast_orb.name = "CastOrb3D"
	cast_orb.position = Vector3(0.0, 1.36, 0.82)
	cast_orb.visible = false
	var c_core := MeshInstance3D.new()
	var ccm := SphereMesh.new()
	ccm.radius = 0.16; ccm.height = 0.32
	c_core.mesh = ccm
	c_core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var cc_mat := StandardMaterial3D.new()
	cc_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cc_mat.albedo_color = Color("#FFE8FF")
	c_core.material_override = cc_mat
	cast_orb.add_child(c_core)
	var c_halo := MeshInstance3D.new()
	var chm := SphereMesh.new()
	chm.radius = 0.30; chm.height = 0.60
	c_halo.mesh = chm
	c_halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ch_mat := StandardMaterial3D.new()
	ch_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ch_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ch_mat.albedo_color = Color(0.92, 0.28, 1.0, 0.56)
	c_halo.material_override = ch_mat
	cast_orb.add_child(c_halo)
	root.add_child(cast_orb)

	var lbl := Label3D.new()
	lbl.visible = false
	root.add_child(lbl)

	return {
		"root": root,
		"body": vis,
		"anim": anim,
		"anim_map": anim_map,
		"cur_anim": "diam",
		"prev_state": 0,
		"cast_burst_timer": 0.0,
		"alert_ring": alert_ring,
		"cast_orb": cast_orb,
		"shadow_disc": shadow_disc,
		"mats": collect_node_materials(vis),
		"label": lbl,
	}


func build_teluh_projectile_3d() -> Node3D:
	# Proyektil Kabut Teluh 3D berkontras tinggi: inti putih-magenta + aura + cincin rune berputar + ekor komet + bayangan lantai!
	var root := Node3D.new()
	root.name = "ProyektilTeluh3D"

	var core := MeshInstance3D.new()
	var cm := SphereMesh.new()
	cm.radius = 0.20; cm.height = 0.40
	core.mesh = cm
	core.position = Vector3(0.0, 0.92, 0.0)
	core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var core_mat := StandardMaterial3D.new()
	core_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	core_mat.albedo_color = Color("#FFF0FF")
	core.material_override = core_mat
	root.add_child(core)

	var aura := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.36; sm.height = 0.72
	aura.mesh = sm
	aura.position = Vector3(0.0, 0.92, 0.0)
	aura.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var amat := StandardMaterial3D.new()
	amat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	amat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	amat.albedo_color = Color(0.88, 0.22, 1.0, 0.56)
	aura.material_override = amat
	root.add_child(aura)

	var ring := MeshInstance3D.new()
	ring.name = "RingMesh"
	var rm := TorusMesh.new()
	rm.inner_radius = 0.32; rm.outer_radius = 0.42; rm.rings = 18; rm.ring_segments = 6
	ring.mesh = rm
	ring.position = Vector3(0.0, 0.92, 0.0)
	ring.rotation = Vector3(0.45, 0.0, 0.35)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rmat := StandardMaterial3D.new()
	rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rmat.albedo_color = Color(1.0, 0.62, 1.0, 0.88)
	ring.material_override = rmat
	root.add_child(ring)

	# Ekor komet kabut ungu meruncing ke belakang (-Z, sejajar arah terbang +Z!)
	var tail := MeshInstance3D.new()
	var tm := CylinderMesh.new()
	tm.top_radius = 0.24; tm.bottom_radius = 0.03; tm.height = 1.35; tm.radial_segments = 8
	tail.mesh = tm
	tail.rotation.x = PI * 0.5
	tail.position = Vector3(0.0, 0.92, -0.72)
	tail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var tmat := StandardMaterial3D.new()
	tmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	tmat.albedo_color = Color(0.76, 0.18, 0.96, 0.50)
	tail.material_override = tmat
	root.add_child(tail)

	# Lingkaran penanda lantai agar posisi tabrakan proyektil terbaca 100% akurat dari kamera 38°!
	var gr := make_ground_ring(0.46, Color(0.96, 0.42, 1.0, 0.72))
	root.add_child(gr)
	return root
