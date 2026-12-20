extends RefCounted
class_name Stage01ToonBuilder3D

## Pembangun aset & material 3D bergaya ilustrasi toon + tinta #231815 untuk Stage 1 3D.
## Dirancang modular agar kelak tiap model blokout (Bahula, warga, rumah, hewan, pohon)
## dapat diganti satu per satu dengan berkas .glb final dari Blender tanpa mengubah logika game.

const PX_TO_M: float = 1.0 / 44.0

var toon_shader: Shader
var outline_shader: Shader
var hp_bar_shader: Shader
var grass_shader: Shader
var mat_cache: Dictionary = {}
var tex_cache: Dictionary = {}
var outline_materials: Array[ShaderMaterial] = []
var buildings: Array[Dictionary] = []
var light_stage := 1
var _canopy: Texture2D
var _falloff: GradientTexture2D
var building_shader: Shader

const TEX_BASE_DIR := "res://assets/stage1_3d/tekstur/"

# Konfigurasi material bertekstur lukis tangan bergaya Ravenswatch:
# [nama_file_png, use_world_uv, uv_scale_vec2, uv_scroll_vec2, lit_tint_hex, shadow_tint_hex, threshold, unshaded, outline_w]
const TEX_ENV_CONFIG := {
	"tanah_hutan": ["tex_tanah_hutan.png", true, Vector2(0.11, 0.11), Vector2.ZERO, "#FFFFFF", "#758290", 0.12, false, 0.0],
	"tanah_desa": ["tex_tanah_desa.png", true, Vector2(0.12, 0.12), Vector2.ZERO, "#FFFFFF", "#7B7F8B", 0.12, false, 0.0],
	"jalan_desa": ["tex_jalan_desa.png", true, Vector2(0.15, 0.15), Vector2.ZERO, "#FFFFFF", "#867B86", 0.12, false, 0.0],
	"jalan_hutan": ["tex_jalan_hutan.png", true, Vector2(0.16, 0.16), Vector2.ZERO, "#FFFFFF", "#7D7682", 0.12, false, 0.0],
	"air_sungai": ["tex_sungai_air.png", true, Vector2(0.22, 0.14), Vector2(0.0, -0.065), "#FFFFFF", "#708492", 0.15, true, 0.0],
	"tepi_sungai": ["tex_batu_candi.png", true, Vector2(0.28, 0.28), Vector2.ZERO, "#D8D2BE", "#7C7B85", 0.14, false, 0.0],
	"dinding": ["tex_dinding_gedek.png", false, Vector2(1.0, 1.0), Vector2.ZERO, "#FFF7E8", "#80727B", 0.20, false, 0.020],
	"dinding_balai": ["tex_dinding_gedek.png", false, Vector2(1.0, 1.0), Vector2.ZERO, "#FFF9EE", "#84757E", 0.20, false, 0.020],
	"atap": ["tex_atap_ijuk_genteng.png", false, Vector2(1.0, 1.0), Vector2.ZERO, "#FFF4E6", "#7A606B", 0.20, false, 0.022],
	"atap_balai": ["tex_atap_ijuk_genteng.png", false, Vector2(1.0, 1.0), Vector2.ZERO, "#EFC2A2", "#725663", 0.20, false, 0.022],
	"kayu": ["tex_kayu_ukir.png", false, Vector2(1.0, 1.0), Vector2.ZERO, "#FFF3E4", "#7C6E78", 0.22, false, 0.014],
	"kayu_cerah": ["tex_kayu_ukir.png", false, Vector2(1.0, 1.0), Vector2.ZERO, "#FFECD4", "#8A7A80", 0.22, false, 0.013],
	"batu": ["tex_batu_candi.png", false, Vector2(1.0, 1.0), Vector2.ZERO, "#FAF7F0", "#7B7A88", 0.22, false, 0.016],
	"batu_lumut": ["tex_batu_candi.png", false, Vector2(1.0, 1.0), Vector2.ZERO, "#DDE6D0", "#70787E", 0.22, false, 0.018],
	"daun_pohon": ["tex_daun_kanopi.png", false, Vector2(1.0, 1.0), Vector2.ZERO, "#F6FAE8", "#6F8289", 0.22, false, 0.020],
	"daun_desa": ["tex_daun_kanopi.png", false, Vector2(1.0, 1.0), Vector2.ZERO, "#EEFAC8", "#748680", 0.22, false, 0.014],
	"daun_pisang": ["tex_daun_kanopi.png", false, Vector2(1.0, 1.0), Vector2.ZERO, "#E6F6AC", "#728476", 0.22, false, 0.013],
	"semak": ["tex_daun_kanopi.png", false, Vector2(1.0, 1.0), Vector2.ZERO, "#E2F4AA", "#6E8074", 0.22, false, 0.013],
}

# Pemetaan nama material GLB Blender (lingkungan) -> kunci TEX_ENV_CONFIG / PALETTE
const ENV_GLB_MAT_MAP := {
	"M_DindingGedek": "dinding",
	"M_DindingBalai": "dinding_balai",
	"M_AtapGenteng": "atap",
	"M_AtapBalai": "atap_balai",
	"M_KayuUkir": "kayu",
	"M_KayuCerah": "kayu_cerah",
	"M_BatuCandi": "batu",
	"M_BatuLumut": "batu_lumut",
	"M_PintuGelap": "pintu",
	"M_KainMerah": "kain_merah",
	"M_Terakota": "terakota",
	"M_BatangBambu": "bambu",
	"M_RuasBambu": "bambu",
	"M_DaunPohon": "daun_pohon",
	"M_DaunBambu": "daun_desa",
	"M_DaunPisang": "daun_pisang",
}

# Base, shade, surface response. Only applied to the two playable rigs.
const HERO_CEL := preload("res://assets/uji_kamera_miring/hero_cel.gdshader")
const HERO_LOOK := {
	"M_Kulit_Wira": ["#F2B27D", "#B16A4A", 0],
	"M_Rambut_Wira": ["#49302B", "#251923", 1],
	"M_Selempang_Kain": ["#FFF1D9", "#D5AF86", 4],
	"M_Wdihan_Indigo": ["#475E91", "#273456", 2],
	"M_Sabuk_Indigo": ["#394467", "#1E213D", 4],
	"M_Wadah_Bambu": ["#E3A14B", "#91522A", 5],
	"M_Kulit_Bahula": ["#EBA16B", "#A65B44", 0],
	"M_Rambut_Bahula": ["#422831", "#211822", 1],
	"M_Pita_Bahula": ["#F25636", "#A92B28", 4],
	"M_SabukDada_Bahula": ["#DD4636", "#94212A", 4],
	"M_Wdihan_Bahula": ["#4A415F", "#31263F", 2],
	"M_Sabuk_Bahula": ["#963932", "#64202A", 4],
	"M_Bilah_Logam": ["#ECEEE3", "#829BAC", 3],
	"M_Hulu_Kayu": ["#CA8140", "#7B4223", 5],
}

const PALETTE := {
	"M_Mata_Putih": ["#F6F1E8", "#D9D0C2", 0.10, true, 0.0],
	"M_Mata_Iris": ["#231815", "#1A110E", 0.10, true, 0.0],
	"tanah_hutan": ["#556B45", "#3C4F31", 0.12, false, 0.0],
	"tanah_desa": ["#8A8D55", "#6C7141", 0.12, false, 0.0],
	"jalan_desa": ["#BC9C6C", "#9A7C52", 0.12, false, 0.0],
	"jalan_hutan": ["#8D7957", "#6D5C40", 0.12, false, 0.0],
	"air_sungai": ["#356F7C", "#24505B", 0.15, true, 0.0],
	"tepi_sungai": ["#7D7563", "#5A5344", 0.15, false, 0.0],
	"dinding": ["#DEC28F", "#A68958", 0.20, false, 0.022],
	"dinding_balai": ["#E4C998", "#AC8F5E", 0.20, false, 0.022],
	"kayu": ["#6E4828", "#442B16", 0.22, false, 0.015],
	"kayu_cerah": ["#8C6038", "#5E3D20", 0.22, false, 0.014],
	"atap": ["#C67A38", "#874C1E", 0.20, false, 0.024],
	"atap_balai": ["#B55D28", "#7A3916", 0.20, false, 0.024],
	"pintu": ["#3B2416", "#25150C", 0.25, true, 0.0],
	"kain_merah": ["#B73828", "#7A2016", 0.22, false, 0.012],
	"terakota": ["#C96E35", "#8B431B", 0.20, false, 0.013],
	"batu": ["#9E988C", "#6C675E", 0.22, false, 0.018],
	"batu_lumut": ["#757B68", "#4E5444", 0.22, false, 0.020],
	"bambu": ["#6A8746", "#445A2B", 0.22, false, 0.014],
	"daun_pohon": ["#497239", "#2C4922", 0.22, false, 0.022],
	"daun_desa": ["#608944", "#3D5E2A", 0.22, false, 0.018],
	"daun_pisang": ["#729C44", "#4A6A28", 0.22, false, 0.014],
	"semak": ["#567A3A", "#355022", 0.22, false, 0.014],
	"api_obor": ["#F8C246", "#D97A24", 0.10, true, 0.0],
	"sarang": ["#7D5D3B", "#523B22", 0.22, false, 0.015],
	"kulit_warga": ["#D6A274", "#A0704C", 0.18, false, 0.014],
	"rambut_gelap": ["#2B201C", "#18110E", 0.24, false, 0.013],
	"rambut_uban": ["#8D867E", "#5E5852", 0.24, false, 0.013],
	"bahula_kain": ["#383442", "#201D27", 0.22, false, 0.015],
	"bahula_ikat": ["#B63B28", "#7A2116", 0.22, false, 0.012],
	"babi_badan": ["#5E3D2A", "#3B2316", 0.22, false, 0.018],
	"babi_gading": ["#EFE5CE", "#BFB398", 0.20, false, 0.008],
	"ular_badan": ["#3A7D3E", "#214D24", 0.20, false, 0.014],
	"ular_perut": ["#C4B96E", "#8D8346", 0.20, false, 0.0],
	"M_Babi_Bulu": ["#5F3C28", "#3B2216", 0.20, false, 0.017],
	"M_Babi_Surai": ["#2B1A13", "#180E0A", 0.24, false, 0.015],
	"M_Babi_Moncong": ["#916652", "#624133", 0.18, false, 0.011],
	"M_Babi_Kuku": ["#2A1F1A", "#17110E", 0.24, false, 0.010],
	"M_Babi_Gading": ["#F5EBD4", "#C2B69D", 0.18, false, 0.010],
	"M_Mata_Buas": ["#F8B42D", "#D68216", 0.10, true, 0.0],
	"M_Ular_Sisik": ["#367D3E", "#205027", 0.20, false, 0.014],
	"M_Ular_Belang": ["#1E4924", "#112C15", 0.22, false, 0.013],
	"M_Ular_Perut": ["#E4D57A", "#ABA054", 0.18, false, 0.012],
	"M_Mata_Ular": ["#F9D835", "#D19D18", 0.10, true, 0.0],
	"M_Lidah_Merah": ["#EB3A2C", "#A81E15", 0.10, true, 0.0],
	"M_DaunHerbal": ["#53883A", "#325822", 0.20, false, 0.013],
	"M_DaunToksik": ["#314E42", "#1B2E27", 0.20, false, 0.014],
	"M_BatangHerbal": ["#75583B", "#4B3622", 0.22, false, 0.011],
	"M_DuriKecubung": ["#69387A", "#3F1E4B", 0.20, false, 0.013],
}

const HERB_GLB_MAP := {
	"kunyit": "res://assets/stage1_3d/herbal/herbal_rimpang.glb",
	"temulawak": "res://assets/stage1_3d/herbal/herbal_rimpang.glb",
	"jahe_merah": "res://assets/stage1_3d/herbal/herbal_rimpang.glb",
	"kencur": "res://assets/stage1_3d/herbal/herbal_rimpang.glb",
	"serai_wangi": "res://assets/stage1_3d/herbal/herbal_rumput_tinggi.glb",
	"akar_alang_alang": "res://assets/stage1_3d/herbal/herbal_rumput_tinggi.glb",
	"bunga_melati": "res://assets/stage1_3d/herbal/herbal_bunga_semak.glb",
	"sambiloto": "res://assets/stage1_3d/herbal/herbal_bunga_semak.glb",
	"meniran": "res://assets/stage1_3d/herbal/herbal_bunga_semak.glb",
	"daun_sirih": "res://assets/stage1_3d/herbal/herbal_daun_jantung.glb",
	"pegagan": "res://assets/stage1_3d/herbal/herbal_daun_jantung.glb",
	"asam_jawa": "res://assets/stage1_3d/herbal/herbal_asam_jawa.glb",
	"biji_kecubung": "res://assets/stage1_3d/herbal/herbal_kecubung_toksik.glb",
}


func _init() -> void:
	toon_shader = load("res://assets/uji_kamera_miring/toon_tinta.gdshader") as Shader
	outline_shader = load("res://assets/uji_kamera_miring/outline_tinta.gdshader") as Shader
	hp_bar_shader = load("res://assets/uji_kamera_miring/hp_bar_3d.gdshader") as Shader
	grass_shader = load("res://assets/uji_kamera_miring/rumput_3d_tinta.gdshader") as Shader


func make_grass_3d_mat(is_forest: bool) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = grass_shader
	if is_forest:
		sm.set_shader_parameter("base_color", Color("#3E5B34"))
		sm.set_shader_parameter("tip_color", Color("#769D54"))
		sm.set_shader_parameter("shadow_tint", Color("#607080"))
		sm.set_shader_parameter("wind_strength", 0.068)
	else:
		sm.set_shader_parameter("base_color", Color("#6B773F"))
		sm.set_shader_parameter("tip_color", Color("#B0BC64"))
		sm.set_shader_parameter("shadow_tint", Color("#727B8B"))
		sm.set_shader_parameter("wind_strength", 0.075)
	return sm


func make_hp_bar_3d(y_height: float, bar_w: float = 1.24, bar_h: float = 0.21) -> Dictionary:
	var mi := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(bar_w, bar_h)
	mi.mesh = qm
	mi.position = Vector3(0.0, y_height, 0.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sm := ShaderMaterial.new()
	sm.shader = hp_bar_shader
	sm.set_shader_parameter("hp_ratio", 1.0)
	sm.set_shader_parameter("trail_ratio", 1.0)
	sm.set_shader_parameter("hit_flash", 0.0)
	sm.set_shader_parameter("bar_alpha", 1.0)
	mi.material_override = sm
	return {"node": mi, "mat": sm}


func collect_node_materials(node: Node, out: Array[ShaderMaterial] = []) -> Array[ShaderMaterial]:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.material_override is ShaderMaterial:
			out.append(mi.material_override as ShaderMaterial)
		if mi.mesh != null:
			for s_idx in range(mi.mesh.get_surface_count()):
				var sm := mi.get_surface_override_material(s_idx)
				if sm is ShaderMaterial:
					out.append(sm as ShaderMaterial)
	for c in node.get_children():
		collect_node_materials(c, out)
	return out


func set_materials_dissolve(mats: Array[ShaderMaterial], alpha: float) -> void:
	for sm in mats:
		if is_instance_valid(sm):
			sm.set_shader_parameter("dissolve_alpha", alpha)
			if sm.next_pass is ShaderMaterial:
				(sm.next_pass as ShaderMaterial).set_shader_parameter("dissolve_alpha", alpha)


func register_building(root: Node3D) -> void:
	# Static world bounds. Keep the cached village materials and other buildings opaque.
	if building_shader == null:
		building_shader = Shader.new()
		building_shader.code = "#define BUILDING_FADE\n" + toon_shader.code
	var copies := {}
	var bounds: Array[AABB] = []
	var mats: Array[ShaderMaterial] = []
	var slots: Array[Dictionary] = []
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null:
			continue
		bounds.append(mi.global_transform * mi.get_aabb())
		var override_all := mi.material_override != null
		for surface in range(1 if override_all else mi.mesh.get_surface_count()):
			var source := mi.get_active_material(surface) as ShaderMaterial
			if source == null:
				continue
			if not copies.has(source):
				var local := source.duplicate() as ShaderMaterial
				local.shader = building_shader
				local.next_pass = null
				copies[source] = local
				mats.append(local)
			slots.append({"mesh": mi, "surface": -1 if override_all else surface,
				"solid": source, "faded": copies[source]})
	if bounds.is_empty():
		return
	var box := bounds[0]
	for part in bounds:
		box = box.merge(part)
	buildings.append({"box": box, "parts": bounds, "mats": mats, "slots": slots, "alpha": 1.0})
	var base := make_contact_shadow(1.0, 0.46)
	base.scale = Vector3(box.size.x * 0.75, 1.0, box.size.z * 0.75)
	root.add_child(base)


func update_building_fades(camera: Camera3D, actor: Vector2, delta: float) -> void:
	if buildings.is_empty():
		return
	var feet := map_to_3d(actor, 0.18)
	var head := feet + Vector3.UP * 1.45
	var eye := camera.global_position
	var ortho := camera.projection == Camera3D.PROJECTION_ORTHOGONAL
	var offset := camera.global_basis.z * camera.far
	var low := feet + offset if ortho else eye
	var high := head + offset if ortho else eye
	for building in buildings:
		var box: AABB = building.box
		var target := 1.0
		if box.intersects_segment(feet, low) != null or box.intersects_segment(head, high) != null:
			for part: AABB in building.parts:
				if part.intersects_segment(feet, low) != null or part.intersects_segment(head, high) != null:
					target = 0.16
					break
		if building.alpha != target:
			var was_solid: bool = building.alpha == 1.0
			building.alpha = move_toward(building.alpha, target, delta * 4.0)
			# Return fully visible geometry to the opaque pass with its original ink.
			if was_solid != (building.alpha == 1.0):
				for slot in building.slots:
					var material: Material = slot.faded if was_solid else slot.solid
					if slot.surface < 0:
						slot.mesh.material_override = material
					else:
						slot.mesh.set_surface_override_material(slot.surface, material)
			for mat in building.mats:
				mat.set_shader_parameter("dissolve_alpha", building.alpha)


static func map_to_3d(pos_2d: Vector2, y_height: float = 0.0) -> Vector3:
	return Vector3(pos_2d.x * PX_TO_M, y_height, pos_2d.y * PX_TO_M)


func _load_env_tex(filename: String) -> Texture2D:
	if tex_cache.has(filename):
		return tex_cache[filename]
	var tex := load(TEX_BASE_DIR + filename) as Texture2D
	tex_cache[filename] = tex
	return tex


func get_mat(key: String, use_vcol_mask: bool = false) -> ShaderMaterial:
	var cache_key := key + ("_vm" if use_vcol_mask else "")
	if mat_cache.has(cache_key):
		return mat_cache[cache_key]
	if TEX_ENV_CONFIG.has(key):
		var tc: Array = TEX_ENV_CONFIG[key]
		var tex := _load_env_tex(String(tc[0]))
		if tex != null:
			var sm := _make_textured_toon_mat(
				tex,
				bool(tc[1]),
				tc[2] as Vector2,
				tc[3] as Vector2,
				Color(String(tc[4])),
				Color(String(tc[5])),
				float(tc[6]),
				bool(tc[7]),
				float(tc[8]),
				use_vcol_mask
			)
			if key in ["tanah_desa", "tanah_hutan", "jalan_desa", "jalan_hutan"]:
				_ground_light(sm, tc[0])
			elif key in ["atap", "atap_balai", "daun_pohon", "daun_desa", "daun_pisang", "batu", "batu_lumut", "kayu", "kayu_cerah"]:
				sm.set_shader_parameter("rim_strength", 0.18)
			mat_cache[cache_key] = sm
			return sm
	var cfg: Array = PALETTE.get(key, ["#CCCCCC", "#888888", 0.20, false, 0.015])
	var sm2 := _make_toon_mat(Color(cfg[0]), Color(cfg[1]), float(cfg[2]), bool(cfg[3]), float(cfg[4]), use_vcol_mask)
	mat_cache[cache_key] = sm2
	return sm2


func make_textured_ground_mat(tex_filename: String, tint_col: Color, uv_scale: Vector2 = Vector2(0.12, 0.12)) -> ShaderMaterial:
	var tex := _load_env_tex(tex_filename)
	if tex == null:
		return make_custom_toon_mat(tint_col, 0.25, 0.0)
	var mat := _make_textured_toon_mat(tex, true, uv_scale, Vector2.ZERO, tint_col, Color("#5D6674"), 0.12, false, 0.0, false)
	_ground_light(mat, tex_filename)
	return mat


func _ground_light(mat: ShaderMaterial, filename: String) -> void:
	if light_stage == 4:
		return
	if _canopy == null:
		var noise := FastNoiseLite.new()
		noise.seed = 834
		noise.frequency = 0.043
		noise.fractal_octaves = 4
		var tile := noise.get_seamless_image(256, 256)
		tile.generate_mipmaps()
		_canopy = ImageTexture.create_from_image(tile)
	var strength: float = [0.0, 0.22, 0.31, 0.20][light_stage]
	if "jalan" in filename or "batu" in filename:
		strength *= 0.48 if "desa" in filename else 0.68
	mat.set_shader_parameter("canopy", _canopy)
	mat.set_shader_parameter("sun_dapple_strength", strength)


func make_custom_toon_mat(lit_col: Color, shadow_darken: float = 0.30, outline_w: float = 0.014, unshaded: bool = false, use_vcol_mask: bool = false) -> ShaderMaterial:
	return _make_toon_mat(lit_col, lit_col.darkened(shadow_darken), 0.20, unshaded, outline_w, use_vcol_mask)


func _make_textured_toon_mat(
	tex: Texture2D,
	use_world_uv: bool,
	uv_sc: Vector2,
	uv_scr: Vector2,
	lit_tint: Color,
	sh_tint: Color,
	thr: float,
	unshaded: bool,
	outline_w: float,
	use_vcol_mask: bool
) -> ShaderMaterial:
	var sm := _make_toon_mat(lit_tint, lit_tint * sh_tint, thr, unshaded, outline_w, use_vcol_mask)
	sm.set_shader_parameter("use_texture", true)
	sm.set_shader_parameter("albedo_tex", tex)
	sm.set_shader_parameter("use_world_uv", use_world_uv)
	sm.set_shader_parameter("uv_scale", uv_sc)
	sm.set_shader_parameter("uv_scroll", uv_scr)
	sm.set_shader_parameter("tex_lit_tint", lit_tint)
	sm.set_shader_parameter("tex_shadow_tint", sh_tint)
	return sm


func _make_toon_mat(lit_col: Color, sh_col: Color, thr: float, unshaded: bool, outline_w: float, use_vcol_mask: bool) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = toon_shader
	sm.set_shader_parameter("lit_color", lit_col)
	sm.set_shader_parameter("shadow_color", sh_col)
	sm.set_shader_parameter("shadow_threshold", thr)
	sm.set_shader_parameter("shade_balance", [
		Vector3.ONE, Vector3(0.76, 0.90, 1.32), Vector3(0.68, 1.00, 1.26),
		Vector3(0.86, 0.83, 1.52), Vector3(0.77, 0.83, 1.13)
	][light_stage])
	sm.set_shader_parameter("shadow_softness", 0.095)
	sm.set_shader_parameter("is_unshaded", unshaded)
	if not unshaded and outline_w > 0.0001:
		sm.set_shader_parameter("rim_strength", 0.22)
	if outline_w > 0.0001 and outline_shader != null:
		var om := ShaderMaterial.new()
		om.shader = outline_shader
		om.set_shader_parameter("outline_color", Color("#231815"))
		om.set_shader_parameter("outline_width", outline_w)
		om.set_shader_parameter("use_vertex_color_mask", use_vcol_mask)
		om.set_meta("orig_w", outline_w)
		sm.next_pass = om
		outline_materials.append(om)
	return sm


func set_outlines_enabled(enabled: bool) -> void:
	for om in outline_materials:
		if is_instance_valid(om):
			om.set_shader_parameter("outline_width", om.get_meta("orig_w", 0.015) if enabled else 0.0)


# Wdihan has no UVs. Keep animation weights, normals, indices and the imported
# mesh intact. Generate cloth coordinates once in the rest pose, never per frame.
func _cloth_uv(mi: MeshInstance3D) -> void:
	var source := mi.mesh
	if source.get_surface_count() != 1 or source.get_blend_shape_count() != 0:
		return
	var arrays := source.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var coords := PackedVector2Array()
	coords.resize(vertices.size())
	var box := source.get_aabb()
	var center := box.get_center()
	for i in vertices.size():
		var v := vertices[i] - center
		coords[i] = Vector2(atan2(v.x, v.z) / TAU + 0.5, vertices[i].y - box.position.y)
	arrays[Mesh.ARRAY_TEX_UV] = coords
	var cloth := ArrayMesh.new()
	cloth.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	cloth.surface_set_material(0, source.surface_get_material(0))
	mi.mesh = cloth


func _hero_material(style: Array) -> ShaderMaterial:
	var lit := Color(style[0])
	var shade := Color(style[1])
	var width := 0.007 if style[2] in [0, 1, 2] else 0.005
	var mat := _make_toon_mat(lit, shade, 0.16, false, width, true)
	mat.shader = HERO_CEL
	mat.set_shader_parameter("lit_color", lit)
	mat.set_shader_parameter("shadow_color", shade)
	mat.set_shader_parameter("finish", style[2])
	var ink := mat.next_pass as ShaderMaterial
	ink.set_shader_parameter("outline_color", shade.lerp(Color("#241420"), 0.75))
	return mat


func apply_character_glb_materials(node: Node, hero := false) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for s_idx in range(mi.mesh.get_surface_count()):
				var orig := mi.get_active_material(s_idx)
				var mname := orig.resource_name if orig != null else ""
				if hero and HERO_LOOK.has(mname):
					var style: Array = HERO_LOOK[mname]
					if style[2] == 2:
						_cloth_uv(mi)
					mi.set_surface_override_material(s_idx, _hero_material(style))
					continue
				var cfg: Variant = null
				for k in PALETTE.keys():
					if mname.begins_with(k):
						cfg = PALETTE[k]
						break
				if cfg != null:
					var sm := _make_toon_mat(Color(cfg[0]), Color(cfg[1]), float(cfg[2]), bool(cfg[3]), float(cfg[4]), true)
					mi.set_surface_override_material(s_idx, sm)
				elif orig is StandardMaterial3D:
					var c := (orig as StandardMaterial3D).albedo_color
					var ow := 0.0 if mname.contains("Mata") else 0.014
					var sh_d := 0.28 if mname.contains("Kulit") else 0.34
					mi.set_surface_override_material(s_idx, make_custom_toon_mat(c, sh_d, ow, false, true))
	for child in node.get_children():
		apply_character_glb_materials(child, hero)


func apply_wira_glb_materials(node: Node) -> void:
	apply_character_glb_materials(node, true)


func apply_herb_glb_materials(node: Node, accent_col: Color, is_toxic: bool) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for s_idx in range(mi.mesh.get_surface_count()):
				var orig := mi.get_active_material(s_idx)
				var mname := orig.resource_name if orig != null else ""
				if mname.begins_with("M_AksenHerbal"):
					var col := accent_col.lightened(0.18) if is_toxic else accent_col.lightened(0.16)
					mi.set_surface_override_material(s_idx, make_custom_toon_mat(col, 0.24, 0.013, false, true))
				elif mname.begins_with("M_DaunToksik"):
					mi.set_surface_override_material(s_idx, get_mat("M_DaunToksik", true))
				elif mname.begins_with("M_DaunHerbal"):
					mi.set_surface_override_material(s_idx, get_mat("M_DaunHerbal", true))
				elif mname.begins_with("M_BatangHerbal"):
					mi.set_surface_override_material(s_idx, get_mat("M_BatangHerbal", true))
				elif mname.begins_with("M_DuriKecubung"):
					mi.set_surface_override_material(s_idx, get_mat("M_DuriKecubung", true))
				else:
					mi.set_surface_override_material(s_idx, get_mat("daun_desa", true))
	for child in node.get_children():
		apply_herb_glb_materials(child, accent_col, is_toxic)


func _find_anim_player_recursive(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for c in node.get_children():
		var f := _find_anim_player_recursive(c)
		if f != null:
			return f
	return null


func apply_env_glb_materials(node: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for s_idx in range(mi.mesh.get_surface_count()):
				var orig := mi.get_active_material(s_idx)
				var mname := orig.resource_name if orig != null else ""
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
		apply_env_glb_materials(child)


func extract_glb_mesh(glb_path: String, mesh_node_name: String) -> Mesh:
	var packed := load(glb_path) as PackedScene
	if packed == null:
		return null
	var inst := packed.instantiate()
	var found := _find_mesh_node_recursive(inst, mesh_node_name)
	var out_mesh: Mesh = null
	if found != null and found.mesh != null:
		out_mesh = found.mesh
	inst.free()
	return out_mesh


func _find_mesh_node_recursive(node: Node, target_name: String) -> MeshInstance3D:
	if node is MeshInstance3D and String(node.name).begins_with(target_name):
		return node as MeshInstance3D
	for c in node.get_children():
		var f := _find_mesh_node_recursive(c, target_name)
		if f != null:
			return f
	return null


func find_node_recursive(node: Node, target_name: String) -> Node3D:
	if node is Node3D and String(node.name).begins_with(target_name):
		return node as Node3D
	for c in node.get_children():
		var f := find_node_recursive(c, target_name)
		if f != null:
			return f
	return null


func build_river_ribbon_3d(left_pts: PackedVector2Array, right_pts: PackedVector2Array, y_height: float, mat: Material, node_name: String, expand_px: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var n := mini(left_pts.size(), right_pts.size())
	if n < 2:
		return mi
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(n - 1):
		var l0 := left_pts[i]
		var r0 := right_pts[i]
		var l1 := left_pts[i + 1]
		var r1 := right_pts[i + 1]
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
		_add_up_tri(st, a, b, c)
		_add_up_tri(st, a, c, d)
	mi.mesh = st.commit()
	mi.material_override = mat
	return mi


func _add_up_tri(st: SurfaceTool, p0: Vector3, p1: Vector3, p2: Vector3) -> void:
	# Di Godot 4 (right-handed, front-face CW), segitiga menghadap +Y memiliki cross(p1-p0, p2-p0).y < 0!
	if (p1 - p0).cross(p2 - p0).y > 0.0:
		var tmp := p1
		p1 = p2
		p2 = tmp
	st.set_normal(Vector3.UP)
	st.add_vertex(p0)
	st.set_normal(Vector3.UP)
	st.add_vertex(p1)
	st.set_normal(Vector3.UP)
	st.add_vertex(p2)


func build_polygon_mesh_3d(poly: PackedVector2Array, y_height: float, mat: Material, node_name: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if poly.size() < 3:
		return mi
	var indices := Geometry2D.triangulate_polygon(poly)
	if indices.is_empty():
		return mi
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for idx in indices:
		var p: Vector2 = poly[idx]
		st.set_normal(Vector3.UP)
		st.add_vertex(Vector3(p.x * PX_TO_M, y_height, p.y * PX_TO_M))
	mi.mesh = st.commit()
	mi.material_override = mat
	return mi


func _add_box(parent: Node3D, pos: Vector3, sz: Vector3, mat: Material, rot_y: float = 0.0, cast_sh: bool = true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := BoxMesh.new()
	m.size = sz
	mi.mesh = m
	mi.position = pos
	mi.rotation.y = rot_y
	mi.material_override = mat
	if not cast_sh:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _add_cyl(parent: Node3D, pos: Vector3, r_top: float, r_bot: float, h: float, mat: Material, segs: int = 16, cast_sh: bool = true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := CylinderMesh.new()
	m.top_radius = r_top
	m.bottom_radius = r_bot
	m.height = h
	m.radial_segments = segs
	mi.mesh = m
	mi.position = pos
	mi.material_override = mat
	if not cast_sh:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _add_sphere(parent: Node3D, pos: Vector3, rad: float, mat: Material, sc: Vector3 = Vector3.ONE, cast_sh: bool = true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := SphereMesh.new()
	m.radius = rad
	m.height = rad * 2.0
	m.radial_segments = 14
	m.rings = 8
	mi.mesh = m
	mi.position = pos
	mi.scale = sc
	mi.material_override = mat
	if not cast_sh:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


# Soft bounce on flat ground, with no extra shadow maps or dynamic lights.
func ground_glow(parent: Node3D, radius: float, tint: Color) -> void:
	var pool := make_contact_shadow(radius)
	var glow := pool.material_override as StandardMaterial3D
	glow.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	glow.albedo_color = tint
	parent.add_child(pool)


func make_contact_shadow(rad: float, alpha: float = 0.40) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var c := PlaneMesh.new()
	c.size = Vector2.ONE * rad * 2.6
	mi.mesh = c
	mi.position = Vector3(0.0, 0.022, 0.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var smat := StandardMaterial3D.new()
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if _falloff == null:
		_falloff = GradientTexture2D.new()
		_falloff.width = 64
		_falloff.height = 64
		_falloff.fill = GradientTexture2D.FILL_RADIAL
		_falloff.fill_from = Vector2(0.5, 0.5)
		_falloff.fill_to = Vector2(1, 0.5)
		_falloff.gradient = Gradient.new()
		_falloff.gradient.offsets = PackedFloat32Array([0, 0.32, 0.8, 1])
		_falloff.gradient.colors = PackedColorArray([Color.WHITE, Color(1,1,1,0.85), Color(1,1,1,0.1), Color(1,1,1,0)])
	smat.albedo_texture = _falloff
	smat.albedo_color = Color(0.08, 0.055, 0.12, alpha)
	mi.material_override = smat
	return mi


func make_ground_ring(rad: float, col: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = rad - 0.055
	t.outer_radius = rad
	t.rings = 24
	t.ring_segments = 8
	mi.mesh = t
	mi.position = Vector3(0.0, 0.032, 0.0)
	mi.scale = Vector3(1.0, 0.22, 1.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var smat := StandardMaterial3D.new()
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.albedo_color = col
	mi.material_override = smat
	return mi


func build_javanese_house(pos_3d: Vector3, size_m: Vector2, is_balai: bool = false) -> Node3D:
	var root := Node3D.new()
	root.position = pos_3d
	var glb_path := "res://assets/stage1_3d/lingkungan/balai_desa_jawa.glb" if is_balai else "res://assets/stage1_3d/lingkungan/rumah_limasan_jawa.glb"
	var packed := load(glb_path) as PackedScene
	if packed != null:
		var inst := packed.instantiate()
		inst.name = "ModelRumahGLB"
		# Sesuaikan skala tipis bila ukuran kolisi sedikit berbeda dari footprint dasar
		var base_sz := Vector2(4.77, 2.73) if is_balai else Vector2(4.09, 2.50)
		inst.scale = Vector3(size_m.x / base_sz.x, 1.0, size_m.y / base_sz.y)
		root.add_child(inst)
		apply_env_glb_materials(inst)
		return root

	# Fallback prosedural apabila GLB belum diimpor
	var w := size_m.x
	var d := size_m.y
	var wall_h := 2.45 if is_balai else 2.25
	var m_wall := get_mat("dinding_balai" if is_balai else "dinding")
	var m_roof := get_mat("atap_balai" if is_balai else "atap")
	var m_wood := get_mat("kayu")
	var m_stone := get_mat("batu")
	var m_door := get_mat("pintu")
	var m_red := get_mat("kain_merah")

	# Pondasi batu & tangga depan (+Z adalah Selatan / sisi menghadap kamera!)
	_add_box(root, Vector3(0.0, 0.16, 0.0), Vector3(w + 0.35, 0.32, d + 0.35), m_stone)
	_add_box(root, Vector3(0.25, 0.10, d * 0.5 + 0.36), Vector3(1.25, 0.20, 0.50), m_stone)
	# Dinding utama
	_add_box(root, Vector3(0.0, 0.32 + wall_h * 0.5, 0.0), Vector3(w, wall_h, d), m_wall)
	# 4 tiang sudut kayu
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_add_box(root, Vector3(sx * (w * 0.5 + 0.02), 0.32 + wall_h * 0.5, sz * (d * 0.5 + 0.02)), Vector3(0.16, wall_h + 0.05, 0.16), m_wood)
	# Pintu depan (+Z) + kain merah + jendela jeruji depan & samping timur (+X)
	_add_box(root, Vector3(0.25, 0.32 + 0.88, d * 0.5 + 0.03), Vector3(0.96, 1.76, 0.08), m_door, 0.0, false)
	_add_box(root, Vector3(0.25, 0.32 + 1.80, d * 0.5 + 0.05), Vector3(1.12, 0.12, 0.12), m_wood, 0.0, false)
	_add_box(root, Vector3(0.58, 0.32 + 1.12, d * 0.5 + 0.07), Vector3(0.24, 0.78, 0.04), m_red, 0.0, false)
	_add_box(root, Vector3(-w * 0.26, 0.32 + 1.08, d * 0.5 + 0.03), Vector3(0.78, 0.72, 0.08), m_door, 0.0, false)
	_add_box(root, Vector3(w * 0.5 + 0.03, 0.32 + 1.10, 0.0), Vector3(0.08, 0.72, 0.82), m_door, 0.0, false)
	# Kendi tanah liat di teras
	_add_cyl(root, Vector3(w * 0.34, 0.48, d * 0.5 + 0.24), 0.16, 0.19, 0.34, m_roof, 12)
	# Atap Limasan (prisma piramida 4 sisi diputar 45° + bubungan)
	var roof_h := 1.65 if is_balai else 1.48
	var roof_group := Node3D.new()
	roof_group.name = "AtapGroup"
	root.add_child(roof_group)
	var roof_mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.65
	cm.bottom_radius = maxf(w, d) * 0.88
	cm.height = roof_h
	cm.radial_segments = 4
	roof_mi.mesh = cm
	roof_mi.position = Vector3(0.0, 0.32 + wall_h + roof_h * 0.45, 0.0)
	roof_mi.rotation.y = deg_to_rad(45.0)
	roof_mi.scale = Vector3(w / maxf(w, d) * 1.05, 1.0, d / maxf(w, d) * 1.08)
	roof_mi.material_override = m_roof
	roof_group.add_child(roof_mi)
	_add_box(roof_group, Vector3(0.0, 0.32 + wall_h + roof_h * 0.94, 0.0), Vector3(w * 0.42, 0.20, 0.22), m_wood)
	return root


func build_well(pos_3d: Vector3) -> Node3D:
	var root := Node3D.new()
	root.position = pos_3d
	_add_cyl(root, Vector3(0.0, 0.36, 0.0), 0.82, 0.86, 0.72, get_mat("batu"), 20)
	_add_cyl(root, Vector3(0.0, 0.71, 0.0), 0.64, 0.64, 0.04, get_mat("air_sungai"), 20, false)
	for sx in [-0.82, 0.82]:
		_add_box(root, Vector3(sx, 1.02, 0.0), Vector3(0.13, 2.04, 0.13), get_mat("kayu"))
	_add_box(root, Vector3(0.0, 2.00, 0.0), Vector3(1.90, 0.15, 0.15), get_mat("kayu"))
	return root


func build_bridge(rect_2d: Rect2) -> Node3D:
	var root := Node3D.new()
	root.position = map_to_3d(rect_2d.get_center(), 0.0)
	var bw := rect_2d.size.x * PX_TO_M
	var bd := rect_2d.size.y * PX_TO_M
	# Balok induk bawah + landasan batu di kedua tepi sungai
	_add_box(root, Vector3(0.0, 0.06, -bd * 0.34), Vector3(bw + 0.65, 0.14, 0.18), get_mat("kayu"))
	_add_box(root, Vector3(0.0, 0.06, bd * 0.34), Vector3(bw + 0.65, 0.14, 0.18), get_mat("kayu"))
	for sx in [-bw * 0.52, bw * 0.52]:
		_add_box(root, Vector3(sx, 0.08, 0.0), Vector3(0.45, 0.18, bd + 0.35), get_mat("batu"))
	# 9 papan dek kayu melintang rapi (siluet jembatan kayu desa Jawa!)
	var n_planks := 9
	var plank_w := (bw + 0.35) / float(n_planks) - 0.04
	for k in range(n_planks):
		var px := lerpf(-bw * 0.48, bw * 0.48, float(k) / float(n_planks - 1))
		_add_box(root, Vector3(px, 0.15, 0.0), Vector3(plank_w, 0.10, bd + 0.08), get_mat("kayu_cerah"))
	# Pagar susuran kayu kiri-kanan jembatan
	for sz in [-bd * 0.47, bd * 0.47]:
		_add_box(root, Vector3(0.0, 0.64, sz), Vector3(bw + 0.45, 0.11, 0.11), get_mat("kayu"))
		for i in range(4):
			var px := lerpf(-bw * 0.46, bw * 0.46, float(i) / 3.0)
			_add_box(root, Vector3(px, 0.40, sz), Vector3(0.14, 0.68, 0.14), get_mat("kayu"))
	return root


func build_torch(pos_3d: Vector3, with_light: bool = true) -> Node3D:
	var root := Node3D.new()
	root.position = pos_3d
	_add_cyl(root, Vector3(0.0, 0.85, 0.0), 0.055, 0.065, 1.70, get_mat("bambu"), 8)
	_add_sphere(root, Vector3(0.0, 1.78, 0.0), 0.14, get_mat("api_obor"), Vector3(0.85, 1.35, 0.85), false)
	if with_light:
		var l := OmniLight3D.new()
		l.name = "TorchLight"
		l.position = Vector3(0.0, 1.92, 0.0)
		l.light_color = Color(1.0, 0.66, 0.26)
		l.light_energy = 1.25
		l.omni_range = 6.2
		l.omni_attenuation = 1.45
		root.add_child(l)
	return root


func build_village_gate(pos_3d: Vector3) -> Dictionary:
	var root := Node3D.new()
	root.position = pos_3d
	var packed := load("res://assets/stage1_3d/lingkungan/gerbang_desa_jawa.glb") as PackedScene
	if packed != null:
		var inst := packed.instantiate()
		root.add_child(inst)
		apply_env_glb_materials(inst)
	else:
		for sx in [-2.1, 2.1]:
			_add_box(root, Vector3(sx, 1.35, 0.0), Vector3(0.45, 2.70, 0.45), get_mat("kayu"))
			_add_box(root, Vector3(sx, 0.30, 0.0), Vector3(0.68, 0.60, 0.68), get_mat("batu"))
		_add_box(root, Vector3(0.0, 2.65, 0.0), Vector3(5.0, 0.28, 0.48), get_mat("kayu"))
		_add_box(root, Vector3(0.0, 2.95, 0.0), Vector3(5.4, 0.32, 0.95), get_mat("atap"))
	# Tabir kabut teluh ungu yang menutup gerbang bagi Tabib Wira sebelum 4/4 pasien sembuh
	var mist := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(3.75, 2.38, 0.32)
	mist.mesh = bm
	mist.position = Vector3(0.0, 1.24, 0.0)
	mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mmat := StandardMaterial3D.new()
	mmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mmat.albedo_color = Color(0.62, 0.26, 0.78, 0.48)
	mist.material_override = mmat
	root.add_child(mist)
	return {"root": root, "mist": mist, "mist_mat": mmat}


func build_north_gate(pos_3d: Vector3) -> Dictionary:
	var root := Node3D.new()
	root.position = pos_3d
	# Gapura Candi Bentar Jawa Timur Abad XI (GLB ukiran berundak + simbar + puncak ratna!)
	var packed := load("res://assets/stage1_3d/lingkungan/candi_bentar_jawa.glb") as PackedScene
	if packed != null:
		var inst := packed.instantiate()
		root.add_child(inst)
		apply_env_glb_materials(inst)
	else:
		for sx in [-2.35, 2.35]:
			_add_box(root, Vector3(sx, 0.55, 0.0), Vector3(1.50, 1.10, 1.30), get_mat("batu_lumut"))
			_add_box(root, Vector3(sx * 1.03, 1.65, 0.0), Vector3(1.18, 1.20, 1.05), get_mat("batu"))
			_add_box(root, Vector3(sx * 1.06, 2.65, 0.0), Vector3(0.86, 1.00, 0.80), get_mat("batu_lumut"))
			_add_box(root, Vector3(sx * 1.08, 3.35, 0.0), Vector3(0.54, 0.55, 0.54), get_mat("batu"))
	var veil := MeshInstance3D.new()
	var vm := BoxMesh.new()
	vm.size = Vector3(3.30, 3.10, 0.30)
	veil.mesh = vm
	veil.position = Vector3(0.0, 1.60, 0.0)
	veil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var vmat := StandardMaterial3D.new()
	vmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	vmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	vmat.albedo_color = Color(0.55, 0.20, 0.72, 0.50)
	veil.material_override = vmat
	root.add_child(veil)

	var lbl := Label3D.new()
	lbl.position = Vector3(0.0, 3.60, 0.0)
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.font_size = 38
	lbl.outline_size = 10
	lbl.modulate = Color(0.95, 0.78, 1.0)
	lbl.text = "GERBANG UTARA (TERKUNCI)"
	root.add_child(lbl)
	return {"root": root, "veil": veil, "veil_mat": vmat, "label": lbl}


func build_bahula_3d() -> Dictionary:
	var root := Node3D.new()
	var vis := Node3D.new()
	vis.name = "Body"
	root.add_child(vis)
	# Proporsi P1 tegap (~1.90 m, lebih bidang dari Wira)
	_add_cyl(vis, Vector3(-0.12, 0.42, 0.0), 0.095, 0.085, 0.84, get_mat("kulit_warga"), 10)
	_add_cyl(vis, Vector3(0.12, 0.42, 0.0), 0.095, 0.085, 0.84, get_mat("kulit_warga"), 10)
	_add_cyl(vis, Vector3(0.0, 0.74, 0.0), 0.23, 0.26, 0.62, get_mat("bahula_kain"), 14)
	_add_cyl(vis, Vector3(0.0, 1.28, 0.0), 0.24, 0.21, 0.52, get_mat("kulit_warga"), 14)
	# Sabuk dada merah menyilang (ciri khas Bahula)
	_add_box(vis, Vector3(0.0, 1.28, 0.0), Vector3(0.52, 0.11, 0.46), get_mat("bahula_ikat"), deg_to_rad(25.0))
	_add_box(vis, Vector3(0.0, 1.28, 0.0), Vector3(0.52, 0.11, 0.46), get_mat("bahula_ikat"), deg_to_rad(-25.0))
	# Lengan
	_add_cyl(vis, Vector3(-0.30, 1.20, 0.04), 0.075, 0.065, 0.58, get_mat("kulit_warga"), 10)
	_add_cyl(vis, Vector3(0.30, 1.20, 0.04), 0.075, 0.065, 0.58, get_mat("kulit_warga"), 10)
	# Bilah pendek di tangan kanan
	_add_box(vis, Vector3(-0.33, 0.94, 0.36), Vector3(0.07, 0.07, 0.64), get_mat("batu"))
	# Kepala + kuncir tinggi berikat pita merah
	_add_sphere(vis, Vector3(0.0, 1.70, 0.0), 0.155, get_mat("kulit_warga"))
	_add_sphere(vis, Vector3(0.0, 1.74, -0.02), 0.162, get_mat("rambut_gelap"))
	_add_cyl(vis, Vector3(0.0, 1.94, -0.04), 0.055, 0.065, 0.18, get_mat("rambut_gelap"), 10)
	_add_cyl(vis, Vector3(0.0, 1.87, -0.04), 0.072, 0.072, 0.04, get_mat("bahula_ikat"), 12)

	# Efek tebasan emas 3D di depan Bahula (+Z)
	var slash := MeshInstance3D.new()
	var sm := TorusMesh.new()
	sm.inner_radius = 0.70
	sm.outer_radius = 1.22
	sm.rings = 20
	sm.ring_segments = 6
	slash.mesh = sm
	slash.position = Vector3(0.0, 1.05, 0.55)
	slash.scale = Vector3(1.0, 0.18, 0.72)
	slash.visible = false
	slash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sl_mat := StandardMaterial3D.new()
	sl_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sl_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sl_mat.albedo_color = Color(1.0, 0.88, 0.32, 0.88)
	slash.material_override = sl_mat
	root.add_child(slash)

	root.add_child(make_contact_shadow(0.42))
	var ring := make_ground_ring(0.62, Color(0.95, 0.42, 0.24, 0.82))
	ring.visible = false
	root.add_child(ring)

	var lbl := Label3D.new()
	lbl.position = Vector3(0.0, 2.30, 0.0)
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.font_size = 30
	lbl.outline_size = 8
	lbl.text = "Mpu Bahula"
	root.add_child(lbl)

	return {"root": root, "body": vis, "slash": slash, "ring": ring, "label": lbl}


func build_patient_3d(patient_name: String, idx: int) -> Dictionary:
	var root := Node3D.new()
	var vis := Node3D.new()
	root.add_child(vis)
	var cloth_colors := [Color("#6B5340"), Color("#7A5260"), Color("#4B665D"), Color("#5B4E6E")]
	var m_cloth := make_custom_toon_mat(cloth_colors[idx % cloth_colors.size()], 0.32, 0.015)
	var is_elder := (idx == 0 or idx == 2)
	var m_hair := get_mat("rambut_uban" if is_elder else "rambut_gelap")
	var h_scale := 0.94 if (idx == 1 or idx == 2) else 1.0

	_add_cyl(vis, Vector3(0.0, 0.54 * h_scale, 0.0), 0.20, 0.23, 1.04 * h_scale, m_cloth, 14)
	_add_cyl(vis, Vector3(0.0, 1.22 * h_scale, 0.0), 0.18, 0.18, 0.44 * h_scale, get_mat("kulit_warga"), 14)
	_add_sphere(vis, Vector3(0.0, 1.58 * h_scale, 0.0), 0.148, get_mat("kulit_warga"))
	_add_sphere(vis, Vector3(0.0, 1.62 * h_scale, -0.025), 0.155, m_hair)
	root.add_child(make_contact_shadow(0.36))

	var aura := make_ground_ring(0.68, Color(0.76, 0.28, 0.85, 0.72))
	root.add_child(aura)

	var lbl := Label3D.new()
	lbl.position = Vector3(0.0, 2.25, 0.0)
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.font_size = 32
	lbl.outline_size = 8
	lbl.text = patient_name + "\n[SAKIT — Tekan E]"
	lbl.modulate = Color(1.0, 0.88, 0.62)
	root.add_child(lbl)

	return {"root": root, "body": vis, "aura": aura, "label": lbl}


func build_herb_3d(herb_name: String, flower_col: Color, is_toxic: bool, herb_id: String = "kunyit") -> Dictionary:
	var root := Node3D.new()
	var bush := Node3D.new()
	root.add_child(bush)
	var glb_path: String = String(HERB_GLB_MAP.get(herb_id, "res://assets/stage1_3d/herbal/herbal_rimpang.glb"))
	var packed := load(glb_path) as PackedScene
	if packed != null:
		var inst := packed.instantiate()
		var sc_h := 1.34 if herb_id in ["daun_sirih", "pegagan"] else 1.22
		inst.scale = Vector3(sc_h, sc_h, sc_h)
		bush.add_child(inst)
		apply_herb_glb_materials(inst, flower_col, is_toxic)
	else:
		var m_leaf := get_mat("daun_desa")
		var m_fl := make_custom_toon_mat(flower_col, 0.25, 0.010)
		for off in [Vector3(-0.24, 0.20, -0.10), Vector3(0.22, 0.18, 0.12), Vector3(0.0, 0.24, 0.0), Vector3(-0.12, 0.16, 0.20)]:
			_add_sphere(bush, off, 0.22, m_leaf, Vector3(1.15, 0.72, 1.15))
		for off in [Vector3(0.0, 0.40, 0.0), Vector3(0.16, 0.34, 0.10), Vector3(-0.16, 0.33, -0.08)]:
			_add_sphere(bush, off, 0.10, m_fl)
	root.add_child(make_contact_shadow(0.48, 0.30))

	# Cincin penanda lembut di dasar setiap herbal siap panen agar tidak pernah tersamar di rumput/bambu!
	var ready_ring := make_ground_ring(0.74 if is_toxic else 0.62, Color(0.86, 0.28, 0.96, 0.88) if is_toxic else Color(0.74, 0.96, 0.44, 0.66))
	root.add_child(ready_ring)
	var toxic_ring: MeshInstance3D = ready_ring if is_toxic else null

	var lbl := Label3D.new()
	lbl.position = Vector3(0.0, 1.24, 0.0)
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.font_size = 26
	lbl.outline_size = 7
	lbl.text = herb_name + (" [!TOKSIK]" if is_toxic else "")
	lbl.modulate = Color(0.95, 0.68, 1.0) if is_toxic else Color(0.86, 0.98, 0.78)
	root.add_child(lbl)
	return {"root": root, "bush": bush, "ready_ring": ready_ring, "toxic_ring": toxic_ring, "label": lbl}


func build_boar_3d() -> Dictionary:
	var root := Node3D.new()
	var vis := Node3D.new()
	root.add_child(vis)
	var anim: AnimationPlayer = null
	var anim_map: Dictionary = {}
	var packed := load("res://assets/stage1_3d/musuh/babi_hutan_p1.glb") as PackedScene
	if packed != null:
		var inst := packed.instantiate()
		inst.scale = Vector3(1.12, 1.12, 1.12)
		vis.add_child(inst)
		apply_character_glb_materials(inst)
		anim = _find_anim_player_recursive(inst)
		if anim != null:
			for aname in anim.get_animation_list():
				var ares := anim.get_animation(aname)
				var low := String(aname).to_lower()
				if ares != null:
					ares.loop_mode = Animation.LOOP_NONE if low.contains("tumbang") else Animation.LOOP_LINEAR
				for k in ["diam", "jalan", "ancang", "seruduk", "tumbang"]:
					if low.contains(k):
						anim_map[k] = aname
			if anim_map.has("diam"):
				anim.play(anim_map["diam"])
	else:
		var m_body := get_mat("babi_badan")
		var m_tusk := get_mat("babi_gading")
		_add_sphere(vis, Vector3(0.0, 0.56, 0.0), 0.42, m_body, Vector3(0.92, 0.85, 1.38))
		_add_box(vis, Vector3(0.0, 0.54, 0.52), Vector3(0.38, 0.34, 0.38), m_body)
		_add_cyl(vis, Vector3(-0.16, 0.46, 0.74), 0.025, 0.045, 0.22, m_tusk, 8)
		_add_cyl(vis, Vector3(0.16, 0.46, 0.74), 0.025, 0.045, 0.22, m_tusk, 8)
		for lx in [-0.22, 0.22]:
			for lz in [-0.30, 0.28]:
				_add_cyl(vis, Vector3(lx, 0.18, lz), 0.06, 0.05, 0.36, m_body, 8)
	var shadow_disc := make_contact_shadow(0.60)
	root.add_child(shadow_disc)
	var alert_ring := make_ground_ring(0.92, Color(1.0, 0.24, 0.16, 0.90))
	alert_ring.visible = false
	root.add_child(alert_ring)

	var hp_bar := make_hp_bar_3d(1.48, 1.30, 0.22)
	root.add_child(hp_bar["node"])

	var lbl := Label3D.new()
	lbl.position = Vector3(0.0, 1.78, 0.0)
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.font_size = 25
	lbl.outline_size = 7
	lbl.modulate = Color(1.0, 0.68, 0.56)
	lbl.text = "Babi Hutan"
	root.add_child(lbl)
	return {
		"root": root,
		"body": vis,
		"anim": anim,
		"anim_map": anim_map,
		"cur_anim": "diam",
		"alert_ring": alert_ring,
		"shadow_disc": shadow_disc,
		"hp_bar": hp_bar["node"],
		"hp_bar_mat": hp_bar["mat"],
		"mats": collect_node_materials(vis),
		"label": lbl,
	}


func build_snake_3d() -> Dictionary:
	var root := Node3D.new()
	var vis := Node3D.new()
	root.add_child(vis)
	var anim: AnimationPlayer = null
	var anim_map: Dictionary = {}
	var packed := load("res://assets/stage1_3d/musuh/ular_berbisa_p1.glb") as PackedScene
	if packed != null:
		var inst := packed.instantiate()
		inst.scale = Vector3(1.15, 1.15, 1.15)
		vis.add_child(inst)
		apply_character_glb_materials(inst)
		anim = _find_anim_player_recursive(inst)
		if anim != null:
			for aname in anim.get_animation_list():
				var ares := anim.get_animation(aname)
				var low := String(aname).to_lower()
				if ares != null:
					ares.loop_mode = Animation.LOOP_NONE if low.contains("tumbang") else Animation.LOOP_LINEAR
				for k in ["diam", "melata", "patuk", "tumbang"]:
					if low.contains(k):
						anim_map[k] = aname
			if anim_map.has("diam"):
				anim.play(anim_map["diam"])
	else:
		var m_sn := get_mat("ular_badan")
		_add_cyl(vis, Vector3(0.0, 0.14, -0.08), 0.34, 0.38, 0.22, m_sn, 14)
		_add_cyl(vis, Vector3(0.0, 0.36, 0.14), 0.12, 0.16, 0.38, m_sn, 12)
		_add_sphere(vis, Vector3(0.0, 0.58, 0.26), 0.15, m_sn, Vector3(1.15, 0.75, 1.35))
	var shadow_disc := make_contact_shadow(0.46)
	root.add_child(shadow_disc)

	var hp_bar := make_hp_bar_3d(1.18, 1.12, 0.20)
	root.add_child(hp_bar["node"])

	var lbl := Label3D.new()
	lbl.position = Vector3(0.0, 1.46, 0.0)
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.font_size = 24
	lbl.outline_size = 7
	lbl.modulate = Color(0.75, 1.0, 0.58)
	lbl.text = "Ular Berbisa"
	root.add_child(lbl)
	return {
		"root": root,
		"body": vis,
		"anim": anim,
		"anim_map": anim_map,
		"cur_anim": "diam",
		"shadow_disc": shadow_disc,
		"hp_bar": hp_bar["node"],
		"hp_bar_mat": hp_bar["mat"],
		"mats": collect_node_materials(vis),
		"label": lbl,
	}
