extends GutTest
## Tes integrasi gerak Perot dengan fisika Godot sungguhan.
##
## Input disuntikkan lewat pakai_input_tes, dan waktu maju per frame fisika
## (1/60 detik). Tuning memakai nilai bawaan TuningGerak (titik awal roadmap).

const ADEGAN_PEROT: PackedScene = preload("res://scenes/perot/perot.tscn")
const ADEGAN_RUANG: PackedScene = preload("res://scenes/ruang_uji/ruang_uji.tscn")
const PATH_DENAH: String = "res://data/ruangan/ruang_uji.txt"
const JARI_JARI_KAKI: float = 5.0

var dunia: Node2D
var perot: Perot


func before_each() -> void:
	dunia = Node2D.new()
	add_child_autofree(dunia)
	perot = ADEGAN_PEROT.instantiate() as Perot
	perot.tuning = TuningGerak.new()
	perot.pakai_input_tes = true
	dunia.add_child(perot)
	perot.global_position = Vector2(500, 500)


func _dinding(persegi: Rect2) -> void:
	var badan := StaticBody2D.new()
	var bentuk := CollisionShape2D.new()
	var kotak := RectangleShape2D.new()
	kotak.size = persegi.size
	bentuk.shape = kotak
	bentuk.position = persegi.get_center()
	badan.add_child(bentuk)
	dunia.add_child(badan)


func _dash(p: Perot, arah: Vector2) -> void:
	p.arah_input_tes = arah
	p.dash_tes = true
	await wait_physics_frames(1)
	p.arah_input_tes = Vector2.ZERO


func test_dash_di_tempat_terbuka_menempuh_80_piksel() -> void:
	await wait_physics_frames(2)
	var awal: Vector2 = perot.global_position
	await _dash(perot, Vector2.RIGHT)
	await wait_physics_frames(20)
	assert_almost_eq(perot.global_position.x - awal.x, perot.tuning.dash_jarak, 0.5)
	assert_almost_eq(perot.global_position.y, awal.y, 0.01, "tidak melenceng ke atas atau bawah")


func test_dash_ke_dinding_tipis_berhenti_di_depannya() -> void:
	_dinding(Rect2(540, 400, 16, 200))
	await wait_physics_frames(2)
	await _dash(perot, Vector2.RIGHT)
	await wait_physics_frames(20)
	assert_lt(perot.global_position.x, 540.0 - JARI_JARI_KAKI + 0.1, "tidak menembus dinding setebal satu ubin")
	assert_almost_eq(perot.global_position.x, 540.0 - JARI_JARI_KAKI, 0.5, "menempel di depan dinding")


func test_dash_beruntun_ke_pojok_tidak_menembus() -> void:
	_dinding(Rect2(540, 400, 16, 200))
	_dinding(Rect2(400, 540, 156, 16))
	await wait_physics_frames(2)
	await _dash(perot, Vector2(1, 1))
	await wait_physics_frames(9)
	await _dash(perot, Vector2(1, 1))
	await wait_physics_frames(20)
	assert_lt(perot.global_position.x, 540.0 - JARI_JARI_KAKI + 0.1, "tidak menembus dinding kanan")
	assert_lt(perot.global_position.y, 540.0 - JARI_JARI_KAKI + 0.1, "tidak menembus dinding bawah")


func test_kebal_saat_dash_lalu_hilang() -> void:
	await wait_physics_frames(2)
	assert_false(perot.kebal())
	await _dash(perot, Vector2.LEFT)
	assert_true(perot.kebal(), "kebal begitu dash dimulai")
	await wait_physics_frames(20)
	assert_false(perot.kebal(), "kebal habis setelah 0,2 detik")


func test_jalan_diagonal_tidak_lebih_cepat() -> void:
	perot.arah_input_tes = Vector2(1, 1).normalized()
	await wait_physics_frames(30)
	assert_almost_eq(perot.velocity.length(), perot.tuning.kecepatan, 0.5)


func test_berhenti_tanpa_meluncur_setelah_dash() -> void:
	await wait_physics_frames(2)
	await _dash(perot, Vector2.DOWN)
	await wait_physics_frames(15)
	var posisi: Vector2 = perot.global_position
	await wait_physics_frames(10)
	assert_eq(perot.global_position, posisi, "tanpa input, Perot diam setelah dash")


func test_ruang_uji_menempatkan_perot_dan_membangun_dinding() -> void:
	var ruang: Node2D = ADEGAN_RUANG.instantiate() as Node2D
	var p: Perot = ruang.get_node("Perot") as Perot
	p.pakai_input_tes = true
	add_child_autofree(ruang)
	var d := DenahRuangan.dari_file(PATH_DENAH)
	assert_eq(p.global_position, d.pusat_sel(d.posisi_awal))
	assert_eq(ruang.get_node("Dinding").get_child_count(), d.persegi_padat().size())
	assert_eq(p.kamera.limit_left, 0)
	assert_eq(p.kamera.limit_top, 0)
	assert_eq(p.kamera.limit_right, d.ukuran_piksel().x)
	assert_eq(p.kamera.limit_bottom, d.ukuran_piksel().y)


func test_perot_tidak_bisa_keluar_ruangan_walau_dash_terus() -> void:
	var ruang: Node2D = ADEGAN_RUANG.instantiate() as Node2D
	var p: Perot = ruang.get_node("Perot") as Perot
	p.pakai_input_tes = true
	add_child_autofree(ruang)
	p.global_position = Vector2(24, 168)
	await wait_physics_frames(2)
	for i: int in range(6):
		await _dash(p, Vector2.LEFT)
		await wait_physics_frames(12)
	assert_gt(p.global_position.x, 16.0 + JARI_JARI_KAKI - 0.1, "tetap di dalam dinding kiri")


func test_kamera_mengikuti_tapi_tidak_melewati_tepi_ruangan() -> void:
	var ruang: Node2D = ADEGAN_RUANG.instantiate() as Node2D
	var p: Perot = ruang.get_node("Perot") as Perot
	p.pakai_input_tes = true
	add_child_autofree(ruang)
	# Perot dari before_each juga punya kamera, jadi kamera ruang uji dijadikan yang aktif.
	p.kamera.make_current()
	await wait_physics_frames(5)
	var pusat_awal: Vector2 = p.kamera.get_screen_center_position()
	var lebar_ruang: float = DenahRuangan.dari_file(PATH_DENAH).ukuran_piksel().x
	var tujuan_x: float = minf(700.0, lebar_ruang - 320.0)
	p.global_position = Vector2(700, pusat_awal.y)
	await wait_physics_frames(3)
	var pusat_sebentar: Vector2 = p.kamera.get_screen_center_position()
	assert_gt(pusat_sebentar.x, pusat_awal.x + 1.0, "kamera mulai menyusul")
	assert_lt(pusat_sebentar.x, tujuan_x - 1.0, "kamera menyusul pelan, tidak langsung melompat")
	await wait_physics_frames(90)
	var pusat: Vector2 = p.kamera.get_screen_center_position()
	assert_almost_eq(pusat.x, tujuan_x, 2.0, "kamera akhirnya sampai di Perot")
	p.global_position = Vector2(lebar_ruang - 30.0, pusat_awal.y)
	await wait_physics_frames(120)
	assert_lte(p.kamera.get_screen_center_position().x, lebar_ruang - 320.0 + 0.5,
		"kamera berhenti di tepi kanan ruangan")


func test_arah_hadap_tidak_berbalik_selama_dash() -> void:
	await wait_physics_frames(2)
	await _dash(perot, Vector2.RIGHT)
	perot.arah_input_tes = Vector2.LEFT
	await wait_physics_frames(4)
	assert_true(perot.sedang_dash(), "masih dash")
	assert_eq(perot.arah_hadap, Vector2.RIGHT, "tetap menghadap arah dash walau tombol kiri ditekan")
	perot.arah_input_tes = Vector2.ZERO


func test_dash_tanpa_input_setelah_jalan_diagonal_tetap_diagonal() -> void:
	await wait_physics_frames(2)
	perot.arah_input_tes = Vector2(1, 1).normalized()
	await wait_physics_frames(10)
	perot.arah_input_tes = Vector2.RIGHT
	await wait_physics_frames(2)
	perot.arah_input_tes = Vector2.ZERO
	await wait_physics_frames(10)
	var awal: Vector2 = perot.global_position
	perot.dash_tes = true
	await wait_physics_frames(20)
	var geser: Vector2 = perot.global_position - awal
	assert_almost_eq(geser.x, geser.y, 1.0, "dash ke arah diagonal terakhir")
	assert_gt(geser.y, 40.0)


func test_dash_menyerempet_sudut_tidak_berhenti_mendadak() -> void:
	# Kaki Perot (jari-jari 5) di y=500, sudut kiri atas balok di (520, 504): beririsan 1 piksel.
	# Dash sedikit menurun (10 derajat) dulu tertahan setelah sekitar 15 piksel.
	_dinding(Rect2(520, 504, 40, 40))
	await wait_physics_frames(2)
	var awal: Vector2 = perot.global_position
	await _dash(perot, Vector2.RIGHT.rotated(deg_to_rad(10.0)))
	await wait_physics_frames(20)
	assert_gt(perot.global_position.distance_to(awal), 70.0, "dash meluncur melewati sudut, tidak tertahan")
	assert_lt(perot.global_position.y, 504.0 + 0.1, "tetap di atas balok, tidak menembus")


func test_dash_beruntun_dari_antrean_memancarkan_sinyal_selesai_dan_mulai() -> void:
	watch_signals(perot)
	await wait_physics_frames(2)
	await _dash(perot, Vector2.RIGHT)
	await wait_physics_frames(5)
	perot.dash_tes = true
	await wait_physics_frames(30)
	assert_signal_emit_count(perot, "dash_dimulai", 2)
	assert_signal_emit_count(perot, "dash_selesai", 2)


func test_dash_menurun_ke_balok_tidak_berhenti_mati_dan_tidak_menembus() -> void:
	# Menurun 15 derajat ke dekat sudut balok. Dengan aturan bawaan Godot, dash ini
	# berhenti mati setelah sekitar 15 piksel.
	var balok := Rect2(520, 504, 40, 40)
	_dinding(balok)
	await wait_physics_frames(2)
	var awal: Vector2 = perot.global_position
	await _dash(perot, Vector2.RIGHT.rotated(deg_to_rad(15.0)))
	await wait_physics_frames(20)
	var p: Vector2 = perot.global_position
	assert_gt(p.distance_to(awal), 20.0, "dash tetap bergerak setelah menyentuh balok")
	var titik_terdekat := Vector2(clampf(p.x, balok.position.x, balok.end.x), clampf(p.y, balok.position.y, balok.end.y))
	assert_gt(p.distance_to(titik_terdekat), JARI_JARI_KAKI - 0.1, "kaki Perot tidak masuk ke dalam balok")


func test_kamera_melihat_ke_depan_saat_berjalan() -> void:
	perot.kamera.make_current()
	await wait_physics_frames(5)
	perot.arah_input_tes = Vector2.RIGHT
	await wait_physics_frames(90)
	var depan: float = perot.kamera.get_screen_center_position().x - perot.global_position.x
	assert_gt(depan, 8.0, "kamera berada di depan Perot, ke arah ia berjalan")
	perot.arah_input_tes = Vector2.ZERO


func test_kamera_kembali_ke_tengah_saat_perot_diam() -> void:
	perot.kamera.make_current()
	perot.arah_input_tes = Vector2.DOWN
	await wait_physics_frames(60)
	perot.arah_input_tes = Vector2.ZERO
	await wait_physics_frames(150)
	var selisih: Vector2 = perot.kamera.get_screen_center_position() - perot.global_position
	assert_lt(selisih.length(), 1.5, "kamera kembali ke tengah setelah Perot berhenti")
