# 20 · Uji Ruang Mini 3D Godot 4.7.2 (`Opsi T1 + P1`): Kamera Miring *Zoom-In* ala *Ravenswatch*

**Tanggal:** 13 Desember 2026  
**Proyek:** Husada Girah (Calon Arang) — Proyek Godot di `C:\Calon Arang`  
**Tahap Aktif:** Uji praproduksi terisolasi **Opsi T1** (3D Ringan bergaya ilustrasi tinta `#231815` di Godot 4.7.2 `GL Compatibility`) + **Opsi P1** (proporsi dewasa berisi wajar `~6,24 kepala` ala *Ravenswatch*) + **Kamera 2 Miring *Zoom-In*** (`Azimut +40°, Elevasi 38°`).  
**Integritas Proyek Produksi:** `project.godot`, `Stage01_DesaGirah.tscn`, `PlayerTabib.tscn`, `sheet.svg`, dan seluruh skrip produksi **100% utuh dan tidak diubah** (diverifikasi lewat `git status --short`).  
**Dokumen Acuan:** [08_SETUP_SKILL_SENI.md](08_SETUP_SKILL_SENI.md), [09_RISET_RAVENSWATCH_GODOT.md](09_RISET_RAVENSWATCH_GODOT.md), [13_RISET_BUSANA_SILUET_WIRA.md](13_RISET_BUSANA_SILUET_WIRA.md), [18_UJI_BLENDER_JALUR1_KAMERA_8ARAH.md](18_UJI_BLENDER_JALUR1_KAMERA_8ARAH.md), [19_BANDING_3_SUDUT_KAMERA_LURUS_MIRING_POV.md](19_BANDING_3_SUDUT_KAMERA_LURUS_MIRING_POV.md).

---

## 1. Keputusan Pemilik yang Terkunci `[KEPUTUSAN PEMILIK]`

1. **Sudut Kamera:** **Kamera 2 — Miring / Serong Diagonal (`Azimut +40°, Elevasi 38°`)** dengan jarak **lebih dekat (*zoom-in*) ala *Ravenswatch*** (`15% / 108 px` sebagai default, serta preset langsung `[1] 12%`, `[2] 15%`, `[3] 18%`, dan `[P] Perspektif Sempit FOV 28° vs Ortografis`).
2. **Metode Teknis (`Opsi T1`):** **3D Ringan Bergaya Ilustrasi** di Godot 4.7 (`Node3D` + `Camera3D` + model `.glb` dari Blender + *shader toon* 2 tingkat + garis tinta `#231815` *Cull Front*), siap menata ulang aset Stage 1 secara bertahap setelah uji mini disetujui.
3. **Proporsi & Identitas Wira (`Opsi P1 + Alternatif 1`):** Proporsi dewasa ramping–berisi **`~6,24 kepala`** (`1,848 m` tinggi total / `0,296 m` tinggi kepala tanpa rambut), rambut rata memeluk kepala + gelung rendah, *wdihan* selutut indigo, selempang kain tenun mentah bahu kanan → satu wadah bambu kompak bertutup di pinggul-belakang kiri, bertelanjang kaki.

---

## 2. Daftar Sumber Dapat Diedit & Berkas Ruang Uji Terisolasi `[FAKTA]`

### A. Sumber Blender & Skrip (`tools/wira_blender_uji/`)
| Berkas | Peran & Parameter |
|---|---|
| `tools/wira_blender_uji/06_bangun_wira_p1_dan_glb.py` | Membangun `wira_ravenswatch_p1.blend` (CC0 `GEO-body_male_stylized` → `6,24 kepala`, polesan rambut tidak membulat, iris mata 2-material tahan GLB, `Pose_Periksa` wajah terangkat + telapak kanan terbuka mulus, serta 4 klip NLA: `Diam`, `Jalan`, `Sprint`, `Periksa`) dan mengekspor `assets/uji_kamera_miring/wira_p1.glb` dengan atribut `COLOR_0` masker garis tinta wajah/jari. |
| `tools/wira_blender_uji/wira_ravenswatch_p1.blend` | Berkas master 3D P1 dapat diedit (Blender `5.3.0`). |
| `tools/wira_blender_uji/07_ekspor_diorama_dan_uji_zoom.py` | Mengekspor diorama desa Jawa (`assets/uji_kamera_miring/diorama_desa_uji.glb`) + merender 4 preset jarak kamera *zoom-in* di Blender EEVEE. |
| `tools/wira_blender_uji/08_papan_uji_zoom_p1.py` & `09_papan_bukti_godot3d.py` | Skrip penyusun papan bukti `07` dan `08`. |

### B. Berkas Scene Uji Terpisah Godot 4.7 (`assets/`, `scenes/`, `scripts/uji_kamera_miring/`)
| Berkas | Peran |
|---|---|
| `assets/uji_kamera_miring/wira_p1.glb` (`1,80 MB`) | Model 3D + *rig* + 4 klip animasi (`Diam`, `Jalan`, `Sprint`, `Periksa`) yang terimpor bersih di Godot 4.7.2. |
| `assets/uji_kamera_miring/diorama_desa_uji.glb` (`430 KB`) | Rumah Limasan 2 sisi + tangga + kendi + obor, rumah tetangga, sumur + katrol, pagar bambu, bedeng herbal kunyit, rumpun bambu/pohon, serta blokout pembanding skala Mbok Sari & Mpu Bahula. |
| `assets/uji_kamera_miring/toon_tinta.gdshader` | *Shader* cel 2-tingkat hangat (`diffuse_toon`, `specular_disabled`) kompatibel penuh `GL Compatibility` (tanpa `screen_reading_shaders` / Forward+), mendukung matahari sore & pendar hangat `OmniLight3D` obor. |
| `assets/uji_kamera_miring/outline_tinta.gdshader` | *Next-pass* garis tinta `#231815` (`cull_front`, `unshaded`) membaca `COLOR.r` agar wajah, mata, dan tanah bebas artefak hitam. |
| `scenes/uji_kamera_miring/UjiKameraMiring3D.tscn` | **Scene uji mandiri** — buka di Godot Editor lalu tekan **`F6`** (*Run Current Scene*) untuk langsung bermain dan menguji kamera. |
| `scripts/uji_kamera_miring/UjiKameraMiring3D.gd` & `WiraUji3D.gd` | Pengendali gerak 360° relatif kamera miring (`WASD`), `Shift` sprint dengan kecepatan animasi dikunci ke jarak tempuh lantai, `E/Spasi` pose `Periksa`, preset jarak `[1/2/3]` + `[Scroll]`, tukar proyeksi `[P]`, sakelar tinta `[O]`, kolisi diorama, dan panel performa FPS/ms langsung. |

### C. Papan Bukti Visual (`docs/studi_blender_jalur1/`)
- [studi_blender_jalur1/07_uji_zoom_in_ravenswatch_p1.png](studi_blender_jalur1/07_uji_zoom_in_ravenswatch_p1.png) — Perbandingan 4 jarak *zoom-in* di Blender (`12% / 86 px`, `15% / 108 px Ortho`, `15% / 108 px Persp FOV 28°`, `18% / 130 px`).
- [studi_blender_jalur1/08_bukti_godot47_3d_miring_p1.png](studi_blender_jalur1/08_bukti_godot47_3d_miring_p1.png) — **Tangkapan nyata langsung dari Godot 4.7.2 (`GL Compatibility`, RTX 3050)** pada 4 kondisi (`15% Persp Diam`, `15% Persp Periksa dekat Mbok Sari & obor`, `18% Persp Jalan`, dan `15% Ortho`).

---

## 3. Hasil Pengukuran Nyata di Godot 4.7.2 & Catatan Waktu `[FAKTA]`

1. **Impor & Kompatibilitas Mesin (`PASS`):**
   - Dijalankan pada `Godot Engine v4.7.2.stable`, `OpenGL API 3.3.0 NVIDIA 581.86 - Compatibility`, GPU **NVIDIA GeForce RTX 3050 6GB Laptop GPU**.
   - Kedua `.glb` terimpor bersih (`0` galat shader, `0` galat skrip, seluruh 4 klip animasi terbaca lengkap: `{"diam": "Diam", "jalan": "Jalan", "periksa": "Periksa", "sprint": "Sprint"}`, `81` *outline pass* aktif tanpa artefak wajah).
2. **Pengukuran Performa Murni Tanpa Perekaman (`--uji-profil`, `1280×720`, `disable-vsync`, pemanasan 0,8 dtk + 2,5 dtk Wira berjalan melingkar):**
   - Sampel: `1.202` bingkai
   - **Median waktu bingkai:** **`1,85 ms`** (~**`540 FPS`**)
   - **P95 waktu bingkai:** **`3,31 ms`** (>300 FPS)
   - **FPS terbaca mesin:** **`457 FPS`**
   - *Penilaian teknis:* Masih menyisakan **>90% ruang kinerja GPU** untuk peta Dukuh Wates penuh (4 rumah pasien, hutan bambu, jembatan, warga, kabut wabah, dan efek).
3. **Catatan Waktu Kalender Nyata Tahap Uji Mini 3D Ini:**
   - Dari persetujuan `Opsi T1 + P1` (`18:28 WIB`) hingga selesai bangun Wira P1 beranimasi, ekspor 2 `.glb`, tulis 2 shader + 2 skrip + 1 scene Godot, impor di Godot 4.7.2, perbaikan 2 galat *type inference*, profil RTX 3050, dan papan bukti (`18:42 WIB`): **~14 menit kerja aktif**.

---

## 4. Audit Visual & Quality Gate Berbasis Bukti `[PENILAIAN]` `[FAKTA]`

| Aspek / Gerbang | Status Kini (`docs/20`) | Bukti Terukur | Revisi / Langkah Lanjut |
|---|---|---|---|
| **Atribusi & sumber dapat diedit** | **PASS** | `human_base_meshes_bundle.blend` (CC0) + `wira_ravenswatch_p1.blend` + skrip `06`–`09` + shader & scene Godot terisolasi. | Pertahankan versi terpisah per karakter/bangunan. |
| **Proporsi P1 & Polesan Rambut/`Pose_Periksa`** | **PASS** *(Wira P1 3D)* | `6,24 kepala` terukur; rambut rata memeluk kepala (bukan mangkuk); iris mata terbaca di Blender & Godot; `Pose_Periksa` wajah terangkat & telapak kanan terbuka mulus tanpa puntiran pergelangan. | Uji langsung rasa proporsi & animasi oleh pemilik di Godot (`F6`). |
| **Kamera Miring *Zoom-In* (`+40° / 38°`, `15–18%`)** | **PASS (teknis, menunggu rasa bermain pemilik)** | Terbukti pada `07` & `08`: `15% Persp FOV 28°` memberi paralaks halus ala *Ravenswatch*; `18%` sangat dekat/intim; `[1/2/3]` & `[P]` bekerja instan. | Pemilik mencoba langsung di Godot (`F6`) untuk mengunci preset favorit (`15%` vs `18%`, `Persp` vs `Ortho`). |
| **Kompatibilitas Godot 4.7 (`GL Compatibility`) & Performa RTX 3050** | **PASS** *(ruang uji mini)* | `0` galat shader/skrip; **Median `1,85 ms` (`~540 FPS`)**, **P95 `3,31 ms`** di RTX 3050 pada `1280×720`. | Ulangi profil ulang nanti pada peta Stage 1 penuh (4 rumah + hutan + warga + HUD game). |
| **Geser telapak (`≤2 px`) per bingkai kamera diam** | **NOT TESTED** *(kecepatan animasi sudah diikat ke jarak lantai, belum diukur piksel per bingkai)* | `WiraUji3D.gd` menyelaraskan `speed_scale` ke `actual_speed / stride_dist`. | Audit piksel telapak pada rekaman jalan melingkar bila pemilik menyetujui jalur 3D ini. |
| **Aset Final Bahula, Warga, Rumah Detail & Integrasi Logika Stage 1** | **NOT TESTED** | Bahula & Mbok Sari di ruang uji masih blokout skala; sistem wabah/HUD/minimap/herbal Stage 1 masih di `Stage01_DesaGirah.tscn` lama. | Tahap produksi terkendali berikutnya **setelah** pemilik mencoba langsung `UjiKameraMiring3D.tscn` (`F6`). |
| **Batas Waktu Total (`≤1,5×` kontrol 2D)** | **NOT TESTED** *(log uji mini: ~14 menit sangat cepat)* | Waktu prototipe mini 3D sangat efisien (~14 menit), belum dibanding penuh dengan perombakan peta 2D isometrik. | Lanjutkan pencatatan waktu kalender saat membangun paket penuh Stage 1 3D. |

---

## 5. Cara Mencoba Langsung & Langkah Berikutnya `[USULAN]`

- **Cara pemilik menguji langsung sekarang di Godot 4.7:**
  1. Buka proyek `C:\Calon Arang` di Godot 4.7.
  2. Buka `res://scenes/uji_kamera_miring/UjiKameraMiring3D.tscn`.
  3. Tekan **`F6`** (*Run Current Scene*) — tombol **`F5`** tetap menjalankan Stage 1 lama seperti biasa!
  4. Coba tombol: **`WASD`** (jalan 360°), **`Shift`** (sprint), tahan **`E` / `Spasi`** (`Pose_Periksa`), **`1` / `2` / `3`** & **`Scroll`** (banding jarak *zoom-in* `12% / 15% / 18%`), **`P`** (*Perspektif FOV 28°* ala *Ravenswatch* vs *Ortografis* ala *Hades*), dan **`O`** (sakelar garis tinta `#231815`).
- **Saran model untuk langkah selanjutnya:** **Gemini 4 Neon (Extra High)** untuk mendesain aset 3D detail Jawa (Rumah Limasan/Joglo bertekstur lukis tangan, Mpu Bahula, Mbok Sari & 3 warga, pohon bambu berdaun) serta audit *foot-slide* & siluet; **High/Medium** untuk pemindahan logika Stage 1 (herbal, diagnosis, kuali, minimap, tukar `[Tab]` Wira–Bahula) ke 3D.
