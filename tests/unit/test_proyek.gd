extends GutTest
## Memastikan pengaturan dasar proyek sesuai Fase 0 di docs/ROADMAP.md.

const AKSI_WAJIB: Array[StringName] = [
	&"gerak_kiri", &"gerak_kanan", &"gerak_atas", &"gerak_bawah",
	&"dash", &"dung", &"krek", &"interaksi", &"buka_buku", &"jeda",
]
const AUTOLOAD_WAJIB: Array[String] = ["Events", "GameState", "RunState", "Conductor"]


func test_resolusi_dasar_640x360() -> void:
	assert_eq(ProjectSettings.get_setting("display/window/size/viewport_width"), 640)
	assert_eq(ProjectSettings.get_setting("display/window/size/viewport_height"), 360)


func test_skala_integer_dan_filter_nearest() -> void:
	assert_eq(ProjectSettings.get_setting("display/window/stretch/mode"), "viewport")
	assert_eq(ProjectSettings.get_setting("display/window/stretch/scale_mode"), "integer")
	assert_eq(ProjectSettings.get_setting("rendering/textures/canvas_textures/default_texture_filter"), 0,
		"0 berarti Nearest")


func test_60_fps() -> void:
	assert_eq(ProjectSettings.get_setting("application/run/max_fps"), 60)
	assert_eq(Engine.physics_ticks_per_second, 60)


func test_semua_autoload_terpasang() -> void:
	for nama: String in AUTOLOAD_WAJIB:
		assert_true(get_tree().root.has_node(nama), "autoload %s ada di scene tree" % nama)


func test_input_map_lengkap_untuk_keyboard_dan_gamepad() -> void:
	for aksi: StringName in AKSI_WAJIB:
		assert_true(InputMap.has_action(aksi), "aksi %s terdaftar" % aksi)
		if not InputMap.has_action(aksi):
			continue
		var ada_keyboard := false
		var ada_gamepad := false
		for e: InputEvent in InputMap.action_get_events(aksi):
			if e is InputEventKey or e is InputEventMouseButton:
				ada_keyboard = true
			if e is InputEventJoypadButton or e is InputEventJoypadMotion:
				ada_gamepad = true
		assert_true(ada_keyboard, "%s punya tombol keyboard atau mouse" % aksi)
		assert_true(ada_gamepad, "%s punya tombol gamepad" % aksi)


func test_tombol_keyboard_berlaku_untuk_nomor_perangkat_lama_dan_baru() -> void:
	# Godot 4.7 memberi keyboard nomor perangkat khusus, versi lama memakai 0.
	# Binding memakai "semua perangkat" (-1), jadi keduanya harus tetap cocok.
	for nomor: int in [0, 16]:
		var e := InputEventKey.new()
		e.device = nomor
		e.physical_keycode = KEY_A
		e.pressed = true
		assert_true(InputMap.event_is_action(e, &"gerak_kiri"), "tombol A dari perangkat %d" % nomor)


func test_teks_lewat_sistem_terjemahan() -> void:
	var locale_lama: String = TranslationServer.get_locale()
	TranslationServer.set_locale("id")
	assert_eq(tr("JUDUL_GAME"), "Dongkrek: Mayangkoro")
	assert_eq(tr("SUBJUDUL_FONDASI"), "Fondasi proyek siap")
	TranslationServer.set_locale(locale_lama)


func test_bahasa_bawaan_indonesia_apa_pun_locale_sistemnya() -> void:
	assert_eq(TranslationServer.get_locale(), "id",
		"game dibuka dalam bahasa Indonesia, pilihan bahasa lain menyusul di Fase 11")


func test_bus_audio_musik_dan_efek_terpasang() -> void:
	# Ditulis oleh tools/godot/atur_bus_audio.gd ke default_bus_layout.tres.
	for nama: StringName in [&"Musik", &"Efek"]:
		var i: int = AudioServer.get_bus_index(nama)
		assert_ne(i, -1, "bus %s ada" % nama)
		if i != -1:
			assert_eq(AudioServer.get_bus_send(i), &"Master", "bus %s dikirim ke Master" % nama)


func test_menutup_jendela_lewat_game_state() -> void:
	# Kalau Godot langsung keluar saat jendela ditutup, lagu yang sedang diputar
	# tertinggal di server audio. GameState.keluar_game() menghentikannya dulu.
	assert_false(ProjectSettings.get_setting("application/config/auto_accept_quit", true),
		"auto_accept_quit dimatikan supaya menutup jendela sampai ke GameState")
	assert_true(GameState.has_method("keluar_game"))
