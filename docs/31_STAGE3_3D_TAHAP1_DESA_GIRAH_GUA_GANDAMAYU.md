# Dokumen 31 — Stage 3 3D Tahap 1: Inti Desa Girah, Pedepokan Batu & Ngarai Mulut Gua Kala Gandamayu

> **Status:** SELESAI & LOLOS SELURUH QUALITY GATE OTOMATIS (Menunggu Uji Main Manual `[F5]` & Keputusan Tahap 2 GLB Blender)  
> **Tanggal:** 14 Desember 2026  
> **Penerus dari:** [docs/30_STAGE2_3D_TAHAP2_LOCKIN_GLB_BLENDER.md](file:///c:/Calon%20Arang/docs/30_STAGE2_3D_TAHAP2_LOCKIN_GLB_BLENDER.md)  
> **Denah Terkunci:** **Opsi B — 3 Babak Mengalir** (*Inti Desa Girah → Pelataran Batu Pedepokan → Ngarai Tebing Vulkanik & Mulut Gua Kala Gandamayu* sebagai transisi menuju **Stage 4: Gua Altar Kuil Durga** di dalam gua).

---

## 1. Ringkasan Arsitektur Stage 3 3D (Opsi B)

Stage 3 kini resmi hadir dalam tampilan **3D miring ala *Ravenswatch*** (`Azimut +40°, Elevasi 38°, FOV 28°`) dan terhubung langsung dari **Menu Utama (`[F5]` → Pilih Stage → Stage 3 `[3D GUA GANDAMAYU]`)** maupun **Gerbang Utara Stage 2 3D**:

1. **Babak 1 — Selatan (`y = 2480..4050`): Inti Desa Girah (Zona Aman Senja):**
   - Lantai tanah dusun senja hangat-redup, 6 rumah warga Jawa ber-`AtapGroup`, **Pendapa Rahasia Ratna Manggali** (`pendapa_sendang_jawa.glb`) + NPC **Ratna Manggali 3D**, **Meja Alkimia Posko** (`meja_alkimia_posko.glb`, jeda Wabah `0%`), 6 pasien warga beranimasi GLB (*Mbah Karto, Nyi Laksmi, Ki Suro, Mbok Darmi, Ki Wiro, Nyi Endang*), serta 10 herbal aman.
   - Dibatasi **Tembok Batu Candi Melengkung** + **Gerbang Utama Pedepokan** (`y = 2460`) berkabut ungu.
2. **Babak 2 — Tengah (`y = 1150..2460`): Pelataran Batu Pedepokan Calon Arang (Bukan Hutan Lagi!):**
   - Hamparan tanah batu vulkanik gelap berpadu jalan ubin batu candi lebar & pelataran bundar altar ritual, pepohonan senja meredup (`pohon_tropis_jawa.glb` berpalet senja), reruntuhan candi, dan Anglo Kemenyan.
   - **Sayap Barat:** **Batu Segel 1** + **Murid Teluh Barat** (GLB 5 klip NLA) + herbal `Daun Bidara`, `Temu Putih`, `Pasak Bumi`.
   - **Sayap Timur:** **Batu Segel 3** + **Murid Teluh Timur** (GLB 5 klip NLA) + herbal `Bunga Kenanga`, `Kulit Pule`, `Kayu Cendana`.
3. **Babak 3 — Utara (`y = 180..1150`): Ngarai Tebing Batu & Mulut Gua Kala Gandamayu:**
   - **Dinding Tebing Ngarai Vulkanik** menyempit ke utara lengkap dengan kolisi fisik (`RavineCliffCollision` pada `Stage03_PedepokanGirah.tscn`) — sisi Barat menjulang dramatis, sisi Timur berundak lebih rendah agar tidak pernah menghalangi kamera miring `+40°`.
   - **Batu Segel 2 (Ngarai Mulut Gua)** + **2× Roh Penjaga Lipyakara** dengan **balok jalur telegraph *charge* lurus kuning 3D** + animasi *Tumbang → Memudar*.
   - **3 Saluran Garis Rune Lantai** mengalir dari masing-masing Batu Segel menuju **Mulut Gua Kala Gandamayu (`NorthGate`)** — berubah hidup dari **ungu berdenyut → emas-hijau** saat segel padam!
   - **Mulut Gua Kala Gandamayu** (terinspirasi **Goa Selomangleng Kediri**, abad XI era Kahuripan): pahatan kepala Kala bermata bara ambar & bertaring di ambang gua, rongga gua gelap berpendar bara merah-ungu di kedalaman, diapit 2 Anglo Kemenyan, serta tirai segel ungu yang terbuka menjadi pendar emas saat `6/6` warga pulih & `3/3` Batu Segel padam.

---

## 2. Daftar Berkas Baru & Dimodifikasi

- **[NEW]** [Stage03_ToonBuilder3D.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage03_ToonBuilder3D.gd) — pembangun Mulut Gua Kala, Tebing Ngarai Vulkanik, Tembok & Gerbang Candi, 3 Batu Segel interaktif, Ratna Manggali 3D, Roh Penjaga + balok telegraph kuning 3D, retakan bara zig-zag, saluran rune lantai, & pohon senja GLB.
- **[NEW]** [Stage03_PedepokanGirah3D.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage03_PedepokanGirah3D.gd) & [Stage03_PedepokanGirah3D.tscn](file:///c:/Calon%20Arang/scenes/stages/Stage03_PedepokanGirah3D.tscn) — pengontrol penuh Stage 3 3D, pencahayaan senja kelam (`<= 6` `OmniLight3D`), nameplate warna tanpa kotak, bilah HP 2D musuh & segel, animasi *Tumbang → Memudar*, serta 3 hook uji otomatis (`--uji-stage3-3d`, `--uji-stage3-segel`, `--uji-profil-stage3`).
- **[MODIFY]** [Stage03_PedepokanGirah.gd](file:///c:/Calon%20Arang/scripts/stages/Stage03_PedepokanGirah.gd) & [Stage03_PedepokanGirah.tscn](file:///c:/Calon%20Arang/scenes/stages/Stage03_PedepokanGirah.tscn) — `get_layout_data()` terpadu Opsi B, `RavineCliffCollision`, dan teks papan/gerbang Mulut Gua Gandamayu menuju Stage 4.
- **[MODIFY]** [EnemyRohLipyakara.gd](file:///c:/Calon%20Arang/scripts/entities/EnemyRohLipyakara.gd) — dukungan `use_safe_zone_polygon_only` dan helper `get_state()` / `get_charge_dir()`.
- **[MODIFY]** [GameHUD.gd](file:///c:/Calon%20Arang/scripts/ui/GameHUD.gd) — bilah horizontal panjang `SEGEL LIPYAKARA` dilipat secara default menjadi pil ringkas **`[Segel 0/3 ▾] [Ratna]`** tepat di bawah bar Wabah (klik untuk membuka detail & tombol simulasi), ditambah penyesuaian 1 kalimat dialog Ratna menuju **Mulut Gua Kala Gandamayu**.
- **[MODIFY]** [GameManager.gd](file:///c:/Calon%20Arang/autoload/GameManager.gd), [MainMenu.gd](file:///c:/Calon%20Arang/scripts/ui/MainMenu.gd), & [herbs.json](file:///c:/Calon%20Arang/data/herbs.json) — menyambung `STAGE_SCENES[3]` → `Stage03_PedepokanGirah3D.tscn`, kartu `[3D GUA GANDAMAYU]`, serta memperbarui 6 `location_label` herbal Stage 3.

---

## 3. Tabel Quality Gate Berbasis Bukti (Stage 3 3D Tahap 1)

Papan audit visual 6 zona tersimpan di [19_audit_quality_gate_stage3_3d_desa_girah_gua.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/19_audit_quality_gate_stage3_3d_desa_girah_gua.png).

| Gate | Tujuan | Parameter & Metode Uji | Bukti Terukur | Kriteria Lulus | Status |
| :--- | :--- | :--- | :--- | :--- | :---: |
| **QG-1 Impor & Kelas Baru** | Memastikan `Stage03ToonBuilder3D` & scene baru bersih | `Godot --headless --import --quit` | `exit 0`, `Stage03ToonBuilder3D` terdaftar, `0` error | `0` error impor | **PASS** |
| **QG-2 6 Zona Visual Opsi B & Mulut Gua Kala** | Memastikan 3 babak (Desa → Pedepokan → Ngarai Mulut Gua) terbaca tajam & bebas oklusi kamera | `Godot --uji-stage3-3d` (6 tangkapan `01`–`06` diaudit visual) | `patients=6 seals=3 herbs=19 enemies=4`; HUD `[Segel 0/3 ▾] [Ratna]` ringkas; Mulut Gua Kala utuh tanpa terpotong | Semua 3 babak & Mulut Gua Kala jelas terbaca | **PASS** |
| **QG-3 Mekanik 3 Batu Segel, Roh Telegraph & Tumbang** | Verifikasi penurunan laju wabah 3 segel, telegraph kuning Roh Penjaga, kematian 4 musuh, & terbukanya Mulut Gua | `Godot --uji-stage3-segel` | `UJI_STAGE3_SEGEL_LOLOS \| rates=[100, 75, 50, 30] \| roh_telegraph=true \| gate_open=true \| dying=4`, `0` error/`0` leak | Semua 4 syarat lulus tanpa freed-object error | **PASS** |
| **QG-4 Performa GPU RTX 3050** | Memastikan Stage 3 3D stabil `>= 60 FPS` | `Godot --disable-vsync -- --uji-profil-stage3` (`1280×720`, 240 sampel) | **`10,42 ms` median (`96 FPS`)**, **`14,29 ms` P95 (`70 FPS`)**, `0` error/`0` leak | Median `<= 16,67 ms` (`>= 60 FPS`) | **PASS** |
| **QG-5 Regresi Stage 1 & Stage 2 3D** | Memastikan perubahan HUD & `GameManager` tidak merusak Stage 1–2 | `--uji-tempur` (S1) & `--uji-stage2-ai360` (S2) | S1 `LOLOS (sisa_musuh=6)`, S2 `LOLOS (south/west/east_aggro=true \| dying=3)` | Keduanya `LOLOS` tanpa error | **PASS** |
| **QG-6 Uji Main Manual (`[F5]`)** | Merasakan langsung alur main Stage 3 3D & transisi Mulut Gua | Dimainkan langsung pengguna via `[F5]` → Pilih Stage → Stage 3 | Belum diuji | Pengguna menyetujui rasa visual & mekanik | **NOT TESTED** |

---

## 4. Catatan Rencana Tahap 2 (*Lock-In* 6 GLB Blender Stage 3)

Setelah Anda uji main Tahap 1 ini, **Tahap 2** akan mengganti blokout khas Stage 3 dengan 6 model Blender 5.3 GLB penuh bergaya *Ravenswatch* (seperti Stage 2 Tahap 2):
1. `roh_lipyakara_p1.glb` (ber-rig 8 tulang, 5 klip NLA: `Diam`, `Jalan`, `Ancang`, `Terjang`, `Tumbang`),
2. `ratna_manggali_p1.glb` (NPC 3D ber-rig elegan dengan animasi `Diam` & `Sapa`),
3. `batu_segel_lipyakara.glb` (monolit batu candi berukir aksara Kawi + kristal segel),
4. `mulut_gua_kala_gandamayu.glb` (pahatan kepala Kala abad XI ala *Goa Selomangleng* + lengkung tebing batu detail),
5. `tebing_gua_vulkanik.glb` (tebing ngarai & stalagmit organik pahatan tangan),
6. `pohon_kamboja_senja.glb` (pohon kamboja meranggas khas pedepokan & setra Jawa).
