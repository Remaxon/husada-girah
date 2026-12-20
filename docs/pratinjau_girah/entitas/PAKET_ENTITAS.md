# Stage 1 · Warga, hewan, dan efek

Paket ini terpasang di [Stage01_DesaGirah.tscn](../../../scenes/stages/Stage01_DesaGirah.tscn). Tekan **F5** di Godot. Sumber SVG memiliki grup terpisah untuk pose, busana, liukan, dan aksen efek. Godot mengimpor [22 SVG](../../../assets/stage01/girah/entitas) langsung sebagai Texture2D.

## Inventaris pemasangan

Jalur node dihitung dari akar Stage 1. [Stage01_EntitasVisual.gd](../../../scripts/stages/Stage01_EntitasVisual.gd) memasang sprite dan membaca state gameplay dari node yang sudah ada.

| Paket | Sumber yang dipakai ulang | Aset baru dan node pemakai |
| --- | --- | --- |
| Pak Kartono | Tapak, area interaksi, gejala, dan konsumsi ramuan warga lama | Iket dan kumis, membungkuk saat sakit, tangan terangkat setelah pulih. `Patients/Patient01_Kartono/IlustrasiWarga`. |
| Mbok Sari | Node warga, status, dan label dari Stage 1 | Konde dan kain hijau pudar. `Patients/Patient02_Sari/IlustrasiWarga`. |
| Nyi Warni | Node warga, status, dan label dari Stage 1 | Selendang ungu dan kain terang. `Patients/Patient03_Warni/IlustrasiWarga`. |
| Kang Jaka | Node warga, status, dan label dari Stage 1 | Rambut pendek dan kain hijau kebiruan. `Patients/Patient04_Jaka/IlustrasiWarga`. |
| Babi hutan | Lima state, arah, HP, area serangan, dan label seruduk dari EnemyBoar | Lima pose dengan siluet surai dan taring. `Enemies/Boar*/VisualRoot/IlustrasiHewan`, `Enemies/Boar*/ArahSeruduk`, dan `Enemies/Boar*/PercikTerkena`. Penanda arah tampil selama state siaga. |
| Ular berbisa | Kecepatan patroli, mengejar, dan percepatan jarak dekat dari EnemySnake | Tiga bentuk liukan dengan pita pasir dan kepala zaitun. `Enemies/Snake*/VisualRoot/IlustrasiHewan` dan `Enemies/Snake*/PercikTerkena`. |
| Interaksi dan pengobatan | Target interaksi terdekat dan burst warga yang sudah ada | Lingkar tinta pada `EntitasVisual/SorotInteraksi` dan tekstur daun pada `Patients/*/BurstParticles`. Partikel mempertahankan umur 0,75 detik dan warna sesuai hasil ramuan. |
| Tebasan, dash, dan terkena serangan | Tween tebasan 0,14/0,16 detik, timer dash 0,18 detik, dan flash damage 0,22 detik dari Bahula | `Entities/PlayerBahula/AttackPivot/SlashVisual/SabitTebasan`, `Entities/PlayerBahula/JejakDash`, dan `Entities/PlayerBahula/PercikTerkena`. |

Palet tinta, lontar, sirih dan teluh mengikuti [panduan gaya](../PANDUAN_GAYA.md). OpenAI Codex membantu membuat jalur dan pose SVG serta memasang dan mengujinya. Busana adalah interpretasi gaya proyek.

## Pengujian

Godot 4.7.2 Compatibility menjalankan serangkaian uji pada **1280 × 720 dan 960 × 540**. Pemain ditempatkan dekat setiap target agar keempat perbandingan dapat diuji dengan cepat. Stok uji disediakan melalui GameManager. Diagnosis dan pemberian obat memakai input **E**, sedangkan racikan memakai fungsi Kuali Portabel yang sama dengan gameplay.

| Warga | Racikan yang diuji | Hasil |
| --- | --- | --- |
| Pak Kartono | Kunyit dan asam jawa | Pose pulih, partikel daun aktif |
| Mbok Sari | Jahe merah dan daun sirih | Pose pulih, partikel daun aktif |
| Nyi Warni | Jahe merah dan kencur | Pose pulih, partikel daun aktif |
| Kang Jaka | Kunyit dan akar alang-alang | Pose pulih, partikel daun aktif |

Di area hutan, babi hutan masuk state siaga, seruduk, dan pemulihan melalui AI. Ular berganti dari mengejar ke pose terjang saat kecepatannya naik. Tebasan dengan input serang mengenai babi lewat area serangan. Input dash menampilkan jejak, dan panggilan damage di sesi uji memicu serta memudarkan percik Bahula. Tampilan efek dicek setelah durasi berakhir.

[Perbandingan delapan tangkapan warga](warga.jpg) · [Tangkapan penuh warga 1280 × 720](warga_1280x720.png) · [Babi hutan siaga](babi_960x540.png) · [Ular menerjang](ular_960x540.png) · [Galeri efek](efek.jpg)
