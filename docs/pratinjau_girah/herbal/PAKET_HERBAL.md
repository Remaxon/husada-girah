# Stage 1 · Tanaman panen dan ikon herbal

Tekan **F5** untuk membuka [Stage 1](../../../scenes/stages/Stage01_DesaGirah.tscn). Tanaman di peta berganti dari tampilan siap ke tampilan sesudah panen. Contohnya, pohon asam kehilangan polong, melati kehilangan bunga, sirih menyisakan daun kecil pada rambatan, dan rimpang menyisakan tapak tanah. Lima tanaman berakar/rimpang menampilkan ilustrasi kecil bagian panen dekat pangkal untuk menghubungkan tanaman hidup dengan ikon hasil petik.

## Titik panen

Setiap node di bawah `Herbs` memakai dua [tekstur SVG 76 × 76](../../../assets/stage01/girah/herbal) pada anak `IlustrasiHerbal`. Nama berkas mengikuti `<herb_id>_siap.svg` dan `<herb_id>_dipanen.svg`.

| Node di bawah `Herbs` | `herb_id` | Bagian yang digambar pada ikon |
| --- | --- | --- |
| `Herb01_KunyitDesa` | `kunyit` | Rimpang dan irisan jingga |
| `Herb02_AsamJawaDesa` | `asam_jawa` | Polong berlekuk |
| `Herb03_TemulawakSungai` | `temulawak` | Rimpang besar dan irisan bulat kuning oker |
| `Herb04_PegaganSungai` | `pegagan` | Daun bundar berlekuk dan tangkai |
| `Herb05_MeniranSungai` | `meniran` | Ranting dengan daun kecil berjajar |
| `Herb06_JaheMerahBambu` | `jahe_merah` | Rimpang ruas kemerahan dengan irisan pucat |
| `Herb07_DaunSirihBambu` | `daun_sirih` | Daun berbentuk jantung dengan urat |
| `Herb08_KencurBambu` | `kencur` | Rimpang pendek dengan ruas bulat dan irisan krem |
| `Herb09_AkarAlangReruntuhan` | `akar_alang_alang` | Rimpang pucat dan akar serabut |
| `Herb10_SambilotoReruntuhan` | `sambiloto` | Ranting berdaun sempit berpasangan |
| `Herb11_MelatiReruntuhan` | `bunga_melati` | Bunga putih di atas daun |
| `Herb12_SambilotoSarang` | `sambiloto` | Ranting yang sama seperti titik #10 |
| `Herb13_KecubungSarang` | `biji_kecubung` | Biji cokelat dengan kapsul berduri sebagai konteks |
| `Herb14_SeraiSarang` | `serai_wangi` | Rumpun rumput dan pangkal batang pucat |

## Aset, sumber, dan ekspor

| Paket | Dipakai ulang | Dibuat dan dipasang |
| --- | --- | --- |
| Ikon 13 jenis Stage 1 | SVG [sirih, kunyit, dan asam jawa dari cuplikan](../../../assets/preview/girah). Kunyit diberi ruang kosong di tepi agar bentuk utuh pada 22 px. | 10 gambar tambahan. Semua diekspor menjadi PNG transparan 44 × 44 sesuai `icon_path` di [herbs.json](../../../data/herbs.json). |
| 27 ikon tambahan | Palet tinta dan lontar, ketebalan garis, serta cara membedakan bahan berdasarkan bentuk bagian tanaman | 27 SVG dan ekspor PNG pada ukuran yang sama. Buku Lontar memakai ikon untuk seluruh 40 entri. |
| Tanaman di peta | Titik, ID, area interaksi, aura toksik dan status tumbuh pada [HerbNode](../../../scripts/entities/HerbNode.gd) | 26 SVG yang diimpor langsung sebagai Texture2D. Bagian panen di pangkal memakai bentuk dari ikon rimpang atau akar yang sesuai. |
| Kantong dan Buku Lontar | Ukuran slot, stok, label dan tag dari UI yang sudah ada | `IkonHerbal` di baris modal [GameHUD](../../../scripts/ui/GameHUD.gd) pada 22 × 22 dan di judul detail [Buku Lontar](../../../scripts/ui/LontarUsadaUI.gd) pada 44 × 44. |

[Sumber SVG ikon 44 × 44](../../../assets/icons/herbs/sumber) · [PNG yang digunakan aplikasi](../../../assets/icons/herbs) · [Lembar 40 ikon pada 22 dan 44 px](ikon_40.png)

OpenAI Codex membantu menggambar jalur SVG, menyiapkan ekspor, dan menguji integrasi. Identitas awal mengikuti nama ilmiah di data proyek. Rujukan bentuk yang diperiksa meliputi pegagan merambat, kapsul kecubung, dan serai berumpun. Gambar disederhanakan untuk ukuran permainan, dan identitas seluruh katalog masih memerlukan tinjauan botani. Entri dengan ID `serai_wangi` mengikuti *Cymbopogon citratus* yang dicatat pada data. NParks mencatat spesies itu sebagai serai makan dan membedakannya dari *Cymbopogon nardus*. [Kew • Pegagan](https://powo.science.kew.org/taxon/urn%3Alsid%3Aipni.org%3Anames%3A1197718-2/general-information) · [Kew • Kecubung](https://powo.science.kew.org/taxon/urn%3Alsid%3Aipni.org%3Anames%3A314739-2/general-information) · [NParks • C. citratus](https://www.nparks.gov.sg/florafaunaweb/flora/1/9/1918) · [NParks • C. nardus](https://www.nparks.gov.sg/florafaunaweb/flora/3/8/3891)

## Pengujian

Godot 4.7.2 Compatibility diuji di **1280 × 720** dan **960 × 540**. Semua 14 titik diperiksa melalui jalur panen yang sama dengan permainan. Kunyit dan kecubung dipetik dengan tombol **E** dari posisi uji dekat tanaman. Titik lain diuji dengan memanggil interaksi pemain yang sesuai. Pemeriksaan meliputi ilustrasi sebelum dan sesudah panen, jumlah hasil dengan ID yang sama di kantong, timer 90 detik, dan aturan hutan bagi Wira. Untuk uji tumbuh ulang, timer kunyit dimajukan ke nol dan Wira ditempatkan di dalam lalu di luar batas 450 px. Aura toksik muncul sebelum kecubung dipetik dan hilang setelah panen.

Ke-13 jenis Stage 1 diverifikasi muncul di slot 22 × 22 setelah hasil ekspedisi disetor. Ke-40 panel detail Buku Lontar diverifikasi memakai ikon yang cocok pada 44 × 44. Tes juga memeriksa pengganti kotak warna untuk referensi ikon kosong atau hilang.

[Perbandingan panen di peta](panen.jpg) · [Kantong 960 × 540](kantong_960x540.png) · [Buku Lontar 1280 × 720](lontar_1280x720.png)
