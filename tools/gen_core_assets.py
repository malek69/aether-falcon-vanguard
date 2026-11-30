#!/usr/bin/env python3
import math, os, random, struct

os.makedirs("assets", exist_ok=True)

# 1. NOWA 24-BITOWA PALETA 256 KOLOROW AGA (8 bankow po 32 kolory dla plynnego cieniowania 3D)
# Bank 0 (0..31):   Chlodna stal / tytan kadlubow
# Bank 1 (32..63):  Zloto / miedz / swiatla hangarow
# Bank 2 (64..95):  Szmaragd / zielen wyzyn planetarnych
# Bank 3 (96..127): Pustynny piaskowiec / kaniony / skala
# Bank 4 (128..159): Gleboki kosmos -> stratosfera -> blekit nieba & turkus HUD
# Bank 5 (160..191): Ogien / plazma silnikow / ostrzezenia bojowe
# Bank 6 (192..223): Fiolet / mgławice / krysztaly Aetheru
# Bank 7 (224..255): Rezerwa kinowa + biel (255 = #F8FCFF)
RAMPS = [
    ((10, 14, 22),  (215, 228, 245)),
    ((28, 16, 6),   (255, 215, 110)),
    ((8, 24, 14),   (130, 230, 150)),
    ((32, 18, 10),  (235, 175, 115)),
    ((4, 8, 22),    (110, 235, 255)),
    ((36, 6, 4),    (255, 195, 70)),
    ((18, 8, 34),   (215, 140, 255)),
    ((16, 18, 24),  (250, 252, 255)),
]

pal = bytearray()
for (r0, g0, b0), (r1, g1, b1) in RAMPS:
    for i in range(32):
        t = i / 31.0
        r = int(round(r0 + (r1 - r0) * t))
        g = int(round(g0 + (g1 - g0) * t))
        b = int(round(b0 + (b1 - b0) * t))
        pal += struct.pack(">I", (r << 16) | (g << 8) | b)
pal[0:4] = struct.pack(">I", 0x02040C)
pal[255*4:256*4] = struct.pack(">I", 0xF8FCFF)
with open("assets/pal256.bin", "wb") as f:
    f.write(pal)

# 2. NOWE TEKSTURY PROCEDURALNE 64x64 (4 tekstury po 4096 B = 16384 B)
tex = bytearray()
for t_idx in range(4):
    base = [0, 32, 128, 160][t_idx]
    for y in range(64):
        for x in range(64):
            if t_idx == 0:    # Panele pancerza z nitami
                v = 18 + ((x ^ y) & 3)
                if x in (0, 32) or y in (0, 32): v = 10
                if (x in (3, 35)) and (y in (3, 35)): v = 26
            elif t_idx == 1:  # Ogniwa solarne / zlote poszycie
                v = 16 + ((x // 8 + y // 8) % 2) * 6 + (x & 3)
            elif t_idx == 2:  # Iluminatory / turkusowe rdzenie energetyczne
                v = 12
                if (y % 16 in (6, 7, 8)) and (x % 8 in (2, 3, 4, 5)):
                    v = 28
            else:             # Dysze plazmowe / silniki
                d = abs(x - 32) + abs(y - 32)
                v = max(8, min(31, 31 - d // 2))
            tex.append(base + v)
with open("assets/textures.bin", "wb") as f:
    f.write(tex)

# 3. NOWA CZCIONKA 8x8 ASCII + POLSKIE ZNAKI (128 znakow x 8 B = 1024 B)
# Pobieramy bazowe glify z systemu Linux lub generujemy czytelny zestaw 8x8
FONT_GLYPHS = {
    ' ': [0,0,0,0,0,0,0,0],
    '!': [0x18,0x18,0x18,0x18,0x18,0x00,0x18,0x00],
    '"': [0x66,0x66,0x24,0x00,0x00,0x00,0x00,0x00],
    '#': [0x24,0x7E,0x24,0x24,0x7E,0x24,0x00,0x00],
    '%': [0x62,0x64,0x08,0x10,0x26,0x46,0x00,0x00],
    '(': [0x0C,0x18,0x30,0x30,0x30,0x18,0x0C,0x00],
    ')': [0x30,0x18,0x0C,0x0C,0x0C,0x18,0x30,0x00],
    '+': [0x00,0x18,0x18,0x7E,0x18,0x18,0x00,0x00],
    ',': [0x00,0x00,0x00,0x00,0x18,0x18,0x30,0x00],
    '-': [0x00,0x00,0x00,0x7E,0x00,0x00,0x00,0x00],
    '.': [0x00,0x00,0x00,0x00,0x00,0x18,0x18,0x00],
    '/': [0x02,0x04,0x08,0x10,0x20,0x40,0x00,0x00],
    '0': [0x3C,0x66,0x6E,0x76,0x66,0x66,0x3C,0x00],
    '1': [0x18,0x38,0x18,0x18,0x18,0x18,0x7E,0x00],
    '2': [0x3C,0x66,0x06,0x0C,0x18,0x30,0x7E,0x00],
    '3': [0x3C,0x66,0x06,0x1C,0x06,0x66,0x3C,0x00],
    '4': [0x0C,0x1C,0x3C,0x6C,0x7E,0x0C,0x0C,0x00],
    '5': [0x7E,0x60,0x7C,0x06,0x06,0x66,0x3C,0x00],
    '6': [0x1C,0x30,0x60,0x7C,0x66,0x66,0x3C,0x00],
    '7': [0x7E,0x66,0x0C,0x18,0x18,0x18,0x18,0x00],
    '8': [0x3C,0x66,0x66,0x3C,0x66,0x66,0x3C,0x00],
    '9': [0x3C,0x66,0x66,0x3E,0x06,0x0C,0x38,0x00],
    ':': [0x00,0x18,0x18,0x00,0x18,0x18,0x00,0x00],
    ';': [0x00,0x18,0x18,0x00,0x18,0x18,0x30,0x00],
    '<': [0x06,0x0C,0x18,0x30,0x18,0x0C,0x06,0x00],
    '=': [0x00,0x00,0x7E,0x00,0x7E,0x00,0x00,0x00],
    '>': [0x60,0x30,0x18,0x0C,0x18,0x30,0x60,0x00],
    '?': [0x3C,0x66,0x06,0x0C,0x18,0x00,0x18,0x00],
    'A': [0x18,0x3C,0x66,0x66,0x7E,0x66,0x66,0x00],
    'B': [0x7C,0x66,0x66,0x7C,0x66,0x66,0x7C,0x00],
    'C': [0x3C,0x66,0x60,0x60,0x60,0x66,0x3C,0x00],
    'D': [0x78,0x6C,0x66,0x66,0x66,0x6C,0x78,0x00],
    'E': [0x7E,0x60,0x60,0x78,0x60,0x60,0x7E,0x00],
    'F': [0x7E,0x60,0x60,0x78,0x60,0x60,0x60,0x00],
    'G': [0x3C,0x66,0x60,0x6E,0x66,0x66,0x3E,0x00],
    'H': [0x66,0x66,0x66,0x7E,0x66,0x66,0x66,0x00],
    'I': [0x3C,0x18,0x18,0x18,0x18,0x18,0x3C,0x00],
    'J': [0x1E,0x0C,0x0C,0x0C,0x6C,0x6C,0x38,0x00],
    'K': [0x66,0x6C,0x78,0x70,0x78,0x6C,0x66,0x00],
    'L': [0x60,0x60,0x60,0x60,0x60,0x60,0x7E,0x00],
    'M': [0x63,0x77,0x7F,0x6B,0x63,0x63,0x63,0x00],
    'N': [0x66,0x76,0x7E,0x7E,0x6E,0x66,0x66,0x00],
    'O': [0x3C,0x66,0x66,0x66,0x66,0x66,0x3C,0x00],
    'P': [0x7C,0x66,0x66,0x7C,0x60,0x60,0x60,0x00],
    'Q': [0x3C,0x66,0x66,0x66,0x6A,0x6C,0x36,0x00],
    'R': [0x7C,0x66,0x66,0x7C,0x6C,0x66,0x66,0x00],
    'S': [0x3C,0x66,0x60,0x3C,0x06,0x66,0x3C,0x00],
    'T': [0x7E,0x18,0x18,0x18,0x18,0x18,0x18,0x00],
    'U': [0x66,0x66,0x66,0x66,0x66,0x66,0x3C,0x00],
    'V': [0x66,0x66,0x66,0x66,0x66,0x3C,0x18,0x00],
    'W': [0x63,0x63,0x63,0x6B,0x7F,0x77,0x63,0x00],
    'X': [0x66,0x66,0x3C,0x18,0x3C,0x66,0x66,0x00],
    'Y': [0x66,0x66,0x66,0x3C,0x18,0x18,0x18,0x00],
    'Z': [0x7E,0x06,0x0C,0x18,0x30,0x60,0x7E,0x00],
    '[': [0x3C,0x30,0x30,0x30,0x30,0x30,0x3C,0x00],
    ']': [0x3C,0x0C,0x0C,0x0C,0x0C,0x0C,0x3C,0x00],
    '_': [0x00,0x00,0x00,0x00,0x00,0x00,0x7E,0x00],
}
# Polskie znaki na pozycjach 1..9
PL_GLYPHS = {
    1: [0x18,0x3C,0x66,0x7E,0x66,0x66,0x0C,0x06], # A ogonek
    2: [0x0C,0x18,0x3C,0x60,0x60,0x66,0x3C,0x00], # C kreska
    3: [0x7E,0x60,0x78,0x60,0x7E,0x0C,0x06,0x00], # E ogonek
    4: [0x60,0x64,0x68,0x70,0x60,0x60,0x7E,0x00], # L kreska
    5: [0x0C,0x18,0x66,0x76,0x7E,0x6E,0x66,0x00], # N kreska
    6: [0x0C,0x18,0x3C,0x66,0x66,0x66,0x3C,0x00], # O kreska
    7: [0x0C,0x18,0x3C,0x60,0x3C,0x06,0x3C,0x00], # S kreska
    8: [0x0C,0x18,0x7E,0x0C,0x18,0x30,0x7E,0x00], # Z kreska
    9: [0x18,0x00,0x7E,0x0C,0x18,0x30,0x7E,0x00], # Z kropka
}
font_bin = bytearray(128 * 8)
for ch, rows in FONT_GLYPHS.items():
    code = ord(ch)
    font_bin[code*8:(code+1)*8] = bytes(rows)
for idx, rows in PL_GLYPHS.items():
    font_bin[idx*8:(idx+1)*8] = bytes(rows)
with open("assets/font8x8.bin", "wb") as f:
    f.write(font_bin)

# 4. BANK 6 SAMPLI PCM SFX DLA UKLADU PAULA (6 x 512 B = 3072 B w Chip RAM)
sfx = bytearray()
# 0: UI Click (krotki impuls 1200 Hz)
for i in range(512):
    env = max(0, 120 - i // 2) if i < 240 else 0
    sfx.append((int(env * math.sin(i * 0.65))) & 0xFF)
# 1: Laser Pulse (opadajacy chirp 2200 -> 400 Hz)
phase = 0.0
for i in range(512):
    phase += 0.95 - (i / 512.0) * 0.72
    env = max(0, 126 - i // 4)
    sfx.append((int(env * (1.0 if math.sin(phase) >= 0 else -1.0))) & 0xFF)
# 2: Explosion / Impact (filtrowany szum z zanikiem)
rng = random.Random(2026)
lp = 0.0
for i in range(512):
    env = max(0, 127 - i // 4)
    lp = lp * 0.7 + rng.uniform(-1.0, 1.0) * 0.3
    sfx.append((int(env * lp)) & 0xFF)
# 3: Docking / Mission Success Chime (dwutonowy akord)
for i in range(512):
    freq = 0.32 if i < 220 else 0.48
    env = 110 if i < 460 else max(0, (512 - i) * 2)
    sfx.append((int(env * math.sin(i * freq))) & 0xFF)
# 4: Thruster / Afterburner Rumble
for i in range(512):
    val = 0.55 * math.sin(i * 0.14) + 0.45 * rng.uniform(-1.0, 1.0)
    sfx.append((int(105 * val)) & 0xFF)
# 5: Alarm / Lock-On Pulse
for i in range(512):
    gate = 1.0 if ((i // 64) % 2 == 0) else 0.1
    sfx.append((int(115 * gate * math.sin(i * 0.52))) & 0xFF)
with open("assets/sfx_bank.bin", "wb") as f:
    f.write(sfx)

# 5. NOWE 4-KANALOWE UTWORY PROTRACKER .MOD (mod_intro, mod_pioneer, mod_guardian, mod_engineer)
def build_mod(path, title, bpm_speed, bass_seq, lead_seq, arp_seq):
    mod = bytearray(1084 + 4 * 1024 + 4 * 512)
    t_b = title.encode("ascii")[:20]
    mod[0:len(t_b)] = t_b
    # 4 sample instrumentalne po 512 B (256 slow)
    for s in range(4):
        off = 20 + s * 30
        sn = f"INST_{s+1}".encode("ascii")
        mod[off:off+len(sn)] = sn
        struct.pack_into(">HBBHH", mod, off + 22, 256, 0, [56, 62, 48, 44][s], 0, 256)
    mod[950] = 4   # 4 patterny w kolejnosci
    mod[951] = 127
    for p in range(4):
        mod[952 + p] = p
    mod[1080:1084] = b"M.K."

    PERIODS = {
        "C2": 428, "D2": 381, "E2": 339, "F2": 320, "G2": 285, "A2": 254, "B2": 226,
        "C3": 214, "D3": 190, "E3": 170, "F3": 160, "G3": 143, "A3": 127, "B3": 113,
        "C4": 107, "---": 0
    }
    def put_note(pat, row, ch, note, inst, eff=0, param=0):
        per = PERIODS[note]
        pos = 1084 + pat * 1024 + row * 16 + ch * 4
        mod[pos]   = (inst & 0xF0) | ((per >> 8) & 0x0F)
        mod[pos+1] = per & 0xFF
        mod[pos+2] = ((inst & 0x0F) << 4) | (eff & 0x0F)
        mod[pos+3] = param & 0xFF

    for pat in range(4):
        for r in range(64):
            bn = bass_seq[(pat * 64 + r) % len(bass_seq)]
            ln = lead_seq[(pat * 64 + r) % len(lead_seq)]
            an = arp_seq[(pat * 64 + r) % len(arp_seq)]
            if bn != "---": put_note(pat, r, 0, bn, 1)
            if ln != "---": put_note(pat, r, 1, ln, 2)
            if an != "---": put_note(pat, r, 2, an, 3)
            if r % 4 == 0:  put_note(pat, r, 3, "C2" if (r % 8 == 0) else "G2", 4)
        put_note(pat, 0, 3, "C2", 4, 0x0F, bpm_speed)

    # Wypelnij 4 przebiegi fal (bas, lead, pad, perkusja)
    s_off = 1084 + 4 * 1024
    for i in range(512):
        mod[s_off + i]        = (int(115 * math.sin(i * 2 * math.pi / 32))) & 0xFF
        mod[s_off + 512 + i]  = (int(100 * (1.0 if (i % 32) < 16 else -1.0))) & 0xFF
        mod[s_off + 1024 + i] = (int(95 * math.sin(i * 2 * math.pi / 64) + 30 * math.sin(i * 2 * math.pi / 32))) & 0xFF
        mod[s_off + 1536 + i] = (int(max(0, 120 - i // 3) * math.sin(i * 0.45))) & 0xFF
    with open(path, "wb") as f:
        f.write(mod)

build_mod("assets/mod_intro.mod", "SOLIS CHRONICLES", 7,
          ["A2","---","A2","---","F2","---","G2","---"],
          ["E3","---","---","G3","A3","---","G3","E3","D3","---","C3","---","E3","---","---","---"],
          ["A3","C4","E4" if False else "B3","C4"])
build_mod("assets/mod_pioneer.mod", "FRONTIER DRIFT", 6,
          ["D2","---","A2","---","C2","---","G2","---"],
          ["F3","---","A3","G3","F3","---","D3","---","E3","---","G3","A3","G3","---","---","---"],
          ["D3","F3","A3","C4" if False else "B3"])
build_mod("assets/mod_guardian.mod", "VANGUARD STRIKE", 5,
          ["E2","E2","G2","E2","A2","E2","B2","G2"],
          ["E3","---","B3","---","A3","G3","E3","---","G3","---","A3","B3","A3","---","G3","---"],
          ["E3","G3","B3","E3"])
build_mod("assets/mod_engineer.mod", "REACTOR GRID", 6,
          ["C2","---","G2","---","A2","---","F2","---"],
          ["G3","---","E3","---","C3","---","D3","E3","F3","---","A3","---","G3","---","---","---"],
          ["C3","E3","G3","B3"])

print("OK: Wygenerowano assets/pal256.bin, textures.bin, font8x8.bin, sfx_bank.bin oraz 4 moduly .MOD!")
