extends Control
const INK := Color("#0b1d19")
const GOLD := Color("#edcb88")
const PAPER := Color("#f5ecda")
const MUTED := Color("#bac8b8")
const GREEN := Color("#a4dfaf")
const WARN := Color("#ffad86")
const CENTER := HORIZONTAL_ALIGNMENT_CENTER
var serif := SystemFont.new()
var sans := SystemFont.new()

func _init() -> void:
	serif.font_names = ["Georgia","Liberation Serif","serif"]
	sans.font_names = ["Segoe UI","Liberation Sans","sans-serif"]
	mouse_filter = MOUSE_FILTER_IGNORE

func place(parent: Node, item: Control, r: Rect2) -> void:
	item.position = r.position
	item.size = r.size
	item.mouse_filter = MOUSE_FILTER_IGNORE
	parent.add_child(item)

func style(fill: Color, edge := Color.TRANSPARENT, radius := 5) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.set_corner_radius_all(radius)
	if edge.a > 0:
		s.border_color = edge
		s.set_border_width_all(1)
	return s

func panel(parent: Node, r: Rect2, fill := INK, edge := Color(GOLD,.45)) -> Panel:
	var box := Panel.new()
	box.add_theme_stylebox_override("panel",style(fill,edge))
	place(parent,box,r)
	return box

func rule(parent: Node, x: int,y: int,w: int) -> void:
	var line := ColorRect.new()
	line.color = Color(GOLD,.35)
	place(parent,line,Rect2(x,y,w,1))

func label(parent: Node, r: Rect2, value: String, pts:=18, color:=PAPER, title:=false, align:=HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	var font := serif if title else sans
	l.add_theme_font_override("font",font)
	l.add_theme_color_override("font_color",color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.horizontal_alignment = align
	l.clip_text = true
	l.text = value
	while pts>14 and font.get_multiline_string_size(value,align,r.size.x-3,pts).y > r.size.y-2:
		pts -= 1
	l.add_theme_font_size_override("font_size",pts)
	l.set_meta("bounds",r)
	place(parent,l,r)
	return l

func resize_design(node: Control) -> void:
	var extent := get_viewport_rect().size
	node.scale = Vector2.ONE*minf(extent.x/1280.,extent.y/720.)
	node.position = (extent-node.size*node.scale)*.5

func clear_children(parent: Node) -> void:
	for item in parent.get_children():
		parent.remove_child(item)
		item.queue_free()
