extends RefCounted
## Read the current chapter only. The menu archive stays independent of progress.
const Cases = preload("res://scripts/ui/ArchiveCases.gd")
const FILTERS := {
	"stage":"Herbal di Bab Ini", "owned":"Di Kantong", "all":"Semua Herbal",
	"empon_empon":"Empon-Empon", "daun_berkhasiat":"Daun", "akar_batang_kulit":"Akar & Kayu",
	"rempah_biji":"Rempah & Biji", "bunga_buah_sakral":"Bunga & Sakral", "toksik":"Herbal Toksik"
}
const GUIDES := [
	["Dasar Peracikan","Dekati warga sebagai Wira dan tekan E untuk memeriksa gejalanya. Pilih dua atau tiga herbal di Kuali dengan R. Tekan E di dekat pasien untuk memberikan ramuan yang dipilih."],
	["Kombinasi Gejala","Penuhi semua efek yang tercantum pada diagnosis dengan satu ramuan. Satu bahan bisa menyumbang beberapa efek. Jika pasien pulih sebagian, cukup tangani gejala yang tersisa."],
	["Bahan Toksik & Penawar","Dalam permainan, bahan Toksik memerlukan satu bahan berefek Penawar Racun dalam racikan yang sama. Tanpanya, bahan terbuang, wabah naik 5 poin dan skor berkurang 50. Periksa juga semua efek yang dibutuhkan pasien."]
]


static func in_chapter(h: Dictionary) -> bool:
	# JSON numbers are floats, while the chapter number is an integer.
	for chapter in h.stages:
		if int(chapter) == GameManager.current_stage:
			return true
	return false


static func herbs(category: String) -> Array:
	var result := []
	for h in AlchemyDatabase.herbs_list:
		if category == "all" or h.category == category \
				or (category == "stage" and in_chapter(h)) \
				or (category == "owned" and GameManager.get_herb_count(h.id) > 0) \
				or (category == "toksik" and "toksik" in h.effect_tags):
			result.append(h)
	return result


static func records() -> Array:
	var result := []
	for entry in Cases.ALL:
		if entry.chapter != GameManager.current_stage:
			continue
		var name: String = entry.name
		var record: Dictionary = GameManager.diagnosed_patients.get(entry.id,{})
		if GameManager.is_boss_stage:
			var phase := int(entry.id.trim_prefix("phase_"))
			if phase < GameManager.boss_phase:
				record = {"symptoms":[], "cured":true}
			elif phase == GameManager.boss_phase:
				record = GameManager.diagnosed_patients.get("boss_calon_arang",{})
			if record.is_empty():
				name = "Fase %d" % phase
		var known := not record.is_empty()
		var symptoms: Array = record.get("symptoms",[])
		var done: bool = record.get("cured",false)
		var status := "Belum diperiksa"
		if GameManager.is_boss_stage:
			status = "Selesai" if done else ("Aktif" if known else "Terkunci")
		elif known:
			status = "Sembuh" if done else ("Pulih sebagian" if symptoms.size() < entry.symptoms.size() else "Diperiksa")
		var options: Array = entry.options if known else []
		# Avoid sending Bahula back out when the teluh has already been removed.
		if known and not done and symptoms.size() < entry.symptoms.size():
			if entry.id == "patient_s2_4" and "teluh_urat_hitam" not in symptoms:
				options = [["temulawak","jahe_merah"],["jeruk_nipis","daun_saga"]]
			elif entry.id == "patient_s2_5" and "belenggu_sukma" not in symptoms:
				options = [["cengkeh","pegagan"],["lempuyang","ketumbar"]]
			elif symptoms == ["teluh_urat_hitam"]:
				options = [["bangle","kayu_secang"],["bangle","jeruk_nipis"],["kayu_secang","jeruk_nipis"]]
			elif symptoms == ["belenggu_sukma"]:
				options = [["biji_pala","kumis_kucing"],["biji_pala","cengkeh"],["kumis_kucing","pegagan"]]
		result.append({"id":entry.id, "name":name, "known":known, "done":done, "status":status,
			"symptoms":symptoms, "options":options})
	return result


static func effects(symptoms: Array) -> String:
	var labels := PackedStringArray()
	for tag in AlchemyDatabase.get_required_tags_for_symptoms(symptoms):
		labels.append(AlchemyDatabase.get_tag_label(tag))
	return "   ·   ".join(labels)


static func missing(ids: Array) -> String:
	var required := {}
	for id in ids:
		required[id] = required.get(id,0)+1
	var names := PackedStringArray()
	for id in required:
		var count: int = required[id] - GameManager.get_herb_count(id)
		if count > 0:
			names.append("%d %s" % [count,AlchemyDatabase.get_herb_name(id)])
	return "Kurang " + ", ".join(names) if names.size() else "Siap diracik"
