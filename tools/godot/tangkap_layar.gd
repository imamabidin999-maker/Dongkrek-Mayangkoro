extends SceneTree
## Menjalankan sebuah scene beberapa saat, lalu menyimpan isi layarnya ke PNG.
##
## Pemakaian (Windows atau komputer berlayar):
##   godot --path . --audio-driver Dummy -s res://tools/godot/tangkap_layar.gd -- --scene=res://scenes/utama/utama.tscn --detik=1 --keluar=.screens/utama.png
## Di Linux tanpa layar (misalnya lingkungan cloud), awali perintah dengan:
##   xvfb-run -a -s "-screen 0 1280x720x24"
##
## Gambar disimpan dalam resolusi dasar game (640x360). Kalau --keluar tidak
## diisi, nama file mengikuti nama scene. Folder .screens/ diberi .gdignore
## supaya Godot tidak mengimpor hasil screenshot sebagai aset.

const DETIK_BAWAAN: float = 1.0


func _initialize() -> void:
	var arg: Dictionary = _baca_argumen()
	var path_scene: String = str(arg.get("scene", ProjectSettings.get_setting("application/run/main_scene")))
	var detik: float = float(str(arg.get("detik", DETIK_BAWAAN)))
	var keluar: String = str(arg.get("keluar", ".screens/%s.png" % path_scene.get_file().get_basename()))
	_tangkap.call_deferred(path_scene, detik, keluar)


func _tangkap(path_scene: String, detik: float, keluar: String) -> void:
	var paket: PackedScene = load(path_scene) as PackedScene
	if paket == null:
		push_error("Scene tidak bisa dimuat: " + path_scene)
		quit(1)
		return
	change_scene_to_packed(paket)
	await create_timer(detik).timeout
	await RenderingServer.frame_post_draw
	var gambar: Image = root.get_texture().get_image()
	var path_abs: String = keluar if keluar.is_absolute_path() else ProjectSettings.globalize_path("res://" + keluar)
	DirAccess.make_dir_recursive_absolute(path_abs.get_base_dir())
	_pastikan_gdignore(path_abs.get_base_dir())
	var hasil: Error = gambar.save_png(path_abs)
	if hasil == OK:
		print("Screenshot tersimpan: %s (%dx%d)" % [path_abs, gambar.get_width(), gambar.get_height()])
	else:
		push_error("Gagal menyimpan screenshot: " + error_string(hasil))
	quit(hasil)


func _baca_argumen() -> Dictionary:
	var hasil: Dictionary = {}
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--") and a.contains("="):
			var bagian: PackedStringArray = a.substr(2).split("=", true, 1)
			hasil[bagian[0]] = bagian[1]
	return hasil


func _pastikan_gdignore(folder: String) -> void:
	var akar_screens: String = ProjectSettings.globalize_path("res://.screens")
	if folder.begins_with(akar_screens) and not FileAccess.file_exists(akar_screens.path_join(".gdignore")):
		var f: FileAccess = FileAccess.open(akar_screens.path_join(".gdignore"), FileAccess.WRITE)
		if f != null:
			f.close()
