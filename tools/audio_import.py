#!/usr/bin/env python3
import argparse, os, struct, subprocess

CHUNK_LEN = 99444   # ~6.0 s przy 16574 Hz (limit Paula 128 KB na sampel)
TOTAL_PCM = CHUNK_LEN * 4

def convert_any_to_mod(in_path, out_path, title="AETHER AMBIENT"):
    if in_path.lower().endswith(".mod"):
        raw = open(in_path, "rb").read()
        if raw[1080:1084] == b"M.K.":
            open(out_path, "wb").write(raw)
            return
    pcm = subprocess.check_output([
        "ffmpeg", "-y", "-i", in_path, "-t", "25", "-ar", "16574", "-ac", "1",
        "-af", "acompressor=threshold=-16dB:ratio=3:makeup=4dB", "-f", "s8", "pipe:1"
    ], stderr=subprocess.DEVNULL)
    pcm = pcm[:TOTAL_PCM].ljust(TOTAL_PCM, b"\x00")
    chunks = [pcm[i*CHUNK_LEN:(i+1)*CHUNK_LEN] for i in range(4)]
    hdr = bytearray(title.encode("ascii", "ignore")[:20].ljust(20, b"\x00"))
    for idx in range(31):
        if idx < 4:
            hdr += f"AMBIENT PART {idx+1}".encode().ljust(22, b"\x00") + struct.pack(">HBBHH", CHUNK_LEN // 2, 0, 64, 0, 1)
        else:
            hdr += b"\x00" * 22 + struct.pack(">HBBHH", 0, 0, 0, 0, 1)
    po = bytearray(128); po[0:4] = b"\x00\x01\x02\x03"
    hdr += struct.pack("BB", 4, 127) + bytes(po) + b"M.K."
    pat = bytearray()
    for p in range(4):
        sid = p + 1
        ch = p % 3
        for r in range(64):
            if r == 0:
                pat += b"\x00" * (ch * 4)
                pat += struct.pack(">BBBB", sid & 0xF0, 214, ((sid & 0x0F) << 4) | 0x0F, 24)
                pat += struct.pack(">BBBB", sid & 0xF0, 214, ((sid & 0x0F) << 4) | 0x0C, 64)
                pat += b"\x00" * ((2 - ch) * 4)
            else:
                pat += b"\x00" * 16
    os.makedirs(os.path.dirname(os.path.abspath(out_path)), exist_ok=True)
    open(out_path, "wb").write(hdr + pat + b"".join(chunks))

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--in", dest="inp", required=True); ap.add_argument("--out", required=True)
    a = ap.parse_args(); convert_any_to_mod(a.inp, a.out, os.path.basename(a.out))
