class_name RuangUji
extends Node2D
## Ruang uji: dinding, rintangan, Perot, dan lagu yang berirama.
##
## Denahnya dibaca dari data/ruangan/ruang_uji.txt, jadi ruangan bisa diubah
## tanpa menyentuh kode. Tabrakan dibangun dari sel padat di denah, sedangkan
## gambarnya berupa lapisan ubin kampung dari UbinRuangan.
##
## Setiap ruangan memutar lagunya sendiri lewat Conductor, dan temponya mengikuti
## lagu itu. Tombol uji: F1 menyalakan atau mematikan kunang-kunang, F2 membuka
## layar kalibrasi, F3 menggilir lagu untuk merasakan tempo lain.

## Diminta membuka layar kalibrasi (F2).
signal kalibrasi_diminta

const PATH_DENAH: String = "res://data/ruangan/ruang_uji.txt"
const ADEGAN_KALIBRASI: String = "res://scenes/kalibrasi/kalibrasi.tscn"
## Lagu yang digilir dengan F3 sesudah lagu ruangan: lagu sementara dari bunyi
## dung dan krek saja, di 100 dan 120 BPM.
const LAGU_GILIRAN: Array[String] = [
	"res://assets/audio/musik/ketukan_100.ogg",
	"res://assets/audio/musik/ketukan_120.ogg",
]

## Lagu ruangan ini. Tempo ruangan mengikuti lagunya, dibaca dari .json di sebelahnya.
@export_file("*.ogg") var lagu_ruangan: String = "res://assets/audio/musik/kampung_mejayan_100.ogg"

var denah: DenahRuangan
var _giliran: int = 0

@onready var perot: Perot = $Perot
@onready var umpan_balik: UmpanBalikRitme = $UmpanBalikRitme
@onready var label_lagu: Label = $Hud/Lagu
@onready var label_status: Label = $Hud/Status


func _ready() -> void:
	denah = DenahRuangan.dari_file(PATH_DENAH)
	if not denah.galat.is_empty():
		push_error("Denah %s tidak sah: %s" % [PATH_DENAH, denah.galat])
		return
	_bangun_ubin()
	_bangun_tabrakan()
	perot.global_position = denah.pusat_sel(denah.posisi_awal)
	perot.atur_batas_kamera(Rect2i(Vector2i.ZERO, denah.ukuran_piksel()))
	Events.pengaturan_berubah.connect(_perbarui_hud)
	Conductor.lagu_berganti.connect(_saat_lagu_berganti)
	_putar(lagu_ruangan)
	_perbarui_hud()


func _exit_tree() -> void:
	Conductor.berhenti()


func _unhandled_input(event: InputEvent) -> void:
	var tombol := event as InputEventKey
	if tombol == null or not tombol.pressed or tombol.echo:
		return
	match tombol.keycode:
		KEY_F1:
			GameState.atur_penanda_ketukan(not GameState.penanda_ketukan)
			GameState.simpan_pengaturan()
		KEY_F2:
			buka_kalibrasi()
		KEY_F3:
			gilir_lagu()
		_:
			return
	get_viewport().set_input_as_handled()


## Ganti ke lagu berikutnya: lagu ruangan, lalu lagu-lagu di LAGU_GILIRAN.
func gilir_lagu() -> void:
	_giliran = (_giliran + 1) % (LAGU_GILIRAN.size() + 1)
	_putar(lagu_ruangan if _giliran == 0 else LAGU_GILIRAN[_giliran - 1])


func buka_kalibrasi() -> void:
	kalibrasi_diminta.emit()
	# Scene hanya diganti kalau ruang uji memang scene yang sedang jalan, bukan saat dites.
	if get_tree().current_scene == self:
		get_tree().change_scene_to_file(ADEGAN_KALIBRASI)


func _putar(path: String) -> void:
	var data: DataLagu = DataLagu.dari_file(path)
	if data != null:
		Conductor.putar(data)


func _saat_lagu_berganti(_lagu: DataLagu) -> void:
	_perbarui_hud()


func _perbarui_hud() -> void:
	var lagu: DataLagu = Conductor.lagu
	label_lagu.text = "" if lagu == null else tr("RUANG_UJI_LAGU") % [tr("LAGU_" + lagu.nama.to_upper()), roundi(lagu.bpm)]
	var penanda: String = tr("RUANG_UJI_PENANDA_NYALA") if GameState.penanda_ketukan else tr("RUANG_UJI_PENANDA_MATI")
	label_status.text = penanda + "\n" + tr("RUANG_UJI_OFFSET") % roundi(GameState.offset_kalibrasi * 1000.0)


func _bangun_ubin() -> void:
	var ubin := UbinRuangan.new()
	var lantai: TileMapLayer = ubin.lapisan_lantai(denah)
	var benda: TileMapLayer = ubin.lapisan_benda(denah)
	add_child(lantai)
	add_child(benda)
	# Ubin digambar di bawah Perot
	move_child(lantai, 0)
	move_child(benda, 1)


func _bangun_tabrakan() -> void:
	var dinding := StaticBody2D.new()
	dinding.name = "Dinding"
	add_child(dinding)
	for persegi: Rect2 in denah.persegi_padat():
		var bentuk := CollisionShape2D.new()
		var kotak := RectangleShape2D.new()
		kotak.size = persegi.size
		bentuk.shape = kotak
		bentuk.position = persegi.get_center()
		dinding.add_child(bentuk)
