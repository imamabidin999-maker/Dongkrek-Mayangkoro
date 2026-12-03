extends Node
## Bus sinyal global.
##
## Sistem yang tidak saling kenal berkomunikasi lewat sini. Contohnya, HUD
## mendengar Perot tumbang tanpa perlu tahu letak node Perot. Sinyal ketukan
## musik tidak ada di sini, tapi di Conductor.
##
## Tambahkan sinyal baru hanya kalau memang dipakai lintas sistem.

@warning_ignore("unused_signal")
signal run_dimulai

@warning_ignore("unused_signal")
signal run_berakhir(menang: bool)

@warning_ignore("unused_signal")
signal perot_tumbang(penyebab: StringName)

## Pengaturan perangkat berubah, misalnya penanda ketukan dimatikan atau kalibrasi
## selesai. Nilainya dibaca dari GameState.
@warning_ignore("unused_signal")
signal pengaturan_berubah
