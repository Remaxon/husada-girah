extends RefCounted
## Coordinates are tied to herb IDs, independent of sorting and filtering.
const SHEETS := [
	preload("res://assets/stage1_3d/ui/lontar_menu/plate_0.png"),
	preload("res://assets/stage1_3d/ui/lontar_menu/plate_1.png"),
	preload("res://assets/stage1_3d/ui/lontar_menu/plate_2.png"),
	preload("res://assets/stage1_3d/ui/lontar_menu/plate_3.png"),
]
const IDS := [
	"jahe_merah", "kunyit", "temulawak", "kencur", "lengkuas",
	"temu_kunci", "temu_ireng", "lempuyang", "bangle", "temu_putih",
	"daun_sirih", "sambiloto", "meniran", "daun_jambu_biji", "daun_salam",
	"daun_kelor", "pegagan", "kumis_kucing", "daun_saga", "daun_bidara",
	"akar_alang_alang", "kayu_manis", "kayu_secang", "brotowali", "pasak_bumi",
	"kulit_pule", "kayu_cendana", "serai_wangi", "adas_manis", "ketumbar",
	"cengkeh", "kapulaga", "lada_hitam", "biji_pala", "asam_jawa",
	"jeruk_nipis", "bunga_melati", "bunga_kenanga", "biji_kecubung", "bunga_wijayakusuma",
]


static func specimen(id: String) -> AtlasTexture:
	var index := IDS.find(id)
	assert(index >= 0, id)
	var tile := AtlasTexture.new()
	tile.atlas = SHEETS[floori(index/10.0)]
	var cell := index % 10
	var x := cell % 5
	var y := floori(cell/5.0)
	var cuts := [0,396,792,1189,1586,1983]
	if index < 5:
		cuts = [0,393,790,1168,1579,1983]
	var split := 382 if index < 10 else 393
	tile.region = Rect2(cuts[x],0 if y == 0 else split,cuts[x+1]-cuts[x],split if y == 0 else 793-split)
	tile.filter_clip = true
	return tile
