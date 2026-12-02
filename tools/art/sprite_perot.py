"""Sprite Roro Perot, 32x32, sudut pandang 3/4, delapan arah.

Perot separuh wewe (Wewe Putih): kebaya putih, rambut hitam panjang terurai,
sampur merah di pinggang, jarik batik, kaki telanjang, keris di tangan kanan.
Ciri "Perot" diwujudkan lewat senyum miring yang mengejek, bukan bentuk mulut
yang dijadikan bahan ejekan (aturan budaya di CLAUDE.md).

Lima pose digambar tangan: depan, serong depan, samping, serong belakang, dan
belakang. Tiga arah sisanya (kiri, serong kiri depan, serong kiri belakang)
adalah cerminan. Wajah tampak samping sengaja dibuat tetap di dalam bulatan
kepala dengan hidung satu piksel, supaya tidak terlihat menjorok ke depan.

Grid hanya berisi isian warna. Garis luar ditambahkan otomatis.
"""

from __future__ import annotations

import numpy as np

import piksel as px

PETA = {
    "h": "rambut_0",
    "H": "rambut_1",
    "f": "mawar_1",
    "F": "mawar_0",
    "s": "kulit_pucat",
    "S": "kulit_pucat_b",
    "e": "garis",
    "M": "merah_0",
    "w": "putih_2",
    "W": "putih_1",
    "q": "putih_0",
    "o": "kuning_3",
    "r": "merah_2",
    "R": "merah_1",
    "b": "batik_1",
    "B": "batik_0",
    "y": "batik_2",
    "k": "besi_1",
    "l": "besi_2",
}

# Menghadap bawah (ke arah kamera).
DEPAN_DIAM = [
    "................................",
    "................................",
    ".............hhhhhh.............",
    "...........hhHHHhhhhh...........",
    "..........hhHHHhhhhhff..........",
    ".........hhHHhhhhhhhfFh.........",
    ".........hhhhhhhhhhhhhh.........",
    ".........hhhhhsssshhhhh.........",
    ".........hhhhsssssshhhh.........",
    ".........hhhsesssseshhh.........",
    ".........hhhsesssseshhh.........",
    ".........hhhSssssMsShhh.........",
    ".........hhhSsssMssShhh.........",
    ".........hhhhSssssShhhh.........",
    ".........hwwwwSssSwwwwh.........",
    ".........hwwwwwsswwwwwh.........",
    ".........hwWwwwowwwWWqh.........",
    ".........hwWwwwwwwwWWqh.........",
    ".........hwWwwwwwwwWWqh.........",
    ".........hwWwwwwwwwWWqh.........",
    "..........wWwwwwwwwWWq..........",
    "..........ssrrrrrrRrss..........",
    "..........ssbbbbbbrRss..........",
    "..........o.bbybbyrR............",
    ".........k..bbbBbbrR............",
    "..........l.ybbBybrR............",
    ".........k..bbbBbbRR............",
    ".........k.bbybBbbybb...........",
    ".........l.BbbbBbbbbB...........",
    ".............ss..ss.............",
    "................................",
    "................................",
]

# Serong depan: menghadap kanan bawah. Wajah bergeser ke kanan, lengan kanan
# Perot (sisi kiri layar) lebih kelihatan, lengan kirinya agak tertutup badan.
DEPAN_SAMPING_DIAM = [
    "................................",
    "................................",
    ".............hhhhhh.............",
    "...........hhHHHhhhhh...........",
    "..........hhHHHhhhhhff..........",
    ".........hhHHhhhhhhhfFh.........",
    ".........hhhhhhhhhhhhhh.........",
    ".........hhhhhhsssshhhh.........",
    ".........hhhhhssssssshh.........",
    ".........hhhhsesssseshh.........",
    ".........hhhhsesssseshh.........",
    ".........hhhhSssssMsShh.........",
    ".........hhhhSsssMssShh.........",
    ".........hhhhhSssssShhh.........",
    ".........hwwwwwwSssSwwh.........",
    ".........hwwwwwwwsswwwh.........",
    ".........hwWwwwwwwowwWh.........",
    ".........hwWwwwwwwwwWqh.........",
    ".........hwWwwwwwwwwWqh.........",
    ".........hwWwwwwwwwwWqh.........",
    "..........wWwwwwwwwwWq..........",
    "..........ssrrrrrrrRrS..........",
    "..........ssbbbbbbbrR...........",
    "..........o.bbybbybrR...........",
    ".........k..bbbbBbbrR...........",
    "..........l.ybbbBybrR...........",
    ".........k..bbbbBbbRR...........",
    ".........k.bbybbBbybb...........",
    ".........l.BbbbbBbbbB...........",
    ".............ss...ss............",
    "................................",
    "................................",
]

# Menghadap kanan. Menghadap kiri cukup dicerminkan.
SAMPING_DIAM = [
    "................................",
    "................................",
    "............hhhhhhh.............",
    "..........hhHHHhhhhhh...........",
    ".........hhHHHhhhhhhhh..........",
    ".........hhhHHhhhhhhhh..........",
    "........hhhhhhhhhhhhhh..........",
    "........hhhhhhhhhhsss...........",
    "........hhhhhhhhhssss...........",
    "........hhhhhhhhssess...........",
    "........hhhhhhhhssesss..........",
    "........hhhhhhhhSssss...........",
    "........hhhhhhhhSssMs...........",
    "........hhhhhhhhSsss............",
    "........hhhhhhhwwSSw............",
    "........hhhhhhwwwwwww...........",
    "........hhhhhWWWwWww............",
    "........hhhhhWWWwWww............",
    "........hhhhhWWWwWww............",
    "........hhhhhWWWwWww............",
    ".........hhhhWWWwWww............",
    "............Rrrrssrr............",
    "...........R.bbbssob............",
    "...........R.bbybbyk............",
    ".............bbbBbbbl...........",
    ".............ybbBbyb.k..........",
    ".............bbbBbbb..l.........",
    "............bbybBbbyb...........",
    "............BbbbBbbbB...........",
    ".............ss..sss............",
    "................................",
    "................................",
]

# Serong belakang: menghadap kanan atas. Sebagian pipi tampak di tepi kanan.
BELAKANG_SAMPING_DIAM = [
    "................................",
    "................................",
    ".............hhhhhh.............",
    "...........fhHHHhhhhh...........",
    "..........FfHHHhhhhhhh..........",
    ".........hhHHhhhhhhhhhh.........",
    ".........hhhhhhhhhhhhhh.........",
    ".........hhHhhhhhhhhhhh.........",
    ".........hhHhhhhhhhhhsh.........",
    ".........hhhHhhhhhhhhsh.........",
    ".........hhhHhhhhhhhhSh.........",
    ".........hhhhHhhhhhhhSh.........",
    ".........hhhhHhhhhhhhhh.........",
    ".........hhhhhhhhhhhhhh.........",
    "..........wwhhhhhhhhwW..........",
    "..........wWhhhhhhhhWq..........",
    "..........wWhhHhhHhhWq..........",
    "..........wWhhHhhHhhWq..........",
    "..........wWwhhhhhhwWq..........",
    "..........wWwwhhhhwwWq..........",
    "..........wWwwwhhwwwWq..........",
    "..........ssrRRrrrrrss..........",
    "..........ssbrRbbbbbss..........",
    "............brRybbyb.o..........",
    "............bRRbbbbb..k.........",
    "............ybbBbbby.l..........",
    "............bbbBbbbb..k.........",
    "...........bbybBbbybb.k.........",
    "...........BbbbBbbbbB.l.........",
    ".............SS...SS............",
    "................................",
    "................................",
]

# Menghadap atas (membelakangi kamera).
BELAKANG_DIAM = [
    "................................",
    "................................",
    ".............hhhhhh.............",
    "...........hhHHHhhhhh...........",
    "..........ffHHHhhhhhhh..........",
    ".........hFfHHhhhhhhhhh.........",
    ".........hhhhhhhhhhhhhh.........",
    ".........hhHhhhhhhhhHhh.........",
    ".........hhHhhhhhhhhHhh.........",
    ".........hhhHhhhhhhHhhh.........",
    ".........hhhHhhhhhhHhhh.........",
    ".........hhhhHhhhhHhhhh.........",
    ".........hhhhHhhhhHhhhh.........",
    ".........hhhhhhhhhhhhhh.........",
    "..........wwhhhhhhhhww..........",
    "..........wwhhhhhhhhWq..........",
    "..........wWhhHhhHhhWq..........",
    "..........wWhhHhhHhhWq..........",
    "..........wWwhhhhhhwWq..........",
    "..........wWwwhhhhwwWq..........",
    "..........wWwwwhhwwwWq..........",
    "..........ssrrrRRrrrss..........",
    "..........ssbbbrRbbbss..........",
    "............bbyrRybb.o..........",
    "............bbbrRbbb..k.........",
    "............ybbRRbby.l..........",
    "............bbbBbbbb..k.........",
    "...........bbybBbbybb.k.........",
    "...........BbbbBbbbbB.l.........",
    ".............SS..SS.............",
    "................................",
    "................................",
]

POSE = {
    "depan": DEPAN_DIAM,
    "depan_samping": DEPAN_SAMPING_DIAM,
    "samping": SAMPING_DIAM,
    "belakang_samping": BELAKANG_SAMPING_DIAM,
    "belakang": BELAKANG_DIAM,
}

# Delapan arah dalam urutan baris lembar sprite: (nama arah, pose dasar, dicerminkan?)
ARAH_8 = [
    ("bawah", "depan", False),
    ("bawah_kanan", "depan_samping", False),
    ("kanan", "samping", False),
    ("atas_kanan", "belakang_samping", False),
    ("atas", "belakang", False),
    ("atas_kiri", "belakang_samping", True),
    ("kiri", "samping", True),
    ("bawah_kiri", "depan_samping", True),
]

KOSONG = "." * 32

# Kaki untuk siklus jalan: (baris 28 saat badan naik atau None, baris 29, baris 30).
KAKI_JALAN = {
    "depan": [
        (None, ".................SS.............", "............ss.................."),
        (".............ss..ss.............", ".............ss..ss.............", KOSONG),
        (None, ".............SS.................", "..................ss............"),
        (".............ss..ss.............", ".............ss..ss.............", KOSONG),
    ],
    "depan_samping": [
        (None, "..................SS............", ".............ss................."),
        (".............ss...ss............", ".............ss...ss............", KOSONG),
        (None, ".............SS.................", "..................ss............"),
        (".............ss...ss............", ".............ss...ss............", KOSONG),
    ],
    "samping": [
        (None, "...........SS.....sss...........", KOSONG),
        ("..............ss................", "..............sss...............", KOSONG),
        (None, "...........ss.....SSS...........", KOSONG),
        ("..............ss................", "..............sss...............", KOSONG),
    ],
    "belakang_samping": [
        (None, "............SS..................", "..................SS............"),
        (".............SS...SS............", ".............SS...SS............", KOSONG),
        (None, "..................SS............", ".............SS................."),
        (".............SS...SS............", ".............SS...SS............", KOSONG),
    ],
    "belakang": [
        (None, "............SS..................", ".................SS............."),
        (".............SS..SS.............", ".............SS..SS.............", KOSONG),
        (None, "..................SS............", ".............SS................."),
        (".............SS..SS.............", ".............SS..SS.............", KOSONG),
    ],
}
GOYANG_JARIK = [-1, 0, 1, 0]
ARAH_GERAK = {
    "depan": (0, 1), "depan_samping": (1, 1), "samping": (1, 0),
    "belakang_samping": (1, -1), "belakang": (0, -1),
}


def _geser_teks(b: str, dx: int) -> str:
    if dx > 0:
        return "." * dx + b[:-dx]
    if dx < 0:
        return b[-dx:] + "." * (-dx)
    return b


def jalan(grid: list[str], pose: str, fase: int) -> list[str]:
    """Frame jalan ke-`fase` (0..3) dari pose diam."""
    baris = list(grid)
    naik, kaki29, kaki30 = KAKI_JALAN[pose][fase]
    baris = baris[1:29] + [naik] if naik is not None else baris[:29]
    goyang = GOYANG_JARIK[fase] if pose != "samping" else 0
    for i in (26, 27):
        baris[i] = _geser_teks(baris[i], goyang)
    return baris + [kaki29, kaki30, KOSONG]


def dash(grid: list[str], pose: str) -> list[str]:
    """Pose dash: kepala condong satu piksel searah gerak, rambut tertinggal di belakang."""
    baris = jalan(grid, pose, 0)
    dx, dy = ARAH_GERAK[pose]
    hasil = []
    for y, b in enumerate(baris):
        if y < 14 and dx:
            b = _geser_teks(b, dx)
        if dx > 0 and 5 <= y <= 20 and "h" in b:
            kiri = b.index("h")
            panjang = 2 if 8 <= y <= 17 else 1
            mulai = max(0, kiri - panjang)
            b = b[:mulai] + "h" * (kiri - mulai) + b[kiri:]
        if pose == "samping" and y in (21, 22) and "r" in b:
            kiri = b.index("r")
            b = b[:kiri - 3] + "rRR" + b[kiri:]
        hasil.append(b)
    if dy > 0:
        # Dash ke arah kamera: ujung rambut terangkat di atas kepala
        atas = hasil[2]
        hasil[1] = "".join("h" if c == "h" and 13 <= i <= 18 else "." for i, c in enumerate(atas))
    return hasil


def jadi(grid: list[str], bayang: bool = True) -> np.ndarray:
    img = px.garis_luar(px.dari_grid(grid, PETA))
    if bayang:
        img = px.tempel_di_belakang(img, px.bayangan(14, 4), 9, 28)
    return img


def frame(arah: str, animasi: str, fase: int = 0) -> np.ndarray:
    """Satu frame untuk arah 8 mata angin ('bawah', 'kanan', ...) dan animasi diam/jalan/dash."""
    pose, cermin = next((p, c) for (a, p, c) in ARAH_8 if a == arah)
    grid = POSE[pose]
    if animasi == "jalan":
        grid = jalan(grid, pose, fase)
    elif animasi == "dash":
        grid = dash(grid, pose)
    elif animasi != "diam":
        raise ValueError(f"animasi tidak dikenal: {animasi}")
    img = jadi(grid)
    return px.cermin(img) if cermin else img


def _periksa() -> None:
    for nama, g in POSE.items():
        assert len(g) == 32 and all(len(b) == 32 for b in g), nama
        for f in range(4):
            assert all(len(b) == 32 for b in jalan(g, nama, f)), (nama, f)
        assert all(len(b) == 32 for b in dash(g, nama)), nama


_periksa()
