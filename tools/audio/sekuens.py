"""Sekuenser sederhana: pola ketukan ke audio stereo yang bisa di-loop mulus.

Waktu dihitung dalam langkah (1/16 birama 4/4, jadi 4 langkah = 1 ketukan).
Posisi setiap bunyi dibulatkan ke sampel terdekat dari kisi tempo yang pasti,
tanpa humanisasi waktu, supaya Conductor di game bisa menghitung ketukan
dengan tepat. Variasi hanya pada kekuatan pukulan.
"""

from __future__ import annotations

import json
import re
import subprocess
import tempfile
from dataclasses import dataclass, field
from pathlib import Path

import numpy as np
from scipy import signal
from scipy.io import wavfile

from instrumen import SR

# Laras slendro (perkiraan, dalam sen dari nada 1). Gamelan asli tiap sanggar
# punya tuning sendiri; angka ini hanya titik awal.
SLENDRO_SEN = {1: 0, 2: 231, 3: 474, 5: 717, 6: 955}
NADA_1 = 290.0  # Hz, nada 1 (barang) di oktaf tengah


def frek(nada: int, oktaf: int = 0) -> float:
    return NADA_1 * 2 ** ((SLENDRO_SEN[nada] + 1200 * oktaf) / 1200)


def sen(nada: int, oktaf: int) -> int:
    return SLENDRO_SEN[nada] + 1200 * oktaf


def lagu_ke_oktaf(deret: list[int], awal_oktaf: int = 0) -> list[tuple[int, int]]:
    """Pilih oktaf tiap nada supaya lompatannya paling dekat dengan nada sebelumnya."""
    hasil = []
    prev = None
    for n in deret:
        if n == 0:
            hasil.append((0, 0))
            continue
        if prev is None:
            ok = awal_oktaf
        else:
            ok = min((-1, 0, 1, 2), key=lambda o: abs(sen(n, o) - prev))
        prev = sen(n, ok)
        hasil.append((n, ok))
    return hasil


@dataclass
class Trek:
    nama: str
    gain: float = 1.0
    pan: float = 0.0          # -1 kiri, 1 kanan
    reverb: float = 0.0       # besar kiriman ke reverb
    stem: str = "lain"


@dataclass
class Peristiwa:
    trek: str
    langkah: float
    bunyi: np.ndarray
    kuat: float = 1.0


@dataclass
class Lagu:
    nama: str
    bpm: float
    birama: int
    langkah_per_ketukan: int = 4
    ketukan_per_birama: int = 4
    trek: dict[str, Trek] = field(default_factory=dict)
    peristiwa: list[Peristiwa] = field(default_factory=list)
    seed: int = 1

    @property
    def sampel_per_langkah(self) -> float:
        return SR * 60.0 / self.bpm / self.langkah_per_ketukan

    @property
    def langkah_per_birama(self) -> int:
        return self.langkah_per_ketukan * self.ketukan_per_birama

    @property
    def panjang_sampel(self) -> int:
        return int(round(self.birama * self.langkah_per_birama * self.sampel_per_langkah))

    def tambah_trek(self, *trek: Trek) -> None:
        for t in trek:
            self.trek[t.nama] = t

    def bunyi(self, trek: str, birama: int, langkah: float, bunyi: np.ndarray, kuat: float = 1.0) -> None:
        self.peristiwa.append(Peristiwa(trek, birama * self.langkah_per_birama + langkah, bunyi, kuat))

    def pola(self, trek: str, birama: int, teks: str, peta: dict[str, tuple[np.ndarray, float]],
             variasi: float = 0.06) -> None:
        """Tulis pola: satu huruf per langkah, '|' pemisah birama, '.' diam."""
        rng = np.random.default_rng(self.seed + birama * 31 + len(self.peristiwa))
        langkah = 0
        for ch in teks.replace(" ", ""):
            if ch == "|":
                continue
            if ch != "." and ch != "-":
                if ch not in peta:
                    raise KeyError(f"huruf {ch!r} tidak ada di peta pola trek {trek}")
                b, k = peta[ch]
                k *= 1 + rng.uniform(-variasi, variasi)
                self.bunyi(trek, birama, langkah, b, k)
            langkah += 1


def _ir_reverb(detik: float = 2.2, seed: int = 99) -> np.ndarray:
    """Respons impuls ruang terbuka malam: ekor gelap dan lebar, stereo."""
    rng = np.random.default_rng(seed)
    n = int(SR * detik)
    t = np.arange(n) / SR
    ir = np.zeros((n, 2))
    for k in range(2):
        d = rng.standard_normal(n) * np.exp(-t / (detik / 6.9))
        sos = signal.butter(1, 3500, btype="low", fs=SR, output="sos")
        ir[:, k] = signal.sosfilt(sos, d)
    pra = int(0.014 * SR)
    ir = np.vstack([np.zeros((pra, 2)), ir])
    for k, (tunda, kuat) in enumerate(((0.019, 0.5), (0.027, 0.4), (0.041, 0.3))):
        ir[int(tunda * SR), k % 2] += kuat
    return ir / np.sqrt(np.sum(ir ** 2) / 2)


def render(lagu: Lagu, ekor: float = 8.0, hanya_stem: str | None = None) -> np.ndarray:
    """Render ke stereo float, lalu lipat ekornya ke awal supaya loop mulus."""
    n_loop = lagu.panjang_sampel
    n = n_loop + int(ekor * SR)
    kering = np.zeros((n, 2))
    kirim = np.zeros((n, 2))
    for p in lagu.peristiwa:
        tr = lagu.trek[p.trek]
        if hanya_stem and tr.stem != hanya_stem:
            continue
        mulai = int(round(p.langkah * lagu.sampel_per_langkah))
        if mulai >= n:
            continue
        b = p.bunyi[: n - mulai] * (tr.gain * p.kuat)
        sudut = (tr.pan + 1) * np.pi / 4
        kiri, kanan = np.cos(sudut), np.sin(sudut)
        kering[mulai:mulai + len(b), 0] += b * kiri
        kering[mulai:mulai + len(b), 1] += b * kanan
        if tr.reverb > 0:
            kirim[mulai:mulai + len(b), 0] += b * kiri * tr.reverb
            kirim[mulai:mulai + len(b), 1] += b * kanan * tr.reverb
    ir = _ir_reverb()
    basah = np.stack([signal.fftconvolve(kirim[:, k], ir[:, k])[:n] for k in range(2)], axis=1)
    campur = kering + basah * 0.6
    # Buang dengung sangat rendah yang hanya memakan ruang tanpa terdengar di speaker kecil
    sos = signal.butter(2, 38, btype="high", fs=SR, output="sos")
    campur = signal.sosfiltfilt(sos, campur, axis=0)
    hasil = campur[:n_loop].copy()
    hasil[: n - n_loop] += campur[n_loop:]
    return hasil


def kenyaringan_lufs(stereo: np.ndarray) -> float:
    """Ukur loudness terintegrasi (EBU R128) memakai ffmpeg."""
    with tempfile.TemporaryDirectory() as d:
        f = Path(d) / "ukur.wav"
        wavfile.write(f, SR, np.clip(stereo, -1, 1).astype(np.float32))
        keluaran = subprocess.run(
            ["ffmpeg", "-hide_banner", "-nostats", "-i", str(f), "-af", "ebur128=framelog=quiet", "-f", "null", "-"],
            capture_output=True, text=True, check=True).stderr
    m = re.findall(r"I:\s+(-?[\d.]+) LUFS", keluaran)
    return float(m[-1])


def master(stereo: np.ndarray, target_lufs: float = -16.0, puncak_db: float = -1.0) -> np.ndarray:
    """Samakan kenyaringan, lalu batasi puncak dengan kurva lunak."""
    x = stereo / max(1e-9, np.max(np.abs(stereo))) * 0.5
    for _ in range(3):
        selisih = target_lufs - kenyaringan_lufs(x)
        x = x * 10 ** (selisih / 20)
        batas = 10 ** (puncak_db / 20)
        x = np.where(np.abs(x) > batas * 0.8,
                     np.sign(x) * (batas * 0.8 + (batas * 0.2) * np.tanh((np.abs(x) - batas * 0.8) / (batas * 0.2))),
                     x)
        if abs(selisih) < 0.3:
            break
    return x


def simpan_wav(stereo_atau_mono: np.ndarray, path: Path) -> Path:
    path.parent.mkdir(parents=True, exist_ok=True)
    data = np.clip(stereo_atau_mono, -1, 1)
    wavfile.write(path, SR, (data * 32767).astype(np.int16))
    return path


def simpan_ogg(stereo: np.ndarray, path: Path, kualitas: int = 5) -> Path:
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as d:
        w = simpan_wav(stereo, Path(d) / "sementara.wav")
        # bitexact: nomor seri OGG dan tag versi dibuat tetap, jadi file hasil selalu identik
        subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", "-i", str(w),
                        "-c:a", "libvorbis", "-q:a", str(kualitas),
                        "-fflags", "+bitexact", "-flags:a", "+bitexact", str(path)], check=True)
    return path


def simpan_meta(lagu: Lagu, path: Path, lufs: float, catatan: str,
                denyut: list[float] | None = None) -> None:
    """Tulis data irama lagu. `denyut` = kekuatan denyut kunang-kunang per ketukan
    dalam satu birama (0..1), mengikuti pukulan kendang."""
    meta = {
        "nama": lagu.nama,
        "bpm": lagu.bpm,
        "ketukan_per_birama": lagu.ketukan_per_birama,
        "jumlah_birama": lagu.birama,
        "panjang_sampel": lagu.panjang_sampel,
        "sample_rate": SR,
        "panjang_detik": round(lagu.panjang_sampel / SR, 6),
        "ketukan_pertama_detik": 0.0,
        "loop": True,
        "denyut": denyut if denyut is not None else [1.0] * lagu.ketukan_per_birama,
        "kenyaringan_lufs": round(lufs, 1),
        "catatan": catatan,
    }
    path.write_text(json.dumps(meta, indent=2, ensure_ascii=False) + "\n")
