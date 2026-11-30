#!/usr/bin/env python3
import math, os, random, struct

os.makedirs("assets", exist_ok=True)
os.makedirs("engine", exist_ok=True)

# 1. NOWA 24-BITOWA PALETA AGA POD KOSMICZNA GRE BOJOWA (256 KOLOROW)
# 0..31:   Glebia kosmosu i czern (0 = #020308)
# 32..63:  Stal i pancerz floty VANGUARD (chlodny blekitno-stalowy)
# 64..95:  Zloto i bursztyn (swiatla silnikow, kokpit, oznaczenia eskadry)
# 96..127: Karmazyn i ogien (wrogie mysliwce, eksplozje, lasery)
# 128..159: Szmaragd i turkus (tarcze, HUD, radar, brama skokowa)
# 160..191: Fiolet i mglawice podprzestrzeni
# 192..223: Braz i skala (asteroidy, kadluby transportowcow)
# 224..255: Srebrysta biel i rozblyski (255 = #F8FCFF)
RAMPS = [
    ((2, 3, 8),     (28, 36, 58)),
    ((24, 34, 52),  (185, 210, 240)),
    ((40, 22, 4),   (255, 215, 95)),
    ((42, 6, 6),    (255, 110, 75)),
    ((6, 36, 34),   (95, 250, 225)),
    ((22, 10, 44),  (195, 130, 255)),
    ((34, 22, 14),  (190, 145, 105)),
    ((90, 96, 110), (248, 252, 255)),
]
pal = bytearray()
for (r0, g0, b0), (r1, g1, b1) in RAMPS:
    for i in range(32):
        t = i / 31.0
        pal += struct.pack(">I", (int(r0+(r1-r0)*t)<<16) | (int(g0+(g1-g0)*t)<<8) | int(b0+(b1-b0)*t))
pal[0:4] = struct.pack(">I", 0x02030A)
pal[255*4:256*4] = struct.pack(">I", 0xF8FCFF)
with open("assets/pal256.bin", "wb") as f:
    f.write(pal)

# 2. CZYSTE, ZAMKNIETE MODELE POLIGONOWE 3D (Wing Commander / FreeSpace)
def build_mesh(name, verts, faces):
    # faces: list of (i0, i1, i2, base_color_bank)
    lines = [f"{name}_v:", f"        dc.w {len(verts)}"]
    for x, y, z in verts:
        lines.append(f"        dc.w {int(x)},{int(y)},{int(z)}")
    lines.append(f"{name}_f:")
    lines.append(f"        dc.w {len(faces)}")
    for i0, i1, i2, col in faces:
        lines.append(f"        dc.w {i0},{i1},{i2},{col}")
    return "\n".join(lines) + "\n"

# Model 0: Mysliwiec VANGUARD (ostry, aerodynamiczny mysliwiec gwiezdny)
v_vg = [
    (0, 0, 28),      # 0: dziob
    (-5, -2, 8),     # 1: kabina lewa
    (5, -2, 8),      # 2: kabina prawa
    (0, -6, 4),      # 3: grzbiet kabiny
    (0, 4, 6),       # 4: spod kadluba
    (-24, 2, -12),   # 5: koncowka lewego skrzydla
    (24, 2, -12),    # 6: koncowka prawego skrzydla
    (-7, -2, -14),   # 7: silnik lewy
    (7, -2, -14),    # 8: silnik prawy
    (0, 4, -14),     # 9: spod rufy
    (0, -12, -14),   # 10: statecznik pionowy
]
f_vg = [
    (0, 3, 1, 48), (0, 2, 3, 52), (0, 1, 4, 42), (0, 4, 2, 46),
    (1, 3, 7, 46), (3, 2, 8, 50), (3, 8, 7, 44), (1, 7, 9, 40),
    (1, 9, 4, 38), (4, 9, 8, 42), (4, 8, 2, 44),
    (1, 5, 7, 80), (5, 1, 4, 72), (2, 8, 6, 84), (2, 6, 4, 76),
    (3, 10, 7, 82), (3, 8, 10, 86), (7, 8, 9, 118),
]

# Model 1: Wrogie Interceptor (karmazynowy mysliwiec korsarzy o odwroconych skrzydlach)
v_en = [
    (0, 0, 26),      # 0: dziob
    (-6, -3, 6),     # 1
    (6, -3, 6),      # 2
    (0, 5, 6),       # 3
    (-22, -4, 14),   # 4: lewe skrzydlo wysuniete do przodu
    (22, -4, 14),    # 5: prawe skrzydlo wysuniete do przodu
    (-8, -3, -15),   # 6: rufa lewa
    (8, -3, -15),    # 7: rufa prawa
    (0, 5, -15),     # 8: rufa dol
]
f_en = [
    (0, 2, 1, 114), (0, 1, 3, 106), (0, 3, 2, 110),
    (1, 2, 7, 112), (1, 7, 6, 108), (1, 6, 8, 102),
    (1, 8, 3, 100), (3, 8, 7, 104), (3, 7, 2, 106),
    (1, 4, 6, 82), (4, 1, 3, 76), (2, 7, 5, 86), (2, 5, 3, 78),
    (6, 7, 8, 122),
]

# Model 2: Krazownik / Transportowiec Konwoju (duzy wieloczlonowy okret)
v_cr = [
    (0, -6, 36), (-10, -4, 24), (10, -4, 24), (-10, 6, 24), (10, 6, 24),
    (-14, -6, -32), (14, -6, -32), (-14, 8, -32), (14, 8, -32),
    (-5, -14, -18), (5, -14, -18), (-5, -6, -26), (5, -6, -26),
]
f_cr = [
    (0, 2, 1, 52), (0, 1, 3, 46), (0, 4, 2, 48), (0, 3, 4, 42),
    (1, 2, 6, 50), (1, 6, 5, 48), (2, 4, 8, 46), (2, 8, 6, 44),
    (3, 1, 5, 44), (3, 5, 7, 42), (4, 3, 7, 38), (4, 7, 8, 36),
    (5, 6, 8, 116), (5, 8, 7, 114),
    (9, 10, 12, 84), (9, 12, 11, 80),
]

# Model 3: Brama Podprzestrzenna (szesciokatny pierscien energetyczny)
v_gt = []
f_gt = []
for k in range(6):
    ang = k * math.pi / 3.0
    ca, sa = math.cos(ang), math.sin(ang)
    v_gt.append((int(32*ca), int(32*sa), -4))
    v_gt.append((int(22*ca), int(22*sa), 4))
for k in range(6):
    nk = (k + 1) % 6
    o0, i0 = k*2, k*2+1
    o1, i1 = nk*2, nk*2+1
    f_gt.append((o0, o1, i1, 146))
    f_gt.append((o0, i1, i0, 152))
    f_gt.append((o1, o0, i0, 140))
    f_gt.append((o1, i0, i1, 144))

# Model 4: Asteroida
v_as = [(0, -14, 0), (12, -4, 6), (8, -2, -11), (-11, -5, -7), (-9, -3, 10),
        (10, 8, 8), (6, 9, -10), (-10, 7, -6), (-7, 9, 9), (0, 14, 0)]
f_as = [(0,1,2,208),(0,2,3,204),(0,3,4,200),(0,4,1,212),
        (1,5,6,206),(1,6,2,202),(2,6,7,198),(2,7,3,196),
        (3,7,8,200),(3,8,4,204),(4,8,5,208),(4,5,1,210),
        (9,6,5,196),(9,7,6,194),(9,8,7,198),(9,5,8,202)]

with open("engine/wc_models.i", "w") as f:
    f.write("; ============================================================================\n")
    f.write("; ENGINE/WC_MODELS.I — Czyste modele poligonowe 3D (Wing Commander / FreeSpace)\n")
    f.write("; ============================================================================\n")
    f.write("        section fastram_data,data\n        even\n")
    f.write(build_mesh("mesh_vanguard", v_vg, f_vg))
    f.write(build_mesh("mesh_enemy", v_en, f_en))
    f.write(build_mesh("mesh_cruiser", v_cr, f_cr))
    f.write(build_mesh("mesh_gate", v_gt, f_gt))
    f.write(build_mesh("mesh_asteroid", v_as, f_as))
    f.write("        section code,code\n")

# 3. PRZYJEMNA, DYNAMICZNA MUZYKA KOSMICZNA PROTRACKER .MOD (zero piskow, cieply bas i melodia)
def make_clean_mod(path, title, speed, bass_pat, lead_pat, chord_pat):
    mod = bytearray(1084 + 4 * 1024 + 4 * 512)
    tb = title.encode("ascii")[:20]
    mod[0:len(tb)] = tb
    vols = [36, 30, 24, 34]
    for s in range(4):
        off = 20 + s * 30
        sn = f"WAVE_{s+1}".encode("ascii")
        mod[off:off+len(sn)] = sn
        struct.pack_into(">HBBHH", mod, off + 22, 256, 0, vols[s], 0, 256)
    mod[950] = 4
    mod[951] = 127
    for p in range(4):
        mod[952 + p] = p
    mod[1080:1084] = b"M.K."

    PER = {
        "A1": 508, "C2": 428, "D2": 381, "E2": 339, "F2": 320, "G2": 285, "A2": 254, "B2": 226,
        "C3": 214, "D3": 190, "E3": 170, "F3": 160, "G3": 143, "A3": 127, "B3": 113, "---": 0
    }
    def put(pat, row, ch, note, inst, eff=0, param=0):
        per = PER[note]
        pos = 1084 + pat * 1024 + row * 16 + ch * 4
        mod[pos]   = (inst & 0xF0) | ((per >> 8) & 0x0F)
        mod[pos+1] = per & 0xFF
        mod[pos+2] = ((inst & 0x0F) << 4) | (eff & 0x0F)
        mod[pos+3] = param & 0xFF

    for pat in range(4):
        for r in range(64):
            bn = bass_pat[(pat * 64 + r) % len(bass_pat)]
            ln = lead_pat[(pat * 64 + r) % len(lead_pat)]
            cn = chord_pat[(pat * 64 + r) % len(chord_pat)]
            if bn != "---": put(pat, r, 0, bn, 1)
            if ln != "---": put(pat, r, 1, ln, 2)
            if cn != "---": put(pat, r, 2, cn, 3)
            if r % 8 == 0:  put(pat, r, 3, "A1", 4)
        put(pat, 0, 3, "A1", 4, 0x0F, speed)

    s_off = 1084 + 4 * 1024
    for i in range(512):
        # 1: Cieply bas oktawowy
        mod[s_off + i] = int(90 * math.sin(i * 2 * math.pi / 32)) & 0xFF
        # 2: Miekki lead (trojkat wygladzony sinusem)
        tri = 2.0 * abs(2.0 * ((i % 32) / 32.0) - 1.0) - 1.0
        mod[s_off + 512 + i] = int(75 * (0.65 * math.sin(i * 2 * math.pi / 32) + 0.35 * tri)) & 0xFF
        # 3: Pad akordowy
        mod[s_off + 1024 + i] = int(65 * (0.5 * math.sin(i * 2 * math.pi / 32) + 0.5 * math.sin(i * 2 * math.pi / 64))) & 0xFF
        # 4: Gleboki kick perkusyjny z wygaszaniem
        env = math.exp(-i / 65.0)
        mod[s_off + 1536 + i] = int(95 * env * math.sin(i * 0.22 * (1.0 - i / 1200.0))) & 0xFF
    with open(path, "wb") as f:
        f.write(mod)

make_clean_mod("assets/mod_intro.mod", "VANGUARD THEME", 7,
    ["A1","---","A1","---","F1" if False else "F2","---","G2","---","E2","---","E2","---","A1","---","G2","---"],
    ["E3","---","---","G3","A3","---","B3","A3","G3","---","E3","---","D3","---","E3","---"],
    ["A2","---","C3","---","E3","---","C3","---"])
make_clean_mod("assets/mod_battle.mod", "WING STRIKE", 6,
    ["E2","E2","G2","E2","A2","E2","B2","G2","C2","C2","D2","C2","B1" if False else "B2","---","G2","---"],
    ["E3","---","G3","---","B3","---","A3","G3","E3","---","D3","---","E3","---","---","---"],
    ["E2","---","G2","---","B2","---","G2","---"])

print("OK: Wygenerowano czysta palete AGA, 5 modeli poligonowych 3D oraz 2 czyste moduly .MOD!")
