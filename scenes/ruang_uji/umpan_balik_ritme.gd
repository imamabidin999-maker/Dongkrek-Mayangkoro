class_name UmpanBalikRitme
extends Node
## Umpan balik sementara di ruang uji untuk merasakan penilaian ketukan.
##
## Menekan Dung atau Krek membunyikan dung atau krek, versi istimewanya kalau pas,
## lalu menampilkan nilainya beserta selisihnya dalam milidetik. Serangan sungguhan
## dibuat di Fase 3, jadi node ini hanya alat bantu ruang uji.

const DUNG := PenilaiKetukan.Aksi.DUNG
const KREK := PenilaiKetukan.Aksi.KREK
const BUS_EFEK: StringName = &"Efek"
const BUNYI_BIASA: Dictionary = {
	DUNG: preload("res://assets/audio/sfx/dung.wav"),
	KREK: preload("res://assets/audio/sfx/krek.wav"),
}
const BUNYI_PAS: Dictionary = {
	DUNG: preload("res://assets/audio/sfx/dung_pas.wav"),
	KREK: preload("res://assets/audio/sfx/krek_pas.wav"),
}
const WARNA_TINGKAT: Dictionary = {
	PenilaiKetukan.Tingkat.PAS: Color("#ffc95e"),
	PenilaiKetukan.Tingkat.HAMPIR: Color("#f4efd8"),
	PenilaiKetukan.Tingkat.MELESET: Color("#7d86a1"),
}

## Label tempat nilai ditampilkan.
@export var label: Label
## Lama nilai terlihat penuh sebelum memudar (detik).
@export var lama_tampil: float = 0.5
## Lama nilai memudar sampai hilang (detik).
@export var lama_pudar: float = 0.4

## Hasil penilaian terakhir, atau null kalau belum ada yang ditekan.
var hasil_terakhir: PenilaiKetukan.Hasil = null

var _biasa: Dictionary = {}
var _pas: Dictionary = {}
var _tween: Tween


func _ready() -> void:
	for aksi: PenilaiKetukan.Aksi in [DUNG, KREK]:
		_biasa[aksi] = _buat_pemutar(BUNYI_BIASA[aksi] as AudioStream)
		_pas[aksi] = _buat_pemutar(BUNYI_PAS[aksi] as AudioStream)
	if label != null:
		label.text = ""


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"dung"):
		nilai(DUNG)
	elif event.is_action_pressed(&"krek"):
		nilai(KREK)
	else:
		return
	get_viewport().set_input_as_handled()


## Nilai aksi yang baru ditekan, bunyikan, dan tampilkan hasilnya.
func nilai(aksi: PenilaiKetukan.Aksi) -> PenilaiKetukan.Hasil:
	var h: PenilaiKetukan.Hasil = Conductor.nilai_aksi(aksi)
	hasil_terakhir = h
	var pas: bool = h.tingkat == PenilaiKetukan.Tingkat.PAS
	(bunyi_pas(aksi) if pas else bunyi_biasa(aksi)).play()
	_tampilkan(aksi, h)
	return h


func bunyi_biasa(aksi: PenilaiKetukan.Aksi) -> AudioStreamPlayer:
	return _biasa[aksi] as AudioStreamPlayer


func bunyi_pas(aksi: PenilaiKetukan.Aksi) -> AudioStreamPlayer:
	return _pas[aksi] as AudioStreamPlayer


func _buat_pemutar(stream: AudioStream) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.bus = BUS_EFEK
	p.max_polyphony = 4
	add_child(p)
	return p


func _tampilkan(aksi: PenilaiKetukan.Aksi, h: PenilaiKetukan.Hasil) -> void:
	if label == null:
		return
	var nama_aksi: String = tr("AKSI_DUNG") if aksi == DUNG else tr("AKSI_KREK")
	label.text = tr("NILAI_BARIS") % [nama_aksi, tr(PenilaiKetukan.kunci_teks(h.tingkat)), roundi(h.selisih * 1000.0)]
	label.modulate = WARNA_TINGKAT[h.tingkat] as Color
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_interval(lama_tampil)
	_tween.tween_property(label, "modulate:a", 0.0, lama_pudar)
