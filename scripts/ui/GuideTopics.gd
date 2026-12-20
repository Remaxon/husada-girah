extends RefCounted
## Judul, pengantar, lalu pasangan penanda dan penjelasan.
const TOPICS := [
	["Dasar Permainan", "Di Dukuh Wates, tugas pertamamu adalah menyembuhkan warga sebelum wabah mencapai 100%.", [
		["Periksa", "Dekati warga sebagai Wira dan tekan E untuk mengenali gejalanya."],
		["Cari bahan", "Tekan L dan cari herbal yang sesuai dengan gejala warga di Lontar Usada."],
		["Jelajahi", "Pilih Bahula dengan Tab. Petik herbal dengan E, lalu kembali ke Wira."],
		["Obati", "Racik obat dengan R. Dekati pasien dan tekan E untuk memberikan ramuan."],
		["Lanjutkan", "Setelah semua warga sembuh, pergilah ke gerbang utara."]
	]],
	["Mengenal Karakter", "Wira dan Bahula saling melengkapi. Tekan Tab untuk berganti tokoh saat menjelajah.", [
		["Tabib Wira", "Periksa warga, pelajari gejala, lalu racik dan berikan obat yang sesuai."],
		["Mpu Bahula", "Jelajahi hutan, hadapi musuh dengan keris, dan kumpulkan herbal untuk Wira."],
		["Serah terima", "Dekati Wira sebagai Bahula. Herbal dari kantong Bahula akan berpindah ke persediaan Wira secara otomatis."]
	]],
	["Kontrol Permainan", "Gunakan tombol berikut saat menjelajahi Girah.", [
		["WASD / Panah", "Bergerak"],
		["Shift", "Tahan sambil bergerak untuk berlari"],
		["Tab", "Berganti antara Wira dan Bahula"],
		["E", "Memeriksa, memetik, atau mengobati"],
		["R", "Membuka kuali untuk meracik obat"],
		["L", "Membuka Lontar Usada"],
		["Spasi", "Menebas dengan keris Bahula"],
		["Klik kanan", "Menghindar sebagai Bahula"],
		["Esc", "Menjeda permainan"]
	]],
	["Pertarungan", "Gunakan Mpu Bahula saat melewati wilayah berbahaya. Perhatikan nama merah dan bilah nyawa musuh.", [
		["Tab", "Beralih dari Wira ke Bahula sebelum mendekati musuh."],
		["Spasi", "Dekati musuh dan tebas dengan keris. Amati sisa nyawanya sebelum menyerang lagi."],
		["Klik kanan", "Bergerak menjauh sambil menghindar untuk keluar dari jangkauan serangan."],
		["Saat terluka", "Jaga nyawa Bahula. Jika terpaksa mundur, ia bisa kehilangan herbal dan wabah akan meningkat."]
	]],
	["Peracikan Obat", "Sebagai Wira, periksa pasien dengan E sebelum memilih bahan untuk ramuan.", [
		["Lontar Usada", "Tekan L untuk mencari herbal yang khasiatnya sesuai dengan gejala pasien."],
		["Kuali", "Tekan R dan pilih dua atau tiga herbal dari persediaan Wira."],
		["Racun", "Tanpa penawar, bahan beracun akan terbuang dan wabah naik 5 poin."],
		["Persediaan", "Kamu bisa membawa tiga botol. Gunakan atau buang satu jika penuh."],
		["Pengobatan", "Pilih ramuan yang sesuai, dekati pasien yang sudah diperiksa, lalu tekan E."]
	]],
	["Sistem Wabah", "Pantau indikator wabah selama bermain. Jika mencapai 100%, kamu gagal menyelesaikan bab.", [
		["Waktu", "Wabah terus menyebar selama masih ada tugas yang belum selesai."],
		["Pengobatan", "Sembuhkan warga untuk menurunkan wabah. Cocokkan khasiat obat dengan gejala pasien."],
		["Risiko", "Racikan beracun tanpa penawar dan mundurnya Bahula dapat mempercepat penyebaran wabah."],
		["Jeda", "Buka Lontar Usada dengan L untuk membaca khasiat herbal saat laju wabah dijeda."]
	]],
	["Penanda Karakter", "Warna nama di atas tokoh menunjukkan peran atau kondisi mereka.", [
		["Hijau", "Tokoh yang sedang kamu kendalikan", "#7cff9e"],
		["Biru", "Rekan yang sedang tidak kamu kendalikan", "#75c8ff"],
		["Ungu", "Warga sakit yang belum diperiksa", "#ea8cff"],
		["Kuning emas", "Pasien yang sudah diperiksa dan siap diobati", "#ffe070"],
		["Putih", "Warga sehat atau sudah sembuh", "#fffaf1"],
		["Merah", "Musuh dengan bilah nyawa di atas kepalanya", "#ff7770"]
	]],
	["Kamera", "Sesuaikan sudut pandang dan arah gerak agar kamu lebih mudah menjelajah.", [
		["Roda mouse", "Gulir ke atas untuk mendekat atau ke bawah untuk menjauh."],
		["F1 / F2 / F3", "Pilih salah satu dari tiga posisi kamera yang tersedia."],
		["F4", "Beralih antara proyeksi perspektif dan ortografis."],
		["F7", "Ubah acuan arah gerak WASD terhadap kamera atau dunia."],
		["F8", "Tampilkan atau sembunyikan garis tinta pada objek."]
	]]
]
