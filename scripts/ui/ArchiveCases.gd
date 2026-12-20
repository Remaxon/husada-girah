extends RefCounted
## Snapshot of the initial diagnoses. ArchiveGate compares these IDs and symptoms
## with the actual stage scenes so browsing never loads a level or its assets.
const ALL := [
	{"chapter": 1, "id": "patient_1", "name": "Pak Kartono",
		"symptoms": ["demam_panas","mual_perut"],
		"options": [["asam_jawa","kunyit"],["meniran","temulawak"]]},
	{"chapter": 1, "id": "patient_2", "name": "Mbok Sari",
		"symptoms": ["batuk_kabut","luka_ruam"],
		"options": [["jahe_merah","kunyit"],["daun_sirih","kunyit"]]},
	{"chapter": 1, "id": "patient_3", "name": "Nyi Warni",
		"symptoms": ["menggigil_beku","bengkak_sendi"],
		"options": [["jahe_merah","kunyit"],["kencur","asam_jawa"]]},
	{"chapter": 1, "id": "patient_4", "name": "Kang Jaka",
		"symptoms": ["demam_panas","racun_darah","igau_resah"],
		"options": [["sambiloto","pegagan"],["asam_jawa","temulawak","bunga_melati"]]},
	{"chapter": 2, "id": "patient_s2_1", "name": "Ki Taruna",
		"symptoms": ["racun_darah","mual_perut"],
		"options": [["temulawak","kunyit"],["temu_ireng","daun_jambu_biji"]]},
	{"chapter": 2, "id": "patient_s2_2", "name": "Nyi Sekar",
		"symptoms": ["nyeri_kepala","bengkak_sendi"],
		"options": [["cengkeh","kunyit"],["lempuyang","daun_salam"]]},
	{"chapter": 2, "id": "patient_s2_3", "name": "Pak Darma",
		"symptoms": ["igau_resah","demam_panas"],
		"options": [["pegagan","asam_jawa"],["biji_pala","daun_saga"]]},
	{"chapter": 2, "id": "patient_s2_4", "name": "Mbok Ranti",
		"symptoms": ["racun_darah","batuk_kabut","teluh_urat_hitam"],
		"options": [["bangle","jeruk_nipis"],["kayu_secang","jeruk_nipis"]]},
	{"chapter": 2, "id": "patient_s2_5", "name": "Ki Jaya (Penjaga)",
		"symptoms": ["nyeri_kepala","igau_resah","belenggu_sukma"],
		"options": [["biji_pala","cengkeh"],["kumis_kucing","bangle"]]},
	{"chapter": 3, "id": "warga_s3_1", "name": "Mbah Karto",
		"symptoms": ["kutukan_kabut","demam_panas"],
		"options": [["daun_bidara","sambiloto"],["kayu_cendana","brotowali"]]},
	{"chapter": 3, "id": "warga_s3_2", "name": "Nyi Laksmi",
		"symptoms": ["kutukan_kabut","igau_resah","nyeri_kepala"],
		"options": [["daun_bidara","brotowali"],["kayu_cendana","sambiloto","cengkeh"]]},
	{"chapter": 3, "id": "warga_s3_3", "name": "Ki Suro",
		"symptoms": ["racun_darah","bengkak_sendi"],
		"options": [["temulawak","kunyit"],["temu_putih","jahe_merah"]]},
	{"chapter": 3, "id": "warga_s3_4", "name": "Mbok Darmi",
		"symptoms": ["kutukan_kabut","batuk_kabut"],
		"options": [["daun_bidara","sambiloto","jahe_merah"],["kayu_cendana","temulawak","kencur"]]},
	{"chapter": 3, "id": "warga_s3_5", "name": "Ki Wiro",
		"symptoms": ["lemah_lesu","mual_perut","demam_panas"],
		"options": [["temulawak","sambiloto"],["kunyit","pasak_bumi"]]},
	{"chapter": 3, "id": "warga_s3_6", "name": "Nyi Endang",
		"symptoms": ["menggigil_beku","luka_ruam"],
		"options": [["jahe_merah","kunyit"],["kencur","bunga_melati"]]},
	{"chapter": 4, "id": "phase_1", "name": "Fase 1 · Kabut Amarah",
		"symptoms": ["segel_durga","batuk_kabut"],
		"options": [["kayu_cendana","jahe_merah"],["daun_bidara","kencur"]]},
	{"chapter": 4, "id": "phase_2", "name": "Fase 2 · Bisa Lipyakara",
		"symptoms": ["kutukan_kabut","nyeri_kepala","luka_ruam"],
		"options": [["daun_bidara","brotowali"],["bunga_wijayakusuma","cengkeh"]]},
	{"chapter": 4, "id": "phase_3", "name": "Fase 3 · Murka Walu Nateng Girah",
		"symptoms": ["segel_durga","racun_darah","demam_panas"],
		"options": [["bunga_wijayakusuma","bunga_melati"],["kayu_cendana","sambiloto"]]},
]


static func title(entry: Dictionary) -> String:
	return "Bab %d  ·  %s" % [entry.chapter, entry.name]


static func effects(entry: Dictionary) -> Array[String]:
	return AlchemyDatabase.get_required_tags_for_symptoms(entry.symptoms)


static func formula(ids: Array) -> String:
	var names := PackedStringArray()
	for id in ids:
		names.append(AlchemyDatabase.get_herb_name(id))
	return " + ".join(names)
