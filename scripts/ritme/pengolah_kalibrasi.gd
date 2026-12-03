class_name PengolahKalibrasi
extends RefCounted
## Menghitung offset kalibrasi dari serangkaian tekanan tombol yang mengikuti ketukan.
##
## Setiap tekanan dicatat sebagai selisih terhadap ketukan terdekat. Beberapa
## tekanan pertama dibuang, tekanan yang jauh dari median dianggap salah tekan,
## lalu sisanya dirata-rata. Hasilnya positif kalau pemain cenderung menekan
## sesudah ketukan. Angka-angkanya di TuningRitme.

var tuning: TuningRitme
## Selisih setiap tekanan terhadap ketukan terdekat, dalam detik, berurutan.
var selisih: PackedFloat32Array = PackedFloat32Array()


func _init(t: TuningRitme) -> void:
	tuning = t


## Catat tekanan pada `waktu` (detik waktu lagu, tanpa offset lama) dan kembalikan selisihnya.
func catat(waktu: float, lagu: DataLagu) -> float:
	var detik_ketukan: float = lagu.detik_per_ketukan()
	var posisi: float = (waktu - lagu.ketukan_pertama) / detik_ketukan
	var s: float = (posisi - roundf(posisi)) * detik_ketukan
	selisih.append(s)
	return s


func ulang() -> void:
	selisih = PackedFloat32Array()


func jumlah() -> int:
	return selisih.size()


func jumlah_dibutuhkan() -> int:
	return tuning.kalibrasi_buang_awal + tuning.kalibrasi_jumlah


func selesai() -> bool:
	return jumlah() >= jumlah_dibutuhkan()


## Offset hasil kalibrasi dalam detik, sudah dibatasi.
func hasil() -> float:
	var bersih: PackedFloat32Array = _tanpa_pencilan()
	if bersih.is_empty():
		return 0.0
	var total: float = 0.0
	for s: float in bersih:
		total += s
	return clampf(total / bersih.size(), -tuning.kalibrasi_offset_maks, tuning.kalibrasi_offset_maks)


## True kalau cukup banyak tekanan yang rapi, jadi hasil() layak disimpan.
func sah() -> bool:
	var dihitung: PackedFloat32Array = _dihitung()
	if dihitung.is_empty():
		return false
	return float(_tanpa_pencilan().size()) / dihitung.size() >= tuning.kalibrasi_porsi_sah


func _dihitung() -> PackedFloat32Array:
	var akhir: int = mini(selisih.size(), jumlah_dibutuhkan())
	if akhir <= tuning.kalibrasi_buang_awal:
		return PackedFloat32Array()
	return selisih.slice(tuning.kalibrasi_buang_awal, akhir)


func _tanpa_pencilan() -> PackedFloat32Array:
	var dihitung: PackedFloat32Array = _dihitung()
	if dihitung.is_empty():
		return dihitung
	var urut: PackedFloat32Array = dihitung.duplicate()
	urut.sort()
	var tengah: int = urut.size() / 2
	var median: float = urut[tengah] if urut.size() % 2 == 1 else (urut[tengah - 1] + urut[tengah]) * 0.5
	var hasil := PackedFloat32Array()
	for s: float in dihitung:
		if absf(s - median) <= tuning.kalibrasi_batas_pencilan:
			hasil.append(s)
	return hasil
