# 16 · Perbandingan Jalur Gaya Satu Layar — Jalur 1 vs Jalur 2 (Stage 1 Dukuh Wates)

**Tanggal:** 13 Desember 2026  
**Proyek:** Husada Girah (Calon Arang) — Proyek Godot di `C:\Calon Arang`  
**Tahap Aktif:** Evaluasi arah gaya bersama (*single-screen art cohesion*) setelah uji tempel `docs/15` mendapat penilaian **`FAIL`** dari pemilik karena Wira Opsi A (6,5 kepala bergaris tipis) tidak menyatu dengan lingkungan Dukuh Wates saat ini. **Proyek Godot belum diubah dan belum ada produksi animasi.**  
**Dokumen Acuan:** [08_SETUP_SKILL_SENI.md](08_SETUP_SKILL_SENI.md), [13_RISET_BUSANA_SILUET_WIRA.md](13_RISET_BUSANA_SILUET_WIRA.md), [14_UJI_PROPORSI_SILUET_OPSI_A.md](14_UJI_PROPORSI_SILUET_OPSI_A.md), [15_UJI_TEMPEL_LATAR_STAGE1.md](15_UJI_TEMPEL_LATAR_STAGE1.md).

---

## 1. Catatan Evaluasi Pemilik Sebelum Sesi Ini `[KEPUTUSAN PEMILIK]`

- **Status uji tempel Opsi A (`docs/15`):** **Ditolak (`FAIL` keseragaman satu layar)** — karakter Wira 6,5 kepala bergaris halus tidak menyatu dengan lingkungan Dukuh Wates yang ada sekarang.
- **Minat pemilik:** Cenderung memilih **Jalur 1** (mempertahankan peta sekarang dan menyesuaikan gaya Wira), namun meminta **Jalur 3** (membuat perbandingan visual berdampingan antara Jalur 1 dan Jalur 2 pada adegan yang sama) sebelum mengunci keputusan.

---

## 2. Daftar Berkas Pembanding & Parameter `[FAKTA]`

Seluruh berkas disimpan di `docs/studi_gaya_jalur/` dengan [studi_gaya_jalur/.gdignore](studi_gaya_jalur/.gdignore) agar Godot tidak mengimpor gambar studi.

| Berkas | Isi & Metode |
|---|---|
| [studi_gaya_jalur/01a_sumber_wira_jalur1.jpg](studi_gaya_jalur/01a_sumber_wira_jalur1.jpg) | Lembar 3 pose Wira **Jalur 1** (Diam, Melangkah, Memeriksa Pasien), proporsi **~5 kepala**, garis luar tegas `#231815`, bayangan datar 2 tingkat hangat, tetap memakai kostum Kahuripan abad XI **Alternatif 1** (selempang bahu kanan → wadah bambu kompak pinggul-belakang kiri, *wdihan* selutut, gelung rendah, bertelanjang kaki). |
| [studi_gaya_jalur/01_jalur1_pada_stage1_720p_86px.png](studi_gaya_jalur/01_jalur1_pada_stage1_720p_86px.png) | Pembanding langsung **Opsi A (tidak menyatu)** vs **Jalur 1 (86 px · Warna & Abu-abu $Y'$)** di 3 lokasi nyata Dukuh Wates (`Rumah Mbok Sari`, `Jembatan Utara`, `Hutan Bambu`) dengan bias cahaya lingkungan ringan (10–16%). |
| [studi_gaya_jalur/01b_jalur1_layar_utuh_mboksari_720p_86px.png](studi_gaya_jalur/01b_jalur1_layar_utuh_mboksari_720p_86px.png) | Layar utuh `1280×720` + HUD asli Stage 1 dengan Wira **Jalur 1 (`86 px`)** di depan Rumah Mbok Sari. |
| [studi_gaya_jalur/02a_sumber_styleframe_jalur2.jpg](studi_gaya_jalur/02a_sumber_styleframe_jalur2.jpg) & [02b_jalur2_styleframe_1280x720_bersih.png](studi_gaya_jalur/02b_jalur2_styleframe_1280x720_bersih.png) | *Style frame* **Jalur 2** (tanpa HUD) yang menyatukan seluruh adegan `10-rumah-2` (rumah kayu-*gedek* abad XI, obor, kebun kunyit, jalan tanah, Mbok Sari, Mpu Bahula, dan Wira 6,5 kepala) ke dalam satu gaya *Hybrid Illustration Dark Folklore*. |
| [studi_gaya_jalur/02c_jalur2_styleframe_1280x720_dengan_hud.png](studi_gaya_jalur/02c_jalur2_styleframe_1280x720_dengan_hud.png) | Layar utuh `1280×720` **Jalur 2** dibingkai HUD asli Dukuh Wates untuk perbandingan seimbang terhadap `01b`. |
| [studi_gaya_jalur/03_papan_keputusan_jalur1_vs_jalur2.png](studi_gaya_jalur/03_papan_keputusan_jalur1_vs_jalur2.png) | **Papan Keputusan Utama:** Perbandingan berdampingan **Jalur 1 vs Jalur 2** (layar utuh 16:9 dengan HUD + zoom 1:1 warna & abu-abu $Y'$ + ringkasan dampak cakupan kerja). |
| [studi_gaya_jalur/buat_banding_jalur.py](studi_gaya_jalur/buat_banding_jalur.py) | Skrip Python pembuat seluruh papan komposit & pengukuran kontras luma $Y'$. |

---

## 3. Perbandingan Terukur & Penilaian Independen `[FAKTA]` `[PENILAIAN]`

### 3.1 Kontras Luma $Y'$ Jalur 1 (86 px) di Peta Dukuh Wates Sekarang

| Lokasi | $Y'$ Latar | $\Delta$ Terang Wira (Opsi A → **Jalur 1**) | $\Delta$ Gelap Wira | $\Delta$ Terbaik | Pengamatan Visual |
|---|---:|---:|---:|---:|---|
| Rumah Mbok Sari (Sore) | `152,8` | `5,6` → **`25,0`** | `93,0` | **`93,0`** | Garis luar `#231815` + tubuh kokoh ~5 kepala membuat bahu, tangan, dan wadah bambu langsung terbaca & menyatu dengan rumah/obor. |
| Jembatan Utara | `117,6` | `52,0` → **`59,8`** | `56,1` | **`59,8`** | Tidak lagi tenggelam ke garis vertikal papan kayu seperti Opsi A; proporsi dan garis tepi sepadan dengan Bahula dan jembatan. |
| Hutan Bambu (Gelap) | `68,0` | `104,0` → **`105,5`** | `7,9` | **`105,5`** | Sangat tajam dan menyatu alami berkat bias warna hijau-biru lembut 16%. |

### 3.2 Evaluasi Jujur Kekuatan & Konsekuensi Kedua Jalur

| Aspek | Jalur 1 — Wira Diadaptasi ke Peta Sekarang (~5 Kepala Garis Tegas) | Jalur 2 — Seluruh Dunia & Tokoh Naik ke *Dark Folklore* (6,5 Kepala) |
|---|---|---|
| **Keserasian satu layar** | **Jauh membaik dibanding Opsi A:** menyatu kuat dengan rumah, jembatan, tanah, rumput, dan obor Dukuh Wates saat ini. *(Catatan: Bahula, 4 warga, dan potret HUD lama masih 3,5–4 kepala *chibi*, jadi tetap disarankan diperbarui ke ~5 kepala garis tegas yang sama.)* | **Sangat tinggi & serasi total:** rumah, obor, tanah, Mbok Sari, Bahula, Wira, dan bahkan bingkai HUD hijau-emas yang sudah ada langsung tampak seperti satu gim indie komersial Steam utuh. |
| **Kesan usia & suasana** | Wira terasa lebih ramah/muda (awal 20-an) dengan suasana **2D *Stylized* hangat** (lebih dekat ke *Cult of the Lamb* / RPG klasik bersih daripada *Ravenswatch* gelap). | Wira, Bahula, dan Mbok Sari terasa **dewasa, serius, dan mencekam** (*Dark Folklore* Jawa abad XI yang paling setia pada kesepakatan awal `docs/08`). |
| **Keterbacaan wadah & gestur** | **Sangat kuat di 86 px:** wadah bambu di pinggul-belakang menonjol tegas bahkan di Pose Diam (memperbaiki celah Opsi A!), dan telapak memeriksa pasien sangat jelas. | **Sangat kuat**, tetapi pada *style frame* `02c` tokoh tergambar di skala ~18–20% layar (~145 px); saat diturunkan ke 12–14% (`86–101 px`), garis luar tetap perlu dijaga 1,5–2 px aktual agar tidak melunak lagi. |
| **Lingkup & waktu kerja Stage 1** | **Paling hemat & cepat:** peta Dukuh Wates (tanah, rumah, pohon, jembatan, herbal, tumbukan) sebagian besar tetap dipakai; fokus produksi hanya pada Wira + penyelarasan Bahula, 4 warga & potret HUD + penyesuaian bias cahaya. | **Cakupan jauh lebih besar:** harus merombak ulang seluruh aset visual Stage 1 (tanah, rumah, pohon/bambu, jembatan, herbal, Bahula, 4 warga, Wira, dan potret HUD), meskipun mekanik & tata letak kode Godot bisa dipertahankan. |

---

## 4. Pembaruan Quality Gate `[FAKTA]` `[USULAN]`

| Aspek / Gerbang | Status | Bukti |
|---|---|---|
| **Keseragaman satu layar (Opsi A 6,5 kepala di peta lama)** | **FAIL** | Penilaian langsung pemilik + bukti `docs/15` (`05a`–`05c`): terlalu tipis & beda gaya dengan peta vektor lama. |
| **Keseragaman satu layar (Jalur 1 di peta lama)** | **NOT TESTED** *(menunggu keputusan pemilik)* | Bukti visual `01`, `01b`, `03`: menyatu kuat dengan rumah, jembatan, hutan, dan jalan; kontras atas di desa naik `5,6 → 25,0`; tinggal menunggu apakah estetika ~5 kepala ini diterima pemilik. |
| **Target visual satu layar (Jalur 2 *style frame*)** | **NOT TESTED** *(menunggu keputusan pemilik)* | Bukti visual `02b`, `02c`, `03`: keserasian gaya & atmosfer sangat tinggi, tetapi **belum** diuji kelayakan waktu produksi perombakan peta penuh dan skala 12% (`86 px`). |
| **Ciri generatif & budaya (sampel Jalur 1 & Jalur 2)** | **PASS** *(lembar diam)* | Seluruh 3 pose Jalur 1 & 3 tokoh Jalur 2 diperiksa langsung: 5 jari utuh, sisi selempang & wadah bambu konsisten, bebas *blangkon*/*tekes*/sepatu bot/ornamen fantasi. |
| **Kamera 35/45/55°, 8 arah, Performa, Kompatibilitas & Waktu** | **NOT TESTED** | Ditunda hingga pemilik memilih **Jalur 1** atau **Jalur 2** agar tidak salah arah kerja. |

---

## 5. Saran Model & Langkah Berikutnya `[USULAN]`

- **Saran model:** Tetap gunakan **Gemini 4 Neon (Extra High)** untuk mengawal pilihan jalur dan mengaudit konsistensi gaya bersama (Wira–Bahula–warga–lingkungan) pada langkah berikut; gunakan **High/Medium** untuk skrip pengujian piksel dan *luma*.
- **Rencana langkah selanjutnya sesuai jalur yang Anda pilih:**
  - **Jika Anda mengunci Jalur 1:** Kita buat **turnaround 4 tampak (depan, samping kiri, samping kanan, belakang)** Wira Jalur 1 (~5 kepala garis tegas, dengan wajah sedikit dimatangkan ke usia 20-an tenang bila Anda rasa terlalu muda) + **1 lembar uji pasangan bersama Bahula & 1 warga** dalam gaya ~5 kepala yang sama di atas peta Dukuh Wates sekarang — sebelum menentukan apakah jalur animasi 8 arahnya memakai **2D** atau **prarender Blender**.
  - **Jika Anda mengunci Jalur 2:** Kita susun dulu **rencana cakupan & anggaran waktu perombakan Stage 1** (memecah *tileset* tanah/rumah/pohon/jembatan + Bahula + 4 warga + Wira 6,5 kepala agar realistis), lalu menguji **skala 12% vs 14% (`86` vs `101` px) & sudut elevasi 35°/45°/55°** pada gaya Jalur 2 sebelum memulai produksi aset.
