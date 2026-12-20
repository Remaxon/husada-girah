# Stage 1 · Antarmuka lontar

Tekan **F5** untuk membuka [Stage 1](../../../scenes/stages/Stage01_DesaGirah.tscn). **Tab** menukar potret bersama kendali tokoh, **L** membuka Buku Lontar, **R** membuka Kuali Portabel saat Wira aktif, dan **Esc** menutup panel aktif atau membuka jeda. Kantong Herbal bisa dibuka dari HUD. Pesan singkat muncul di kanan. Petunjuk **E** tetap di tengah bawah dengan ruang sendiri di atas bar kantong. Rincian pesan dan skor dapat digulir.

## Aset dan node

| Paket | Dipakai ulang | Dibuat dan dipasang |
| --- | --- | --- |
| Bingkai HUD dan modal | Palet [panduan gaya](../PANDUAN_GAYA.md), sinyal skor dan panel Godot yang sudah ada | Lima varian bingkai SVG dengan sudut tetap saat panel diregangkan. Dipasang pada HUD, minimap, catatan diagnosis, Kantong Herbal, Buku Lontar, Kuali, jeda, dan hasil. |
| Potret dan navigasi | Iket dan tas sirih Wira, sanggul dan selempang Bahula, serta posisi sasaran dari map asli | `potret_wira.svg`, `potret_bahula.svg` pada `CharacterPortraitControl` di GameHUD. `penunjuk.svg` pada `QuestPointer/ArrowPivot/PenunjukLontar`. Ikon utara, penanda warga berbentuk wajik, herbal berbentuk bulat, dan hewan berbentuk segitiga pada `MinimapControl`. |
| Kantong dan bahan racik | 40 PNG dari [paket herbal](../herbal/PAKET_HERBAL.md) | Ikon hasil panen pada `IkonHerbal` 22 px di Kantong serta tombol bahan dan slot Kuali. Tombol Buku Lontar dan Kuali pada HUD memakai piktogram masing-masing. |
| Buku Lontar dan referensi pasien | ID gejala, ID tag, resep dan label Godot | 12 ikon gejala pada daftar dan judul detail Buku Lontar, serta rujukan pasien di Kuali. 12 ikon tag pada lencana efek Buku Lontar, Kantong, dan pratinjau Kuali. |
| Status toksik dan hasil | Status keamanan, hasil racik, dan sinyal tahap dari aturan yang ada | Segitiga toksik pada Buku Lontar dan Kuali. Bingkai sirih dan centang untuk berhasil, bara dan silang untuk kegagalan biasa, serta teluh dan peringatan untuk kegagalan toksik. Panel menang dan kalah memakai warna dan simbol berbeda. |
| Jeda | Aksi lanjut, ulang, dan tujuan stage | Bingkai kayu dan ikon jeda pada overlay GameHUD. |

[38 SVG yang dapat diedit](../../../assets/stage01/girah/ui) diimpor Godot langsung sebagai Texture2D. [LontarStyle](../../../scripts/ui/LontarStyle.gd) menyiapkan bingkai dan lencana. Judul memakai font serif sistem dengan cadangan Liberation Serif. Label, tombol, skor, dan catatan tetap berupa teks Godot. OpenAI Codex membantu menggambar jalur SVG dan mengintegrasikan serta menguji panel.

## Uji permainan

Godot 4.7.2 Compatibility diuji pada **1280 × 720** dan **960 × 540**. Input menguji **E** untuk diagnosis, **Tab** untuk mengganti tokoh, **L**, **R**, serta **Esc** untuk membuka panel, menutupnya, dan kembali bermain. Pemeriksaan mencocokkan 12 ikon gejala dan 12 ikon tag dengan ID data. Umpan balik dan petunjuk interaksi tampil bersamaan di dekat Pak Kartono dengan kotak yang terpisah di kedua ukuran. Panel hasil memakai area gulir sehingga tombol lanjut atau ulang tetap terlihat.

Sesi uji menyediakan stok dan posisi pemain. Racikan biasa dan toksik lewat tombol Racik serta evaluasi GameManager. Untuk layar akhir, pengujian menyiapkan empat pasien sembuh dan memicu penyelesaian gerbang. Uji kalah menaikkan Wabah Meter ke 100% setelah menjalankan ulang Stage 1.

[HUD Wira 1280 × 720](hud_1280x720.png) · [HUD Bahula 960 × 540](bahula_960x540.png) · [Kantong, Buku Lontar, dan Kuali](panel.jpg) · [Jeda, menang, dan kalah](hasil.jpg)
