# Dokumen 27 — Poles Tahap 3D: Nama Entitas Berbasis Warna Tanpa Kotak, Bilah HP 2D Musuh Tajam, dan HUD Minimalis dengan Menu Lipat

**Tanggal:** 13 Desember 2026  
**Status:** SELESAI & LOLOS QUALITY GATE POLES 3D — Seluruh rencana yang disetujui pemilik pada `implementation_plan.md` telah diterapkan penuh pada Stage 1 3D ([Stage01_DesaGirah3D.tscn](file:///c:/Calon%20Arang/scenes/stages/Stage01_DesaGirah3D.tscn), [Stage01_DesaGirah3D.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage01_DesaGirah3D.gd), dan [GameHUD.gd](file:///c:/Calon%20Arang/scripts/ui/GameHUD.gd)) serta lulus seluruh uji otomatis di Godot 4.7.2 (`GL Compatibility`, NVIDIA RTX 3050). `project.godot`, mekanisme serang Mpu Bahula ([PlayerBahula.gd](file:///c:/Calon%20Arang/scripts/entities/PlayerBahula.gd)), dan logika musuh ([EnemyBoar.gd](file:///c:/Calon%20Arang/scripts/entities/EnemyBoar.gd), [EnemySnake.gd](file:///c:/Calon%20Arang/scripts/entities/EnemySnake.gd)) tetap **100% utuh**.  
**Bukti Visual Utama:**
- Papan Audit Quality Gate Poles 3D (6 Panel Sebelum vs Sesudah): [15_audit_quality_gate_poles3d_hud_nama_hpbar.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/15_audit_quality_gate_poles3d_hud_nama_hpbar.png)
- Arsip Bukti Sebelum (`sebelum_poles_3d/`):
  - Desa (kotak nama, teks status & HUD penuh teks): [01_desa_hud_dan_nama_sebelum.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/sebelum_poles_3d/01_desa_hud_dan_nama_sebelum.png)
  - Hutan & Babi Hutan (bilah HP 3D kecil): [02_hutan_musuh_sebelum.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/sebelum_poles_3d/02_hutan_musuh_sebelum.png) dan [03_babi_hpbar_sebelum.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/sebelum_poles_3d/03_babi_hpbar_sebelum.png)
- Tangkapan Langsung Godot 4.7.2 (`sesudah_poles_3d/`):
  - Desa — Nama Warna Tanpa Kotak & HUD Minimalis: [01_desa_hud_minimalis_dan_warna_nama.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/sesudah_poles_3d/01_desa_hud_minimalis_dan_warna_nama.png)
  - Hutan & Tempur — Nama Merah Musuh & Bilah HP 2D Tajam (+ Jejak Kuning): [02_hutan_musuh_hpbar_2d.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/sesudah_poles_3d/02_hutan_musuh_hpbar_2d.png)
  - Menu Hamburger (`≡`) Terbuka — Panduan Kontrol & Setelan Kamera 3D: [03_menu_hamburger_terbuka.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/sesudah_poles_3d/03_menu_hamburger_terbuka.png)
  - Laci Catatan & Pesan Terbuka — Diagnosis Pasien & Riwayat Pesan: [04_laci_catatan_diagnosis_terbuka.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/sesudah_poles_3d/04_laci_catatan_diagnosis_terbuka.png)
  - Mode Layar Lega — Minimap Dilipat 1 Klik: [05_minimap_dilipat_layar_lega.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/sesudah_poles_3d/05_minimap_dilipat_layar_lega.png)

---

## 1. Pemisahan Fakta, Penilaian, Usulan & Keputusan Pemilik

- **Keputusan Pemilik (Disetujui via `implementation_plan.md`):**
  1. Menghilangkan kotak latar gelap dan teks status (`[AKTIF]`, `[MENGIKUTI · Tab]`, `[SAKIT — Tekan E]`, dll.) pada papan nama dunia, diganti **nama saja** dengan **kode warna semantik** tajam.
  2. Memastikan **bilah HP (*hit point bar*) di atas kepala musuh** tampil bersih tanpa angka dan selalu jelas terlihat baik di zoom dekat maupun zoom-out jauh.
  3. Menyederhanakan **HUD** agar minim teks permanen, memindahkan info tambahan/kontrol/catatan/pesan ke **laci lipat (*expandable* & *hamburger menu*)** di pojok kanan atas, serta menyediakan tombol lipat 1 klik untuk Minimap.
- **Perubahan Terukur yang Diterapkan (Fakta):**
  1. **Nama Entitas Tanpa Kotak Berbasis Warna** ([Stage01_DesaGirah3D.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage01_DesaGirah3D.gd)):
     - `_create_nameplate()` diubah dari `PanelContainer` berkotak menjadi `Label` melayang (`SystemFont` Semibold, `outline_size = 5` gelap + bayangan lembut `shadow_offset = (0, 2)`) agar tetap tajam di zoom-out `12% × 1,38` tanpa menutupi latar.
     - Skema warna semantik yang diterapkan:
       - Karakter aktif dimainkan (`Tabib Wira` / `Mpu Bahula`): **Hijau Zamrud Terang (`#7CFF9E`)**
       - Sekutu / pendamping (tidak aktif): **Biru Langit Cerah (`#75C8FF`)**
       - Warga sehat / sudah sembuh: **Putih Gading Hangat (`#F7F2E4`)**
       - Warga sakit (belum diperiksa): **Ungu Wabah (`#EA8CFF`)**
       - Warga sakit (sudah diperiksa / siap diobati): **Kuning Emas (`#FFE15A`)**
       - Musuh (`Babi Hutan` / `Ular Berbisa`): **Merah Terang (`#FF6363`)** *(berkedip `#FF9E44` saat Babi Hutan ancang-ancang seruduk)*
       - Herbal siap panen: **Hijau Muda (`#C9F7A8`)** *(Ungu `#E678FF` untuk Kecubung toksik; redup `alpha 0,42` saat tumbuh ulang)*
  2. **Bilah HP 2D Tajam di Atas Kepala Musuh** ([Stage01_DesaGirah3D.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage01_DesaGirah3D.gd)):
     - Bilah 3D lama (`hp_bar` mesh kecil yang mengecil saat zoom-out) disembunyikan dan diganti proyeksi 2D tajam (`_create_enemy_hp_bar_2d()` & `_place_enemy_hp_bar_2d()`) tepat di bawah nama merah musuh (`68×8 px` untuk Babi Hutan, `56×7 px` untuk Ular Berbisa).
     - Dilengkapi latar gelap, bingkai perunggu, isi merah, **jejak kuning kerusakan tertunda (*delayed damage trail*)**, kilat putih saat kena tebas, penjaga area agar tidak pernah menembus Minimap/HUD atas, serta memudar halus dan dibersihkan via `queue_free()` saat musuh selesai tumbang (`Tumbang → Dissolve`).
  3. **HUD Minimalis & Menu Lipat** ([GameHUD.gd](file:///c:/Calon%20Arang/scripts/ui/GameHUD.gd) & [Stage01_DesaGirah3D.tscn](file:///c:/Calon%20Arang/scenes/stages/Stage01_DesaGirah3D.tscn)):
     - **Kiri Atas (`254×62 px`)**: hanya potret, nama tokoh, tombol `[Tab]`, dan bilah HP Bahula (menghapus baris teks kontrol, sprint, & kantong permanen).
     - **Tengah Atas (`304×46 px`)**: hanya bilah Wabah & progres `Warga 0/4`. Bar teks kamera 3D permanen (`OverlayKamera3D/PanelHint`) disembunyikan bawaan dan diubah menjadi pil notifikasi 2,2 detik hanya saat tombol kamera `[F1–F8]` ditekan.
     - **Kanan Atas**: skor ringkas (`★ 0`) + 3 tombol ikon tanpa karakter emoji warna (memakai SVG bawaan `buku.svg`, `utara.svg`, dan glif `≡` sehingga nol kotak *tofu* di Windows):
       - **Laci Catatan & Pesan (`buku.svg`, default tertutup)**: memuat catatan diagnosis pasien aktif + riwayat pesan terakhir; tampil lencana angka pasien terdiagnosa / indikator pesan baru.
       - **Tombol Minimap (`utara.svg`, default terbuka ringkas)**: melipat atau membuka Minimap 1 klik; posisi laci otomatis menyesuaikan (`offset_right = -172` saat Minimap terbuka, `-12` saat dilipat) sehingga nol tumpang-tindih.
       - **Menu Hamburger (`≡`, default tertutup)**: berisi `Kantong Herbal [I]`, sub-menu lipat `Panduan Kontrol`, sub-menu lipat `Kamera 3D` (tombol langsung jarak `12%/15%/18%`, `WASD Ikuti Jalan/Layar [F7]`, `Persp/Ortho [F4]`, `Garis Tinta [F8]` yang terhubung langsung ke `Stage01_DesaGirah3D.gd`), dan `Jeda [Esc]`.
     - **Toast Ringkas 4,2 Detik**: mengganti kotak pesan `283×245 px` lama; otomatis memakai elipsis rapi + tombol `Detail`, dan langsung sembunyi saat pemain membuka laci kanan agar tidak bertabrakan.
     - **Dock Bawah Tengah Mengambang**: mengganti bilah penuh `1256 px` menjadi dock terpusat berisi tombol `[L]`, `[R]`, deret ikon herbal ringkas, dan 3 botol ramuan visual.
  4. **Hasil Pengujian Terukur (Godot 4.7.2, NVIDIA RTX 3050, `1280×720`)**:
     - **Uji 5 Skenario Visual (`--uji-poles-3d-sesudah`)**: seluruh 5 tangkapan terverifikasi bersih tanpa tumpang-tindih, tanpa teks terpotong, dan tanpa kotak nama.
     - **Uji Tempur (`--uji-tempur`)**: **`UJI_TEMPUR_LOLOS | sisa_musuh=6`**, `exit 0`, `0` error, `0` memory leak.
     - **Profil Performa (`--uji-profil-stage3d`, `--disable-vsync`, 360 sampel)**: **`6,94 ms` median (`144 FPS`)**, **`7,58 ms` P95 (`132 FPS`)** — lebih ringan dibandingkan Poles 3C (`7,41 ms` / `135 FPS`), `0` error, `0` leak.
     - **Keutuhan Berkas Terlindungi**: `git status --short project.godot scripts/entities/PlayerBahula.gd scripts/entities/EnemyBoar.gd scripts/entities/EnemySnake.gd` kosong.
- **Penilaian Art Director:**
  - Penghapusan kotak papan nama & teks status membuat dunia Stage 1 3D langsung terasa jauh lebih bersih, tenang, dan "mahal" ala *Ravenswatch*/*Hades*: mata pemain langsung menangkap peran setiap tokoh dari warna saja dalam sepersekian detik.
  - Ruang pandang layar meningkat drastis (terutama saat Minimap dilipat hingga ~90% layar bebas), namun pemain baru tidak kehilangan panduan apa pun karena seluruh detail tersimpan rapi di balik 3 tombol ikon kanan atas.
- **Usulan (Menunggu Keputusan Pemilik):**
  - Lakukan uji main manual singkat via `F6` di [Stage01_DesaGirah3D.tscn](file:///c:/Calon%20Arang/scenes/stages/Stage01_DesaGirah3D.tscn) untuk merasakan langsung nama warna, bilah HP 2D musuh, dan menu lipat sebelum memutuskan apakah Stage 1 3D sudah siap disambungkan ke tombol `[F5]` / Menu Utama.

---

## 2. Tabel Quality Gate Poles 3D (Berbasis Bukti)

| Gate | Tujuan | Kriteria Terima | Bukti Sebelum (`sebelum_poles_3d/`) | Bukti Sesudah (`sesudah_poles_3d/`) | Status | Catatan |
|---|---|---|---|---|---|---|
| **1. Nama Warna Tanpa Kotak & Tanpa Teks Status** | Menghapus kotak gelap & teks status, membedakan peran hanya lewat warna tajam | 5 warna semantik (Hijau/Biru/Putih/Ungu/Kuning) + Merah musuh terbaca jelas di zoom-out `12% × 1,38`, tanpa `PanelContainer` | `01_desa_hud_dan_nama_sebelum.png` (kotak gelap + `[AKTIF]`, `[SAKIT — Tekan E]`) | `01_desa_hud_minimalis_dan_warna_nama.png` (Wira hijau, Bahula biru, Mbok Sari kuning, Pak Kartono putih, Nyi Warni ungu — nol kotak) | **PASS** | Terverifikasi juga pada papan [15_audit...png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/15_audit_quality_gate_poles3d_hud_nama_hpbar.png) |
| **2. Bilah HP 2D Tajam di Atas Kepala Musuh** | HP bar musuh jelas di segala zoom, tanpa angka, plus jejak kerusakan & pudar saat tumbang | Bilah 2D merah + jejak kuning tepat di bawah nama merah musuh, tidak menabrak Minimap/HUD, `0` leak saat mati | `02_hutan_musuh_sebelum.png` & `03_babi_hpbar_sebelum.png` (quad 3D kecil) | `02_hutan_musuh_hpbar_2d.png` (nama `Babi Hutan` merah + bar tajam + jejak kuning terlihat jelas) | **PASS** | Terjaga aman saat zoom-out desa (`01`) maupun tempur hutan (`02`) |
| **3. HUD Minimalis & Menu Lipat (`≡` / Catatan / Peta)** | Mengurangi teks permanen secara drastis & menyediakan laci lipat bebas tabrakan | Kartu kiri ringkas, bar kamera permanen hilang, dock tengah ringkas, 3 tombol ikon kanan atas buka/tutup rapi tanpa *tofu* & tanpa tumpang-tindih | `01_desa_hud_dan_nama_sebelum.png` (kotak pesan 245 px, catatan permanen, bar kamera, bar bawah 1256 px) | `01`, `03_menu_hamburger_terbuka.png`, `04_laci_catatan_diagnosis_terbuka.png`, `05_minimap_dilipat_layar_lega.png` | **PASS** | Seluruh kontrol & kamera 3D langsung aktif dari Menu `≡` |
| **4. Stabilitas Tempur & Keutuhan Berkas Terlindungi** | Nol crash/error saat tempur; `project.godot` & skrip Bahula/Musuh tidak tersentuh | `--uji-tempur` lulus `exit 0`, `0` error, `0` leak; `git status` berkas terlindungi kosong | Lulus Dok 26 | `UJI_TEMPUR_LOLOS \| sisa_musuh=6` (`exit 0`, `0` error, `0` leak); `git status` kosong | **PASS** | Kompatibilitas sinyal Stage 1–4 tetap terjaga |
| **5. Performa RTX 3050 (`1280×720`, VSync Off)** | Tetap jauh di atas `60 FPS` (`≤ 16,67 ms`) | Median `< 10 ms`, P95 `< 14 ms`, `0` error/`0` leak | `7,41 ms` median (`135 FPS`), `8,33 ms` P95 (Dok 26) | **`6,94 ms` median (`144 FPS`)**, **`7,58 ms` P95 (`132 FPS`)** | **PASS** | Lebih ringan dibanding Poles 3C (`>2,2×` target 60 FPS) |
| **6. Uji Main Manual (Pemilik)** | Konfirmasi kenyamanan mata terhadap warna nama, bilah HP musuh, & menu lipat saat bermain langsung | Pemilik menguji langsung via `F6` (ganti `[Tab]`, periksa `[E]`, tebas musuh, buka/lipat `≡`/Catatan/Peta) | — | Siap diuji via `F6` pada [Stage01_DesaGirah3D.tscn](file:///c:/Calon%20Arang/scenes/stages/Stage01_DesaGirah3D.tscn) | **NOT TESTED** | Menunggu umpan balik langsung dari pemilik |

---

## 3. Daftar Berkas yang Dibuat / Diubah

- Diubah: [Stage01_DesaGirah3D.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage01_DesaGirah3D.gd) — nama warna tanpa kotak, bilah HP 2D musuh, toast kamera sementara, pengontrol kamera publik untuk HUD, dan mode uji `--uji-poles-3d-sesudah`.
- Diubah: [Stage01_DesaGirah3D.tscn](file:///c:/Calon%20Arang/scenes/stages/Stage01_DesaGirah3D.tscn) — menyembunyikan `OverlayKamera3D/PanelHint` secara bawaan dan merampingkannya menjadi toast sementara.
- Diubah: [GameHUD.gd](file:///c:/Calon%20Arang/scripts/ui/GameHUD.gd) — HUD minimalis Lontar, 3 laci lipat (`Catatan & Pesan`, `Minimap`, `Menu Hamburger ≡` dengan sub-bagian lipat `Panduan Kontrol` & `Kamera 3D`), toast auto-fade, dan dock bawah tengah ringkas.
- Baru: [24_audit_quality_gate_poles3d.py](file:///c:/Calon%20Arang/tools/wira_blender_uji/24_audit_quality_gate_poles3d.py) — penyusun papan perbandingan Quality Gate 6 panel.
- Baru: [15_audit_quality_gate_poles3d_hud_nama_hpbar.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/15_audit_quality_gate_poles3d_hud_nama_hpbar.png) — papan audit visual sebelum vs sesudah.
- Baru: Dokumen ini ([27_POLES_3D_NAMA_WARNA_HPBAR_DAN_HUD_MINIMALIS.md](file:///c:/Calon%20Arang/docs/27_POLES_3D_NAMA_WARNA_HPBAR_DAN_HUD_MINIMALIS.md)).
