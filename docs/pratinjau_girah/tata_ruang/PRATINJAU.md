# Pratinjau tata ruang Desa Girah

Buka [Stage01_PratinjauTataRuang.tscn](../../../scenes/preview/Stage01_PratinjauTataRuang.tscn) dan tekan **F6**. Pratinjau kini dimulai pada **1,15×**. Tekan **F7** untuk memutar pilihan 1,22×, 1,00×, dan 1,15×. **Tab** mengganti tokoh. [Hasil revisi visual Stage 1](../revisi/HASIL.md) memuat pembanding baru. Tabel berikut mencatat pratinjau sebelumnya.

| Area | Perubahan |
| --- | --- |
| Desa | Enam rumah tambahan membentuk kelompok kecil di sekitar jalan. Dua los dan sumur memberi tujuan visual di sekitar balai. Enam petak kebun dan pelita menandai halaman serta kegiatan desa. Jumlah warga tetap empat. |
| Hutan | Lima belas kelompok baru, masing-masing dengan dua tajuk dan dua semak. Kelompok ditaruh di sela bekas ruang kosong di sekitar jalur, bambu, sungai, dan reruntuhan. Pohon dan semak tambahan adalah dekorasi pada versi ini. |
| Kamera | Godot Camera2D membesarkan gambar yang sama. Posisi jalan, tapak, dan arah input tetap sama. Kesempatan mengambil kesan dari gambar referensi ada pada bidang diagonal, muka bangunan, dan objek yang masuk dari tepi layar. Sudut proyeksi yang lebih rendah memerlukan revisi ilustrasi bangunan dan karakter agar keduanya terasa dilihat dari posisi yang sama. |
| Arah yang disarankan | Gunakan top-down agak miring dan uji zoom sekitar 1,12–1,15× sesudah rute hutan berkelok tersedia. Pada 1,22×, Bahula dan musuh lebih mudah dibaca, tetapi HUD mengambil lebih banyak ruang di depan arah gerak. |

## Tangkapan dari Godot

| Area dan ukuran | Kamera 1,00× | Kamera 1,22× |
| --- | --- | --- |
| Desa 1280 × 720 | [Tangkapan](desa-normal-1280.png) | [Tangkapan](desa-dekat-1280.png) |
| Desa 960 × 540 | [Tangkapan](desa-normal-960.png) | [Tangkapan](desa-dekat-960.png) |
| Hutan 1280 × 720 | [Tangkapan](hutan-normal-1280.png) | [Tangkapan](hutan-dekat-1280.png) |
| Hutan 960 × 540 | [Tangkapan](hutan-normal-960.png) | [Tangkapan](hutan-dekat-960.png) |

Kedua ukuran diperiksa pada Godot 4.7.2. Pengujian mencocokkan empat warga, dua belas tapak bangunan pada minimap, badan collision tambahan dan pemindaian collision pada satu rumah, pertukaran kamera dengan Tab, serta kedua zoom lewat F7. Tangkapan hutan memakai Bahula yang ditempatkan dekat persimpangan untuk membandingkan framing pada lokasi yang sama. Koridor berkelok dan uji perjalanan penuh pada tata ruang pratinjau masih terpisah dari uji ini.

## Sumber dan pemakai

- Rumah rumbia, atap teduh, petak kebun, pelita, bambu, pohon, dan semak memakai kembali SVG proyek. Sprite berada di bawah `Entities/LingkunganGirah`, sedangkan tapak rumah tambahan tercatat pada `GameHUD` dan collision pada `VillageHousesCollision`.
- [Los desa](../../../assets/stage01/girah/lingkungan/los_desa.svg) dipakai `LosJamu` dan `LosHasilKebun`. [Sumur desa](../../../assets/stage01/girah/lingkungan/sumur_desa.svg) dipakai `SumurBersama`. Keduanya SVG asli yang digambar dengan bantuan Codex dan diimpor langsung sebagai Texture2D.
- Penempatan dan zoom pratinjau ada pada [skrip tata ruang](../../../scripts/stages/Stage01_PratinjauTataRuang.gd).
