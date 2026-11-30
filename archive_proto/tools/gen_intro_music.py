#!/usr/bin/env python3
"""Generator stylowego utworu ProTracker (.MOD, 4 kanaly M.K.) dla intra AETHER FALCON: VANGUARD."""
import math
import os
import struct

PERIOD_TABLE = {
    "C-1": 856, "C#1": 808, "D-1": 762, "D#1": 720, "E-1": 678, "F-1": 640,
    "F#1": 604, "G-1": 570, "G#1": 538, "A-1": 508, "A#1": 480, "B-1": 453,
    "C-2": 428, "C#2": 404, "D-2": 381, "D#2": 360, "E-2": 339, "F-2": 320,
    "F#2": 302, "G-2": 285, "G#2": 269, "A-2": 254, "A#2": 240, "B-2": 226,
    "C-3": 214, "C#3": 202, "D-3": 190, "D#3": 180, "E-3": 170, "F-3": 160,
    "F#3": 151, "G-3": 143, "G#3": 135, "A-3": 127, "A#3": 120, "B-3": 113,
}


def clamp_s8(val):
    v = int(round(val))
    if v > 127:
        return 127
    if v < -128:
        return -128
    return v


def make_samples():
    # S1: AETHER PAD (512B loop) - bogaty cieply pad z odstrojeniem i 2. harmoniczna
    s1 = bytearray()
    for i in range(512):
        t = i / 512.0
        v = (
            0.55 * math.sin(2 * math.pi * t * 4)
            + 0.25 * math.sin(2 * math.pi * t * 8 + 0.4)
            + 0.20 * math.sin(2 * math.pi * t * 12)
        )
        s1.append(clamp_s8(v * 115) & 0xFF)

    # S2: SYNTHWAVE BASS (128B loop) - miesisty bas piloksztaltno-prostokatny
    s2 = bytearray()
    for i in range(128):
        t = (i % 64) / 64.0
        saw = 2.0 * t - 1.0
        sub = 1.0 if (i % 128) < 64 else -1.0
        v = 0.65 * saw + 0.35 * sub
        s2.append(clamp_s8(v * 118) & 0xFF)

    # S3: CRYSTAL LEAD (64B loop) - dzwiek FM do arpeggio i melodii
    s3 = bytearray()
    for i in range(64):
        t = i / 64.0
        mod = math.sin(2 * math.pi * t * 2) * 1.1
        v = math.sin(2 * math.pi * t + mod) * 0.8 + 0.2 * math.sin(2 * math.pi * t * 3)
        s3.append(clamp_s8(v * 115) & 0xFF)

    # S4: KICK DRUM (1536B one-shot) - mocna stopa z opadajacym skokiem czestotliwosci
    s4 = bytearray()
    phase = 0.0
    for i in range(1536):
        t = i / 1536.0
        freq = 0.14 * math.exp(-t * 6.5) + 0.025
        phase += freq
        env = math.exp(-t * 4.2)
        click = math.exp(-t * 28.0) * 0.4
        v = (math.sin(2 * math.pi * phase) + click) * env
        s4.append(clamp_s8(v * 124) & 0xFF)
    s4[0] = s4[1] = 0

    # S5: SNARE / HAT (1280B one-shot) - werbel z korpusem i szumem
    s5 = bytearray()
    rng = 1337
    for i in range(1280):
        t = i / 1280.0
        rng = (rng * 1103515245 + 12345) & 0x7FFFFFFF
        noise = ((rng >> 16) & 0xFF) / 127.5 - 1.0
        body = math.sin(2 * math.pi * i * 0.075) * math.exp(-t * 10.0)
        v = (0.70 * noise * math.exp(-t * 5.0) + 0.45 * body)
        s5.append(clamp_s8(v * 115) & 0xFF)
    s5[0] = s5[1] = 0

    # S6: HI-HAT (512B one-shot) - krotki metaliczny cyklik
    s6 = bytearray()
    rng = 98765
    for i in range(512):
        t = i / 512.0
        rng = (rng * 1664525 + 1013904223) & 0x7FFFFFFF
        noise = ((rng >> 16) & 0xFF) / 127.5 - 1.0
        hp = noise if (i & 1) == 0 else -noise * 0.7
        v = hp * math.exp(-t * 8.5)
        s6.append(clamp_s8(v * 95) & 0xFF)
    s6[0] = s6[1] = 0

    return [
        ("AETHER PAD", s1, 56, 0, 256),
        ("SYNTH BASS", s2, 62, 0, 64),
        ("CRYSTAL LEAD", s3, 52, 0, 32),
        ("ORBITAL KICK", s4, 64, 0, 1),
        ("CYBER SNARE", s5, 58, 0, 1),
        ("CRISP HIHAT", s6, 36, 0, 1),
    ]


def encode_note(smp, note, eff=0, param=0):
    per = PERIOD_TABLE.get(note, 0) if note else 0
    b0 = (smp & 0xF0) | ((per >> 8) & 0x0F)
    b1 = per & 0xFF
    b2 = ((smp & 0x0F) << 4) | (eff & 0x0F)
    b3 = param & 0xFF
    return bytes((b0, b1, b2, b3))


def build_patterns():
    # Progresja 4 patternow: A-moll -> F-dur -> G-dur -> E-moll/E-dur (sci-fi synthwave)
    chords = [
        ("A-1", ["A-2", "C-3", "E-3", "A-3"], "A-2", ["A-2", "C-3", "E-3", "A-3", "G-3", "E-3", "C-3", "E-3"]),
        ("F-1", ["F-2", "A-2", "C-3", "F-3"], "F-2", ["F-2", "A-2", "C-3", "F-3", "E-3", "C-3", "A-2", "C-3"]),
        ("G-1", ["G-2", "B-2", "D-3", "G-3"], "G-2", ["G-2", "B-2", "D-3", "G-3", "F#3", "D-3", "B-2", "D-3"]),
        ("E-1", ["E-2", "G#2", "B-2", "E-3"], "E-2", ["E-2", "G#2", "B-2", "E-3", "D-3", "B-2", "G#2", "B-2"]),
    ]
    melody_notes = [
        {0: "E-3", 12: "C-3", 16: "A-2", 24: "B-2", 32: "C-3", 44: "D-3", 48: "E-3", 56: "G-3"},
        {0: "A-3", 12: "F-3", 16: "C-3", 24: "D-3", 32: "E-3", 44: "C-3", 48: "A-2", 56: "C-3"},
        {0: "B-2", 12: "G-2", 16: "D-3", 24: "B-2", 32: "G-3", 44: "F#3", 48: "D-3", 56: "B-2"},
        {0: "E-3", 12: "B-2", 16: "G#2", 24: "B-2", 32: "E-3", 44: "D-3", 48: "C-3", 56: "B-2"},
    ]

    patterns = []
    for p_idx, (bass_root, arp_notes, pad_note, lead_seq) in enumerate(chords):
        pat = bytearray()
        mel = melody_notes[p_idx]
        for row in range(64):
            # Ch0: Perkusja (Stopa 0/8/16/24..., Werbel 8/24/40/56, Hi-hat na pozostalych parzystych)
            if row == 0 and p_idx == 0:
                c0 = encode_note(4, "C-2", 0x0F, 5)  # Speed = 5 (dynamiczne tempo ~150 BPM)
            elif row % 16 == 0 or row % 16 == 10:
                c0 = encode_note(4, "C-2", 0x0C, 64)
            elif row % 16 == 8:
                c0 = encode_note(5, "D-2", 0x0C, 56)
            elif row % 2 == 0:
                c0 = encode_note(6, "F-3", 0x0C, 30)
            else:
                c0 = encode_note(0, None)

            # Ch1: Pulsujacy bas (co 2 wiersze z akcentem i wybrzmiewaniem)
            if row % 4 == 0:
                note = bass_root if (row % 8 == 0) else (bass_root[:-1] + "2")
                c1 = encode_note(2, note, 0x0C, 60)
            elif row % 4 == 2:
                c1 = encode_note(2, bass_root, 0x0C, 34)
            else:
                c1 = encode_note(0, None)

            # Ch2: Krystaliczna melodia / Arpeggio z echem Cxx
            if row in mel:
                c2 = encode_note(3, mel[row], 0x0C, 54)
            elif (row - 3) in mel:
                c2 = encode_note(3, mel[row - 3], 0x0C, 22)
            elif row % 4 == 2:
                arp_n = arp_notes[(row // 4) % len(arp_notes)]
                c2 = encode_note(3, arp_n, 0x0C, 28)
            else:
                c2 = encode_note(0, None)

            # Ch3: Pad orbitalny (dlugie akordy + zmiana co 32 wiersze)
            if row == 0:
                c3 = encode_note(1, pad_note, 0x0C, 46)
            elif row == 32:
                c3 = encode_note(1, lead_seq[2], 0x0C, 42)
            else:
                c3 = encode_note(0, None)

            pat += c0 + c1 + c2 + c3
        patterns.append(bytes(pat))
    return patterns


def write_mod(out_path):
    samples = make_samples()
    patterns = build_patterns()
    order = [0, 1, 2, 3]

    buf = bytearray()
    buf += b"AETHER VANGUARD\x00".ljust(20, b"\x00")[:20]

    for i in range(31):
        if i < len(samples):
            name, data, vol, rep_st, rep_ln = samples[i]
            buf += name.encode("ascii")[:22].ljust(22, b"\x00")
            buf += struct.pack(">HBBHH", len(data) // 2, 0, vol, rep_st, rep_ln)
        else:
            buf += b"\x00" * 22 + struct.pack(">HBBHH", 0, 0, 0, 0, 1)

    buf.append(len(order))
    buf.append(127)
    order_tbl = bytes(order) + b"\x00" * (128 - len(order))
    buf += order_tbl
    buf += b"M.K."

    for p in patterns:
        buf += p
    for _, data, _, _, _ in samples:
        buf += data

    with open(out_path, "wb") as f:
        f.write(buf)
    print(f"[OK] Wygenerowano {out_path} ({len(buf)} bajtow, {len(patterns)} patternow)")


if __name__ == "__main__":
    root = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
    write_mod(os.path.join(root, "data", "exo_theme.mod"))
