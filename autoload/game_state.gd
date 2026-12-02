extends Node
## Data permanen yang dibawa dari run ke run dan nanti disimpan ke disk:
## kelopak mawar, upgrade Kaca Benggala, penanda cerita, dan jumlah run.
##
## Simpan dan muat dikerjakan di Fase 8. Untuk sekarang yang ada hanya bentuk
## datanya dan nomor versinya, supaya data lama bisa dimigrasi kelak.

const VERSI_DATA: int = 1
const PATH_SIMPANAN: String = "user://simpanan.json"

var data: Dictionary = {}


func _ready() -> void:
	reset()


## Kembalikan data permanen ke kondisi permainan baru.
func reset() -> void:
	data = {
		"versi": VERSI_DATA,
		"jumlah_run": 0,
		"kelopak_mawar": 0,
		"upgrade": {},
		"penanda_cerita": {},
	}
