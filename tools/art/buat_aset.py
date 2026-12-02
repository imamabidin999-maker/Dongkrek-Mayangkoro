"""Buat ulang semua aset gambar dari skrip.

Jalankan dari akar repo:
    python3 tools/art/buat_aset.py

Hasil:
- assets/art/...            sprite dan lembar sprite yang dipakai game
- docs/gambar/lembar-gaya.png   ringkasan arah visual untuk direview
- docs/gambar/mockup-kampung.png  contoh layar 640x360 (diperbesar 2x)

Jangan edit PNG hasil secara langsung. Ubah skripnya, lalu jalankan ulang.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, str(Path(__file__).parent))

import piksel as px  # noqa: E402
import sprite_genderuwo as genderuwo  # noqa: E402
import sprite_musuh as musuh  # noqa: E402
import sprite_perot as perot  # noqa: E402
import sprite_warga as warga  # noqa: E402
import ubin_kampung as ubin  # noqa: E402
from palet import PALET, rgba  # noqa: E402

AKAR = Path(__file__).resolve().parents[2]
ASET = AKAR / "assets" / "art"
DOKS = AKAR / "docs" / "gambar"

# ---------------------------------------------------------------- sprite game

def frame_perot() -> dict[str, list[np.ndarray]]:
    """Delapan arah, masing-masing [diam, jalan 1-4, dash]."""
    hasil = {}
    for arah, _, _ in perot.ARAH_8:
        hasil[arah] = ([perot.frame(arah, "diam")] + [perot.frame(arah, "jalan", f) for f in range(4)]
                       + [perot.frame(arah, "dash")])
    return hasil


def ekspor_perot() -> None:
    fr = frame_perot()
    urutan = [a for a, _, _ in perot.ARAH_8]
    lembar = np.concatenate([px.lembar(fr[a], 6) for a in urutan], axis=0)
    px.simpan(lembar, ASET / "karakter" / "perot.png")
    meta = {
        "ukuran_frame": [32, 32],
        "titik_kaki": [16, 29],
        "baris": {a: i for i, a in enumerate(urutan)},
        "animasi": {
            "diam": {"kolom": [0], "fps": 1},
            "jalan": {"kolom": [1, 2, 3, 4], "fps": 8},
            "dash": {"kolom": [5], "fps": 1},
        },
        "catatan": ("Delapan arah. Baris kiri, atas_kiri, dan bawah_kiri adalah cerminan, jadi keris "
                    "tampak di tangan kiri pada arah itu. Dibuat oleh tools/art/buat_aset.py."),
    }
    (ASET / "karakter" / "perot.json").write_text(json.dumps(meta, indent=2, ensure_ascii=False) + "\n")


def ekspor_lain() -> None:
    for nama in genderuwo.JENIS:
        px.simpan(genderuwo.buat(nama), ASET / "genderuwo" / f"{nama}.png")
    px.simpan(warga.eyang(), ASET / "warga" / "eyang_palang.png")
    px.simpan(warga.ronda(), ASET / "warga" / "pak_ronda.png")
    px.simpan(px.lembar([musuh.kabut(0), musuh.kabut(1)], 2), ASET / "musuh" / "contoh_kabut.png")

    ubin_set = [ubin.tanah(0), ubin.tanah(1), ubin.tanah(2), ubin.jalan(0), ubin.jalan(1),
                ubin.rumput(0), ubin.rumput(1), ubin.gedhek(), ubin.atap_dinding(),
                ubin.pagar_bambu(), ubin.batu(), ubin.semak()]
    px.simpan(px.lembar(ubin_set, 9), ASET / "ubin" / "kampung.png")
    (ASET / "ubin" / "kampung.json").write_text(json.dumps({
        "ukuran_ubin": 16,
        "urutan": ["tanah_0", "tanah_1", "tanah_2", "jalan_0", "jalan_1", "rumput_0", "rumput_1",
                   "gedhek", "atap_dinding", "pagar_bambu", "batu", "semak"],
        "kolom": 9,
    }, indent=2) + "\n")

    px.simpan(px.lembar([ubin.oncor(f) for f in range(3)], 3), ASET / "properti" / "oncor.png")
    px.simpan(ubin.pohon_beringin(), ASET / "properti" / "pohon_beringin.png")
    px.simpan(ubin.rumah(), ASET / "properti" / "rumah.png")

    px.simpan(px.lembar([ubin.kunang_kunang(f) for f in range(4)], 4), ASET / "ui" / "kunang_kunang.png")
    px.simpan(ubin.kelopak_mawar(), ASET / "ui" / "kelopak_mawar.png")
    px.simpan(ubin.koin(), ASET / "ui" / "koin.png")
    px.simpan(ubin.ikon_kendang(), ASET / "ui" / "berkah_kendang.png")
    px.simpan(ubin.ikon_gong(), ASET / "ui" / "berkah_gong.png")
    px.simpan(ubin.ikon_korek(), ASET / "ui" / "berkah_korek.png")
    px.simpan(ikon_game(), ASET / "ikon" / "ikon_game.png")


def ikon_game() -> np.ndarray:
    """Ikon jendela dan file .exe: wajah Perot di bingkai emas, 32x32 diperbesar 4x."""
    dasar = px.latar(32, 32, "malam_1")
    yy, xx = np.mgrid[0:32, 0:32]
    lingkar = (xx - 15.5) ** 2 + (yy - 15.5) ** 2
    dasar[lingkar > 15.5 ** 2] = 0
    dasar[(lingkar <= 15.5 ** 2) & (lingkar > 14 ** 2)] = rgba("kuning_1")
    wajah = perot.jadi(perot.DEPAN_DIAM, bayang=False)[1:24, 4:28]
    dasar = px.tempel(dasar, wajah, 4, 6)
    dasar[lingkar > 15.5 ** 2] = 0
    return px.perbesar(dasar, 4)


# ---------------------------------------------------------------- mockup

ANGKA = {
    "0": ["###", "#.#", "#.#", "#.#", "###"], "1": [".#.", "##.", ".#.", ".#.", "###"],
    "2": ["###", "..#", "###", "#..", "###"], "3": ["###", "..#", ".##", "..#", "###"],
    "4": ["#.#", "#.#", "###", "..#", "..#"], "5": ["###", "#..", "###", "..#", "###"],
    "6": ["###", "#..", "###", "#.#", "###"], "7": ["###", "..#", ".#.", ".#.", ".#."],
    "8": ["###", "#.#", "###", "#.#", "###"], "9": ["###", "#.#", "###", "..#", "###"],
}


def tulis_angka(img: np.ndarray, teks: str, x: int, y: int, warna: str = "bulan") -> np.ndarray:
    for i, ch in enumerate(teks):
        g = px.dari_grid([b.replace("#", "w") for b in ANGKA[ch]], {"w": warna})
        g = px.perbesar(g, 2)
        g = px.garis_luar(g)
        img = px.tempel(img, g, x + i * 8, y)
    return img


BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]], dtype=np.float32) / 16.0


def terangi(scene: np.ndarray, lampu: list[tuple], ambien=(0.36, 0.40, 0.68)) -> np.ndarray:
    """Cahaya malam bertingkat dengan dither, supaya tetap terasa pixel art."""
    t, l = scene.shape[:2]
    yy, xx = np.mgrid[0:t, 0:l]
    cahaya = np.zeros((t, l, 3), dtype=np.float32) + np.array(ambien, dtype=np.float32)
    ambang = BAYER[yy % 4, xx % 4]
    for (lx, ly, r, warna, kuat) in lampu:
        d = np.hypot(xx - lx, (yy - ly) * 1.2)
        f = np.clip(1 - d / r, 0, 1) ** 1.3
        q = np.floor(f * 4 + ambang * 0.999) / 4
        cahaya += np.array(warna, dtype=np.float32)[None, None, :] * q[..., None] * kuat
    hasil = scene.copy()
    rgb = scene[:, :, :3].astype(np.float32) * np.clip(cahaya, 0, 1.25)
    hasil[:, :, :3] = np.clip(rgb, 0, 255).astype(np.uint8)
    # Piksel yang memancarkan cahaya tidak ikut digelapkan
    pancar = np.zeros((t, l), dtype=bool)
    for nama in ("api_1", "api_2", "api_3", "kunang_0", "kunang_1", "bulan"):
        r, g, b, _ = rgba(nama)
        pancar |= (scene[:, :, 0] == r) & (scene[:, :, 1] == g) & (scene[:, :, 2] == b)
    hasil[pancar] = scene[pancar]
    return hasil


def mockup() -> np.ndarray:
    L, T = 640, 360
    adegan = px.kanvas(L, T)
    rng = np.random.default_rng(5)
    tanah = [ubin.tanah(i) for i in range(3)]
    jalan = [ubin.jalan(i) for i in range(2)]
    rumput = [ubin.rumput(i) for i in range(2)]
    for ty in range(0, T, 16):
        for tx in range(0, L, 16):
            u = tanah[int(rng.integers(0, 3))]
            di_jalan = (160 <= ty < 208) or (288 <= tx < 352)
            if di_jalan:
                u = jalan[int(rng.integers(0, 2))]
            elif (tx < 96 or tx >= 560) and ty >= 240:
                u = rumput[int(rng.integers(0, 2))]
            adegan[ty:ty + 16, tx:tx + 16] = u[:min(16, T - ty), :min(16, L - tx)]

    def taruh(sprite, x, y):
        nonlocal adegan
        adegan = px.tempel(adegan, sprite, x, y)

    # Deretan rumah dan pagar di sisi atas
    for x in (16, 168, 392, 528):
        taruh(ubin.rumah(), x, 52)
    for x in range(0, L, 16):
        if not (288 <= x < 352) and not any(hx <= x < hx + 96 for hx in (16, 168, 392, 528)):
            taruh(ubin.pagar_bambu(), x, 108)
    taruh(ubin.pohon_beringin(), 112, 66)
    taruh(ubin.pohon_beringin(), 470, 62)
    for (x, y) in ((40, 250), (64, 300), (584, 262), (604, 318), (232, 300), (420, 296)):
        taruh(ubin.semak(), x, y)
    for (x, y) in ((190, 238), (470, 220), (548, 300)):
        taruh(ubin.batu(), x, y)

    # Kelopak mawar ditabur di perempatan
    kelopak = ubin.kelopak_mawar()
    for _ in range(18):
        taruh(kelopak, int(rng.integers(290, 344)), int(rng.integers(160, 204)))

    # Oncor di empat sudut perempatan
    pos_oncor = [(268, 128), (356, 128), (268, 204), (356, 204)]
    for i, (x, y) in enumerate(pos_oncor):
        taruh(ubin.oncor(i), x, y)

    # Musuh dan Perot yang sedang dash
    for (x, y) in ((430, 170), (468, 196), (448, 236)):
        taruh(musuh.kabut((x // 7) % 2), x, y)
    dash = perot.frame("kanan", "dash")
    hantu = dash.copy()
    padat = hantu[:, :, 3] > 0
    hantu[padat, :3] = rgba("putih_1")[:3]
    for i, alpha in ((3, 50), (2, 80), (1, 120)):
        h = hantu.copy()
        h[padat, 3] = alpha
        taruh(h, 300 - i * 14, 172)
    taruh(dash, 300, 172)
    # Kunang-kunang
    kunang = [ubin.kunang_kunang(f) for f in range(4)]
    pos_kunang = [(330, 166, 0), (210, 140, 1), (520, 150, 2), (96, 220, 3), (600, 210, 1), (380, 290, 2)]
    for (x, y, f) in pos_kunang:
        taruh(kunang[f], x, y)

    lampu = [(x + 7, y + 3, 72, (1.0, 0.70, 0.40), 0.95) for (x, y) in pos_oncor]
    lampu += [(hx + 64, 82, 34, (1.0, 0.75, 0.45), 0.6) for hx in (16, 168, 392, 528)]
    lampu += [(x + 4, y + 4, 22 if f == 0 else 14, (0.55, 1.0, 0.45), 0.7) for (x, y, f) in pos_kunang]
    adegan = terangi(adegan, lampu)

    # HUD (tidak ikut gelap)
    wajah = perot.jadi(perot.DEPAN_DIAM, bayang=False)[1:16, 7:25]
    bingkai = px.latar(22, 19, "malam_0")
    bingkai = px.tempel(bingkai, wajah, 2, 2)
    adegan = px.tempel(adegan, px.garis_luar(bingkai, rgba("kuning_1")), 8, 8)
    bar = px.latar(100, 8, "garis")
    bar[1:7, 1:76] = rgba("merah_2")
    bar[1, 1:76] = rgba("merah_3")
    bar[6, 1:76] = rgba("merah_1")
    adegan = px.tempel(adegan, px.garis_luar(bar, rgba("kuning_1")), 36, 12)
    adegan = tulis_angka(adegan, "45", 36, 23)
    adegan = px.tempel(adegan, px.perbesar(ubin.kelopak_mawar(), 2), 548, 8)
    adegan = tulis_angka(adegan, "12", 568, 12)
    adegan = px.tempel(adegan, px.perbesar(ubin.koin(), 2), 596, 8)
    adegan = tulis_angka(adegan, "35", 616, 12)
    for i, ikon in enumerate((ubin.ikon_kendang(), ubin.ikon_gong(), ubin.ikon_korek())):
        kotak = px.latar(20, 20, "malam_1")
        kotak = px.tempel(kotak, ikon, 2, 2)
        adegan = px.tempel(adegan, px.garis_luar(kotak, rgba("kuning_1")), 8 + i * 26, 330)
    return adegan


# ---------------------------------------------------------------- lembar gaya

def _font(ukuran: int, tebal: bool = False):
    nama = "DejaVuSans-Bold.ttf" if tebal else "DejaVuSans.ttf"
    try:
        return ImageFont.truetype(f"/usr/share/fonts/truetype/dejavu/{nama}", ukuran)
    except OSError:
        return ImageFont.load_default()


def lembar_gaya() -> Image.Image:
    S = 3
    lebar = 1240
    kanvas = Image.new("RGBA", (lebar, 1700), PALET["malam_1"])
    d = ImageDraw.Draw(kanvas)
    judul, sub = _font(26, True), _font(16, True)
    kecil = _font(13)
    y = 20
    d.text((24, y), "Dongkrek: Mayangkoro — lembar gaya visual (DRAF)", font=judul, fill=PALET["bulan"])
    y += 40
    d.text((24, y), "Pixel art 32x32, sudut pandang 3/4, dibuat dari skrip tools/art. Diperbesar 3x.",
           font=kecil, fill=PALET["putih_1"])
    y += 34

    def tempel_img(arr, x, y, skala=S):
        im = Image.fromarray(px.perbesar(arr, skala), "RGBA")
        kanvas.alpha_composite(im, (x, y))
        return im.size

    def tanah_latar(w, h):
        return px.latar(w, h, "tanah_1")

    # Palet
    d.text((24, y), "Palet", font=sub, fill=PALET["kuning_3"])
    y += 26
    x = 24
    for i, (nama, kode) in enumerate(PALET.items()):
        if nama == "bayang_tanah":
            continue
        d.rectangle([x, y, x + 22, y + 22], fill=kode)
        x += 24
        if x > lebar - 40:
            x = 24
            y += 24
    y += 40

    # Perot
    d.text((24, y), "Roro Perot: delapan arah (diam, lalu dash), dan siklus jalan lima pose dasar",
           font=sub, fill=PALET["kuning_3"])
    y += 26
    fr = frame_perot()
    for kolom in (0, 5):
        x = 24
        for arah, _, _ in perot.ARAH_8:
            tempel_img(px.tempel(tanah_latar(32, 32), fr[arah][kolom]), x, y)
            x += 32 * S + 6
        y += 32 * S + 6
    for kelompok in (("bawah", "bawah_kanan", "kanan"), ("atas_kanan", "atas")):
        x = 24
        for arah in kelompok:
            for f in fr[arah][1:5]:
                tempel_img(px.tempel(tanah_latar(32, 32), f), x, y, 2)
                x += 32 * 2 + 4
            x += 14
        y += 32 * 2 + 6
    y += 20

    # Genderuwo
    d.text((24, y), "Lima genderuwo sesuai perannya", font=sub, fill=PALET["kuning_3"])
    y += 26
    x = 24
    for nama, jenis in genderuwo.JENIS.items():
        tempel_img(px.tempel(tanah_latar(64, 64), genderuwo.buat(nama)), x, y)
        d.text((x, y + 64 * S + 4), jenis["nama"].replace("Genderuwo ", ""), font=_font(14, True),
               fill=PALET["bulan"])
        for i, baris in enumerate(jenis["peran"].split(", ")):
            d.text((x, y + 64 * S + 22 + i * 14), baris, font=_font(11), fill=PALET["putih_1"])
        x += 64 * S + 12
    y += 64 * S + 62

    # Warga, musuh, properti
    d.text((24, y), "Warga pendopo, contoh musuh, properti, dan ikon", font=sub, fill=PALET["kuning_3"])
    y += 26
    x = 24
    for spr in (warga.eyang(), warga.ronda()):
        tempel_img(px.tempel(tanah_latar(32, 32), spr), x, y)
        x += 32 * S + 10
    tempel_img(px.tempel(tanah_latar(24, 24), musuh.kabut(0)), x, y)
    x += 24 * S + 14
    for f in range(3):
        tempel_img(px.tempel(tanah_latar(16, 32), ubin.oncor(f)), x, y)
        x += 16 * S + 6
    x += 8
    tempel_img(px.tempel(tanah_latar(48, 64), ubin.pohon_beringin()), x, y)
    x += 48 * S + 12
    rumah = ubin.rumah()
    tempel_img(px.tempel(tanah_latar(rumah.shape[1], rumah.shape[0]), rumah), x, y)
    y += 72 * S + 20

    x = 24
    ubin_set = [ubin.tanah(0), ubin.tanah(1), ubin.tanah(2), ubin.jalan(0), ubin.jalan(1),
                ubin.rumput(0), ubin.rumput(1), ubin.gedhek(), ubin.atap_dinding(),
                ubin.pagar_bambu(), ubin.batu(), ubin.semak()]
    for u in ubin_set:
        tempel_img(px.tempel(tanah_latar(16, 16), u), x, y)
        x += 16 * S + 6
    x += 12
    for f in range(4):
        tempel_img(px.tempel(px.latar(8, 8, "malam_0"), ubin.kunang_kunang(f)), x, y)
        x += 8 * S + 4
    y += 16 * S + 12
    x = 24
    for ikon in (ubin.kelopak_mawar(), ubin.koin()):
        tempel_img(px.tempel(tanah_latar(8, 8), ikon), x, y)
        x += 8 * S + 8
    for ikon in (ubin.ikon_kendang(), ubin.ikon_gong(), ubin.ikon_korek()):
        tempel_img(px.tempel(px.latar(16, 16, "malam_1"), ikon), x, y)
        x += 16 * S + 8
    y += 16 * S + 24
    return kanvas.crop((0, 0, lebar, y))


def main() -> None:
    ekspor_perot()
    ekspor_lain()
    m = mockup()
    px.simpan(px.perbesar(m, 2), DOKS / "mockup-kampung.png")
    lembar_gaya().save(DOKS / "lembar-gaya.png", optimize=True)
    print("Aset gambar selesai dibuat di", ASET.relative_to(AKAR))


if __name__ == "__main__":
    main()
