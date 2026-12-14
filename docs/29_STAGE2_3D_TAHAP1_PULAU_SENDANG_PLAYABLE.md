# Dokumen 29 — Stage 2 3D Tahap 1: Denah "Pulau Sendang di Tengah Rimba", AI Zona 360° & Multi-Gerbang, dan Dunia 3D Playable

**Tanggal:** 14 Desember 2026  
**Status:** SELESAI & LOLOS QUALITY GATE TAHAP 1 — Stage 2 kini resmi memiliki denah baru **Pilihan 3 ("Pulau Sendang di Tengah Rimba")** yang dapat dimainkan penuh dalam **tampilan 3D miring ala *Ravenswatch*** ([Stage02_HutanSendang3D.tscn](file:///c:/Calon%20Arang/scenes/stages/Stage02_HutanSendang3D.tscn)), tersambung langsung dari **Menu Utama (`[F5]`)**, **Gerbang Utara Stage 1 3D**, serta **Menu Jeda (`[Esc]`)**. Seluruh uji otomatis Godot 4.7.2 (`GL Compatibility`, NVIDIA RTX 3050) lulus tanpa error maupun leak, termasuk uji **AI 360°** pada 4 jenis musuh dan regresi tempur Stage 1 3D.  
**Bukti Visual Utama:**
- Papan Audit Quality Gate 6 Panel Stage 2 3D: [17_audit_quality_gate_stage2_3d_pulau_sendang.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/17_audit_quality_gate_stage2_3d_pulau_sendang.png)
- Tangkapan Langsung Godot 4.7.2 (`uji_stage2_3d/`):
  - Posko Tengah, Meja Alkimia, Tenda & Pendapa Sendang: [01_posko_tengah_dan_sendang_hulu.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/uji_stage2_3d/01_posko_tengah_dan_sendang_hulu.png)
  - Sayap Selatan (Tier 1 — Babi Hutan, Ular Berbisa & Jembatan Kayu): [02_hutan_selatan_babi_ular_jembatan.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/uji_stage2_3d/02_hutan_selatan_babi_ular_jembatan.png)
  - Sayap Barat (Tier 2 — Labirin Bambu Pekat & Penjaga Rimbun): [03_labirin_bambu_penjaga_rimbun.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/uji_stage2_3d/03_labirin_bambu_penjaga_rimbun.png)
  - Sayap Timur Laut (Tier 3 — Sendang Berkabut, Murid Teluh, Kecubung & Anglo): [04_sendang_berkabut_murid_teluh_kecubung.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/uji_stage2_3d/04_sendang_berkabut_murid_teluh_kecubung.png)
  - Gapura Batu Utara (Candi Bentar menuju Stage 3) & Anglo Kemenyan: [05_gapura_utara_stage3.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/uji_stage2_3d/05_gapura_utara_stage3.png)
  - Zoom-Out Pulau Sendang, 3 Gerbang & Minimap 360°: [06_zoomout_pulau_sendang_minimap.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/uji_stage2_3d/06_zoomout_pulau_sendang_minimap.png)

---

## 1. Pemisahan Fakta, Penilaian & Lingkup Tahap 1 vs Tahap 2

- **Keputusan Pemilik yang Dijalankan:**
  1. Merombak total denah Stage 2 (`3200×4220`) menjadi **Pilihan 3 ("Pulau Sendang di Tengah Rimba")** dengan Posko Tengah Asimetris, batas alami Kolam Sendang Hulu di Tenggara, 3 Gerbang Terarah, Hutan Selatan (hewan buas sambungan Stage 1), Labirin Bambu Barat, Sendang Berkabut Utara-Timur, dan Jalan Lingkar Utara.
  2. Membangun tampilan **3D miring ala *Ravenswatch*** (`Azimut +40°, Elevasi 38°, FOV 28°`) yang serasi penuh dengan Stage 1 3D, termasuk nama warna tanpa kotak, bilah HP 2D musuh, HUD minimalis lipat, dan animasi *Tumbang → Memudar*.
- **Fakta Perubahan Terukur (Tahap 1 — Denah, AI 360°, & Dunia 3D Playable):**
  1. **Dukungan Zona Bahaya 360° & Multi-Gerbang (100% *Backwards-Compatible*):**
     - [EnemyBoar.gd](file:///c:/Calon%20Arang/scripts/entities/EnemyBoar.gd), [EnemySnake.gd](file:///c:/Calon%20Arang/scripts/entities/EnemySnake.gd), [EnemyPenjagaRimbun.gd](file:///c:/Calon%20Arang/scripts/entities/EnemyPenjagaRimbun.gd), dan [EnemyMuridTeluh.gd](file:///c:/Calon%20Arang/scripts/entities/EnemyMuridTeluh.gd) kini mendukung `@export var use_safe_zone_polygon_only: bool = false` (default `false` agar Stage 1/3/4 tidak berubah; di Stage 2 disetel `true` sehingga musuh selatan/barat/timur/utara aktif mengejar di luar poligon Posko Tengah namun tertahan aman di luar pagar Posko).
     - [PlayerBahula.gd](file:///c:/Calon%20Arang/scripts/entities/PlayerBahula.gd) & [PlayerTabib.gd](file:///c:/Calon%20Arang/scripts/entities/PlayerTabib.gd) mendukung `village_gate_waypoints` & `use_polygon_safe_zone` agar pengikut otomatis memilih gerbang terdekat dari 3 gerbang Posko.
     - [MinimapControl.gd](file:///c:/Calon%20Arang/scripts/ui/MinimapControl.gd) kini menampilkan seluruh 3 gerbang Posko Tengah secara jelas.
  2. **Denah Baru Stage 2 & Penyelarasan Lontar:**
     - Dibangkitkan via [27_bangun_denah_stage2_pulau_sendang.py](file:///c:/Calon%20Arang/tools/wira_blender_uji/27_bangun_denah_stage2_pulau_sendang.py) ke [Stage02_HutanSendang.tscn](file:///c:/Calon%20Arang/scenes/stages/Stage02_HutanSendang.tscn) & [Stage02_HutanSendang.gd](file:///c:/Calon%20Arang/scripts/stages/Stage02_HutanSendang.gd): **5 Pengungsi**, **Meja Alkimia Posko** (`[E]` jeda Wabah `0%`), **22 Node Herbal** (12 aman Posko + 4 Selatan + 3 Bambu Barat + 3 Sendang Timur), **8 Musuh dari 4 Jenis** (`2× Babi Hutan`, `2× Ular Berbisa`, `2× Penjaga Rimbun`, `2× Murid Teluh Awal`), **5 Papan Petunjuk**, **3 FogBarrier Gerbang Posko**, **Jembatan Kayu Selatan**, serta **20 keterangan lokasi herbal** diselaraskan pada [herbs.json](file:///c:/Calon%20Arang/data/herbs.json).
  3. **Dunia 3D Playable Stage 2 (`Stage02_HutanSendang3D`):**
     - Dibangun pada [Stage02_ToonBuilder3D.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage02_ToonBuilder3D.gd), [Stage02_HutanSendang3D.tscn](file:///c:/Calon%20Arang/scenes/stages/Stage02_HutanSendang3D.tscn), dan [Stage02_HutanSendang3D.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage02_HutanSendang3D.gd): 3 bioma organik melengkung, jalan organik berbelokan bulat, Kolam Sendang Hulu toska berdaun teratai + Kolam Sendang Berkabut ungu + aliran sungai & Jembatan Kayu Selatan, 4 Tenda Pengungsi + Pendapa Sendang + Meja Alkimia Posko + 4 Anglo Kemenyan + 3 Gerbang Bambu + Candi Bentar Utara, 780 klaster rumput 3D bergoyang, proyektil teluh 3D real-time, serta HUD & nama warna Poles 3D penuh.
     - Tersambung langsung ke [GameManager.gd](file:///c:/Calon%20Arang/autoload/GameManager.gd) (`STAGE_SCENES[2]`), [MainMenu.gd](file:///c:/Calon%20Arang/scripts/ui/MainMenu.gd), dan [GameHUD.gd](file:///c:/Calon%20Arang/scripts/ui/GameHUD.gd).
  4. **Catatan Jujur Tahap 1 → Tahap 2 (Kualitas Aset 3D):**
     - Pada Tahap 1 Playable ini, **Penjaga Rimbun**, **Murid Teluh Awal**, **Tenda Pengungsi**, **Pendapa Sendang**, dan **Meja Alkimia** masih berupa blokout toon+tinta 3D kohesif (belum model sculpt + animasi tulang Blender GLB seperti Wira, Bahula, Babi Hutan, dan Ular Berbisa). Penggantian ke aset Blender GLB beranimasi penuh direncanakan sebagai **Tahap 2 (Lock-In Aset 3D Stage 2)** berikutnya.

---

## 2. Tabel Quality Gate — Stage 2 3D Tahap 1 (Berbasis Bukti)

| Gate | Tujuan | Kriteria Terima | Bukti | Status |
|---|---|---|---|---|
| **1. Tata Letak 3D & Minimap "Pulau Sendang"** | Posko Tengah, Sendang Hulu Tenggara, 3 Gerbang, Jembatan Selatan, & Jalan Lingkar Utara sinkron 1:1 | 6 tangkapan 3D bebas error, bebas sudut bioma patah, bebas tumpang-tindih papan/anglo, Minimap akurat | [17_audit...png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/17_audit_quality_gate_stage2_3d_pulau_sendang.png) (`patients=5 herbs=22 enemies=8`, `0` error) | **PASS** |
| **2. AI Zona Bahaya 360° & Tempur 4 Jenis Musuh** | Musuh Selatan (Babi/Ular), Barat (Penjaga Rimbun), & Timur (Murid Teluh) agresif di luar Posko & bisa tumbang | `--uji-stage2-ai360` lulus `south_aggro=true`, `west_aggro=true`, `east_aggro=true`, `dying=3`, `0` error/`0` leak | Log `--uji-stage2-ai360`: `UJI_STAGE2_AI360_LOLOS \| sisa_musuh=5 \| dying=3` | **PASS** |
| **3. Performa RTX 3050 (`1280×720`, VSync Off)** | Tetap jauh di atas `60 FPS` (`≤ 16,67 ms`) meski peta penuh 3 bioma, 22 herbal & 8 musuh | Median `< 10 ms` (`> 100 FPS`), P95 `< 14 ms`, `0` error/`0` leak | `PROFIL_STAGE2_3D_RTX3050 \| med=8.81ms (114 FPS) \| p95=9.52ms (105 FPS)` | **PASS** |
| **4. Regresi Stage 1 3D & Sambungan Alur** | Upgrade AI 360° & multi-gerbang tidak merusak Stage 1 3D; Stage 2 terhubung dari Menu Utama & Stage 1 | `--uji-tempur` Stage 1 3D `exit 0` (`sisa_musuh=6`); `STAGE_SCENES[2]` menunjuk `Stage02_HutanSendang3D.tscn` | Log `--uji-tempur` Stage 1 3D (`exit 0`, `0` error) | **PASS** |
| **5. Uji Main Manual Stage 2 3D (Pemilik)** | Konfirmasi langsung rasa eksplorasi 3 gerbang, Meja Alkimia Posko, tempur 4 jenis musuh & jalur lingkar utara | Pemilik membuka lewat **`[F5]` → Pilih Stage → Stage 2 (3D)** atau lanjut dari Gerbang Utara Stage 1 | Siap dimainkan langsung via **`[F5]`** | **NOT TESTED** |
