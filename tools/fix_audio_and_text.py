#!/usr/bin/env python3
import math, os, struct

# 1. Przyjemne, cieple, ambientowe moduly ProTracker .MOD z miekka obwiednia ADSR i niska glosnoscia (vol 24..36)
def build_ambient_mod(path, title, speed, bass_notes, lead_notes, pad_notes):
    mod = bytearray(1084 + 4 * 1024 + 4 * 512)
    tb = title.encode("ascii")[:20]
    mod[0:len(tb)] = tb
    vols = [34, 28, 22, 20]
    for s in range(4):
        off = 20 + s * 30
        sn = f"SOFT_{s+1}".encode("ascii")
        mod[off:off+len(sn)] = sn
        struct.pack_into(">HBBHH", mod, off + 22, 256, 0, vols[s], 0, 256)
    mod[950] = 4
    mod[951] = 127
    for p in range(4):
        mod[952 + p] = p
    mod[1080:1084] = b"M.K."

    PER = {
        "C2": 428, "D2": 381, "E2": 339, "F2": 320, "G2": 285, "A2": 254, "B2": 226,
        "C3": 214, "D3": 190, "E3": 170, "F3": 160, "G3": 143, "A3": 127, "B3": 113,
        "---": 0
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
            bn = bass_notes[(pat * 64 + r) % len(bass_notes)]
            ln = lead_notes[(pat * 64 + r) % len(lead_notes)]
            pn = pad_notes[(pat * 64 + r) % len(pad_notes)]
            if bn != "---": put(pat, r, 0, bn, 1)
            if ln != "---": put(pat, r, 1, ln, 2)
            if pn != "---": put(pat, r, 2, pn, 3)
            if r % 8 == 0:  put(pat, r, 3, "C2", 4)
        put(pat, 0, 3, "C2", 4, 0x0F, speed)

    s_off = 1084 + 4 * 1024
    for i in range(512):
        # Miekki cieply sub-bas sinusoidalny
        mod[s_off + i] = int(85 * math.sin(i * 2 * math.pi / 32)) & 0xFF
        # Cieply flet/pad (sinus + delikatna 2. harmoniczna)
        v2 = 0.75 * math.sin(i * 2 * math.pi / 32) + 0.25 * math.sin(i * 4 * math.pi / 32)
        mod[s_off + 512 + i] = int(75 * v2) & 0xFF
        # Miekki chór / pad oktawowy
        v3 = 0.6 * math.sin(i * 2 * math.pi / 64) + 0.4 * math.sin(i * 2 * math.pi / 32)
        mod[s_off + 1024 + i] = int(65 * v3) & 0xFF
        # Delikatny gleboki puls (bez piskow)
        env = math.exp(-i / 90.0)
        mod[s_off + 1536 + i] = int(80 * env * math.sin(i * 2 * math.pi / 32)) & 0xFF

    with open(path, "wb") as f:
        f.write(mod)

build_ambient_mod("assets/mod_intro.mod", "SOLIS AMBIENT", 9,
    ["A2","---","---","---","F2","---","---","---","G2","---","---","---","E2","---","---","---"],
    ["E3","---","---","---","G3","---","A3","---","G3","---","---","---","E3","---","---","---"],
    ["A2","---","C3","---","E3","---","C3","---"])
build_ambient_mod("assets/mod_pioneer.mod", "VESPERS DRIFT", 8,
    ["D2","---","---","---","A2","---","---","---","C2","---","---","---","G2","---","---","---"],
    ["F3","---","---","A3","G3","---","---","---","D3","---","---","E3","G3","---","---","---"],
    ["D2","---","F2","---","A2","---","F2","---"])
build_ambient_mod("assets/mod_guardian.mod", "SOLIS PATROL", 7,
    ["E2","---","E2","---","C2","---","D2","---","E2","---","E2","---","B2","---","D2","---"],
    ["E3","---","B3","---","A3","---","G3","---","E3","---","G3","---","A3","---","G3","---"],
    ["E2","---","G2","---","B2","---","G2","---"])
build_ambient_mod("assets/mod_engineer.mod", "KHARAK PULSE", 8,
    ["C2","---","---","---","G2","---","---","---","A2","---","---","---","F2","---","---","---"],
    ["G3","---","---","E3","C3","---","---","---","D3","---","E3","---","G3","---","---","---"],
    ["C2","---","E2","---","G2","---","E2","---"])

# 2. Przywroc wyrazne numery 1..4 i krotkie wiersze w game/recruit_scene.i (zero obcinania i zawijania!)
p_rc = "game/recruit_scene.i"
s_rc = open(p_rc).read()
repls = [
    ('dc.b "PORT ORBITALNY SOLIS // BIURO WERBUNKU",0', 'dc.b "PORT SOLIS // BIURO WERBUNKU",0'),
    ('dc.b "OFICER: MASZ 0 CR I STARY KADLUB.",0',      'dc.b "OFICER: MASZ 0 CR I STARY STATEK.",0'),
    ('dc.b "KIM CHCESZ BYC NA POGRANICZU?",0',          'dc.b "WYBIERZ SWOJA DROGE W SEKTORZE:",0'),
    ('dc.b " ZNAM SZLAKI PRZEMYTU (PIONEER)",0',        'dc.b "1. ZNAM SZLAKI PRZEMYTU (PIONEER)",0'),
    ('dc.b " UMIEM WALCZYC W ESKADRZE (GUARDIAN)",0',    'dc.b "2. WALCZE W ESKADRZE (GUARDIAN)",0'),
    ('dc.b " NAPRAWIE REAKTORY KOLONII (ENGINEER)",0',   'dc.b "3. NAPRAWIAM REAKTORY (ENGINEER)",0'),
    ('dc.b " WCZYTAJ ZAPISANA KAMPANIE Z DYSKU",0',     'dc.b "4. WCZYTAJ ZAPIS Z DYSKU",0'),
    ('dc.b " SOLIS ORBITAL PORT // RECRUITMENT OFFICE",0', 'dc.b "SOLIS PORT // RECRUITMENT",0'),
    ('dc.b "OFFICER: YOU HAVE 0 CR AND AN OLD HULL.",0',   'dc.b "OFFICER: YOU START WITH 0 CR.",0'),
    ('dc.b "WHAT IS YOUR PATH ON THE FRONTIER?",0',       'dc.b "CHOOSE YOUR PATH ON THE FRONTIER:",0'),
    ('dc.b " I KNOW SMUGGLER ROUTES (PIONEER)",0',        'dc.b "1. SMUGGLER ROUTES (PIONEER)",0'),
    ('dc.b " I FLY COMBAT INTERCEPT (GUARDIAN)",0',       'dc.b "2. COMBAT INTERCEPT (GUARDIAN)",0'),
    ('dc.b " I FIX COLONY REACTORS (ENGINEER)",0',        'dc.b "3. COLONY REACTORS (ENGINEER)",0'),
    ('dc.b " LOAD SAVED CAMPAIGN FROM DISK",0',           'dc.b "4. LOAD SAVED GAME FROM DISK",0'),
]
for a, b in repls:
    s_rc = s_rc.replace(a, b)
open(p_rc, "w").write(s_rc)

# 3. Krotkie, nieucinane napisy w intro (max 34 znaki na akt)
p_gw = "tools/gen_world_and_story.py"
s_gw = open(p_gw).read()
s_gw = s_gw.replace("ROK 2384. SEKTOR SOLIS ODCIETY OD ZIEMI.", "ROK 2384. SEKTOR SOLIS ODCIETY.")
s_gw = s_gw.replace("KRYSZTALY AETHERU ZASILAJA KOLONIE GRANICZNE.", "AETHER ZASILA KOLONIE GRANICZNE.")
s_gw = s_gw.replace("KORSARZE Z TARTARUSA BLOKUJA SZLAKI SKOKU.", "PIRACI Z TARTARUSA BLOKUJA BRAMY.")
s_gw = s_gw.replace("TRZY FRAKCJE WERBUJA PILOTOW. ZACZYNASZ Z 0 CR.", "TRZY FRAKCJE WERBUJA. MASZ 0 CR.")
s_gw = s_gw.replace("YEAR 2384. SOLIS SECTOR CUT OFF FROM EARTH.", "YEAR 2384. SOLIS SECTOR CUT OFF.")
s_gw = s_gw.replace("AETHER CRYSTALS POWER FRONTIER COLONIES.", "AETHER POWERS FRONTIER COLONIES.")
s_gw = s_gw.replace("TARTARUS CORSAIRS BLOCKADE THE JUMP GATES.", "CORSAIRS BLOCKADE THE JUMP GATES.")
s_gw = s_gw.replace("THREE FACTIONS RECRUIT PILOTS. YOU START AT 0 CR.", "THREE FACTIONS RECRUIT. YOU HAVE 0.")
open(p_gw, "w").write(s_gw)
