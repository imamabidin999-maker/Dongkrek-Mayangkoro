class_name UbinRuangan
extends RefCounted
## Mengubah denah ruangan jadi lapisan ubin (TileMapLayer) bergambar.
##
## Ini hanya tampilan. Tabrakan tetap dibangun dari denah oleh scene ruangan,
## jadi mengganti gambar ubin tidak mengubah logika gerak. Urutan ubin di
## lembar dibaca dari assets/art/ubin/kampung.json.

const PATH_LEMBAR: String = "res://assets/art/ubin/kampung.png"
const PATH_META: String = "res://assets/art/ubin/kampung.json"
const SUMBER: int = 0

## Huruf denah ke daftar nama ubin lantai. Varian dipilih tetap per posisi.
const LANTAI: Dictionary = {
	".": ["tanah_0", "tanah_1", "tanah_2"],
	"P": ["tanah_0", "tanah_1", "tanah_2"],
	"o": ["tanah_0", "tanah_1", "tanah_2"],
	"=": ["jalan_0", "jalan_1"],
	",": ["rumput_0", "rumput_1"],
}

var tile_set: TileSet
var _koordinat: Dictionary = {}


func _init() -> void:
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PATH_META)) as Dictionary
	var ukuran: int = int(meta["ukuran_ubin"])
	var kolom: int = int(meta["kolom"])
	var urutan: Array = meta["urutan"]
	tile_set = TileSet.new()
	tile_set.tile_size = Vector2i(ukuran, ukuran)
	var sumber := TileSetAtlasSource.new()
	sumber.texture = load(PATH_LEMBAR) as Texture2D
	sumber.texture_region_size = Vector2i(ukuran, ukuran)
	for i: int in range(urutan.size()):
		var koordinat := Vector2i(i % kolom, floori(float(i) / kolom))
		sumber.create_tile(koordinat)
		_koordinat[String(urutan[i])] = koordinat
	tile_set.add_source(sumber, SUMBER)


## Koordinat ubin di lembar untuk sebuah nama, misalnya "gedhek".
func koordinat(nama: String) -> Vector2i:
	return _koordinat[nama]


## Lapisan lantai: tanah, jalan, rumput, serta dinding (sisi anyaman kalau di
## bawahnya kosong, bagian atas kalau di bawahnya masih dinding).
func lapisan_lantai(denah: DenahRuangan) -> TileMapLayer:
	var lapisan := TileMapLayer.new()
	lapisan.name = "Lantai"
	lapisan.tile_set = tile_set
	for y: int in range(denah.tinggi):
		for x: int in range(denah.lebar):
			var sel := Vector2i(x, y)
			lapisan.set_cell(sel, SUMBER, koordinat(nama_lantai(denah, sel)))
	return lapisan


## Lapisan benda di atas lantai: batu atau tiang di sel "o".
func lapisan_benda(denah: DenahRuangan) -> TileMapLayer:
	var lapisan := TileMapLayer.new()
	lapisan.name = "Benda"
	lapisan.tile_set = tile_set
	for y: int in range(denah.tinggi):
		for x: int in range(denah.lebar):
			if denah.huruf(Vector2i(x, y)) == "o":
				lapisan.set_cell(Vector2i(x, y), SUMBER, koordinat("batu"))
	return lapisan


static func nama_lantai(denah: DenahRuangan, sel: Vector2i) -> String:
	var h: String = denah.huruf(sel)
	if h == "#":
		return "atap_dinding" if denah.huruf(sel + Vector2i.DOWN) == "#" else "gedhek"
	var pilihan: Array = LANTAI[h]
	return String(pilihan[posmod(sel.x * 7 + sel.y * 13 + sel.x * sel.y, pilihan.size())])
