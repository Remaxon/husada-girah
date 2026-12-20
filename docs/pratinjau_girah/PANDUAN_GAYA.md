# Husada Girah · Arah visual Desa Girah

Pelita di ambang rumah menjadi titik hangat terakhir. Dari tampah pengering dan kebun obat, mata mengikuti jalan tanah menuju dua patok pucat. Di antara patok itu, warna jalan beralih ke abu-ungu dan batang bambu mulai hilang dalam kabut.

![Cuplikan dari viewport Godot 1280 × 720](girah_1280x720.png)

## Warna dan tanda pengenal

| Fungsi | Warna acuan GDD | Penerapan di cuplikan |
| --- | --- | --- |
| Lontar dan kayu | Krem `#F2E5C6`, jati `#4A2E1B` | Pakai krem untuk tulisan dan sorot kain. Turunkan kecerahan menjadi oker pada tanah dan atap. Pakai kayu tua untuk garis tepi dan panel inventori. |
| Cahaya | Emas `#D4A017` | Pusat api kuning pucat, lingkar cahaya ambar pendek. Pintu dan tempayan menangkap cahaya ini. |
| Herbal dan area aman | Sirih `#3A7D44`, mint `#88C999` | Sawah hijau zaitun redup. Daun di tas Wira mendapat hijau yang lebih cerah agar terbaca di atas kain. |
| Teluh dan aksen merah | Ungu `#5B2C6F`, abu `#2C2A35`, bara `#B03A2E` | Campur ungu dengan abu pada pepohonan. Pita kabut makin rapat ke kanan. Batasi merah bata pada selendang dan kain kecil di serambi. |

## Menggambar pada skala permainan

| Unsur | Patokan produksi |
| --- | --- |
| Sudut dan kedalaman | Pandangan tiga perempat dari atas, tanpa titik lenyap. Pada rumah, bidang atap depan tampak sekitar 1½ kali setinggi dinding depan. Tampilkan sedikit sisi kanan, pertahankan tiang tegak, pipihkan mulut tempayan dan tampah menjadi elips. |
| Tokoh | Satu pose dalam SVG transparan 128 × 128. Kepala sekitar sepertiga tinggi sosok. Wira bertumpu sempit dengan iket, kain pucat, dan tas berdaun yang menonjol. Bahula berkuda-kuda lebar dengan sanggul, selempang merah, dan sarung keris diagonal. |
| Skala dan pivot | Pada zoom 1×, skala sprite tokoh 0,6 menghasilkan sosok sekitar 55 px. Pusat pijakan kedua tokoh ada di (64, 92) pada SVG. Rumah memakai kanvas 250 × 218 dan pivot (115, 182) pada garis tanah depan. Acuan tapak rumah standar Stage 1 adalah 180 × 110 unit. |
| Tinta dan bayangan | Siluet utama memakai garis gelap sekitar 2 px pada sumber tokoh, detail dalam 1–1,5 px. Beri satu bidang gelap pada sisi kanan. Taruh bayang kontak pendek di bawah kaki, tiang, dan wadah. Kelompokkan goresan pada rumbia, anyaman, dan urat daun. Sisakan bidang jalan yang tenang di belakang tubuh. |
| Jalan dan inventori | Petak detail jalan 96 × 64 transparan berisi kerikil dan gores tanah. Letakkan di atas warna tanah setempat. Ikon sumber 44 × 44 ditampilkan pada 22 × 22 sesuai kotak inventori di GameHUD. Bedakan sirih lewat daun jantung, kunyit lewat irisan kuning, dan asam jawa lewat polong berlekuk. |

## Sumber dan ekspor

Sunting jalur pada grup SVG bernama, misalnya `iket`, `tas-sirih`, atau `serat-rumbia`. Pertahankan `viewBox`, ruang transparan, dan pivot. Adegan ini memakai SVG langsung sebagai tekstur Godot dengan filter linear. Bila membutuhkan PNG, ekspor seluruh halaman pada 1× dengan alfa. Untuk tokoh, pertahankan bingkai 128 × 128 agar titik pijak tetap sama.

Rujukan internal meliputi [GDD](../02_GDD.md), [Stage01](../../scenes/stages/Stage01_DesaGirah.tscn), konsep [Wira](../../assets/characters/concept/wira_concept_sheet.jpg) dan [Bahula](../../assets/characters/concept/bahula_concept_sheet.jpg), serta [ID herbal](../../data/herbs.json). Rujukan visual untuk pemisahan siluet adalah [Wytchwood, Alientrap / Whitethorn Games](https://whitethorngames.com/wytchwood). Penataan gelap-terang mengikuti arahan *Darkwood* dalam [panduan produksi](../06_PANDUAN_PRODUKSI_ASET_VEKTOR.md).

Seluruh SVG cuplikan ini dibuat dengan bantuan AI (OpenAI Codex) sebagai jalur vektor yang dapat disunting. Bentuk atap, anyaman, lilitan iket, dan sarung keris adalah interpretasi visual yang masih memerlukan rujukan Jawa Timur abad ke-11 sebelum produksi final.

## Menilai cuplikan

Buka [adegan Desa Girah](../../scenes/preview/DesaGirah.tscn) dan tekan **F6**. Tangkapan diperiksa di Godot 4.7.2 Compatibility pada [1280 × 720](girah_1280x720.png) dan [960 × 540](girah_960x540.png). Pada jendela kecil, tas hijau Wira dan kuda-kuda Bahula masih terlihat. Detail keris dan anyaman melebur lebih dahulu. Untuk persetujuan arah visual, nilai siluet kedua tokoh dan apakah jalan masih terbaca saat memasuki kabut.
