class_name TuningRitme
extends Resource
## Semua angka ritme di satu tempat: jendela penilaian, sasaran Dung dan Krek,
## kalibrasi, dan denyut kunang-kunang.
##
## Nilai bawaannya titik awal dari docs/ROADMAP.md Fase 2 dan akan disetel saat
## playtest. Ubah lewat data/tuning/ritme.tres, bukan lewat kode.

@export_group("Penilaian")
## Tekanan sejauh ini dari sasaran, ke depan atau ke belakang, dianggap pas (detik).
@export var jendela_pas: float = 0.09
## Di luar jendela pas tapi masih sejauh ini dari sasaran dianggap hampir (detik).
@export var jendela_hampir: float = 0.15

@export_group("Sasaran")
## Posisi sasaran Dung di dalam satu birama, dihitung dalam ketukan mulai dari 0.
## Bawaannya 0 dan 2, yaitu ketukan 1 dan 3, tempat bedug dan kendang dhe berbunyi.
@export var dung_sasaran: PackedFloat32Array = PackedFloat32Array([0.0, 2.0])
## Posisi sasaran Krek di dalam satu birama. Bawaannya di sela setiap ketukan,
## tempat korek berbunyi.
@export var krek_sasaran: PackedFloat32Array = PackedFloat32Array([0.5, 1.5, 2.5, 3.5])

@export_group("Kalibrasi")
## Banyaknya tekanan yang dihitung untuk offset.
@export var kalibrasi_jumlah: int = 16
## Tekanan pertama yang dibuang, karena pemain biasanya masih mencari ketukan.
@export var kalibrasi_buang_awal: int = 4
## Tekanan yang melenceng lebih jauh dari ini dari median dianggap salah tekan (detik).
@export var kalibrasi_batas_pencilan: float = 0.12
## Hasil kalibrasi hanya dipakai kalau sebanyak ini dari tekanan yang dihitung
## tidak dianggap salah tekan.
@export_range(0.0, 1.0) var kalibrasi_porsi_sah: float = 0.66
## Offset kalibrasi dibatasi sejauh ini, ke depan atau ke belakang (detik).
@export var kalibrasi_offset_maks: float = 0.25
## Hasil kalibrasi sekecil ini dilaporkan ke pemain sebagai sudah pas (detik).
@export var kalibrasi_ambang_pas: float = 0.01

@export_group("Kunang-kunang")
## Lama denyut memudar setelah ketukan, dalam ketukan.
@export var denyut_lama: float = 0.4
## Terang saat tidak berdenyut (0..1).
@export_range(0.0, 1.0) var denyut_redup: float = 0.3
## Jari-jari cahaya di sekitar kunang-kunang saat redup, dalam piksel.
@export var cahaya_jari: float = 14.0
## Seberapa lebar cahayanya membesar di puncak denyut. 0,5 berarti 50% lebih lebar.
@export var denyut_skala: float = 0.6
## Kuat cahaya tepat di ketukan kuat. Saat redup, kuatnya ikut turun ke denyut_redup.
@export var cahaya_energi: float = 0.7

@export_group("Jam lagu")
## Latensi keluaran audio dibaca ulang setiap selang ini (detik). Membacanya mahal,
## jadi tidak dilakukan tiap frame.
@export var latensi_segarkan: float = 2.0
