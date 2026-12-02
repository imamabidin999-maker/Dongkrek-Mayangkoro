extends GutTest
## Tes hitungan gerak jalan Perot dengan waktu buatan.

const DT: float = 1.0 / 60.0

var t: TuningGerak


func before_each() -> void:
	t = TuningGerak.new()


func _jalan(v: Vector2, arah: Vector2, frame: int) -> Vector2:
	for i: int in range(frame):
		v = GerakJalan.hitung(v, arah, DT, t)
	return v


func test_mencapai_kecepatan_penuh_dalam_waktu_akselerasi() -> void:
	var frame_penuh: int = ceili(t.waktu_capai_kecepatan / DT)
	assert_lt(_jalan(Vector2.ZERO, Vector2.RIGHT, frame_penuh - 1).length(), t.kecepatan, "belum penuh")
	assert_almost_eq(_jalan(Vector2.ZERO, Vector2.RIGHT, frame_penuh).length(), t.kecepatan, 0.001,
		"penuh setelah sekitar 0,08 detik")


func test_diagonal_tidak_lebih_cepat() -> void:
	var v: Vector2 = _jalan(Vector2.ZERO, Vector2(1, 1), 30)
	assert_almost_eq(v.length(), t.kecepatan, 0.001)


func test_berhenti_dalam_waktu_berhenti() -> void:
	var frame_berhenti: int = ceili(t.waktu_berhenti / DT)
	var v: Vector2 = _jalan(Vector2.RIGHT * t.kecepatan, Vector2.ZERO, frame_berhenti)
	assert_eq(v, Vector2.ZERO)


func test_stik_analog_setengah_berarti_setengah_kecepatan() -> void:
	var v: Vector2 = _jalan(Vector2.ZERO, Vector2(0.5, 0), 30)
	assert_almost_eq(v.length(), t.kecepatan * 0.5, 0.001)


func test_indeks_delapan_arah() -> void:
	assert_eq(GerakJalan.nama_arah(Vector2.RIGHT), &"kanan")
	assert_eq(GerakJalan.nama_arah(Vector2(1, 1)), &"bawah_kanan")
	assert_eq(GerakJalan.nama_arah(Vector2.DOWN), &"bawah")
	assert_eq(GerakJalan.nama_arah(Vector2(-1, 1)), &"bawah_kiri")
	assert_eq(GerakJalan.nama_arah(Vector2.LEFT), &"kiri")
	assert_eq(GerakJalan.nama_arah(Vector2(-1, -1)), &"atas_kiri")
	assert_eq(GerakJalan.nama_arah(Vector2.UP), &"atas")
	assert_eq(GerakJalan.nama_arah(Vector2(1, -1)), &"atas_kanan")
