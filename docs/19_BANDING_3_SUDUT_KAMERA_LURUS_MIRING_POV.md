# 19 · Perbandingan Visual 3 Sudut Kamera: Lurus 3/4 vs Miring Serong (*Hades/Ravenswatch*) vs POV Belakang Bahu

**Tanggal:** 13 Desember 2026  
**Proyek:** Husada Girah (Calon Arang) — Proyek Godot di `C:\Calon Arang`  
**Tahap Aktif:** Penentuan arah **sudut kamera** utama (*azimut / sudut serong* vs *lurus* vs *third-person belakang*) sebelum mengunci produksi animasi 8 arah atau struktur peta. **Proyek Godot tetap 100% utuh dan belum diubah.**  
**Dokumen Acuan:** [08_SETUP_SKILL_SENI.md](08_SETUP_SKILL_SENI.md), [09_RISET_RAVENSWATCH_GODOT.md](09_RISET_RAVENSWATCH_GODOT.md), [17_GAYA_BERSAMA_JALUR1_STAGE1.md](17_GAYA_BERSAMA_JALUR1_STAGE1.md), [18_UJI_BLENDER_JALUR1_KAMERA_8ARAH.md](18_UJI_BLENDER_JALUR1_KAMERA_8ARAH.md).

---

## 1. Latar Klarifikasi Pemilik `[KEPUTUSAN PEMILIK]`

- Pada [docs/18](18_UJI_BLENDER_JALUR1_KAMERA_8ARAH.md), uji kamera baru membandingkan **elevasi (kemiringan atas–bawah: `35° / 45° / 55°`)** dengan arah samping (**azimut**) dikunci lurus `0°`.
- Pemilik meluruskan bahwa yang dimaksud sudut kamera ala *Hades* dan *Ravenswatch* adalah **kamera yang menyorot miring/serong (diagonal)** — sekaligus menanyakan penilaian atas **POV kamera dari belakang**.
- Pemilik menyetujui **Pilihan 1**: membuat 1 papan perbandingan visual langsung ketiga kamera pada diorama desa Jawa yang sama memakai [wira_jalur1.blend](../tools/wira_blender_uji/wira_jalur1.blend) tanpa mengubah berkas proyek Godot.

---

## 2. Daftar Sumber Dapat Diedit & Berkas Bukti `[FAKTA]`

| Berkas | Peran & Parameter |
|---|---|
| `tools/wira_blender_uji/04_render_banding_3_kamera.py` | Skrip Blender 5.3 EEVEE non-destruktif (memuat `wira_jalur1.blend` tanpa menimpanya) + membangun diorama desa Jawa yang sama (Rumah Limasan dengan pintu/jendela di 2 sisi, tangga batu, kendi, rumah latar, sumur + katrol, jalan pertigaan, pagar bambu, bedeng herbal kunyit, rumpun bambu, dan warga pembanding). |
| `tools/wira_blender_uji/05_papan_banding_3_kamera.py` | Skrip Python penyusun papan perbandingan 3 kolom + *crop* `1:1` piksel asli (0% distorsi). |
| `tools/wira_blender_uji/uji_3kamera/meta_3kamera.json` | Parameter terukur kamera: **Kamera 1** (`Azimut 0°, Elevasi 35°, ORTHO, ortho_y = 15,49, Wira = 86 px`), **Kamera 2** (`Azimut +40°, Elevasi 38°, ORTHO, ortho_y = 15,21, Wira = 86 px`), **Kamera 2B** (`Azimut +40°, Elevasi 38°, PERSP FOV 28°, Wira = 86 px`), **Kamera 3** (`PERSP OTS FOV 46°, Wira = 385 px`). |
| [studi_blender_jalur1/06_banding_3_kamera_lurus_miring_pov.png](studi_blender_jalur1/06_banding_3_kamera_lurus_miring_pov.png) | **Papan bukti utama:** 3 sudut kamera berdampingan (`16:9` penuh + *crop* `1:1` + ringkasan pro/kontra & dampak peta). |

---

## 3. Audit Visual & Perbandingan Dampak Nyata `[PENILAIAN]`

| Aspek | 1. Lurus 3/4 (`Azimut 0°, Elevasi 35°`) | 2. Miring / Serong (`Azimut +40°, Elevasi 38°`) | 3. POV Belakang Bahu (`Third-Person FOV 46°`) |
|---|---|---|---|
| **Referensi Dekat** | *Cult of the Lamb*, *Children of Morta*, **Peta Stage 1 Dukuh Wates sekarang** | ***Hades***, ***Ravenswatch***, *Diablo* | *Ghost of Tsushima*, *Zelda BotW* |
| **Kesan Ruang & Arsitektur Jawa** | Dinding depan rumah jelas, namun tampak datar (hanya 1 sisi dinding); pagar membujur Utara–Selatan memipih tipis. | **Paling hidup & bervolume:** rumah limasan tampak 2 sisi dinding (depan + samping), jalan mengalir diagonal, pagar & sumur terbaca penuh kedalaman ruangnya. | Paling dekat dan imersif menyusuri jalan, tetapi dinding, atap, warga, dan pohon langsung tampak sangat besar di dekat kamera. |
| **Keterbacaan Wira, Pasien & Herbal** | **Sangat baik:** Wira (`86 px`), warga, herbal kunyit, sumur, dan arah Utara (`U↑`) minimap langsung terbaca serentak. | **Sangat baik:** Wira (`86 px`), warga, herbal, sumur, dan ruang pertarungan tetap terbaca penuh seperti kamera atas sambil terasa jauh lebih 3D. | **Kurang baik untuk taktis:** punggung Wira (`Alternatif 1`: gelung, selempang, wadah bambu kiri-belakang) terbaca bagus, **tetapi bedeng herbal kunyit hilang dari layar**, pandangan samping/belakang sempit, dan kurang ideal untuk tukar cepat 2 tokoh `[Tab]`. |
| **Dampak ke Proyek & Peta Stage 1 Sekarang** | **0% bongkar peta** — langsung selaras dengan keputusan **Jalur 1** & seluruh aset lingkungan Dukuh Wates yang sudah ada. | **Perlu menata ulang sudut peta Stage 1** — tidak bisa ditempel langsung ke peta 2D lurus sekarang; harus dibuat ulang sebagai **2D isometrik (ala *Hades*)** atau **ruang 3D Godot dengan *Camera3D* miring (ala *Ravenswatch*)**. | **Rombak total ke Full 3D** — seluruh peta 2D dibuang, butuh model 3D detail tinggi untuk seluruh desa/pohon/warga/langit & sistem kamera anti-tembus dinding (**beban kerja 5–10× lipat**). |

---

## 4. Pembaruan Quality Gate & Rekomendasi Keputusan `[USULAN]`

- **Status Gerbang Kamera (`docs/19`):** Perbandingan **3 sudut kamera** kini memiliki bukti visual langsung pada [06_banding_3_kamera_lurus_miring_pov.png](studi_blender_jalur1/06_banding_3_kamera_lurus_miring_pov.png) — status **`MENUNGGU KEPUTUSAN KUNCI PEMILIK`**. Seluruh gerbang produksi (`siklus jalan 8 arah`, `geser telapak ≤2 px`, `Godot 4.7`, `performa RTX 3050`, `batas waktu ≤1,5×`) tetap **`NOT TESTED`**.
- **Rekomendasi Art Director:**
  - **Eliminasi Kamera 3 (POV Belakang Bahu):** Terbukti secara visual tidak mendukung pembacaan herbal, pasien, dan ritme taktis 2 tokoh sekaligus menaikkan beban kerja 5–10× lipat.
  - **Pilih salah satu dari Kamera 1 atau Kamera 2 sesuai prioritas jadwal Anda:**
    1. **Kamera 1 — Lurus 3/4 (`Azimut 0°, Elevasi 35°`) *(Rekomendasi Utama bila ingin tetap di Jalur 1 & paling cepat selesai)*:** Langsung memakai peta Dukuh Wates yang sudah ada tanpa membongkar lingkungan; langkah berikutnya langsung poles singkat Wira Blender + buat siklus jalan 8 arah & uji di *scene* terpisah Godot 2D.
    2. **Kamera 2 — Miring / Serong ala *Hades/Ravenswatch* (`Azimut +40°, Elevasi 38°`) *(Rekomendasi Visual Terbaik bila siap menata ulang Stage 1)*:** Kualitas visual ruang jauh melampaui kamera lurus dan paling sesuai referensi *Hades/Ravenswatch*. Bila Anda memilih ini, langkah berikutnya adalah **uji mini ruang 3D di Godot (`Camera3D` ortografis/perspektif sempit miring + Wira + 1 rumah + sumur + gerak 8 arah)** sesuai `docs/09` Jalur B sebelum memutuskan merombak seluruh Stage 1 — agar biaya waktu & performanya terukur dulu secara nyata.
- **Saran model untuk langkah berikutnya:** **Gemini 4 Neon (Extra High)** untuk mengawal evaluasi visual/siluet; **High/Medium** untuk skrip render otomatis & integrasi uji Godot.
