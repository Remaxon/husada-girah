extends Stage03ToonBuilder3D
class_name Stage04ToonBuilder3D

## Pembangun aset & material 3D khusus Stage 4 ("Dalam Gua Altar Kuil Dewi Durga & Boss Calon Arang" — Tahap 2 Lock-In GLB).
## Memuat 6 model Blender 5.3 GLB baru khusus Stage 4:
##   1. `calon_arang_p1.glb` (10 tulang, 4 klip NLA: Melayang, Rapal, Retak, Kalah + Kitab Lipyakara)
##   2. `mpu_bharada_p1.glb` (9 tulang, 2 klip NLA: Diam, Restu)
##   3. `bayangan_kabut_p1.glb` (7 tulang, 4 klip NLA: Diam, Kejar, Serang, Tumbang)
##   4. `arca_dewi_durga_relung.glb` (Relung Candi Singasari + Arca Dewi Durga 4-Lengan + PrabhamandalaMesh)
##   5. `pilar_segel_durga.glb` (Monolit Pilar Segel Kuil Durga berumpak oktagonal + IntiSegelMesh + SerpihRuneGroup)
##   6. `herbal_wijaya_kusuma.glb` (Herbal ke-40 Bunga Wijaya Kusuma mekar purnama)

const PALETTE_S4 := {
	# Calon Arang V2 (Final Boss)
	"M_CA_Jubah": ["#851A42", "#3E0A20", 0.22, false, 0.017],
	"M_CA_JubahGelap": ["#320A1F", "#16030E", 0.24, false, 0.016],
	"M_CA_Selendang": ["#C42E66", "#641234", 0.18, false, 0.013],
	"M_CA_Emas": ["#F5CB5C", "#A87B22", 0.18, false, 0.010],
	"M_CA_Kulit": ["#E2CBBF", "#A0857A", 0.18, false, 0.012],
	"M_CA_Rambut": ["#1F0E1B", "#0D040B", 0.24, false, 0.015],
	"M_CA_Cakar": ["#4D122C", "#240614", 0.22, false, 0.011],
	"M_CA_Mata": ["#FF3854", "#B81228", 0.10, true, 0.0],
	"M_CA_Aura": ["#E672FF", "#9E32D6", 0.10, true, 0.0],
	"M_CA_Prabha": ["#D65BFF", "#8E2AC8", 0.10, true, 0.0],
	"M_CA_Kitab": ["#FFE88A", "#C99F30", 0.12, true, 0.008],
	"M_CA_KitabSampul": ["#5E1032", "#2C0618", 0.20, false, 0.010],
	# Mpu Bharada
	"M_Bh_Jubah": ["#F2EBDA", "#B6AA92", 0.18, false, 0.014],
	"M_Bh_JubahLipat": ["#DBD0BA", "#9E927B", 0.20, false, 0.012],
	"M_Bh_Selendang": ["#EAB344", "#9E6E1A", 0.18, false, 0.011],
	"M_Bh_Emas": ["#F7D76E", "#AD8224", 0.18, false, 0.009],
	"M_Bh_Kulit": ["#D69B6A", "#9E6A43", 0.16, false, 0.012],
	"M_Bh_Rambut": ["#ECE8DF", "#B4AEA2", 0.20, false, 0.011],
	"M_Bh_Kayu": ["#6E482A", "#3F2613", 0.22, false, 0.012],
	"M_Bh_Kristal": ["#FFF38E", "#D9A626", 0.10, true, 0.0],
	"M_Mata_Putih": ["#F6F1E8", "#D9D0C2", 0.10, true, 0.0],
	"M_Mata_Iris": ["#231815", "#1A110E", 0.10, true, 0.0],
	# Bayangan Kabut (Minion Fase 1)
	"M_BK_Jubah": ["#5F268A", "#270E40", 0.22, false, 0.016],
	"M_BK_JubahGelap": ["#2B1046", "#130522", 0.24, false, 0.015],
	"M_BK_Kabut": ["#9A49D6", "#551E82", 0.18, false, 0.013],
	"M_BK_Cakar": ["#421866", "#1D0930", 0.22, false, 0.014],
	"M_BK_Mata": ["#FF7DF6", "#B82AC0", 0.10, true, 0.0],
	"M_BK_Inti": ["#E574FF", "#9C2ED4", 0.10, true, 0.0],
	# Wijaya Kusuma (Herbal ke-40)
	"M_WK_Daun": ["#2F7C52", "#17482E", 0.20, false, 0.013],
	"M_WK_DaunGelap": ["#1D5238", "#0E2D1E", 0.22, false, 0.012],
	"M_WK_KelopakLuar": ["#F6E8B8", "#C8B37C", 0.14, true, 0.008],
	"M_WK_KelopakDalam": ["#FFFDF2", "#DFD4B4", 0.12, true, 0.006],
	"M_WK_BenangSari": ["#FFEA68", "#D69E24", 0.10, true, 0.0],
	# Ornamen Altar & Pilar Durga
	"M_Durga_Emas": ["#F5CE64", "#AB8022", 0.18, false, 0.010],
	"M_Durga_Halo": ["#D4C0FF", "#8872C6", 0.10, true, 0.0],
	"M_PilD_Emas": ["#F4CC5E", "#A67C22", 0.18, false, 0.010],
	"M_KalaMata": ["#FFC84A", "#D9821A", 0.10, true, 0.0],
	"M_Segel_Inti": ["#E282FF", "#9634D4", 0.10, true, 0.0],
}

var _s4_mat_cache: Dictionary = {}


func _find_anim_player_s4(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for c in node.get_children():
		var f := _find_anim_player_s4(c)
		if f != null:
			return f
	return null


func apply_s4_character_materials(node: Node, collect_mats: Array[ShaderMaterial] = []) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for s_idx in range(mi.mesh.get_surface_count()):
				var orig := mi.get_active_material(s_idx)
				var mname := orig.resource_name if orig != null else ""
				var cfg: Variant = null
				for k in PALETTE_S4.keys():
					if mname.begins_with(k):
						cfg = PALETTE_S4[k]
						break
				var sm: ShaderMaterial
				if cfg != null:
					sm = _make_toon_mat(Color(cfg[0]), Color(cfg[1]), float(cfg[2]), bool(cfg[3]), float(cfg[4]), true)
				elif orig is StandardMaterial3D:
					var c := (orig as StandardMaterial3D).albedo_color
					sm = make_custom_toon_mat(c, 0.34, 0.014, false, true)
				else:
					sm = get_s4_mat("basalt_gua")
				mi.set_surface_override_material(s_idx, sm)
				collect_mats.append(sm)
	for child in node.get_children():
		apply_s4_character_materials(child, collect_mats)


func apply_s4_env_materials(node: Node, unique_fx_mats: Array[ShaderMaterial] = []) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for s_idx in range(mi.mesh.get_surface_count()):
				var orig := mi.get_active_material(s_idx)
				var mname := orig.resource_name if orig != null else ""
				if mname.begins_with("M_Segel_Inti") or mname.begins_with("M_Durga_Halo"):
					var cfg_fx: Array = PALETTE_S4["M_Durga_Halo" if mname.begins_with("M_Durga_Halo") else "M_Segel_Inti"]
					var sm_fx := _make_toon_mat(Color(cfg_fx[0]), Color(cfg_fx[1]), float(cfg_fx[2]), true, 0.0, false)
					mi.set_surface_override_material(s_idx, sm_fx)
					mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					unique_fx_mats.append(sm_fx)
				elif mname.begins_with("M_Durga_Batu") or mname.begins_with("M_Durga_Padma"):
					mi.set_surface_override_material(s_idx, get_s3_mat("kala_batu_tex"))
				elif mname.begins_with("M_Durga_Kala") or mname.begins_with("M_PilD_BatuMerah"):
					mi.set_surface_override_material(s_idx, get_s4_mat("altar_merah_batu"))
				elif mname.begins_with("M_Durga_Arca"):
					mi.set_surface_override_material(s_idx, get_s4_mat("durga_arca"))
				elif mname.begins_with("M_PilD_Batu") or mname.begins_with("M_WK_Batu"):
					mi.set_surface_override_material(s_idx, get_s4_mat("basalt_gua"))
				else:
					var matched := false
					for k in PALETTE_S4.keys():
						if mname.begins_with(k):
							var cfg: Array = PALETTE_S4[k]
							var sm := _make_toon_mat(Color(cfg[0]), Color(cfg[1]), float(cfg[2]), bool(cfg[3]), float(cfg[4]), true)
							mi.set_surface_override_material(s_idx, sm)
							if bool(cfg[3]):
								mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
							matched = true
							break
					if not matched:
						apply_s3_env_materials(mi)
	for child in node.get_children():
		apply_s4_env_materials(child, unique_fx_mats)


func get_s4_mat(key: String) -> ShaderMaterial:
	if _s4_mat_cache.has(key):
		return _s4_mat_cache[key]
	var sm: ShaderMaterial
	match key:
		"basalt_gua":
			sm = _make_textured_toon_mat(_load_env_tex("tex_batu_candi.png"), false, Vector2.ONE, Vector2.ZERO, Color("#564A6A"), Color("#292138"), 0.22, false, 0.018, true)
			sm.set_shader_parameter("rim_strength", 0.22)
		"basalt_gelap":
			sm = _make_toon_mat(Color("#39314A"), Color("#1C1629"), 0.24, false, 0.016, true)
		"altar_merah_batu":
			sm = _make_textured_toon_mat(_load_env_tex("tex_batu_candi.png"), false, Vector2.ONE, Vector2.ZERO, Color("#6A4B74"), Color("#362040"), 0.20, false, 0.016, true)
		"bara_merah":
			sm = _make_toon_mat(Color("#F05B42"), Color("#9E2528"), 0.10, true, 0.0, false)
		"emas_mantra":
			sm = _make_toon_mat(Color("#F6D66E"), Color("#B08424"), 0.18, false, 0.010, true)
		"emas_nyala":
			sm = _make_toon_mat(Color("#FFF08A"), Color("#D99E26"), 0.10, true, 0.0, false)
		"ungu_nyala":
			sm = _make_toon_mat(Color("#D67BFF"), Color("#7E2BC2"), 0.10, true, 0.0, false)
		"jubah_calon_arang":
			sm = _make_toon_mat(Color("#7C1B3C"), Color("#3D0A1F"), 0.22, false, 0.015, true)
		"jubah_bharada":
			sm = _make_toon_mat(Color("#EFE8D4"), Color("#B5AA92"), 0.18, false, 0.013, true)
		"selendang_bharada":
			sm = _make_toon_mat(Color("#E3AE44"), Color("#9B6C18"), 0.18, false, 0.011, true)
		"wijaya_kelopak":
			sm = _make_toon_mat(Color("#FFF9DE"), Color("#E6C973"), 0.12, true, 0.008, true)
		"bayangan_jubah":
			sm = _make_toon_mat(Color("#4B2066"), Color("#1D0B2E"), 0.24, false, 0.016, true)
		"durga_arca":
			sm = _make_textured_toon_mat(_load_env_tex("tex_batu_candi.png"), false, Vector2.ONE, Vector2.ZERO, Color("#8D809E"), Color("#433857"), 0.18, false, 0.017, true)
			sm.set_shader_parameter("rim_strength", 0.28)
		_:
			sm = get_s3_mat(key)
	_s4_mat_cache[key] = sm
	return sm


func make_unshaded_alpha_mat(col: Color, double_sided: bool = true) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED if double_sided else BaseMaterial3D.CULL_BACK
	m.albedo_color = col
	return m


var _tebing_gua_packed: PackedScene = null


func build_cave_cliff_wall_3d(pos: Vector3, yaw: float, sc: Vector3, with_ember: bool = false) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	if _tebing_gua_packed == null:
		_tebing_gua_packed = load("res://assets/stage3_3d/lingkungan/tebing_gua_vulkanik.glb") as PackedScene
	if _tebing_gua_packed != null:
		var cliff := _tebing_gua_packed.instantiate() as Node3D
		cliff.scale = sc
		root.add_child(cliff)
		apply_s3_env_materials(cliff)
	else:
		var fallback := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(3.6 * sc.x, 4.2 * sc.y, 2.2 * sc.z)
		fallback.mesh = bm
		fallback.position = Vector3(0.0, 2.1 * sc.y, 0.0)
		fallback.material_override = get_s4_mat("basalt_gua")
		root.add_child(fallback)
	if with_ember:
		var fissure := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(1.15 * sc.x, 0.22, 0.36 * sc.z)
		fissure.mesh = bm
		fissure.position = Vector3(0.0, 0.14, 0.95 * sc.z)
		fissure.material_override = get_s4_mat("bara_merah")
		fissure.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(fissure)
	return root


func build_cave_ring_cliffs_3d(cliff_polylines: Array) -> Node3D:
	# Dinding Tebing Basalt Gua Kawah melingkar 360° (Opsi A — Oculus Purnama):
	# - Utara/Barat: menjulang megah & dramatis (scale.y = 1.28..1.72) membentuk kubah gua vulkanik!
	# - Selatan/Tenggara (arah kamera +40°): cutaway rendah (scale.y = 0.36..0.52) agar kamera 100% lega!
	var root := Node3D.new()
	root.name = "DindingGuaBasalt3D"
	var center_2d := Vector2(1100.0, 825.0)
	for p_idx in range(cliff_polylines.size()):
		var pts: PackedVector2Array = cliff_polylines[p_idx]
		for i in range(pts.size() - 1):
			var p_a: Vector2 = pts[i]
			var p_b: Vector2 = pts[i + 1]
			var mid_2d := (p_a + p_b) * 0.5
			var a3 := Stage01ToonBuilder3D.map_to_3d(p_a, 0.0)
			var b3 := Stage01ToonBuilder3D.map_to_3d(p_b, 0.0)
			var diff := b3 - a3
			var dist := diff.length()
			if dist < 0.5:
				continue
			var mid3 := (a3 + b3) * 0.5
			var to_center := (Stage01ToonBuilder3D.map_to_3d(center_2d, 0.0) - mid3)
			to_center.y = 0.0
			var inward := to_center.normalized() if to_center.length_squared() > 0.01 else Vector3.BACK
			var outward := -inward
			var yaw := atan2(inward.x, inward.z)

			# Hitung profil cutaway: sisi SE (x > 1200 & y > 900) dan sisi Selatan (y > 1260) selalu rendah!
			var is_south_cutaway := (mid_2d.y > 1240.0) or (mid_2d.x > 1320.0 and mid_2d.y > 820.0)
			var is_north_wall := (mid_2d.y < 520.0)
			var sc_w := clampf(dist / 4.2, 1.05, 1.85)
			var sc_h: float
			if is_south_cutaway:
				sc_h = 0.36 + 0.08 * sin(float(i + p_idx) * 1.4)
			elif is_north_wall:
				sc_h = 1.42 + 0.24 * absf(sin(float(i + 1) * 1.1))
			else:
				sc_h = 0.92 + 0.18 * sin(float(i) * 1.3) if p_idx == 0 else 0.56 + 0.10 * sin(float(i) * 1.3)

			var front_pos := mid3 + outward * 1.75
			var with_ember := is_north_wall and (i % 2 == 0)
			root.add_child(build_cave_cliff_wall_3d(front_pos, yaw, Vector3(sc_w, sc_h, 1.15), with_ember))

			# Lapisan tebing belakang tinggi di sisi Utara & Barat agar horizon luar gua tertutup rapat!
			if not is_south_cutaway:
				var back_pos := mid3 + outward * 4.85
				root.add_child(build_cave_cliff_wall_3d(back_pos, yaw + 0.16, Vector3(sc_w * 1.28, sc_h * 1.34, 1.30), false))
	return root


func build_cave_arch_rib_3d(pos: Vector3, yaw: float, span: float, height: float) -> Node3D:
	# Lengkung tulang batu gua di bingkai utara/barat agar siluet gua megah tanpa menutupi kamera SE!
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	var m_stone := get_s4_mat("basalt_gua")
	for side_s: float in [-1.0, 1.0]:
		var pillar := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.62
		cm.bottom_radius = 1.05
		cm.height = height
		cm.radial_segments = 8
		pillar.mesh = cm
		pillar.position = Vector3(side_s * span * 0.5, height * 0.45, 0.0)
		pillar.rotation.z = side_s * 0.22
		pillar.material_override = m_stone
		root.add_child(pillar)
	var lintel := MeshInstance3D.new()
	var lm := BoxMesh.new()
	lm.size = Vector3(span * 0.92, 0.95, 1.45)
	lintel.mesh = lm
	lintel.position = Vector3(0.0, height * 0.90, 0.0)
	lintel.material_override = get_s4_mat("basalt_gelap")
	root.add_child(lintel)
	return root


func build_southern_cave_entrance_3d(pos: Vector3) -> Node3D:
	# Sisi dalam Mulut Gua Kala Gandamayu (Selatan -> terhubung langsung ke ujung utara Stage 3!)
	var root := Node3D.new()
	root.name = "LorongMasukGua3D"
	root.position = pos
	var m_stone := get_s4_mat("basalt_gua")
	for sx: float in [-2.6, 2.6]:
		var pil := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.55
		cm.bottom_radius = 0.85
		cm.height = 2.6
		cm.radial_segments = 8
		pil.mesh = cm
		pil.position = Vector3(sx, 1.3, 0.0)
		pil.material_override = m_stone
		root.add_child(pil)

		var cap := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(1.45, 0.42, 1.45)
		cap.mesh = bm
		cap.position = Vector3(sx, 2.62, 0.0)
		cap.material_override = get_s3_mat("kala_batu_tex")
		root.add_child(cap)

	var threshold := MeshInstance3D.new()
	var tm := BoxMesh.new()
	tm.size = Vector3(5.6, 0.14, 1.4)
	threshold.mesh = tm
	threshold.position = Vector3(0.0, 0.04, 0.0)
	threshold.material_override = get_s3_mat("kala_batu_tex")
	root.add_child(threshold)

	var mist := MeshInstance3D.new()
	var mm := PlaneMesh.new()
	mm.size = Vector2(4.6, 2.3)
	mist.mesh = mm
	mist.rotation.x = PI * 0.5
	mist.position = Vector3(0.0, 1.2, 0.35)
	mist.material_override = make_unshaded_alpha_mat(Color(0.42, 0.34, 0.58, 0.34))
	mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mist)
	return root


func build_altar_durga_niche_3d(pos: Vector3) -> Dictionary:
	# Relung Candi Singasari & Arca Dewi Durga Mahisasuramardini 4-Lengan (GLB Blender 5.3 penuh!)
	var root := Node3D.new()
	root.name = "RelungArcaDurga3D"
	root.position = pos
	var halo_mats: Array[ShaderMaterial] = []
	var packed := load("res://assets/stage4_3d/lingkungan/arca_dewi_durga_relung.glb") as PackedScene
	var loaded_glb := false
	if packed != null:
		var inst := packed.instantiate() as Node3D
		root.add_child(inst)
		apply_s4_env_materials(inst, halo_mats)
		loaded_glb = true
	else:
		var fallback := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(3.6, 4.8, 1.4)
		fallback.mesh = bm
		fallback.position = Vector3(0.0, 2.4, 0.0)
		fallback.material_override = get_s3_mat("kala_batu_tex")
		root.add_child(fallback)

	var lgt := OmniLight3D.new()
	lgt.light_color = Color("#C4A8FF")
	lgt.light_energy = 2.15
	lgt.omni_range = 15.0
	lgt.position = Vector3(0.0, 4.4, 2.0)
	root.add_child(lgt)

	return {"root": root, "halo_mats": halo_mats, "light": lgt, "is_glb": loaded_glb}


func build_side_shrine_3d(pos: Vector3) -> Node3D:
	# Relung batu candi Barat & Timur (pas 84x84 px ~= 1.91x1.91 m)
	var root := Node3D.new()
	root.position = pos
	var base := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.85, 0.95, 1.85)
	base.mesh = bm
	base.position = Vector3(0.0, 0.48, 0.0)
	base.material_override = get_s3_mat("kala_batu_tex")
	root.add_child(base)

	var tower := MeshInstance3D.new()
	var tm := CylinderMesh.new()
	tm.top_radius = 0.26
	tm.bottom_radius = 0.72
	tm.height = 1.95
	tm.radial_segments = 4
	tower.mesh = tm
	tower.rotation.y = PI * 0.25
	tower.position = Vector3(0.0, 1.92, 0.0)
	tower.material_override = get_s4_mat("altar_merah_batu")
	root.add_child(tower)

	var orb := MeshInstance3D.new()
	var om := SphereMesh.new()
	om.radius = 0.24
	om.height = 0.48
	orb.mesh = om
	orb.position = Vector3(0.0, 3.05, 0.0)
	orb.material_override = get_s4_mat("ungu_nyala")
	orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(orb)
	return root


func build_calon_arang_boss_3d() -> Dictionary:
	# Final Boss Calon Arang V2 — GLB Blender 5.3 ber-rig (11 tulang, 4 klip NLA: Melayang, Rapal, Retak, Kalah!)
	# Tanpa kubah bola buram yang menutupi wajah: menggunakan Prabhamandala lidah api di belakang + cincin rune bawah!
	var root := Node3D.new()
	root.name = "CalonArangBoss3D"

	var body := Node3D.new()
	root.add_child(body)

	var anim_p: AnimationPlayer = null
	var anim_map: Dictionary = {}
	var prabha_mats: Array[ShaderMaterial] = []
	var kitab_nodes: Array[Node3D] = []
	var prabha_node: Node3D = null
	var loaded_glb := false
	var packed := load("res://assets/stage4_3d/boss/calon_arang_p1.glb") as PackedScene
	if packed != null:
		var inst := packed.instantiate() as Node3D
		inst.scale = Vector3(1.12, 1.12, 1.12)
		body.add_child(inst)
		apply_s4_character_materials(inst)
		prabha_node = find_node_recursive(inst, "CA_PrabhamandalaApi")
		if prabha_node is MeshInstance3D:
			var pmi := prabha_node as MeshInstance3D
			pmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var pm_uniq := _make_toon_mat(Color("#D65BFF"), Color("#8E2AC8"), 0.10, true, 0.0, false)
			pmi.set_surface_override_material(0, pm_uniq)
			prabha_mats.append(pm_uniq)
		for aura_n in ["CA_BolaAura_L", "CA_BolaAura_R"]:
			var an := find_node_recursive(inst, aura_n)
			if an is MeshInstance3D:
				var ami := an as MeshInstance3D
				ami.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				var am_uniq := _make_toon_mat(Color("#E672FF"), Color("#9E32D6"), 0.10, true, 0.0, false)
				ami.set_surface_override_material(0, am_uniq)
				prabha_mats.append(am_uniq)
		for kn in ["CA_KitabLipyakara", "CA_KitabSampul"]:
			var kobj := find_node_recursive(inst, kn)
			if kobj != null:
				kitab_nodes.append(kobj)
		anim_p = _find_anim_player_s4(inst)
		if anim_p != null:
			for aname in anim_p.get_animation_list():
				var ares := anim_p.get_animation(aname)
				var low := String(aname).to_lower()
				if ares != null:
					ares.loop_mode = Animation.LOOP_NONE if (low.contains("rapal") or low.contains("kalah")) else Animation.LOOP_LINEAR
				for k in ["melayang", "rapal", "retak", "kalah"]:
					if low.contains(k):
						anim_map[k] = aname
			if anim_map.has("melayang"):
				anim_p.play(anim_map["melayang"])
		loaded_glb = true

	# Kubah bola buram dinonaktifkan (hanya dipakai sejenak saat kilat hit/stagger tipis di bawah!)
	var shield_dome := MeshInstance3D.new()
	var sdm := CylinderMesh.new()
	sdm.top_radius = 1.68
	sdm.bottom_radius = 1.24
	sdm.height = 0.55
	sdm.radial_segments = 24
	shield_dome.mesh = sdm
	shield_dome.position = Vector3(0.0, 0.34, 0.0)
	shield_dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var shield_mat := make_unshaded_alpha_mat(Color(0.68, 0.22, 0.96, 0.14))
	shield_dome.material_override = shield_mat
	root.add_child(shield_dome)

	# Cincin Rune Miring Bawah (membingkai siluet kaki/rok tanpa pernah menutup wajah & mahkota!)
	var shield_ring := MeshInstance3D.new()
	var srm := TorusMesh.new()
	srm.inner_radius = 1.56
	srm.outer_radius = 1.72
	srm.rings = 30
	srm.ring_segments = 6
	shield_ring.mesh = srm
	shield_ring.position = Vector3(0.0, 0.42, 0.0)
	shield_ring.rotation.x = deg_to_rad(10.0)
	shield_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ring_mat := make_unshaded_alpha_mat(Color(0.86, 0.42, 1.0, 0.85))
	shield_ring.material_override = ring_mat
	root.add_child(shield_ring)

	var ground_ring := make_ground_ring(2.05, Color(0.82, 0.28, 0.96, 0.72))
	root.add_child(ground_ring)
	root.add_child(make_contact_shadow(1.24))

	# Telegrap Gelombang Tolak Kabut (Abyssal Pulse — radius 205 px ~= 4.66 m)
	var pulse_ring := make_ground_ring(4.66, Color(1.0, 0.36, 0.88, 0.88))
	pulse_ring.position.y = 0.06
	pulse_ring.visible = false
	root.add_child(pulse_ring)

	var pulse_fill := MeshInstance3D.new()
	var pfm := CylinderMesh.new()
	pfm.top_radius = 4.56
	pfm.bottom_radius = 4.56
	pfm.height = 0.05
	pfm.radial_segments = 28
	pulse_fill.mesh = pfm
	pulse_fill.position = Vector3(0.0, 0.03, 0.0)
	pulse_fill.scale = Vector3(0.15, 1.0, 0.15)
	pulse_fill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pulse_fill_mat := make_unshaded_alpha_mat(Color(0.86, 0.18, 0.72, 0.36))
	pulse_fill.material_override = pulse_fill_mat
	pulse_fill.visible = false
	root.add_child(pulse_fill)

	# Cincin jarak lempar Penawar Suci Tabib Wira (radius 340 px ~= 7.72 m — hanya menyala saat Stagger!)
	var throw_zone_ring := make_ground_ring(7.65, Color(0.56, 1.0, 0.56, 0.65))
	throw_zone_ring.position.y = 0.05
	throw_zone_ring.visible = false
	root.add_child(throw_zone_ring)

	# Efek kilau asap ungu saat Shadow Blink
	var blink_burst := MeshInstance3D.new()
	var bbm := TorusMesh.new()
	bbm.inner_radius = 0.95
	bbm.outer_radius = 1.65
	bbm.rings = 24
	bbm.ring_segments = 6
	blink_burst.mesh = bbm
	blink_burst.position = Vector3(0.0, 1.10, 0.0)
	blink_burst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var blink_mat := make_unshaded_alpha_mat(Color(0.82, 0.38, 1.0, 0.76))
	blink_burst.material_override = blink_mat
	blink_burst.visible = false
	root.add_child(blink_burst)

	var boss_light := OmniLight3D.new()
	boss_light.light_color = Color("#C25BFF")
	boss_light.light_energy = 2.4
	boss_light.omni_range = 12.0
	boss_light.position = Vector3(0.0, 2.2, 0.4)
	root.add_child(boss_light)

	return {
		"root": root,
		"body": body,
		"anim": anim_p,
		"anim_map": anim_map,
		"cur_anim": "melayang",
		"is_glb": loaded_glb,
		"prabha_node": prabha_node,
		"prabha_mats": prabha_mats,
		"kitab_nodes": kitab_nodes,
		"shield_dome": shield_dome,
		"shield_mat": shield_mat,
		"shield_ring": shield_ring,
		"ring_mat": ring_mat,
		"ground_ring": ground_ring,
		"pulse_ring": pulse_ring,
		"pulse_fill": pulse_fill,
		"pulse_fill_mat": pulse_fill_mat,
		"throw_zone_ring": throw_zone_ring,
		"blink_burst": blink_burst,
		"blink_mat": blink_mat,
		"light": boss_light,
	}


func build_pilar_segel_durga_3d(pillar_id: int) -> Dictionary:
	# Pilar Segel Kuil Dewi Durga (GLB khusus Stage 4: pilar_segel_durga.glb!)
	var packed := load("res://assets/stage4_3d/lingkungan/pilar_segel_durga.glb") as PackedScene
	if packed == null:
		var sd_fb := build_batu_segel_3d(pillar_id, true)
		(sd_fb["root"] as Node3D).scale = Vector3(1.18, 1.24, 1.18)
		return sd_fb

	var root := Node3D.new()
	root.name = "PilarSegelDurga_%d" % pillar_id
	var core_mats: Array[ShaderMaterial] = []
	var inst := packed.instantiate() as Node3D
	inst.scale = Vector3(1.14, 1.16, 1.14)
	root.add_child(inst)
	apply_s4_env_materials(inst, core_mats)

	var core_node := find_node_recursive(inst, "IntiSegelMesh")
	var shards_node := find_node_recursive(inst, "SerpihRuneGroup")
	var core_base_y: float = core_node.position.y if core_node != null else 0.0

	var ring := make_ground_ring(1.62, Color(0.84, 0.34, 1.0, 0.72))
	var ring_mat := ring.material_override as StandardMaterial3D
	root.add_child(ring)

	var lgt := OmniLight3D.new()
	lgt.light_color = Color(0.84, 0.42, 1.0)
	lgt.light_energy = 1.35
	lgt.omni_range = 10.5
	lgt.position = Vector3(0.0, 2.25, 0.0)
	root.add_child(lgt)

	return {
		"root": root,
		"core": core_node,
		"core_base_y": core_base_y,
		"core_mats": core_mats,
		"shards": shards_node,
		"ring": ring,
		"ring_mat": ring_mat,
		"light": lgt,
		"is_glb": true,
	}


func build_mpu_bharada_3d() -> Dictionary:
	# NPC Mpu Bharada — GLB Blender 5.3 ber-rig (9 tulang, 2 klip NLA: Diam, Restu!)
	var root := Node3D.new()
	root.name = "MpuBharada3D"
	var body := Node3D.new()
	root.add_child(body)

	var anim_p: AnimationPlayer = null
	var anim_map: Dictionary = {}
	var loaded_glb := false
	var packed := load("res://assets/stage4_3d/karakter/mpu_bharada_p1.glb") as PackedScene
	if packed != null:
		var inst := packed.instantiate() as Node3D
		inst.scale = Vector3(1.06, 1.06, 1.06)
		body.add_child(inst)
		apply_s4_character_materials(inst)
		anim_p = _find_anim_player_s4(inst)
		if anim_p != null:
			for aname in anim_p.get_animation_list():
				var ares := anim_p.get_animation(aname)
				if ares != null:
					ares.loop_mode = Animation.LOOP_LINEAR
				var low := String(aname).to_lower()
				for k in ["diam", "restu"]:
					if low.contains(k):
						anim_map[k] = aname
			if anim_map.has("diam"):
				anim_p.play(anim_map["diam"])
		loaded_glb = true

	var ring := make_ground_ring(0.84, Color(0.98, 0.86, 0.36, 0.72))
	root.add_child(ring)
	root.add_child(make_contact_shadow(0.48))

	return {
		"root": root,
		"body": body,
		"anim": anim_p,
		"anim_map": anim_map,
		"cur_anim": "diam",
		"is_glb": loaded_glb,
		"ring": ring,
	}


func build_sacred_sanctuary_3d(pos: Vector3) -> Dictionary:
	# Lingkaran Penyalur Penawar Suci Emas di Posko Selatan (1100, 1215)
	var root := Node3D.new()
	root.name = "LingkaranPenyalur3D"
	root.position = pos

	var dais := MeshInstance3D.new()
	var dm := CylinderMesh.new()
	dm.top_radius = 1.62
	dm.bottom_radius = 1.82
	dm.height = 0.16
	dm.radial_segments = 8
	dais.mesh = dm
	dais.position = Vector3(0.0, 0.06, 0.0)
	dais.material_override = get_s3_mat("kala_batu_tex")
	root.add_child(dais)

	var outer_ring := make_ground_ring(1.68, Color(0.98, 0.86, 0.34, 0.78))
	outer_ring.position.y = 0.17
	root.add_child(outer_ring)

	var inner_ring := make_ground_ring(1.05, Color(1.0, 0.96, 0.62, 0.86))
	inner_ring.position.y = 0.19
	root.add_child(inner_ring)

	# Batu Prasasti Mantra Pelindung Titipan Mpu Bharada di tengah lingkaran serambi!
	var stele_base := MeshInstance3D.new()
	var sbm := BoxMesh.new()
	sbm.size = Vector3(0.76, 0.30, 0.56)
	stele_base.mesh = sbm
	stele_base.position = Vector3(0.0, 0.28, 0.0)
	stele_base.material_override = get_s3_mat("kala_batu_tex")
	root.add_child(stele_base)

	var stele_slab := MeshInstance3D.new()
	var slm := BoxMesh.new()
	slm.size = Vector3(0.56, 1.08, 0.22)
	stele_slab.mesh = slm
	stele_slab.position = Vector3(0.0, 0.96, 0.0)
	stele_slab.material_override = get_s3_mat("kala_batu_tex")
	root.add_child(stele_slab)

	var stele_crest := MeshInstance3D.new()
	var scm := CylinderMesh.new()
	scm.top_radius = 0.22
	scm.bottom_radius = 0.28
	scm.height = 0.22
	scm.radial_segments = 12
	stele_crest.mesh = scm
	stele_crest.rotation.x = PI * 0.5
	stele_crest.position = Vector3(0.0, 1.50, 0.0)
	stele_crest.material_override = get_s3_mat("kala_batu_tex")
	root.add_child(stele_crest)

	var mantra_glyph := MeshInstance3D.new()
	var mgm := BoxMesh.new()
	mgm.size = Vector3(0.32, 0.66, 0.26)
	mantra_glyph.mesh = mgm
	mantra_glyph.position = Vector3(0.0, 0.98, 0.0)
	mantra_glyph.material_override = get_s4_mat("emas_nyala")
	mantra_glyph.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mantra_glyph)

	# Pilar cahaya emas lembut saat Kabut Pemisah Terbuka (Stagger)!
	var beacon := MeshInstance3D.new()
	var bcm := CylinderMesh.new()
	bcm.top_radius = 0.75
	bcm.bottom_radius = 1.15
	bcm.height = 4.2
	bcm.radial_segments = 16
	beacon.mesh = bcm
	beacon.position = Vector3(0.0, 2.2, 0.0)
	var beacon_mat := make_unshaded_alpha_mat(Color(1.0, 0.92, 0.42, 0.0))
	beacon.material_override = beacon_mat
	beacon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(beacon)

	var lgt := OmniLight3D.new()
	lgt.light_color = Color("#FFE37A")
	lgt.light_energy = 1.8
	lgt.omni_range = 13.0
	lgt.position = Vector3(0.0, 2.2, 0.0)
	root.add_child(lgt)

	return {
		"root": root,
		"outer_ring": outer_ring,
		"inner_ring": inner_ring,
		"beacon": beacon,
		"beacon_mat": beacon_mat,
		"light": lgt,
	}


func build_herb_s4_3d(_herb_name: String, _herb_col: Color, is_toxic: bool, herb_id: String) -> Dictionary:
	var is_wijaya: bool = (herb_id == "bunga_wijayakusuma")
	var is_sacred: bool = herb_id in ["daun_bidara", "kayu_cendana", "bunga_kenanga"]
	var root := Node3D.new()
	if is_wijaya:
		root.name = "WijayaKusuma3D"
	var bush := Node3D.new()
	root.add_child(bush)
	var spec: Dictionary = HerbSpecimen3D.build_specimen(herb_id, 4, is_toxic, is_sacred, is_wijaya)
	bush.add_child(spec["specimen_mesh"])
	root.add_child(spec["mound"])

	if is_wijaya:
		var glow := OmniLight3D.new()
		glow.position = Vector3(0.0, 0.85, 0.0)
		glow.light_color = Color(1.0, 0.90, 0.56)
		glow.light_energy = 0.65
		glow.omni_range = 3.2
		glow.shadow_enabled = false
		root.add_child(glow)
		var ring := make_ground_ring(0.76, Color(1.0, 0.92, 0.40, 0.88))
		root.add_child(ring)
		root.add_child(make_contact_shadow(0.48, 0.36))
		return {
			"root": root,
			"bush": bush,
			"ready_ring": ring,
			"herb_id": herb_id,
			"specimen_mesh": spec["specimen_mesh"],
			"specimen_mat": spec["specimen_mat"],
			"mound": spec["mound"],
			"is_glb": true,
			"is_specimen": true,
		}

	root.add_child(make_contact_shadow(0.48, 0.34))
	var ring_col: Color = Color(0.88, 0.28, 0.98, 0.90) if is_toxic else (
		Color(1.0, 0.86, 0.40, 0.80) if is_sacred else Color(0.68, 0.94, 0.52, 0.65)
	)
	var ready_ring := make_ground_ring(0.76 if is_toxic else (0.68 if is_sacred else 0.60), ring_col)
	root.add_child(ready_ring)
	return {
		"root": root,
		"bush": bush,
		"ready_ring": ready_ring,
		"herb_id": herb_id,
		"specimen_mesh": spec["specimen_mesh"],
		"specimen_mat": spec["specimen_mat"],
		"mound": spec["mound"],
		"is_specimen": true,
	}


func build_bayangan_kabut_3d() -> Dictionary:
	# Minion Fase 1: Bayangan Kabut — GLB Blender 5.3 ber-rig (7 tulang, 4 klip NLA: Diam, Kejar, Serang, Tumbang!)
	var root := Node3D.new()
	root.name = "BayanganKabut3D"
	var body := Node3D.new()
	root.add_child(body)

	var mats: Array[ShaderMaterial] = []
	var anim_p: AnimationPlayer = null
	var anim_map: Dictionary = {}
	var loaded_glb := false
	var packed := load("res://assets/stage4_3d/musuh/bayangan_kabut_p1.glb") as PackedScene
	if packed != null:
		var inst := packed.instantiate() as Node3D
		inst.scale = Vector3(1.04, 1.04, 1.04)
		body.add_child(inst)
		apply_s4_character_materials(inst, mats)
		anim_p = _find_anim_player_s4(inst)
		if anim_p != null:
			for aname in anim_p.get_animation_list():
				var ares := anim_p.get_animation(aname)
				var low := String(aname).to_lower()
				if ares != null:
					ares.loop_mode = Animation.LOOP_NONE if (low.contains("serang") or low.contains("tumbang")) else Animation.LOOP_LINEAR
				for k in ["diam", "kejar", "serang", "tumbang"]:
					if low.contains(k):
						anim_map[k] = aname
			if anim_map.has("diam"):
				anim_p.play(anim_map["diam"])
		loaded_glb = true

	var alert_ring := make_ground_ring(0.74, Color(0.86, 0.36, 1.0, 0.72))
	alert_ring.visible = false
	root.add_child(alert_ring)
	var sh := make_contact_shadow(0.46)
	root.add_child(sh)

	return {
		"root": root,
		"body": body,
		"anim": anim_p,
		"anim_map": anim_map,
		"alert_ring": alert_ring,
		"shadow_disc": sh,
		"mats": mats,
		"is_glb": loaded_glb,
	}


func build_hazard_circle_3d() -> Dictionary:
	# Lingkaran bahaya kabut beracun 3D (radius 84 px = 1.91 m) untuk Fase 2 & Fase 3!
	var root := Node3D.new()
	var outer := MeshInstance3D.new()
	var om := TorusMesh.new()
	om.inner_radius = 1.72
	om.outer_radius = 1.94
	om.rings = 28
	om.ring_segments = 6
	outer.mesh = om
	outer.position = Vector3(0.0, 0.08, 0.0)
	outer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var outer_mat := make_unshaded_alpha_mat(Color(1.0, 0.34, 0.92, 0.88))
	outer.material_override = outer_mat
	root.add_child(outer)

	var fill := MeshInstance3D.new()
	var fm := CylinderMesh.new()
	fm.top_radius = 1.82
	fm.bottom_radius = 1.82
	fm.height = 0.06
	fm.radial_segments = 24
	fill.mesh = fm
	fill.position = Vector3(0.0, 0.04, 0.0)
	fill.scale = Vector3(0.2, 1.0, 0.2)
	fill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var fill_mat := make_unshaded_alpha_mat(Color(0.76, 0.16, 0.88, 0.42))
	fill.material_override = fill_mat
	root.add_child(fill)

	var plume := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 1.45
	pm.bottom_radius = 1.78
	pm.height = 2.6
	pm.radial_segments = 16
	plume.mesh = pm
	plume.position = Vector3(0.0, 1.3, 0.0)
	plume.visible = false
	plume.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var plume_mat := make_unshaded_alpha_mat(Color(0.92, 0.24, 0.74, 0.72))
	plume.material_override = plume_mat
	root.add_child(plume)

	return {
		"root": root,
		"outer": outer,
		"outer_mat": outer_mat,
		"fill": fill,
		"fill_mat": fill_mat,
		"plume": plume,
		"plume_mat": plume_mat,
	}


func build_penawar_beam_3d() -> Dictionary:
	# Botol / Labu Kaca Penawar Suci 3D yang dilempar melengkung langsung oleh Tabib Wira ke Calon Arang!
	var root := Node3D.new()
	root.visible = false

	var bottle := Node3D.new()
	bottle.name = "BotolPenawar3D"
	root.add_child(bottle)

	var orb := MeshInstance3D.new()
	var om := SphereMesh.new()
	om.radius = 0.34
	om.height = 0.68
	orb.mesh = om
	var orb_mat := make_unshaded_alpha_mat(Color(0.58, 1.0, 0.62, 0.96))
	orb.material_override = orb_mat
	orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bottle.add_child(orb)

	var neck := MeshInstance3D.new()
	var nm := CylinderMesh.new()
	nm.top_radius = 0.12
	nm.bottom_radius = 0.17
	nm.height = 0.32
	nm.radial_segments = 10
	neck.mesh = nm
	neck.position = Vector3(0.0, 0.38, 0.0)
	neck.material_override = orb_mat
	neck.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bottle.add_child(neck)

	var cork := MeshInstance3D.new()
	var ckm := CylinderMesh.new()
	ckm.top_radius = 0.13
	ckm.bottom_radius = 0.11
	ckm.height = 0.14
	ckm.radial_segments = 10
	cork.mesh = ckm
	cork.position = Vector3(0.0, 0.56, 0.0)
	cork.material_override = get_mat("kayu_cerah")
	cork.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bottle.add_child(cork)

	var halo := MeshInstance3D.new()
	var hm := TorusMesh.new()
	hm.inner_radius = 0.44
	hm.outer_radius = 0.68
	hm.rings = 22
	hm.ring_segments = 6
	halo.mesh = hm
	var halo_mat := make_unshaded_alpha_mat(Color(1.0, 0.92, 0.36, 0.90))
	halo.material_override = halo_mat
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(halo)

	var trail := MeshInstance3D.new()
	var tm := CylinderMesh.new()
	tm.top_radius = 0.24
	tm.bottom_radius = 0.04
	tm.height = 2.6
	tm.radial_segments = 10
	trail.mesh = tm
	trail.rotation.x = PI * 0.5
	trail.position = Vector3(0.0, 0.0, 1.3)
	var trail_mat := make_unshaded_alpha_mat(Color(0.68, 1.0, 0.58, 0.62))
	trail.material_override = trail_mat
	trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(trail)

	var shock := MeshInstance3D.new()
	var sm := TorusMesh.new()
	sm.inner_radius = 1.05
	sm.outer_radius = 1.56
	sm.rings = 28
	sm.ring_segments = 6
	shock.mesh = sm
	shock.visible = false
	var shock_mat := make_unshaded_alpha_mat(Color(0.66, 1.0, 0.54, 0.92))
	shock.material_override = shock_mat
	shock.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(shock)

	return {
		"root": root,
		"bottle": bottle,
		"orb": orb,
		"orb_mat": orb_mat,
		"halo": halo,
		"halo_mat": halo_mat,
		"trail": trail,
		"trail_mat": trail_mat,
		"shock": shock,
		"shock_mat": shock_mat,
	}


func build_altar_dais_3d(center_pos: Vector3) -> Dictionary:
	# Undakan batu Altar Kuil Dewi Durga 2 tingkat + lingkaran mantra bulan bercahaya di bawah Calon Arang!
	var root := Node3D.new()
	root.name = "UndakanAltarDurga3D"
	root.position = center_pos

	var outer_dais := MeshInstance3D.new()
	var odm := CylinderMesh.new()
	odm.top_radius = 5.45
	odm.bottom_radius = 5.85
	odm.height = 0.22
	odm.radial_segments = 12
	outer_dais.mesh = odm
	outer_dais.position = Vector3(0.0, 0.08, 0.0)
	outer_dais.material_override = get_s4_mat("basalt_gua")
	outer_dais.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(outer_dais)

	var inner_dais := MeshInstance3D.new()
	var idm := CylinderMesh.new()
	idm.top_radius = 3.55
	idm.bottom_radius = 3.85
	idm.height = 0.24
	idm.radial_segments = 12
	inner_dais.mesh = idm
	inner_dais.position = Vector3(0.0, 0.24, 0.0)
	inner_dais.material_override = get_s4_mat("altar_merah_batu")
	inner_dais.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(inner_dais)

	var rune_ring := MeshInstance3D.new()
	var rrm := TorusMesh.new()
	rrm.inner_radius = 3.10
	rrm.outer_radius = 3.32
	rrm.rings = 32
	rrm.ring_segments = 6
	rune_ring.mesh = rrm
	rune_ring.position = Vector3(0.0, 0.37, 0.0)
	rune_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rune_mat := make_unshaded_alpha_mat(Color(0.84, 0.42, 1.0, 0.65))
	rune_ring.material_override = rune_mat
	root.add_child(rune_ring)

	return {"root": root, "rune_ring": rune_ring, "rune_mat": rune_mat}


func build_mantra_barrier_3d(y_map: float) -> Dictionary:
	# Pembatas Kabut Ungu Teluh berlapis (y = 1120) — murni kabut tanpa patok batu maupun balok emas!
	var root := Node3D.new()
	root.name = "BatasKabutAula3D"
	var center := Stage01ToonBuilder3D.map_to_3d(Vector2(1100.0, y_map), 0.0)
	root.position = center

	var fog_shader: Shader = preload("res://scripts/stage3d/Stage04_KabutBatas.gdshader")
	var span_m: float = 1660.0 * PX_TO_M  # x = 270..1930 (menyusup ke dinding tebing barat-timur)
	var fog_mats: Array[ShaderMaterial] = []

	var curtain_specs := [
		[-0.85, 1.95, 0.22, 0.0, 0.70],
		[0.00, 2.55, -0.28, 2.7, 0.82],
		[0.85, 1.70, 0.34, 5.1, 0.68],
	]
	for spec in curtain_specs:
		var z_off: float = float(spec[0])
		var h_m: float = float(spec[1])
		var mesh_i := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(span_m, h_m)
		mesh_i.mesh = qm
		mesh_i.position = Vector3(0.0, h_m * 0.5, z_off)
		mesh_i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var fmat := ShaderMaterial.new()
		fmat.shader = fog_shader
		fmat.set_shader_parameter("deep_color", Color("#34114E"))
		fmat.set_shader_parameter("mist_color", Color("#9B4BE0"))
		fmat.set_shader_parameter("density", 1.0)
		fmat.set_shader_parameter("scroll_speed", float(spec[2]))
		fmat.set_shader_parameter("phase_offset", float(spec[3]))
		fmat.set_shader_parameter("is_ground_ribbon", 0.0)
		fmat.set_shader_parameter("base_alpha", float(spec[4]))
		mesh_i.material_override = fmat
		root.add_child(mesh_i)
		fog_mats.append(fmat)

	var ribbon := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(span_m, 4.4)
	ribbon.mesh = pm
	ribbon.position = Vector3(0.0, 0.055, 0.0)
	ribbon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rmat := ShaderMaterial.new()
	rmat.shader = fog_shader
	rmat.set_shader_parameter("deep_color", Color("#34114E"))
	rmat.set_shader_parameter("mist_color", Color("#9B4BE0"))
	rmat.set_shader_parameter("density", 1.0)
	rmat.set_shader_parameter("scroll_speed", -0.18)
	rmat.set_shader_parameter("phase_offset", 1.2)
	rmat.set_shader_parameter("is_ground_ribbon", 1.0)
	rmat.set_shader_parameter("base_alpha", 0.74)
	ribbon.material_override = rmat
	root.add_child(ribbon)
	fog_mats.append(rmat)

	return {"root": root, "fog_mats": fog_mats, "density": 1.0}


func build_oculus_moonbeam_3d(target_pos: Vector3) -> Dictionary:
	# Sorot cahaya purnama lembut dari lubang kubah langit gua (Opsi A — Oculus Purnama) ke Altar Durga!
	var root := Node3D.new()
	root.name = "OculusPurnamaShaft3D"
	root.position = target_pos

	var shaft := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 2.4
	cm.bottom_radius = 6.2
	cm.height = 19.0
	cm.radial_segments = 20
	shaft.mesh = cm
	shaft.position = Vector3(-1.8, 9.2, -1.2)
	shaft.rotation = Vector3(0.14, 0.0, -0.18)
	var shaft_mat := make_unshaded_alpha_mat(Color(0.76, 0.80, 1.0, 0.055))
	shaft.material_override = shaft_mat
	shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(shaft)

	var floor_glow := MeshInstance3D.new()
	var fm := CylinderMesh.new()
	fm.top_radius = 5.6
	fm.bottom_radius = 5.6
	fm.height = 0.04
	fm.radial_segments = 24
	floor_glow.mesh = fm
	floor_glow.position = Vector3(0.0, 0.025, 0.2)
	var floor_mat := make_unshaded_alpha_mat(Color(0.76, 0.82, 1.0, 0.10))
	floor_glow.material_override = floor_mat
	floor_glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(floor_glow)

	return {"root": root, "shaft_mat": shaft_mat, "floor_mat": floor_mat}
