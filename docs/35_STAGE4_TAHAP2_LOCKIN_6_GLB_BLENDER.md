# Laporan Produksi & Quality Gate — Stage 4 3D Tahap 2 (*Lock-In 6 Model Blender 5.3 GLB Beranimasi Penuh & 2 Potret HUD Tinta*)

- **Proyek:** Husada Girah (Calon Arang) — Godot 4.7.2 (`GL Compatibility`, NVIDIA RTX 3050 6GB Laptop GPU) & Blender 5.3
- **Tanggal:** 14 Desember 2026
- **Papan Audit Visual:** [23_audit_quality_gate_stage4_tahap2_glb_blender.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/23_audit_quality_gate_stage4_tahap2_glb_blender.png)

---

## 1. Inventaris 6 Model GLB Blender 5.3 & 2 Potret HUD Baru

### A. 3 Karakter & Musuh Ber-Rig Penuh ([39_bangun_tokoh_stage4_ravenswatch.py](file:///c:/Calon%20Arang/tools/wira_blender_uji/39_bangun_tokoh_stage4_ravenswatch.py))
1. **[calon_arang_p1.glb](file:///c:/Calon%20Arang/assets/stage4_3d/boss/calon_arang_p1.glb)** — **Final Boss Calon Arang (*Walu Nateng Girah*)**:
   - **10 tulang**, **4 klip NLA** (`Melayang`, `Rapal`, `Retak`, `Kalah`): kain *dodot* merah-anggur tua berlapis juntaian berkibar, kerah bahu ritual, perhiasan emas *pending/upavita*, surai rambut gelap tebal berkibar dramatis khas tradisi Jawa-Bali (tanpa topi penyihir Barat), mahkota *jamang* emas, wajah terpahat bermata merah menyala, kedua telapak memegang bola aura teluh, serta **Kitab Lipyakara** berlapis emas yang mengorbit langsung pada tulang `Kitab`.
2. **[mpu_bharada_p1.glb](file:///c:/Calon%20Arang/assets/stage4_3d/karakter/mpu_bharada_p1.glb)** — **Mpu Bharada**:
   - **9 tulang**, **2 klip NLA** (`Diam`, `Restu`): kain *dodot* & wiron gading-putih, selendang *upavita* emas-kunyit, sanggul *jatamakuta* perak, kumis & janggut sepuh bijak, tongkat *danda* kayu ukir berujung *padma* emas & kristal mantra menyala — otomatis memainkan klip **`Restu`** (mengangkat tangan & tongkat) saat celah 25 detik terbuka atau tokoh mendekat!
3. **[bayangan_kabut_p1.glb](file:///c:/Calon%20Arang/assets/stage4_3d/musuh/bayangan_kabut_p1.glb)** — **Bayangan Kabut (Minion Fase 1)**:
   - **7 tulang**, **4 klip NLA** (`Diam`, `Kejar`, `Serang`, `Tumbang`): selubung kabut ungu tua berekor sulur bergelombang, kerah kabut berduri, tudung berbayang bermata magenta menyala, cakar kabut, dan inti dada berpendar — mendukung *dissolve* transparan mulus setelah klip `Tumbang`!
4. **2 Potret HUD Tinta 256×256 (*Cel-Shaded + Outline `#231815`*)**:
   - [potret_bharada_p1.png](file:///c:/Calon%20Arang/assets/stage4_3d/ui/potret_bharada_p1.png) & [potret_calon_arang_p1.png](file:///c:/Calon%20Arang/assets/stage4_3d/ui/potret_calon_arang_p1.png) — terhubung permanen di [CharacterPortraitControl.gd](file:///c:/Calon%20Arang/scripts/ui/CharacterPortraitControl.gd) melalui `const preload(...)` sehingga tampil tajam di Dialog Mpu Bharada (kini berbingkai kayu Lontar Usada di [GameHUD.gd](file:///c:/Calon%20Arang/scripts/ui/GameHUD.gd)) dan Epilog!

### B. 3 Aset Altar, Pilar & Herbal Legendaris ([40_bangun_lingkungan_stage4_ravenswatch.py](file:///c:/Calon%20Arang/tools/wira_blender_uji/40_bangun_lingkungan_stage4_ravenswatch.py))
4. **[arca_dewi_durga_relung.glb](file:///c:/Calon%20Arang/assets/stage4_3d/lingkungan/arca_dewi_durga_relung.glb)** — **Relung Candi Singasari & Arca Dewi Durga Mahisasuramardini 4-Lengan**:
   - Umpak candi 2 tingkat, pilaster berukir, ambang Kepala Kala bermata ambar, atap bersusun 3 + ratna, *padmasana* teratai, node `PrabhamandalaMesh` yang berpendar mengikuti fase boss (ungu purnama → emas retak → merah-magenta Fase 3), dan arca Dewi Durga 4-lengan memegang atribut emas (*trisula* & *cakra*).
5. **[pilar_segel_durga.glb](file:///c:/Calon%20Arang/assets/stage4_3d/lingkungan/pilar_segel_durga.glb)** — **Pilar Segel Kuil Dewi Durga**:
   - Siluet khusus Stage 4 (berbeda tegas dari Batu Segel Stage 3): umpak oktagonal basalt gelap + 4 tanduk *simbar* melengkung, 4 rusuk batu merah altar, cincin emas, node `IntiSegelMesh` (kristal ganda tajam), & `SerpihRuneGroup` (4 lempeng rune mengorbit).
6. **[herbal_wijaya_kusuma.glb](file:///c:/Calon%20Arang/assets/stage4_3d/herbal/herbal_wijaya_kusuma.glb)** — **Bunga Wijaya Kusuma (Herbal ke-40 Legendaris)**:
   - Celah batu basalt, 7 batang daun pipih hijau zamrud khas *Epiphyllum oxypetalum*, 2 lapis kelopak mekar putih-mutiara & gading, serta mahkota benang sari emas menyala.

---

## 2. Tabel Quality Gate Tahap 2 (Godot 4.7.2 · RTX 3050)

| Gate | Pengujian | Bukti Nyata (Log & Audit Visual) | Kriteria | Status |
| :--- | :--- | :--- | :--- | :---: |
| **Import 6 GLB + 2 Potret** | `--headless --import` | Exit code `0`, `0` error, `0` warning | 0 error import | **PASS** |
| **GLB-6 & 10 Klip NLA** | `--uji-stage4-boss` | `GLB6(ok=true ca=4 bh=2 bk=4 wk=true durga=true)` | Seluruh 6 GLB & 10 klip NLA aktif in-engine | **PASS** |
| **Potret HUD & Dialog** | Audit visual `00_dialog_potret_bharada_3d.png` | Potret Mpu Bharada tinta cel-shaded tampil tajam di bingkai kayu Lontar (perbaikan retensi `const preload`) | 0 kotak putih / cacat UI | **PASS** |
| **QG-1..QG-5 Mekanik** | `--uji-stage4-boss` | `QG1(wira=jalan)=true`, `QG2(shadow=true hp=100 maxY=1105)=true`, `QG3(vuln=true hits=3x)=true`, `QG4(brew=true p=2 beam=1)=true`, `QG5(haz=1 p3=true won=true)=true` | Seluruh mekanik Stage 4 lulus 100% | **PASS** |
| **QG-6 Performa GPU** | `--disable-vsync -- --uji-profil-stage4` | **`med = 5,56 ms (180 FPS)`**, **`p95 = 6,07 ms`** (lebih stabil dari Tahap 1 `7,41 ms`!), `fps_engine = 167` | Target `>= 90 FPS` (terlampaui 2× lipat!) | **PASS** |

---

## 3. Penilaian Status Proyek Keseluruhan (Stage 1–4)

Dengan selesainya **Stage 4 3D Tahap 2**, **seluruh 4 Stage Husada Girah (Stage 1: Dukuh Wates, Stage 2: Pulau Sendang & Hutan Bambu, Stage 3: Inti Desa Girah & Mulut Gua Gandamayu, dan Stage 4: Dalam Gua Altar Kuil Dewi Durga & Final Boss Calon Arang)** kini telah **100% menggunakan model 3D Blender GLB beranimasi penuh bergaya *Ravenswatch* × Jawa Timur abad XI**, tanpa lagi menyisakan *placeholder* karakter, musuh, bangunan, altar, maupun herbal 2D/primitif, dengan performa stabil **`150–180 FPS`** pada RTX 3050!
