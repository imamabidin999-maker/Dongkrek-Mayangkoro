extends GutTest
## Tes ruang uji berirama: lagu per ruangan, umpan balik Dung dan Krek, dan
## tombol uji F1 sampai F3.
##
## Posisi lagu dibuat buatan (Conductor.posisi_tes), jadi audio lagu tidak diputar.
## Pengaturan ditulis ke file sementara supaya pengaturan pemain tidak tertimpa.

const ADEGAN_RUANG: PackedScene = preload("res://scenes/ruang_uji/ruang_uji.tscn")
const PATH_TES: String = "user://tes_pengaturan_ruang.cfg"
const MUSIK: String = "res://assets/audio/musik/"
const PAS := PenilaiKetukan.Tingkat.PAS
const MELESET := PenilaiKetukan.Tingkat.MELESET

var path_lama: String
var offset_lama: float
var penanda_lama: bool


func before_each() -> void:
	path_lama = GameState.path_pengaturan
	offset_lama = GameState.offset_kalibrasi
	penanda_lama = GameState.penanda_ketukan
	GameState.path_pengaturan = PATH_TES
	GameState.offset_kalibrasi = 0.0
	GameState.penanda_ketukan = true
	Conductor.latensi_tes = 0.0
	Conductor.posisi_tes = 0.0


func after_each() -> void:
	Conductor.berhenti()
	Conductor.posisi_tes = NAN
	Conductor.latensi_tes = NAN
	GameState.path_pengaturan = path_lama
	GameState.offset_kalibrasi = offset_lama
	GameState.penanda_ketukan = penanda_lama
	if FileAccess.file_exists(PATH_TES):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH_TES))


func _ruang(lagu: String = "") -> RuangUji:
	var r: RuangUji = ADEGAN_RUANG.instantiate() as RuangUji
	if lagu != "":
		r.lagu_ruangan = lagu
	(r.get_node("Perot") as Perot).pakai_input_tes = true
	add_child_autofree(r)
	return r


func _tombol(kode: Key) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = kode
	e.physical_keycode = kode
	e.pressed = true
	return e


func _aksi(nama: StringName) -> InputEventAction:
	var e := InputEventAction.new()
	e.action = nama
	e.pressed = true
	return e


func test_ruang_uji_memutar_lagu_kampung_mejayan() -> void:
	_ruang()
	assert_true(Conductor.sedang_main())
	assert_eq(Conductor.lagu.nama, "kampung_mejayan")
	assert_eq(Conductor.lagu.bpm, 100.0)


func test_tempo_bisa_diganti_per_ruangan() -> void:
	_ruang(MUSIK + "ketukan_120.ogg")
	assert_eq(Conductor.lagu.bpm, 120.0, "ruangan dengan lagu 120 BPM berjalan di 120 BPM")


func test_keluar_dari_ruangan_menghentikan_lagu() -> void:
	var r := _ruang()
	remove_child(r)
	r.free()
	assert_false(Conductor.sedang_main())


func test_dung_tepat_di_ketukan_dinilai_pas_dan_berbunyi_pas() -> void:
	var r := _ruang()
	Conductor.posisi_tes = 1.2 + 0.02
	r.umpan_balik._unhandled_input(_aksi(&"dung"))
	assert_eq(r.umpan_balik.hasil_terakhir.tingkat, PAS)
	assert_string_contains(r.umpan_balik.label.text, tr("NILAI_PAS"))
	assert_string_contains(r.umpan_balik.label.text, "+20 ms")
	assert_true(r.umpan_balik.bunyi_pas(PenilaiKetukan.Aksi.DUNG).playing, "bunyi dung pas")


func test_krek_tepat_di_ketukan_meleset_dan_berbunyi_biasa() -> void:
	var r := _ruang()
	Conductor.posisi_tes = 1.2
	r.umpan_balik._unhandled_input(_aksi(&"krek"))
	assert_eq(r.umpan_balik.hasil_terakhir.tingkat, MELESET, "Krek sasarannya di sela ketukan")
	assert_string_contains(r.umpan_balik.label.text, tr("NILAI_MELESET"))
	assert_true(r.umpan_balik.bunyi_biasa(PenilaiKetukan.Aksi.KREK).playing)
	assert_false(r.umpan_balik.bunyi_pas(PenilaiKetukan.Aksi.KREK).playing)


func test_f1_mematikan_dan_menyalakan_kunang_kunang_lalu_disimpan() -> void:
	var r := _ruang()
	r._unhandled_input(_tombol(KEY_F1))
	assert_false(GameState.penanda_ketukan)
	assert_false((r.get_node("Perot/KunangKunang") as Node2D).visible)
	var cfg := ConfigFile.new()
	assert_eq(cfg.load(PATH_TES), OK, "pengaturan tersimpan")
	assert_eq(cfg.get_value("ritme", "penanda_ketukan", true), false)
	r._unhandled_input(_tombol(KEY_F1))
	assert_true(GameState.penanda_ketukan)


func test_f3_menggilir_lagu_dan_tempo() -> void:
	var r := _ruang()
	r._unhandled_input(_tombol(KEY_F3))
	assert_eq(Conductor.lagu.nama, "ketukan")
	assert_eq(Conductor.lagu.bpm, 100.0)
	r._unhandled_input(_tombol(KEY_F3))
	assert_eq(Conductor.lagu.bpm, 120.0)
	r._unhandled_input(_tombol(KEY_F3))
	assert_eq(Conductor.lagu.nama, "kampung_mejayan", "kembali ke lagu ruangan")


func test_hud_menampilkan_lagu_tempo_dan_pengaturan() -> void:
	var r := _ruang()
	assert_string_contains(r.label_lagu.text, tr("LAGU_KAMPUNG_MEJAYAN"))
	assert_string_contains(r.label_lagu.text, "100 BPM")
	assert_string_contains(r.label_status.text, tr("RUANG_UJI_PENANDA_NYALA"))
	r._unhandled_input(_tombol(KEY_F3))
	r._unhandled_input(_tombol(KEY_F3))
	assert_string_contains(r.label_lagu.text, "120 BPM")


func test_f2_meminta_layar_kalibrasi() -> void:
	var r := _ruang()
	watch_signals(r)
	r._unhandled_input(_tombol(KEY_F2))
	assert_signal_emitted(r, "kalibrasi_diminta")
	assert_not_null(load(RuangUji.ADEGAN_KALIBRASI) as PackedScene, "layar kalibrasi bisa dimuat")
