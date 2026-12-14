# 13 · Riset Visual Referensi, Busana Jawa Timur Abad XI, dan Alternatif Siluet Wira

**Tanggal:** 13 Desember 2026  
**Proyek:** Husada Girah (Calon Arang) — Proyek Godot di `C:\Calon Arang`  
**Tahap Aktif:** Riset visual dan perencanaan seni (*brainstorming* & *asset planning*). **Tidak ada gambar generatif, model 3D, animasi, pemasangan alat, pengubahan gim, atau persetujuan produksi baru pada dokumen ini.**  
**Dokumen Acuan:** [01_KONSEP_DAN_PERAN.md](01_KONSEP_DAN_PERAN.md) (§4.1), [08_SETUP_SKILL_SENI.md](08_SETUP_SKILL_SENI.md), [09_RISET_RAVENSWATCH_GODOT.md](09_RISET_RAVENSWATCH_GODOT.md), [10_PRODUKSI_KARAKTER_BLENDER_AI.md](10_PRODUKSI_KARAKTER_BLENDER_AI.md), [11_ANATOMI_SILUET_WIRA.md](11_ANATOMI_SILUET_WIRA.md), [12_PROMPT_ANTIGRAVITY_WIRA.md](12_PROMPT_ANTIGRAVITY_WIRA.md), serta arsip teknis [../tools/wira07/README.md](../tools/wira07/README.md).

---

## 0. Ringkasan Pemisahan Status Informasi dan Konflik Dokumen

Agar agen berikutnya tidak mencampuradukkan arahan pemilik dengan hipotesis kerja, seluruh isi dokumen ini dipisahkan ke dalam empat kategori tetap:

- **[KEPUTUSAN PEMILIK]:** Arahan resmi pemilik yang berlaku dan wajib dipertahankan sampai pemilik mengubahnya sendiri.
- **[FAKTA]:** Temuan terverifikasi langsung dari berkas proyek, pemeriksaan visual halaman web/gambar asli, atau katalog museum/arsip.
- **[PENILAIAN]:** Evaluasi independen art director atas kualitas visual, konflik dokumen, celah bukti sejarah, dan usulan lama yang belum final.
- **[USULAN]:** Rancangan, alternatif, parameter uji, atau ambang evaluasi baru yang **belum disetujui** pemilik.

### 0.1 Keputusan Pemilik yang Dipertahankan `[KEPUTUSAN PEMILIK]`

1. **Identitas Wira:** Tabib laki-laki usia 20-an di Jawa Timur zaman Kerajaan Kahuripan abad XI (era Prabu Airlangga, sesuai `01_KONSEP_DAN_PERAN.md §4.1`, **bukan** Majapahit). Bertubuh berisi wajar, tangkas, tenang, nonkombatan, menghadapi wabah dan teluh.
2. **Penolakan Aset Lama:** Seluruh desain karakter hasil generasi sampai **Wira 07 ditolak (`FAIL`)**. Tidak boleh mengunci bentuk C2, proporsi empat kepala, palet warna lama, sisi wadah lama, kostum lama, teknologi produksi (2D / prarender Blender / 3D), atau pengaturan kamera lama.
3. **Arah Gaya & Prioritas:** *Hybrid Illustration* — garis tinta dengan ketebalan terkendali, bidang bayang tegas, palet terbatas, siluet kuat, detail selektif, ruang kosong, terbaca dari kamera atas. **Ravenswatch** menjadi acuan utama desain karakter, proporsi, fokus, dan keterbacaan, tetapi rupa Wira harus **orisinal Jawa dan kuat peran tabibnya**. Hindari ornamen fantasi generik dan kesan petarung.
4. **Lingkup Uji & Batas Produksi:** Proyek pribadi Godot (sasaran mutu setara indie komersial Steam; kinerja dinilai pada perangkat pemilik, tanpa batas perangkat publik). Uji akhir kelak mencakup **seluruh peta aktif Stage 1 (Dukuh Wates)** termasuk empat rumah pasien, pusat desa, gerbang sebelum/sesudah dibuka, hutan, dua jembatan, dan tepi peta. **Stage 3 diabaikan** pada tahap ini. Batas waktu produksi termasuk revisi dan integrasi maksimal **1,5× perombakan 2D setara**.
5. **Batas Sesi Ini:** Berhenti pada riset dan perencanaan. Tunggu izin eksplisit sebelum membuat gambar, model, animasi, memasang alat, atau mengubah proyek Godot.

### 0.2 Catatan Konflik Antar-Dokumen & Evaluasi Independen `[FAKTA]` `[PENILAIAN]`

| Topik Konflik | Isi Dokumen Lama | Keputusan Terbaru / Dokumen Lebih Baru | Resolusi & Penilaian Independen |
|---|---|---|---|
| Lingkup proyek, tim, platform & Stage 3 | `01` (22 Nov 2026): tugas kuliah 3 mahasiswa 5 minggu, target PC & Web HTML5 spesifikasi standar, 4 stage. | `08`, `11`, `12` (13 Des 2026): proyek pribadi Godot, mayoritas kerja via agen AI, mutu indie komersial Steam, kinerja diuji pada perangkat pemilik (RTX 3050), fokus Stage 1 (Dukuh Wates), **Stage 3 diabaikan**. | **Utamakan `08`–`12`.** Tetap pakai `01 §4.1` khusus untuk akurasi sejarah (Kahuripan abad XI, Airlangga, Desa Girah/Gurah Kediri) dan `01 §6.3` untuk peran cerita Wira sebagai murid *Usada* nonkombatan. |
| Status `sheet.svg`, C2, 4 kepala, warna & kamera lama | `01`, `06`, `07`, dan arsip di `08`: `sheet.svg`, 4 kepala, bentuk C2, keranjang kiri, zoom 1,15/1,76, sudut 40° atau 28°/55° (Wira 07). | `08`, `11`, `12`: semua sampai Wira 07 ditolak (`FAIL`); seluruh angka lama hanya arsip pembanding, tidak dikunci. | **Utamakan `08`–`12`.** Gunakan Wira 06 dan Wira 07 murni sebagai kontrol pembanding kegagalan. |
| Sisi anatomis wadah obat | Arsip `08` mencatat keranjang kiri; `11` mengusulkan uji wadah di pinggul kiri anatomis sebagai hipotesis. | `12`: **jangan mengunci sisi wadah**. | **Utamakan `12`.** Posisi sisi kiri vs kanan dibiarkan terbuka sebagai variabel uji terkontrol kelak, bukan asumsi tetap (yang penting sisi tidak berubah saat berputar 8 arah). |
| Posisi Blender dalam produksi | `09` dan `10` merekomendasikan jalur lokal model dasar Blender sebagai urutan uji pertama. | `08`, `11`, `12`: **Blender masih opsi**, belum ada persetujuan jalur 3D, prarender, atau pemasangan MCP. | **Penilaian independen:** Rekomendasi Blender di `09`–`10` masuk akal secara teknis untuk menjaga konsistensi 8 arah, namun **belum terbukti** lebih cepat ≤1,5× dibanding perombakan 2D setara. Tetap pertahankan sebagai opsi sampai ada uji waktu nyata setelah izin. |
| Tahun pemerintahan Airlangga | `01 §4.1`: menyebut sekitar 1009–1042 M. | Historiografi prasasti modern umumnya mencatat penobatan Airlangga sekitar 1019 M hingga pembagian kerajaan ~1042–1049 M. | **Penilaian independen:** Keduanya tetap berada tepat pada **paruh pertama abad XI M (Kahuripan, Jawa Timur)**. Tidak mengubah riset visual; cukup catat rentang abad XI agar konsisten dengan arkeologi. |
| Saran model AI | `08`, `09`, `10`: menyarankan `GPT-6.3 Astra High` / `Medium`. | `11`, `12`: menyarankan `Gemini 4 Neon` (Extra / High) untuk verifikasi visual lintas sumber dan rangkuman. | **Penilaian independen:** Belum ada uji banding formal antar-model di proyek ini; pilih model berdasarkan kemampuan membaca gambar langsung dan disiplin bukti, bukan kebiasaan dokumen lama. |

---

## 1. Pemeriksaan Gambar Asli Portofolio Alice Fernandez (Ravenswatch) `[FAKTA]` `[PENILAIAN]`

### 1.1 Status Akses & Verifikasi Langsung `[FAKTA]`

Seluruh **enam tautan** (tiga lembar gambar langsung dari dokumen 11 dan tiga halaman proyek ArtStation Alice Fernandez) **berhasil dibuka dan diperiksa secara visual** pada sesi ini (HTTP 200, tanpa CAPTCHA, tanpa dinding login, dan tanpa blokir origin pada `cdna.artstation.com`, `cdnb.artstation.com`, serta `yiname12.artstation.com`). Hak cipta sepenuhnya tetap milik Alice Fernandez / Passtech Games; gambar asli tidak diunduh atau disalin ke proyek, cukup ditautkan langsung.

- Halaman proyek yang diverifikasi: [Heroes (Part 1)](https://yiname12.artstation.com/projects/lGG6zG), [Heroes (Part 2)](https://yiname12.artstation.com/projects/vbbmZv), [NPCs 3D Models](https://yiname12.artstation.com/projects/3EEmAY).
- Catatan pasif pada halaman proyek mengonfirmasi bahwa model 3D dibuat di bawah arahan direktur seni/konsep Valentin André-Terramorsi dengan penekanan ciri tertentu agar tetap ilustratif dan terbaca dari kamera atas.

### 1.2 Pembacaan Visual Satu Pose per Tokoh `[FAKTA]`

| Tokoh & Lembar Asli | Pose Tunggal yang Diperiksa | Apa yang Benar-Benar Terlihat pada Gambar Asli |
|---|---|---|
| **Aladdin** — [aladdin-planche01.jpg](https://cdna.artstation.com/p/assets/images/images/080/673/522/medium/alice-fernandez-aladdin-planche01.jpg?1728224519) *(1600×900)* | Figur 3D berdiri paling kiri pada panel abu-abu (tampak tiga perempat depan-kiri). | **Pemisahan massa tubuh:** Kepala terpisah tegas dari dada oleh tudung/syal krem yang menutup leher; dada atas berbentuk V lebar (rompi biru tua bertepi emas di atas tunik magenta, kontras dengan lengan atas berkulit cokelat terbuka); pinggang diikat ketat oleh sabuk kain merah berlapis; paha mengembang oleh celana longgar krem dan dibingkai ujung mantel biru tua; betis kembali ramping masuk ke sepatu bot tinggi cokelat tua berpelindung lutut. Ada **ruang negatif** bersih di sela paha–betis bagian bawah, antara ujung mantel belakang dengan kaki belakang, dan celah kecil di tekukan lengan.<br>**Beban & telapak:** Tidak memakai tas punggung; memegang dua pedang lengkung rendah di sisi pinggul dengan tumpuan tegak seimbang. Tangan kiri (sisi kanan gambar) sedikit keluar dari kontur pinggul/mantel, sedangkan bilah pedang memperpanjang garis aksi ke luar siluet. |
| **Geppetto** — [geppetto-planche01.jpg](https://cdnb.artstation.com/p/assets/images/images/080/651/135/medium/alice-fernandez-geppetto-planche01.jpg?1728144248) *(1600×900)* | Figur 3D merunduk paling kanan pada panel abu-abu (tampak tiga perempat kanan, sikap aksi). | **Pemisahan massa tubuh:** Kepala botak berkacamata dan berkumis putih melengkung terdorong maju rendah di depan bahu bungkuk; dada memakai tunik biru keabu-abuan berlengan pendek, dengan bahu kanan berpelindung logam merah-cokelat yang memisahkan lengan prostetik kayu kuning pucat dari badan; pinggang dibelah tegas oleh sabuk kulit cokelat lebar berkantong; celana pendek gelap selutut memperlihatkan betis ramping dan kuda-kuda kaki lebar. **Ruang negatif** sangat besar antara dua tungkai, antara lengan kiri yang terulur dan dada/wajah, serta antara gagang palu dan kaki belakang.<br>**Beban & telapak:** Memikul ransel rangka kayu raksasa berisi gelondong kayu melintang, kepala boneka kayu mencuat di atas, dan jubah boneka menjuntai di belakang kiri, diikat tali kulit bahu ke dada. Beban tinggi ini memaksa punggung condong tajam dan lutut menekuk rendah (sebagai penyeimbang palu di tangan kanan). **Tangan kiri (organik) terangkat maju-kanan sepenuhnya keluar dari kontur badan**, telapak terbuka menghadap ke atas dengan jari terpisah jelas. |
| **Morgan** — [npc-planche01.jpg](https://cdnb.artstation.com/p/assets/images/images/080/708/563/medium/alice-fernandez-npc-planche01.jpg?1728315788) *(1600×900)* | Figur tengah dari lima tampak putaran (*turnaround*) pada panel abu-abu (tampak depan lurus). | **Pemisahan massa tubuh:** Leher dan tulang selangka terbuka memisahkan kepala (berambut ikal panjang dan mahkota tipis) dari dada atas; korset gelap menjepit pinggang dengan tegas sebelum turun ke rok luar hijau-biru terbelah tengah yang memperlihatkan rok dalam gelap dan ujung sepatu bot. **Ruang negatif** terlihat sangat bersih di antara siku–lengan bawah dengan pinggang, serta celah vertikal lebar antara lengan kain panjang yang menjuntai bebas dengan sisi luar rok.<br>**Beban & telapak:** Tidak membawa beban/tas sehingga postur tegak simetris sempurna. Kedua siku membuka keluar sehingga **kedua telapak tangan terbuka menghadap atas benar-benar keluar dari kontur pinggang dan korset**, sangat mudah dibaca meski tanpa senjata atau properti. |

### 1.3 Pelajaran yang Diambil untuk Wira (Tanpa Menyalin Tokoh) `[PENILAIAN]`

1. **Dari Aladdin — ritme massa besar dan celah kaki:** Gunakan pemisahan **bahu–pinggang ramping–volume kain paha–betis tegas** agar badan yang "berisi wajar" tidak berubah menjadi silinder buntat saat dilihat dari atas. Biarkan tungkai bawah dan ruang antarkaki tetap terlihat (sejalan dengan kain lilit Jawa pendek selutut, bukan rok panjang yang menyatukan kaki seperti Morgan).
2. **Dari Geppetto — keterbacaan beban lewat postur, sekaligus batas yang harus dihindari:** Beban harus "berbicara" dengan tangan dan tumpuan tubuh (tangan yang menyentuh tali/wadah, sedikit perpindahan tumpuan). Namun **jangan meniru ransel tinggi Geppetto**, karena punuk tinggi akan menelan kepala Wira dari kamera atas, membuatnya tampak renta/bungkuk, dan melanggar citra tabib muda usia 20-an yang tangkas dan tenang.
3. **Dari Morgan — telapak keluar dari kontur badan:** Pada pose memeriksa pasien, satu lengan Wira harus membuka keluar dari badan sehingga **telapak tangan terbuka terbaca di ruang negatif** di luar siluet dada dan kain. Berbeda dari Morgan yang simetris (yang bagi tabib bisa terbaca seperti merapal mantra), buat **asimetris**: satu telapak terbuka menjangkau pasien, satu tangan lainnya menjaga wadah obat.

---

## 2. Riset Budaya: Busana, Rambut, Ikatan Kain, Wadah Obat, dan Cara Membawanya (Jawa Timur Abad XI)

### 2.1 Lima Bukti Visual Kredibel yang Diverifikasi Langsung `[FAKTA]`

Seluruh lima bukti visual utama berikut **telah dibuka dan diperiksa langsung** pada situs museum/arsip resmi tanpa blokir origin (`metmuseum.org` dan `commons.wikimedia.org`). Gambar asli hanya disematkan bila lisensinya mengizinkan secara terbuka (*Public Domain* / CC0 / CC BY-SA dengan atribusi penuh).

#### Bukti 1 — Tutup Wadah Oval Perunggu Jawa Timur Abad X–XI *(Bukti Langsung)*

![Oval Box Lid, The Met 1987.142.255](https://images.metmuseum.org/CRDImages/as/original/1987_142_255.JPG)

- **Nama & Nomor Inventaris:** *Oval Box Lid* — `1987.142.255` (Samuel Eilenberg Collection, The Metropolitan Museum of Art, New York).
- **Tautan Objek Langsung:** [metmuseum.org/art/collection/search/37708](https://www.metmuseum.org/art/collection/search/37708) *(Lisensi: Public Domain / CC0 Open Access)*.
- **Tempat & Tanggal:** Indonesia (Jawa), periode **Jawa Timur (*Eastern Javanese period*), abad X–XI M**.
- **Bahan & Ukuran:** Perunggu cor; panjang/tinggi 13,2 cm.
- **Pemakai & Fungsi:** Wadah bertutup kecil yang kuat dan rapat, digunakan kalangan mampu, pemuka agama, atau keperluan ritual/penyimpanan bahan berharga (salep, bubuk/ramuan kering, sirih-pinang, atau perlengkapan upacara).
- **Klasifikasi:** **Bukti langsung** (wilayah Jawa Timur, tepat rentang abad X–XI) untuk keberadaan dan skala kompak wadah bertutup (~13 cm).
- **Keterbatasan:** Berbahan perunggu berornamen (status tinggi/ritual), bukan bukti langsung wadah organik harian tabib desa; hanya bagian tutupnya yang tersisa.

#### Bukti 2 — Bejana Air Suci Perunggu Jawa Timur Abad XI–XII *(Bukti Langsung)*

![Holy Water Vessel, The Met 2002.523](https://collectionapi.metmuseum.org/api/collection/v1/iiif/39813/101562/main-image)

- **Nama & Nomor Inventaris:** *Holy Water Vessel* — `2002.523` (The Metropolitan Museum of Art; pembanding sejenis `1987.142.193` di [search/37711](https://www.metmuseum.org/art/collection/search/37711)).
- **Tautan Objek Langsung:** [metmuseum.org/art/collection/search/39813](https://www.metmuseum.org/art/collection/search/39813) *(Lisensi: Public Domain / CC0 Open Access)*.
- **Tempat & Tanggal:** Indonesia (Jawa), periode **Jawa Timur (*Eastern Javanese period*), abad XI–XII M**.
- **Bahan & Ukuran:** Perunggu; tinggi 9,4 cm, diameter badan 12,1 cm, diameter tepi bibir 17,8 cm.
- **Pemakai & Fungsi:** Bejana air suci (*tirta*) untuk upacara Hindu-Buddha di Jawa Timur.
- **Klasifikasi:** **Bukti langsung** (Jawa Timur abad XI–XII) untuk tipologi wadah cair logam era tersebut.
- **Keterbatasan:** Pemeriksaan visual langsung memastikan benda ini **mangkuk silindris terbuka berbibir lebar tanpa cerat dan tanpa tutup**. Karena terbuka, ia cocok untuk tempat tetap (Meja Alkimia atau ritual padepokan), **bukan** wadah yang praktis digantung di pinggang saat Wira berjalan atau berlari di lapangan.

#### Bukti 3 — Relief Karmawibhangga Candi Borobudur Panel O-19 dan O-2 *(Analogi Lintas Waktu & Wilayah)*

![Relief O-19 Karmawibhangga Borobudur, Kassian Cephas, TM-10015757](https://upload.wikimedia.org/wikipedia/commons/a/a5/COLLECTIE_TROPENMUSEUM_Reli%C3%ABf_O_19_op_de_verborgen_voet_van_de_Borobudur_TMnr_10015757.jpg)

![Relief O-2 Karmawibhangga Borobudur, Kassian Cephas, TM-10015740](https://upload.wikimedia.org/wikipedia/commons/2/2e/COLLECTIE_TROPENMUSEUM_Reli%C3%ABf_O_2_op_de_verborgen_voet_van_de_Borobudur_TMnr_10015740.jpg)

- **Nama & Nomor Inventaris:** *Reliëf O 19* (`TM-10015757`) dan *Reliëf O 2* (`TM-10015740`) pada kaki tersembunyi Candi Borobudur (foto Kassian Cephas, 1890–1891; koleksi Wereldmuseum Amsterdam / eks Tropenmuseum).
- **Tautan Objek Langsung:** [Panel O-19 (TM-10015757)](https://commons.wikimedia.org/wiki/File:COLLECTIE_TROPENMUSEUM_Reli%C3%ABf_O_19_op_de_verborgen_voet_van_de_Borobudur_TMnr_10015757.jpg) dan [Panel O-2 (TM-10015740)](https://commons.wikimedia.org/wiki/File:COLLECTIE_TROPENMUSEUM_Reli%C3%ABf_O_2_op_de_verborgen_voet_van_de_Borobudur_TMnr_10015740.jpg) *(Lisensi: Public Domain / `CC-PD-Mark`)*.
- **Tempat & Tanggal:** Candi Borobudur, Magelang, **Jawa Tengah, sekitar abad IX M (±800 M)**.
- **Pemakai & Fungsi:** Adegan kehidupan sehari-hari rakyat biasa, pasien sakit, pengiring/perawat, peracik, dan pemburu (bukan arca dewa).
- **Temuan Visual Langsung:**
  - **Panel O-19:** Di kanan, pasien sakit setengah berbaring di bantal rendah ditopang dari belakang; di depannya seorang perawat berlutut **menyodorkan mangkuk kecil dengan kedua tangan**, diikuti pengiring yang membawa baki/wadah kecil. Di kiri bawah tampak periuk bundar besar serta mangkuk/kotak bertutup. *(Koreksi berbasis bukti: klaim populer di internet bahwa O-19 menampilkan batu pipisan tidak tampak jelas pada foto arsip asli ini; yang jelas terlihat adalah pemberian mangkuk obat dan deretan wadah.)*
  - **Panel O-2:** Di kiri, anak sakit dipangku dan disentuh kepala/dadanya oleh pria dan wanita bertelanjang dada; **di bawah balai tersusun periuk bundar dan rak datar berisi beberapa botol/wadah silindris kecil berdiri**; di tengah tampak periuk direbus di atas tungku tiga kaki dan pemotongan bahan di balok rendah; di kanan, pria bergerak aktif (pemburu) mengenakan **kain lilit pendek di atas lutut dengan sabuk pinggang** dan **menyandang buntalan di bahu**.
  - **Busana & Rambut:** Seluruh pria dan wanita rakyat/perawat **bertelanjang dada** (tanpa baju jahit), mengenakan kain lilit pinggang (panjang sebetis saat duduk/tenang, **pendek di atas lutut saat bergerak aktif**), serta rambut panjang yang **digelung bulat sederhana di belakang kepala** (tanpa blangkon atau mahkota).
- **Klasifikasi:** **Analogi lintas waktu dan wilayah** (~200 tahun lebih awal dan berada di Jawa Tengah, bukan Jawa Timur abad XI).
- **Keterbatasan:** Selisih dua abad dan beda kerajaan (Mataram Jawa Tengah vs Kahuripan Jawa Timur); figur pembawa buntalan bahu di O-2 kanan adalah pemburu, bukan tabib — sehingga dipakai hanya sebagai acuan pola pakaian gerak rakyat Jawa Kuno, bukan seragam tabib.

#### Bukti 4 — Kendi Terakota Jawa Timur *(Analogi Lintas Waktu di Wilayah Sama)*

![Kendi Terakota Jawa Timur, LACMA M.88.72](https://upload.wikimedia.org/wikipedia/commons/5/5a/Kendi_LACMA_M.88.72.jpg)

- **Nama & Nomor Inventaris:** *Kendi* — `M.88.72` (Los Angeles County Museum of Art / LACMA).
- **Tautan Objek Langsung:** [commons.wikimedia.org/wiki/File:Kendi_LACMA_M.88.72.jpg](https://commons.wikimedia.org/wiki/File:Kendi_LACMA_M.88.72.jpg) *(Lisensi: Public Domain / `PD-LACMA`)*.
- **Tempat & Tanggal:** **Jawa Timur**, periode Majapahit, **abad XIV–XV M**.
- **Bahan & Ukuran:** Terakota bakar halus merah-cokelat; 18,4 × 20 × 16,5 cm.
- **Pemakai & Fungsi:** Wadah air atau cairan sehari-hari/ritual berbahan gerabah (non-logam). Memiliki leher silindris dengan bibir cakram lebar (pegangan jari saat mengangkat/menuang) dan cerat membulat (*mammiform spout*) yang memungkinkan penuangan cairan secara higienis tanpa menempelkan mulut.
- **Klasifikasi:** **Analogi lintas waktu pada wilayah yang sama (Jawa Timur)** — ~3 abad lebih muda dari Kahuripan abad XI.
- **Keterbatasan:** Berasal dari era Majapahit (abad XIV–XV), bukan abad XI; ukuran 18–20 cm dengan bahan gerabah rapuh lebih cocok ditaruh di posko/Meja Alkimia atau dibungkus anyaman/kain dalam ukuran lebih kecil bila dibawa berjalan.

#### Bukti 5 — Relief Teras Pendopo Candi Panataran, Blitar *(Analogi Lintas Waktu di Wilayah Sama & Peringatan Anti-Anakronisme)*

![Relief Teras Pendopo Candi Panataran, TM-60037425](https://upload.wikimedia.org/wikipedia/commons/8/88/COLLECTIE_TROPENMUSEUM_Bas-reli%C3%ABfs_op_het_Pendopo_Terras_Panataran_tempelcomplex_TMnr_60037425.jpg)

- **Nama & Nomor Inventaris:** *Bas-reliëfs op het Pendopo Terras, Panataran tempelcomplex* — `TM-60037425` (foto Isidore van Kinsbergen, 1867; koleksi Wereldmuseum Amsterdam / eks Tropenmuseum).
- **Tautan Objek Langsung:** [commons.wikimedia.org/wiki/File:COLLECTIE_TROPENMUSEUM_Bas-reliëfs_op_het_Pendopo_Terras_Panataran_tempelcomplex_TMnr_60037425.jpg](https://commons.wikimedia.org/wiki/File:COLLECTIE_TROPENMUSEUM_Bas-reli%C3%ABfs_op_het_Pendopo_Terras_Panataran_tempelcomplex_TMnr_60037425.jpg) *(Lisensi: `CC BY-SA 3.0`, atribusi: Collectie Wereldmuseum (v/h Tropenmuseum), foto Isidore van Kinsbergen, 1867)*.
- **Tempat & Tanggal:** Candi Panataran, Blitar, **Jawa Timur** (berbatasan langsung dengan Kediri), **abad XIV M (±1375 M)**.
- **Pemakai & Fungsi:** Figur lokal non-dewa (pengiring, pemusik *reyong*, tokoh cerita lokal) pada teras pendopo.
- **Temuan Visual Langsung:** Terlihat konsistensi tradisi Jawa Timur berupa **dada terbuka**, **sabuk pinggang**, **kain lilit bawah dengan lipatan tengah vertikal**, figur paling kiri membawa **wadah/kantung kecil setinggi pinggul**, serta figur di kanan membawa benda di bahu.
- **Klasifikasi:** **Analogi lintas waktu pada wilayah yang sama (Jawa Timur)** — sekaligus **batas larangan anakronisme**.
- **Keterbatasan Kritis:** Figur berdiri pada relief ini memakai **topi bulat rapat (*tekes*)**. Kajian akademis Lydia Kieven (*Following the Cap-Figure in Majapahit Temple Reliefs*, Brill, 2013) menunjukkan *tekes* merupakan ciri ikonografi era Majapahit abad XIV–XV. Karena latar Husada Girah adalah **Kahuripan abad XI (bukan Majapahit)**, **topi *tekes* tidak boleh disalin ke Wira**.

### 2.2 Catatan Arsip Primer Jawa Timur Abad X–XI yang Terkendala Akses & Sumber Penunjang Akademis `[FAKTA]`

1. **Dua rekaman relief Jawa Timur abad X–XI di Leiden University Libraries (perlu verifikasi visual ulang oleh pemilik):**
   - **Relief Petirtaan Candi Jalatunda (977 M / 899 Saka, Gunung Penanggungan, Mojokerto — ambang era Kahuripan):** `OD-11606` / eks Museum Batavia (Museum Nasional Indonesia) No. 397, tautan persisten [hdl.handle.net/1887.1/item:4185297](https://hdl.handle.net/1887.1/item:4185297) (*Public Domain Mark 1.0*).
   - **Relief *Arjunawiwaha* Gua Selomangleng, Tulungagung (abad XI M, berdekatan dengan Kediri):** `P-045084` (foto Claire Holt, 1933), tautan persisten [hdl.handle.net/1887.1/item:79102](https://hdl.handle.net/1887.1/item:79102) (*Copyright undetermined / UND 1.0*, unduhan dibatasi).
   - **Laporan jujur kendala akses:** Pada sesi ini `digitalcollections.universiteitleiden.nl` mengalami `ERR_CONNECTION_RESET` dan `catalogue.leidenuniv.nl` tercatat mengalami pembatasan/blokir origin pada log host peramban. Karena itu, keduanya **tidak** dimasukkan sebagai bukti yang lulus penuh tanpa verifikasi ulang, dan gambarnya tidak disematkan. Meski demikian, catatan akademis mengenai Jalatunda (Bosch & de Haan 1965; Kinney, Klokke & Kieven 2003) dan Selomangleng Tulungagung konsisten menguatkan norma abad X–XI Jawa Timur: dada terbuka, kain lilit bawah (pendek di atas lutut untuk gerak aktif), dan rambut digelung (*gelung*/*jata*).
2. **Konteks epigrafi & arkeologi pendukung (teks/artefak, bukan bukti gambar langsung):**
   - **Tekstil Jawa Kuno abad IX–XI (Jan Wisseman Christie):** Prasasti menyebut kain pinggang pria sebagai ***wdihan*** (rakyat biasa memakai tenun kapas lokal polos/sederhana, sedangkan kain bermotif rumit/prada terbatas pada bangsawan). Baju jahit (***kalambi***) jarang sekali dipakai rakyat/murid pertapaan dan lebih terkait fungsi khusus/perjalanan/cuaca.
   - **Profesi tabib & alat racik:** Istilah ***walyan*** (tabib/penyembuh) dan ***usada*** (ilmu/ramuan pengobatan) hadir dalam tradisi Jawa Kuno, sedangkan temuan arkeologi batu ***pipisan*** dan ***gandik*** (penggerus herbal andesit di berbagai situs pemukiman Jawa Kuno dan Jawa Timur) membuktikan praktik pelumatan rimpang dan daun. Namun karena berat, *pipisan* dan *gandik* cocok ditempatkan di **Meja Alkimia (statis)**, bukan dibawa berkeliling oleh Wira.

### 2.3 Celah Bukti Sejarah & Matriks Klasifikasi Unsur Desain Wira `[PENILAIAN]` `[USULAN]`

**Celah bukti utama yang wajib diakui secara terbuka:**
1. **Belum ada satupun relief atau arca Jawa Timur abad XI yang menggambarkan sosok *walyan* / tabib desa atau murid *usada* sedang bertugas di lapangan.**
2. **Wadah obat organik harian abad XI (anyaman bambu/rotan, bumbung ruas bambu, kantung kain, labu kering) tidak bertahan di tanah tropis Jawa Timur.** Bukti material abad X–XI yang bertahan didominasi perunggu konteks ritual/kalangan mampu.
3. **Cara tabib abad XI menggantung atau menyandang obat saat berjalan tidak terekam langsung pada relief Jawa Timur abad XI.**

Oleh karena itu, setiap elemen rupa Wira dipisahkan tegas menurut dasar buktinya:

| Elemen Rupa Wira | Arah yang Diusulkan (Belum Dikunci) | Klasifikasi Bukti | Yang Wajib Dihindari (Anakronisme / Salah Kasta) |
|---|---|---|---|
| **Kain bawah (*wdihan*) & sabuk** | Kain tenun kapas polos/bergaris tipis dililit setinggi lutut (atau sedikit di atas/bawah lutut) agar kedua lutut dan betis bebas melangkah, diikat sabuk kain sederhana dengan ujung lipatan rapi di depan/samping. | **Bukti langsung (epigrafi *wdihan* & tradisi abad X–XI) + analogi lintas waktu** (Borobudur O-2 kanan, Panataran). | Batik parang/prada keraton, kain menyapu tanah (menghambat lari & menyatukan kaki), celana panjang modern, pelindung lutut/zirah petarung. |
| **Rambut** | Rambut panjang diikat/digelung rendah-sederhana di belakang kepala (*gelung*) dengan ikat kain tipis polos agar rapi saat merunduk memeriksa pasien. | **Analogi lintas waktu** (Borobudur O-19/O-2) & kesesuaian arkeologi abad X–XI (Jalatunda/Selomangleng). | *Blangkon* abad XVIII–XIX, *udheng* Bali modern, topi *tekes* Majapahit abad XIV, mahkota/*jamang* dewa, rambut runcing anime modern. |
| **Tubuh atas & kain bahu** | **Dada terbuka wajar** (sesuai norma pria/murid padepokan Jawa abad IX–XI) **disilang kain selempang tenun polos** dari bahu ke pinggul (berfungsi mengikat wadah obat sekaligus penanda peran terdidik/pelindung kabut tipis — *bukan* baju jahit penuh). | Dada terbuka = **bukti langsung + analogi kuat**; selempang kain diagonal sebagai pengikat wadah = **analogi fungsional (Borobudur O-2) + interpretasi artistik**. | Surjan lurik / beskap / baju koko modern, rompi kulit fantasi Barat, kalung emas berlapis/*upavita* mewah arca dewa/raja. |
| **Wadah obat portabel & cara membawa** | Satu wadah obat kompak tertutup rapat di sisi-belakang pinggul (mis. bumbung/anyaman bambu tertutup atau kotak/kantung obat terikat kain selempang + satu aksen leher tabung/kendi mini atau rumpun herbal terpadu), tanpa keranjang raksasa terbuka atau aksesori bergelantungan. | Skala kompak (~13–18 cm) = **bukti langsung** (Met `1987.142.255`) & **analogi** (LACMA `M.88.72`, wadah kecil O-2/O-19); wujud bahan organik & susunan portabel = **interpretasi artistik fungsional**. | Keranjang besar + labu + pita melambai bertumpuk (gagal di Wira 07), botol kaca transparan bercahaya (*potion* RPG Barat), tas kulit bergesper logam fantasi, membawa *pipisan* berat di badan. |
| **Alas kaki** | Bertelanjang kaki (paling selaras dengan rakyat biasa dan murid padepokan pada relief Jawa Kuno) atau sandal anyaman sangat sederhana hanya bila dibutuhkan secara visual. | Bertelanjang kaki = **bukti kuat relief Jawa Kuno** (O-19, O-2, Panataran); alas kaki = **interpretasi artistik**. | Sepatu bot kulit tinggi berpelindung logam ala Aladdin/Geppetto/petarung fantasi. |

---

## 3. Dua Alternatif Siluet pada Aspek Paling Penting `[PENILAIAN]` `[USULAN]`

**Aspek paling penting untuk siluet Wira:** **Arsitektur bawaan obat dan penempatan massanya terhadap kontur tubuh.**  
Alasan: Tanpa senjata dan tanpa baju fantasi rumit, **cara Wira membawa obat di badannya** adalah penentu utama apakah pada ukuran 56–86 px dari kamera atas 45° ia langsung terbaca sebagai **tabib Jawa yang tangkas**, bukan warga biasa bertangan kosong, bukan petarung (Bahula), dan bukan pengembara beransel generik.

### 3.1 Dua Alternatif Tertulis yang Berbeda `[USULAN]`

- **Alternatif 1 *(Rekomendasi Utama)* — Selempang Kain Diagonal Bahu-ke-Pinggul dengan Satu Wadah Obat Kompak di Sisi-Belakang Pinggul (*Low Cross-Body Sling + Compact Rear-Hip Vessel*)**
  - Satu helai kain tenun polos menyelempang diagonal melintasi dada terbuka (dari satu bahu ke pinggul seberang; **sisi kiri/kanan anatomis belum dikunci**, akan diuji terkontrol).
  - Pada pangkal selempang di **sisi-belakang pinggul** (di bawah garis siku/pinggang, serong ~30°–45° ke belakang pinggul), terikat **satu massa wadah obat kompak berpenutup** (bumbung/anyaman tertutup rapat + satu aksen tutup/tabung cair terpadu — bukan empat benda terpisah).
  - Kain *wdihan* pendek selutut dengan sabuk kain menjaga ritme **bahu bersih → pinggang tegas → paha terbungkus → betis terpisah**.

- **Alternatif 2 *(Pembanding Kontras)* — Gendongan Punggung Rendah-Menengah dengan Tali/Kain Bahu Kembar (*Compact Back-Slung Apothecary Pack*)**
  - Wadah obat kompak (kotak anyaman/bambu tertutup) digendong **simetris di punggung tengah-bawah** (di bawah garis bahu) memakai dua tali/lilitan kain bahu menyilang dada.
  - Kedua sisi pinggul dan kedua lengan sepenuhnya bebas dan simetris; kain *wdihan* selutut dan rambut gelung tetap sama.

### 3.2 Dampak Kedua Alternatif di Semua Kondisi dan Sudut Pandang `[PENILAIAN]`

| Kondisi / Sudut | Alternatif 1 — Selempang Pinggul-Belakang *(Rekomendasi Utama)* | Alternatif 2 — Gendongan Punggung Rendah-Menengah *(Pembanding)* |
|---|---|---|
| **Saat diam (*idle*)** | Tumpuan sedikit berat ke satu kaki; tangan sisi wadah menyentuh/menjaga tali atau tepi wadah (hubungan tangan–beban ala Geppetto tanpa bungkuk), tangan seberang rileks membuka sedikit ruang negatif dari pinggang. Langsung terbaca tenang, siaga, dan berprofesi tabib. | Tubuh simetris tegak; tangan bisa memegang tali bahu di dada, tetapi tanpa beban raksasa di atas bahu siluet diamnya mudah tampak seperti pengelana biasa yang membawa ransel. |
| **Saat berjalan (*walk*)** | Tangan bebas mengayun lebar, kain *wdihan* selutut memisahkan kedua kaki; wadah di sisi-belakang pinggul ikut bergerak terukur tanpa menabrak paha depan. Arah hadap langsung terbaca dari garis diagonal selempang. | Beban simetris stabil di punggung (keunggulan animasi: minim risiko wadah menyapu paha); namun ayunan kedua tangan dan tali bahu kembar bisa terasa terlalu mirip prajurit/pengembara. |
| **Saat memeriksa pasien** | **Paling kuat:** Wira sedikit condong dari pinggul; **tangan bebas maju menyamping keluar kontur badan dengan telapak terbuka** (pelajaran Morgan), sementara tangan satunya menopang/meraih wadah tepat di pinggul tanpa memutar bahu. Gestur merawat sangat natural dan non-magis. | Meraih obat dari punggung memaksa bahu terpelintir atau harus menurunkan gendongan; jika tangan hanya mengulur tanpa menyentuh wadah di punggung, kaitan visual antara gestur merawat dan perlengkapan obat melemah. |
| **Dilihat dari depan (0°)** | Garis diagonal kain selempang memecah dada polos secara khas (membedakan dari warga biasa), dan ujung wadah di sisi pinggul sedikit muncul di samping badan tanpa menempel ke bahu atau wajah. | **Kelemahan terbesar:** Wadah di punggung hampir seluruhnya tertutup badan. Dua tali bahu di dada mudah terbaca seperti tali perlengkapan tempur/pelindung dada pada 56–65 px. |
| **Dilihat dari samping (90° kiri & kanan)** | **Sisi wadah:** Profil wadah dan tangan penjaganya sangat tajam. **Sisi berlawanan (titik rawan):** Karena posisi ditarik serong ke belakang pinggul (*rear-hip offset*), sebagian massa belakang wadah masih bisa mengintip di belakang punggul — tetapi tetap butuh kontrol jarak agar tidak hilang total. | **Keunggulan utama Alt 2:** Pada kedua sisi samping (kiri maupun kanan), tonjolan wadah di punggung sama-sama terlihat jelas dan konsisten. |
| **Dilihat dari belakang (180°)** | Sangat terbaca: gelung rambut tunggal (pelajaran Morgan), garis selempang diagonal melintang punggung, dan wadah menonjol asimetris di satu sisi pinggul-bawah; arah gerak tidak pernah tertukar. | Sangat terbaca dan penuh di punggung, tetapi massa kotak/keranjang besar di punggung berisiko menutupi garis pinggang dan membuat punggung tampak terlalu lebar/berat. |
| **Dilihat dari atas (45° top-down)** | **Paling aman bagi kepala & bahu:** Kepala, leher, dan kedua bahu benar-benar bersih tanpa massa saingan. Massa tubuh terpisah jelas: kepala → bahu/selempang diagonal → wadah rendah di samping-belakang → dua kaki menapak. | Rawan **mengulang masalah penumpukan atas**: jika wadah terlalu tinggi ia menyatu dengan kepala/bahu (tampak pendek), jika terlalu rendah ia tertutup punggung saat menghadap selatan (depan-bawah). |

### 3.3 Kelemahan Rekomendasi Utama (Alternatif 1) & Cara Revisinya `[PENILAIAN]` `[USULAN]`

1. **Kelemahan 1 — Oklusi parsial pada salah satu tampak samping murni (sisi berlawanan wadah):** Bila wadah ditaruh terlalu rapat ke depan-pinggul, dari samping seberang ia akan menghilang di balik badan.
   - *Cara revisi:* Geser posisi jangkar wadah **serong 30°–45° ke belakang pinggul** dan tambah jarak *offset* kecil dari badan (satu variabel per uji) sehingga di minimal 7 dari 8 arah wadah tetap tampak, dan di arah ke-8 selempang bahu + tangan tetap memberi ciri peran.
2. **Kelemahan 2 — Risiko selempang menyatu dengan kulit atau terbaca seperti rompi tempur:** Jika kain selempang terlalu lebar, gelap kaku, atau nilainya terlalu dekat dengan kulit.
   - *Cara revisi:* Jaga lebar selempang ramping (satu jalur kain tenun, bukan pelindung bahu), pisahkan nilai terang–gelap (*value*) antara kulit, kain selempang, kain *wdihan*, dan wadah pada uji abu-abu di 86/65/75/56 px sebelum menetapkan warna.
3. **Kelemahan 3 — Detail isi herbal kecil hilang di 56–65 px:** Helai daun tipis tidak akan terbaca sebagai detail mikro di resolusi rendah.
   - *Cara revisi:* Jangan mengandalkan gambar helai daun kecil; bangun keterbacaan profesi dari **bentuk massa wadah utama + satu siluet pendamping terpadu** (misalnya tutup bumbung/leher tabung cair atau rumpun daun terikat rapat yang terbaca sebagai satu blok bentuk).

### 3.4 Perbandingan Langsung dengan Masalah Wira 06 dan Wira 07 `[FAKTA]` `[PENILAIAN]`

| Masalah Terdokumentasi pada Desain Lama | Sumber Bukti | Bagaimana Alternatif 1 Memperbaikinya |
|---|---|---|
| **Wira 06:** Lengan rapat ke dada, kaki berdekatan, ruang negatif hilang, siluet kepala/badan bersinggungan dengan Bahula pada ~12,2% layar (88 px). | `docs/08` Studi 02; `docs/11` | Membuka posisi siku keluar (satu tangan siaga di wadah, satu tangan bebas mengayun/menjulur keluar kontur), memisahkan kedua kaki dengan *wdihan* selutut, dan memakai selempang diagonal untuk membedakan siluet dari Bahula. |
| **Wira 07:** Lebar badan ×1,36 dan penumpukan banyak aksesori (keranjang + labu + pita merah + selendang bahu + lilit kain) membuat bahu, kepala, dan keranjang menyatu di bagian atas sehingga tampak pendek/bantat di ~14,7% (106–110 px). | `docs/08`, `docs/11`, `tools/wira07/README.md` | **Menghapus penumpukan atas:** memangkas aksesori menjadi 1 sistem terpadu (selempang + 1 wadah kompak) yang diturunkan ke **sisi-belakang pinggul**, jauh di bawah bahu dan dagu, sambil menguji ulang tinggi badan 6,5 / 6 kepala. |
| **Wira 07:** *"Sisi kanan dapat menyembunyikan keranjang di belakang badan"*; pita sprint kaku; detail jari, daun individual, dan wajah saat menunduk tidak terbaca. | `tools/wira07/README.md` baris 40 | Posisi serong pinggul-belakang mengurangi hilangnya wadah pada tampak samping; **menghapus pita panjang kaku**; mengutamakan blok massa telapak keluar kontur dan massa wadah tunggal (bukan jari mikro atau urat daun di skala 56–86 px). |

---

## 4. Parameter Awal untuk Uji Kelak *(Belum Disetujui)* `[USULAN]`

Seluruh angka berikut adalah **hipotesis kerja untuk Wira** (bukan klaim rasio resmi Ravenswatch dan **belum disetujui** pemilik). Tidak ada aset yang dibuat sebelum ada izin eksplisit.

1. **Uji proporsi bentuk polos (tanpa kostum rumit, warna datar/abu-abu dahulu):**
   - **Kandidat A:** tinggi **6,5 kepala**.
   - **Kontrol B:** tinggi **6 kepala**.
   - **Definisi ukur:** Dari puncak tengkorak sampai telapak kaki dalam tampak depan tegak ortografis, **tanpa rambut**; 1 satuan kepala = puncak tengkorak ke dagu.
   - **Isolasi variabel:** Kunci tinggi badan total, lebar bahu, panggul, panjang kaki, pose, dan cahaya. **Ubah ukuran kepala saja** (memperbesar kepala sekitar +8,3% untuk B dengan sambungan leher utuh; jangan memipihkan seluruh badan). Bila keduanya masih terasa terlalu kurus, baru lakukan putaran terpisah menambah isi dada/paha (mis. +5%) tanpa mengubah sendi.
2. **Uji kamera bertahap (pisahkan elevasi dari ukuran layar):**
   - **Titik awal:** Ortografis, elevasi **45°** dari horizontal mengarah ke bawah, azimut tetap, tinggi tokoh diam **12% tinggi layar**.
   - **Tahap 1 — Uji Elevasi (ukuran layar dikunci tetap 12%):** Bandingkan **35° / 45° / 55°** pada ruang/bidang acuan yang sama. Verifikasi sudut nyata memakai lingkaran datar di lantai dengan rasio sumbu pendek/panjang ≈ sin(elevasi), yaitu **0,57 / 0,71 / 0,82**.
   - **Tahap 2 — Uji Ukuran Layar (elevasi dikunci pada hasil Tahap 1):** Bandingkan **10% / 12% / 14%** tinggi layar:
     - Pada `1280×720`: sekitar **72 / 86 / 101 px**.
     - Pada `960×540`: sekitar **54 / 65 / 76 px**.
   - **Titik cek keterbacaan wajib:**
     - **86 px (720p) / 65 px (540p)** — cek arah badan, dua tumpuan kaki saat diam, celah lengan–wadah, dan telapak aktif saat memeriksa pasien.
     - **75 px (720p) / 56 px (540p)** — cek kontrol historis pengenalan Wira di antara Bahula dan warga.
3. **Cakupan uji & batas jalur produksi setelah ada izin:**
   - Uji **delapan arah penuh** tanpa *horizontal flip* otomatis agar sisi wadah tidak pernah tertukar.
   - Uji pada **seluruh peta aktif Stage 1 (Dukuh Wates)** termasuk rumah pasien, pusat desa, gerbang sebelum/sesudah terbuka, hutan, dua jembatan, tepi peta, dan warga latar. **Abaikan Stage 3.**
   - **Batas waktu:** durasi kalender nyata ≤ **1,5× perombakan 2D setara** (termasuk koreksi agen, dua revisi sama, dan integrasi Godot).
   - **Status alat:** **Blender masih opsi**, bukan keputusan final. Pemilihan antara 2D penuh, sprite prarender Blender EEVEE ke Godot 2D, atau 3D glTF/GLB ditentukan setelah ada bukti mutu, waktu, dan kinerja pada cakupan uji yang sama.

---

## 5. Tabel Quality Gate Berbasis Bukti `[FAKTA]` `[USULAN]`

Prinsip ketat: **`PASS`** hanya diberikan bila bukti nyata sudah diperiksa pada tahapnya; **`FAIL`** bila terbukti gagal atau ditolak pemilik; **`NOT TESTED`** bila belum ada aset atau pengukuran aktual.

| Aspek / Gerbang | Tujuan | Parameter | Bukti Sebelum / Sesudah | Kriteria Penerimaan | Status | Rencana Revisi bila Gagal |
|---|---|---|---|---|---|---|
| **Atribusi & sumber primer** | Memastikan seluruh referensi visual dan arsip berasal dari sumber kredibel dengan hak pakai jelas. | URL langsung, nomor inventaris/shelfmark, lisensi, dan verifikasi akses langsung (bukan ringkasan teks). | **Sebelum:** Dokumen 11 mencatat tautan ArtStation; belum ada katalog objek museum budaya.<br>**Sesudah:** 6 URL ArtStation Alice Fernandez + 5 objek museum/Wikimedia (`Met 1987.142.255`, `Met 2002.523`, `TM-10015757`, `TM-10015740`, `LACMA M.88.72`, `TM-60037425`) dibuka & diverifikasi langsung pada host tanpa blokir. URL salah/404 disisihkan; 2 item Leiden (`OD-11606`, `P-045084`) dicatat jujur terkendala akses host. | Semua sumber yang dipakai memiliki tautan langsung aktif, identitas koleksi/inventaris jelas, dan gambar hanya disematkan jika lisensi mengizinkan. | **PASS** *(sumber ArtStation & 5 objek utama)* / **NOT TESTED** *(verifikasi ulang 2 item Leiden)* | Ganti sumber rusak dengan objek museum terbuka lain atau verifikasi ulang item Leiden langsung oleh pemilik sebelum mengutip detail visualnya. |
| **Budaya (Kahuripan abad XI)** | Menjamin busana, rambut, kain, dan wadah Wira berakar pada Jawa Timur abad XI tanpa anakronisme atau salah kasta. | Klasifikasi tiap elemen: bukti langsung / analogi lintas waktu-wilayah / interpretasi artistik; celah bukti dilaporkan. | **Sebelum:** Wira 07 memakai labu, keranjang, pita, dan selendang tanpa verifikasi sejarah (`tools/wira07/README.md`).<br>**Sesudah (riset):** 5 bukti visual terklasifikasi + daftar larangan (tanpa *blangkon*, *tekes* Majapahit, baju modern, ornamen dewa/fantasi); **belum diterapkan ke desain visual Wira**. | Pemilik menyetujui batasan budaya dan setiap bagian desain Wira baru memiliki label sumber jelas tanpa elemen anakronistis tersembunyi. | **NOT TESTED** *(penerapan pada desain Wira)* | Pangkas ornamen tanpa dasar budaya, tandai ulang interpretasi fungsional secara eksplisit, atau ganti bentuk wadah/kain sesuai bukti terdekat. |
| **Penerimaan artistik lama (≤ Wira 07)** | Merekam status seluruh desain terdahulu agar tidak dipoles ulang secara keliru. | Evaluasi pemilik atas Wira 01–07. | **Sebelum:** Pengujian teknis Wira 07 lulus 37 cek lokal.<br>**Sesudah:** Seluruh desain hingga Wira 07 ditolak pemilik (`docs/08`, `docs/11`, `docs/12`). | Disetujui pemilik sebagai dasar produksi. | **FAIL** | Pertahankan Wira 06 dan 07 hanya sebagai arsip kontrol pembanding; jangan lanjutkan produksi dari aset lama. |
| **Anatomi** | Memastikan proporsi tabib usia 20-an berisi wajar, tangkas, tidak bantat dari atas, dan bukan tubuh petarung. | Uji bentuk polos A (6,5 kepala) vs B (6 kepala), tegak tanpa rambut; kunci badan, ubah kepala saja (+8,3%). | **Sebelum:** Wira 06 lengan rapat/kaki sempit; Wira 07 badan ×1,36 tampak pendek dari atas.<br>**Sesudah:** Belum ada model/gambar polos baru. | Pada 45° dan tinggi 12% (86/65 px), proporsi kepala–bahu–pinggul–tungkai terbaca wajar di tampak depan, samping, belakang, dan atas; disetujui pemilik. | **NOT TESTED** | Ubah satu variabel per uji (ukuran kepala saja, lalu bila perlu isi dada/paha ±5% secara terpisah) sebelum menambah pakaian. |
| **Siluet** | Memisahkan Wira sebagai tabib dari Bahula dan warga di 8 arah dan 3 pose inti. | Uji Alternatif 1 (selempang pinggul-belakang) vs Alternatif 2 (gendongan punggung) pada pose diam, jalan, periksa pasien; warna, abu-abu, dan siluet hitam polos. | **Sebelum:** Wira 06 bersinggungan dengan Bahula; Wira 07 kepala–bahu–keranjang menyatu dan keranjang hilang di sisi kanan.<br>**Sesudah:** Dua alternatif tertulis siap diuji setelah izin. | Kepala–bahu bebas tumpukan, celah siku–pinggang & antarkaki terbaca, wadah terlihat minimal 7/8 arah, dan satu telapak bebas keluar kontur saat memeriksa pasien. | **NOT TESTED** | Geser sudut/offset wadah, sederhanakan komponen menjadi 1 massa utama, dan buka ruang negatif lengan sebelum menyentuh warna. |
| **Konsistensi** | Menjaga identitas tokoh, sisi wadah, arah cahaya, dan keseragaman gaya satu layar. | 8 arah tanpa *flip* otomatis, 3 aksi inti, cahaya uji kiri-atas, pembandingan bersama Bahula, warga, dan latar Dukuh Wates. | **Sebelum:** Wira 07 `FAIL` keseragaman satu layar terhadap Bahula, HUD, dan prop lama.<br>**Sesudah:** Belum diuji pada desain baru. | Wadah tidak pernah bertukar sisi, proporsi/garis/nilai terang stabil di 8 arah, dan Wira serasi dengan gaya bersama Stage 1. | **NOT TESTED** | Kunci sumber model/turnaround lintas arah, koreksi bobot tulang atau palet nilai, dan selaraskan panduan garis tinta Bahula/warga. |
| **Ciri generatif** | Mencegah artefak cacat AI atau cacat geometri/tekstur prosedural. | Inspeksi visual frame diam, 8 arah, dan transisi gerak pada ukuran asli dan ukuran bermain. | **Sebelum:** Wira 07 memiliki detail jari/daun kabur dan pita kaku.<br>**Sesudah:** Tidak ada aset generatif yang dibuat pada sesi ini. | Nol jari melebur/ekstra, nol anatomi patah, nol tali buntu, nol motif berubah acak, dan nol garis berkedip. | **NOT TESTED** | Perbaiki langsung pada berkas sumber yang bisa diedit (turnaround/mesh/tekstur/skinning); hentikan generasi massal jika artefak berulang. |
| **Keterbacaan** | Memastikan pemain mengenali Wira, arah hadap, dan aksi merawat secara instan di ukuran bermain. | Elevasi 35/45/55° terpisah dari ukuran 10/12/14%; cek 86/65 px dan 75/56 px; uji acak 8 arah tanpa label (2 detik/tampilan) di antara Bahula & 2 warga pada seluruh Stage 1. | **Sebelum:** Wira 06 & 07 gagal keterbacaan gestur/siluet di kerumunan dan saat menunduk.<br>**Sesudah:** Protokol uji terkunci; belum dijalankan. | Pengamat mengenali Wira dan arah hadapnya minimal **7/8** di tiap ukuran (86/65 px dan 75/56 px), termasuk di hutan, jembatan, dan kerumunan Dukuh Wates. | **NOT TESTED** | Perkuat pemisahan nilai terang–gelap (value), besarkan ciri utama wadah/selempang, atau kurangi kepadatan latar di jalur jalan. |
| **Performa** | Memastikan kelancaran nyata di perangkat pemilik (RTX 3050) pada rute penuh Stage 1. | 3 kali pengulangan rute penuh Stage 1 setelah pemanasan, tanpa rekaman dan tanpa `--fixed-fps`; catat median & p95 waktu bingkai, RAM, VRAM, waktu muat. | **Sebelum:** Wira 07 memakai ~100 MiB atlas mentah tanpa profil nyata.<br>**Sesudah:** Belum ada aset baru yang dijalankan di Godot. | Tidak ada lonjakan *frame time* mengganggu di mesin pemilik (ambang FPS spesifik ditetapkan saat uji awal); jejak VRAM/RAM terukur dan wajar. | **NOT TESTED** | Kurangi dimensi atlas, jumlah poligon, atau biaya shader sesuai hasil *profiler* Godot. |
| **Kompatibilitas** | Memastikan aset baru berjalan mulus di Godot 4.7 GL Compatibility tanpa merusak proyek lama. | Uji 1280×720 dan 960×540 pada GL Compatibility; tidak memakai fitur khusus Forward+; tidak menimpa `sheet.svg`/scene kontrol tanpa izin. | **Sebelum:** Wira 07 lulus 37 cek teknis historis, tetapi tidak mencakup desain baru.<br>**Sesudah:** Proyek Godot tidak diubah pada sesi ini. | Nol galat impor/runtime pada dua resolusi, pivot tanah & tumbukan cocok, dan *shader* garis/bayangan bekerja di GL Compatibility (teruji dengan `naungan.gdshader` aktif & nonaktif). | **NOT TESTED** | Gunakan material/shader kompatibel Compatibility (hindari tekstur *normal-roughness* layar Forward+), perbaiki skala/pivot dan metadata ekspor. |
| **Waktu** | Menjaga agar jalur produksi yang dipilih tetap ekonomis dibanding 2D. | Catat durasi kalender nyata dari awal sampai hasil setara disetujui (3 pose, siklus jalan 8 arah, 2 revisi sama, koreksi agen, integrasi Stage 1), pisahkan menit kerja pemilik. | **Sebelum:** Dokumen 10 baru memiliki asumsi anggaran 12–31 jam tanpa pengukuran aktual.<br>**Sesudah:** Belum ada uji produksi aktual. | Hasil diterima pemilik dan durasi kalender nyata **≤ 1,5× perombakan 2D setara** (termasuk biaya perubahan peta bila jalur 3D menuntutnya). | **NOT TESTED** | Sederhanakan jalur, kurangi kompleksitas rig/detail, atau beralih ke jalur pembanding (2D penuh atau sprite prarender) yang lolos batas 1,5×. |

---

## 6. Penutup: Lokasi Dokumen, Saran Model, dan Satu Keputusan Desain Utama

- **Lokasi dokumen ini:** `docs/13_RISET_BUSANA_SILUET_WIRA.md` (berkas baru; tidak menimpa dokumen lama).
- **Saran model untuk langkah berikut `[USULAN]`:**
  - Untuk tahap selanjutnya setelah pemilik memberi izin — yaitu mengevaluasi draf tampak depan/samping/belakang (*turnaround*) pertama, memeriksa proporsi A (6,5 kepala) vs B (6 kepala), mengaudit kesetiaan budaya Kahuripan abad XI, serta membandingkan siluet pada 86/65/75/56 px — disarankan tetap memakai model penalaran visual tingkat tertinggi yang mampu memeriksa gambar langsung secara teliti, misalnya **Gemini 4 Neon (Extra High)** (atau model penalaran visual setara yang tersedia).
  - Untuk pekerjaan teknis berulang kelak (skrip pembanding, audit ukuran piksel, rekap log waktu), tingkat penalaran **High / Medium** sudah memadai. *(Catatan jujur: belum ada uji banding performa antar-model pada proyek ini.)*
- **Satu keputusan desain yang paling berpengaruh saat ini:**
  > **Pilih arsitektur siluet bawaan obat Wira untuk putaran uji pertama nanti: Alternatif 1 — Selempang kain diagonal di atas dada terbuka dengan satu wadah obat kompak di sisi-belakang pinggul *(rekomendasi utama)*, atau Alternatif 2 — Gendongan punggung rendah-menengah dengan tali bahu kembar.**

*(Tahap berhenti pada riset dan perencanaan. Tunggu keputusan pemilik dan izin eksplisit sebelum memulai pembuatan gambar, model, atau pengujian di Godot.)*
