"""Ubin 16x16, properti, dan ikon untuk area Kampung Mejayan.

Tekstur tanah, jalan, dan rumput dibuat prosedural dengan seed tetap, jadi hasilnya
selalu sama setiap kali skrip dijalankan. Properti dan ikon digambar sebagai grid.
"""

from __future__ import annotations

import numpy as np

import piksel as px
from palet import rgba

U = 16  # ukuran ubin


def _bercak(rng, img, warna, jumlah, ukuran=(1, 3)):
    for _ in range(jumlah):
        x, y = int(rng.integers(0, U)), int(rng.integers(0, U))
        w = int(rng.integers(ukuran[0], ukuran[1] + 1))
        h = max(1, w - 1)
        for dy in range(h):
            for dx in range(w):
                img[(y + dy) % U, (x + dx) % U] = rgba(warna)
    return img


def tanah(varian: int = 0) -> np.ndarray:
    rng = np.random.default_rng(100 + varian)
    img = px.latar(U, U, "tanah_1")
    _bercak(rng, img, "tanah_0", 6, (1, 3))
    _bercak(rng, img, "tanah_2", 4, (1, 2))
    if varian == 2:
        _bercak(rng, img, "tanah_3", 2, (1, 1))
    return img


def jalan(varian: int = 0) -> np.ndarray:
    rng = np.random.default_rng(200 + varian)
    img = px.latar(U, U, "jalan_0")
    _bercak(rng, img, "jalan_1", 7, (2, 3))
    _bercak(rng, img, "tanah_2", 3, (1, 2))
    for _ in range(3):  # kerikil
        x, y = int(rng.integers(1, U - 1)), int(rng.integers(1, U - 1))
        img[y, x] = rgba("jalan_2")
        img[y + 1, x] = rgba("tanah_1")
    return img


def rumput(varian: int = 0) -> np.ndarray:
    rng = np.random.default_rng(300 + varian)
    img = px.latar(U, U, "rumput_1")
    _bercak(rng, img, "rumput_0", 5, (2, 3))
    for _ in range(9):  # helai rumput
        x, y = int(rng.integers(0, U)), int(rng.integers(1, U))
        img[y, x] = rgba("rumput_2")
        img[y - 1, x] = rgba("rumput_3") if rng.random() < 0.5 else rgba("rumput_2")
    return img


def gedhek() -> np.ndarray:
    """Dinding anyaman bambu: blok 4x4 berselang-seling arah anyamannya."""
    img = px.kanvas(U, U)
    for y in range(U):
        for x in range(U):
            blok = ((x // 4) + (y // 4)) % 2
            garis = (y % 4 == 3) if blok == 0 else (x % 4 == 3)
            terang = (y % 4 == 0) if blok == 0 else (x % 4 == 0)
            img[y, x] = rgba("bambu_0" if garis else ("bambu_2" if terang else "bambu_1"))
    return img


def atap_dinding() -> np.ndarray:
    img = px.latar(U, U, "kayu_1")
    img[0, :] = rgba("kayu_3")
    img[1, :] = rgba("kayu_2")
    img[U - 1, :] = rgba("kayu_0")
    for x in range(0, U, 5):
        img[2:U - 1, x] = rgba("kayu_0")
    return img


def pagar_bambu() -> np.ndarray:
    g = [
        ".yy...yy...yy...",
        "byyB.byyB.byyB..",
        "bbbB.bbbB.bbbB..",
        "bybBbbybBbbybBbb",
        "yyyyyyyyyyyyyyyy",
        "bbbbbbbbbbbbbbbb",
        "bbbB.bbbB.bbbB..",
        "bybB.bybB.bybB..",
        "bbbB.bbbB.bbbB..",
        "bbbB.bbbB.bbbB..",
        "bybBbbybBbbybBbb",
        "yyyyyyyyyyyyyyyy",
        "bbbbbbbbbbbbbbbb",
        "bbbB.bbbB.bbbB..",
        "bybB.bybB.bybB..",
        "BBBB.BBBB.BBBB..",
    ]
    return px.dari_grid(g, {"b": "bambu_1", "B": "bambu_0", "y": "bambu_2"})


def batu() -> np.ndarray:
    g = [
        "................",
        "................",
        "................",
        "................",
        "................",
        "................",
        "......aaaa......",
        "....aaAAaaa.....",
        "...aAAaaaaab....",
        "...aAaaaaabb....",
        "..aaaaaaabbbb...",
        "..aaaaaabbbbb...",
        "...bbbbbbbbb....",
        "................",
        "................",
        "................",
    ]
    img = px.garis_luar(px.dari_grid(g, {"a": "jalan_1", "A": "jalan_2", "b": "jalan_0"}))
    return px.tempel_di_belakang(img, px.bayangan(12, 3), 2, 12)


def semak() -> np.ndarray:
    g = [
        "................",
        "................",
        "................",
        "................",
        ".....cc..cc.....",
        "...ccCcccCcc....",
        "..cCcccccccccc..",
        ".ccccCccccCcccc.",
        ".cCccccccccccdc.",
        "cccccCccdccccddc",
        "ccCcccccccccdddc",
        "ccccccddcccddddc",
        ".cddddddddddddd.",
        "..ddddddddddd...",
        "................",
        "................",
    ]
    img = px.garis_luar(px.dari_grid(g, {"c": "rumput_2", "C": "rumput_3", "d": "rumput_1"}))
    return px.tempel_di_belakang(img, px.bayangan(14, 3), 1, 12)


def oncor(fase: int = 0) -> np.ndarray:
    """Obor bambu 16x32, tiga frame nyala api."""
    api = [
        [
            "......a.........",
            ".....aba........",
            "....abcba.......",
            "....bcdcb.......",
            ".....cdc........",
        ],
        [
            ".......a........",
            "......aba.......",
            ".....abcba......",
            "....abcdcb......",
            ".....bcdc.......",
        ],
        [
            ".....a..........",
            "....aba..a......",
            "....bcbaba......",
            "....bcdcb.......",
            ".....cdc........",
        ],
    ][fase % 3]
    batang = [
        "....yyyyy.......",
        "....bBbbb.......",
        ".....bBb........",
    ] + [".....bBb........"] * 21 + [
        ".....bBb........",
        "....bbbbb.......",
        "................",
    ]
    g = api + batang
    img = px.dari_grid(g, {
        "a": "api_0", "b": "api_1", "c": "api_2", "d": "api_3",
        "y": "bambu_2", "B": "bambu_0",
    })
    # batang bambu memakai warna bambu, bukan api
    batang_img = px.dari_grid([("." * 16)] * 5 + batang, {"y": "bambu_2", "b": "bambu_1", "B": "bambu_0"})
    nyala = px.dari_grid(api + ["." * 16] * len(batang), {"a": "api_0", "b": "api_1", "c": "api_2", "d": "api_3"})
    img = px.garis_luar(batang_img)
    return px.tempel(img, nyala)


def pohon_beringin() -> np.ndarray:
    """Pohon beringin 48x64: tajuk gelap lebar, batang dengan akar gantung."""
    rng = np.random.default_rng(77)
    img = px.kanvas(48, 64)
    yy, xx = np.mgrid[0:64, 0:48]
    # tajuk: beberapa gumpalan elips
    gumpal = [(24, 18, 20, 13), (12, 24, 11, 9), (36, 24, 11, 9), (24, 28, 16, 8), (17, 12, 9, 7), (31, 12, 9, 7)]
    tajuk = np.zeros((64, 48), dtype=bool)
    for cx, cy, rx, ry in gumpal:
        tajuk |= ((xx - cx) / rx) ** 2 + ((yy - cy) / ry) ** 2 <= 1
    # batang
    batang = (np.abs(xx - 24) <= 4) & (yy >= 28) & (yy <= 58)
    batang |= (np.abs(xx - 24) <= 6) & (yy >= 54) & (yy <= 59)
    img[batang] = rgba("kayu_1")
    img[batang & (xx < 23)] = rgba("kayu_2")
    img[batang & (xx > 26)] = rgba("kayu_0")
    # akar gantung
    for x in (13, 16, 19, 29, 32, 35):
        panjang = int(rng.integers(10, 22))
        for y in range(30, 30 + panjang):
            img[y, x] = rgba("kayu_1") if y % 3 else rgba("kayu_0")
    # isi tajuk dengan gugus daun
    daun = np.where((xx + yy * 2) % 7 == 0, 1, 0) + np.where((xx * 3 + yy) % 11 == 0, 2, 0)
    for y, x in zip(*np.nonzero(tajuk)):
        warna = "rumput_1"
        if daun[y, x] == 1 or y > 26:
            warna = "rumput_0"
        if daun[y, x] == 2 and x < 28 and y < 22:
            warna = "rumput_2"
        if (x < 20 and y < 14 and (x + y) % 3 == 0):
            warna = "rumput_3"
        img[y, x] = rgba(warna)
    img = px.garis_luar(img)
    return px.tempel_di_belakang(img, px.bayangan(30, 6), 9, 56)


def rumah(lebar: int = 96, tinggi: int = 72) -> np.ndarray:
    """Fasad rumah limasan: atap genteng, dinding gedhek, pintu kayu, jendela menyala."""
    img = px.kanvas(lebar, tinggi)
    tinggi_atap = int(tinggi * 0.42)
    tengah = lebar // 2
    for y in range(tinggi_atap):
        lebar_baris = int(lebar * 0.3) + int((lebar * 0.7) * y / tinggi_atap)
        x0 = tengah - lebar_baris // 2
        for x in range(max(0, x0), min(lebar, x0 + lebar_baris)):
            baris_genteng = (y % 3 == 2)
            warna = "genteng_0" if baris_genteng else ("genteng_2" if x < tengah - 2 else "genteng_1")
            if y < 2:
                warna = "genteng_0"
            img[y, x] = rgba(warna)
    tepi = int(lebar * 0.09)
    g = gedhek()
    for y in range(tinggi_atap, tinggi - 2):
        for x in range(tepi, lebar - tepi):
            img[y, x] = g[y % U, x % U]
    for x in (tepi, tepi + 1, lebar - tepi - 2, lebar - tepi - 1, tengah - 1, tengah):
        img[tinggi_atap:tinggi - 2, x] = rgba("kayu_2" if x % 2 == 0 else "kayu_1")
    # pintu
    px0, px1 = tepi + int(lebar * 0.12), tepi + int(lebar * 0.12) + int(lebar * 0.17)
    for y in range(tinggi_atap + int(tinggi * 0.12), tinggi - 2):
        for x in range(px0, px1):
            img[y, x] = rgba("kayu_1" if (x - px0) % 5 else "kayu_0")
    img[(tinggi_atap + tinggi) // 2 + 4, px1 - 3] = rgba("kuning_2")
    # jendela berjeruji dengan cahaya pelita
    jx0, jy0 = tengah + int(lebar * 0.1), tinggi_atap + int(tinggi * 0.1)
    jx1, jy1 = jx0 + int(lebar * 0.18), jy0 + int(tinggi * 0.16)
    for y in range(jy0, jy1):
        for x in range(jx0, jx1):
            bingkai = y in (jy0, jy1 - 1) or x in (jx0, jx1 - 1)
            jeruji = (x - jx0) % 4 == 0 or y == (jy0 + jy1) // 2
            img[y, x] = rgba("kayu_0" if (bingkai or jeruji) else ("api_2" if (x + y) % 5 else "api_1"))
    img[tinggi - 2:tinggi, tepi - 2:lebar - tepi + 2] = rgba("kayu_0")
    return px.garis_luar(img)


def kunang_kunang(fase: int) -> np.ndarray:
    """Penanda ketukan: kunang-kunang 8x8 yang berdenyut (fase 0 = tepat di ketukan)."""
    bentuk = [
        ["...aa...", "..abba..", ".abccba.", "abcddcba", "abcddcba", ".abccba.", "..abba..", "...aa..."],
        ["........", "...aa...", "..abba..", ".abccba.", ".abccba.", "..abba..", "...aa...", "........"],
        ["........", "........", "...aa...", "..abba..", "..abba..", "...aa...", "........", "........"],
        ["........", "........", "........", "...ab...", "...ba...", "........", "........", "........"],
    ][fase % 4]
    return px.dari_grid(bentuk, {
        "a": rgba("kunang_0", 90), "b": rgba("kunang_0", 200), "c": "kunang_1", "d": "bulan",
    })


def kelopak_mawar() -> np.ndarray:
    return px.garis_luar(px.dari_grid([
        "........",
        "...cc...",
        "..cbbc..",
        ".cbaabc.",
        ".cbaab..",
        "..cbb...",
        "...c....",
        "........",
    ], {"a": "mawar_2", "b": "mawar_1", "c": "mawar_0"}))


def koin() -> np.ndarray:
    return px.garis_luar(px.dari_grid([
        "........",
        "..aaaa..",
        ".abbbba.",
        ".ab..ba.",
        ".ab..ba.",
        ".abbbba.",
        "..aaaa..",
        "........",
    ], {"a": "kuning_1", "b": "kuning_3"}))


def ikon_kendang() -> np.ndarray:
    return px.garis_luar(px.dari_grid([
        "................",
        "................",
        "...aa......aa...",
        "..abba....abba..",
        ".abccbkkkkbccba.",
        ".abccbkKkkbccba.",
        "abcccbkkKkbcccba",
        "abcccbkkkKbcccba",
        "abcccbKkkkbcccba",
        "abcccbkKkkbcccba",
        ".abccbkkKkbccba.",
        ".abccbkkkkbccba.",
        "..abba....abba..",
        "...aa......aa...",
        "................",
        "................",
    ], {"a": "kayu_0", "b": "kayu_2", "c": "tulang_1", "k": "kayu_3", "K": "tulang_2"}))


def ikon_gong() -> np.ndarray:
    return px.garis_luar(px.dari_grid([
        "..dd........dd..",
        "..dd........dd..",
        "..ddddddddddddd.",
        "..d..aaaaaa..d..",
        "..d.abbbbbba.d..",
        "..dabbccccbbad..",
        "..dabccddccbad..",
        "..dabcdeedcbad..",
        "..dabcdeedcbad..",
        "..dabccddccbad..",
        "..dabbccccbbad..",
        "..d.abbbbbba.d..",
        "..d..aaaaaa..d..",
        "..d..........d..",
        ".ddd........ddd.",
        "................",
    ], {"a": "kuning_0", "b": "kuning_1", "c": "kuning_2", "d": "kayu_2", "e": "kuning_3"}))


def ikon_korek() -> np.ndarray:
    """Korek: kayu persegi dengan tangkai bergerigi yang digesek."""
    return px.garis_luar(px.dari_grid([
        "................",
        "..aaaaaaaa......",
        "..abbbbbba......",
        "..abccccba......",
        "..abccccba......",
        "..abccccba......",
        "..abbbbbba......",
        "..aaaaaaaa......",
        "......dede......",
        "......eded......",
        "......dede......",
        "......eded......",
        "......dede......",
        "......eded......",
        "......dddd......",
        "................",
    ], {"a": "kayu_1", "b": "kayu_2", "c": "kayu_3", "d": "kayu_2", "e": "kayu_0"}))
