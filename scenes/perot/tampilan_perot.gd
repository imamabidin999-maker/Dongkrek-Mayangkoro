extends Node2D
## Tampilan Perot dari lembar sprite 8 arah, ditambah bayangan pucat saat dash.
##
## Lembar dan urutan barisnya dibaca dari assets/art/karakter/perot.json yang
## dibuat tools/art/buat_aset.py, jadi gambar bisa diganti tanpa menyentuh kode.
## Node ini hanya membaca keadaan Perot dan tidak mengubah logikanya.

const PATH_LEMBAR: String = "res://assets/art/karakter/perot.png"
const PATH_META: String = "res://assets/art/karakter/perot.json"
const SHADER_SILUET: Shader = preload("res://scripts/grafis/siluet.gdshader")
## Kecepatan minimal supaya Perot dianggap berjalan, piksel per detik.
const AMBANG_JALAN: float = 10.0
## Selang antar bayangan pucat saat dash, dan lama bayangan memudar, dalam detik.
const SELANG_BAYANGAN: float = 0.03
const LAMA_BAYANGAN: float = 0.2
const ALPHA_BAYANGAN: float = 0.5

var sprite: AnimatedSprite2D
var _sisa_selang: float = 0.0
var _bahan_siluet: ShaderMaterial

@onready var perot: Perot = get_parent() as Perot


func _ready() -> void:
	var meta: Dictionary = baca_meta(PATH_META)
	sprite = AnimatedSprite2D.new()
	sprite.name = "Sprite"
	sprite.sprite_frames = buat_sprite_frames(load(PATH_LEMBAR) as Texture2D, meta)
	var ukuran: Array = meta["ukuran_frame"]
	var kaki: Array = meta["titik_kaki"]
	# Titik asal Perot ada di kaki, jadi sprite digeser ke atas.
	sprite.offset = Vector2(float(ukuran[0]) / 2.0 - float(kaki[0]), float(ukuran[1]) / 2.0 - float(kaki[1]))
	add_child(sprite)
	_bahan_siluet = ShaderMaterial.new()
	_bahan_siluet.shader = SHADER_SILUET
	_perbarui_animasi.call_deferred()


func _process(delta: float) -> void:
	_perbarui_animasi()
	if perot.sedang_dash():
		_sisa_selang -= delta
		if _sisa_selang <= 0.0:
			_sisa_selang = SELANG_BAYANGAN
			_buat_bayangan()
	else:
		_sisa_selang = 0.0


## Nama animasi yang seharusnya tampil sekarang, misalnya "jalan_kiri".
func nama_animasi() -> StringName:
	var arah: StringName = GerakJalan.nama_arah(perot.arah_hadap)
	var jenis: String = "diam"
	if perot.sedang_dash():
		jenis = "dash"
	elif perot.velocity.length() > AMBANG_JALAN:
		jenis = "jalan"
	return StringName("%s_%s" % [jenis, arah])


static func baca_meta(path: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(path)) as Dictionary


## SpriteFrames berisi animasi "<jenis>_<arah>" untuk setiap arah dan jenis di metadata.
static func buat_sprite_frames(lembar: Texture2D, meta: Dictionary) -> SpriteFrames:
	var ukuran_data: Array = meta["ukuran_frame"]
	var ukuran := Vector2(float(ukuran_data[0]), float(ukuran_data[1]))
	var baris: Dictionary = meta["baris"]
	var animasi: Dictionary = meta["animasi"]
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	for arah: String in baris:
		var indeks_baris: int = int(baris[arah])
		for jenis: String in animasi:
			var info: Dictionary = animasi[jenis]
			var nama := StringName("%s_%s" % [jenis, arah])
			frames.add_animation(nama)
			frames.set_animation_speed(nama, float(info["fps"]))
			frames.set_animation_loop(nama, true)
			for kolom: Variant in info["kolom"]:
				var potongan := AtlasTexture.new()
				potongan.atlas = lembar
				potongan.region = Rect2(Vector2(float(kolom), float(indeks_baris)) * ukuran, ukuran)
				frames.add_frame(nama, potongan)
	return frames


func _perbarui_animasi() -> void:
	var nama: StringName = nama_animasi()
	if sprite.animation == nama:
		return
	var tadi_jalan: bool = String(sprite.animation).begins_with("jalan_")
	var frame_tadi: int = sprite.frame
	sprite.play(nama)
	if tadi_jalan and String(nama).begins_with("jalan_"):
		# Ganti arah sambil berjalan tanpa mengulang langkah dari awal
		sprite.frame = frame_tadi % sprite.sprite_frames.get_frame_count(nama)


func _buat_bayangan() -> void:
	var induk: Node = perot.get_parent()
	if induk == null:
		return
	var bayangan := Sprite2D.new()
	bayangan.texture = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	bayangan.offset = sprite.offset
	bayangan.material = _bahan_siluet
	bayangan.modulate = Color(1, 1, 1, ALPHA_BAYANGAN)
	induk.add_child(bayangan)
	induk.move_child(bayangan, perot.get_index())
	bayangan.global_position = perot.global_position
	var tween: Tween = bayangan.create_tween()
	tween.tween_property(bayangan, "modulate:a", 0.0, LAMA_BAYANGAN)
	tween.tween_callback(bayangan.queue_free)
