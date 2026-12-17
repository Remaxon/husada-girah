extends Control
const WIRA_PORTRAIT = preload("res://assets/stage01/girah/ui/potret_wira.svg")
const BAHULA_PORTRAIT = preload("res://assets/stage01/girah/ui/potret_bahula.svg")
const RATNA_PORTRAIT = preload("res://assets/stage01/girah/ui/potret_ratna.svg")
const RATNA_PORTRAIT_3D = preload("res://assets/stage3_3d/ui/potret_ratna_p1.png")
const BHARADA_PORTRAIT_3D = preload("res://assets/stage4_3d/ui/potret_bharada_p1.png")
const CALON_ARANG_PORTRAIT_3D = preload("res://assets/stage4_3d/ui/potret_calon_arang_p1.png")

var use_lontar_portrait := false
var custom_portraits: Dictionary = {}
## CharacterPortraitControl — Menggambar potret bergaya 2D Pixel Art (Tabib Wira, Mpu Bahula, Ratna Manggali)
## menggunakan blok piksel diskrit pada canvas kontrol tanpa ketergantungan tekstur eksternal.

@export_enum("tabib", "bahula", "ratna", "bharada", "calon_arang", "airlangga") var portrait_id: String = "tabib":
	set(value):
		portrait_id = value
		queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _px(col: Color, gx: float, gy: float, gw: float, gh: float, grid: float = 16.0) -> void:
	var cw: float = size.x / grid
	var ch: float = size.y / grid
	draw_rect(Rect2(gx * cw, gy * ch, gw * cw, gh * ch), col, true)


func _draw() -> void:
	if size.x <= 4.0 or size.y <= 4.0:
		return

	if custom_portraits.has(portrait_id) and custom_portraits[portrait_id] is Texture2D:
		draw_texture_rect(custom_portraits[portrait_id] as Texture2D, Rect2(Vector2.ZERO, size), false)
		draw_rect(Rect2(Vector2.ZERO, size), Color("#8a7352"), false, 2.0)
		return

	if portrait_id == "ratna" and RATNA_PORTRAIT_3D != null:
		draw_texture_rect(RATNA_PORTRAIT_3D, Rect2(Vector2.ZERO, size), false)
		draw_rect(Rect2(Vector2.ZERO, size), Color("#d8b658"), false, 2.0)
		return
	elif portrait_id == "bharada" and BHARADA_PORTRAIT_3D != null:
		draw_texture_rect(BHARADA_PORTRAIT_3D, Rect2(Vector2.ZERO, size), false)
		draw_rect(Rect2(Vector2.ZERO, size), Color("#d4b464"), false, 2.0)
		return
	elif portrait_id == "calon_arang" and CALON_ARANG_PORTRAIT_3D != null:
		draw_texture_rect(CALON_ARANG_PORTRAIT_3D, Rect2(Vector2.ZERO, size), false)
		draw_rect(Rect2(Vector2.ZERO, size), Color("#d86ca4"), false, 2.0)
		return

	if use_lontar_portrait and portrait_id in ["tabib", "bahula", "ratna"]:
		var art: Texture2D = WIRA_PORTRAIT
		if portrait_id == "bahula":
			art = BAHULA_PORTRAIT
		elif portrait_id == "ratna":
			art = RATNA_PORTRAIT
		draw_texture_rect(art, Rect2(Vector2.ZERO, size), false)
		return

	var bg: Color = Color(0.11, 0.24, 0.14)
	var border: Color = Color(0.45, 0.85, 0.5)
	if portrait_id == "bahula":
		bg = Color(0.28, 0.10, 0.09)
		border = Color(0.95, 0.52, 0.28)
	elif portrait_id == "ratna":
		bg = Color(0.16, 0.14, 0.28)
		border = Color(0.92, 0.78, 0.30)
	elif portrait_id == "bharada":
		bg = Color(0.18, 0.20, 0.14)
		border = Color(0.96, 0.88, 0.42)
	elif portrait_id == "calon_arang":
		bg = Color(0.24, 0.08, 0.18)
		border = Color(0.88, 0.34, 0.82)
	elif portrait_id == "airlangga":
		bg = Color(0.24, 0.17, 0.09)
		border = Color(0.98, 0.84, 0.26)

	# Bingkai luar pixel-style
	draw_rect(Rect2(Vector2.ZERO, size), bg, true)
	# Aksen piksel sudut kabut/motif latar
	_px(bg.lightened(0.12), 1, 1, 3, 2)
	_px(bg.lightened(0.12), 12, 2, 3, 2)
	_px(bg.darkened(0.18), 1, 13, 14, 2)

	match portrait_id:
		"tabib":
			_draw_tabib()
		"bahula":
			_draw_bahula()
		"ratna":
			_draw_ratna()
		"bharada":
			_draw_bharada()
		"calon_arang":
			_draw_calon_arang()
		"airlangga":
			_draw_airlangga()

	draw_rect(Rect2(Vector2.ZERO, size), border, false, 2.5)


func _draw_tabib() -> void:
	var hair: Color = Color(0.16, 0.11, 0.08)
	var iket: Color = Color(0.32, 0.20, 0.11)
	var iket_trim: Color = Color(0.88, 0.68, 0.16)
	var skin: Color = Color(0.94, 0.82, 0.68)
	var skin_sh: Color = Color(0.84, 0.70, 0.54)
	var robe: Color = Color(0.22, 0.50, 0.27)
	var robe_sh: Color = Color(0.15, 0.36, 0.19)
	var sash: Color = Color(0.90, 0.72, 0.18)
	var eye: Color = Color(0.12, 0.09, 0.07)

	# Bahu & jubah hijau tabib
	_px(robe_sh, 2, 11, 12, 5)
	_px(robe, 3, 11, 10, 5)
	_px(sash, 6, 11, 4, 5)
	# Leher & wajah
	_px(skin_sh, 6, 9, 4, 2)
	_px(skin, 4, 4, 8, 6)
	_px(skin_sh, 4, 9, 8, 1)
	# Iket kepala coklat & hiasan emas
	_px(iket, 3, 2, 10, 3)
	_px(iket_trim, 4, 4, 8, 1)
	_px(hair, 3, 5, 1, 3)
	_px(hair, 12, 5, 1, 3)
	# Mata tenang & senyum
	_px(eye, 5, 6, 1.5, 1.5)
	_px(eye, 9.5, 6, 1.5, 1.5)
	_px(skin_sh, 7, 8, 2, 1)


func _draw_bahula() -> void:
	var hair: Color = Color(0.14, 0.09, 0.08)
	var headband: Color = Color(0.92, 0.72, 0.16)
	var headband_sh: Color = Color(0.68, 0.45, 0.08)
	var skin: Color = Color(0.91, 0.78, 0.63)
	var skin_sh: Color = Color(0.79, 0.64, 0.48)
	var armor: Color = Color(0.70, 0.22, 0.17)
	var gold: Color = Color(0.92, 0.72, 0.18)
	var eye: Color = Color(0.10, 0.06, 0.06)

	# Bahu zirah merah bata & ornamen emas
	_px(armor, 2, 11, 12, 5)
	_px(gold, 2, 11, 3, 2)
	_px(gold, 11, 11, 3, 2)
	_px(gold, 5, 12, 6, 1)
	# Leher & wajah tegas
	_px(skin_sh, 6, 9, 4, 2)
	_px(skin, 4, 4, 8, 6)
	# Rambut & ikat dahi pejuang
	_px(hair, 4, 2, 8, 2)
	_px(hair, 3, 4, 1, 4)
	_px(hair, 12, 4, 1, 4)
	_px(headband, 3, 3, 10, 1.5)
	_px(headband_sh, 7, 2.5, 2, 2)
	# Alis tajam & mata
	_px(eye, 5, 5.4, 2, 0.8)
	_px(eye, 9, 5.4, 2, 0.8)
	_px(eye, 5, 6.4, 1.5, 1.5)
	_px(eye, 9.5, 6.4, 1.5, 1.5)
	_px(skin_sh, 6.5, 8.2, 3, 0.8)


func _draw_ratna() -> void:
	var hair: Color = Color(0.10, 0.08, 0.12)
	var skin: Color = Color(0.96, 0.86, 0.76)
	var skin_sh: Color = Color(0.86, 0.74, 0.64)
	var kebaya: Color = Color(0.15, 0.45, 0.48)
	var kebaya_sh: Color = Color(0.10, 0.31, 0.35)
	var selendang: Color = Color(0.94, 0.76, 0.22)
	var melati: Color = Color(0.98, 0.98, 0.95)
	var eye: Color = Color(0.12, 0.08, 0.12)

	# Kebaya hijau-teal & selendang emas
	_px(kebaya_sh, 2, 11, 12, 5)
	_px(kebaya, 3, 11, 10, 5)
	_px(selendang, 2, 11, 4, 5)
	_px(selendang, 6, 13, 3, 3)
	# Leher & wajah halus
	_px(skin_sh, 6.5, 9.5, 3, 1.5)
	_px(skin, 4.5, 4.5, 7, 5.5)
	# Sanggul klasik & ronce melati emas
	_px(hair, 5, 1.5, 6, 2)
	_px(hair, 3.5, 3, 9, 2)
	_px(hair, 3.5, 5, 1, 3.5)
	_px(hair, 11.5, 5, 1, 3.5)
	_px(selendang, 6, 1, 4, 1)
	_px(melati, 11, 2.5, 1.5, 2)
	# Mata ekspresif
	_px(eye, 5.5, 6.5, 1.3, 1.4)
	_px(eye, 9.2, 6.5, 1.3, 1.4)
	_px(Color(0.86, 0.48, 0.50), 7, 8.6, 2, 0.8)


func _draw_bharada() -> void:
	var white_hair: Color = Color(0.88, 0.88, 0.86)
	var cloth: Color = Color(0.92, 0.90, 0.82)
	var sash: Color = Color(0.88, 0.68, 0.16)
	var skin: Color = Color(0.90, 0.78, 0.64)
	var eye: Color = Color(0.14, 0.12, 0.10)

	_px(cloth, 2, 11, 12, 5)
	_px(sash, 3, 11, 4, 5)
	_px(skin, 4.5, 4.5, 7, 5.5)
	_px(white_hair, 3.5, 2, 9, 3)
	_px(white_hair, 3.5, 5, 1, 3)
	_px(white_hair, 11.5, 5, 1, 3)
	_px(white_hair, 6, 8.8, 4, 2.2)
	_px(eye, 5.5, 6.3, 1.4, 1.3)
	_px(eye, 9.1, 6.3, 1.4, 1.3)


func _draw_calon_arang() -> void:
	var hair: Color = Color(0.14, 0.05, 0.12)
	var robe: Color = Color(0.45, 0.09, 0.24)
	var trim: Color = Color(0.86, 0.55, 0.14)
	var skin: Color = Color(0.88, 0.76, 0.68)
	var eye: Color = Color(1.0, 0.26, 0.26)

	_px(robe, 2, 11, 12, 5)
	_px(trim, 6, 11, 4, 5)
	_px(hair, 2, 2, 12, 8)
	_px(skin, 4.5, 4.5, 7, 5.5)
	_px(trim, 6, 1.5, 4, 1.2)
	_px(eye, 5.4, 6.2, 1.5, 1.4)
	_px(eye, 9.1, 6.2, 1.5, 1.4)


func _draw_airlangga() -> void:
	var crown: Color = Color(0.96, 0.80, 0.20)
	var robe: Color = Color(0.62, 0.36, 0.12)
	var skin: Color = Color(0.92, 0.80, 0.65)
	var eye: Color = Color(0.12, 0.09, 0.07)

	_px(robe, 2, 11, 12, 5)
	_px(crown, 4, 11, 8, 2)
	_px(skin, 4.5, 4.8, 7, 5.2)
	_px(crown, 3.5, 2, 9, 2.8)
	_px(Color(0.28, 0.86, 0.52), 7.2, 2.6, 1.6, 1.4)
	_px(eye, 5.5, 6.5, 1.4, 1.4)
	_px(eye, 9.1, 6.5, 1.4, 1.4)
