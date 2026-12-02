extends SceneTree
## Memberi UID pada scene yang ditulis tangan.
##
## Scene yang ditulis tangan belum punya UID di barisnya yang pertama. Kalau
## dibiarkan, editor akan menambahkannya saat scene pertama kali disimpan, dan
## muncul perubahan tak terduga di git. Jalankan ini setelah membuat .tscn
## dengan tangan, lalu jalankan impor:
##   godot --headless --path . -s res://tools/godot/rapikan_scene.gd
##   godot --headless --path . --import


func _initialize() -> void:
	var diberi: int = 0
	for path: String in _cari_scene("res://scenes"):
		var teks: String = FileAccess.get_file_as_string(path)
		var baris_pertama: String = teks.get_slice("\n", 0)
		if not baris_pertama.begins_with("[gd_scene") or baris_pertama.contains("uid="):
			continue
		var uid: String = ResourceUID.id_to_text(ResourceUID.create_id())
		var baris_baru: String = baris_pertama.trim_suffix("]") + " uid=\"%s\"]" % uid
		var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
		if f == null:
			push_error("Tidak bisa menulis " + path)
			quit(1)
			return
		f.store_string(baris_baru + teks.substr(baris_pertama.length()))
		f.close()
		print("UID ditambahkan: %s -> %s" % [path, uid])
		diberi += 1
	print("Scene yang diberi UID: %d" % diberi)
	quit(0)


func _cari_scene(folder: String) -> Array[String]:
	var hasil: Array[String] = []
	var dir: DirAccess = DirAccess.open(folder)
	if dir == null:
		return hasil
	for nama: String in dir.get_files():
		if nama.ends_with(".tscn"):
			hasil.append(folder.path_join(nama))
	for sub: String in dir.get_directories():
		hasil.append_array(_cari_scene(folder.path_join(sub)))
	return hasil
