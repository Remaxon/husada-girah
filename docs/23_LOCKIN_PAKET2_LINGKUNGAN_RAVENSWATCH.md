# Dokumen 23 — Lock-In Paket 2: Lingkungan Lukis Tangan Gaya Ravenswatch, Arsitektur Rumah Jawa & Pepohonan Rimbun

**Tanggal:** 13 Desember 2026  
**Status:** SELESAI & LOLOS QUALITY GATE PAKET 2 (Stage 1 3D dapat langsung dimainkan; cadangan 2D `Stage01_DesaGirah.tscn` dan `project.godot` tetap utuh 100%)  
**Referensi Desain Utama:** *Ravenswatch* (Dark Hills village framing, sapuan kuas gouache lebar yang tenang di jalur jalan, bayangan sejuk kaya warna, kontras nilai abu-abu $Y'$ jelas antara jalan / tanah / hutan / tokoh, tinta garis `#231815` selektif) × vernakular **Jawa Timur abad XI (era Kahuripan)**.  
**Bukti Visual Utama:**
- Papan Audit Quality Gate (Sebelum vs Sesudah + Grayscale $Y'$): [11_audit_quality_gate_paket2_ravenswatch.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/11_audit_quality_gate_paket2_ravenswatch.png)
- Lembar Uji Ubin 2×2 (10 Tekstur Seamless): [10b_cek_10_tekstur_ravenswatch.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/10b_cek_10_tekstur_ravenswatch.png)
- Pratinjau EEVEE 5 Model GLB Bertekstur: [10c_pratinjau_aset_3d_paket2.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/10c_pratinjau_aset_3d_paket2.png)

---

## 1. Pemisahan Fakta, Penilaian, Usulan & Keputusan Pemilik

- **Keputusan Pemilik (Dikunci):**
  - Melanjutkan **Paket 2**: mengganti seluruh blokout lingkungan datar (tanah, jalan, sungai, rumah, pohon, bambu, semak) di `Stage01_DesaGirah3D.tscn` dengan aset lukis tangan 3D bergaya *Ravenswatch*.
  - Wajib menerapkan **Quality Gate berbasis bukti** (tangkapan sebelum/sesudah, uji abu-abu $Y'$, uji tempur, dan profil RTX 3050).
  - Mempertahankan kamera miring serong (*Ravenswatch*, `Azimut +40°, Elevasi 38°`, `FOV 28°`, zoom-in `15%`/`18%`), proporsi tokoh `P1` (`~6,2–6,45` kepala), kontrol WASD ikuti jalan (`[F7]`), dan keamanan cadangan 2D (`project.godot` & `Stage01_DesaGirah.tscn` tidak diubah).
- **Fakta Terukur:**
  - Seluruh 10 tekstur `512×512` PNG + 5 aset `.glb` lingkungan diimpor bersih ke Godot 4.7.2 (`GL Compatibility`, `0` error impor/shader/skrip).
  - Profil RTX 3050 (`1280×720`, `--disable-vsync`, 436 sampel): **`5,65 ms` median (`177 FPS`)** dan **`6,06 ms` P95 (`165 FPS`)**, lebih stabil di P95 dibanding Dokumen 22 (`6,67 ms`) berkat peralihan ke bayangan ortogonal tunggal (`directional_shadow_mode = 0`).
  - Uji tempur otomatis (`--uji-tempur`): **`8 → 6` musuh kalah bersih, `exit 0`**.
  - Hierarki nilai abu-abu ($Y'$) langsung dari tangkapan Godot 4.7.2: **Jalan Desa (`0,668`) > Rumput Desa (`0,490`) > Jalan Hutan (`0,470`) > Sungai Mengalir (`0,424`) > Atap Limasan (`0,392`) > Tajuk Pohon (`0,372`) > Lantai Hutan (`0,347`)**.
- **Penilaian Art Director:**
  - Kesenjangan visual antara tokoh 3D utuh (`Paket 1`) dan lingkungan blokout datar kini sepenuhnya hilang; Dukuh Wates dan Hutan Girah telah menyatu dalam satu bahasa ilustrasi gouache + tinta `#231815`.
  - Aset yang masih berupa blokout sederhana di Stage 1 3D kini hanya tersisa **hewan musuh (Babi Hutan & Ular Berbisa)** dan **14 titik tanaman herbal** (kandidat langsung **Paket 3**).
- **Usulan (Belum Final, Menunggu Persetujuan Pemilik):**
  - Melanjutkan ke **Paket 3** (model 3D animasi Babi Hutan & Ular Berbisa + variasi 3D 14 tanaman herbal Jawa) sebelum menjadikan `Stage01_DesaGirah3D.tscn` sebagai adegan utama tombol `[F5]`.

---

## 2. Daftar Aset & Perubahan Teknis Paket 2

### 2.1. 10 Tekstur Lukis Tangan Seamless (`512×512` PNG, `assets/stage1_3d/tekstur/`)
Dibangkitkan ulang secara deterministik oleh [14_buat_tekstur_lukis_ravenswatch.py](file:///c:/Calon%20Arang/tools/wira_blender_uji/14_buat_tekstur_lukis_ravenswatch.py) dengan pembagi ubin eksak `512` (`64 px` / `128 px`) dan pembungkusan 3×3 (`draw_wrapped`):

| Berkas Tekstur | Fungsi di Stage 1 3D | Luminansi $Y'$ Tekstur | Beda Tepi X / Y (`0–255`) |
|---|---|---:|---:|
| [tex_jalan_desa.png](file:///c:/Calon%20Arang/assets/stage1_3d/tekstur/tex_jalan_desa.png) | Jalan tanah padat hangat desa (tenang, low-noise) | `0,656` | `0,12 / 0,12` |
| [tex_tanah_desa.png](file:///c:/Calon%20Arang/assets/stage1_3d/tekstur/tex_tanah_desa.png) | Rumput sore Dukuh Wates + sapuan rumpun | `0,496` | `0,52 / 0,08` |
| [tex_jalan_hutan.png](file:///c:/Calon%20Arang/assets/stage1_3d/tekstur/tex_jalan_hutan.png) | Jalan setapak tanah hutan teduh | `0,485` | `0,10 / 0,12` |
| [tex_tanah_hutan.png](file:///c:/Calon%20Arang/assets/stage1_3d/tekstur/tex_tanah_hutan.png) | Lantai hutan Girah gelap-sejuk + serasah daun bambu | `0,377` | `0,23 / 0,26` |
| [tex_sungai_air.png](file:///c:/Calon%20Arang/assets/stage1_3d/tekstur/tex_sungai_air.png) | Arus sungai biru-toska mengalir periodik (`uv_scroll`) | `0,428` | `1,44 / 1,08` |
| [tex_dinding_gedek.png](file:///c:/Calon%20Arang/assets/stage1_3d/tekstur/tex_dinding_gedek.png) | Anyaman bilik bambu (gedek) skala besar anti-shimmer | `0,705` | `5,54 / 5,66` |
| [tex_atap_ijuk_genteng.png](file:///c:/Calon%20Arang/assets/stage1_3d/tekstur/tex_atap_ijuk_genteng.png) | Sirap/genteng limasan Jawa terakota berundak + lumut | `0,483` | `15,94 / 8,04` *(tepi bevel keping)* |
| [tex_kayu_ukir.png](file:///c:/Calon%20Arang/assets/stage1_3d/tekstur/tex_kayu_ukir.png) | Papan kayu jati gelap berurat periodik + bevel tinta | `0,295` | `16,35 / 0,11` *(garis papan vertikal)* |
| [tex_batu_candi.png](file:///c:/Calon%20Arang/assets/stage1_3d/tekstur/tex_batu_candi.png) | Batu andesit candi/umpak Jawa berbevel + lumut | `0,529` | `29,68 / 60,61` *(nat celah batu)* |
| [tex_daun_kanopi.png](file:///c:/Calon%20Arang/assets/stage1_3d/tekstur/tex_daun_kanopi.png) | Klaster daun gouache 3 tingkat (bayangan–tengah–sorot) | `0,438` | `0,51 / 0,82` |

### 2.2. 5 Model Lingkungan 3D Jawa Timur Abad XI (`assets/stage1_3d/lingkungan/`)
Dibangun secara prosedural di Blender 5.3 melalui [15_bangun_lingkungan_ravenswatch.py](file:///c:/Calon%20Arang/tools/wira_blender_uji/15_bangun_lingkungan_ravenswatch.py) dengan UV lereng/kotak bebas distorsi dan masker tinta vertex `COLOR_0`:

| Berkas GLB | Segitiga | Mesh | Ukuran | Ciri Arsitektur / Flora |
|---|---:|---:|---:|---|
| [rumah_limasan_jawa.glb](file:///c:/Calon%20Arang/assets/stage1_3d/lingkungan/rumah_limasan_jawa.glb) | `888` | `9` | `81,8 KB` | Footprint `4,09×2,50 m`, atap Limasan 2-undak (`AtapGroup` terpisah), mahkota bubungan, rangka jati & siku konsol, dinding gedek, jendela jeruji depan & timur, umpak & tangga batu, bangku kayu, kendi terakota, kain merah |
| [balai_desa_jawa.glb](file:///c:/Calon%20Arang/assets/stage1_3d/lingkungan/balai_desa_jawa.glb) | `1.124` | `9` | `98,2 KB` | Footprint `4,77×2,73 m`, teras pendopo 4 tiang berumpak, atap Limasan megah 2-undak (`AtapGroup` terpisah), 2 tangga lebar, kain hias gantung & sepasang kendi |
| [pohon_tropis_jawa.glb](file:///c:/Calon%20Arang/assets/stage1_3d/lingkungan/pohon_tropis_jawa.glb) | `1.102` | `2` | `49,0 KB` | Batang melengkung berakar banir + 3 dahan, tajuk 9-lobus tumpang-tindih rapat (di-batch lewat `MultiMeshInstance3D`) |
| [rumpun_bambu_jawa.glb](file:///c:/Calon%20Arang/assets/stage1_3d/lingkungan/rumpun_bambu_jawa.glb) | `4.940` | `2` | `137,6 KB` | 5 batang bambu beruas melengkung anggun + kipas daun bambu bertingkat di 3 ruas atas (di-batch lewat `MultiMeshInstance3D`) |
| [semak_pisang_jawa.glb](file:///c:/Calon%20Arang/assets/stage1_3d/lingkungan/semak_pisang_jawa.glb) | `668` | `1` | `19,4 KB` | Batang semu tengah + 9 pelepah daun pisang/talas melengkung 2 tingkat |

### 2.3. Peningkatan Shader & Sistem 3D Godot 4.7.2
- [toon_tinta.gdshader](file:///c:/Calon%20Arang/assets/uji_kamera_miring/toon_tinta.gdshader): Mendukung mode tekstur gouache (`use_texture`), proyeksi UV bidang dunia XZ (`use_world_uv`) agar poligon tanah/jalan/sungai bebas melar, animasi arus (`uv_scroll * TIME`), dan tint bayangan sejuk khas *Ravenswatch* (`tex_shadow_tint`) tanpa menguadratkan `ALBEDO * DIFFUSE_LIGHT` (serta menjaga warna solid karakter Paket 1 tetap 100% identik).
- [Stage01_ToonBuilder3D.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage01_ToonBuilder3D.gd): Memuat seluruh 10 tekstur, menerapkan material GLB lingkungan (`apply_env_glb_materials`), mengekstrak mesh flora untuk batching MultiMesh (`extract_glb_mesh`), membangun pita sungai quad anti-culling (`build_river_ribbon_3d`), dan menaikkan kualitas jembatan menjadi 9 papan kayu + landasan batu.
- [Stage01_DesaGirah3D.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage01_DesaGirah3D.gd) & [Stage01_DesaGirah3D.tscn](file:///c:/Calon%20Arang/scenes/stages/Stage01_DesaGirah3D.tscn): Memasang seluruh GLB rumah/flora, pita sungai & tepian batu berlumut, memperketat jendela auto-hide atap (`_sync_house_occlusion`), beralih ke bayangan ortogonal tunggal (`directional_shadow_mode = 0`), dan menambahkan pembersihan cache di `_exit_tree()`.

---

## 3. Temuan Cacat yang Berhasil Ditangkap & Diperbaiki Saat Uji Quality Gate

Audit visual berlapis menangkap 5 cacat nyata sebelum tahap lock-in selesai dan semuanya langsung diperbaiki:
1. **Sambungan tekstur Rev 1 (`kayu`, `genteng`, `batu`)**: Lebar ubin yang bukan pembagi `512` menimbulkan garis potong di uji 2×2 → diperbaiki menjadi pembagi eksak `64 px` / `128 px` dan serat kayu periodik `sin(2π·y/512)`.
2. **Bentuk tajuk pohon "kapas" & daun bambu "marshmallow" pada pratinjau Blender Rev 1**: Terlihat saat inspeksi [10c_pratinjau_aset_3d_paket2.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/10c_pratinjau_aset_3d_paket2.png) → diubah ke tajuk 9-lobus tumpang-tindih rapat dengan inti pemersatu, dan daun bambu diganti kipas helai daun runcing bertingkat.
3. **Atap Balai Desa hilang pada layar pembuka (`01_desa_awal_15pct.png`)**: Radius okulasi `_sync_house_occlusion` (`4,4 m`) terlalu lebar sehingga menyembunyikan atap saat Wira berdiri di tengah jalan → diperketat menjadi `2,1 m` di balik dinding utara rumah.
4. **Sungai tidak terlihat di bawah jembatan (`04_hutan_jembatan_sungai.png`)**: `Sungai3D` sebelumnya berada di ketinggian `-0,004 m` (tertimbun `TanahLandmark4` di `+0,006 m`) dan sempat terbalik arah segitiganya (CCW vs CW Godot 4) → diganti pita quad dari `TepiSungaiKiri`/`TepiSungaiKanan` berorientasi CW (`+Y` atas) di `+0,017 m` plus tepi batu berlumut di `+0,011 m`.
5. **Bayangan hutan dan atap menghitam pekat (`c²` kuadrat ganda)**: Pada uji pertama Godot, `DIFFUSE_LIGHT` masih membawa `ALBEDO` padahal Godot otomatis mengalikan `ALBEDO * DIFFUSE_LIGHT`, sehingga warna gelap terkuadratkan (`(8, 22, 0)` di hutan) → diperbaiki mengirim faktor `mix(tex_shadow_tint, 1.0, band)` pada mode tekstur sehingga seluruh palet gouache tampil persis seperti referensi *Ravenswatch*.

---

## 4. Tabel Quality Gate Paket 2 (Berbasis Bukti)

| Gate | Tujuan | Parameter & Kriteria Terima | Bukti Sebelum (Dok 22) | Bukti Sesudah (Paket 2) | Status | Catatan / Revisi |
|---|---|---|---|---|---|---|
| **QG-1 Atribusi & Aset** | 100% aset legal, bebas hak cipta pihak ketiga | Seluruh tekstur & GLB buatan prosedural proyek lokal (bukan salinan tekstur game lain) | Karakter CC0 Blender Studio; lingkungan primitif Godot | 10 PNG prosedural Python ([14](file:///c:/Calon%20Arang/tools/wira_blender_uji/14_buat_tekstur_lukis_ravenswatch.py)) + 5 GLB prosedural Blender ([15](file:///c:/Calon%20Arang/tools/wira_blender_uji/15_bangun_lingkungan_ravenswatch.py)) | **PASS** | Tanpa ketergantungan aset berbayar/eksternal |
| **QG-2 Budaya Jawa Abad XI** | Identitas Dukuh Wates & Hutan Girah era Kahuripan | Atap Limasan, dinding gedek, umpak batu, kendi terakota, bambu & pisang tropis; tanpa arsitektur Eropa/modern | Kotak datar tanpa umpak/gedek/kendi/bambu berdaun | Terverifikasi pada [10c](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/10c_pratinjau_aset_3d_paket2.png) dan tangkapan `01`–`05` di [11](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/11_audit_quality_gate_paket2_ravenswatch.png) | **PASS** | Tetap terjaga bebas ornamen fantasi generik |
| **QG-3 Estetika *Ravenswatch*** | Kesatuan lukis gouache, bayangan sejuk & tinta `#231815` | Sapuan kuas lebar tanpa noise fotorealistis; rangka kayu tebal + siku konsol; tokoh menyatu dengan latar | Tokoh 3D utuh berdiri di atas lantai & rumah datar | Terverifikasi pada 4 perbandingan sebelum/sesudah di [11](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/11_audit_quality_gate_paket2_ravenswatch.png) | **PASS** | Warna gouache & bayangan sejuk konsisten di desa & hutan |
| **QG-4 Seamless & Skala UV** | Bebas garis sambungan & bebas distorsi/shimmer | Uji ubin 2×2 tanpa garis potong; baris genteng lurus sejajar cucuran atap | Tanpa tekstur | [10b](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/10b_cek_10_tekstur_ravenswatch.png): beda tepi tanah/jalan `0,08–0,52`, air `1,08–1,44`; genteng lurus di `01`, `02`, `03`, `05` | **PASS** | Revisi Rev 2 sudah menghilangkan seluruh seam |
| **QG-5 Keterbacaan Grayscale ($Y'$)** | Hierarki jalan, tanah, hutan, sungai & tokoh terbaca tanpa warna | `Jalan Desa > Rumput Desa > Hutan`, `Jalan Hutan > Hutan`, ketenangan jalan (`grad < 0,015`) | Belum terukur pada tekstur | Terukur dari live Godot: `Jalan Desa 0,668` (`grad 0,0028`) > `Rumput Desa 0,490` > `Jalan Hutan 0,470` > `Sungai 0,424` > `Hutan 0,347` ([11](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/11_audit_quality_gate_paket2_ravenswatch.png)) | **PASS** | Selisih kontras jalan vs rumput `+0,178` (desa) & `+0,123` (hutan) |
| **QG-6 Sungai & Okulasi Atap** | Sungai tampil mengalir di bawah jembatan; atap muncul normal di awal & sembunyi hanya saat di balik dinding | Sungai terlihat jelas di `04`; atap Balai tampil utuh di `01` | Sungai hilang di `04`; atap terpotong saat spawn dekat | Sungai biru-toska berarus + tepi batu tampil di `04`; atap Balai penuh di `01` & `05` | **PASS** | Auto-hide atap saat jalan manual di balik semua 6 rumah perlu cek bermain ringan |
| **QG-7 Stabilitas Tempur** | Menebas musuh sampai kalah tidak memicu crash/freeze | `--uji-tempur` keluar `0` tanpa error skrip | Lolos `8 → 6` musuh | `--uji-tempur` lolos: `UJI_TEMPUR_LOLOS \| sisa_musuh=6`, `exit 0` | **PASS** | Stabilitas tempur tetap terjaga |
| **QG-8 Performa RTX 3050** | Lancar jauh di atas `60 FPS` (`< 16,67 ms`) pada `1280×720` | Median `≥ 90 FPS`, P95 `≥ 60 FPS`, `0` error | `5,56 ms` median (`180 FPS`), `6,67 ms` P95 | `--uji-profil-stage3d` (436 sampel): **`5,65 ms` median (`177 FPS`)**, **`6,06 ms` P95 (`165 FPS`)**, `0` leak saat keluar normal | **PASS** | Margin performa `~2,9×` di atas target 60 FPS |
| **QG-9 Kompatibilitas 2D Cadangan** | `Stage01_DesaGirah.tscn` & `project.godot` tetap utuh | `git status --short` bersih untuk kedua file | Utuh | `git status --short project.godot scenes/stages/Stage01_DesaGirah.tscn` kosong (100% tidak berubah) | **PASS** | Fallback 2D aman total |
| **QG-10 Uji Bermain Penuh & Musuh/Herbal 3D** | Pengalaman main menyeluruh (sembuhkan 4/4 warga, gerbang utara, aset musuh & herbal final) | Uji bermain interaktif manual + penggantian blokout Babi, Ular & 14 Herbal | Blokout sederhana | Hewan musuh & herbal belum diganti (masuk rencana Paket 3); main manual oleh pemilik belum dilakukan setelah Paket 2 | **NOT TESTED** | Tidak diluluskan sebelum Paket 3 & uji main manual pemilik |
| **QG-11 Batas Waktu Produksi** | Efisien di bawah `1,5×` perombakan 2D setara | Selesai dalam 1 sesi kerja tanpa membongkar logika Stage 1 | 1 sesi (Paket 1) | 1 sesi penuh termasuk 2 putaran revisi audit visual + 5 perbaikan bug | **PASS** | Modular & siap dipakai ulang di Stage 2 kelak |

---

## 5. Cara Langsung Mencoba di Godot 4.7.2

1. Buka proyek `c:\Calon Arang` di **Godot 4.7.2**.
2. Tekan **`Ctrl + Shift + O`** (Quick Open), ketik `Stage01_DesaGirah3D.tscn`, lalu tekan **Enter**.
3. Tekan **`F6`** (Run Current Scene) untuk langsung menjelajahi Dukuh Wates & Hutan Girah bertekstur lukis tangan baru!
4. Kontrol tambahan kamera & visual: **`[F1/F2/F3]`** jarak kamera (`12% / 15% / 18%`), **`[Scroll]`** zoom halus, **`[F4]`** Perspektif/Ortografik, **`[F7]`** mode WASD (`Ikuti Jalan` / `Ikuti Layar`), **`[F8]`** hidup/matikan tinta outline `#231815`.

---

## 6. Saran Langkah Berikut & Saran Model AI

- **Rekomendasi Langkah Berikutnya (Paket 3):** Mengganti sisa blokout terakhir di Stage 1 3D — yaitu **Babi Hutan 3D & Ular Berbisa 3D beranimasi** (diam, lari/seruduk, melata/serang) + **model 3D beragam untuk 14 tanaman herbal Jawa** (kunyit, jahe, serai, kecubung beracun, dll.) + pemolesan Gerbang Desa & Gapura Candi Bentar — agar **100% isi Stage 1 3D selesai bebas blokout** dan siap dikunci menjadi adegan utama tombol `[F5]`.
- **Saran Model AI:** Gunakan model penalaran kuat + visi (*high-reasoning multimodal*, seperti kelas model sesi ini) untuk Paket 3 karena perlu memahat rig/animasi hewan berkaki empat & melata di Blender 5.3 lalu mengecek kualitas visual tiap aset melalui audit gambar berbasis Quality Gate.
