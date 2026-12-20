# Master Plan Dunia & Level: Husada Girah (Stage 1 – Stage 4 Terhubung)

Dokumen ini menjadi cetak biru utama untuk menyatukan seluruh perjalanan **Tabib Wira** dan **Mpu Bahula** dari wilayah pinggiran terluar Kerajaan Kahuripan hingga jantung kutukan Calon Arang di Altar Kuil Durga, dengan **Stage 1 yang sudah selesai** terintegrasi penuh sebagai pondasi visual, skala, dan geografi.

---

## 1. Ringkasan 6 Keputusan Desain

| Aspek | Keputusan Final |
| :--- | :--- |
| **Urutan Wilayah (4 Stage)** | **Stage 1:** Dukuh Wates *(pinggiran luar, peta S1 sudah jadi)* → **Stage 2:** Hutan Bambu & Sendang Hulu → **Stage 3:** Inti Desa Girah & Pedepokan Calon Arang → **Stage 4:** Setra Gandamayu & Altar Kuil Durga *(Boss)* |
| **Keterhubungan Peta** | 4 scene Godot terpisah dengan **Kontinuitas Batas Ketat (*Border-to-Border*)**: gerbang Utara Stage N = gerbang Selatan Stage N+1; sungai, sabuk bambu, dan jalan menyambung lintas batas + peta progres rute pada transisi stage |
| **Skala & Struktur Denah** | **Stage 1–3:** seragam `3200 × 4220` (jalur organik *Catmull-Rom* bercabang & melingkar, 100% vektor SVG) • **Stage 4:** kompak `2400 × 2400` (fokus arena Boss Fight agar *switch* kamera cepat & intens) |
| **Gradasi Atmosfer 4 Babak** | **S1:** Sore Hangat → **S2:** Teduh Lembap Bambu-Air → **S3:** Senja Muram Berkabut → **S4:** Malam Purnama Merah-Ungu (semua satu keluarga tinta `#312c28` & *cel-shading* kiri-atas `PANDUAN_GAYA.md`) |
| **Inventori & Alkimia** | **Carry-Over** sisa stok herbal & koleksi penemuan Lontar antar-stage (dengan *checkpoint* stok masuk stage agar aman saat *Retry* / *Pilih Stage*); **Kuali Portabel (`R`)** selalu aktif di semua stage (`Meja Alkimia` di posko S2–S4 memberi bonus jeda wabah penuh `0%`) |
| **Aset & Penyelarasan** | Stage 1 tetap memakai denah & aset yang sudah terverifikasi (hanya penyelarasan nama/teks ke **Dukuh Wates**); Stage 2–4 dibangun dengan paket aset SVG vektor gaya Girah lengkap (bangunan, bioma, musuh, NPC, & 27 herbal baru → **40/40 herbal**) |

---

## 2. Arsitektur Dunia Terhubung (*Border-to-Border Continuity*)

Perjalanan bergerak konsisten dari **Selatan (pinggiran luar sehat)** menuju **Utara (pusat sumber wabah teluh)**. Setiap transisi gerbang memindahkan pemain ke sisi seberang gerbang yang sama di stage berikutnya.

```mermaid
flowchart LR
    S1["Stage 1: Dukuh Wates\n(3200x4220 • Sore Hangat)\nWabah 10% • 4 Pasien"] -->|"Gerbang Utara x=1600\n+ Sungai Timur & Bambu Barat"| S2["Stage 2: Hutan Bambu & Sendang Hulu\n(3200x4220 • Teduh Lembap)\nWabah 20% • 5 Pengungsi"]
    S2 -->|"Gerbang Utara x=1600\n+ Jalan Batu Tua ke Girah"| S3["Stage 3: Inti Desa Girah & Pedepokan\n(3200x4220 • Senja Berkabut)\nWabah 25% • 6 Warga + 3 Segel"]
    S3 -->|"Gerbang Pedepokan x=1600\n+ Tembok Candi & Beringin"| S4["Stage 4: Setra Gandamayu & Altar Durga\n(2400x2400 • Malam Purnama)\nWabah 20% • Boss 3 Fase"]
```

### Matriks Kontinuitas Geografis Antar-Batas

| Elemen Geografis | Tepi Utara Stage 1 (`y≈180`) | Tepi Selatan → Utara Stage 2 (`y≈4040 → 180`) | Tepi Selatan → Utara Stage 3 (`y≈4040 → 180`) | Tepi Selatan → Utara Stage 4 (`y≈2240 → 200`) |
| :--- | :--- | :--- | :--- | :--- |
| **Jalan Utama & Gerbang** | `NorthGate` kayu-batu berpelita di `x=1600` | Masuk dari `SouthGate` kayu-batu `x=1600` → naik lewat Posko & Sendang → keluar `NorthGate` gapura batu tua `x=1600` | Masuk dari Gapura Selatan Desa Girah `x=1600` → melintasi pemukiman & Pedepokan → keluar Gerbang Belakang Pedepokan `x=1600` | Masuk dari Gapura Setra Gandamayu `x=1200` → Posko Mantra Mpu Bharada → lurus ke Altar Kuil Durga `x=1200` |
| **Sistem Air (Sungai → Hulu)** | Sungai melengkung masuk dari sudut Timur Laut (`x≈3160, y≈720`) turun ke Tenggara | Sungai masuk di Tenggara (`x≈2650..2950`) → **bermuara di Kolam Sendang Hulu** (Timur-Tengah) & **Sendang Berkabut** (Timur Laut) | Aliran mengecil menjadi parit/selokan batu berlumut gelap di sisi timur Desa Girah (kering berkabut di pelataran Pedepokan) | Kering total; digantikan kabut teluh ungu dan bara tungku kemenyan di sekitar Altar |
| **Vegetasi Barat** | Rumpun Bambu di Barat (`x=220..1120`) + Reruntuhan Batu di Barat Laut | Sabuk bambu langsung menyambung di Barat Selatan lalu menebal menjadi **Labirin Hutan Bambu Pekat** (Barat Laut) | Bambu meranggas/kelabu bercampur pohon kamboja & tembok batu tua Desa Girah | Pohon beringin tua raksasa, akar menjalar, dan semak kering Setra Gandamayu |
| **Jejak Arsitektur** | Pagar kayu desa + reruntuhan batu kuno di Barat Laut | Pagar bambu posko pengungsi + patung/talud batu Sendang + gapura batu batas Girah | Rumah kayu Desa Girah muram + gapura bata-batu + pelataran ubin candi Pedepokan | Pagar batu candi, nisan kuno Setra Gandamayu, 2 Pilar Segel, dan Altar Dewi Durga |

---

## 3. Gradasi Atmosfer & Palet 4 Babak (`PANDUAN_GAYA.md`)

Seluruh stage mengunci garis tinta hangat `#312c28`, *cel-shading* hangat dari kiri-atas, skala tokoh `0.76×` (`128×128`), dan kontras tinggi antara lantai yang tenang vs siluet herbal/karakter.

| Babak | Stage | Waktu & Suasana | Lantai Zona Aman | Lantai Zona Bahaya | Aksen Cahaya & Kabut |
| :---: | :--- | :--- | :--- | :--- | :--- |
| **I** | Stage 1 — Dukuh Wates | Sore Hangat *(sudah jadi)* | Oker tanah hangat `#b8a678` | Hijau pinus teduh `#546b55` | Pelita ambar `#D4A017`, kabut tipis khusus di Gerbang Desa |
| **II** | Stage 2 — Hutan Bambu & Sendang Hulu | Teduh Lembap Menjelang Senja | Rumput lumut lembap `#8e9e6e` | Hijau-teal rimba `#3b5249` & abu-ungu sendang `#423d54` | Pantulan air toska `#4c969b`, pelita tenda hangat, kabut ungu tipis di Timur Laut |
| **III** | Stage 3 — Inti Desa Girah & Pedepokan | Senja Muram Berkabut | Tanah lembap redup `#7d735e` + ubin lorong | Batu candi gelap `#383244` | Anglo bara oranye `#d97832`, pendaran ungu 3 Batu Segel (`#8b4cb8`), kabut melayang pekat |
| **IV** | Stage 4 — Setra Gandamayu & Altar Durga | Malam Purnama Mencekam | Lingkaran suci batu hangat `#5a5244` + emas `#e8c45a` | Pelataran batu candi malam `#252030` | Sinar purnama perak-biru, lingkaran mantra emas Mpu Bharada vs aura teluh merah-ungu Calon Arang |

---

## 4. Rancangan Detail Tiap Stage

### 4.1 Stage 1 — Dukuh Wates (Perbatasan Luar Kahuripan) `[SUDAH JADI • 3200×4220]`

> *Denah Stage 1 (3200×4220) telah terimplementasi di scenes/stages/Stage01_DesaGirah.tscn dan scenes/stages/Stage01_Lingkungan.tscn.*

- **Konteks Cerita (Diselaraskan):** Tabib Wira dan Mpu Bahula tiba dari arah Barat Daya (jalan Kerajaan Kahuripan) di **Dukuh Wates**, dusun terluar sebelum memasuki kawasan Hutan & Desa Girah. Wabah baru saja merembes lewat angin utara sehingga kadar awal masih rendah (**Wabah `10%`**, laju **`+0.1625%/dtk`**, Kuali jeda `0%`).
- **Status Implementasi:** Denah `3200×4220`, pagar palisade melengkung, `Gerbang Desa (1600, 2610)`, sungai berkelok + `Jembatan Utara (y=1580)` & `Jembatan Selatan (y=2110)`, 6 rumah + `SumurBersama`, 5 papan petunjuk, animasi 8-arah Wira/Bahula, bubarnya hewan buas saat 4/4 sembuh, dan AI pengikut pasca-sembuh **sudah selesai & lulus verifikasi Godot 4.7.2**.
- **Penyesuaian Ringan Saat Eksekusi Fase A:** Hanya menyelaraskan teks/label dari *"Desa Girah"* menjadi *"Dukuh Wates (Perbatasan Girah)"* di intro feedback, papan petunjuk, minimap title, dan `NorthGate` → `"Menuju Stage 2: Hutan Bambu & Sendang Hulu"` (tanpa mengubah geometri/aset peta!).
- **Isi Terpasang:**
  - **4 Pasien (Zona Aman — Dukuh Wates):**
    1. *Pak Kartono* (`demam_panas`, `mual_perut`) — Rumah Utara
    2. *Mbok Sari* (`batuk_kabut`, `luka_ruam`) — Rumah Barat
    3. *Nyi Warni* (`menggigil_beku`, `bengkak_sendi`) — Rumah Barat Daya
    4. *Kang Jaka* (`demam_panas`, `racun_darah`, `igau_resah`) — Rumah Timur
  - **14 Node Herbal (13 Jenis Unik — semua sudah punya SVG):**
    - *Desa (2):* `kunyit`, `asam_jawa` (+ Starter Pack awal `kunyit×2`, `asam_jawa×2`)
    - *Hutan/Bambu Barat (3):* `jahe_merah`, `daun_sirih`, `kencur`
    - *Tepi Sungai & Seberang Jembatan (3):* `temulawak`, `pegagan`, `meniran`
    - *Reruntuhan Barat Laut (3):* `akar_alang_alang`, `sambiloto`, `bunga_melati`
    - *Sarang Babi Timur Laut (3):* `sambiloto`, `biji_kecubung [! TOKSIK]`, `serai_wangi`
  - **8 Musuh (Hutan — bubar tenang saat 4/4 sembuh):** 4× *Babi Hutan Liar* + 4× *Ular Berbisa*.

---

### 4.2 Stage 2 — Hutan Bambu & Sendang Hulu `[RENCANA • 3200×4220]`

- **Konteks Cerita:** Menembus Gerbang Utara Dukuh Wates, Wira dan Bahula tiba di kawasan **Hutan Bambu & Sendang Hulu** — mata air jernih yang menjadi hulu sungai Stage 1. Warga yang melarikan diri dari Desa Girah mendirikan **Posko Pengungsi** berpagar bambu di selatan sendang, namun wabah membawa gejala lebih berat (*Keracunan Bisa Gelap*, *Nyeri Kepala Menusuk*, *Igau Resah*). Di utara, rimba bambu dijaga **Penjaga Rimbun** (akar tercemar teluh) dan **Murid Teluh Awal** yang meracuni tepi Sendang Berkabut.
- **Parameter Balancing:** Wabah awal **`20%`**, laju **`+0.42%/dtk`** *(dikalibrasi untuk peta `3200×4220` agar setara ritme Stage 1)*; Kuali Portabel (`R`) melambatkan laju ke `25%`, sedangkan meracik di **Meja Alkimia Posko** menjeda penuh (`0%`).
- **Objektif Menang:** Sembuhkan **5 Pengungsi Girah** → kabut gerbang utara mereda, musuh hutan/teluh lenyap, Wira mengikuti Bahula (atau berjalan bersama) melintasi **Gerbang Batu Utara (`x=1600, y=180`) menuju Stage 3 (Inti Desa Girah)**.

#### Denah Konseptual Organik Stage 2 (`3200 × 4220`)
```text
                        [GERBANG UTARA -> STAGE 3: DESA GIRAH]
                                    (x=1600, y=180)
  +========================================||========================================+
  | [BARAT LAUT: RUMPUN BAMBU PEKAT]       ||      [TIMUR LAUT: SENDANG BERKABUT]    |
  |   (Labirin Bambu Melingkar)            ||        ~~~ Kolam Sendang Atas ~~~      |
  |   (x) Penjaga Rimbun #1                ||        (x) Murid Teluh Awal #1         |
  |   [*] Brotowali   [*] Bangle           ||        [*] Biji Pala  [!] Kecubung     |
  |      \                                 ||       /                                |
  |   (x) Penjaga Rimbun #2                ||   (x) Murid Teluh #2 (Jembatan Batu)   |
  |   [*] Daun Kelor  [*] Temu Kunci       ||   [*] Kumis Kucing  [*] Lengkuas       |
  |        \_____ jalur melingkar ________/||\_______ jalur tepi sendang ____/       |
  |                                       /  \                                       |
  |=== PAGAR BAMBU POSKO ===============[GERBANG POSKO x=1600, y=2480]=== TEPI AIR ==|
  |                                        ||                             ~~~        |
  |  [Tenda P1 Ki Taruna]   [Tenda P2]     ||     [Kolam Sendang Hulu]   ~~~         |
  |   [H] Temu Ireng        Nyi Sekar      ||      (Sumber Sungai S1!)  ~~~          |
  |   [H] Daun Salam        [H] Lempuyang  ||      [Pendapa P5 Ki Jaya]  ~~~         |
  |        \___ jalur lingkar posko _______||____/  [H] Pegagan          ~~~         |
  |                                        ||       [H] Kayu Secang     ~~~          |
  |  [Tenda P4 Mbok Ranti]  [MEJA ALKIMIA] ||  [Tenda P3 Pak Darma]    ~~~           |
  |   [H] Daun Saga          (Posko Pusat) ||   [H] Cengkeh           ~~~            |
  |   [H] Daun Jambu Biji    (@)Wira (X)Bah||   [H] Kapulaga         ~~~             |
  |   [H] Jeruk Nipis        [H] Kayu Manis||   [H] Lada Hitam      ~~~ (Sambung     |
  |   [H] Adas  [H] Ketumbar               ||                      ~~~   Sungai S1!) |
  |                                        ||                     ~~~                |
  +========================================||====================~~~=================+
                             [GERBANG SELATAN: DARI DUKUH WATES]
                                       (x=1600, y=4040)
```

- **5 Pasien Pengungsi (Zona Aman — Posko Pengungsi & Pendapa Sendang):**
  1. *Ki Taruna* (`racun_darah`, `mual_perut`)
  2. *Nyi Sekar* (`nyeri_kepala`, `bengkak_sendi`)
  3. *Pak Darma* (`igau_resah`, `demam_panas`)
  4. *Mbok Ranti* (`racun_darah`, `batuk_kabut`)
  5. *Ki Jaya (Penjaga Sendang)* (`nyeri_kepala`, `igau_resah`)
- **20 Node Herbal (Memperkenalkan 11 Herbal Baru S2 + 9 Herbal Umum Nusantara S1/S2):**
  - *Zona Aman (Posko & Tepi Sendang Hulu — 13 node):* `temu_ireng`, `lempuyang`, `daun_saga`, `kayu_secang`, `cengkeh`, `kapulaga`, `lada_hitam`, `daun_jambu_biji`, `daun_salam`, `kayu_manis`, `adas_manis`, `ketumbar`, `jeruk_nipis` (+ `pegagan` di tepi air)
  - *Zona Berbahaya (Bambu Pekat & Sendang Berkabut — 7 node):* `brotowali`, `bangle`, `biji_pala`, `biji_kecubung [! TOKSIK]`, `kumis_kucing`, `lengkuas`, `temu_kunci`, `daun_kelor` *(sehingga 33 dari 40 herbal sudah tersedia sampai akhir Stage 2!)*
- **Musuh (4 Musuh di Zona Berbahaya Utara — lenyap saat 5/5 sembuh):**
  - **2× Penjaga Rimbun** *(Raksasa Akar Teluh, HP 60, ayunan cabang AoE dengan lingkaran telegraph jelas)* di Labirin Bambu Barat Laut.
  - **2× Murid Teluh Awal** *(Cantrik Girah, HP 45, proyektil kabut ungu lambat)* di Tepi Sendang Berkabut Timur Laut.
- **Mekanik Khusus Stage 2:**
  - **Gerbang Posko Bambu (`x=1600, y=2480`)** sebagai batas zona aman tunggal dengan kabut ungu tipis (sama tegas & alaminya seperti Gerbang Desa Stage 1).
  - **Kolam Sendang Hulu** di timur-tengah berperan sebagai landmark alami (pemandangan air jernih + hulu sungai Stage 1 yang terus mengalir keluar batas tenggara).

---

### 4.3 Stage 3 — Inti Desa Girah & Pedepokan Calon Arang `[RENCANA • 3200×4220]`

- **Konteks Cerita:** Setelah melintasi Gapura Batu Utara Sendang Hulu, rombongan akhirnya memasuki **Inti Desa Girah** yang sesungguhnya! Suasana berubah senja muram berkabut — sebagian rumah tertutup gelap, anglo kemenyan menyala di persimpangan, dan warga mengalami gejala parah *Belenggu Kabut Teluh* (`kutukan_kabut`). **Ratna Manggali** (putri Calon Arang) menemui Wira & Bahula secara sembunyi-sembunyi di **Lorong Tersembunyi** di tengah desa dan mengungkap bahwa 3 **Batu Segel Kitab Lipyakara** di Pelataran Pedepokan utara memperkuat wabah.
- **Parameter Balancing:** Wabah awal **`25%`**, laju dasar **`+0.55%/dtk`** (turun bertahap menjadi `75% → 50% → 30%` setiap 1 Batu Segel dinonaktifkan!); Kuali Portabel `25%`, Meja Alkimia Garis Depan `0%`.
- **Objektif Menang (Ganda):** (1) **Mpu Bahula** menonaktifkan **3 Batu Segel Lipyakara** di Pelataran Pedepokan utara, DAN (2) **Tabib Wira** menyembuhkan **6 Warga Terkutuk** → kabut gerbang utara runtuh, musuh lenyap, Gerbang Belakang Pedepokan menuju **Setra Gandamayu (Stage 4)** terbuka hijau!

#### Denah Konseptual Organik Stage 3 (`3200 × 4220`)
```text
                 [GERBANG BELAKANG PEDEPOKAN -> STAGE 4: SETRA GANDAMAYU]
                                    (x=1600, y=180)
  +========================================||========================================+
  | [PELATARAN PEDEPOKAN CALON ARANG — ZONA BERBAHAYA BERKABUT PEKAT (UBIN CANDI)]   |
  |                                                                                  |
  |  [BATU SEGEL #1 (BARAT)]      [BATU SEGEL #2 (TENGAH)]     [BATU SEGEL #3 (TMR)] |
  |   (x) Murid Teluh Girah #1     (x) Roh Penjaga Lipyakara    (x) Murid Teluh #2   |
  |   [*] Daun Bidara              [*] Kayu Cendana             [*] Bunga Kenanga    |
  |   [*] Temu Putih               [*] Kulit Kayu Pule          [*] Pasak Bumi       |
  |        \                               ||                    [!] Kecubung       /|
  |         \____ jalan batu bercabang 3 __||___ (anglo obor) ____________________ / |
  |                                        ||                                        |
  |=== TEMBOK BATU PEDEPOKAN ===[GERBANG BATU BERKABUT x=1600, y=2360]=== TEMBOK ====|
  |                                        ||                                        |
  |  [INTI DESA GIRAH — LORONG TERSEMBUNYI RATNA MANGGALI (ZONA AMAN BERPELITA)]     |
  |                                        ||                                        |
  |  [Rumah P1 Ayu Sari] [Rumah P2 Warsa] [NPC RATNA MANGGALI]  [P3 Laras] [P4 Rama] |
  |                      (Lorong Aman)     (Taman Pelita Suci)                       |
  |      \_______ jalan desa batu tua melingkar ____________________________/        |
  |                                        ||                                        |
  |  [Rumah P5 Nyi Ratih]       [POSKO GARIS DEPAN]            [Rumah P6 Mbah Karsa] |
  |   [Rak Herbal S1-S2]        [MEJA ALKIMIA] (@)Wira (X)Bah   [Rak Herbal S1-S2]   |
  |   (Kunyit, Jahe, Sambiloto, Temulawak, Melati, Brotowali, Sirih, Akar Alang)     |
  |                                        ||                                        |
  +========================================||========================================+
                         [GAPURA SELATAN DESA GIRAH: DARI SENDANG]
                                       (x=1600, y=4040)
```

- **NPC Cerita:** **Ratna Manggali** (dialog pembuka & petunjuk berulang soal 3 Batu Segel + herbal sakral `suci_teluh`, dengan sprite & potret SVG gaya Girah).
- **6 Pasien Warga Desa Girah (Zona Aman — 2–3 gejala termasuk `kutukan_kabut`):**
  1. *Nyi Ayu Sari* (`kutukan_kabut`, `luka_ruam`)
  2. *Ki Warsa* (`kutukan_kabut`, `demam_panas`, `nyeri_kepala`)
  3. *Mbok Laras* (`kutukan_kabut`, `igau_resah`, `menggigil_beku`)
  4. *Kang Rama* (`demam_panas`, `lemah_lesu`, `menggigil_beku`)
  5. *Nyi Ratih* (`kutukan_kabut`, `bengkak_sendi`, `lemah_lesu`)
  6. *Mbah Karsa* (`racun_darah`, `nyeri_kepala`, `igau_resah`)
- **Herbal Stage 3 (Memperkenalkan 6 Herbal Sakral & Langka Baru + Pasokan Pendukung):**
  - *Pelataran Pedepokan (Zona Berbahaya — 7 node):* `daun_bidara` (`suci_teluh`), `kayu_cendana` (`suci_teluh`), `bunga_kenanga` (`suci_teluh`), `temu_putih`, `pasak_bumi`, `kulit_pule`, `biji_kecubung [! TOKSIK]` *(total 39 dari 40 herbal sudah dapat ditemukan hingga Stage 3!)*
  - *Desa Girah / Posko Garis Depan (Zona Aman — 8 node pendukung):* `kunyit`, `jahe_merah`, `temulawak`, `sambiloto`, `bunga_melati`, `brotowali`, `daun_sirih`, `akar_alang_alang` (memastikan pemain tidak pernah *soft-lock* walau stok *Carry-Over* menipis).
- **Musuh (3–4 Musuh di Pelataran Pedepokan — lenyap saat objektif tuntas):**
  - **2× Murid Teluh Girah** *(HP 55, proyektil kabut kembar)* menjaga Segel #1 & Segel #3.
  - **1× Roh Penjaga Lipyakara** *(HP 85, serangan charge lurus bercahaya kuning telegraph)* menjaga Segel #2 & Kayu Cendana (opsional +1 Roh di jalur timur jika perlu tekanan lebih saat *playtest*).

---

### 4.4 Stage 4 — Setra Gandamayu & Altar Kuil Durga `[RENCANA • 2400×2400]`

- **Konteks Cerita:** Klimaks di malam purnama tepat di utara Pedepokan Girah: **Setra Gandamayu**, tempat pemujaan **Dewi Durga** yang dipenuhi pohon beringin tua dan batu candi. **Calon Arang (*Walu Nateng Girah*)** membuka Kitab *Lipyakara* di pusat Altar dengan **Perisai Teluh** kebal fisik. **Mpu Bharada** tiba membantu dan membentangkan **Lingkaran Mantra Suci Emas** di selatan altar sebagai pelindung Tabib Wira, sementara Mpu Bahula menerobos arena menghancurkan **2 Pilar Segel** untuk membuka celah perisai (`25 detik`) agar Wira melontarkan **Penawar Suci** melalui Lingkaran Penyalur.
- **Parameter Balancing:** Wabah awal **`20%`**, laju **`+0.75%/dtk`** (Fase 1–2) → **`+0.90%/dtk`** (Fase 3); Kuali Portabel `25%`, Meja Alkimia Posko Suci `0%`.

#### Denah Konseptual Organik Stage 4 (`2400 × 2400`)
```text
  +==================================================================================+
  |   (Beringin Tua)         [CANDI & ALTAR DEWI DURGA]          (Beringin Tua)      |
  |                            [[ CALON ARANG ]]                                     |
  |                             (Perisai Teluh)                                      |
  |                                                                                  |
  |       [*] Wijaya Kusuma                              [*] Kayu Cendana            |
  |           (Mekar Malam)                                                          |
  |       [PILAR SEGEL BARAT]      (Arena Batu        [PILAR SEGEL TIMUR]            |
  |                                 Melingkar)                                       |
  |       [*] Daun Bidara        (x) Antek per Fase      [*] Bunga Kenanga           |
  |                                [!] Kecubung                                      |
  |~~~~~~~~~~~~~~~~~~~ LINGKARAN MANTRA PELINDUNG MPU BHARADA ~~~~~~~~~~~~~~~~~~~~~~~|
  |                              (y ≈ 1560)                                          |
  |  [Rak Herbal Barat]    [LINGKARAN PENYALUR PENAWAR [E]]    [Rak Herbal Timur]    |
  |   Jahe, Kencur,           (@) Tabib Wira  (X) Bahula        Brotowali, Sambiloto |
  |   Melati, Temulawak            [MEJA ALKIMIA]               Cengkeh, Temu Putih  |
  |                            [NPC MPU BHARADA]                                     |
  |                                    ||                                            |
  +====================================||============================================+
                    [GAPURA SELATAN: DARI PEDEPOKAN GIRAH]
                                 (x=1200, y=2240)
```

- **Herbal Puncak ke-40:** **`bunga_wijayakusuma` (Wijaya Kusuma — Sekar Kahuripan)** mekar bercahaya emas di Altar Kuil Durga! Bersama `kayu_cendana`, `daun_bidara`, `bunga_kenanga` di altar + 8 herbal pendukung di Rak Posko Suci, **40/40 herbal Nusantara resmi hadir di dunia permainan**.
- **3 Fase Boss Fight (Mempertahankan & Memperindah Mekanik `Stage04_AltarDurga.gd`):**
  1. **Fase 1 — Kabut Amarah:** Gejala `segel_durga` + `batuk_kabut` • 2 Pilar (`HP 40`) • 1× Bayangan Kabut • 3 gelombang proyektil.
  2. **Fase 2 — Bisa Lipyakara:** Gejala `kutukan_kabut` + `nyeri_kepala` + `luka_ruam` • 2 Pilar (`HP 55`) • 1× Murid Teluh • Lingkaran bahaya racun (*telegraph* `1.5 dtk`).
  3. **Fase 3 — Murka Walu Nateng Girah:** Gejala `segel_durga` + `racun_darah` + `demam_panas` • 2 Pilar (`HP 70`) • 1× Roh Penjaga Lipyakara • Kombinasi gelombang + lingkaran racun → Patahkan fase 3 = **Kemenangan & Epilog Desa Girah Pulih!**

---

## 5. Sistem Inventori *Carry-Over* & Peta Sebaran 40/40 Herbal

### Aturan Teknis *Carry-Over* (`GameManager.gd`)
1. **Lanjut Stage Normal (`Stage N → Stage N+1`):**
   - Seluruh sisa `herbal_inventory` + `discovered_herbs` milik pemain **dibawa penuh** ke stage berikutnya (jika masih ada sisa di `bahula_expedition_pouch`, otomatis disetor dulu saat stage selesai).
   - Simpan *snapshot* `_stage_entry_inventory` dan `_stage_entry_discovered` tepat saat masuk stage baru.
   - `ready_potions` (botol ramuan siap pakai, maks. 3) ikut terbawa atau di-reset bersih *(rekomendasi teknis: ikut terbawa jika tersisa agar tidak terbuang sia-sia!)*.
2. **Saat *Retry Stage*:** Memulihkan `_stage_entry_inventory` (bukan menghapus hasil panen dari stage-stage sebelumnya!), sehingga pemain bisa mengulang stage dengan adil tanpa kehilangan hasil ekspedisi sebelumnya.
3. **Saat Memilih Stage Langsung dari Menu (*Pilih Stage*):** Jika masuk langsung ke Stage 2, 3, atau 4 tanpa bermain dari Stage 1, sistem memberikan *Starter Pack* sesuai stage agar tetap seimbang dan tidak *soft-lock*:
   - Stage 1: `{kunyit: 2, asam_jawa: 2}`
   - Stage 2: `{kunyit: 2, asam_jawa: 2, jahe_merah: 2, temulawak: 2, daun_sirih: 2}`
   - Stage 3: `{kunyit: 2, jahe_merah: 2, temulawak: 2, sambiloto: 2, bunga_melati: 2, brotowali: 2}`
   - Stage 4: `{jahe_merah: 2, kencur: 2, bunga_melati: 2, brotowali: 2, sambiloto: 2, cengkeh: 2}`

### Audit Kelengkapan 40/40 Herbal Nusantara di Peta

| Stage Debut | Jumlah Unik Baru | Daftar ID Herbal |
| :--- | :---: | :--- |
| **Stage 1 — Dukuh Wates** *(sudah ada SVG)* | **13** | `kunyit`, `asam_jawa`, `temulawak`, `pegagan`, `meniran`, `jahe_merah`, `daun_sirih`, `kencur`, `akar_alang_alang`, `sambiloto`, `bunga_melati`, `biji_kecubung`, `serai_wangi` |
| **Stage 2 — Hutan Bambu & Sendang Hulu** *(SVG baru)* | **20** | *Khusus S2 (11):* `temu_ireng`, `lempuyang`, `kumis_kucing`, `daun_saga`, `kayu_secang`, `cengkeh`, `kapulaga`, `lada_hitam`, `bangle`, `brotowali`, `biji_pala` • *Herbal Umum Nusantara (9):* `lengkuas`, `temu_kunci`, `daun_jambu_biji`, `daun_salam`, `daun_kelor`, `kayu_manis`, `adas_manis`, `ketumbar`, `jeruk_nipis` |
| **Stage 3 — Inti Desa Girah & Pedepokan** *(SVG baru)* | **6** | `daun_bidara`, `kayu_cendana`, `bunga_kenanga`, `temu_putih`, `pasak_bumi`, `kulit_pule` |
| **Stage 4 — Setra Gandamayu & Altar Durga** *(SVG baru)* | **1** | `bunga_wijayakusuma` |
| **TOTAL** | **40 / 40** | **100% isi `data/herbs.json` dapat ditemukan & dipetik di lapangan!** |

---

## 6. Inventaris Aset Vektor SVG Baru (Gaya Girah Serasi)

Semua aset baru mengikuti `PANDUAN_GAYA.md` (tinta `#312c28`, sudut 3/4 top-down, bayangan kontak pendek, *cel-shading* kiri-atas) dan dapat dibangkitkan secara deterministik lewat skrip Python generator di `tools/`.

| Kategori | Stage 2 (Hutan & Sendang) | Stage 3 (Desa Girah & Pedepokan) | Stage 4 (Setra Gandamayu & Altar) |
| :--- | :--- | :--- | :--- |
| **Lingkungan & Bangunan** | `tenda_pengungsi.svg`, `pendapa_sendang.svg`, `pagar_bambu.svg`, `pagar_bambu_tegak.svg`, `gerbang_bambu.svg`, `sendang_air.svg`, `tepi_sendang.svg`, `meja_alkimia.svg`, `tanah_sendang.svg`, `tanah_bambu.svg` | `rumah_girah_redup.svg`, `gapura_girah.svg`, `tembok_pedepokan.svg`, `gerbang_pedepokan.svg`, `ubin_pedepokan.svg`, `batu_segel_aktif.svg`, `batu_segel_padam.svg`, `anglo_obor.svg`, `pohon_kamboja.svg`, `rak_herbal.svg` | `altar_durga.svg`, `pilar_segel.svg`, `pilar_segel_retak.svg`, `lingkaran_mantra.svg`, `lingkaran_penyalur.svg`, `beringin_keramat.svg`, `nisan_kuno.svg`, `ubin_setra.svg`, `gapura_setra.svg` |
| **Entitas, Musuh & NPC** | 5 Pengungsi (variasi sakit/pulih), `penjaga_rimbun` (patroli/ayun/pulih), `murid_teluh` (patroli/rapal) + proyektil kabut ungu | 6 Warga Girah terkutuk (sakit/pulih), `roh_lipyakara` (patroli/siaga-kuning/charge), **NPC Ratna Manggali** + `potret_ratna.svg` | **Boss Calon Arang** (idle/cast/perisai/retak) + `potret_calon_arang.svg`, `bayangan_kabut`, **NPC Mpu Bharada** + `potret_bharada.svg` |
| **Herbal SVG (`*_siap` & `*_dipanen`)** | 20 pasang herbal baru Stage 2 | 6 pasang herbal sakral/langka Stage 3 | 1 pasang puncak `bunga_wijayakusuma` (berkilau emas) |
| **UI Transisi Rute** | Peta Rute Perjalanan 4 Titik *(Dukuh Wates → Sendang Hulu → Desa Girah → Altar Durga)* pada layar Win/Briefing antar-stage | *(Memakai komponen rute yang sama, menyorot segmen S2→S3)* | *(Menyorot klimaks S3→S4 & Epilog pemulihan seluruh jalur)* |

---

## 7. Roadmap Eksekusi Bertahap (Siap Dikerjakan Setelah Disetujui)

1. **Fase A — Fondasi Dunia Terhubung & Penyelarasan Stage 1:**
   - Implementasi mekanik **Carry-Over** inventori + *checkpoint* di [GameManager.gd](file:///c:/Calon%20Arang/autoload/GameManager.gd).
   - Penyelarasan teks/nama Stage 1 menjadi **Dukuh Wates (Perbatasan Girah)** di `Stage01_DesaGirah.gd`, `Stage01_DesaGirah.tscn`, `GameManager.gd`, dan papan petunjuk (layout & aset Stage 1 tidak disentuh).
   - Tambah komponen UI **Peta Rute Perjalanan (4 Wilayah)** pada layar kemenangan/transisi stage.
   - Simpan salinan permanen Master Plan ke `docs/07_MASTER_PLAN_DUNIA_STAGE1_4.md`.
2. **Fase B — Produksi Penuh Stage 2 (Hutan Bambu & Sendang Hulu `3200×4220`):**
   - Buat aset SVG lingkungan, 20 pasang herbal, 5 pengungsi, Penjaga Rimbun, dan Murid Teluh Awal.
   - Bangun builder peta organik `tools/peta/build_stage02_map.py` + `Stage02_Lingkungan.tscn/.gd` + `Stage02_EntitasVisual.gd` + update `Stage02_HutanSendang.tscn/.gd` & minimap.
   - Verifikasi otomatis + screenshot di Godot 4.7.2.
3. **Fase C — Produksi Penuh Stage 3 (Inti Desa Girah & Pedepokan Calon Arang `3200×4220`):**
   - Buat aset SVG Desa Girah & Pedepokan, 3 Batu Segel, 6 herbal sakral/langka, 6 warga terkutuk, Roh Lipyakara, dan Ratna Manggali (+ potret dialog).
   - Bangun builder peta organik `tools/peta/build_stage03_map.py` + lingkungan + visual entitas + minimap + verifikasi Godot 4.7.2.
4. **Fase D — Produksi Penuh Stage 4 (Setra Gandamayu & Altar Kuil Durga `2400×2400`) & Uji End-to-End:**
   - Buat aset SVG Setra Gandamayu, Altar Durga, 2 Pilar Segel, Lingkaran Mantra, Wijaya Kusuma, Mpu Bharada, Bayangan Kabut, dan Boss Calon Arang (+ potret).
   - Bangun peta organik Stage 4 + visual efek 3 Fase Boss Fight.
   - Uji *end-to-end* terhubung Stage 1 → Stage 2 → Stage 3 → Stage 4 (Carry-Over, transisi gerbang, 40/40 herbal, dan stabilitas GL Compatibility).
5. **Fase E — Cerita Interaktif, Efek Umpan Balik, & Sinergi Tabib–Bahula (Disepakati 2026-12-07):**
   - **Sistem Dialog, Cutscene, & Efek Visual/Audio Event:** Kotak dialog berpotret Lontar, transisi cutscene pengenalan wilayah/ancaman, dan efek visual/audio umpan balik saat kejadian penting (penyembuhan, peracikan, gerbang terbuka, fase boss).
   - **NPC Tabib Posko (Stage 2):** Meja Alkimia di ceruk timur posko Stage 2 (`(1815, 3340)`) dihubungkan secara naratif sebagai meja milik **Tabib Posko setempat** yang diperkenalkan warga/bertemu langsung dengan Wira—mengaku kewalahan menghadapi wabah teluh Girah dan menyerahkan pemakaian mejanya (bonus jeda wabah `0%`) kepada Wira.
   - **Sistem Hibrida Pemulihan HP Bahula (Jamu Pemulih):**
     - Pemulihan alami HP Bahula dibatasi **hanya di dalam Desa/Posko** dengan laju pelan (pengaman anti-*softlock*, tidak lagi pulih di jalan setapak hutan).
     - Tabib Wira dapat meracik **Jamu Pemulih Tenaga/Luka** dari herbal yang tersedia untuk memulihkan **+50 HP Bahula secara instan** di lapangan (termasuk di hutan & pertarungan Boss) disertai efek visual/audio segar.
