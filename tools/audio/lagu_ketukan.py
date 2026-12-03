"""Lagu sementara yang hanya berisi bunyi dung dan krek, untuk menguji tempo dan kalibrasi.

- ketukan_<bpm>: dung (bedug + kendang dhe) di ketukan 1 dan 3, kendang tak di
  ketukan 2 dan 4, dan krek (korek) di sela setiap ketukan. Polanya sama dengan
  sasaran Dung dan Krek di game, jadi enak dipakai untuk merasakan tempo lain.
- kalibrasi_<bpm>: kendang dhe dan kentongan di setiap ketukan, sedikit lebih
  keras di ketukan 1. Dipakai layar kalibrasi, jadi bunyinya pendek dan tegas.
"""

from __future__ import annotations

import instrumen as I
from sekuens import Lagu, Trek


def buat_ketukan(bpm: int, birama: int = 8) -> Lagu:
    lagu = Lagu("ketukan", bpm=bpm, birama=birama, seed=bpm)
    lagu.tambah_trek(
        Trek("bedug", 0.80, 0.0, 0.10, "dongkrek"),
        Trek("kendang", 0.70, -0.15, 0.08, "dongkrek"),
        Trek("korek", 1.00, 0.30, 0.10, "dongkrek"),
    )
    bedug = I.bedug()
    dhe = I.kendang("dhe")
    tak = I.kendang("tak")
    krek = I.korek()
    for b in range(birama):
        lagu.pola("bedug", b, "D.......D.......", {"D": (bedug, 1.0)})
        lagu.pola("kendang", b, "D...t...D...t...", {"D": (dhe, 1.0), "t": (tak, 0.9)})
        lagu.pola("korek", b, "..K...K...K...K.", {"K": (krek, 1.0)})
    return lagu


def buat_kalibrasi(bpm: int = 100, birama: int = 8) -> Lagu:
    lagu = Lagu("kalibrasi", bpm=bpm, birama=birama, seed=5)
    lagu.tambah_trek(
        Trek("kendang", 0.90, 0.0, 0.05, "dongkrek"),
        Trek("kentongan", 0.50, 0.0, 0.05, "dongkrek"),
    )
    dhe = I.kendang("dhe")
    tok = I.kentongan()
    for b in range(birama):
        lagu.pola("kendang", b, "D...d...d...d...", {"D": (dhe, 1.0), "d": (dhe, 0.75)}, variasi=0.0)
        lagu.pola("kentongan", b, "o...o...o...o...", {"o": (tok, 1.0)}, variasi=0.0)
    return lagu
