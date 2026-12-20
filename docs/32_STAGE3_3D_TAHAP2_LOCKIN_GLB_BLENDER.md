# Dokumen 32 — Stage 3 3D Tahap 2: *Lock-In* 6 Model GLB Blender Beranimasi (*Ravenswatch* Jawa Abad XI)

> **Status:** SELESAI & LOLOS SELURUH QUALITY GATE OTOMATIS (Menunggu Uji Main Manual `[F5]`)  
> **Tanggal:** 14 Desember 2026  
> **Penerus dari:** [docs/31_STAGE3_3D_TAHAP1_DESA_GIRAH_GUA_GANDAMAYU.md](file:///c:/Calon%20Arang/docs/31_STAGE3_3D_TAHAP1_DESA_GIRAH_GUA_GANDAMAYU.md)  
> **Target Visual Terkunci:** Kamera 3D miring ala *Ravenswatch* (`Azimut +40°, Elevasi 38°, FOV 28°`), sapuan lukis tangan (`COLOR_0` masker garis tinta), arkeologi pahatan batu Jawa Timur abad XI (*Goa Selomangleng* Kediri).

---

## 1. Daftar 6 Aset GLB Blender 5.3 & Spesifikasi Teknis

| # | Aset GLB | Lokasi Berkas | Ukuran | Rig / Struktur Kunci | Klip NLA / Fitur Visual |
| :-: | :--- | :--- | --: | :--- | :--- |
| 1 | **Roh Penjaga Lipyakara** | [roh_lipyakara_p1.glb](file:///c:/Calon%20Arang/assets/stage3_3d/musuh/roh_lipyakara_p1.glb) | 158 KB | Armature 8 tulang (`Root`, `Tail`, `Torso`, `Head`, `Core`, `Arm_L`, `Arm_R`, `AuraCollar`) | **5 klip NLA:** `Diam`, `Jalan`, `Ancang`, `Terjang`, `Tumbang` + topeng Bhuta bertanduk, bahu berpelindung emas, inti dada kristal independen (`#D68EFF` → `#FFF052` saat telegraph!) |
| 2 | **Ratna Manggali** | [ratna_manggali_p1.glb](file:///c:/Calon%20Arang/assets/stage3_3d/karakter/ratna_manggali_p1.glb) | 110 KB | Armature 8 tulang (`Root`, `Skirt`, `Torso`, `Head`, `Arm_L`, `Arm_R`, `Selendang`, `Sanggul`) | **2 klip NLA:** `Diam`, `Sapa` (otomatis menyapa saat Wira/Bahula mendekat!) + kain wiron plum, selendang emas, sanggul melati & tusuk konde |
| 3 | **Batu Segel Lipyakara** | [batu_segel_lipyakara.glb](file:///c:/Calon%20Arang/assets/stage3_3d/lingkungan/batu_segel_lipyakara.glb) | 73 KB | Umpak candi bersimbar + relung terbuka + node terpisah `IntiSegelMesh` & `SerpihRuneGroup` | 4 serpih rune mengorbit, kristal inti berubah hidup dari ungu berdenyut → emas-hijau saat padam |
| 4 | **Mulut Gua Kala Gandamayu** | [mulut_gua_kala_gandamayu.glb](file:///c:/Calon%20Arang/assets/stage3_3d/lingkungan/mulut_gua_kala_gandamayu.glb) | 305 KB | Pahatan kepala Kala abad XI bermata bara ambar & taring + tebing vulkanik organik | Akar beringin menjuntai, rongga terowongan gua gelap, pendar bara lantai Durga menuju Stage 4 di dalam gua |
| 5 | **Tebing Gua Vulkanik** | [tebing_gua_vulkanik.glb](file:///c:/Calon%20Arang/assets/stage3_3d/lingkungan/tebing_gua_vulkanik.glb) | 55 KB | Tebing berfaset organik + lumut puncak + 3 stalagmit kaki tebing | Mengganti seluruh dinding kotak tebing ngarai (sisi Timur diundak lebih rendah agar kamera `+40°` tetap bebas!) |
| 6 | **Pohon Kamboja Senja** | [pohon_kamboja_senja.glb](file:///c:/Calon%20Arang/assets/stage3_3d/lingkungan/pohon_kamboja_senja.glb) | 373 KB | Batang bercabang melengkung berakar banir + tajuk daun senja berfaset + kuntum krem | Identitas botani khusus Desa Girah & Pedepokan (berbeda tegas dari hutan hijau Stage 1–2) |

### Skrip Produksi & Integrasi
- **Blender 5.3 — 2 Tokoh Stage 3:** [34_bangun_tokoh_stage3_ravenswatch.py](file:///c:/Calon%20Arang/tools/wira_blender_uji/34_bangun_tokoh_stage3_ravenswatch.py) → pratinjau EEVEE [20a_pratinjau_tokoh_stage3_blender.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/20a_pratinjau_tokoh_stage3_blender.png)
- **Blender 5.3 — 4 Lingkungan & Hero Stage 3:** [35_bangun_lingkungan_stage3_ravenswatch.py](file:///c:/Calon%20Arang/tools/wira_blender_uji/35_bangun_lingkungan_stage3_ravenswatch.py) → pratinjau EEVEE [20b_pratinjau_lingkungan_stage3_blender.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/20b_pratinjau_lingkungan_stage3_blender.png)
- **Integrasi Material & Animasi NLA:** [Stage03_ToonBuilder3D.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage03_ToonBuilder3D.gd) (`PALETTE_S3`, `apply_s3_character_materials`, `apply_s3_env_materials`, 6 pemuat GLB) & [Stage03_PedepokanGirah3D.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage03_PedepokanGirah3D.gd) (5 state NLA `roh`, 2 state NLA `ratna`, orbit `SerpihRuneGroup`, tangkapan #7 `07_roh_lipyakara_tumbang_glb.png`)
- **Poles HUD Stage 3:** [GameHUD.gd](file:///c:/Calon%20Arang/scripts/ui/GameHUD.gd) — tombol ringkas `[Segel 0/3 ▾] [Ratna]` ditempatkan rapi di kiri atas (tepat di bawah kartu tokoh) sehingga tidak pernah menimpa toast notifikasi di tengah atas.

---

## 2. Catatan Revisi Visual Selama Audit

1. **Puntiran Lengan `ratna_manggali_p1.glb`:** Pada ekspor perdana, `add_tapered_tube` membalik `up_ref` di pertengahan siku lengan; diperbaiki dengan kerangka *parallel transport* + sendi bahu bulat dan garis dahi mulus (diverifikasi bersih pada `20a` & `01`).
2. **Kontras Material Tebing vs Kepala Kala:** Tekstur bata candi `tex_batu_candi.png` dipisahkan khusus untuk arsitektur pahatan (`M_KalaBatu`, `M_BatuCandi`, `M_Segel_Batu`), sementara tebing alami (`M_TebingVulkanik`) memakai shader basalt mulus-berfaset sehingga pahatan Kepala Kala abad XI menonjol dramatis dari gunung batu!
3. **Posisi Pil Segel vs Toast Tengah Atas:** Pil `[Segel 0/3 ▾] [Ratna]` dipindah dari tengah atas (`y = 60`) ke kiri atas di bawah kartu tokoh (`x = 14, y = 74`), plus elevasi jalan pedepokan dinaikkan `+0,6 mm` (`0,0126`) guna menghapus garis sambungan di ambang Gerbang Pedepokan.

---

## 3. Tabel Quality Gate Berbasis Bukti (Sebelum vs Sesudah)

Papan komparasi tersimpan di [20_audit_quality_gate_stage3_tahap2_glb_blender.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/20_audit_quality_gate_stage3_tahap2_glb_blender.png) (arsip bukti *Sebelum* di [sebelum_stage3_tahap2/](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/sebelum_stage3_tahap2/)).

| Gate | Tujuan | Parameter & Metode Uji | Bukti Sebelum (Tahap 1) | Bukti Sesudah (Tahap 2 GLB) | Kriteria Lulus | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :---: |
| **QG-1 Impor 6 GLB Blender** | Memastikan seluruh 6 GLB terimpor bersih ke Godot 4.7.2 | `Godot --headless --import --quit` | Belum ada berkas di `assets/stage3_3d/` | `exit 0`, 6 `.glb` + `.import` aktif, `0` error | `0` error impor | **PASS** |
| **QG-2 Siluet & NLA Roh Penjaga + Ratna** | Memastikan 5 klip NLA Roh & 2 klip NLA Ratna tajam dari sudut `+40° / 38°` | Tangkapan `01`, `04`, `05`, `07` + pratinjau `20a` | Blokout silinder & kotak polos ([04](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/sebelum_stage3_tahap2/04_ngarai_segel2_roh_telegraph.png)) | Roh bertanduk & cakar kuning `Ancang` + Ratna berselendang emas & melati (`Sapa`) | Siluet ikonik & bebas puntiran mesh | **PASS** |
| **QG-3 Mulut Gua Kala, Batu Segel, Tebing & Kamboja** | Memastikan 4 GLB lingkungan menyatu dengan Stage 1–2 | Tangkapan `01`–`06` + pratinjau `20b` | Tebing kotak & pilar segel polos ([05](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/sebelum_stage3_tahap2/05_mulut_gua_kala_gandamayu.png)) | Kepala Kala bergaya *Goa Selomangleng*, Batu Segel berukir, Tebing basalt berfaset & Kamboja krem | Bebas z-fighting, kontras tinggi & kamera bebas oklusi | **PASS** |
| **QG-4 State Tumbang GLB Roh & HUD Anti-Tabrakan** | Memastikan Roh tumbang rebah + pil Segel tak menimpa toast | Tangkapan #7 (`--uji-stage3-3d`) | Belum ada tangkapan tumbang GLB | [07_roh_lipyakara_tumbang_glb.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/uji_stage3_3d/07_roh_lipyakara_tumbang_glb.png) (`dying=1`, pil rapi di kiri atas) | Rebah jelas + toast terbaca 100% | **PASS** |
| **QG-5 Mekanik 3 Segel & Tempur** | Seluruh segel, telegraph & gerbang gua tetap akurat pasca pasang GLB | `Godot --uji-stage3-segel` | `rates=[100, 75, 50, 30] \| dying=4` | `UJI_STAGE3_SEGEL_LOLOS \| rates=[100, 75, 50, 30] \| roh_telegraph=true \| gate_open=true \| dying=4`, `0` error/`0` leak | Semua 4 syarat lulus tanpa leak | **PASS** |
| **QG-6 Performa GPU RTX 3050** | Memastikan 6 GLB tidak menurunkan FPS | `Godot --disable-vsync -- --uji-profil-stage3` (`1280×720`, 408 sampel) | `10,42 ms` median (`96 FPS`), `14,29 ms` P95 | **`6,25 ms` median (`160 FPS`)**, **`6,67 ms` P95 (`150 FPS`)** (**+64 FPS lebih cepat!**), `0` error/`0` leak | Median `<= 16,67 ms` (`>= 60 FPS`) | **PASS** |
| **QG-7 Uji Main Manual (`[F5]`)** | Verifikasi rasa main nyata oleh pemilik proyek | `[F5]` → Pilih Stage → Stage 3 | Belum diuji | Belum diuji | Pengguna menyetujui rasa visual & kontrol | **NOT TESTED** |
