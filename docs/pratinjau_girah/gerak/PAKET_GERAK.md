# Stage 1 · Gerak di Desa Girah

Buka [Stage01_PratinjauGerak.tscn](../../../scenes/preview/Stage01_PratinjauGerak.tscn) dan tekan **F6**. Dari titik awal, berjalanlah ke utara dan belok ke barat menuju rumah beratap rumbia dengan pelita. Gerbang masuk koridor aman ada di tengah peta. Patok di sebelah baratnya menandai batas yang dapat dilalui Bahula.

## Aset dan pemasangan

Nama node dalam tabel dihitung dari akar adegan playable. Adegan ini mewarisi [Stage01_DesaGirah](../../../scenes/stages/Stage01_DesaGirah.tscn). Pemilihan direktori animasi berlaku saat adegan dijalankan melalui [skrip visual pratinjau](../../../scripts/stages/Stage01_PratinjauGerak.gd).

| Paket | Acuan dan aset yang dipakai ulang | Aset baru yang terpasang | Node pemakai |
| --- | --- | --- | --- |
| Tabib Wira | [Konsep](../../../assets/characters/concept/wira_concept_sheet.jpg), [pose SVG](../../../assets/preview/girah/wira.svg), iket, kain lurik, tas sirih, pemutar animasi asli | Enam [strip SVG berlapis](../../../assets/stage01/girah/wira/sumber) dan enam [strip PNG transparan](../../../assets/stage01/girah/wira) | `Entities/PlayerTabib/CharacterSprite` |
| Mpu Bahula | [Konsep](../../../assets/characters/concept/bahula_concept_sheet.jpg), [pose SVG](../../../assets/preview/girah/bahula.svg), sanggul, selempang, sarung keris, pemutar animasi dan tint asli | Enam [strip SVG berlapis](../../../assets/stage01/girah/bahula/sumber) dan enam [strip PNG transparan](../../../assets/stage01/girah/bahula) | `Entities/PlayerBahula/CharacterSprite` |
| Rumah dan pelita | `rumah.svg`, `pelita.svg` dari cuplikan | Penempatan pada tapak rumah kedua. Pijak rumah (1230, 3250), pelita (1352, 3259). Pengurutan menurut Y mengikuti pijak kedua tokoh. | `Entities/Rumah02`, `Entities/Pelita02`, tapak asli `VillageHousesCollision/House02Col` |
| Jalan dan pekarangan | `petak_jalan.svg`, `pelataran.svg`, `kebun_obat.svg`, motif vegetasi dari `bentang_desa.svg` | [Permukaan desa, simpang jalan, dan jalur menuju rumah](../../../assets/stage01/girah/pekarangan_dan_jalan.svg) | `MapVisuals/SafeVillageBg/Hamparan`, `MapVisuals/Kerikil`, `MapVisuals/Tampah`, `MapVisuals/Bedeng` |
| Batas teluh | Motif bambu cuplikan, posisi pagar fisik desa dan mulut koridor pada peta asli | [Kabut berlapis dan patok](../../../assets/stage01/girah/ambang_teluh.svg), dipasang pada kedua sisi koridor di Y 2700 | `FogBarrier/PatokBarat`, `FogBarrier/PatokTimur` |
| Gameplay | Pemain, [DirectionalCharacterSprite](../../../scripts/components/DirectionalCharacterSprite.gd), [kamera](../../../scripts/components/ProxyCamera2D.gd), HUD, minimap, collision, dan status permainan dari stage induk | Adegan turunan untuk menjalankan paket ini | `Entities`, `ProxyCamera2D`, `GameHUD`, `FogBarrier` |

## Animasi sumber

Setiap tokoh mempunyai `idle` dua frame (256 × 128) dan `walk` enam frame (768 × 128) untuk `down`, `up`, dan `right`. Gerak kiri memakai `flip_h` pada strip kanan. Pemutar asli menggunakan 2 fps untuk idle dan 7 fps untuk walk. Pada kedua tokoh, skala sprite 0,6 dan offset Y −16,8 menempatkan pivot gambar (64, 92) pada origin badan.

SVG menyimpan satu grup per frame dengan jalur untuk kaki, tubuh, kepala, dan aksesori. Untuk ekspor ulang, rasterkan seluruh halaman dengan latar transparan, lalu simpan sesuai ukuran strip di atas dengan nama dasar yang sama. Ekspor paket ini memakai peraster SVG Godot pada 3× lalu penyusutan Lanczos. Pemeriksaan alfa di atas 50% menemukan piksel telapak terakhir pada y = 92 di seluruh 48 frame. Semua frame memiliki ruang transparan di tepinya.

## Hasil uji

Godot 4.7.2 Compatibility menjalankan rute yang sama dari posisi spawn asli pada **1280 × 720** dan **960 × 540**. Input gerak dan tombol Tab diberikan otomatis. Kamera, pengikut, tabrakan, dan HUD merespons melalui skrip permainan.

| Peristiwa | Hasil pada kedua resolusi |
| --- | --- |
| Wira melintasi depan rumah | Pada (1216, 3272), Wira tampil di depan tangga. [Tangkapan 1280 × 720](depan_1280x720.png) |
| Wira mengitari sisi timur lalu melintas di belakang rumah | Pada (1228, 3117), atap menutupi bagian bawah tubuh. Bahula menyusul. [Tangkapan 960 × 540](belakang_960x540.png) |
| Wira mendorong ke utara di batas barat | Collision menahan pusat badan di Y 2736, sekitar 36 unit di selatan garis patok. Posisi stabil ketika input tetap ditekan. |
| Tab, lalu Bahula berjalan ke utara | Kamera bergeser ke Bahula. Ia melewati garis Y 2700 hingga Y 2659. Wira tetap di sisi desa. Tab berikutnya mengembalikan kamera ke Wira. [Tangkapan 960 × 540](kabut_960x540.png) |
| Uji arah kiri dan kanan | Kedua tokoh memilih `walk_right` dengan `flip_h` aktif saat ke kiri dan nonaktif saat ke kanan. Seluruh 12 klip termuat dengan jumlah frame yang diharapkan. |

[Rekaman rute lengkap · 1280 × 720 · 11 detik](rute_girah.mp4)

**Sumber dan AI.** OpenAI Codex membantu menyusun jalur SVG, pose samping dan belakang, siklus langkah, tata letak, serta integrasi dan pengujian Godot dari konsep dan SVG proyek. Arah bentuk dan warna mengikuti [panduan gaya](../PANDUAN_GAYA.md). Lingkup tinjauan ini adalah dua pemain, satu rumah, jalan, pelita, serta batas kabut. Warga, musuh, rumah lain, dan antarmuka masih memakai visual prototipe.
