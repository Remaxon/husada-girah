# Dokumen 28 — Menu Utama `[F5]`, Penyambungan Stage 1 3D Utama, Arsip 2D Lawas & Cetak Biru Terkunci Stage 2 3D ("Pulau Sendang di Tengah Rimba")

**Tanggal:** 13 Desember 2026  
**Status:** SELESAI & LOLOS QUALITY GATE — Tampilan **3D miring ala *Ravenswatch*** kini resmi menjadi tampilan utama **Husada Girah** sejak menekan tombol **`[F5]`** ([MainMenu.tscn](file:///c:/Calon%20Arang/scenes/ui/MainMenu.tscn) → [Stage01_DesaGirah3D.tscn](file:///c:/Calon%20Arang/scenes/stages/Stage01_DesaGirah3D.tscn)). Scene & aset pratinjau 2D lawas yang tidak dipakai sudah diarsipkan aman ke [arsip_2d_lawas](file:///c:/Calon%20Arang/arsip_2d_lawas/README_ARSIP_2D.md). Cetak biru **Stage 2 3D — Pilihan 3 ("Pulau Sendang di Tengah Rimba")** resmi dikunci oleh pemilik untuk tahap produksi berikutnya.  
**Bukti Visual Utama:**
- Papan Audit Quality Gate 6 Panel (Menu Utama, Pilih Stage, Panduan, Buku Lontar, Transisi Stage 1 3D, Menu Jeda): [16_audit_quality_gate_menu_utama_f5_dan_stage1_3d.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/16_audit_quality_gate_menu_utama_f5_dan_stage1_3d.png)
- Tangkapan Langsung Godot 4.7.2 (`uji_menu_utama/`):
  - `[F5]` Menu Utama Default: [01_menu_utama_default.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/uji_menu_utama/01_menu_utama_default.png)
  - Laci Pilih Stage 1–4 (`WorldRouteMapControl`): [02_menu_pilih_stage.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/uji_menu_utama/02_menu_pilih_stage.png)
  - Laci Panduan Singkat & Kode Warna Nama: [03_menu_panduan_singkat.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/uji_menu_utama/03_menu_panduan_singkat.png)
  - Buku Lontar Usada (`40/40` Herbal dari Menu Utama): [04_menu_buku_lontar.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/uji_menu_utama/04_menu_buku_lontar.png)
  - Transisi Masuk Stage 1 3D (`Stage01_DesaGirah3D.tscn`): [05_transisi_masuk_stage1_3d.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/uji_menu_utama/05_transisi_masuk_stage1_3d.png)
  - Menu Jeda `[Esc]` + Tombol Kembali ke Menu Utama: [06_menu_jeda_tombol_menu_utama.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/uji_menu_utama/06_menu_jeda_tombol_menu_utama.png)

---

## 1. Pemisahan Fakta, Penilaian & Keputusan Pemilik

- **Keputusan Pemilik (Terkunci):**
  1. **Tampilan 3D miring ala *Ravenswatch*** resmi dijadikan tampilan utama (`[F5]` → Menu Utama → Stage 1 3D).
  2. **Scene & aset pratinjau 2D lawas** diarsipkan aman (tidak lagi memenuhi struktur proyek utama).
  3. **Denah Peta Stage 2 (*Hutan Bambu & Sendang Hulu*)** dikunci memakai **Pilihan 3 ("Pulau Sendang di Tengah Rimba")** dengan target visual **3D miring ala *Ravenswatch*** yang serasi penuh dengan Stage 1 3D.
- **Perubahan Terukur yang Telah Dikerjakan (Fakta):**
  1. **Menu Utama Resmi 3D × Lontar** ([MainMenu.tscn](file:///c:/Calon%20Arang/scenes/ui/MainMenu.tscn), [MainMenu.gd](file:///c:/Calon%20Arang/scripts/ui/MainMenu.gd), [latar_menu_utama.png](file:///c:/Calon%20Arang/assets/stage1_3d/ui/latar_menu_utama.png)):
     - Menampilkan panorama 3D Dukuh Wates (Wira, Bahula, sumur, rumah Jawa, obor hangat + kunang-kunang lembut), kartu duo potret Wira & Bahula, dan 5 tombol utama (*Mulai Petualangan → Stage 1 3D*, *Pilih Stage 1–4*, *Buku Lontar Usada 40 Herbal*, *Panduan Singkat*, *Keluar*).
     - `GameManager.enter_main_menu()` menjeda penuh *Wabah Meter* dan membersihkan seluruh *modal lock* saat di Menu Utama.
  2. **Integrasi `[F5]` & `GameManager`** ([project.godot](file:///c:/Calon%20Arang/project.godot), [GameManager.gd](file:///c:/Calon%20Arang/autoload/GameManager.gd), [GameHUD.gd](file:///c:/Calon%20Arang/scripts/ui/GameHUD.gd)):
     - `run/main_scene = "res://scenes/ui/MainMenu.tscn"` di `project.godot`.
     - `GameManager.STAGE_SCENES[1] = "res://scenes/stages/Stage01_DesaGirah3D.tscn"` + fungsi `go_to_main_menu()`.
     - Tombol **Kembali ke Menu Utama** ditambahkan pada Menu Jeda (`[Esc]`), Menu Hamburger (`≡`), Layar Menang/Kalah, dan Epilog di `GameHUD.gd`.
  3. **Pengarsipan Aman 2D Lawas** ([README_ARSIP_2D.md](file:///c:/Calon%20Arang/arsip_2d_lawas/README_ARSIP_2D.md)):
     - Seluruh pratinjau 2D lawas (`scenes/preview/*`, `scripts/preview/*`, `scripts/stages/Stage01_Pratinjau*`, `assets/preview/sudut_girah/*`, `assets/preview/girah/wira.svg`, `bahula.svg`, dan `assets/assets_godot_individual/*`) dipindah aman ke `arsip_2d_lawas/` dengan `.gdignore` agar tidak diindeks editor Godot.
     - `Stage01_DesaGirah.tscn` tetap dipertahankan sebagai mesin simulasi tersembunyi (`$Simulasi2D`) di balik `Stage01_DesaGirah3D.tscn` (visual 2D-nya 100% dimatikan saat bermain), sedangkan `assets/stage01/girah/` tetap ada sementara untuk kompatibilitas Stage 2–4 hingga tahap migrasi 3D masing-masing selesai.
  4. **Verifikasi Otomatis Godot 4.7.2 (`GL Compatibility`, NVIDIA RTX 3050):**
     - `--headless --import --quit`: `exit 0`, `0` error, `0` broken resource setelah arsip 2D.
     - `[F5]` (`--uji-menu-utama`): `MENU_UTAMA_UJI_LOLOS | plague_paused=true | stage1=res://scenes/stages/Stage01_DesaGirah3D.tscn`, `exit 0`, `0` error.
     - `[F5]` Roundtrip (`--uji-menu-transisi` — `MainMenu → Stage01_DesaGirah3D → Pause → MainMenu`): `MENU_TRANSISI_ROUNDTRIP_LOLOS | plague_paused=true | stage_ended=true`, `exit 0`, `0` error, `0` leak.
     - Regresi Tempur (`--uji-tempur`): `UJI_TEMPUR_LOLOS | sisa_musuh=6`, `exit 0`; `PlayerBahula.gd`, `EnemyBoar.gd`, `EnemySnake.gd` utuh (`git status` kosong).

---

## 2. Tabel Quality Gate — Menu Utama `[F5]` & Arsip 2D (Berbasis Bukti)

| Gate | Tujuan | Kriteria Terima | Bukti | Status |
|---|---|---|---|---|
| **1. Impor Bersih Pasca-Arsip 2D** | Pengarsipan 2D lawas tidak memecah resource/scene aktif mana pun | `--headless --import --quit` lulus `0` error & `0` warning path hilang | Log impor Godot 4.7.2 (`exit 0`) & [README_ARSIP_2D.md](file:///c:/Calon%20Arang/arsip_2d_lawas/README_ARSIP_2D.md) | **PASS** |
| **2. Tampilan Menu Utama (`[F5]`)** | Menekan `[F5]` langsung membuka Menu Utama 3D × Lontar rapi | Panorama 3D jelas, 5 tombol terbaca, nol *tofu*, laci Pilih Stage/Panduan/Lontar buka-tutup mulus | [16_audit...png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/16_audit_quality_gate_menu_utama_f5_dan_stage1_3d.png) panel 1–4 | **PASS** |
| **3. Transisi Penuh `F5 → Stage 1 3D → Menu Utama`** | Alur bolak-balik mulus tanpa error/leak & Wabah berhenti di Menu Utama | `MENU_TRANSISI_ROUNDTRIP_LOLOS`, `plague_paused=true`, tombol Menu Utama tampil di Pause `[Esc]` | [16_audit...png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/16_audit_quality_gate_menu_utama_f5_dan_stage1_3d.png) panel 5–6 | **PASS** |
| **4. Regresi Tempur & Berkas Terlindungi** | Tempur & skrip Bahula/Babi/Ular tidak terdampak | `--uji-tempur` `exit 0` (`sisa_musuh=6`), `git status` skrip tempur kosong | Log `--uji-tempur` & `git status` | **PASS** |
| **5. Uji Klik `[F5]` Manual (Pemilik)** | Konfirmasi langsung menekan `[F5]` di Godot Editor & navigasi Menu Utama | Pemilik mencoba `[F5]`, buka Pilih Stage/Lontar, masuk Stage 1 3D, kembali via `[Esc]` | Siap diuji langsung dengan **`[F5]`** | **NOT TESTED** |

---

## 3. Cetak Biru Terkunci — Stage 2 3D: "Pulau Sendang di Tengah Rimba" (Pilihan 3)

Seluruh spesifikasi di bawah ini menjadi **acuan resmi produksi Stage 2 3D** (*Hutan Bambu & Sendang Hulu*) agar konsisten 100% dengan Stage 1 3D (`Azimut +40°, Elevasi 38°, FOV 28°`, skala `1 m = 44 px`, `GL Compatibility`, target `> 100 FPS` pada RTX 3050):

### 3.1 Struktur Denah (`3200 × 4220` Organik — Hub Tengah Asimetris)
- **Zona Aman Tengah-Agak-Selatan — Posko Pengungsi Sendang Hulu (`y ≈ 1900–2950`, dikelilingi pagar bambu + batas air alami di Tenggara):**
  - **5 Pengungsi Girah** (*Ki Taruna*, *Nyi Sekar*, *Pak Darma*, *Mbok Ranti*, *Ki Jaya* di Pendapa Sendang), **Meja Alkimia Posko** (`[E]` jeda Wabah `0%`), serta herbal aman posko.
  - **Landmark Alami:** **Kolam Sendang Hulu** (air toska jernih berkilau di sisi Tenggara Posko — menjadi hulu langsung dari sungai yang mengalir turun ke Stage 1!) sehingga orientasi di kamera 3D miring langsung terbaca tanpa kebingungan.
  - **Titik *Spawn* Awal Aman:** Tabib Wira & Mpu Bahula mulai **tepat di dalam Gerbang Selatan Posko** (baru tiba dari rimba Stage 1 & disambut pelita Posko → Tabib Wira aman sejak detik pertama).
- **3 Sayap Zona Berbahaya + 4 Jenis Musuh (Eskalasi 3 Tier Jelas):**
  1. **Gerbang Selatan Posko → Hutan Perbatasan Selatan (`Tier 1 — Alam Liar`, sambungan langsung Hutan Utara Stage 1):**
     - **Musuh:** **2× Babi Hutan Liar + 2× Ular Berbisa** (4 ekor, aset 3D sudah siap pakai dari Stage 1 3D!).
     - **Herbal Kunci:** Herbal pemanasan awal Stage 2 (`Lengkuas`, `Temu Kunci`, `Daun Kelor`, `Lada Hitam`) sehingga Hutan Selatan benar-benar penting secara taktis.
     - **Atmosfer:** Sisa sinar sore hangat Dukuh Wates + aliran sungai yang menyambung ke batas selatan.
  2. **Gerbang Barat Posko → Labirin Hutan Bambu Pekat (`Tier 2 — Rimba Terkutuk`):**
     - **Musuh:** **2× Penjaga Rimbun** (*Raksasa Akar Teluh*, HP `60`, ayunan cabang AoE dengan cincin *telegraph* jelas — model 3D baru bergaya *Ravenswatch*).
     - **Herbal Kunci:** `Brotowali`, `Bangle`, `Kayu Secang`, `Temu Ireng`.
     - **Atmosfer:** Kanopi bambu hijau-teal tinggi, lorong melingkar, batu berlumut, celah sinar miring.
  3. **Gerbang Utara-Timur Posko → Tepi Sendang Berkabut & Reruntuhan Hulu (`Tier 3 — Rembesan Teluh`):**
     - **Musuh:** **2× Murid Teluh Awal** (*Cantrik Girah*, HP `45`, proyektil kabut ungu jarak menengah — model 3D baru bergaya *Ravenswatch*).
     - **Herbal Kunci:** `Biji Pala`, `Kumis Kucing`, **`Biji Kecubung [! TOKSIK]`**, `Daun Saga`.
     - **Atmosfer:** Kolam berkabut ungu-toska, batu candi tua, anglo kemenyan pertama (*foreshadowing* Stage 3), terhubung lurus ke **Gapura Batu Utara → Stage 3 (Inti Desa Girah)**.
- **Jalan Lingkar Utara (Opsi Taktis):** Menghubungkan Sayap Barat (Bambu) ↔ Jalur Utara ↔ Sayap Timur (Sendang Berkabut) agar Mpu Bahula bisa memilih antara *main aman* (panen 1 sayap → cepat setor ke Posko di tengah) atau *ekspedisi melingkar* (sapu Barat lanjut Timur dalam satu putaran).

### 3.2 Penyesuaian Teknis Ringan yang Direncanakan Saat Membangun Stage 2 3D
1. **Zona Bahaya 360° pada Skrip AI Musuh (Tanpa Memengaruhi Stage 1!):** Menambahkan `@export var use_safe_zone_polygon_only: bool = false` pada `EnemyBoar.gd`, `EnemySnake.gd`, `EnemyPenjagaRimbun.gd`, dan `EnemyMuridTeluh.gd` (bawaan `false` sehingga Stage 1 100% identik; di Stage 2 disetel `true` agar pengejaran hanya berpatokan pada `not GameManager.is_position_in_safe_zone(...)` dan musuh Selatan tetap agresif di `y > posko_max_y`).
2. **Dukungan Multi-Gerbang Pengikut (`PlayerBahula` & `PlayerTabib`):** Menambahkan daftar `village_gate_waypoints: Array[Vector2]` opsional agar saat menyusul Tabib kembali ke Posko Tengah, Mpu Bahula memilih gerbang terdekat dari 3 gerbang Posko (Selatan / Barat / Utara-Timur).
3. **Aset 3D Baru Khusus Stage 2:**
   - 2 Model Musuh 3D beranimasi + state *Tumbang → Memudar*: **Penjaga Rimbun** & **Murid Teluh Awal** (plus efek proyektil kabut ungu 3D).
   - Arsitektur & Properti 3D Stage 2: **Tenda Pengungsi**, **Pendapa Sendang**, **Pagar & Gerbang Bambu**, **Meja Alkimia Posko 3D**, **Kolam Sendang Hulu & Sendang Berkabut**, **Reruntuhan Batu Lumut & Anglo Kemenyan**, serta **model 3D 20+ Herbal Stage 2**.
