extends RefCounted
class_name HerbSpecimen3D
## Membangun spesimen botani 2.5D yang 100% identik dengan ilustrasi Buku Lontar (`HerbalPlates.gd`).

const Plates = preload("res://scripts/ui/HerbalPlates.gd")
const SPECIMEN_SHADER: Shader = preload("res://scripts/stage3d/HerbSpecimen3D.gdshader")
const SHEETS: Array[Texture2D] = [
	preload("res://assets/stage1_3d/herbal/lontar_herbs_3d_0.png"),
	preload("res://assets/stage1_3d/herbal/lontar_herbs_3d_1.png"),
	preload("res://assets/stage1_3d/herbal/lontar_herbs_3d_2.png"),
	preload("res://assets/stage1_3d/herbal/lontar_herbs_3d_3.png"),
]

const STAGE_TINTS := {
	1: Vector3(1.02, 1.00, 0.94),  # Siang hangat Desa Girah
	2: Vector3(0.95, 1.00, 0.96),  # Hutan lembap Sendang
	3: Vector3(0.96, 0.91, 0.95),  # Senja keemasan-ungu Pedepokan Girah
	4: Vector3(0.90, 0.88, 0.98),  # Gua vulkanik Altar Dewi Durga
}

const MOUND_COLORS := {
	1: Color("#5A4A31"),
	2: Color("#3F4D34"),
	3: Color("#4B3B38"),
	4: Color("#3C334C"),
}


static func get_cell_info(herb_id: String) -> Dictionary:
	var idx: int = Plates.IDS.find(herb_id)
	if idx < 0:
		push_warning("HerbSpecimen3D: herb_id '%s' tidak ditemukan di HerbalPlates.IDS, fallback ke kunyit." % herb_id)
		idx = 1
	var local_idx: int = idx % 10
	return {
		"index": idx,
		"sheet": int(idx / 10),
		"col": local_idx % 5,
		"row": int(local_idx / 5),
	}


static func build_specimen(
	herb_id: String,
	stage_num: int,
	is_toxic: bool,
	is_sacred: bool = false,
	is_wijaya: bool = false
) -> Dictionary:
	var info: Dictionary = get_cell_info(herb_id)
	var sheet_idx: int = int(info["sheet"])
	var cell_col: int = int(info["col"])
	var cell_row: int = int(info["row"])

	var q_size: float = 1.10
	if is_wijaya:
		q_size = 1.24
	elif is_toxic:
		q_size = 1.20
	elif is_sacred:
		q_size = 1.14

	var qm := QuadMesh.new()
	qm.size = Vector2(q_size, q_size)
	qm.center_offset = Vector3(0.0, q_size * 0.5 - 0.04, 0.0)

	var mat := ShaderMaterial.new()
	mat.shader = SPECIMEN_SHADER
	mat.set_shader_parameter("atlas_tex", SHEETS[sheet_idx])
	mat.set_shader_parameter("cell_col", float(cell_col))
	mat.set_shader_parameter("cell_row", float(cell_row))
	mat.set_shader_parameter("tilt_to_camera", 0.45)
	mat.set_shader_parameter("sway_phase", fmod(float(int(info["index"])) * 1.73, TAU))
	mat.set_shader_parameter("sway_amp", 0.032)
	mat.set_shader_parameter("stage_tint", STAGE_TINTS.get(stage_num, Vector3.ONE))
	mat.set_shader_parameter("harvested_dim", 0.0)

	if is_wijaya:
		mat.set_shader_parameter("accent_glow", Vector3(0.20, 0.17, 0.06))
		mat.set_shader_parameter("accent_pulse_speed", 2.6)
	elif is_toxic:
		mat.set_shader_parameter("accent_glow", Vector3(0.24, 0.05, 0.34))
		mat.set_shader_parameter("accent_pulse_speed", 3.2)
	else:
		mat.set_shader_parameter("accent_glow", Vector3.ZERO)
		mat.set_shader_parameter("accent_pulse_speed", 0.0)

	var specimen_mesh := MeshInstance3D.new()
	specimen_mesh.name = "Specimen_" + herb_id
	specimen_mesh.mesh = qm
	specimen_mesh.material_override = mat
	specimen_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# Gundukan tanah / lumut tipis yang tetap menempel di dasar saat tanaman dipetik
	var mound := MeshInstance3D.new()
	mound.name = "GundukanHerbal"
	var cm := CylinderMesh.new()
	cm.top_radius = 0.24 if not is_wijaya else 0.27
	cm.bottom_radius = 0.34 if not is_wijaya else 0.38
	cm.height = 0.06
	cm.radial_segments = 8
	mound.mesh = cm
	mound.position = Vector3(0.0, 0.025, 0.0)
	mound.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mound_mat := StandardMaterial3D.new()
	mound_mat.albedo_color = MOUND_COLORS.get(stage_num, Color("#5A4A31"))
	mound_mat.roughness = 1.0
	mound_mat.metallic = 0.0
	mound.material_override = mound_mat

	return {
		"specimen_mesh": specimen_mesh,
		"specimen_mat": mat,
		"mound": mound,
		"cell_info": info,
	}


static func sync_state(entry: Dictionary, ready_h: bool, elapsed: float = 0.0) -> void:
	var bush := entry.get("bush", null) as Node3D
	if bush != null:
		if bool(entry.get("is_wijaya", false)) and ready_h:
			var pulse := 1.0 + 0.05 * sin(elapsed * 3.4 + float(entry.get("phase", 0.0)))
			bush.scale = Vector3(pulse, pulse, pulse)
		elif ready_h:
			bush.scale = Vector3.ONE
		else:
			bush.scale = Vector3(0.42, 0.42, 0.42)
	var mat := entry.get("specimen_mat", null) as ShaderMaterial
	if mat != null:
		mat.set_shader_parameter("harvested_dim", 0.0 if ready_h else 1.0)
