# Revisi visual Stage 1 Husada Girah

Stage utama (F5) menggunakan kamera 1,15× dan sprite 0,76× dengan titik pijak pada baris 92 dari frame 128 px. Pratinjau tata ruang (F6) menyediakan F7 untuk membandingkan ketiga zoom. Gambar dan pencahayaan mengikuti ruang tiga perempat 2D. Koordinat fisika, denah dan arah input menggunakan sistem Stage 1 yang ada.

[Bandingkan desa, hutan dan jembatan](perbandingan.jpg) · [Rekaman berjalan, sprint, belok dan Tab](lintasan.mp4)

## Perbandingan di posisi tetap

| Lokasi dan posisi dunia | Sebelum | Sesudah | Pembanding 1,22× |
| --- | --- | --- | --- |
| Desa (1330, 3830) | [1280](sebelum-desa-1280-1.00.png) · [960](sebelum-desa-960-1.00.png) | [1280](sesudah-desa-1280-1.15.png) · [960](sesudah-desa-960-1.15.png) | [960](sesudah-desa-960-1.22.png) |
| Hutan (818, 2060) | [1280](sebelum-hutan-1280-1.00.png) · [960](sebelum-hutan-960-1.00.png) | [1280](sesudah-hutan-1280-1.15.png) · [960](sesudah-hutan-960-1.15.png) | [960](sesudah-hutan-960-1.22.png) |
| Jembatan (2480, 1560) | [1280](sebelum-jembatan-1280-1.00.png) · [960](sebelum-jembatan-960-1.00.png) | [1280](sesudah-jembatan-1280-1.15.png) · [960](sesudah-jembatan-960-1.15.png) | [960](sesudah-jembatan-960-1.22.png) |

## Gerak dan pengujian

Kedua tokoh mendapat lima arah gambar untuk idle, jalan, dan sprint. Pencerminan menghasilkan delapan arah pandang. Strip dikembangkan dari grup ilustrasi tubuh, kaki, tas, dan keris milik proyek. Kecepatan klip mengikuti perpindahan aktual tubuh. Saat sprint, kamera memberi ruang hingga 76 unit di depan dan meredam perubahan arah. Pergantian tokoh menghapus pergeseran tersebut.

Sesi Windows Godot 4.7.2 menjalankan scene Stage 1 dengan HUD aktif pada 1280 × 720 dan 960 × 540. Masing-masing log memuat 45 pemeriksaan yang lulus. Skenario menempatkan tokoh pada awal sampel untuk mengulang pendekatan yang sama. Perjalanan singkat dalam film memakai input gerak dan Tab. Pengujian progres memanggil interaksi panen dan pasien serta fungsi racik permainan, lalu memeriksa status kantong dan gerbang.

- Ketiga zoom memperlihatkan jalan timur di tikungan bambu saat Bahula masih sprint ke selatan. Pada sampel babi dan ular, isyarat dalam permainan dan arah dash ke selatan berada dalam wilayah tengah layar yang bebas panel. Pengujian juga memeriksa posisi mendarat sesudah input dash. [Babi](Boar03_SarangBarat-960.png) · [Ular](Snake03_ReruntuhanUtara-960.png)
- Pada kedua resolusi, uji menyeberangi dua jembatan lewat input, memeriksa acuan aktor/kamera dan koordinat jembatan di minimap, lalu menguji setor, Tab jarak jauh, batas Wira, dan akses koridor. Gerbang terkunci pada 3/4 dan terbuka pada 4/4 sesudah empat ramuan diberikan.
- Posisi pijakan sprite berhimpit dengan origin bayangan pada sampel jalan di depan dan belakang rumah. Klip sprint diagonal kiri depan dan kiri belakang terpilih untuk kedua tokoh. [Depan rumah](pijak-PlayerBahula-3278-960.png) · [Belakang rumah](pijak-PlayerBahula-3109-960.png)
- Uji posisi di layar mengukur framing pada pendekatan sampel. Penilaian manusia atas kenyamanan Tab, waktu reaksi dan selip telapak sepanjang seluruh siklus masih terbuka. Detail lanjutan yang paling terlihat adalah bahu dan panggul pada diagonal serta variasi tebing dan lumpur di kedua ujung sungai. Pada beberapa penutupan dengan audio Dummy, Godot melaporkan referensi pemutaran musik Ogg yang masih aktif.

[Jejak sesi 1280 × 720](uji-1280.txt) · [Jejak sesi 960 × 540](uji-960.txt) · [Adegan uji](Uji.tscn)
