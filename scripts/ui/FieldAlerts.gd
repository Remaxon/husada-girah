extends "res://scripts/ui/FieldStyle.gd"
const Icon = preload("res://scripts/ui/HerbIcon.gd")
var history := []
var stack := []
var banner := {}
var score := {}
var enabled := true
var critical := false
var hud

func setup(owner_hud: Node) -> void:
	hud = owner_hud
	size = Vector2(1280,720)
	resize_design(self)
	get_viewport().size_changed.connect(resize_design.bind(self))
	EventBus.herb_collected.connect(_herb)
	EventBus.bahula_pouch_transferred.connect(_bank)
	EventBus.score_updated.connect(_score)
	EventBus.plague_meter_updated.connect(_plague)

func record(title: String, detail: String) -> void:
	history.push_front([title,detail])
	if history.size()>100:
		history.pop_back()
	hud._unread_messages += 1
	hud._refresh_drawer_toggle_styles()

func _herb(id: String, amount: int, first: bool) -> void:
	var herb := AlchemyDatabase.get_herb(id)
	var pouch := GameManager.active_character==GameManager.ActiveCharacter.BAHULA and GameManager.bahula_expedition_pouch.has(id)
	var destination := "Kantong Bahula" if pouch else "Kuali Wira"
	var name_text := AlchemyDatabase.get_herb_name(id)
	var detail := ("Penemuan baru   ·   " if first else "")+destination
	if "toksik" in herb.effect_tags:
		detail = "Toksik   ·   Perlu penawar"
	var info := detail+"\n"+AlchemyDatabase.format_tag_list(herb.effect_tags)
	if first:
		info += "\n"+str(herb.get("educational_note",""))
	record("%s  +%d" % [name_text,amount],info)
	if not enabled:
		return
	var key := id+destination
	for old in stack:
		if old.key == key:
			amount += old.amount
			first = first or old.first
			if old.first:
				detail = old.detail
			stack.erase(old)
			old.node.queue_free()
			break
	var row := _row(key,name_text,detail,4. if first else 3.,amount)
	row.first = first
	place(row.node,Icon.make(herb,42),Rect2(10,10,42,42))

func _bank(amount: int, message: String) -> void:
	record("Herbal diserahkan ke Wira",message)
	if enabled:
		_row("transfer","Herbal diserahkan","Dari kantong Bahula",3.,amount)

func _row(key: String, title: String, detail: String, duration: float, amount: int) -> Dictionary:
	if stack.size()>=3:
		stack.pop_back().node.queue_free()
	var box := panel(self,Rect2(-10,504,320,64),Color(INK,.92),Color.TRANSPARENT)
	label(box,Rect2(61,3,204,31),title,18,GOLD,true)
	label(box,Rect2(61,32,248,26),detail,15,MUTED)
	label(box,Rect2(260,6,54,48),"+%d"%amount,21,GREEN,true,CENTER)
	if key=="transfer":
		label(box,Rect2(6,4,50,54),"◆",20,GOLD,false,CENTER)
	var row := {"node":box,"key":key,"amount":amount,"time":duration,"first":false,"detail":detail}
	stack.push_front(row)
	return row

func _score(_total: int, delta: int, _streak: int, _reason: String) -> void:
	if delta==0 or not enabled:
		return
	if not score.is_empty():
		score.node.queue_free()
	var badge := panel(self,Rect2(934,14,82,35),Color(INK,.91),Color.TRANSPARENT)
	label(badge,Rect2(1,0,80,34),"%+d"%delta,17,GREEN if delta>0 else WARN,false,CENTER)
	score = {"node":badge,"time":2.}

func _plague(value: float, _paused: bool) -> void:
	if value>=90 and not critical:
		notice("FAIL","Wabah kritis","Segera tuntaskan tujuan bab sebelum wabah mencapai 100%.")
	critical = value>=90

func notice(status: String, title: String, message: String) -> void:
	if title.begins_with("PANEN ") or title.begins_with("HERBAL HUTAN BARU") or title.begins_with("HERBAL BARU DIPANEN") or title.begins_with("KANTONG BAHULA DISETOR"):
		return
	record(title,message)
	var danger := status in ["TOXIC","FAIL"]
	if not enabled and not danger:
		return
	if not banner.is_empty():
		if banner.danger and not danger:
			return
		banner.node.queue_free()
	var box := panel(self,Rect2(394,100,492,90),Color(INK,.95),Color.TRANSPARENT)
	var heading := title.capitalize() if title==title.to_upper() else title
	var summary := message
	if sans.get_multiline_string_size(summary,CENTER,450,16).y>45:
		summary = "Baca selengkapnya di Catatan Perjalanan   [J]"
	if serif.get_string_size(heading,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x>448:
		heading = "Peringatan" if danger else "Catatan baru"
		summary = "Baca selengkapnya di Catatan Perjalanan   [J]"
	label(box,Rect2(12,4,468,33),heading,21,WARN if danger else GOLD,true,CENTER)
	rule(box,194,39,104)
	label(box,Rect2(16,40,460,47),summary,16,PAPER,false,CENTER)
	banner = {"node":box,"danger":danger,"time":(4. if title=="Wabah kritis" else 3.) if danger else (4. if GameManager.north_gate_unlocked else 5.)}

func _process(delta: float) -> void:
	visible = not GameManager.is_gameplay_blocked()
	if not visible:
		return
	var baseline := 508
	var sim = hud.get_parent()
	if "dialogue" in sim and sim.dialogue!=null and sim.dialogue.subtitle.visible:
		baseline = 393
	for i in range(stack.size()-1,-1,-1):
		var row: Dictionary = stack[i]
		row.node.position = row.node.position.lerp(Vector2(21,baseline-i*70),minf(1.,delta*16))
		if _expired(row,delta):
			stack.remove_at(i)
	if _expired(banner,delta):
		banner = {}
	if _expired(score,delta):
		score = {}

func _expired(item: Dictionary, delta: float) -> bool:
	if item.is_empty():
		return false
	item.time -= delta
	item.node.modulate.a = minf(1.,item.time*3.)
	if item.time>0:
		return false
	item.node.queue_free()
	return true
