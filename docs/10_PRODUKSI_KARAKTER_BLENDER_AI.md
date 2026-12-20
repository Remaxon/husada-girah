# Studi 04 · Metode produksi Wira dengan bantuan AI

13 Desember 2026 · Husada Girah · Riset dan perencanaan. Baca [kesepakatan visual](08_SETUP_SKILL_SENI.md) dan [riset Ravenswatch serta Godot](09_RISET_RAVENSWATCH_GODOT.md). Tidak ada produksi atau persetujuan desain baru. Wira 06 dan 07 tetap ditolak. Harga, paket, dan kuota perlu dicek ulang pada akun saat hendak memakai layanan.

## Keputusan yang saya sarankan kepada pemilik

1. Awali dengan jalur lokal. Rancang tampak depan, samping dan belakang Wira yang konsisten. Modifikasi model tubuh dasar yang legal untuk digunakan. Pisahkan kain, rambut dan wadah obat, lalu jalankan Blender Python untuk pemeriksaan dan ekspor berulang. Rigify membantu membuat kerangka. Gunakan EEVEE untuk pratinjau. Model pertama harus lolos dari kamera permainan sebelum menambah detail.
2. Jika pembuatan bentuk masih menyita waktu, bandingkan dengan satu generator dari gambar yang sama. Prioritaskan Meshy bila otomatisasi dan perkiraan biaya per tugas menjadi penentu, Tripo bila paket Studio dan fungsi multi-view yang tersedia di akun lebih ekonomis. Tencent HY 3D Global menarik untuk uji beberapa panggilan tanpa langganan. Belum ada pemenang mutu visual.
3. Jangan berlangganan beberapa alat sekaligus. Pilih berdasarkan waktu sampai berhasil direvisi dan dianimasikan dalam Godot. Satu model bagus untuk gambar diam bisa membutuhkan pembangunan ulang di siku, bahu atau lipatan kain saat bergerak.
4. Jika semua versi gagal secara artistik, hentikan generasi massal. Kembali ke referensi dan gestur. Pertimbangkan koreksi terbatas oleh seniman karakter untuk satu model induk yang bisa dipakai ulang. Biaya seniman belum dihitung.

## Kondisi mesin dan batas kemandirian

Pemeriksaan langsung melalui Blender dalam mode latar dengan pengaturan pabrik dan auto-execution dimatikan. Blender 5.3.0 berhasil mengeksekusi Python, mesin render standar sesi uji BLENDER_EEVEE. Operator QuadriFlow dan ekspor glTF dikenali. Daftar modul berisi Rigify 0.6.10 dan MCP for Blender 2.0 dengan nama penulis Siddharth Ahuja. Ini pembacaan metadata, tidak membuktikan add-on aktif, aman atau tersambung. GPU laptop RTX 3050 6144 MiB, tersisa 5663 MiB saat pemeriksaan. Tidak ada berkas proyek yang dibuka dalam Blender, model yang dibuat, render baru, instalasi, koneksi MCP, unggahan atau transaksi.

- **Tinggi** berarti saya dapat menjalankan urutan teknis berulang di perangkat ini lewat skrip setelah tahap produksi diizinkan. Keberhasilan artistik tetap diperiksa terpisah.
- **Sedang** berarti saya dapat membuat dan mengevaluasi percobaan lalu memperbaikinya. Anatomi, retopologi sendi, wajah, kain bertumpuk, detail budaya dan animasi ekspresif bisa memerlukan koreksi manual.
- **Bersyarat** berarti akses layanan atau konektor belum tersedia dalam sesi ini. Pemilik mengendalikan login, otorisasi, biaya dan keputusan pengiriman desain ke penyedia. Setelah terhubung, agen dapat mengirim tugas yang diizinkan, memeriksa hasil, mengelola versi dan menjalankan tes lokal. Jangan menaruh kunci API di chat atau repositori.
- Tidak ada dasar untuk menjanjikan persentase kerja mandiri atau hasil setara studio. Untuk tahap berikutnya, catat menit keterlibatan pemilik, jumlah keputusan, kegagalan, pengerjaan ulang dan tindakan yang masih memerlukan seniman.

## Perbandingan per tahap

Daftar ini memisahkan alat kontrol, sumber bentuk, dan persiapan animasi. Beberapa pilihan dapat dipakai bersama. Mutu di kolom kedua adalah penilaian risiko untuk Wira, belum diuji pada satu model yang sama.

| Metode | Mutu, kekuatan dan risiko | Biaya tambahan | Waktu dan kemandirian |
|---|---|---|---|
| [Blender Python](https://docs.blender.org/manual/en/latest/advanced/command_line/render.html) | Sangat berguna untuk versi, kamera, pivot, palet, giliran 8 arah dan validasi. Kode geometri sederhana berisiko mengulang tampilan prototipe Wira 07. | Software lokal tanpa biaya per tugas | Ada biaya waktu menulis skrip pertama. Pengulangan tinggi kemandiriannya. Untuk anatomi organik dari nol, rendah sampai sedang. |
| [MCP komunitas](https://github.com/ahujasid/mcp-for-blender) | Mempermudah inspeksi dan revisi interaktif. Tidak mengubah mutu bentuk jika perintah Blender sama. Berbeda dari [Blender Lab MCP](https://www.blender.org/lab/mcp-server/). | Add-on sudah terdeteksi. Klien AI atau layanan tambahan bisa menimbulkan biaya. | Perlu konfigurasi dan uji sambungan. Bersyarat. Nilai tambah kecil untuk pekerjaan batch. Kode agen dapat dijalankan di Blender. Gunakan salinan terisolasi, periksa cakupan akses dan dukungan mode aman pada versi aktual. |
| [Turnaround atau gambar berbagai sisi](https://docs.meshy.ai/en/api/models) | Mendefinisikan proporsi, rambut, lokasi tas dan pola kain. Depan, samping dan belakang harus sama tinggi, pose, warna, dan sisi anatomis. Ilustrasi yang saling bertentangan bisa merusak bentuk hasil. | Tanpa layanan baru bila tersedia gambar milik sendiri atau kuota yang sesuai. Biaya gambar lain belum dihitung. | Menambah pekerjaan pra-produksi yang dibagi semua jalur. Sedang untuk menyiapkan dan memeriksa konsistensi. Persetujuan pemilik tetap penting. |
| [Human Base Meshes Blender Studio](https://www.blender.org/download/demo-files/) | Kontrol lokal atas anatomi dan revisi. Pilih badan dewasa yang paling sesuai, periksa aliran permukaan di sendi. Rambut, pakaian, gestur dan identitas Jawa tetap perlu dirancang. | v1.4.1 CC0, 49 MB, Blender 4.2 LTS atau lebih baru. Belum diunduh. | Lebih banyak penyesuaian awal. Potensi hemat untuk Bahula dan warga karena struktur yang cocok dapat digunakan ulang. Sedang untuk karakter, tinggi untuk pengulangan teknis. |
| [Tripo Studio](https://www.tripo3d.ai/product-doc/studio/model-generation/multi-view-to-3d) | H Series untuk uji detail. P Series untuk mencoba permukaan lebih teratur. Nilai lipatan, tangan, sisi tas, bagian belakang dan aliran sendi sebelum memilih. | Lihat skenario kredit. | Penyedia menyebut sekitar 10–40 detik untuk P Series dan beberapa menit untuk H Series. Bersyarat lewat Studio MCP atau API terpisah. |
| [Meshy](https://docs.meshy.ai/en/api/models) | Multi-view 2–4 gambar. Uji bentuk polos sebelum tekstur agar pola tidak menyamarkan masalah geometri. Fitur validasi rig dan API berguna untuk eksperimen terukur. | Lihat skenario kredit. | [Median API Meshy 7.5](https://docs.meshy.ai/en/api/task-lifecycle) untuk multi-view sekitar 30 detik bentuk saja, 75 detik dengan tekstur 2K. Bersyarat, otomatisasi tinggi setelah akses API. |
| [Hunyuan3D-2](https://github.com/Tencent-Hunyuan/Hunyuan3D-2/blob/main/README.md) dan [2.1](https://github.com/Tencent-Hunyuan/Hunyuan3D-2.1) lokal | Memberi kendali atas proses dan berkas. 2 mendukung model multi-view. Beban GPU tinggi. Belum layak dijadikan jalur utama di laptop saat ini. | Periksa [lisensi 2](https://github.com/Tencent-Hunyuan/Hunyuan3D-2/blob/main/LICENSE) dan [lisensi 2.1](https://github.com/Tencent-Hunyuan/Hunyuan3D-2.1/blob/main/LICENSE) masing-masing. Listrik, penyimpanan dan sewa GPU di luar hitungan. | 2 menyebut 6 GB untuk bentuk dan 16 GB total dengan tekstur. 2.1 menyebut 10 GB untuk bentuk, 21 GB tekstur, 29 GB gabungan. Durasi tidak diukur. Rendah pada konfigurasi standar mesin ini. Offload atau varian ringan belum diuji. |
| [Tencent HY 3D Global](https://www.tencentcloud.com/document/product/1281/74121) | Alternatif komputasi awan. Jangan menyamakan model layanannya dengan bobot Hunyuan lokal. | Tarif per panggilan, lihat di bawah. | Bersyarat pada akun, akses regional dan otorisasi API. Latensi sebanding belum terverifikasi. |
| [QuadriFlow / remesh](https://docs.blender.org/manual/en/5.3/modeling/meshes/retopology.html) | Menyusun ulang permukaan secara otomatis. Empat sisi per bidang belum menjamin tekukan siku, paha dan bahu bagus. Periksa putaran garis di sendi sebelum membuat tekstur final. | Lokal tanpa biaya per tugas. | Tinggi untuk percobaan dan pengukuran. Sedang hingga rendah untuk memperbaiki aliran mesh kompleks. Hindari remesh seluruh badan jika dasarnya sudah layak. |
| [Rigify](https://docs.blender.org/manual/en/5.3/addons/rigify/introduction.html) dan [Mixamo](https://helpx.adobe.com/creative-cloud/faq/mixamo-faq.html) | Rigify membuat pengendali kerangka. Bobot yang menghubungkan kulit dan tulang perlu dikerjakan. Mixamo mengotomatisasi pemasangan rig humanoid dua kaki, tetapi kain dan tas tetap perlu pemeriksaan. | Rigify sudah ditemukan. Mixamo gratis dengan Adobe ID dan memerlukan unggahan. | Sedang untuk rig lengkap. Mixamo bersyarat pada akun. Gunakan satu klip jalan sebagai tes, buat gerak memeriksa pasien sesuai karakter. |

## Biaya nyata yang memengaruhi pilihan

Semua biaya di bawah merupakan harga publik sebelum pajak, perubahan kurs dan promo. Anggap biaya akun AI yang sudah dimiliki, waktu agent, dukungan seniman, listrik dan perangkat sebagai pos terpisah. Kredit antarlayanan tidak setara. Paket yang tersedia pada akun serta tagihan aktual belum diperiksa.

### Tripo

- [Dokumen harga Studio](https://www.tripo3d.ai/product-doc/studio/getting-started/pricing-credits) menyebut Free 200 kredit/bulan, ekspor H2.5 saja, Starter US$5/750 kredit serta Pro bulanan mulai US$20/3.000 kredit. [Halaman harga publik](https://www.tripo3d.ai/pricing) tidak selalu menampilkan Starter dan dapat menampilkan tarif ekuivalen tahunan. Jangan mengandalkan Starter sampai tersedia pada akun dengan fitur multi-view dan ekspor yang diperlukan.
- Ada pertentangan soal penggunaan dan atribusi antara halaman harga, dokumen produk serta [pusat legal](https://studio.tripo3d.ai/sitehost-legal/legal-center/). [Ketentuan Tripo](https://www.tripo3d.ai/terms) menyebut keluaran gratis bersifat publik secara default. Untuk Wira pribadi, hindari menguji desain unik pada mode publik. Pastikan pengaturan privasi sebelum mulai.
- Contoh 3 percobaan Smart Mesh P2.0 × 100 kredit, 1 Smart UV × 20, 1 rig × 20 = **340 kredit Studio**, di luar tekstur, gambar sumber dan revisi. H3.1 tiga percobaan dasar × 15 = 45 kredit sebelum tambahan, bila tersedia. Cek biaya aktual sebelum eksekusi.
- [Studio MCP](https://www.tripo3d.ai/blog/tripo-studio-mcp) memakai login OAuth dan saldo Studio. [API pengembang](https://www.tripo3d.ai/help/api-plugins/tripo-studiotripo-api) memiliki saldo berbeda. Periksa ketersediaan alat multi-view di konektor sebelum menjadikannya syarat alur kerja otomatis.

### Meshy

- [Free](https://help.meshy.ai/en/articles/15696428-what-is-included-on-the-free-plan) memiliki 100 kredit per bulan. Unduhan dibatasi ke 10 model Meshy 6 Lite tanpa tekstur per bulan. Lisensi gratis CC BY 4.0. Ini bisa menilai geometri Lite, tidak menguji kemampuan ekspor versi berbayar. [Starter](https://help.meshy.ai/en/articles/12927561-what-is-the-starter-plan-available-in-some-developing-countries) US$10 bila tersedia, 250 kredit dan 20 unduhan, tanpa API.
- [Tabel regional Meshy](https://help.meshy.ai/en/articles/12062933-which-meshy-plan-is-right-for-you-free-vs-pro-vs-premium-vs-ultra) mencantumkan Pro Rp350.000 per bulan di Indonesia. [Rincian paket](https://www.meshy.ai/pricing) menyebut 1.000 kredit. [API](https://docs.meshy.ai/en/api/pricing) memakai kredit bulanan Pro ke atas. [MCP Meshy](https://docs.meshy.ai/en/api/ai) dan CLI merupakan jalur integrasi terpisah dari MCP untuk Blender.
- Contoh API Meshy 7.5, tiga percobaan multi-view tanpa tekstur × 20, satu remesh × 5, satu cek rig × 1, satu rig × 5 = **71 kredit**. Dengan tiga model bertekstur 2K, ganti 3 × 20 menjadi 3 × 30 sehingga menjadi **101 kredit**, sebelum klip tambahan. Biaya [aplikasi web](https://docs.meshy.ai/en/webapp/pricing) berbeda. Jangan menganggap 71 kredit bisa dibeli secara terpisah pada tarif prorata.
- Median penyedia untuk 3 bentuk polos berurutan, satu remesh, cek rig dan rig adalah 90 + 75 + 5 + 15 = 185 detik bila semua berhasil. Penjumlahan tersebut hanya ilustrasi waktu layanan. Belum mencakup login, persiapan, transfer, penyuntingan dan QA.

### Tencent HY 3D Global

[Tarif Professional](https://www.tencentcloud.com/document/product/1281/74121) adalah 25 kredit untuk model Normal dengan tekstur, ditambah 10 untuk beberapa sudut. Tiga × 35 = **105 kredit**, setara US$2,10 pada harga pascabayar US$0,02/kredit sebelum tambahan seperti PBR. Tanpa tekstur, Geometry 15 + 10 per percobaan bila kombinasi didukung. Penyedia mencantumkan kuota awal 200 kredit sekali pakai yang berlaku setahun bagi aktivasi yang memenuhi syarat. Konfirmasi ketersediaan akun. Paket prabayar terkecil yang dicantumkan adalah US$15 untuk 1.000 kredit. Hasil ini belum meliputi rig.

## Perkiraan waktu yang dapat diuji

**Ruang lingkup pembanding.** Satu Wira, pakaian dan satu wadah obat, tiga pose, satu siklus jalan di delapan arah, tampilan dari kamera permainan, dua revisi yang sama dan integrasi uji di Godot. Revisi pertama mengubah lebar bahu tanpa mengubah tinggi. Revisi kedua mengubah jarak tas dari pinggang tanpa mengubah sisi anatomis. Termasuk satu pemeriksaan di desa dan satu di hutan. Ini uji metode, bukan produksi seluruh tokoh atau pengganti penerimaan seluruh Stage 1.

Angka jam adalah asumsi anggaran kerja untuk merancang percobaan, bukan waktu pengukuran, janji durasi agen atau tolok ukur pemasok. Risiko terbesar adalah kebutuhan mengulang bentuk sesudah diuji dari atas. Pekerjaan bisa melebihi rentang atau gagal total.

| Bagian dari percobaan | Alokasi usulan | Batas pekerjaan |
|---|---:|---|
| Gambar berbagai sisi | 2–4 jam | Desain awal sudah dipilih. Samakan tinggi bahu, ikat pinggang dan lutut. Bila belum ada desain yang disukai, catat tambahan waktu eksplorasi tersendiri di semua jalur. |
| Tubuh dari base mesh dengan Blender Python | 3–6 jam | Sesuaikan bentuk, pasang pakaian kasar dan perlengkapan terpisah. |
| Alternatif tubuh dari kode primitif | 6–12 jam | Model baru dari nol. Risiko revisi artistik terbesar. Ini menggantikan baris tubuh dasar. |
| Alternatif tubuh dari satu generator awan | 1–3 jam untuk memilih dan menyiapkan kandidat, lalu 2–10 jam koreksi | Input, sampai tiga percobaan, pilih satu, pisahkan bagian melebur, perbaiki topologi padat dan proporsi. Menggantikan baris tubuh dasar. Gunakan asumsi sama bagi penyedia sampai ada pengukuran. |
| Rapikan sambungan, rig dan tiga pose | 3–6 jam | Perbaiki bobot lengan, kain, tangan dan tas. Berbeda dari koreksi permukaan awal. |
| Gaya tinta, klip jalan, dua revisi, ekspor dan uji | 4–8 jam | Satu keluaran uji per jalur. Simpan tangkapan dan catatan kegagalan. |

**Skenario total** jika seluruh tahapan berhasil dalam anggaran, base mesh 12–24 jam, Python dari bentuk primitif 15–30 jam, satu penyedia awan 12–31 jam. Waktu pemasangan baru, proses persetujuan dan antrean yang belum masuk sesi kerja harus ditambahkan pada pencatatan kalender. Belum tersedia estimasi lokal Hunyuan yang layak pada GPU ini. MCP merupakan tambahan akses, bukan jalur produksi keempat. Ukur biaya penyiapannya sekali dan bagi lagi per tokoh jika dipakai ulang.

**Cara memutuskan.** Catat durasi kalender nyata dari awal sampai hasil setara disetujui, termasuk waktu revisi, pemrosesan, menunggu dan integrasi. Pisahkan waktu kerja pemilik. Bandingkan dengan perombakan 2D baru, bukan jam yang sudah dihabiskan Wira lama. Untuk lintasan 2D gunakan tiga pose, satu siklus jalan delapan arah, dua revisi dan uji yang sama. Jika 2D selesai dalam 16 jam kalender, batas alternatif adalah 24 jam. Itu contoh hitung, bukan data. Bila jalur 3D menuntut perubahan peta, masukkan tambahan biaya peta ke evaluasi lingkup Stage 1 yang setara. Jangan menyimpulkan anggaran total dari satu Wira.

## Urutan kerja sesudah izin produksi

1. Bentuk asli tabib usia 20-an, inspirasi keterbacaan Ravenswatch, tanpa menyalin tokoh referensi. Siapkan tampak depan, samping dan belakang satu per satu dengan posisi lengan sedikit terbuka. Jangan mengunggah desain pribadi ke paket publik. Simpan sumber, lisensi, tanggal, versi alat dan pengaturan privasi.
2. Uji satu tubuh dasar lebih dahulu. Jangan membuat tekstur rumit sampai siluet polos lolos. Bila jalur lokal gagal, pilih satu alternatif awan dan minta model polos dari gambar yang sama. Jika kualitas AI bagus untuk kostum tetapi buruk di sendi, gunakan hanya sebagai panduan volume dan pasang bentuk kostum baru pada badan dasar.
3. Pisahkan wadah dari lengan dan kain. Periksa jari, siku, bahu, lutut dan sisi tas saat model diputar. Perbaiki topologi sebelum melakukan skinning. Pasang rig dan cek tiga pose diam, melangkah dan memeriksa pasien, lalu siklus jalan.
4. Uji di kamera Godot yang sama, ukuran dan arah cahaya sama, tanpa efek lalu dengan material. [Godot memakai glTF untuk impor Blender](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html). Untuk jalur sprite periksa tepi alfa dan pivot. Untuk GLB periksa tulang, ukuran, material dan klip di dalam engine. Gunakan [rincian teknis studi 03](09_RISET_RAVENSWATCH_GODOT.md).
5. Simpan .blend, tekstur yang bisa diedit, skrip, GLB atau atlas, catatan revisi, bukti sebelum/sesudah, waktu serta biaya. Keputusan mengenai perluasan ke NPC atau migrasi 3D ditunda hingga lolos uji.

## Quality gate

| Gerbang | Status saat riset | Bukti, syarat lolos dan tindakan bila gagal |
|---|---|---|
| Lingkungan lokal | PASS | Blender berjalan lewat Python, pengenal operator ekspor glTF dan QuadriFlow ditemukan. Hanya ketersediaan alat. |
| Bukti biaya dan kesiapan | PASS | Harga, batas unduhan dan contoh hitung berasal dari dokumen penyedia. Terdapat kontradiksi Tripo yang tetap dicatat. |
| GPU untuk Hunyuan 2.1 standar lokal | FAIL | Memori 6 GiB di bawah syarat bentuk 10 GB. Ini kegagalan prasyarat, bukan hasil menjalankan inferensi. Gunakan base mesh atau evaluasi layanan awan. |
| Akses dan lisensi aktual | NOT TESTED | Verifikasi add-on, koneksi, privasi, hak penggunaan serta biaya pada akun sebelum pekerjaan eksternal. Jika tidak cocok, tetap lokal. |
| Artistik | NOT TESTED | Pemilik menerima satu pose pada ukuran permainan. Periksa bentuk, peran tabib, kultur, warna, dan artefak pada 1280×720 serta 960×540 di dua latar. Jika gagal, revisi satu bentuk besar. |
| Rig dan animasi | NOT TESTED | Tiga pose dan langkah delapan arah tanpa tas pindah sisi, anggota badan melebur, siku terlipat rusak, kain menembus atau telapak bergeser berlebihan. Usulan toleransi pergeseran saat menapak 2 px di 720p pada kamera diam. Bila gagal, koreksi tulang, geometri atau bobot. |
| Godot dan performa | NOT TESTED | Tidak ada error impor, arah dan skala benar, garis tetap terbaca. Catat median dan p95 waktu bingkai, VRAM, waktu muat dan ukuran aset dalam tiga pengulangan pada perangkat pemilik. Jika gagal, kurangi geometri, biaya material atau ukuran atlas sesuai hasil profil. |
| Otonomi, waktu dan biaya | NOT TESTED | Catat semua campur tangan pemilik, biaya aktual, waktu penyuntingan, dua revisi dan integrasi. Lolos waktu jika hasil diterima dan durasi kalender ≤1,5× kontrol 2D setara. Jika melampaui batas, sederhanakan atau pilih jalur lain. |

### Catatan eksperimen yang harus diisi

| Jalur | Tanggal mulai–selesai | Durasi kalender | Menit pemilik | Percobaan / kredit / biaya nyata | Revisi 1 / 2 | Masalah dan perbaikan | Bukti di Godot | Status |
|---|---|---|---|---|---|---|---|---|
| Kontrol 2D | — | — | — | — | — | — | — | NOT TESTED |
| Tubuh dasar Blender | — | — | — | — | — | — | — | NOT TESTED |
| Alternatif awan bila diperlukan | — | — | — | — | — | — | — | NOT TESTED |

**Saran model berikutnya.** Untuk membahas siluet, kostum dan gambar berbagai sisi gunakan penalaran visual High, misalnya GPT-6.3 Astra High bila tersedia. Medium cukup untuk skrip, inventaris dan pengulangan pemeriksaan. Tunggu izin eksplisit sebelum membuat gambar, memproduksi model atau menghubungkan layanan.

