extends RefCounted
## Naskah dialog Stage 4 (Gua Altar Dewi Durga — Ratna Manggali & Final Boss Calon Arang).
## Seluruh teks dibuat polos tanpa tag warna BBCode.


static func intro() -> Array:
	return [
		["ratna", "prihatin", "Tabib Wira, Mpu Bahula… aku menyusul dari Desa Girah dengan membawa Prasasti dan Gulungan Mantra titipan Mpu Bharada dari Lemah Tulis.", "wira", "ratna", "serius"],
		["ratna", "serius", "Lingkaran mantra di serambi selatan ini menjaga kalian tetap aman selagi meracik obat. Namun di balik kabut utara sana, ibuku sudah sepenuhnya dikuasai Kitab Lipyakara.", "wira", "ratna", "serius"],
		["ratna", "prihatin", "Aku mohon… jangan bunuh ibuku. Tebas dan tahan amarahnya di aula gua hingga ia kehabisan tenaga dan tersungkur goyah.", "bahula", "ratna", "serius"],
		["ratna", "serius", "Begitu ibuku tersungkur, kabut pemisah aula akan padam selama dua puluh detik. Saat itulah Tabib Wira harus berlari masuk dan melempar Penawar Suci untuk meluruhkan kutukannya.", "wira", "ratna", "serius"],
		["bahula", "serius", "Biar aku yang maju menghadapi amarahnya di aula. Siapkan Penawar Suci di serambi, Wira — begitu kabut terbuka, segera maju.", "bahula", "ratna", "serius"],
		["wira", "serius", "Kami berjanji berusaha menyadarkannya, Ratna. Mari kita akhiri wabah Girah di sini.", "wira", "ratna", "lega"],
		["calon_arang", "murka", "Berani benar utusan Lemah Tulis dan seorang tabib desa menginjakkan kaki di Altar Dewi Durga. Kabut Lipyakara akan menelan kalian bersama Girah!", "bahula", "calon_arang", "waspada"],
		["bahula", "serius", "Kutukanmu berakhir malam ini, Calon Arang. Bertahanlah di serambi, Wira — aku maju!", "bahula", "calon_arang", "murka"],
	]


static func revisit(left_actor: String, phase: int, vulnerable: bool, has_potion: bool) -> Array:
	var reply_row: Array = (
		["bahula", "serius", "Akan kutahan amarahnya di aula sampai ia kembali goyah, Ratna.", "bahula", "ratna", "serius"]
		if left_actor == "bahula"
		else ["wira", "serius", "Akan kusiapkan Penawar Suci yang tepat di serambi ini, Ratna.", "wira", "ratna", "serius"]
	)
	if vulnerable:
		if has_potion:
			return [
				["ratna", "serius", "Kabut pemisah aula sedang padam dan Penawar Suci kalian sudah siap! Cepat maju mendekati ibuku dan tekan [E] untuk melemparkannya!", left_actor, "ratna", "serius"],
				reply_row,
			]
		return [
			["ratna", "prihatin", "Ibuku sedang tersungkur dan kabut aula terbuka, tetapi kalian belum memegang Penawar Suci! Cepat buka Kuali [R] sesuai gejala fase ini lalu maju melemparnya!", left_actor, "ratna", "waspada" if left_actor == "bahula" else "serius"],
			reply_row,
		]
	if phase == 1:
		return [
			["ratna", "serius", "Kabut Amarah menyelimuti ibuku. Padukan Kayu Cendana dengan Jahe Merah atau Daun Bidara dengan Kencur, lalu tugaskan Mpu Bahula menguras amarahnya di aula.", left_actor, "ratna", "serius"],
			reply_row,
		]
	if phase == 2:
		return [
			["ratna", "prihatin", "Bisa Lipyakara membuat serangan ibuku makin rapat. Racik Daun Bidara dengan Brotowali atau Bunga Wijaya Kusuma dengan Cengkeh sebelum ia kembali goyah.", left_actor, "ratna", "serius"],
			reply_row,
		]
	return [
		["ratna", "prihatin", "Inilah murka puncak Walu Nateng Girah. Padukan Bunga Wijaya Kusuma dengan Melati atau Kayu Cendana dengan Sambiloto untuk menyadarkan ibuku sepenuhnya.", left_actor, "ratna", "serius"],
		reply_row,
	]


static func phase_transition(next_phase: int) -> Array:
	if next_phase == 2:
		return [
			["calon_arang", "murka", "Cih… ramuan rendahan itu berani mengikis kabutku? Kalian belum melihat keganasan Bisa Lipyakara!", "bahula", "calon_arang", "waspada"],
			["bahula", "serius", "Penawarmu bekerja, Wira! Hati-hati — serangannya makin cepat. Racik penawar baru sementara aku menahannya!", "bahula", "calon_arang", "murka"],
		]
	return [
		["calon_arang", "murka", "Cukup! Akan kulepaskan seluruh murka Walu Nateng Girah di hadapan Dewi Durga — tiada satu pun yang keluar hidup-hidup!", "ratna", "calon_arang", "prihatin"],
		["ratna", "prihatin", "Ibu, hentikan! Tabib Wira, Mpu Bahula… ini amarah terakhirnya. Bertahanlah satu kali lagi demi menyelamatkan ibuku dan Girah!", "ratna", "calon_arang", "murka"],
	]


static func repentance() -> Array:
	return [
		["calon_arang", "sadar", "Agh… kabut itu… menghilang. Ratna… anakku… apa yang telah kulakukan kepada Desa Girah selama ini?", "ratna", "calon_arang", "prihatin"],
		["ratna", "prihatin", "Ibu… akhirnya Ibu kembali sadar. Amarah Kitab Lipyakara sudah luruh berkat Penawar Suci Tabib Wira dan keteguhan Mpu Bahula.", "ratna", "calon_arang", "sadar"],
		["calon_arang", "sadar", "Aku membiarkan dendam membutakan hatiku hingga mencelakai warga yang tak bersalah… maafkan ibumu ini, Ratna. Maafkan aku, kalian berdua.", "ratna", "calon_arang", "lega"],
		["wira", "ramah", "Ilmu Usada hadir untuk menyembuhkan, bukan membalas dendam. Berdirilah, Nyi Calon Arang — fajar baru telah tiba bagi Desa Girah dan Kahuripan.", "wira", "calon_arang", "sadar"],
	]


static func all_samples() -> Array:
	var out: Array = []
	for row in intro():
		out.append(row)
	for left_actor in ["wira", "bahula"]:
		for phase in [1, 2, 3]:
			for row in revisit(left_actor, phase, false, false):
				out.append(row)
		for has_potion in [true, false]:
			for row in revisit(left_actor, 1, true, has_potion):
				out.append(row)
	for next_phase in [2, 3]:
		for row in phase_transition(next_phase):
			out.append(row)
	for row in repentance():
		out.append(row)
	return out
