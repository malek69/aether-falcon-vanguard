#!/usr/bin/env python3
import math, os, random, struct

os.makedirs("assets", exist_ok=True)

PL_MAP = {"Ą": 1, "Ć": 2, "Ę": 3, "Ł": 4, "Ń": 5, "Ó": 6, "Ś": 7, "Ź": 8, "Ż": 9}
def enc_txt(s):
    out = bytearray()
    for ch in s.upper():
        if ch in PL_MAP:
            out.append(PL_MAP[ch])
        elif 32 <= ord(ch) <= 126:
            out.append(ord(ch))
        else:
            out.append(32)
    out.append(0)
    return bytes(out)

# 1. NOWY TEREN PLANETARNY VOXEL SPACE 256x256 (wysokosc + kolor zgodny z nowa paleta)
hmap = bytearray(256 * 256)
cmap = bytearray(256 * 256)
for y in range(256):
    for x in range(256):
        nx = x * 2.0 * math.pi / 256.0
        ny = y * 2.0 * math.pi / 256.0
        h = (
            48.0 * math.sin(nx) * math.cos(ny)
            + 26.0 * math.sin(2.0 * nx + 0.7) * math.sin(2.0 * ny)
            + 14.0 * math.cos(3.0 * nx - ny)
            + 7.0 * math.sin(5.0 * nx + 3.0 * ny)
            + 74.0
        )
        hi = max(8, min(230, int(round(h))))
        hmap[y * 256 + x] = hi
        if hi < 46:
            # Gleboki ocean / woda (bank 4: 136..145)
            cmap[y * 256 + x] = 136 + (hi % 8)
        elif hi < 64:
            # Wybrzeze / piasek (bank 3: 104..116)
            cmap[y * 256 + x] = 104 + ((hi - 46) % 12)
        elif hi < 118:
            # Wyzyny / zielen i skala (bank 2: 72..92)
            cmap[y * 256 + x] = 72 + ((hi - 64) * 20 // 54)
        else:
            # Wysokie gory / szczyty (bank 3/0: 112..126 lub 20..30)
            cmap[y * 256 + x] = 112 + min(14, (hi - 118) // 5)

with open("assets/planet_voxel.bin", "wb") as f:
    f.write(hmap + cmap)

# 2. NOWE NIEBO 360 STOPNI (512x160 = 81920 B, indeksy 128..159)
sky = bytearray(512 * 160)
for y in range(160):
    t = y / 159.0
    col = 130 + int(round(t * 27))
    for x in range(512):
        # Subtelne pasma chmur stratosferycznych
        w = int(2.0 * math.sin(x * 2.0 * math.pi / 128.0 + y * 0.08))
        sky[y * 512 + x] = max(128, min(158, col + w))
with open("assets/sky360.bin", "wb") as f:
    f.write(sky)

# 3. 4 NOWE PORTRETY POSTACI 48x48 (Oficer, Pioneer, Guardian, Engineer)
ports = bytearray()
for pid in range(4):
    bg_bank = [0, 32, 160, 128][pid]
    visor_col = [156, 58, 188, 158][pid]
    for y in range(48):
        for x in range(48):
            if x in (0, 47) or y in (0, 47):
                ports.append(56)
                continue
            dx, dy = x - 24, y - 22
            dist = math.sqrt(dx*dx + dy*dy)
            if dist < 13:
                # Twarz / helm
                if -4 <= dy <= 1 and -9 <= dx <= 9:
                    ports.append(visor_col)
                else:
                    ports.append(bg_bank + 16 + max(0, 10 - int(dist)))
            elif y > 32 and abs(dx) < (16 + (y - 32)):
                # Mundur / pancerz naramienny
                ports.append(bg_bank + 10 + ((x + y) & 3))
            else:
                ports.append(bg_bank + 3 + (y // 12))
with open("assets/portraits.bin", "wb") as f:
    f.write(ports)

# 4. PALETA KINOWA 16 KOLOROW (indeksy 240..255) + GENERATOR FILMOW AFSC
CINE_PAL = [
    0x030614, 0x091430, 0x122854, 0x1e427c,
    0x2e64a4, 0x4a8ec8, 0x7cbbe4, 0xbce4fc,
    0x3a1808, 0x743412, 0xb45820, 0xec8c34,
    0xfcc858, 0x242c38, 0x5c687c, 0xf8fcff
]

def pack_afsc(acts):
    out = bytearray(b"AFSC")
    out += struct.pack(">H", len(acts))
    for c in CINE_PAL:
        out += struct.pack(">I", c)
    for dur, sky_t, sky_b, subtitle, polys in acts:
        sub_b = enc_txt(subtitle)[:-1]
        out += struct.pack(">HBBH", dur, sky_t, sky_b, len(sub_b))
        out += sub_b
        out += struct.pack(">H", len(polys))
        for col_idx, v_start, v_end in polys:
            out += struct.pack(">BB", col_idx, len(v_start))
            for x, y in v_start:
                out += struct.pack(">hh", x, y)
            for x, y in v_end:
                out += struct.pack(">hh", x, y)
    return bytes(out)

INTRO_ACTS = {
    "pl": [
        (115, 240, 243, "ROK 2384. SEKTOR SOLIS ODCIETY OD ZIEMI.", [
            (242, [(0, 175), (320, 175), (320, 230), (0, 230)], [(0, 165), (320, 165), (320, 230), (0, 230)]),
            (251, [(125, 115), (155, 92), (185, 115), (155, 138)], [(110, 100), (155, 72), (200, 100), (155, 128)]),
            (252, [(145, 115), (155, 107), (165, 115), (155, 123)], [(140, 100), (155, 90), (170, 100), (155, 110)]),
        ]),
        (115, 240, 242, "KRYSZTALY AETHERU ZASILAJA KOLONIE GRANICZNE.", [
            (253, [(80, 75), (130, 55), (180, 75), (130, 95)], [(110, 82), (160, 62), (210, 82), (160, 102)]),
            (250, [(45, 72), (80, 72), (80, 78), (45, 78)], [(75, 79), (110, 79), (110, 85), (75, 85)]),
            (250, [(180, 72), (215, 72), (215, 78), (180, 78)], [(210, 79), (245, 79), (245, 85), (210, 85)]),
            (247, [(122, 71), (138, 71), (138, 79), (122, 79)], [(152, 78), (168, 78), (168, 86), (152, 86)]),
        ]),
        (115, 248, 241, "KORSARZE Z TARTARUSA BLOKUJA SZLAKI SKOKU.", [
            (249, [(0, 160), (95, 120), (175, 165), (320, 135), (320, 230), (0, 230)], [(0, 160), (95, 120), (175, 165), (320, 135), (320, 230), (0, 230)]),
            (254, [(30, 90), (65, 82), (48, 102)], [(185, 72), (225, 64), (205, 86)]),
            (251, [(65, 86), (160, 110), (160, 113), (65, 89)], [(225, 68), (295, 92), (295, 95), (225, 71)]),
        ]),
        (115, 240, 244, "TRZY FRAKCJE WERBUJA PILOTOW. ZACZYNASZ Z 0 CR.", [
            (253, [(40, 150), (160, 130), (280, 150), (280, 225), (40, 225)], [(40, 150), (160, 130), (280, 150), (280, 225), (40, 225)]),
            (246, [(115, 145), (205, 145), (205, 215), (115, 215)], [(95, 145), (225, 145), (225, 215), (95, 215)]),
            (255, [(145, 175), (160, 162), (175, 175), (160, 192)], [(142, 168), (160, 152), (178, 168), (160, 188)]),
        ]),
    ],
    "en": [
        (115, 240, 243, "YEAR 2384. SOLIS SECTOR CUT OFF FROM EARTH.", [
            (242, [(0, 175), (320, 175), (320, 230), (0, 230)], [(0, 165), (320, 165), (320, 230), (0, 230)]),
            (251, [(125, 115), (155, 92), (185, 115), (155, 138)], [(110, 100), (155, 72), (200, 100), (155, 128)]),
            (252, [(145, 115), (155, 107), (165, 115), (155, 123)], [(140, 100), (155, 90), (170, 100), (155, 110)]),
        ]),
        (115, 240, 242, "AETHER CRYSTALS POWER FRONTIER COLONIES.", [
            (253, [(80, 75), (130, 55), (180, 75), (130, 95)], [(110, 82), (160, 62), (210, 82), (160, 102)]),
            (250, [(45, 72), (80, 72), (80, 78), (45, 78)], [(75, 79), (110, 79), (110, 85), (75, 85)]),
            (250, [(180, 72), (215, 72), (215, 78), (180, 78)], [(210, 79), (245, 79), (245, 85), (210, 85)]),
            (247, [(122, 71), (138, 71), (138, 79), (122, 79)], [(152, 78), (168, 78), (168, 86), (152, 86)]),
        ]),
        (115, 248, 241, "TARTARUS CORSAIRS BLOCKADE THE JUMP GATES.", [
            (249, [(0, 160), (95, 120), (175, 165), (320, 135), (320, 230), (0, 230)], [(0, 160), (95, 120), (175, 165), (320, 135), (320, 230), (0, 230)]),
            (254, [(30, 90), (65, 82), (48, 102)], [(185, 72), (225, 64), (205, 86)]),
            (251, [(65, 86), (160, 110), (160, 113), (65, 89)], [(225, 68), (295, 92), (295, 95), (225, 71)]),
        ]),
        (115, 240, 244, "THREE FACTIONS RECRUIT PILOTS. YOU START AT 0 CR.", [
            (253, [(40, 150), (160, 130), (280, 150), (280, 225), (40, 225)], [(40, 150), (160, 130), (280, 150), (280, 225), (40, 225)]),
            (246, [(115, 145), (205, 145), (205, 215), (115, 215)], [(95, 145), (225, 145), (225, 215), (95, 215)]),
            (255, [(145, 175), (160, 162), (175, 175), (160, 192)], [(142, 168), (160, 152), (178, 168), (160, 188)]),
        ]),
    ],
}

for lang, acts in INTRO_ACTS.items():
    with open(f"assets/cine_intro_{lang}.bin", "wb") as f:
        f.write(pack_afsc(acts))

# 5. 48 FILMOW ODPRAW WEKTOROWYCH + 48 PLIKOW MISJI Z DYSKU (3 role x 8 aktow x 2 jezyki)
CAMPAIGN_DATA = {
    (1, "pl"): [
        ("AKT 1: ZWIADOWCA Z VESPERS", "WYSTARTUJ Z BAZY [E], WEJDZ NA ORBITE [P] I ZESTRZEL 2 PIRATOW.", "CEL: ZESTRZEL 2 PIRATOW NA ORBICIE", 1, 2, 2, 1, 20),
        ("AKT 2: SYGNAL Z SOLIS PRIME", "WYBIERZ SOLIS W MAPIE [N], SKOCZ BRAMA [G] I WYLADUJ W BAZIE.", "CEL: WYLADUJ NA SOLIS PRIME", 2, 0, 1, 0, 30),
        ("AKT 3: UKRYTE KOPULY BADAWCZE", "ZBADAJ POWIERZCHNIE SOLIS PRIME I AKTYWUJ 2 STACJE.", "CEL: AKTYWUJ 2 BAZY [P]", 3, 0, 2, 1, 45),
        ("AKT 4: KONTRAKT PRZEMYTNICZY", "WYJDZ NA ORBITE [P], DOKUJ [T] I ZGROMADZ 800 CR.", "CEL: OSIAGNIJ 800 CR", 4, 0, 8, 1, 60),
        ("AKT 5: KORYTARZ GLACIES-9", "NA MAPIE [N] WYBIERZ GLACIES-9, SKOCZ [G] I WYLADUJ W BAZIE.", "CEL: WYLADUJ NA GLACIES-9", 2, 3, 2, 0, 75),
        ("AKT 6: ZASADZKA KORSARZY", "WYSTARTUJ Z LODOWEJ BAZY, WEJDZ NA ORBITE [P] I ZNISZCZ 3 PIRATOW.", "CEL: ZESTRZEL 3 PIRATOW", 1, 3, 3, 1, 90),
        ("AKT 7: EKSPEDYCJA TARTARUS", "WYZNACZ TARTARUS W MAPIE [N], SKOCZ [G] I WYLADUJ PRZY RELIKCIE.", "CEL: WYLADUJ NA TARTARUS", 2, 5, 1, 0, 120),
        ("FINAL: BOHATER PASA VESPERS", "ODKRYLES SZLAK STAROZYTNYCH BRAM! JESTES LEGENDA SEKTORA!", "KAMPANIA PIONEERA UKONCZONA", 5, 5, 0, 1, 150),
    ],
    (1, "en"): [
        ("ACT 1: VESPERS BELT SCOUT", "LAUNCH FROM PAD [E], REACH ORBIT [P] & DESTROY 2 PIRATES.", "GOAL: DESTROY 2 ORBITAL PIRATES", 1, 2, 2, 1, 20),
        ("ACT 2: SIGNAL FROM SOLIS", "SELECT SOLIS ON MAP [N], JUMP GATE [G] & LAND AT TARGET PAD.", "GOAL: LAND ON SOLIS PRIME", 2, 0, 1, 0, 30),
        ("ACT 3: HIDDEN RESEARCH DOMES", "EXPLORE SOLIS SURFACE AND ACTIVATE 2 RESEARCH STATIONS.", "GOAL: ACTIVATE 2 BASES [P]", 3, 0, 2, 1, 45),
        ("ACT 4: SMUGGLER RUN", "ASCEND TO ORBIT [P], DOCK AT PORT [T] & EARN 800 CREDITS.", "GOAL: REACH 800 CREDITS", 4, 0, 8, 1, 60),
        ("ACT 5: GLACIES-9 CORRIDOR", "SELECT GLACIES-9 ON MAP [N], JUMP [G] & LAND AT OUTPOST.", "GOAL: LAND ON GLACIES-9", 2, 3, 2, 0, 75),
        ("ACT 6: CORSAIR AMBUSH", "LAUNCH FROM ICE PAD, REACH ORBIT [P] & DESTROY 3 PIRATES.", "GOAL: DESTROY 3 PIRATES", 1, 3, 3, 1, 90),
        ("ACT 7: TARTARUS RELIC", "PLOT COURSE TO TARTARUS [N], JUMP [G] & LAND AT RELIC PAD.", "GOAL: LAND ON TARTARUS", 2, 5, 1, 0, 120),
        ("FINALE: HERO OF VESPERS", "ANCIENT GATE NETWORK MAPPED! YOU ARE A SECTOR LEGEND!", "PIONEER CAMPAIGN COMPLETE", 5, 5, 0, 1, 150),
    ],
    (2, "pl"): [
        ("AKT 1: KADET PATROLU SOLIS", "WYSTARTUJ Z BAZY [E], WEJDZ NA ORBITE [P] I ZESTRZEL 2 ZWIADOWCOW.", "CEL: ZESTRZEL 2 PIRATOW", 1, 0, 2, 1, 25),
        ("AKT 2: ODSIECZ KHARAK-IV", "WYBIERZ KHARAK-IV W MAPIE [N], SKOCZ [G] I WYLADUJ W BAZIE.", "CEL: WYLADUJ NA KHARAK-IV", 2, 1, 1, 0, 35),
        ("AKT 3: OBRONA KOPUL KOLONII", "PATROLUJ KHARAK-IV I ZABEZPIECZ 2 KOPULY KOLONISTOW.", "CEL: ZABEZPIECZ 2 BAZY [P]", 3, 1, 2, 1, 50),
        ("AKT 4: ZBROJENIE ESKADRY", "WROC NA ORBITE [P], DOKUJ [T] I ZBIERZ 900 CR NA PANCERZ.", "CEL: OSIAGNIJ 900 CR", 4, 1, 9, 1, 65),
        ("AKT 5: POSCIG W PASIE VESPERS", "WYZNACZ VESPERS W MAPIE [N], SKOCZ [G] I WYLADUJ W PLACOWCE.", "CEL: WYLADUJ W VESPERS BELT", 2, 2, 2, 0, 80),
        ("AKT 6: BITWA O ORBITE", "WYSTARTUJ DO WALKI [P] I ZNISZCZ 4 MYSLIWCE KORSARZY.", "CEL: ZESTRZEL 4 PIRATOW", 1, 2, 4, 1, 100),
        ("AKT 7: SZTURM NA TARTARUS", "WYBIERZ TARTARUS W MAPIE [N], SKOCZ [G] I WYLADUJ W BAZIE.", "CEL: WYLADUJ NA TARTARUS", 2, 5, 1, 0, 130),
        ("FINAL: AS ESKADRY SOLIS", "ARMADA PIRATOW ROZBITA! AWANS NA KOMANDORA SEKTORA!", "KAMPANIA GUARDIANA UKONCZONA", 5, 5, 0, 1, 150),
    ],
    (2, "en"): [
        ("ACT 1: SOLIS PATROL CADET", "LAUNCH FROM PAD [E], ASCEND TO ORBIT [P] & DESTROY 2 SCOUTS.", "GOAL: DESTROY 2 PIRATES", 1, 0, 2, 1, 25),
        ("ACT 2: KHARAK-IV RELIEF", "SELECT KHARAK-IV ON MAP [N], JUMP [G] & LAND AT COMMAND PAD.", "GOAL: LAND ON KHARAK-IV", 2, 1, 1, 0, 35),
        ("ACT 3: COLONY DEFENSE", "PATROL KHARAK-IV AND SECURE 2 COLONY DOMES.", "GOAL: SECURE 2 BASES [P]", 3, 1, 2, 1, 50),
        ("ACT 4: SQUADRON REARM", "RETURN TO ORBIT [P], DOCK [T] & EARN 900 CR FOR ARMOR.", "GOAL: REACH 900 CREDITS", 4, 1, 9, 1, 65),
        ("ACT 5: VESPERS PURSUIT", "SELECT VESPERS BELT ON MAP [N], JUMP [G] & LAND AT OUTPOST.", "GOAL: LAND IN VESPERS BELT", 2, 2, 2, 0, 80),
        ("ACT 6: ORBITAL CLASH", "SCRAMBLE TO ORBIT [P] AND DESTROY 4 ENEMY FIGHTERS.", "GOAL: DESTROY 4 PIRATES", 1, 2, 4, 1, 100),
        ("ACT 7: TARTARUS ASSAULT", "SELECT TARTARUS ON MAP [N], JUMP [G] & LAND AT ASSAULT PAD.", "GOAL: LAND ON TARTARUS", 2, 5, 1, 0, 130),
        ("FINALE: ACE OF SOLIS", "PIRATE ARMADA CRUSHED! COMMANDER RANK EARNED!", "GUARDIAN CAMPAIGN COMPLETE", 5, 5, 0, 1, 150),
    ],
    (3, "pl"): [
        ("AKT 1: TECHNIK KHARAK-IV", "WYSTARTUJ Z LADOWISKA [E] I URUCHOM 2 REAKTORY NA PLANECIE.", "CEL: AKTYWUJ 2 BAZY [P]", 3, 1, 2, 1, 25),
        ("AKT 2: EKSPORT OGNIW", "WEJDZ NA ORBITE [P], DOKUJ [T] I ZAROB 500 CR NA HANDLU.", "CEL: OSIAGNIJ 500 CR", 4, 1, 5, 1, 35),
        ("AKT 3: WODY AETHER-OCEAN", "OTWORZ MAPE [N], WYBIERZ AETHER-OCEAN, SKOCZ [G] I WYLADUJ.", "CEL: WYLADUJ NA AETHER-OCEAN", 2, 4, 1, 0, 50),
        ("AKT 4: OCHRONA KONWOJU", "WYSTARTUJ Z PLATFORMY, WEJDZ NA ORBITE [P] I ZESTRZEL 2 PIRATOW.", "CEL: ZESTRZEL 2 PIRATOW", 1, 4, 2, 1, 65),
        ("AKT 5: SIEC PRZEKAZNIKOW", "ZEJDZ NA PLANETE [P] I ZSYNCHRONIZUJ 4 KOPULY ENERGETYCZNE.", "CEL: AKTYWUJ 4 BAZY [P]", 3, 4, 4, 0, 80),
        ("AKT 6: RDZEN SUPERBRAMY", "WYZNACZ SOLIS PRIME W MAPIE [N], SKOCZ [G] I WYLADUJ W STOLICY.", "CEL: WYLADUJ NA SOLIS PRIME", 2, 0, 2, 0, 100),
        ("AKT 7: WEZEL TARTARUS", "WYBIERZ TARTARUS W MAPIE [N], SKOCZ [G] I WYLADUJ PRZY REAKTORZE.", "CEL: WYLADUJ NA TARTARUS", 2, 5, 1, 0, 130),
        ("FINAL: ARCHITEKT SEKTORA", "WSZYSTKIE KOLONIE POLACZONE SIECIA ENERGII! BOHATER SEKTORA!", "KAMPANIA ENGINEERA UKONCZONA", 5, 5, 0, 1, 150),
    ],
    (3, "en"): [
        ("ACT 1: KHARAK-IV ENGINEER", "LAUNCH FROM PAD [E] & POWER UP 2 COLONY REACTORS.", "GOAL: ACTIVATE 2 BASES [P]", 3, 1, 2, 1, 25),
        ("ACT 2: CELL EXPORT", "ASCEND TO ORBIT [P], DOCK [T] & EARN 500 CR TRADING ORE.", "GOAL: REACH 500 CREDITS", 4, 1, 5, 1, 35),
        ("ACT 3: AETHER-OCEAN", "OPEN MAP [N], SELECT AETHER-OCEAN, JUMP [G] & LAND AT RIG.", "GOAL: LAND ON AETHER-OCEAN", 2, 4, 1, 0, 50),
        ("ACT 4: CONVOY DEFENSE", "LAUNCH FROM RIG, REACH ORBIT [P] & DESTROY 2 RAIDING PIRATES.", "GOAL: DESTROY 2 PIRATES", 1, 4, 2, 1, 65),
        ("ACT 5: RELAY NETWORK", "DESCEND TO PLANET [P] AND LINK 4 ENERGY DOMES.", "GOAL: ACTIVATE 4 BASES [P]", 3, 4, 4, 0, 80),
        ("ACT 6: SUPERGATE CORE", "SELECT SOLIS PRIME ON MAP [N], JUMP [G] & LAND AT CAPITAL.", "GOAL: LAND ON SOLIS PRIME", 2, 0, 2, 0, 100),
        ("ACT 7: TARTARUS NODE", "SELECT TARTARUS ON MAP [N], JUMP [G] & LAND AT CORE PAD.", "GOAL: LAND ON TARTARUS", 2, 5, 1, 0, 130),
        ("FINALE: SECTOR ARCHITECT", "ALL COLONIES UNITED BY ENERGY GRID! SECTOR HERO!", "ENGINEER CAMPAIGN COMPLETE", 5, 5, 0, 1, 150),
    ],
}

for (r_idx, lang), chapters in CAMPAIGN_DATA.items():
    for act_i, (l1, l2, l3, otype, tsys, param, start_pln, rew10) in enumerate(chapters, 1):
        # 1. Film wektorowy AFSC aktu (otwarcie hangaru + wylot na plyte)
        ship_col = [251, 250, 246][r_idx - 1]
        acts = [
            (75, 253, 240, l1, [
                (254, [(20, 40), (300, 40), (300, 220), (20, 220)], [(20, 40), (300, 40), (300, 220), (20, 220)]),
                (241, [(60, 60), (160, 60), (160, 200), (60, 200)], [(25, 60), (80, 60), (80, 200), (25, 200)]),
                (241, [(160, 60), (260, 60), (260, 200), (160, 200)], [(240, 60), (295, 60), (295, 200), (240, 200)]),
                (ship_col, [(145, 175), (160, 155), (175, 175), (160, 185)], [(138, 150), (160, 125), (182, 150), (160, 165)]),
            ]),
            (85, 240, 244, l2, [
                (242, [(0, 185), (320, 185), (320, 230), (0, 230)], [(0, 215), (320, 215), (320, 230), (0, 230)]),
                (255, [(145, 165), (160, 145), (175, 165)], [(152, 95), (160, 75), (168, 95)]),
                (252, [(154, 165), (166, 165), (160, 195)], [(157, 95), (163, 95), (160, 118)]),
            ]),
        ]
        with open(f"assets/cine_p{r_idx}_a{act_i}_{lang}.bin", "wb") as f:
            f.write(pack_afsc(acts))

        # 2. Plik misji dyskowej (256 B naglowek + teksty)
        rng = random.Random(r_idx * 1000 + act_i * 41)
        bases = [(rng.randint(32, 224), rng.randint(32, 224), 0) for _ in range(8)]
        crystals = [(rng.randint(28, 228), rng.randint(28, 228), 0) for _ in range(8)]
        drones = [(rng.randint(24, 232), rng.randint(24, 232), 0) for _ in range(8)]
        sbx, sby, _ = bases[0]

        hdr = bytearray(256)
        hdr[0:4] = b"MISS"
        blob = bytearray()
        off1 = 256 + len(blob); blob += enc_txt(l1)
        off2 = 256 + len(blob); blob += enc_txt(l2)
        off3 = 256 + len(blob); blob += enc_txt(l3)
        struct.pack_into(">III", hdr, 4, off1, off2, off3)
        struct.pack_into(">BBBBHHH", hdr, 16, otype, tsys, param, start_pln, rew10, sbx, sby)

        pos = 26
        for arr in (bases, crystals, drones):
            for x, y, fl in arr:
                struct.pack_into(">HHH", hdr, pos, x, y, fl)
                pos += 6
        with open(f"assets/mis_p{r_idx}_a{act_i}_{lang}.bin", "wb") as f:
            f.write(hdr + blob)

print("OK: Wygenerowano nowy swiat (teren + niebo), portrety, pelne intro oraz 96 plikow filmow i misji w assets/!")
