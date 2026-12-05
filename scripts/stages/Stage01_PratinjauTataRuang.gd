extends "res://scripts/stages/Stage01_DesaGirah.gd"

const RUMAH := preload("res://assets/preview/girah/rumah.svg")
const RUMAH_TEDUH := preload("res://assets/stage01/girah/lingkungan/rumah_teduh.svg")
const LOS := preload("res://assets/stage01/girah/lingkungan/los_desa.svg")
const SUMUR := preload("res://assets/stage01/girah/lingkungan/sumur_desa.svg")
const BEDENG := preload("res://assets/preview/girah/kebun_obat.svg")
const PELITA := preload("res://assets/preview/girah/pelita.svg")
const BAMBU := preload("res://assets/stage01/girah/lingkungan/bambu.svg")
const POHON := preload("res://assets/stage01/girah/lingkungan/pohon.svg")
const SEMAK := preload("res://assets/stage01/girah/lingkungan/semak.svg")
const ZOOMS := [1.0, 1.15, 1.22]
var _zoom_index := 1
const RUMAH_TAMBAHAN := [
	Vector2(920, 3110), Vector2(1015, 3250), Vector2(2140, 3260),
	Vector2(2380, 3410), Vector2(810, 3750), Vector2(2220, 3910),
]

@onready var _props: Node2D = $Entities/LingkunganGirah
var _house_footprints: Array[Rect2] = []


func _ready() -> void:
	super._ready()
	_fill_village()
	_fill_forest()
	game_hud._minimap_control.house_rects.append_array(_house_footprints)
	proxy_camera.zoom = Vector2.ONE * ZOOMS[_zoom_index]


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_F7:
		_zoom_index = (_zoom_index + 1) % ZOOMS.size()
		proxy_camera.zoom = Vector2.ONE * ZOOMS[_zoom_index]
		get_viewport().set_input_as_handled()
		return
	super._input(event)


func _fill_village() -> void:
	for i in RUMAH_TAMBAHAN.size():
		var foot: Vector2 = RUMAH_TAMBAHAN[i]
		var art := RUMAH_TEDUH if i % 2 == 0 else RUMAH
		_place("RumahTambahan%d" % (i + 1), art, foot, Vector2(-115, -182), 0.77, Vector2(130, 74))
		_house_footprints.append(Rect2(foot - Vector2(65, 74), Vector2(130, 74)))
		if i % 2 == 0:
			_place("PelitaRumah%d" % (i + 1), PELITA, foot + Vector2(96, 8), Vector2(-77, -120), 0.74)

	_place("LosJamu", LOS, Vector2(1455, 3810), Vector2(-84, -98), 0.92, Vector2(105, 47))
	_place("LosHasilKebun", LOS, Vector2(1310, 3715), Vector2(-84, -98), 0.9, Vector2(105, 47))
	_place("SumurBersama", SUMUR, Vector2(1490, 3488), Vector2(-47, -69), 1.0, Vector2(66, 35))
	_place("PelitaLos", PELITA, Vector2(1375, 3735), Vector2(-77, -120), 0.78)

	for i in 6:
		var origin := Vector2(2072 + i % 3 * 84, 3570 + floori(i / 3.0) * 66)
		_place("BedengTambahan%d" % (i + 1), BEDENG, origin, Vector2.ZERO, 0.67)
	_place("PohonSumur", POHON, Vector2(1380, 3410), Vector2(-76, -129), 0.86)


func _fill_forest() -> void:
	# Rumpun bertingkat menyisakan bukaan di jalan, di titik panen, dan pada kedua jembatan.
	var anchors := [
		Vector2(250, 1835), Vector2(745, 2215), Vector2(1130, 1780),
		Vector2(1320, 2482), Vector2(1840, 2320), Vector2(2095, 1800),
		Vector2(2255, 1675), Vector2(2740, 1950), Vector2(2940, 2350),
		Vector2(1210, 795), Vector2(300, 640), Vector2(1940, 550),
		Vector2(2690, 890), Vector2(1900, 1350), Vector2(1190, 1240),
	]
	for i in anchors.size():
		var origin: Vector2 = anchors[i]
		var tall := BAMBU if i % 3 != 0 else POHON
		var pivot := Vector2(-59, -109) if tall == BAMBU else Vector2(-76, -129)
		_place("Tajuk%d" % i, tall, origin, pivot, 0.92)
		_place("TajukSamping%d" % i, tall, origin + Vector2(95, 34), pivot, 0.74)
		_place("SemakKiri%d" % i, SEMAK, origin + Vector2(-49, 19), Vector2(-50, -42), 0.72)
		_place("SemakDepan%d" % i, SEMAK, origin + Vector2(48, 65), Vector2(-50, -42), 0.65)


func _place(prop_name: String, art: Texture2D, foot: Vector2, art_offset: Vector2, size: float, footprint := Vector2.ZERO) -> void:
	var prop := Sprite2D.new()
	prop.name = prop_name
	prop.texture = art
	prop.centered = false
	prop.offset = art_offset
	prop.position = foot
	prop.scale = Vector2.ONE * size
	prop.z_index = 5
	_props.add_child(prop)
	if footprint == Vector2.ZERO:
		return
	var boundary := StaticBody2D.new()
	boundary.name = prop_name + "Col"
	boundary.position = foot - Vector2(0, footprint.y / 2)
	boundary.collision_mask = 0
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = footprint
	collider.shape = shape
	boundary.add_child(collider)
	$VillageHousesCollision.add_child(boundary)
