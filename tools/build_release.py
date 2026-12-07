#!/usr/bin/env python3
import argparse, os, shutil, struct, subprocess, tempfile, zipfile

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
ENG_DIR = os.path.join(ROOT, "engine")
GAME_DIR = os.path.join(ROOT, "game")
ASSETS_DIR = os.path.join(ROOT, "assets")
BUILD_DIR = os.path.join(ROOT, "build")

PROFILES = {
    "thea1200":    ("-m68040", ["-DFULL_RES", "-DWIDESCREEN_16_9", "-DLANG_PL"], "_THEA1200"),
    "thea1200_pl": ("-m68040", ["-DFULL_RES", "-DWIDESCREEN_16_9", "-DLANG_PL"], "_THEA1200_PL"),
    "thea1200_en": ("-m68040", ["-DFULL_RES", "-DWIDESCREEN_16_9"], "_THEA1200_EN"),
}

def write_whdload_info(path, slave_name):
    tooltypes = ("SLAVE=" + slave_name, "NoMMU")
    hdr = struct.pack(">HH", 0xE310, 1)
    gad = struct.pack(">IhhhhHHHIIIIIHI", 0, 0, 0, 32, 16, 4, 3, 1, 1, 0, 0, 0, 0, 0, 0)
    body = struct.pack(">BBIIIIIII", 4, 0, 1, 1, 0x80000000, 0x80000000, 0, 0, 8192)
    img = struct.pack(">hhhhhIBBI", 0, 0, 32, 16, 1, 1, 1, 0, 0) + (bytes((255, 0, 255, 0)) * 16)
    dt = b"WHDLoad\x00"
    dt_blk = struct.pack(">I", len(dt)) + dt
    tt_entries = b"".join(struct.pack(">I", len(x) + 1) + x.encode("ascii") + b"\x00" for x in tooltypes)
    tt_blk = struct.pack(">I", (len(tooltypes) + 1) * 4) + tt_entries
    with open(path, "wb") as f:
        f.write(hdr + gad + body + img + dt_blk + tt_blk)

def build_profile(profile):
    cpu, defs, sfx = PROFILES[profile]
    os.makedirs(BUILD_DIR, exist_ok=True)
    tmp_w = tempfile.mkdtemp(prefix="af_new_")
    pkg_name = "AetherFalcon"
    pkg_dir = os.path.join(tmp_w, pkg_name)
    s_dir = os.path.join(tmp_w, "S")
    os.makedirs(pkg_dir, exist_ok=True)
    os.makedirs(s_dir, exist_ok=True)
    shutil.copytree(ASSETS_DIR, os.path.join(pkg_dir, "assets"), dirs_exist_ok=True)
    vec_dir = os.path.join(ROOT, "cutscenes_vec3d")
    if os.path.isdir(vec_dir):
        shutil.copytree(vec_dir, os.path.join(pkg_dir, "cutscenes_vec3d"), dirs_exist_ok=True)

    exe_path = os.path.join(pkg_dir, "AETHER_FALCON")
    slave_path = os.path.join(pkg_dir, "AetherFalcon.slave")

    print(f"[*] Kompilacja Aether Falcon {profile} ({cpu})...")
    subprocess.run([
        "vasmm68k_mot", cpu, *defs, "-Fhunkexe", "-kick1hunks", "-sd", "-no-opt", "-nosym",
        f"-I{GAME_DIR}", f"-I{ENG_DIR}",
        os.path.join(GAME_DIR, "main.s"), "-o", exe_path
    ], check=True)

    subprocess.run([
        "vasmm68k_mot", cpu, *defs, "-Fhunkexe", "-nosym",
        f"-I{ENG_DIR}",
        os.path.join(ENG_DIR, "af_whdload_slave.s"), "-o", slave_path
    ], check=True)

    write_whdload_info(os.path.join(pkg_dir, "AetherFalcon.info"), "AetherFalcon.slave")
    write_whdload_info(os.path.join(tmp_w, "AetherFalcon.info"), "AetherFalcon.slave")

    with open(os.path.join(s_dir, "startup-sequence"), "w") as f:
        f.write(f"cd DH0:{pkg_name}\nAETHER_FALCON\n")

    zip_out = os.path.join(BUILD_DIR, f"AetherFalcon_AGA{sfx}_FSUAE.zip")
    with zipfile.ZipFile(zip_out, "w", zipfile.ZIP_DEFLATED) as zf:
        for root, _, files in os.walk(tmp_w):
            for fn in files:
                full = os.path.join(root, fn)
                rel = os.path.relpath(full, tmp_w)
                zf.write(full, rel)

    lha_out = os.path.join(BUILD_DIR, f"AetherFalcon_AGA{sfx}.lha")
    if os.path.exists(lha_out):
        os.remove(lha_out)
    subprocess.run(["lha", "-ao5", lha_out, pkg_name, f"{pkg_name}.info", "S"], cwd=tmp_w, check=True)
    shutil.rmtree(tmp_w, ignore_errors=True)
    print(f"[OK] Gotowe: {zip_out} ({os.path.getsize(zip_out)//1024} KB) oraz {lha_out}")

def verify_profile(profile):
    cpu, defs, _ = PROFILES[profile]
    tmp_w = tempfile.mkdtemp(prefix="af_verify_")
    try:
        exe_path = os.path.join(tmp_w, "AETHER_FALCON")
        slave_path = os.path.join(tmp_w, "AetherFalcon.slave")
        print(f"[*] Weryfikacja kompilacji {profile} ({cpu})...")
        subprocess.run([
            "vasmm68k_mot", cpu, *defs, "-Fhunkexe", "-kick1hunks", "-sd", "-no-opt", "-nosym",
            f"-I{GAME_DIR}", f"-I{ENG_DIR}",
            os.path.join(GAME_DIR, "main.s"), "-o", exe_path
        ], check=True)
        subprocess.run([
            "vasmm68k_mot", cpu, *defs, "-Fhunkexe", "-nosym",
            f"-I{ENG_DIR}",
            os.path.join(ENG_DIR, "af_whdload_slave.s"), "-o", slave_path
        ], check=True)
        print(f"[OK] Weryfikacja {profile} zakończona pomyślnie.")
    finally:
        shutil.rmtree(tmp_w, ignore_errors=True)

if __name__ == "__main__":
    subprocess.run(["python3", os.path.join(ROOT, "tools", "gen_vec_cutscenes.py")], check=True)

    ap = argparse.ArgumentParser()
    ap.add_argument("--profile", default="thea1200_pl")
    ap.add_argument("--all", action="store_true", help="Zbuduj lub zweryfikuj profile thea1200_pl oraz thea1200_en")
    ap.add_argument("--verify", action="store_true", help="Tylko zweryfikuj kompilację bez tworzenia paczek ZIP/LHA")
    args = ap.parse_args()
    targets = ["thea1200_pl", "thea1200_en"] if args.all else [args.profile]
    for t in targets:
        if args.verify:
            verify_profile(t)
        else:
            build_profile(t)
