extends Node
## Penjaga ketukan musik.
##
## Memutar lagu, lalu menghitung waktu lagu dari posisi playback ditambah waktu
## sejak audio terakhir dicampur, dikurangi latensi keluaran audio (panduan Godot
## "Sync the gameplay with audio and music"). Dari waktu itu Conductor memancarkan
## sinyal ketukan dan birama. Tempo dan panjang loop dibaca dari file .json di
## sebelah setiap lagu, lewat DataLagu.
##
## Aksi pemain dinilai dengan nilai_aksi(). Fungsi itu menghitung waktu lagu saat
## tombol ditekan, bukan menunggu sinyal ketukan, jadi penilaian tidak telat satu frame.
##
## Saat game dijeda, Conductor dan musiknya ikut berhenti, jadi tidak ada sinyal
## ketukan yang sampai ke musuh yang sedang membeku.

## Ketukan bernomor `nomor` lewat. Nomornya dihitung sejak awal lagu dan terus naik
## melewati loop. Dipancarkan di frame yang paling dekat dengan ketukannya.
signal ketukan(nomor: int)
## Birama bernomor `nomor` dimulai. Dipancarkan tepat sesudah sinyal ketukan pertamanya.
signal birama(nomor: int)
## Lagu mulai diputar, atau berhenti (lagu = null).
signal lagu_berganti(lagu: DataLagu)

const PATH_TUNING: String = "res://data/tuning/ritme.tres"
const BUS_MUSIK: StringName = &"Musik"
## Waktu sejak audio terakhir dicampur tidak dipercaya lebih dari ini (detik), untuk
## berjaga kalau benang audio tersendat. Harus lebih panjang dari selang campuran
## driver: sekitar 10 ms di driver sungguhan, tapi 93 ms di driver Dummy (headless).
const SEJAK_CAMPUR_MAKS: float = 0.1

var tuning: TuningRitme = load(PATH_TUNING) as TuningRitme
## Lagu yang sedang diputar, atau null.
var lagu: DataLagu = null
var pemutar: AudioStreamPlayer
## Khusus tes: kalau bukan NAN, posisi playback diganti angka ini dan audio tidak diputar.
var posisi_tes: float = NAN
## Khusus tes: kalau bukan NAN, latensi keluaran audio diganti angka ini.
var latensi_tes: float = NAN

var _jam: JamLagu = null
var _latensi: float = 0.0
var _sisa_segarkan: float = 0.0
## Posisi mentah terakhir yang dibaca dari pemutar, dipakai lagi selama pemutar tidak jalan.
var _posisi_terakhir: float = 0.0


func _ready() -> void:
	process_priority = -100
	pemutar = AudioStreamPlayer.new()
	pemutar.name = "Pemutar"
	pemutar.bus = BUS_MUSIK
	add_child(pemutar)


## Putar `data` mulai dari detik `dari`. Lagu sebelumnya dihentikan. Ketukan yang
## jatuh tepat di titik mulai langsung dipancarkan.
func putar(data: DataLagu, dari: float = 0.0) -> void:
	pemutar.stop()
	lagu = data
	_jam = JamLagu.new(data)
	_latensi = _baca_latensi()
	_sisa_segarkan = tuning.latensi_segarkan
	_posisi_terakhir = dari - _latensi
	if is_nan(posisi_tes) and data.stream != null:
		pemutar.stream = data.stream
		pemutar.play(dari)
	# Titik mulainya `dari`, bukan posisi yang terbaca sesudah play(): posisi itu sudah
	# sedikit di depan karena diisi resampler, jadi ketukan di titik mulai bisa terlewat.
	_jam.atur_ulang(dari - _latensi)
	lagu_berganti.emit(data)
	_pancarkan_ketukan(0.0)


func berhenti() -> void:
	pemutar.stop()
	var tadi_main: bool = lagu != null
	lagu = null
	_jam = null
	if tadi_main:
		lagu_berganti.emit(null)


func sedang_main() -> bool:
	return _jam != null


## Waktu lagu saat ini dalam detik sejak awal lagu. Terus naik melewati loop dan
## tidak pernah mundur. Nol kalau tidak ada lagu.
func waktu_sekarang() -> float:
	if _jam == null:
		return 0.0
	return _jam.perbarui(_posisi_mentah())


## Posisi saat ini dalam ketukan sejak ketukan pertama, bisa pecahan.
func ketukan_sekarang() -> float:
	if _jam == null:
		return 0.0
	return _jam.ketukan_ke(waktu_sekarang())


## Nilai aksi yang baru saja ditekan: pas, hampir, atau meleset, memakai offset
## kalibrasi pemain. Tanpa lagu, semua aksi meleset.
func nilai_aksi(aksi: PenilaiKetukan.Aksi) -> PenilaiKetukan.Hasil:
	if _jam == null:
		return PenilaiKetukan.tanpa_lagu()
	var batas: float = tuning.kalibrasi_offset_maks
	var offset: float = clampf(GameState.offset_kalibrasi, -batas, batas)
	return PenilaiKetukan.nilai(waktu_sekarang(), lagu, aksi, offset, tuning)


func _process(delta: float) -> void:
	if _jam == null:
		return
	_sisa_segarkan -= delta
	if _sisa_segarkan <= 0.0:
		_latensi = _baca_latensi()
		_sisa_segarkan = tuning.latensi_segarkan
	_pancarkan_ketukan(delta)


func _pancarkan_ketukan(delta: float) -> void:
	var jam: JamLagu = _jam
	for n: int in jam.ketukan_baru(waktu_sekarang(), delta):
		ketukan.emit(n)
		if posmod(n, jam.lagu.ketukan_per_birama) == 0:
			birama.emit(floori(float(n) / jam.lagu.ketukan_per_birama))
		if _jam != jam:
			# Penerima sinyal menghentikan lagu atau memutar lagu lagi, termasuk lagu yang
			# sama dari awal. Sisa ketukan dari jam lama tidak berlaku lagi.
			return


func _baca_latensi() -> float:
	return AudioServer.get_output_latency() if is_nan(latensi_tes) else latensi_tes


func _posisi_mentah() -> float:
	if not is_nan(posisi_tes):
		return posisi_tes - _latensi
	# Lagu tanpa audio, sudah habis, atau sedang dijeda: posisi terakhir dipakai lagi,
	# jadi waktu lagu diam di tempat. Kalau dikembalikan ke titik mulai, JamLagu akan
	# mengira lagunya berputar ulang.
	if pemutar.playing:
		var sejak: float = minf(AudioServer.get_time_since_last_mix(), SEJAK_CAMPUR_MAKS)
		_posisi_terakhir = pemutar.get_playback_position() + sejak - _latensi
	return _posisi_terakhir
