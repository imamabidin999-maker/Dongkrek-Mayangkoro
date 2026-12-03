extends GutTest
## Tes jam lagu dengan posisi playback buatan.
##
## Posisi playback sungguhan kembali ke nol setiap lagu berulang dan maju per
## potongan audio, jadi kadang sedikit mundur. Jam lagu harus menghasilkan waktu
## yang terus maju dan memancarkan setiap ketukan tepat sekali.

const DT: float = 1.0 / 60.0

var lagu: DataLagu
var jam: JamLagu


func before_each() -> void:
	# 100 BPM, loop 2 birama (8 ketukan, 4,8 detik)
	lagu = DataLagu.buat(100.0, 4.8)
	jam = JamLagu.new(lagu)
	jam.atur_ulang(0.0)


func test_waktu_mengikuti_posisi_sebelum_loop() -> void:
	assert_almost_eq(jam.perbarui(0.5), 0.5, 0.000001)
	assert_almost_eq(jam.perbarui(3.0), 3.0, 0.000001)


func test_waktu_terus_maju_melewati_batas_loop() -> void:
	jam.perbarui(4.7)
	assert_almost_eq(jam.perbarui(0.05), 4.85, 0.000001, "putaran kedua")
	jam.perbarui(4.75)
	assert_almost_eq(jam.perbarui(0.02), 9.62, 0.000001, "putaran ketiga")


func test_posisi_sedikit_mundur_tidak_membuat_waktu_mundur() -> void:
	jam.perbarui(1.0)
	assert_almost_eq(jam.perbarui(0.995), 1.0, 0.000001)
	assert_almost_eq(jam.perbarui(1.01), 1.01, 0.000001)


func test_posisi_negatif_karena_latensi_tidak_memancarkan_ketukan() -> void:
	jam.atur_ulang(-0.02)
	assert_eq(jam.ketukan_baru(jam.perbarui(-0.02)).size(), 0)
	assert_eq(Array(jam.ketukan_baru(jam.perbarui(0.001))), [0], "ketukan pertama begitu lagu sampai di detik 0")


func test_setiap_ketukan_dipancarkan_sekali_dan_berurutan() -> void:
	var semua: Array[int] = []
	var posisi: float = 0.0
	for i: int in range(600):  # 10 detik, lewat dua kali batas loop
		semua.append_array(Array(jam.ketukan_baru(jam.perbarui(posisi))))
		posisi = fmod(posisi + DT, lagu.panjang)
	var harapan: Array[int] = []
	for n: int in range(17):  # ketukan 0..16 jatuh di detik 0..9,6
		harapan.append(n)
	assert_eq(semua, harapan)


func test_ketukan_tidak_hilang_saat_frame_tersendat() -> void:
	jam.ketukan_baru(jam.perbarui(0.1))
	var lewat: Array = Array(jam.ketukan_baru(jam.perbarui(2.0)))
	assert_eq(lewat, [1, 2, 3], "ketukan di detik 0,6; 1,2; 1,8 tetap dipancarkan")


func test_ketukan_dipancarkan_di_frame_terdekat() -> void:
	# Ketukan ke-1 di detik 0,6. Jam melihat ke depan setengah panjang frame, jadi
	# ketukan itu dipancarkan di frame yang paling dekat dengannya, bukan frame sesudahnya.
	jam.ketukan_baru(jam.perbarui(0.5), DT)
	assert_eq(jam.ketukan_baru(jam.perbarui(0.6 - 0.01), DT).size(), 0, "10 ms sebelum: frame berikutnya lebih dekat")
	assert_eq(Array(jam.ketukan_baru(jam.perbarui(0.6 - 0.005), DT)), [1], "5 ms sebelum: frame ini yang terdekat")


func test_frame_tersendat_tidak_membuat_ketukan_dipancarkan_terlalu_dini() -> void:
	# Setelah satu frame tersendat 2 detik, pandangan ke depan tidak ikut membengkak.
	jam.ketukan_baru(jam.perbarui(0.1), DT)
	assert_eq(Array(jam.ketukan_baru(jam.perbarui(2.1), 2.0)), [1, 2, 3])
	assert_eq(jam.ketukan_baru(jam.perbarui(2.4 - 0.03), DT).size(), 0, "30 ms sebelum ketukan ke-4 belum dipancarkan")


func test_ketukan_ke_dan_fase() -> void:
	assert_almost_eq(jam.ketukan_ke(0.3), 0.5, 0.000001)
	assert_almost_eq(jam.ketukan_ke(6.0), 10.0, 0.000001)
	assert_almost_eq(jam.fase(6.15), 0.25, 0.000001)
	assert_almost_eq(jam.waktu_ketukan(10), 6.0, 0.000001)


func test_atur_ulang_di_tengah_lagu() -> void:
	jam.atur_ulang(1.3)
	assert_eq(Array(jam.ketukan_baru(jam.perbarui(1.3))), [], "ketukan sebelum titik mulai tidak dipancarkan")
	assert_eq(Array(jam.ketukan_baru(jam.perbarui(1.81))), [3])


func test_lagu_tanpa_loop_tidak_pernah_dianggap_berulang() -> void:
	jam = JamLagu.new(DataLagu.buat(100.0))
	jam.atur_ulang(0.0)
	jam.perbarui(30.0)
	assert_almost_eq(jam.perbarui(29.99), 30.0, 0.000001, "mundur sedikit ditahan, bukan dianggap loop")


func _simulasi(detik: float, tersendat: bool, telat: Array[float], nomor: Array[int]) -> void:
	# Meniru audio sungguhan: lagu Kampung Mejayan (loop 76,8 detik) dicampur per
	# potongan 512 sampel, posisi = awal potongan + waktu sejak potongan terakhir
	# (dengan galat acak ±1 ms), dan frame game sekitar 60 fps yang tidak rata.
	lagu = DataLagu.buat(100.0, 76.8)
	jam = JamLagu.new(lagu)
	jam.atur_ulang(0.0)
	var acak := RandomNumberGenerator.new()
	acak.seed = 2026
	var potongan: float = 512.0 / 44100.0
	var jam_asli: float = 0.0
	# Conductor memproses ketukan begitu lagu diputar, jadi ketukan ke-0 tidak menunggu frame berikutnya.
	for n: int in jam.ketukan_baru(jam.perbarui(0.0)):
		nomor.append(n)
		telat.append(0.0 - jam.waktu_ketukan(n))
	while jam_asli < detik:
		var dt: float = DT * (1.0 + acak.randf_range(-0.15, 0.15))
		if tersendat and acak.randf() < 0.01:
			dt += acak.randf_range(0.02, 0.08)
		jam_asli += dt
		var awal_potongan: float = floorf(jam_asli / potongan) * potongan
		var sejak_campur: float = jam_asli - awal_potongan + acak.randf_range(-0.001, 0.001)
		var posisi: float = fmod(awal_potongan, lagu.panjang) + sejak_campur
		for n: int in jam.ketukan_baru(jam.perbarui(posisi), dt):
			nomor.append(n)
			telat.append(jam_asli - jam.waktu_ketukan(n))


func _berurutan(nomor: Array[int]) -> bool:
	for i: int in range(nomor.size()):
		if nomor[i] != i:
			return false
	return true


func test_simulasi_tiga_menit_tanpa_pergeseran() -> void:
	var telat: Array[float] = []
	var nomor: Array[int] = []
	_simulasi(180.0, false, telat, nomor)
	assert_eq(nomor.size(), 301, "ketukan 0 sampai 300 dalam 180 detik")
	assert_true(_berurutan(nomor), "tidak ada ketukan yang hilang atau ganda, termasuk di dua batas loop")
	var terburuk: float = 0.0
	for x: float in telat:
		terburuk = maxf(terburuk, absf(x))
	assert_lt(terburuk, 0.015, "setiap ketukan dipancarkan kurang dari 15 ms dari waktunya di lagu")
	var awal: float = 0.0
	var akhir: float = 0.0
	for i: int in range(50):
		awal += telat[i] / 50.0
		akhir += telat[telat.size() - 1 - i] / 50.0
	assert_almost_eq(akhir, awal, 0.003, "rata-rata telat di awal dan akhir tiga menit sama, jadi tidak bergeser")


func test_simulasi_dengan_frame_tersendat_tidak_kehilangan_ketukan() -> void:
	var telat: Array[float] = []
	var nomor: Array[int] = []
	_simulasi(180.0, true, telat, nomor)
	assert_eq(nomor.size(), 301)
	assert_true(_berurutan(nomor), "ketukan yang lewat saat frame tersendat tetap dipancarkan, berurutan")
	var terlalu_dini: int = 0
	for x: float in telat:
		if x < -0.015:
			terlalu_dini += 1
	assert_eq(terlalu_dini, 0, "tidak ada ketukan yang dipancarkan lebih dari 15 ms sebelum waktunya")
