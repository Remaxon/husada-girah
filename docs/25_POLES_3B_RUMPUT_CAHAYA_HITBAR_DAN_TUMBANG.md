# Dokumen 25 — Poles Tahap 3B: Rumput 3D Bergoyang, Ground & Tekstur Gouache Rev 3, Cahaya Matahari Sore & Bayangan Tajam, Hitbar 3D Musuh, dan Animasi Tumbang → Memudar

**Tanggal:** 13 Desember 2026  
**Status:** SELESAI & LOLOS QUALITY GATE POLES 3B — Seluruh poles lingkungan (rumput 3D bergoyang, batu tepi jalan, tekstur gouache Rev 3, cahaya matahari sore hangat & bayangan tajam 44 m), hitbar 3D di atas kepala musuh, serta status kematian `Tumbang (tergeletak) → Memudar perlahan` sudah terpasang dan lulus uji Godot 4.7.2 (`GL Compatibility`, RTX 3050). Mekanisme serang Mpu Bahula (`PlayerBahula.gd`), logika musuh (`EnemyBoar.gd` & `EnemySnake.gd`), adegan 2D (`Stage01_DesaGirah.tscn`), dan `project.godot` tetap **100% utuh tidak diubah**.  
**Referensi Desain Utama:** *Ravenswatch* (cahaya matahari sore keemasan vs bayangan sejuk, hamparan rumput 3D menyatu lembut dengan tanah gouache, hitbar kontras dengan jejak kuning kerusakan, musuh tumbang sebelum larut) × suasana **Dukuh Wates & Hutan Girah, Jawa Timur abad XI**.  
**Bukti Visual Utama:**
- Papan Audit Quality Gate Poles 3B (Sebelum vs Sesudah + Bukti 3 Tahap Tempur): [13_audit_quality_gate_poles3b_lingkungan_hitbar_tumbang.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/13_audit_quality_gate_poles3b_lingkungan_hitbar_tumbang.png)
- Lembar 10 Tekstur Gouache Rev 3: [10b_cek_10_tekstur_ravenswatch.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/10b_cek_10_tekstur_ravenswatch.png)
- Tangkapan Langsung Godot 4.7.2 (`sesudah_poles_3b/`):
  - Desa Awal: [01_desa_awal_poles3b.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/sesudah_poles_3b/01_desa_awal_poles3b.png)
  - Sungai & Hitbar Ular: [02_sungai_ular_hitbar.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/sesudah_poles_3b/02_sungai_ular_hitbar.png)
  - Hitbar Aktif Babi Hutan (+ Jejak Kuning): [03_babi_hitbar_aktif.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/sesudah_poles_3b/03_babi_hitbar_aktif.png)
  - State Tumbang Tergeletak (`0,8 dtk`): [04_babi_tumbang_tergeletak.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/sesudah_poles_3b/04_babi_tumbang_tergeletak.png)
  - State Memudar Perlahan (`2,1 dtk`): [05_babi_memudar_perlahan.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/sesudah_poles_3b/05_babi_memudar_perlahan.png)

---

## 1. Pemisahan Fakta, Penilaian, Usulan & Keputusan Pemilik

- **Keputusan Pemilik (Dikunci):**
  1. Memilih **Pilihan 2**: belum mengubah tombol `[F5]` / `project.godot`; melakukan uji main manual Stage 1 3D terlebih dahulu.
  2. Meminta poles detail lingkungan khususnya: **rumput, ground, shadow, cahaya matahari, dan texture**.
  3. Menambahkan **hitbar di atas kepala musuh** (Babi Hutan & Ular Berbisa).
  4. Mengubah kematian musuh agar **tidak langsung menghilang**, melainkan masuk ke **animasi / state tumbang (tergeletak) terlebih dahulu lalu perlahan-lahan menghilang**.
  5. **Mempertahankan mekanisme serang Mpu Bahula apa adanya** untuk saat ini.
- **Fakta Terukur:**
  - **10 tekstur lukis gouache (`512×512`, seamless)** ditingkatkan ke **Rev 3** lewat [14_buat_tekstur_lukis_ravenswatch.py](file:///c:/Calon%20Arang/tools/wira_blender_uji/14_buat_tekstur_lukis_ravenswatch.py) dan diekspor ulang ke `assets/stage1_3d/tekstur/`.
  - **2 aset 3D lingkungan baru** diekspor via [20_bangun_rumput_dan_batu_tepi.py](file:///c:/Calon%20Arang/tools/wira_blender_uji/20_bangun_rumput_dan_batu_tepi.py): [rumput_klaster_3d.glb](file:///c:/Calon%20Arang/assets/stage1_3d/lingkungan/rumput_klaster_3d.glb) (rumpun 7 helai rumput melengkung dengan normal miring ke atas khas Ghibli/*Ravenswatch*) dan [batu_tepi_jalan.glb](file:///c:/Calon%20Arang/assets/stage1_3d/lingkungan/batu_tepi_jalan.glb) (3 batu tepi berlumut).
  - **2 shader baru** ditambahkan: [rumput_3d_tinta.gdshader](file:///c:/Calon%20Arang/assets/uji_kamera_miring/rumput_3d_tinta.gdshader) (ayunan angin 3D terkunci di akar + gradien pangkal-ujung + penerima bayangan nyata) dan [hp_bar_3d.gdshader](file:///c:/Calon%20Arang/assets/uji_kamera_miring/hp_bar_3d.gdshader) (billboard 3D menghadap kamera, bingkai perunggu-emas senada HUD, isi merah, jejak kuning kerusakan `trail_ratio`, kilat putih saat kena pukul `hit_flash`).
  - **2 shader inti diperbarui** ([toon_tinta.gdshader](file:///c:/Calon%20Arang/assets/uji_kamera_miring/toon_tinta.gdshader) & [outline_tinta.gdshader](file:///c:/Calon%20Arang/assets/uji_kamera_miring/outline_tinta.gdshader)): ditambah `sun_dapple_strength` (bercak sinar matahari sore skala dunia pada tanah & jalan), `rim_strength` (kilau tepi sinar sore hangat), dan `dissolve_alpha` menggunakan pola *ordered 4×4 Bayer dither* agar pudar 3D bersih tanpa konflik *depth-sorting* di `GL Compatibility`.
  - **Sebaran rumput & batu 3D aktif di Stage 1:** ~`680` klaster rumput 3D bergoyang (`RumputDesa3DMM` & `RumputHutan3DMM`, `cast_shadow = OFF`) + ~`95` batu tepi jalan/sungai (`BatuTepiJalanMM`), tersaring otomatis agar tidak muncul di atas jalan, rumah, jembatan, maupun aliran sungai.
  - **Cahaya matahari & bayangan tajam ([Stage01_DesaGirah3D.tscn](file:///c:/Calon%20Arang/scenes/stages/Stage01_DesaGirah3D.tscn)):** `MatahariSore` diarahkan miring sore (`Vector3(-7.0, 8.8, 6.2)`), warna keemasan hangat (`Color(1.0, 0.93, 0.81)`), `light_energy = 1.12`, jarak bayangan diperketat menjadi `directional_shadow_max_distance = 44.0` (~1,7× lebih rapat/tajam), `shadow_blur = 1.35`, serta kabut jarak jauh hangat tipis (`fog_depth_begin = 34.0`, `fog_depth_end = 92.0`, `fog_density = 0.24`).
  - **Klip NLA `Tumbang` + State Kematian 2-Fase ([Stage01_DesaGirah3D.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage01_DesaGirah3D.gd)):** saat HP musuh habis, musuh tidak langsung terhapus (`queue_free` ditunda), melainkan berpindah ke kamus `dying_enemies`: animasi jalan dijeda, tubuh direbahkan menyamping datar ke tanah (`rotation.z = 86°` untuk Babi Hutan dengan pusat tepat di atas bayangan tanah + pantulan kecil jatuh; `82°` + tudung rebah untuk Ular), tergeletak penuh selama `1,55 dtk` sambil memudarkan hitbar & label `"Tumbang"`, lalu melarut halus dengan *Bayer dither* (`dissolve_alpha: 1.0 → 0.0`) + turun perlahan `-0,14 m` pada `1,55–2,70 dtk` baru dibersihkan bersih (`dying_remaining=0`, `0` leak).
  - **Profil RTX 3050 (`1280×720`, `--disable-vsync`, 412 sampel):** **`6,06 ms` median (`165 FPS`)**, **`6,71 ms` P95 (`149 FPS`)** — jauh di bawah batas `16,67 ms` (`60 FPS`) dengan `0` error dan `0` leak.
  - **Uji Tempur Otomatis (`--uji-tempur`):** LOLOS (`UJI_TEMPUR_LOLOS | sisa_musuh=6`, `exit 0`, `0` error, `0` leak).
  - **Verifikasi berkas yang dilarang diubah:** `git status --short project.godot scenes/stages/Stage01_DesaGirah.tscn scripts/entities/PlayerBahula.gd scripts/entities/EnemyBoar.gd scripts/entities/EnemySnake.gd` kembali **kosong**.
- **Penilaian Art Director:**
  - Permukaan tanah dan tepi jalan yang sebelumnya terasa datar dan sedikit "bersih seperti papan" kini hidup berkat tiga lapis kedalaman sekaligus: sapuan gouache & kerikil Rev 3 di tanah, ~`680` rumpun rumput 3D bergoyang yang memeluk tepi jalan/pekarangan/sungai, serta cahaya matahari sore miring dengan bayangan atap dan jembatan yang jauh lebih tajam.
  - Pada sisi umpan balik tempur, hitbar 3D dengan jejak kuning kerusakan langsung terbaca dari sudut kamera miring `38°`, dan fase `Tumbang Tergeletak → Memudar Perlahan` memberi bobot kemenangan yang memuaskan tanpa meninggalkan bangkai permanen yang mengganggu navigasi.
- **Usulan (Belum Final, Menunggu Persetujuan Pemilik):**
  - Pemilik mencoba bermain manual [Stage01_DesaGirah3D.tscn](file:///c:/Calon%20Arang/scenes/stages/Stage01_DesaGirah3D.tscn) (`F6`) dari awal hingga 4/4 warga sembuh & menembus Candi Bentar Utara untuk merasakan langsung tempo gerak, pencahayaan, rumput, hitbar, dan animasi tumbang sebelum memutuskan penyambungan ke `[F5]` / Menu Utama.

---

## 2. Ringkasan Berkas yang Dibuat & Diperbarui pada Poles 3B

| Berkas | Jenis | Ringkasan Perubahan |
|---|---|---|
| [14_buat_tekstur_lukis_ravenswatch.py](file:///c:/Calon%20Arang/tools/wira_blender_uji/14_buat_tekstur_lukis_ravenswatch.py) | Generator Tekstur | Rev 3: sapuan gouache berlapis lebih kaya, kerikil berbayang pada jalan desa/hutan, rumpun rumput halus & bunga liar kecil pada tanah desa, lumut & serasah bambu pada lantai hutan, sorotan genteng/gedek/jati/batu lebih tegas |
| [20_bangun_rumput_dan_batu_tepi.py](file:///c:/Calon%20Arang/tools/wira_blender_uji/20_bangun_rumput_dan_batu_tepi.py) | Generator Blender | Mengekspor [rumput_klaster_3d.glb](file:///c:/Calon%20Arang/assets/stage1_3d/lingkungan/rumput_klaster_3d.glb) (normal miring ke atas) & [batu_tepi_jalan.glb](file:///c:/Calon%20Arang/assets/stage1_3d/lingkungan/batu_tepi_jalan.glb) |
| [17_bangun_musuh_3d_ravenswatch.py](file:///c:/Calon%20Arang/tools/wira_blender_uji/17_bangun_musuh_3d_ravenswatch.py) | Generator Blender | Menambahkan klip NLA `Tumbang` pada Babi Hutan & Ular Berbisa (re-ekspor kedua `.glb`) |
| [rumput_3d_tinta.gdshader](file:///c:/Calon%20Arang/assets/uji_kamera_miring/rumput_3d_tinta.gdshader) | Shader Baru | Ayunan angin 3D terkunci di akar (`UV.y = 0`), gradasi pangkal teduh → ujung terkena matahari sore, menerima bayangan |
| [hp_bar_3d.gdshader](file:///c:/Calon%20Arang/assets/uji_kamera_miring/hp_bar_3d.gdshader) | Shader Baru | Hitbar 3D billboard selalu menghadap kamera (`fill_ratio`, `trail_ratio`, `hit_flash`, `bar_alpha`) |
| [toon_tinta.gdshader](file:///c:/Calon%20Arang/assets/uji_kamera_miring/toon_tinta.gdshader) & [outline_tinta.gdshader](file:///c:/Calon%20Arang/assets/uji_kamera_miring/outline_tinta.gdshader) | Shader Inti | Menambah `sun_dapple_strength`, `rim_strength` sore hangat, dan `dissolve_alpha` (Bayer dither 4×4) |
| [Stage01_DesaGirah3D.tscn](file:///c:/Calon%20Arang/scenes/stages/Stage01_DesaGirah3D.tscn) | Scene 3D | Cahaya `MatahariSore` hangat, jarak bayangan ketat `44 m`, kabut sore jarak jauh tipis |
| [Stage01_ToonBuilder3D.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage01_ToonBuilder3D.gd) | Builder 3D | Helper `create_grass_3d_material()`, `create_enemy_hp_bar_3d()`, `set_node_dissolve_alpha()`, `apply_ground_dapple()`, arah sinar sore baru |
| [Stage01_DesaGirah3D.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage01_DesaGirah3D.gd) | Wrapper 3D | Sebaran `_build_ground_grass_and_rocks_3d()`, sinkronisasi hitbar 3D + jejak kuning + hentakan pukul, fase `_begin_enemy_collapse()` & `_sync_dying_enemies()`, mode uji `--uji-poles-3b` |
| [21_audit_quality_gate_poles3b.py](file:///c:/Calon%20Arang/tools/wira_blender_uji/21_audit_quality_gate_poles3b.py) | Audit Visual | Menyusun papan perbandingan Sebelum vs Sesudah & urutan 3 tahap tempur (`1:1` tanpa distorsi rasio) |

---

## 3. Temuan Cacat yang Berhasil Ditangkap & Diperbaiki Saat Uji Poles 3B

1. **Duplicate face di Blender (`20_bangun_rumput_dan_batu_tepi.py`):** Penambahan sisi balik manual pada helai rumput memicu `ValueError: face already exists` → dihapus karena shader [rumput_3d_tinta.gdshader](file:///c:/Calon%20Arang/assets/uji_kamera_miring/rumput_3d_tinta.gdshader) sudah memakai `render_mode cull_disabled`.
2. **Parse error tipe inferensi Godot 4.7 (`Stage01_DesaGirah3D.gd` baris 503):** `for sgn in [-1.0, 1.0]:` memicu galat tipe pada `cand` → diperbaiki dengan anotasi eksplisit `for sgn: float in [-1.0, 1.0]:` dan `var cand: Vector2`.
3. **Pose `Tumbang` awal Babi Hutan tampak berdiri miring pada pantat (`04` Rev 1):** Terdeteksi pada inspeksi visual tangkapan pertama — rotasi lokal tulang `Root` dari klip Blender bertumpuk dengan rotasi simpul Godot `body_n.rotation.z = 88°` → diperbaiki dengan menjeda `AnimationPlayer` saat musuh kalah lalu merebahkan simpul `body_n` menyamping bersih (`86°`) dengan offset pusat tepat di atas cakram bayangan tanah (`Vector3(0.46, 0.28 + bounce, 0.0)`). Terverifikasi terbaring datar menyamping rapi di [04_babi_tumbang_tergeletak.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/sesudah_poles_3b/04_babi_tumbang_tergeletak.png) dan larut halus di [05_babi_memudar_perlahan.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/sesudah_poles_3b/05_babi_memudar_perlahan.png).
4. **Distorsi rasio crop pada papan audit Rev 1 (`21_audit_quality_gate_poles3b.py`):** Panel kanan bawah (`TAHAP 2 & 3`) sempat memeras gambar `565×425` ke `360×405` → diperbaiki menjadi crop persis `1:1` (`360×405`) sehingga proporsi Bahula dan Babi Hutan di papan [13_audit_quality_gate_poles3b_lingkungan_hitbar_tumbang.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/13_audit_quality_gate_poles3b_lingkungan_hitbar_tumbang.png) murni sesuai layar permainan.

---

## 4. Tabel Quality Gate Poles 3B (Berbasis Bukti)

| Gate | Tujuan | Parameter & Kriteria Terima | Bukti Sebelum (Dok 24) | Bukti Sesudah (Poles 3B) | Status | Catatan / Revisi |
|---|---|---|---|---|---|---|
| **1. Rumput 3D & Batu Tepi** | Menghilangkan kesan tanah datar polos tanpa menghalangi jalur jalan/rumah/sungai | Rumput 3D bergoyang menyatu dengan tanah gouache, nol rumput menembus jalan/rumah/sungai | `sebelum_poles_3b/01` & `02` (tanah datar tanpa rumput 3D) | `sesudah_poles_3b/01` & `02` (~680 rumpun rumput 3D + ~95 batu tepi rapi di tepi jalan & sungai) | **PASS** | Terverifikasi visual di papan [13_audit...png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/13_audit_quality_gate_poles3b_lingkungan_hitbar_tumbang.png) |
| **2. Tekstur Gouache Rev 3 & Ground** | Memperkaya sapuan kuas *Ravenswatch* & hierarki nilai terang-gelap ($Y'$) | Seamless `512×512`, jalan & desa lebih terang dari lantai hutan dan bayangan | 10 tekstur Rev 2 (Dok 23/24) | [10b_cek_10_tekstur_ravenswatch.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/10b_cek_10_tekstur_ravenswatch.png); ukur $Y'$ live: Rumput Desa `0,513`, Jalan Terang `0,496`, Jalan Hutan `0,468`, Bayangan Atap `0,414`, Hutan `0,344` | **PASS** | Kontras terang-gelap desa vs bayangan & hutan tetap bersih dan nyaman di mata |
| **3. Cahaya Matahari Sore & Bayangan** | Suasana sore keemasan lebih hidup dengan bayangan atap, pohon & jembatan lebih tajam | Bayangan terarah tajam (`44 m`), sinar sore hangat + bercak cahaya tanah + rim tipis tanpa mengaburkan karakter | `directional_shadow_max_distance = 75 m`, cahaya lebih netral | `01_desa_awal_poles3b.png` & `02_sungai_ular_hitbar.png` (bayangan atap, pagar & papan jembatan jauh lebih rapat & kontras) | **PASS** | Terlihat jelas saat disandingkan di Baris 1 & 2 papan audit |
| **4. Hitbar 3D Kepala Musuh** | Status HP musuh terbaca instan saat tempur dari sudut miring `38°` | Billboard 3D stabil, warna merah + bingkai emas, jejak kuning kerusakan & kilat putih saat ditebas | Tidak ada hitbar 3D di atas musuh (`sebelum_poles_3b/02`) | `02_sungai_ular_hitbar.png` (Ular HP penuh) & `03_babi_hitbar_aktif.png` (Babi HP ~52% + jejak kuning jelas) | **PASS** | Material per-instans sehingga tiap musuh memiliki rasio HP & jejak independen |
| **5. State Kematian `Tumbang → Memudar`** | Musuh tidak hilang seketika; rebah tergeletak lalu larut halus | Tergeletak menyamping di tanah (`0–1,55 dtk`), lalu Bayer-dissolve mulus (`1,55–2,70 dtk`) & bebas *memory leak* | Musuh langsung lenyap saat mati | `04_babi_tumbang_tergeletak.png` (`0,8 dtk` terbaring datar), `05_babi_memudar_perlahan.png` (`2,1 dtk` pudar ~50%), log `dying_remaining=0` | **PASS** | Nol glitch *transparency sorting* berkat 4×4 Bayer dither di shader badan & outline |
| **6. Stabilitas Tempur & Keutuhan Mekanisme Bahula** | Tidak crash/freeze saat menebas musuh; mekanisme Bahula & cadangan 2D tidak berubah | `--uji-tempur` lulus `0` error/`0` leak; berkas Bahula, musuh 2D, `Stage01_DesaGirah.tscn`, `project.godot` utuh | Lulus Dok 24 | `UJI_TEMPUR_LOLOS \| sisa_musuh=6` (`exit 0`, `0` error, `0` leak); `git status` 5 berkas terlindungi kosong | **PASS** | Mekanisme serang Bahula 100% sesuai permintaan pemilik |
| **7. Performa RTX 3050 (`1280×720`)** | Tetap jauh di atas `60 FPS` (`≤ 16,67 ms`) meski ditambah 680+ rumput 3D & shader baru | Median `< 10 ms`, P95 `< 14 ms`, `0` leak | `6,06 ms` median (`165 FPS`), `6,25 ms` P95 (`160 FPS`) | `--uji-profil-stage3d` (412 sampel): **`6,06 ms` median (`165 FPS`)**, **`6,71 ms` P95 (`149 FPS`)** | **PASS** | Tambahan 680+ rumput 3D (`MultiMesh`) hampir tidak menambah beban frame median |
| **8. Uji Main Manual End-to-End (Pemilik)** | Pengalaman bermain langsung oleh pemilik sampai 4/4 pasien sembuh & menembus Candi Bentar | Pemilik mencoba `F6` dan memberi persetujuan / catatan rasa main | Belum dicoba setelah Paket 3 | Belum dijalankan oleh pemilik | **NOT TESTED** | Langkah paling tepat berikutnya sebelum mengubah `[F5]` |
| **9. Stage 2, 3 & 4** | Di luar ruang lingkup Stage 1 | — | — | Belum tersentuh | **NOT TESTED** | Baru dipertimbangkan setelah Stage 1 3D disetujui pemilik |

---

## 5. Cara Menjalankan Uji Main Manual Sekarang (`F6`)

1. Buka proyek **Husada Girah** (`C:/Calon Arang`) di Godot 4.7.2.
2. Tekan **`Ctrl + Shift + O`** (*Quick Open Scene*), ketik **`Stage01_DesaGirah3D.tscn`**, lalu tekan **`Enter`**.
3. Tekan **`F6`** (*Run Current Scene*) untuk langsung bermain Stage 1 3D.
4. Kontrol cepat:
   - **`WASD`** gerak (bawaan mengikuti jalur jalan/minimap; tekan **`[F7]`** bila ingin membandingkan mode layar)
   - **`[Tab]`** ganti antara **Tabib Wira** & **Mpu Bahula**
   - **`[Spasi]`** tebas (Bahula), **`[RMB]`** dash, **`[E]`** periksa warga / petik herbal, **`[R]`** kuali racik, **`[L]`** buku lontar
   - **`[F1/F2/F3]`** atau **`Scroll Mouse`** atur zoom kamera (`12% / 15% / 18%`), **`[F4]`** ganti Perspektif/Orto, **`[F8]`** hidup/mati garis tinta

---

## 6. Saran Langkah Berikutnya & Rekomendasi Utama

- **Rekomendasi Utama:** Pemilik menjalankan **uji main manual `Stage01_DesaGirah3D.tscn` (`F6`)** terlebih dahulu — berkeliling desa, menyebrangi sungai, menebas Babi Hutan & Ular Berbisa untuk melihat hitbar 3D serta animasi tumbang→memudar, memetik herbal, meracik, hingga menyembuhkan 4 warga — lalu melaporkan bila ada rasa gerak, cahaya, atau detail kecil yang masih ingin dipoles sebelum `[F5]` dipindahkan.
- **Model Saran untuk Langkah Berikut:** Cukup gunakan model standar percakapan saat ini untuk perbaikan cepat dari hasil uji main atau penyambungan `[F5]` & Menu Utama; tidak perlu model tambahan.
