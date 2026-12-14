# 15 · Uji Tempel Skala Bermain Proporsi A pada Seluruh Stage 1 (Dukuh Wates)

**Tanggal:** 13 Desember 2026  
**Proyek:** Husada Girah (Calon Arang) — Proyek Godot di `C:\Calon Arang`  
**Tahap Aktif:** Uji tempel visual (*composite readability test*) **Proporsi A (~6,5 kepala, Alternatif 1)** di atas seluruh 15 lokasi nyata **Stage 1 (Dukuh Wates)** pada resolusi **1280×720** (`86` & `75` px) dan **960×540** (`65` & `56` px). **Proyek Godot tidak dijalankan dan tidak diubah.**  
**Dokumen Acuan:** [08_SETUP_SKILL_SENI.md](08_SETUP_SKILL_SENI.md), [09_RISET_RAVENSWATCH_GODOT.md](09_RISET_RAVENSWATCH_GODOT.md), [13_RISET_BUSANA_SILUET_WIRA.md](13_RISET_BUSANA_SILUET_WIRA.md), [14_UJI_PROPORSI_SILUET_OPSI_A.md](14_UJI_PROPORSI_SILUET_OPSI_A.md).

---

## 1. Keputusan Pemilik yang Berlaku `[KEPUTUSAN PEMILIK]`

1. **Proporsi terpilih untuk uji lanjut:** **Proporsi A (~6,5 kepala)** menggunakan [studi_opsi_a/01_turnaround_alt1.jpg](studi_opsi_a/01_turnaround_alt1.jpg) dan [studi_opsi_a/02_pose_3aksi_alt1.jpg](studi_opsi_a/02_pose_3aksi_alt1.jpg) apa adanya **tanpa revisi bentuk/siku/wadah dulu**.
2. **Cakupan uji sesi ini:** Seluruh wilayah aktif **Stage 1 (Dukuh Wates)** — desa awal sore hangat, pusat desa/sumur, gerbang berkabut dan gerbang terbuka, empat rumah pasien, dua jembatan, hutan bambu, serta empat tepi peta. **Stage 3 tetap diabaikan.**
3. **Aturan akhir setiap sesi:** Selalu sebutkan langkah selanjutnya dan tanyakan keputusan kepada pemilik.

---

## 2. Sumber, Metode, dan Daftar Berkas Hasil Uji `[FAKTA]`

Seluruh berkas studi disimpan di `docs/studi_stage1/` dengan [studi_stage1/.gdignore](studi_stage1/.gdignore) agar tidak memicu *auto-import* Godot.

- **Sumber latar nyata Stage 1:** Arsip tangkapan layar proyek pada zoom `1,35` (skala dunia ~12% = `86–88 px` di 720p dan `65 px` di 540p, menjaga skala Wira konsisten terhadap pintu rumah, sumur, Bahula, dan warga): `.godot/wira06-1280x720-2269/` (14 lokasi) dan `.godot/wira06-960x540-2359/` (14 lokasi), dilengkapi `08-tanpa-kabut.png` dan pembanding Wira 07 dari `.godot/wira07-1280x720-9832/` & `.godot/wira07-960x540-9635/` (zoom `1,76`).
- **Metode penempelan:** Skrip dapat diedit [studi_stage1/uji_stage1.py](studi_stage1/uji_stage1.py) mengekstrak pose Wira Proporsi A (`diam`, `jalan`, `periksa`, `belakang`), menskalakan ke tinggi piksel aktual (`86`, `75`, `65`, `56` px; `LANCZOS`), dan menambahkan bayangan kontak lantai elips terpisah (`rgba(16,14,12,105)`, blur `1,5 px`). Pada 4 layar utuh, Wira 06 lama ditambal bersih dari piksel tanah/papan tetangga lalu diganti Wira Proporsi A di tempat yang sama.

| Berkas Keluaran | Isi & Kegunaan |
|---|---|
| [studi_stage1/01_seluruh_stage1_720p_warna.png](studi_stage1/01_seluruh_stage1_720p_warna.png) | Papan **15 lokasi lengkap Stage 1** pada `1280×720` (1:1 piksel aktual), menampilkan Wira Proporsi A di **86 px (12%)** dan **75 px (kontrol)** berdampingan dengan Bahula, warga, dan arsip lama. |
| [studi_stage1/02_seluruh_stage1_720p_abu_abu.png](studi_stage1/02_seluruh_stage1_720p_abu_abu.png) | Versi **abu-abu ($Y'$)** untuk seluruh 15 lokasi `1280×720` guna menguji pemisahan nilai terang–gelap murni. |
| [studi_stage1/03_seluruh_stage1_540p_65_vs_56px.png](studi_stage1/03_seluruh_stage1_540p_65_vs_56px.png) | Papan **15 lokasi lengkap Stage 1** pada `960×540` (1:1 piksel aktual) pada **65 px (12%)** dan **56 px (kontrol)** + strip abu-abu 3 latar ekstrem (Rumah Mbok Sari, Jembatan Utara, Hutan). |
| [studi_stage1/04_banding_sebelum_sesudah_720p.png](studi_stage1/04_banding_sebelum_sesudah_720p.png) | Pembanding langsung **Wira 06** vs **Wira 07 (ditolak)** vs **Proporsi A (86 px · Warna)** vs **Proporsi A (86 px · Abu-abu $Y'$)** di 3 lokasi kunci (Mbok Sari, Jembatan Utara, Hutan Bambu). |
| [studi_stage1/05a_layar_utuh_desa_mboksari_720p_86px.png](studi_stage1/05a_layar_utuh_desa_mboksari_720p_86px.png) | Layar utuh `1280×720` + HUD penuh: Rumah Pasien 2 (Mbok Sari, sore hangat) dengan Wira Proporsi A **86 px** (Pose Memeriksa Pasien). |
| [studi_stage1/05b_layar_utuh_hutan_720p_86px.png](studi_stage1/05b_layar_utuh_hutan_720p_86px.png) | Layar utuh `1280×720` + HUD penuh: Hutan Bambu gelap dengan Wira Proporsi A **86 px** (Pose Melangkah). |
| [studi_stage1/05c_layar_utuh_jembatan_720p_86px.png](studi_stage1/05c_layar_utuh_jembatan_720p_86px.png) | Layar utuh `1280×720` + HUD penuh: Jembatan Utara (papan kayu + sungai + Temulawak) dengan Wira Proporsi A **86 px** (Pose Melangkah). |
| [studi_stage1/05d_layar_utuh_desa_mboksari_540p_65px.png](studi_stage1/05d_layar_utuh_desa_mboksari_540p_65px.png) | Layar utuh `960×540` + HUD penuh: Rumah Pasien 2 (Mbok Sari) dengan Wira Proporsi A **65 px**. |

---

## 3. Pengukuran Kontras Luma $Y'$ di Seluruh 15 Lokasi Stage 1 `[FAKTA]`

Pengukuran menggunakan rumus tampilan $Y' = 0{,}2126 R + 0{,}7152 G + 0{,}0722 B$ (skala `0–255`) pada area latar lokal sekitar titik berdiri Wira (`86 px`) dibandingkan persentil terang Wira (`p85`, kulit/selempang) dan persentil gelap Wira (`p15`, *wdihan*/rambut):

| ID | Lokasi Stage 1 (Dukuh Wates) | Pose Uji | $Y'$ Latar (Median) | Rentang Latar (`p10–p90`) | $\Delta$ Terang Wira | $\Delta$ Gelap Wira | $\Delta$ Terbaik | Catatan Kontras Lokal |
|---:|---|---|---:|---:|---:|---:|---:|---|
| 01 | Desa Awal (Sore + Bahula) | Diam | `148,8` | `128–176` | `18,7` | `91,6` | **`91,6`** | Bawah (*wdihan*) & rambut tajam; dada/selempang lunak di pasir sore. |
| 02 | Pusat Desa (Sumur + Bahula) | Melangkah | `139,4` | `94–155` | `28,8` | `82,2` | **`82,2`** | Kontras cukup baik di tanah/rumput sekitar sumur. |
| 03 | Gerbang (Berkabut) | Belakang | `175,9` | `146–196` | `9,9` | `117,2` | **`117,2`** | Gelap *wdihan*/rambut sangat tajam; punggung & selempang menyatu tipis di jalan sangat terang. |
| 04 | Gerbang (Terbuka / Tanpa Kabut) | Belakang | `177,7` | `156–199` | `11,7` | `119,1` | **`119,1`** | Serupa 03; hilangnya kabut ungu tidak melemahkan pemisahan gelap Wira. |
| 05 | Rumah Pasien 1 · Pak Kartono | Periksa | `145,8` | `107–187` | `21,5` | `88,9` | **`88,9`** | Lengan terbuka terbaca, tapi tepi kulit halus pada jalan terang. |
| 06 | Rumah Pasien 2 · Mbok Sari | Periksa | `161,7` | `141–176` | **`5,6`** | `104,9` | **`104,9`** | **Titik terlemah bagian atas:** kulit/selempang hampir seterang pasir jalan sore (`ΔTerang = 5,6`). |
| 07 | Rumah Pasien 3 · Nyi Warni | Periksa | `147,1` | `139–171` | `20,3` | `90,2` | **`90,2`** | Pola sama dengan Rumah 1 & 2. |
| 08 | Rumah Pasien 4 · Kang Jaka | Periksa | `102,9` | `93–131` | `64,4` | `46,0` | **`64,4`** | Rumput lebih redup → bagian atas & bawah seimbang. |
| 09 | Jembatan Utara (Sungai) | Melangkah | `116,2` | `64–152` | `52,0` | `59,0` | **`59,0`** | **Titik paling ramai:** kontras terendah (`59,0`) + garis vertikal papan kayu bersaing dengan tubuh ramping. |
| 10 | Jembatan Selatan (Sungai) | Melangkah | `115,5` | `63–152` | `52,6` | `58,4` | **`58,4`** | Pola sama dengan Jembatan Utara (`ΔTerbaik` terendah di Stage 1). |
| 11 | Hutan Bambu (Persimpangan) | Melangkah | `64,2` | `51–113` | `104,0` | `7,0` | **`104,0`** | **Sangat kuat:** dada + selempang pucat langsung menonjol; *wdihan* gelap menyatu halus ke lantai hutan. |
| 12 | Tepi Utara (Gerbang Terkunci) | Belakang | `58,8` | `50–112` | `107,3` | `0,1` | **`107,3`** | Punggung & selempang menyala alami di atas gelapnya hutan utara. |
| 13 | Tepi Barat (Hutan + Babi) | Diam | `66,2` | `55–102` | `101,2` | `9,0` | **`101,2`** | Sangat terbaca terhadap hutan gelap & Babi Hutan Liar. |
| 14 | Tepi Timur (Seberang Sungai) | Melangkah | `92,7` | `65–139` | `75,4` | `35,6` | **`75,4`** | Baik; terpisah jelas dari Pegagan & rumput hijau tua. |
| 15 | Tepi Selatan (Kanopi Rimbun) | Diam | `138,8` | `94–211` | `28,7` | `81,6` | **`81,6`** | Baik di tanah depan rumah; rentang latar lebar karena cahaya obor & bayangan pohon. |

---

## 4. Audit Visual & Penilaian Independen Art Director `[PENILAIAN]`

### 4.1 Yang Berhasil Baik

1. **Keterbacaan dua kutub bekerja di seluruh rentang terang–gelap Stage 1:** Karena Wira memadukan bidang atas terang (selempang & kulit) dengan bidang bawah & rambut gelap (*wdihan* & gelung), tidak ada satu pun dari 15 lokasi yang jatuh di bawah `ΔTerbaik = 58` pada 86 px. Di hutan gelap (lokasi `11`–`13`), tubuh atas Wira langsung menjadi titik fokus alami tanpa efek pijar (*glow*).
2. **Peningkatan kualitas visual & gestur yang jauh melampaui Wira 06 dan Wira 07:** Pada `04_banding_sebelum_sesudah_720p.png` dan `05a`–`05c`, Proporsi A terasa manusiawi, tenang, tangkas, dan jauh dari kesan bantat (Wira 07) maupun kaku (Wira 06). Gestur **Pose Memeriksa Pasien** di depan Mbok Sari (`05a`) langsung bercerita tanpa butuh teks.
3. **Skala 12% (`86 px` di 720p / `65 px` di 540p) terbukti jauh lebih layak dibanding `75 / 56 px`:** Untuk tokoh 6,5 kepala yang proporsinya ramping, `86 px` (720p) dan `65 px` (540p) mempertahankan keterbacaan wajah, selempang, dan telapak terbuka; sedangkan pada **`56 px` (540p)** tubuh menjadi sangat sempit (`~19–25 px`) dan detail wajah/wadah hampir habis.

### 4.2 Tiga Masalah Nyata yang Terungkap di Latar Stage 1 (Wajib Ditangani Sebelum Produksi)

1. **Ketebalan garis tinta luar hilang saat gambar konsep diperkecil `7,8×` (`668 px → 86 px`):**
   - Pada `05a` (Mbok Sari) dan `05c` (Jembatan Utara), garis tinta luar Wira menyusut menjadi <0,8 px sehingga tepinya terlihat lembut/agak pudar di atas jalan pasir sore yang sangat terang (`Y'=146–178`) dan di atas garis vertikal papan jembatan (`Y'=116`, `ΔTerbaik` terendah `58,4–59,0`).
   - *Arah solusi:* Saat membuat aset produksi/uji kamera kelak (baik 2D maupun prarender/3D), **garis tinta luar wajib dirender/digambar khusus pada ketebalan target 1,5–2 px aktual di 720p** (bukan mengandalkan gambar 668 px yang langsung diperkecil).
2. **Bagian atas tubuh (kulit + selempang terang) memiliki kontras sangat rendah di jalan pasir sore (`ΔTerang = 5,6–21,5`):**
   - Pada versi abu-abu (`02` dan kolom 4 `04`), di depan Rumah Mbok Sari dan Gerbang, dada dan tangan kanan Wira hampir menyatu nilai abu-abunya dengan jalan pasir kuning-terang yang terlalu cerah (`Y'=162–178`, selaras dengan temuan awal `docs/09 §2`).
   - *Arah solusi:* Kombinasi (a) garis tinta luar 1,5–2 px di ukuran bermain, (b) sedikit menurunkan kecerahan jalan tanah/menguji arahan cahaya desa (bukan menggelapkan seluruh desa), dan/atau (c) menguji nilai bayangan bidang kedua yang lebih tegas pada kulit dan selempang.
3. **Kesenjangan gaya satu layar dengan Bahula, warga, potret HUD, dan lingkungan lama (`FAIL` Keseragaman Satu Layar):**
   - Pada `05a`, `05b`, dan `05c`, menyandingkan Wira 6,5 kepala bergaya *Hybrid Illustration* dengan **Mpu Bahula, Mbok Sari, warga lain, potret HUD kiri-atas (masih memakai *chibi* 4 kepala bergaris hitam tebal 3 px), serta tanah/rumah vektor datar** langsung tampak tidak serasi.
   - *Implikasi:* Setelah Wira dan kamera terkunci, **Bahula, warga, potret HUD, dan perlakuan tanah/pencahayaan Dukuh Wates wajib diselaraskan ke satu bahasa visual dan proporsi bersama**.

---

## 5. Pembaruan Quality Gate Berbasis Bukti `[FAKTA]` `[USULAN]`

| Aspek / Gerbang | Status Sebelum (`docs/14`) | Status Kini (`docs/15`) | Bukti Terukur | Tindakan / Revisi Berikut |
|---|---|---|---|---|
| **Atribusi & sumber primer** | `PASS` | **PASS** | Seluruh 15 tangkapan layar berasal dari arsip proyek lokal + skrip [uji_stage1.py](studi_stage1/uji_stage1.py) dapat diulang. | Pertahankan pencatatan sumber di tiap tahap. |
| **Anatomi (Proporsi A)** | `NOT TESTED` | **PASS** *(pilihan pemilik pada konsep 2D)* | Pemilik memilih **Proporsi A (~6,5 kepala)** dari papan A vs B; di `05a`–`05d` skalanya cocok terhadap pintu rumah dan sumur pada zoom `1,35` (86/65 px). | Kunci Proporsi A sebagai acuan uji kamera 35°/45°/55° dan uji 10%/12%/14%. |
| **Siluet (di latar nyata)** | `FAIL` *(Pose Diam/Depan rapat)* | **FAIL** *(belum direvisi sesuai arahan pemilik + garis tepi terlalu tipis di jembatan/jalan terang)* | Pada `01`–`05c`, Pose Melangkah & Periksa tetap unggul di 86/65 px, namun garis tepi <0,8 px melunak di Jembatan (`09`/`10`) dan Pose Diam/Depan masih rapat di 56 px. | Terapkan garis luar **1,5–2 px aktual di 720p** pada tahap uji kamera/render berikut; evaluasi ulang celah siku hanya bila masih terasa rapat pada sudut 45° sesungguhnya. |
| **Keterbacaan (15 lokasi Stage 1)** | `NOT TESTED` | **FAIL** *(parsial: kuat di hutan `Δ=101–107`, lemah di bagian atas jalan sore `ΔTerang=5,6–12` & jembatan `Δ=58–59`, terlalu tipis di 56 px)* | Diukur di seluruh 15 lokasi pada `1280×720` (`86`/`75` px) dan `960×540` (`65`/`56` px), warna + abu-abu. *(Uji acak 8 arah tanpa label 2 detik belum dijalankan.)* | Utamakan tinggi target **≥12% layar (`86/65 px`, bukan `56 px`)**, perkuat garis tinta luar 1,5–2 px, dan evaluasi kecerahan jalan pasir sore. |
| **Konsistensi (Satu layar Stage 1)** | `NOT TESTED` | **FAIL** | Pada `05a`–`05c`, Wira 6,5 kepala tampak berbeda gaya drastis dari Bahula, warga, potret HUD (4 kepala *chibi*), dan latar vektor datar. | Jadwalkan penyelarasan gaya bersama Bahula, warga, potret HUD, dan tanah/rumah setelah Wira + sudut kamera terkunci. |
| **Budaya, Ciri Generatif, Performa, Kompatibilitas, Waktu** | `PASS` (konsep diam generatif) / `NOT TESTED` (lainnya) | **Tetap sama** *(proyek Godot & siklus animasi belum disentuh)* | Tidak ada aset baru atau eksekusi Godot pada sesi ini. | Diuji pada tahap ruang uji kamera 35/45/55° dan uji produksi 8 arah setelah izin. |

---

## 6. Saran Model & Langkah Berikutnya `[USULAN]`

- **Saran model untuk langkah berikut:** Gunakan **Gemini 4 Neon (Extra High)** untuk menilai perbandingan sudut kamera (**35° / 45° / 55°**), pemisahan bahu–kepala–lantai–atap, dan perbandingan ukuran layar (**10% / 12% / 14%**); gunakan tingkat **High/Medium** untuk skrip pengujian kamera/render berulang.
- **Rencana langkah berikutnya (menunggu keputusan pemilik):**
  Sesuai urutan kerja `docs/09`, `docs/11`, dan `docs/13`, sekarang kita siap masuk ke **Uji Kamera Terkontrol (dipisahkan satu variabel per uji)** sebelum membuat animasi 8 arah atau menyelaraskan Bahula/warga:
  1. **Uji Elevasi 35° / 45° / 55°** (tinggi tokoh diam dikunci tetap **12% layar** = `86 px` di 720p, diverifikasi lewat rasio lingkaran lantai `0,57 / 0,71 / 0,82`) menggunakan ruang uji sederhana (blok Wira Proporsi A + sumur + pintu rumah + lantai + garis luar 1,5–2 px) agar kita benar-benar melihat apakah bahu, wajah, selempang, dan atap rumah paling enak di 35°, 45°, atau 55°.
  2. **Setelah elevasi dipilih, baru Uji Ukuran 10% / 12% / 14% layar** (`72 / 86 / 101 px` di 720p; `54 / 65 / 76 px` di 540p) — sekaligus memutuskan apakah jalur uji ruang kamera tersebut dibuat lewat **Blender lokal (ruang uji sederhana + EEVEE)** atau tetap lewat **uji 2D dulu**.
