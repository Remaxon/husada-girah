extends RefCounted

const ASSET_DIR := "res://assets/stage01/girah/ui/"
const GOLD := Color("#ecd2a5")
const TEXT := Color("#f2e5c6")


static func glyph(id: String) -> Texture2D:
	var path := ASSET_DIR + id + ".svg"
	return load(path) as Texture2D if ResourceLoader.exists(path, "Texture2D") else null


static func icon(id: String, edge: float) -> TextureRect:
	var view := TextureRect.new()
	view.texture = glyph(id)
	view.custom_minimum_size = Vector2(edge, edge)
	view.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return view


static func frame(material: String, horizontal_padding := 12.0, vertical_padding := 9.0) -> StyleBoxTexture:
	var skin := StyleBoxTexture.new()
	skin.texture = glyph("bingkai_" + material)
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		skin.set_texture_margin(side, 13.0)
		skin.set_content_margin(side, horizontal_padding if side in [SIDE_LEFT, SIDE_RIGHT] else vertical_padding)
	return skin


static func heading(label: Label, points: int, color: Color = GOLD) -> void:
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Georgia", "Liberation Serif", "serif"])
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", points)
	label.add_theme_color_override("font_color", color)


static func button_icon(button: Button, texture: Texture2D, edge: int) -> void:
	button.icon = texture
	button.expand_icon = true
	button.add_theme_constant_override("icon_max_width", edge)


static func tag_chip(tag_id: String) -> PanelContainer:
	var badge := PanelContainer.new()
	var stroke := AlchemyDatabase.get_tag_color(tag_id)
	var base := StyleBoxFlat.new()
	base.bg_color = Color("#3b342b").lerp(stroke, 0.12)
	base.border_color = stroke.lightened(0.08)
	base.set_border_width_all(1)
	base.set_corner_radius_all(4)
	base.content_margin_left = 5
	base.content_margin_right = 6
	base.content_margin_top = 2
	base.content_margin_bottom = 2
	badge.add_theme_stylebox_override("panel", base)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	badge.add_child(row)
	row.add_child(icon(tag_id, 16.0))
	var label := Label.new()
	label.text = AlchemyDatabase.get_tag_label(tag_id)
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", TEXT)
	row.add_child(label)
	return badge
