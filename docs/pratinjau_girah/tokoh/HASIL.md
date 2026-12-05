# Wira dan Bahula · Sprite Stage 1

[Lembar pose Wira](wira-pose.jpg) · [Lembar pose Bahula](bahula-pose.jpg) · [Perbandingan dari viewport](perbandingan.jpg) · [Klip Godot 12,7 detik](gerak-wira-bahula.mp4)

Kedua sprite memakai figur berartikulasi dengan panjang tulang tetap dan material dari lembar konsep Wira dan Bahula di proyek. Tubuh diproyeksikan dan diraster menjadi atlas 2D sebelum diimpor. Setiap tokoh memiliki delapan arah untuk diam, jalan, sprint, dan transisi berhenti dari sprint. Pada pose diam, Wira mendekatkan tangan ke tas sirih dan Bahula meletakkan pergelangan dekat keris. Aksesori menempel pada sisi tubuh yang sama sepanjang putaran.

Siklus jalan dan sprint masing-masing memiliki 24 gambar. Dalam fase tumpu, posisi telapak mundur secara lokal mengikuti jarak yang ditempuh badan. Kain mengikuti kedua paha, dengan sedikit keterlambatan pada tas dan sarung keris. Belokan melalui pose diagonal. Bahula menahan pose rentang saat dash, dan busur tebas mengikuti arah serangan pada ketinggian tangan. Perubahan efek hanya menyentuh gambar.

## Bukti dari Godot

Kamera Stage 1 memakai zoom 1,15× dan skala sprite 0,76×. Tangkapan sebelum dan sesudah mendaftarkan kaki tokoh aktif di titik dunia (1590, 3635). Untuk rekaman gerak, tokoh ditempatkan di jalan timur agar kaki tetap terlihat. Perpindahan selanjutnya memakai input permainan.

| Tokoh | 1280 × 720 | 960 × 540 |
| --- | --- | --- |
| Wira | [Sebelum](sebelum-PlayerTabib-1280.png) · [Sesudah](sesudah-PlayerTabib-1280.png) | [Sebelum](sebelum-PlayerTabib-960.png) · [Sesudah](sesudah-PlayerTabib-960.png) |
| Bahula | [Sebelum](sebelum-PlayerBahula-1280.png) · [Sesudah](sesudah-PlayerBahula-1280.png) | [Sebelum](sebelum-PlayerBahula-960.png) · [Sesudah](sesudah-PlayerBahula-960.png) |
| Efek Bahula | [Tebas](tebas-1280.png) · [Dash](dash-1280.png) | [Tebas](tebas-960.png) · [Dash](dash-960.png) |

Pada kedua resolusi, masing-masing tokoh melewati enam segmen gerak. Setiap segmen mencakup sedikitnya dua siklus. Uji mengecek titik tumpu yang dihitung ulang dari frame aktual dan posisi sprite saat arah sudah stabil. Pada sampel berurutan dalam fase tumpu itu, pergeseran terukur kurang dari 0,001 unit dunia. Angka ini mengukur jangkar tumpuan. Kontur telapak ikut berputar saat tumit mendarat dan saat jari kaki mendorong.

Pemeriksaan sumber mencakup 640 pose per tokoh, termasuk variasi berhenti. Seluruh frame terisi, siluet pada ambang alfa 50% berada di dalam sel atlas, dan panjang segmen tulang kaki serta lengan konsisten hingga presisi numerik. Perubahan panjang yang terlihat saat menghadap kamera berasal dari proyeksi. Log kedua resolusi mencatat nol kegagalan, termasuk transisi sprint ke diam dan aktivasi efek tebas serta dash. Pada beberapa penutupan sesi dengan driver audio Dummy, Godot melaporkan referensi sumber daya yang masih aktif.

[Jejak 1280 × 720](uji-1280.txt) · [Jejak 960 × 540](uji-960.txt) · [Adegan pemeriksaan](Panggung.tscn)

## Catatan seni

Pada 960 × 540, iket dan tas Wira serta sanggul Bahula terbaca lebih cepat daripada detail tangan dan hulu keris. Ayunan lengan yang dekat badan masih melebur dengan selempang pada beberapa pose samping. Langkah ke atas atau bawah tampak lebih cepat daripada langkah samping karena jarak langkah di layar memendek oleh proyeksi. Dua hal itu menjadi prioritas penilaian saat playtest.

[Penggambar atlas](../../../tools/karakter/render_girah.py) membaca kedua lembar konsep dan menghasilkan atlas PNG yang dipakai Stage 1. Untuk membuat ulang atlas, jalankan `python tools/karakter/render_girah.py` dari akar proyek dengan NumPy, Pillow, dan Numba.
