# Dokumen 24 — Lock-In Paket 3: Hewan Musuh 3D Beranimasi, 14 Tanaman Herbal Jawa, Gerbang Desa & Gapura Candi Bentar (Stage 1 3D 100% Bebas Blokout)

**Tanggal:** 13 Desember 2026  
**Status:** SELESAI & LOLOS QUALITY GATE PAKET 3 — **Seluruh isi Stage 1 3D (`Stage01_DesaGirah3D.tscn`) kini 100% bebas blokout sementara** (karakter, rumah, alam, sungai, musuh beranimasi, 14 herbal, gerbang desa, gapura Candi Bentar & reruntuhan candi). Cadangan 2D (`Stage01_DesaGirah.tscn` & `project.godot`) tetap utuh 100%.  
**Referensi Desain Utama:** *Ravenswatch* (siluet musuh garang & telegraf serangan langsung terbaca dari sudut miring `38°`, flora botani bergaya gouache-tinta dengan hierarki kontras jelas, gapura batu & kayu berbingkai tebal) × vernakular & flora **Jawa Timur abad XI (era Kahuripan)**.  
**Bukti Visual Utama:**
- Papan Audit Quality Gate Paket 3 (Sebelum vs Sesudah 5 Lokasi + Grayscale $Y'$): [12_audit_quality_gate_paket3_ravenswatch.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/12_audit_quality_gate_paket3_ravenswatch.png)
- Pratinjau EEVEE Babi Hutan & Ular Berbisa 3D: [11b_pratinjau_musuh_3d_paket3.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/11b_pratinjau_musuh_3d_paket3.png)
- Pratinjau EEVEE 6 Arketipe Herbal Jawa, Gerbang Desa, Candi Bentar & Reruntuhan: [11c_pratinjau_herbal_dan_gerbang_paket3.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/11c_pratinjau_herbal_dan_gerbang_paket3.png)

---

## 1. Pemisahan Fakta, Penilaian, Usulan & Keputusan Pemilik

- **Keputusan Pemilik (Dikunci):**
  - Melanjutkan **Paket 3 (Pilihan 1)**: mengganti seluruh sisa blokout terakhir Stage 1 3D — Babi Hutan, Ular Berbisa, 14 titik tanaman herbal Jawa, Gerbang Desa, dan Gapura Candi Bentar Utara — dengan aset 3D final bergaya *Ravenswatch* beserta Quality Gate berbasis bukti.
- **Fakta Terukur:**
  - **11 berkas `.glb` baru** diimpor bersih ke Godot 4.7.2 (`GL Compatibility`, `0` error impor/shader/skrip): 2 musuh ber-rig & beranimasi penuh (7 klip NLA total), 6 arketipe botani herbal Jawa untuk 14 titik panen, 2 gerbang monumental (`gerbang_desa_jawa.glb` & `candi_bentar_jawa.glb`), serta 1 pilar reruntuhan candi (`reruntuhan_candi_jawa.glb`).
  - **Profil RTX 3050 (`1280×720`, `--disable-vsync`, 419 sampel):** **`6,06 ms` median (`165 FPS`)** dan **`6,25 ms` P95 (`160 FPS`)**, `0` leak dan `0` error saat keluar.
  - **Uji Tempur Otomatis (`--uji-tempur`):** Mpu Bahula menebas Babi Hutan & Ular Berbisa 3D beranimasi hingga kalah (`8 → 6` musuh, `exit 0`).
  - **Cadangan 2D:** `git status --short project.godot scenes/stages/Stage01_DesaGirah.tscn` kosong (100% tidak disentuh).
- **Penilaian Art Director:**
  - Dengan tuntasnya Paket 1 (6 karakter + 2 potret HUD), Paket 2 (10 tekstur gouache + rumah, balai, sungai & pepohonan rimbun), dan Paket 3 (musuh beranimasi, 14 herbal, gerbang & candi), **Stage 1 3D (*Dukuh Wates & Hutan Girah*) kini kohesif penuh dari hulu ke hilir** dan siap diuji bermain penuh oleh pemilik maupun dijadikan adegan utama tombol `[F5]`.
- **Usulan (Belum Final, Menunggu Persetujuan Pemilik):**
  - Menguji main penuh Stage 1 3D dari awal hingga 4/4 pasien sembuh & menembus Candi Bentar Utara, lalu menjadikan `Stage01_DesaGirah3D.tscn` sebagai adegan utama `[F5]` (sambil tetap menyimpan `Stage01_DesaGirah.tscn` sebagai cadangan 2D) sebelum kelak melanjutkan migrasi 3D ke Stage 2.

---

## 2. Daftar 11 Aset GLB Baru Paket 3 & Spesifikasi Teknis

Dibangun prosedural di Blender 5.3 via [17_bangun_musuh_3d_ravenswatch.py](file:///c:/Calon%20Arang/tools/wira_blender_uji/17_bangun_musuh_3d_ravenswatch.py) dan [18_bangun_herbal_dan_gerbang_ravenswatch.py](file:///c:/Calon%20Arang/tools/wira_blender_uji/18_bangun_herbal_dan_gerbang_ravenswatch.py), lengkap dengan masker tinta vertex `COLOR_0`:

| Berkas GLB | Segitiga | Mesh | Ukuran | Klip Animasi NLA / Cakupan Stage 1 |
|---|---:|---:|---:|---|
| [babi_hutan_p1.glb](file:///c:/Calon%20Arang/assets/stage1_3d/musuh/babi_hutan_p1.glb) | `1.340` | `16` | `131,3 KB` | **`Diam`, `Jalan`, `Ancang`, `Seruduk`** — tersinkron otomatis ke status AI `EnemyBoar.gd` (`PATROL`/`CHASE`/`TELEGRAPH`/`CHARGE`) |
| [ular_berbisa_p1.glb](file:///c:/Calon%20Arang/assets/stage1_3d/musuh/ular_berbisa_p1.glb) | `1.404` | `6` | `111,6 KB` | **`Diam`, `Melata`, `Patuk`** — 6 tulang punggung *smooth-skinned* S-curve + tudung kobra, mata sipit amber & lidah merah |
| [herbal_rimpang.glb](file:///c:/Calon%20Arang/assets/stage1_3d/herbal/herbal_rimpang.glb) | `764` | `3` | `31,3 KB` | `kunyit`, `temulawak`, `jahe_merah`, `kencur` (umbi rimpang + daun lebar + bunga obor diwarnai dinamis per spesies) |
| [herbal_rumput_tinggi.glb](file:///c:/Calon%20Arang/assets/stage1_3d/herbal/herbal_rumput_tinggi.glb) | `1.236` | `3` | `47,5 KB` | `serai_wangi`, `akar_alang_alang` (rumpun batang serai pucat + 12 helai menjuntai + 3 malai bunga) |
| [herbal_bunga_semak.glb](file:///c:/Calon%20Arang/assets/stage1_3d/herbal/herbal_bunga_semak.glb) | `1.264` | `3` | `76,4 KB` | `bunga_melati`, `sambiloto`, `meniran` (perdu gelap + 7 bunga bintang 5-kelopak) |
| [herbal_daun_jantung.glb](file:///c:/Calon%20Arang/assets/stage1_3d/herbal/herbal_daun_jantung.glb) | `716` | `3` | `24,1 KB` | `daun_sirih`, `pegagan` (pancang kayu rambat + 10 daun hati lebar + pucuk cerah) |
| [herbal_asam_jawa.glb](file:///c:/Calon%20Arang/assets/stage1_3d/herbal/herbal_asam_jawa.glb) | `624` | `3` | `36,8 KB` | `asam_jawa` (anakan pohon perdu + 6 polong asam cokelat menggantung) |
| [herbal_kecubung_toksik.glb](file:///c:/Calon%20Arang/assets/stage1_3d/herbal/herbal_kecubung_toksik.glb) | `908` | `4` | `55,9 KB` | `biji_kecubung` (**`!TOKSIK`** — daun hijau-plum gelap + 3 terompet Datura ungu cerah + 3 buah berduri tajam) |
| [gerbang_desa_jawa.glb](file:///c:/Calon%20Arang/assets/stage1_3d/lingkungan/gerbang_desa_jawa.glb) | `392` | `4` | `37,4 KB` | Gerbang Desa (`1600, 2610`): atap Limasan 2-undak terakota, tiang jati kembar + siku konsol, umpak batu & panji merah |
| [candi_bentar_jawa.glb](file:///c:/Calon%20Arang/assets/stage1_3d/lingkungan/candi_bentar_jawa.glb) | `1.024` | `2` | `87,5 KB` | Gapura Utara (`1600, 225`): menara kembar terbelah vertikal rata khas Candi Bentar Jawa Timur + pelipit, simbar & ratna |
| [reruntuhan_candi_jawa.glb](file:///c:/Calon%20Arang/assets/stage1_3d/lingkungan/reruntuhan_candi_jawa.glb) | `72` | `1` | `7,6 KB` | Mengganti 7 kubus polos `ReruntuhanMM` di Hutan Barat Laut menjadi pilar candi patah berlumut + bongkah batu jatuh |

---

## 3. Temuan Cacat yang Berhasil Ditangkap & Diperbaiki Saat Uji Quality Gate Paket 3

1. **Ular Rev 1 bermata terlalu bulat & lekukan badan sedikit patah (`11b`):** Diperbaiki pada Rev 2 dengan menambah alis sisik menukik tajam, mata sipit garang, tudung kobra lebih lebar, `42` cincin tubuh mulus, dan lidah merah terang; gading Babi Hutan juga dihaluskan menjadi kurva 7-titik.
2. **Tajuk pohon dekoratif menutupi `Kecubung Gunung [!TOKSIK]` (`05_kecubung_toksik_dan_sarang.png`):** Terdeteksi saat inspeksi tangkapan pertama Godot → ditambahkan penyaring koridor pandang kamera Tenggara (`Azimut +40°`) di [Stage01_DesaGirah3D.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage01_DesaGirah3D.gd) agar tidak ada pohon dekoratif yang menutup herbal maupun warga pasien.
3. **Label `GERBANG UTARA (0/4 Pasien)` sempat tertutup bilah petunjuk kamera di `04`:** Diturunkan ke `y = 3,60 m` di [Stage01_ToonBuilder3D.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage01_ToonBuilder3D.gd) sehingga terbaca bersih tepat di atas tabir segel antara dua menara Candi Bentar.

---

## 4. Tabel Quality Gate Paket 3 (Berbasis Bukti)

| Gate | Tujuan | Kriteria Terima | Bukti Sebelum (Dok 23) | Bukti Sesudah (Paket 3) | Status | Catatan |
|---|---|---|---|---|---|---|
| **QG-1 Atribusi & Legalitas** | 100% aset buatan proyek / lisensi aman | Tidak menyalin mesh atau tekstur pihak ketiga | Blokout primitif Godot | 11 GLB prosedural lokal ([17](file:///c:/Calon%20Arang/tools/wira_blender_uji/17_bangun_musuh_3d_ravenswatch.py), [18](file:///c:/Calon%20Arang/tools/wira_blender_uji/18_bangun_herbal_dan_gerbang_ravenswatch.py)) + tekstur Paket 2 | **PASS** | Aman lisensi penuh |
| **QG-2 Budaya & Botani Jawa** | Identitas hewan, herbal & candi Jawa Timur abad XI | Candi Bentar terbelah tegak + simbar + ratna; Gerbang Limasan; 6 bentuk herbal tropis Jawa berbeda | Kubus bertumpuk, papan kotak & bola seragam | Terverifikasi pada [11c](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/11c_pratinjau_herbal_dan_gerbang_paket3.png) & [12](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/12_audit_quality_gate_paket3_ravenswatch.png) | **PASS** | Kecubung toksik terbaca instan bahkan tanpa teks |
| **QG-3 Siluet Musuh & Telegraf *Ravenswatch*** | Babi & Ular terbaca ganas dari `38°`, telegraf seruduk & patuk jelas | Babi punya surai, gading terang & pose `Ancang`; Ular punya S-coil, tudung & animasi `Melata`/`Patuk` | Telur cokelat & tabung hijau kaku | Terverifikasi di [11b](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/11b_pratinjau_musuh_3d_paket3.png) & baris 1–2 [12](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/12_audit_quality_gate_paket3_ravenswatch.png) | **PASS** | Gading Babi `Y' = 0,89` kontras tajam di atas badan `0,09` |
| **QG-4 Keterbacaan Abu-Abu ($Y'$) & Koridor Pandang** | Musuh, Candi & 14 herbal menonjol tanpa warna dan bebas terhalang pohon | Seluruh 14 herbal bebas tertutup tajuk; kontras batu candi & bunga jelas | `Kecubung Gunung` tertutup tajuk pohon di `05` | Koridor pandang `Azimut +40°` aktif; `Kecubung` `Y' = 0,76`, `Candi Bentar` `+0,05` sisi terang di atas lantai hutan ([12](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/12_audit_quality_gate_paket3_ravenswatch.png)) | **PASS** | 100% herbal mudah dilihat saat eksplorasi |
| **QG-5 Stabilitas Animasi & Tempur** | Menebas musuh beranimasi hingga kalah tanpa crash/error | `--uji-tempur` selesai `exit 0` | Lolos pada blokout | `--uji-tempur`: **`UJI_TEMPUR_LOLOS \| sisa_musuh=6`**, `exit 0` | **PASS** | Tidak ada crash saat `queue_free()` musuh ber-`AnimationPlayer` |
| **QG-6 Performa RTX 3050 (Stage 1 100% Utuh)** | Tetap jauh di atas `60 FPS` setelah 100% blokout diganti | Median `≥ 90 FPS`, P95 `≥ 60 FPS`, `0` error/leak | `5,65 ms` median (`177 FPS`) | `--uji-profil-stage3d` (419 sampel): **`6,06 ms` median (`165 FPS`)**, **`6,25 ms` P95 (`160 FPS`)**, `0` leak | **PASS** | Margin `~2,75×` di atas target 60 FPS |
| **QG-7 Kompatibilitas 2D Cadangan** | `Stage01_DesaGirah.tscn` & `project.godot` tetap utuh | `git status --short` bersih | Utuh | Kosong (100% tidak berubah) | **PASS** | Fallback 2D aman |
| **QG-8 Uji Main Penuh End-to-End & Stage 2/3** | Main manual pemilik dari 0/4 hingga 4/4 pasien sembuh, menembus Gerbang Utara & migrasi Stage 2 | Pengujian langsung oleh pemilik | Belum diuji | Belum dimainkan manual oleh pemilik setelah Paket 3; Stage 2 & 3 masih 2D | **NOT TESTED** | Tidak diluluskan sebelum pemilik menguji main |

---

## 5. Saran Langkah Berikut & Saran Model AI

- **Rekomendasi Langkah Berikutnya:** Uji main penuh Stage 1 3D ([Stage01_DesaGirah3D.tscn](file:///c:/Calon%20Arang/scenes/stages/Stage01_DesaGirah3D.tscn) dengan tombol **`F6`**), lalu apabila sudah puas, kita **kunci jalur main utama `[F5]`** (termasuk alur dari Menu Utama → `Stage01_DesaGirah3D.tscn` sambil menjaga cadangan 2D aman) dan mulai menyiapkan migrasi 3D untuk **Stage 2** dengan arsitektur & aset yang sudah teruji ini.
- **Saran Model AI:** Untuk penguncian menu/alur `[F5]` atau poles ringan Stage 1, model standar cepat sudah memadai; untuk migrasi **Stage 2 3D** (arsitektur, bioma & musuh baru di Blender), gunakan kembali model penalaran kuat + visi (*high-reasoning multimodal*) agar audit visual & Quality Gate tetap ketat.
