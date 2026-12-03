extends GutTest
## Setiap kunci teks yang dipakai kode dan scene punya terjemahan Indonesia dan
## Inggris. Kunci yang lupa ditambahkan ke data/terjemahan/teks.csv tampil apa
## adanya di layar, misalnya "KALIBRASI_JUDUL".

const FOLDER: Array[String] = ["res://autoload", "res://scenes", "res://scripts"]
const FOLDER_LAGU: String = "res://assets/audio/musik"
const BAHASA: Array[String] = ["id", "en"]


func test_kunci_di_kode_dan_scene_punya_terjemahan() -> void:
	var kunci: Array[String] = _kunci_terpakai()
	assert_gt(kunci.size(), 10, "kunci teks benar-benar ditemukan dan diperiksa")
	_periksa(kunci)


func test_nama_setiap_lagu_punya_terjemahan() -> void:
	# Ruang uji menampilkan nama lagu lewat kunci LAGU_<nama di .json lagu>.
	var kunci: Array[String] = []
	for file: String in DirAccess.get_files_at(FOLDER_LAGU):
		if file.get_extension() == "json":
			var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(FOLDER_LAGU.path_join(file)))
			if data is Dictionary:
				kunci.append("LAGU_" + str((data as Dictionary).get("nama", "")).to_upper())
	assert_gt(kunci.size(), 0, "lagu benar-benar ditemukan")
	_periksa(kunci)


func test_nama_tingkat_penilaian_punya_terjemahan() -> void:
	var kunci: Array[String] = []
	for tingkat: int in PenilaiKetukan.Tingkat.values():
		kunci.append(PenilaiKetukan.kunci_teks(tingkat as PenilaiKetukan.Tingkat))
	_periksa(kunci)


func _periksa(kunci: Array[String]) -> void:
	for bahasa: String in BAHASA:
		var terjemahan: Translation = TranslationServer.get_translation_object(bahasa)
		assert_not_null(terjemahan, "ada terjemahan " + bahasa)
		if terjemahan == null:
			continue
		var hilang: Array[String] = []
		for k: String in kunci:
			if String(terjemahan.get_message(k)).is_empty():
				hilang.append(k)
		assert_eq(hilang.size(), 0, "kunci tanpa terjemahan %s: %s" % [bahasa, ", ".join(hilang)])


## Kunci yang ditulis langsung: tr("KUNCI") di skrip dan text = "KUNCI" di scene.
func _kunci_terpakai() -> Array[String]:
	var di_skrip := RegEx.create_from_string("tr\\(\"([A-Z][A-Z0-9_]+)\"\\)")
	var di_scene := RegEx.create_from_string("(?m)^text = \"([A-Z][A-Z0-9_]+)\"$")
	var hasil: Array[String] = []
	for folder: String in FOLDER:
		for path: String in _cari(folder):
			var pola: RegEx = di_scene if path.ends_with(".tscn") else di_skrip
			for cocok: RegExMatch in pola.search_all(FileAccess.get_file_as_string(path)):
				if not hasil.has(cocok.get_string(1)):
					hasil.append(cocok.get_string(1))
	return hasil


func _cari(folder: String) -> Array[String]:
	var hasil: Array[String] = []
	for file: String in DirAccess.get_files_at(folder):
		if file.ends_with(".gd") or file.ends_with(".tscn"):
			hasil.append(folder.path_join(file))
	for sub: String in DirAccess.get_directories_at(folder):
		hasil.append_array(_cari(folder.path_join(sub)))
	return hasil
