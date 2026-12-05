# Stage 1 · Musik dan efek suara

Jalankan [Stage 1](../../../scenes/stages/Stage01_DesaGirah.tscn) dengan **F5**. Musik «Pelita Girah» berulang setiap 64 detik. Motif petikan logam, ketukan kayu, nada rendah mirip gong, dan suling sintetis mengikuti suasana hangat dan muram dalam [GDD §7.3](../../02_GDD.md). Musik merendah saat Buku Lontar atau Kuali terbuka. Jeda menghentikan musik di posisi saat ini, dan lanjut memulihkannya dari posisi tersebut. Coba ulang memulai musik dari awal.

## Inventaris dan kredit

**Kredit aset.** Komposisi, efek, dan sintesis orisinal dibuat untuk proyek Husada Girah dengan bantuan OpenAI Codex. Semua suara dihasilkan dari osilator dan derau pada [sumber Python yang dapat diedit](../../../assets/audio/stage01/sumber/buat_audio.py). Paket memakai nol sampel, rekaman, atau musik pihak ketiga. Ekspor siap pakai ialah satu Ogg Vorbis stereo dan 20 WAV PCM 16-bit pada 48 kHz. [Folder audio](../../../assets/audio/stage01)

Pemasangan memakai [AudioGirah](../../../scenes/components/Stage01Audio.tscn), [pengikat sinyal](../../../scripts/stages/Stage01_Audio.gd), dan [konfigurasi bus](../../../default_bus_layout.tres). Nilai awal mixer ialah Master −2 dB, BGM −11 dB, dan SFX −7 dB. Bunyi antarmuka diturunkan 4 dB lagi pada node pemutar.

| Paket | Dipakai ulang | Dibuat dan terpasang |
| --- | --- | --- |
| Eksplorasi | Arah suasana dalam GDD | `desa_girah.ogg` pada `AudioGirah/Musik`. Dekoder mengulang stream. |
| UI dan transisi | Tombol Godot, status Buku Lontar, Kuali, sinyal jeda, dan perpindahan kamera | `klik.wav`, `lontar.wav`, dan `lumpang.wav` pada `AudioGirah/Antarmuka`. `alih_tokoh.wav` pada `AudioGirah/Efek`. |
| Diagnosis, panen, dan pengobatan | Sinyal diagnosis, hasil petik, dan evaluasi ramuan | `diagnosis.wav`, `panen.wav`, `panen_baru.wav`, `sembuh.wav`, dan `pulih_sebagian.wav` pada `AudioGirah/Efek`. Panen pertama menumpuk bunyi petik dan denting penemuan. |
| Racik | Hasil racik dari GameManager | `racik_berhasil.wav` untuk hasil normal, `racik_gagal.wav` untuk penolakan atau hasil pengobatan gagal, dan `racik_toksik.wav` untuk hasil toksik. Semua melalui `AudioGirah/Efek`. |
| Pertarungan | Serangan, benturan yang diterima, dash, dan musuh kalah | `tebas.wav`, `kena.wav`, `dash.wav`, serta `hewan_kalah.wav` pada `AudioGirah/Efek`. Tebasan dan benturan dapat berbunyi bersamaan. |
| Gerbang dan akhir | Status Gerbang Utara serta sinyal menang dan kalah | `gerbang_terkunci.wav`, `gerbang_terbuka.wav`, `gerbang_lewat.wav`, dan `wabah_penuh.wav` pada `AudioGirah/Efek`. |

Pemicu yang diminta sudah punya klip. Untuk versi yang memakai rekaman, klip opsional yang masih perlu disediakan ialah helaan napas lega dan rekaman instrumen tradisional. Paket ini memakai timbre sintetis dan denting penyembuhan.

## Uji Godot

Godot 4.7.2 Compatibility diuji dengan WASAPI pada **1280 × 720** dan **960 × 540**. Pengujian merekam bus Master, membandingkan BGM normal dengan level BGM yang diturunkan, dan memeriksa mute BGM serta SFX secara terpisah. Tes memulai pemutaran dekat akhir Ogg untuk memeriksa putaran balik dekoder. Jeda diuji dengan membandingkan posisi musik sebelum dan sesudah berhenti. Coba ulang dari layar hasil maupun panel jeda memuat pemain audio baru.

Dalam segmen musik yang diukur, level Master sekitar −31 dBFS RMS. Pada uji dengan bus BGM diturunkan 12 dB, jendela ukur berikutnya berada sekitar −46 dBFS RMS. Puncak rangkaian uji di kedua ukuran adalah −4,5 dBFS.

Tombol dan alur asli memicu diagnosis, panen, racik normal dan toksik, pengobatan, Tab, tebasan, benturan, dan dash. Posisi pemain dan bahan uji disiapkan agar pemicu bisa diperiksa berurutan. Untuk gerbang, pengujian mengisi status pasien yang tersisa sembuh lalu memicu interaksi gerbang. Kalah diuji dengan menaikkan Wabah Meter ke 100%.

[Cuplikan musik](pelita_girah.mp3) · [Rekaman mixer dari rangkaian uji](uji_mixer.mp3)
