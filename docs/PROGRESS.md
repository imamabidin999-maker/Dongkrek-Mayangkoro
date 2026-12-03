# Progres Dongkrek: Mayangkoro

Setiap fase yang selesai dicatat di bawah ini, yang terbaru paling atas.

## Fase 2: Conductor dan penanda ketukan (3 Desember 2026)

- **Status:** perlu playtest. Ketiga kriteria sudah terbukti lewat tes, log, dan screenshot, tapi rasa ketukannya (jendela pas, kunang-kunang, kalibrasi) hanya bisa dinilai dengan telinga dan tanganmu.
- **Yang dikerjakan:**
  - `Conductor` memutar lagu di bus Musik dan menghitung waktu lagu dari posisi playback, ditambah waktu sejak audio terakhir dicampur, dikurangi latensi keluaran (cara di panduan Godot "Sync the gameplay with audio and music"). Dari waktu itu Conductor memancarkan sinyal `ketukan` dan `birama`. Waktu lagu terus maju melewati loop, tidak pernah mundur, dan diam di tempat saat game dijeda.
  - Penilai ketukan (`PenilaiKetukan`) memberi pas, hampir, atau meleset. Jendela pas ±90 ms, hampir ±150 ms, dan offset kalibrasi pemain ikut dihitung. Sesuai `docs/ARAH-SENI.md`, Dung dinilai terhadap ketukan 1 dan 3 (bedug dan kendang dhe), Krek terhadap sela ketukan (korek). Semua angkanya di `data/tuning/ritme.tres`.
  - Lagu: Kampung Mejayan 100 BPM diputar di ruang uji. Ada juga dua lagu sementara dari dung dan krek saja (100 dan 120 BPM) dan satu lagu kalibrasi. Tempo, panjang loop, dan pola denyut tiap lagu dibaca dari `.json` di sebelah `.ogg`-nya, dan tiap ruangan memilih lagunya sendiri lewat `lagu_ruangan`.
  - Bunyi dung dan krek, masing-masing dengan versi khusus kalau pas, diputar di bus Efek.
  - Kunang-kunang terbang di dekat kepala Perot dan berdenyut mengikuti kendang: terang dan besar di ketukan 1 dan 3, lebih kecil di 2 dan 4, lalu meredup. Gambarnya sprite 4 frame dari `tools/art` ditambah cahaya PointLight2D seperti di mockup. F1 menyalakan atau mematikannya, dan pilihannya disimpan.
  - Layar kalibrasi (F2 di ruang uji): 4 tekanan pemanasan, lalu 16 tekanan yang dihitung. Tekanan yang jauh dari median dibuang, lalu rata-ratanya disimpan ke `user://pengaturan.cfg`. Kalau tekanannya berantakan, hasilnya tidak disimpan. Sengaja tanpa penanda yang berkedip, supaya yang diukur telinga, bukan mata.
  - Ruang uji jadi berirama: Dung (J) dan Krek (K) langsung dinilai dengan bunyi dan teks beserta selisihnya dalam milidetik. F3 menggilir lagu 100 dan 120 BPM. HUD menampilkan lagu, tempo, status kunang-kunang, dan offset.
  - Game sekarang ditutup dengan rapi lewat `GameState.keluar_game()`, supaya lagu yang sedang jalan tidak tertinggal di server audio saat keluar.
  - Alat baru: `tools/godot/log_ketukan.gd` (log ketukan), pilihan `--setel` di alat screenshot, dan `tools/godot/atur_bus_audio.gd` (tata bus audio).
- **Bukti:**
  - `godot --headless --path . --import && godot --headless --path . -s res://addons/gut/gut_cmdln.gd` → `Scripts 21, Tests 161, Passing Tests 161, Asserts 515, ---- All tests passed! ----`, exit 0.
  - Kriteria 1, penilaian ketukan dengan waktu buatan tanpa audio: `test_penilai_ketukan` (15 tes), `test_jam_lagu` (13), `test_kalibrasi` (9), dan sebagian besar `test_conductor`. Pas, hampir, dan meleset diperiksa tepat di batas jendelanya, termasuk offset kalibrasi dan lagu yang berputar ulang.
  - Kriteria 2, log tiga menit: `godot --headless --path . -s res://tools/godot/log_ketukan.gd -- --detik=180` → `HASIL: LULUS (batas 15 ms)`, exit 0. Lagu Kampung Mejayan diputar 178,8 detik dan berputar ulang 2 kali. Ketukan 0 sampai 298 tercatat, tanpa ada yang terlewat atau dobel. Telat sinyal ketukan dibanding posisi audio paling jauh 8,28 ms (dari −8,28 sampai +8,26 ms, rata-rata +0,09 ms), atau sekitar setengah frame. Rata-rata 60 detik pertama +0,28 ms dan 60 detik terakhir −0,12 ms, jadi tidak ada pergeseran. Ketukan tepat di titik putar ulang (nomor 128 dan 256) telat 3,5 ms, sama seperti ketukan lain. Jam lagu Conductor tidak pernah berbeda lebih dari 0,035 ms dari posisi audio yang dihitung terpisah oleh alat log.
  - Kriteria 3, screenshot penanda ketukan: `docs/gambar/fase2-kunang-kunang.png`. Isinya ruang uji penuh, lalu kunang-kunang yang diperbesar tepat di ketukan kuat, di ketukan lemah, dan di sela ketukan. Lagunya dibekukan di ketukan tertentu dengan `--setel`. Layar kalibrasi: `docs/gambar/fase2-kalibrasi.png`. Keduanya sudah dilihat.
  - Tesnya dibuktikan tidak kosong. Kerusakan yang sengaja dibuat, satu per satu, ditangkap tesnya, antara lain: batas frame tersendat dicabut, offset tidak dibatasi, frame kunang-kunang terbalik, cahaya tidak ikut berdenyut, lagu kalibrasi tidak dihentikan, kunci terjemahan dihapus, dan setiap bagian dari cara keluar game.
- **Bug yang ketemu dan sudah diperbaiki** (masing-masing dengan tes yang lebih dulu terbukti gagal):
  1. Ketukan 0 tidak pernah dipancarkan di lagu sungguhan. Begitu `play()` dipanggil, posisi OGG sudah 0,0029 detik di depan karena diisi resampler, jadi Conductor menganggap ketukan di titik mulai sudah lewat. Ini juga terjadi di Windows. Sekarang titik mulainya diambil dari posisi yang diminta.
  2. Jam lagu membeku lalu melompat sampai 38 ms. Driver audio headless mencampur per 93 ms, sedangkan batas "waktu sejak campuran terakhir" cuma 50 ms. Batasnya sekarang 100 ms.
  3. Kalau game dijeda di tengah lagu, jam lagu dikira berputar ulang dan melompat satu loop (76,8 detik). Ketemu saat memperbaiki bug 2, sebelum sempat dipakai.
  4. Menutup game saat lagu jalan memunculkan "2 resources still in use at exit". Percobaan pertama (melepas lagu di `_exit_tree` Conductor) tidak berhasil. Yang berhasil: hentikan lagu, lepas scene, tunggu 0,1 detik, baru keluar. Melepas scene langsung di tengah notifikasi tutup jendela membuat Godot crash, jadi langkahnya ditunda satu frame.
- **Keputusan teknis:**
  - Waktu lagu diambil dari posisi audio, bukan dari jumlah delta frame. Di log tiga menit, jam audio dan jam dinding berpisah 914 ms. Jam yang hanya menjumlahkan delta frame akan meleset dari musik sejauh itu.
  - Sinyal ketukan dipancarkan di frame yang paling dekat dengan ketukannya (melihat ke depan setengah frame), jadi telatnya paling jauh sekitar setengah frame.
  - Aksi pemain dinilai dari waktu lagu saat tombol ditekan, bukan dari sinyal ketukan terakhir.
  - Offset kalibrasi dibatasi ±250 ms saat dipakai.
  - Pengaturan perangkat (offset dan kunang-kunang) disimpan di `user://pengaturan.cfg`, terpisah dari simpanan permainan. Tes memakai file lain supaya pengaturanmu tidak tertimpa.
  - Loop lagu diatur dari `.json` saat lagu dimuat, karena berkas `.import` tidak diubah.
  - `auto_accept_quit` dimatikan. Kalau kelak ada menu Keluar, panggil `GameState.keluar_game()`, jangan `get_tree().quit()`.
  - Semua teks baru lewat `data/terjemahan/teks.csv` dan ditandai DRAF di kolom `_status`. Tes baru memastikan setiap kunci yang dipakai kode, scene, nama lagu, dan tingkat penilaian punya terjemahan Indonesia dan Inggris.
- **Yang perlu kamu rasakan saat playtest** (tekan F5 dan pakai headphone kalau bisa):
  1. Kalibrasi dulu dengan F2. Apakah 20 tekanan terlalu banyak? Apakah hasil "sekian ms sesudah ketukan" terasa masuk akal?
  2. Sesudah kalibrasi, tekan Dung (J) di ketukan 1 dan 3. Apakah jendela pas ±90 ms terlalu longgar atau terlalu ketat? Angkanya `jendela_pas` dan `jendela_hampir` di `data/tuning/ritme.tres`.
  3. Dung hanya di ketukan 1 dan 3: terasa terlalu jarang? Bisa ditambah ke ketukan 2 dan 4 lewat `dung_sasaran` tanpa mengubah kode.
  4. Krek (K) di sela ketukan: gampang ditemukan atau malah membingungkan?
  5. Kunang-kunang: cukup terlihat? Terlalu kecil saat redup? Cahayanya mengganggu wajah Perot atau tidak?
  6. Bunyi dung dan krek dibanding musik: terlalu pelan atau terlalu keras?
  7. Tekan F3 untuk 120 BPM. Masih bisa diikuti?
  8. Kamera dari Fase 1 (sekarang melihat ke depan): masih terasa kaku?
  9. Kalau sempat, jalankan log ketukan di Windows dengan audio sungguhan: `godot --path . -s res://tools/godot/log_ketukan.gd -- --detik=180`, lalu kirim ringkasan yang muncul di akhir.
- **Pertanyaan terbuka:**
  - Semua pengukuran di sini memakai driver audio Dummy di Linux. Latensi keluaran WASAPI di Windows belum pernah diukur, jadi kalau penilaian terasa telat atau terlalu cepat walau sudah kalibrasi, log di poin 9 akan membantu.
  - Di setiap campuran audio ada jendela sekitar 0,3 ms ketika waktu sejak campuran sudah di-reset tapi posisi playback belum naik. Kalau jam lagu dibaca tepat di jendela itu, Conductor menahan waktunya di nilai sebelumnya, jadi ketukan bisa telat paling jauh satu frame. Kejadiannya jarang, dan di log tiga menit tidak sampai mendekati batas 15 ms.

## Fase 1: Gerak Perot (2 Desember 2026)

- **Status:** selesai. Gerak, dash, dan arah hadap sudah dinyatakan pas. Kamera versi baru (melihat ke depan) belum sempat dirasakan ulang karena kita langsung lanjut ke Fase 2, jadi pengecekannya dibawa ke daftar playtest Fase 2.
- **Hasil playtest (3 Desember 2026):** kecepatan lari, mulai dan berhenti, dash, antrean dash, arah serong, dan bayangan dash sudah pas, dan tidak ada yang terasa nyangkut. Gerak bebas arah dengan stik analog dipertahankan. Kamera terasa kaku, jadi diubah:
  - Pengukuran setelan lama: saat Perot berlari, kamera tertinggal 15 px di belakangnya, dan kembali ke tengah dalam 0,28 detik. Akibatnya layar memperlihatkan lebih banyak bagian di belakang Perot daripada di depannya.
  - Sekarang kamera melihat ke depan. Titik bidiknya digeser ke arah Perot berjalan (`kamera_lead`: 0 → 48 px), dan kamera mengikuti lebih lembut (`kamera_kehalusan`: 10 → 6). Hasil ukur: saat berlari, kamera 21 px di depan Perot, dan kembali ke tengah dalam 0,55 detik setelah Perot berhenti.
  - Tes baru memastikan kamera berada di depan Perot saat berjalan dan kembali ke tengah saat diam. Tes ini gagal dengan setelan lama.
- **Yang dikerjakan:**
  - Semua angka gerak dikumpulkan di satu Resource, `data/tuning/gerak_perot.tres` (kelas `TuningGerak`). Isinya: jalan 180 px/detik, kecepatan penuh dalam 0,08 detik, berhenti dalam 0,06 detik, toleransi diagonal 0,1 detik, dash 80 px dalam 0,15 detik, kebal 0,2 detik, jeda 0,35 detik, dua dash beruntun, antrean tombol 0,1 detik, koreksi sudut 4 px, kehalusan kamera 6, dan kamera melihat ke depan sejauh 48 px.
  - Logika dash (`PengaturDash`) dan hitungan jalan (`GerakJalan`) dibuat tanpa fisika, jadi bisa dites dengan waktu buatan.
  - Perot sebagai CharacterBody2D mode melayang: bergerak 8 arah dengan akselerasi singkat, dash yang membuat kebal, dan langsung kembali ke kecepatan jalan setelah dash tanpa meluncur.
  - Kamera mengikuti dengan halus di langkah fisika dan berhenti di tepi ruangan.
  - Ruang uji dibangun dari denah teks `data/ruangan/ruang_uji.txt` (60×34 ubin). Isinya dinding keliling, tiang dan batu, dinding siku, lorong selebar dua ubin, jalan perempatan, dan rumput. Denahnya bisa diubah tanpa menyentuh kode.
  - Aset dipasang setelah logika lolos tes: sprite Perot 8 arah (tiga arah kiri digambar sendiri sehingga keris tetap di tangan kanan), bayangan pucat saat dash, dan ubin kampung.
  - Scene utama sementara diarahkan ke ruang uji, jadi F5 langsung bisa dimainkan.
- **Bukti:**
  - `godot --headless --path . --import && godot --headless --path . -s res://addons/gut/gut_cmdln.gd` → `Tests 63, Passing Tests 63, Asserts 207, ---- All tests passed! ----`, exit 0, stabil di tiga putaran berturut-turut. Sebelum perbaikan dari review, 49 tes juga lulus dari clone baru dan stabil di lima putaran.
  - Tes logika dash (`tests/unit/test_dash.gd`, 11 tes): jarak 80 px dalam tepat 9 frame, kebal tepat 12 frame (0,2 detik), dash ketiga ditolak, jatah penuh lagi tepat 21 frame (0,35 detik) setelah dash terakhir selesai, antrean tombol, dan antrean yang kedaluwarsa.
  - Tes integrasi dengan fisika sungguhan (`tests/integrasi/test_gerak_perot.gd`, 9 tes): dash 80 px di tempat terbuka, dash ke dinding setebal satu ubin dan dash beruntun ke pojok tidak menembus, Perot tidak bisa keluar ruangan walau terus dash, kecepatan diagonal tetap 180, tanpa meluncur setelah dash, kamera mengikuti tapi berhenti di tepi.
  - Tesnya dibuktikan tidak kosong. Tiga kerusakan yang sengaja dibuat di logika dash (kebal kependekan, jatah tidak terisi penuh, antrean diabaikan) masing-masing ditangkap tesnya. Saat tabrakan Perot dimatikan, tepat tiga tes dinding yang gagal.
  - Screenshot ruang uji dengan Perot, saat diam dan saat dash ke kiri: `docs/gambar/fase1-ruang-uji.png`. Sudah dilihat: ubin, dinding, batu, sprite, dan bayangan dash tampil benar.
  - Build hasil ekspor sudah diuji: paketnya dijalankan dengan mesin Linux, 89 persegi dinding termuat, dan screenshot dari paket itu menampilkan ruangan lengkap.
  - Uji sapuan 154 dash ke dekat sudut balok (sudut −15° sampai +15°, serempetan 0,2–3 px, dari atas dan bawah): 122 lolos dari sudut, 32 meluncur di sepanjang dinding, dan tidak ada yang berhenti mati. Sebelum perbaikan, 36 dash berhenti mati di sekitar 15 px.
- **Keputusan teknis:**
  - Dengan stik analog, Perot bisa bergerak ke arah mana pun seperti di Hades. Keyboard memberi 8 arah, dan sprite memilih arah terdekat dari delapan.
  - Arah dash mengikuti input. Kalau tidak ada input, Perot dash ke arah hadapnya.
  - Jeda dash dihitung sejak dash terakhir selesai, dan jatah terisi penuh sekaligus.
  - Tombol dash yang ditekan saat dash masih berjalan disimpan 0,1 detik, lalu dijalankan begitu dash selesai.
  - Kamera diproses di langkah fisika supaya tidak bergetar terhadap Perot.
  - Tabrakan dibangun dari denah (persegi digabung per baris). Gambar ubin hanya tampilan, jadi mengganti ubin tidak mengubah tabrakan.
  - Logika dash Perot dibuat di `_enter_tree`, karena `_ready` anak (Tampilan) berjalan lebih dulu.
  - Arah hadap dikunci ke arah dash selama dash berlangsung.
  - Kalau satu tombol diagonal dilepas lebih dulu, arah diagonal ditahan 0,1 detik, jadi Perot tetap menghadap serong dan dash tanpa input tetap serong.
  - Langkah dash terakhir diperpendek, sehingga jaraknya selalu tepat sesuai tuning, apa pun durasinya.
  - Dash yang menyerempet sudut digeser ke samping paling jauh 4 px supaya lolos. Tabrakan dengan sudut berapa pun boleh meluncur (`wall_min_slide_angle = 0` di `perot.tscn`), jadi dash tidak pernah berhenti mati.
  - Dash dari antrean memakai arah input saat dash itu benar-benar dimulai.
  - Denah `.txt` disertakan di build lewat `include_filter="data/*.txt"` di preset ekspor, karena berkas itu bukan resource Godot.
- **Review independen:** subagent yang tidak melihat proses kerja mencocokkan hasil dengan kriteria Fase 1, dan semua kriteria terpenuhi. Reviewer juga menjalankan sekitar 9.000 dash acak di frekuensi fisika 20 sampai 240 Hz dan 11.088 dash ke lorong dan sudut. Perot tidak pernah menembus atau tersangkut. Reviewer juga merekam 116 frame dan tidak menemukan getar 1 piksel pada kamera. Temuannya, semuanya sudah diperbaiki dengan tes yang lebih dulu terbukti gagal:
  1. Tinggi: build hasil ekspor tidak punya ruangan karena denah `.txt` tidak ikut dikemas.
  2. Sedang: Perot bisa menghadap terbalik di tengah dash.
  3. Arah diagonal hilang kalau satu tombol dilepas sedikit lebih dulu.
  4. Jarak dash meleset kalau durasinya bukan kelipatan 1/60 detik (0,12 detik jadi 88,9 px).
  5. Dash bisa berhenti mati saat menyerempet sudut.
  6. Dash dari antrean memakai arah lama, dan `dash_selesai` tidak dipancarkan.
  7. Tes kamera dan tes dash ketiga terlalu lemah. Sekarang terbukti menangkap kamera tanpa smoothing dan jeda yang hilang.
- **Yang perlu kamu rasakan saat playtest** (tekan F5, lalu ubah angka di `data/tuning/gerak_perot.tres` lewat Inspector kalau ada yang kurang pas):
  1. Lari biasa: apakah 180 px/detik terasa lincah, atau masih terlalu pelan atau terlalu cepat?
  2. Mulai dan berhenti: terasa licin, kaku, atau pas?
  3. Dash: apakah jaraknya (sekitar 5 ubin) dan kecepatannya terasa seperti melesat?
  4. Dash dua kali beruntun lalu menunggu jeda: apakah menunggunya terlalu lama?
  5. Tekan dash lagi selagi masih dash: apakah dash kedua keluar seperti yang kamu harapkan?
  6. Dash ke pojok dinding siku dan ke lorong sempit di kanan bawah: ada yang terasa nyangkut?
  7. Kamera: terasa ketinggalan, terlalu kaku, atau ada getar di pixel art saat bergerak?
  8. Kalau punya gamepad: coba stik analog dan arah dash.
  9. Bayangan pucat saat dash: terlalu samar atau terlalu mencolok?
  10. Saat berbelok cepat, apakah arah hadap sprite terasa pas? Coba juga lepas tombol diagonal: Perot seharusnya tetap menghadap serong.
  11. Dash menyerempet sudut balok atau tiang: apakah lolosnya terasa wajar, atau malah seperti melompat? Jaraknya diatur oleh `dash_koreksi_sudut`.
- **Pertanyaan terbuka:**
  - Kalau kamera masih terasa kaku atau patah-patah setelah perubahan ini, penyebabnya mungkin kamera bergeser per piksel game (di layar 1280×720, satu piksel game sama dengan dua piksel layar). Ada teknik kamera subpiksel yang membuat geser layar lebih mulus, tapi teknik ini mengubah cara game digambar, jadi dikerjakan sebagai langkah terpisah kalau memang dibutuhkan.
  - Tabrakan batu di ruang uji masih kotak penuh 16×16, padahal gambarnya lebih kecil. Ini dirapikan bersama template ruangan di Fase 5.
  - Dinding masih berupa ubin datar, jadi kalau Perot mendekati dinding dari sebelah atasnya, badannya tergambar di atas dinding. Urutan gambar berdasarkan posisi vertikal (y-sort) untuk dinding dan properti tinggi dikerjakan bersama template ruangan di Fase 5.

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
- **Pertanyaan terjawab:** keris di arah kiri. Pilihannya digambar sendiri, dan sudah dikerjakan di Fase 1. Tombol bawaan juga sudah disetujui.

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
