extends GutTest
## Tes pengolah kalibrasi dengan waktu tekan buatan.
##
## Bawaan TuningRitme: empat tekanan pertama dibuang, enam belas berikutnya
## dihitung. Lagu kalibrasi 100 BPM, ketukan setiap 0,6 detik.

var t: TuningRitme
var lagu: DataLagu
var k: PengolahKalibrasi


func before_each() -> void:
	t = TuningRitme.new()
	lagu = DataLagu.buat(100.0)
	k = PengolahKalibrasi.new(t)


func _tekan_semua(telat: Array[float], ketukan_awal: int = 2) -> void:
	for i: int in range(telat.size()):
		k.catat((ketukan_awal + i) * 0.6 + telat[i], lagu)


func _seragam(jumlah: int, nilai: float) -> Array[float]:
	var hasil: Array[float] = []
	for i: int in range(jumlah):
		hasil.append(nilai)
	return hasil


func test_selisih_diukur_ke_ketukan_terdekat() -> void:
	assert_almost_eq(k.catat(3.0 - 0.02, lagu), -0.02, 0.000001, "sebelum ketukan ke-5")
	assert_almost_eq(k.catat(3.0 + 0.02, lagu), 0.02, 0.000001, "sesudah ketukan ke-5")


func test_rata_rata_selisih_menjadi_offset() -> void:
	_tekan_semua(_seragam(20, 0.04))
	assert_true(k.selesai())
	assert_almost_eq(k.hasil(), 0.04, 0.0001)


func test_belum_selesai_sebelum_tekanan_cukup() -> void:
	_tekan_semua(_seragam(19, 0.04))
	assert_false(k.selesai())
	assert_eq(k.jumlah(), 19)


func test_tekanan_awal_dibuang() -> void:
	var telat: Array[float] = _seragam(4, 0.2) + _seragam(16, 0.03)
	_tekan_semua(telat)
	assert_almost_eq(k.hasil(), 0.03, 0.0001, "empat tekanan pertama yang masih mencari ketukan tidak dihitung")


func test_salah_tekan_diabaikan() -> void:
	var telat: Array[float] = _seragam(4, 0.0)
	for i: int in range(14):
		telat.append(0.03 + (0.005 if i % 2 == 0 else -0.005))
	telat.append(0.26)
	telat.append(-0.2)
	_tekan_semua(telat)
	assert_almost_eq(k.hasil(), 0.03, 0.001, "dua tekanan yang melenceng jauh tidak ikut dirata-rata")
	assert_true(k.sah())


func test_offset_dibatasi() -> void:
	_tekan_semua(_seragam(20, 0.29))
	assert_almost_eq(k.hasil(), t.kalibrasi_offset_maks, 0.000001)


func test_tekanan_berantakan_tidak_sah() -> void:
	var acak := RandomNumberGenerator.new()
	acak.seed = 7
	var telat: Array[float] = []
	for i: int in range(20):
		telat.append(acak.randf_range(-0.29, 0.29))
	_tekan_semua(telat)
	assert_true(k.selesai())
	assert_false(k.sah(), "tekanan asal-asalan tidak menghasilkan offset")


func test_tempo_120() -> void:
	lagu = DataLagu.buat(120.0)
	for i: int in range(20):
		k.catat((i + 1) * 0.5 - 0.035, lagu)
	assert_almost_eq(k.hasil(), -0.035, 0.0001)


func test_ulang_menghapus_tekanan() -> void:
	_tekan_semua(_seragam(20, 0.04))
	k.ulang()
	assert_eq(k.jumlah(), 0)
	assert_false(k.selesai())
