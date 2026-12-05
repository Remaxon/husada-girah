extends RefCounted


static func make(herb: Dictionary, edge: float) -> Control:
	var icon_path := String(herb.get("icon_path", ""))
	var slot: Control
	if not icon_path.is_empty() and ResourceLoader.exists(icon_path, "Texture2D"):
		var icon := TextureRect.new()
		icon.name = "IkonHerbal"
		icon.texture = load(icon_path)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		slot = icon
	else:
		var swatch := ColorRect.new()
		swatch.color = AlchemyDatabase.get_herb_color(String(herb.get("id", "")))
		slot = swatch
	slot.custom_minimum_size = Vector2(edge, edge)
	slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return slot
