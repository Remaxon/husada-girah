# Panduan produksi aset vektor Husada Girah

## Mulai di sini

1. Buka proyek **Calon Arang** di Codex. Pilih **GPT-6.2 Astra** dengan tingkat penalaran **High**.
2. Salin prompt **Langkah 1** di bawah. Codex bisa membaca dokumen ini langsung dari proyek.
3. Lihat cuplikan Desa Girah pada ukuran gameplay. Jika tampilannya sudah cocok, lanjutkan ke langkah berikutnya dan ganti model sesuai tabel. Kamu bisa tetap memakai chat yang sama. Di chat baru, sertakan path dokumen ini dan artefak terakhir yang sudah disetujui.

Kalau ingin memakai satu model sepanjang produksi, pilih **GPT-6.2 Sol**. Gunakan **High** untuk Langkah 1 dan **Medium** untuk langkah lain. **Max** bisa dicoba untuk satu persoalan rumit yang masih buntu setelah percobaan di **High**. Terra atau Luna di **Low** cocok untuk tugas rutin seperti mencatat ukuran file atau memeriksa penamaan.

| Langkah | Model | Hasil |
| --- | --- | --- |
| 1. Arah visual dan cuplikan Desa Girah | GPT-6.2 Astra · High | Panduan gaya ringkas, contoh SVG, dan satu adegan pratinjau |
| 2. Karakter dan animasi | GPT-6.2 Sol · Medium | Wira dan Bahula lengkap untuk animasi yang dipakai prototipe |
| 3. Lingkungan empat stage | GPT-6.2 Sol · Medium | Paket prop, vegetasi, permukaan, dan atmosfer per stage |
| 4. Herbal, ikon, dan UI | GPT-6.2 Sol · Medium | Set ilustrasi dan komponen antarmuka |
| 5. NPC, musuh, dan efek | GPT-6.2 Sol · Medium | Sprite, potret, dan efek sesuai kebutuhan tiap stage |
| 6. Tinjauan visual dan pemasangan | GPT-6.2 Astra · High | Pemeriksaan lintas stage, perbaikan visual, dan pemasangan aset yang sudah siap |

## Arah visual yang disepakati

- **Kamera.** Top-down agak miring. Atap, sebagian dinding depan, dan badan karakter terlihat. Tetapkan kemiringan yang konsisten lewat cuplikan pertama, lalu pakai acuan itu untuk semua objek dunia.
- **Bentuk.** Ambil pelajaran dari *Wytchwood* tentang siluet dan cara karakter, tanaman, serta benda tampak berasal dari satu buku cerita. Gunakan desain asli yang berpijak pada latar Jawa Timur Klasik di GDD. Tandai detail budaya, busana, atau arsitektur yang masih perlu rujukan.
- **Suasana.** Desa Girah terasa tenang dan agak muram di sekitar rumah dan pelita. Warna menjadi lebih dingin, pandangan lebih terbatas, dan ungu teluh makin terasa saat mendekati batas hutan. Pakai *Darkwood* sebagai acuan penataan gelap dan terang. Uji supaya jalan, tokoh, dan benda interaktif tetap terbaca di tengah kabut.
- **Warna dan detail.** Mulai dari palet GDD di `docs/02_GDD.md`. Gunakan krem lontar dan kayu tua untuk material serta UI, hijau sirih untuk penyembuhan, dan ungu pekat untuk teluh. Uji warna berdampingan pada ukuran gameplay. Pakai bidang warna jelas, bayangan sederhana, detail pada bagian yang membantu pengenalan, serta sedikit variasi bentuk yang mengikuti materialnya.
- **Berkas.** Simpan gambar sebagai SVG dengan bentuk dan jalur yang dapat diedit. Ekspor PNG transparan untuk strip animasi, atlas, atau tekstur bila dibutuhkan Godot. Catat sumber rujukan, penggunaan AI, dan keputusan visual penting untuk laporan proyek.
- **Cakupan.** Produksi ini mencakup visual. Kerjakan cuplikan dan pengujian dengan adegan pratinjau terpisah. Gunakan konfigurasi gameplay prototipe sebagai acuan untuk ukuran, posisi, dan kompatibilitas.

## Prompt siap pakai

### Langkah 1 — Arah visual dan cuplikan Desa Girah

**GPT-6.2 Astra · High**

```text
Baca docs/06_PANDUAN_PRODUKSI_ASET_VEKTOR.md. Kerjakan Langkah 1 untuk Husada Girah. Gunakan GDD, scene Stage01_DesaGirah, dan concept sheet Wira serta Bahula sebagai konteks. Arah visualnya adalah top-down agak miring, ilustrasi vektor bernuansa lontar, dengan keterbacaan bentuk ala Wytchwood dan Desa Girah yang tenang lalu makin mencekam mendekati kabut teluh.

Buat panduan gaya ringkas yang mencatat palet dan fungsi warnanya, kemiringan kamera, proporsi, bayangan, detail, skala, pivot, dan cara ekspor. Buat contoh SVG yang benar-benar dapat diedit untuk Tabib Wira dan Mpu Bahula (masing-masing satu pose), satu rumah, satu petak jalan, serta tiga ikon herbal dari data/herbs.json. Tampilkan kedua karakter dan properti dalam satu adegan pratinjau Godot dengan area aman, cahaya pelita, dan batas kabut. Sertakan tiga ikon sebagai contoh pada ukuran inventori.

Pakai lokasi baru untuk contoh SVG dan scene pratinjau. Pertahankan aset prototipe, main scene, dan logika gameplay. Cek hasil pada viewport proyek 1280 × 720 dan pada ukuran tampil sehari-hari. Jika Godot bisa dijalankan, tampilkan tangkapan pratinjau. Jika tidak, sajikan pratinjau statis dan sebutkan batas pengujiannya. Berikan tautan ke berkas yang dibuat dan minta satu keputusan tentang arah visual sebelum produksi dilanjutkan.
```

**Yang kamu nilai.** Apakah Wira langsung bisa dibedakan dari Bahula? Apakah rumah dan karakter terasa dilihat dari kamera yang sama? Apakah transisi dari jalur yang aman ke batas kabut terasa? Pilih perubahan yang paling terlihat di ukuran permainan, misalnya “Wira perlu siluet tas yang lebih jelas”.

### Langkah 2 — Karakter dan animasi

**GPT-6.2 Sol · Medium**

```text
Baca docs/06_PANDUAN_PRODUKSI_ASET_VEKTOR.md dan panduan gaya yang disetujui dari Langkah 1. Kerjakan Langkah 2. Buat sumber SVG Tabib Wira dan Mpu Bahula beserta animasi idle dan walk yang digunakan prototipe. Baca scripts/components/DirectionalCharacterSprite.gd dan scene kedua pemain sebelum mengekspor. Ikuti format strip PNG horizontal dengan frame 128 × 128 sesuai konfigurasi saat ini, arah down, up, right, dan tampilan kiri dari pencerminan kanan. Pastikan titik pijak stabil, siluet konsisten, dan gerak tidak terpotong di tepi frame. Tampilkan kedua tokoh bergerak di adegan pratinjau dan laporkan ukuran strip serta hasil uji. Simpan hasil baru tanpa menimpa aset prototipe.
```

### Langkah 3 — Lingkungan empat stage

**GPT-6.2 Sol · Medium**

Urutan produksi lingkungan mengikuti stage. Mulai dari **Desa Girah**, lalu **Hutan Bambu/Sendang**, **Pedepokan Girah**, dan **Altar Durga**. Salin prompt yang sama untuk setiap paket dan isi nama stage.

```text
Baca docs/06_PANDUAN_PRODUKSI_ASET_VEKTOR.md, panduan gaya yang disetujui, dan scene stage yang saya sebutkan. Kerjakan Langkah 3 untuk [NAMA STAGE]. Mulai dengan membaca tekstur, prop, dan permukaan yang benar-benar dipakai atau dibutuhkan stage. Buat satu paket SVG yang koheren beserta ekspor yang diperlukan Godot. Gunakan skala dan sudut dari pratinjau Desa Girah. Pertimbangkan sambungan tile, titik pijak prop, dan urutan gambar saat karakter berjalan melewati bangunan atau pohon. Uji satu bagian map dengan kedua tokoh dan sertakan pratinjaunya. Catat aset siap pakai dan aset yang masih memerlukan keputusan budaya atau visual. Kerjakan satu stage ini saja.
```

### Langkah 4 — Herbal, ikon, dan UI

**GPT-6.2 Sol · Medium**

```text
Baca docs/06_PANDUAN_PRODUKSI_ASET_VEKTOR.md, panduan gaya, data/herbs.json, data/symptoms.json, dan scene UI yang memakai asetnya. Kerjakan Langkah 4. Mulai dari satu contoh kelompok herbal berisi 5–8 item yang bentuknya mudah tertukar dan tampilkan di ukuran inventori. Pakai bagian tanaman dan siluet yang sesuai dengan identitas tiap item. Bedakan item dengan bentuk, pola daun atau rimpang, dan warna. Pertahankan ID data yang ada. Tandai identifikasi botani yang masih perlu sumber.

Setelah kelompok pertama terbaca, lanjutkan secara bertahap ke 40 ikon herbal, ikon gejala dan tag yang dibutuhkan, serta visual HUD, Buku Lontar Usada, dan Kuali Racik. Gunakan gaya ikon yang sama pada semua layar. Pertahankan teks UI sebagai teks Godot supaya mudah dibaca dan diedit. Sertakan pratinjau ikon pada latar inventori dan satu layar asli. Simpan sumber SVG, ekspor yang diperlukan, dan catatan aset.
```

### Langkah 5 — NPC, musuh, dan efek

**GPT-6.2 Sol · Medium**

```text
Baca docs/06_PANDUAN_PRODUKSI_ASET_VEKTOR.md, panduan gaya, GDD, dan scene entitas yang relevan. Kerjakan Langkah 5 per kelompok. Mulai dengan warga sakit dan sembuh di Desa Girah. Lanjutkan dengan NPC dan potret dialog, lalu musuh dan Calon Arang, kemudian efek visual. Ambil kebutuhan pose, arah, frame, ukuran, dan timing dari scene dan skrip yang memakai tiap aset. Pastikan sosok musuh, bahaya, dan efek serangan terbaca di latar paling gelap. Uji setiap kelompok dalam adegan pratinjau dan sertakan sumber SVG serta ekspor yang diperlukan. Gunakan GPT-6.2 Astra High untuk meninjau desain Calon Arang jika siluet atau identitas visualnya masih belum cocok dengan tokoh dan dunia yang sudah disetujui.
```

### Langkah 6 — Tinjauan visual dan pemasangan

**GPT-6.2 Astra · High**

```text
Baca docs/06_PANDUAN_PRODUKSI_ASET_VEKTOR.md, panduan gaya, dan daftar hasil Langkah 1–5. Kerjakan Langkah 6. Lihat aset lintas stage dan UI pada ukuran permainan. Bandingkan kemiringan kamera, skala tokoh terhadap rumah, siluet, palet, detail, titik pijak, tepi transparan, sambungan tile, urutan gambar, dan keterbacaan di zona gelap. Perbaiki masalah yang terlihat saat bermain dan render ulang bagian yang berubah.

Pasang aset yang siap dengan perubahan sekecil mungkin pada referensi tekstur dan pengaturan visual di scene yang ada. Pertahankan gameplay, collision, kontrol, timing, dan layout peta. Jalankan project Godot serta uji scene dan UI yang disentuh bila lingkungan mendukung. Jika aset memerlukan perubahan gameplay agar bisa dipasang, catat masalah spesifiknya untuk tahap pengembangan gameplay. Laporkan apa yang dipasang, hasil visual yang diverifikasi, dan bagian yang belum bisa diuji. Sertakan catatan sumber dan penggunaan AI.
```

## Rujukan

- [GDD Husada Girah](02_GDD.md)
- [Wytchwood — Whitethorn Games](https://whitethorngames.com/wytchwood)
- [Trailer resmi Darkwood](https://www.youtube.com/watch?v=3S3tmWfFACQ)
- [Panduan pemilihan model OpenAI](https://developers.openai.com/api/docs/guides/model-selection)
- [Dokumentasi impor gambar Godot 4.7](https://docs.godotengine.org/en/4.7/tutorials/assets_pipeline/importing_images.html)
