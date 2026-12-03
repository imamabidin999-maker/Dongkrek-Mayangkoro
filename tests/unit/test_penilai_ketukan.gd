extends GutTest
## Tes penilaian ketukan dengan waktu buatan: tanpa audio dan tanpa jam sungguhan.
##
## Waktu yang dinilai adalah waktu lagu saat tombol ditekan. Tuning yang dipakai
## adalah nilai bawaan TuningRitme (titik awal roadmap), bukan data/tuning/ritme.tres,
## supaya tes tidak rusak saat angka disetel di playtest.
##
## Pada 100 BPM satu ketukan 0,6 detik. Dung sasarannya ketukan 1 dan 3 tiap birama
## (ketukan ke-0 dan ke-2), Krek di sela ketukan (0,5; 1,5; 2,5; 3,5).

const PAS := PenilaiKetukan.Tingkat.PAS
const HAMPIR := PenilaiKetukan.Tingkat.HAMPIR
const MELESET := PenilaiKetukan.Tingkat.MELESET
const DUNG := PenilaiKetukan.Aksi.DUNG
const KREK := PenilaiKetukan.Aksi.KREK

var t: TuningRitme
var lagu: DataLagu


func before_each() -> void:
	t = TuningRitme.new()
	lagu = DataLagu.buat(100.0)


func _nilai(waktu: float, aksi: PenilaiKetukan.Aksi, offset: float = 0.0) -> PenilaiKetukan.Hasil:
	return PenilaiKetukan.nilai(waktu, lagu, aksi, offset, t)


func test_dung_tepat_di_ketukan_1_pas() -> void:
	var h := _nilai(0.0, DUNG)
	assert_eq(h.tingkat, PAS)
	assert_almost_eq(h.selisih, 0.0, 0.000001)
	assert_almost_eq(h.sasaran, 0.0, 0.000001)


func test_dung_di_ketukan_3_dan_birama_berikutnya_juga_pas() -> void:
	assert_eq(_nilai(1.2, DUNG).tingkat, PAS, "ketukan 3 (ketukan ke-2) di detik 1,2")
	assert_almost_eq(_nilai(1.2, DUNG).sasaran, 2.0, 0.000001)
	assert_eq(_nilai(2.4, DUNG).tingkat, PAS, "ketukan 1 birama kedua di detik 2,4")
	assert_eq(_nilai(600.0, DUNG).tingkat, PAS, "ketukan 1 birama ke-250, sepuluh menit kemudian")


func test_dung_di_ketukan_2_dan_4_meleset() -> void:
	assert_eq(_nilai(0.6, DUNG).tingkat, MELESET, "ketukan 2 bukan sasaran Dung")
	assert_eq(_nilai(1.8, DUNG).tingkat, MELESET, "ketukan 4 bukan sasaran Dung")


func test_batas_jendela_pas_90_ms_ke_dua_arah() -> void:
	assert_eq(_nilai(1.2 + 0.0899, DUNG).tingkat, PAS)
	assert_eq(_nilai(1.2 + 0.0901, DUNG).tingkat, HAMPIR)
	assert_eq(_nilai(1.2 - 0.0899, DUNG).tingkat, PAS)
	assert_eq(_nilai(1.2 - 0.0901, DUNG).tingkat, HAMPIR)


func test_batas_jendela_hampir_150_ms_ke_dua_arah() -> void:
	assert_eq(_nilai(1.2 + 0.1499, DUNG).tingkat, HAMPIR)
	assert_eq(_nilai(1.2 + 0.1501, DUNG).tingkat, MELESET)
	assert_eq(_nilai(1.2 - 0.1499, DUNG).tingkat, HAMPIR)
	assert_eq(_nilai(1.2 - 0.1501, DUNG).tingkat, MELESET)


func test_selisih_negatif_kalau_kecepatan_positif_kalau_telat() -> void:
	assert_almost_eq(_nilai(1.2 - 0.04, DUNG).selisih, -0.04, 0.000001)
	assert_almost_eq(_nilai(1.2 + 0.03, DUNG).selisih, 0.03, 0.000001)


func test_sasaran_terdekat_bisa_di_birama_berikutnya() -> void:
	# Ditekan 50 ms sebelum ketukan 1 birama kedua (detik 2,4).
	var h := _nilai(2.35, DUNG)
	assert_eq(h.tingkat, PAS)
	assert_almost_eq(h.sasaran, 4.0, 0.000001)
	assert_almost_eq(h.selisih, -0.05, 0.000001)


func test_krek_pas_di_sela_ketukan() -> void:
	assert_eq(_nilai(0.3, KREK).tingkat, PAS, "sela ketukan 1 dan 2")
	assert_eq(_nilai(2.1, KREK).tingkat, PAS, "sela ketukan 4 dan ketukan 1 berikutnya")
	assert_almost_eq(_nilai(2.1, KREK).sasaran, 3.5, 0.000001)


func test_krek_tepat_di_ketukan_meleset() -> void:
	assert_eq(_nilai(0.0, KREK).tingkat, MELESET, "300 ms dari sela terdekat")
	assert_eq(_nilai(0.6, KREK).tingkat, MELESET)


func test_offset_kalibrasi_menggeser_penilaian() -> void:
	# Pemain yang cenderung telat 50 ms: tekanan di detik 1,25 dianggap tepat.
	var h := _nilai(1.25, DUNG, 0.05)
	assert_eq(h.tingkat, PAS)
	assert_almost_eq(h.selisih, 0.0, 0.000001)
	assert_almost_eq(_nilai(1.2, DUNG, 0.05).selisih, -0.05, 0.000001)
	assert_eq(_nilai(1.2 + 0.12, DUNG, 0.05).tingkat, PAS, "120 ms telat, 70 ms setelah dikoreksi")
	assert_eq(_nilai(1.2 + 0.12, DUNG, 0.0).tingkat, HAMPIR, "tanpa offset tetap hampir")


func test_tempo_120_bpm() -> void:
	lagu = DataLagu.buat(120.0)
	assert_eq(_nilai(1.0, DUNG).tingkat, PAS, "ketukan 3 di detik 1,0")
	assert_eq(_nilai(0.5, DUNG).tingkat, MELESET, "ketukan 2 di detik 0,5")
	assert_eq(_nilai(0.25, KREK).tingkat, PAS, "sela ketukan di detik 0,25")
	assert_eq(_nilai(1.0 + 0.085, DUNG).tingkat, PAS, "jendela tetap dalam milidetik, bukan ketukan")


func test_ketukan_pertama_tidak_di_detik_nol() -> void:
	lagu.ketukan_pertama = 0.2
	assert_eq(_nilai(0.2, DUNG).tingkat, PAS)
	assert_almost_eq(_nilai(0.2, DUNG).sasaran, 0.0, 0.000001)
	assert_eq(_nilai(0.0, DUNG).tingkat, MELESET, "detik 0 sudah 200 ms sebelum ketukan pertama")


func test_jendela_bisa_diatur_lewat_tuning() -> void:
	t.jendela_pas = 0.05
	t.jendela_hampir = 0.1
	assert_eq(_nilai(1.2 + 0.07, DUNG).tingkat, HAMPIR)
	assert_eq(_nilai(1.2 + 0.12, DUNG).tingkat, MELESET)


func test_kisi_sasaran_bisa_diatur_lewat_tuning() -> void:
	t.dung_sasaran = PackedFloat32Array([0.0, 1.0, 2.0, 3.0])
	assert_eq(_nilai(0.6, DUNG).tingkat, PAS, "kalau Dung dipindah ke setiap ketukan")


func test_tingkat_punya_kunci_teks() -> void:
	assert_eq(PenilaiKetukan.kunci_teks(PAS), "NILAI_PAS")
	assert_eq(PenilaiKetukan.kunci_teks(HAMPIR), "NILAI_HAMPIR")
	assert_eq(PenilaiKetukan.kunci_teks(MELESET), "NILAI_MELESET")
