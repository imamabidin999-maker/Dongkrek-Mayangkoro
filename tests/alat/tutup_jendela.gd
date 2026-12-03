extends SceneTree
## Alat bantu test_keluar_game.gd, dijalankan di proses Godot terpisah.
##
## Membuka scene utama, menunggu lagunya jalan, lalu meniru pemain menutup jendela:
## notifikasi WM_CLOSE_REQUEST disebar ke semua node dan sinyal close_requested
## dipancarkan, sama seperti yang dilakukan jendela sungguhan. Game harus keluar
## sendiri. Kalau masih jalan sesudah BATAS_TUNGGU, alat ini keluar dengan KODE_MACET.
##
## Pilihan sesudah "--": --bunyi membunyikan dung tepat sebelum jendela ditutup,
## --jeda menjeda game dan menghentikan waktu (time_scale 0) lebih dulu.

const KODE_MACET: int = 3
const BATAS_TUNGGU: float = 5.0
const TUNGGU_LAGU: float = 0.5


func _initialize() -> void:
	_jalan.call_deferred()


func _jalan() -> void:
	change_scene_to_file(str(ProjectSettings.get_setting("application/run/main_scene")))
	await create_timer(TUNGGU_LAGU).timeout
	var args: PackedStringArray = OS.get_cmdline_user_args()
	print("lagu_main=", root.get_node("/root/Conductor").call("sedang_main"))
	if args.has("--bunyi"):
		current_scene.get_node("UmpanBalikRitme").call("nilai", 0)
	if args.has("--jeda"):
		paused = true
		Engine.time_scale = 0.0
	root.propagate_notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	root.close_requested.emit()
	await create_timer(BATAS_TUNGGU, true, false, true).timeout
	print("game masih jalan %s detik sesudah jendela ditutup" % BATAS_TUNGGU)
	quit(KODE_MACET)
