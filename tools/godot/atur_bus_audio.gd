extends SceneTree
## Menulis res://default_bus_layout.tres: bus Master, Musik, dan Efek.
##
## Jalankan ulang kalau daftar bus di bawah diubah:
##   godot --headless --path . -s res://tools/godot/atur_bus_audio.gd
##
## Musik dipakai Conductor, Efek dipakai bunyi serangan dan antarmuka. Keduanya
## dikirim ke Master. Volumenya titik awal: musik dimaster di -16 LUFS, sedangkan
## bunyi dung sekitar -11 LUFS, jadi Efek diturunkan sedikit. Setel saat playtest
## lewat panel Audio di editor Godot, lalu salin angkanya ke sini.

const PATH: String = "res://default_bus_layout.tres"
const BUS: Array[Dictionary] = [
	{"nama": &"Musik", "volume_db": 0.0},
	{"nama": &"Efek", "volume_db": -3.0},
]


func _initialize() -> void:
	while AudioServer.bus_count > 1:
		AudioServer.remove_bus(AudioServer.bus_count - 1)
	for b: Dictionary in BUS:
		var i: int = AudioServer.bus_count
		AudioServer.add_bus(i)
		AudioServer.set_bus_name(i, b["nama"] as StringName)
		AudioServer.set_bus_volume_db(i, float(b["volume_db"]))
		AudioServer.set_bus_send(i, &"Master")
	var tata: AudioBusLayout = AudioServer.generate_bus_layout()
	# UID lama dipertahankan supaya menjalankan ulang alat ini tidak mengubah file tanpa perlu.
	var uid: int = _uid_lama()
	var hasil: Error = ResourceSaver.save(tata, PATH)
	if hasil == OK:
		hasil = ResourceSaver.set_uid(PATH, uid)
	if hasil == OK:
		print("Tata bus audio tersimpan: %s (%d bus)" % [PATH, AudioServer.bus_count])
	else:
		push_error("Gagal menyimpan tata bus audio: " + error_string(hasil))
	quit(hasil)


func _uid_lama() -> int:
	if FileAccess.file_exists(PATH):
		var baris: String = FileAccess.get_file_as_string(PATH).get_slice("\n", 0)
		var awal: int = baris.find("uid=\"")
		if awal >= 0:
			var teks: String = baris.substr(awal + 5).get_slice("\"", 0)
			var id: int = ResourceUID.text_to_id(teks)
			if id != ResourceUID.INVALID_ID:
				return id
	return ResourceUID.create_id()
