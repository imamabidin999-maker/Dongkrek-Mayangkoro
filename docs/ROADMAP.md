# Roadmap Dongkrek: Mayangkoro

Roadmap ini dikerjakan berurutan, satu fase per sesi, lewat `/fase <nomor>`. Setiap fase ditutup dengan bukti tes dan daftar playtest di `docs/PROGRESS.md`. Angka yang disebut di sini hanya titik awal dan akan disetel saat playtest.

Tahap 1 menghasilkan versi awal yang bisa dimainkan dari awal sampai mengalahkan boss pertama. Tahap 2 mengembangkannya jadi game lengkap.

## Jalur aset

Pixel art dan musik gamelan dikerjakan Claude lewat skrip (`tools/art/` dan `tools/audio/`), jadi tidak perlu menunggu Fase 21. Aturannya:

- Arah visual dan musik di `docs/ARAH-SENI.md` disetujui dulu sebelum aset dibuat dalam jumlah banyak.
- Setelah disetujui, aset untuk tiap fase dibuat di fase itu juga, setelah logikanya lolos tes. Pembagiannya: Fase 1 animasi lengkap Perot dan ubin ruang uji. Fase 2 lagu Kampung Mejayan dipakai Conductor, dilengkapi bunyi dung dan krek. Fase 3 efek sabetan, tusukan, dan boneka latihan. Fase 4 lima musuh. Fase 5 ubin dan properti Kampung Mejayan serta ikon hadiah. Fase 6 ikon berkah. Fase 7 animasi Genderuwo Merah dan musik boss tiga tempo. Fase 8 pendopo, Eyang Palang, Pak Ronda, dan Kaca Benggala. Fase 10 tampilan buku catatan. Fase 11 tampilan menu.
- Fase 21 menjadi putaran poles: merapikan semua aset, membuat cutscene siluet tari topeng, dan menyeimbangkan ulang musik.
- Musik dan pola tabuhan adalah interpretasi sintesis, bukan rekaman tabuhan asli. Kalau rekaman bersama sanggar nanti memungkinkan, rekamannya bisa menggantikan hasil sintesis di Fase 21.

---

## Tahap 1: Versi awal (Kampung Mejayan)

### Fase 0: Fondasi proyek

Tujuan: proyek Godot yang rapi, bisa dites, dan hasilnya bisa dilihat lewat screenshot otomatis.

- Buat proyek Godot 4 (versi stabil terbaru), repositori git, dan .gitignore untuk Godot.
- Atur proyek: resolusi dasar 640×360, skala integer, filter nearest untuk pixel art, 60 fps.
- Buat input map untuk keyboard dan gamepad: gerak, dash, Dung, Krek, interaksi, buka buku, dan pause.
- Siapkan autoload dengan tugas yang jelas: `Events` untuk sinyal global, `GameState` untuk data permanen dan simpan, `RunState` untuk data satu run, dan `Conductor` untuk ketukan musik (diisi di Fase 2).
- Pasang GUT dan buat satu tes contoh.
- Buat alat bukti. Pertama, perintah untuk menjalankan semua tes secara headless. Kedua, perintah yang menjalankan sebuah scene beberapa detik lalu menyimpan screenshot PNG ke `.screens/`, misalnya lewat mode Movie Maker Godot atau skrip yang menyimpan isi viewport. Tambahkan `.screens/` ke .gitignore.
- Isi bagian "Perintah" di CLAUDE.md dengan perintah yang sudah terbukti jalan.

Selesai jika:
- Tes contoh lulus lewat perintah CLI, dan output-nya ditunjukkan.
- Screenshot scene kosong tersimpan dan sudah dilihat.
- Ada commit pertama.

### Fase 1: Gerak Perot

Tujuan: Perot bergerak selincah Zagreus.

- Buat ruang uji berisi dinding dan beberapa rintangan.
- Perot (placeholder) bergerak 8 arah dengan akselerasi singkat. Titik awal kecepatannya 180 px per detik.
- Dash membuat Perot kebal sesaat. Titik awal: jarak sekitar 80 px dalam 0,15 detik, kebal 0,2 detik, jeda 0,35 detik, dan bisa dash dua kali beruntun.
- Kamera mengikuti dengan halus dan pixel art tetap tajam.
- Semua angka di atas dikumpulkan di satu Resource tuning.

Selesai jika:
- Tes logika dash (jeda, kebal, dash beruntun) lulus.
- Ada screenshot ruang uji dengan Perot.
- PROGRESS.md berisi hal-hal yang perlu dirasakan saat playtest.

### Fase 2: Conductor dan penanda ketukan

Tujuan: game tahu persis kapan ketukan musik terjadi.

- Autoload `Conductor` memutar musik, menghitung posisi lagu dari posisi playback ditambah koreksi latensi audio (lihat panduan Godot "Sync the gameplay with audio and music"), lalu memancarkan sinyal ketukan dan birama.
- Buat fungsi yang menilai sebuah aksi: pas ketukan, hampir, atau meleset. Jendela waktunya bisa diatur (titik awal ±90 ms) dan memakai offset kalibrasi.
- Musik sementara dibuat dari bunyi "dung" dan "krek" sintetis dengan tempo yang diketahui (titik awal 100 BPM). Tempo bisa diganti per ruangan.
- Penanda ketukan berupa kunang-kunang (placeholder lingkaran bercahaya) yang berdenyut mengikuti kendang dan bisa dimatikan.
- Buat layar kalibrasi sederhana: pemain menekan tombol mengikuti ketukan, lalu offset rata-ratanya disimpan.

Selesai jika:
- Tes penilaian ketukan dengan waktu buatan, tanpa audio sungguhan, lulus.
- Log selama tiga menit menunjukkan ketukan tidak bergeser lebih dari 15 ms.
- Ada screenshot penanda ketukan.

### Fase 3: Combat dengan keris

Tujuan: pukulan terasa mantap, dan serangan yang pas ketukan terasa istimewa.

- Krek berupa sabetan cepat dengan kombo tiga pukulan. Dung berupa tusukan berat yang lebih lambat.
- Buat hitbox dan hurtbox, knockback, hit-stop singkat, guncangan layar, dan angka damage. Guncangan dan angka damage bisa dimatikan.
- Bonus pas ketukan: titik awal damage ×1,5, ditambah efek visual dan bunyi khusus. Serangan yang meleset tidak dihukum, hanya tidak mendapat bonus.
- Perot punya nyawa, kebal sesaat setelah terkena, dan bisa tumbang. Untuk sementara, tumbang mengembalikan Perot ke ruang uji.
- Sediakan boneka latihan untuk uji coba.

Selesai jika:
- Tes hitungan damage, bonus ketukan, dan kebal setelah terkena lulus.
- Ada screenshot saat Perot memukul boneka latihan.
- PROGRESS.md berisi daftar playtest soal rasa pukulan.

### Fase 4: Musuh Kampung Mejayan

Tujuan: lima jenis musuh yang gampang dibaca pemain umum.

- Kerangka musuh memakai state machine: diam, mengejar, ancang-ancang, menyerang, pulih, dan tumbang. Data tiap musuh disimpan di Resource.
- Lima jenis dengan perilaku berbeda: pengejar cepat yang lemah dan datang berkawan, penyeruduk lambat dengan ancang-ancang jelas, penyerang jarak jauh, musuh yang terlindung dari depan, dan penebar wabah yang meninggalkan zona berbahaya.
- Uji coba agar serangan musuh jatuh tepat di ketukan, sehingga musik membantu pemain membaca serangan. Fitur ini bisa dimatikan per jenis musuh.
- Nama musuh boleh diusulkan, tapi ditandai PERLU DICEK dan dicatat di CEK-BUDAYA.md.
- Buat pemicu gelombang musuh per ruangan.

Selesai jika:
- Tes transisi state machine lulus.
- Ruang uji berisi kelima jenis musuh bisa dimenangkan.
- Ada screenshot pertarungan.

### Fase 5: Struktur run dan perempatan

Tujuan: satu malam utuh dari awal sampai pintu boss.

- Area Kampung Mejayan berisi 8 sampai 10 ruang pertarungan, satu ruang istirahat (Genderuwo Putih), satu toko (Genderuwo Hitam), dan ruang boss di akhir. Urutan dan tata letaknya dipilih dari kumpulan template ruangan.
- Setelah ruangan bersih, muncul perempatan dengan 2 sampai 3 jalan. Tiap jalan menampilkan ikon hadiah ruangan berikutnya: berkah, kelopak mawar, koin, atau pemulih nyawa.
- RunState menyimpan nyawa, berkah, koin, dan kelopak mawar. Kelopak mawar tetap dibawa pulang saat Perot tumbang, sedangkan koin hilang.
- Ruang boss memakai boss placeholder dulu.

Selesai jika:
- Tes generator lulus: dari 1.000 seed, setiap run bisa diselesaikan dan selalu berakhir di ruang boss.
- Satu run penuh bisa dimainkan.
- Ada screenshot perempatan.

### Fase 6: Berkah alat musik

Tujuan: build yang berbeda di setiap run.

- Sistem berkah data-driven: id, alat musik, nama, deskripsi, kelangkaan, level, efek, dan syarat.
- Tiga alat musik: kendang (tempo dan kecepatan), gong (gelombang kejut), dan korek (membuat musuh tersentak). Lima berkah per alat, total 15, dan dua atau tiga di antaranya berinteraksi dengan bonus ketukan.
- Layar memilih satu dari tiga berkah. Berkah yang sama bisa naik level.
- Di versi awal ketiga alat sudah terbuka. Syarat penabuh kembali ke desa menyusul di Tahap 2.
- Nama dan deskripsi berkah ditandai DRAF.

Selesai jika:
- Tes efek dan syarat tiap berkah lulus.
- Kelima belas berkah bisa muncul dan dipakai dalam run.

### Fase 7: Boss Genderuwo Merah

Tujuan: boss pertama yang adil untuk pemain umum.

- Arena khusus dengan tiga fase. Di setiap fase, tempo musik naik dan pola serangan berganti karena Genderuwo Merah makin murka. Pergantian fase ditandai pukulan kendang.
- Ancang-ancang serangan terlihat jelas, dan serangannya jatuh di ketukan.
- Menang membuka gerbang. Untuk sementara, gerbang membawa Perot kembali ke pendopo.

Selesai jika:
- Tes logika pergantian fase lulus.
- Boss bisa dikalahkan dalam permainan, dibuktikan lewat log atau mode uji.
- Ada screenshot setiap fase.

### Fase 8: Pendopo, Pak Ronda, Kaca Benggala, dan simpan

Tujuan: siklus lengkap antara run dan pendopo.

- Buat scene pendopo. Setelah tumbang, Perot terbangun di sana saat fajar.
- Pak Ronda mencatat penyebab tumbang dari RunState dan berkomentar sesuai penyebabnya.
- Kaca Benggala menyediakan 4 sampai 6 upgrade permanen yang dibeli dengan kelopak mawar, misalnya nyawa maksimal, satu kali bangkit per run, atau damage Dung.
- Simpan dan muat data di user://, dengan nomor versi data.

Selesai jika:
- Tes simpan dan muat lulus, termasuk memuat data versi lama.
- Siklus run, tumbang, pendopo, upgrade, lalu run lagi bisa dimainkan.

### Fase 9: Dialog dan alur cerita

Tujuan: cerita bergerak setiap kali Perot pulang.

- Sistem dialog data-driven seperti Hades. Setiap baris punya syarat (penanda cerita, jumlah run, penyebab tumbang terakhir), prioritas, dan hanya muncul sekali. Satu obrolan per tokoh setiap kunjungan.
- Buat penanda cerita dan kepingan ingatan. Nama Tumpi tampil tersensor sampai penanda tertentu terbuka.
- Tulis draf dialog awal: Eyang 10 sampai 15 baris, Pak Ronda 15 sampai 20 komentar tumbang, ibu-ibu desa 8 sampai 10 gosip, Genderuwo Hitam 8 baris, dan Genderuwo Putih 5 baris. Ikuti aturan penulisan di CLAUDE.md dan tandai DRAF.

Selesai jika:
- Tes pemilih dialog (syarat, prioritas, sekali tampil) lulus.
- Dialog bisa diubah dari file data tanpa menyentuh kode.

### Fase 10: Buku catatan Tumpi

Tujuan: codex yang terisi sedikit demi sedikit.

- Buku dibuka dari pendopo dan menu pause, dengan kategori sesuai GDD.
- Setiap entri punya tiga tahap: tips praktis, fakta budaya, dan catatan pribadi Tumpi. Pemicunya: bertemu, mengalahkan beberapa kali, mengobrol, atau peristiwa cerita.
- Ada dua gaya tulisan tangan (Tumpi dan Perot) dengan font sementara yang berbeda, plus coretan pinggir dari Perot.
- Setiap entri punya penanda fakta budaya atau fiksi. Tambahkan deretan melati untuk kedekatan dan daftar berkah.
- Isi entri untuk semua yang ada di versi awal. Fakta budaya diambil dari docs/GDD.md beserta sumbernya.

Selesai jika:
- Tes pembukaan tahap entri lulus.
- Semua entri versi awal bisa terbuka dalam permainan.
- Ada screenshot halaman buku.

### Fase 11: Menu, pengaturan, dan aksesibilitas

Tujuan: ramah untuk pemain umum.

- Buat menu utama, menu pause, dan layar pengaturan.
- Restu Eyang: ketahanan Perot bertambah setiap kali tumbang sampai batas tertentu, dan bisa dinyalakan atau dimatikan kapan saja.
- Pengaturan penanda ketukan, kalibrasi audio, ganti tombol, ukuran teks, volume per jalur, dan pengurangan efek layar.
- Bahasa Indonesia jadi bawaan, dengan struktur terjemahan yang siap untuk bahasa Inggris.

Selesai jika:
- Semua pengaturan tersimpan dan benar-benar dipakai, dibuktikan dengan tes.
- Ada screenshot setiap layar menu.

### Fase 12: Poles dan uji versi awal

Tujuan: versi awal yang siap dicoba orang lain.

- Poles rasa main: partikel, bunyi sementara, dan transisi.
- Keseimbangan awal, dengan target satu run Kampung Mejayan sekitar 12 sampai 20 menit.
- Performa stabil di 60 fps dan tidak ada error di log.
- Ekspor build Windows dan tulis `docs/PLAYTEST.md` berisi panduan uji untuk teman-teman.
- Minta review dari subagent yang belum melihat proses kerja untuk mencocokkan seluruh Tahap 1 dengan roadmap ini.

Selesai jika:
- Build Windows bisa dimainkan dari menu utama sampai mengalahkan Genderuwo Merah.
- Temuan review independen sudah ditindaklanjuti.

---

## Tahap 2: Menuju game lengkap

Fase di tahap ini lebih besar. Kalau terasa terlalu besar, minta Claude memecahnya jadi beberapa sub-fase dulu, lengkap dengan kriteria "Selesai jika", lalu tulis hasilnya di roadmap ini sebelum mulai mengerjakan.

### Fase 13: Area Sawah dan kali
- Musuh baru, template ruangan baru, dan boss Genderuwo Kuning yang menebar ilusi padi emas.
- Genderuwo Kuning juga muncul sebagai juru rayu yang menawarkan kekuatan berkutuk.

### Fase 14: Area Kuburan desa
- Musuh baru dan boss Kyai Condong Campur berupa keris terbang. Mengalahkannya membuka aspect Condong Campur.
- Siapkan titik masuk ke wilayah Calon Arang untuk update nanti.

### Fase 15: Gerbang alam gaib
- Boss Genderuwo Hijau sebagai penjaga gerbang. Setiap kemenangan membuka satu kepingan kebenaran tentang malam itu.

### Fase 16: Tombak, gandewa, aspect, dan jamasan
- Tombak untuk jangkauan dan lemparan. Gandewa dengan tembakan penuh sambil bersimpuh ala jemparingan, kuat tapi membuat Perot diam di tempat.
- Aspect keris Kyai Sengkelat dan Kyai Condong Campur, aspect untuk dua senjata lain, dan jamasan di pendopo dengan bahan air tujuh sumber dari boss.

### Fase 17: Topeng sebagai keepsake
- Topeng Eyang, Tumpi, dan tiap genderuwo didapat lewat hubungan, dengan brem atau pecel sebagai hadiah. Deretan melati di buku ikut terisi.
- Topeng dipilih sebelum run dan bisa ditukar antar-area setelah upgrade tertentu.

### Fase 18: Desa yang pulih
- Penabuh Dongkrek kembali satu per satu lewat cerita. Setiap penabuh menambah satu lapis musik di pendopo dan membuka berkah alat musiknya.
- Rumah-rumah menyala lagi, dan gosip warga berubah seiring Perot diterima.

### Fase 19: Cerita penuh
- Titik balik saat Perot menemukan Tumpi, Mayangkoro sebagai lawan sebenarnya, entri baru bertulisan Tumpi yang muncul dari alam gaib, dan ending arak-arakan Dongkrek bersama seluruh desa.
- Kisah Ratna Manggali sebagai cermin bagi Perot.

### Fase 20: Malam Suro
- Mode sulit berisi tantangan tambahan yang dipilih pemain, dengan hadiah lebih besar.

### Fase 21: Poles aset dan musik
- Merapikan semua pixel art dan musik dari pipeline, lalu mengganti placeholder yang tersisa, tanpa mengubah logika.
- Cutscene kilas balik berupa siluet tari topeng tanpa kata.
- Kalau sudah ada rekaman gamelan asli bersama sanggar, rekaman itu menggantikan musik sintesis di fase ini.

### Fase 22: Rilis
- Optimasi, ekspor final, uji di beberapa PC, dan bahan halaman toko: deskripsi, daftar fitur, dan catatan budaya.

---

## Setelah rilis

Wilayah Calon Arang dan legenda pagebluk lain masuk lewat update, mengikuti filter lore di GDD.
