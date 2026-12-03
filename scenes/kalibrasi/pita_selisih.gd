class_name PitaSelisih
extends Control
## Garis waktu kecil di layar kalibrasi. Setiap tekanan digambar sebagai garis
## tegak: di kiri tengah berarti terlalu cepat, di kanan berarti telat.
##
## Garis baru muncul sesudah tombol ditekan, jadi tidak memberi aba-aba kapan harus
## menekan. Tekanan pemanasan digambar lebih redup.

const WARNA_GARIS: Color = Color("#3f4873")
const WARNA_TENGAH: Color = Color("#7d86a1")
const WARNA_PEMANASAN: Color = Color("#5a6594")
const WARNA_TEKANAN: Color = Color("#d8ff9a")
const WARNA_RATA: Color = Color("#ffc95e")

## Selisih di tepi pita, dalam detik. Tekanan yang lebih jauh digambar di tepi.
@export var rentang: float = 0.15

## Rata-rata hasil kalibrasi, digambar sebagai segitiga. NAN kalau belum ada.
var rata_rata: float = NAN

var _selisih: PackedFloat32Array = PackedFloat32Array()
var _dihitung: Array[bool] = []


func tambah(selisih: float, dihitung: bool) -> void:
	_selisih.append(selisih)
	_dihitung.append(dihitung)
	queue_redraw()


func bersihkan() -> void:
	_selisih = PackedFloat32Array()
	_dihitung.clear()
	rata_rata = NAN
	queue_redraw()


func jumlah() -> int:
	return _selisih.size()


func _x(selisih: float) -> float:
	return roundf(size.x * 0.5 + clampf(selisih / rentang, -1.0, 1.0) * (size.x * 0.5 - 1.0))


func _draw() -> void:
	var tengah_y: float = roundf(size.y * 0.5)
	draw_line(Vector2(0, tengah_y), Vector2(size.x, tengah_y), WARNA_GARIS, 1.0)
	draw_line(Vector2(_x(0.0), 2), Vector2(_x(0.0), size.y - 2), WARNA_TENGAH, 1.0)
	for i: int in range(_selisih.size()):
		var x: float = _x(_selisih[i])
		var warna: Color = WARNA_TEKANAN if _dihitung[i] else WARNA_PEMANASAN
		draw_line(Vector2(x, 5), Vector2(x, size.y - 5), warna, 1.0)
	if not is_nan(rata_rata):
		var x: float = _x(rata_rata)
		draw_colored_polygon(PackedVector2Array([Vector2(x - 4, -6), Vector2(x + 4, -6), Vector2(x, 0)]), WARNA_RATA)
