class_name JamLagu
extends RefCounted
## Mengubah posisi playback mentah menjadi waktu lagu yang terus maju, lalu
## menentukan ketukan mana yang baru saja lewat.
##
## Posisi playback kembali ke nol setiap kali lagu berulang, dan kadang sedikit
## mundur karena audio dicampur per potongan. Jam ini meneruskan hitungan melewati
## batas loop dan menahan waktu supaya tidak pernah mundur. Tanpa audio sungguhan,
## jadi tes bisa memakai posisi buatan.

## Galat pembulatan yang ditoleransi saat menghitung nomor ketukan.
const EPS: float = 0.000001
## Frame yang lebih panjang dari ini (frame tersendat) tidak ikut memperbesar
## perkiraan panjang frame.
const FRAME_MAKS: float = 1.0 / 30.0
## Bobot frame terbaru di rata-rata panjang frame.
const BOBOT_FRAME: float = 0.1
## Kalau game tersendat sangat lama, hanya sebanyak ini ketukan terakhir yang dipancarkan.
const KETUKAN_TERTINGGAL_MAKS: int = 32

var lagu: DataLagu

var _putaran: int = 0
var _posisi_terakhir: float = 0.0
var _waktu: float = 0.0
var _ketukan_terakhir: int = -1
var _rata_frame: float = 0.0


func _init(data: DataLagu) -> void:
	lagu = data


## Mulai menghitung dari `posisi_awal` (detik). Ketukan sebelum titik ini tidak dipancarkan.
func atur_ulang(posisi_awal: float = 0.0) -> void:
	_putaran = 0
	_posisi_terakhir = posisi_awal
	_waktu = posisi_awal
	_ketukan_terakhir = ceili(ketukan_ke(posisi_awal) - EPS) - 1


## Masukkan posisi playback terbaru (detik, sudah dikoreksi latensi) dan dapatkan
## waktu lagu sejak awal putaran pertama. Hasilnya tidak pernah mundur.
func perbarui(posisi: float) -> float:
	if lagu.panjang > 0.0 and posisi < _posisi_terakhir - lagu.panjang * 0.5:
		_putaran += 1
	_posisi_terakhir = posisi
	_waktu = maxf(_waktu, _putaran * lagu.panjang + posisi)
	return _waktu


## Waktu lagu terakhir yang dihitung perbarui().
func waktu() -> float:
	return _waktu


## Nomor ketukan yang baru lewat sejak panggilan sebelumnya, berurutan. `delta`
## adalah panjang frame ini. Jam melihat ke depan setengah panjang frame rata-rata,
## jadi setiap ketukan dipancarkan di frame yang paling dekat dengannya.
func ketukan_baru(waktu_lagu: float, delta: float = 0.0) -> PackedInt32Array:
	if delta > 0.0:
		var d: float = minf(delta, FRAME_MAKS)
		_rata_frame = d if _rata_frame <= 0.0 else lerpf(_rata_frame, d, BOBOT_FRAME)
	var sampai: int = floori(ketukan_ke(waktu_lagu + _rata_frame * 0.5) + EPS)
	var hasil := PackedInt32Array()
	if sampai <= _ketukan_terakhir:
		return hasil
	var dari: int = maxi(_ketukan_terakhir + 1, sampai - KETUKAN_TERTINGGAL_MAKS + 1)
	for n: int in range(dari, sampai + 1):
		hasil.append(n)
	_ketukan_terakhir = sampai
	return hasil


## Posisi `waktu_lagu` dalam ketukan sejak ketukan pertama (bisa pecahan).
func ketukan_ke(waktu_lagu: float) -> float:
	return (waktu_lagu - lagu.ketukan_pertama) / lagu.detik_per_ketukan()


## Seberapa jauh `waktu_lagu` dari ketukan terakhir, 0 tepat di ketukan sampai hampir 1.
func fase(waktu_lagu: float) -> float:
	return fposmod(ketukan_ke(waktu_lagu), 1.0)


## Waktu lagu ketukan bernomor `n`.
func waktu_ketukan(n: float) -> float:
	return lagu.ketukan_pertama + n * lagu.detik_per_ketukan()
