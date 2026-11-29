#!/usr/bin/env python3
import os, struct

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

# Paleta 16 kolorow kinowych (indeksy 240..255 AGA)
CINE_PAL = [
    0x040818, 0x0a1634, 0x122a58, 0x1e447c,
    0x2c64a0, 0x488cc0, 0x7ab8de, 0xb8e0f8,
    0x3a1c0c, 0x703818, 0xb05c24, 0xe88c38,
    0xf8c458, 0x28303c, 0x5c6878, 0xf4f8fc
]

def pack_afsc(acts):
    # Format AFSC: "AFSC" (4B) + num_acts (2B) + 16*4B paleta + akty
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
            assert len(v_start) == len(v_end)
            out += struct.pack(">BB", col_idx, len(v_start))
            for x, y in v_start:
                out += struct.pack(">hh", x, y)
            for x, y in v_end:
                out += struct.pack(">hh", x, y)
    return bytes(out)

# 1. Pelne 5-aktowe Intro Wektorowe z tlem fabularnym (data/cine_intro_pl.bin i _en.bin)
INTRO_SCENES = {
    "pl": [
        (110, 240, 243, "ROK 2384. SEKTOR SOLIS ODCIETY OD ZIEMI.", [
            (242, [(0, 175), (320, 175), (320, 230), (0, 230)], [(0, 165), (320, 165), (320, 230), (0, 230)]),
            (251, [(125, 115), (155, 92), (185, 115), (155, 138)], [(110, 100), (155, 72), (200, 100), (155, 128)]),
            (252, [(145, 115), (155, 107), (165, 115), (155, 123)], [(140, 100), (155, 90), (170, 100), (155, 110)]),
        ]),
        (110, 240, 242, "KRYSZTALY AETHERU ZASILAJA STACJE ORBITALNE.", [
            (253, [(80, 75), (130, 55), (180, 75), (130, 95)], [(110, 82), (160, 62), (210, 82), (160, 102)]),
            (250, [(45, 72), (80, 72), (80, 78), (45, 78)], [(75, 79), (110, 79), (110, 85), (75, 85)]),
            (250, [(180, 72), (215, 72), (215, 78), (180, 78)], [(210, 79), (245, 79), (245, 85), (210, 85)]),
            (247, [(122, 71), (138, 71), (138, 79), (122, 79)], [(152, 78), (168, 78), (168, 86), (152, 86)]),
        ]),
        (110, 248, 241, "KORSARZE Z TARTARUSA BLOKUJA BRAMY SKOKOWE.", [
            (249, [(0, 160), (95, 120), (175, 165), (320, 135), (320, 230), (0, 230)], [(0, 160), (95, 120), (175, 165), (320, 135), (320, 230), (0, 230)]),
            (254, [(30, 90), (65, 82), (48, 102)], [(185, 72), (225, 64), (205, 86)]),
            (251, [(65, 86), (160, 110), (160, 113), (65, 89)], [(225, 68), (295, 92), (295, 95), (225, 71)]),
        ]),
        (110, 240, 244, "TRZY FRAKCJE SZUKAJA NOWYCH PILOTOW. MASZ 0 CR.", [
            (253, [(40, 150), (160, 130), (280, 150), (280, 225), (40, 225)], [(40, 150), (160, 130), (280, 150), (280, 225), (40, 225)]),
            (246, [(115, 145), (205, 145), (205, 215), (115, 215)], [(95, 145), (225, 145), (225, 215), (95, 215)]),
            (255, [(145, 175), (160, 162), (175, 175), (160, 192)], [(142, 168), (160, 152), (178, 168), (160, 188)]),
        ]),
    ],
    "en": [
        (110, 240, 243, "YEAR 2384. SOLIS SECTOR CUT OFF FROM EARTH.", [
            (242, [(0, 175), (320, 175), (320, 230), (0, 230)], [(0, 165), (320, 165), (320, 230), (0, 230)]),
            (251, [(125, 115), (155, 92), (185, 115), (155, 138)], [(110, 100), (155, 72), (200, 100), (155, 128)]),
            (252, [(145, 115), (155, 107), (165, 115), (155, 123)], [(140, 100), (155, 90), (170, 100), (155, 110)]),
        ]),
        (110, 240, 242, "AETHER CRYSTALS POWER ALL ORBITAL STATIONS.", [
            (253, [(80, 75), (130, 55), (180, 75), (130, 95)], [(110, 82), (160, 62), (210, 82), (160, 102)]),
            (250, [(45, 72), (80, 72), (80, 78), (45, 78)], [(75, 79), (110, 79), (110, 85), (75, 85)]),
            (250, [(180, 72), (215, 72), (215, 78), (180, 78)], [(210, 79), (245, 79), (245, 85), (210, 85)]),
            (247, [(122, 71), (138, 71), (138, 79), (122, 79)], [(152, 78), (168, 78), (168, 86), (152, 86)]),
        ]),
        (110, 248, 241, "TARTARUS CORSAIRS BLOCKADE THE JUMP GATES.", [
            (249, [(0, 160), (95, 120), (175, 165), (320, 135), (320, 230), (0, 230)], [(0, 160), (95, 120), (175, 165), (320, 135), (320, 230), (0, 230)]),
            (254, [(30, 90), (65, 82), (48, 102)], [(185, 72), (225, 64), (205, 86)]),
            (251, [(65, 86), (160, 110), (160, 113), (65, 89)], [(225, 68), (295, 92), (295, 95), (225, 71)]),
        ]),
        (110, 240, 244, "THREE FACTIONS RECRUIT PILOTS. YOU HAVE 0 CR.", [
            (253, [(40, 150), (160, 130), (280, 150), (280, 225), (40, 225)], [(40, 150), (160, 130), (280, 150), (280, 225), (40, 225)]),
            (246, [(115, 145), (205, 145), (205, 215), (115, 215)], [(95, 145), (225, 145), (225, 215), (95, 215)]),
            (255, [(145, 175), (160, 162), (175, 175), (160, 192)], [(142, 168), (160, 152), (178, 168), (160, 188)]),
        ]),
    ],
}

os.makedirs("data", exist_ok=True)
for lang, acts in INTRO_SCENES.items():
    fn = f"data/cine_intro_{lang}.bin"
    with open(fn, "wb") as f:
        f.write(pack_afsc(acts))
    print(f"OK: {fn} ({os.path.getsize(fn)} B)")

# 2. 48 filmow wektorowych AFSC dla 3 postaci x 8 aktow x 2 jezyki (wylot z hangaru + odprawa fabularna)
ROLE_TITLES = {
    ("p1", "pl"): [
        ("AKT 1: ZWIADOWCA Z VESPERS", "OTWIERAMY HANGAR. ZESTRZEL 2 PIRATÓW NA ORBICIE."),
        ("AKT 2: KURIER DO SOLIS PRIME", "WYZNACZ SOLIS W MAPIE [N], SKOCZ [G] I WYLĄDUJ."),
        ("AKT 3: UKRYTE KOPUŁY BADAWCZE", "ZBADAJ POWIERZCHNIĘ SOLIS I AKTYWUJ 2 STACJE."),
        ("AKT 4: KONTRAKT NA CZARNYM RYNKU", "DOKUJ W PORCIE [T] I ZGROMADŹ 800 CR NA SKANER."),
        ("AKT 5: KORYTARZ LODOWY GLACIES", "SKOCZ DO GLACIES-9 [N]->[G] I WYLĄDUJ W BAZIE."),
        ("AKT 6: ZASADZKA KORSARZY", "WYSTARTUJ Z LODU I ZNISZCZ 3 MYŚLIWCE PIRATÓW."),
        ("AKT 7: ARTEFAKT Z TARTARUSA", "LEĆ DO UKŁADU TARTARUS [N]->[G] I WYLĄDUJ PRZY RELIKCIE."),
        ("FINAŁ: LEGENDA PASA VESPERS", "SIEĆ STAROŻYTNYCH BRAM ODKRYTA! JESTEŚ BOHATEREM!"),
    ],
    ("p1", "en"): [
        ("ACT 1: VESPERS SCOUT", "HANGAR DOORS OPEN. DESTROY 2 ORBITAL PIRATES."),
        ("ACT 2: COURIER TO SOLIS", "SELECT SOLIS ON MAP [N], JUMP [G] & LAND AT PAD."),
        ("ACT 3: HIDDEN RESEARCH DOMES", "EXPLORE SOLIS SURFACE AND ACTIVATE 2 STATIONS."),
        ("ACT 4: BLACK MARKET RUN", "DOCK AT SPACEPORT [T] AND EARN 800 CREDITS."),
        ("ACT 5: GLACIES ICE CORRIDOR", "JUMP TO GLACIES-9 [N]->[G] AND LAND AT OUTPOST."),
        ("ACT 6: CORSAIR AMBUSH", "LAUNCH FROM ICE PAD AND DESTROY 3 PIRATE SHIPS."),
        ("ACT 7: TARTARUS ARTIFACT", "PLOT COURSE TO TARTARUS [N]->[G] & LAND AT RELIC."),
        ("FINALE: HERO OF VESPERS", "ANCIENT GATE NETWORK MAPPED! SECTOR LEGEND!"),
    ],
    ("p2", "pl"): [
        ("AKT 1: KADET PATROLU SOLIS", "ALARM BOJOWY! WYSTARTUJ I ZESTRZEL 2 ZWIADOWCÓW."),
        ("AKT 2: ODSIECZ DLA KHARAK-IV", "WYBIERZ KHARAK-IV W MAPIE [N], SKOCZ [G] I WYLĄDUJ."),
        ("AKT 3: OBRONA KOPUŁ KOLONII", "PATROLUJ KHARAK-IV I ZABEZPIECZ 2 BAZY KOLONISTÓW."),
        ("AKT 4: ZBROJENIE ESKADRY", "DOKUJ W STACJI [T] I ZBIERZ 900 CR NA PANCERZ MK-2."),
        ("AKT 5: POŚCIG W PASIE VESPERS", "SKOCZ DO VESPERS BELT [N]->[G] I WYLĄDUJ W PLACÓWCE."),
        ("AKT 6: BITWA O ORBITĘ", "WYSTARTUJ DO WALKI I ZNISZCZ 4 MYŚLIWCE KORSARZY."),
        ("AKT 7: SZTURM NA TARTARUS", "LEĆ DO TARTARUS [N]->[G] I WYLĄDUJ W BAZIE SZTURMOWEJ."),
        ("FINAŁ: AS ESKADRY SOLIS", "ARMADA PIRATÓW ROZBITA! AWANS NA KOMANDORA!"),
    ],
    ("p2", "en"): [
        ("ACT 1: SOLIS PATROL CADET", "BATTLE STATIONS! LAUNCH AND DESTROY 2 SCOUTS."),
        ("ACT 2: KHARAK-IV RELIEF", "SELECT KHARAK-IV ON MAP [N], JUMP [G] & LAND."),
        ("ACT 3: COLONY DEFENSE", "PATROL KHARAK-IV AND SECURE 2 COLONY DOMES."),
        ("ACT 4: SQUADRON REARM", "DOCK AT PORT [T] AND REACH 900 CR FOR MK-2 HULL."),
        ("ACT 5: VESPERS PURSUIT", "JUMP TO VESPERS BELT [N]->[G] & LAND AT OUTPOST."),
        ("ACT 6: ORBITAL CLASH", "SCRAMBLE TO ORBIT AND DESTROY 4 ENEMY FIGHTERS."),
        ("ACT 7: TARTARUS ASSAULT", "PLOT COURSE TO TARTARUS [N]->[G] & LAND AT BASE."),
        ("FINALE: ACE OF SOLIS", "PIRATE ARMADA CRUSHED! COMMANDER RANK EARNED!"),
    ],
    ("p3", "pl"): [
        ("AKT 1: TECHNIK KHARAK-IV", "WYSTARTUJ Z LĄDOWISKA I URUCHOM 2 REAKTORY BAZ."),
        ("AKT 2: EKSPORT OGNIW AETHERU", "WEJDŹ NA ORBITĘ [P], DOKUJ [T] I ZARÓB 500 CR."),
        ("AKT 3: PLATFORMY AETHER-OCEAN", "WYBIERZ AETHER-OCEAN [N], SKOCZ [G] I WYLĄDUJ."),
        ("AKT 4: OCHRONA KONWOJU", "WYSTARTUJ Z PLATFORMY I ZESTRZEL 2 PIRATÓW."),
        ("AKT 5: SIEĆ PRZEKAŹNIKÓW", "ZEJDŹ NA PLANETĘ [P] I ZSYNCHRONIZUJ 4 KOPUŁY."),
        ("AKT 6: RDZEŃ SUPERBRAMY", "SKOCZ DO SOLIS PRIME [N]->[G] I WYLĄDUJ W STOLICY."),
        ("AKT 7: OSTATNI WĘZEŁ TARTARUS", "LEĆ DO TARTARUS [N]->[G] I WYLĄDUJ PRZY REAKTORZE."),
        ("FINAŁ: ARCHITEKT SEKTORA", "WSZYSTKIE KOLONIE POŁĄCZONE! BOHATER SEKTORA!"),
    ],
    ("p3", "en"): [
        ("ACT 1: KHARAK-IV ENGINEER", "LAUNCH FROM PAD AND POWER UP 2 COLONY REACTORS."),
        ("ACT 2: AETHER CELL EXPORT", "ASCEND TO ORBIT [P], DOCK [T] & EARN 500 CREDITS."),
        ("ACT 3: AETHER-OCEAN RIGS", "SELECT AETHER-OCEAN [N], JUMP [G] & LAND AT RIG."),
        ("ACT 4: CONVOY DEFENSE", "LAUNCH FROM PLATFORM AND DESTROY 2 PIRATES."),
        ("ACT 5: RELAY NETWORK", "DESCEND TO PLANET [P] AND LINK 4 ENERGY DOMES."),
        ("ACT 6: SUPERGATE CORE", "JUMP TO SOLIS PRIME [N]->[G] & LAND AT CAPITAL."),
        ("ACT 7: TARTARUS FINAL NODE", "PLOT COURSE TO TARTARUS [N]->[G] & LAND AT CORE."),
        ("FINALE: SECTOR ARCHITECT", "ALL COLONIES UNITED! SECTOR ARCHITECT HERO!"),
    ],
}

for (role, lang), items in ROLE_TITLES.items():
    r_idx = int(role[1:])
    for act_i, (sub1, sub2) in enumerate(items, 1):
        # 2-aktowy film wektorowy dla kazdego rozdzialu: otwarcie hangaru + wylot w niebo/kosmos
        acts = [
            (75, 253, 240, sub1, [
                (254, [(20, 40), (300, 40), (300, 220), (20, 220)], [(20, 40), (300, 40), (300, 220), (20, 220)]),
                (241, [(60, 60), (160, 60), (160, 200), (60, 200)], [(25, 60), (80, 60), (80, 200), (25, 200)]),
                (241, [(160, 60), (260, 60), (260, 200), (160, 200)], [(240, 60), (295, 60), (295, 200), (240, 200)]),
                (251 if r_idx == 1 else (250 if r_idx == 2 else 246),
                 [(145, 175), (160, 155), (175, 175), (160, 185)],
                 [(138, 150), (160, 125), (182, 150), (160, 165)]),
            ]),
            (85, 240, 244, sub2, [
                (242, [(0, 185), (320, 185), (320, 230), (0, 230)], [(0, 215), (320, 215), (320, 230), (0, 230)]),
                (255, [(145, 165), (160, 145), (175, 165)], [(152, 95), (160, 75), (168, 95)]),
                (252, [(154, 165), (166, 165), (160, 195)], [(157, 95), (163, 95), (160, 118)]),
            ]),
        ]
        fn = f"data/cine_p{r_idx}_a{act_i}_{lang}.bin"
        with open(fn, "wb") as f:
            f.write(pack_afsc(acts))

print("OK: Wygenerowano pelne intro AFSC oraz 48 filmow odpraw wektorowych z dysku!")
