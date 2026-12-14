# Dokumen 26 — Poles Tahap 3C: Ketersediaan Daun Sirih Hijau, Rombak Tampilan Buku Lontar `[L]` & Kuali Portabel `[R]`, dan Papan Nama 2D Tajam Anti-Buram saat Zoom Out

**Tanggal:** 13 Desember 2026  
**Status:** SELESAI & LOLOS QUALITY GATE POLES 3C — Ketiga temuan hasil uji main manual pemilik di Stage 1 3D ([Stage01_DesaGirah3D.tscn](file:///c:/Calon%20Arang/scenes/stages/Stage01_DesaGirah3D.tscn)) sudah diperbaiki tuntas dan lulus uji otomatis Godot 4.7.2 (`GL Compatibility`, RTX 3050). `project.godot`, mekanisme serang Mpu Bahula ([PlayerBahula.gd](file:///c:/Calon%20Arang/scripts/entities/PlayerBahula.gd)), dan logika musuh tetap **100% utuh**.  
**Bukti Visual Utama:**
- Papan Audit Quality Gate Poles 3C (Sebelum vs Sesudah 3 Temuan): [14_audit_quality_gate_poles3c_sirih_ui_nama.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/14_audit_quality_gate_poles3c_sirih_ui_nama.png)
- Lembar 11 Aset UI Lukis Tangan (Bingkai Ukir, Daun Lontar, Tali Kepeng, 3 Status Kuali, Medali & Botol): [13b_cek_aset_ui_lontar_kuali.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/13b_cek_aset_ui_lontar_kuali.png)
- Tangkapan Langsung Godot 4.7.2 (`sesudah_poles_3c/`):
  - Zoom-Out Jauh (`12% × 1,38`) & Daun Sirih Desa: [01_zoomout_nama_karakter.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/sesudah_poles_3c/01_zoomout_nama_karakter.png)
  - Daun Sirih Hutan Bambu + Cincin Penanda: [02_daun_sirih_bambu.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/sesudah_poles_3c/02_daun_sirih_bambu.png)
  - Buku Lontar Usada (`[L]` Tab Herbal): [03_buku_lontar_herbal.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/sesudah_poles_3c/03_buku_lontar_herbal.png)
  - Buku Lontar Usada (`[L]` Tab Gejala & Resep): [04_buku_lontar_gejala.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/sesudah_poles_3c/04_buku_lontar_gejala.png)
  - Kuali Portabel (`[R]`): [05_kuali_portabel_R.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/sesudah_poles_3c/05_kuali_portabel_R.png)

---

## 1. Pemisahan Fakta, Penilaian, Usulan & Keputusan Pemilik

- **Temuan Uji Main & Keputusan Pemilik:**
  1. 1 pasien (Mbok Sari — `batuk_kabut` + `luka_ruam`) sempat terasa tidak bisa disembuhkan karena pemain mencari **Daun Sirih Hijau** dan tidak menemukannya.
  2. Meminta **mengubah tampilan Buku Lontar (`[L]`) dan Kuali Portabel (`[R]`)**.
  3. Memperbaiki **nama karakter yang menjadi buram / tidak terbaca saat kamera di-zoom out**.
- **Akar Masalah yang Ditemukan (Fakta):**
  1. **Daun Sirih Hijau hilang dari pencarian:**
     - Pada [herbs.json](file:///c:/Calon%20Arang/data/herbs.json), `daun_sirih` (serta 7 herbal hutan lain) keliru bertuliskan `"Stage 1 (Zona Aman)"` dan [symptoms.json](file:///c:/Calon%20Arang/data/symptoms.json) masih menyebut `"Tersedia di Starter Pack!"`, padahal di desa hanya ada `Kunyit` & `Asam Jawa`, sedangkan satu-satunya `Herb07_DaunSirihBambu` berada di Hutan Rumpun Bambu (`1040, 1720`).
     - Di 3D, rumpun bambu latar depan (`TumbuhanHutan084`) belum ikut tersaring koridor garis pandang Tenggara sehingga menyamarkan tanaman sirih hijau di atas rumput hijau.
  2. **UI Buku Lontar & Kuali lama:** memakai `TabContainer` abu-abu polos bawaan Godot, kartu kantong di Kuali `[R]` menyembunyikan seluruh tag efek di tooltip (hanya menampilkan `Kunyit ×2`), tidak ada ilustrasi visual Kuali/Lumpang, dan belum ada filter `"Stage Ini"` di Buku Lontar.
  3. **Nama karakter buram saat zoom-out:** `Label3D` dalam ruang dunia mengecil menjadi ~5–6 px dan kabur oleh mipmap ketika kamera mundur ke `12%` atau scroll-out; Tabib Wira bahkan belum memiliki label nama.
- **Fakta Terukur Sesudah Perbaikan:**
  - Ditambahkan **`Herb15_DaunSirihDesa`** di pekarangan terbuka Desa Dukuh Wates (`Vector2(860, 3075)`, tepat antara rumah Pak Kartono & Mbok Sari) pada [Stage01_DesaGirah.tscn](file:///c:/Calon%20Arang/scenes/stages/Stage01_DesaGirah.tscn) (`herbs_in_stage=15`), dilengkapi cincin penanda hijau-emas berdenyut untuk seluruh 15 herbal siap panen dan koridor pandang Tenggara untuk bambu & pohon.
  - Seluruh keterangan `location_label` & `stages` di [herbs.json](file:///c:/Calon%20Arang/data/herbs.json) dan catatan resep di [symptoms.json](file:///c:/Calon%20Arang/data/symptoms.json) diselaraskan 100% dengan lokasi nyata Stage 1.
  - **11 aset UI lukis tangan baru** (`panel_meja_ukir.png`, `panel_lembar_lontar.png`, `panel_batu_gelap.png`, `hiasan_tali_lontar.png`, `slot_medali_kosong/terisi.png`, `kuali_kosong/aman/toksik.png`, `ikon_botol_kosong/penuh.png`) dibuat via [22_buat_aset_ui_lontar_kuali.py](file:///c:/Calon%20Arang/tools/wira_blender_uji/22_buat_aset_ui_lontar_kuali.py), diimpor bersih ke Godot 4.7.2, dan diterapkan penuh pada [LontarUsadaUI.gd](file:///c:/Calon%20Arang/scripts/ui/LontarUsadaUI.gd) & [AlchemyTableUI.gd](file:///c:/Calon%20Arang/scripts/ui/AlchemyTableUI.gd).
  - Seluruh nama karakter (termasuk **Tabib Wira**), warga pasien, 15 herbal, 8 musuh, papan petunjuk, dan Candi Bentar kini dirender sebagai **Papan Nama 2D tajam terproyeksi (`CanvasLayer layer = 5`)** dengan pemisahan otomatis anti-tumpuk dan batas aman HUD (`y ≥ 104 px`).
  - **Profil RTX 3050 (`1280×720`, `--disable-vsync`, 339 sampel):** **`7,41 ms` median (`135 FPS`)**, **`8,33 ms` P95 (`120 FPS`)**, `0` error, `0` leak.
  - **Uji Tempur (`--uji-tempur`):** LOLOS (`UJI_TEMPUR_LOLOS | sisa_musuh=6`, `exit 0`).
  - **Berkas terlindungi:** `git status --short project.godot scripts/entities/PlayerBahula.gd scripts/entities/EnemyBoar.gd scripts/entities/EnemySnake.gd` kosong.
- **Penilaian Art Director:**
  - Buku Lontar Usada dan Kuali Portabel `[R]` kini menyatu erat dengan identitas visual Jawa Kahuripan abad XI × *Ravenswatch* sekaligus jauh lebih mudah dipakai berkat filter `★ Stage 1 (13)`, lokasi landmark presisi, tag efek berwarna langsung pada setiap kartu kantong, dan ilustrasi Kuali yang langsung bereaksi saat ramuan aman atau toksik.
  - Papan nama 2D terproyeksi menuntaskan total masalah teks buram saat zoom-out tanpa membebani performa.
- **Usulan (Belum Final, Menunggu Persetujuan Pemilik):**
  - Pemilik mencoba ulang Stage 1 3D (`F6`) dari awal hingga 4/4 pasien sembuh & menembus Candi Bentar Utara; jika sudah puas tanpa hambatan, langkah berikutnya menyambungkan `Stage01_DesaGirah3D.tscn` ke alur Menu Utama & tombol `[F5]`.

---

## 2. Tabel Quality Gate Poles 3C (Berbasis Bukti)

| Gate | Tujuan | Kriteria Terima | Bukti Sebelum (`sebelum_poles_3c/`) | Bukti Sesudah (`sesudah_poles_3c/`) | Status | Catatan |
|---|---|---|---|---|---|---|
| **1. Ketersediaan & Visibilitas Daun Sirih Hijau** | Semua 4 pasien (termasuk Mbok Sari) dapat disembuhkan tanpa kebingungan mencari bahan | Daun Sirih tumbuh di Pekarangan Desa & Rumpun Bambu, tidak tertutup bambu, info lokasi Lontar akurat 100% | `01` (tidak ada di Desa), `02` (tersamar bambu), `03` (`Lokasi: Zona Aman` keliru), `herbs_in_stage=14` | `01` (`Herb15_DaunSirihDesa` jelas di pekarangan), `02` (cincin hijau + label anti-tumpuk), `03` (lokasi akurat), `herbs_in_stage=15` | **PASS** | 4/4 pasien kini punya resep valid & jelas |
| **2. Tampilan & Ergonomi Buku Lontar `[L]`** | Menghilangkan tab abu-abu polos & memudahkan cari herbal aktif di Stage 1 | Bingkai meja kayu ukir, lembar daun lontar + tali kepeng, filter `★ Stage 1 (13)`, ikon herbal di daftar & resep | `03_buku_lontar_herbal.png` & `04_buku_lontar_gejala.png` (sebelum) | `sesudah_poles_3c/03` & `04` (manuskrip lontar kohesif, nol teks terpotong) | **PASS** | Terverifikasi di papan [14_audit...png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/14_audit_quality_gate_poles3c_sirih_ui_nama.png) |
| **3. Tampilan & Ergonomi Kuali Portabel `[R]`** | Kuali terasa seperti meja racik tabib nyata & tag efek terbaca tanpa hover | Ilustrasi Kuali lukis tangan 3 status, 3 slot medali kuningan, kartu kantong bertag warna + tanda `★ Cocok`, rak 3 botol visual | `05_kuali_portabel_R.png` (sebelum: kotak datar, tag tersembunyi, tanpa gambar kuali) | `sesudah_poles_3c/05_kuali_portabel_R.png` (Kuali menyala, medali lega, tag langsung tampil) | **PASS** | Otomatis bereaksi saat bahan toksik tanpa detoks masuk |
| **4. Keterbacaan Nama Karakter saat Zoom-Out** | Nama tokoh, warga & herbal tetap tajam meski di-zoom out jauh | Teks 2D tajam di `12% × 1,38`, tanpa kabur mipmap, tanpa saling menumpuk, tanpa menabrak HUD atas | `01_zoomout_nama_karakter.png` (sebelum: 5 px buram tidak terbaca, Wira tanpa nama) | `sesudah_poles_3c/01` & `02` (Wira, Bahula, 3 warga & 2 herbal tajam & terpisah rapi) | **PASS** | Otomatis tersembunyi saat Lontar/Kuali/Pause dibuka |
| **5. Stabilitas Tempur & Keutuhan Bahula** | Nol crash/error; mekanisme serang Bahula & `project.godot` tidak berubah | `--uji-tempur` lulus `0` error/`0` leak; berkas terlindungi kosong di `git status` | Lulus Dok 25 | `UJI_TEMPUR_LOLOS \| sisa_musuh=6` (`exit 0`, `0` error, `0` leak); `git status` kosong | **PASS** | Aman untuk dimainkan penuh |
| **6. Performa RTX 3050 (`1280×720`)** | Tetap jauh di atas `60 FPS` (`≤ 16,67 ms`) | Median `< 10 ms`, P95 `< 14 ms`, `0` leak | `6,06 ms` / `165 FPS` (Dok 25) | `7,41 ms` median (`135 FPS`), `8,33 ms` P95 (`120 FPS`) | **PASS** | Headroom >2× target `60 FPS` |
| **7. Uji Main Manual Ulang (Pemilik)** | Konfirmasi langsung bahwa keempat warga bisa disembuhkan & UI/nama nyaman | Pemilik menamatkan Stage 1 3D (`4/4` pasien → Candi Bentar) | Gagal 1 pasien karena Daun Sirih tak ketemu | Siap diuji ulang via `F6` | **NOT TESTED** | Menunggu verifikasi langsung dari pemilik |
