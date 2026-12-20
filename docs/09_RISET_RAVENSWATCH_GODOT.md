# Studi 03 · Dari ilustrasi ke permainan

**Husada Girah · 13 Desember 2026 · Riset dan perencanaan aset**

Baca [kesepakatan pemilik](08_SETUP_SKILL_SENI.md) terlebih dahulu. Pemilik memilih Ravenswatch untuk desain dan proporsi karakter. Hades masih pembanding kamera, Cult of the Lamb untuk lingkungan dan pencahayaan, Children of Morta untuk atmosfer. Belum ada persetujuan untuk desain produksi, migrasi ke 3D, instalasi MCP atau pengubahan game. Wira 06 dan 07 adalah contoh yang ditolak.

**Rekomendasi awal.** Gunakan satu model sumber Blender yang dapat disunting untuk menguji dua keluaran. Uji mutu pose dan kamera sebelum membuat animasi lengkap. Pertahankan Stage 1 sebagai kontrol dan ukur biaya perubahan. Semua angka percobaan di bawah adalah usulan untuk Husada Girah, kecuali jika disebut hasil ukur atau nilai berkas.

## 1. Apa yang diketahui dari tim Ravenswatch

### Desain karakter dan proporsi

Dalam [catatan direktur seni Valentin André-Terramorsi](https://www.passtechgames.com/ravenswatch-news/ravenswatch-artstation-blast/), sasaran estetiknya adalah tangkapan permainan yang terasa seperti gambar tangan. Seniman 2D dan 3D bekerja bersama sembari studio mengembangkan mesin game internal.

Alice Fernandez menjelaskan langsung pada [Heroes 1](https://yiname12.artstation.com/projects/lGG6zG) dan [Heroes 2](https://yiname12.artstation.com/projects/vbbmZv) bahwa ia mempertahankan tampilan ilustrasi dari konsep saat membuat model 3D. Ia menonjolkan ciri tertentu agar terlihat dari kamera atas. Portofolionya juga mencakup [konsep](https://yiname12.artstation.com/projects/lGGOez) dan [model warga](https://yiname12.artstation.com/projects/3EEmAY). Passtech mempertemukan seniman karakter dan animator dalam [How to Make a Hero episode 2](https://www.passtechgames.com/ravenswatch-news/behind-the-scene-ep-2/) dan [video resminya](https://www.youtube.com/watch?v=8W5POgGyGuc).

**Implikasi untuk Wira.** Bentuk yang gemuk pada tampak depan bisa terlihat pendek dari atas karena kepala menutupi dada. Dahulukan keterbacaan bahu, siku, pinggul, ruang antarkaki dan letak perlengkapan. Uji satu ciri per revisi dari kamera permainan. Contohnya, geser siku keluar sehingga ruang antara tangan dan tas terbuka. Bandingkan dengan kontrol yang ukuran badan, pakaian, kamera dan cahayanya sama. Peran tabib dapat dikenali dari cara melindungi obat dan mendekati pasien. Bentuk baju dan wadah masih perlu rujukan Jawa Timur abad XI.

### Pose, kerangka dan animasi

[Wawancara Julien Seren, animator Passtech](https://www.animotionx.com/en/post/interview-julien-seren-changer-de-vie-une-pose-%C3%A0-la-fois-pour-devenir-animateur-1) menjelaskan penggunaan Blender sehari-hari, penataan klip dengan NLA, penjelajahan sekitar 10–15 pose untuk memahami kepribadian tokoh, penyesuaian rig dan skinning serta pengujian langsung di mesin game. Rig mengendalikan kerangka. Skinning menentukan bagian tubuh yang ikut bergerak saat tulang digerakkan. Itu kesaksian satu animator, bukan aturan jumlah pose seluruh studio.

**Usulan hemat untuk Wira.** Setelah ada izin, mulai dari tiga pose kasar dengan satu model. Diam sambil menjaga wadah obat, melangkah memindah berat tubuh, lalu merunduk memeriksa pasien. Pastikan pergelangan, siku dan lutut terbaca saat dilihat dari atas. Baru buat satu siklus jalan, cek telapak saat menapak dan gerak susulan kain. Pisahkan klip diam, jalan, sprint dan periksa. Buat klip di tempat agar logika gerak Godot mengendalikan perpindahan. Ikat kecepatan animasi ke jarak yang benar-benar ditempuh, termasuk saat tertahan rintangan. Untuk jalur 3D, [AnimationTree](https://docs.godotengine.org/en/stable/classes/class_animationtree.html) dapat mengatur transisi klip dari AnimationPlayer.

### Lingkungan

[Max Maury-Martineau](https://maxtronaute.artstation.com/projects/nJ0AVO) merancang tampilan per bab, peta bersama perancang level, medan, suasana dan acuan gambar, lalu memberi umpan balik pada tim 3D. [Romane Govin, pemimpin tim lingkungan](https://row.artstation.com/projects/5vJEnP) menyebut Dark Hills sebagai peta pertama untuk menentukan tampilan dan cara produksi wilayah berikutnya. Bandingkan [objek Dark Hills](https://row.artstation.com/projects/oJbqB4) dengan [rencana dan rumah kayu](https://row.artstation.com/projects/x3D0KX). Angelica Delannoy menunjukkan [dari konsep ke penataan 3D](https://anjou20.artstation.com/projects/0lleRw), termasuk penggunaan bayangan dan benda tercecer untuk mengisyaratkan ruang di luar pandangan. Lihat juga [Raven Eye tentang lingkungan](https://www.youtube.com/watch?v=Yl6WXlvfIbM).

**Usulan Dukuh Wates.** Gunakan denah aktif. Tentukan fungsi lokasi sebelum menambah dekorasi. Rumah pasien perlu ambang yang jelas. Pusat desa perlu ruang pertemuan, sumur dan jalur pandang. Letakkan rumput, pagar dan perkakas secara berkelompok di sisi jalan. Sisakan bidang tenang untuk warga yang berjalan. Di jembatan, utamakan keterbacaan lantai dan kedua pintu keluar. Uji belakang atap dan rumpun bambu agar tokoh serta sasaran interaksi tetap terlihat. Variasi otomatis boleh mengubah susunan dalam kelompok yang disetujui, tanpa mengisi jalur bebas atau menutup herbal.

### Kamera

[Passtech](https://www.passtechgames.com/ravenswatch/) dan Fernandez menyebut pandangan dari atas. Sumber yang ditinjau belum menetapkan proyeksi, elevasi, sudut putar, panjang fokus, zoom, konstanta mengikuti pemain atau respons saat berhenti. Pilihan tampilan ortografis di perangkat lunak kerja animator tidak membuktikan proyeksi dalam game. Garis jalur diagonal juga dapat berasal dari tata letak peta.

[Studi komposisi lokal](<C:/Users/LENOVO LOQ/.codex/visualizations/2026/12/12/01a26bcd-878f-7970-a087-c8f1f06602fb/Studi-Komposisi.html>) menunjukkan dua sampel sekitar 12% tinggi layar dan tokoh lain sekitar 8%. Wira 06 juga sekitar 12%, Wira 07 sekitar 15%. Lihat [cara ukur](08_SETUP_SKILL_SENI.md). Pose dan kostum berbeda. Sudut atau proporsi fisik tidak dapat diturunkan dari persentase ini.

**Usulan percobaan terkontrol setelah izin.**

1. Bandingkan elevasi 35°, 45° dan 55° dari horizontal mengarah ke tanah, azimut tetap. Gunakan Wira, warga, pintu rumah, lingkaran alas sumur, dan ubin acuan dalam satu ruang 3D sederhana. Sesuaikan skala pandang agar tinggi tokoh diam dari kepala ke kaki tetap sekitar 12% layar. Pada proyeksi ortografis, rasio sumbu pendek terhadap panjang lingkaran di tanah datar kira-kira sin(elevasi), yakni 0,57 / 0,71 / 0,82. Ini cara memastikan kemiringan benar-benar berubah. Jangan mengukur dari elips dekoratif yang sudah digambar miring.
2. Kunci elevasi, uji 10%, 12% dan 14% layar. Tinggi target pada 720p sekitar 72, 86 dan 101 px. Pada 540p sekitar 54, 65 dan 76 px. Jangan mengubah ukuran karakter relatif terhadap pintu. Pada [Camera3D ortografis](https://docs.godotengine.org/en/stable/classes/class_camera3d.html), ubah size dengan Keep Height. Memundurkan kamera saja tidak mengecilkan objek. Bandingkan perspektif sempit hanya jika dibutuhkan, pada ukuran pusat yang sama.
3. Baru nilai gerak dalam klip yang sama. Jalan, mulai sprint, berbalik, berhenti, mendekat ke tepi dan tukar Wira–Bahula. Catat perpindahan tokoh di layar, waktu pulih dan objek yang tertutup HUD. Untuk mempelajari gerak Ravenswatch, butuh rekaman permainan kontinu yang tidak berganti adegan. Belum dianalisis pada riset ini.

### Cahaya, garis dan efek

[Episode 3 Passtech](https://www.passtechgames.com/ravenswatch-news/behind-the-scene-ep-3/) membahas penyelesaian hero termasuk VFX. [Karine Amadou](https://pikarine.artstation.com/projects/1Nx3OX) menunjukkan efek berbeda sesuai fungsi kemampuan Carmilla. Efek peristiwa harus dinilai terpisah dari pencahayaan dasar. Belum ada bukti primer yang menentukan algoritme garis, jumlah tingkat warna, jenis bayangan, penggunaan EEVEE, atau teknik pencahayaan spesifik pada setiap tangkapan. Deskripsi episode dan portofolio dipakai sesuai isi yang dapat dibaca, tanpa mengklaim sudah mengulas setiap bingkai video.

## 2. Pengukuran gambar sumber

[Buka pembanding cahaya lokal](<C:/Users/LENOVO LOQ/.codex/visualizations/2026/12/12/01a26bcd-878f-7970-a087-c8f1f06602fb/Studi-Cahaya.html>). Pilih median untuk melihat bidang dominan dan P95 untuk melihat ambang 5% piksel paling terang. Pengukuran dilakukan pada PNG lama tanpa modifikasi. Angka adalah luma tampilan 0–255 dari kanal RGB tersimpan, Y′ = 0,2126 R + 0,7152 G + 0,0722 B. Angka ini tidak menyatakan intensitas lampu fisik.

| Adegan | Bidang permainan x, y, lebar, tinggi | Median kiri / tengah / kanan | P95 kiri / tengah / kanan |
|---|---|---|---|
| 105521 desa | 3, 5, 1008, 566 | 45,1 / 59,8 / 42,6 | 101,8 / 122,3 / 73,2 |
| 105427 padang | 6, 5, 1001, 569 | 72,3 / 92,5 / 72,3 | 90,5 / 161,8 / 88,0 |
| 105440 arena | 11, 5, 1010, 569 | 37,4 / 53,9 / 40,4 | 91,8 / 169,5 / 177,7 |
| 105434 balairung | 5, 5, 995, 569 | 103,5 / 53,9 / 49,4 | 250,8 / 88,3 / 52,8 |
| Stage 1, 01-awal | 0, 0, 1280, 720 | 112,9 / 117,2 / 168,7 | 144,9 / 169,6 / 175,9 |
| Stage 1, 03-dekat | 0, 0, 1280, 720 | 105,7 / 109,8 / 174,7 | 117,0 / 156,7 / 175,9 |

Berkas sumber lokal adalah Screenshot 2026-12-07 di folder Screenshots pemilik serta dua berkas uji di .godot/wira07-1280x720-9832. Salinan enam gambar tersimpan dalam HTML. Ambil pusat piksel pada Y 32–62% dan X 24–36%, 44–56%, 64–76%, batas atas eksklusif. Pilih area ini agar panel kanan Stage 1 berada di luar sampel. Hitung persentil 50 dan 95 per area. Teks, objek, efek dan warna permukaan ikut terhitung. Hanya enam bingkai, tanpa pengukuran gerakan mata.

**Interpretasi.** Di tiga tangkapan Ravenswatch, median pusat lebih terang daripada kedua sisi. Balairung mengarahkan cahaya ke lingkaran di kiri. Di kedua arsip Dukuh Wates, bidang kanan dekat papan dan tanah lebih terang daripada pusat. Ini alasan menguji arahan cahaya, bukan perintah menggelapkan seluruh desa. Uji satu adegan tanpa efek, lalu dengan pasien yang disorot saat diperiksa. Tetap pertahankan sore hangat Dukuh Wates. Kabut berdasarkan wilayah, perubahan wabah melalui perilaku warga.

## 3. Penerapan pada proyek Godot

### Audit kode yang ada

- [project.godot](../project.godot) menargetkan Godot 4.7, GL Compatibility, 1280 × 720, canvas_items. [Stage 1](../scripts/stages/Stage01_DesaGirah.gd) menggunakan Node2D, dua CharacterBody2D dan Camera2D. [Wira](../scenes/entities/PlayerTabib.tscn) memakai AnimatedSprite2D dengan sheet.svg. [Pengendali tampilan](../scripts/components/DirectionalCharacterSprite.gd) sudah mengenal delapan arah, diam, jalan dan sprint. [Wira 07](../tools/wira07/README.md) merupakan eksperimen yang ditolak.
- [ProxyCamera2D](../scripts/components/ProxyCamera2D.gd) memiliki transisi 0,55 detik dan penghalusan eksponensial dengan laju 10 untuk target dan 4 untuk gerak mendahului pemain. Stage 1 memasang zoom 1,15 dan sprint_lead 76. Nilai 76 merupakan skala pada kecepatan 400 unit/detik. Untuk Wira 245 × 1,5 unit/detik, sasaran offset maksimum saat sprint lurus tanpa rintangan sekitar 69,8 unit sebelum penghalusan. Pertahankan sebagai kontrol. Perubahan zoom [Camera2D](https://docs.godotengine.org/en/stable/classes/class_camera2d.html) tidak mengungkap sisi baru atap atau kepala.
- [Lingkungan](../scripts/stages/Stage01_Lingkungan.gd) mengelola objek depan dan efek. [Shader naungan](../assets/stage01/girah/lingkungan/naungan.gdshader) memodulasi warna memakai tiga skala pola pada koordinat dunia dan perubahan rona menurut Y. Ada risiko bayangan ditumpuk dua kali bila hasil render Blender sudah sangat gelap. Uji dengan naungan dimatikan dan diaktifkan, parameter lain sama.

### Pilihan alat saat produksi diizinkan

| Alat | Peran yang diusulkan | Batas |
|---|---|---|
| Blender 5.3 | Sumber model, tekstur, tulang, [pengaruh tulang pada kulit](https://docs.blender.org/manual/en/latest/animation/armatures/skinning/introduction.html), pose dan klip | Bentuk, gestur dan lipatan tetap perlu keputusan artistik. Instalasi ditemukan melalui metadata blender.exe, belum dijalankan. |
| [EEVEE](https://docs.blender.org/manual/en/5.3/render/introduction.html) | Pratinjau cepat dan calon render sprite transparan. Coba Diffuse BSDF → [Shader to RGB](https://docs.blender.org/manual/en/latest/render/shader_nodes/color/shader_to_rgb.html) → Color Ramp bertingkat | Dapat mengubah interaksi efek cahaya tertentu. Bandingkan dengan dan tanpa bayangan tambahan. |
| Cycles | Cadangan untuk memeriksa bahan atau membuat acuan cahaya jika perlu | Shader to RGB khusus EEVEE. Render lebih berat tidak menjamin siluet lebih jelas. |
| [Blender Python dan perintah batch](https://docs.blender.org/manual/en/latest/advanced/command_line/render.html) | Pengaturan kamera, konsistensi pivot, ekspor, putaran arah, pemeriksaan nama klip, laporan dan render berulang | Simpan skrip, versi, input dan hasil. Jangan mengandalkan bentuk primitif sebagai anatomi final. |
| [MCP Server dari Blender Lab](https://www.blender.org/lab/mcp-server/) | Pilihan untuk menghubungkan agen dengan sesi Blender dan membantu inspeksi atau revisi interaktif | Memerlukan add-on, server dan klien. Blender memperingatkan eksekusi kode agen tanpa perlindungan data. Hanya pertimbangkan di lingkungan terisolasi tanpa data pribadi, dengan salinan berversi. Tidak dipasang atau dihubungkan dalam riset ini. |

**Sumber per aset.** Simpan model asli .blend, tekstur berlapis dan PNG, hak penggunaan setiap sumber, rujukan budaya, nama tulang dan klip, versi alat, pengaturan warna, arah cahaya, transformasi kamera, ukuran layar, parameter ekspor dan tangkapan Godot. Untuk uji bentuk gunakan warna datar dahulu. Untuk uji bahan mulai dari dua nilai terang-gelap dan aksen terbatas. Coba garis luar setara 1 dan 2 piksel saat 720p, uji ulang di 540p. Cek ujung rambut, jari dan herbal. Detail kecil sebaiknya dibantu oleh lukisan tekstur yang terarah. Jangan mengunci semua bahan pada sorotan mengilap yang sama.

### Perbandingan jalur dengan model yang sama

| Jalur | Yang dapat dinilai | Biaya dan risiko |
|---|---|---|
| A · Sprite dari EEVEE ke Godot 2D | Mempertahankan gambar, garis dan material hasil render. Cocok untuk sudut tetap. Integrasi awal diperkirakan paling kecil. | Perubahan arah kamera perlu render baru, atlas memakan memori, cahaya pada sprite tidak otomatis mengikuti lampu dunia. |
| B · Ruang uji 3D di Godot | Melihat tokoh, atap, tanah dan bayangan dari proyeksi sama. Arah kamera mudah diubah. | Harus membangun ulang material dan menguji pemetaan gerak, batas kamera, urutan objek, cahaya, biaya GPU dan fitur HUD. |
| C · Karakter 3D ke [SubViewport](https://docs.godotengine.org/en/stable/tutorials/rendering/viewports.html) di atas peta 2D | Gerak kerangka fleksibel dengan mekanik 2D tetap. | Tidak mengubah perspektif rumah 2D. Ada biaya target render, penyesuaian bayangan dan kedalaman. Pertimbangkan hanya jika A dan B gagal karena kendala yang berbeda. |

**Urutan uji.** Buat pembanding kecil jalur B untuk menentukan sudut bersama rumah dan sumur. Bandingkan dengan A pada komposisi yang sama sebelum merombak peta. Gunakan A bila hasil cukup dekat dan kamera dapat tetap. Pertimbangkan B bila kedalaman ruang memberi peningkatan yang terlihat dan sesuai anggaran. Pembanding terkendali ini tidak menggantikan penerimaan seluruh Stage 1.

**Jalur A.** Render transparan delapan arah pada satu elevasi terpilih. Kunci piksel per unit, pivot tanah dan batas sel di seluruh klip. Pisahkan bayangan kontak agar tidak ada persegi latar atau bayangan ganda. Susun animasi lewat SpriteFrames atau atlas turunan dengan metadata sel yang sesuai. Jangan menimpa sheet.svg dengan PNG berdimensi berbeda. Pertahankan gerak dan tumbukan lama. Coba [CanvasModulate dan PointLight2D](https://docs.godotengine.org/en/stable/tutorials/2d/2d_lights_and_shadows.html) secara terbatas dengan HUD terpisah. Jika memakai cahaya panggang, hindari bayangan arah yang ikut berputar bersama tubuh.

**Jalur B.** Gunakan [ekspor glTF/GLB Blender](https://docs.blender.org/manual/en/5.3/addons/scene_gltf2.html) untuk geometri, UV, tekstur dasar, kerangka dan klip. [Impor .blend Godot](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html) pun memakai glTF. Simpan bahan dasar yang bisa diekspor terpisah dari bahan pratinjau EEVEE. Susunan node gaya tinta tidak otomatis menjadi shader Godot.

- Ruang uji terpisah berisi Node3D, Camera3D, satu DirectionalLight3D, lingkungan, rumah sederhana, sumur, satu tokoh pembanding serta GLB Wira. Gunakan cahaya utama dari kiri atas layar sebagai variabel awal. Tambahkan lampu lokal hanya untuk pelita atau peristiwa. Hindari efek pijar selama uji siluet.
- Mulai dengan [Diffuse Toon](https://docs.godotengine.org/en/stable/classes/class_basematerial3d.html), specular rendah dan [lapisan garis tepi Grow dengan Cull Front](https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html). Periksa retakan pada sudut dan pertemuan pakaian. Bila perlu, pakai shader khusus untuk mengatur ambang bayangan. Hindari ketergantungan pada [tekstur normal-roughness layar](https://docs.godotengine.org/en/stable/tutorials/shaders/screen-reading_shaders.html) di Compatibility karena hanya tersedia pada Forward+.
- Bila mempertahankan simulasi 2D, petakan posisi peta ke bidang XZ dengan skala bersama, Y untuk tinggi. Cocokkan sumbu input dan arah visual kamera. Periksa titik telapak, penunjuk, batas sungai, perpindahan tokoh dan minimap. Jangan menjalankan dua simulasi fisika untuk satu tokoh.

## 4. Quality gate dan serah terima

Angka berikut merupakan ambang usulan. Persetujuan pemilik tetap terpisah. Simpan pasangan sebelum dan sesudah pada lokasi, resolusi, pose, waktu animasi dan HUD yang sama. Ubah satu variabel dan catat yang sengaja dibuat berbeda.

| Pemeriksaan | Status sekarang | Bukti atau syarat penerimaan dan revisi |
|---|---|---|
| Sumber primer | PASS | Peran 2D dan 3D, desain yang diperjelas dari atas, alur pose animator dan penataan Dark Hills didukung oleh pelaku langsung. |
| Pengukuran dan pembanding | PASS (data dan logika) | Enam masukan PNG diukur. Dimensi tertanam, 36 pasangan × 2 statistik dan sakelar garis diuji dengan skrip. Tampilan browser berstatus NOT TESTED. |
| Resep asli engine | NOT TESTED | Proyeksi persis, gerak, algoritme garis dan lampu belum terverifikasi. Jangan menyajikan angka percobaan sebagai angka Passtech. |
| Penerimaan karakter lama | FAIL | Pemilik menolak semua desain terdahulu. Hindari produksi massal sebelum satu pose baru disukai. |
| Pose dan identitas | NOT TESTED | Tiga pose pada 720p dan 540p, warna serta abu-abu. Wira mudah dibedakan dari Bahula, alat tabib dan gestur terbaca. Bila gagal, revisi kontur sebelum warna. Periksa sumber budaya dan persetujuan pemilik. |
| Integritas seni | NOT TESTED | Tidak ada jari melebur, anatomi patah, aksesori bertukar sisi, pola acak, tekstur berkedip atau bentuk yang berubah tanpa alasan. Periksa delapan arah dan bingkai transisi. Kembali ke model, bobot tulang atau tekstur sesuai penyebab. |
| Gerak dan ekspor | NOT TESTED | Satu putaran jalan dalam Blender dan Godot, normal serta lambat. Tidak ada bingkai hilang, skala terbalik, jahitan loncat atau telapak meluncur. Usulan toleransi geser telapak ≤2 px saat menapak pada 720p dengan kamera diam. Ukur di lantai, bukan relatif ke badan. |
| Kamera, lingkungan dan cahaya | NOT TESTED | Uji seluruh Stage 1, empat rumah pasien, pusat, gerbang sebelum dan sesudah terbuka, hutan, dua jembatan dan tepi peta. Periksa lari, berhenti, Tab, penghalang, dialog, herbal dan sasaran. Bila gagal, isolasi masalah proyeksi, oklusi, HUD atau kontras. |
| Performa dan biaya | NOT TESTED | Ulangi rute yang sama tiga kali setelah pemanasan tanpa rekaman atau fixed-fps. Catat median dan p95 waktu bingkai, memori utama, VRAM serta waktu muat pada mesin pemilik. Belum ada batas FPS baku. Catat durasi kalender, termasuk koreksi agen, dua revisi yang sama dan integrasi. Bandingkan cakupan sama dengan perombakan 2D baru. Batas pemilik 1,5×. Tanpa data pembanding, jangan meloloskan jalur. |

**Langkah berikutnya saat masih brainstorming.** Tinjau portofolio hero dan NPC di atas. Pilih ciri yang harus tetap terlihat pada Wira dan tentukan tiga gestur. Gunakan model penalaran visual tinggi, misalnya GPT-6.3 Astra High jika tersedia. Untuk pemeriksaan ekspor dan pengulangan skrip kelak, Medium cukup sebagai awal. Jangan membuat aset atau memasang MCP sampai ada instruksi eksplisit.

