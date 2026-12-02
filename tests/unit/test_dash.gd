extends GutTest
## Tes logika dash dengan waktu buatan: tanpa fisika, tanpa audio, tanpa jam sungguhan.
##
## Tuning yang dipakai adalah nilai bawaan TuningGerak (titik awal roadmap), bukan
## data/tuning/gerak_perot.tres, supaya tes tidak rusak saat angka disetel di playtest.

const DT: float = 1.0 / 60.0

var t: TuningGerak
var d: PengaturDash


func before_each() -> void:
	t = TuningGerak.new()
	d = PengaturDash.new(t)


func _maju_frame(jumlah: int) -> void:
	for i: int in range(jumlah):
		d.perbarui(DT)


func _frame(detik: float) -> int:
	return roundi(detik / DT)


func test_dash_menempuh_jarak_penuh_dalam_durasinya() -> void:
	assert_true(d.minta(Vector2.RIGHT), "dash pertama langsung jalan")
	var jarak: float = 0.0
	var frame: int = 0
	while d.sedang_dash():
		jarak += d.kecepatan(DT).length() * DT
		d.perbarui(DT)
		frame += 1
	assert_eq(frame, _frame(t.dash_durasi), "0,15 detik = 9 frame fisika")
	assert_almost_eq(jarak, t.dash_jarak, 0.01, "jarak dash 80 piksel")


func test_kebal_selama_waktu_kebal_lalu_hilang() -> void:
	d.minta(Vector2.RIGHT)
	var frame_kebal: int = 0
	while d.kebal():
		frame_kebal += 1
		d.perbarui(DT)
	assert_eq(frame_kebal, _frame(t.dash_kebal), "kebal 0,2 detik = 12 frame")
	assert_gt(t.dash_kebal, t.dash_durasi, "kebal sedikit lebih lama dari gerakan dash")


func test_tidak_kebal_tanpa_dash() -> void:
	assert_false(d.kebal())
	_maju_frame(30)
	assert_false(d.kebal())


func test_dua_dash_beruntun_lalu_dash_ketiga_ditolak() -> void:
	assert_true(d.minta(Vector2.RIGHT))
	_maju_frame(_frame(t.dash_durasi))
	assert_true(d.minta(Vector2.UP), "dash kedua langsung bisa setelah dash pertama selesai")
	_maju_frame(_frame(t.dash_durasi))
	assert_eq(d.jatah, 0, "jatah habis setelah dua dash")
	_maju_frame(3)
	assert_false(d.minta(Vector2.LEFT), "dash ketiga ditolak selama jeda masih berjalan")


func test_jatah_terisi_penuh_tepat_setelah_jeda_sejak_dash_terakhir_selesai() -> void:
	d.minta(Vector2.RIGHT)
	_maju_frame(_frame(t.dash_durasi))
	d.minta(Vector2.RIGHT)
	_maju_frame(_frame(t.dash_durasi))
	_maju_frame(_frame(t.dash_jeda) - 1)
	assert_eq(d.jatah, 0, "satu frame sebelum jeda selesai, jatah masih kosong")
	_maju_frame(1)
	assert_eq(d.jatah, t.dash_jumlah, "jeda 0,35 detik selesai, jatah penuh lagi")
	assert_true(d.minta(Vector2.LEFT))


func test_satu_dash_juga_terisi_lagi_setelah_jeda() -> void:
	d.minta(Vector2.RIGHT)
	_maju_frame(_frame(t.dash_durasi))
	assert_eq(d.jatah, t.dash_jumlah - 1)
	_maju_frame(_frame(t.dash_jeda))
	assert_eq(d.jatah, t.dash_jumlah)


func test_tombol_saat_dash_berjalan_masuk_antrean() -> void:
	d.minta(Vector2.RIGHT)
	_maju_frame(_frame(t.dash_durasi) - 3)
	assert_false(d.minta(Vector2.UP), "tidak memotong dash yang sedang jalan")
	var mulai_dari_antrean: bool = false
	for i: int in range(3):
		mulai_dari_antrean = d.perbarui(DT) or mulai_dari_antrean
	assert_true(mulai_dari_antrean, "dash dari antrean dimulai begitu dash pertama selesai")
	assert_true(d.sedang_dash())
	assert_eq(d.arah, Vector2.UP)
	assert_eq(d.jatah, 0)


func test_antrean_kedaluwarsa_kalau_ditekan_terlalu_awal() -> void:
	d.minta(Vector2.RIGHT)
	d.minta(Vector2.UP)
	_maju_frame(_frame(t.dash_durasi))
	assert_false(d.sedang_dash(), "tombol yang terlalu awal (lebih dari 0,1 detik) tidak disimpan")
	assert_eq(d.jatah, t.dash_jumlah - 1)


func test_arah_nol_tidak_memulai_dash() -> void:
	assert_false(d.minta(Vector2.ZERO))
	assert_eq(d.jatah, t.dash_jumlah)


func test_arah_dash_dinormalkan() -> void:
	d.minta(Vector2(3, 4))
	assert_almost_eq(d.arah.x, 0.6, 0.0001)
	assert_almost_eq(d.arah.y, 0.8, 0.0001)
	assert_almost_eq(d.kecepatan(DT).length(), t.kecepatan_dash(), 0.001)


func test_file_tuning_sah() -> void:
	var dari_file := load("res://data/tuning/gerak_perot.tres") as TuningGerak
	assert_not_null(dari_file, "data/tuning/gerak_perot.tres bisa dimuat sebagai TuningGerak")
	if dari_file == null:
		return
	assert_gt(dari_file.kecepatan, 0.0)
	assert_gt(dari_file.dash_durasi, 0.0)
	assert_gte(dari_file.dash_kebal, dari_file.dash_durasi, "kebal tidak boleh lebih singkat dari gerakan dash")
	assert_gte(dari_file.dash_jumlah, 1)


func test_jarak_dash_tepat_walau_durasi_bukan_kelipatan_frame() -> void:
	for durasi: float in [0.12, 0.15, 0.16]:
		t = TuningGerak.new()
		t.dash_durasi = durasi
		d = PengaturDash.new(t)
		d.minta(Vector2.RIGHT)
		var jarak: float = 0.0
		while d.sedang_dash():
			jarak += d.kecepatan(DT).length() * DT
			d.perbarui(DT)
		assert_almost_eq(jarak, t.dash_jarak, 0.01, "durasi %.2f detik tetap 80 piksel" % durasi)


func test_dash_dari_antrean_memakai_arah_input_saat_dimulai() -> void:
	d.minta(Vector2.RIGHT)
	_maju_frame(_frame(t.dash_durasi) - 3)
	d.minta(Vector2.UP)
	d.perbarui(DT, Vector2.LEFT)
	d.perbarui(DT, Vector2.LEFT)
	assert_true(d.perbarui(DT, Vector2.LEFT), "dash dari antrean dimulai")
	assert_eq(d.arah, Vector2.LEFT, "arah mengikuti input saat dash kedua benar-benar dimulai")


func test_dash_dari_antrean_tanpa_input_memakai_arah_saat_ditekan() -> void:
	d.minta(Vector2.RIGHT)
	_maju_frame(_frame(t.dash_durasi) - 3)
	d.minta(Vector2.UP)
	_maju_frame(3)
	assert_eq(d.arah, Vector2.UP)
