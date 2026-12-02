"""Contoh gaya musuh, 24x24.

Ini hanya contoh untuk lembar gaya dan mockup: makhluk kabut pagebluk bermata
hijau. Lima jenis musuh Kampung Mejayan dirancang di Fase 4, dan namanya
ditandai PERLU DICEK di docs/CEK-BUDAYA.md.
"""

from __future__ import annotations

import numpy as np

import piksel as px

PETA = {
    "a": "hijau_0", "b": "malam_3", "c": "malam_4",
    "e": "kunang_1", "g": "kunang_0",
}

KABUT = [
    "........................",
    "..........aaaa..........",
    "........aabbbbaa........",
    ".......abbbbbbbba.......",
    "......abbbbbbbbbba......",
    ".....abbbbbbbbbbbba.....",
    ".....abbeebbbbeebba.....",
    ".....abbeebbbbeebba.....",
    ".....abbbbbbbbbbbba.....",
    "....abbbbbggggbbbbba....",
    "....abbbbbggggbbbbba....",
    "....abbbbbbbbbbbbbba....",
    "...abbbbbbbbbbbbbbbba...",
    "...abbbcbbbbbbbbcbbba...",
    "...abbbbbbbbbbbbbbbba...",
    "....abbbbbbbbbbbbbba....",
    "....aabbbbbbbbbbbbaa....",
    ".....a.abbbbbbbba.a.....",
    "......a.aabbbbaa.a......",
    ".......a..abba..a.......",
    "..........a..a..........",
    "........................",
    "........................",
    "........................",
]


def kabut(fase: int = 0) -> np.ndarray:
    """Dua frame melayang: badan naik-turun satu piksel."""
    img = px.garis_luar(px.dari_grid(KABUT, PETA))
    img = px.geser(img, 0, -1 if fase % 2 else 0)
    return px.tempel_di_belakang(img, px.bayangan(14, 3, 80), 5, 20)
