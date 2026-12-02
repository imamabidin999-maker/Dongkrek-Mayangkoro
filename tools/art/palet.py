"""Palet warna Dongkrek: Mayangkoro.

Satu palet dipakai bersama oleh semua sprite supaya warnanya serasi.
Patokannya dari GDD: merah dan kuning topeng, kontras dengan biru gelap malam,
ditambah kode warna lima genderuwo.

Setiap sprite memetakan huruf di grid teks ke nama warna di sini.
"""

PALET: dict[str, str] = {
    # Garis dan bayangan
    "garis": "#1b1424",
    "bayang_tanah": "#0a0814",

    # Malam
    "malam_0": "#0f1020",
    "malam_1": "#171a31",
    "malam_2": "#212645",
    "malam_3": "#2d3459",
    "malam_4": "#3f4873",
    "malam_5": "#5a6594",

    # Tanah dan jalan desa
    "tanah_0": "#2a2433",
    "tanah_1": "#3a3142",
    "tanah_2": "#4b4053",
    "tanah_3": "#625468",
    "jalan_0": "#4a4458",
    "jalan_1": "#5d566c",
    "jalan_2": "#736a82",

    # Rumput dan daun
    "rumput_0": "#14262a",
    "rumput_1": "#1d3a37",
    "rumput_2": "#2a5045",
    "rumput_3": "#3d6b55",

    # Kayu, bambu, genteng
    "kayu_0": "#2e1d1b",
    "kayu_1": "#4a2f26",
    "kayu_2": "#6b4530",
    "kayu_3": "#8c5f3d",
    "bambu_0": "#4f4330",
    "bambu_1": "#7a6744",
    "bambu_2": "#a68e5e",
    "genteng_0": "#3e2024",
    "genteng_1": "#62302f",
    "genteng_2": "#86463b",

    # Cahaya oncor, kunang-kunang, bulan
    "api_0": "#c2452a",
    "api_1": "#f08a32",
    "api_2": "#ffc95e",
    "api_3": "#fff1b8",
    "kunang_0": "#7fd16a",
    "kunang_1": "#d8ff9a",
    "bulan": "#f4efd8",

    # Kulit
    "kulit_pucat": "#f0dccb",
    "kulit_pucat_b": "#c9a593",
    "kulit_sawo": "#c98f68",
    "kulit_sawo_b": "#97674d",
    "kulit_tua": "#a8785c",
    "kulit_tua_b": "#77513f",

    # Rambut
    "rambut_0": "#1e1a2c",
    "rambut_1": "#352e4c",
    "uban_0": "#cfcac0",
    "uban_1": "#f2efe6",

    # Kain putih (kebaya, beskap)
    "putih_0": "#7d86a1",
    "putih_1": "#b7bfd0",
    "putih_2": "#eef0f4",

    # Merah (selendang, mawar, Genderuwo Merah)
    "merah_0": "#5c1424",
    "merah_1": "#8c2238",
    "merah_2": "#c8323b",
    "merah_3": "#ee6a52",

    # Kuning dan emas (Genderuwo Kuning, perhiasan)
    "kuning_0": "#6e4a12",
    "kuning_1": "#a8781c",
    "kuning_2": "#d9a82a",
    "kuning_3": "#f5d866",

    # Hitam (Genderuwo Hitam)
    "hitam_0": "#121016",
    "hitam_1": "#2a2633",
    "hitam_2": "#46405a",

    # Putih tulang (Genderuwo Putih)
    "tulang_0": "#8c877b",
    "tulang_1": "#bdb8aa",
    "tulang_2": "#ebe7da",

    # Hijau (Genderuwo Hijau)
    "hijau_0": "#123a28",
    "hijau_1": "#22603f",
    "hijau_2": "#3d8f5a",
    "hijau_3": "#7cc47a",

    # Batik dan kain lain
    "batik_0": "#3b2826",
    "batik_1": "#5a3d33",
    "batik_2": "#c9973e",
    "lurik_0": "#2f3a4f",
    "lurik_1": "#4d5d78",

    # Logam
    "besi_0": "#5d6479",
    "besi_1": "#a7b0c2",
    "besi_2": "#e4e9f2",

    # Mawar
    "mawar_0": "#9c2440",
    "mawar_1": "#e0425a",
    "mawar_2": "#ff8a96",
}


def rgba(nama: str, alpha: int = 255) -> tuple[int, int, int, int]:
    """Ubah nama warna di palet jadi tuple RGBA."""
    kode = PALET[nama].lstrip("#")
    return (int(kode[0:2], 16), int(kode[2:4], 16), int(kode[4:6], 16), alpha)
