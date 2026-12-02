"""Alat bantu pixel art: grid teks ke gambar, garis luar, cermin, tempel, lembar sprite.

Semua gambar berupa array numpy (tinggi, lebar, 4) bertipe uint8 dalam RGBA.
"""

from __future__ import annotations

from pathlib import Path

import numpy as np
from PIL import Image

from palet import rgba

Warna = tuple[int, int, int, int]
KOSONG = (".", " ")


def kanvas(lebar: int, tinggi: int) -> np.ndarray:
    return np.zeros((tinggi, lebar, 4), dtype=np.uint8)


def dari_grid(baris: list[str], peta: dict[str, str | Warna]) -> np.ndarray:
    """Ubah daftar baris teks jadi gambar. Huruf '.' atau spasi berarti transparan."""
    lebar = len(baris[0])
    for i, b in enumerate(baris):
        if len(b) != lebar:
            raise ValueError(f"baris {i} panjangnya {len(b)}, seharusnya {lebar}: {b!r}")
    img = kanvas(lebar, len(baris))
    cache: dict[str, Warna] = {}
    for y, b in enumerate(baris):
        for x, ch in enumerate(b):
            if ch in KOSONG:
                continue
            if ch not in peta:
                raise KeyError(f"huruf {ch!r} di baris {y} kolom {x} tidak ada di peta warna")
            if ch not in cache:
                w = peta[ch]
                cache[ch] = rgba(w) if isinstance(w, str) else w
            img[y, x] = cache[ch]
    return img


def garis_luar(img: np.ndarray, warna: Warna | None = None, diagonal: bool = False) -> np.ndarray:
    """Tambahkan garis luar 1 piksel di sekeliling piksel yang padat (alpha 255)."""
    warna = warna or rgba("garis")
    padat = img[:, :, 3] == 255
    tetangga = np.zeros_like(padat)
    tetangga[1:, :] |= padat[:-1, :]
    tetangga[:-1, :] |= padat[1:, :]
    tetangga[:, 1:] |= padat[:, :-1]
    tetangga[:, :-1] |= padat[:, 1:]
    if diagonal:
        tetangga[1:, 1:] |= padat[:-1, :-1]
        tetangga[1:, :-1] |= padat[:-1, 1:]
        tetangga[:-1, 1:] |= padat[1:, :-1]
        tetangga[:-1, :-1] |= padat[1:, 1:]
    hasil = img.copy()
    tepi = tetangga & (img[:, :, 3] == 0)
    hasil[tepi] = warna
    return hasil


def cermin(img: np.ndarray) -> np.ndarray:
    return img[:, ::-1].copy()


def geser(img: np.ndarray, dx: int, dy: int) -> np.ndarray:
    hasil = np.zeros_like(img)
    t, l = img.shape[:2]
    sx0, sx1 = max(0, -dx), min(l, l - dx)
    sy0, sy1 = max(0, -dy), min(t, t - dy)
    hasil[sy0 + dy:sy1 + dy, sx0 + dx:sx1 + dx] = img[sy0:sy1, sx0:sx1]
    return hasil


def tempel(dasar: np.ndarray, atas: np.ndarray, x: int = 0, y: int = 0) -> np.ndarray:
    """Tempel gambar `atas` ke `dasar` di posisi (x, y) dengan alpha biasa."""
    hasil = dasar.copy()
    t, l = atas.shape[:2]
    T, L = dasar.shape[:2]
    x0, y0 = max(0, x), max(0, y)
    x1, y1 = min(L, x + l), min(T, y + t)
    if x0 >= x1 or y0 >= y1:
        return hasil
    a = atas[y0 - y:y1 - y, x0 - x:x1 - x].astype(np.float32) / 255.0
    d = hasil[y0:y1, x0:x1].astype(np.float32) / 255.0
    aa = a[:, :, 3:4]
    da = d[:, :, 3:4]
    out_a = aa + da * (1 - aa)
    out_rgb = np.where(out_a > 0, (a[:, :, :3] * aa + d[:, :, :3] * da * (1 - aa)) / np.maximum(out_a, 1e-6), 0)
    hasil[y0:y1, x0:x1, :3] = np.round(out_rgb * 255).astype(np.uint8)
    hasil[y0:y1, x0:x1, 3:4] = np.round(out_a * 255).astype(np.uint8)
    return hasil


def tempel_di_belakang(dasar: np.ndarray, bawah: np.ndarray, x: int = 0, y: int = 0) -> np.ndarray:
    """Tempel `bawah` di belakang `dasar` (hanya mengisi bagian yang masih transparan)."""
    lapisan = kanvas(dasar.shape[1], dasar.shape[0])
    lapisan = tempel(lapisan, bawah, x, y)
    return tempel(lapisan, dasar, 0, 0)


def bayangan(lebar: int, tinggi: int, alpha: int = 110) -> np.ndarray:
    """Elips bayangan di tanah, ukurannya ganjil-genap aman."""
    img = kanvas(lebar, tinggi)
    cx, cy = (lebar - 1) / 2, (tinggi - 1) / 2
    for y in range(tinggi):
        for x in range(lebar):
            if ((x - cx) / (lebar / 2)) ** 2 + ((y - cy) / (tinggi / 2)) ** 2 <= 1.0:
                img[y, x] = rgba("bayang_tanah", alpha)
    return img


def ganti_warna(img: np.ndarray, peta: dict[str, str]) -> np.ndarray:
    """Tukar warna palet: {'merah_2': 'kuning_2', ...}."""
    hasil = img.copy()
    for lama, baru in peta.items():
        r, g, b, _ = rgba(lama)
        cocok = (img[:, :, 0] == r) & (img[:, :, 1] == g) & (img[:, :, 2] == b) & (img[:, :, 3] > 0)
        hasil[cocok, :3] = rgba(baru)[:3]
    return hasil


def perbesar(img: np.ndarray, skala: int) -> np.ndarray:
    return np.repeat(np.repeat(img, skala, axis=0), skala, axis=1)


def lembar(frames: list[np.ndarray], kolom: int, jarak: int = 0) -> np.ndarray:
    """Susun beberapa frame berukuran sama jadi satu lembar sprite."""
    t, l = frames[0].shape[:2]
    baris = (len(frames) + kolom - 1) // kolom
    img = kanvas(kolom * l + (kolom - 1) * jarak, baris * t + (baris - 1) * jarak)
    for i, f in enumerate(frames):
        x = (i % kolom) * (l + jarak)
        y = (i // kolom) * (t + jarak)
        img[y:y + t, x:x + l] = f
    return img


def latar(lebar: int, tinggi: int, warna: str) -> np.ndarray:
    img = kanvas(lebar, tinggi)
    img[:, :] = rgba(warna)
    return img


def simpan(img: np.ndarray, path: str | Path) -> Path:
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    Image.fromarray(img, "RGBA").save(path, optimize=True)
    return path
