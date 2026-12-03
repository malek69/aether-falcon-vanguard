#!/usr/bin/env python3
import argparse, os, struct
import numpy as np

def lp(x, a=0.22):
    y = np.zeros_like(x); s = 0.0
    for i, v in enumerate(x): s += a * (v - s); y[i] = s
    return y

def build_bank():
    # 1. ANALOG BASS (4096 B, zapetlony)
    t1 = np.arange(4096) / 4096.0
    b = 0.65*np.sin(2*np.pi*32*t1) + 0.25*np.sin(2*np.pi*64*t1) + 0.10*np.sin(2*np.pi*96*t1)
    s1 = np.clip(lp(b, 0.28)*115, -127, 127).astype(np.int8).tobytes()
    # 2. WARM STRINGS PAD (8192 B, zapetlony chorus)
    t2 = np.arange(8192) / 8192.0
    p = (0.35*np.sin(2*np.pi*64*t2) + 0.30*np.sin(2*np.pi*65*t2+0.7) +
         0.20*np.sin(2*np.pi*128*t2+1.4) + 0.15*np.sin(2*np.pi*192*t2))
    s2 = np.clip(lp(p, 0.18)*105, -127, 127).astype(np.int8).tobytes()
    # 3. BELL SYNTH LEAD (4096 B, zapetlony z delikatnym vibrato)
    vib = 0.12*np.sin(2*np.pi*4*t1)
    ld = 0.55*np.sin(2*np.pi*64*t1+vib) + 0.30*np.sin(2*np.pi*128*t1+vib) + 0.15*np.sin(2*np.pi*256*t1)
    s3 = np.clip(lp(ld, 0.26)*104, -127, 127).astype(np.int8).tobytes()
    # 4. PUNCH KICK (2048 B)
    t4 = np.arange(2048) / 2048.0
    k = np.sin(2*np.pi*(2.5 + 22.0*np.exp(-t4*12.0))*t4) * np.exp(-t4*6.5)
    s4 = np.clip(k*122, -127, 127).astype(np.int8).tobytes()
    # 5. REVERB SNARE (2048 B)
    rng = np.random.default_rng(1994)
    sn = (0.35*np.sin(2*np.pi*22*t4)*np.exp(-t4*14) + 0.65*lp(rng.uniform(-1,1,2048),0.35))*np.exp(-t4*7.5)
    s5 = np.clip(sn*114, -127, 127).astype(np.int8).tobytes()
    # 6. HI-HAT (1024 B)
    t6 = np.arange(1024) / 1024.0
    hh = (rng.uniform(-1,1,1024) - lp(rng.uniform(-1,1,1024), 0.5)) * np.exp(-t6*18.0)
    s6 = np.clip(hh*85, -127, 127).astype(np.int8).tobytes()
    return [
        (b"ANALOG BASS".ljust(22,b"\0"), 2048, 0, 58, 0, 2048, s1),
        (b"WARM STRINGS".ljust(22,b"\0"), 4096, 0, 42, 0, 4096, s2),
        (b"BELL LEAD".ljust(22,b"\0"), 2048, 0, 48, 0, 2048, s3),
        (b"PUNCH KICK".ljust(22,b"\0"), 1024, 0, 60, 0, 1, s4),
        (b"REVERB SNARE".ljust(22,b"\0"), 1024, 0, 48, 0, 1, s5),
        (b"CRISP HIHAT".ljust(22,b"\0"), 512, 0, 32, 0, 1, s6),
    ]

THEMES = {
    "intro":    (8, [570,0,570,0,508,0,508,0,640,0,640,0,570,0,508,0], [285,0,0,0,254,0,0,0,320,0,0,0,285,0,254,0], [214,0,190,0,160,0,143,0,160,0,190,0,214,0,254,0], [1,0,3,0,2,0,3,0,1,0,3,0,2,0,3,3]),
    "briefing": (7, [428,0,428,0,381,0,381,0,480,0,480,0,428,0,381,0], [214,0,0,0,190,0,0,0,240,0,0,0,214,0,190,0], [160,0,143,127,0,0,143,0,160,0,190,0,214,0,190,0], [1,3,0,3,2,3,0,3,1,3,0,3,2,3,0,3]),
    "action":   (6, [428,428,214,428,381,381,190,381,320,320,160,320,381,381,428,0], [214,0,0,0,190,0,0,0,160,0,0,0,190,0,0,0], [143,0,127,107,0,107,127,0,107,0,95,0,107,0,127,143], [1,3,2,3,1,3,2,3,1,3,2,3,1,3,2,2]),
    "planet":   (8, [640,0,0,0,570,0,0,0,508,0,0,0,570,0,0,0], [320,0,0,0,285,0,0,0,254,0,0,0,285,0,0,0], [0,190,0,160,0,143,0,127,0,143,0,160,0,190,0,0], [1,0,3,0,0,0,2,0,1,0,3,0,0,0,2,0]),
}

def note(s, p, e=0, v=0):
    return struct.pack(">BBBB", (s&0xF0)|((p>>8)&0x0F), p&0xFF, ((s&0x0F)<<4)|(e&0x0F), v&0xFF) if (p or e) else b"\0\0\0\0"

def generate_mod(out_path, mood="action"):
    spd, bass, pad, lead, drm = THEMES.get(mood, THEMES["action"])
    smp = build_bank()
    hdr = bytearray(f"VANGUARD {mood.upper()}".encode()[:20].ljust(20, b"\0"))
    for i in range(31):
        hdr += (smp[i][0] + struct.pack(">HBBHH", *smp[i][1:6])) if i < 6 else (b"\0"*22 + struct.pack(">HBBHH",0,0,0,0,1))
    po = bytearray(128); po[0:4] = b"\x00\x01\x02\x03"
    hdr += struct.pack("BB", 4, 127) + bytes(po) + b"M.K."
    pat = bytearray()
    trans = [1.0, 1.0, 0.8909, 1.0]
    for p in range(4):
        tr_mul = trans[p]
        for r in range(64):
            st, trig = (r // 4) % 16, (r % 4 == 0)
            bp = int(bass[st]*tr_mul) if (trig and bass[st]) else 0
            pp = int(pad[st]*tr_mul) if (trig and pad[st]) else 0
            lp = int(lead[st]*tr_mul) if (trig and lead[st]) else 0
            dr = drm[st] if trig else 0
            pat += note(1 if bp else 0, bp, 0x0F if (p==0 and r==0) else 0, spd if (p==0 and r==0) else 0)
            pat += note(2 if pp else 0, pp)
            pat += note(3 if lp else 0, lp)
            if dr == 1: pat += note(4, 320)
            elif dr == 2: pat += note(5, 240)
            elif dr == 3: pat += note(6, 180)
            else: pat += note(0, 0)
    open(out_path, "wb").write(hdr + pat + b"".join(x[6] for x in smp))
    print(f"[OK] {out_path} ({os.path.getsize(out_path)} B)")

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", required=True); ap.add_argument("--mood", default="action")
    a = ap.parse_args(); generate_mod(a.out, a.mood)
