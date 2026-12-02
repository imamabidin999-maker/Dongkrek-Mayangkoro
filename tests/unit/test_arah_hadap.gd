extends GutTest
## Tes toleransi arah diagonal: dua tombol yang dilepas hampir bersamaan
## tidak boleh membuat Perot tiba-tiba menghadap lurus.

const DT: float = 1.0 / 60.0
const TAHAN: float = 0.1
const SERONG: Vector2 = Vector2(0.70710678, 0.70710678)

var a: ArahHadap


func before_each() -> void:
	a = ArahHadap.new()


func _jalan(arah: Vector2, frame: int) -> void:
	for i: int in range(frame):
		a.perbarui(arah, DT, TAHAN)


func test_awalnya_menghadap_kamera() -> void:
	assert_eq(a.arah, Vector2.DOWN)


func test_satu_tombol_dilepas_lebih_dulu_tetap_diagonal() -> void:
	_jalan(SERONG, 10)
	_jalan(Vector2.RIGHT, 2)
	_jalan(Vector2.ZERO, 5)
	assert_almost_eq(a.arah.x, SERONG.x, 0.001)
	assert_almost_eq(a.arah.y, SERONG.y, 0.001)


func test_arah_lurus_yang_ditahan_lama_menggantikan_diagonal() -> void:
	_jalan(SERONG, 10)
	_jalan(Vector2.RIGHT, 10)
	assert_eq(a.arah, Vector2.RIGHT)


func test_arah_lurus_yang_bukan_bagian_diagonal_langsung_dipakai() -> void:
	_jalan(SERONG, 10)
	_jalan(Vector2.LEFT, 1)
	assert_eq(a.arah, Vector2.LEFT)


func test_tanpa_input_arah_terakhir_dipertahankan() -> void:
	_jalan(Vector2.UP, 3)
	_jalan(Vector2.ZERO, 30)
	assert_eq(a.arah, Vector2.UP)
