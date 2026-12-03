class_name LayarKalibrasi
extends Control
## Layar kalibrasi sederhana: pemain menekan Dung atau Krek mengikuti ketukan
## lagu kalibrasi, lalu rata-rata selisihnya disimpan sebagai offset kalibrasi.
##
## Sengaja tanpa penanda yang ikut berdenyut, supaya yang diukur adalah telinga
## pemain terhadap audio, bukan matanya. Garis selisih baru muncul sesudah tombol
## ditekan. Jumlah tekanan dan batas-batasnya ada di data/tuning/ritme.tres.

## Pemain minta kembali (tombol jeda). Kalau layar ini scene yang sedang jalan,
## game kembali ke scene utama.
signal kembali_diminta
## Kalibrasi selesai. `tersimpan` false kalau tekanannya terlalu berantakan.
signal selesai(offset: float, tersimpan: bool)

enum Keadaan { MENGUKUR, SELESAI }

const PATH_LAGU: String = "res://assets/audio/musik/kalibrasi_100.ogg"

var keadaan: Keadaan = Keadaan.MENGUKUR
var pengolah: PengolahKalibrasi
var lagu: DataLagu

@onready var label_petunjuk: Label = %Petunjuk
@onready var label_hitungan: Label = %Hitungan
@onready var label_hasil: Label = %Hasil
@onready var label_kontrol: Label = %Kontrol
@onready var pita: PitaSelisih = %Pita


func _ready() -> void:
	lagu = DataLagu.dari_file(PATH_LAGU)
	pengolah = PengolahKalibrasi.new(Conductor.tuning)
	label_petunjuk.text = tr("KALIBRASI_PETUNJUK") % Conductor.tuning.kalibrasi_buang_awal
	mulai()


func _exit_tree() -> void:
	# Lagu kalibrasi milik layar ini, jadi berhenti ke mana pun pemain pergi.
	Conductor.berhenti()


## Mulai mengukur dari awal: tekanan lama dibuang dan lagu kalibrasi diputar ulang.
func mulai() -> void:
	pengolah.ulang()
	pita.bersihkan()
	keadaan = Keadaan.MENGUKUR
	label_hasil.text = ""
	label_kontrol.text = tr("KALIBRASI_KONTROL_UKUR")
	_perbarui_hitungan()
	if lagu != null:
		Conductor.putar(lagu)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"jeda"):
		kembali()
	elif keadaan == Keadaan.MENGUKUR and (event.is_action_pressed(&"dung") or event.is_action_pressed(&"krek")):
		tekan()
	elif keadaan == Keadaan.SELESAI and event.is_action_pressed(&"interaksi"):
		mulai()
	else:
		return
	get_viewport().set_input_as_handled()


## Catat satu tekanan pada waktu lagu saat ini.
func tekan() -> void:
	if not Conductor.sedang_main():
		return
	var urutan: int = pengolah.jumlah()
	var s: float = pengolah.catat(Conductor.waktu_sekarang(), Conductor.lagu)
	pita.tambah(s, urutan >= Conductor.tuning.kalibrasi_buang_awal)
	_perbarui_hitungan()
	if pengolah.selesai():
		_selesai()


func kembali() -> void:
	Conductor.berhenti()
	kembali_diminta.emit()
	if get_tree().current_scene == self:
		get_tree().change_scene_to_file(str(ProjectSettings.get_setting("application/run/main_scene")))


func _selesai() -> void:
	keadaan = Keadaan.SELESAI
	Conductor.berhenti()
	label_kontrol.text = tr("KALIBRASI_KONTROL_SELESAI")
	if not pengolah.sah():
		label_hasil.text = tr("KALIBRASI_BERANTAKAN")
		selesai.emit(GameState.offset_kalibrasi, false)
		return
	var offset: float = pengolah.hasil()
	pita.rata_rata = offset
	pita.queue_redraw()
	GameState.atur_offset_kalibrasi(offset)
	GameState.simpan_pengaturan()
	var ms: int = roundi(absf(offset) * 1000.0)
	var kalimat: String
	if absf(offset) < Conductor.tuning.kalibrasi_ambang_pas:
		kalimat = tr("KALIBRASI_HASIL_PAS")
	elif offset > 0.0:
		kalimat = tr("KALIBRASI_HASIL_TELAT") % ms
	else:
		kalimat = tr("KALIBRASI_HASIL_CEPAT") % ms
	label_hasil.text = kalimat + "\n" + tr("KALIBRASI_TERSIMPAN")
	selesai.emit(offset, true)


func _perbarui_hitungan() -> void:
	label_hitungan.text = tr("KALIBRASI_HITUNG") % [pengolah.jumlah(), pengolah.jumlah_dibutuhkan()]
