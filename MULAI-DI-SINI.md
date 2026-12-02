# Mulai di sini

Paket ini menyiapkan proyek Dongkrek: Mayangkoro supaya bisa dikerjakan bersama Claude Code dari nol sampai rilis, satu fase demi satu fase. Kamu tidak perlu menulis prompt panjang setiap kali. Konteks proyek sudah ada di file-file ini, jadi cukup jalankan satu perintah per fase.

## Isi paket

- `CLAUDE.md` berisi aturan dan konteks proyek yang dibaca Claude Code di setiap sesi.
- `docs/ROADMAP.md` berisi 23 fase kerja, dari fondasi proyek sampai rilis, lengkap dengan kriteria selesai.
- `docs/PROGRESS.md` adalah catatan progres yang diperbarui Claude di akhir setiap fase.
- `docs/CEK-BUDAYA.md` berisi hal budaya yang perlu kamu tanyakan ke sanggar.
- `.claude/skills/fase/SKILL.md` adalah perintah `/fase` untuk menjalankan satu fase.
- `docs/ARAH-SENI.md` berisi arah pixel art dan musik, lengkap dengan lembar gaya dan mockup layar di `docs/gambar/`.
- `tools/art/` dan `tools/audio/` berisi skrip yang membuat semua gambar dan musik di `assets/`.

## Persiapan (cukup sekali)

1. Pasang Godot 4.7.2 (atau rilis 4.7.x yang lebih baru), Git, dan Claude Code. Proyek ini memakai fitur Godot 4.7, jadi versi yang lebih lama tidak disarankan.
2. Buat folder proyek, misalnya `dongkrek-mayangkoro`, lalu salin seluruh isi paket ini ke dalamnya. Folder `.claude` termasuk folder tersembunyi, jadi pastikan ikut tersalin.
3. Dokumen konsep sudah diekspor ke `docs/GDD.md`, dan Claude Code memakai file ini sebagai acuan desain. Kalau nanti dokumen konsepnya kamu ubah, ekspor ulang ke file yang sama supaya isinya tetap sinkron.
4. Kalau ingin membuat ulang gambar atau musik di komputermu sendiri, pasang Python 3, jalankan `pip install numpy scipy pillow`, dan pasang ffmpeg. Langkah ini tidak wajib untuk memainkan game.
5. Buka terminal di folder proyek, jalankan `claude`, lalu ketik:

```
/fase 0
```

## Kalau memakai Claude Code di cloud (aplikasi Claude)

Setiap sesi cloud dimulai dari mesin kosong, jadi Godot perlu dipasang lagi. Awali sesi baru dengan prompt ini, lalu lanjutkan seperti biasa dengan `/fase <nomor>`:

```
Tambahkan repo godotengine/godot-builds dan bitwes/Gut (hanya baca), lalu jalankan bash tools/pasang_alat_cloud.sh dan baca docs/PROGRESS.md.
```

Skrip itu memasang Godot 4.7.2 resmi (dicek checksum-nya), export template, layar virtual untuk screenshot, dan paket Python untuk skrip aset. Kalau kamu bekerja di komputer sendiri, skrip ini tidak diperlukan.

## Siklus setiap fase

1. Ketik `/fase <nomor>`. Claude akan membaca roadmap, menulis rencana, lalu mengerjakan, mengetes, dan mencatat progres.
2. Baca laporannya. Kalau Claude bertanya, jawab di sesi yang sama.
3. Mainkan bagian yang baru dibuat dengan bantuan daftar playtest di `docs/PROGRESS.md`, lalu sampaikan apa yang terasa kurang. Contoh prompt-nya ada di bawah.
4. Kalau sudah puas, ketik `/clear`, lalu lanjut ke fase berikutnya.

Kalau Claude sudah dua kali salah memperbaiki hal yang sama, jangan dikoreksi untuk ketiga kalinya. Ketik `/clear`, lalu tulis ulang permintaanmu dengan lebih jelas, termasuk apa yang sudah kamu pelajari dari dua percobaan tadi.

## Prompt yang sering dipakai

Ganti bagian di dalam tanda kurung siku sesuai keadaanmu.

Menyetel rasa main:

```
Saat playtest, [dash terasa terlalu pendek dan Krek terasa lambat]. Ubah nilainya di Resource tuning, jelaskan nilai lama dan barunya, lalu jalankan tes lagi.
```

Memperbaiki bug:

```
Saat [Perot dash di pojok ruangan], terjadi [Perot menembus dinding]. Tulis tes yang mereproduksi masalah ini dulu, baru perbaiki, lalu tunjukkan tesnya lulus.
```

Merevisi gambar:

```
Sprite [Perot] masih kurang [garang saat dash]. Ubah skripnya di tools/art, buat ulang asetnya, lalu tunjukkan gambar sebelum dan sesudahnya.
```

Merevisi musik:

```
Lagu [Kampung Mejayan] terasa [terlalu ramai di bagian rame, dan krek-nya kurang kedengaran]. Ubah di tools/audio, render ulang, lalu jelaskan apa saja yang kamu ubah.
```

Menulis atau merevisi dialog:

```
Tulis ulang komentar Pak Ronda untuk penyebab tumbang [terkena zona wabah]. Ikuti aturan penulisan di CLAUDE.md, beri tiga pilihan, dan tandai DRAF.
```

Meminta review independen:

```
Pakai subagent yang belum melihat percakapan ini untuk mereview hasil Fase [nomor] terhadap docs/ROADMAP.md. Laporkan kriteria yang belum terpenuhi dan bug yang berpengaruh, abaikan soal gaya kode.
```

Memecah fase besar di Tahap 2:

```
Fase [nomor] terlalu besar untuk satu sesi. Pecah jadi beberapa sub-fase dengan kriteria "Selesai jika" masing-masing, tulis di docs/ROADMAP.md, lalu tunggu persetujuanku.
```

## Kalau ingin Claude bekerja tanpa ditunggui

Nyalakan mode otomatis, lalu pakai `/goal` supaya Claude terus bekerja sampai kriteria fase terbukti:

```
/goal Semua kriteria "Selesai jika" Fase [nomor] di docs/ROADMAP.md terbukti lewat output tes dan screenshot di percakapan ini, dan docs/PROGRESS.md sudah diperbarui. Berhenti setelah 40 giliran.
```

Cara ini cocok untuk fase yang hasilnya bisa dibuktikan lewat tes. Untuk urusan rasa main, tetap kamu yang harus mencoba.

## Yang tetap jadi bagianmu

Claude Code bisa menulis kode, tes, dan draf teks, sekaligus membuat pixel art dan musik gamelan lewat skrip. Tapi ada yang tetap harus kamu nilai sendiri. Rasa main hanya bisa dinilai lewat playtest, jadi kamu yang memutuskan apakah dash dan pukulan sudah enak. Claude juga tidak bisa mendengar musik buatannya, jadi telingamu yang menentukan apakah gamelannya enak dan terasa Dongkrek. Sebelum rilis, periksa semua teks bertanda DRAF dan isi `docs/CEK-BUDAYA.md`. Kalau suatu saat bisa berkonsultasi ke sanggar, bawa juga lembar gaya dan lagu demonya.
