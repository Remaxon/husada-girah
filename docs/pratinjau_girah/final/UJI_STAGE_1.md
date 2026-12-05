# Uji akhir Desa Girah

**Godot 4.7.2 · Windows · 1280 × 720 dan 960 × 540.** Dari titik awal, Wira dan Bahula menyembuhkan empat warga, membuka Gerbang Utara, dan mendapatkan **5.000 poin serta peringkat Empu Usada (★★★)**. Klik tombol lanjut memuat `Stage02_HutanSendang.tscn`. Pada lintasan kalah, wabah mencapai 100% dengan satu warga sembuh. Klik Coba Lagi mengembalikan permainan ke titik awal.

[Main scene yang dijalankan dengan F5](../../../scenes/stages/Stage01_DesaGirah.tscn) · [Jejak empat sesi Godot](JEJAK_UJI.txt)

## Lintasan menang

| Bagian | Yang dilakukan dan diperiksa | Tangkapan viewport |
| --- | --- | --- |
| Desa | Wira berangkat dari (1600, 3680), berjalan ke Pak Kartono, dan menekan E untuk diagnosis. Wira memetik kunyit dan asam jawa di desa. | [Diagnosis · 1280 × 720](diagnosis-1280.png) |
| Ekspedisi | Tab memindahkan kendali dan kamera ke Bahula. Ia berlari, memakai dash, dan menebas hingga satu babi hutan dan satu ular kalah. Gerbang masih terkunci ketika diperiksa sebelum pengobatan. | [Tebasan pada babi · 960 × 540](babi-960.png) · [Melawan ular · 1280 × 720](ular-1280.png) |
| Panen dan kepulangan | Bahula memetik semua 12 titik hutan dan menyeberangi kedua jembatan. Dua titik sambiloto menghasilkan empat satuan. Seluruh 24 satuan berpindah ke inventori bersama ketika Bahula pulang. Total rute mencakup 14 titik dan 13 jenis. | [Jembatan utara · 1280 × 720](jembatan-1280.png) · [Setoran 24 bahan · 960 × 540](setor-960.png) |
| Racik dan pengobatan | Wira memakai R, memilih tiap bahan dari daftar, mengeklik Racik, menutup Kuali, lalu memberikan ramuan dengan E. Setiap warga berganti ke ilustrasi pulih dan setiap resep dinilai `PERFECT`. | [Kuali Kang Jaka · 960 × 540](racik-960.png) · [Partikel saat Kartono pulih · 1280 × 720](pulih-1280.png) |
| Gerbang dan hasil | Sesudah pasien keempat, segel ungu berganti menjadi cahaya hijau. Wira menyusuri koridor lalu melewati ambang. Tombol lanjut pada layar hasil memuat scene Stage 2. | [Gerbang terbuka · 1280 × 720](gerbang-1280.png) · [Hasil menang · 960 × 540](menang-960.png) |

| Warga | Bahan dalam Kuali |
| --- | --- |
| Pak Kartono | Kunyit dan asam jawa |
| Mbok Sari | Jahe merah dan daun sirih hijau |
| Nyi Warni | Jahe merah dan kencur |
| Kang Jaka | Akar alang-alang dan bunga melati |

## Lintasan kalah dan coba ulang

Wira mencoba kecubung dengan kunyit hingga racikan toksik ditolak. Ramuan jahe merah dan kencur menghasilkan pengobatan gagal untuk Kartono. Dua kunyit memulihkan sebagian gejalanya. Setelah Kartono sembuh, tiga pasien tersisa dan waktu permainan berjalan sampai wabah mencapai 100%. Layar hasil menampilkan 1/4 warga sembuh dan tombol **Coba Lagi Stage 1**. [Layar kalah · 1280 × 720](kalah-1280.png)

Sesudah tombol diklik, Wira kembali ke (1600, 3680) dengan kunyit ×2 dan asam jawa ×2. Catatan diagnosis dan ramuan kosong, tanaman desa siap panen, delapan musuh kembali, gerbang terkunci dan musik bermain. Wira kemudian berjalan ke Kartono dan berhasil memakai E lagi. [Diagnosis sesudah coba ulang · 960 × 540](ulang-960.png)

## Aset yang dicocokkan

Jalur node berikut dihitung dari akar Stage 1. Rincian sumber, ekspor, kredit dan penggunaan AI tersedia pada daftar paket masing-masing.

| Paket | Aset terpasang dan pemakai | Bukti dalam permainan |
| --- | --- | --- |
| [Gerak](../gerak/PAKET_GERAK.md) | Dua belas strip PNG di `Entities/PlayerTabib/CharacterSprite` dan `Entities/PlayerBahula/CharacterSprite`, dengan strip sumber SVG. | Keenam kombinasi idle/jalan dan arah sumber masing-masing tokoh masuk viewport. Kamera berpindah lewat Tab. |
| [Lingkungan](../lingkungan/PAKET_LINGKUNGAN.md) | Sembilan belas ilustrasi lingkungan, empat SVG cuplikan yang dipakai ulang, serta patok kabut. Pemakai meliputi `Entities/LingkunganGirah`, `Signposts`, `FogBarrier` dan `NorthGate`. | Tekstur rumah, balai, pelita, jalan, vegetasi, bambu, reruntuhan, sarang, sungai, kedua jembatan, papan, kabut, segel dan cahaya gerbang tercatat dalam cakupan kamera. |
| [Warga, hewan dan efek](../entitas/PAKET_ENTITAS.md) | Delapan ilustrasi warga pada `Patients/*/IlustrasiWarga`, lima pose babi dan tiga pose ular pada `Enemies/*/VisualRoot/IlustrasiHewan`. Efek dipasang pada Bahula, target interaksi, musuh dan partikel warga. | Empat pasangan sakit/pulih, seluruh pose kedua spesies, penanda seruduk, tebasan dan percik kena teramati. Saat dash, jejak aktif. Saat pengobatan, `BurstParticles` memancarkan tekstur daun. |
| [Herbal](../herbal/PAKET_HERBAL.md) | Dua puluh enam SVG pada `Herbs/*/IlustrasiHerbal`. Ikon PNG dipakai ulang pada HUD, Kantong, Kuali dan Buku Lontar. | Untuk ke-14 titik, E mengubah tanaman siap ke tekstur sesudah panen. Seluruh 13 jenis tersedia di kantong setelah setor. |
| [UI](../ui/PAKET_UI.md) | Bingkai, potret, penunjuk arah, minimap, ikon gejala dan tag, peringatan toksik, serta simbol hasil. Pemakainya `GameHUD`, `QuestPointer`, `LontarUsadaUI` dan `AlchemyTableUI`. | Kantong dibuka lewat klik, Lontar lewat L, Kuali lewat R dan jeda lewat Esc. HUD, hasil menang/kalah dan tombol diuji di kedua ukuran. [Kantong dengan hasil ekspedisi](kantong-960.png) |
| [Audio](../audio/PAKET_AUDIO.md) | Musik loop *Pelita Girah* pada `AudioGirah/Musik`, antarmuka pada `Antarmuka` dan enam kanal efek pada `Efek`. | Gabungan lintasan menang dan kalah memutar seluruh 20 WAV melalui AudioStreamPlayer. Ogg mulai bermain, ikut jeda dan dimulai kembali saat coba ulang. Jejak mencatat nama klip dan puncak Master pada WASAPI. |

## Perbaikan saat audit

| Dipakai ulang atau dibuat | Node yang dipasang atau dirapikan |
| --- | --- |
| [Pijak aktif](../../../assets/stage01/girah/entitas/pijak_aktif.svg), SVG baru dengan elips dan torehan tinta | `Entities/PlayerTabib/ActiveRing/PijakAktif` dan padanannya pada Bahula. Penanda mengikuti tokoh aktif. Nama dan status yang sudah terwakili di HUD dihilangkan dari atas kepala kedua pemain. |
| [Ikon toksik](../../../assets/stage01/girah/ui/toksik.svg) dari paket UI | `Herbs/Herb13_KecubungSarang/ToxicAura/TandaToksik` mengikuti status panen. |
| Papan, patok, ilustrasi gerbang dan dua tekstur portal | `Signposts/*/BoardLabel` berada di atas bilah kayu. Nama landmark dan jembatan diringkas. Petunjuk jalan ada pada papan dan peringatan batas. Atap `NorthGate/IlustrasiGerbang` kini terlihat di bawah HUD. Status ditampilkan di samping pintu. |
| Tiga belas ikon inventori yang sudah ada | Bar bawah `GameHUD` menampilkan ikon dan jumlah dalam satu baris. Nama dan tag dapat dibaca lewat tooltip atau Kantong. Tombol Kantong memakai label klik yang sesuai kontrol Stage 1. |
| Teks pembuka dan petunjuk hasil kalah | Panel umpan balik mengarahkan Wira ke Kartono. Layar kalah Desa Girah memberi petunjuk setor hasil panen Bahula. |

SVG pijakan dibuat untuk proyek dengan bantuan OpenAI Codex dan diimpor langsung oleh Godot sebagai Texture2D. Ilustrasi lain, ikon dan audio menggunakan sumber paket yang ditautkan di atas. Pengujian dan pengambilan gambar juga dibantu Codex.

## Metode dan batas uji

Proyek utama diperiksa melalui main scene bawaannya. Empat sesi berjalan lewat main scene yang sama dalam salinan uji dengan pengendali input tambahan. Pengendali mengirim gerak, sprint, Tab, interaksi, serangan, dash, pintasan panel dan klik pada koordinat tombol Godot. Posisi, HP, inventori, status pasien, wabah dan gerbang berubah melalui aturan permainan. Waktu simulasi memakai langkah tetap 1/60 detik. PNG berasal dari viewport Godot pada ukuran yang tercantum.

Daftar `VIS` di jejak mencatat tekstur node dunia yang aktif dan bidangnya berpotongan dengan viewport pada sampel berkala. Tangkapan memperlihatkan susunan gambar pada momen yang dipilih. Pengujian seluruh 40 detail Lontar, putaran balik audio, dan pengukuran volume ada pada laporan paket sebelumnya. Rute final menguji bahan Stage 1, kedua spesies musuh dan transisi ke Stage 2. Build ekspor mandiri, perangkat selain Windows, serta penilaian pemain baru atas ukuran huruf dan keseimbangan kesulitan belum diuji. Tinjauan botani atas entri `serai_wangi` dan rujukan budaya busana/bangunan tetap terbuka.

Pada pemeriksaan tambahan dengan driver audio Dummy, Godot kadang melaporkan referensi pemutaran Ogg masih aktif ketika proses headless ditutup. Pemeriksaan keluar dari main scene dengan renderer Windows dan WASAPI selesai tanpa peringatan tersebut. Musik, pergantian stage dan coba ulang berfungsi dalam sesi gameplay.
