# Laporan Implementasi & Quality Gate — Pembatas Dunia Stage 3 & Rombak Boss Pertaubatan Stage 4

- **Proyek:** Husada Girah (Calon Arang) — Godot 4.7.2 (`GL Compatibility`, NVIDIA RTX 3050 6GB Laptop GPU)
- **Tanggal:** 17 Desember 2026
- **Batasan Ruang Lingkup:** Sistem kombo/VFX tempur Mpu Bahula sengaja **tidak diubah** sesuai arahan pengguna (hemat kuota).

---

## 1. Ringkasan Perubahan Terpasang

### A. Stage 3 — Pembatas Dunia Luar 3 Zona Bertahap
- **[Stage03_ToonBuilder3D.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage03_ToonBuilder3D.gd)** & **[Stage03_PedepokanGirah3D.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage03_PedepokanGirah3D.gd)**:
  - **Zona 1 (Babak 1 — Tepi Inti Desa Girah, Barat/Timur/Selatan):** Karpet lantai hutan senja, pagar kayu-bambu rendah, dan sabuk pohon tropis + rumpun bambu + semak pisang bertint senja berlapis (menyambung alami dari hutan Stage 2; celah Gapura Selatan tetap terbuka).
  - **Zona 2 (Babak 2 — Tepi Pelataran Pedepokan, Barat/Timur):** Tembok batu candi tua runtuh berundak yang menyambung langsung ke pangkal Tebing Ngarai Utara, dibingkai reruntuhan candi, punggung tebing vulkanik, dan pohon kamboja gelap berkabut.
  - **Zona 3 (Belakang Tebing Ngarai Utara):** Tebing batu lapis belakang & kamboja meranggas menutup total sudut atas peta di belakang Mulut Gua Kala Gandamayu.
  - **Kamera-Aman (`+40°` SE):** Sisi Selatan & Timur menggunakan profil bertingkat rendah di tepi dekat jalan sehingga tidak pernah menghalangi siluet pemain (`265` node pembatas).

### B. Stage 4 — Rombak Boss Calon Arang (*Opsi B: Break & Purify*, 3 Fase Tanpa Pilar)
- **[EventBus.gd](file:///c:/Calon%20Arang/autoload/EventBus.gd)** & **[GameManager.gd](file:///c:/Calon%20Arang/autoload/GameManager.gd)**: Menambahkan `boss_resolve_hp` / `boss_resolve_max`, `boss_vulnerable_duration = 24.0`, serta sinyal `boss_resolve_changed`, `boss_stagger_state_changed`, `boss_potion_thrown`, `boss_repented`, dan `stage4_ratna_briefing_requested`.
- **[CalonArangBoss.tscn](file:///c:/Calon%20Arang/scenes/entities/CalonArangBoss.tscn)** & **[CalonArangBoss.gd](file:///c:/Calon%20Arang/scripts/entities/CalonArangBoss.gd)**:
  - Calon Arang aktif bergerak/melayang, berpindah tempat lewat *Shadow Blink*, dan melancarkan 3 pola bertelegrap (*Kipas Teluh*, *Lingkaran Kutukan*, dan *Gelombang Tolak Kabut / Abyssal Pulse*).
  - Tebasan Mpu Bahula menguras langsung **Bilah Amarah** (`100` / `130` / `160`) hingga Calon Arang tersungkur (*Stagger* 24 detik).
  - Menambahkan `PurifyThrowZone` (`Area2D`, radius `340 px`, layer `32`) khusus interaksi **`[E]` Lempar Penawar Suci** oleh **Tabib Wira**.
- **[Stage04_AltarDurga.tscn](file:///c:/Calon%20Arang/scenes/stages/Stage04_AltarDurga.tscn)**, **[Stage04_AltarDurga.gd](file:///c:/Calon%20Arang/scripts/stages/Stage04_AltarDurga.gd)**, **[Stage04_ToonBuilder3D.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage04_ToonBuilder3D.gd)**, & **[Stage04_AltarDurga3D.gd](file:///c:/Calon%20Arang/scripts/stage3d/Stage04_AltarDurga3D.gd)**:
  - Menghapus 2 Pilar Segel agar aula tengah 100% lega untuk duel langsung.
  - Saat Calon Arang *Stagger*, kabut pemisah (`FogBarrier`) padam instan (`collision_layer = 0`), lingkaran jarak lempar hijau-emas muncul di sekeliling Calon Arang, dan Tabib Wira berlari masuk aula lalu menekan `[E]` untuk melempar **Botol Penawar Suci 3D melengkung**.
  - **Safe Auto-Retreat:** Ketika fase berganti atau timer 24 detik habis saat Wira masih di aula gua, mantra pelindung Ratna menarik halus Tabib Wira kembali ke Serambi (`y = 1235`) sebelum `FogBarrier` kembali menutup (`collision_layer = 2`).
  - Di akhir Fase 3, Calon Arang masuk state **Bertobat** (`is_repented = true`, animasi `Kalah`, cahaya gua menjadi fajar emas-hijau) sebelum transisi ke Epilog.

### C. Perbaikan Kesinambungan Cerita (Ratna Manggali & Mpu Bharada)
- Mengganti NPC fisik `MpuBharada` di dalam gua Stage 4 menjadi **[RatnaManggali](file:///c:/Calon%20Arang/scripts/entities/RatnaManggali.gd)** (`ratna_manggali_p1.glb`, 2 klip NLA `Diam`/`Sapa`) di samping **Batu Prasasti Mantra Titipan Mpu Bharada** ([SacredSanctuary.gd](file:///c:/Calon%20Arang/scripts/components/SacredSanctuary.gd)).
- Memperbarui dialog pembuka Stage 4, tombol HUD `"Ratna"`, Pill Boss `"Fase X/3 · Amarah"`, dan teks Epilog di [GameHUD.gd](file:///c:/Calon%20Arang/scripts/ui/GameHUD.gd) serta arah panah [QuestPointer.gd](file:///c:/Calon%20Arang/scripts/components/QuestPointer.gd). Aset `mpu_bharada_p1.glb` & `potret_bharada_p1.png` tetap tersimpan dan tampil pada Epilog.

---

## 2. Tabel Quality Gate Berbasis Bukti (Godot 4.7.2 · RTX 3050)

| Gate | Perintah / Bukti | Hasil Terukur | Status |
| :--- | :--- | :--- | :---: |
| **Stage 3 — Pembatas Dunia 3 Zona** | `--uji-border-stage3` + 4 gambar `docs/studi_blender_jalur1/uji_border_stage3/01..04.png` | `UJI_BORDER_STAGE3_LOLOS \| border_nodes=265`, 0 lantai kosong di tepi Barat/Timur/Selatan & Ngarai, 0 oklusi kamera `+40°` | **PASS** |
| **Stage 3 — Regresi Segel & Performa** | `--uji-stage3-segel` & `--uji-profil-stage3` | `144 FPS` (`med = 6,94 ms, p95 = 7,14 ms`), `0` error | **PASS** |
| **Stage 4 — Boss *Break & Purify* & Anti-Stuck** | `--uji-stage4-boss` | `GLB(ok=true ca=4 ratna=2 wk=true durga=true)`, `QG1(pil=0)=true`, `QG2(stag=true fogOpen=true)=true`, `QG3(int=true p=2 y=1235 fogCls=true thr=1)=true`, `QG4(toY=1235 fogCls=true rec=true)=true`, `QG5(p3=true rep=true won=true)=true` | **PASS** |
| **Stage 4 — Audit Visual & Dialog Ratna** | `--uji-stage4-3d` (`docs/studi_blender_jalur1/uji_stage4_3d/00..04.png`) | Dialog Ratna bersih (tombol HUD `"Ratna"`), Prasasti Mantra terlihat tegas, Duel tanpa pilar + Bilah Amarah, Stagger + Kabut Padam + Botol Penawar Suci 3D melengkung terbaca jelas | **PASS** |
| **Stage 4 — Performa GPU** | `--disable-vsync -- --uji-profil-stage4` | `144 FPS` (`med = 6,94 ms, p95 = 10,53 ms, fps_engine = 140`), `0` error | **PASS** |

---

## 3. Pertajaman Desain Final Boss Calon Arang V2 & Potret 3D Ratna Manggali

- **Skrip Blender 5.3:** [41_pertajam_calon_arang_dan_potret_ratna.py](file:///c:/Calon%20Arang/tools/wira_blender_uji/41_pertajam_calon_arang_dan_potret_ratna.py)
- **Model Final Boss Calon Arang V2 ([calon_arang_p1.glb](file:///c:/Calon%20Arang/assets/stage4_3d/boss/calon_arang_p1.glb) — 11 tulang, 4 klip NLA):**
  - Tinggi & skala lebih agung (`1.12×`, ~3,3 m melayang) agar terasa mengintimidasi saat berduel langsung melawan Mpu Bahula.
  - Menambahkan **Prabhamandala Lidah Api Teluh Belakang** (cincin + 9 lidah api melengkung pada tulang `Prabhamandala`) yang warnanya berubah dinamis per fase di Godot (**Ungu Fase 1 → Crimson-Violet Fase 2 → Bara Merah-Api Fase 3 → Kuning Retak saat *Stagger* → Padam/Damai saat *Bertobat***).
  - Mempertajam **Mahkota *Jamang* 3-Puncak & *Sumping* Telinga Emas**, permata *urna* menyala di dahi, kerah *badong* bersayap berlis emas, selendang *sampur* melebar, 11 helai surai rambut berombak, cakar *Kuku Pancanaka*, serta **Kitab Lipyakara terbuka berlontar** (sampul merah tua + daun lontar emas + 3 serpih rune melayang) yang otomatis hilang saat Calon Arang bertobat.
  - **Menghilangkan gelembung bola ungu buram (`SphereMesh`)** yang sebelumnya menutupi wajah & mahkota Calon Arang, digantikan cincin rune bawah yang membingkai rok/kaki sehingga wajah & siluet boss 100% terbaca tajam dari kamera `38°`.
  - **Eskalasi Pola Lingkaran Kutukan 3 Fase** di [CalonArangBoss.gd](file:///c:/Calon%20Arang/scripts/entities/CalonArangBoss.gd): Fase 1 tunggal → Fase 2 pola silang kanan-kiri → Fase 3 pola segitiga mengepung.
- **Potret 3D Cel-Shaded Bertinta Baru (`256×256`, `#231815`):**
  - **[potret_ratna_p1.png](file:///c:/Calon%20Arang/assets/stage3_3d/ui/potret_ratna_p1.png)** (terhubung permanen via `const RATNA_PORTRAIT_3D = preload(...)` di [CharacterPortraitControl.gd](file:///c:/Calon%20Arang/scripts/ui/CharacterPortraitControl.gd) — otomatis tampil seragam di Dialog Stage 3, Dialog Stage 4, & Epilog!).
  - **[potret_calon_arang_p1.png](file:///c:/Calon%20Arang/assets/stage4_3d/ui/potret_calon_arang_p1.png)** diperbarui dari model Calon Arang V2.
- **Verifikasi Ulang:** `Godot --headless --import` exit code `0`, `UJI_STAGE4_BOSS_LOLOS` (`0` error), seluruh 5 tangkapan visual [uji_stage4_3d/00..04.png](file:///c:/Calon%20Arang/docs/studi_blender_jalur1/uji_stage4_3d/02_duel_langsung_bahula_calon_arang.png) terverifikasi tajam!

---

## 4. Penyetelan Kesulitan Final Boss (Mode Lebih Menantang)

- **Bilah Amarah (HP Boss):** Naik menjadi **180 / 230 / 290** (Fase 1 / 2 / 3), durasi *Stagger* lebih ketat (**20 detik**), dan pemulihan saat waktu habis naik menjadi **60%**.
- **Kecepatan & Agresivitas Serangan ([CalonArangBoss.gd](file:///c:/Calon%20Arang/scripts/entities/CalonArangBoss.gd)):**
  - Kecepatan melayang naik ke **138 / 164 / 192 px/dtk**; *Shadow Blink* lebih cepat (**4,6 / 3,9 / 3,2 dtk**) dan segera menembakkan gelombang teluh balasan (`0,42 dtk` setelah berpindah).
  - **Kipas Teluh:** **4 / 5 / 7 bola**, kecepatan **265 / 290 / 315 px/dtk**, interval **2,05 / 1,80 / 1,55 dtk**, damage **14 / 16 / 18**.
  - **Lingkaran Kutukan:** Interval lebih rapat (**3,40 / 2,75 / 2,20 dtk**) & telegrap lebih cepat (**1,35 / 1,20 / 1,08 dtk**).
  - **Gelombang Tolak Kabut (*Abyssal Pulse*):** Radius **205 px** (visual 3D ikut menyesuaikan `4,66 m`), windup **0,78 / 0,70 / 0,62 dtk**, cooldown **3,8 / 3,4 / 2,9 dtk**, damage **18 / 20 / 23**.
- **Pengawal Altar & Wabah ([Stage04_AltarDurga.gd](file:///c:/Calon%20Arang/scripts/stages/Stage04_AltarDurga.gd)):** Fase 1 Bayangan Kabut (HP 55), Fase 2 Murid Teluh Altar proyektil kembar (HP 65), Fase 3 **2 pengawal sekaligus** (Roh Penjaga HP 80 + Bayangan Kabut HP 55); laju Wabah **0,38 / 0,44 / 0,52 %/dtk**.
