# Stage 1 · Lingkungan Desa dan Hutan Girah

Jalankan proyek dengan **F5** untuk melihat paket ini di [Stage01_DesaGirah](../../../scenes/stages/Stage01_DesaGirah.tscn). Jalan utama berangkat dari (1600, 3680), melengkung ke timur laut di antara rumah, lalu berbelok kembali ke mulut koridor di (1600, 2700). Koridor utara mengikuti posisi semula. Minimap menggambar kontur jalan yang sama dengan dunia, bersama penanda pemain, pasien, herbal, musuh, jembatan, tapak rumah, dan gerbang.

## Inventaris pemasangan

Jalur node di bawah dihitung dari akar Stage 1. Aset SVG baru berada di [folder lingkungan](../../../assets/stage01/girah/lingkungan). Godot mengimpor SVG itu langsung sebagai Texture2D. [Adegan lingkungan](../../../scenes/stages/Stage01_Lingkungan.tscn) menempatkan permukaan dan prop.

| Paket | Sumber yang dipakai ulang | Aset dan node yang terpasang |
| --- | --- | --- |
| Desa | Rumah rumbia, pelita, kebun obat, pelataran dari [cuplikan](../../../assets/preview/girah) | Dua varian atap dan balai. `Entities/LingkunganGirah/Rumah01` hingga `Rumah06`, serta `Pelita01` hingga `Pelita06`. Kebun dan pelataran ada di bawah `Lantai`. |
| Jalan dan tanah | Palet dan goresan dari [panduan gaya](../PANDUAN_GAYA.md) | Empat tekstur tile untuk tanah dan jalan desa/hutan. `Entities/LingkunganGirah/Lantai/TanahDesa`, `TanahHutan`, `JalanDesa`, dan `JalanHutan1` hingga `JalanHutan6`. Minimap memakai poligon yang sama. |
| Sungai dan jembatan | Posisi sungai, celah collision, dan dua tapak dek dari Stage 1 | Air berarus, dek kayu, pagar atas dan bawah. `Entities/LingkunganGirah/Lantai/Sungai`, `Dek1`, `Dek2`, serta `PagarJembatan1_1` hingga `PagarJembatan2_2` di bawah `LingkunganGirah`. |
| Rumpun bambu dan tepi sungai | Bentuk bambu, semak, pisang, dan tajuk dari `bentang_desa.svg` | Empat tekstur prop berpivot di pangkal. Dipasang sebagai `TumbuhanDesa*` dan `TumbuhanHutan*` di bawah `Entities/LingkunganGirah`. |
| Reruntuhan dan sarang | Lokasi landmark dari peta Stage 1 | Batu bertingkat di `Entities/LingkunganGirah/Reruntuhan1` hingga `Reruntuhan7`. Tanah sarang dan bekas cakaran di `Entities/LingkunganGirah/Lantai/Sarang1` hingga `Sarang4`. |
| Papan, kabut, dan koridor | Posisi papan, SVG patok kabut dari paket gerak, batas fisik Stage 1 | `Signposts/*/IlustrasiPapan`, `FogBarrier/PatokBarat`, `FogBarrier/PatokTimur`, serta sisi koridor bernuansa oker pada `CorridorEdgeLeft` dan `CorridorEdgeRight`. |
| Gerbang Utara | Trigger dan state visual dari `NorthGate` | `NorthGate/IlustrasiGerbang` untuk bingkai. Tekstur ungu pada `SealMist` dan hijau pada `PortalGlow` mengikuti state dan denyut yang sudah ada. |
| Wira dan Bahula | [Paket gerak yang disetujui](../gerak/PAKET_GERAK.md) | Strip yang sama pada `Entities/PlayerTabib/CharacterSprite` dan `Entities/PlayerBahula/CharacterSprite`. Player dan prop beralas diurutkan menurut Y. |

Paket PNG lepas diperiksa melalui lembar kontak. Beberapa objek cocok sebagai referensi bentuk dan skala. README menyebut pemotongan dari sprite sheet yang diberikan tanpa metadata pembuat atau lisensi. Paket lingkungan memakai karya SVG dari proyek dan SVG baru yang disusun dengan bantuan OpenAI Codex. Bentuk balai dan gerbang adalah interpretasi visual berdasarkan gaya proyek.

## Pengujian Godot

Rute diuji pada 1280 × 720 dan 960 × 540 melalui input gerak dan Tab otomatis. Wira memulai di titik spawn, melewati kelokan, mengitari rumah ketiga dari sisi timur, dan masuk lewat mulut koridor. Bahula mengikuti. Di batas barat, Wira tertahan pada Y 2736 dan Bahula menyeberangi garis Y 2700 setelah Tab. Bahula juga melintasi kedua dek dan tertahan di tepian sungai di luar dek.

Untuk pemeriksaan lokal, Bahula ditempatkan pada pendekatan jembatan dan dekat landmark. Dua tampilan gerbang diperiksa melalui pemicu visual status yang biasa dipanggil setelah pasien sembuh. Uji ini mencakup tampilan gerbang, pijakan, collision, dan rute lingkungan.

| Lokasi | Bukti |
| --- | --- |
| Jalan dari spawn dan pendekatan ke kabut | [Jalan 1280 × 720](jalan_1280x720.png) · [Mulut koridor 960 × 540](koridor_960x540.png) |
| Urutan gambar rumah | [Depan rumah](depan_rumah_1280x720.png) · [Belakang rumah](belakang_rumah_1280x720.png) |
| Kabut barat | [Wira di sisi desa](wira_960x540.png) · [Bahula di sisi hutan](bahula_960x540.png) |
| Sungai, bambu, reruntuhan, sarang, gerbang | [Galeri tangkapan](landmark.jpg) |
