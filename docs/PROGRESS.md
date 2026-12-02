# Progres Dongkrek: Mayangkoro

Setiap fase yang selesai dicatat di bawah ini, yang terbaru paling atas.

## Arah aset: pixel art dan musik pertama (2 Desember 2026)

- **Status:** perlu review. Arah visual dan musik menunggu persetujuanmu sebelum aset dibuat dalam jumlah banyak.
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

## Fase 0: Fondasi proyek (2 Desember 2026)

- **Status:** tertunda.
- **Yang dikerjakan:** paket kerja dan `docs/GDD.md` sudah masuk repo, `.gitignore` untuk Godot sudah dibuat, dan commit pertama sudah ada. Proyek Godot, autoload, input map, GUT, dan alat bukti belum dibuat.
- **Penyebab:** lingkungan cloud tempat Claude bekerja tidak bisa mengunduh Godot maupun GUT. Keduanya diambil dari GitHub (godotengine/godot-builds dan bitwes/Gut), sedangkan akses GitHub di sesi ini hanya untuk repo proyek. Situs godotengine.org juga diblokir oleh aturan jaringan lingkungan ini.
- **Yang dibutuhkan:** izin darimu agar Claude boleh menambahkan repo godotengine/godot-builds dan bitwes/Gut ke sesi (hanya baca). Cara lainnya, jalankan `/fase 0` lewat Claude Code di komputermu sendiri yang sudah terpasang Godot.
- **Catatan:** Godot versi stabil terbaru saat ini kemungkinan 4.7.2, menurut daftar tag image godot-ci di Docker Hub. Angka ini belum dicek ke situs resmi.
