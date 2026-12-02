"""Sprite lima genderuwo, 64x64.

Wajahnya meniru ciri topeng genderuwo Dongkrek: mata bulat melotot, hidung besar,
mulut terbuka bertaring, alis tebal, dan rambut gimbal di sekeliling topeng.
Badannya dibentuk dari gabungan bentuk dasar (elips dan kapsul) lalu diberi
tekstur bulu, jadi kelima genderuwo punya siluet yang mirip dan beda di warna,
raut, serta atributnya. Pemain bisa menebak watak dari warnanya, sesuai GDD.
"""

from __future__ import annotations

import numpy as np

import piksel as px
from palet import rgba

UKURAN = 64

# Topeng 24x20. Baris alis (0-1), mata (4-9), dan mulut (13-17) diganti per genderuwo.
TOPENG_DASAR = [
    "....aaaaa......aaaaa....",
    "...aaaaaaa....aaaaaaa...",
    "..mmmmmmmmmmmmmmmmmmmm..",
    ".mmmmmmmmmmmmmmmmmmmmmm.",
    "mmmeeeeemmmmmmmmeeeeemmm",
    "mmeeeeeeemmmmmmeeeeeeemm",
    "mmeeiiieemmmmmmeeiiieemm",
    "mmeeiiieemmmmmmeeiiieemm",
    "mmeeeeeeemmnnmmeeeeeeemm",
    "mmmeeeeemmnnnnmmeeeeemmm",
    "mmmmmmmmmnnnnnnmmmmmmmmm",
    "MmmmmmmmnnnnnnnnmmmmmmmM",
    "MmmmmmmmMnnMMnnMmmmmmmmM",
    "MmmmuuuuuuuuuuuuuuuummmM",
    "MmmuttuuuuuuuuuuuuttummM",
    "MmmuttuuuuuuuuuuuuttummM",
    "MmmuttuuuttttttuuuttummM",
    ".MmmutuuuuuuuuuuuutummM.",
    "..MMmmmmmmmmmmmmmmmmMM..",
    "....MMMMMMMMMMMMMMMM....",
]

ALIS = {
    "marah": ["aaaaa..............aaaaa", "..aaaaaaa......aaaaaaa.."],
    "licik": [".............aaaaaaa....", "...aaaaaaa..........aa.."],
    "malas": ["........................", "..aaaaaaaa....aaaaaaaa.."],
    "tenang": ["........................", "....aaaaa......aaaaa...."],
    "tegas": ["........................", "aaaaaaaaaa....aaaaaaaaaa"],
}

MATA = {
    "melotot": TOPENG_DASAR[4:10],
    "licik": [
        "mmmmmmmmmmmmmmmmmmmmmmmm",
        "mmMMMMMMMmmmmmmMMMMMMMmm",
        "mmeeeeiiemmmmmmeeeeiiemm",
        "mmmeeeeemmmmmmmmeeeeemmm",
        "mmmmmmmmmmmnnmmmmmmmmmmm",
        "mmmmmmmmmmnnnnmmmmmmmmmm",
    ],
    "malas": [
        "mmmmmmmmmmmmmmmmmmmmmmmm",
        "mmMMMMMMMmmmmmmMMMMMMMmm",
        "mmMMMMMMMmmmmmmMMMMMMMmm",
        "mmeeiiieemmmmmmeeiiieemm",
        "mmmeeeeemmmnnmmmeeeeemmm",
        "mmmmmmmmmmnnnnmmmmmmmmmm",
    ],
    "terpejam": [
        "mmmmmmmmmmmmmmmmmmmmmmmm",
        "mmmmmmmmmmmmmmmmmmmmmmmm",
        "mmammmmmammmmmmammmmmamm",
        "mmmaaaaammmmmmmmaaaaammm",
        "mmmmmmmmmmmnnmmmmmmmmmmm",
        "mmmmmmmmmmnnnnmmmmmmmmmm",
    ],
    "tajam": [
        "mmmmmmmmmmmmmmmmmmmmmmmm",
        "mmeeeeeeemmmmmmeeeeeeemm",
        "mmeeiiieemmmmmmeeiiieemm",
        "mmmeeeeemmmmmmmmeeeeemmm",
        "mmmmmmmmmmmnnmmmmmmmmmmm",
        "mmmmmmmmmmnnnnmmmmmmmmmm",
    ],
}

MULUT = {
    "taring": TOPENG_DASAR[13:18],
    "seringai": [
        "MmmmmmmmmmmmmmmmmmmmmmmM",
        "MmmuttttttttttttttttummM",
        "MmmmuuuuuuuuuuuuuuuummmM",
        "MmmmmuuuuuuuuuuuuuummmmM",
        ".MmmmmmmmmmmmmmmmmmmmmM.",
    ],
    "nyerocos": [
        "MmmmmmmmmuuuuuummmmmmmmM",
        "MmmmmmmmuuuuuuuummmmmmmM",
        "MmmmmmmmuuuttuuummmmmmmM",
        "MmmmmmmmmuuuuuummmmmmmmM",
        ".MmmmmmmmmmmmmmmmmmmmmM.",
    ],
    "senyum": [
        "MmmmmmmmmmmmmmmmmmmmmmmM",
        "MmmmammmmmmmmmmmmmmammmM",
        "MmmmmaammmmmmmmmmaammmmM",
        "MmmmmmmaaaaaaaaaammmmmmM",
        ".MmmmmmmmmmmmmmmmmmmmmM.",
    ],
    "gading": [
        "MmmmmmmmmmmmmmmmmmmmmmmM",
        "MmmmtmmmmmmmmmmmmmmtmmmM",
        "MmmmtaaaaaaaaaaaaaatmmmM",
        "MmmmmmmmmmmmmmmmmmmmmmmM",
        ".MmmmmmmmmmmmmmmmmmmmmM.",
    ],
}

JENIS = {
    "merah": {
        "nama": "Genderuwo Merah",
        "watak": "amarah",
        "topeng": ("merah_1", "merah_2", "merah_3"),
        "bulu": ("hitam_0", "merah_0", "genteng_1"),
        "alis": "marah", "mata": "melotot", "mulut": "taring",
        "lengan": "angkat", "atribut": None,
    },
    "kuning": {
        "nama": "Genderuwo Kuning",
        "watak": "supiyah",
        "topeng": ("kuning_1", "kuning_2", "kuning_3"),
        "bulu": ("kayu_0", "kuning_0", "kuning_1"),
        "alis": "licik", "mata": "licik", "mulut": "seringai",
        "lengan": "turun", "atribut": "kalung",
    },
    "hitam": {
        "nama": "Genderuwo Hitam",
        "watak": "aluamah",
        "topeng": ("hitam_1", "hitam_2", "malam_5"),
        "bulu": ("hitam_0", "hitam_1", "hitam_2"),
        "alis": "malas", "mata": "malas", "mulut": "nyerocos",
        "lengan": "turun", "atribut": "karung",
    },
    "putih": {
        "nama": "Genderuwo Putih",
        "watak": "mutmainah",
        "topeng": ("tulang_1", "tulang_2", "bulan"),
        "bulu": ("tulang_0", "tulang_1", "tulang_2"),
        "alis": "tenang", "mata": "terpejam", "mulut": "senyum",
        "lengan": "turun", "atribut": "kendi",
    },
    "hijau": {
        "nama": "Genderuwo Hijau",
        "watak": "berani menanggung akibat",
        "topeng": ("hijau_1", "hijau_2", "hijau_3"),
        "bulu": ("malam_0", "hijau_0", "hijau_1"),
        "alis": "tegas", "mata": "tajam", "mulut": "gading",
        "lengan": "turun", "atribut": "gada",
    },
}


def topeng(jenis: dict) -> np.ndarray:
    g = list(TOPENG_DASAR)
    g[0:2] = ALIS[jenis["alis"]]
    g[4:10] = MATA[jenis["mata"]]
    g[13:18] = MULUT[jenis["mulut"]]
    gelap, dasar, terang = jenis["topeng"]
    peta = {
        "a": "garis", "m": dasar, "M": gelap, "n": terang,
        "e": "tulang_2", "i": "garis", "u": "hitam_0", "t": "tulang_2",
    }
    if jenis["mata"] == "terpejam":
        peta["a"] = "tulang_0"
    return px.dari_grid(g, peta)


def _kapsul(xx, yy, a, b, r):
    ax, ay = a
    bx, by = b
    px_, py_ = xx - ax, yy - ay
    dx, dy = bx - ax, by - ay
    h = np.clip((px_ * dx + py_ * dy) / (dx * dx + dy * dy + 1e-9), 0, 1)
    return np.hypot(px_ - dx * h, py_ - dy * h) - r


def _elips(xx, yy, c, rx, ry):
    return (np.hypot((xx - c[0]) / rx, (yy - c[1]) / ry) - 1.0) * min(rx, ry)


def _siluet(lengan: str) -> np.ndarray:
    """Jarak bertanda (negatif = di dalam) untuk gabungan bentuk badan."""
    yy, xx = np.mgrid[0:UKURAN, 0:UKURAN].astype(np.float32)
    cx = UKURAN / 2 - 0.5
    bentuk = [
        _elips(xx, yy, (cx, 35), 17, 15),          # badan
        _kapsul(xx, yy, (cx - 15, 25), (cx + 15, 25), 7.5),  # bahu
        _elips(xx, yy, (cx, 17), 15, 12),          # kepala dan surai
        _kapsul(xx, yy, (cx - 8, 46), (cx - 9, 55), 4.5),    # kaki kiri
        _kapsul(xx, yy, (cx + 8, 46), (cx + 9, 55), 4.5),    # kaki kanan
    ]
    if lengan == "angkat":
        bentuk += [
            _kapsul(xx, yy, (cx - 20, 25), (cx - 27, 9), 4.5),
            _kapsul(xx, yy, (cx + 20, 25), (cx + 27, 9), 4.5),
        ]
    else:
        bentuk += [
            _kapsul(xx, yy, (cx - 21, 26), (cx - 25, 45), 4.5),
            _kapsul(xx, yy, (cx + 21, 26), (cx + 25, 45), 4.5),
        ]
    return np.minimum.reduce(bentuk)


def _bulu(jenis: dict, seed: int) -> np.ndarray:
    rng = np.random.default_rng(seed)
    gelap, dasar, terang = (np.array(rgba(w)) for w in jenis["bulu"])
    jarak = _siluet(jenis["lengan"])
    # Tepi berumbai: geser batas sedikit dengan derau per kolom dan per baris
    derau = rng.uniform(-1.2, 1.2, size=(UKURAN, UKURAN))
    derau = (derau + np.roll(derau, 1, axis=0)) / 2
    dalam = jarak < derau * 0.9
    img = px.kanvas(UKURAN, UKURAN)
    yy, xx = np.mgrid[0:UKURAN, 0:UKURAN]
    warna = np.empty((UKURAN, UKURAN, 4), dtype=np.uint8)
    warna[:] = dasar
    # Sisi kanan bawah lebih gelap, cahaya datang dari kiri atas
    bayang = (jarak > -2.5) & ((xx > UKURAN * 0.45) | (yy > 40))
    warna[bayang] = gelap
    # Helai bulu: garis vertikal pendek yang rapi, bukan bintik acak
    for x in range(UKURAN):
        if rng.random() < 0.45:
            y = int(rng.integers(0, 6))
            while y < UKURAN:
                panjang = int(rng.integers(3, 6))
                warna[y:y + panjang, x] = gelap
                y += panjang + int(rng.integers(5, 10))
    # Kilau di bagian kiri atas
    for x in range(int(UKURAN * 0.12), int(UKURAN * 0.5)):
        if rng.random() < 0.35:
            y0 = int(rng.integers(14, 34))
            panjang = int(rng.integers(2, 4))
            sela = (jarak[y0:y0 + panjang, x] < -2.5)
            warna[y0:y0 + panjang, x][sela] = terang
    img[dalam] = warna[dalam]
    return img


def _gimbal(img: np.ndarray, jenis: dict, topeng_xy: tuple[int, int], seed: int) -> np.ndarray:
    """Rambut gimbal yang menjuntai dari sekitar topeng sampai ke bahu."""
    rng = np.random.default_rng(seed + 7)
    gelap, dasar, terang = (rgba(w) for w in jenis["bulu"])
    tx, ty = topeng_xy
    for x in list(range(tx - 5, tx)) + list(range(tx + 24, tx + 29)):
        panjang = int(rng.integers(10, 20))
        goyang = 0
        for t in range(panjang):
            y = ty + 2 + t
            if t % 5 == 4:
                goyang += int(rng.integers(-1, 2))
            xx = x + goyang
            if 0 <= xx < UKURAN and 0 <= y < UKURAN:
                img[y, xx] = gelap if (x + t) % 3 else dasar
                if t == panjang - 1:
                    img[y, xx] = terang
    for x in range(tx - 3, tx + 27, 2):
        for y in range(ty - 4, ty + 1):
            if 0 <= x < UKURAN and img[y, x, 3] > 0:
                img[y, x] = gelap if (x + y) % 2 else dasar
    return img


def _cakar(img: np.ndarray, jenis: dict) -> np.ndarray:
    cx = UKURAN / 2 - 0.5
    if jenis["lengan"] == "angkat":
        ujung = [(cx - 27, 5), (cx + 27, 5)]
        arah = -1
    else:
        ujung = [(cx - 25, 49), (cx + 25, 49)]
        arah = 1
    for ux, uy in ujung:
        for c in (-3, -1, 1, 3):
            x, y = int(round(ux + c)), int(round(uy))
            for t in range(3):
                yy = y + arah * t
                if 0 <= yy < UKURAN and 0 <= x < UKURAN:
                    img[yy, x] = rgba("tulang_2") if t < 2 else rgba("tulang_0")
    # kuku kaki
    for kx in (cx - 9, cx + 9):
        for c in (-3, 0, 3):
            x = int(round(kx + c))
            img[59, x] = rgba("tulang_1")
            img[60, x] = rgba("tulang_0")
    return img


def _atribut(img: np.ndarray, jenis: dict) -> np.ndarray:
    cx = UKURAN // 2
    a = jenis["atribut"]
    if a == "kalung":
        koin = px.garis_luar(px.dari_grid([".kk.", "kKkk", "kkkk", ".kk."], {"k": "kuning_2", "K": "kuning_3"}))
        for i in range(-12, 13, 4):
            img = px.tempel(img, koin, cx + i - 2, 38 + abs(i) // 4)
    elif a == "karung":
        karung = px.dari_grid([
            "....dddd....",
            "...dd..dd...",
            "..bbbbbbbb..",
            ".bbBbbbbbbb.",
            "bbbbbbbBbbbb",
            "bbBbbbbbbbbb",
            "bbbbbbbbBbbb",
            "bbbbBbbbbbbb",
            ".bbbbbbbbbb.",
            "..bbbbbbbb..",
        ], {"d": "kayu_3", "b": "bambu_1", "B": "bambu_0"})
        img = px.tempel(img, px.garis_luar(karung), cx + 14, 36)
    elif a == "kendi":
        kendi = px.dari_grid([
            "....aa....",
            "...aAAa...",
            "....aa....",
            "...aaaa...",
            "..aaAaaa..",
            ".aaAaaaaa.",
            ".aaaaaaaa.",
            ".aaaaaaaa.",
            "..aaaaaa..",
            "...aaaa...",
        ], {"a": "genteng_2", "A": "api_1"})
        img = px.tempel(img, px.garis_luar(kendi), cx - 5, 38)
    elif a == "gada":
        gada = px.dari_grid([
            "..kkkk..",
            ".kKkkkk.",
            "kKkkkkkk",
            "llllllll",
            "kkkkkkkk",
            "kKkkkkkk",
            "llllllll",
            ".kkkkkk.",
            "..kkkk..",
            "...dd...",
            "...dd...",
            "...dd...",
            "...dD...",
            "...dd...",
            "...dD...",
            "...dd...",
            "...dd...",
        ], {"k": "kayu_2", "K": "kayu_3", "l": "besi_1", "d": "kayu_1", "D": "kayu_0"})
        img = px.tempel(img, px.garis_luar(gada), cx + 21, 24)
    return img


def buat(nama: str) -> np.ndarray:
    jenis = JENIS[nama]
    seed = sum(map(ord, nama))
    img = _bulu(jenis, seed)
    tx, ty = UKURAN // 2 - 12, 9
    img = _gimbal(img, jenis, (tx, ty), seed)
    img = _cakar(img, jenis)
    img = px.tempel(img, topeng(jenis), tx, ty)
    img = _atribut(img, jenis)
    img = px.garis_luar(img)
    img = px.tempel_di_belakang(img, px.bayangan(44, 8), UKURAN // 2 - 22, 55)
    return img


if __name__ == "__main__":
    import sys
    keluar = sys.argv[1] if len(sys.argv) > 1 else "genderuwo_uji.png"
    gambar = [px.tempel(px.latar(UKURAN, UKURAN, "tanah_1"), buat(n)) for n in JENIS]
    px.simpan(px.perbesar(px.lembar(gambar, 5, 2), 5), keluar)
    print("tersimpan", keluar)
