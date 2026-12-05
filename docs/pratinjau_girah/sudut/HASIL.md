# Pratinjau sudut Stage 1 Husada Girah

Buka `res://scenes/preview/Stage01_SudutGirah.tscn` di Godot dan tekan **F6**. Pratinjau dimulai di dekat balai dengan Wira, kamera selatan, dan sprite poles. Zoom setiap varian 1,15× dan skala ilustrasi kedua tokoh 0,76×.

| Tombol | Fungsi |
|---|---|
| 1, 2, 3 | Selatan, 30° ke timur, 45° ke timur. Tokoh tetap di koordinat yang sama. |
| P atau F7 | Bandingkan atlas ilustrasi asli dan versi poles. |
| 4, 5, 6 | Lompat ke depan balai, mulut koridor, atau dek jembatan utara untuk mengulang pengamatan. Tombol 6 mengalihkan kendali ke Bahula bila Wira sedang aktif. |
| WASD, Shift, Tab | Bergerak relatif terhadap layar, sprint, dan berganti tokoh. |
| Spasi, klik kanan | Tebas dan dash Bahula dengan aturan Stage 1. |

## Pilihan sudut

**Saya memilih 30° untuk lintasan uji.** Dari depan balai, pintu, tiang teras, dan dinding samping terbaca sekaligus. Dari tengah dek, pagar jauh dan pagar dekat terpisah jelas dan kedua pangkal masuk bingkai. Utara dunia bergerak ke kanan atas layar. Minimap tetap menempatkan gerbang di utara.

| Sudut | Balai dan simpang | Mulut koridor dan jembatan |
|---|---|---|
| 0° | Bidang depan balai paling lebar. Perubahan arah di simpang terutama terbaca dari batas jalan. | Mulut koridor tampak lurus ke atas. Kedua pagar jembatan hampir mendatar. |
| 30° | Serambi masih cukup lebar untuk melihat tokoh melintas di depan pintu. Jalan keluar simpang terlihat sebelum belok. | Di antara dua patok, jalur yang bisa dimasuki Wira mudah diikuti. Arah panjang dek terbaca dari susunan papan dan pagar. |
| 45° | Garis atap dan teras lebih curam. Dari titik yang sama, pintu terlihat lebih sempit dan tokoh lebih dekat ke bagian bawah bingkai. | Kedua ujung dek terlihat dari tengah. Kelanjutan jalan ke timur turun lebih tajam menuju panel kanan dan bilah bawah. |

Pada kedua resolusi, HUD tetap memakai susunan Stage 1. Dari pusat jembatan, bidang dek berada di luar panel diagnosis. Setelah keluar ke timur, sebagian jalan lanjutan mendekati tepi panel itu. Di 960 × 540 tulisan dan wajah juga menempati lebih sedikit piksel fisik. Pada lintasan yang diuji, tidak ada kebutuhan memindah jalan atau collider. Patok di tepi kabut digambar tegak dengan kaki pada batas dunia. Kabutnya sendiri mengikuti bidang tanah. Pembacaan bangunan lain di luar lintasan masih perlu ditinjau sebelum memakai sudut ini di seluruh desa.

[Lembar tiga sudut pada 1280 × 720](sudut-1280.jpg) · [Lembar tiga sudut pada 960 × 540](sudut-960.jpg) · [Rekaman dari Godot](lintasan.mp4)

## Wira dan Bahula

Dalam rekaman terakhir, badan Wira lebih ramping di samping Pak Kartono. Pada tangkapan sebelum penggantian, iket, kepala, kain dan tas membentuk siluet yang lebih dekat dengan ilustrasi warga. Dasar pratinjau adalah kedua atlas `langkah.svg` di `assets/stage01/girah`. Palet, garis luar, ukuran sel 128 piksel, dan titik telapak (64, 92) berasal dari sumber tersebut. [Cuplikan rekaman terakhir](rekaman.jpg) · [Tangkapan acuan sebelumnya](../tokoh/sebelum-PlayerTabib-1280.png)

Pada diam depan dan serong depan, polesannya melunakkan rahang, merapikan alis dan hidung, serta menyambungkan kepala ke bahu. Pada jalan samping dan diagonal, siku dibentuk ulang pada profil, lutut mengikuti lintasan kaki, dan fase tumpu mengikuti jarak perpindahan di layar. Setiap siklus yang dipoles mempunyai 12 sampel kaki. Busana dan ayunan badan memakai gambar atlas lama. Tas sirih dan sarung keris diposisikan per arah, termasuk saat sebagian aksesori tertutup badan di sisi jauh.

**Yang masih perlu dipoles** ialah gerak bahu dan ayunan kain di antara enam gambar badan lama. Kaki mempunyai lebih banyak sampel sehingga perbedaan itu tampak saat gerak diperlambat. Sprint, jalan lurus depan–belakang, dan sebagian besar pose diam masih memakai bentuk dan ritme sumber. Pada lembar pose, kolom bergerak dari depan, serong kanan, samping kanan, hingga belakang lalu kembali melalui kiri. Tiga baris memperlihatkan diam dan dua fase jalan.

[Bandingkan wajah dan siluet](tokoh.jpg) · [Lembar Wira](PlayerTabib-pose.png) · [Lembar Bahula](PlayerBahula-pose.png)

## Bukti dari viewport

Semua PNG berikut diambil dengan HUD aktif. Titik dunia untuk perbandingan sudut adalah balai (1450, 3915), koridor (1600, 2748), dan jembatan (2476, 1560). Batas kamera di tepi peta bisa mengubah letak tokoh di layar ketika sudut diganti. Perbandingan sprite memakai titik terpisah (1640, 3815) supaya wajah jelas.

| Lokasi | 1280 × 720 | 960 × 540 |
|---|---|---|
| Balai | [0°](balai-00-1280.png) · [30°](balai-30-1280.png) · [45°](balai-45-1280.png) | [0°](balai-00-960.png) · [30°](balai-30-960.png) · [45°](balai-45-960.png) |
| Mulut koridor | [0°](koridor-00-1280.png) · [30°](koridor-30-1280.png) · [45°](koridor-45-1280.png) | [0°](koridor-00-960.png) · [30°](koridor-30-960.png) · [45°](koridor-45-960.png) |
| Jembatan utara | [0°](jembatan-00-1280.png) · [30°](jembatan-30-1280.png) · [45°](jembatan-45-1280.png) | [0°](jembatan-00-960.png) · [30°](jembatan-30-960.png) · [45°](jembatan-45-960.png) |
| Wira | [Asli](PlayerTabib-asli-1280.png) · [Poles](PlayerTabib-poles-1280.png) | [Asli](PlayerTabib-asli-960.png) · [Poles](PlayerTabib-poles-960.png) |
| Bahula | [Asli](PlayerBahula-asli-1280.png) · [Poles](PlayerBahula-poles-1280.png) | [Asli](PlayerBahula-asli-960.png) · [Poles](PlayerBahula-poles-960.png) |

## Pengujian

Godot menjalankan input pada scene turunan Stage 1 dengan physics, AI, dan HUD permainan. Skenario menempatkan tokoh di awal setiap lintasan agar pengujian dapat diulang. Film memakai input jalan, sprint, belok, serta Tab pergi dan kembali. Bahula ditempatkan di tepi sungai sebelum Tab jarak jauh.

| Pemeriksaan | Hasil di kedua resolusi |
|---|---|
| Gerak dan animasi | Kedua tokoh menampilkan 12 sampel pada siklus samping, serong depan, dan serong belakang yang diuji. Tombol P menukar atlas. Tombol 1–3 mempertahankan posisi dunia. |
| Balai dan tikungan | Pemeriksaan depan dan belakang membandingkan urutan gambar dengan kaki pemain. Jangkar telapak tetap berimpit dengan origin badan. Saat sprint mendekati simpang, titik pada jalan sesudah belokan masuk area bebas HUD sebelum input belok 90°. |
| Penyeberangan | Bahula dapat melintas ke timur dan ke barat di dalam dek. Pendekatan dari luar dek tertahan di tepi air. Wira tertahan di sisi luar mulut hutan dan dapat masuk melalui tengah koridor. |
| Kontrol dan arah | W bergerak ke atas layar pada ketiga sudut. Arah tebas kanan dan perpindahan dash ke atas sesuai proyeksi. Sumbu panah tujuan mengikuti arah target di layar. Minimap memakai koordinat dunia dan keempat sudut viewport yang diproyeksikan kembali ke denah. |
| Tab | Saat sinyal kendali kembali, pusat logis kamera tepat pada tokoh tujuan. Tokoh berada di area permainan yang terlihat. Perjalanan desa–hutan memakai durasi Tab Stage 1, 0,55 detik. |
| Progres | Skenario memakai interaksi panen dan pasien, pemindahan isi kantong serta fungsi racik permainan. Gerbang terkunci pada 3/4 warga sembuh dan terbuka pada 4/4. |

[Log pengujian 1280 × 720](1280.log) · [Log pengujian 960 × 540](960.log) · [Skenario pengujian](Uji.gd)


Pengujian mencatat 104 pemeriksaan lulus pada 1280 × 720 dan 102 pada 960 × 540. Dua pemeriksaan tambahan pada 1280 memverifikasi ekspor lembar pose. Saat Godot ditutup, scene utama dan pratinjau sama-sama melaporkan referensi audio desa_girah.ogg yang masih aktif.
