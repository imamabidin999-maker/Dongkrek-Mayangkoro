extends Node
## Data permanen yang dibawa dari run ke run dan nanti disimpan ke disk:
## kelopak mawar, upgrade Kaca Benggala, penanda cerita, dan jumlah run.
##
## Simpan dan muat data permanen dikerjakan di Fase 8. Untuk sekarang yang ada
## hanya bentuk datanya dan nomor versinya, supaya data lama bisa dimigrasi kelak.
##
## Pengaturan perangkat (offset kalibrasi dan penanda ketukan) disimpan terpisah
## di user://pengaturan.cfg, karena milik komputer ini, bukan milik simpanan.
##
## GameState juga yang menutup game, lewat keluar_game(). Menutup jendela sampai ke
## sini karena application/config/auto_accept_quit dimatikan di project.godot.

const VERSI_DATA: int = 1
const PATH_SIMPANAN: String = "user://simpanan.json"
## Bahasa saat game dibuka, apa pun locale sistem operasinya.
## Pilihan bahasa dari pemain menggantikan ini di Fase 11.
const BAHASA_BAWAAN: String = "id"
const PATH_PENGATURAN: String = "user://pengaturan.cfg"
## Jeda sebelum game benar-benar ditutup (detik), supaya benang audio sempat membuang
## lagu dan bunyi yang baru dihentikan.
const JEDA_KELUAR: float = 0.1

var data: Dictionary = {}

## File pengaturan yang dipakai. Tes menggantinya supaya pengaturan pemain tidak tertimpa.
var path_pengaturan: String = PATH_PENGATURAN
## Selisih kebiasaan pemain terhadap ketukan, dalam detik, hasil layar kalibrasi.
## Positif berarti pemain cenderung menekan sesudah ketukan terdengar.
var offset_kalibrasi: float = 0.0
## Kunang-kunang penanda ketukan ditampilkan atau tidak.
var penanda_ketukan: bool = true

var _sedang_keluar: bool = false


func _ready() -> void:
	TranslationServer.set_locale(BAHASA_BAWAAN)
	reset()
	muat_pengaturan()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		# Ditunda, karena notifikasi ini disebar ke seluruh pohon node. Melepas scene
		# di tengah penyebaran itu membuat Godot crash.
		keluar_game.call_deferred()


## Tutup game dengan rapi. Kalau kelak game ditutup dari kode, misalnya dari menu,
## panggil ini, jangan langsung get_tree().quit().
##
## Scene dilepas dan lagu dihentikan dulu, lalu game menunggu sebentar. Kalau langsung
## keluar, server audio masih memegang lagu yang baru berhenti, dan Godot melapor
## "resources still in use at exit".
func keluar_game(kode: int = 0) -> void:
	if _sedang_keluar:
		return
	_sedang_keluar = true
	Conductor.berhenti()
	get_tree().unload_current_scene()
	# Abaikan skala waktu, supaya tetap keluar meski game sedang diperlambat atau dijeda.
	await get_tree().create_timer(JEDA_KELUAR, true, false, true).timeout
	get_tree().quit(kode)


## Kembalikan data permanen ke kondisi permainan baru.
func reset() -> void:
	data = {
		"versi": VERSI_DATA,
		"jumlah_run": 0,
		"kelopak_mawar": 0,
		"upgrade": {},
		"penanda_cerita": {},
	}


func atur_offset_kalibrasi(nilai: float) -> void:
	offset_kalibrasi = nilai
	Events.pengaturan_berubah.emit()


func atur_penanda_ketukan(nyala: bool) -> void:
	penanda_ketukan = nyala
	Events.pengaturan_berubah.emit()


## Baca pengaturan dari disk. Nilai yang tidak ada atau rusak diganti nilai bawaan.
func muat_pengaturan() -> void:
	offset_kalibrasi = 0.0
	penanda_ketukan = true
	var cfg := ConfigFile.new()
	if cfg.load(path_pengaturan) != OK:
		return
	var offset: Variant = cfg.get_value("ritme", "offset_kalibrasi", 0.0)
	if (offset is float or offset is int) and is_finite(float(offset)):
		offset_kalibrasi = float(offset)
	var penanda: Variant = cfg.get_value("ritme", "penanda_ketukan", true)
	if penanda is bool:
		penanda_ketukan = penanda


func simpan_pengaturan() -> Error:
	var cfg := ConfigFile.new()
	cfg.set_value("ritme", "offset_kalibrasi", offset_kalibrasi)
	cfg.set_value("ritme", "penanda_ketukan", penanda_ketukan)
	return cfg.save(path_pengaturan)
