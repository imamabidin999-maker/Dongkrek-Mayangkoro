"""Sintesis bunyi instrumen Dongkrek dan gamelan.

Semua fungsi mengembalikan array float32 mono pada SR Hz. Bunyinya dibuat dari
model fisik sederhana: membran (kendang, bedug), logam bergetar dengan
pelayangan/ombak (gong, kempul, kenong), dan resonansi kayu (korek, kentongan).

Ini interpretasi kita, bukan rekaman. Instrumen asli Dongkrek menurut sumber:
bedug, kendang, korek, kenong, kentongan, kempul, kethuk, gong, dan gong beri.
Korek berupa kayu persegi dengan tangkai bergerigi yang digesek sehingga
berbunyi "krek".
"""

from __future__ import annotations

import numpy as np
from scipy import signal

SR = 44100


def _t(detik: float) -> np.ndarray:
    return np.arange(int(SR * detik), dtype=np.float64) / SR


def _derau(n: int, seed: int) -> np.ndarray:
    return np.random.default_rng(seed).standard_normal(n)


def _bandpass(x: np.ndarray, f_rendah: float, f_tinggi: float, orde: int = 2) -> np.ndarray:
    sos = signal.butter(orde, [f_rendah, min(f_tinggi, SR / 2 - 100)], btype="band", fs=SR, output="sos")
    return signal.sosfilt(sos, x)


def _lowpass(x: np.ndarray, f: float, orde: int = 2) -> np.ndarray:
    return signal.sosfilt(signal.butter(orde, f, btype="low", fs=SR, output="sos"), x)


def _highpass(x: np.ndarray, f: float, orde: int = 2) -> np.ndarray:
    return signal.sosfilt(signal.butter(orde, f, btype="high", fs=SR, output="sos"), x)


def _resonator(x: np.ndarray, f: float, q: float) -> np.ndarray:
    b, a = signal.iirpeak(f, q, fs=SR)
    return signal.lfilter(b, a, x)


def _normal(x: np.ndarray, puncak: float = 0.9) -> np.ndarray:
    m = np.max(np.abs(x))
    return (x / m * puncak).astype(np.float32) if m > 0 else x.astype(np.float32)


def _sinus_glide(f0: float, f1: float, tau: float, t: np.ndarray) -> np.ndarray:
    """Sinus dengan nada turun eksponensial dari f0 ke f1."""
    f = f1 + (f0 - f1) * np.exp(-t / tau)
    fase = 2 * np.pi * np.cumsum(f) / SR
    return np.sin(fase)


# ---------------------------------------------------------------- membran

def bedug(kuat: float = 1.0, seed: int = 1) -> np.ndarray:
    """Bedug: 'dung' yang dalam dan bulat."""
    t = _t(1.4)
    dasar = _sinus_glide(104, 66, 0.07, t) * np.exp(-t / 0.36)
    mode2 = _sinus_glide(104 * 1.59, 66 * 1.59, 0.05, t) * np.exp(-t / 0.12) * 0.35
    mode3 = _sinus_glide(104 * 2.14, 66 * 2.14, 0.04, t) * np.exp(-t / 0.07) * 0.18
    pukul = _lowpass(_derau(len(t), seed), 900) * np.exp(-t / 0.012) * 0.9
    x = dasar + mode2 + mode3 + pukul
    x = np.tanh(x * 1.6) / np.tanh(1.6)
    return _normal(x, 0.95 * kuat)


def kendang(pukulan: str, kuat: float = 1.0, seed: int = 2) -> np.ndarray:
    """Pukulan kendang: dhe (rendah terbuka), tak (tepak tinggi), tung (tinggi terbuka), ket (tinggi tertahan)."""
    if pukulan == "dhe":
        t = _t(0.7)
        x = (_sinus_glide(132, 92, 0.05, t) * np.exp(-t / 0.22)
             + _sinus_glide(132 * 1.59, 92 * 1.59, 0.04, t) * np.exp(-t / 0.08) * 0.4
             + _lowpass(_derau(len(t), seed), 1500) * np.exp(-t / 0.01) * 0.5)
    elif pukulan == "tak":
        t = _t(0.25)
        x = (_bandpass(_derau(len(t), seed), 900, 4200) * np.exp(-t / 0.018) * 1.3
             + np.sin(2 * np.pi * 455 * t) * np.exp(-t / 0.03) * 0.5
             + np.sin(2 * np.pi * 455 * 2.3 * t) * np.exp(-t / 0.015) * 0.2)
    elif pukulan == "tung":
        t = _t(0.5)
        x = (_sinus_glide(268, 236, 0.03, t) * np.exp(-t / 0.16)
             + np.sin(2 * np.pi * 236 * 1.59 * t) * np.exp(-t / 0.06) * 0.3
             + _bandpass(_derau(len(t), seed), 1500, 5000) * np.exp(-t / 0.006) * 0.4)
    elif pukulan == "ket":
        t = _t(0.15)
        x = (np.sin(2 * np.pi * 390 * t) * np.exp(-t / 0.018)
             + _bandpass(_derau(len(t), seed), 1200, 5000) * np.exp(-t / 0.008) * 0.6)
    else:
        raise ValueError(f"pukulan kendang tidak dikenal: {pukulan}")
    return _normal(x, 0.85 * kuat)


# ---------------------------------------------------------------- kayu

def korek(panjang: float = 0.11, gigi: int = 8, kuat: float = 1.0, seed: int = 3) -> np.ndarray:
    """Korek: tangkai bergerigi digesek pada kayu persegi, berbunyi 'krek'."""
    rng = np.random.default_rng(seed)
    t = _t(panjang + 0.12)
    impuls = np.zeros(len(t))
    # Gesekan sedikit melambat di akhir: jarak antar-gigi makin lebar
    posisi = np.cumsum(np.linspace(1.0, 1.5, gigi))
    posisi = posisi / posisi[-1] * panjang
    for i, p in enumerate(posisi):
        n = int(p * SR)
        if n < len(impuls):
            impuls[n] += (0.6 + 0.4 * rng.random()) * (0.75 + 0.25 * np.sin(np.pi * i / gigi))
    klik = np.convolve(impuls, np.exp(-np.arange(int(0.0015 * SR)) / (0.0004 * SR)))[:len(t)]
    badan = (_resonator(klik, 620, 7) * 1.0 + _resonator(klik, 1240, 6) * 0.8
             + _resonator(klik, 2350, 5) * 0.55 + _resonator(klik, 3900, 4) * 0.3)
    gesek = _bandpass(_derau(len(t), seed + 10), 1400, 5200) * 0.07
    selubung = np.clip(t / 0.004, 0, 1) * np.where(t < panjang, 1.0, np.exp(-(t - panjang) / 0.02))
    x = (badan + gesek) * selubung
    return _normal(x, 0.85 * kuat)


def kentongan(nada: float = 540.0, kuat: float = 1.0, seed: int = 4) -> np.ndarray:
    """Kentongan bambu: 'tok' berongga."""
    t = _t(0.35)
    x = (np.sin(2 * np.pi * nada * t) * np.exp(-t / 0.075)
         + np.sin(2 * np.pi * nada * 1.48 * t) * np.exp(-t / 0.03) * 0.35
         + _bandpass(_derau(len(t), seed), 1800, 6000) * np.exp(-t / 0.004) * 0.7)
    return _normal(x, 0.8 * kuat)


# ---------------------------------------------------------------- logam

def _logam(f: float, parsial: list[tuple[float, float, float]], durasi: float, ombak: float,
           pukul: float, seed: int, mengembang: float = 0.0) -> np.ndarray:
    """Bunyi logam: daftar (rasio, amplitudo, tau). `ombak` = selisih Hz untuk pelayangan."""
    t = _t(durasi)
    x = np.zeros(len(t))
    for i, (rasio, amp, tau) in enumerate(parsial):
        fr = f * rasio
        sel = np.exp(-t / tau)
        if mengembang and i == 0:
            sel *= 1 - np.exp(-t / mengembang) * 0.6
        x += amp * sel * (np.sin(2 * np.pi * fr * t) + 0.6 * np.sin(2 * np.pi * (fr + ombak) * t + 0.7))
    x += _lowpass(_derau(len(t), seed), 2500) * np.exp(-t / 0.01) * pukul
    serangan = np.clip(t / 0.004, 0, 1)
    return x * serangan


def gong(f: float = 63.0, kuat: float = 1.0, seed: int = 5) -> np.ndarray:
    """Gong ageng: dengung panjang dengan ombak pelan."""
    x = _logam(f, [(1.0, 0.7, 3.8), (2.02, 0.75, 2.2), (2.74, 0.25, 1.2), (3.3, 0.18, 0.8),
                   (4.18, 0.1, 0.5), (5.4, 0.05, 0.3)], 7.5, 1.6, 0.35, seed, mengembang=0.12)
    return _normal(np.tanh(x * 0.9), 0.95 * kuat)


def kempul(f: float, kuat: float = 1.0, seed: int = 6) -> np.ndarray:
    x = _logam(f, [(1.0, 1.0, 1.6), (2.0, 0.25, 0.9), (2.76, 0.3, 0.6), (3.6, 0.12, 0.35)],
               3.2, 1.9, 0.25, seed, mengembang=0.04)
    return _normal(x, 0.85 * kuat)


def kenong(f: float, kuat: float = 1.0, seed: int = 7) -> np.ndarray:
    x = _logam(f, [(1.0, 1.0, 1.3), (2.01, 0.18, 0.7), (3.02, 0.08, 0.4), (4.1, 0.05, 0.2)],
               2.8, 1.2, 0.2, seed)
    return _normal(x, 0.8 * kuat)


def kethuk(f: float = 265.0, kuat: float = 1.0, seed: int = 8) -> np.ndarray:
    """Kethuk: gong kecil yang ditabuh tertahan, 'tuk'."""
    t = _t(0.3)
    x = (np.sin(2 * np.pi * f * t) * np.exp(-t / 0.09) + np.sin(2 * np.pi * f * 2.4 * t) * np.exp(-t / 0.03) * 0.25
         + _lowpass(_derau(len(t), seed), 2000) * np.exp(-t / 0.006) * 0.5)
    return _normal(x, 0.75 * kuat)


def gong_beri(kuat: float = 1.0, seed: int = 9) -> np.ndarray:
    """Gong beri: gong pipih tanpa pencu, bunyinya pecah dan berkilau."""
    rng = np.random.default_rng(seed)
    t = _t(3.0)
    x = np.zeros(len(t))
    for _ in range(36):
        fr = rng.uniform(220, 5200)
        tau = rng.uniform(0.25, 1.6) * (600 / fr) ** 0.4
        x += rng.uniform(0.2, 1.0) * np.sin(2 * np.pi * fr * t + rng.uniform(0, 6.28)) * np.exp(-t / tau)
    x += np.sin(2 * np.pi * 182 * t) * np.exp(-t / 1.2) * 2.0
    x += _bandpass(_derau(len(t), seed), 1500, 9000) * np.exp(-t / 0.35) * 1.2
    x *= np.clip(t / 0.002, 0, 1)
    return _normal(x, 0.8 * kuat)


def demung(f: float, kuat: float = 1.0, seed: int = 10) -> np.ndarray:
    """Bilah logam (demung/saron): mode bilah bebas 1 : 2,76 : 5,4."""
    x = _logam(f, [(1.0, 1.0, 1.1), (2.756, 0.35, 0.35), (5.404, 0.12, 0.12)], 2.4, 2.4, 0.3, seed)
    return _normal(x, 0.8 * kuat)


# ---------------------------------------------------------------- lapisan modern

def kick(kuat: float = 1.0) -> np.ndarray:
    t = _t(0.5)
    x = _sinus_glide(160, 46, 0.035, t) * np.exp(-t / 0.28)
    x += _highpass(_derau(len(t), 11), 2000) * np.exp(-t / 0.002) * 0.3
    return _normal(np.tanh(x * 1.4), 0.9 * kuat)


def bas(f: float, durasi: float, kuat: float = 1.0) -> np.ndarray:
    """Bas sinus hangat untuk mengikuti nada gong dan kempul."""
    t = _t(durasi)
    x = np.sin(2 * np.pi * f * t) + 0.25 * np.sin(2 * np.pi * 2 * f * t)
    sel = np.clip(t / 0.01, 0, 1) * np.exp(-t / (durasi * 0.7))
    sel *= np.clip((durasi - t) / 0.03, 0, 1)
    return _normal(np.tanh(x * sel * 1.5), 0.8 * kuat)


def hat(terbuka: bool = False, kuat: float = 1.0, seed: int = 12) -> np.ndarray:
    t = _t(0.25 if terbuka else 0.06)
    x = _highpass(_derau(len(t), seed), 7000) * np.exp(-t / (0.08 if terbuka else 0.012))
    return _normal(x, 0.5 * kuat)


def drone(f: float, durasi: float, seed: int = 13) -> np.ndarray:
    """Dengung latar yang gelap: beberapa sinus sedikit sumbang, naik turun pelan."""
    t = _t(durasi)
    rng = np.random.default_rng(seed)
    x = np.zeros(len(t))
    for rasio, amp in ((1.0, 1.0), (1.5, 0.35), (2.0, 0.4), (3.0, 0.12)):
        for _ in range(2):
            geser = rng.uniform(-0.6, 0.6)
            x += amp * np.sin(2 * np.pi * (f * rasio + geser) * t + rng.uniform(0, 6.28))
    lfo = 0.6 + 0.4 * np.sin(2 * np.pi * t / 7.3)
    # Masuk dan keluar pelan 1,5 detik, supaya ekornya bisa jadi crossfade di titik loop
    sel = np.clip(t / 1.5, 0, 1) * np.clip((durasi - t) / 1.5, 0, 1)
    return _normal(_lowpass(x * lfo, 900) * sel, 0.5)
