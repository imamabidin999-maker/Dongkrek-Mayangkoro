extends Node2D
## Galeri aset: menampilkan sprite dari pipeline gambar di resolusi game.
##
## Dipakai untuk memeriksa skala, filter nearest, dan warna di dalam Godot.
## Buka scenes/debug/galeri_aset.tscn lalu tekan F6, atau ambil screenshot:
##   godot --path . --audio-driver Dummy -s res://tools/godot/tangkap_layar.gd -- --scene=res://scenes/debug/galeri_aset.tscn

const LEMBAR_PEROT: String = "res://assets/art/karakter/perot.png"
const UKURAN_FRAME: int = 32
const JUMLAH_ARAH: int = 8
const KOLOM_DIAM: int = 0
const KOLOM_DASH: int = 5
const GENDERUWO: Array[String] = ["merah", "kuning", "hitam", "putih", "hijau"]
const WARGA: Array[String] = ["eyang_palang", "pak_ronda"]
const WARNA_LATAR: Color = Color("212645")


func _ready() -> void:
	var latar := ColorRect.new()
	latar.color = WARNA_LATAR
	latar.size = Vector2(640, 360)
	add_child(latar)

	var perot := load(LEMBAR_PEROT) as Texture2D
	for arah: int in range(JUMLAH_ARAH):
		_tambah_potongan(perot, Rect2(KOLOM_DIAM * UKURAN_FRAME, arah * UKURAN_FRAME, UKURAN_FRAME, UKURAN_FRAME),
			Vector2(16 + arah * 36, 12))
		_tambah_potongan(perot, Rect2(KOLOM_DASH * UKURAN_FRAME, arah * UKURAN_FRAME, UKURAN_FRAME, UKURAN_FRAME),
			Vector2(16 + arah * 36, 50))

	for i: int in range(GENDERUWO.size()):
		_tambah("res://assets/art/genderuwo/%s.png" % GENDERUWO[i], Vector2(16 + i * 70, 96))

	for i: int in range(WARGA.size()):
		_tambah("res://assets/art/warga/%s.png" % WARGA[i], Vector2(330 + i * 40, 12))

	_tambah("res://assets/art/properti/rumah.png", Vector2(16, 176))
	_tambah("res://assets/art/properti/pohon_beringin.png", Vector2(120, 184))
	_tambah("res://assets/art/properti/oncor.png", Vector2(180, 216))
	_tambah("res://assets/art/ubin/kampung.png", Vector2(250, 260))
	_tambah("res://assets/art/ui/berkah_kendang.png", Vector2(250, 220))
	_tambah("res://assets/art/ui/berkah_gong.png", Vector2(272, 220))
	_tambah("res://assets/art/ui/berkah_korek.png", Vector2(294, 220))
	_tambah("res://assets/art/ui/kunang_kunang.png", Vector2(320, 224))
	_tambah("res://assets/art/musuh/contoh_kabut.png", Vector2(380, 216))


func _tambah(path: String, posisi: Vector2) -> void:
	var s := Sprite2D.new()
	s.texture = load(path) as Texture2D
	s.centered = false
	s.position = posisi
	add_child(s)


func _tambah_potongan(tekstur: Texture2D, wilayah: Rect2, posisi: Vector2) -> void:
	var s := Sprite2D.new()
	s.texture = tekstur
	s.region_enabled = true
	s.region_rect = wilayah
	s.centered = false
	s.position = posisi
	add_child(s)
