extends GutTest
## Penjaga kebersihan berkas proyek: skrip bisa dikompilasi dan scene punya UID.
##
## Static typing di proyek ini memakai level error. Kalau sebuah file tes gagal
## dikompilasi karena salah ketik tipe, GUT hanya melewatinya diam-diam dan hasil
## akhirnya tetap "lulus". Tes ini memuat semua skrip di luar addons/,
## jadi kesalahan seperti itu membuat seluruh rangkaian tes gagal.

const FOLDER: Array[String] = ["res://autoload", "res://scenes", "res://scripts", "res://tests", "res://tools/godot"]


func test_semua_skrip_proyek_bisa_dikompilasi() -> void:
	var gagal: Array[String] = []
	var jumlah: int = 0
	for folder: String in FOLDER:
		for path: String in _cari_skrip(folder):
			jumlah += 1
			var skrip := load(path) as GDScript
			if skrip == null or not skrip.can_instantiate():
				gagal.append(path)
	assert_gt(jumlah, 5, "skrip proyek benar-benar ditemukan dan diperiksa")
	assert_eq(gagal.size(), 0, "skrip yang gagal dikompilasi: " + ", ".join(gagal))


func test_semua_scene_punya_uid() -> void:
	# Scene dan resource tulis tangan tanpa UID akan diubah editor saat pertama disimpan.
	# Perbaikannya: godot --headless --path . -s res://tools/godot/rapikan_scene.gd
	var tanpa_uid: Array[String] = []
	# Dibaca langsung dari baris pertama file, karena ResourceLoader.get_resource_uid
	# bisa mengambil UID dari cache Godot walaupun file-nya sendiri belum punya UID.
	for path: String in _cari("res://scenes", ".tscn") + _cari("res://data", ".tres") + ["res://default_bus_layout.tres"]:
		var baris_pertama: String = FileAccess.get_file_as_string(path).get_slice("\n", 0)
		if not baris_pertama.contains("uid=\"uid://"):
			tanpa_uid.append(path)
	assert_eq(tanpa_uid.size(), 0, "scene atau resource tanpa UID: " + ", ".join(tanpa_uid))


func _cari_skrip(folder: String) -> Array[String]:
	return _cari(folder, ".gd")


func _cari(folder: String, akhiran: String) -> Array[String]:
	var hasil: Array[String] = []
	var dir: DirAccess = DirAccess.open(folder)
	if dir == null:
		return hasil
	for nama: String in dir.get_files():
		if nama.ends_with(akhiran):
			hasil.append(folder.path_join(nama))
	for sub: String in dir.get_directories():
		hasil.append_array(_cari(folder.path_join(sub), akhiran))
	return hasil
