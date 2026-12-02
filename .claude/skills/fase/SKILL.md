---
name: fase
description: "Kerjakan satu fase dari docs/ROADMAP.md game Dongkrek: Mayangkoro, mulai dari rencana sampai bukti tes dan catatan progres."
argument-hint: "[nomor-fase]"
disable-model-invocation: true
---

Kerjakan Fase $ARGUMENTS dari docs/ROADMAP.md.

1. Baca docs/PROGRESS.md, bagian Fase $ARGUMENTS di docs/ROADMAP.md, dan bagian docs/GDD.md yang berkaitan. Kalau docs/GDD.md belum ada atau fase sebelumnya belum selesai, berhenti dan beri tahu aku.
2. Tulis rencana singkat: file yang akan dibuat atau diubah, urutan langkah, dan cara membuktikan setiap kriteria "Selesai jika". Kalau ada yang ambigu atau bertentangan dengan GDD, tanyakan dulu sebelum menulis kode.
3. Kerjakan langkah demi langkah. Setelah setiap langkah, jalankan tes. Untuk perubahan visual, ambil screenshot otomatis lalu lihat hasilnya. Commit setiap langkah yang lolos.
4. Kalau sebuah masalah sudah dua kali gagal diperbaiki dengan cara yang sama, berhenti dan jelaskan pilihan yang ada.
5. Setelah semua kriteria terpenuhi, minta subagent yang belum melihat proses kerjamu untuk mencocokkan hasilnya dengan kriteria fase ini. Tindak lanjuti temuan yang berpengaruh.
6. Perbarui docs/PROGRESS.md dengan format ini:
   - Fase dan tanggal
   - Status: selesai, perlu playtest, atau tertunda
   - Yang dikerjakan
   - Bukti: perintah yang dijalankan dan ringkasan output-nya
   - Keputusan teknis yang diambil
   - Hal yang perlu aku rasakan saat playtest
   - Pertanyaan terbuka
7. Kalau perintah di CLAUDE.md berubah, perbarui bagian "Perintah" di sana.
8. Laporkan ke aku dalam bahasa Indonesia: ringkasan, bukti tes, daftar playtest, dan pertanyaan terbuka. Jangan lanjut ke fase berikutnya.
