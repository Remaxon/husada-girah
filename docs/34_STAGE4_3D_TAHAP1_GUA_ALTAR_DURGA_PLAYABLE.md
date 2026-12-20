# Laporan Produksi & Quality Gate — Stage 4 3D Tahap 1 (*Dalam Gua Altar Kuil Dewi Durga & Final Boss Calon Arang*)

- **Proyek:** Husada Girah (Calon Arang) — Godot 4.7.2 (`GL Compatibility`, NVIDIA RTX 3050 6GB Laptop GPU)
- **Tanggal:** 14 Desember 2026
- **Konsep Visual Terpilih:** **Opsi A — Kubah Gua Kawah Berlubang Langit (*Oculus Purnama*)**
- **Papan Audit Visual:** [22_audit_quality_gate_stage4_3d_tahap1.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/22_audit_quality_gate_stage4_3d_tahap1.png)

---

## 1. Fakta Implementasi & Berkas Baru / Diperbarui

### A. Sinyal, Audio, Denah & Perbaikan 2D Stage 4
- [EventBus.gd](file:///c:/Calon%20Arang/autoload/EventBus.gd): menambahkan sinyal `boss_penawar_beam_launched(from_pos: Vector2, to_pos: Vector2, broken_phase: int)` agar pelontaran Penawar Suci dari Posko Selatan langsung memicu meteor & gelombang kejut emas 3D.
- [Stage04_AltarDurga.gd](file:///c:/Calon%20Arang/scripts/stages/Stage04_AltarDurga.gd):
  - Menambahkan `get_layout_data()` (`cave_arena_poly`, `sanctuary_poly`, `cliff_polylines`, `pillar_conduits`, `braziers`, `boss_pos`, `durga_niche_pos`, `shrines`, `entrance_pos`).
  - Memperbarui Minimap (`GUA DURGA (BOSS · U↑)`) dengan warna ruang gua vulkanik gelap (Utara) vs posko lumut-emas (Selatan) serta garis batas tebing gua 360°.
  - Memperbaiki *bug* `EnemyShadow` Fase 1 yang sebelumnya tidak memiliki `danger_zone_max_y = 1105.0` sehingga terlalu lambat mengejar Mpu Bahula di arena selatan altar.
- [Stage04_AltarDurga.tscn](file:///c:/Calon%20Arang/scenes/stages/Stage04_AltarDurga.tscn): memasang `Stage01Audio.tscn` dan mengaktifkan `use_lontar_style = true` pada `GameHUD`, `AlchemyTableUI`, dan `LontarUsadaUI`.

### B. Aset & Dunia 3D Gua Altar Kuil Dewi Durga
- [Stage04_ToonBuilder3D.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage04_ToonBuilder3D.gd):
  - Dinding tebing basalt gua melingkar 360° (`build_cave_ring_cliffs_3d`) dengan *cutaway* rendah pada sisi Selatan/Tenggara agar sudut pandang kamera miring `+40° / 38° / FOV 28°` selalu lega, serta 2 lengkung tulang batu gua (`build_cave_arch_rib_3d`) dan sorot cahaya bulan *Oculus Purnama* (`build_oculus_moonbeam_3d`).
  - Kontinuitas arsitektur langsung dari Stage 3: Lorong Masuk sisi dalam Mulut Gua Kala Gandamayu di Selatan (`build_southern_cave_entrance_3d`), Relung Candi Batu + Arca Dewi Durga 4-lengan di Utara (`build_altar_durga_niche_3d`), 2 Relung Samping Barat & Timur (`build_side_shrine_3d`), Undakan Altar 2 tingkat (`build_altar_dais_3d`), dan Batas Lingkaran Mantra Suci Emas (`build_mantra_barrier_3d`).
  - Entitas & VFX Boss Fight 3D: Calon Arang + Kubah Perisai Teluh 3D + Kitab Lipyakara mengorbit (`build_calon_arang_boss_3d`), 2 Pilar Segel Kuil Durga (`build_pilar_segel_durga_3d`) + saluran energi, Mpu Bharada (`build_mpu_bharada_3d`), Lingkaran Penyalur Emas berpijar vertikal saat celah terbuka (`build_sacred_sanctuary_3d`), **Bunga Wijaya Kusuma** bersinar putih-emas (`build_herb_s4_3d`), **Bayangan Kabut 3D** (`build_bayangan_kabut_3d`), **HazardCircle 3D** (`build_hazard_circle_3d`), serta **Meteor & Sinar Emas Penawar Suci 3D** (`build_penawar_beam_3d`).
  - Kuota lampu dijaga ketat **tepat 6 `OmniLight3D`** (Relung Durga, Calon Arang, Pilar Barat, Pilar Timur, Lingkaran Penyalur, Meja Alkimia), sedangkan 8 Anglo Kemenyan memakai nyala *unshaded* tanpa biaya lampu tambahan.
- [Stage04_AltarDurga3D.tscn](file:///c:/Calon%20Arang/scenes/stages/Stage04_AltarDurga3D.tscn) & [Stage04_AltarDurga3D.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage04_AltarDurga3D.gd):
  - Memuat skrip melalui `const ... = preload(...)` + anotasi tipe eksplisit agar aman terhadap *live editor cache* Godot (0 *error* saat Godot Editor terbuka).
  - Mengintegrasikan penuh `Stage3D_HeroAnimFX.gd` (kombo 3×2 postur Mpu Bahula + jalan/sprint Wira + *camera shake*), sinkronisasi dinamis minion 3 fase (`Bayangan Kabut` → `Murid Teluh GLB 5 NLA` → `Roh Penjaga GLB 5 NLA`), proyektil 3D, `HazardCircle` 3D, pergeseran atmosfer gua Fase 1 → 2 → 3, serta 3 mode uji otomatis (`--uji-stage4-3d`, `--uji-stage4-boss`, `--uji-profil-stage4`).

### C. Integrasi Menu Utama, Stage 3 → Stage 4, & HUD Boss Ringkas
- [GameManager.gd](file:///c:/Calon%20Arang/autoload/GameManager.gd): `STAGE_SCENES[4]` mengarah ke `res://scenes/stages/Stage04_AltarDurga3D.tscn` (kini keempat Stage 1–4 resmi berjalan penuh dalam 3D Miring!).
- [MainMenu.gd](file:///c:/Calon%20Arang/scripts/ui/MainMenu.gd): lencana kartu Stage 4 diperbarui dari `BOSS PROTOTIPE` menjadi **`3D GUA DURGA`**.
- [GameHUD.gd](file:///c:/Calon%20Arang/scripts/ui/GameHUD.gd): menambahkan pil lipat ringkas `_boss_compact_pill` di kiri atas bawah kartu tokoh (`x=14, y=74`) yang menampilkan `[Fase 1/3 · Pilar 2/2 ▾] [Bharada]` dan otomatis berubah menyala emas **`[CELAH 25s! ▾]`** ketika kedua pilar runtuh, bebas tumpang tindih dengan *toast* tengah maupun Minimap.

---

## 2. Tabel Quality Gate Berbasis Bukti (Godot 4.7.2 · RTX 3050)

| Gate | Tujuan & Parameter Uji | Bukti Nyata (Log & Tangkapan Layar) | Kriteria Penerimaan | Status |
| :--- | :--- | :--- | :--- | :---: |
| **Import & Editor Safety** | `--headless --import` seluruh proyek | Exit code `0`, `0` error, `0` warning; `Stage04ToonBuilder3D` terdaftar rapi | 0 error parse/import | **PASS** |
| **QG-1 (Hero & Kombo)** | Wira berjalan & Mpu Bahula kombo 3 tahap (`--uji-stage4-boss`) | `QG1(wira=jalan)=true`, `hits=["tebaskiri_diam", "tebaskanan_diam", "tusuk_diam", "tebaskiri_diam"]` | Animasi & siklus kombo seragam dengan Stage 1–3 | **PASS** |
| **QG-2 (Minion Fase 1)** | Duel waktu-nyata Bayangan Kabut + fix `danger_zone_max_y` | `QG2(shadow=true hp=100 maxY=1105)=true` | Bayangan Kabut mengejar di zona altar & kalah dengan HP 100/100 | **PASS** |
| **QG-3 (2 Pilar → Celah 25s)** | Tebas Pilar Barat & Timur hingga `0 HP` | `QG3(vuln=true)=true`; tangkapan layar `03` & `04` (pil HUD emas `CELAH 25s!`, perisai retak emas, pilar cahaya Posko menyala) | Kedua pilar runtuh → `boss_is_vulnerable = true` | **PASS** |
| **QG-4 (Penawar 3D & Menang)** | Racik Penawar Fase 1 (`kayu_cendana + jahe_merah`) + lontar `[E]` + pecahkan Fase 2 & 3 | `QG4(brew=true p=2 beam=1)=true`, `QG5(haz=1 p3=true won=true)=true`; tangkapan layar `04` (meteor + ekor sinar emas 3D melesat) | Sinyal 3D aktif, fase lanjut 1→2→3, Stage 4 menang | **PASS** |
| **QG-5 (HazardCircle & Kebersihan 2D)** | Sinkronisasi `HazardCircle` 3D Fase 2 & nihil kebocoran node 2D | Tangkapan layar `05` (`⚠ KABUT 1.1s` di lantai gua + Murid Teluh GLB) & `06` (Roh Penjaga GLB + atmosfer Fase 3); `QuestPointer` 2D dimatikan bersih | 0 kebocoran visual 2D, 0 tumpang tindih HUD | **PASS** |
| **QG-6 (Performa GPU)** | `--disable-vsync -- --uji-profil-stage4` pada RTX 3050 | `samples=448`, **`med = 5,56 ms (180 FPS)`**, `p95 = 7,41 ms`, `fps_engine = 176` | Target `>= 90 FPS` (terlampaui 2× lipat!) | **PASS** |
| **Regresi Stage 3 & Menu** | `--uji-stage3-segel` & `--uji-menu-utama` | `UJI_STAGE3_SEGEL_LOLOS (rates=[100,75,50,30], gate_open=true)` & `MENU_UTAMA_UJI_LOLOS` (lencana `3D GUA DURGA` rapi) | 0 regresi pada Stage 3 & Menu Utama | **PASS** |

---

## 3. Celah Teridentifikasi & Rencana Tahap 2 (*Lock-In* GLB Blender)

Pada Tahap 1 ini, **alur permainan, arena Gua Oculus Purnama, 3 fase boss, VFX 3D, HUD Boss ringkas, serta performa 180 FPS sudah 100% *playable* dan lulus Quality Gate**. Namun **6 aset khusus Stage 4** berikut masih berupa bentuk prosedural (*blockout heroik*) yang siap ditingkatkan pada **Tahap 2 (*Lock-In* Model Blender 5.3 GLB)**:
1. `calon_arang_p1.glb` — Model & rig penuh **Calon Arang** (rambut terurai dramatis, kain ritual abad XI, pose melayang + 4 klip NLA: `Melayang`, `Rapal`, `Retak`, `Kalah`).
2. `mpu_bharada_p1.glb` — Model & rig **Mpu Bharada** (pandita sepuh berjubah putih-emas, sanggul jatamakuta, tongkat mantra + 2 klip NLA: `Diam`, `Restu`).
3. `pilar_segel_durga.glb` — Monolit **Pilar Segel Kuil Dewi Durga** berukir relief Kala/Durga khusus Stage 4 (membedakannya dari Batu Segel Stage 3).
4. `arca_dewi_durga_relung.glb` — Pahatan **Arca Dewi Durga Mahisasuramardini** bergaya Candi Singasari/Kahuripan + relung candi batu detail.
5. `herbal_wijaya_kusuma.glb` — Model kelopak melengkung **Bunga Wijaya Kusuma** (Herbal ke-40 legendaris) bergaya lukis tangan.
6. `bayangan_kabut_p1.glb` — Model & animasi **Bayangan Kabut** Fase 1 agar tidak lagi silinder tudung prosedural.
