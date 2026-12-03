class_name PenilaiKetukan
extends RefCounted
## Menilai kapan sebuah aksi ditekan: pas ketukan, hampir, atau meleset.
##
## Murni hitungan, tanpa audio. Masukannya waktu lagu saat tombol ditekan, jadi
## tes bisa memakai waktu buatan. Sasaran Dung dan Krek serta lebar jendelanya
## diatur di TuningRitme.

enum Tingkat { MELESET, HAMPIR, PAS }
enum Aksi { DUNG, KREK }

## Galat pembulatan yang ditoleransi di tepi jendela, supaya tekanan yang tepat
## 90 ms dari sasaran tetap dihitung pas.
const EPS: float = 0.000001


class Hasil:
	extends RefCounted
	var tingkat: Tingkat = Tingkat.MELESET
	## Selisih waktu tekan terhadap sasaran terdekat, dalam detik, setelah dikoreksi
	## offset kalibrasi. Negatif berarti terlalu cepat, positif berarti telat.
	var selisih: float = 0.0
	## Sasaran terdekat, dihitung dalam ketukan sejak ketukan pertama lagu.
	var sasaran: float = 0.0


## Nilai aksi yang ditekan pada `waktu` (detik waktu lagu). `offset` adalah offset
## kalibrasi pemain: positif kalau pemain cenderung menekan sesudah ketukan.
static func nilai(waktu: float, lagu: DataLagu, aksi: Aksi, offset: float, tuning: TuningRitme) -> Hasil:
	var hasil := Hasil.new()
	var detik_ketukan: float = lagu.detik_per_ketukan()
	var posisi: float = (waktu - offset - lagu.ketukan_pertama) / detik_ketukan
	hasil.sasaran = sasaran_terdekat(posisi, sasaran_aksi(aksi, tuning), lagu.ketukan_per_birama)
	hasil.selisih = (posisi - hasil.sasaran) * detik_ketukan
	var jarak: float = absf(hasil.selisih)
	if jarak <= tuning.jendela_pas + EPS:
		hasil.tingkat = Tingkat.PAS
	elif jarak <= tuning.jendela_hampir + EPS:
		hasil.tingkat = Tingkat.HAMPIR
	else:
		hasil.tingkat = Tingkat.MELESET
	return hasil


## Hasil untuk aksi yang ditekan saat tidak ada lagu.
static func tanpa_lagu() -> Hasil:
	return Hasil.new()


static func sasaran_aksi(aksi: Aksi, tuning: TuningRitme) -> PackedFloat32Array:
	return tuning.dung_sasaran if aksi == Aksi.DUNG else tuning.krek_sasaran


## Sasaran terdekat dari `posisi` (dalam ketukan). `sasaran_birama` berisi posisi
## sasaran di dalam satu birama, yang berulang setiap `ketukan_birama` ketukan.
static func sasaran_terdekat(posisi: float, sasaran_birama: PackedFloat32Array, ketukan_birama: int) -> float:
	if sasaran_birama.is_empty():
		return INF
	var birama: float = floorf(posisi / ketukan_birama)
	var terbaik: float = INF
	var hasil: float = 0.0
	for geser: int in [-1, 0, 1]:
		for s: float in sasaran_birama:
			var calon: float = (birama + geser) * ketukan_birama + s
			if absf(posisi - calon) < terbaik:
				terbaik = absf(posisi - calon)
				hasil = calon
	return hasil


static func kunci_teks(tingkat: Tingkat) -> String:
	match tingkat:
		Tingkat.PAS:
			return "NILAI_PAS"
		Tingkat.HAMPIR:
			return "NILAI_HAMPIR"
		_:
			return "NILAI_MELESET"
