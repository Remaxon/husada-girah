# 14 · Hasil Uji Proporsi Polos (A vs B) dan Siluet Opsi A — Tabib Wira (Alternatif 1)

**Tanggal:** 13 Desember 2026  
**Proyek:** Husada Girah (Calon Arang) — Proyek Godot di `C:\Calon Arang`  
**Tahap Aktif:** Uji konsep 2D pra-produksi pertama (**Opsi A** — izin pemilik diberikan pada 13 Desember 2026 setelah memilih **Alternatif 1**). **Tidak ada perubahan pada proyek Godot, tidak ada instalasi alat, dan belum ada keputusan final untuk animasi, palet warna akhir, sudut kamera, atau jalur 3D/Blender.**  
**Dokumen Acuan:** [08_SETUP_SKILL_SENI.md](08_SETUP_SKILL_SENI.md), [11_ANATOMI_SILUET_WIRA.md](11_ANATOMI_SILUET_WIRA.md), [13_RISET_BUSANA_SILUET_WIRA.md](13_RISET_BUSANA_SILUET_WIRA.md).

---

## 1. Keputusan Pemilik yang Baru Tercatat `[KEPUTUSAN PEMILIK]`

1. **Arsitektur siluet terpilih untuk uji pertama:** **Alternatif 1** — selempang kain tenun polos diagonal di atas dada terbuka dengan **satu wadah obat kompak tertutup di sisi-belakang pinggul**, kain *wdihan* pendek selutut berikat sabuk kain, rambut gelung rendah di tengkuk, bertelanjang kaki.
2. **Jalur uji pertama:** **Opsi A** — lembar konsep 2D polos (*turnaround* 4 tampak + 3 pose inti dari sudut atas) serta uji terkontrol proporsi **A (~6,5 kepala) vs B (~6,0 kepala)** dan uji keterbacaan **86 / 75 / 65 / 56 px** dalam warna datar, abu-abu, dan siluet hitam polos.
3. **Aturan akhir setiap sesi:** Selalu jelaskan rencana langkah selanjutnya dan tanyakan keputusan/persetujuan kepada pemilik.

---

## 2. Daftar Sumber yang Dapat Diedit, Metode, dan Parameter `[FAKTA]`

Seluruh berkas studi disimpan di `docs/studi_opsi_a/` dengan berkas penanda [studi_opsi_a/.gdignore](studi_opsi_a/.gdignore) agar tidak memicu *auto-import* di Godot.

| Berkas | Peran & Metode Pembuatan | Parameter Kunci |
|---|---|---|
| [studi_opsi_a/01_turnaround_alt1.jpg](studi_opsi_a/01_turnaround_alt1.jpg) | **Lembar 1:** *Turnaround* ortografis 4 tampak (Depan, Samping Kiri, Samping Kanan, Belakang) — dihasilkan via *image-generator* (Nano Banana). | `1344×756` px (16:9), latar datar `#E4E0D7` tanpa bayangan lantai/teks. Sisi uji: bahu **kanan** ke pinggul-belakang **kiri** *(variabel uji, belum dikunci final)*. Cahaya kiri-atas, garis tinta gelap, dua tingkat bayangan datar. |
| [studi_opsi_a/02_pose_3aksi_alt1.jpg](studi_opsi_a/02_pose_3aksi_alt1.jpg) | **Lembar 2:** 3 pose fungsi inti dari sudut atas serong (~30°–35°; sasaran awal ~45°) — diturunkan langsung dari Lembar 1 sebagai acuan visual (revisi v4 setelah perbaikan arah & gestur Pose 3). | `1344×756` px, latar `#E4E0D7`. Kiri: **Diam** (serong kanan); Tengah: **Melangkah** (serong kiri); Kanan: **Memeriksa Pasien** (serong kiri, tangan kanan terbuka keluar kontur, tangan kiri pada tutup wadah bambu). |
| [studi_opsi_a/buat_papan_uji.py](studi_opsi_a/buat_papan_uji.py) | Skrip Python lokal (`Pillow 12.3.0`, `NumPy 2.2.6`) yang dapat diedit dan diulang untuk segmentasi, penskalaan kepala terisolasi, pengukuran luma $Y'$, dan rendering 1:1. | Ambang latar jarak warna `>18` dengan *flood-fill* kontur tertutup, resampling `LANCZOS`, skala kepala B = `1,0833×` (+8,33%) di sambungan leher `y=167`, luma `Y' = 0,2126 R + 0,7152 G + 0,0722 B`. |
| [studi_opsi_a/03_uji_ab_proporsi_65_vs_60.png](studi_opsi_a/03_uji_ab_proporsi_65_vs_60.png) | **Papan Uji A vs B:** Tampilan besar (415 px) + skala bermain aktual 1:1 (`86`, `75`, `65`, `56` px) dalam mode Warna Datar, Abu-abu, dan Siluet Polos. | `1480×960` px. Badan, bahu, pinggul, kaki, selempang, dan wadah 100% identik antara A dan B; hanya ukuran kepala yang diubah. |
| [studi_opsi_a/04_uji_skala_siluet_alt1.png](studi_opsi_a/04_uji_skala_siluet_alt1.png) | **Papan Audit 7 Tampak:** Keempat tampak *turnaround* + ketiga pose pada `86`, `75`, `65`, dan `56` px dalam 3 mode (Warna Datar, Abu-abu $Y'$, Siluet Hitam Polos). | `1600×1180` px. Menguji celah ruang negatif, visibilitas wadah dari sisi lawan, dan keterbacaan gestur memeriksa pasien. |

---

## 3. Pengukuran Objektif Hasil Opsi A `[FAKTA]`

### 3.1 Keselarasan 4 Tampak *Turnaround* & Dimensi Ekstraksi

| Tampak | Kotak Batas Asli (`x0, y0, x1, y1`) | Ukuran Ekstrak (`l×t`) | Rasio Lebar/Tinggi |
|---|---|---|---|
| V1 · Depan | `(81, 55, 316, 723)` | `235 × 668 px` | `0,35` |
| V2 · Samping Kiri *(Sisi Wadah)* | `(455, 57, 617, 723)` | `162 × 666 px` | `0,24` |
| V3 · Samping Kanan *(Sisi Lawan)* | `(744, 57, 889, 723)` | `145 × 666 px` | `0,22` |
| V4 · Belakang | `(1029, 57, 1263, 720)` | `234 × 663 px` | `0,35` |
| P1 · Pose Diam | `(124, 57, 350, 719)` | `226 × 662 px` | `0,34` |
| P2 · Pose Melangkah | `(530, 61, 795, 719)` | `265 × 658 px` | `0,40` |
| P3 · Pose Memeriksa Pasien | `(873, 76, 1196, 718)` | `323 × 642 px` | `0,50` |

*Catatan:* Keempat tampak *turnaround* sejajar vertikal dalam selisih 1–3 piksel dari tinggi 666 px.

### 3.2 Pengukuran Proporsi A vs B (Tampak Depan Tegak, Tanpa Rambut)

- **Titik ukur pada V1 (Depan):** Puncak helai rambut `y=56`, puncak tengkorak `y=63`, garis dagu `y=162`, pangkal leher potong `y=167`, garis tengah telapak `y=714` (ujung jempol `y=721`).
- **Kandidat A (dasar):** Tinggi kepala tengkorak–dagu = **`99 px`**, tinggi tengkorak–telapak = **`651 px`** → rasio aktual **`6,58 kepala`** (mendekati hipotesis **6,5 kepala**).
- **Kontrol B (kepala `+8,33%`, badan dikunci 100%):** Tinggi kepala = **`107,2 px`**, tinggi total dengan pembesaran kepala ke atas dari jangkar leher = **`659,7 px`** → rasio aktual **`6,15 kepala`** (mendekati hipotesis **6,0 kepala** tanpa memipihkan tubuh atau memutus sambungan leher).

### 3.3 Pemisahan Nilai Terang–Gelap Bahan (Median Luma $Y'$, 0–255)

| Permukaan | Median Luma $Y'$ | Jarak Nilai dari Bahan Terdekat |
|---|---:|---|
| Latar netral uji | `223,2` | — |
| Selempang kain tenun | `208,7` | `+36,5` di atas kulit dada |
| Kulit dada | `172,2` | `+77,5` di atas wadah bambu |
| Wadah bambu (V2) | `94,7` | `+27,1` di atas kain *wdihan* |
| Kain *wdihan* | `67,6` | `+25,0` di atas rambut |
| Rambut gelung (V4) | `42,6` | Terendah (kontras tajam di puncak kepala) |

Kelima bahan utama membentuk **lima tangga nilai yang tidak saling bertumpuk** pada uji abu-abu.

---

## 4. Evaluasi Independen Art Director `[PENILAIAN]`

### 4.1 Yang Berhasil Kuat pada Putaran Opsi A

1. **Konsistensi 7 tampak tanpa tertukar sisi (`PASS` untuk uji konsep awal):** Pada seluruh 4 tampak *turnaround* dan 3 pose aksi, selempang kain konsisten dari bahu kanan ke pinggul-belakang kiri, wadah bambu bertutup + tabung penyumbat konsisten di pinggul-belakang kiri, dan wajah/rambut/*wdihan* tetap seragam.
2. **Bebas anakronisme dan bebas ciri generatif cacat:** Seluruh tangan memiliki 5 jari utuh dan kaki 5 jari utuh; nol *blangkon*, nol topi *tekes* Majapahit, nol baju modern, nol sepatu bot fantasi, nol perhiasan dewa, dan nol botol magis bercahaya.
3. **Pose 3 (Memeriksa Pasien) dan Pose 2 (Melangkah) sangat tajam bahkan di siluet hitam 56 px:**
   - Pada `04_uji_skala_siluet_alt1.png` Mode 3 (Siluet Polos), **Pose 7 (Periksa Pasien)** langsung terbaca pada **86, 75, 65, hingga 56 px**: lengan kanan + telapak terbuka keluar kontur penuh, siku kiri menekuk membentuk segitiga ruang negatif tepat di atas wadah bambu, dan kedua tungkai terpisah rapi.
   - **Pose 6 (Melangkah)** juga tetap jernih hingga 56 px: langkah kaki terpisah, lengan bebas mengayun, dan tonjolan wadah bambu di belakang pinggul terbaca.
4. **Sisi lawan wadah (V3 Samping Kanan) membaik dibanding Wira 07:** Pada tampak samping kanan, tepi belakang wadah bambu masih mengintip di belakang pinggul pada 86/75 px (meski tipis di 56 px), sehingga tidak hilang total seperti keranjang Wira 07.

### 4.2 Kelemahan Nyata yang Ditemukan oleh Audit Piksel (Wajib Diperbaiki Sebelum Produksi)

1. **Siluet Pose Diam (P1) dan Tampak Depan (V1) terlalu rapat pada Mode 3 (Siluet Hitam 56–65 px):**
   - Pada `04_uji_skala_siluet_alt1.png`, karena lengan pada Pose Diam & Depan tergantung agak rapat ke pinggul dan wadah bambu terlalu dekat di belakang lengan kiri, **tangan kiri + wadah + *wdihan* menyatu menjadi satu blok di siluet hitam polos 56–65 px**.
   - *Rencana revisi 1 variabel:* Buka sudut siku/lengan Pose Diam sedikit lebih keluar (tangan kiri menekuk ringan menyentuh tutup wadah sehingga terbuka celah ruang negatif di ketiak/pinggang) dan geser *offset* wadah bambu sekitar **15–20% lebih keluar ke sisi-belakang pinggul** (tetap jauh di bawah garis bahu!).
2. **Sudut pandang Lembar 2 masih sekitar ~30°–35°, belum 45° curam:**
   - Secara visual, `02_pose_3aksi_alt1.jpg` memperlihatkan tinggi dada dan paha mendekati elevasi ~30°–35° (serupa perspektif *Hades*). Saat kelak masuk uji elevasi geometris **35° / 45° / 55°**, sudut 45° yang lebih curam akan memampatkan badan lebih pendek — sehingga revisi pembukaan siku dan *offset* wadah pada poin 1 menjadi makin penting.
3. **Perbandingan A (~6,5 kepala) vs B (~6,0 kepala):**
   - **A (`6,58 kepala`)** terasa sedikit lebih dewasa, tenang, dan wajar di ukuran besar maupun **86 px (12% 720p)**, namun pada **56 px** kepala mulai terasa agak mungil.
   - **B (`6,15 kepala`, kepala +8,3%)** mempertahankan tubuh berisi wajar tanpa kesan *chibi*, sekaligus membuat arah wajah dan gelung rambut sedikit lebih mudah dibaca pada **65 px dan 56 px**.
   - *Penilaian:* Keduanya layak — **B unggul tipis pada keterbacaan wajah di skala kecil (56–65 px)**, sementara **A unggul tipis pada kewajaran proporsi dewasa di 86 px**. Pilihan akhir antara A dan B menjadi masukan penting dari pemilik.

---

## 5. Pembaruan Quality Gate Berbasis Bukti `[FAKTA]` `[USULAN]`

| Aspek / Gerbang | Tujuan | Parameter | Bukti Sebelum / Sesudah | Kriteria Penerimaan | Status | Rencana Revisi |
|---|---|---|---|---|---|---|
| **Atribusi & sumber primer** | Menjamin rujukan visual & budaya sah dan tercatat. | Tautan objek, inventaris, lisensi, dan skrip/sumber lokal. | **Sebelum:** 6 URL ArtStation + 5 objek museum terverifikasi (`docs/13`).<br>**Sesudah:** Sumber Opsi A (`01`–`04` + `buat_papan_uji.py`) terdokumentasi lengkap dengan `.gdignore`. | Semua berkas sumber dan referensi tersimpan dan terlacak. | **PASS** *(sumber utama & paket Opsi A)* | Verifikasi ulang 2 arsip Leiden hanya jika dibutuhkan referensi relief abad XI tambahan. |
| **Budaya (Kahuripan abad XI)** | Menjaga kesesuaian busana, rambut, kain, dan wadah pada desain Wira baru. | Audit anakronisme pada `01_turnaround_alt1.jpg` & `02_pose_3aksi_alt1.jpg` melawan daftar `docs/13 §2.3`. | **Sebelum:** Wira 07 memakai labu/pita/keranjang tanpa dasar sejarah.<br>**Sesudah:** Opsi A lolos audit visual bebas *blangkon*, *tekes*, baju modern, sepatu bot, dan ornamen dewa/fantasi; **menunggu persetujuan akhir pemilik**. | Disetujui pemilik dan seluruh interpretasi fungsional (selempang & wadah bambu) tetap dicatat transparan. | **NOT TESTED** *(menunggu penerimaan pemilik)* | Sesuaikan detail ikatan *wdihan* atau tutup wadah bila pemilik meminta perubahan budaya. |
| **Anatomi (Uji A vs B)** | Menentukan rasio kepala ideal tanpa memipihkan tubuh. | `03_uji_ab_proporsi_65_vs_60.png`: A (`6,58 kepala`) vs B (`6,15 kepala`, kepala +8,3%), badan terkunci 100%, dicek di 86/75/65/56 px. | **Sebelum:** Wira 06 sempit/kaku; Wira 07 bantat (×1,36).<br>**Sesudah:** Papan perbandingan A vs B tersedia lengkap (warna, abu-abu, siluet) tanpa cacat sambungan leher; **belum diputuskan pemilik**. | Pemilik memilih A atau B (atau meminta putaran +5% isi dada/paha terpisah). | **NOT TESTED** *(menunggu pilihan pemilik)* | Bila keduanya masih terasa kurus, lakukan 1 putaran terpisah menambah isi dada/paha +5% tanpa mengubah sendi. |
| **Siluet (Alternatif 1)** | Memastikan siluet tabib terbaca jelas di 86/75/65/56 px dalam 3 aksi inti. | `04_uji_skala_siluet_alt1.png`: 7 tampak × 4 ukuran × 3 mode. | **Sebelum:** Wira 07 menumpuk kepala–bahu–keranjang; keranjang hilang di sisi kanan.<br>**Sesudah:** **Pose Melangkah & Periksa Pasien kuat hingga 56 px**; **Pose Diam & Depan masih terlalu rapat di siluet hitam polos 56–65 px** (lengan kiri & wadah menyatu). | Semua 3 pose + minimal 7/8 arah memperlihatkan celah lengan–pinggang dan tonjolan wadah pada siluet polos 65–86 px. | **FAIL** *(khusus celah siku & offset wadah pada Pose Diam/Depan)* | Revisi 1 putaran: buka siku Pose Diam + geser *offset* wadah 15–20% keluar pinggul-belakang. |
| **Konsistensi** | Menjaga keseragaman identitas & sisi wadah lintas tampak. | Audit 7 tampak (`01` + `02`) tanpa *flip* otomatis. | **Sebelum:** Wira 07 gagal seragam dengan Bahula/HUD.<br>**Sesudah:** 7/7 tampak Wira baru konsisten sisi selempang, wadah, wajah, dan gaya tinta; **belum diuji 8 arah penuh maupun satu layar bersama Bahula & warga**. | 8 arah penuh konsisten dan serasi satu layar bersama Bahula, warga, dan latar Stage 1. | **NOT TESTED** *(8 arah & satu layar Stage 1)* | Uji bersama Bahula & warga Dukuh Wates setelah 1 pose polos disetujui. |
| **Ciri generatif** | Bebas jari melebur/ekstra, tali buntu, dan cacat anatomi. | Inspeksi visual pembesaran penuh pada `01` dan `02`. | **Sebelum:** Wira 07 jari/daun kabur, pita kaku.<br>**Sesudah:** 7/7 tampak pada `01` dan `02` diperiksa langsung — seluruh tangan 5 jari, kaki 5 jari, tali selempang utuh, nol pola acak. *(Baru mencakup 2 lembar diam, belum siklus animasi.)* | Nol cacat pada 2 lembar konsep diam **dan** seluruh frame gerak kelak. | **PASS** *(lembar konsep diam Opsi A)* / **NOT TESTED** *(siklus animasi)* | Audit ulang setiap lembar revisi atau frame gerak yang baru dibuat. |
| **Keterbacaan** | Memastikan pengenalan Wira di latar Dukuh Wates pada 86/65 & 75/56 px. | Pemisahan luma $Y'$ (`208,7 / 172,2 / 94,7 / 67,6 / 42,6`) + uji acak 8 arah (≥7/8) bersama Bahula & warga. | **Sebelum:** Belum diuji pada desain baru.<br>**Sesudah:** Nilai abu-abu 5 bahan terpisah baik di latar netral; **belum diuji pada latar Dukuh Wates, elevasi 35/45/55°, dan kerumunan warga**. | Pengenalan Wira ≥7/8 pada 86/65 px dan 75/56 px di latar desa, hutan, jembatan, dan kerumunan. | **NOT TESTED** *(latar nyata & uji acak)* | Tempelkan kandidat revisi di tangkapan nyata Dukuh Wates (sore hangat & hutan) sebelum masuk animasi. |
| **Performa, Kompatibilitas & Waktu** | Menjaga kelancaran di RTX 3050, Godot 4.7 GL Compatibility, dan durasi ≤1,5× 2D. | Profil Stage 1, uji 1280×720 & 960×540, catatan jam kalender. | **Sebelum & Sesudah:** Proyek Godot tidak diubah pada tahap Opsi A. | Memenuhi seluruh ambang pada `docs/13 §5`. | **NOT TESTED** | Baru diukur saat masuk uji integrasi Stage 1 setelah desain & kamera disetujui. |

---

## 6. Saran Model & Rencana Langkah Berikutnya `[USULAN]`

- **Saran model untuk langkah berikut:** Tetap gunakan **Gemini 4 Neon (Extra High)** untuk meninjau revisi siluet Pose Diam/Depan, mengaudit uji tempel di latar nyata Dukuh Wates, dan mengevaluasi uji sudut kamera **35° / 45° / 55°**; gunakan tingkat **High/Medium** untuk menjalankan ulang skrip audit piksel `buat_papan_uji.py`.
- **Rencana langkah berikutnya (menunggu keputusan pemilik):**
  1. Memperbaiki satu kelemahan nyata yang ditemukan papan uji: **membuka jarak siku pada Pose Diam/Depan + menggeser *offset* wadah bambu 15–20% lebih keluar di sisi-belakang pinggul** (menerapkan pilihan proporsi **A** atau **B** yang Anda pilih), lalu
  2. Melakukan **uji tempel skala bermain (86/65 px dan 75/56 px) di atas latar nyata Stage 1 (Dukuh Wates: desa, hutan, dan berdampingan dengan Bahula/warga)** untuk memeriksa kontras cahaya dan keterbacaan sebelum menyentuh uji kamera 35/45/55° atau produksi animasi.
