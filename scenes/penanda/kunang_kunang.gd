class_name KunangKunang
extends Node2D
## Penanda ketukan: kunang-kunang yang terbang di dekat Perot dan berdenyut
## mengikuti kendang.
##
## Terangnya dihitung setiap frame dari posisi lagu di Conductor, bukan dari sinyal
## ketukan, jadi denyutnya tidak telat satu frame. Pola kuat-lemahnya dibaca dari
## data lagu (denyut di .json lagu), lamanya memudar dari data/tuning/ritme.tres.
## Bisa dimatikan lewat pengaturan penanda ketukan, dan tersembunyi saat tidak ada lagu.
##
## Badannya lembar sprite 4 frame dari tools/art (docs/ARAH-SENI.md): frame 0 yang
## paling besar dipakai tepat di ketukan kuat, lalu mengecil saat meredup. Cahayanya
## PointLight2D yang melebar dan menguat bersama denyut, seperti di mockup kampung.

## Banyaknya frame di lembar sprite kunang-kunang.
const JUMLAH_FRAME: int = 4

## Tinggi ayunan naik turun, dalam piksel. Satu ayunan penuh setiap satu birama.
@export var ayun: float = 1.0

## Terang saat ini, dari denyut_redup (di sela ketukan) sampai 1 (tepat di ketukan kuat).
var denyut: float = 0.0

var _posisi_dasar: Vector2

@onready var badan: Sprite2D = $Badan
@onready var cahaya: PointLight2D = $Cahaya


func _ready() -> void:
	_posisi_dasar = position
	Events.pengaturan_berubah.connect(_perbarui_tampil)
	Conductor.lagu_berganti.connect(_saat_lagu_berganti)
	_perbarui_tampil()


func _process(_delta: float) -> void:
	if not visible:
		return
	var tuning: TuningRitme = Conductor.tuning
	var ketukan: float = Conductor.ketukan_sekarang()
	denyut = hitung_denyut(ketukan, Conductor.lagu, tuning)
	var kuat: float = kuat_denyut(denyut, tuning)
	badan.frame = frame_untuk(kuat)
	cahaya.energy = tuning.cahaya_energi * denyut
	cahaya.texture_scale = tuning.cahaya_jari * (1.0 + tuning.denyut_skala * kuat) / (cahaya.texture.get_width() * 0.5)
	position = _posisi_dasar + Vector2(0.0, -ayun * sin(ketukan * PI * 0.5))


## Terang kunang-kunang pada posisi `ketukan` (pecahan, sejak ketukan pertama lagu).
## Menyala sesuai kekuatan ketukan itu, lalu meredup selama denyut_lama ketukan.
static func hitung_denyut(ketukan: float, lagu: DataLagu, tuning: TuningRitme) -> float:
	if lagu == null or ketukan < 0.0:
		return tuning.denyut_redup
	var n: int = floori(ketukan)
	var turun: float = clampf(1.0 - (ketukan - n) / tuning.denyut_lama, 0.0, 1.0)
	return lerpf(tuning.denyut_redup, 1.0, lagu.kekuatan_denyut(n) * turun * turun)


## Seberapa jauh `d` dari redup ke puncak: 0 saat redup, 1 tepat di ketukan kuat.
static func kuat_denyut(d: float, tuning: TuningRitme) -> float:
	return clampf(inverse_lerp(tuning.denyut_redup, 1.0, d), 0.0, 1.0)


## Frame badan untuk kekuatan denyut `kuat` (0..1). Frame 0 paling besar, untuk
## puncak ketukan kuat. Ketukan lemah memuncak di frame yang lebih kecil.
static func frame_untuk(kuat: float) -> int:
	return clampi(roundi((1.0 - kuat) * (JUMLAH_FRAME - 1)), 0, JUMLAH_FRAME - 1)


func _perbarui_tampil() -> void:
	visible = GameState.penanda_ketukan and Conductor.sedang_main()


func _saat_lagu_berganti(_lagu: DataLagu) -> void:
	_perbarui_tampil()
