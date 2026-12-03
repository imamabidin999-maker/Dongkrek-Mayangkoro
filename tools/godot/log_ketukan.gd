extends SceneTree
## Mencatat setiap ketukan Conductor selama beberapa menit, untuk membuktikan
## ketukan tidak bergeser dari musik. Kriteria Fase 2: tiga menit, paling jauh 15 ms.
##
## Pemakaian:
##   godot --headless --path . -s res://tools/godot/log_ketukan.gd -- --detik=180
## Pilihan lain: --lagu=<path .ogg> (bawaan lagu Kampung Mejayan),
## --keluar=<path .csv> (bawaan .screens/log_ketukan.csv), --batas_ms=15.
##
## Setiap baris CSV berisi satu ketukan:
## - telat_ms: posisi audio saat sinyal ketukan dipancarkan, dikurangi waktu ketukan
##   itu di lagu. Posisi audio dihitung sendiri oleh alat ini dari posisi playback,
##   dan putaran loop-nya dihitung dari jam dinding, jadi tidak memakai jam lagu
##   Conductor. Positif berarti sinyal datang sesudah ketukannya terdengar.
## - selisih_jam_ms: jam lagu Conductor dikurangi posisi audio tadi. Harus mendekati
##   nol, juga sesudah lagu berputar ulang.
## - dinding_ms: seberapa jauh jam dinding komputer dan jam audio sudah berpisah sejak
##   ketukan pertama. Jam yang hanya menjumlahkan delta frame akan meleset dari musik
##   sejauh ini.
##
## Hasilnya LULUS (kode keluar 0) kalau semua |telat_ms| tidak melebihi batas, tidak
## ada ketukan yang terlewat atau dobel, dan jam lagu tidak menyimpang lebih dari
## SELISIH_JAM_MAKS_MS dari posisi audio. Kalau tidak, kode keluarnya 1.
##
## Ketukan 0 dipancarkan saat putar() dipanggil, sebelum ada audio yang dicampur, jadi
## posisi audio di saat itu belum bermakna. Ketukan itu tetap dicatat dan diperiksa
## terlewat atau dobelnya, tapi tidak ikut statistik telat dan selisih jam.
##
## Di mode headless audionya memakai driver Dummy, yang mencampur per 93 ms dan
## jamnya berjalan sedikit lebih lambat dari jam dinding. Jalankan tanpa --headless
## untuk mengukur dengan driver audio sungguhan.

const LAGU_BAWAAN: String = "res://assets/audio/musik/kampung_mejayan_100.ogg"
const KELUAR_BAWAAN: String = ".screens/log_ketukan.csv"
const DETIK_BAWAAN: float = 180.0
const BATAS_BAWAAN_MS: float = 15.0
const SELISIH_JAM_MAKS_MS: float = 1.0
## Rentang awal dan akhir log yang rata-rata telatnya dibandingkan untuk melihat pergeseran (detik).
const RENTANG_TREN: float = 60.0
const JEDA_KELUAR: float = 0.1

var _lagu: DataLagu
## Autoload Conductor. Dipanggil lewat node, karena skrip yang dijalankan dengan -s
## dikompilasi sebelum nama autoload dikenal.
var _konduktor: Node
var _pemutar: AudioStreamPlayer
## Batas waktu sejak campuran terakhir, dibaca dari Conductor supaya sama persis.
var _sejak_campur_maks: float = 0.0
var _t0_usec: int = 0
var _baris: PackedStringArray = PackedStringArray()
var _nomor_lalu: int = -1
var _terlewat: int = 0
var _dobel: int = 0
var _dinding_awal: float = NAN
var _waktu: PackedFloat64Array = PackedFloat64Array()
var _telat: PackedFloat64Array = PackedFloat64Array()
var _selisih_jam: PackedFloat64Array = PackedFloat64Array()
var _dinding: PackedFloat64Array = PackedFloat64Array()


func _initialize() -> void:
	_jalan.call_deferred()


func _jalan() -> void:
	var arg: Dictionary = _baca_argumen()
	var path_lagu: String = str(arg.get("lagu", LAGU_BAWAAN))
	var detik: float = float(str(arg.get("detik", DETIK_BAWAAN)))
	var batas_ms: float = float(str(arg.get("batas_ms", BATAS_BAWAAN_MS)))
	var keluar: String = str(arg.get("keluar", KELUAR_BAWAAN))
	_lagu = DataLagu.dari_file(path_lagu)
	_konduktor = root.get_node_or_null("/root/Conductor")
	if _lagu == null or _konduktor == null:
		push_error("Lagu atau autoload Conductor tidak ada")
		quit(1)
		return
	_pemutar = _konduktor.get("pemutar") as AudioStreamPlayer
	_sejak_campur_maks = float((_konduktor.get_script() as Script).get_script_constant_map()["SEJAK_CAMPUR_MAKS"])
	print("Mencatat ketukan %s selama %.0f detik..." % [path_lagu.get_file(), detik])
	_baris.append("nomor,dinding_s,jam_lagu_s,audio_s,sasaran_s,telat_ms,selisih_jam_ms,dinding_ms")
	_konduktor.connect("ketukan", _saat_ketukan)
	_t0_usec = Time.get_ticks_usec()
	_konduktor.call("putar", _lagu)
	await create_timer(detik, true, false, true).timeout
	_konduktor.disconnect("ketukan", _saat_ketukan)
	_konduktor.call("berhenti")
	var kode: int = 0 if _ringkas(batas_ms) else 1
	_tulis_csv(keluar)
	await create_timer(JEDA_KELUAR).timeout
	quit(kode)


func _saat_ketukan(nomor: int) -> void:
	var dinding: float = (Time.get_ticks_usec() - _t0_usec) / 1e6
	var jam_lagu: float = float(_konduktor.call("waktu_sekarang"))
	var audio: float = _posisi_audio(dinding)
	var sasaran: float = _lagu.ketukan_pertama + nomor * _lagu.detik_per_ketukan()
	if nomor <= _nomor_lalu:
		_dobel += 1
	elif nomor > _nomor_lalu + 1:
		_terlewat += nomor - _nomor_lalu - 1
	_nomor_lalu = maxi(_nomor_lalu, nomor)
	var dinding_ms: float = 0.0
	if nomor > 0:
		if is_nan(_dinding_awal):
			_dinding_awal = dinding - audio
		dinding_ms = (dinding - audio - _dinding_awal) * 1000.0
	var telat_ms: float = (audio - sasaran) * 1000.0
	var selisih_ms: float = (jam_lagu - audio) * 1000.0
	if nomor > 0:
		_waktu.append(sasaran)
		_telat.append(telat_ms)
		_selisih_jam.append(selisih_ms)
		_dinding.append(dinding_ms)
	_baris.append("%d,%.4f,%.4f,%.4f,%.4f,%.2f,%.3f,%.2f" % [nomor, dinding, jam_lagu, audio, sasaran, telat_ms, selisih_ms, dinding_ms])


## Posisi audio yang sedang terdengar, dihitung tanpa jam lagu Conductor.
func _posisi_audio(dinding: float) -> float:
	var posisi: float = _pemutar.get_playback_position()
	if _pemutar.playing:
		posisi += minf(AudioServer.get_time_since_last_mix(), _sejak_campur_maks)
	posisi -= AudioServer.get_output_latency()
	if _lagu.panjang > 0.0:
		posisi += roundi((dinding - posisi) / _lagu.panjang) * _lagu.panjang
	return posisi


## Cetak ringkasan dan kembalikan true kalau lulus.
func _ringkas(batas_ms: float) -> bool:
	var n: int = _telat.size()
	if n < 2:
		print("GAGAL: hanya %d ketukan tercatat" % n)
		return false
	var terjauh: float = _terjauh(_telat)
	var selisih_terjauh: float = _terjauh(_selisih_jam)
	var akhir: float = _waktu[n - 1]
	var awal_rata: float = _rata_rentang(0.0, RENTANG_TREN)
	var akhir_rata: float = _rata_rentang(akhir - RENTANG_TREN, akhir + 1.0)
	print("Lagu: %s, %.0f BPM, loop %.1f detik" % [_lagu.nama, _lagu.bpm, _lagu.panjang])
	print("Tercatat ketukan nomor 0 sampai %d, %.1f detik lagu, berputar ulang %d kali" % [
		_nomor_lalu, akhir, floori(akhir / _lagu.panjang) if _lagu.panjang > 0.0 else 0])
	print("Ketukan terlewat: %d, dobel: %d" % [_terlewat, _dobel])
	print("telat_ms %d ketukan (sinyal ketukan dibanding posisi audio): min %+.2f, maks %+.2f, rata-rata %+.2f, terjauh %.2f" % [
		n, _min(_telat), _max(_telat), _rata(_telat), terjauh])
	print("  rata-rata %.0f detik pertama %+.2f ms, %.0f detik terakhir %+.2f ms, bergeser %+.2f ms" % [
		RENTANG_TREN, awal_rata, RENTANG_TREN, akhir_rata, akhir_rata - awal_rata])
	print("selisih jam lagu Conductor dengan posisi audio: terjauh %.3f ms" % selisih_terjauh)
	print("jam dinding dan jam audio berpisah %+.1f ms sejak ketukan pertama" % _dinding[n - 1])
	var lulus: bool = terjauh <= batas_ms and _terlewat == 0 and _dobel == 0 and selisih_terjauh <= SELISIH_JAM_MAKS_MS
	print("HASIL: %s (batas %.0f ms)" % ["LULUS" if lulus else "GAGAL", batas_ms])
	return lulus


func _rata_rentang(dari: float, sampai: float) -> float:
	var jumlah: float = 0.0
	var banyak: int = 0
	for i: int in range(_waktu.size()):
		if _waktu[i] >= dari and _waktu[i] < sampai:
			jumlah += _telat[i]
			banyak += 1
	return jumlah / banyak if banyak > 0 else NAN


func _tulis_csv(keluar: String) -> void:
	var path_abs: String = keluar if keluar.is_absolute_path() else ProjectSettings.globalize_path("res://" + keluar)
	DirAccess.make_dir_recursive_absolute(path_abs.get_base_dir())
	var file := FileAccess.open(path_abs, FileAccess.WRITE)
	if file == null:
		push_error("Log tidak bisa ditulis ke %s: %s" % [path_abs, error_string(FileAccess.get_open_error())])
		return
	file.store_string("\n".join(_baris) + "\n")
	print("Log tersimpan: " + path_abs)


static func _min(data: PackedFloat64Array) -> float:
	var hasil: float = INF
	for x: float in data:
		hasil = minf(hasil, x)
	return hasil


static func _max(data: PackedFloat64Array) -> float:
	var hasil: float = -INF
	for x: float in data:
		hasil = maxf(hasil, x)
	return hasil


static func _rata(data: PackedFloat64Array) -> float:
	var jumlah: float = 0.0
	for x: float in data:
		jumlah += x
	return jumlah / data.size()


static func _terjauh(data: PackedFloat64Array) -> float:
	return maxf(absf(_min(data)), absf(_max(data)))


func _baca_argumen() -> Dictionary:
	var hasil: Dictionary = {}
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--") and a.contains("="):
			var bagian: PackedStringArray = a.substr(2).split("=", true, 1)
			hasil[bagian[0]] = bagian[1]
	return hasil
