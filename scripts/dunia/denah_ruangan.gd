class_name DenahRuangan
extends RefCounted
## Denah ruangan dari teks: satu huruf mewakili satu ubin 16x16 piksel.
##
##   #  dinding        o  tiang atau batu (padat)
##   .  tanah          =  jalan desa        ,  rumput
##   P  posisi awal Perot (berdiri di atas tanah)
##
## Baris yang diawali titik koma adalah catatan dan diabaikan.

const UKURAN_UBIN: int = 16
const HURUF_PADAT: String = "#o"
const HURUF_SAH: String = "#o.=,P"

var lebar: int = 0
var tinggi: int = 0
var baris: PackedStringArray = PackedStringArray()
var posisi_awal: Vector2i = Vector2i(-1, -1)
## Pesan kesalahan kalau denah tidak sah. Kosong berarti sah.
var galat: String = ""


static func dari_file(path: String) -> DenahRuangan:
	return dari_teks(FileAccess.get_file_as_string(path))


static func dari_teks(teks: String) -> DenahRuangan:
	var d := DenahRuangan.new()
	for b: String in teks.split("\n"):
		var bersih: String = b.strip_edges(false, true)
		if bersih.is_empty() or bersih.begins_with(";"):
			continue
		d.baris.append(bersih)
	d._periksa()
	return d


func huruf(sel: Vector2i) -> String:
	if sel.y < 0 or sel.y >= tinggi or sel.x < 0 or sel.x >= lebar:
		return "#"
	return baris[sel.y][sel.x]


func padat(sel: Vector2i) -> bool:
	return HURUF_PADAT.contains(huruf(sel))


func ukuran_piksel() -> Vector2i:
	return Vector2i(lebar, tinggi) * UKURAN_UBIN


func pusat_sel(sel: Vector2i) -> Vector2:
	return (Vector2(sel) + Vector2(0.5, 0.5)) * UKURAN_UBIN


## Persegi tabrakan dalam piksel. Sel padat yang bersebelahan dalam satu baris
## digabung jadi satu persegi supaya jumlah bentuk tabrakan tetap sedikit.
func persegi_padat() -> Array[Rect2]:
	var hasil: Array[Rect2] = []
	for y: int in range(tinggi):
		var x: int = 0
		while x < lebar:
			if not padat(Vector2i(x, y)):
				x += 1
				continue
			var awal: int = x
			while x < lebar and padat(Vector2i(x, y)):
				x += 1
			hasil.append(Rect2(awal * UKURAN_UBIN, y * UKURAN_UBIN, (x - awal) * UKURAN_UBIN, UKURAN_UBIN))
	return hasil


func _periksa() -> void:
	tinggi = baris.size()
	if tinggi == 0:
		galat = "denah kosong"
		return
	lebar = baris[0].length()
	var jumlah_p: int = 0
	for y: int in range(tinggi):
		if baris[y].length() != lebar:
			galat = "baris %d panjangnya %d, seharusnya %d" % [y, baris[y].length(), lebar]
			return
		for x: int in range(lebar):
			var h: String = baris[y][x]
			if not HURUF_SAH.contains(h):
				galat = "huruf '%s' tidak dikenal di baris %d kolom %d" % [h, y, x]
				return
			if h == "P":
				jumlah_p += 1
				posisi_awal = Vector2i(x, y)
	if jumlah_p != 1:
		galat = "harus ada tepat satu P, ditemukan %d" % jumlah_p
		return
	for x: int in range(lebar):
		if not padat(Vector2i(x, 0)) or not padat(Vector2i(x, tinggi - 1)):
			galat = "tepi atas atau bawah terbuka di kolom %d" % x
			return
	for y: int in range(tinggi):
		if not padat(Vector2i(0, y)) or not padat(Vector2i(lebar - 1, y)):
			galat = "tepi kiri atau kanan terbuka di baris %d" % y
			return
