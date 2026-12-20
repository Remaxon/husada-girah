# 17 · Turnaround Wira Jalur 1 dan Uji Gaya Bersama Trio Stage 1 (Bahula · Wira · Mbok Sari)

**Tanggal:** 13 Desember 2026  
**Proyek:** Husada Girah (Calon Arang) — Proyek Godot di `C:\Calon Arang`  
**Tahap Aktif:** Penyelarasan gaya bersama **Jalur 1** (keputusan pemilik: mempertahankan peta Dukuh Wates saat ini dan menggunakan gaya tokoh distilisasi ~5 kepala bergaris tegas `#231815`). **Proyek Godot belum diubah dan belum ada produksi animasi 8 arah.**  
**Dokumen Acuan:** [08_SETUP_SKILL_SENI.md](08_SETUP_SKILL_SENI.md), [10_PRODUKSI_KARAKTER_BLENDER_AI.md](10_PRODUKSI_KARAKTER_BLENDER_AI.md), [13_RISET_BUSANA_SILUET_WIRA.md](13_RISET_BUSANA_SILUET_WIRA.md), [16_PERBANDINGAN_JALUR_GAYA_STAGE1.md](16_PERBANDINGAN_JALUR_GAYA_STAGE1.md).

---

## 1. Keputusan Pemilik yang Berlaku `[KEPUTUSAN PEMILIK]`

1. **Jalur gaya resmi terpilih:** **Jalur 1** — mempertahankan peta Stage 1 Dukuh Wates saat ini (rumah, jalan, jembatan, hutan, herbal, tumbukan) dan menyelaraskan seluruh tokoh ke gaya 2D *stylized* ~5 kepala bergaris luar tegas `#231815` + bayangan datar 2 tingkat hangat.
2. **Desain Wira terpilih:** **Alternatif 1** (selempang kain tenun polos bahu kanan → satu wadah bambu kompak bertutup di pinggul-belakang kiri, *wdihan* gelap selutut, gelung rendah, bertelanjang kaki; bebas *blangkon*, *tekes* Majapahit, sepatu bot, atau ornamen fantasi).
3. **Aturan akhir setiap sesi:** Selalu jelaskan rencana langkah selanjutnya dan tanyakan keputusan pemilik.

---

## 2. Daftar Sumber yang Dapat Diedit & Berkas Hasil Uji `[FAKTA]`

Seluruh berkas disimpan di `docs/studi_jalur1/` dengan [studi_jalur1/.gdignore](studi_jalur1/.gdignore) agar tidak memicu *auto-import* Godot.

| Berkas | Peran & Parameter Utama |
|---|---|
| [studi_jalur1/01_turnaround_wira_jalur1.jpg](studi_jalur1/01_turnaround_wira_jalur1.jpg) | **Turnaround 4 tampak Wira Jalur 1** (Depan, Samping Kiri, Samping Kanan, Belakang), `1344×756`, sejajar tinggi dalam selisih 1–4 px (`630 / 631 / 630 / 627 px`), garis luar `#231815`, sisi wadah 100% konsisten di 4 arah. |
| [studi_jalur1/02_gaya_bersama_trio_jalur1.jpg](studi_jalur1/02_gaya_bersama_trio_jalur1.jpg) | **Lembar Gaya Bersama Trio Stage 1:** Mpu Bahula (`251×651 px`), Tabib Wira (`361×598 px`), dan Mbok Sari (`210×606 px`) dalam gaya ~5 kepala garis tegas yang seragam, sudut ~35–40° dari atas. |
| [studi_jalur1/03_audit_turnaround_wira_jalur1_86_65_56px.png](studi_jalur1/03_audit_turnaround_wira_jalur1_86_65_56px.png) | Audit 4 tampak turnaround Wira Jalur 1 pada `86`, `75`, `65`, dan `56` px dalam 3 mode (Warna Datar, Abu-abu $Y'$, Siluet Hitam Polos). |
| [studi_jalur1/04a_layar_utuh_trio_jalur1_mboksari_720p.png](studi_jalur1/04a_layar_utuh_trio_jalur1_mboksari_720p.png) | **Layar utuh `1280×720` + HUD:** Rumah Mbok Sari dengan **ketiga tokoh lama** diganti serentak oleh **Trio Jalur 1 serasi** (`Bahula 90 px`, `Wira 86 px`, `Mbok Sari 82 px`) + bias cahaya sore 14% & bayangan kontak terpisah. |
| [studi_jalur1/04b_layar_utuh_trio_jalur1_mboksari_540p.png](studi_jalur1/04b_layar_utuh_trio_jalur1_mboksari_540p.png) | **Layar utuh `960×540` + HUD:** adegan yang sama pada skala 12% 540p (`Bahula 68 px`, `Wira 65 px`, `Mbok Sari 62 px`). |
| [studi_jalur1/05_uji_pemisahan_trio_stage1_720p_540p.png](studi_jalur1/05_uji_pemisahan_trio_stage1_720p_540p.png) | Perbandingan **Sebelum (trio chibi lama)** vs **Sesudah (trio Jalur 1 di Desa & Hutan)** + lineup pemisahan peran **Warna / Abu-abu / Siluet Polos** pada `86`, `65`, dan `56` px. |
| [studi_jalur1/buat_uji_gaya_bersama.py](studi_jalur1/buat_uji_gaya_bersama.py) | Skrip Python dapat diedit untuk mereproduksi seluruh papan uji dan layar utuh. *(Catatan jujur: pada mockup interaksi `04a`/`04b`, Mbok Sari dicerminkan agar menghadap kanan ke Wira; Wira & Bahula tidak pernah dicerminkan.)* |

---

## 3. Audit Visual & Penilaian Independen `[PENILAIAN]`

1. **Keseragaman satu layar Stage 1 kini menyatu kuat (`04a`, `04b`, `05`):**
   - Ketika **Bahula, Wira, dan Mbok Sari** sama-sama memakai gaya Jalur 1 (~5 kepala, garis luar `#231815`, bias cahaya hangat di desa & sejuk di hutan), kesan "tempelan" hilang total. Seluruh rumah, obor, tanah, jembatan, dan hutan Dukuh Wates lama langsung terasa serasi tanpa perlu merombak peta.
   - Satu-satunya bagian lama yang masih tersisa di layar `04a` adalah **potret kecil Wira di pojok kiri-atas HUD** (dan nanti 3 warga sakit lain: Pak Kartono, Nyi Warni, Kang Jaka) yang mudah diselaraskan ke gaya yang sama.
2. **Pemisahan peran & siluet trio terbaca hingga `56 px` (`05` baris bawah):**
   - **Mpu Bahula:** tegak lebih lebar, kuncir tinggi berikat pita, sabuk dada silang gelap & hulu bilah pendek di pinggang, kepalan siaga.
   - **Tabib Wira:** condong tenang ke depan, selempang kain pucat tunggal (sangat kontras terhadap dada gelap Bahula), lengan kanan terbuka keluar kontur, dan tonjolan wadah bambu di pinggul-belakang kiri.
   - **Mbok Sari:** siluet vertikal lebih sempit, kain *kemben* & *kain* panjang sebetis menutup lutut, gestur lemah memegang dada.
   - Ketiganya langsung dapat dibedakan bahkan pada **siluet hitam polos `56 px`**.
3. **Turnaround Wira Jalur 1 lolos audit 4 arah (`03`):**
   - Pada tampak **Samping Kiri (sisi wadah)** maupun **Samping Kanan (sisi lawan)**, wadah bambu tetap terbaca sebagai tonjolan siluet tersendiri hingga `56 px`.
   - Celah antarkaki dan ruang lengan pada tampak Depan & Belakang tetap terbaca di `86` dan `65 px`.
   - *Catatan minor untuk tahap pembuatan aset nanti:* pada `01_turnaround_wira_jalur1.jpg` tampak depan ada sedikit ujung gelung rambut mengintip di satu sisi leher (mudah dibersihkan pada aset produksi), dan raut wajah masih cenderung muda/ramah awal 20-an.
4. **Catatan teknis kapasitas generator gambar:** Percobaan revisi tambahan untuk turnaround sempat menemui batas kuota generator gambar (`HTTP 429 RESOURCE_EXHAUSTED`, reset sekitar ±2 jam); namun kedua lembar utama (`01` dan `02`) sudah berhasil selesai dengan mutu bersih sebelum batas tersebut.

---

## 4. Pembaruan Quality Gate Berbasis Bukti `[FAKTA]` `[USULAN]`

| Aspek / Gerbang | Status Sebelum (`docs/16`) | Status Kini (`docs/17`) | Bukti Terukur | Rencana Revisi / Langkah Lanjut |
|---|---|---|---|---|
| **Atribusi & sumber dapat diedit** | `PASS` | **PASS** | `01`–`05` + `buat_uji_gaya_bersama.py` terdokumentasi di `docs/studi_jalur1/` dengan `.gdignore`. | Pertahankan di tahap uji jalur produksi. |
| **Budaya (Kahuripan abad XI)** | `PASS` *(sampel diam)* | **PASS** *(lembar diam trio Jalur 1; menunggu konfirmasi pemilik atas Bahula & Mbok Sari)* | Seluruh 3 tokoh bebas *blangkon*, *tekes* Majapahit, baju modern, sepatu bot, dan zirah fantasi. | Sesuaikan detail Bahula/Mbok Sari bila pemilik punya koreksi khusus. |
| **Ciri generatif** | `PASS` *(lembar diam)* | **PASS** *(lembar diam)* / **NOT TESTED** *(siklus animasi)* | 4 tampak turnaround + 3 tokoh gaya bersama memiliki 5 jari tangan & 5 jari kaki utuh, sisi selempang/wadah konsisten. | Audit ulang setiap frame gerak saat masuk uji animasi. |
| **Siluet & Keterbacaan Trio** | `NOT TESTED` | **PASS** *(konsep diam 86/65/56 px)* / **NOT TESTED** *(uji acak 8 arah & latar bergerak)* | Pada `03` dan `05`, wadah bambu terbaca di kedua tampak samping hingga 56 px, dan Bahula–Wira–Mbok Sari terpisah tegas di siluet hitam polos 86/65/56 px. | Lengkapi uji 8 arah penuh (termasuk diagonal belakang) dan uji pada latar bergerak di Godot. |
| **Keseragaman satu layar (Jalur 1)** | `NOT TESTED` | **NOT TESTED** *(bukti siap di `04a`, `04b`, `05` — menunggu penerimaan resmi pemilik)* | Trio Jalur 1 menyatu kuat dengan rumah, obor, jalan, dan hutan Dukuh Wates pada `1280×720` & `960×540`. | Setelah pemilik menyatakan setuju pada tampilan `04a`/`05`, baru lanjut ke uji metode produksi 8 arah. |
| **Kamera 35/45/55°, Animasi 8 arah, Performa, Kompatibilitas, Waktu (≤1,5×)** | `NOT TESTED` | **NOT TESTED** | Proyek Godot dan Blender belum dijalankan pada tahap ini. | Diuji pada langkah berikutnya setelah pemilik memilih metode uji produksi pertama (2D vs prarender Blender). |

---

## 5. Saran Model & Langkah Berikutnya `[USULAN]`

- **Saran model untuk langkah berikut:**
  - Gunakan **Gemini 4 Neon (Extra High)** untuk mengawal uji produksi pertama (memeriksa konsistensi 8 arah, pergeseran telapak ≤2 px di lantai, dan perbandingan mutu 2D vs Blender).
  - Gunakan tingkat **High/Medium** untuk skrip Python/Blender (audit atlas, pivot tanah, kamera, dan pencatatan waktu/performa Godot).
- **Langkah selanjutnya setelah Anda menyetujui tampilan Trio Jalur 1 di `04a` dan `05`:**
  Karena gaya, proporsi (~5 kepala), siluet Alternatif 1, dan keseragaman satu layar dengan peta Dukuh Wates sudah teruji secara visual, kita siap masuk ke **Uji Metode Produksi & Animasi 8 Arah Pertama (sesuai `docs/09` & `docs/10`)** dengan **dua pilihan jalur teknis**:
  1. **Pilihan Teknis 1 — Jalur Sprite 2D Murni (Kontrol 2D):** Memproduksi paket uji Wira Jalur 1 (3 pose + 1 siklus jalan 8 arah + potret HUD baru) dalam 2D langsung ke Godot 2D pada ukuran bermain `86 px` (zoom ~`1,35`, atau uji `10/12/14%`), lalu mengukur waktu kalender nyatanya sebagai patokan 1,0×.
  2. **Pilihan Teknis 2 — Jalur Model Dasar Blender → Prarender Sprite 2D (EEVEE *Toon* + Garis Tinta `#231815`):** Membangun 1 model Wira Jalur 1 (~5 kepala) dari *Human Base Meshes* (CC0) di Blender lokal + Rigify, merender uji sudut **35° / 45° / 55°** dan **8 arah otomatis** (diam, jalan, periksa pasien) menjadi *spritesheet* PNG transparan untuk Godot 2D — lalu membandingkan mutunya dan memastikan waktunya **≤1,5× jalur 2D** serta tidak merusak peta Stage 1 yang ada. *(Keunggulan utama untuk game 8 arah + banyak warga: sekali model & shader tinta `#231815` jadi, 8 arah dan 4 warga lain jauh lebih konsisten tanpa takut sisi wadah tertukar.)*
