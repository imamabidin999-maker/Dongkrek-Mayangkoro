extends GutTest
## Tes layar kalibrasi dengan waktu tekan buatan.
##
## Lagu kalibrasi 100 BPM: ketukan setiap 0,6 detik. Bawaan TuningRitme meminta
## 4 tekanan pemanasan dan 16 tekanan yang dihitung. Pengaturan ditulis ke file
## sementara supaya kalibrasi pemain tidak tertimpa.

const ADEGAN: PackedScene = preload("res://scenes/kalibrasi/kalibrasi.tscn")
const PATH_TES: String = "user://tes_pengaturan_kalibrasi.cfg"

var path_lama: String
var offset_lama: float
var layar: LayarKalibrasi


func before_each() -> void:
	path_lama = GameState.path_pengaturan
	offset_lama = GameState.offset_kalibrasi
	GameState.path_pengaturan = PATH_TES
	GameState.offset_kalibrasi = 0.0
	Conductor.latensi_tes = 0.0
	Conductor.posisi_tes = 0.0
	layar = ADEGAN.instantiate() as LayarKalibrasi
	add_child_autofree(layar)


func after_each() -> void:
	Conductor.berhenti()
	Conductor.posisi_tes = NAN
	Conductor.latensi_tes = NAN
	GameState.path_pengaturan = path_lama
	GameState.offset_kalibrasi = offset_lama
	if FileAccess.file_exists(PATH_TES):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH_TES))


func _tekan_di(detik: float) -> void:
	Conductor.posisi_tes = detik
	var e := InputEventAction.new()
	e.action = &"dung"
	e.pressed = true
	layar._unhandled_input(e)


func _tekan_semua(telat: float, jumlah: int) -> void:
	for i: int in range(jumlah):
		_tekan_di((i + 1) * 0.6 + telat)


func test_memutar_lagu_kalibrasi() -> void:
	assert_true(Conductor.sedang_main())
	assert_eq(Conductor.lagu.nama, "kalibrasi")


func test_meninggalkan_layar_menghentikan_lagu_kalibrasi() -> void:
	assert_true(Conductor.sedang_main())
	remove_child(layar)
	assert_false(Conductor.sedang_main(), "lagu kalibrasi tidak terbawa ke scene berikutnya")
	layar.free()


func test_tekanan_yang_ajek_menghasilkan_offset_yang_disimpan() -> void:
	_tekan_semua(0.045, 20)
	assert_eq(layar.keadaan, LayarKalibrasi.Keadaan.SELESAI)
	assert_almost_eq(GameState.offset_kalibrasi, 0.045, 0.0005)
	var cfg := ConfigFile.new()
	assert_eq(cfg.load(PATH_TES), OK, "offset disimpan ke disk")
	assert_almost_eq(float(cfg.get_value("ritme", "offset_kalibrasi", 0.0)), 0.045, 0.0005)
	assert_string_contains(layar.label_hasil.text, tr("KALIBRASI_HASIL_TELAT") % 45)


func test_tekanan_yang_cepat_dilaporkan_sebelum_ketukan() -> void:
	_tekan_semua(-0.03, 20)
	assert_almost_eq(GameState.offset_kalibrasi, -0.03, 0.0005)
	assert_string_contains(layar.label_hasil.text, tr("KALIBRASI_HASIL_CEPAT") % 30)


func test_tekanan_berantakan_tidak_disimpan() -> void:
	var acak := RandomNumberGenerator.new()
	acak.seed = 7
	for i: int in range(20):
		_tekan_di((i + 1) * 0.6 + acak.randf_range(-0.29, 0.29))
	assert_eq(layar.keadaan, LayarKalibrasi.Keadaan.SELESAI)
	assert_eq(GameState.offset_kalibrasi, 0.0, "offset lama tetap dipakai")
	assert_false(FileAccess.file_exists(PATH_TES), "tidak ada yang disimpan")
	assert_string_contains(layar.label_hasil.text, tr("KALIBRASI_BERANTAKAN"))


func test_petunjuk_menyebut_jumlah_tekanan_pemanasan_dari_tuning() -> void:
	var jumlah: String = str(Conductor.tuning.kalibrasi_buang_awal)
	assert_string_contains(layar.label_petunjuk.text, jumlah + " tekanan pertama")
	assert_false(layar.label_petunjuk.text.contains("%"), "angkanya sudah diisi")


func test_hitungan_tekanan_ditampilkan() -> void:
	_tekan_semua(0.0, 3)
	assert_eq(layar.label_hitungan.text, tr("KALIBRASI_HITUNG") % [3, 20])


func test_mengulang_setelah_selesai() -> void:
	_tekan_semua(0.02, 20)
	var e := InputEventAction.new()
	e.action = &"interaksi"
	e.pressed = true
	layar._unhandled_input(e)
	assert_eq(layar.keadaan, LayarKalibrasi.Keadaan.MENGUKUR)
	assert_eq(layar.pengolah.jumlah(), 0)
	assert_true(Conductor.sedang_main(), "lagu kalibrasi diputar lagi")


func test_tombol_jeda_meminta_kembali() -> void:
	watch_signals(layar)
	var e := InputEventAction.new()
	e.action = &"jeda"
	e.pressed = true
	layar._unhandled_input(e)
	assert_signal_emitted(layar, "kembali_diminta")
	assert_false(Conductor.sedang_main())
