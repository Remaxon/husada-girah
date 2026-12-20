# Dokumen 30 — Stage 2 3D Tahap 2: *Lock-In* 6 Model GLB Blender Beranimasi (*Ravenswatch* Jawa)

> **Status:** SELESAI & LOLOS SELURUH QUALITY GATE OTOMATIS (Menunggu Uji Main Manual `[F5]`)  
> **Tanggal:** 14 Desember 2026  
> **Penerus dari:** [docs/29_STAGE2_3D_TAHAP1_PULAU_SENDANG_PLAYABLE.md](file:///c:/Calon%20Arang/docs/29_STAGE2_3D_TAHAP1_PULAU_SENDANG_PLAYABLE.md)  
> **Target Visual Terkunci:** Kamera 3D miring ala *Ravenswatch* (`Azimut +40°, Elevasi 38°, FOV 28°`), sapuan lukis tangan (`COLOR_0` masker garis tinta), arsitektur & ornamen asli Jawa Timur abad XI (*Kahuripan*).

---

## 1. Tujuan Tahap 2

Mengganti seluruh blokout prosedural khas Stage 2 (*Tahap 1*) dengan **6 aset GLB Blender 5.3 penuh** yang serasi 100% dengan paket karakter & bangunan Stage 1 3D:
1. **2 Musuh Baru Stage 2 Ber-Rig & Beranimasi Penuh (5 klip NLA per tokoh):**
   - **Penjaga Rimbun** (*Labirin Hutan Bambu Barat*)
   - **Murid Teluh Awal** (*Sendang Berkabut Utara-Timur*)
2. **4 Bangunan & Properti Utama Posko Tengah / Ritual:**
   - **Tenda Pengungsi Jawa** (dengan pemisahan `AtapGroup` untuk transparan saat karakter di belakang atap)
   - **Pendapa Sendang Jawa** (atap Joglo-Limasan terakota + Mustaka + `AtapGroup` terpisah)
   - **Meja Alkimia Posko** (Lumpang-Alu, Kuali Usada berpendar, rak bambu herbal gantung, gulungan lontar)
   - **Anglo Kemenyan Jawa** (umpak batu berukir, anglo terakota, bara teluh ungu berpendar)

---

## 2. Daftar 6 Aset GLB Blender & Spesifikasi Teknis

| # | Aset GLB | Lokasi Berkas | Ukuran | Rig / Struktur Kunci | Klip NLA / Fitur Visual |
| :-: | :--- | :--- | --: | :--- | :--- |
| 1 | **Penjaga Rimbun** | [penjaga_rimbun_p1.glb](file:///c:/Calon%20Arang/assets/stage2_3d/musuh/penjaga_rimbun_p1.glb) | 148 KB | Armature 8 tulang (`Root`–`Kepala`–`Lengan`–`Kaki`) | 5 klip NLA: `Diam`, `Jalan`, `Ancang`, `Ayun`, `Tumbang` + tanduk ranting, mahkota daun, inti teluh ungu |
| 2 | **Murid Teluh Awal** | [murid_teluh_p1.glb](file:///c:/Calon%20Arang/assets/stage2_3d/musuh/murid_teluh_p1.glb) | 107 KB | Armature 8 tulang (`Root`–`Jubah`–`Tongkat`–`Kepala`) | 5 klip NLA: `Diam`, `Jalan`, `Rapal`, `Lontar`, `Tumbang` + tudung kerucut, selendang ungu, tongkat tanduk berpendar |
| 3 | **Tenda Pengungsi Jawa** | [tenda_pengungsi_jawa.glb](file:///c:/Calon%20Arang/assets/stage2_3d/lingkungan/tenda_pengungsi_jawa.glb) | 315 KB | Mesh utama + node `AtapGroup` terpisah | Dinding gedek anyaman, gunungan segitiga rapat tanpa tembus atap, tiang bambu, tikar pengungsi |
| 4 | **Pendapa Sendang Jawa** | [pendapa_sendang_jawa.glb](file:///c:/Calon%20Arang/assets/stage2_3d/lingkungan/pendapa_sendang_jawa.glb) | 267 KB | Umpak batu + 4 saka guru + `AtapGroup` terpisah | Atap Joglo-Limasan genteng terakota hangat, Mustaka puncak, batur batu candi |
| 5 | **Meja Alkimia Posko** | [meja_alkimia_posko.glb](file:///c:/Calon%20Arang/assets/stage2_3d/lingkungan/meja_alkimia_posko.glb) | 412 KB | Properti *hero* Posko Tengah (`[E]` jeda Wabah `0%`) | Meja kayu jati, Lumpang & Alu, Kuali Usada berpendar hijau-emas, rak bambu herbal gantung, gulungan lontar |
| 6 | **Anglo Kemenyan Jawa** | [anglo_kemenyan_jawa.glb](file:///c:/Calon%20Arang/assets/stage2_3d/lingkungan/anglo_kemenyan_jawa.glb) | 63 KB | Properti ritual & penanda Gerbang Utara | Umpak batu berukir, mangkuk anglo terakota, bara kemenyan teluh ungu menyala |

### Skrip Produksi Blender & Integrasi Godot
- **Blender 5.3 — 2 Musuh Stage 2:** [29_bangun_musuh_stage2_ravenswatch.py](file:///c:/Calon%20Arang/tools/wira_blender_uji/29_bangun_musuh_stage2_ravenswatch.py) → pratinjau EEVEE [18a_pratinjau_musuh_stage2_blender.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/18a_pratinjau_musuh_stage2_blender.png)
- **Blender 5.3 — 4 Bangunan/Properti Posko:** [30_bangun_bangunan_posko_stage2_ravenswatch.py](file:///c:/Calon%20Arang/tools/wira_blender_uji/30_bangun_bangunan_posko_stage2_ravenswatch.py) → pratinjau EEVEE [18b_pratinjau_bangunan_posko_stage2_blender.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/18b_pratinjau_bangunan_posko_stage2_blender.png)
- **Builder Material & Loader GLB Stage 2:** [Stage02_ToonBuilder3D.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage02_ToonBuilder3D.gd) (`PALETTE_S2`, `apply_s2_character_materials`, `apply_s2_env_materials`, pemuat 6 GLB, pemetaan `AnimationPlayer`, pencarian `AtapGroup`)
- **Sinkronisasi Animasi & Tumbang 3D:** [Stage02_HutanSendang3D.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage02_HutanSendang3D.gd) (memutar 5 state NLA `rimbun` dan `murid` sesuai AI, ditambah rebah ke samping `rotation.z = PI * 0.48` + pantulan tanah saat `Tumbang`)
- **Generator Papan Audit Quality Gate:** [31_audit_quality_gate_stage2_tahap2.py](file:///c:/Calon%20Arang/tools/wira_blender_uji/31_audit_quality_gate_stage2_tahap2.py)

---

## 3. Catatan Revisi Visual Selama Audit

1. **Gunungan Gedek `tenda_pengungsi_jawa.glb`:**
   - *Temuan:* Pada ekspor pertama, penutup segitiga di bawah atap miring sempat memakai bentuk prismatik yang ujungnya sedikit menembus genteng.
   - *Revisi:* Diganti menjadi bidang segitiga gedek dengan titik sudut tepat di bawah garis kasau (`Tenda_GununganGedek`). Diverifikasi bersih 100% pada tangkapan `01` dan `06`.
2. **Animasi `Tumbang` Penjaga Rimbun & Murid Teluh:**
   - *Temuan:* Rotasi sumbu lokal Y pada tulang `Root` vertikal hanya memutar tubuh musuh di tempat alih-alih merebahkannya ke tanah.
   - *Revisi:* `_sync_dying_enemies()` di `Stage02_HutanSendang3D.gd` memadukan klip NLA `Tumbang` (tangan terbentang & inti mengecil) dengan kurva rebah menyamping `PI * 0.48` + sedikit pantulan mendarat. Diverifikasi rebah penuh di jalur bambu pada tangkapan [07_penjaga_rimbun_tumbang_glb.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/uji_stage2_3d/07_penjaga_rimbun_tumbang_glb.png).

---

## 4. Tabel Quality Gate Berbasis Bukti (Sebelum vs Sesudah)

Papan visual komparasi tersimpan di [18_audit_quality_gate_stage2_tahap2_glb_blender.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/18_audit_quality_gate_stage2_tahap2_glb_blender.png) (arsip bukti *Sebelum* di [sebelum_stage2_tahap2/](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/sebelum_stage2_tahap2/)).

| Gate | Tujuan | Parameter & Metode Uji | Bukti Sebelum (Tahap 1) | Bukti Sesudah (Tahap 2 GLB) | Kriteria Lulus | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :---: |
| **QG-1 Impor 6 GLB Blender** | Memastikan 6 GLB terimpor bersih ke Godot 4.7.2 | `Godot --headless --import --quit` | Belum ada aset di `assets/stage2_3d/` | `exit 0`, 6 `.glb` + `.import` aktif, `0` error | `0` error impor / resource hilang | **PASS** |
| **QG-2 Arsitektur Posko & Budaya Jawa** | Mengganti blokout Tenda, Pendapa, Meja Alkimia & Anglo ke model Jawa abad XI | Audit visual tangkapan `01`, `04`, `05`, `06` + pratinjau `18b` | Blok kotak & prisma polos ([01_posko_tengah_dan_sendang_hulu.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/sebelum_stage2_tahap2/01_posko_tengah_dan_sendang_hulu.png)) | Pendapa Joglo-Limasan, Tenda gedek rapi, Meja Alkimia & Anglo batu ([18_audit_quality_gate_stage2_tahap2_glb_blender.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/18_audit_quality_gate_stage2_tahap2_glb_blender.png)) | Siluet terbaca dari sudut `+40°`, bebas z-fighting/tembus atap | **PASS** |
| **QG-3 Siluet & NLA 2 Musuh Baru** | Membedakan siluet Penjaga Rimbun vs Murid Teluh dengan 5 klip NLA | Audit visual tangkapan `03`, `04` + pratinjau `18a` | Silinder & bola primitif ([03_labirin_bambu_penjaga_rimbun.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/sebelum_stage2_tahap2/03_labirin_bambu_penjaga_rimbun.png)) | Penjaga Rimbun bertanduk ranting + inti teluh; Murid Teluh bertudung kerucut + tongkat tanduk | Kontras jelas terhadap hutan bambu & sendang berkabut | **PASS** |
| **QG-4 State Tumbang Rebah 3D** | Musuh tumbang rebah di tanah lalu memudar (tidak lenyap seketika) | Tangkapan #7 (`--uji-stage2-3d`, frame 114) | Belum diverifikasi pada GLB | [07_penjaga_rimbun_tumbang_glb.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/uji_stage2_3d/07_penjaga_rimbun_tumbang_glb.png) (`dying=1`, rebah rata + toast menang + HP kosong) | Tubuh musuh rebah jelas + tetap kompatibel fade-out | **PASS** |
| **QG-5 AI Zona 360° & Tempur 4 Musuh** | Seluruh AI musuh & multi-gerbang tetap stabil setelah pasang GLB | `Godot --uji-stage2-ai360` | `south/west/east_aggro=true \| sisa_musuh=5 \| dying=3` | `UJI_STAGE2_AI360_LOLOS \| south_aggro=true \| west_aggro=true \| east_aggro=true \| sisa_musuh=5 \| dying=3`, `0` error/`0` leak | Semua 3 zona aggro aktif, `0` crash, `0` leak | **PASS** |
| **QG-6 Performa GPU RTX 3050** | Memastikan 6 GLB tidak menurunkan FPS | `Godot --disable-vsync -- --uji-profil-stage2` (`1280×720`, 294 sampel) | `8,81 ms` median (`114 FPS`), `9,52 ms` P95 (`105 FPS`) | **`8,33 ms` median (`120 FPS`)**, **`9,09 ms` P95 (`110 FPS`)** (**lebih cepat +6 FPS** karena batching mesh GLB), `0` error/`0` leak | Median `<= 16,67 ms` (`>= 60 FPS`) | **PASS** |
| **QG-7 Uji Main Manual Pemain (`[F5]`)** | Merasakan alur main nyata Stage 2 3D di editor Godot | Dimainkan langsung oleh pengguna via `[F5]` → Pilih Stage → Stage 2 | Belum diuji | Belum diuji | Pengguna menyetujui rasa visual & kontrol | **NOT TESTED** |

---

## 5. Pemisahan Fakta, Penilaian & Keputusan Pemilik

- **Fakta Terukur:** 6 GLB Blender 5.3 berhasil diekspor, diimpor bersih (`0` error), lolos uji AI 360° (`dying=3`, `0` leak), dan justru menaikkan performa RTX 3050 dari `114 FPS` menjadi **`120 FPS`** (`8,33 ms` median).
- **Penilaian Art Director:** Stage 2 3D kini menyamai mutu visual Stage 1 3D dan sepenuhnya lepas dari tampilan blokout prosedural; perbedaan atmosfer tiga bioma (*Hutan Selatan*, *Labirin Bambu Barat*, *Sendang Berkabut Utara-Timur*) terhadap *Posko Tengah* sudah terbaca dalam sekali lirik.
- **Keputusan Pemilik yang Dibutuhkan Berikutnya:** Menentukan apakah ingin **uji main manual Stage 2 3D dulu via `[F5]`**, langsung masuk **brainstorming denah Stage 3 3D (*Inti Desa Girah & Pedepokan*)**, atau **memoles *game feel* tempur 3D Mpu Bahula**.

---

## 6. Addendum Revisi Playtest: Perbaikan Render Sungai/Sendang Stage 2 3D & Perlambatan Wabah 50% Semua Stage

### A. Akar Masalah & Perbaikan Sungai + 2 Sendang Stage 2 3D
1. **Salah Nama Uniform Shader (`use_tex` & `unshaded_mode`):** Pada `Stage02_ToonBuilder3D.make_water_mat_s2()` sebelumnya, nama parameter yang dipakai tidak cocok dengan `toon_tinta.gdshader` (`use_texture` & `is_unshaded`), sehingga tekstur air `tex_sungai_air.png` tidak pernah terpasang dan air terlihat seperti poligon biru/ungu polos datar.
2. **Urutan Ketinggian Y di Bawah Jembatan:** `SungaiS2` (`y = 0,010`) sebelumnya lebih rendah dari `JalanHutan` (`y = 0,014`), menyebabkan jalur tanah menutup permukaan sungai tepat di bawah jembatan kayu Selatan.
3. **Solusi Terpasang:**
   - Shader air khusus bergaya lukis tangan *Ravenswatch* ([air_sendang_tinta.gdshader](file:///c:/Calon%20Arang/assets/uji_kamera_miring/air_sendang_tinta.gdshader), 100% `GL Compatibility`): memadukan 2 lapis arus `tex_sungai_air.png`, gradien kedalaman dangkal–dalam, kilau riak lembut, serta buih tepi organik yang otomatis terbuka mulus di muara pertemuan kolam–sungai.
   - Alur sungai diperhalus dengan kurva *Catmull-Rom*, UV mengikuti lekuk arus (`build_river_ribbon_uv_3d`), jaring cincin radial kolam (`build_sendang_pool_mesh_3d`), tepi lumut-tanah alami (`make_riverbank_mat_s2`), bunga teratai di Sendang Hulu, dan tiang pancang pada jembatan kayu.
   - Susunan ketinggian Y baru yang bersih: `JalanHutan (0,011)` < `JalanPosko (0,013)` < `TepiSungai (0,015)` < `TepiSendang (0,0155)` < `SungaiS2 (0,019)` < `KolamSendang (0,0205)` < `Jembatan Kayu (0,18–0,27)`.
   - Bukti komparasi visual: [18c_perbaikan_sungai_sendang_stage2.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/18c_perbaikan_sungai_sendang_stage2.png).

### B. Perlambatan Penyebaran Wabah 50% di Seluruh Stage (Stage 1–4)

| Stage / Berkas | Laju Lama (%/detik) | Laju Baru (-50%) | Perkiraan Durasi ke 100% (tanpa penalti/obat) |
| :--- | --: | --: | :--- |
| **Stage 1** ([Stage01_DesaGirah.gd](file:///c:/Calon%20Arang/scripts/stages/Stage01_DesaGirah.gd) & [GameManager.gd](file:///c:/Calon%20Arang/autoload/GameManager.gd)) | `0,1625%/dtk` | **`0,08125%/dtk`** | ~9,2 menit → **~18,5 menit** (mulai 10%) |
| **Stage 2** ([Stage02_HutanSendang.gd](file:///c:/Calon%20Arang/scripts/stages/Stage02_HutanSendang.gd)) | `0,40%/dtk` | **`0,20%/dtk`** | ~3,3 menit → **~6,7 menit** (mulai 20%) |
| **Stage 3** ([Stage03_PedepokanGirah.gd](file:///c:/Calon%20Arang/scripts/stages/Stage03_PedepokanGirah.gd)) | `0,58%/dtk` | **`0,29%/dtk`** | ~2,2 menit → **~4,3 menit** (mulai 25%) |
| **Stage 4** ([Stage04_AltarDurga.gd](file:///c:/Calon%20Arang/scripts/stages/Stage04_AltarDurga.gd)) | `0,75` / `0,75` / `0,90%/dtk` | **`0,375` / `0,375` / `0,45%/dtk`** | Lebih lega 2× lipat di Fase 1–3 (mulai 20%) |

### C. Verifikasi Ulang Otomatis Pasca-Revisi
- **Impor Shader & Skrip (`--headless --import --quit`):** `exit 0`, `0` error (`PASS`).
- **7 Tangkapan Stage 2 3D (`--uji-stage2-3d`):** Sungai mengalir beriak di bawah jembatan, muara Sendang Hulu & Sendang Berkabut mulus (`PASS`).
- **Profil GPU RTX 3050 (`--disable-vsync -- --uji-profil-stage2`, 287 sampel):** **`8,47 ms` median (`118 FPS`)**, `9,72 ms` P95 (`PASS`).
- **Regresi AI 360° Stage 2 (`--uji-stage2-ai360`) & Tempur Stage 1 3D (`--uji-tempur`):** Keduanya **`LOLOS`**, `0` error, `0` leak (`PASS`).

