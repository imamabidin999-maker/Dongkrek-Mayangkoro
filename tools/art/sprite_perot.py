"""Sprite Roro Perot, 32x32, sudut pandang 3/4.

Perot separuh wewe (Wewe Putih): kebaya putih, rambut hitam panjang terurai,
sampur merah di pinggang, jarik batik, kaki telanjang, keris di tangan kanan.
Ciri "Perot" diwujudkan lewat senyum miring yang mengejek, bukan bentuk mulut
yang dijadikan bahan ejekan (aturan budaya di CLAUDE.md).

Grid di bawah hanya berisi isian warna. Garis luar ditambahkan otomatis.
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
    "m": "merah_1",
    "M": "merah_0",
    "w": "putih_2",
    "W": "putih_1",
    "q": "putih_0",
    "o": "kuning_3",
    "r": "merah_2",
    "R": "merah_1",
    "p": "merah_3",
    "b": "batik_1",
    "B": "batik_0",
    "y": "batik_2",
    "k": "besi_1",
    "l": "besi_2",
    "d": "kayu_2",
}

# Menghadap bawah (ke arah kamera), diam.
DEPAN_DIAM = [
    "................................",
    "................................",
    ".............hhhhhh.............",
    "...........hhHHHhhhhh...........",
    "..........hhHHHhhhhhff..........",
    ".........hhHHhhhhhhhfFh.........",
    ".........hhhhhhsshhhhhh.........",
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


# Menghadap kanan. Menghadap kiri cukup dicerminkan.
SAMPING_DIAM = [
    "................................",
    "................................",
    "............hhhhhh..............",
    "..........hhHHHhhhhh............",
    ".........hhHHHhhhhhhh...........",
    "........hhhHHhhhhhhhh...........",
    "........hhhhhhhhhhhhhh..........",
    "........hhhhhhhhhhsss...........",
    "........hhhhhhhhhsssss..........",
    "........hhhhhhhhsssess..........",
    "........hhhhhhhhsssesss.........",
    "........hhhhhhhhSsssss..........",
    "........hhhhhhhhSsssMs..........",
    "........hhhhhhhhSsssS...........",
    "........hhhhhhwwSSww............",
    "........hhhhhwwwwwww............",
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

KOSONG = "." * 32

# Kaki untuk siklus jalan: (baris 28 saat badan naik, baris 29, baris 30).
KAKI_JALAN = {
    "depan": [
        (None, ".................SS.............", "............ss.................."),
        (".............ss..ss.............", ".............ss..ss.............", KOSONG),
        (None, ".............SS.................", "..................ss............"),
        (".............ss..ss.............", ".............ss..ss.............", KOSONG),
    ],
    "belakang": [
        (None, "............SS..................", ".................SS............."),
        (".............SS..SS.............", ".............SS..SS.............", KOSONG),
        (None, "..................SS............", ".............SS................."),
        (".............SS..SS.............", ".............SS..SS.............", KOSONG),
    ],
    "samping": [
        (None, "...........SS.....sss...........", KOSONG),
        ("..............ss................", "..............sss...............", KOSONG),
        (None, "...........ss.....SSS...........", KOSONG),
        ("..............ss................", "..............sss...............", KOSONG),
    ],
}
GOYANG_JARIK = [-1, 0, 1, 0]


def _geser_teks(b: str, dx: int) -> str:
    if dx > 0:
        return "." * dx + b[:-dx]
    if dx < 0:
        return b[-dx:] + "." * (-dx)
    return b


def jalan(grid: list[str], arah: str, fase: int) -> list[str]:
    """Bentuk frame jalan ke-`fase` (0..3) dari pose diam."""
    baris = list(grid)
    naik, kaki29, kaki30 = KAKI_JALAN[arah][fase]
    if naik is not None:
        baris = baris[1:29] + [naik]
    else:
        baris = baris[:29]
    goyang = GOYANG_JARIK[fase] if arah != "samping" else 0
    for i in (26, 27):
        baris[i] = _geser_teks(baris[i], goyang)
    return baris + [kaki29, kaki30, KOSONG]


def dash(grid: list[str]) -> list[str]:
    """Pose dash menghadap kanan: badan condong, rambut dan sampur tertinggal."""
    baris = jalan(grid, "samping", 0)
    hasil = []
    for y, b in enumerate(baris):
        condong = max(0, (24 - y) // 7) if y < 29 else 0
        b = _geser_teks(b, condong)
        if 5 <= y <= 20 and "h" in b:
            kiri = b.index("h")
            panjang = 3 if 9 <= y <= 17 else 2
            mulai = max(0, kiri - panjang)
            b = b[:mulai] + "h" * (kiri - mulai) + b[kiri:]
        if 21 <= y <= 23:
            b = "......" + "rRr" + b[9:] if y == 21 else ".......RR" + b[9:]
        hasil.append(b)
    return hasil

def jadi(grid: list[str], bayang: bool = True) -> np.ndarray:
    img = px.garis_luar(px.dari_grid(grid, PETA))
    if bayang:
        img = px.tempel_di_belakang(img, px.bayangan(14, 4), 9, 28)
    return img


if __name__ == "__main__":
    import sys
    keluar = sys.argv[1] if len(sys.argv) > 1 else "perot_uji.png"
    f = jadi(DEPAN_DIAM)
    bg = px.latar(32, 32, "tanah_1")
    px.simpan(px.perbesar(px.tempel(bg, f), 12), keluar)
    print("tersimpan", keluar)
