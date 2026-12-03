extends GutTest
## Tes pengaturan perangkat: offset kalibrasi dan penanda ketukan disimpan ke disk.
##
## Tes menulis ke file sementara, bukan ke user://pengaturan.cfg, supaya hasil
## kalibrasi pemain di komputer ini tidak tertimpa.

const PATH_TES: String = "user://tes_pengaturan.cfg"

var path_lama: String
var offset_lama: float
var penanda_lama: bool


func before_each() -> void:
	path_lama = GameState.path_pengaturan
	offset_lama = GameState.offset_kalibrasi
	penanda_lama = GameState.penanda_ketukan
	GameState.path_pengaturan = PATH_TES
	_hapus_file_tes()


func after_each() -> void:
	GameState.path_pengaturan = path_lama
	GameState.offset_kalibrasi = offset_lama
	GameState.penanda_ketukan = penanda_lama
	_hapus_file_tes()


func _hapus_file_tes() -> void:
	if FileAccess.file_exists(PATH_TES):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH_TES))


func test_simpan_lalu_muat_mengembalikan_nilai() -> void:
	GameState.atur_offset_kalibrasi(0.037)
	GameState.atur_penanda_ketukan(false)
	assert_eq(GameState.simpan_pengaturan(), OK)
	GameState.offset_kalibrasi = 0.0
	GameState.penanda_ketukan = true
	GameState.muat_pengaturan()
	assert_almost_eq(GameState.offset_kalibrasi, 0.037, 0.000001)
	assert_false(GameState.penanda_ketukan)


func test_tanpa_file_memakai_nilai_bawaan() -> void:
	GameState.offset_kalibrasi = 0.1
	GameState.penanda_ketukan = false
	GameState.muat_pengaturan()
	assert_eq(GameState.offset_kalibrasi, 0.0)
	assert_true(GameState.penanda_ketukan, "penanda ketukan menyala untuk pemain baru")


func test_nilai_rusak_diganti_nilai_bawaan() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("ritme", "offset_kalibrasi", "abc")
	cfg.set_value("ritme", "penanda_ketukan", "ya")
	assert_eq(cfg.save(PATH_TES), OK)
	GameState.muat_pengaturan()
	assert_eq(GameState.offset_kalibrasi, 0.0)
	assert_true(GameState.penanda_ketukan)


func test_offset_tak_terhingga_diganti_nilai_bawaan() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("ritme", "offset_kalibrasi", INF)
	assert_eq(cfg.save(PATH_TES), OK)
	GameState.muat_pengaturan()
	assert_eq(GameState.offset_kalibrasi, 0.0)


func test_mengubah_pengaturan_memancarkan_sinyal() -> void:
	watch_signals(Events)
	GameState.atur_penanda_ketukan(false)
	GameState.atur_offset_kalibrasi(0.02)
	assert_signal_emit_count(Events, "pengaturan_berubah", 2)
