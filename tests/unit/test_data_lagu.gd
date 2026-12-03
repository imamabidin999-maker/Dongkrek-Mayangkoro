extends GutTest
## Tes data irama lagu: tempo dan panjang loop di .json harus cocok dengan audionya.
##
## Kalau panjang loop tidak pas dengan kelipatan birama, ketukan bergeser setiap
## kali lagu berulang. Tes ini memeriksa semua lagu di assets/audio/musik/.

const FOLDER: String = "res://assets/audio/musik"


func _semua_lagu() -> Array[String]:
	var hasil: Array[String] = []
	for nama: String in DirAccess.get_files_at(FOLDER):
		if nama.get_extension() == "ogg":
			hasil.append(FOLDER.path_join(nama))
	return hasil


func test_membaca_data_irama_dari_json() -> void:
	var l := DataLagu.dari_file(FOLDER.path_join("kampung_mejayan_100.ogg"))
	assert_not_null(l)
	if l == null:
		return
	assert_eq(l.nama, "kampung_mejayan")
	assert_eq(l.bpm, 100.0)
	assert_eq(l.ketukan_per_birama, 4)
	assert_almost_eq(l.panjang, 76.8, 0.000001)
	assert_almost_eq(l.detik_per_ketukan(), 0.6, 0.000001)
	var denyut: Array[float] = [1.0, 0.45, 1.0, 0.45]
	assert_eq(l.denyut.size(), 4)
	for i: int in range(mini(4, l.denyut.size())):
		assert_almost_eq(l.denyut[i], denyut[i], 0.0001, "denyut mengikuti kendang: dhe di 1 dan 3, tak di 2 dan 4")
	var ogg := l.stream as AudioStreamOggVorbis
	assert_not_null(ogg)
	if ogg != null:
		assert_true(ogg.loop, "lagu berulang")


func test_semua_lagu_punya_data_irama_yang_cocok_dengan_audionya() -> void:
	var daftar: Array[String] = _semua_lagu()
	assert_gte(daftar.size(), 4, "kampung mejayan, ketukan 100 dan 120, kalibrasi")
	for path: String in daftar:
		var l := DataLagu.dari_file(path)
		assert_not_null(l, path)
		if l == null:
			continue
		assert_almost_eq(l.stream.get_length(), l.panjang, 0.001, "panjang audio sama dengan .json: " + path)
		var birama: float = l.panjang / (l.detik_per_ketukan() * l.ketukan_per_birama)
		assert_almost_eq(birama, roundf(birama), 0.0001, "loop pas di kelipatan birama: " + path)
		assert_eq(l.denyut.size(), l.ketukan_per_birama, "denyut untuk setiap ketukan: " + path)


func test_tempo_lagu_sementara_dari_dung_dan_krek() -> void:
	assert_eq(DataLagu.dari_file(FOLDER.path_join("ketukan_100.ogg")).bpm, 100.0)
	assert_eq(DataLagu.dari_file(FOLDER.path_join("ketukan_120.ogg")).bpm, 120.0)
	assert_eq(DataLagu.dari_file(FOLDER.path_join("kalibrasi_100.ogg")).bpm, 100.0)


func test_kekuatan_denyut_berulang_tiap_birama() -> void:
	var l := DataLagu.buat(100.0)
	assert_eq(l.kekuatan_denyut(0), 1.0)
	assert_almost_eq(l.kekuatan_denyut(1), 0.45, 0.0001)
	assert_eq(l.kekuatan_denyut(6), 1.0, "ketukan 3 birama kedua")
	assert_almost_eq(l.kekuatan_denyut(-1), 0.45, 0.0001)
