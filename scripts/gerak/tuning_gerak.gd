class_name TuningGerak
extends Resource
## Semua angka gerak Perot di satu tempat.
##
## Nilai bawaannya titik awal dari docs/ROADMAP.md Fase 1 dan akan disetel saat
## playtest. Ubah lewat data/tuning/gerak_perot.tres, bukan lewat kode.

@export_group("Jalan")
## Kecepatan jalan maksimal, dalam piksel per detik.
@export var kecepatan: float = 180.0
## Waktu dari diam sampai kecepatan penuh, dalam detik.
@export var waktu_capai_kecepatan: float = 0.08
## Waktu dari kecepatan penuh sampai berhenti, dalam detik.
@export var waktu_berhenti: float = 0.06
## Arah diagonal ditahan selama ini kalau satu tombol dilepas lebih dulu, dalam detik.
@export var waktu_tahan_diagonal: float = 0.1

@export_group("Dash")
## Jarak satu dash kalau tidak terhalang, dalam piksel.
@export var dash_jarak: float = 80.0
## Lama gerakan satu dash, dalam detik.
@export var dash_durasi: float = 0.15
## Lama kebal sejak dash dimulai. Sengaja sedikit lebih lama dari durasi dash.
@export var dash_kebal: float = 0.2
## Jeda sebelum jatah dash terisi penuh lagi, dihitung sejak dash terakhir selesai.
@export var dash_jeda: float = 0.35
## Banyaknya dash beruntun sebelum harus menunggu jeda.
@export var dash_jumlah: int = 2
## Tombol dash yang ditekan saat dash masih berjalan disimpan selama ini, lalu
## dijalankan begitu dash selesai.
@export var dash_antrean: float = 0.1
## Saat dash menyerempet sudut, Perot digeser ke samping paling jauh sekian
## piksel supaya lolos, tidak berhenti mendadak.
@export var dash_koreksi_sudut: float = 4.0

@export_group("Kamera")
## Kecepatan kamera menyusul titik bidiknya. Makin kecil, makin lembut dan makin
## tertinggal. Makin besar, makin rapat dan kaku.
@export var kamera_kehalusan: float = 6.0
## Seberapa jauh titik bidik kamera digeser ke depan, ke arah Perot berjalan,
## saat kecepatan penuh (piksel). Nol berarti kamera selalu membidik Perot.
@export var kamera_lead: float = 48.0


func kecepatan_dash() -> float:
	return dash_jarak / dash_durasi


func percepatan() -> float:
	return kecepatan / waktu_capai_kecepatan


func perlambatan() -> float:
	return kecepatan / waktu_berhenti
