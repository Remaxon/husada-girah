# Wira 07 · Dukuh Wates · 13 Desember 2026

**Arsip uji. Pemilik menolak desain ini. Rekomendasi di bawah bersifat historis.** Buka `res://tools/wira07/Wira07.tscn` lalu F6. Scene ini memuat Stage01_DesaGirah langsung. F5 dan aset produksi tetap seperti semula. Pertahankan berkas tersembunyi `seni/.gdignore` agar enam atlas lokal dibaca lewat FileAccess. Belum disiapkan untuk ekspor.

| Kontrol | Hasil |
|---|---|
| WASD / panah, Shift, Tab | Arah, sprint dan ganti tokoh sesuai game |
| F1 | Bergantian dengan sprite bawaan Stage 1 pada zoom aktif. Sprite bawaan memakai proyeksi peta asli. Wira 06 hanya ada di pembanding arsip. |
| F2 | Ubah elevasi Wira 07 antara 28° dan 55° pada zoom horizontal yang sama |
| F3 | Zoom 1,15 ↔ 1,76 |
| F4 | Kembali ke usulan 55° dan 1,76 |

## Pilihan seni

Pemilik menghendaki tabib muda yang lebih berisi, kamera lebih dekat, perbedaan sudut yang nyata dan gerak delapan arah. Acuan dua tangkapan Ravenswatch dipakai untuk membaca bentuk besar, ruang di sekitar pemain dan penekanan dari atas. Angka kamera adalah eksperimen sendiri. Tidak ada potongan karakter atau aset referensi yang disalin.

Wira 06 ditolak. Studi 07 mengembangkan ulang geometri parametrik Wira 04 dengan kerangka pose prosedural. Lebar badan dasar ×1,36, kedalaman ×1,28, kaki diperlebar lagi ×1,15 pada sumbu X. Kepala menengadah untuk menjaga wajah. Bahu gading, kaki terbuka, tangan kiri memegang tali, lengan kanan mengayun, pita dan kain pinggang merah bereaksi terhadap langkah. Keranjang di kiri anatomis, tanpa membalik sprite. Labu dan tiga massa utama rambut, selendang dan lilit memisahkan peran serta arah gerak.

Konteks fiksi Jawa Timur abad XI, masa Airlangga, tabib berusia 20-an. Busana, labu, ikat, bebat dan keranjang adalah interpretasi untuk permainan. Bukti sejarah khusus pemakai dan periode belum diverifikasi. Rujuk docs/01_KONSEP_DAN_PERAN.md §4.1 dan docs/08_SETUP_SKILL_SENI.md. Hindari menganggap bentuk ini kostum sejarah baku.

## Sumber dan parameter

- `seni/wira.py` memuat bentuk 3D, tumpuan, koordinat sendi dan fase langkah. Sumbu Z ke atas, depan −Y. Tinta #190F20, rambut #292136, kulit #DA8853, pita #DB3B21, lilit #344363, gading #F5E5BF. Daun dari #387141 hingga #BFDB40. Usulan ini sengaja lebih kontras dari studi C2.
- `seni/render.py` memproyeksikan segitiga ortografis, menguji kedalaman, memberi empat tingkat cahaya dan garis tepi. Render 512 × 640 diperkecil 2×. Tepi luar dilatasi 4 sampel dan garis dalam 1 sampel sebelum pengecilan. Sumber cahaya relatif terhadap layar dari kiri atas. Tidak ada model gambar generatif yang dipakai untuk frame.
- PNG RGBA, sel 256 × 320. Baris bawah, kanan bawah, kanan, kanan atas, atas, kiri atas, kiri, kiri bawah. Kolom berurutan 8 diam / 16 jalan / 16 lari. Dua elevasi × 320 frame. Titik pijak (128,211) untuk 55° dan (128,251) untuk 28°. Batas alfa ≥128 direkam di ukuran.json urutan kolom lalu baris. Atlas mentah bersama memerlukan sekitar 100 MiB RGBA tanpa menghitung salinan, memori aktual belum diprofilkan.
- `Wira07.gd` menggunakan skala 0,415 dan filter linear. Diam 1,6 detik. Langkah mengikuti perpindahan fisika, panjang siklus model 535 / 710 × 0,43 × 0,415 unit tanah dengan koreksi sumbu Y. Kecepatan dikendalikan Stage 1. Pergantian arah langsung tiap 45°. Gerak kamera mengikuti ProxyCamera2D asli termasuk saat sprint dan Tab.
- Kamera game tetap 2D. Sudut berasal dari render Wira yang berbeda. Tanah memakai rasio Y sin(elevasi)/sin(55°), sehingga 55° mempertahankan peta asli dan 28° memendekkan sumbu utara–selatan menjadi sekitar 57%. Aktor lain dan properti tegak dikoreksi terhadap rasio tersebut, rumah dikoreksi sebagian. Kedalaman atap, perspektif Bahula dan geometri dunia belum direkonstruksi. Saat Wira aktif, penghalang yang sudah memudar ke alfa 0,42 dikalikan 0,32. 
- Diam depan frame 0 pada 55° terisi 150 px sumber. Perkiraan tinggi tampilan 150 × 0,415 × 1,76 ≈ 110 px di 720p dan 82 px di 540p, sekitar 15% layar. Pada 1,15 sekitar 72 dan 54 px. Perbandingan ukuran menggunakan alfa seluruh siluet termasuk aksesori. Di 28° angka sumber 198 px karena lebih banyak panjang tubuh terlihat.

## Quality gate

| Status | Pemeriksaan dan bukti | Tindakan |
|---|---|---|
| PASS | Atlas dibaca ulang. 640 frame unik, isi alfa sesuai data, tepian transparan tersempit 11 px. Percobaan awal sprint 28° terpotong di atas. Pivot 28° diperbaiki 40 px dan seluruh atlas dirender ulang. | Jalankan audit setelah setiap render. |
| PASS | Godot 4.7.2 GL Compatibility, 1280×720 dan 960×540, 37 pemeriksaan per resolusi, keluar 0. Tahap awal ditemukan akses setelah scene dibebaskan dan asumsi arah input selalu sama dengan perpindahan. Hentikan pemrosesan fisika saat keluar dan cek diagonal awal serta arah aktual setelah bergerak. | Ulangi kedua ukuran. |
| PASS | Kamera aktif, pergantian zoom dan elevasi, pemilihan 8 baris, jalan diagonal, sprint, kembali ke posisi dalam 3 unit di frame 53, beralih ke Bahula dan kembali. Sampel di 13 posisi berada dalam layar. Segel di gerbang memudar lewat fungsi visual. | Uji gerbang dengan penyembuhan sungguhan sebelum produksi. |
| PASS | Observasi visual pada cuplikan desa, hutan, jembatan dan tepi peta. Bahu, lebar badan, lilit dan keranjang depan terbaca. Dalam abu-abu, selendang tetap menjadi patokan. Dedaunan selatan awalnya menutup badan, revisi menurunkan alfa gabungan per penghalang hingga ≤0,16. | Pertahankan perbandingan di lokasi yang sama. |
| PASS | Sampel pose depan, belakang, diagonal dan samping mempertahankan warna serta sisi tas, tanpa perubahan identitas acak. Kaki dan kain mengikuti pose. | Periksa ulang semua arah bila geometri diubah. |
| FAIL | Keseragaman seni satu layar. Bahula, potret HUD dan prop lama tampak lebih datar dan lunak. Pada 28° Bahula juga bertumpuk dengan Wira di titik awal. Label tujuan dapat melintasi kepala Wira saat fokus pindah ke Bahula. | Gunakan 55° untuk kandidat. Uji penempatan dinamis label untuk dua tokoh, lalu samakan proporsi dan arah cahaya setelah Wira disetujui. |
| FAIL | Detail jari, daun individual dan wajah saat menunduk belum selalu jelas. Sisi kanan dapat menyembunyikan keranjang di belakang badan. Pita sprint tampak kaku pada beberapa fase. | Poles genggaman, lunakkan ujung pita dan uji perubahan bukaan bahu di kedua resolusi. |
| NOT TESTED | Waktu frame nyata, jejak memori, seluruh lintasan bebas, percakapan, progres gerbang, pijakan per frame, biaya produksi ≤1,5× dan validasi budaya. Persetujuan pemilik masih terbuka. | Profil tanpa perekaman dan tanpa fixed-fps. Uji permainan utuh sebelum menyebarkan ke stage lain. |

## Pengulangan

Jalankan di akar proyek. Sumber sudah dirender. Python hanya diperlukan saat mengubah atau mengaudit sprite. Lingkungan uji Python 3.10, NumPy 2.2.6, OpenCV 5.1.0, Numba 0.66.0, Pillow 12.3.0.

```powershell
python -B tools/wira07/seni/render.py
python -B tools/wira07/seni/audit.py
& 'C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe' --path . --windowed --resolution 1280x720 --audio-driver Dummy --fixed-fps 60 --disable-vsync --quit-after 700 res://tools/wira07/Wira07.tscn -- --wira-test --rekam
```

Ulangi dengan 960x540 tanpa --rekam. Tangkapan tersimpan di .godot/wira07-<ukuran>-<waktu>. Mode rekam menyimpan satu frame tiap tiga langkah, putar pada 20 fps. Uji posisi setelah Tab menempatkan tokoh secara otomatis dan membekukan musuh. Hasil ini tidak mengukur kelancaran komputer.

Bukti dalam paket Wira07.zip di folder Bukti. Banding.png memakai Wira 06 arsip pada 1,15 lalu tiga tangkapan 07. Gerak.gif memperlambat langkah menjadi satu putaran per 0,8 detik. Stage1.mp4 memakai waktu simulasi game. Lokasi.png dan Nilai.png untuk inspeksi area. Selatan.png membandingkan sebelum dan sesudah dari kiri ke kanan. Lihat pula log kedua resolusi dan Atlas.txt.

**Tahap berikutnya** disarankan GPT-6.3 Astra dengan penalaran High bila tersedia untuk membandingkan siluet dan menentukan revisi seni bersama pemilik. Medium cukup untuk mengulang pemeriksaan teknis. Pertahankan scene pembanding selama desain belum disetujui.
