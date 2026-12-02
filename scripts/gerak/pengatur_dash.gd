class_name PengaturDash
extends RefCounted
## Logika dash tanpa fisika: jatah, jeda, kebal, dash beruntun, dan antrean tombol.
##
## Waktu hanya maju lewat perbarui(delta), jadi tes bisa memakai waktu buatan.
## Urutan pemakaian setiap frame fisika: minta() kalau tombol ditekan, gerakkan
## badan memakai kecepatan(), lalu perbarui(delta).

## Selisih kecil untuk menyerap galat pembulatan saat menjumlahkan delta.
const EPS: float = 0.000001

var tuning: TuningGerak
## Sisa dash yang boleh dipakai sebelum harus menunggu jeda.
var jatah: int
## Arah dash yang sedang atau terakhir berjalan, sudah dinormalkan.
var arah: Vector2 = Vector2.ZERO

var _sisa_gerak: float = 0.0
var _sisa_kebal: float = 0.0
var _sisa_jeda: float = 0.0
var _sisa_antrean: float = 0.0
var _arah_antrean: Vector2 = Vector2.ZERO


func _init(t: TuningGerak) -> void:
	tuning = t
	jatah = t.dash_jumlah


func sedang_dash() -> bool:
	return _sisa_gerak > EPS


func kebal() -> bool:
	return _sisa_kebal > EPS


func bisa_dash() -> bool:
	return jatah > 0 and not sedang_dash()


## Kecepatan badan untuk satu langkah sepanjang `delta` selama dash. Langkah
## terakhir diperpendek, jadi jarak totalnya tepat dash_jarak walau durasinya
## bukan kelipatan panjang frame. Nol kalau tidak sedang dash.
func kecepatan(delta: float) -> Vector2:
	if not sedang_dash():
		return Vector2.ZERO
	var porsi: float = 1.0 if delta <= 0.0 else minf(1.0, _sisa_gerak / delta)
	return arah * tuning.kecepatan_dash() * porsi


## Minta dash ke arah tertentu. Mengembalikan true kalau dash langsung dimulai.
## Kalau dash lain masih berjalan, permintaan disimpan sebentar di antrean.
func minta(arah_dash: Vector2) -> bool:
	if arah_dash.is_zero_approx():
		return false
	if sedang_dash():
		_sisa_antrean = tuning.dash_antrean
		_arah_antrean = arah_dash
		return false
	return _mulai(arah_dash)


## Majukan waktu. Mengembalikan true kalau dash baru dimulai dari antrean.
## Dash dari antrean memakai `arah_sekarang` (input saat itu) kalau ada, kalau
## tidak memakai arah saat tombol ditekan.
func perbarui(delta: float, arah_sekarang: Vector2 = Vector2.ZERO) -> bool:
	_sisa_kebal = maxf(0.0, _sisa_kebal - delta)
	if sedang_dash():
		_sisa_gerak -= delta
		if sedang_dash():
			_sisa_antrean = maxf(0.0, _sisa_antrean - delta)
			return false
		# Dash baru saja selesai
		_sisa_gerak = 0.0
		_sisa_jeda = tuning.dash_jeda
		var ada_antrean: bool = _sisa_antrean > EPS
		_sisa_antrean = 0.0
		if not ada_antrean:
			return false
		return _mulai(_arah_antrean if arah_sekarang.is_zero_approx() else arah_sekarang)
	if jatah < tuning.dash_jumlah:
		_sisa_jeda -= delta
		if _sisa_jeda <= EPS:
			_sisa_jeda = 0.0
			jatah = tuning.dash_jumlah
	return false


func _mulai(arah_dash: Vector2) -> bool:
	if jatah <= 0:
		return false
	jatah -= 1
	arah = arah_dash.normalized()
	_sisa_gerak = tuning.dash_durasi
	_sisa_kebal = tuning.dash_kebal
	_sisa_jeda = 0.0
	return true
