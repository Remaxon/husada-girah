# Wira 06 · tangan, herbal dan pengujian kamera
13 Desember 2026 · Godot 4.7.2 · Stage 1 Dukuh Wates

## Menjalankan di editor
Buka [UjiWira.tscn](UjiWira.tscn) lalu tekan F6. Scene uji memuat langsung res://scenes/stages/Stage01_DesaGirah.tscn beserta HUD, tabib, Bahula dan ProxyCamera2D. F5 tetap menjalankan game utama. Semua perubahan tampilan hanya berlangsung pada instance uji.

| Tombol | Fungsi |
|---|---|
| WASD, Shift, Tab | Gerak, sprint dan alih karakter asli |
| F1 | Ganti antara sprite lama yang beranimasi dan ilustrasi Wira 06 |
| F2 | Otomatis → depan → belakang → otomatis |
| F3 | Zoom asli 1,15× atau usulan 1,35× |
| F4 | Aktifkan atau matikan percobaan jarak penunjuk pasien |

Dua pose baru bersifat statis. Dalam mode otomatis, arah gerak vertikal memilih pose, arah horizontal mempertahankan pose terakhir. Saat bergerak Wira akan tampak meluncur. Animasi delapan arah dan potret HUD asli belum diganti. Kamera 2D tidak memiliki elevasi 3D. Sudut acuan 40° sudah digambar di ilustrasi berdasarkan studi K2. Zoom awal tetap 1,15×. Usulan 1,35× memberi tinggi sekitar 88 px pada 720p, dengan lebar dunia terlihat sekitar 15% lebih kecil.

## Revisi WIRA-IDLE-01
Permintaan terbaru memasukkan detail tangan dan herbal. Sumber berasal dari Wira 05. Empat jari melengkung di tali, ibu jari dan ruas pada tangan bebas, pemisahan jari belakang. Isi keranjang di kiri anatomis menampilkan daun lebar berbentuk hati, pucuk panjang dan rimpang oker. Bentuk tersebut interpretasi visual. Jangan menganggapnya bukti sejarah atau identifikasi tanaman. Tidak ada panggilan gambar baru untuk 06.

- [Sumber induk](seni/gambar.cjs) membentuk jalur vektor langsung. [Palet](seni/palet.json) dan [pengukuran](seni/ukuran.json). A sekitar 4,03 kepala dari depan. Berkas SVG dan PNG tanpa bayangan dalam seni/master. PNG uji ukuran bermain dalam seni/uji.
- Wira 06 memakai seni/mini/Wira-depan.png dan Wira-belakang.png melalui pembacaan PNG langsung di editor. Folder seni memiliki .gdignore agar sumber dan node_modules tidak diimpor sebagai aset game. Scene ini untuk pengujian lokal. Ekspor game belum disiapkan.
- Gambar mini 128 × 128, tinggi terisi 86 px, skala scene 0,76, acuan (64,94). Ujung bawah terisi di Y 93. Pusat horizontal dipindah dari tengah seluruh gambar ke area kaki, memakai X sumber 225 depan dan 382 belakang. Jangan mencerminkan sprite untuk arah lain. Pertahankan letak tali, bahu dan wadah. Detail kecil disederhanakan untuk tampilan mini.
- Reproduksi pada salinan folder seni dengan Node 24.16, @resvg/resvg-js 2.6.2. Jalankan npm.cmd ci --ignore-scripts lalu node gambar.cjs untuk membuat ulang ekspor. Sunting generator sebelum regenerasi agar revisi tetap tersimpan.

## Reproduksi pengujian
PowerShell dari akar proyek. Ganti resolusi menjadi 960x540 untuk pengujian kedua. Hapus --rekam untuk menyimpan tangkapan per titik tanpa urutan gerak.

```powershell
& 'C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe' --path . --resolution 1280x720 --windowed --audio-driver Dummy --disable-vsync --fixed-fps 60 --quit-after 550 res://tools/wira06/UjiWira.tscn -- --wira-test --rekam
```

Lihat WIRA06 OUTPUT di konsol untuk folder hasil di .godot. Rekaman memakai satu gambar setiap tiga frame simulasi untuk 20 fps. Tidak mengukur FPS nyata. Musik dihentikan saat uji otomatis. Log DONE fungsi hanya merangkum pemeriksaan fungsi, baca juga baris FAIL untuk target sementara respons kamera. Titik selain lintasan gerak dipilih dengan memindahkan karakter langsung dan menonaktifkan proses fisika dua karakter serta musuh. Tindakan ini tidak menguji akses melalui penghalang atau menyelesaikan misi.

## Quality gate 1280 × 720 dan 960 × 540

| Status | Bukti dan tindak lanjut |
|---|---|
| PASS | Delapan PNG tanpa potongan tepi. Empat SVG berisi jalur tanpa bitmap tertanam. Genggaman, tangan bebas dan isi keranjang mendapat bentuk baru pada master. |
| PASS terbatas | Siluet herbal dan genggaman tampak. Pada 56–75 px pemain melihat kelompok bentuk. Setiap ruas jari dan urat daun tidak terbaca sendiri. Hindari menambah garis lagi tanpa memeriksa pada ukuran bermain. |
| PASS | Gerak masukan asli, sprint, arah pandang ke depan dan perpindahan kamera ke Bahula lalu kembali. Uji awal tertahan sumur. Uji ulang melintasi sisi barat sumur dengan ambang jarak sprint yang sama. |
| FAIL | Target percobaan kembali dalam jarak kurang dari 3 unit setelah 40 frame pada 60 Hz. Sisa 6,86 unit di kedua resolusi. Mencapai target pada frame 53 atau 0,88 detik. Target ini usulan pengujian. Bila dirasa lambat uji peluruhan lead setelah sprint secara terpisah. Kamera utama tidak diubah. |
| PASS terbatas | Kepala dan kaki dalam viewport di 13 sampel pusat, gerbang, empat rumah pasien, dua jembatan, hutan dan empat tepi. Uji ini tidak menjamin bebas oklusi. |
| FAIL asli, PASS uji pusat | Label Pak Kartono menutupi Wira di pusat. Bandingkan 07-pusat dan 07-usulan. F4 menambah jarak 0–60 unit ke arah utara sesuai arah target. Usulan ini belum diuji menyeluruh terhadap semua label dan batas HUD. |
| NOT TESTED | Animasi baru, pembacaan tiap detail oleh pemain, seluruh perjalanan tanpa pindah posisi, performa waktu nyata, biaya dan akurasi sejarah. |

Usulan lanjutan gunakan GPT-6.3 Astra High bila tersedia untuk meninjau kontak kaki dan ayunan tangan pada dua pose langkah sebelum membuat delapan arah. Medium cukup untuk mengulang pengukuran teknis.
