extends GutTest
## Tes tampilan: sprite Perot 8 arah dan ubin ruangan. Hanya membaca keadaan,
## jadi tidak boleh mengubah logika gerak.

const TampilanPerot: GDScript = preload("res://scenes/perot/tampilan_perot.gd")
const ADEGAN_PEROT: PackedScene = preload("res://scenes/perot/perot.tscn")
const ARAH: Array[String] = ["bawah", "bawah_kanan", "kanan", "atas_kanan", "atas", "atas_kiri", "kiri", "bawah_kiri"]


func _frames() -> SpriteFrames:
	var meta: Dictionary = TampilanPerot.baca_meta(TampilanPerot.PATH_META)
	return TampilanPerot.buat_sprite_frames(load(TampilanPerot.PATH_LEMBAR) as Texture2D, meta)


func test_sprite_frames_punya_delapan_arah_untuk_setiap_animasi() -> void:
	var frames: SpriteFrames = _frames()
	assert_eq(frames.get_animation_names().size(), 24, "8 arah x (diam, jalan, dash)")
	for arah: String in ARAH:
		assert_eq(frames.get_frame_count(StringName("diam_" + arah)), 1)
		assert_eq(frames.get_frame_count(StringName("jalan_" + arah)), 4)
		assert_eq(frames.get_frame_count(StringName("dash_" + arah)), 1)


func test_potongan_frame_sesuai_baris_dan_kolom_lembar() -> void:
	var frames: SpriteFrames = _frames()
	var kiri := frames.get_frame_texture(&"jalan_kiri", 0) as AtlasTexture
	assert_eq(kiri.region, Rect2(32, 6 * 32, 32, 32), "jalan_kiri frame pertama: kolom 1, baris 6")
	var dash := frames.get_frame_texture(&"dash_bawah", 0) as AtlasTexture
	assert_eq(dash.region, Rect2(5 * 32, 0, 32, 32), "dash_bawah: kolom 5, baris 0")


func test_animasi_mengikuti_gerak_dan_dash() -> void:
	var dunia := Node2D.new()
	add_child_autofree(dunia)
	var perot := ADEGAN_PEROT.instantiate() as Perot
	perot.pakai_input_tes = true
	dunia.add_child(perot)
	var tampilan: Node2D = perot.get_node("Tampilan") as Node2D
	await wait_physics_frames(2)
	assert_eq(tampilan.call("nama_animasi"), &"diam_bawah", "awalnya diam menghadap kamera")
	perot.arah_input_tes = Vector2.LEFT
	await wait_physics_frames(10)
	assert_eq(tampilan.call("nama_animasi"), &"jalan_kiri")
	perot.dash_tes = true
	await wait_physics_frames(2)
	assert_eq(tampilan.call("nama_animasi"), &"dash_kiri")
	perot.arah_input_tes = Vector2.ZERO
	await wait_physics_frames(30)
	assert_eq(tampilan.call("nama_animasi"), &"diam_kiri", "diam tetap menghadap arah terakhir")


func test_bayangan_pucat_muncul_saat_dash_lalu_hilang() -> void:
	var dunia := Node2D.new()
	add_child_autofree(dunia)
	var perot := ADEGAN_PEROT.instantiate() as Perot
	perot.pakai_input_tes = true
	dunia.add_child(perot)
	await wait_physics_frames(2)
	perot.arah_input_tes = Vector2.RIGHT
	perot.dash_tes = true
	await wait_physics_frames(6)
	assert_gt(_jumlah_bayangan(dunia), 0, "ada bayangan pucat selama dash")
	perot.arah_input_tes = Vector2.ZERO
	await wait_seconds(0.6)
	assert_eq(_jumlah_bayangan(dunia), 0, "bayangan memudar lalu dihapus")


func _jumlah_bayangan(dunia: Node) -> int:
	var jumlah: int = 0
	for anak: Node in dunia.get_children():
		if anak is Sprite2D:
			jumlah += 1
	return jumlah


func test_ubin_menutup_seluruh_denah() -> void:
	var denah := DenahRuangan.dari_file("res://data/ruangan/ruang_uji.txt")
	var ubin := UbinRuangan.new()
	var lantai: TileMapLayer = autofree(ubin.lapisan_lantai(denah)) as TileMapLayer
	assert_eq(lantai.get_used_cells().size(), denah.lebar * denah.tinggi)
	var benda: TileMapLayer = autofree(ubin.lapisan_benda(denah)) as TileMapLayer
	var jumlah_batu: int = 0
	for b: String in denah.baris:
		jumlah_batu += b.count("o")
	assert_eq(benda.get_used_cells().size(), jumlah_batu, "satu batu untuk setiap 'o'")


func test_dinding_menampilkan_sisi_anyaman_hanya_kalau_di_bawahnya_kosong() -> void:
	var denah := DenahRuangan.dari_teks("#####\n#P..#\n#####\n#####")
	assert_eq(UbinRuangan.nama_lantai(denah, Vector2i(2, 0)), "gedhek", "di bawahnya lantai")
	assert_eq(UbinRuangan.nama_lantai(denah, Vector2i(2, 2)), "atap_dinding", "di bawahnya masih dinding")
