# 21 · Migrasi Stage 1 Utuh ke Ruang 3D Dapat Dimainkan (`Stage01_DesaGirah3D.tscn`)

**Tanggal:** 13 Desember 2026  
**Proyek:** Husada Girah (Calon Arang) — Proyek Godot di `C:\Calon Arang`  
**Tahap Aktif:** **Pilihan B (Keputusan Pemilik)** — memigrasikan **100% *gameplay* Stage 1** ke tampilan 3D miring *zoom-in* ala *Ravenswatch* (`Opsi T1 + P1`) agar dapat langsung dimainkan dari awal sampai menang, **sebelum mengunci tahap perbaikan & polesan aset 3D**.  
**Integritas Proyek Lama:** `project.godot` dan `scenes/stages/Stage01_DesaGirah.tscn` tetap utuh sebagai cadangan aman (`F5` masih menjalankan Stage 1 2D lama sampai pemilik meminta mengganti *main scene*).  
**Dokumen Acuan:** [09_RISET_RAVENSWATCH_GODOT.md](09_RISET_RAVENSWATCH_GODOT.md), [19_BANDING_3_SUDUT_KAMERA_LURUS_MIRING_POV.md](19_BANDING_3_SUDUT_KAMERA_LURUS_MIRING_POV.md), [20_UJI_MINI_3D_GODOT47_T1_P1.md](20_UJI_MINI_3D_GODOT47_T1_P1.md).

---

## 1. Arsitektur Migrasi (*Single-Simulation 3D Presentation*) `[FAKTA]`

Sesuai rekomendasi teknis [docs/09 §3](09_RISET_RAVENSWATCH_GODOT.md) (*"Jangan menjalankan dua simulasi fisika untuk satu tokoh"*):

- **Simulasi Tunggal:** `scenes/stages/Stage01_DesaGirah3D.tscn` membungkus langsung `Stage01_DesaGirah.tscn` (`Simulasi2D`), menyembunyikan lapisan gambar 2D dunianya, menonaktifkan render `ProxyCamera2D`, namun mempertahankan **100% fisika, kolisi, AI pendamping/musuh, diagnosis, Kuali Portabel `[R]`, Buku Lontar `[L]`, Minimap `DUKUH WATES (U↑)`, skor, wabah, audio, dan `GameHUD`**.
- **Pemetaan Skala Bersama (`1 m = 44 px`):** Seluruh peta `3200 × 4220 px` dipetakan persis 1-ke-1 ke ruang 3D (`72,7 m × 95,9 m`) menggunakan poligon asli jalan desa/hutan, sungai, pagar kayu, 6 rumah, sumur, 2 jembatan, reruntuhan, sarang babi, obor, papan petunjuk, dan ~335 pohon/bambu (digabung via `MultiMeshInstance3D` agar sangat ringan).
- **Input Searah Kamera Miring:** Menyuntikkan `input_to_world = Transform2D(-40°)` ke `PlayerTabib` dan `PlayerBahula` melalui `ArahGerak.gd` bawaan, sehingga `WASD`, *Dash*, dan *Tebas* langsung searah dengan layar kamera miring `+40°` tanpa mengubah kode karakter lama.
- **Modular untuk Perbaikan Aset Berikutnya:** Seluruh pembuatan visual 3D dipusatkan di `scripts/stage3d/Stage01_ToonBuilder3D.gd` sehingga setiap blokout (Mpu Bahula, 4 warga, 6 rumah limasan, babi hutan, ular berbisa, herbal, pepohonan) kelak bisa diganti satu per satu dengan berkas `.glb` polesan Blender tanpa menyentuh logika *gameplay*.

---

## 2. Daftar Berkas Baru & Bukti Visual `[FAKTA]`

| Berkas | Peran |
|---|---|
| `scenes/stages/Stage01_DesaGirah3D.tscn` | **Scene utama Stage 1 3D dapat dimainkan penuh** — buka di Godot Editor lalu tekan **`F6`**. |
| `scripts/stage3d/Stage01_DesaGirah3D.gd` | Pengendali sinkronisasi dunia 3D penuh (Wira `wira_p1.glb`, Bahula, 4 pasien, 14 herbal, 8 musuh, 2 gerbang, panah sasaran 3D, transparan otomatis atap rumah saat di belakang rumah, dan kamera *zoom-in* `[F1/F2/F3/F4/F8/Scroll]`). |
| `scripts/stage3d/Stage01_ToonBuilder3D.gd` | Pembangun material cel-toon + garis tinta `#231815` bersama, triangulasi jalan/sungai 3D, `MultiMesh` pagar/hutan, dan blokout entitas modular. |
| [studi_blender_jalur1/09_bukti_stage1_3d_playable.png](studi_blender_jalur1/09_bukti_stage1_3d_playable.png) | **Papan bukti 4 tangkapan nyata Godot 4.7.2 (`1280×720`)**: Titik awal Dukuh Wates (`15%`), Diagnosa Pak Kartono (`18%` + `[E]`), Gerbang Desa berkabut ungu + pagar 3D, dan Mpu Bahula menyeberangi Jembatan Sungai Hutan. |

---

## 3. Verifikasi Performa & Quality Gate Nyata (Godot 4.7.2 · RTX 3050) `[FAKTA]`

- **Kompatibilitas (`GL Compatibility`, Godot 4.7.2):** `0` galat skrip, `0` galat shader, `0` kebocoran objek saat keluar (`exit 0`). Seluruh `4` pasien, `14` herbal, `8` musuh, `8` lampu obor, `6` rumah, `2` jembatan, sungai, pagar, dan ~335 tumbuhan termuat lengkap.
- **Performa Murni Peta Stage 1 3D Penuh (`1280×720`, tanpa perekaman, `disable-vsync`):**
  - GPU: **NVIDIA GeForce RTX 3050 6GB Laptop GPU**
  - Sampel: `449` bingkai
  - **Median waktu bingkai:** **`5,56 ms`** (**`~180 FPS`**)
  - **P95 waktu bingkai:** **`6,06 ms`** (**`~165 FPS`**)
  - **FPS mesin:** **`182 FPS`**
- **Waktu kerja tahap migrasi Stage 1 3D ini:** **~11 menit** (`18:53–19:04 WIB`).

| Gerbang | Status (`docs/21`) | Bukti & Catatan |
|---|---|---|
| **Migrasi *Gameplay* Stage 1 Penuh ke 3D** | **PASS (teknis, siap uji main pemilik)** | Seluruh 4 pasien, 14 herbal, 8 musuh, `[Tab]` Wira–Bahula, Kuali `[R]`, Lontar `[L]`, Minimap, Gerbang Desa & Gerbang Utara aktif dalam 1 simulasi tanpa duplikasi fisika. |
| **Performa RTX 3050 Peta Stage 1 Penuh (`1280×720`)** | **PASS** | Median `5,56 ms` (`180 FPS`), P95 `6,06 ms` (`165 FPS`). |
| **Kualitas Visual Aset 3D Final (Selain Wira P1)** | **NOT TESTED (tahap perbaikan aset berikutnya)** | Mpu Bahula, 4 warga, 6 rumah, babi hutan, ular, herbal, dan pepohonan masih berupa blokout toon bergaris tinta — sengaja sesuai permintaan pemilik agar dimainkan dulu lalu masuk fase *lock-in* perbaikan aset. |
| **Uji Main Penuh Sampai Menang & Audit *Foot-Slide* `≤2 px`** | **NOT TESTED** | Menunggu umpan balik langsung pemilik setelah memainkan `Stage01_DesaGirah3D.tscn` (`F6`). |

---

## 4. Saran Model & Tahap Perbaikan Aset Berikutnya `[USULAN]`

- **Saran model untuk fase perbaikan aset berikutnya:** **Gemini 4 Neon (Extra High)** untuk merancang & mengaudit model 3D detail (tekstur lukis tangan bergaya *Ravenswatch* & *Dark Folklore Jawa*, model utuh Mpu Bahula, 4 warga, rumah limasan Jawa detail, hewan hutan, dan potret HUD Wira baru agar serasi dengan Wira P1!).
- **Urutan *lock-in* perbaikan aset yang paling berdampak (setelah Anda mencoba bermain `F6`):**
  1. **Paket Karakter 3D Utuh (dari Blender CC0 → `.glb` beranimasi):** Mpu Bahula (serang/dash/jalan) + 4 warga sakit (Pak Kartono, Mbok Sari, Nyi Warni, Kang Jaka) + perbarui potret kecil Wira di pojok kiri-atas HUD agar tidak lagi memakai gambar chibi lama!
  2. **Paket Arsitektur & Alam Jawa Lukis Tangan:** Rumah Limasan/Balai Desa bertekstur gedek & atap ijuk hangat, pohon tropis & rumpun bambu rimbun, tekstur tanah/jalan berumput & arus air sungai, serta model 3D Babi Hutan, Ular Berbisa, dan 14 tanaman herbal.
  3. **Kunci `Stage01_DesaGirah3D.tscn` menjadi *main scene* (`F5`)** bila Anda sudah merasa nyaman memainkannya.
