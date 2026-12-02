extends SceneTree
## Menulis input map ke project.godot supaya formatnya pasti benar.
##
## Jalankan ulang kalau daftar aksi di bawah diubah:
##   godot --headless --path . -s res://tools/godot/atur_input.gd
##
## Tombol keyboard memakai kode fisik, jadi WASD tetap di posisinya walau tata
## letak keyboard berbeda. Gamepad memakai penamaan Xbox (A, B, X, Y).
## Ganti tombol oleh pemain dikerjakan di Fase 11.

const DEADZONE: float = 0.2


func _initialize() -> void:
	var daftar: Dictionary = {
		"gerak_kiri": [_kunci(KEY_A), _kunci(KEY_LEFT), _sumbu(JOY_AXIS_LEFT_X, -1.0), _joy(JOY_BUTTON_DPAD_LEFT)],
		"gerak_kanan": [_kunci(KEY_D), _kunci(KEY_RIGHT), _sumbu(JOY_AXIS_LEFT_X, 1.0), _joy(JOY_BUTTON_DPAD_RIGHT)],
		"gerak_atas": [_kunci(KEY_W), _kunci(KEY_UP), _sumbu(JOY_AXIS_LEFT_Y, -1.0), _joy(JOY_BUTTON_DPAD_UP)],
		"gerak_bawah": [_kunci(KEY_S), _kunci(KEY_DOWN), _sumbu(JOY_AXIS_LEFT_Y, 1.0), _joy(JOY_BUTTON_DPAD_DOWN)],
		"dash": [_kunci(KEY_SPACE), _kunci(KEY_SHIFT), _joy(JOY_BUTTON_A)],
		"krek": [_kunci(KEY_J), _mouse(MOUSE_BUTTON_LEFT), _joy(JOY_BUTTON_X)],
		"dung": [_kunci(KEY_K), _mouse(MOUSE_BUTTON_RIGHT), _joy(JOY_BUTTON_Y)],
		"interaksi": [_kunci(KEY_E), _joy(JOY_BUTTON_B)],
		"buka_buku": [_kunci(KEY_TAB), _joy(JOY_BUTTON_BACK)],
		"jeda": [_kunci(KEY_ESCAPE), _kunci(KEY_P), _joy(JOY_BUTTON_START)],
	}
	for nama: String in daftar:
		ProjectSettings.set_setting("input/" + nama, {"deadzone": DEADZONE, "events": daftar[nama]})
	var hasil: Error = ProjectSettings.save()
	if hasil == OK:
		print("Input map tersimpan: ", daftar.size(), " aksi")
	else:
		push_error("Gagal menyimpan project.godot: " + error_string(hasil))
	quit(hasil)


func _kunci(kode: Key) -> InputEventKey:
	var e := InputEventKey.new()
	e.device = -1  # semua perangkat, supaya tidak bergantung pada nomor perangkat versi Godot tertentu
	e.physical_keycode = kode
	return e


func _joy(tombol: JoyButton) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new()
	e.device = -1
	e.button_index = tombol
	return e


func _sumbu(sumbu: JoyAxis, arah: float) -> InputEventJoypadMotion:
	var e := InputEventJoypadMotion.new()
	e.device = -1
	e.axis = sumbu
	e.axis_value = arah
	return e


func _mouse(tombol: MouseButton) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.device = -1
	e.button_index = tombol
	return e
