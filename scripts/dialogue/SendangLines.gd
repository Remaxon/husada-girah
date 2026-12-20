extends RefCounted
## Naskah dialog Stage 2 (Pulau Sendang) untuk Mbok Ranti dan Ki Jaya.
## Seluruh teks dibuat polos tanpa tag warna BBCode.

const DIALOG_PATIENTS := ["patient_s2_4", "patient_s2_5"]


static func first_exam(patient_id: String, needs_west: bool, needs_east: bool, evidence: int) -> Array:
	if patient_id == "patient_s2_4":
		var clue_line := (
			"Aku biasa meramu obat, Ki Tabib… ini bukan sakit biasa. Dulu di hutan bambu barat tumbuh rimpang tajam dan kayu merah yang sanggup meluruhkan teluh seperti ini."
			if needs_west
			else "Aku biasa meramu obat, Ki Tabib… guratan hitam ini bukan sakit biasa. Ramuan penawar biasa tak akan cukup meluruhkannya."
		)
		return [
			["patient_s2_4", "sakit", "Uhuk… dadaku berat sekali, Ki Tabib. Napasku pendek, seperti masih menghirup kabut hutan."],
			["wira", "prihatin", "Jangan tergesa bicara, Mbok. Nadi dan lenganmu menandakan bisa sudah masuk ke darah, bahkan tampak urat menghitam di bawah kulitmu."],
			["patient_s2_4", "serius", clue_line],
			["wira", "serius", "Kucatat semua keluhanmu, Mbok. Akan kusiapkan perpaduan ramuan untuk meredakan napas, membersihkan darah, sekaligus meluruhkan Teluh Urat Hitam ini."],
		]

	var evidence_row: Array
	match evidence:
		GameManager.Evidence.SEARCH:
			evidence_row = ["patient_s2_5", "serius", "Kabar warga tentang hulu itu benar, Ki Tabib. Saat berjaga di jalur timur laut, kulihat sendiri asap tipis di tepi barat sendang berkabut sebelum pikiranku terbelenggu."]
		GameManager.Evidence.LOCATED:
			evidence_row = ["wira", "berpikir", "Kau sempat berjaga di dekat sendang berkabut, bukan? Bahula baru saja melihat kepulan asap di tepi barat sana — ia akan memeriksanya setelah keadaan aman."]
		GameManager.Evidence.VERIFIED:
			evidence_row = ["wira", "serius", "Tidak perlu kau memaksakan ingatanmu tentang tepi sendang, Ki Jaya. Bahula sudah memeriksa sumber asap di sana. Sekarang izinkan aku memulihkan dirimu dulu."]
		_:
			evidence_row = ["patient_s2_5", "serius", "Aku sedang berjaga di jalur timur laut… kulihat asap aneh mengepul dari dekat sendang berkabut. Setelah bau bakarnya tercium, kepalaku langsung kabur…"]

	var closing_line := (
		"Selain nyeri kepala dan gelisah, kesadaranmu terikat Belenggu Sukma. Aku perlu meracik penawar lengkap, termasuk bahan penjernih dari sekitar sendang berkabut."
		if needs_east
		else "Selain nyeri kepala dan gelisah, kesadaranmu terikat Belenggu Sukma. Kucatat seluruh keluhanmu agar racikannya tepat menuntaskan semuanya."
	)
	return [
		["patient_s2_5", "sakit", "Tahan dulu… kepalaku seperti dihimpit batu. Setiap kali kupejamkan mata, bisikan dan bayangan itu bercampur dengan ingatanku."],
		["wira", "prihatin", "Tenanglah, Ki Jaya. Namaku Wira. Jangan paksakan pikiranmu — ceritakan perlahan apa yang terakhir kauingat sebelum jatuh sakit."],
		evidence_row,
		["wira", "serius", closing_line],
	]


static func partial_reply(patient_id: String, remaining_symptoms: Array) -> Array:
	if patient_id == "patient_s2_4":
		var text := (
			"Sebagian sesak atau bisa mereda, tetapi guratan hitam ini masih menempel di kulitku."
			if "teluh_urat_hitam" in remaining_symptoms
			else "Guratan hitamnya sudah luruh, Ki Tabib, hanya sisa keluhan lain yang masih terasa."
		)
		return [["patient_s2_4", "sakit", text]]

	var jaya_text := (
		"Kepalaku sedikit lebih ringan, tetapi kabut di pikiranku masih membelenggu."
		if "belenggu_sukma" in remaining_symptoms
		else "Pikiranku sudah jauh lebih jernih, hanya sisa sakit tadi belum sepenuhnya pergi."
	)
	return [["patient_s2_5", "sakit", jaya_text]]


static func cured_reply(patient_id: String, evidence: int) -> Array:
	if patient_id == "patient_s2_4":
		return [
			["patient_s2_4", "sembuh", "Haah… akhirnya dadaku lapang kembali. Guratan hitam di lenganku pun mulai memudar."],
			["wira", "bahagia", "Syukurlah, Mbok Ranti. Beristirahatlah dulu di posko; biar kami yang menjaga warga lainnya."],
		]

	if evidence == GameManager.Evidence.VERIFIED:
		return [
			["patient_s2_5", "sembuh", "Kepalaku akhirnya jernih… rasa terhimpit dan bisikan itu sirna. Syukurlah bila sumber teluh di tepi sendang sudah kalian temukan, Ki Tabib."],
			["wira", "ramah", "Beristirahatlah, Ki Jaya. Keteranganmu membantu kami memahami apa yang terjadi di hulu."],
		]
	return [
		["patient_s2_5", "sembuh", "Kepalaku akhirnya jernih… bayangan dan bisikan itu sudah hilang. Terima kasih, Ki Tabib."],
		["patient_s2_5", "serius", "Jalur timur laut menuju sendang berkabut terasa tidak beres sejak asap itu muncul. Jika kalian melangkah ke sana, tetaplah waspada."],
	]


static func cured_greeting(patient_id: String) -> String:
	if patient_id == "patient_s2_4":
		return "Mbok Ranti: \"Napasku sudah lega, Ki Tabib. Semoga warga lain lekas pulih.\""
	return "Ki Jaya: \"Pikiranku sudah jernih lagi, Ki Tabib. Aku siap berjaga kembali.\""


static func all_samples() -> Array:
	var out: Array = []
	for needs_west in [true, false]:
		for row in first_exam("patient_s2_4", needs_west, false, GameManager.Evidence.UNKNOWN):
			out.append([row, "patient_s2_4"])
	for ev in [
		GameManager.Evidence.UNKNOWN,
		GameManager.Evidence.SEARCH,
		GameManager.Evidence.LOCATED,
		GameManager.Evidence.VERIFIED,
	]:
		for needs_east in [true, false]:
			for row in first_exam("patient_s2_5", false, needs_east, ev):
				out.append([row, "patient_s2_5"])
	for row in partial_reply("patient_s2_4", ["teluh_urat_hitam"]):
		out.append([row, "patient_s2_4"])
	for row in partial_reply("patient_s2_4", ["batuk_kabut"]):
		out.append([row, "patient_s2_4"])
	for row in partial_reply("patient_s2_5", ["belenggu_sukma"]):
		out.append([row, "patient_s2_5"])
	for row in partial_reply("patient_s2_5", ["nyeri_kepala"]):
		out.append([row, "patient_s2_5"])
	for row in cured_reply("patient_s2_4", GameManager.Evidence.UNKNOWN):
		out.append([row, "patient_s2_4"])
	for ev in [GameManager.Evidence.UNKNOWN, GameManager.Evidence.VERIFIED]:
		for row in cured_reply("patient_s2_5", ev):
			out.append([row, "patient_s2_5"])
	return out
