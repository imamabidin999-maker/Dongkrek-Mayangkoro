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
var _arah: ArahHadap = ArahHadap.new()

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
	# Selama dash, arah hadap dikunci ke arah dash walau tombol arah lain ditekan.
	if not dash.sedang_dash():
		arah_hadap = _arah.perbarui(arah_input, delta, tuning.waktu_tahan_diagonal)
	if tekan_dash:
		var arah_dash: Vector2 = arah_hadap if arah_input.is_zero_approx() else arah_input
		if dash.minta(arah_dash):
			_mulai_dash()
	if dash.sedang_dash():
		velocity = dash.kecepatan(delta)
		_koreksi_sudut(velocity * delta)
	else:
		velocity = GerakJalan.hitung(velocity, arah_input, delta, tuning)
	move_and_slide()
	var tadi_dash: bool = dash.sedang_dash()
	var dari_antrean: bool = dash.perbarui(delta, arah_input)
	if tadi_dash and (dari_antrean or not dash.sedang_dash()):
		dash_selesai.emit()
	if dari_antrean:
		_mulai_dash()
	elif tadi_dash and not dash.sedang_dash():
		# Selesai dash langsung kembali ke kecepatan jalan, tanpa meluncur.
		velocity = arah_input.limit_length(1.0) * tuning.kecepatan


## Kalau gerak dash satu langkah ini akan menabrak, coba geser sedikit ke samping
## (paling jauh dash_koreksi_sudut piksel) supaya Perot meluncur melewati sudut.
## Dinding yang ditabrak hampir tegak lurus tetap menghentikan dash, karena tidak
## ada geseran kecil yang membuat jalannya bebas.
func _koreksi_sudut(gerak: Vector2) -> void:
	if gerak.is_zero_approx() or not test_move(global_transform, gerak):
		return
	var samping: Vector2 = gerak.orthogonal().normalized()
	for jarak: int in range(1, int(tuning.dash_koreksi_sudut) + 1):
		for tanda: float in [1.0, -1.0]:
			var geser: Vector2 = samping * float(jarak) * tanda
			if not test_move(global_transform, geser) and not test_move(global_transform.translated(geser), gerak):
				global_position += geser
				return


func _mulai_dash() -> void:
	arah_hadap = dash.arah
	_arah.atur(dash.arah)
	dash_dimulai.emit(dash.arah)
