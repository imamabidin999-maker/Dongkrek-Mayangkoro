class_name Perot
extends CharacterBody2D
## Roro Perot: gerak 8 arah dengan akselerasi singkat, dash yang membuat kebal,
## dan kamera yang mengikuti dengan halus. Semua angka datang dari tuning
## (data/tuning/gerak_perot.tres), bukan dari kode ini.

signal dash_dimulai(arah: Vector2)
signal dash_selesai

@export var tuning: TuningGerak

var dash: PengaturDash
## Arah hadap terakhir (vektor satuan). Dipakai tampilan, dan jadi arah dash saat diam.
var arah_hadap: Vector2 = Vector2.DOWN

## Untuk tes: kalau true, input dibaca dari dua variabel di bawah, bukan dari tombol.
var pakai_input_tes: bool = false
var arah_input_tes: Vector2 = Vector2.ZERO
## Tekanan tombol dash sekali pakai untuk tes. Langsung kembali false setelah dibaca.
var dash_tes: bool = false

@onready var kamera: Camera2D = $Kamera


func _enter_tree() -> void:
	# Dibuat di sini, bukan di _ready, karena _ready anak-anak (misalnya Tampilan)
	# berjalan lebih dulu dan sudah perlu bertanya keadaan dash.
	if tuning == null:
		tuning = TuningGerak.new()
	if dash == null:
		dash = PengaturDash.new(tuning)


func _ready() -> void:
	kamera.position_smoothing_speed = tuning.kamera_kehalusan


func _physics_process(delta: float) -> void:
	var arah_input: Vector2
	var tekan_dash: bool
	if pakai_input_tes:
		arah_input = arah_input_tes
		tekan_dash = dash_tes
		dash_tes = false
	else:
		arah_input = Input.get_vector(&"gerak_kiri", &"gerak_kanan", &"gerak_atas", &"gerak_bawah")
		tekan_dash = Input.is_action_just_pressed(&"dash")
	_langkah(delta, arah_input, tekan_dash)


func kebal() -> bool:
	return dash.kebal()


func sedang_dash() -> bool:
	return dash.sedang_dash()


## Kamera tidak keluar dari batas ini (dalam piksel dunia).
func atur_batas_kamera(batas: Rect2i) -> void:
	kamera.limit_left = batas.position.x
	kamera.limit_top = batas.position.y
	kamera.limit_right = batas.end.x
	kamera.limit_bottom = batas.end.y
	kamera.reset_smoothing()


func _langkah(delta: float, arah_input: Vector2, tekan_dash: bool) -> void:
	if not arah_input.is_zero_approx():
		arah_hadap = arah_input.normalized()
	if tekan_dash:
		var arah_dash: Vector2 = arah_hadap if arah_input.is_zero_approx() else arah_input
		if dash.minta(arah_dash):
			_mulai_dash()
	if dash.sedang_dash():
		velocity = dash.kecepatan()
	else:
		velocity = GerakJalan.hitung(velocity, arah_input, delta, tuning)
	move_and_slide()
	var tadi_dash: bool = dash.sedang_dash()
	if dash.perbarui(delta):
		_mulai_dash()
	elif tadi_dash and not dash.sedang_dash():
		# Selesai dash langsung kembali ke kecepatan jalan, tanpa meluncur.
		velocity = arah_input.limit_length(1.0) * tuning.kecepatan
		dash_selesai.emit()


func _mulai_dash() -> void:
	arah_hadap = dash.arah
	dash_dimulai.emit(dash.arah)
