extends GutTest
## Tes pembaca denah ruangan dari teks.

const PATH_RUANG_UJI: String = "res://data/ruangan/ruang_uji.txt"


func test_denah_ruang_uji_sah() -> void:
	var d := DenahRuangan.dari_file(PATH_RUANG_UJI)
	assert_eq(d.galat, "", "denah ruang uji sah")
	assert_eq(d.lebar, 60)
	assert_eq(d.tinggi, 34)
	assert_false(d.padat(d.posisi_awal), "Perot mulai di sel yang tidak padat")


func test_ruang_uji_lebih_besar_dari_layar_supaya_kamera_ikut_bergerak() -> void:
	var ukuran: Vector2i = DenahRuangan.dari_file(PATH_RUANG_UJI).ukuran_piksel()
	assert_gt(ukuran.x, 640)
	assert_gt(ukuran.y, 360)


func test_sel_padat_bersebelahan_digabung_per_baris() -> void:
	var d := DenahRuangan.dari_teks("####\n#P.#\n#oo#\n####")
	assert_eq(d.galat, "")
	var persegi: Array[Rect2] = d.persegi_padat()
	assert_eq(persegi.size(), 5, "baris penuh jadi satu persegi, baris berlubang jadi dua")
	assert_eq(persegi[0], Rect2(0, 0, 64, 16))
	assert_eq(persegi[1], Rect2(0, 16, 16, 16))
	assert_eq(persegi[2], Rect2(48, 16, 16, 16))


func test_denah_rusak_ditolak_dengan_pesan() -> void:
	assert_ne(DenahRuangan.dari_teks("####\n#..#\n####").galat, "", "tanpa P")
	assert_ne(DenahRuangan.dari_teks("####\n#P..\n####").galat, "", "tepi kanan terbuka")
	assert_ne(DenahRuangan.dari_teks("####\n#P#\n####").galat, "", "lebar baris tidak sama")
	assert_ne(DenahRuangan.dari_teks("####\n#PX#\n####").galat, "", "huruf tidak dikenal")
	assert_ne(DenahRuangan.dari_teks("#####\n#PP.#\n#####").galat, "", "dua P")


func test_baris_catatan_diabaikan() -> void:
	var d := DenahRuangan.dari_teks("; catatan\n###\n#P#\n###\n")
	assert_eq(d.galat, "")
	assert_eq(d.tinggi, 3)
	assert_eq(d.posisi_awal, Vector2i(1, 1))
