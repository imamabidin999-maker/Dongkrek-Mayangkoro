# Dongkrek: Mayangkoro

Game action roguelite 2D ala Hades, berlatar ritual Dongkrek di Mejayan, Madiun. Pemain menjadi Roro Perot yang tiap malam masuk ke alam gaib untuk mencari Roro Ayu Tumpi.

- Desain lengkap ada di `docs/GDD.md`. File ini sumber kebenaran untuk semua keputusan desain.
- Rencana kerja per fase ada di `docs/ROADMAP.md`.
- Status terakhir ada di `docs/PROGRESS.md`. Baca file ini di awal setiap sesi.
- Hal budaya yang belum pasti dicatat di `docs/CEK-BUDAYA.md`.
- Arah pixel art dan musik ada di `docs/ARAH-SENI.md`.

## Perintah

Bagian ini diisi di Fase 0 dengan perintah yang sudah terbukti jalan, lalu dijaga tetap benar. Semua perintah dijalankan dari akar repo. Di Windows, ganti `godot` dengan path ke `Godot_v4.7.2-stable_win64_console.exe`.

- Menyiapkan alat di sesi cloud Linux (Godot 4.7.2 dengan cek SHA512, export template, Xvfb, paket Python): `bash tools/pasang_alat_cloud.sh`. Repo godotengine/godot-builds harus bisa dibaca dulu (add_repo, hanya baca). Aman dijalankan berulang.
- Impor aset (wajib sekali setelah clone, dan setelah menambah atau mengubah aset): `godot --headless --path . --import`
- Menjalankan game: `godot --path .`
- Menjalankan semua tes: `godot --headless --path . --import && godot --headless --path . -s res://addons/gut/gut_cmdln.gd` (exit code 0 kalau semua lulus, 1 kalau ada yang gagal). Di PowerShell bawaan Windows yang belum mendukung `&&`, jalankan kedua perintah satu per satu. GUT melewati file tes yang gagal dikompilasi tanpa membuatnya gagal, jadi `tests/unit/test_skrip.gd` memuat semua skrip proyek dan gagal kalau ada yang rusak. `tests/integrasi/test_keluar_game.gd` menjalankan game di proses Godot terpisah (memakai file Godot yang sedang menjalankan tes) untuk meniru pemain menutup jendela.
- Menjalankan satu file tes: `godot --headless --path . -s res://addons/gut/gut_cmdln.gd -gconfig= -gtest=res://tests/unit/test_proyek.gd -gexit` (`-gconfig=` wajib, kalau tidak semua tes ikut jalan)
- Mengambil screenshot otomatis sebuah scene: `godot --path . --audio-driver Dummy -s res://tools/godot/tangkap_layar.gd -- --scene=res://scenes/utama/utama.tscn --detik=1 --keluar=.screens/utama.png`. Di Linux tanpa layar (lingkungan cloud), awali dengan `xvfb-run -a -s "-screen 0 1280x720x24"`. Hasilnya PNG 640x360. Tambahkan `--setel=/root/Conductor:posisi_tes=2.4` untuk mengisi properti sebuah node sesaat sebelum layar ditangkap, misalnya membekukan lagu tepat di ketukan supaya kunang-kunang tertangkap di puncak denyutnya. Beberapa isian dipisah titik koma.
- Mencatat ketukan Conductor selama tiga menit dan memeriksa ketukannya tidak bergeser lebih dari 15 ms: `godot --headless --path . -s res://tools/godot/log_ketukan.gd -- --detik=180`. Hasilnya ringkasan di layar dan `.screens/log_ketukan.csv`, dengan exit code 0 kalau lulus. Mode headless memakai driver audio Dummy. Jalankan tanpa `--headless` untuk mengukur dengan driver audio sungguhan.
- Menulis ulang tata bus audio (bus Musik dan Efek) ke `default_bus_layout.tres`: `godot --headless --path . -s res://tools/godot/atur_bus_audio.gd`
- Ekspor build Windows: `mkdir -p build/windows && godot --headless --path . --export-release "Windows Desktop" build/windows/DongkrekMayangkoro.exe` (butuh export template 4.7.2 terpasang). Folder tujuannya harus sudah ada. Di Windows, buat dulu dengan `mkdir build\windows`.
- Menulis ulang input map setelah daftar aksi diubah: `godot --headless --path . -s res://tools/godot/atur_input.gd`
- Memberi UID pada scene yang ditulis tangan (lalu jalankan impor): `godot --headless --path . -s res://tools/godot/rapikan_scene.gd`. Tes `test_semua_scene_punya_uid` mengingatkan kalau lupa.
- Membuat ulang semua gambar: `python3 tools/art/buat_aset.py`
- Membuat ulang musik dan efek bunyi: `python3 tools/audio/buat_audio.py` (tambahkan `--stem` untuk menyimpan stem per kelompok instrumen di `.screens/stem/`)

## Teknologi

- Godot 4.7.2 (atau rilis 4.7.x yang lebih baru) dengan GDScript dan static typing. Tanpa C# dan tanpa plugin berbayar. Static typing dipaksa: deklarasi tanpa tipe dianggap error.
- 2D dengan sudut pandang 3/4 dari atas. Karakter pixel art 32×32, resolusi dasar 640×360, skala integer, filter nearest.
- Tes logika memakai GUT. Target awal PC Windows.
- Alat pembuat aset: Python 3 dengan numpy, scipy, dan Pillow, ditambah ffmpeg yang mendukung libvorbis.

## Cara kerja

- Satu fase per sesi lewat `/fase <nomor>`. Jangan melompati fase dan jangan mengerjakan fase berikutnya tanpa diminta.
- Bukti dulu, baru bilang selesai. Tunjukkan perintah tes dan output-nya. Untuk perubahan visual, ambil screenshot otomatis lalu lihat hasilnya.
- Commit kecil untuk setiap langkah yang lolos tes, dengan pesan commit berbahasa Indonesia.
- Keputusan desain di GDD tidak diubah tanpa bertanya. Kalau ada yang ambigu atau bertentangan, tanya dulu.
- Semua angka tuning (kecepatan, damage, jendela ketukan, jeda) dikumpulkan di Resource atau file konstanta, tidak tersebar di kode. Angka di ROADMAP hanya titik awal.
- Konten (senjata, berkah, musuh, ruangan, dialog, entri buku) dibuat data-driven, jadi bisa diubah tanpa menyentuh kode logika.
- Pixel art dan musik gamelan dibuat Claude lewat skrip di `tools/art/` dan `tools/audio/`, mengikuti `docs/ARAH-SENI.md`. File hasilnya di `assets/` ikut di-commit, tapi sumber kebenarannya tetap skrip. Untuk mengubah gambar atau bunyi, ubah skripnya lalu jalankan ulang. Jangan edit PNG, OGG, atau WAV secara langsung.
- Selama logika sebuah fitur belum stabil, cukup pakai placeholder sederhana dengan kode warna genderuwo (merah, kuning, hitam, putih, hijau). Setelah lolos tes, pasang aset dari pipeline tanpa mengubah logika.
- Claude tidak bisa mendengar audio. Setiap perubahan musik dicek lewat angka (kenyaringan, puncak, keseimbangan pita frekuensi, panjang loop) dan tetap harus didengar pemilik proyek.

## Penulisan teks game

- Bahasa Indonesia dengan bumbu bahasa Jawa secukupnya. Semua teks lewat sistem terjemahan Godot sejak awal.
- Dialog dan candaan harus mengalir seperti obrolan orang sungguhan, tidak terkesan buatan AI. Hindari kalimat yang terlalu rapi, deretan tiga hal yang serba seimbang, kata-kata motivasi, dan lelucon yang menjelaskan dirinya sendiri. Lebih baik pendek, spesifik, dan sesekali menggantung.
- Humor hanya ada di pinggir: pendopo, Pak Ronda, Genderuwo Hitam dan Kuning, gosip warga, dan mulut pedas Perot. Malam kematian Perot, Tumpi, dan Mayangkoro selalu serius.
- Semua teks baru ditandai DRAF sampai direview.

## Aturan budaya

- Eyang Palang (Raden Ngabehi Lo Prawirodipuro) punya keturunan nyata. Dia tetap berwibawa, menyimpan rahasia karena sayang, dan tidak pernah jadi boss atau tokoh jahat.
- Tokoh yang dihormati warga, seperti Mbah Buyut Cili, hanya muncul sebagai pelindung.
- Bentuk mulut Roro Perot tidak pernah jadi bahan ejekan. "Perot" diwujudkan sebagai raut mengejek dan mulut pedasnya.
- Setiap entri buku catatan Tumpi menandai mana fakta budaya dan mana fiksi game. Fakta budaya baru harus punya sumber. Kalau ragu, catat di `docs/CEK-BUDAYA.md`.

## Istilah

Run = satu malam ritual. Berkah = boon. Topeng = keepsake. Aspect = varian senjata. Buku catatan Tumpi = codex. Kaca Benggala = upgrade permanen. Restu Eyang = mode bantuan. Malam Suro = mode sulit. Dung = serangan berat di ketukan kuat. Krek = serangan cepat di sela ketukan.
