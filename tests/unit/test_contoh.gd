extends GutTest
## Tes contoh, sekaligus pola untuk tes-tes berikutnya.
##
## Setiap fungsi yang namanya diawali test_ dijalankan oleh GUT. Pakai
## before_each untuk mengembalikan keadaan, supaya urutan tes tidak berpengaruh.


func before_each() -> void:
	RunState.akhiri_run()
	GameState.reset()


func test_mulai_run_mengisi_nyawa_dan_mengosongkan_bawaan() -> void:
	RunState.koin = 99
	RunState.berkah.append(&"contoh")
	RunState.mulai_run(5)
	assert_true(RunState.sedang_berjalan, "run sedang berjalan")
	assert_eq(RunState.nyawa, 5)
	assert_eq(RunState.nyawa_maks, 5)
	assert_eq(RunState.koin, 0, "koin direset setiap malam")
	assert_eq(RunState.berkah.size(), 0, "berkah direset setiap malam")


func test_akhiri_run_mencatat_penyebab_tumbang() -> void:
	RunState.mulai_run(5)
	RunState.akhiri_run(&"zona_wabah")
	assert_false(RunState.sedang_berjalan)
	assert_eq(RunState.penyebab_tumbang, &"zona_wabah", "dipakai Pak Ronda di pendopo")


func test_data_permanen_punya_nomor_versi() -> void:
	assert_eq(GameState.data["versi"], GameState.VERSI_DATA)
	assert_eq(GameState.data["kelopak_mawar"], 0)
