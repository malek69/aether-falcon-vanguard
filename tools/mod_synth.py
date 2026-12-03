#!/usr/bin/env python3
import argparse, os, struct
import numpy as np

def lp(x, a=0.25):
    y = np.zeros_like(x); s = 0.0
    for i, v in enumerate(x): s += a * (v - s); y[i] = s
    return y

def make_samples():
    t1 = np.arange(2048) / 2048.0
    s1 = np.clip(lp(0.75*np.sin(2*np.pi*16*t1) + 0.25*np.sin(2*np.pi*32*t1), 0.35)*110, -127, 127).astype(np.int8).tobytes()
    t2 = np.arange(4096) / 4096.0
    s2 = np.clip(lp(0.4*np.sin(2*np.pi*32*t2) + 0.35*np.sin(2*np.pi*33*t2+0.5) + 0.25*np.sin(2*np.pi*64*t2), 0.22)*102, -127, 127).astype(np.int8).tobytes()
    s3 = np.clip(lp(0.6*np.sin(2*np.pi*32*t1) + 0.3*np.sin(2*np.pi*64*t1) + 0.1*np.tanh(2*np.sin(2*np.pi*32*t1)), 0.30)*100, -127, 127).astype(np.int8).tobytes()
    t4 = np.arange(1024) / 1024.0
    s4 = np.clip(np.sin(2*np.pi*(2.0+14.0*np.exp(-t4*9.0))*t4)*np.exp(-t4*5.0)*118, -127, 127).astype(np.int8).tobytes()
    rng = np.random.default_rng(7)
    s5 = np.clip((0.4*np.sin(2*np.pi*14*t4)*np.exp(-t4*10) + 0.6*lp(rng.uniform(-1,1,1024),0.4))*np.exp(-t4*6)*110, -127, 127).astype(np.int8).tobytes()
    return [(b"SUB BASS".ljust(22,b"\0"),1024,0,56,0,1024,s1),(b"SPACE PAD".ljust(22,b"\0"),2048,0,44,0,2048,s2),
            (b"SPACE LEAD".ljust(22,b"\0"),1024,0,48,0,1024,s3),(b"SOFT KICK".ljust(22,b"\0"),512,0,58,0,1,s4),(b"AIR SNARE".ljust(22,b"\0"),512,0,46,0,1,s5)]

SCORES = {
    "intro":    (9, [570,0,570,0,508,0,508,0,640,0,640,0,570,0,508,0], [285,0,0,0,254,0,0,0,320,0,0,0,285,0,254,0], [0,0,214,0,190,0,160,0,0,0,190,0,214,0,254,0], [1,0,0,0,2,0,0,0,1,0,0,0,2,0,0,0]),
    "briefing": (8, [428,0,428,0,381,0,381,0,480,0,480,0,428,0,381,0], [214,0,0,0,190,0,0,0,240,0,0,0,214,0,190,0], [160,0,143,0,127,0,0,0,143,0,160,0,190,0,0,0], [1,0,0,0,2,0,0,0,1,0,0,0,2,0,0,0]),
    "action":   (7, [428,428,0,428,381,381,0,381,320,320,0,320,381,0,428,0], [214,0,0,0,190,0,0,0,160,0,0,0,190,0,0,0], [143,0,127,107,0,0,127,0,107,0,95,0,107,0,127,0], [1,0,2,0,1,0,2,0,1,0,2,0,1,0,2,2]),
    "planet":   (9, [640,0,0,0,570,0,0,0,508,0,0,0,570,0,0,0], [320,0,0,0,285,0,0,0,254,0,0,0,285,0,0,0], [0,190,0,160,0,143,0,0,0,160,0,190,0,214,0,0], [1,0,0,0,0,0,2,0,1,0,0,0,0,0,2,0]),
}

def note(s, p, e=0, v=0):
    return struct.pack(">BBBB", (s&0xF0)|((p>>8)&0x0F), p&0xFF, ((s&0x0F)<<4)|(e&0x0F), v&0xFF) if (p or e) else b"\0\0\0\0"

def generate_mod(out_path, mood="action"):
    spd, bass, pad, lead, drm = SCORES.get(mood, SCORES["action"])
    smp = make_samples()
    hdr = bytearray(f"AETHER {mood.upper()}".encode()[:20].ljust(20, b"\0"))
    for i in range(31):
        hdr += (smp[i][0] + struct.pack(">HBBHH", *smp[i][1:6])) if i < 5 else (b"\0"*22 + struct.pack(">HBBHH",0,0,0,0,1))
    po = bytearray(128); po[0:4] = b"\x00\x01\x02\x03"
    hdr += struct.pack("BB", 4, 127) + bytes(po) + b"M.K."
    pat = bytearray()
    for p in range(4):
        for r in range(64):
            st, tr = (r // 4) % 16, (r % 4 == 0)
            bp = bass[st] if tr else 0
            pp = pad[st] if tr else 0
            lp = lead[st] if tr else 0
            dr = drm[st] if tr else 0
            pat += note(1 if bp else 0, bp, 0x0F if (p==0 and r==0) else 0, spd if (p==0 and r==0) else 0)
            pat += note(2 if pp else 0, pp)
            pat += note(3 if lp else 0, lp)
            pat += note(4 if dr==1 else (5 if dr==2 else 0), 320 if dr==1 else (240 if dr==2 else 0))
    os.makedirs(os.path.dirname(os.path.abspath(out_path)), exist_ok=True)
    open(out_path, "wb").write(hdr + pat + b"".join(x[6] for x in smp))
    print(f"[OK] {out_path} ({os.path.getsize(out_path)} B)")

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", required=True); ap.add_argument("--mood", default="action")
    a = ap.parse_args(); generate_mod(a.out, a.mood)
