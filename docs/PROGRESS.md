# Progres Dongkrek: Mayangkoro

Setiap fase yang selesai dicatat di bawah ini, yang terbaru paling atas.

## Fase 0: Fondasi proyek (2 Desember 2026)

- **Status:** selesai.
- **Yang dikerjakan:**
  - Godot 4.7.2 resmi (checksum SHA512 cocok dengan rilis godot-builds) dan GUT 9.7.1, versi GUT untuk Godot 4.7, dipasang di `addons/gut`.
  - `project.godot`: resolusi dasar 640×360, stretch viewport dengan skala integer, filter nearest, maksimal 60 fps, physics 60 tick, renderer Compatibility, dan transform 2D yang menempel ke piksel. Peringatan `untyped_declaration` dijadikan error supaya static typing wajib di semua skrip proyek.
  - Input map 10 aksi untuk keyboard, mouse, dan gamepad: gerak empat arah, dash, krek, dung, interaksi, buka buku, dan jeda. Ditulis oleh `tools/godot/atur_input.gd`.
  - Autoload: `Events` (sinyal global), `GameState` (data permanen, nomor versi data, bahasa bawaan), `RunState` (data satu run), dan `Conductor` (kerangka, diisi di Fase 2).
  - Teks lewat terjemahan CSV sejak awal (`data/terjemahan/teks.csv`, kolom id dan en). Bahasa Indonesia jadi bawaan apa pun bahasa sistemnya.
  - GUT: `.gutconfig.json`, `tests/unit/test_contoh.gd` (contoh pola tes), dan `tests/unit/test_proyek.gd` yang membuktikan semua pengaturan di atas.
  - Alat bukti: `tools/godot/tangkap_layar.gd` menyimpan screenshot 640×360 ke `.screens/` (diabaikan git, diberi `.gdignore`).
  - Preset ekspor Windows (`export_presets.cfg`) dan scene galeri aset di `scenes/debug/`.
  - Bagian Perintah di CLAUDE.md sudah diisi dengan perintah yang terbukti jalan.
- **Bukti:**
  - `godot --headless --path . --import && godot --headless --path . -s res://addons/gut/gut_cmdln.gd` → `Tests 13, Passing Tests 13, Asserts 58, ---- All tests passed! ----`, exit 0.
  - Tes sementara yang sengaja gagal menghasilkan `Failing Tests 1` dan exit 1, jadi perintah tes bisa diandalkan untuk mendeteksi kegagalan. Tes itu sudah dihapus.
  - Satu file tes: `... -gconfig= -gtest=res://tests/unit/test_proyek.gd -gexit` → `Scripts 1, Tests 8, Passing Tests 8`. Tanpa `-gconfig=`, GUT tetap menjalankan semua tes.
  - Tes penjaga `tests/unit/test_skrip.gd` dibuktikan gagal (exit 1) saat ada file tes berisi `var x = 5`, dan saat sebuah scene kehilangan UID-nya. Versi pertama tes UID ternyata tetap lulus karena membaca cache Godot, jadi sekarang tes itu membaca baris pertama file secara langsung.
  - Screenshot scene utama: `Screenshot tersimpan: .../.screens/utama.png (640x360)`. Sudah dilihat, judul dan subjudul tampil dalam bahasa Indonesia di latar biru malam.
  - Screenshot pertama sempat menampilkan teks bahasa Inggris karena locale sistem `en`. Tes `test_bahasa_bawaan_indonesia_apa_pun_locale_sistemnya` ditulis dulu dan terbukti gagal, lalu diperbaiki di GameState.
  - Ekspor: `mkdir -p build/windows && godot --headless --path . --export-release "Windows Desktop" build/windows/DongkrekMayangkoro.exe` → file PE32+ x86-64 110 MB. Paket datanya diuji dengan mesin Linux dan berjalan tanpa error. Isinya tidak memuat `tests/`, `tools/`, maupun berkas GUT.
  - `bash tools/pasang_alat_cloud.sh` diuji dengan memasang ke folder sementara: Godot dan export template diunduh ulang, checksum SHA512 keduanya cocok, dan saat dijalankan kedua kali semuanya dilewati.
  - Semua perintah di CLAUDE.md dijalankan persis seperti tertulis dari clone baru (tanpa cache `.godot`): impor tanpa error, game jalan 120 frame, 13 tes lulus, satu file tes, screenshot, ekspor Windows, tulis ulang input map, rapikan scene, dan kedua skrip aset. Setelah semuanya dijalankan, `git status` tetap bersih. Catatan: di putaran pertama, ekspor hanya saya coba di folder kerja, padahal pesan commit menyebut semua perintah sudah dicoba dari clone baru. Review independen menemukan bahwa ekspor gagal di clone baru karena folder `build/windows` belum ada. Perintahnya sudah diperbaiki dan diuji ulang.
  - Commit pertama sudah ada sejak awal sesi.
- **Keputusan teknis:**
  - Renderer Compatibility (OpenGL 3) dipilih karena ringan untuk PC biasa dan bisa dirender dengan driver software di lingkungan cloud.
  - Maksimal 60 fps diambil apa adanya dari roadmap. Kalau gerakan terasa patah di monitor 120/144 Hz, opsinya menyalakan physics interpolation di Fase 1.
  - Tombol keyboard memakai kode fisik, supaya WASD tetap di tempatnya pada tata letak keyboard lain. Gamepad berlaku untuk semua perangkat (device -1).
  - File `.translation` dibuat oleh proses impor dan tidak di-commit, jadi `--import` wajib dijalankan sekali setelah clone. File `.import` dan `.uid` di-commit.
  - Ikon `.exe` belum dipasang karena butuh rcedit. Ini dicatat untuk fase rilis.
  - Binding keyboard dan mouse memakai nomor perangkat -1 (semua perangkat), supaya tidak bergantung pada nomor perangkat khusus di Godot 4.7.
  - File `.translation` hasil impor ikut di-commit, karena dirujuk `project.godot` dan isinya selalu identik setiap impor.
  - Scene tulis tangan diberi UID lewat `tools/godot/rapikan_scene.gd`, supaya editor tidak mengubahnya saat pertama kali disimpan.
- **Review independen:** subagent yang tidak melihat proses kerja mencocokkan hasil dengan kriteria Fase 0. Semua kriteria terpenuhi kecuali satu, yaitu satu perintah di CLAUDE.md yang belum jalan. Temuannya, yang paling serius dulu:
  1. Perintah ekspor gagal di clone baru karena `build/windows` belum ada. Diperbaiki dengan `mkdir -p`.
  2. GUT melewati file tes yang gagal dikompilasi tapi tetap melaporkan lulus. Diperbaiki dengan tes penjaga.
  3. PROGRESS.md belum diperbarui. Sudah diperbarui.
  4. Binding keyboard dan mouse hanya cocok untuk Godot 4.7. Sekarang memakai -1, dan versi 4.7.2 ditulis tegas di dokumen.
  5. Impor pertama memunculkan error `.translation`. Sekarang file itu di-commit.
  6. Perintah `&&` tidak jalan di PowerShell bawaan Windows. Ada catatannya di CLAUDE.md.
  7. Scene belum punya UID. Sudah diberi UID dan dijaga dengan tes.
  Reviewer juga mengirim penekanan tombol dan klik mouse sungguhan di layar virtual, dan semua aksi terpicu.
- **Yang perlu kamu cek:**
  - Buka proyek di editor Godot 4.7.2. Panel GUT seharusnya muncul di bagian bawah, dan tidak ada error di panel Output.
  - Tekan F5. Jendela 1280×720 terbuka dengan judul dalam bahasa Indonesia. Coba ubah ukuran jendela: gambar membesar dalam kelipatan bulat dan tetap tajam.
  - Buka `scenes/debug/galeri_aset.tscn` lalu tekan F6 untuk melihat semua sprite di dalam game.
  - Kalau sempat, coba ekspor dan jalankan versi Windows di komputermu. Di editor: Editor > Manage Export Templates > Download and Install, lalu Project > Export > Windows Desktop. Folder `build/` tidak ikut ke git, jadi `.exe` yang dibuat Claude di cloud tidak ada di repo, dan Claude juga tidak bisa menjalankan `.exe` di sana.
- **Pertanyaan terbuka:**
  - Apakah tombol bawaannya cocok untukmu? Krek di J atau klik kiri, Dung di K atau klik kanan, dash di Spasi atau Shift. Di gamepad: A dash, X krek, Y dung, B interaksi.

## Revisi aset pertama (2 Desember 2026)

- **Status:** perlu review.
- **Yang dikerjakan:**
  - Wajah Perot tampak samping dirapikan. Sebelumnya wajah menjorok keluar dari bulatan kepala, sekarang tetap di dalamnya dengan hidung satu piksel. Perbandingannya ada di `docs/gambar/perot-samping-sebelum-sesudah.png`.
  - Perot dibuat 8 arah: lima pose digambar tangan, tiga dicerminkan. Lembar sprite jadi 8 baris (bawah, bawah_kanan, kanan, atas_kanan, atas, atas_kiri, kiri, bawah_kiri) × 6 kolom (diam, jalan 4 frame, dash).
  - Pose lima genderuwo disesuaikan dengan perannya di GDD: Merah boss yang murka, Kuning boss dan juru rayu yang menawarkan padi emas, Hitam pedagang yang duduk di balik lapak, Putih penyembuh yang bersila, dan Hijau penjaga gerbang yang bertumpu pada gada.
  - Musik tidak diubah karena bunyi krek sudah terdengar jelas.
- **Bukti:** `python3 tools/art/buat_aset.py` berhasil, dan screenshot `scenes/debug/galeri_aset.tscn` menunjukkan semua sprite tampil benar di Godot.
- **Yang perlu kamu nilai:** lihat `docs/gambar/lembar-gaya.png`. Apakah wajah samping Perot sudah wajar? Apakah pose tiap genderuwo sudah terasa sesuai perannya?
- **Pertanyaan terbuka:** pada arah kiri, keris tampak di tangan kiri karena sprite dicerminkan. Mau dibiarkan, atau tiga arah kiri digambar sendiri?

## Arah aset: pixel art dan musik pertama (2 Desember 2026)

- **Status:** sudah direview. Masukannya ditindaklanjuti di entri Revisi aset pertama di atas.
- **Yang dikerjakan:**
  - Keputusan baru: pixel art dan musik gamelan dibuat Claude lewat skrip, tidak lagi dikerjakan terpisah. CLAUDE.md, ROADMAP (bagian Jalur aset dan Fase 21), MULAI-DI-SINI, dan CEK-BUDAYA sudah disesuaikan. Panduannya ada di `docs/ARAH-SENI.md`.
  - Pipeline gambar di `tools/art/`: Roro Perot (depan, samping, belakang, siklus jalan 4 frame, dash), lima genderuwo 64×64, Eyang Palang, Pak Ronda, satu contoh musuh, ubin dan properti Kampung Mejayan, ikon berkah, kunang-kunang, kelopak mawar, dan koin. Lembar gaya dan mockup layar ada di `docs/gambar/`.
  - Pipeline musik di `tools/audio/`: sintesis bedug, kendang, korek, kentongan, kethuk, kenong, kempul, gong, gong beri, dan demung slendro, ditambah lapisan ketukan modern. Hasilnya lagu `kampung_mejayan_100.ogg` (100 BPM, 32 birama, loop mulus) dan 9 efek bunyi.
- **Bukti:**
  - `python3 tools/art/buat_aset.py` → `Aset gambar selesai dibuat di assets/art` (21 file).
  - `python3 tools/audio/buat_audio.py` → `kampung_mejayan: 3386880 sampel (76.80 dtk), -16.0 LUFS, puncak -1.63 dBFS`, lalu `efek bunyi: 9 file di assets/audio/sfx`.
  - Hasil decode OGG tepat 3.386.880 sampel, sama dengan 32 birama di 100 BPM. Lompatan sampel di titik loop (0,063) lebih kecil daripada di awal gongan lain yang sama-sama dibuka pukulan bedug (0,079 sampai 0,119). Artinya itu serangan bedug biasa, bukan letupan.
  - Pemeriksaan otomatis saat render: semua dung jatuh di ketukan 1 atau 3, dan semua krek utama di sela ketukan.
  - Kedua skrip dijalankan dua kali dan hasilnya identik (dicek dengan sha256).
  - Kenyaringan per kelompok instrumen: dongkrek -20,0, kolotomik -23,1, melodi -22,4, modern -27,6 LUFS.
- **Keputusan teknis:**
  - Sprite digambar sebagai grid teks (satu huruf = satu warna palet), lalu garis luarnya ditambahkan otomatis. Genderuwo dibentuk dari gabungan elips dan kapsul, lalu diberi tekstur bulu.
  - Musik dirender sebelumnya ke OGG dengan tempo tetap, tidak disintesis saat game berjalan. Dengan begitu Conductor bisa memakai posisi playback seperti di panduan Godot.
  - Ekor gong dan reverb dilipat ke awal lagu, jadi loop tidak terputus.
  - OGG di-encode dengan flag bitexact supaya file tidak berubah setiap kali skrip dijalankan.
- **Yang perlu kamu nilai:**
  - Buka `docs/gambar/lembar-gaya.png` dan `docs/gambar/mockup-kampung.png`. Apakah Perot sudah seperti tokoh yang kamu bayangkan? Apakah genderuwo terlalu lucu, atau sudah cukup seram?
  - Dengarkan `assets/audio/musik/kampung_mejayan_100.ogg` sampai berulang. Apakah dung dan krek mudah ditangkap? Korek terlalu nyaring atau malah kurang? Apakah bagian turun (detik 57,6 sampai 67,2) terasa menegangkan?
  - Dengarkan efek bunyi di `assets/audio/sfx/`, terutama `dung_pas.wav` dan `krek_pas.wav` yang nanti jadi hadiah untuk serangan pas ketukan.
- **Pertanyaan terbuka:**
  - Apakah arah visual dan musik ini disetujui? Kalau ya, aset tiap fase dibuat mengikuti bagian Jalur aset di ROADMAP.
  - Perot cukup 3 arah (depan, samping, belakang), atau perlu 8 arah seperti Hades?
