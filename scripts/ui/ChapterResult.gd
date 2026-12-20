extends "res://scripts/ui/FieldSheet.gd"

const ROMAN := ["","I","II","III","IV"]
const NAMES := ["","Dukuh Wates","Sendang Hulu","Desa Girah","Altar Durga"]
const TITLES := ["","Dukuh Wates Pulih","Sendang Hulu Pulih","Desa Girah Pulih","Calon Arang Takluk"]
const LORE := ["",
	"Kisah Girah berlatar masa pemerintahan Prabu Airlangga di Kahuripan. Nama Girah dikaitkan dengan Gurah di Kediri, Jawa Timur.",
	"Dalam permainan, padukan Kecubung Gunung dengan Penawar Racun seperti Temu Ireng, Kumis Kucing, atau Brotowali.",
	"Daun Bidara, Kayu Cendana, dan Bunga Kenanga memberi efek Penawar Suci. Temu Putih dan Kulit Pule memberi efek Penawar Racun.",
	"Kebijaksanaan Mpu Bharada, ketangguhan Bahula, dan khasiat Wijaya Kusuma mengembalikan kedamaian Desa Girah."]
const SCORES := {"cure_points":"Penyembuhan warga","accuracy_bonus_points":"Akurasi Usada",
	"streak_bonus_points":"Akurasi beruntun","discovery_points":"Penemuan herbal",
	"investigation_points":"Penyelidikan bejana","seal_bonus_points":"Pembukaan segel","boss_bonus_points":"Pertarungan akhir",
	"plague_efficiency_points":"Efisiensi wabah","penalty_points":"Penalti gagal atau toksik"}
const ROSE := Color("#f1a797")
var data: Dictionary
var chapter := 1
var won := false
var details := false
var elapsed := 0.
var duration := 3.
var clock := 0.
var started := false
var number: Label
var skip_hint: Label
var ornament: Control
var veil := ColorRect.new()
var fades := {}
var music := AudioStreamPlayer.new()
var bell := AudioStreamPlayer.new()
var tick := AudioStreamPlayer.new()

func _ready() -> void:
	super()
	veil.material = ShaderMaterial.new()
	veil.material.shader = preload("res://scripts/ui/ChapterVeil.gdshader")
	add_child(veil)
	veil.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	move_child(veil,1)
	for player in [music,bell,tick]:
		add_child(player)
		player.bus = &"BGM" if player==music else &"SFX"
	bell.stream = preload("res://assets/audio/results/bintang.wav")
	bell.volume_db = -9.
	bell.max_polyphony = 3
	tick.stream = preload("res://assets/audio/results/hitung.wav")
	tick.volume_db = -16.

func present(victory: bool, summary: Dictionary) -> void:
	won = victory
	data = summary
	chapter = clampi(int(data.get("stage",GameManager.current_stage)),1,4)
	duration = 3. if won else 2.
	elapsed = 0.
	started = false
	veil.material.set_shader_parameter("victory",won)
	var track = preload("res://assets/audio/results/pulih.ogg") if won else preload("res://assets/audio/results/kabut.ogg")
	music.stream = track.duplicate()
	music.stream.loop = true
	overview()
	show()

func center_text(y: int, height: int, value: String, pts: int, color: Color, at: float, title:=false) -> Label:
	var item := label(screen,Rect2(114,y,1052,height),value,pts,color,title,CENTER)
	fades[item] = at
	return item

func value(key: String) -> int:
	return int(data.get(key,0))

func plague() -> String:
	return "%.0f%%"%float(data.get("plague_meter",data.get("plague_percent",0)))

func ratio(a: String,b: String) -> String:
	return "%d / %d"%[value(a),value(b)]

func overview() -> void:
	details = false
	fades.clear()
	reset_page()
	ornament = Control.new()
	place(screen,ornament,Rect2(0,0,1280,720))
	ornament.draw.connect(draw_ornament)
	var accent := GOLD if won else ROSE
	center_text(38,36,"B A B    "+ROMAN[chapter]+"     ·     "+("S E L E S A I" if won else NAMES[chapter].to_upper()),17,accent,.01)
	center_text(79,74,TITLES[chapter] if won else "Kabut Teluh Meluas",52,PAPER,.055,true)
	if won:
		center_text(222,40,str(data.get("rank_title","")).split(" (")[0],22,GOLD,.36)
	else:
		center_text(156,68,"Wabah mencapai "+plague(),30,ROSE,.14,true)
		center_text(226,36,"Kembali dan putuskan kutukan di "+NAMES[chapter]+".",19,MUTED,.22)
	center_text(274,32,"S K O R    B A B",15,MUTED,.39)
	number = center_text(301,71,"0",50,PAPER,.4,true)
	var stats := [["Warga sembuh",ratio("cured_patients","total_patients")],["Wabah akhir",plague()],["Herbal ditemukan","%d / %d"%[int(data.get("discovered_count",GameManager.discovered_herbs.size())),AlchemyDatabase.herbs_list.size()]]]
	if not won:
		stats[1] = ["Racikan gagal",str(value("wrong_brew_count"))]
	if chapter==3:
		stats[1] = ["Segel terbuka",ratio("deactivated_seals","total_seals")]
	elif chapter==4:
		stats[0] = ["Perisai hancur",ratio("boss_shields_broken","boss_max_phases")]
	for i in 3:
		fades[label(screen,Rect2(250+i*260,385,260,32),stats[i][0],17,MUTED,false,CENTER)] = .57
		fades[label(screen,Rect2(250+i*260,417,260,40),stats[i][1],24,PAPER,true,CENTER)] = .57
	for i in range(1,5):
		var color := GOLD if i==chapter else (PAPER if i<chapter or (won and i==chapter+1) else MUTED)
		fades[label(screen,Rect2(140+250*(i-1),509,250,38),NAMES[i],18,color,false,CENTER)] = .68
	var caption: String = "Coba Lagi   ·   Bab "+ROMAN[chapter]
	if won:
		caption = "Saksikan Epilog" if chapter==4 else "Lanjut ke Bab "+ROMAN[chapter+1]+"   ·   "+NAMES[chapter+1]
	fades[button("primary",Rect2(380,563,520,55),caption,true,false,21)] = .82
	var options := {"detail":"Rincian Skor"}
	if won or chapter>1:
		options.secondary = "Ulangi Bab" if won else "Kembali ke Bab "+ROMAN[chapter-1]
	options.menu = "Menu Utama"
	var x := 640 - options.size()*112
	for id in options:
		fades[button(id,Rect2(x+4,632,216,46),options[id],false,true)] = .85
		x += 224
	skip_hint = label(screen,Rect2(396,624,488,48),"Klik atau tekan Enter untuk melewati animasi",16,MUTED,false,CENTER)
	animate(0.,true)


func draw_ornament() -> void:
	var t := elapsed/duration
	var gold := Color(GOLD if won else ROSE,smoothstep(0.,.16,t))
	for side in [-1,1]:
		var p := Vector2(640+side*196,56)
		ornament.draw_line(p,p+Vector2(148*side,0),Color(gold,gold.a*.5),1.,true)
		diamond(p,5.,gold)
	if won:
		for i in 42:
			var pos := Vector2(fposmod(i*247.2+13*sin(clock*.4+i),1280),720-fposmod(i*93.7+clock*(6+i%8),720))
			ornament.draw_circle(pos,1.+(i%3)*.35,Color(GOLD,(.22+.19*sin(i+clock))*gold.a),true,-1.,true)
		for i in 3:
			var earned := i<value("stars")
			var reveal := smoothstep(.15+i*.075,.25+i*.075,t)
			var radius := (30 if i==1 else 23)*reveal
			if radius<.1:
				continue
			var points := PackedVector2Array()
			var pos := Vector2(575+i*65,187 if i==1 else 196)
			for k in 10:
				points.append(pos+Vector2.UP.rotated(k*PI/5.)*radius*(.46 if k%2 else 1.))
			if earned:
				for halo in 6:
					ornament.draw_circle(pos,radius*(1.+halo*.16),Color(GOLD,.014))
				ornament.draw_colored_polygon(points,GOLD)
			points.append(points[0])
			ornament.draw_polyline(points,Color(GOLD,1. if earned else .38),1.5,true)
	var alpha := smoothstep(.68,.82,t)
	for i in 3:
		var p := Vector2(265+i*250,492)
		ornament.draw_line(p,p+Vector2(250,0),Color(GOLD,alpha*(.8 if i+1<chapter or (won and i+1==chapter) else .21)),2.,true)
	for i in range(1,5):
		var pos := Vector2(265+(i-1)*250,492)
		var ink := Color(GOLD if won or i!=chapter else ROSE,alpha)
		ornament.draw_circle(pos,11.,Color(INK,alpha))
		if i==chapter:
			ornament.draw_circle(pos,14.+sin(clock*2.),ink,false,1.3,true)
		diamond(pos,8.,Color(ink,alpha*(1. if i<=chapter or (won and i==chapter+1) else .36)))
		if i>chapter:
			diamond(pos,5.,Color(INK,alpha))

func diamond(p: Vector2, r: float, color: Color) -> void:
	ornament.draw_colored_polygon(PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r]),color)

func animate(previous: float, silent:=false) -> void:
	var t := elapsed/duration
	skip_hint.modulate.a = smoothstep(.1,.25,t)*(1.-smoothstep(.64,.8,t))
	dim.material.set_shader_parameter("focus",smoothstep(0.,1.,t))
	veil.modulate.a = .6+.4*smoothstep(0.,.33,t)
	for node in fades:
		node.modulate.a = smoothstep(fades[node],fades[node]+.14,t)
	var ratio_done := smoothstep(.4,.8,t)
	number.text = hud._format_score_number(roundi(value("total_score")*ratio_done))
	if silent:
		return
	if won:
		for i in value("stars"):
			var at := .2+i*.075
			if previous<at and at<=t:
				bell.pitch_scale = [1.,1.125,1.5][i]
				bell.play()
	if t>.4 and t<.8 and floori(elapsed*10)>floori(previous*duration*10):
		tick.play()

func _process(delta: float) -> void:
	if not is_visible_in_tree() or not hud.visible:
		return
	if not started:
		started = true
		hud._hud_surface.hide()
		music.volume_db = -28.
		music.play()
	if GameManager.returning_to_menu or GameManager.changing_chapter:
		music.volume_db = move_toward(music.volume_db,-50.,delta*36.)
		return
	music.volume_db = move_toward(music.volume_db,0.,delta*24.)
	if details:
		return
	clock += delta
	if elapsed<duration:
		var previous := elapsed/duration
		elapsed = minf(duration,elapsed+delta)
		animate(previous)
	ornament.queue_redraw()

func breakdown() -> void:
	details = true
	fades.clear()
	reset_page()
	frame("Rincian Skor   ·   Bab "+ROMAN[chapter])
	label(screen,Rect2(110,154,490,48),"Perolehan poin",26,GOLD,true)
	var y := 215
	for key in SCORES:
		if key=="investigation_points" and chapter!=2:
			continue
		if value(key)==0 and ((key=="seal_bonus_points" and chapter!=3) or (key=="boss_bonus_points" and chapter!=4) or (key=="cure_points" and chapter==4)):
			continue
		var amount := value(key)*(-1 if key=="penalty_points" else 1)
		label(screen,Rect2(110,y,359,34),SCORES[key],18)
		label(screen,Rect2(470,y,116,34),("+" if amount>0 else "")+hud._format_score_number(amount),18,WARN if amount<0 else MUTED,false,HORIZONTAL_ALIGNMENT_RIGHT)
		y += 43
	rule(screen,110,530,480)
	label(screen,Rect2(110,536,280,47),"Skor bab",23,GOLD,true)
	label(screen,Rect2(391,536,195,47),hud._format_score_number(value("total_score")),25,GOLD,true,HORIZONTAL_ALIGNMENT_RIGHT)
	label(screen,Rect2(660,154,499,48),NAMES[chapter],26,GOLD,true)
	var lines := ["Wabah akhir   "+plague(),"Racikan gagal   %d     ·     Toksik   %d"%[value("wrong_brew_count"),value("toxic_fail_count")]]
	if chapter<4:
		lines.append("Warga sembuh   "+ratio("cured_patients","total_patients"))
	if chapter==3:
		lines.append("Segel terbuka   "+ratio("deactivated_seals","total_seals"))
	if chapter==4:
		lines.append("Fase   %d     ·     Perisai hancur   "%value("boss_phase")+ratio("boss_shields_broken","boss_max_phases"))
	if won:
		lines.append("Bekal   %d herbal     ·     %d ramuan"%[value("carry_herb_stock"),value("carry_potion_count")])
	lines.append("Lontar   %d / %d herbal ditemukan"%[int(data.get("discovered_count",GameManager.discovered_herbs.size())),AlchemyDatabase.herbs_list.size()])
	for i in lines.size():
		label(screen,Rect2(660,215+i*34,504,34),lines[i],18)
	rule(screen,660,432,500)
	label(screen,Rect2(660,439,499,37),"Catatan Usada" if won else "Untuk percobaan berikutnya",20,GOLD,true)
	var tip := "Periksa kebutuhan pasien di Lontar Usada. Pilih ramuan yang memenuhi seluruh khasiat agar wabah cepat mereda."
	if chapter==4:
		tip = "Cek kebutuhan setiap fase di Lontar Usada sebelum memilih ramuan untuk mematahkan perisai."
	label(screen,Rect2(660,476,498,106),LORE[chapter] if won else tip,17,MUTED)


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not hud.visible or GameManager.returning_to_menu or GameManager.changing_chapter:
		return
	get_viewport().set_input_as_handled()
	var action := ""
	if event is InputEventMouse:
		var id := pointer(event) if elapsed>=duration else ""
		if not (event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT):
			return
		action = id
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode if event.keycode else event.physical_keycode:
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE: action = "back" if details else "primary"
			KEY_ESCAPE:
				if details:
					action = "back"
				else:
					return
			_: return
	else:
		return
	if elapsed<duration:
		elapsed = duration
		animate(0.,true)
		return
	match action:
		"primary": hud._on_end_primary_pressed()
		"secondary": hud._on_end_secondary_pressed()
		"menu": GameManager.go_to_main_menu()
		"detail": breakdown()
		"back","close": overview()
