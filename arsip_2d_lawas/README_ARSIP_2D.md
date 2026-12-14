# Arsip Aset & Scene 2D Lawas — Husada Girah

Folder ini menyimpan seluruh scene pratinjau 2D lama, skrip pratinjau 2D lama, dan aset karakter/lingkungan 2D yang sudah tidak dipakai sejak tampilan utama **Husada Girah** beralih penuh ke **3D miring ala *Ravenswatch*** (`Stage01_DesaGirah3D.tscn` + `MainMenu.tscn`).

Folder ini dilengkapi berkas `.gdignore` sehingga Godot 4 tidak mengimpor atau menampilkan aset lawas ini di *FileSystem Dock* maupun paket ekspor, namun seluruh berkas tetap tersimpan aman sebagai arsip sejarah.

## Isi yang Diarsipkan (100% Tidak Direferensikan Scene Aktif)
- `scenes_preview/`: `DesaGirah.tscn`, `Stage01_PratinjauGerak.tscn`, `Stage01_PratinjauTataRuang.tscn`, `Stage01_SudutGirah.tscn`.
- `scripts_preview/`: `sudut_girah/` (`Balai.gd`, `Pratinjau.gd`, `TokohIlustrasi.gd`) serta `Stage01_PratinjauGerak.gd` dan `Stage01_PratinjauTataRuang.gd`.
- `assets_preview_lawas/`: `sudut_girah/` serta karakter 2D pratinjau `wira.svg` & `bahula.svg`.
- `assets_godot_individual/`: kumpulan aset 2D terpisah lawas yang tidak dipakai oleh scene mana pun.

## Catatan Inti Simulasi (Tetap Berada di Proyek untuk Sementara)
- `scenes/stages/Stage01_DesaGirah.tscn` tidak dipindah ke sini karena masih berperan sebagai **mesin simulasi fisika & logika tersembunyi (`$Simulasi2D`)** di dalam `Stage01_DesaGirah3D.tscn` (visual 2D-nya dimatikan 100% saat bermain, pemain hanya melihat dan bermain di dunia 3D melalui `[F5]` dan `MainMenu.tscn`).
- Aset sprite `assets/stage01/girah/` masih dipakai sementara oleh `Stage02_HutanSendang.tscn`–`Stage04_AltarDurga.tscn` hingga Stage 2–4 ikut ditingkatkan ke tampilan 3D miring ala *Ravenswatch*.
