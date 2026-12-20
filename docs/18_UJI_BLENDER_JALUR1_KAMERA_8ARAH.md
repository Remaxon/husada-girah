# 18 · Uji Awal Jalur Blender 5.3 (EEVEE) Wira Jalur 1: Kamera 35°/45°/55°, Ukuran 10/12/14%, 8 Arah & Stage 1

**Tanggal:** 13 Desember 2026  
**Proyek:** Husada Girah (Calon Arang) — Proyek Godot di `C:\Calon Arang`  
**Tahap Aktif:** Uji praproduksi **Pilihan Teknis 2** (Model Dasar Blender CC0 → Prarender Sprite 2D bergaya **Jalur 1**). **Berkas produksi Godot (`project.godot`, `scenes/`, `scripts/`, `assets/`) tetap 100% utuh dan belum diubah.**  
**Dokumen Acuan:** [08_SETUP_SKILL_SENI.md](08_SETUP_SKILL_SENI.md), [09_RISET_RAVENSWATCH_GODOT.md](09_RISET_RAVENSWATCH_GODOT.md), [10_PRODUKSI_KARAKTER_BLENDER_AI.md](10_PRODUKSI_KARAKTER_BLENDER_AI.md), [11_ANATOMI_SILUET_WIRA.md](11_ANATOMI_SILUET_WIRA.md), [13_RISET_BUSANA_SILUET_WIRA.md](13_RISET_BUSANA_SILUET_WIRA.md), [17_GAYA_BERSAMA_JALUR1_STAGE1.md](17_GAYA_BERSAMA_JALUR1_STAGE1.md).

---

## 1. Keputusan Pemilik yang Dipertahankan `[KEPUTUSAN PEMILIK]`

1. **Jalur gaya resmi:** **Jalur 1** — mempertahankan peta Stage 1 Dukuh Wates yang ada dan menyelaraskan tokoh ke gaya ~5 kepala bergaris luar tegas `#231815` + bidang bayang datar 2 tingkat hangat.
2. **Desain & siluet Wira:** **Alternatif 1** — selempang kain tenun mentah polos (bahu kanan → pinggul-belakang kiri), satu wadah silinder anyaman bambu kompak bertutup di pinggul-belakang kiri, *wdihan* selutut gelap, rambut gelung rendah di tengkuk, bertelanjang kaki; tanpa *blangkon*, *tekes* Majapahit, sepatu bot, atau ornamen fantasi.
3. **Metode produksi yang diuji sesi ini:** **Pilihan Teknis 2** — uji jalur lokal **Blender 5.3 (`BLENDER_EEVEE`) → prarender sprite 2D** menggunakan *Human Base Meshes* (CC0) resmi Blender Studio.
4. **Aturan akhir sesi:** Selalu jelaskan rencana langkah selanjutnya, beri **rekomendasi pilihan utama** secara tegas, dan tanyakan persetujuan pemilik sebelum eksekusi.

---

## 2. Daftar Sumber Dapat Diedit, Atribusi & Berkas Hasil Uji `[FAKTA]`

Seluruh berkas uji diisolasi menggunakan `.gdignore` di `tools/wira_blender_uji/.gdignore` dan `docs/studi_blender_jalur1/.gdignore` agar tidak memicu *auto-import* Godot.

### A. Sumber 3D, Lisensi & Skrip (`tools/wira_blender_uji/`)
| Berkas | Peran, Lisensi & Parameter Teknis |
|---|---|
| `tools/wira_blender_uji/base_meshes/human_base_meshes_bundle.blend` | **Base mesh resmi Blender Studio** (`CC0 / Public Domain`, `47,1 MB`), diunduh manual oleh pemilik setelah `blender.org/download/demo-files/` menampilkan gerbang verifikasi Cloudflare. Objek yang dipakai: `GEO-body_male_stylized` (`12.502` titik) + `.eye.L`/`.eye.R`. |
| `tools/wira_blender_uji/01_bangun_wira_jalur1.py` | Skrip Blender 5.3 untuk membangun & menyimpan `wira_jalur1.blend`: penyesuaian proporsi halus (+6% kepala → ~5,2 kepala), rambut kubah tertutup + gelung rendah + ikat kain, alis & shader mata *toon*, *wdihan* selutut + *sabuk* + lipatan depan, selempang kain mengikuti kontur bahu kanan → pinggul-belakang kiri, wadah bambu kompak bertutup + 2 tali ikat + tabung sumbat kecil di pinggul-belakang kiri, material `Diffuse BSDF → Shader to RGB → Color Ramp (CONSTANT)` 2 tingkat, garis luar `#231815` *Solidify inverted-hull* dengan `Outline_Mask` wajah/jari, serta `Wira_Rig` (*automatic weights* + `DATA_TRANSFER` kain + ikat kaku kepala/wadah) pada 4 *keyframe* (`0=Rest`, `1=Diam`, `2=Melangkah`, `3=Periksa`). |
| `tools/wira_blender_uji/wira_jalur1.blend` | **Berkas master 3D dapat diedit** (`973 KB`, Blender `5.3.0`). |
| `tools/wira_blender_uji/02_render_uji_kamera_dan_8arah.py` | Skrip render otomatis `BLENDER_EEVEE` (`36` gambar total, selesai dalam `30 detik`): kalibrasi skala ortografis tepat 12% pada 35°/45°/55°, uji ukuran 10%/12%/14% (720p & 540p pada 45°), dan 27 *sprite* RGBA transparan (8 arah × 3 pose pada 45° + 3 pose pada 35° untuk pembanding Stage 1). |
| `tools/wira_blender_uji/uji_kamera_meta.json` | Metadata numerik hasil kalibrasi kamera otomatis (`ortho_y` dan tinggi karakter hasil ukur piksel aktual). |
| `tools/wira_blender_uji/03_audit_blender_jalur1.py` | Skrip Python (Pillow + NumPy) untuk mengukur rasio elips kalibrasi lantai secara matematis dan menyusun seluruh 5 papan audit di `docs/studi_blender_jalur1/`. |

### B. Lima Papan Bukti Visual (`docs/studi_blender_jalur1/`)
| Berkas | Isi Bukti Visual |
|---|---|
| [studi_blender_jalur1/01_uji_elevasi_35_45_55.png](studi_blender_jalur1/01_uji_elevasi_35_45_55.png) | **Uji Elevasi Terpisah `35°` vs `45°` vs `55°`** pada tinggi Wira tetap 12% (`86 / 85 / 87 px` di 720p) beserta pintu rumah, sumur bundar, piringan kalibrasi merah di lantai, zoom 2×, dan abu-abu 1:1. |
| [studi_blender_jalur1/02_uji_ukuran_10_12_14_persen.png](studi_blender_jalur1/02_uji_ukuran_10_12_14_persen.png) | **Uji Ukuran Layar Terpisah `10%` vs `12%` vs `14%`** pada elevasi terkunci `45°`, menampilkan tampilan 720p (`72 / 86 / 101 px`) dan 540p (`54 / 65 / 76 px`) + zoom 2×. |
| [studi_blender_jalur1/03_grid_8arah_3pose_45deg.png](studi_blender_jalur1/03_grid_8arah_3pose_45deg.png) | **Grid 8 Arah Penuh Tanpa Flip** (`S, SE, E, NE, N, NW, W, SW`) × 3 pose (`Diam`, `Melangkah`, `Periksa`) pada `86 px` (Warna & Abu-abu) dan `65 px` (Siluet Hitam Polos). |
| [studi_blender_jalur1/04_banding_blender_vs_2d_stage1.png](studi_blender_jalur1/04_banding_blender_vs_2d_stage1.png) | **Pembanding Langsung Prarender Blender vs 2D Jalur 1** (`86 px`) pada 3 latar nyata Stage 1: Rumah Mbok Sari (`10-rumah-2`), Jembatan Utara (`13-jembatan-utara`), dan Hutan Bambu (`15-hutan`), lengkap dengan perbandingan siluet & Wira 07 yang ditolak. |
| [studi_blender_jalur1/05_layar_utuh_blender_mboksari_720p_86px.png](studi_blender_jalur1/05_layar_utuh_blender_mboksari_720p_86px.png) | **Layar Utuh `1280×720` + HUD:** Adegan Rumah Mbok Sari menggunakan **sprite Wira prarender Blender EEVEE (`86 px`)** berdampingan langsung dengan **Mpu Bahula** & **Mbok Sari** versi 2D Jalur 1. |

---

## 3. Verifikasi Numerik Kamera & Catatan Waktu Nyata `[FAKTA]`

### A. Kalibrasi Geometri Elevasi (Tinggi Wira Dikunci 12% Layar 720p)
Kamera ortografis dikalibrasi otomatis untuk setiap elevasi agar uji sudut benar-benar terpisah dari uji ukuran, lalu diverifikasi memakai rasio tinggi/lebar piringan merah datar di tanah ($\text{rasio teori} = \sin \theta$).

| Elevasi Kamera | `ortho_y` Terkalibrasi (12%) | Tinggi Wira (720p) | Piringan Merah (px) | Rasio Elips Terukur | Teori $\sin \theta$ | Selisih | Status Geometri |
|---|---:|---:|---:|---:|---:|---:|---|
| **`35°`** | `13,7075` | `86 px` | `94 × 54` | **`0,574`** | `0,574` | `0,000` | **PASS** |
| **`45°`** | `12,3990` | `85 px` | `104 × 73` | **`0,702`** | `0,707` | `0,005` | **PASS** |
| **`55°`** | `10,5545` | `87 px` | `122 × 100` | **`0,820`** | `0,819` | `0,001` | **PASS** |

### B. Pemisahan Uji Ukuran Layar (Elevasi Dikunci `45°`)
| Proporsi Layar | Tinggi di `1280×720` | Tinggi di `960×540` | Catatan Keterbacaan |
|---|---:|---:|---|
| **`10%`** | `72 px` | `54 px` | Ruang lingkungan paling luas, tetapi wajah & garis selempang mulai terlalu mungil di 540p (`54 px`). |
| **`12%`** | `86 px` | `65 px` | **Titik seimbang terbaik:** cocok dengan zoom Dukuh Wates `1,35`; wajah, selempang, wadah bambu, dan jalan/rumah terbaca seimbang di 720p maupun 540p. |
| **`14%`** | `101 px` | `76 px` | Detail wajah & lipatan kain paling tajam, namun bidang pandang lingkungan menyempit. |

### C. Catatan Waktu Kalender Nyata (Tahap Uji Awal)
- **Unduh & ekstrak *base mesh* CC0 oleh pemilik:** ±1–2 menit (manual karena gerbang Cloudflare di situs Blender).
- **Pembuatan model + *shader toon* + *rig* + 3 revisi perbaikan (`01_bangun_wira_jalur1.py`):** ~13 menit (`17:39–17:52 WIB`).
- **Render otomatis 36 gambar EEVEE (`02_render_uji_kamera_dan_8arah.py`):** **`30 detik`** (`17:53–17:54 WIB`).
- **Pembuatan 5 papan audit & inspeksi visual (`03_audit_blender_jalur1.py`):** ~2 menit (`17:54–17:55 WIB`).
- **Total waktu kalender uji awal ini:** **~17 menit kerja aktif** (di luar unduh 1–2 menit).
- **Keterbatasan jujur:** Angka ini **belum** mencakup pembuatan siklus jalan penuh 8 arah (`8 frame × 8 arah = 64 frame`), audit geser telapak (`≤2 px`), ekspor *spritesheet* ke Godot 4.7, pengukuran kinerja RTX 3050, maupun pembanding waktu kontrol 2D murni (`≤1,5×`).

---

## 4. Audit Visual & Penilaian Independen `[PENILAIAN]`

1. **Uji Elevasi `35°` vs `45°` vs `55°` (`01_uji_elevasi_35_45_55.png`):**
   - **`35°` (Rekomendasi Utama):** Paling serasi dengan perspektif rumah, pintu, dan sumur 2D Dukuh Wates saat ini. Wajah, bahu, selempang kain, dan tinggi badan Wira terhadap ambang pintu terbaca paling wajar dan jelas di `86 px`.
   - **`45°` (Alternatif Kedua yang Layak):** Tetap solid bila ingin nuansa *top-down* sedikit lebih menukik; wajah dan dada mulai memendek sedang, namun selempang dan wadah bambu tetap jelas.
   - **`55°` (Ditolak):** Terlalu menukik untuk gaya karakter 2D Dukuh Wates — kepala terasa menutupi bagian atas dada dan keterbacaan raut wajah turun cukup terasa di `86 px`.
2. **Konsistensi 8 Arah Penuh Tanpa Flip (`03_grid_8arah_3pose_45deg.png`):**
   - **Lolos kuat untuk 3 pose statis:** Tidak ada satu pun pembalikan sisi (*mirroring*). Wadah bambu tetap terkunci secara anatomis di pinggul-belakang kiri pada seluruh 8 arah (`S, SE, E, NE, N, NW, W, SW`), dan menonjol jelas di siluet hitam polos `65 px` pada **6–7 dari 8 arah**.
   - Arah cahaya utama (kiri-atas layar) konsisten di seluruh 8 putaran sehingga tidak ada bayangan terbalik saat berbalik arah.
   - `Pose_Melangkah` memisahkan kaki dengan bersih di semua 8 arah; `Pose_Periksa` terbaca sangat tegas pada arah `S, SE, N, NW` (wajar memendek searah sumbu pandang pada arah samping murni `E/W`).
3. **Keseragaman Blender EEVEE vs Acuan 2D Jalur 1 di Latar Nyata Stage 1 (`04` & `05`):**
   - **Temuan positif utama:** Pada skala bermain `86 px` di `10-rumah-2`, `13-jembatan-utara`, dan `15-hutan` (`04` & `05`), *sprite* prarender Blender EEVEE dengan garis luar `#231815` dan bayangan datar 2 tingkat **menyatu sangat meyakinkan** dengan peta Dukuh Wates serta tokoh 2D **Bahula** & **Mbok Sari** — jauh lebih hidup, luwes, dan beridentitas Jawa dibanding Wira 07 yang dulu ditolak.
4. **Dua Kelemahan Visual Nyata yang Perlu Dipoles 1 Putaran Singkat Sebelum Siklus Jalan:**
   - **Polesan 1 — Bentuk rambut (`Wira_Rambut`):** Dari sudut atas `35°–45°`, kubah rambut masih tampak agak bulat seperti helm/mangkuk tipis dibanding konsep 2D Jalur 1 yang lebih rata memeluk tengkorak dengan belahan & poni tipis.
   - **Polesan 2 — `Pose_Periksa` (`04` baris 1 & `05`):** Kepala Wira sedikit terlalu menunduk sehingga sorot mata kurang terlihat dibanding acuan 2D Jalur 1, dan telapak tangan kanan yang terulur masih menghadap ke bawah alih-alih terbuka/menengadah lembut saat memeriksa pasien.

---

## 5. Pembaruan Quality Gate Berbasis Bukti `[FAKTA]` `[USULAN]`

*Sesuai prinsip gerbang berbasis bukti, setiap gerbang yang belum dijalankan secara nyata tetap berstatus `NOT TESTED`.*

| Aspek / Gerbang | Status Sebelum (`docs/17`) | Status Kini (`docs/18`) | Bukti Terukur | Revisi / Langkah Lanjut |
|---|---|---|---|---|
| **Atribusi & sumber dapat diedit** | `PASS` | **PASS** | `human_base_meshes_bundle.blend` (CC0) + `wira_jalur1.blend` + skrip `01`–`03` + `.gdignore` lengkap. | Pertahankan pencatatan versi skrip saat masuk tahap animasi. |
| **Budaya (Kahuripan abad XI)** | `PASS` *(2D diam)* | **PASS** *(model 3D diam)* | *Wdihan* selutut, selempang kain polos, wadah bambu kompak bertutup, gelung rendah, kaki telanjang; bebas *blangkon*, *tekes*, sepatu bot, atau zirah fantasi. | Pertahankan; haluskan bentuk rambut agar tidak terkesan bulat seperti helm. |
| **Anatomi & Siluet Alternatif 1** | `PASS` *(2D 4 arah)* | **PASS dengan 2 catatan polesan minor** *(3 pose statis 8 arah)* | Pada `03`, 5 jari tangan/kaki bersih, pemisahan tungkai jelas, wadah bambu terbaca di `6–7/8` arah pada siluet polos `65 px`. | 1 putaran polesan cepat pada `Wira_Rambut` + sudut kepala & telapak `Pose_Periksa`. |
| **Konsistensi 8 Arah & Cahaya** | `NOT TESTED` | **PASS** *(3 pose statis)* / **NOT TESTED** *(siklus jalan)* | `03_grid_8arah_3pose_45deg.png`: 0 pembalikan sisi, wadah selalu di kiri-belakang, arah bayangan konsisten di seluruh 8 arah. | Lanjutkan uji konsistensi pada 8 frame siklus jalan × 8 arah. |
| **Ciri generatif / artefak *mesh*** | `PASS` *(2D diam)* | **PASS** *(render statis Rev 3)* | Artefak paku garis luar (*Solidify spike*) dan posisi bola mata telah diperbaiki tuntas sebelum render `01`–`05`. | Cek ulang bila ada deformasi bahu/pinggul ekstrem saat siklus jalan. |
| **Elevasi Kamera (`35°/45°/55°`) & Ukuran (`10/12/14%`)** | `NOT TESTED` | **PASS (terukur, menunggu keputusan kunci pemilik)** | `01` & `02`: rasio elips tepat (`0,574 / 0,702 / 0,820` vs `sin θ`), `35°` paling cocok dengan Stage 1, `12%` (`86/65 px`) paling seimbang. | Kunci 1 elevasi (`35°` direkomendasikan) & 1 ukuran (`12%` direkomendasikan) setelah persetujuan pemilik. |
| **Keseragaman satu layar Stage 1 (Blender vs 2D)** | `NOT TESTED` | **NOT TESTED** *(bukti siap di `04` & `05`, menunggu konfirmasi pemilik)* | Sprite Blender EEVEE `86 px` menyatu sangat baik dengan peta Dukuh Wates & 2D Bahula/Mbok Sari pada `04` dan `05`. | Konfirmasi kepuasan visual pemilik atas `04` & `05` sebelum produksi siklus jalan. |
| **Animasi siklus jalan 8 arah & geser telapak (`≤2 px`)** | `NOT TESTED` | **NOT TESTED** | Belum dibuat siklus jalan 8 arah. | Target utama sesi berikutnya setelah elevasi & ukuran dikunci. |
| **Kompatibilitas Godot 4.7 (`GL Compatibility`) & Performa RTX 3050** | `NOT TESTED` | **NOT TESTED** | Belum ada ekspor *spritesheet* atau uji di Godot 4.7 (proyek game belum disentuh). | Uji pada *scene* uji terpisah Godot 4.7 (tanpa menimpa aset produksi). |
| **Batas Waktu (`≤1,5×` perombakan 2D setara)** | `NOT TESTED` | **NOT TESTED** *(log awal: ~17 mnt model + 36 render uji)* | Waktu tahap awal cepat (~17 menit), namun belum mencakup siklus jalan penuh & pembanding kontrol 2D. | Lanjutkan pencatatan waktu kalender hingga paket uji 8 arah selesai di Godot. |

---

## 6. Saran Model & Keputusan Desain Paling Berpengaruh `[USULAN]`

- **Saran model untuk langkah berikutnya:**
  - **Gemini 4 Neon (Extra High):** Direkomendasikan untuk tahap polesan visual rambut/`Pose_Periksa`, evaluasi siluet siklus jalan 8 arah, dan pemeriksaan keseragaman akhir.
  - **High / Medium:** Cukup untuk skrip otomatis *batch render* 64 frame, penyusunan *spritesheet* PNG, dan pengukuran *foot-slide* / *FPS* di scene uji Godot.
- **Keputusan pemilik yang paling berpengaruh saat ini (untuk dikunci sebelum animasi jalan 8 arah):**
  1. **Elevasi kamera:** **`35°`** *(rekomendasi utama — paling serasi dengan rumah/sumur Stage 1 dan paling jelas menampilkan wajah)* vs `45°` *(alternatif lebih top-down)*.
  2. **Ukuran layar Wira:** **`12%` (`86 px` di 720p / `65 px` di 540p)** *(rekomendasi utama — pas dengan zoom Dukuh Wates `1,35`)* vs `14%` (`101/76 px`).
  3. **Kelanjutan metode:** **Pilihan A (Rekomendasi Utama)** — poles cepat rambut & `Pose_Periksa` pada `wira_jalur1.blend`, lalu buat **siklus jalan 8 arah (`8 frame × 8 arah`)** dan uji di *scene* terpisah Godot 4.7 (tanpa mengubah *scene*/aset produksi), vs **Pilihan B** — bila tampilan Blender di `04`/`05` masih dirasa kurang ekspresif dibanding 2D, beralih ke uji kontrol 2D murni.
