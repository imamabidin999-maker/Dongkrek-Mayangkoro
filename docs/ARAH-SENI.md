# Arah seni dan musik

Status: DRAF. Sudah direvisi sesuai masukan pertama (2 Desember 2026): wajah Perot tampak samping dirapikan, Perot dibuat 8 arah, dan pose genderuwo disesuaikan dengan perannya. Bunyi krek sudah terdengar jelas, jadi musik tidak diubah.

Semua gambar dan musik di proyek ini dibuat Claude lewat skrip, bukan digambar atau direkam tangan. Dokumen ini jadi patokannya, supaya aset yang dibuat di fase mana pun tetap terasa satu dunia.

![Lembar gaya](gambar/lembar-gaya.png)

![Mockup layar Kampung Mejayan](gambar/mockup-kampung.png)

Mockup di atas hanya gambar contoh, belum diambil dari game. Pencahayaannya meniru apa yang nanti dibuat di Godot.

## Visual

### Ukuran dan sudut pandang

- Resolusi dasar 640×360, skala integer, filter nearest.
- Perot dan warga 32×32. Genderuwo 64×64. Musuh kecil sekitar 24×24. Ubin 16×16.
- Sudut pandang 3/4 dari atas. Kepala dibuat agak besar supaya ekspresi terbaca di ukuran kecil.
- Perot bergerak ke 8 arah, dan setiap arah punya gambar sendiri. Tiga arah ke kiri disusun dari cerminan arah kanan, lalu keris dan mawar dipindah supaya keris selalu di tangan kanan dan mawar di sisi kiri kepala. Kalau tangan kanannya ada di sisi yang jauh dari kamera, kerisnya sebagian tertutup badan.
- Lembar sprite Perot berisi 8 baris arah (bawah, bawah_kanan, kanan, atas_kanan, atas, atas_kiri, kiri, bawah_kiri) dan 6 kolom (diam, jalan 4 frame, dash). Urutannya dicatat di `assets/art/karakter/perot.json`.
- Setiap karakter punya bayangan elips di bawah kaki. Titik kaki sprite 32×32 ada di (16, 29), dan angka ini dipakai untuk posisi di game.

### Garis, cahaya, dan warna

- Garis luar 1 piksel berwarna `garis` (#1b1424) di sekeliling siluet, ditambahkan otomatis oleh skrip. Detail di dalam siluet memakai warna bayangan, bukan garis hitam.
- Cahaya datang dari kiri atas. Sisi kanan bawah lebih gelap.
- Semua sprite memakai satu palet di `tools/art/palet.py`. Patokannya dari GDD: merah dan kuning topeng, kontras dengan biru gelap malam, ditambah kode warna lima genderuwo.
- Suasana malam dibuat dengan cahaya, bukan dengan menggelapkan sprite. Di Godot nanti: CanvasModulate biru gelap untuk seluruh layar, lalu PointLight2D untuk oncor, jendela rumah, dan kunang-kunang. Piksel api dan kunang-kunang tetap terang.

### Tokoh

- **Roro Perot.** Kebaya putih (mengacu ke sebutan Wewe Putih di kajian UNS), rambut hitam panjang terurai, setangkai mawar merah di rambut, sampur merah di pinggang, jarik batik, kaki telanjang, keris di tangan kanan. Ciri "perot" diwujudkan lewat senyum miring yang mengejek, bukan lewat bentuk mulut. Di tampak samping, wajah tetap berada di dalam bulatan kepala dengan hidung hanya satu piksel, supaya tidak terlihat menjorok ke depan (perbandingannya ada di `docs/gambar/perot-samping-sebelum-sesudah.png`). Saat dash, kepala condong satu piksel, rambut tertinggal di belakang, dan Perot meninggalkan bayangan pucat seperti wewe. Di game, bayangan itu berupa siluet pucat yang memudar dalam 0,2 detik (`scripts/grafis/siluet.gdshader`).
- **Lima genderuwo.** Wajahnya berupa topeng 24×20 piksel dengan ciri topeng Dongkrek: mata bulat melotot, hidung besar, taring, alis tebal, dan rambut gimbal di sekeliling topeng. Badannya berbulu dengan bentuk dasar yang sama. Warna, raut, pose, dan atributnya mengikuti peran masing-masing di GDD:
  - Merah, boss area pertama (amarah): alis menukik, taring terbuka, kedua lengan terangkat, mata menyala, dan percik api di sekitarnya.
  - Kuning, boss area kedua sekaligus juru rayu kekuatan berkutuk (supiyah): mata licik melirik, seringai, kalung koin emas, dan tangan yang menjulurkan seikat padi emas berkilau. Padi itu juga memberi petunjuk ke ilusi padi emas di pertarungannya.
  - Hitam, pedagang cerewet di sela area (aluamah, serakah tapi enggan bekerja): duduk santai di balik lapak berisi kendi, brem, koin, dan karung. Matanya mengantuk, tapi mulutnya tidak berhenti bicara dan satu tangannya terangkat.
  - Putih, tempat Perot memulihkan diri (mutmainah): duduk bersila dengan mata terpejam dan senyum tenang, memangku kendi, dan berpendar lembut.
  - Hijau, boss penjaga gerbang (berani menanggung akibat): berdiri jaga dengan kedua tangan bertumpu pada gada yang kepalanya menyentuh tanah, seperti arca dwarapala di gerbang candi. Topengnya retak di dahi, sebagai tanda ia menanggung akibat perbuatannya.
- **Eyang Palang.** Blangkon batik, beskap gelap berkancing emas, jenggot dan alis putih, bertongkat. Selalu tampil berwibawa.
- **Pak Ronda.** Berpeci, berselimut sarung kotak-kotak, membawa kentongan, mata terpejam karena mengantuk. Lucunya datang dari kebiasaannya, bukan dari fisiknya.

### Lingkungan dan antarmuka

- Kampung Mejayan: tanah gelap, jalan desa, rumput, dinding gedhek, pagar bambu, rumah limasan bergenteng dengan jendela yang menyala, pohon beringin, oncor bambu, dan kelopak mawar yang ditabur di perempatan.
- Dinding di ubin: kalau di bawahnya lantai, yang tampak sisi anyaman gedhek. Kalau di bawahnya masih dinding, yang tampak bagian atasnya yang berkayu. Aturan ini dipakai `scripts/dunia/ubin_ruangan.gd`.
- Penanda ketukan berupa kunang-kunang 8×8 dengan 4 frame. Frame 0 jatuh tepat di ketukan, lalu meredup sampai ketukan berikutnya.
- Ikon berkah kendang, gong, dan korek. Ikon korek mengikuti deskripsi sumber: kayu persegi dengan tangkai bergerigi.

## Musik

Musiknya hasil sintesis. Setiap instrumen dibuat dari model fisik sederhana: membran untuk bedug dan kendang, logam berombak untuk gong, kempul, dan kenong, serta resonansi kayu untuk korek dan kentongan.

### Instrumen

- Instrumen Dongkrek: bedug, kendang (pukulan dhe, tak, tung, ket), korek, kentongan, kethuk, kenong, kempul, gong, dan gong beri.
- Tambahan dari kita: demung atau saron bernada slendro untuk melodi, serta lapisan modern berupa kick, bas, hi-hat, dan dengung latar. GDD memang meminta gamelan Dongkrek dipadukan dengan ketukan modern.

### Aturan ritme yang dipakai gameplay

- Dung (bedug dan kendang dhe) selalu jatuh di ketukan 1 dan 3.
- Krek (korek) selalu jatuh di sela ketukan, yaitu langkah 2, 6, 10, dan 14 dari 16 langkah per birama.
- Kedua aturan ini diperiksa otomatis setiap kali lagu dirender, dan render gagal kalau ada yang melanggar.
- Satu gongan sama dengan 4 birama (16 ketukan), memakai pola mirip lancaran yang digeser supaya gong jatuh di ketukan pertama siklus. Gong dan kenong di ketukan 1, kempul di ketukan 3 pada birama 2 sampai 4, kethuk di ketukan 2 dan 4.
- Tempo tetap di setiap lagu. Perubahan tempo, misalnya saat Genderuwo Merah makin murka, dibuat sebagai lagu terpisah yang disambung di batas birama.

### Laras, kenyaringan, dan format

- Laras slendro perkiraan: nada 1 = 290 Hz, lalu 0, 231, 474, 717, dan 955 sen. Gamelan asli tiap sanggar punya tuning sendiri.
- Musik dinormalkan ke -16 LUFS dengan puncak di bawah -1 dBFS. Sub-bass di bawah 38 Hz dibuang supaya tidak menghabiskan ruang di speaker kecil.
- Musik disimpan sebagai OGG Vorbis yang di-loop mulus. Panjangnya pas sekian birama, dan ekor gong serta reverb dilipat ke awal lagu. Di sebelah setiap file `.ogg` ada file `.json` berisi BPM, jumlah birama, dan panjang loop dalam sampel untuk Conductor.
- Efek bunyi disimpan sebagai WAV mono 44,1 kHz.
- Lagu pertama: `kampung_mejayan_100.ogg`, 100 BPM, 32 birama (76,8 detik). Susunannya: buka, kendang masuk, melodi A, melodi B, rame, rame B, turun dengan titir menanjak, lalu kembali penuh.

### Batasan yang perlu diingat

Claude tidak bisa mendengar audio. Yang bisa dicek hanya angka: kenyaringan tiap kelompok instrumen, keseimbangan pita frekuensi, puncak, panjang loop, dan spektrogram. Enak atau tidaknya musik tetap harus dinilai dengan telinga.

## Cara merevisi

- Gambar: ubah file di `tools/art/`, lalu jalankan `python3 tools/art/buat_aset.py`.
- Musik: ubah pola atau volume trek di `tools/audio/lagu_kampung.py`, atau bunyi instrumennya di `tools/audio/instrumen.py`, lalu jalankan `python3 tools/audio/buat_audio.py`.
- Kedua skrip selalu menghasilkan file yang sama persis kalau masukannya sama, jadi perubahan di git hanya muncul kalau memang ada yang diubah.

## Sumber instrumen

Daftar instrumen dan deskripsi korek diambil dari ringkasan hasil pencarian. Artikel-artikelnya belum dibaca langsung karena situsnya tidak bisa dibuka dari lingkungan kerja Claude, jadi masih perlu dicek:

- [Mengenal Dongkrek, Tarian Khas Madiun untuk Usir Wabah Penyakit](https://www.detik.com/jatim/budaya/d-5928073/mengenal-dongkrek-tarian-khas-madiun-untuk-usir-wabah-penyakit), detikJatim
- [Kesenian Dongkrek, Warisan Budaya Tak Benda Indonesia](https://www.goodnewsfromindonesia.id/2023/11/06/kesenian-dongkrek-warisan-budaya-tak-benda-indonesia), GNFI
- [Artikel analisis musik Dongkrek](https://journal.student.uny.ac.id/musik/article/download/9819/9473), jurnal mahasiswa UNY
- [Marianto preserving Madiun's Dongkrek art](https://www.kompas.id/baca/english/2022/12/07/marianto-preserving-madiuns-dongkrek-art), Kompas
