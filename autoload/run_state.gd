extends Node
## Data satu run (satu malam ritual). Semuanya direset saat run baru dimulai.
##
## Aturan dari GDD: saat Perot tumbang, kelopak mawar tetap dibawa pulang,
## sedangkan koin hilang. Pemindahan kelopak ke GameState dikerjakan di Fase 5.

var sedang_berjalan: bool = false
var nyawa: int = 0
var nyawa_maks: int = 0
var koin: int = 0
var kelopak_mawar: int = 0
var berkah: Array[StringName] = []
var penyebab_tumbang: StringName = &""


## Mulai malam baru. Nyawa awal datang dari Resource tuning, bukan angka di sini.
func mulai_run(nyawa_awal: int) -> void:
	sedang_berjalan = true
	nyawa_maks = nyawa_awal
	nyawa = nyawa_awal
	koin = 0
	kelopak_mawar = 0
	berkah.clear()
	penyebab_tumbang = &""


## Akhiri run. `penyebab` diisi kalau Perot tumbang, dipakai Pak Ronda di pendopo.
func akhiri_run(penyebab: StringName = &"") -> void:
	sedang_berjalan = false
	penyebab_tumbang = penyebab
