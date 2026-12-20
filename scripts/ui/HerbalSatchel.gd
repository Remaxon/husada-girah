extends "res://scripts/ui/FieldSheet.gd"

const Plates = preload("res://scripts/ui/HerbalPlates.gd")
const Data = preload("res://scripts/ui/FieldLontarData.gd")
const Icon = preload("res://scripts/ui/HerbIcon.gd")
const BOTTLE = preload("res://assets/stage1_3d/ui/ikon_botol_penuh.png")
const EMPTY = preload("res://assets/stage1_3d/ui/ikon_botol_kosong.png")
const BAG = preload("res://assets/preview/girah/kantong.svg")
const TABS := ["Persediaan","Kantong Bahula","Ramuan"]
const CAP := 6
var ink := ShaderMaterial.new()
var tab := 0
var selected := 0
var category := 0
var categories := []
var entries := []
var total := 0
var fade: Tween

func open() -> void:
	ink.shader = preload("res://scripts/ui/HerbalInk.gdshader")
	show()
	switch_tab(1 if GameManager.active_character==GameManager.ActiveCharacter.BAHULA else 0)
	if fade:
		fade.kill()
	screen.modulate.a = 0
	fade = create_tween()
	fade.tween_property(screen,"modulate:a",1.,.18)

func switch_tab(i: int) -> void:
	tab = posmod(i,3)
	selected = GameManager.selected_potion_index if tab==2 else 0
	category = 0
	refresh()

func stock(h: Dictionary) -> int:
	if tab==1:
		return int(GameManager.bahula_expedition_pouch.get(h.id,0))
	return GameManager.get_herb_count(h.id)

func refresh() -> void:
	entries = []
	total = 0
	categories = [""]
	if tab==2:
		entries = GameManager.ready_potions.duplicate()
	else:
		for h in AlchemyDatabase.herbs_list:
			if stock(h)>0 and not h.category in categories:
				categories.append(h.category)
		category = posmod(category,categories.size())
		for h in AlchemyDatabase.herbs_list:
			if stock(h)>0 and (category==0 or h.category==categories[category]):
				entries.append(h)
				total += stock(h)
	selected = clampi(selected,0,maxi(0,entries.size()-1))
	render()

func render() -> void:
	reset_page()
	frame("Kantong Herbal")
	label(screen,Rect2(819,73,255,40),"W A B A H    D I J E D A",14,MUTED,false,HORIZONTAL_ALIGNMENT_RIGHT)
	for i in 3:
		button("tab"+str(i),Rect2(110+i*194,151,182,43),TABS[i],i==tab)
	var tally := "%d jenis    ·    %d bahan"%[entries.size(),total]
	if tab==2:
		tally = "%d / %d botol terisi"%[entries.size(),GameManager.MAX_READY_POTIONS]
	label(screen,Rect2(734,150,431,43),tally,18,MUTED,false,HORIZONTAL_ALIGNMENT_RIGHT)
	if tab==2:
		bottles()
	elif entries.is_empty():
		empty_bag()
	else:
		herbs()
	button("book",Rect2(613,614,262,48),"L   Lontar Usada")
	if GameManager.active_character==GameManager.ActiveCharacter.TABIB:
		button("brew",Rect2(899,614,268,48),"R   Buka Kuali",true)
	else:
		label(screen,Rect2(890,610,285,55),"Beralih ke Wira untuk meracik.",16,MUTED,false,CENTER)

func empty_bag() -> void:
	art(screen,Rect2(573,250,134,120),BAG)
	label(screen,Rect2(256,380,768,62),"Kantong Bahula kosong" if tab==1 else "Persediaan kosong",29,GOLD,true,CENTER)
	var tip := "Petik herbal di pekarangan desa atau utus Bahula untuk mencari bahan di hutan."
	if tab==1:
		tip = "Herbal yang dipetik Bahula di luar zona aman akan tersimpan di sini sampai diserahkan kepada Wira."
	label(screen,Rect2(320,442,640,81),tip,19,PAPER,false,CENTER)

func herbs() -> void:
	var page := floori(selected/float(CAP))
	var count := ceili(entries.size()/float(CAP))
	button("prevcat",Rect2(110,211,43,38),"‹")
	var caption := "Semua kategori" if category==0 else AlchemyDatabase.get_category_label(categories[category])
	button("nextcat",Rect2(475,211,43,38),"›")
	label(screen,Rect2(159,211,310,38),caption,17,GOLD,false,CENTER)
	for i in range(page*CAP,mini(entries.size(),(page+1)*CAP)):
		var h: Dictionary = entries[i]
		var slot := button("pick"+str(i),Rect2(110,258+i%CAP*47,408,45),"",i==selected,true)
		place(slot,Icon.make(h,34),Rect2(11,5,34,34))
		var toxic: bool = "toksik" in h.effect_tags
		var sacred: bool = "suci_teluh" in h.effect_tags
		var special := AlchemyDatabase.is_sendang_herb(h.id)
		var mark := "!   " if toxic else ("✦   " if sacred else ("◇   " if special else ""))
		label(slot,Rect2(56,1,279,43),mark+h.name,17,WARN if toxic else (GOLD if sacred else (Color("#92C6B4") if special else PAPER)))
		label(slot,Rect2(337,1,57,43),"×%d"%stock(h),17,GOLD,false,HORIZONTAL_ALIGNMENT_RIGHT)
	if count>1:
		button("prev",Rect2(110,549,43,36),"‹")
		button("next",Rect2(475,549,43,36),"›")
		label(screen,Rect2(161,547,306,39),"Halaman %d dari %d"%[page+1,count],15,MUTED,false,CENTER)
	else:
		label(screen,Rect2(110,545,409,42),"↑  ↓    Pilih herbal",15,MUTED,false,CENTER)
	specimen(entries[selected])

func effects(tags: Array) -> String:
	var names := PackedStringArray()
	for tag in tags:
		names.append(AlchemyDatabase.get_tag_label(tag))
	return "   ·   ".join(names)

func specimen(h: Dictionary) -> void:
	var name_text := AlchemyDatabase.get_category_label(h.category)
	var warning := ""
	if "toksik" in h.effect_tags:
		warning = "Beracun. Sertakan Penawar Racun dalam racikan yang sama."
	elif "suci_teluh" in h.effect_tags:
		warning = "Herbal sakral   ·   Penawar Suci"
	var illustration := art(screen,Rect2(559,210,187,187),Plates.specimen(h.id))
	illustration.material = ink
	label(screen,Rect2(770,220,391,34),name_text.to_upper(),15,MUTED)
	label(screen,Rect2(769,259,395,71),h.name,29,GOLD,true)
	label(screen,Rect2(770,331,391,55),h.latin_name,17,PAPER)
	rule(screen,566,400,600)
	label(screen,Rect2(566,410,117,52),"Khasiat",18,GOLD,true)
	label(screen,Rect2(685,406,479,60),effects(h.effect_tags),17)
	label(screen,Rect2(566,470,117,58),"Lokasi",18,GOLD,true)
	label(screen,Rect2(685,466,479,66),h.location_label.replace("Stage ","Bab "),16)
	if warning!="":
		label(screen,Rect2(566,531,601,30),warning,16,WARN if "toksik" in h.effect_tags else GOLD)
	if tab==1:
		label(screen,Rect2(566,561,601,32),"Kembali ke desa atau dekati Wira untuk menyerahkan bahan.",16,MUTED)

func matches(potion: Dictionary) -> Array:
	var compatible := []
	for record in Data.records():
		if not record.known or record.done or record.symptoms.is_empty():
			continue
		var result := AlchemyDatabase.evaluate_potion(potion.herb_ids,record.symptoms)
		if result.status in ["GOOD","PERFECT"]:
			compatible.append(record.name)
	return compatible

func bottles() -> void:
	label(screen,Rect2(110,217,412,40),"Ramuan siap pakai",22,GOLD,true)
	for i in GameManager.MAX_READY_POTIONS:
		var filled := i<entries.size()
		var row := button("pick"+str(i),Rect2(110,270+i*88,430,78),"",filled and i==selected)
		art(row,Rect2(12,12,50,54),BOTTLE if filled else EMPTY)
		label(row,Rect2(74,4,297,70),entries[i].label if filled else "Slot kosong",17,PAPER if filled else MUTED)
		if filled and i==GameManager.selected_potion_index:
			label(row,Rect2(382,9,36,60),"✓",24,GOLD,false,CENTER)
	if entries.is_empty():
		label(screen,Rect2(598,314,560,130),"Belum ada ramuan. Gunakan Kuali Racik untuk menyiapkan dua atau tiga herbal dalam satu botol.",20,MUTED,false,CENTER)
		return
	var potion: Dictionary = entries[selected]
	label(screen,Rect2(595,218,574,39),"Khasiat ramuan",22,GOLD,true)
	label(screen,Rect2(595,258,574,89),effects(potion.tags),18)
	rule(screen,595,358,570)
	label(screen,Rect2(595,372,574,42),"Fase yang sesuai" if GameManager.is_boss_stage else "Pasien yang sesuai",22,GOLD,true)
	var valid := matches(potion)
	var msg := "Belum ada diagnosis aktif yang seluruh kebutuhannya terpenuhi."
	if not valid.is_empty():
		msg = "   ·   ".join(valid)+"\nSeluruh khasiat yang dibutuhkan terpenuhi."
	label(screen,Rect2(595,416,574,104),msg,18,GREEN if not valid.is_empty() else MUTED)
	var chosen := selected==GameManager.selected_potion_index
	button("activate",Rect2(594,530,301,46),"✓   Ramuan aktif" if chosen else "Enter   Jadikan aktif",not chosen)

func act(id: String) -> void:
	if not actions.has(id):
		return
	if id.begins_with("tab"):
		switch_tab(int(id.right(1)))
	elif id.begins_with("pick"):
		var i := int(id.trim_prefix("pick"))
		if i<entries.size():
			selected = i
			render()
	elif id in ["back","close","book","brew"]:
		hud.close_inventory_modal()
		if id=="book":
			var book = hud.get_parent().lontar_ui
			book.open_lontar()
			if tab!=2 and not entries.is_empty():
				book._open_herb(entries[selected].id)
		elif id=="brew":
			hud.cauldron_button_pressed.emit()
	elif id=="activate":
		GameManager.select_potion(selected)
		render()
	elif id in ["nextcat","prevcat"]:
		selected = 0
		category += 1 if id=="nextcat" else -1
		refresh()
	elif id in ["next","prev"]:
		var count := ceili(entries.size()/float(CAP))
		selected = CAP*posmod(floori(selected/float(CAP))+(1 if id=="next" else -1),count)
		render()

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or GameManager.returning_to_menu:
		return
	get_viewport().set_input_as_handled()
	if event is InputEventMouse:
		var id := pointer(event)
		if event is InputEventMouseButton and event.pressed:
			match event.button_index:
				MOUSE_BUTTON_LEFT: act(id)
				MOUSE_BUTTON_WHEEL_UP: act("prev")
				MOUSE_BUTTON_WHEEL_DOWN: act("next")
	elif event is InputEventKey and event.pressed and not event.echo:
		var key: int = event.keycode if event.keycode else event.physical_keycode
		match key:
			KEY_ESCAPE, KEY_I: act("close")
			KEY_L: act("book")
			KEY_R: act("brew")
			KEY_ENTER, KEY_KP_ENTER: act("activate")
			KEY_LEFT, KEY_RIGHT: switch_tab(tab+(1 if key==KEY_RIGHT else -1))
			KEY_UP, KEY_DOWN:
				if not entries.is_empty():
					selected = posmod(selected+(1 if key==KEY_DOWN else -1),entries.size())
					render()

