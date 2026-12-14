# Laporan Perbaikan 3 Bug Stage 3 & Poles *Game Feel* Tempur 3D Mpu Bahula (Stage 1–3)

**Tanggal**: 14 Desember 2026  
**Mesin & GPU**: Blender 5.3 + Godot 4.7.2 (`GL Compatibility`, NVIDIA GeForce RTX 3050 6GB Laptop GPU)  
**Papan Bukti Quality Gate**: [21_audit_quality_gate_tempur_bahula_stage3.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/21_audit_quality_gate_tempur_bahula_stage3.png)

---

## 1. Ringkasan Perbaikan 3 Bug Stage 3 (+ Bonus Bug Stage 2)

| Bug yang Dilaporkan | Akar Masalah Sebelumnya | Perbaikan Permanen |
|---|---|---|
| **Wira tidak ada animasi berjalan di Stage 3** | [Stage03_PedepokanGirah3D.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage03_PedepokanGirah3D.gd) memetakan `"lari"` (padahal klip `wira_p1.glb` adalah `Sprint`), tidak mengecek `is_sprinting`, dan membaca `facing_dir` alih-alih `last_move_dir` sehingga Wira membeku di `Diam` menghadap Selatan. | Disatukan ke [Stage3D_HeroAnimFX.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage3D_HeroAnimFX.gd): memetakan `Diam / Jalan / Sprint / Periksa`, memutar badan dari `velocity` & `last_move_dir`, serta menyetel `speed_scale` proporsional. |
| **Animasi berjalan di Stage 3 berbeda dari Stage 1 & 2** | Stage 3 mengecek ambang kecepatan mentah `bspd > 4,6 m/dtk` (padahal jalan normal Bahula `275 px/dtk = 6,25 m/dtk`), sehingga jalan biasa langsung memutar klip `Sprint` tanpa `speed_scale` dan tanpa `Dash`. | [Stage3D_HeroAnimFX.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage3D_HeroAnimFX.gd) dipakai seragam oleh **Stage 1 3D, Stage 2 3D, dan Stage 3 3D** dengan pengecekan `is_sprinting`, `_dash_timer`, dan `speed_scale` identik 100%. |
| **Bahula tidak bisa menyerang di Stage 3** | Stage 3 mengintip jalur node salah `"SlashVisual"` (bukan `"AttackPivot/SlashVisual"`), tidak melakukan *force-restart* animasi, dan rotasi `AttackPivot` di 2D rentan meleset 1 frame fisika saat langsung berbalik. | Dihubungkan langsung lewat sinyal `EventBus.bahula_attack_performed` + *Direct Physics Query* seketika di [PlayerBahula.gd](file:///c:/Calon%20Arang/scripts/entities/PlayerBahula.gd) (berfungsi mulus untuk musuh, Batu Segel, maupun membelah proyektil teluh!). |
| **Bonus: Sprint Wira di Stage 2** | [Stage02_HutanSendang3D.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage02_HutanSendang3D.gd) juga salah memetakan `"lari"` alih-alih `"sprint"`. | Teratasi otomatis oleh [Stage3D_HeroAnimFX.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage3D_HeroAnimFX.gd) dan terverifikasi lewat `--uji-tempur-stage2`. |

---

## 2. Koreografi Tarung Mpu Bahula & Sistem *Hit-Stun* 100% HP

### 2.1. Kombo 3 Tahap Berulang (`1 → 2 → 3 → 1`) + 2 Postur Menyerang
Diperbarui pada [11_bangun_bahula_p1_dan_potret.py](file:///c:/Calon%20Arang/tools/wira_blender_uji/11_bangun_bahula_p1_dan_potret.py) → [bahula_p1.glb](file:///c:/Calon%20Arang/assets/stage1_3d/karakter/bahula_p1.glb) (**10 klip NLA** + bilah keris/parang utuh menyatu tanpa celah ke hulu) dan [PlayerBahula.gd](file:///c:/Calon%20Arang/scripts/entities/PlayerBahula.gd):

| Tahap | Jurus | Klip NLA Diam *(Menunduk Maju)* | Klip NLA Gerak *(Tubuh Agak Tegak)* | Damage | Jangkauan | Cooldown | Pantul & *Hit-Stun* | Jejak Visual 3D |
|---|---|---|---|---:|---:|---:|---|---|
| **Hit 1** | **Tebas Kiri** | `TebasKiri_Diam` | `TebasKiri_Gerak` | `18` | `78 px` (`±72°`) | `0,30 dtk` | `285 px/dtk` · `0,36 dtk` | Sabit emas-krem menyapu kanan → kiri |
| **Hit 2** | **Tebas Kanan** | `TebasKanan_Diam` | `TebasKanan_Gerak` | `20` | `78 px` (`±72°`) | `0,30 dtk` | `300 px/dtk` · `0,38 dtk` | Sabit emas-oranye menyapu balik kiri → kanan |
| **Hit 3** | **Tusuk Depan** | `Tusuk_Diam` | `Tusuk_Gerak` | **`26`** | **`102 px`** (`±38°`) | `0,42 dtk` | `380 px/dtk` · `0,50 dtk` + **Pecah *Poise*** | Tombak kilat runcing + cincin kejut |

- **Postur Menyerang Diam (`*_Diam`)**: Tubuh Mpu Bahula condong/menunduk mantap ke depan dengan kuda-kuda rendah + langkah dorong aman (*micro-lunge* yang otomatis berhenti sebelum jarak `44 px` dari musuh agar tidak menabrak badan musuh).
- **Postur Menyerang Sambil Berjalan / Sprint (`*_Gerak`)**: Tubuh tetap berdiri lebih tegak dengan langkah lincah aktif (`84%` kecepatan gerak).
- **Jendela Sambung Kombo & *Input Buffer***: Jendela kombo `0,95 dtk` (terus berulang `1 → 2 → 3 → 1`), *input buffer* `0,14 dtk`, serta bonus taktis **membelah proyektil kabut teluh** (`TEBAS KABUT!`) di udara.

### 2.2. Pantulan, *Hit-Stun* & *Interrupt* pada Seluruh 6 Musuh
Diimplementasikan melalui `take_combat_damage(...)` dan `is_hitstunned()` (tetap kompatibel mundur dengan `take_damage(amount, kb_dir)`) pada:
- [EnemyBoar.gd](file:///c:/Calon%20Arang/scripts/entities/EnemyBoar.gd) — terpental & berhenti di jalur, membatalkan `TELEGRAPH`, Hit 3 mematahkan `CHARGE` (`TERHENTI!`).
- [EnemySnake.gd](file:///c:/Calon%20Arang/scripts/entities/EnemySnake.gd) & [EnemyShadow.gd](file:///c:/Calon%20Arang/scripts/entities/EnemyShadow.gd) — terpental mundur + hitbox kontak nonaktif total selama *hit-stun* + jeda serang balik `+0,22 dtk`.
- [EnemyMuridTeluh.gd](file:///c:/Calon%20Arang/scripts/entities/EnemyMuridTeluh.gd) — terpental mundur + seluruh serangan langsung membatalkan rapal `CASTING` (`RAPAL BATAL!`).
- [EnemyPenjagaRimbun.gd](file:///c:/Calon%20Arang/scripts/entities/EnemyPenjagaRimbun.gd) & [EnemyRohLipyakara.gd](file:///c:/Calon%20Arang/scripts/entities/EnemyRohLipyakara.gd) — terpental & berhenti saat berjalan/mengejar; saat ancang berat (`WINDUP`/`TELEGRAPH`), Hit 1–2 memperlambat ancang dan **Hit 3 (`Tusuk Depan`) memecah *poise* & membatalkan ancang (`TERHENTI!`)**.

### 2.3. Efek Visual *Game Feel* 3D Stage 1–3
Tersentralisasi di [Stage3D_HeroAnimFX.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage3D_HeroAnimFX.gd) dan terpasang di [Stage01_DesaGirah3D.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage01_DesaGirah3D.gd), [Stage02_HutanSendang3D.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage02_HutanSendang3D.gd), dan [Stage03_PedepokanGirah3D.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage03_PedepokanGirah3D.gd):
- 3 bentuk jejak serangan 3D berbeda (sabit kiri, sabit kanan, tombak tusuk runcing + cincin kejut),
- *Pool* 18 percikan benturan 3D (tanpa alokasi node saat bertarung),
- *Micro hit-stop* animasi (`36–50 ms`) & *micro camera punch* halus saat hantaman masuk,
- Reaksi *flinch* mundur 3D pada tubuh musuh saat kena tebas,
- Cincin debu emas *Dash* & cincin kilau hijau-emas naik saat pasien disembuhkan.

---

## 3. Tabel Quality Gate Berbasis Bukti

| Kode | Aspek Uji | Kriteria Penerimaan | Bukti Nyata (Godot 4.7.2 · RTX 3050) | Status |
|---|---|---|---|---|
| **QG-1** | **Animasi & Rotasi Wira Stage 3** | Wira memutar `Jalan` / `Sprint` dengan `speed_scale > 1,0` dan memutar arah badan. | `--uji-tempur-stage3`: `QG1_wira=true(jalan/sprint,yaw=1.53)` + foto [01_wira_jalan_stage3.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/uji_tempur_stage3/01_wira_jalan_stage3.png) | **PASS** |
| **QG-2** | **Konsistensi Jalan Stage 1–3** | Jalan biasa Bahula memutar `Jalan` (bukan `Sprint`), Shift memutar `Sprint`, seragam di Stage 1–3. | `--uji-tempur-stage3`: `QG2_walk=true(jalan/sprint)`, Stage 1 & 2 memakai `Stage3DHeroAnimFX` yang sama (`wira_walk=jalan`, `wira_sprint=sprint`) | **PASS** |
| **QG-3** | **Kombo 3 Tahap × 2 Postur** | Urutan `TebasKiri → TebasKanan → Tusuk → TebasKiri`, postur `Diam` menunduk vs `Gerak` tegak. | `--uji-tempur-stage3`: `QG3_combo=true(tebaskiri_diam->tebaskanan_diam->tusuk_diam->tebaskiri_gerak)` + 6 render Blender + 4 foto in-engine | **PASS** |
| **QG-4** | **Duel 100% HP Utuh (Stage 1–3)** | Musuh terpental, terhenti di jalur, dan kalah dengan `bahula_hp == 100` (0 damage diterima). | **Stage 1**: Babi Hutan gugur `bahula_hp=100`; **Stage 2**: Penjaga Rimbun gugur `bahula_hp=100`; **Stage 3**: Murid Teluh & Roh Penjaga gugur `hp=100/100` | **PASS** |
| **QG-5** | **Tebas Batu Segel & Regresi Stage 3** | Tebasan menonaktifkan Batu Segel; alur 3 segel + Mulut Gua tetap 100% utuh, `0` error. | `--uji-tempur-stage3`: `QG5_segel=true`; `--uji-stage3-segel`: `rates=[100, 75, 50, 30] \| roh_telegraph=true \| gate_open=true \| dying=4` | **PASS** |
| **QG-6** | **Performa GPU RTX 3050** | Median `>= 90 FPS` pada Stage 3 3D dengan efek tempur aktif. | `--disable-vsync -- --uji-profil-stage3` (`375` sampel): **`6,67 ms` median (`150 FPS`)**, `p95 = 9,19 ms`, `fps_engine = 155`, `0` error | **PASS** |
