extends Stage02ToonBuilder3D
class_name Stage03ToonBuilder3D

## Pembangun aset & material 3D khusus Stage 3 ("Inti Desa Girah & Ngarai Mulut Gua Gandamayu" — Tahap 2 Lock-In GLB).
## Memuat 6 model Blender 5.3 GLB baru (Roh Penjaga Lipyakara 5 klip NLA, Ratna Manggali 2 klip NLA,
## Batu Segel Lipyakara, Mulut Gua Kala Gandamayu, Tebing Gua Vulkanik, & Pohon Kamboja Senja)
## bersama seluruh GLB Stage 1–2 (Wira, Bahula, 4 Warga, Murid Teluh 5 NLA, Rumah, Pendapa, Meja Alkimia, Anglo, Herbal)!

const HERB_GLB_MAP_S3 := {
	"temu_putih": "res://assets/stage1_3d/herbal/herbal_rimpang.glb",
	"jahe_merah": "res://assets/stage1_3d/herbal/herbal_rimpang.glb",
	"kencur": "res://assets/stage1_3d/herbal/herbal_rimpang.glb",
	"daun_bidara": "res://assets/stage1_3d/herbal/herbal_daun_jantung.glb",
	"bunga_kenanga": "res://assets/stage1_3d/herbal/herbal_bunga_semak.glb",
	"bunga_melati": "res://assets/stage1_3d/herbal/herbal_bunga_semak.glb",
	"sambiloto": "res://assets/stage1_3d/herbal/herbal_bunga_semak.glb",
	"cengkeh": "res://assets/stage1_3d/herbal/herbal_bunga_semak.glb",
	"pasak_bumi": "res://assets/stage1_3d/herbal/herbal_rumput_tinggi.glb",
	"kulit_pule": "res://assets/stage1_3d/herbal/herbal_asam_jawa.glb",
	"kayu_cendana": "res://assets/stage1_3d/herbal/herbal_asam_jawa.glb",
	"brotowali": "res://assets/stage1_3d/herbal/herbal_asam_jawa.glb",
	"biji_kecubung": "res://assets/stage1_3d/herbal/herbal_kecubung_toksik.glb",
}

const PALETTE_S3 := {
	# Roh Penjaga Lipyakara
	"M_Roh_Jubah": ["#393773", "#1D1B40", 0.20, false, 0.017],
	"M_Roh_JubahGelap": ["#221F4A", "#110F2A", 0.22, false, 0.016],
	"M_Roh_Selendang": ["#8C52C7", "#50287F", 0.18, false, 0.012],
	"M_Roh_Emas": ["#EBC05A", "#9E7828", 0.18, false, 0.010],
	"M_Roh_Topeng": ["#F0E6CE", "#B8AA92", 0.18, false, 0.012],
	"M_Roh_Tanduk": ["#574266", "#2E213A", 0.22, false, 0.015],
	"M_Roh_Mata": ["#FFE84D", "#D69E18", 0.10, true, 0.0],
	# Ratna Manggali
	"M_Ratna_Kulit": ["#E0A774", "#AC744B", 0.16, false, 0.013],
	"M_Ratna_Rambut": ["#2C211D", "#18120F", 0.24, false, 0.013],
	"M_Ratna_Kain": ["#64336E", "#381A42", 0.20, false, 0.014],
	"M_Ratna_KainGelap": ["#40204C", "#220F2B", 0.22, false, 0.013],
	"M_Ratna_Selendang": ["#EEC460", "#AC822B", 0.18, false, 0.011],
	"M_Ratna_Emas": ["#F5D26E", "#B38A30", 0.18, false, 0.008],
	"M_Ratna_Melati": ["#FAF6EA", "#CFC7B4", 0.14, false, 0.006],
	"M_Mata_Putih": ["#F6F1E8", "#D9D0C2", 0.10, true, 0.0],
	"M_Mata_Iris": ["#231815", "#1A110E", 0.10, true, 0.0],
	# Lingkungan & Mulut Gua Kala
	"M_TebingVulkanik": ["#564C69", "#302940", 0.22, false, 0.020],
	"M_TebingGelap": ["#3C344D", "#201A2E", 0.22, false, 0.018],
	"M_TebingLumut": ["#55654C", "#323F2E", 0.20, false, 0.015],
	"M_KalaMata": ["#FFC84A", "#D9821A", 0.10, true, 0.0],
	"M_GuaGelap": ["#14091E", "#0A0410", 0.10, true, 0.0],
	"M_BaraDurga": ["#D44468", "#841D3C", 0.10, true, 0.0],
	"M_Kamboja_Bunga": ["#F7EED4", "#C9BC9E", 0.16, false, 0.008],
}

var _s3_mat_cache: Dictionary = {}
var _s3_glb_cache: Dictionary = {}


func _load_s3_glb(path: String) -> PackedScene:
	if _s3_glb_cache.has(path):
		return _s3_glb_cache[path] as PackedScene
	var ps := load(path) as PackedScene
	_s3_glb_cache[path] = ps
	return ps


func get_s3_mat(key: String) -> ShaderMaterial:
	if _s3_mat_cache.has(key):
		return _s3_mat_cache[key]
	var sm: ShaderMaterial
	match key:
		"gua_dalam":
			sm = _make_toon_mat(Color("#14091E"), Color("#0A0410"), 0.10, true, 0.0, false)
		"bara_durga":
			sm = _make_toon_mat(Color("#D44468"), Color("#841D3C"), 0.10, true, 0.0, false)
		"tembok_candi":
			sm = get_mat("batu_lumut")
		"kala_batu_tex":
			sm = _make_textured_toon_mat(_load_env_tex("tex_batu_candi.png"), false, Vector2.ONE, Vector2.ZERO, Color("#9A8FA8"), Color("#4E455E"), 0.20, false, 0.020, true)
			sm.set_shader_parameter("rim_strength", 0.20)
		"segel_batu_tex":
			sm = _make_textured_toon_mat(_load_env_tex("tex_batu_candi.png"), false, Vector2.ONE, Vector2.ZERO, Color("#6D6282"), Color("#3B344E"), 0.20, false, 0.018, true)
			sm.set_shader_parameter("rim_strength", 0.18)
		"kamboja_batang_tex":
			sm = _make_textured_toon_mat(_load_env_tex("tex_kayu_ukir.png"), false, Vector2.ONE, Vector2.ZERO, Color("#735F56"), Color("#423433"), 0.22, false, 0.015, true)
		"kamboja_daun_tex":
			sm = _make_textured_toon_mat(_load_env_tex("tex_daun_kanopi.png"), false, Vector2.ONE, Vector2.ZERO, Color("#7C886A"), Color("#454E4F"), 0.22, false, 0.016, true)
			sm.set_shader_parameter("rim_strength", 0.16)
		"border_daun_senja":
			sm = _make_textured_toon_mat(_load_env_tex("tex_daun_kanopi.png"), false, Vector2.ONE, Vector2.ZERO, Color("#5F7150"), Color("#2E3A36"), 0.22, false, 0.016, true)
			sm.set_shader_parameter("rim_strength", 0.14)
		"border_bambu_senja":
			sm = _make_toon_mat(Color("#748358"), Color("#3B4736"), 0.22, false, 0.014, true)
		"border_kayu_senja":
			sm = _make_textured_toon_mat(_load_env_tex("tex_kayu_ukir.png"), false, Vector2.ONE, Vector2.ZERO, Color("#6A5342"), Color("#3A2B26"), 0.22, false, 0.014, true)
		_:
			sm = get_mat("batu")
	_s3_mat_cache[key] = sm
	return sm


func apply_s3_character_materials(node: Node, unique_core_mats: Array[ShaderMaterial] = []) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for s_idx in range(mi.mesh.get_surface_count()):
				var orig := mi.get_active_material(s_idx)
				var mname := orig.resource_name if orig != null else ""
				if mname.begins_with("M_Roh_Inti"):
					# Material inti unik per instance agar tiap Roh Penjaga bisa menyala kuning independen!
					var cm := _make_toon_mat(Color("#D68EFF"), Color("#8E3CD9"), 0.10, true, 0.0, true)
					mi.set_surface_override_material(s_idx, cm)
					unique_core_mats.append(cm)
					continue
				var cfg: Variant = null
				for k in PALETTE_S3.keys():
					if mname.begins_with(k):
						cfg = PALETTE_S3[k]
						break
				if cfg != null:
					var sm := _make_toon_mat(Color(cfg[0]), Color(cfg[1]), float(cfg[2]), bool(cfg[3]), float(cfg[4]), true)
					mi.set_surface_override_material(s_idx, sm)
				elif orig is StandardMaterial3D:
					var c := (orig as StandardMaterial3D).albedo_color
					var ow := 0.0 if (mname.contains("Mata") or mname.contains("Inti")) else 0.014
					mi.set_surface_override_material(s_idx, make_custom_toon_mat(c, 0.34, ow, false, true))
	for child in node.get_children():
		apply_s3_character_materials(child, unique_core_mats)


func apply_s3_env_materials(node: Node, unique_seal_mats: Array[ShaderMaterial] = []) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for s_idx in range(mi.mesh.get_surface_count()):
				var orig := mi.get_active_material(s_idx)
				var mname := orig.resource_name if orig != null else ""
				if mname.begins_with("M_Segel_Inti"):
					var sm_core := _make_toon_mat(Color("#E080FF"), Color("#8F32D6"), 0.10, true, 0.0, true)
					mi.set_surface_override_material(s_idx, sm_core)
					unique_seal_mats.append(sm_core)
				elif mname.begins_with("M_KalaBatu"):
					mi.set_surface_override_material(s_idx, get_s3_mat("kala_batu_tex"))
				elif mname.begins_with("M_Segel_Batu"):
					mi.set_surface_override_material(s_idx, get_s3_mat("segel_batu_tex"))
				elif mname.begins_with("M_Kamboja_Batang"):
					mi.set_surface_override_material(s_idx, get_s3_mat("kamboja_batang_tex"))
				elif mname.begins_with("M_Kamboja_Daun"):
					mi.set_surface_override_material(s_idx, get_s3_mat("kamboja_daun_tex"))
				else:
					var handled := false
					for k in ["M_TebingVulkanik", "M_TebingGelap", "M_TebingLumut", "M_KalaMata", "M_GuaGelap", "M_BaraDurga", "M_Kamboja_Bunga"]:
						if mname.begins_with(k):
							var cfg: Array = PALETTE_S3[k]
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
							mi.set_surface_override_material(s_idx, make_custom_toon_mat(c, 0.34, 0.015, false, true))
	for child in node.get_children():
		apply_s3_env_materials(child, unique_seal_mats)


func build_herb_s3_3d(herb_name: String, flower_col: Color, is_toxic: bool, herb_id: String) -> Dictionary:
	var root := Node3D.new()
	var bush := Node3D.new()
	root.add_child(bush)
	var glb_path: String = String(HERB_GLB_MAP_S3.get(herb_id, HERB_GLB_MAP_S2.get(herb_id, "res://assets/stage1_3d/herbal/herbal_rimpang.glb")))
	var packed := load(glb_path) as PackedScene
	if packed != null:
		var inst := packed.instantiate()
		var sc_h := 1.28 if is_toxic else 1.22
		inst.scale = Vector3(sc_h, sc_h, sc_h)
		bush.add_child(inst)
		apply_herb_glb_materials(inst, flower_col, is_toxic)
	else:
		_add_sphere(bush, Vector3(0.0, 0.22, 0.0), 0.24, get_mat("daun_desa"), Vector3(1.2, 0.72, 1.2))
		_add_sphere(bush, Vector3(0.0, 0.42, 0.0), 0.12, make_custom_toon_mat(flower_col, 0.25, 0.010))

	root.add_child(make_contact_shadow(0.48, 0.32))
	var is_sacred: bool = herb_id in ["daun_bidara", "kayu_cendana", "bunga_kenanga"]
	var ring_col: Color = Color(0.88, 0.28, 0.98, 0.90) if is_toxic else (
		Color(1.0, 0.86, 0.40, 0.80) if is_sacred else Color(0.68, 0.94, 0.52, 0.65)
	)
	var ready_ring := make_ground_ring(0.76 if is_toxic else (0.68 if is_sacred else 0.60), ring_col)
	root.add_child(ready_ring)
	return {"root": root, "bush": bush, "ready_ring": ready_ring}


func build_batu_segel_3d(seal_id: int, with_light: bool = true) -> Dictionary:
	## Batu Segel Kitab Lipyakara — GLB Blender pahatan candi berumpak + kristal & 4 serpih rune mengorbit!
	var root := Node3D.new()
	var core_mats: Array[ShaderMaterial] = []
	var core_node: Node3D = null
	var shards_node: Node3D = null
	var packed := load("res://assets/stage3_3d/lingkungan/batu_segel_lipyakara.glb") as PackedScene
	if packed != null:
		var inst := packed.instantiate() as Node3D
		root.add_child(inst)
		apply_s3_env_materials(inst, core_mats)
		core_node = find_node_recursive(inst, "IntiSegelMesh")
		shards_node = find_node_recursive(inst, "SerpihRuneGroup")
	else:
		_add_cyl(root, Vector3(0.0, 1.2, 0.0), 0.35, 0.50, 2.2, get_s3_mat("segel_batu_tex"), 8)

	var ring := make_ground_ring(1.62, Color(0.82, 0.34, 1.0, 0.86))
	root.add_child(ring)
	root.add_child(make_contact_shadow(1.12, 0.42))

	var light: OmniLight3D = null
	if with_light:
		light = OmniLight3D.new()
		light.position = Vector3(0.0, 2.05, 0.0)
		light.light_color = Color(0.82, 0.42, 1.0)
		light.light_energy = 1.15
		light.omni_range = 7.4
		light.shadow_enabled = false
		root.add_child(light)

	return {
		"root": root,
		"core": core_node,
		"core_base_y": core_node.position.y if core_node != null else 0.0,
		"core_mats": core_mats,
		"shards": shards_node,
		"ring": ring,
		"ring_mat": ring.material_override as StandardMaterial3D,
		"light": light,
		"seal_id": seal_id,
	}


const RATNA_LOOK := {
	"M_Ratna_Kulit": ["#EDAA7C", "#AF654B", 0],
	"M_Ratna_Rambut": ["#412631", "#241823", 1],
	"M_Ratna_Kain": ["#844993", "#542B67", 4],
	"M_Ratna_KainGelap": ["#582D69", "#351B48", 4],
	"M_Ratna_Selendang": ["#FFDA70", "#C48A37", 4],
	"M_Ratna_Emas": ["#FFE48C", "#C28628", 4],
	"M_Ratna_Melati": ["#FFFDF2", "#E4D0B3", 4],
	"M_Ratna_Simpul": ["#FFE2BE", "#C19574", 4],
	"M_Ratna_Bibir": ["#A5514A", "#713739", 4],
}


func _dress_ratna(inst: Node3D) -> void:
	var materials := {}
	for part in inst.find_children("*", "MeshInstance3D", true, false):
		var mi := part as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var key := mi.mesh.surface_get_material(i).resource_name
			if key not in RATNA_LOOK:
				if key in ["M_Mata_Putih", "M_Mata_Iris"]:
					var eye: Array = PALETTE_S3[key]
					mi.set_surface_override_material(i, _make_toon_mat(Color(eye[0]), Color(eye[1]), 0.1, true, 0.0, true))
				continue
			# Only the long skirt has hem coordinates. Keep the bodice plain.
			if key == "M_Ratna_Kain" and mi.name == &"Ratna_Kain":
				mi.set_surface_override_material(i, _hero_material(["#78458A", "#482656", 2]))
				continue
			if not materials.has(key):
				materials[key] = _hero_material(RATNA_LOOK[key])
			mi.set_surface_override_material(i, materials[key])


func build_ratna_manggali_3d() -> Dictionary:
	## Ratna Manggali — GLB Blender ber-rig penuh 2 klip NLA (Diam, Sapa) + selendang emas & sanggul melati!
	var root := Node3D.new()
	var vis := Node3D.new()
	root.add_child(vis)
	var anim: AnimationPlayer = null
	var anim_map: Dictionary = {}
	var packed := load("res://assets/stage3_3d/karakter/ratna_manggali_p2.glb") as PackedScene
	if packed != null:
		var inst := packed.instantiate() as Node3D
		inst.scale = Vector3(1.04, 1.04, 1.04)
		vis.add_child(inst)
		_dress_ratna(inst)
		anim = _find_anim_player_recursive(inst)
		if anim != null:
			for aname in anim.get_animation_list():
				var ares := anim.get_animation(aname)
				var low := String(aname).to_lower()
				if ares != null:
					ares.loop_mode = Animation.LOOP_LINEAR
				for k in ["diam", "sapa"]:
					if low.contains(k):
						anim_map[k] = aname
			if anim_map.has("diam"):
				anim.play(anim_map["diam"])
	else:
		_add_cyl(vis, Vector3(0.0, 0.8, 0.0), 0.20, 0.26, 1.6, get_mat("kulit_warga"), 10)

	root.add_child(make_contact_shadow(0.42, 0.36))
	var ring := make_ground_ring(0.84, Color(1.0, 0.86, 0.42, 0.78))
	root.add_child(ring)
	return {"root": root, "body": vis, "ring": ring, "anim": anim, "anim_map": anim_map, "cur_anim": "diam"}


func build_roh_lipyakara_3d() -> Dictionary:
	## Roh Penjaga Lipyakara — GLB Blender ber-rig penuh 5 klip NLA (Diam, Jalan, Ancang, Terjang, Tumbang) + balok telegraph kuning 3D!
	var root := Node3D.new()
	var vis := Node3D.new()
	root.add_child(vis)
	var anim: AnimationPlayer = null
	var anim_map: Dictionary = {}
	var core_mats: Array[ShaderMaterial] = []
	var packed := load("res://assets/stage3_3d/musuh/roh_lipyakara_p1.glb") as PackedScene
	if packed != null:
		var inst := packed.instantiate() as Node3D
		inst.scale = Vector3(1.05, 1.05, 1.05)
		vis.add_child(inst)
		apply_s3_character_materials(inst, core_mats)
		anim = _find_anim_player_recursive(inst)
		if anim != null:
			for aname in anim.get_animation_list():
				var ares := anim.get_animation(aname)
				var low := String(aname).to_lower()
				if ares != null:
					ares.loop_mode = Animation.LOOP_NONE if low.contains("tumbang") else Animation.LOOP_LINEAR
				for k in ["diam", "jalan", "ancang", "terjang", "tumbang"]:
					if low.contains(k):
						anim_map[k] = aname
			if anim_map.has("diam"):
				anim.play(anim_map["diam"])
	else:
		_add_cyl(vis, Vector3(0.0, 1.1, 0.0), 0.38, 0.14, 1.8, get_mat("bahula_kain"), 10)

	var shadow_disc := make_contact_shadow(0.78, 0.36)
	root.add_child(shadow_disc)

	var alert_ring := make_ground_ring(1.42, Color(1.0, 0.90, 0.20, 0.92))
	alert_ring.visible = false
	root.add_child(alert_ring)

	# Balok jalur telegraph CHARGE LURUS 3D (mengarah +Z lokal!)
	var beam_pivot := Node3D.new()
	beam_pivot.position = Vector3(0.0, 0.06, 0.0)
	beam_pivot.visible = false
	root.add_child(beam_pivot)

	var beam_mi := MeshInstance3D.new()
	var bq := PlaneMesh.new()
	bq.size = Vector2(0.88, 6.2)
	beam_mi.mesh = bq
	beam_mi.position = Vector3(0.0, 0.0, 3.1)
	beam_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var bmat := StandardMaterial3D.new()
	bmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	bmat.albedo_color = Color(1.0, 0.92, 0.22, 0.56)
	beam_mi.material_override = bmat
	beam_pivot.add_child(beam_mi)

	var core_line := MeshInstance3D.new()
	var clq := PlaneMesh.new()
	clq.size = Vector2(0.24, 6.3)
	core_line.mesh = clq
	core_line.position = Vector3(0.0, 0.02, 3.15)
	core_line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var clmat := StandardMaterial3D.new()
	clmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	clmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	clmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	clmat.albedo_color = Color(1.0, 0.98, 0.65, 0.88)
	core_line.material_override = clmat
	beam_pivot.add_child(core_line)

	return {
		"root": root,
		"body": vis,
		"anim": anim,
		"anim_map": anim_map,
		"cur_anim": "diam",
		"core_mats": core_mats,
		"alert_ring": alert_ring,
		"beam_pivot": beam_pivot,
		"beam_mat": bmat,
		"shadow_disc": shadow_disc,
		"mats": collect_node_materials(vis),
	}


func build_mulut_gua_kala_3d(pos_3d: Vector3) -> Dictionary:
	## Mulut Gua Kala Gandamayu — GLB Blender pahatan Goa Selomangleng + 2 Anglo GLB + Tirai Segel -> Emas!
	var root := Node3D.new()
	root.position = pos_3d
	var packed := load("res://assets/stage3_3d/lingkungan/mulut_gua_kala_gandamayu.glb") as PackedScene
	var inner_glow: Node3D = null
	if packed != null:
		var inst := packed.instantiate() as Node3D
		root.add_child(inst)
		apply_s3_env_materials(inst)
		inner_glow = find_node_recursive(inst, "Gua_BaraDurga")
	else:
		_add_box(root, Vector3(0.0, 2.5, 0.0), Vector3(8.0, 5.0, 2.5), get_s3_mat("kala_batu_tex"))

	var seal_curtain := MeshInstance3D.new()
	var sqm := BoxMesh.new()
	sqm.size = Vector3(3.95, 3.25, 0.22)
	seal_curtain.mesh = sqm
	seal_curtain.position = Vector3(0.0, 1.65, 0.72)
	seal_curtain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var smat := StandardMaterial3D.new()
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.albedo_color = Color(0.68, 0.26, 0.96, 0.46)
	seal_curtain.material_override = smat
	root.add_child(seal_curtain)

	var open_glow := MeshInstance3D.new()
	var ogm := BoxMesh.new()
	ogm.size = Vector3(3.85, 3.15, 0.26)
	open_glow.mesh = ogm
	open_glow.position = Vector3(0.0, 1.62, 0.62)
	open_glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ogmat := StandardMaterial3D.new()
	ogmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ogmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ogmat.albedo_color = Color(0.98, 0.84, 0.36, 0.44)
	open_glow.material_override = ogmat
	open_glow.visible = false
	root.add_child(open_glow)

	# 2 Anglo Kemenyan GLB mengapit ambang Mulut Gua Kala!
	for sx in [-3.45, 3.45]:
		var ang := build_anglo_kemenyan_3d(false)
		(ang["root"] as Node3D).position = Vector3(sx, 0.0, 1.98)
		root.add_child(ang["root"])

	var cave_light := OmniLight3D.new()
	cave_light.position = Vector3(0.0, 2.35, 1.50)
	cave_light.light_color = Color(0.94, 0.46, 0.84)
	cave_light.light_energy = 1.45
	cave_light.omni_range = 10.5
	cave_light.shadow_enabled = false
	root.add_child(cave_light)

	return {
		"root": root,
		"seal_mesh": seal_curtain,
		"seal_mat": smat,
		"open_glow": open_glow,
		"inner_glow": inner_glow,
		"light": cave_light,
	}


func build_ravine_cliff_wall_3d(pts: PackedVector2Array, is_east_side: bool) -> Node3D:
	## Tebing Ngarai Batu Vulkanik — GLB Blender tebing_gua_vulkanik.glb pahatan organik berundak!
	var root := Node3D.new()
	var packed := load("res://assets/stage3_3d/lingkungan/tebing_gua_vulkanik.glb") as PackedScene
	for i in range(pts.size() - 1):
		var a := Stage01ToonBuilder3D.map_to_3d(pts[i], 0.0)
		var b := Stage01ToonBuilder3D.map_to_3d(pts[i + 1], 0.0)
		var diff := b - a
		var dist := diff.length()
		if dist < 0.4:
			continue
		var mid := (a + b) * 0.5
		var out_sign: float = 1.0 if is_east_side else -1.0
		var perp := Vector3(diff.z, 0.0, -diff.x).normalized() * out_sign
		if (is_east_side and perp.x < 0.0) or (not is_east_side and perp.x > 0.0):
			perp = -perp
		# Arah depan (-Z / +Z) tebing menghadap ke dalam ngarai!
		var inward := -perp
		var rot_y := atan2(inward.x, inward.z)
		if packed != null:
			var inst := packed.instantiate() as Node3D
			var front_pos := mid + perp * 1.95
			inst.position = Vector3(front_pos.x, 0.0, front_pos.z)
			inst.rotation.y = rot_y
			var sc_w := clampf(dist / 4.8, 0.92, 1.55)
			var sc_h := (0.48 + 0.08 * sin(float(i) * 1.4)) if is_east_side else (1.02 + 0.14 * sin(float(i) * 1.3))
			inst.scale = Vector3(sc_w, sc_h, 1.05)
			root.add_child(inst)
			apply_s3_env_materials(inst)
			# Lapisan tebing belakang lebih dalam untuk menutup sudut peta
			var back := packed.instantiate() as Node3D
			var back_pos := mid + perp * 4.95
			back.position = Vector3(back_pos.x, 0.0, back_pos.z)
			back.rotation.y = rot_y + 0.18
			back.scale = Vector3(sc_w * 1.25, sc_h * 1.32, 1.20)
			root.add_child(back)
			apply_s3_env_materials(back)
	return root


func build_pedepokan_stone_wall_3d(wall_polylines: Array) -> Node3D:
	var root := Node3D.new()
	var m_wall := get_s3_mat("tembok_candi")
	var m_cap := get_mat("batu")
	for chain in wall_polylines:
		var pts: PackedVector2Array = chain
		for i in range(pts.size() - 1):
			var a := Stage01ToonBuilder3D.map_to_3d(pts[i], 0.0)
			var b := Stage01ToonBuilder3D.map_to_3d(pts[i + 1], 0.0)
			var diff := b - a
			var dist := diff.length()
			if dist < 0.2:
				continue
			var ang := atan2(diff.x, diff.z)
			var mid := (a + b) * 0.5
			_add_box(root, Vector3(mid.x, 0.78, mid.z), Vector3(0.72, 1.56, dist + 0.15), m_wall, ang)
			_add_box(root, Vector3(mid.x, 1.62, mid.z), Vector3(0.88, 0.18, dist + 0.22), m_cap, ang)
			var steps := maxi(1, int(round(dist / 3.8)))
			for s in range(steps + 1):
				var p := a.lerp(b, float(s) / float(steps))
				_add_box(root, Vector3(p.x, 0.98, p.z), Vector3(0.96, 1.96, 0.96), m_cap, ang)
				_add_box(root, Vector3(p.x, 2.08, p.z), Vector3(0.72, 0.28, 0.72), m_wall, ang)
	return root


func build_pedepokan_gate_3d(pos_3d: Vector3) -> Dictionary:
	var root := Node3D.new()
	root.position = pos_3d
	var m_stone := get_s3_mat("tembok_candi")
	var m_cap := get_mat("batu")
	var m_fire := get_mat("api_obor")

	for sx in [-2.50, 2.50]:
		_add_box(root, Vector3(sx, 0.45, 0.0), Vector3(1.55, 0.90, 1.55), m_cap)
		_add_box(root, Vector3(sx, 1.55, 0.0), Vector3(1.18, 1.40, 1.18), m_stone)
		_add_box(root, Vector3(sx, 2.55, 0.0), Vector3(0.86, 0.72, 0.86), m_cap)
		_add_box(root, Vector3(sx, 3.12, 0.0), Vector3(0.52, 0.48, 0.52), m_stone)
		_add_sphere(root, Vector3(sx, 3.52, 0.0), 0.20, m_fire, Vector3.ONE, false)

	var mist := MeshInstance3D.new()
	var qm := BoxMesh.new()
	qm.size = Vector3(3.85, 2.45, 0.22)
	mist.mesh = qm
	mist.position = Vector3(0.0, 1.25, 0.0)
	mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m_mat := StandardMaterial3D.new()
	m_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m_mat.albedo_color = Color(0.70, 0.30, 0.96, 0.42)
	mist.material_override = m_mat
	root.add_child(mist)
	return {"root": root, "mist": mist, "mist_mat": m_mat}


func build_withered_kamboja_tree_3d(seed_val: int) -> Node3D:
	## Pohon Kamboja Senja Jawa — GLB Blender khusus pohon_kamboja_senja.glb bercabang melengkung + bunga krem!
	var root := Node3D.new()
	var packed := load("res://assets/stage3_3d/lingkungan/pohon_kamboja_senja.glb") as PackedScene
	if packed != null:
		var inst := packed.instantiate() as Node3D
		inst.scale = Vector3(0.95, 0.92, 0.95)
		root.add_child(inst)
		apply_s3_env_materials(inst)
		return root
	_add_cyl(root, Vector3(0.0, 0.95, 0.0), 0.22, 0.38, 1.90, get_s3_mat("kamboja_batang_tex"), 8)
	return root


func build_teluh_fissure_3d(pos_3d: Vector3, rot_y: float, length_m: float = 2.6) -> Node3D:
	var root := Node3D.new()
	root.position = Vector3(pos_3d.x, 0.021, pos_3d.z)
	root.rotation.y = rot_y
	var m_dark := get_s3_mat("gua_dalam")
	var m_bara := get_s3_mat("bara_durga")
	var seg_l := length_m * 0.36
	var seg_specs := [
		[Vector3(-0.14, 0.0, -seg_l * 0.82), 0.26, 0.16, 0.06],
		[Vector3(0.04, 0.0, 0.0), -0.32, 0.22, 0.09],
		[Vector3(-0.10, 0.0, seg_l * 0.82), 0.22, 0.14, 0.05],
	]
	for sp in seg_specs:
		var p: Vector3 = sp[0]
		var ry: float = float(sp[1])
		_add_box(root, p, Vector3(float(sp[2]), 0.015, seg_l), m_dark, ry, false)
		_add_box(root, p + Vector3(0.0, 0.008, 0.0), Vector3(float(sp[3]), 0.015, seg_l * 0.84), m_bara, ry, false)
	return root


func build_seal_conduit_3d(pts: PackedVector2Array) -> Dictionary:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.76, 0.34, 0.98, 0.44)

	var left_pts := PackedVector2Array()
	var right_pts := PackedVector2Array()
	for i in range(pts.size()):
		var p: Vector2 = pts[i]
		var t: Vector2 = (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var n: Vector2 = Vector2(-t.y, t.x)
		left_pts.append(p - n * 5.2)
		right_pts.append(p + n * 5.2)

	var mi := build_river_ribbon_3d(left_pts, right_pts, 0.016, mat, "SaluranSegel3D", 0.0)
	return {"mesh": mi, "mat": mat}


func _set_shadow_recursive(node: Node, cast_sh: bool) -> void:
	if node is GeometryInstance3D:
		(node as GeometryInstance3D).cast_shadow = (
			GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_sh
			else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		)
	for child in node.get_children():
		_set_shadow_recursive(child, cast_sh)


func apply_s3_dusk_foliage_materials(node: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for s_idx in range(mi.mesh.get_surface_count()):
				var orig := mi.get_active_material(s_idx)
				var mname := orig.resource_name if orig != null else ""
				var low := mname.to_lower()
				if low.contains("bambu"):
					mi.set_surface_override_material(s_idx, get_s3_mat("border_bambu_senja"))
				elif low.contains("batang") or low.contains("kayu") or low.contains("trunk"):
					mi.set_surface_override_material(s_idx, get_s3_mat("border_kayu_senja"))
				elif low.contains("daun") or low.contains("kanopi") or low.contains("semak") or low.contains("pisang"):
					mi.set_surface_override_material(s_idx, get_s3_mat("border_daun_senja"))
				else:
					mi.set_surface_override_material(s_idx, get_s3_mat("border_daun_senja"))
	for child in node.get_children():
		apply_s3_dusk_foliage_materials(child)


func build_border_dusk_prop_3d(kind: String, cast_sh: bool = false) -> Node3D:
	## Pembangun cepat pohon tropis, rumpun bambu, semak pisang, kamboja senja, tebing & reruntuhan untuk pembatas dunia Stage 3.
	var root := Node3D.new()
	var path := ""
	var is_dusk_foliage := false
	match kind:
		"pohon":
			path = "res://assets/stage1_3d/lingkungan/pohon_tropis_jawa.glb"
			is_dusk_foliage = true
		"bambu":
			path = "res://assets/stage1_3d/lingkungan/rumpun_bambu_jawa.glb"
			is_dusk_foliage = true
		"semak":
			path = "res://assets/stage1_3d/lingkungan/semak_pisang_jawa.glb"
			is_dusk_foliage = true
		"kamboja":
			path = "res://assets/stage3_3d/lingkungan/pohon_kamboja_senja.glb"
		"tebing":
			path = "res://assets/stage3_3d/lingkungan/tebing_gua_vulkanik.glb"
		"reruntuhan":
			path = "res://assets/stage1_3d/lingkungan/reruntuhan_candi_jawa.glb"
		"batu":
			path = "res://assets/stage1_3d/lingkungan/batu_tepi_jalan.glb"
		_:
			path = "res://assets/stage1_3d/lingkungan/pohon_tropis_jawa.glb"
			is_dusk_foliage = true

	var packed := _load_s3_glb(path)
	if packed != null:
		var inst := packed.instantiate() as Node3D
		root.add_child(inst)
		if is_dusk_foliage:
			apply_s3_dusk_foliage_materials(inst)
		elif kind == "kamboja" or kind == "tebing":
			apply_s3_env_materials(inst)
		else:
			apply_env_glb_materials(inst)
		if not cast_sh:
			_set_shadow_recursive(inst, false)
	else:
		_add_sphere(root, Vector3(0.0, 1.2, 0.0), 0.9, get_s3_mat("border_daun_senja"), Vector3.ONE, cast_sh)
	return root


func build_border_low_village_fence_3d(pts: PackedVector2Array) -> Node3D:
	## Pagar kayu & bambu rendah desa senja (tinggi ~0.88 m — aman penuh untuk sudut kamera miring +40°).
	var root := Node3D.new()
	var m_post := get_s3_mat("border_kayu_senja")
	var m_rail := get_s3_mat("border_bambu_senja")
	for i in range(pts.size() - 1):
		var a := Stage01ToonBuilder3D.map_to_3d(pts[i], 0.0)
		var b := Stage01ToonBuilder3D.map_to_3d(pts[i + 1], 0.0)
		var diff := b - a
		var dist := diff.length()
		if dist < 0.3:
			continue
		var ang := atan2(diff.x, diff.z)
		var mid := (a + b) * 0.5
		_add_box(root, Vector3(mid.x, 0.34, mid.z), Vector3(0.11, 0.09, dist), m_rail, ang, false)
		_add_box(root, Vector3(mid.x, 0.68, mid.z), Vector3(0.11, 0.09, dist), m_rail, ang, false)
		var steps := maxi(1, int(round(dist / 2.2)))
		for s in range(steps + 1):
			var p := a.lerp(b, float(s) / float(steps))
			_add_box(root, Vector3(p.x, 0.44, p.z), Vector3(0.18, 0.88, 0.18), m_post, ang, false)
	return root


func build_border_ruined_perimeter_wall_3d(pts: PackedVector2Array, is_east_side: bool) -> Node3D:
	## Tembok batu candi tua runtuh di perimeter Babak 2 (Pedepokan) — Barat gagah, Timur bertingkat rendah agar kamera lega!
	var root := Node3D.new()
	var m_wall := get_s3_mat("tembok_candi")
	var m_cap := get_s3_mat("segel_batu_tex")
	var h_mult: float = 0.62 if is_east_side else 1.0
	for i in range(pts.size() - 1):
		var a := Stage01ToonBuilder3D.map_to_3d(pts[i], 0.0)
		var b := Stage01ToonBuilder3D.map_to_3d(pts[i + 1], 0.0)
		var diff := b - a
		var dist := diff.length()
		if dist < 0.3:
			continue
		var ang := atan2(diff.x, diff.z)
		var segs := maxi(2, int(round(dist / 3.4)))
		for s in range(segs):
			var p0 := a.lerp(b, float(s) / float(segs))
			var p1 := a.lerp(b, float(s + 1) / float(segs))
			var smid := (p0 + p1) * 0.5
			var slen := p0.distance_to(p1)
			var wave := 0.72 + 0.32 * absf(sin(float(i * 5 + s) * 1.37))
			var wh := 1.48 * wave * h_mult
			_add_box(root, Vector3(smid.x, wh * 0.5, smid.z), Vector3(0.76, wh, slen + 0.14), m_wall, ang, not is_east_side)
			if s % 2 == 0:
				var ph := (1.88 + 0.25 * sin(float(s) * 2.1)) * h_mult
				_add_box(root, Vector3(p0.x, ph * 0.5, p0.z), Vector3(1.04, ph, 1.04), m_cap, ang, not is_east_side)
	return root
