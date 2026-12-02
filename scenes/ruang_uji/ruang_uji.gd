extends Node2D
## Ruang uji Fase 1: dinding, rintangan, dan Perot.
##
## Denahnya dibaca dari data/ruangan/ruang_uji.txt, jadi ruangan bisa diubah
## tanpa menyentuh kode. Tabrakan dibangun dari sel padat di denah.

const PATH_DENAH: String = "res://data/ruangan/ruang_uji.txt"
## Warna sementara per huruf denah, sampai ubin dipasang.
const WARNA_SEMENTARA: Dictionary = {
	"#": Color("6b4530"),
	"o": Color("736a82"),
	".": Color("3a3142"),
	"=": Color("5d566c"),
	",": Color("1d3a37"),
	"P": Color("3a3142"),
}

var denah: DenahRuangan

@onready var perot: Perot = $Perot


func _ready() -> void:
	denah = DenahRuangan.dari_file(PATH_DENAH)
	if not denah.galat.is_empty():
		push_error("Denah %s tidak sah: %s" % [PATH_DENAH, denah.galat])
		return
	_bangun_tabrakan()
	perot.global_position = denah.pusat_sel(denah.posisi_awal)
	perot.atur_batas_kamera(Rect2i(Vector2i.ZERO, denah.ukuran_piksel()))
	queue_redraw()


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


func _draw() -> void:
	if denah == null or not denah.galat.is_empty():
		return
	var u: int = DenahRuangan.UKURAN_UBIN
	for y: int in range(denah.tinggi):
		for x: int in range(denah.lebar):
			var warna: Color = WARNA_SEMENTARA.get(denah.huruf(Vector2i(x, y)), Color.MAGENTA)
			draw_rect(Rect2(x * u, y * u, u, u), warna)
