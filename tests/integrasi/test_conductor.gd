extends GutTest
## Tes Conductor.
##
## Sebagian besar memakai posisi playback buatan (Conductor.posisi_tes), jadi tidak
## bergantung pada audio sungguhan. Dua tes terakhir memutar lagu asli lewat driver
## audio Dummy untuk memastikan jalurnya tersambung.

const DT: float = 1.0 / 60.0
const PATH_KAMPUNG: String = "res://assets/audio/musik/kampung_mejayan_100.ogg"
const PAS := PenilaiKetukan.Tingkat.PAS
const HAMPIR := PenilaiKetukan.Tingkat.HAMPIR
const MELESET := PenilaiKetukan.Tingkat.MELESET
const DUNG := PenilaiKetukan.Aksi.DUNG

var offset_lama: float


func before_each() -> void:
	offset_lama = GameState.offset_kalibrasi
	GameState.offset_kalibrasi = 0.0
	Conductor.latensi_tes = 0.0


func after_each() -> void:
	Conductor.berhenti()
	Conductor.posisi_tes = NAN
	Conductor.latensi_tes = NAN
	GameState.offset_kalibrasi = offset_lama


func _mulai_buatan(lagu: DataLagu) -> void:
	Conductor.posisi_tes = 0.0
	Conductor.putar(lagu)


## Majukan posisi buatan frame demi frame sampai `sampai` detik dan proses Conductor.
func _maju(sampai: float) -> void:
	var t: float = Conductor.posisi_tes
	while t + DT <= sampai:
		t += DT
		Conductor.posisi_tes = t
		Conductor._process(DT)


func test_memancarkan_ketukan_dan_birama_dengan_waktu_buatan() -> void:
	watch_signals(Conductor)
	_mulai_buatan(DataLagu.buat(100.0))
	_maju(4.9)
	# 100 BPM: ketukan 0 sampai 8 jatuh di detik 0 sampai 4,8
	assert_signal_emit_count(Conductor, "ketukan", 9)
	assert_eq(get_signal_parameters(Conductor, "ketukan"), [8], "ketukan terakhir bernomor 8")
	assert_signal_emit_count(Conductor, "birama", 3, "birama dimulai di ketukan 0, 4, dan 8")
	assert_eq(get_signal_parameters(Conductor, "birama"), [2])


func test_tempo_mengikuti_lagu() -> void:
	watch_signals(Conductor)
	_mulai_buatan(DataLagu.buat(120.0))
	_maju(4.9)
	# 120 BPM: ketukan 0 sampai 9 jatuh di detik 0 sampai 4,5
	assert_signal_emit_count(Conductor, "ketukan", 10)
	assert_almost_eq(Conductor.lagu.detik_per_ketukan(), 0.5, 0.000001)


func test_ketukan_berlanjut_melewati_batas_loop() -> void:
	watch_signals(Conductor)
	_mulai_buatan(DataLagu.buat(100.0, 4.8))
	_maju(4.75)
	Conductor.posisi_tes = 0.1
	Conductor._process(DT)
	assert_almost_eq(Conductor.waktu_sekarang(), 4.9, 0.0001, "waktu lagu terus naik setelah loop")
	assert_eq(get_signal_parameters(Conductor, "ketukan"), [8], "ketukan ke-8 di awal putaran kedua")
	assert_signal_emit_count(Conductor, "ketukan", 9, "tidak ada ketukan yang hilang atau ganda")


func test_nilai_aksi_memakai_waktu_lagu_dan_offset_kalibrasi() -> void:
	_mulai_buatan(DataLagu.buat(100.0))
	Conductor.posisi_tes = 1.2 + 0.12
	assert_eq(Conductor.nilai_aksi(DUNG).tingkat, HAMPIR, "120 ms setelah ketukan 3")
	GameState.offset_kalibrasi = 0.05
	assert_eq(Conductor.nilai_aksi(DUNG).tingkat, PAS, "pemain yang cenderung telat 50 ms")
	assert_almost_eq(Conductor.nilai_aksi(DUNG).selisih, 0.07, 0.000001)


func test_offset_kalibrasi_dibatasi_saat_dipakai() -> void:
	_mulai_buatan(DataLagu.buat(100.0))
	# Tanpa batas, offset 3 detik menggeser tekanan ini 350 ms dari sasaran Dung terdekat.
	GameState.offset_kalibrasi = 3.0
	Conductor.posisi_tes = 1.2 + Conductor.tuning.kalibrasi_offset_maks
	assert_eq(Conductor.nilai_aksi(DUNG).tingkat, PAS, "offset yang tidak masuk akal dipotong ke batasnya")


func test_tanpa_lagu_semua_aksi_meleset() -> void:
	Conductor.berhenti()
	assert_false(Conductor.sedang_main())
	assert_eq(Conductor.nilai_aksi(DUNG).tingkat, MELESET)


func test_latensi_keluaran_audio_dikurangkan_dari_posisi_playback() -> void:
	Conductor.latensi_tes = 0.03
	_mulai_buatan(DataLagu.buat(100.0))
	Conductor.posisi_tes = 1.25
	assert_almost_eq(Conductor.waktu_sekarang(), 1.22, 0.000001,
		"yang terdengar sekarang adalah audio yang dicampur 30 ms lalu")
	assert_almost_eq(Conductor.nilai_aksi(DUNG).selisih, 0.02, 0.000001)


func test_berhenti_di_tengah_sinyal_ketukan_tidak_merusak() -> void:
	_mulai_buatan(DataLagu.buat(100.0))
	var diterima: Array[int] = []
	var hentikan := func(n: int) -> void:
		diterima.append(n)
		Conductor.berhenti()
	Conductor.ketukan.connect(hentikan)
	Conductor.posisi_tes = 3.0  # lima ketukan terlewat sekaligus
	Conductor._process(DT)
	Conductor.ketukan.disconnect(hentikan)
	assert_false(Conductor.sedang_main())
	assert_eq(diterima, [1] as Array[int], "setelah lagu dihentikan, ketukan sisanya tidak dipancarkan")


func test_memutar_ulang_lagu_yang_sama_di_tengah_sinyal_membuang_ketukan_lama() -> void:
	# Misalnya layar kalibrasi yang memutar ulang objek lagunya sendiri.
	var lagu := DataLagu.buat(100.0)
	_mulai_buatan(lagu)
	var diterima: Array[int] = []
	var sekali: Array[bool] = [false]
	var ulang := func(n: int) -> void:
		diterima.append(n)
		if n == 2 and not sekali[0]:
			sekali[0] = true
			Conductor.posisi_tes = 0.0
			Conductor.putar(lagu)
	Conductor.ketukan.connect(ulang)
	Conductor.posisi_tes = 3.0  # ketukan 1 sampai 5 lewat sekaligus
	Conductor._process(DT)
	Conductor.ketukan.disconnect(ulang)
	assert_eq(diterima, [1, 2, 0] as Array[int],
		"sesudah diputar ulang, hanya ketukan 0 dari putaran baru yang dipancarkan")


func test_memutar_lagu_sungguhan_di_bus_musik() -> void:
	var lagu := DataLagu.dari_file(PATH_KAMPUNG)
	assert_not_null(lagu)
	Conductor.putar(lagu)
	assert_true(Conductor.pemutar.playing)
	assert_eq(Conductor.pemutar.bus, &"Musik")
	assert_ne(AudioServer.get_bus_index(&"Musik"), -1, "bus Musik ada di tata bus audio")
	await wait_seconds(0.5)
	assert_between(Conductor.waktu_sekarang(), 0.3, 0.75, "waktu lagu maju mengikuti audio")


func test_waktu_lagu_sungguhan_tidak_pernah_mundur() -> void:
	Conductor.putar(DataLagu.dari_file(PATH_KAMPUNG))
	var sebelumnya: float = Conductor.waktu_sekarang()
	var mundur: int = 0
	for i: int in range(40):
		await wait_physics_frames(1)
		var sekarang: float = Conductor.waktu_sekarang()
		if sekarang < sebelumnya:
			mundur += 1
		sebelumnya = sekarang
	assert_eq(mundur, 0)
	assert_gt(sebelumnya, 0.3)


func test_ketukan_nol_dipancarkan_saat_lagu_sungguhan_mulai() -> void:
	# Begitu play() dipanggil, posisi playback OGG sudah sedikit di depan nol (diisi
	# resampler) walau belum ada audio yang dicampur. Ketukan di titik mulai tetap milik lagu ini.
	var diterima: Array[int] = []
	var catat := func(n: int) -> void: diterima.append(n)
	Conductor.ketukan.connect(catat)
	Conductor.putar(DataLagu.dari_file(PATH_KAMPUNG))
	Conductor.ketukan.disconnect(catat)
	assert_eq(diterima, [0] as Array[int], "ketukan 0 langsung dipancarkan saat lagu mulai")


func test_waktu_lagu_sungguhan_maju_mulus_walau_audio_dicampur_per_potongan() -> void:
	# Driver Dummy mencampur audio per 93 ms. Di antara dua campuran, waktu lagu harus
	# tetap maju seiring jam dinding, bukan membeku lalu melompat.
	Conductor.putar(DataLagu.dari_file(PATH_KAMPUNG))
	await wait_seconds(0.3)
	var meleset: Array[String] = []
	var jam_lalu: float = Conductor.waktu_sekarang()
	var dinding_lalu: int = Time.get_ticks_usec()
	for i: int in range(60):
		await wait_physics_frames(1)
		var jam: float = Conductor.waktu_sekarang()
		var dinding: int = Time.get_ticks_usec()
		var beda_ms: float = ((jam - jam_lalu) - (dinding - dinding_lalu) / 1e6) * 1000.0
		if absf(beda_ms) > 10.0:
			meleset.append("%+.0f" % beda_ms)
		jam_lalu = jam
		dinding_lalu = dinding
	assert_lte(meleset.size(), 2, "frame yang langkah waktunya meleset lebih dari 10 ms dari jam dinding: " + ", ".join(meleset))


func test_lagu_tanpa_audio_tidak_maju_sendiri() -> void:
	# Tanpa audio yang diputar, waktu sejak campuran terakhir tidak berhubungan dengan
	# lagu ini, jadi waktunya tetap di titik mulai.
	Conductor.putar(DataLagu.buat(100.0))
	await wait_seconds(0.2)
	assert_eq(Conductor.waktu_sekarang(), 0.0)


func test_jeda_di_tengah_lagu_menahan_waktu_tanpa_melompat() -> void:
	# Saat game dijeda, pemutar lagu ikut dijeda. Waktu lagu harus berhenti di tempat,
	# bukan dikira berputar ulang lalu melompat satu loop ke depan.
	Conductor.putar(DataLagu.dari_file(PATH_KAMPUNG))
	await wait_seconds(0.2)
	Conductor.pemutar.seek(50.0)
	await wait_seconds(0.3)
	var sebelum: float = Conductor.waktu_sekarang()
	Conductor.pemutar.stream_paused = true
	await wait_seconds(0.3)
	var saat_jeda: float = Conductor.waktu_sekarang()
	Conductor.pemutar.stream_paused = false
	await wait_seconds(0.3)
	var sesudah: float = Conductor.waktu_sekarang()
	assert_between(sebelum, 50.0, 50.6, "lagu sudah di detik 50-an")
	assert_between(saat_jeda, sebelum, sebelum + 0.15, "waktu berhenti di tempat selama jeda")
	assert_between(sesudah, saat_jeda, saat_jeda + 0.5, "lalu lanjut dari tempat yang sama")
