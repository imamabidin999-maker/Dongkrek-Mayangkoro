"""Buat ulang semua musik dan efek bunyi dari skrip.

Jalankan dari akar repo:
    python3 tools/audio/buat_audio.py            # musik + efek bunyi
    python3 tools/audio/buat_audio.py --stem     # ditambah stem per kelompok instrumen

Hasil:
- assets/audio/musik/<lagu>.ogg dan <lagu>.json (tempo, panjang loop, kenyaringan)
- assets/audio/sfx/*.wav

Butuh Python 3 dengan numpy dan scipy, serta ffmpeg dengan libvorbis.
Jangan edit file audio hasil secara langsung. Ubah skripnya, lalu jalankan ulang.
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).parent))

import instrumen as I  # noqa: E402
import lagu_kampung  # noqa: E402
from sekuens import (frek, kenyaringan_lufs, master, render, simpan_meta,  # noqa: E402
                     simpan_ogg, simpan_wav)

AKAR = Path(__file__).resolve().parents[2]
MUSIK = AKAR / "assets" / "audio" / "musik"
SFX = AKAR / "assets" / "audio" / "sfx"

CATATAN_LAGU = ("Dibuat oleh tools/audio. Dung (bedug + kendang) di ketukan 1 dan 3, "
                "krek (korek) di sela ketukan. Interpretasi sintesis, bukan rekaman sanggar.")


def _campur(*bagian: tuple[np.ndarray, float], durasi: float | None = None) -> np.ndarray:
    n = max(len(b) for b, _ in bagian)
    if durasi:
        n = int(durasi * I.SR)
    x = np.zeros(n)
    for b, g in bagian:
        b = b[:n]
        x[:len(b)] += b * g
    # Ujung dipudarkan supaya tidak ada letupan saat dipotong
    pudar = min(len(x), int(0.03 * I.SR))
    x[-pudar:] *= np.linspace(1, 0, pudar)
    return x / max(1e-9, np.max(np.abs(x))) * 0.89


def efek_bunyi() -> dict[str, np.ndarray]:
    return {
        "dung": _campur((I.bedug(), 1.0), (I.kendang("dhe"), 0.55), (I.kick(), 0.5), durasi=0.8),
        "krek": _campur((I.korek(0.09, 7, seed=51), 1.0), (I.kendang("ket"), 0.3), durasi=0.3),
        "dung_pas": _campur((I.bedug(), 1.0), (I.kendang("dhe"), 0.5), (I.kick(), 0.5),
                            (I.gong_beri(seed=52), 0.35), (I.kenong(frek(6, 0)), 0.35), durasi=1.4),
        "krek_pas": _campur((I.korek(0.12, 9, seed=53), 1.0), (I.kentongan(760), 0.45),
                            (I.gong_beri(seed=54), 0.18), durasi=0.7),
        "gong": _campur((I.gong(frek(6, -3)), 1.0), durasi=7.0),
        "kendang_dhe": _campur((I.kendang("dhe"), 1.0), durasi=0.6),
        "kendang_tak": _campur((I.kendang("tak"), 1.0), durasi=0.25),
        "kendang_tung": _campur((I.kendang("tung"), 1.0), durasi=0.45),
        "kentongan": _campur((I.kentongan(), 1.0), durasi=0.3),
    }


def periksa_kisi(lagu) -> None:
    """Pastikan semua dung jatuh tepat di ketukan 1/3 dan krek di sela ketukan."""
    spl = lagu.sampel_per_langkah
    for p in lagu.peristiwa:
        if p.trek == "bedug":
            # langkah 0 dan 8 dalam birama 16 langkah = ketukan 1 dan 3
            assert p.langkah % 8 == 0, f"bedug di luar ketukan 1/3: langkah {p.langkah}"
        if p.trek == "korek" and p.kuat > 0.7:
            assert p.langkah % 4 == 2, f"korek utama di luar sela ketukan: langkah {p.langkah}"
        posisi = round(p.langkah * spl)
        assert abs(posisi - p.langkah * spl) < 1.0


def main() -> None:
    arg = argparse.ArgumentParser()
    arg.add_argument("--stem", action="store_true", help="ekspor juga stem per kelompok instrumen")
    a = arg.parse_args()

    lagu = lagu_kampung.buat()
    periksa_kisi(lagu)
    stereo = master(render(lagu))
    lufs = kenyaringan_lufs(stereo)
    puncak = 20 * np.log10(np.max(np.abs(stereo)))
    simpan_ogg(stereo, MUSIK / f"{lagu.nama}_{int(lagu.bpm)}.ogg")
    simpan_meta(lagu, MUSIK / f"{lagu.nama}_{int(lagu.bpm)}.json", lufs, CATATAN_LAGU)
    print(f"{lagu.nama}: {lagu.panjang_sampel} sampel ({lagu.panjang_sampel / I.SR:.2f} dtk), "
          f"{lufs:.1f} LUFS, puncak {puncak:.2f} dBFS")

    if a.stem:
        # .gdignore supaya Godot tidak mengimpor stem sebagai aset game
        (AKAR / ".screens").mkdir(exist_ok=True)
        (AKAR / ".screens" / ".gdignore").touch()
        for stem in ("dongkrek", "kolotomik", "melodi", "modern"):
            s = render(lagu, hanya_stem=stem)
            s = s / max(1e-9, np.max(np.abs(s))) * 0.9
            simpan_ogg(s, AKAR / ".screens" / "stem" / f"{lagu.nama}_{stem}.ogg")
        print("stem disimpan di .screens/stem/")

    for nama, x in efek_bunyi().items():
        simpan_wav(x, SFX / f"{nama}.wav")
    print(f"efek bunyi: {len(efek_bunyi())} file di {SFX.relative_to(AKAR)}")


if __name__ == "__main__":
    main()
