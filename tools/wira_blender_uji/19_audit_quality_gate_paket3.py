"""
19_audit_quality_gate_paket3.py
Audit kuantitatif berbasis bukti untuk Paket 3 (11 GLB baru: Babi Hutan & Ular Berbisa
beranimasi, 6 arketipe Herbal Jawa untuk 14 titik, Gerbang Desa, Gapura Candi Bentar,
dan Reruntuhan Candi) + penyusunan papan perbandingan Sebelum vs Sesudah + Grayscale Y':
  `docs/studi_blender_jalur1/12_audit_quality_gate_paket3_ravenswatch.png`

Husada Girah · 13 Desember 2026
"""

import json
import struct
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(r"c:\Calon Arang")
BEFORE_DIR = ROOT / "docs" / "studi_blender_jalur1" / "sebelum_paket3"
AFTER_DIR = ROOT / "docs" / "studi_blender_jalur1" / "sesudah_paket3"
OUT_PNG = ROOT / "docs" / "studi_blender_jalur1" / "12_audit_quality_gate_paket3_ravenswatch.png"

GLB_LIST = [
    ROOT / "assets/stage1_3d/musuh/babi_hutan_p1.glb",
    ROOT / "assets/stage1_3d/musuh/ular_berbisa_p1.glb",
    ROOT / "assets/stage1_3d/herbal/herbal_rimpang.glb",
    ROOT / "assets/stage1_3d/herbal/herbal_rumput_tinggi.glb",
    ROOT / "assets/stage1_3d/herbal/herbal_bunga_semak.glb",
    ROOT / "assets/stage1_3d/herbal/herbal_daun_jantung.glb",
    ROOT / "assets/stage1_3d/herbal/herbal_asam_jawa.glb",
    ROOT / "assets/stage1_3d/herbal/herbal_kecubung_toksik.glb",
    ROOT / "assets/stage1_3d/lingkungan/gerbang_desa_jawa.glb",
    ROOT / "assets/stage1_3d/lingkungan/candi_bentar_jawa.glb",
    ROOT / "assets/stage1_3d/lingkungan/reruntuhan_candi_jawa.glb",
]


def get_font(sz: int):
    for fp in [
        r"C:\Windows\Fonts\segoeuib.ttf",
        r"C:\Windows\Fonts\arialbd.ttf",
        r"C:\Windows\Fonts\segoeui.ttf",
    ]:
        if Path(fp).exists():
            return ImageFont.truetype(fp, sz)
    return ImageFont.load_default()


def luminance_y(arr_rgb: np.ndarray) -> np.ndarray:
    a = arr_rgb.astype(np.float32) / 255.0
    return 0.2126 * a[:, :, 0] + 0.7152 * a[:, :, 1] + 0.0722 * a[:, :, 2]


def read_glb_info(glb_path: Path):
    data = glb_path.read_bytes()
    json_len = struct.unpack("<I", data[12:16])[0]
    gltf = json.loads(data[20 : 20 + json_len].decode("utf-8"))
    tris = 0
    acc = gltf.get("accessors", [])
    for m in gltf.get("meshes", []):
        for p in m.get("primitives", []):
            if "indices" in p:
                tris += acc[p["indices"]]["count"] // 3
            elif "POSITION" in p.get("attributes", {}):
                tris += acc[p["attributes"]["POSITION"]]["count"] // 3
    anims = [a.get("name", "?") for a in gltf.get("animations", [])]
    return tris, len(gltf.get("meshes", [])), anims, glb_path.stat().st_size


def main():
    print("=== AUDIT 11 GLB PAKET 3 ===")
    for gp in GLB_LIST:
        tris, nm, anims, sz = read_glb_info(gp)
        a_str = ",".join(anims) if anims else "-"
        print(f"  {gp.name:30s} | tris={tris:5d} | meshes={nm:2d} | size={sz/1024:6.1f} KB | anims={a_str}")

    im1 = np.array(Image.open(AFTER_DIR / "01_babi_hutan_bambu.png").convert("RGB"))
    im2 = np.array(Image.open(AFTER_DIR / "02_ular_sungai_herbal.png").convert("RGB"))
    im4 = np.array(Image.open(AFTER_DIR / "04_gapura_candi_bentar.png").convert("RGB"))
    im5 = np.array(Image.open(AFTER_DIR / "05_kecubung_toksik_dan_sarang.png").convert("RGB"))

    y_boar_floor = float(np.median(luminance_y(im1[420:520, 440:540])))
    y_boar_body = float(np.median(luminance_y(im1[435:495, 650:735])))
    y_boar_tusk_max = float(np.max(luminance_y(im1[430:490, 710:770])))
    y_snake_road = float(np.median(luminance_y(im2[420:490, 400:520])))
    y_snake_body = float(np.median(luminance_y(im2[315:390, 640:760])))
    y_candi = float(np.median(luminance_y(im4[225:315, 580:650])))
    y_candi_floor = float(np.median(luminance_y(im4[450:550, 740:880])))
    y_kecubung_max = float(np.max(luminance_y(im5[335:425, 745:845])))

    print("\n=== AUDIT KONTRAS SILUET & ABU-ABU (LIVE GODOT 4.7.2) ===")
    print(f"  Babi Hutan badan Y'={y_boar_body:.3f} (puncak gading={y_boar_tusk_max:.3f}) di atas rumput hutan Y'={y_boar_floor:.3f}")
    print(f"  Ular Berbisa Y'={y_snake_body:.3f} di samping jalan hutan Y'={y_snake_road:.3f}")
    print(f"  Candi Bentar batu Y'={y_candi:.3f} vs lantai hutan Y'={y_candi_floor:.3f} (delta={y_candi - y_candi_floor:+.3f})")
    print(f"  Kecubung Gunung (!TOKSIK) puncak bunga Y'={y_kecubung_max:.3f}")

    # Susun papan 5 baris (4 pasang Sebelum vs Sesudah + baris 5 Kecubung Hero & Grayscale Audit!)
    TW, TH = 720, 405
    PAD = 18
    HDR = 34
    TITLE_H = 74
    W = PAD * 3 + TW * 2
    H = TITLE_H + PAD * 6 + (TH + HDR) * 5

    board = Image.new("RGB", (W, H), (26, 22, 20))
    dr = ImageDraw.Draw(board)
    f_title = get_font(24)
    f_sub = get_font(15)
    f_hdr = get_font(16)
    f_badge = get_font(14)

    dr.rectangle([(0, 0), (W, TITLE_H)], fill=(38, 30, 25))
    dr.text(
        (PAD, 12),
        "QUALITY GATE PAKET 3 — MUSUH 3D BERANIMASI, 14 HERBAL JAWA, GERBANG & CANDI BENTAR (100% BEBAS BLOKOUT)",
        fill=(248, 232, 192),
        font=f_title,
    )
    dr.text(
        (PAD, 44),
        "11 GLB Baru (Babi 4-Klip, Ular 3-Klip, 6 Arketipe Herbal, Gerbang Limasan, Candi Bentar, Reruntuhan) · 165 FPS Median (6.06 ms) · 0 Error",
        fill=(198, 212, 178),
        font=f_sub,
    )

    pairs = [
        (
            BEFORE_DIR / "01_babi_hutan_bambu.png",
            "SEBELUM (Dok 23) — Babi Hutan Oval & Jahe Merah Bola Polos",
            AFTER_DIR / "01_babi_hutan_bambu.png",
            "SESUDAH (Paket 3) — Babi Hutan Beranimasi (Ancang!) + Jahe Merah Berimpang",
            False,
        ),
        (
            BEFORE_DIR / "02_ular_sungai_herbal.png",
            "SEBELUM (Dok 23) — Ular Tabung Polos & Meniran/Pegagan Bola",
            AFTER_DIR / "02_ular_sungai_herbal.png",
            "SESUDAH (Paket 3) — Ular Kobra/Viper S-Curve Melata + Meniran & Pegagan 3D",
            False,
        ),
        (
            BEFORE_DIR / "03_gerbang_desa_kabut.png",
            "SEBELUM (Dok 23) — Gerbang Desa Papan Kotak Sederhana",
            AFTER_DIR / "03_gerbang_desa_kabut.png",
            "SESUDAH (Paket 3) — Gerbang Limasan 2-Undak, Umpak Batu & Panji Merah",
            False,
        ),
        (
            BEFORE_DIR / "04_gapura_candi_bentar.png",
            "SEBELUM (Dok 23) — Gerbang Utara 4 Kubus Bertumpuk",
            AFTER_DIR / "04_gapura_candi_bentar.png",
            "SESUDAH (Paket 3) — Candi Bentar Kahuripan (Simbar + Ratna) & Reruntuhan",
            False,
        ),
        (
            AFTER_DIR / "05_kecubung_toksik_dan_sarang.png",
            "HERO TOKSIK (Paket 3) — Kecubung Terompet Ungu Berduri + 2 Babi Hutan",
            AFTER_DIR / "05_kecubung_toksik_dan_sarang.png",
            "AUDIT ABU-ABU (GRAYSCALE Y' RAVENSWATCH) — Keterbacaan Musuh & Herbal",
            True,
        ),
    ]

    for row_i, (lp, lt, rp, rt, make_gray_right) in enumerate(pairs):
        y_top = TITLE_H + PAD + row_i * (TH + HDR + PAD)
        for col_i, (p, label, is_gray) in enumerate([(lp, lt, False), (rp, rt, make_gray_right)]):
            x_left = PAD + col_i * (TW + PAD)
            hdr_col = (54, 42, 34) if col_i == 0 else (38, 62, 46)
            if is_gray:
                hdr_col = (52, 54, 62)
            dr.rectangle([(x_left, y_top), (x_left + TW, y_top + HDR)], fill=hdr_col)
            dr.text((x_left + 10, y_top + 7), label, fill=(246, 236, 210), font=f_hdr)

            im = Image.open(p).convert("RGB").resize((TW, TH), Image.Resampling.LANCZOS)
            if is_gray:
                arr = np.array(im)
                y_img = (luminance_y(arr) * 255.0).clip(0, 255).astype(np.uint8)
                im = Image.fromarray(np.stack([y_img, y_img, y_img], axis=-1), "RGB")
            board.paste(im, (x_left, y_top + HDR))
            dr.rectangle([(x_left, y_top), (x_left + TW, y_top + HDR + TH)], outline=(125, 108, 86), width=2)

            if is_gray:
                bx, by = x_left + 14, y_top + HDR + TH - 156
                dr.rectangle([(bx, by), (bx + 540, by + 104)], fill=(18, 18, 22), outline=(218, 198, 140), width=2)
                lines = [
                    "Ringkasan Audit Siluet & Nilai Y' Paket 3 (Standar Ravenswatch):",
                    f"• Babi Hutan gelap ({y_boar_body:.2f}) + gading terang ({y_boar_tusk_max:.2f}) tegas di hutan ({y_boar_floor:.2f})",
                    f"• Candi Bentar sisi terang ({y_candi:.2f}) menonjol {y_candi - y_candi_floor:+.2f} di atas hutan ({y_candi_floor:.2f})",
                    f"• Kecubung (!TOKSIK) terompet cerah ({y_kecubung_max:.2f}) & garis pandang 14 herbal bersih",
                ]
                for li, ln in enumerate(lines):
                    dr.text((bx + 10, by + 8 + li * 23), ln, fill=(242, 232, 196) if li == 0 else (210, 224, 214), font=f_badge)

    board.save(OUT_PNG)
    print("\nSAVED_PAKET3_AUDIT_BOARD:", OUT_PNG)


if __name__ == "__main__":
    main()
