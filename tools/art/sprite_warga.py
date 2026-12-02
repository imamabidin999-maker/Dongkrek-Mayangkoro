"""Sprite warga pendopo, 32x32, menghadap kamera.

Eyang Palang: sesepuh yang berwibawa. Blangkon batik, beskap gelap berkancing
emas, jenggot dan alis putih, bertongkat. Tokoh ini punya keturunan nyata,
jadi penampilannya harus terhormat (lihat aturan budaya di CLAUDE.md).

Pak Ronda: penjaga pos ronda yang selalu ketiduran. Berpeci, berselimut sarung
kotak-kotak, membawa kentongan bambu. Lucunya dari kebiasaannya, bukan dari
fisiknya.
"""

from __future__ import annotations

import numpy as np

import piksel as px
from palet import rgba

PETA_EYANG = {
    "b": "batik_0", "B": "batik_1", "y": "batik_2",
    "c": "kulit_tua", "C": "kulit_tua_b",
    "u": "uban_1", "U": "uban_0",
    "e": "garis",
    "l": "lurik_0", "L": "lurik_1",
    "o": "kuning_2",
    "j": "batik_1", "J": "batik_0", "Y": "batik_2",
    "d": "kayu_2", "D": "kayu_1",
    "s": "hitam_1",
}

EYANG = [
    "................................",
    "................................",
    "............bbbbbbbb............",
    "...........bBybBybByb...........",
    "..........bbBybBybBybb..........",
    "..........bbbbbbbbbbbb..........",
    "..........uuccccccccuu..........",
    "..........uUcuuccuucUu..........",
    "..........uUceccccecUu..........",
    "..........uUCcccCccCUu..........",
    "..........uUcuuuuuucUu..........",
    "..........UuuUuuuuUuuU..........",
    "...........uuuuUUuuuu...........",
    "............uuuUUuuu............",
    ".........lllluuUUuullll.........",
    ".......DLllllluUUullllll........",
    ".......dLlllllluUlllllll........",
    ".......dLllllllllllollll........",
    ".......dLlllllllllllllll........",
    ".......dcclllllllllollll........",
    ".......dCCllllllllllllll........",
    ".......d..llllloolllllcc........",
    ".......d..jjjjjjjjjjjjCC........",
    ".......d..jjYjjJjjYjjj..........",
    ".......d..jjjjjJjjjjjj..........",
    ".......d..jYjjjJjjjYjj..........",
    ".......d..jjjjjJjjjjjj..........",
    ".......d..jjjYjJjYjjjj..........",
    ".......d..JjjjjJjjjjjJ..........",
    ".......D....sss..sss............",
    "................................",
    "................................",
]

PETA_RONDA = {
    "p": "hitam_1", "P": "hitam_2",
    "h": "rambut_0",
    "c": "kulit_sawo", "C": "kulit_sawo_b",
    "e": "garis", "m": "merah_0",
    "S": "hijau_1",  # diganti pola sarung kotak-kotak
    "n": "malam_3",
    "b": "bambu_1", "B": "bambu_0", "y": "bambu_2",
    "d": "kayu_1",
}

RONDA = [
    "................................",
    "................................",
    "............pppppppp............",
    "...........pPPppppppp...........",
    "...........pppppppppp...........",
    "...........hcccccccch...........",
    "...........hcccccccch...........",
    "...........cceecceecc...........",
    "...........CccccCcccC...........",
    "...........CcccmmcccC...........",
    "............CcCcCccC............",
    "..............CCCC..............",
    "..........SSSSSSSSSSSS..........",
    ".........SSSSSSSSSSSSSS.........",
    ".........SSSSSSSSSSSSSS.........",
    ".........SSSSSSSSSSSSSS.........",
    ".........SSSSSSSSSSSSSS.........",
    ".........SSSSSSSSSSSSSS.........",
    "........cSSSSSSSSSSSSSS.........",
    "........cSSSSSSSSSSSSSS.........",
    "......yyy.SSSSSSSSSSSS..........",
    "......bbb..nnnnnnnnnn...........",
    "......bBb..nnnn..nnnn...........",
    "......bBb..nnnn..nnnn...........",
    "......bBb..nnnn..nnnn...........",
    "......bbb..nnnn..nnnn...........",
    "......yyy..nnnn..nnnn...........",
    "...........nnnn..nnnn...........",
    "...........cccc..cccc...........",
    "...........dddd..dddd...........",
    "................................",
    "................................",
]


def _sarung(img: np.ndarray) -> np.ndarray:
    """Ganti area sarung dengan pola kotak-kotak hijau bergaris merah."""
    dasar = rgba("hijau_1")
    cocok = np.all(img == np.array(dasar, dtype=np.uint8), axis=-1)
    hasil = img.copy()
    for y, x in zip(*np.nonzero(cocok)):
        if x % 4 == 3 or y % 4 == 3:
            hasil[y, x] = rgba("merah_1")
        elif x % 4 == 1 or y % 4 == 1:
            hasil[y, x] = rgba("hijau_0")
        else:
            hasil[y, x] = rgba("hijau_2") if (x + y) % 8 == 0 else dasar
    return hasil


def eyang() -> np.ndarray:
    img = px.garis_luar(px.dari_grid(EYANG, PETA_EYANG))
    return px.tempel_di_belakang(img, px.bayangan(14, 4), 9, 28)


def ronda() -> np.ndarray:
    img = _sarung(px.dari_grid(RONDA, PETA_RONDA))
    img = px.garis_luar(img)
    return px.tempel_di_belakang(img, px.bayangan(14, 4), 9, 28)


if __name__ == "__main__":
    import sys
    keluar = sys.argv[1] if len(sys.argv) > 1 else "warga_uji.png"
    gambar = [px.tempel(px.latar(32, 32, "tanah_1"), f) for f in (eyang(), ronda())]
    px.simpan(px.perbesar(px.lembar(gambar, 2, 2), 10), keluar)
    print("tersimpan", keluar)
