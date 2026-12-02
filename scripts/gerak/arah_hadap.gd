class_name ArahHadap
extends RefCounted
## Arah hadap Perot dari input, dengan toleransi untuk arah diagonal.
##
## Saat dua tombol dilepas hampir bersamaan, biasanya ada satu atau dua frame
## ketika hanya satu tombol yang masih tertekan. Tanpa toleransi, Perot jadi
## menghadap lurus, dan dash tanpa input meluncur lurus. Arah diagonal terakhir
## ditahan sebentar selama input yang tersisa masih searah dengan diagonal itu.

## Komponen minimal supaya input dianggap diagonal (sekitar 17 derajat dari sumbu).
const AMBANG_DIAGONAL: float = 0.3
## Input lurus dianggap "bagian dari diagonal" kalau sudutnya kurang dari 60 derajat.
const AMBANG_SEARAH: float = 0.5

var arah: Vector2 = Vector2.DOWN
var _diagonal: Vector2 = Vector2.ZERO
var _sisa_tahan: float = 0.0


## Paksa arah hadap, misalnya ke arah dash, dan lupakan diagonal yang ditahan.
func atur(v: Vector2) -> void:
	arah = v.normalized()
	_diagonal = Vector2.ZERO
	_sisa_tahan = 0.0


## Perbarui dengan input frame ini. Mengembalikan arah hadap yang baru.
func perbarui(arah_input: Vector2, delta: float, waktu_tahan: float) -> Vector2:
	if arah_input.is_zero_approx():
		return arah
	var n: Vector2 = arah_input.normalized()
	if absf(n.x) > AMBANG_DIAGONAL and absf(n.y) > AMBANG_DIAGONAL:
		arah = n
		_diagonal = n
		_sisa_tahan = waktu_tahan
		return arah
	if _sisa_tahan > 0.0 and n.dot(_diagonal) > AMBANG_SEARAH:
		_sisa_tahan -= delta
		if _sisa_tahan > 0.0:
			return arah
	arah = n
	_sisa_tahan = 0.0
	return arah
