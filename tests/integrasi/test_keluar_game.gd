extends GutTest
## Menutup jendela harus menutup game dengan rapi: kode keluar 0, tanpa crash, dan
## tanpa lagu atau bunyi yang tertinggal di server audio.
##
## Karena auto_accept_quit dimatikan, game yang salah menangani permintaan tutup
## tidak bisa ditutup sama sekali. Game dijalankan di proses Godot terpisah lewat
## tests/alat/tutup_jendela.gd, karena game yang keluar ikut menutup GUT.

const ALAT: String = "res://tests/alat/tutup_jendela.gd"


func test_tutup_jendela_saat_lagu_dan_bunyi_main() -> void:
	_periksa_keluar_rapi(_jalankan(["--bunyi"]))


func test_tutup_jendela_saat_game_dijeda_dan_waktu_berhenti() -> void:
	_periksa_keluar_rapi(_jalankan(["--bunyi", "--jeda"]))


func _periksa_keluar_rapi(h: Dictionary) -> void:
	var teks: String = str(h.teks)
	assert_eq(int(h.kode), 0, "game keluar sendiri dengan kode 0. Keluarannya:\n" + teks)
	assert_string_contains(teks, "lagu_main=true", false)
	for tanda: String in ["ERROR", "leaked", "still in use"]:
		assert_false(teks.contains(tanda), "tidak ada \"%s\" saat keluar. Keluarannya:\n%s" % [tanda, teks])


func _jalankan(pilihan: Array[String]) -> Dictionary:
	var args: PackedStringArray = ["--headless", "--path", ProjectSettings.globalize_path("res://"), "-s", ALAT, "--"]
	args.append_array(PackedStringArray(pilihan))
	var keluaran: Array = []
	var kode: int = OS.execute(OS.get_executable_path(), args, keluaran, true)
	return {"kode": kode, "teks": "\n".join(PackedStringArray(keluaran))}
