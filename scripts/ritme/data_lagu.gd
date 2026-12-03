class_name DataLagu
extends RefCounted
## Satu lagu beserta data iramanya: tempo, panjang loop, dan pola denyut kendang.
##
## Data irama dibaca dari file .json di sebelah file .ogg-nya. Keduanya dibuat oleh
## tools/audio/buat_audio.py, jadi tempo di sini selalu cocok dengan isi lagunya.
## Untuk tes, lagu tanpa audio bisa dibuat dengan buat().

var nama: String = ""
var bpm: float = 100.0
var ketukan_per_birama: int = 4
## Waktu ketukan pertama sejak awal file audio, dalam detik.
var ketukan_pertama: float = 0.0
## Panjang satu putaran lagu, dalam detik. Nol berarti lagu tidak berulang.
var panjang: float = 0.0
## Kekuatan denyut kunang-kunang di setiap ketukan dalam satu birama (0..1),
## mengikuti pukulan kendang. Bawaannya kuat di ketukan 1 dan 3 (dhe), lemah di 2 dan 4 (tak).
var denyut: PackedFloat32Array = PackedFloat32Array([1.0, 0.45, 1.0, 0.45])
## Audio lagunya. Kosong untuk lagu buatan di tes.
var stream: AudioStream = null


## Lagu tanpa audio dengan tempo tertentu, untuk tes dan alat.
static func buat(bpm_lagu: float, panjang_lagu: float = 0.0, ketukan_birama: int = 4) -> DataLagu:
	var d := DataLagu.new()
	d.bpm = bpm_lagu
	d.panjang = panjang_lagu
	d.ketukan_per_birama = ketukan_birama
	return d


## Muat lagu dari file audio. Data iramanya dibaca dari file .json bernama sama.
## Mengembalikan null kalau salah satunya tidak ada atau datanya tidak sah.
static func dari_file(path_audio: String) -> DataLagu:
	var path_meta: String = path_audio.get_basename() + ".json"
	if not FileAccess.file_exists(path_meta):
		push_error("Data irama lagu tidak ditemukan: " + path_meta)
		return null
	var isi: Variant = JSON.parse_string(FileAccess.get_file_as_string(path_meta))
	if not isi is Dictionary:
		push_error("Data irama lagu tidak bisa dibaca: " + path_meta)
		return null
	var meta: Dictionary = isi
	var d := DataLagu.new()
	d.nama = str(meta.get("nama", path_audio.get_file().get_basename()))
	d.bpm = float(meta.get("bpm", 0.0))
	d.ketukan_per_birama = int(meta.get("ketukan_per_birama", 4))
	d.ketukan_pertama = float(meta.get("ketukan_pertama_detik", 0.0))
	var sampel: int = int(meta.get("panjang_sampel", 0))
	var laju: int = int(meta.get("sample_rate", 44100))
	if bool(meta.get("loop", false)) and sampel > 0 and laju > 0:
		d.panjang = float(sampel) / float(laju)
	if meta.get("denyut") is Array:
		d.denyut = PackedFloat32Array(meta["denyut"] as Array)
	if not d.sah():
		push_error("Data irama lagu tidak sah: " + path_meta)
		return null
	d.stream = load(path_audio) as AudioStream
	if d.stream == null:
		push_error("Audio lagu tidak bisa dimuat: " + path_audio)
		return null
	var ogg := d.stream as AudioStreamOggVorbis
	if ogg != null:
		ogg.loop = d.panjang > 0.0
	return d


func detik_per_ketukan() -> float:
	return 60.0 / bpm


func sah() -> bool:
	return bpm > 0.0 and ketukan_per_birama > 0 and panjang >= 0.0


## Kekuatan denyut untuk ketukan bernomor `n` (dihitung sejak awal lagu).
func kekuatan_denyut(n: int) -> float:
	if denyut.is_empty():
		return 1.0
	return denyut[posmod(n, ketukan_per_birama) % denyut.size()]
