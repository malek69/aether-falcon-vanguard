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
    dt = b"WHDLoad" + bytes([0]) + b""
    dt_blk = struct.pack(">I", len(dt)) + dt
    tt_entries = b"".join(struct.pack(">I", len(x) + 1) + x.encode("ascii") + b"" + bytes() + b"" for x in tooltypes)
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

    exe_path = os.path.join(pkg_dir, "AETHER_FALCON")
    slave_path = os.path.join(pkg_dir, "AetherFalcon.slave")

    print(f"[*] Kompilacja nowej gry {profile} ({cpu})...")
    subprocess.run([
        "vasmm68k_mot", cpu, *defs, "-Fhunkexe", "-nosym",
        f"-I{GAME_DIR}", f"-I{ENG_DIR}", "-Irefs/aura3d/demo_v1",
        os.path.join(GAME_DIR, "main.s"), "-o", exe_path
    ], check=True)

    subprocess.run([
        "vasmm68k_mot", cpu, *defs, "-Fhunkexe", "-nosym",
        f"-I{ENG_DIR}",
        os.path.join(ENG_DIR, "af_whdload_slave.s"), "-o", slave_path
    ], check=True)

    write_whdload_info(os.path.join(pkg_dir, f"{pkg_name}.info"), "AetherFalcon.slave")
    write_whdload_info(os.path.join(tmp_w, f"{pkg_name}.info"), "AetherFalcon.slave")

    with open(os.path.join(s_dir, "startup-sequence"), "w", newline=chr(10)) as sf:
        sf.write(f"cd {pkg_name}" + chr(10) + "AETHER_FALCON" + chr(10))

    zip_path = os.path.join(BUILD_DIR, f"AetherFalcon_AGA{sfx}_FSUAE.zip")
    if os.path.exists(zip_path): os.remove(zip_path)
    with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_DEFLATED) as zf:
        for bd, dirs, files in os.walk(tmp_w):
            dirs.sort()
            for fn in sorted(files):
                full = os.path.join(bd, fn)
                zf.write(full, os.path.relpath(full, tmp_w))

    lha_bin = shutil.which("lha")
    if lha_bin:
        lha_path = os.path.join(BUILD_DIR, f"AetherFalcon_AGA{sfx}.lha")
        if os.path.exists(lha_path): os.remove(lha_path)
        env = os.environ.copy()
        env["TMPDIR"] = "/tmp"
        subprocess.run([lha_bin, "ao1w=/tmp", lha_path, pkg_name, f"{pkg_name}.info", "S"], cwd=tmp_w, env=env, check=True)

    shutil.rmtree(tmp_w, ignore_errors=True)
    print(f"[OK] {profile}: {zip_path}")

if __name__ == "__main__":
    for t in ("thea1200", "thea1200_pl", "thea1200_en"):
        build_profile(t)
