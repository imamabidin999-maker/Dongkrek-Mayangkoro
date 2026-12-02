extends Node
## Penjaga ketukan musik.
##
## Diisi di Fase 2: memutar musik, menghitung posisi lagu dari posisi playback
## ditambah koreksi latensi audio, lalu memancarkan sinyal ketukan dan birama.
## Tempo dan panjang loop dibaca dari file .json di sebelah setiap lagu
## (lihat assets/audio/musik/). Fase 0 hanya menyiapkan tempatnya.

@warning_ignore("unused_signal")
signal ketukan(nomor: int)

@warning_ignore("unused_signal")
signal birama(nomor: int)
