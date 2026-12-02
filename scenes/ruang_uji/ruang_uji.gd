extends Node2D
## Ruang uji Fase 1: dinding, rintangan, dan Perot.
##
## Denahnya dibaca dari data/ruangan/ruang_uji.txt, jadi ruangan bisa diubah
## tanpa menyentuh kode. Tabrakan dibangun dari sel padat di denah, sedangkan
## gambarnya berupa lapisan ubin kampung dari UbinRuangan.

const PATH_DENAH: String = "res://data/ruangan/ruang_uji.txt"

var denah: DenahRuangan

@onready var perot: Perot = $Perot


func _ready() -> void:
	denah = DenahRuangan.dari_file(PATH_DENAH)
	if not denah.galat.is_empty():
		push_error("Denah %s tidak sah: %s" % [PATH_DENAH, denah.galat])
		return
	_bangun_ubin()
	_bangun_tabrakan()
	perot.global_position = denah.pusat_sel(denah.posisi_awal)
	perot.atur_batas_kamera(Rect2i(Vector2i.ZERO, denah.ukuran_piksel()))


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

