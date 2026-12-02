extends GutTest
## Berkas data yang bukan resource Godot, misalnya denah .txt, hanya ikut ke build
## kalau polanya disebut di include_filter preset ekspor. Tanpa itu, game hasil
## ekspor berjalan tanpa ruangan.

const PATH_PRESET: String = "res://export_presets.cfg"
const EKSTENSI_BUKAN_RESOURCE: Array[String] = ["txt"]


func test_berkas_data_bukan_resource_ikut_diekspor() -> void:
	var cfg := ConfigFile.new()
	assert_eq(cfg.load(PATH_PRESET), OK, "export_presets.cfg bisa dibaca")
	var pola: PackedStringArray = str(cfg.get_value("preset.0", "include_filter", "")).split(",", false)
	var tertinggal: Array[String] = []
	var diperiksa: int = 0
	for path: String in _cari("res://data"):
		if not EKSTENSI_BUKAN_RESOURCE.has(path.get_extension()):
			continue
		diperiksa += 1
		var cocok: bool = false
		for p: String in pola:
			var bersih: String = p.strip_edges()
			if path.matchn(bersih) or path.matchn("res://" + bersih):
				cocok = true
		if not cocok:
			tertinggal.append(path)
	assert_gt(diperiksa, 0, "ada berkas .txt di data/ yang diperiksa")
	assert_eq(tertinggal.size(), 0, "tidak ikut diekspor: " + ", ".join(tertinggal))


func _cari(folder: String) -> Array[String]:
	var hasil: Array[String] = []
	var dir: DirAccess = DirAccess.open(folder)
	if dir == null:
		return hasil
	for nama: String in dir.get_files():
		hasil.append(folder.path_join(nama))
	for sub: String in dir.get_directories():
		hasil.append_array(_cari(folder.path_join(sub)))
	return hasil
