extends RefCounted
## Naskah dialog Ratna Manggali Stage 3 (Inti Desa Girah & Pedepokan).
## Seluruh teks dibuat polos tanpa tag warna BBCode.


static func intro() -> Array:
	return [
		["ratna", "prihatin", "Mpu Bahula… Tabib Wira. Syukurlah kalian berhasil mencapai Inti Desa Girah. Kabut kutukan kini menyelimuti seluruh dukuh dan warga kami.", "wira", "prihatin"],
		["wira", "serius", "Kami menelusuri jejak teluh dari Sendang Hulu hingga ke sini, Ratna. Di manakah sumber kutukan yang masih menggerogoti desa ini?", "wira"],
		["ratna", "serius", "Di balik tembok batu utara terbentang pelataran pedepokan ibuku. Tiga Batu Segel Lipyakara ditanam di sana — dua di sayap barat dan timur, satu lagi di ngarai menuju Mulut Gua Kala Gandamayu.", "wira"],
		["bahula", "serius", "Jika ketiganya mengunci mulut gua menuju tempat Calon Arang, biarlah aku yang melintasi pelataran utara untuk memadamkannya.", "bahula"],
		["ratna", "prihatin", "Setiap batu segel yang padam akan memperlambat laju wabah. Namun waspadalah — Murid Teluh Girah menembakkan kabut kembar di pelataran, dan Roh Penjaga Lipyakara di ngarai akan berpendar kuning sebelum menerjang lurus.", "bahula", "waspada"],
		["ratna", "serius", "Sementara bagi warga yang terbelenggu Kutukan Kabut, Tabib Wira, ramuan biasa tak lagi mempan. Mereka membutuhkan paduan penawar racun dan herbal suci seperti Daun Bidara, Kayu Cendana, atau Bunga Kenanga.", "wira", "berpikir"],
		["wira", "serius", "Kucatat, Ratna. Temu Putih, Pasak Bumi, dan Kulit Pule juga akan sangat membantu — dan kami akan berhati-hati terhadap Biji Kecubung yang beracun. Mari kita mulai, Bahula.", "wira"],
	]


static func revisit(left_actor: String, remaining_seals: int, remaining_patients: int) -> Array:
	var calm_face := "lega" if left_actor == "bahula" else "ramah"
	if remaining_seals <= 0 and remaining_patients <= 0:
		return [
			["ratna", "lega", "Seluruh warga telah pulih dan ketiga batu segel telah runtuh. Segel di Mulut Gua Kala Gandamayu kini terbuka.", left_actor, calm_face],
			["ratna", "serius", "Ibuku menanti di Gua Altar Dewi Durga di dalam sana. Melangkahlah ke utara — aku akan menemui kalian kembali di pelataran gua.", left_actor],
		]
	if remaining_patients <= 0:
		return [
			["ratna", "lega", "Syukurlah seluruh warga Inti Desa Girah telah tertolong. Napas desa ini mulai terasa lebih ringan.", left_actor, calm_face],
			["ratna", "serius", "Masih ada %d Batu Segel Lipyakara yang menyala di pelataran utara. Padamkan sisanya agar Mulut Gua Kala Gandamayu terbuka." % remaining_seals, left_actor],
		]
	if remaining_seals <= 0:
		return [
			["ratna", "lega", "Ketiga batu segel telah padam dan tekanan kabut di desa ini sudah jauh melemah.", left_actor, calm_face],
			["ratna", "prihatin", "Tolong tuntaskan pengobatan %d warga desa yang masih sakit sebelum kalian melangkah ke Mulut Gua Kala Gandamayu." % remaining_patients, left_actor],
		]
	var reply_row: Array = (
		["bahula", "serius", "Akan kubuka jalan di pelataran utara dan kupadamkan sisa batu segel itu, Ratna.", "bahula"]
		if left_actor == "bahula"
		else ["wira", "serius", "Aku akan meracik penawar untuk warga yang tersisa selagi Bahula menembus pelataran utara.", "wira"]
	)
	return [
		["ratna", "serius", "Masih ada %d Batu Segel yang menyala di utara dan %d warga desa yang menanti pengobatan. Daun Bidara tumbuh di barat, Kayu Cendana di ngarai utara, dan Bunga Kenanga di sekitar desa serta timur — hindari Biji Kecubung." % [remaining_seals, remaining_patients], left_actor, "serius"],
		reply_row,
	]


static func all_samples() -> Array:
	var out: Array = []
	for row in intro():
		out.append(row)
	for left_actor in ["wira", "bahula"]:
		for pair in [[3, 6], [2, 0], [0, 2], [0, 0]]:
			for row in revisit(left_actor, int(pair[0]), int(pair[1])):
				out.append(row)
	return out
