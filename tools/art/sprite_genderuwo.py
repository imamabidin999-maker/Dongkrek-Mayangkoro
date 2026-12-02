"""Sprite lima genderuwo, 64x64, masing-masing dalam pose yang menunjukkan perannya di game.

Wajahnya meniru ciri topeng genderuwo Dongkrek: mata bulat melotot, hidung besar,
mulut terbuka bertaring, alis tebal, dan rambut gimbal di sekeliling topeng.
Badannya dibentuk dari gabungan bentuk dasar (elips dan kapsul) lalu diberi
tekstur bulu. Warna, raut, pose, dan atribut membedakan wataknya, jadi pemain
bisa menebak perannya dari sekali lihat (GDD bagian Lima genderuwo):

- Merah, boss area pertama (amarah): lengan terangkat, mata menyala, percik api.
- Kuning, boss area kedua dan juru rayu kekuatan berkutuk (supiyah): menjulurkan
  seikat padi emas yang berkilau, berkalung koin.
- Hitam, pedagang cerewet yang serakah tapi enggan bekerja (aluamah): duduk
  santai di balik lapak dagangan, satu tangan terangkat sambil nyerocos.
- Putih, tempat Perot memulihkan diri (mutmainah): duduk bersila dengan tenang,
  memangku kendi, berpendar lembut.
- Hijau, boss penjaga gerbang yang berani menanggung akibat: berdiri jaga seperti
  arca dwarapala, bertumpu pada gada, topengnya retak.
"""

from __future__ import annotations

import math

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

# Pose: posisi lengan relatif terhadap tengah sprite, ((x0, y0), (x1, y1), bercakar?).
POSE = {
    "murka": {
        "duduk": False, "topeng_y": 9,
        "lengan": [((-20, 25), (-27, 9), True), ((20, 25), (27, 9), True)],
    },
    "menawarkan": {
        "duduk": False, "topeng_y": 9,
        "lengan": [((-21, 26), (-25, 45), True), ((19, 27), (26, 29), False)],
    },
    "berdagang": {
        "duduk": True, "topeng_y": 15,
        "lengan": [((-19, 34), (-17, 47), False), ((19, 33), (26, 21), True)],
    },
    "bersila": {
        "duduk": True, "topeng_y": 15,
        "lengan": [((-19, 34), (-8, 45), False), ((19, 34), (8, 45), False)],
    },
    "jaga": {
        "duduk": False, "topeng_y": 9,
        "lengan": [((-20, 26), (-4, 41), False), ((20, 26), (4, 41), False)],
    },
}

JENIS = {
    "merah": {
        "nama": "Genderuwo Merah", "watak": "amarah", "peran": "boss area pertama",
        "topeng": ("merah_1", "merah_2", "merah_3"),
        "bulu": ("hitam_0", "merah_0", "genteng_1"),
        "alis": "marah", "mata": "melotot", "mulut": "taring", "pose": "murka",
    },
    "kuning": {
        "nama": "Genderuwo Kuning", "watak": "supiyah", "peran": "boss area kedua, juru rayu kekuatan berkutuk",
        "topeng": ("kuning_1", "kuning_2", "kuning_3"),
        "bulu": ("kayu_0", "kuning_0", "kuning_1"),
        "alis": "licik", "mata": "licik", "mulut": "seringai", "pose": "menawarkan",
    },
    "hitam": {
        "nama": "Genderuwo Hitam", "watak": "aluamah", "peran": "pedagang cerewet di sela area",
        "topeng": ("hitam_1", "hitam_2", "malam_5"),
        "bulu": ("hitam_0", "hitam_1", "hitam_2"),
        "alis": "malas", "mata": "malas", "mulut": "nyerocos", "pose": "berdagang",
    },
    "putih": {
        "nama": "Genderuwo Putih", "watak": "mutmainah", "peran": "tempat Perot memulihkan diri",
        "topeng": ("tulang_1", "tulang_2", "bulan"),
        "bulu": ("tulang_0", "tulang_1", "tulang_2"),
        "alis": "tenang", "mata": "terpejam", "mulut": "senyum", "pose": "bersila",
    },
    "hijau": {
        "nama": "Genderuwo Hijau", "watak": "berani menanggung akibat", "peran": "boss penjaga gerbang",
        "topeng": ("hijau_1", "hijau_2", "hijau_3"),
        "bulu": ("malam_0", "hijau_0", "hijau_1"),
        "alis": "tegas", "mata": "tajam", "mulut": "gading", "pose": "jaga",
    },
}


# ---------------------------------------------------------------- topeng

def topeng(nama: str) -> np.ndarray:
    jenis = JENIS[nama]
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
    if nama == "merah":
        peta["i"] = "api_2"  # mata menyala karena murka
    img = px.dari_grid(g, peta)
    if nama == "hijau":
        # Retak di dahi: bekas menanggung akibat perbuatannya
        for x, y in ((12, 2), (13, 3), (12, 4), (12, 5), (13, 6), (13, 7), (11, 3), (10, 4)):
            img[y, x] = rgba("garis")
        for x, y in ((14, 3), (14, 6), (11, 5)):
            img[y, x] = rgba(gelap)
    return img


# ---------------------------------------------------------------- badan

def _kapsul(xx, yy, a, b, r):
    ax, ay = a
    bx, by = b
    px_, py_ = xx - ax, yy - ay
    dx, dy = bx - ax, by - ay
    h = np.clip((px_ * dx + py_ * dy) / (dx * dx + dy * dy + 1e-9), 0, 1)
    return np.hypot(px_ - dx * h, py_ - dy * h) - r


def _elips(xx, yy, c, rx, ry):
    return (np.hypot((xx - c[0]) / rx, (yy - c[1]) / ry) - 1.0) * min(rx, ry)


def _siluet(pose: dict) -> np.ndarray:
    """Jarak bertanda (negatif = di dalam) untuk gabungan bentuk badan."""
    yy, xx = np.mgrid[0:UKURAN, 0:UKURAN].astype(np.float32)
    cx = UKURAN / 2 - 0.5
    if pose["duduk"]:
        bentuk = [
            _elips(xx, yy, (cx, 41), 18, 12),
            _kapsul(xx, yy, (cx - 15, 32), (cx + 15, 32), 7.5),
            _elips(xx, yy, (cx, 24), 15, 12),
            _kapsul(xx, yy, (cx - 19, 52), (cx + 19, 52), 5.5),  # kaki bersila
        ]
    else:
        bentuk = [
            _elips(xx, yy, (cx, 35), 17, 15),
            _kapsul(xx, yy, (cx - 15, 25), (cx + 15, 25), 7.5),
            _elips(xx, yy, (cx, 17), 15, 12),
            _kapsul(xx, yy, (cx - 8, 46), (cx - 9, 55), 4.5),
            _kapsul(xx, yy, (cx + 8, 46), (cx + 9, 55), 4.5),
        ]
    for (ax, ay), (bx, by), _ in pose["lengan"]:
        bentuk.append(_kapsul(xx, yy, (cx + ax, ay), (cx + bx, by), 4.5))
    return np.minimum.reduce(bentuk)


def _bulu(jenis: dict, pose: dict, seed: int) -> np.ndarray:
    rng = np.random.default_rng(seed)
    gelap, dasar, terang = (np.array(rgba(w), dtype=np.uint8) for w in jenis["bulu"])
    jarak = _siluet(pose)
    # Tepi berumbai: geser batas sedikit dengan derau
    derau = rng.uniform(-1.2, 1.2, size=(UKURAN, UKURAN))
    derau = (derau + np.roll(derau, 1, axis=0)) / 2
    dalam = jarak < derau * 0.9
    yy, xx = np.mgrid[0:UKURAN, 0:UKURAN]
    warna = np.empty((UKURAN, UKURAN, 4), dtype=np.uint8)
    warna[:] = dasar
    # Sisi kanan bawah lebih gelap, cahaya datang dari kiri atas
    warna[(jarak > -2.5) & ((xx > UKURAN * 0.45) | (yy > 40))] = gelap
    # Helai bulu: garis vertikal pendek yang rapi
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
            sela = jarak[y0:y0 + panjang, x] < -2.5
            warna[y0:y0 + panjang, x][sela] = terang
    img = px.kanvas(UKURAN, UKURAN)
    img[dalam] = warna[dalam]
    return img


def _gimbal(img: np.ndarray, jenis: dict, tx: int, ty: int, seed: int) -> np.ndarray:
    """Rambut gimbal yang menjuntai dari sekitar topeng sampai ke bahu."""
    rng = np.random.default_rng(seed + 7)
    gelap, dasar, terang = (rgba(w) for w in jenis["bulu"])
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
        for y in range(max(0, ty - 4), ty + 1):
            if 0 <= x < UKURAN and img[y, x, 3] > 0:
                img[y, x] = gelap if (x + y) % 2 else dasar
    return img


def _cakar(img: np.ndarray, pose: dict) -> np.ndarray:
    cx = UKURAN / 2 - 0.5
    for (ax, ay), (bx, by), bercakar in pose["lengan"]:
        if not bercakar:
            continue
        ux, uy = bx - ax, by - ay
        n = math.hypot(ux, uy)
        ux, uy = ux / n, uy / n
        tx, ty = -uy, ux
        ex, ey = cx + bx + ux * 4.5, by + uy * 4.5
        for c in (-2, 0, 2):
            for t in range(2):
                x = int(round(ex + tx * c + ux * t))
                y = int(round(ey + ty * c + uy * t))
                if 0 <= x < UKURAN and 0 <= y < UKURAN:
                    img[y, x] = rgba("tulang_2" if t == 0 else "tulang_0")
    if not pose["duduk"]:
        for kx in (cx - 9, cx + 9):
            for c in (-3, 0, 3):
                x = int(round(kx + c))
                img[59, x] = rgba("tulang_1")
                img[60, x] = rgba("tulang_0")
    return img


# ---------------------------------------------------------------- atribut per peran

def _koin() -> np.ndarray:
    return px.garis_luar(px.dari_grid([".kk.", "kKkk", "kkkk", ".kk."], {"k": "kuning_2", "K": "kuning_3"}))


def _padi_emas() -> np.ndarray:
    """Seikat padi emas yang ditawarkan Genderuwo Kuning."""
    return px.garis_luar(px.dari_grid([
        "..y...y..",
        ".yYy.yYy.",
        "yYy.y.yYy",
        "y..yYy..y",
        "...yYy...",
        "....s....",
        "...sss...",
        "...rrr...",
        "....s....",
        "....s....",
    ], {"y": "kuning_2", "Y": "kuning_3", "s": "kuning_1", "r": "merah_1"}))


def _lapak() -> np.ndarray:
    """Lapak Genderuwo Hitam: tikar anyaman dengan kendi, brem, koin, dan karung."""
    lebar, tinggi = 56, 18
    img = px.kanvas(lebar, tinggi)
    for y in range(8, tinggi):
        tepi = (tinggi - 1 - y) // 2
        for x in range(tepi, lebar - tepi):
            garis = x % 4 == 0 or y % 3 == 0
            img[y, x] = rgba("bambu_0" if garis else ("bambu_2" if (x // 4 + y // 3) % 2 else "bambu_1"))
    kendi = px.dari_grid([
        "..aa..", ".aAAa.", "..aa..", ".aaaa.", "aaAaaa", "aaaaaa", ".aaaa.", "..aa..",
    ], {"a": "genteng_2", "A": "api_1"})
    brem = px.dari_grid(["wwww", "wWww", "WWWW"], {"w": "tulang_2", "W": "tulang_1"})
    karung = px.dari_grid([
        "...dd...", "..d..d..", ".bbbbbb.", "bbBbbbbb", "bbbbbBbb", "bBbbbbbb", "bbbbbbbb", ".bbbbbb.",
    ], {"d": "kayu_3", "b": "bambu_1", "B": "bambu_0"})
    img = px.tempel(img, px.garis_luar(kendi), 4, 2)
    img = px.tempel(img, px.garis_luar(brem), 14, 8)
    img = px.tempel(img, px.garis_luar(brem), 19, 9)
    img = px.tempel(img, px.garis_luar(brem), 16, 5)
    img = px.tempel(img, _koin(), 33, 9)
    img = px.tempel(img, _koin(), 36, 7)
    img = px.tempel(img, px.garis_luar(karung), 44, 2)
    return img


def _kendi() -> np.ndarray:
    return px.garis_luar(px.dari_grid([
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
    ], {"a": "genteng_2", "A": "api_1"}))


def _gada() -> np.ndarray:
    """Gada berkepala besar, berdiri tegak dengan kepala di tanah."""
    g = ["...dd....."] * 3 + ["...dD....."] + ["...dd....."] * 2 + ["...dD....."] + ["...dd....."] * 3 + [
        "..kkkkkk..",
        ".kKkkkkkk.",
        "kKkkkkkkkk",
        "llllllllll",
        "kkkkkkkkkk",
        "kKkkkkkkkk",
        "llllllllll",
        "kkkkkkkkkk",
        ".kkkkkkkk.",
        "..kkkkkk..",
    ]
    return px.garis_luar(px.dari_grid(g, {"k": "kayu_2", "K": "kayu_3", "l": "besi_1", "d": "kayu_1",
                                          "D": "kayu_0"}))


def _api() -> np.ndarray:
    return px.dari_grid(["..a..", ".aba.", ".bcb.", "abcba", ".bcb.", "..b.."],
                        {"a": "api_0", "b": "api_1", "c": "api_2"})


def _halo(img: np.ndarray) -> np.ndarray:
    """Pendar lembut di sekeliling badan, berpola selang-seling supaya tetap pixel art."""
    padat = img[:, :, 3] > 0
    luas = padat.copy()
    for _ in range(3):
        g = luas.copy()
        g[1:, :] |= luas[:-1, :]
        g[:-1, :] |= luas[1:, :]
        g[:, 1:] |= luas[:, :-1]
        g[:, :-1] |= luas[:, 1:]
        luas = g
    dekat = padat.copy()
    dekat[1:, :] |= padat[:-1, :]
    dekat[:-1, :] |= padat[1:, :]
    dekat[:, 1:] |= padat[:, :-1]
    dekat[:, :-1] |= padat[:, 1:]
    yy, xx = np.mgrid[0:UKURAN, 0:UKURAN]
    lapisan = px.kanvas(UKURAN, UKURAN)
    lapisan[luas & ~padat & ((xx + yy) % 2 == 0)] = rgba("bulan", 55)
    lapisan[dekat & ~padat] = rgba("bulan", 85)
    return px.tempel_di_belakang(img, lapisan)


def buat(nama: str) -> np.ndarray:
    jenis = JENIS[nama]
    pose = POSE[jenis["pose"]]
    cx = UKURAN // 2
    seed = sum(map(ord, nama))
    img = _bulu(jenis, pose, seed)
    tx, ty = cx - 12, pose["topeng_y"]
    img = _gimbal(img, jenis, tx, ty, seed)
    img = _cakar(img, pose)
    img = px.tempel(img, topeng(nama), tx, ty)

    if nama == "kuning":
        for i in range(-12, 13, 4):
            img = px.tempel(img, _koin(), cx + i - 2, 38 + abs(i) // 4)
        img = px.tempel(img, _padi_emas(), cx + 22, 20)
    elif nama == "hitam":
        img = px.tempel(img, _lapak(), cx - 28, 46)
    elif nama == "putih":
        img = px.tempel(img, _kendi(), cx - 5, 38)
    elif nama == "hijau":
        img = px.tempel(img, _gada(), cx - 5, 39)
        # Kedua tangan bertumpu di ujung gagang gada
        gelap, dasar, _ = (rgba(w) for w in jenis["bulu"])
        for x in range(cx - 4, cx + 4):
            for y in range(39, 43):
                img[y, x] = dasar if (x + y) % 3 else gelap

    img = px.garis_luar(img)

    if nama == "merah":
        for (x, y) in ((cx - 20, 4), (cx + 15, 2), (cx - 28, 20), (cx + 23, 18)):
            img = px.tempel(img, _api(), x, y)
    elif nama == "kuning":
        for (x, y) in ((cx + 21, 16), (cx + 31, 18), (cx + 28, 14), (cx + 31, 27), (cx + 19, 24)):
            if 0 <= x < UKURAN and 0 <= y < UKURAN:
                img[y, x] = rgba("bulan")
    elif nama == "putih":
        img = _halo(img)

    lebar_bayang = 54 if pose["duduk"] else 44
    img = px.tempel_di_belakang(img, px.bayangan(lebar_bayang, 8), cx - lebar_bayang // 2, 55)
    return img


if __name__ == "__main__":
    import sys
    keluar = sys.argv[1] if len(sys.argv) > 1 else "genderuwo_uji.png"
    gambar = [px.tempel(px.latar(UKURAN, UKURAN, "tanah_1"), buat(n)) for n in JENIS]
    px.simpan(px.perbesar(px.lembar(gambar, 5, 2), 5), keluar)
    print("tersimpan", keluar)
