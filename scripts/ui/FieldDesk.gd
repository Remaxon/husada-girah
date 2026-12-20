extends "res://scripts/ui/FieldStyle.gd"
const Data = preload("res://scripts/ui/FieldLontarData.gd")
const Preferences = preload("res://scripts/ui/MenuPreferences.gd")
const PORTRAITS = preload("res://scripts/dialogue/WatesView.gd")
const NAMES := ["","Dukuh Wates","Hutan Bambu & Sendang Hulu","Inti Desa Girah","Setra Gandamayu"]
const ROMAN := ["","I","II","III","IV"]
var prefs := Preferences.new()
var hud
var sim
var stage: int
var screen := Control.new()
var dim := ColorRect.new()
var page := ""
var tab := 0
var selected := 0
var history_page := 0
var actions := {}
var route := ""
var confirm := ""
var map_view
var filters := {"herbs":true,"enemies":true,"people":true}
var grab := false
var sliding := ""
var entrance: Tween
var chapter := ""
var hover := ""

func setup(owner_hud: Node) -> void:
	hud = owner_hud
	sim = hud.get_parent()
	add_child(prefs)
	prefs.initialize(null)
	hud.alerts.enabled = setting("notifications")
	hud._minimap_open = setting("minimap")
	hud._mini_panel.visible = hud._minimap_open
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var material_blur := ShaderMaterial.new()
	material_blur.shader = preload("res://scripts/dialogue/WatesBackdrop.gdshader")
	dim.material = material_blur
	add_child(dim)
	place(self,screen,Rect2(0,0,1280,720))
	get_viewport().size_changed.connect(resize_design.bind(screen))
	resize_design(screen)
	hide()

func setting(id: String) -> Variant:
	return prefs.config.get_value("field",id,1 if id=="speed" else true)

func button(id: String,r: Rect2,value: String,active:=false,plain:=false,pts:=18) -> void:
	var box := panel(screen,r,Color("#28523f") if active else (Color.TRANSPARENT if plain else Color("#152b24")),Color(GOLD,.6) if active else (Color.TRANSPARENT if plain else Color(GOLD,.23)))
	label(box,Rect2(9,1,r.size.x-18,r.size.y-2),value,pts,GOLD if active or plain else PAPER,plain,HORIZONTAL_ALIGNMENT_LEFT if plain else CENTER)
	actions[id] = box

func open(target: String) -> void:
	if not page.is_empty() or GameManager.stage_ended:
		return
	stage = GameManager.current_stage
	chapter = "BAB "+ROMAN[stage]+"    ·    "+NAMES[stage].to_upper()
	route = target
	hud.get_child(0).hide()
	hud.alerts.hide()
	show()
	navigate(target)
	screen.modulate.a = 0.
	if entrance:
		entrance.kill()
	entrance = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	entrance.tween_property(screen,"modulate:a",1.,.18)

func close() -> void:
	hide()
	hud.get_child(0).show()
	page = ""
	grab = false
	sliding = ""
	prefs.flush()
	actions.clear()
	clear_children(screen)
	map_view = null

func navigate(target: String) -> void:
	page = target
	tab = 0
	selected = 0
	history_page = 0
	if page=="journal":
		hud._unread_messages = 0
		hud._refresh_drawer_toggle_styles()
	render()

func render() -> void:
	actions.clear()
	hover = ""
	clear_children(screen)
	map_view = null
	if page in ["pause","guide","settings","confirm","chapters"]:
		pause_screen()
	else:
		panel(screen,Rect2(65,38,1150,644),Color(INK,.98))
		label(screen,Rect2(109,66,690,52),"Catatan Perjalanan" if page=="journal" else "Peta Wilayah",34,GOLD,true)
		label(screen,Rect2(825,72,248,40),"W A B A H    D I J E D A",14,MUTED,false,HORIZONTAL_ALIGNMENT_RIGHT)
		rule(screen,109,134,1060)
		rule(screen,109,596,1060)
		button("back",Rect2(110,614,185,48),"Esc   Kembali")
		if page=="journal":
			journal()
		else:
			atlas()
	button("x",Rect2(1116,66,54,47),"×",false,false,24)

func journal() -> void:
	var titles := ["Tujuan","Fase" if GameManager.is_boss_stage else "Warga","Riwayat"]
	for i in 3:
		button("tab"+str(i),Rect2(110+i*174,151,161,43),titles[i],i==tab)
	label(screen,Rect2(665,151,503,43),chapter,15,MUTED,false,HORIZONTAL_ALIGNMENT_RIGHT)
	match tab:
		0: objectives()
		1: residents()
		2: events()

func objectives() -> void:
	var heading := "Pulihkan warga yang terkena wabah"
	var goal := "Dekati warga sebagai Wira untuk memeriksa gejala. Pelajari racikannya di Lontar Usada, lalu berikan ramuan yang sesuai."
	var progress := "%d / %d   warga sembuh"%[GameManager.cured_patients,GameManager.total_patients]
	if GameManager.is_boss_stage:
		heading = "Patahkan perisai Calon Arang"
		progress = "Fase %d   ·   %d perisai tersisa"%[GameManager.boss_phase,GameManager.boss_shields_remaining]
		goal = "Gunakan Bahula untuk menghancurkan pilar pelindung. Siapkan ramuan sesuai fase yang sedang berlangsung." if not GameManager.boss_is_vulnerable else "Perisai melemah. Gunakan Wira untuk memberikan ramuan sesuai fase ini."
	elif GameManager.north_gate_unlocked:
		heading = "Lewati Gerbang Utara"
		goal = "Seluruh warga telah sembuh. Ikuti penanda gerbang di peta untuk melanjutkan perjalanan."
	elif stage==2:
		heading = "Pulihkan pengungsi di posko"
		goal = "Periksa pengungsi [E] untuk mencari petunjuk. Utus Bahula [Tab] untuk menelusuri jejak teluh."
		if GameManager.cured_patients==GameManager.total_patients:
			heading = "Selidiki Sendang Berkabut"
			goal = "Wabah berhenti. Gunakan Bahula [Tab], ikuti jalur timur laut dan periksa bejana di tepi barat sendang [E]."
		elif sim.ritual.needs_west():
			goal = "Cari Bangle atau Kayu Secang di Hutan Bambu Barat untuk meluruhkan teluh Mbok Ranti."
		elif "belenggu_sukma" in GameManager.diagnosed_patients.get("patient_s2_5",{}).get("symptoms",[]):
			goal = "Untuk Ki Jaya, cari Biji Pala atau Kumis Kucing di Sendang Berkabut. Bawa hasil panen kembali ke Wira."
		elif GameManager.sendang_evidence==GameManager.Evidence.VERIFIED:
			goal = "Bukti sudah dicatat. Kembali ke posko dan periksa pengungsi yang masih sakit."
	elif stage==3:
		goal = "Sembuhkan warga dan hancurkan ketiga segel yang mengunci gerbang. Buka detail segel untuk memeriksa kemajuan."
		progress += "    ·    %d / %d   segel hancur"%[GameManager.deactivated_seals,GameManager.total_seals]
	label(screen,Rect2(116,233,680,40),"TUJUAN SAAT INI",16,MUTED)
	label(screen,Rect2(115,279,680,86),heading,30,GOLD,true)
	label(screen,Rect2(116,370,648,105),goal,20)
	label(screen,Rect2(116,500,670,45),progress,21,GREEN)
	if stage==3:
		button("seal",Rect2(636,614,248,48),"G   Detail Segel")
	button("map",Rect2(915,614,252,48),"M   Peta Wilayah",true)
	var cards := Data.records()
	for i in cards.size():
		var entry: Dictionary = cards[i]
		var mark := "✓" if entry.done else ("◆" if entry.known else "◇")
		label(screen,Rect2(825,250+i*49,342,48),mark+"    "+entry.name,18,GREEN if entry.done else PAPER)
	rule(screen,826,233,332)
	if stage==2:
		var clues := ["◇   Selidiki asal teluh","◇   Cari asap di tepi barat sendang","◇   Periksa bejana bersama Bahula [E]","✓   Bukti teluh ditemukan   +300"]
		rule(screen,826,507,332)
		label(screen,Rect2(825,516,342,64),clues[GameManager.sendang_evidence],17,GOLD)

func residents() -> void:
	var records := Data.records()
	if records.is_empty():
		return
	selected = clampi(selected,0,records.size()-1)
	for i in records.size():
		var item: Dictionary = records[i]
		button("select"+str(i),Rect2(110,224+i*58,282,49),("✓   " if item.done else "")+item.name,i==selected)
	var row: Dictionary = records[selected]
	var x := 453
	if PORTRAITS.SICK.has(row.id):
		var pic := TextureRect.new()
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.texture_filter = TEXTURE_FILTER_LINEAR
		var is_sendang: bool = row.id in PORTRAITS.SENDANG_ACTORS
		var expression: String = ("sembuh" if is_sendang else "lega") if row.done else PORTRAITS.SICK[row.id]
		var base: String = PORTRAITS.SENDANG_PATH if is_sendang else PORTRAITS.PATH
		pic.texture = load(base+row.id+"_"+expression+".png")
		place(screen,pic,Rect2(418,229,218,328))
		x = 673
	var w := 1155-x
	label(screen,Rect2(x,219,w,55),row.name,28,GOLD,true)
	label(screen,Rect2(x,275,w,37),row.status,18,GREEN if row.done else MUTED)
	rule(screen,x,322,w)
	if not row.known or row.done:
		var msg := "Periksa warga ini bersama Tabib Wira untuk mengetahui gejalanya."
		if row.done:
			msg = "Fase ini telah selesai." if stage==4 else "Pasien telah pulih sepenuhnya."
		elif stage==4:
			msg = "Selesaikan fase sebelumnya untuk membuka informasi ini."
		label(screen,Rect2(x,350,w,112),msg,19)
		return
	var names := PackedStringArray()
	for sid in row.symptoms:
		names.append(AlchemyDatabase.get_symptom_name(sid))
	label(screen,Rect2(x,335,w,32),"Gejala aktif",17,GOLD)
	label(screen,Rect2(x,370,w,77),"   ·   ".join(names),18)
	label(screen,Rect2(x,456,w,32),"Khasiat yang dibutuhkan",17,GOLD)
	label(screen,Rect2(x,490,w,87),Data.effects(row.symptoms),18)
	button("book",Rect2(619,614,254,48),"L   Lontar Usada")
	if GameManager.active_character==GameManager.ActiveCharacter.TABIB:
		button("brew",Rect2(900,614,267,48),"R   Buka Kuali",true)
	else:
		label(screen,Rect2(898,612,274,54),"Beralih ke Wira untuk meracik.",16,MUTED,false,CENTER)

func events() -> void:
	# Split longer messages into complete, readable journal entries.
	var log_entries := []
	for entry in hud.alerts.history:
		var detail: String = entry[1]
		var title: String = entry[0]
		while sans.get_multiline_string_size(detail,HORIZONTAL_ALIGNMENT_LEFT,1025,17).y > 74:
			var low := 1
			var high := detail.length()
			while high-low>1:
				var mid := (low+high)>>1
				if sans.get_multiline_string_size(detail.left(mid),HORIZONTAL_ALIGNMENT_LEFT,1025,17).y <= 74:
					low = mid
				else:
					high = mid
			var split := detail.rfind(" ",low)
			if split<1:
				split = low
			log_entries.append([title,detail.left(split)])
			detail = detail.substr(split).strip_edges()
			title = "Lanjutan   ·   "+entry[0]
		log_entries.append([title,detail])
	if log_entries.is_empty():
		label(screen,Rect2(118,275,900,62),"Belum ada peristiwa yang dicatat.",20,MUTED)
		return
	var count := ceili(log_entries.size()/3.)
	history_page = clampi(history_page,0,count-1)
	for i in 3:
		var idx := history_page*3+i
		if idx>=log_entries.size():
			break
		var row: Array = log_entries[idx]
		var y := 215+i*124
		label(screen,Rect2(118,y,1037,37),row[0],19,GOLD,true)
		label(screen,Rect2(118,y+37,1037,80),row[1],17)
		if i<2:
			rule(screen,118,y+120,1037)
	button("previous",Rect2(851,614,69,48),"‹")
	label(screen,Rect2(921,614,172,48),"%d   /   %d"%[history_page+1,count],18,PAPER,false,CENTER)
	button("next",Rect2(1094,614,72,48),"›")

func pause_screen() -> void:
	var shade := TextureRect.new()
	var gradient := GradientTexture2D.new()
	gradient.gradient = Gradient.new()
	gradient.gradient.colors = PackedColorArray([Color(INK,.98),Color(INK,.26)])
	gradient.fill_to = Vector2(.86,0)
	shade.texture = gradient
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	place(screen,shade,Rect2(0,0,1280,720))
	label(screen,Rect2(89,56,420,58),"HUSADA GIRAH",39,GOLD,true)
	rule(screen,91,123,320)
	label(screen,Rect2(93,134,425,42),chapter,15,MUTED)
	var items := [["resume","Lanjutkan"],["inventory","Kantong Herbal"],["journal","Catatan Perjalanan"],["map","Peta Wilayah"],["book","Lontar Usada"],["guide","Panduan Bermain"],["settings","Pengaturan"],["chapters","Pindah Bab"],["retry","Mulai Ulang Bab"],["menu","Kembali ke Menu Utama"]]
	for i in items.size():
		var item: Array = items[i]
		var active: bool = item[0]==page or (page=="pause" and i==0)
		button(item[0],Rect2(83,192+i*43+(12 if i>=7 else 0),338,41),("◆   " if active else "     ")+item[1],active,true,20)
	rule(screen,93,496,300)
	label(screen,Rect2(95,655,335,38),"Esc    "+("Lanjutkan" if page=="pause" else "Kembali"),16,MUTED)
	var saved := "Wabah dijeda"
	if GameManager._save_failed:
		saved = "Progres belum tersimpan"
	elif is_instance_valid(GameManager._live_stage):
		saved += "     ·     Autosave aktif"
	label(screen,Rect2(765,655,404,38),saved,16,PAPER,false,HORIZONTAL_ALIGNMENT_RIGHT)
	if page=="pause":
		return
	var titles := {"guide":"Panduan Bermain","settings":"Pengaturan","confirm":"Konfirmasi","chapters":"Pindah Bab"}
	panel(screen,Rect2(521,48,677,593),Color(INK,.97))
	label(screen,Rect2(563,67,510,51),titles[page],30,GOLD,true)
	rule(screen,562,130,588)
	match page:
		"guide":
			var guide := [["Gerak  /  Lari","WASD atau panah   /   Tahan Shift"],["Berinteraksi","E   ·   Periksa, obati, atau petik"],["Ganti tokoh","Tab   ·   Wira dan Bahula"],["Bertarung","Spasi untuk menebas, klik kanan mengelak"],["Lontar dan Kuali","L untuk resep, R untuk meracik"],["Kantong dan jurnal","I untuk kantong, J untuk jurnal"],["Peta Wilayah","M   ·   Gulir untuk zoom, seret untuk geser"],["Kamera","F1–F3 untuk jarak, F4 untuk proyeksi"],["Arah dan tinta","F7 untuk arah WASD, F8 untuk garis tinta"]]
			if stage==3:
				guide.append(["Detail segel","G   ·   Periksa status setiap segel"])
			elif stage==1:
				guide.append(["Percakapan","E atau Spasi untuk lanjut, tahan Esc untuk lewati"])
			for i in guide.size():
				label(screen,Rect2(563,151+46*i,185,45),guide[i][0],17,GOLD)
				label(screen,Rect2(757,151+46*i,399,45),guide[i][1],17)
		"settings": settings()
		"confirm":
			var msg := "Mulai ulang bab ini? Kemajuan sejak awal bab akan diganti."
			if confirm=="menu":
				msg = "Kembali ke menu utama? Perjalanan dapat dilanjutkan dari autosave terakhir."
			elif confirm.begins_with("chapter"):
				msg = "Pindah ke "+NAMES[int(confirm.right(1))]+"? Progres saat ini akan diganti dengan awal bab pilihanmu."
			label(screen,Rect2(572,242,571,135),msg,22,PAPER,true,CENTER)
			button("back",Rect2(609,440,220,52),"Batal")
			button("accept",Rect2(874,440,220,52),"Ya, lanjutkan",true)
		"chapters":
			for i in range(1,5):
				button("chapter"+str(i),Rect2(568,125+81*i,565,60),ROMAN[i]+"    "+NAMES[i]+("    ·    Aktif" if stage==i else ""),stage==i)

func settings() -> void:
	var tabs := ["Audio","Tampilan","Antarmuka","Dialog"]
	for i in 4:
		button("tab"+str(i),Rect2(562+i*149,154,141,44),tabs[i],tab==i)
	match tab:
		0:
			for i in 3:
				var key: String = Preferences.AUDIO.keys()[i]
				var y := 246+109*i
				label(screen,Rect2(568,y,390,39),Preferences.AUDIO[key][2],19)
				var amount: float = prefs.read(key)
				label(screen,Rect2(1010,y,132,39),"%d%%"%roundi(amount),19,GOLD,false,HORIZONTAL_ALIGNMENT_RIGHT)
				var bar := panel(screen,Rect2(570,y+47,568,24),Color("#26362e"),Color.TRANSPARENT)
				panel(bar,Rect2(0,9,568*amount/100,6),GOLD,Color.TRANSPARENT)
				panel(bar,Rect2(clampf(568*amount/100-7,0,554),3,14,18),PAPER,Color.TRANSPARENT)
				actions[key] = bar
		1:
			toggle("fullscreen","Layar penuh",prefs.read("fullscreen"),240)
			if hud._stage3d_ctrl!=null:
				var cam: Dictionary = hud._stage3d_ctrl.get_camera_state()
				for i in 3:
					button("preset"+str(i+1),Rect2(779+123*i,310,115,43),["Jauh","Sedang","Dekat"][i],cam.preset==i+1)
				label(screen,Rect2(566,310,208,43),"Jarak kamera",19)
				toggle("toggle_perspective","Proyeksi",cam.perspective,380,["Perspektif","Ortografis"])
				toggle("toggle_wasd_mode","Orientasi WASD",cam.wasd_follow_road,450,["Ikuti jalan","Ikuti layar"])
				toggle("toggle_outline","Garis tinta",cam.outline,520)
		2:
			toggle("minimap","Minimap",setting("minimap"),249)
			toggle("notifications","Notifikasi rutin",setting("notifications"),334)
			toggle("markers","Penanda karakter",setting("markers"),419)
			label(screen,Rect2(566,520,566,68),"Peringatan bahaya tetap muncul. Seluruh pesan dapat dibaca kembali di Catatan Perjalanan.",17,MUTED)
		3:
			label(screen,Rect2(566,240,563,48),"Kecepatan teks",20)
			for i in 3:
				button("speed"+str(i),Rect2(566+196*i,300,182,48),["Lambat","Normal","Cepat"][i],setting("speed")==i)
			toggle("typing","Suara pengetikan",setting("typing"),403)
			label(screen,Rect2(566,500,566,64),"Berlaku pada percakapan dengan portrait di Dukuh Wates.",17,MUTED)

func toggle(key: String, caption: String, value: bool, y: int, values:=["Aktif","Nonaktif"]) -> void:
	label(screen,Rect2(566,y,353,45),caption,19)
	button(key,Rect2(931,y,212,45),values[0 if value else 1],value)

func adjust(point: Vector2) -> void:
	var pos_x: float = actions[sliding].position.x
	prefs.change(sliding,roundf(clampf((point.x-pos_x)/568.,0,1)*100))
	render()

func act(id: String) -> void:
	if page.is_empty() or not actions.has(id):
		return
	if id.begins_with("tab"):
		tab = int(id.right(1))
	elif id.begins_with("select"):
		selected = int(id.right(1))
	elif id.begins_with("preset"):
		hud._stage3d_ctrl.set_camera_preset(int(id.right(1)))
	elif id.begins_with("toggle_"):
		hud._stage3d_ctrl.call(id)
	elif id in ["minimap","notifications","markers","typing"] or id.begins_with("speed"):
		if id.begins_with("speed"):
			prefs.config.set_value("field","speed",int(id.right(1)))
		else:
			prefs.config.set_value("field",id,not setting(id))
		prefs._save_timer.start()
		hud._mini_panel.visible = setting("minimap")
		hud._minimap_open = setting("minimap")
		hud.alerts.enabled = setting("notifications")
	elif id=="fullscreen":
		prefs.change(id,not prefs.read(id))
	elif id in ["journal","map","settings","guide","chapters"]:
		navigate(id)
		return
	elif id=="previous" or id=="next":
		history_page += 1 if id=="next" else -1
	elif id=="x" or id=="back":
		if page!=route and (route=="pause" or (page=="map" and route=="journal")):
			navigate(route)
		else:
			hud.pause_button_pressed.emit()
		return
	elif id in ["retry","menu"] or id.begins_with("chapter"):
		if id=="chapter"+str(stage):
			return
		confirm = id
		navigate("confirm")
		return
	elif id=="accept":
		hud.pause_button_pressed.emit()
		if confirm=="menu":
			GameManager.go_to_main_menu()
		elif confirm=="retry":
			hud.retry_stage_requested.emit()
		else:
			GameManager.go_to_stage(int(confirm.right(1)))
		return
	elif id.begins_with("filter"):
		var key := id.trim_prefix("filter")
		filters[key] = not filters[key]
		map_view.filters = filters
		map_legend()
		return
	elif id=="focus":
		map_view.focus_player()
		return
	elif id=="reset":
		map_view.reset_view()
		return
	else:
		var record := ""
		if page=="journal" and tab==1:
			record = Data.records()[selected].id
		hud.pause_button_pressed.emit()
		match id:
			"inventory": hud.open_inventory_modal()
			"seal": hud.open_seal_detail_modal()
			"book": sim.lontar_ui.open_lontar(2 if record!="" else 0,record)
			"brew":
				GameManager.last_diagnosed_patient_id = "boss_calon_arang" if stage==4 else record
				hud.cauldron_button_pressed.emit()
		return
	render()

func hit(point: Vector2) -> String:
	for id in actions:
		if actions[id].get_rect().has_point(point):
			return id
	return ""

func _input(event: InputEvent) -> void:
	var key := 0
	if event is InputEventKey and event.pressed and not event.echo:
		key = event.keycode if event.keycode else event.physical_keycode
	if page.is_empty():
		if GameManager.is_gameplay_blocked() or GameManager.is_switching_camera or GameManager.returning_to_menu:
			return
		if key in [KEY_J,KEY_M]:
			hud.request_page("journal" if key==KEY_J else "map")
		elif key==KEY_I:
			hud.open_inventory_modal()
		else:
			return
		get_viewport().set_input_as_handled()
		return
	get_viewport().set_input_as_handled()
	if key:
		if key==KEY_ESCAPE:
			act("x")
		elif (key==KEY_J and page=="journal") or (key==KEY_M and page=="map"):
			act("x")
		elif key in [KEY_LEFT,KEY_RIGHT] and page in ["settings","journal"]:
			tab = posmod(tab+(1 if key==KEY_RIGHT else -1),4 if page=="settings" else 3)
			render()
		else:
			act({KEY_F:"focus",KEY_L:"book",KEY_R:"brew",KEY_I:"inventory",KEY_M:"map",KEY_G:"seal",KEY_J:"journal"}.get(key,""))
	if event is InputEventMouse:
		var point: Vector2 = screen.get_global_transform().affine_inverse()*event.position
		var id := hit(point)
		if event is InputEventMouseMotion:
			if grab and map_view:
				map_view.pan(event.relative/screen.scale)
			elif sliding!="":
				adjust(point)
			elif hover!=id:
				hover = id
				for action in actions:
					actions[action].modulate = Color(1.32,1.32,1.32) if action==hover else Color.WHITE
		elif event is InputEventMouseButton:
			if event.button_index==MOUSE_BUTTON_LEFT:
				grab = event.pressed and map_view!=null and map_view.get_rect().has_point(point)
				sliding = id if event.pressed and Preferences.AUDIO.has(id) else ""
				if sliding!="":
					adjust(point)
				elif event.pressed:
					act(id)
			elif event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
				var up: bool = event.button_index==MOUSE_BUTTON_WHEEL_UP
				if page=="map" and map_view.get_rect().has_point(point):
					map_view.zoom_at(point-map_view.position,1.3 if up else 1./1.3)
				elif page=="journal" and tab==2:
					act("previous" if up else "next")


func atlas() -> void:
	label(screen,Rect2(115,156,326,68),NAMES[stage],25,GOLD,true)
	var progress := "%d / %d   warga sembuh"%[GameManager.cured_patients,GameManager.total_patients]
	if stage==4:
		progress = "Fase %d dari %d"%[GameManager.boss_phase,GameManager.boss_max_phases]
	label(screen,Rect2(116,225,315,39),progress,18)
	rule(screen,116,276,290)
	label(screen,Rect2(116,287,166,40),"▲  Tokoh aktif",17,GOLD)
	label(screen,Rect2(282,287,135,40),"●  Rekan",17,Color("#82ceff"))
	label(screen,Rect2(116,328,320,36),"TAMPILKAN DI PETA",14,MUTED)
	map_legend()
	if stage==2:
		var note := ["Cari petunjuk dari pengungsi","○  Area pencarian di timur laut","◇  Lokasi bejana ritual","✓  Bukti teluh ditemukan"]
		label(screen,Rect2(116,548,322,36),note[GameManager.sendang_evidence],16,GOLD)
	if stage==4:
		label(screen,Rect2(115,501,295,48),"●    Calon Arang",18,Color("#ed87c6"))
	panel(screen,Rect2(445,151,724,428),Color("#152821"))
	map_view = preload("res://scripts/ui/MinimapControl.gd").new()
	map_view.full = true
	map_view.use_lontar_style = true
	map_view.filters = filters
	place(screen,map_view,Rect2(447,153,720,424))
	map_view.setup_minimap(hud._minimap_control.source)
	map_view.pivot_offset = Vector2(717,3)
	map_view.scale = Vector2(.25,.25)
	create_tween().tween_property(map_view,"scale",Vector2.ONE,.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	label(screen,Rect2(328,612,386,51),"Gulir untuk zoom   ·   Seret untuk geser",17,MUTED)
	button("reset",Rect2(733,614,201,48),"Seluruh wilayah")
	button("focus",Rect2(948,614,220,48),"F   Fokus pemain",true)

func map_legend() -> void:
	var keys := ["herbs","enemies","people"]
	var names := ["Herbal","Musuh","Warga"]
	var colors := [Color("#b3d497"),Color("#ffab8b"),Color("#e1a1ff")]
	for i in 3:
		var key: String = keys[i]
		var id := "filter"+key
		if stage==4 and i==2:
			break
		if actions.has(id):
			actions[id].queue_free()
		button(id,Rect2(115,379+i*61,287,47),names[i],filters[key])
		label(actions[id],Rect2(18,1,34,45),["●","▲","◆"][i],18,colors[i],false,CENTER)
		if filters[key]:
			label(actions[id],Rect2(235,1,34,45),"✓",18,PAPER,false,CENTER)

