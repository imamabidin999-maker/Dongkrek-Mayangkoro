"""Lagu ruang pertarungan Kampung Mejayan, 100 BPM, 32 birama, loop mulus.

Rasa yang dikejar: arak-arakan Dongkrek di malam pagebluk yang dipadukan
dengan ketukan modern (GDD bagian Visual dan Audio).

Peran ritme untuk gameplay:
- "Dung" (bedug + kendang dhe) selalu di ketukan kuat 1 dan 3.
- "Krek" (korek) selalu di sela ketukan (and), jadi pemain bisa belajar
  bahwa Krek jatuh di antara ketukan.
- Struktur gong-kenong-kempul memakai pola mirip lancaran 16 ketukan, digeser
  supaya gong jatuh di ketukan pertama siklus. Ini interpretasi kita dan
  perlu dicek ke sanggar (lihat docs/CEK-BUDAYA.md).

Satu gongan = 4 birama. Lagu ini 8 gongan:
1 buka, 2 kendang masuk, 3 melodi A, 4 melodi B, 5-6 rame, 7 turun dan titir, 8 kembali penuh.
"""

from __future__ import annotations

import instrumen as I
from sekuens import Lagu, Trek, frek, lagu_ke_oktaf

BPM = 100
GONG_NADA = 6

# Balungan 16 ketukan per gongan. Indeks 0 jatuh bersama gong.
BALUNGAN_A = [6, 5, 3, 5, 6, 1, 6, 5, 3, 5, 3, 2, 1, 2, 3, 5]
BALUNGAN_B = [6, 6, 1, 2, 3, 2, 1, 6, 5, 6, 1, 6, 5, 3, 2, 3]


def buat() -> Lagu:
    lagu = Lagu("kampung_mejayan", bpm=BPM, birama=32, seed=17)
    lagu.tambah_trek(
        Trek("bedug", 0.80, 0.0, 0.15, "dongkrek"),
        Trek("kendang", 0.70, -0.15, 0.10, "dongkrek"),
        Trek("korek", 1.05, 0.30, 0.12, "dongkrek"),
        Trek("kentongan", 0.42, -0.40, 0.20, "dongkrek"),
        Trek("kethuk", 0.28, -0.25, 0.25, "kolotomik"),
        Trek("kenong", 0.42, 0.20, 0.30, "kolotomik"),
        Trek("kempul", 0.42, -0.20, 0.30, "kolotomik"),
        Trek("gong", 0.55, 0.00, 0.35, "kolotomik"),
        Trek("gong_beri", 0.30, 0.10, 0.30, "kolotomik"),
        Trek("saron", 0.62, 0.15, 0.30, "melodi"),
        Trek("demung", 0.34, -0.10, 0.30, "melodi"),
        Trek("drone", 0.07, 0.00, 0.40, "melodi"),
        Trek("kick", 0.38, 0.00, 0.00, "modern"),
        Trek("bas", 0.24, 0.00, 0.00, "modern"),
        Trek("hat", 0.16, 0.35, 0.05, "modern"),
    )

    # Bunyi yang dipakai berulang dibuat sekali saja
    bedug = I.bedug()
    bedug_lirih = I.bedug(0.55, seed=21)
    kd = {p: I.kendang(p) for p in ("dhe", "tak", "tung", "ket")}
    krek = I.korek()
    krek_pendek = I.korek(0.07, 5, 0.8, seed=31)
    tok = I.kentongan()
    tuk = I.kethuk(frek(2, -1))
    gong = I.gong(frek(GONG_NADA, -3))
    beri = I.gong_beri()
    kick = I.kick()
    hat = I.hat()
    hat_buka = I.hat(True, seed=40)

    peta_bedug = {"D": (bedug, 1.0), "d": (bedug_lirih, 0.8)}
    peta_kendang = {"D": (kd["dhe"], 1.0), "t": (kd["tak"], 0.9), "T": (kd["tung"], 0.8), "k": (kd["ket"], 0.7)}
    peta_korek = {"K": (krek, 1.0), "k": (krek_pendek, 0.6)}
    peta_tok = {"o": (tok, 1.0), "x": (tok, 0.6)}
    peta_kick = {"K": (kick, 1.0)}
    peta_hat = {"h": (hat, 0.7), "H": (hat, 1.0), "o": (hat_buka, 0.8)}

    def nada_cache():
        cache = {}

        def ambil(fungsi, n, ok):
            kunci = (fungsi.__name__, n, ok)
            if kunci not in cache:
                cache[kunci] = fungsi(frek(n, ok))
            return cache[kunci]
        return ambil

    ambil = nada_cache()

    melodi_a = lagu_ke_oktaf(BALUNGAN_A, 0)
    melodi_b = lagu_ke_oktaf(BALUNGAN_B, 0)

    def gongan(g: int, *, kendang: str | None, kick_pola: str | None, melodi=None, demung=False,
               hat_pola: str | None = None, korek: str = "..K...K...K...K.", bedug_pola: str = "D.......D.......",
               tok_pola: str = "o...o...o...o...", beri_awal: bool = False, bas: bool = False, isian: bool = False,
               kolotomik: bool = True):
        b0 = g * 4
        balungan = BALUNGAN_A if (melodi is None or melodi is melodi_a) else BALUNGAN_B
        for b in range(4):
            bi = b0 + b
            lagu.pola("bedug", bi, bedug_pola, peta_bedug)
            lagu.pola("korek", bi, korek, peta_korek)
            lagu.pola("kentongan", bi, tok_pola, peta_tok)
            if kendang:
                pola_k = "D...t...T.T.DDDD" if (isian and b == 3) else kendang
                lagu.pola("kendang", bi, pola_k, peta_kendang)
            if kick_pola:
                lagu.pola("kick", bi, kick_pola, peta_kick)
            if hat_pola:
                lagu.pola("hat", bi, hat_pola, peta_hat, variasi=0.2)
            if kolotomik:
                lagu.pola("kethuk", bi, "....u.......u...", {"u": (tuk, 1.0)})
                n_kenong = balungan[b * 4]
                lagu.bunyi("kenong", bi, 0, ambil(I.kenong, n_kenong, 0), 1.0)
                if b > 0:
                    n_kempul = balungan[b * 4 + 2]
                    lagu.bunyi("kempul", bi, 8, ambil(I.kempul, n_kempul, -1), 1.0)
                if bas:
                    lagu.bunyi("bas", bi, 0, I.bas(frek(n_kenong, -2), 0.55), 1.0)
                    lagu.bunyi("bas", bi, 8, I.bas(frek(balungan[b * 4 + 2], -2), 0.55), 0.85)
            if melodi is not None:
                for k in range(4):
                    n, ok = melodi[b * 4 + k]
                    if n:
                        lagu.bunyi("saron", bi, k * 4, ambil(I.demung, n, ok), 1.0 if k % 2 == 0 else 0.85)
                        if demung:
                            lagu.bunyi("demung", bi, k * 4, ambil(I.demung, n, ok - 1), 0.9)
        if kolotomik:
            lagu.bunyi("gong", b0, 0, gong, 1.0)
        if beri_awal:
            lagu.bunyi("gong_beri", b0, 0, beri, 1.0)

    KENDANG_A = "D...t..TD...t..T"
    KENDANG_B = "D.k.t.kTD.k.t.TT"
    HAT_16 = "hhHhhhHhhhHhhhHo"

    gongan(0, kendang=None, kick_pola=None)
    gongan(1, kendang=KENDANG_A, kick_pola="K.......K.......", bas=True)
    gongan(2, kendang=KENDANG_A, kick_pola="K.......K.......", melodi=melodi_a, bas=True)
    gongan(3, kendang=KENDANG_A, kick_pola="K.......K.......", melodi=melodi_b, hat_pola=HAT_16, bas=True,
           isian=True)
    gongan(4, kendang=KENDANG_B, kick_pola="K...K...K...K...", melodi=melodi_a, demung=True, hat_pola=HAT_16,
           korek="..K...K...K.k.K.", beri_awal=True, bas=True)
    gongan(5, kendang=KENDANG_B, kick_pola="K...K...K...K...", melodi=melodi_b, demung=True, hat_pola=HAT_16,
           korek="..K...K...K.k.K.", bas=True, isian=True)
    # Turun: hanya bedug di ketukan 1, lalu korek dan kentongan titir menanjak
    for b in range(4):
        bi = 24 + b
        lagu.pola("bedug", bi, "D...............", peta_bedug)
        lagu.pola("korek", bi, "..K...K...K...K." if b < 2 else "kkKkkkKkkkKkkkKk", peta_korek)
        lagu.pola("kentongan", bi, "o...o...o...o..." if b < 3 else "oxoxoxoxoxoxoxox", peta_tok)
        lagu.pola("kethuk", bi, "....u.......u...", {"u": (tuk, 1.0)})
        n_kenong = BALUNGAN_A[b * 4]
        lagu.bunyi("kenong", bi, 0, ambil(I.kenong, n_kenong, 0), 1.0)
        if b > 0:
            lagu.bunyi("kempul", bi, 8, ambil(I.kempul, BALUNGAN_A[b * 4 + 2], -1), 1.0)
    lagu.bunyi("gong", 24, 0, gong, 1.0)
    lagu.pola("kendang", 27, "........T.T.DDDD", peta_kendang)
    gongan(7, kendang=KENDANG_B, kick_pola="K...K...K...K...", melodi=melodi_a, demung=True, hat_pola=HAT_16,
           korek="..K...K...K.k.K.", beri_awal=True, bas=True, isian=True)

    # Dengung latar sepanjang lagu, ekornya dilipat ke awal jadi crossfade
    panjang = lagu.panjang_sampel / I.SR
    lagu.bunyi("drone", 0, 0, I.drone(frek(GONG_NADA, -2), panjang + 1.5), 1.0)
    return lagu
