extends GutTest
## Tes kunang-kunang penanda ketukan dengan posisi lagu buatan.
##
## Lagu 100 BPM tanpa audio: ketukan setiap 0,6 detik. Denyut bawaan DataLagu
## kuat di ketukan 1 dan 3, lemah di ketukan 2 dan 4.

const ADEGAN_PEROT: PackedScene = preload("res://scenes/perot/perot.tscn")

var perot: Perot
var kunang: KunangKunang
var penanda_lama: bool


func before_each() -> void:
	penanda_lama = GameState.penanda_ketukan
	GameState.penanda_ketukan = true
	Conductor.latensi_tes = 0.0
	Conductor.posisi_tes = 0.0
	Conductor.putar(DataLagu.buat(100.0))
	perot = ADEGAN_PEROT.instantiate() as Perot
	perot.pakai_input_tes = true
	add_child_autofree(perot)
	kunang = perot.get_node("KunangKunang") as KunangKunang


func after_each() -> void:
	Conductor.berhenti()
	Conductor.posisi_tes = NAN
	Conductor.latensi_tes = NAN
	GameState.penanda_ketukan = penanda_lama


func _denyut_di(detik: float) -> float:
	Conductor.posisi_tes = detik
	kunang._process(0.0)
	return kunang.denyut


func test_kunang_kunang_terbang_di_dekat_perot() -> void:
	assert_not_null(kunang)
	assert_lt(kunang.global_position.distance_to(perot.global_position), 40.0)
	perot.global_position += Vector2(100, 50)
	assert_lt(kunang.global_position.distance_to(perot.global_position), 40.0, "ikut saat Perot pindah")


func test_paling_terang_tepat_di_ketukan_lalu_meredup() -> void:
	var di_ketukan: float = _denyut_di(1.2)
	var sesaat: float = _denyut_di(1.2 + 0.06)
	var agak_lama: float = _denyut_di(1.2 + 0.15)
	var tengah: float = _denyut_di(1.2 + 0.3)
	assert_almost_eq(di_ketukan, 1.0, 0.001, "ketukan 3 (kuat) menyala penuh")
	assert_gt(di_ketukan, sesaat)
	assert_gt(sesaat, agak_lama)
	assert_almost_eq(tengah, Conductor.tuning.denyut_redup, 0.001, "di sela ketukan kembali redup")


func test_ketukan_kuat_lebih_terang_dari_ketukan_lemah() -> void:
	var kuat: float = _denyut_di(2.4)  # ketukan 1 birama kedua
	var lemah: float = _denyut_di(3.0)  # ketukan 2
	assert_gt(kuat, lemah + 0.2, "mengikuti kendang: dhe di 1 dan 3 lebih kuat dari tak di 2 dan 4")
	assert_gt(lemah, Conductor.tuning.denyut_redup, "ketukan lemah tetap berdenyut")


func test_bisa_dimatikan_dan_dinyalakan_lagi() -> void:
	assert_true(kunang.visible)
	GameState.atur_penanda_ketukan(false)
	assert_false(kunang.visible, "pemain bisa mematikan penanda ketukan")
	GameState.atur_penanda_ketukan(true)
	assert_true(kunang.visible)


func test_tersembunyi_saat_tidak_ada_lagu_dan_muncul_saat_lagu_diputar() -> void:
	Conductor.berhenti()
	assert_false(kunang.visible, "tanpa lagu tidak ada ketukan yang ditandai")
	Conductor.putar(DataLagu.buat(120.0))
	assert_true(kunang.visible)


func test_denyut_ikut_tempo_lagu() -> void:
	Conductor.putar(DataLagu.buat(120.0))
	assert_almost_eq(_denyut_di(1.0), 1.0, 0.001, "ketukan 3 pada 120 BPM jatuh di detik 1,0")
	assert_lt(_denyut_di(1.25), 0.5, "di sela ketukan 120 BPM sudah meredup")


func test_frame_terbesar_di_ketukan_kuat_lalu_mengecil() -> void:
	_denyut_di(1.2)  # ketukan 3, kuat
	assert_eq(kunang.badan.frame, 0, "frame 0 yang paling besar tepat di ketukan kuat")
	_denyut_di(1.2 + 0.3)
	assert_eq(kunang.badan.frame, KunangKunang.JUMLAH_FRAME - 1, "frame terkecil saat redup")
	_denyut_di(3.0)  # ketukan 2, lemah
	assert_between(kunang.badan.frame, 1, KunangKunang.JUMLAH_FRAME - 2,
		"ketukan lemah memuncak di frame tengah, jadi bedanya dengan ketukan kuat terlihat")


func test_frame_tidak_membesar_lagi_selama_meredup() -> void:
	var sebelumnya: int = 0
	for i: int in range(31):
		_denyut_di(1.2 + i * 0.01)
		assert_true(kunang.badan.frame >= sebelumnya, "frame di %.2f detik" % (1.2 + i * 0.01))
		sebelumnya = kunang.badan.frame


func test_cahaya_melebar_dan_menguat_di_ketukan() -> void:
	var t: TuningRitme = Conductor.tuning
	_denyut_di(1.2)
	assert_almost_eq(kunang.cahaya.energy, t.cahaya_energi, 0.001, "kuat penuh tepat di ketukan kuat")
	assert_almost_eq(_jari_cahaya(), t.cahaya_jari * (1.0 + t.denyut_skala), 0.01, "paling lebar di ketukan")
	_denyut_di(1.5)
	assert_almost_eq(kunang.cahaya.energy, t.cahaya_energi * t.denyut_redup, 0.001, "meredup di sela ketukan")
	assert_almost_eq(_jari_cahaya(), t.cahaya_jari, 0.01, "kembali ke jari-jari redup")


func test_cahaya_ikut_padam_saat_penanda_dimatikan() -> void:
	assert_true(kunang.cahaya.is_visible_in_tree())
	GameState.atur_penanda_ketukan(false)
	assert_false(kunang.cahaya.is_visible_in_tree(), "cahayanya tidak tertinggal saat kunang-kunang disembunyikan")


func _jari_cahaya() -> float:
	return kunang.cahaya.texture_scale * kunang.cahaya.texture.get_width() * 0.5
