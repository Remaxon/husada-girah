# 22 · *Lock-In* Aset Paket 1: 6 Karakter 3D Utuh Beranimasi + Potret HUD Baru (`Stage01_DesaGirah3D`)

**Tanggal:** 13 Desember 2026  
**Proyek:** Husada Girah (Calon Arang) — Proyek Godot di `C:\Calon Arang`  
**Tahap Aktif:** **Pilihan 1 (Keputusan Pemilik)** — mengganti seluruh blokout karakter Stage 1 3D menjadi model 3D utuh beranimasi dari *Blender Studio Human Base Meshes* (CC0) + memperbarui potret HUD Tabib Wira & Mpu Bahula agar serasi 100%.  
**Integritas Stage 1 2D Lama:** `Stage01_DesaGirah.tscn`, `project.godot`, dan potret lama tetap utuh; *override* potret hanya aktif di `Stage01_DesaGirah3D`.  
**Dokumen Acuan:** [13_RISET_BUSANA_SILUET_WIRA.md](13_RISET_BUSANA_SILUET_WIRA.md), [20_UJI_MINI_3D_GODOT47_T1_P1.md](20_UJI_MINI_3D_GODOT47_T1_P1.md), [21_MIGRASI_STAGE1_3D_PLAYABLE.md](21_MIGRASI_STAGE1_3D_PLAYABLE.md).

---

## 1. Daftar Aset Baru & Sumber Dapat Diedit `[FAKTA]`

Seluruh 6 karakter memakai *base mesh* resmi **CC0 / Public Domain** (`GEO-body_male_stylized` dan `GEO-body_female_stylized`) dari `human_base_meshes_bundle.blend`, lengkap dengan iris mata 2-material tahan ekspor GLB dan atribut `COLOR_0` masker garis tinta wajah/jari.

| Aset Baru (Godot) | Sumber Skrip & `.blend` | Identitas Visual Kahuripan Abad XI & Klip Animasi |
|---|---|---|
| `assets/uji_kamera_miring/wira_p1.glb` *(sudah ada)* | `06_bangun_wira_p1_dan_glb.py` · `wira_ravenswatch_p1.blend` | **Tabib Wira** (`1,85 m`, `6,24 kepala`): *wdihan* indigo, selempang tenun mentah, wadah bambu kiri-belakang, gelung rendah · **4 klip:** `Diam`, `Jalan`, `Sprint`, `Periksa`. |
| `assets/stage1_3d/karakter/bahula_p1.glb` (`1,70 MB`) | `11_bangun_bahula_p1_dan_potret.py` · `bahula_p1.blend` | **Mpu Bahula** (`1,90 m`, `6,45 kepala`, lebih bidang): kuncir puncak berikat pita merah, sabuk dada silang merah bata, *wdihan* arang-indigo, bilah pendek Jawa di tangan kanan & sarung di pinggang · **5 klip:** `Diam`, `Jalan`, `Sprint`, `Tebas`, `Dash`. |
| `assets/stage1_3d/karakter/warga_kartono.glb` (`1,29 MB`) | `12_bangun_4_warga_p1.py` | **Pak Kartono** (`1,79 m`, pria paruh baya): rambut beruban gelung rendah, *wdihan* cokelat tanah, sabuk krem · **2 klip:** `Sakit` *(pegang perut — demam & mual)* & `Sembuh`. |
| `assets/stage1_3d/karakter/warga_sari.glb` (`1,30 MB`) | `12_bangun_4_warga_p1.py` | **Mbok Sari** (`1,64 m`, wanita CC0): sanggul rendah gelap, *kemben* & kain panjang sebetis ungu-plum teduh · **2 klip:** `Sakit` *(pegang dada — batuk kabut)* & `Sembuh`. |
| `assets/stage1_3d/karakter/warga_warni.glb` (`1,30 MB`) | `12_bangun_4_warga_p1.py` | **Nyi Warni** (`1,60 m`, wanita paruh baya CC0): rambut uban bersanggul, *kemben* & kain panjang hijau lumut · **2 klip:** `Sakit` *(menggigil memeluk bahu — menggigil beku)* & `Sembuh`. |
| `assets/stage1_3d/karakter/warga_jaka.glb` (`1,29 MB`) | `12_bangun_4_warga_p1.py` | **Kang Jaka** (`1,84 m`, pemuda pekerja): *wdihan* biru-kelabu tua, sabuk cokelat pekerja · **2 klip:** `Sakit` *(memegang dahi/pelipis — demam & igau)* & `Sembuh`. |
| `assets/stage1_3d/ui/potret_wira_p1.png` & `potret_bahula_p1.png` (`256×256`) | Dirender langsung dari `wira_ravenswatch_p1.blend` & `bahula_p1.blend` | **Potret HUD Baru** disuntikkan via `CharacterPortraitControl.custom_portraits` di `Stage01_DesaGirah3D` — 100% serasi dengan wajah, rambut, dan warna karakter 3D di layar! |

### Bukti Visual
- [studi_blender_jalur1/10_bukti_paket_karakter_dan_potret_hud.png](studi_blender_jalur1/10_bukti_paket_karakter_dan_potret_hud.png) — 4 tangkapan nyata Godot 4.7.2 (`1280×720`) menampilkan seluruh 6 karakter baru + kedua potret HUD baru (`Wira` & `Bahula`).

---

## 2. Verifikasi Teknis, Performa RTX 3050 & Catatan Waktu `[FAKTA]`

1. **Inspeksi Visual & Perbaikan Sebelum Integrasi:**
   - Pada pratinjau pertama Mpu Bahula, terdeteksi cincin ikat dahi mengambang (`Bahula_IkatDahi`) dan bola dagu (`Bahula_Jenggot`). Keduanya langsung dibersihkan, selempang dada silang dirapatkan ke bahu, dan sudut genggaman bilah dirapikan sebelum diekspor ulang ke Godot.
2. **Impor & Uji Tempur Godot 4.7.2 (`GL Compatibility`):**
   - Seluruh 7 berkas baru terimpor bersih (`0` galat).
   - Uji tempur `--uji-tempur` dengan Mpu Bahula baru (klip `Tebas`) mengalahkan Babi Hutan & Ular Berbisa (`enemies=8 → sisa_musuh=6`, `exit 0`, `0` *freeze*).
3. **Performa Murni RTX 3050 (`1280×720`, 6 karakter 3D skeletal penuh + peta Stage 1 penuh + HUD):**
   - Sampel: `433` bingkai (`--uji-profil-stage3d`)
   - **Median:** **`5,56 ms`** (**`~180 FPS`**) — **tidak turun sama sekali** dibanding saat masih blokout silinder!
   - **P95:** **`6,67 ms`** (**`~150 FPS`**), FPS mesin **`173 FPS`**.
4. **Waktu kerja tahap Paket Karakter 3D + Potret HUD ini:** **~10 menit** (`19:38–19:48 WIB`).

---

## 3. Pembaruan Quality Gate & Langkah Berikutnya `[PENILAIAN]` `[USULAN]`

| Gerbang | Status (`docs/22`) | Bukti |
|---|---|---|
| **Paket Karakter 3D Utuh (Wira, Bahula, 4 Warga) + Potret HUD** | **PASS (teknis & visual awal, menunggu uji main pemilik)** | 6 model CC0 beranimasi penuh + 2 potret HUD serasi terbukti pada [10_bukti_paket_karakter_dan_potret_hud.png](studi_blender_jalur1/10_bukti_paket_karakter_dan_potret_hud.png). |
| **Stabilitas Tempur & Performa RTX 3050** | **PASS** | `--uji-tempur` (`8 → 6` musuh, `0` error) & `--uji-profil-stage3d` (`5,56 ms / 180 FPS`, P95 `6,67 ms`). |
| **Paket Aset Lingkungan, Rumah Jawa, Hewan & Herbal** | **NOT TESTED (tahap berikut)** | Rumah, tanah/jalan/sungai, pepohonan, Babi Hutan, Ular Berbisa, dan 14 herbal masih memakai blokout geometris bersih; siap ditingkatkan di tahap berikutnya. |

- **Saran model untuk tahap berikut:** **Gemini 4 Neon (Extra High)** untuk merancang tekstur lukis tangan (tanah, jalan, gedek, atap ijuk, air sungai bergerak) serta detail arsitektur Rumah Limasan Jawa, rumpun bambu/pohon, Babi Hutan, Ular Berbisa, dan 14 tanaman herbal.
