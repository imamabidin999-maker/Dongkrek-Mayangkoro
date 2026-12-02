class_name GerakJalan
extends RefCounted
## Hitungan gerak jalan Perot yang tidak bergantung pada fisika, supaya mudah dites.

## Nama delapan arah, mulai dari kanan lalu berputar searah jarum jam
## (sumbu y di Godot mengarah ke bawah).
const NAMA_ARAH: Array[StringName] = [
	&"kanan", &"bawah_kanan", &"bawah", &"bawah_kiri", &"kiri", &"atas_kiri", &"atas", &"atas_kanan",
]


## Kecepatan baru setelah `delta` detik, bergerak mendekati arah_input × kecepatan maksimal.
## Arah input dibatasi panjangnya 1, jadi gerak diagonal tidak lebih cepat.
static func hitung(sekarang: Vector2, arah_input: Vector2, delta: float, t: TuningGerak) -> Vector2:
	var arah: Vector2 = arah_input.limit_length(1.0)
	var target: Vector2 = arah * t.kecepatan
	var laju: float = t.percepatan() if not arah.is_zero_approx() else t.perlambatan()
	return sekarang.move_toward(target, laju * delta)


## Indeks arah 0..7 terdekat untuk sebuah vektor (0 = kanan, 2 = bawah, 4 = kiri, 6 = atas).
static func indeks_arah(v: Vector2) -> int:
	return posmod(roundi(v.angle() / (PI / 4.0)), 8)


static func nama_arah(v: Vector2) -> StringName:
	return NAMA_ARAH[indeks_arah(v)]
