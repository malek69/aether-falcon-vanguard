#!/usr/bin/env python3
import os, struct

os.makedirs("assets", exist_ok=True)
PL_MAP = {"Ą": 1, "Ć": 2, "Ę": 3, "Ł": 4, "Ń": 5, "Ó": 6, "Ś": 7, "Ź": 8, "Ż": 9}
def enc_txt(s):
    out = bytearray()
    for ch in s.upper():
        if ch in PL_MAP: out.append(PL_MAP[ch])
        elif 32 <= ord(ch) <= 126: out.append(ord(ch))
        else: out.append(32)
    out.append(0)
    return bytes(out)

MISSIONS = {
    "pl": [
        ("MISJA 1: PATROL PASA SOLIS", "ZWIADOWCY KORSARZY ZBLIZAJA SIE DO STACJI.", "CEL: ZESTRZEL 3 WROGIE MYSLIWCE", 3, 0, 1, 250),
        ("MISJA 2: ESKORTA KONWOJU CERES", "TRANSPORTOWIEC CERES WIEZIE OGNIWA AETHERU.", "CEL: ZNISZCZ 4 MYSLIWCE ATAKUJACE KONWOJ", 4, 1, 1, 400),
        ("MISJA 3: BRAMA SKOKOWA KHARAK", "OCZYSC PODEJSCIE DO BRAMY I SKOCZ [G].", "CEL: ZESTRZEL 3 PIRATOW I SKOCZ [G]", 3, 0, 2, 550),
        ("MISJA 4: ZASADZKA W VESPERS", "SILNA ESKADRA BLOKUJE SZLAK ZAOPATRZENIA.", "CEL: ZNISZCZ 5 MYSLIWCOW KORSARZY", 5, 1, 1, 750),
        ("MISJA 5: KRAZOWNIK BLOODCLAW", "WROGI KRAZOWNIK PROBUJE PRZELAMAC LINIE.", "CEL: ZNISZCZ KRAZOWNIK I ESKORTE (4)", 4, 2, 1, 1000),
        ("MISJA 6: BITWA O TARTARUS", "FINALNE STARCIE O WOLNOSC SEKTORA SOLIS!", "CEL: ROZBIJ ARMADE WROGA (6 CELOW)", 6, 2, 1, 1500),
    ],
    "en": [
        ("MISSION 1: SOLIS BELT PATROL", "CORSAIR SCOUTS APPROACHING ORBITAL STATION.", "GOAL: DESTROY 3 ENEMY INTERCEPTORS", 3, 0, 1, 250),
        ("MISSION 2: CONVOY CERES ESCORT", "TRANSPORT CERES CARRIES AETHER CELLS.", "GOAL: DESTROY 4 RAIDING FIGHTERS", 4, 1, 1, 400),
        ("MISSION 3: KHARAK JUMP GATE", "CLEAR GATE PERIMETER AND ENGAGE JUMP [G].", "GOAL: DESTROY 3 PIRATES & JUMP [G]", 3, 0, 2, 550),
        ("MISSION 4: VESPERS AMBUSH", "HEAVY SQUADRON BLOCKING SUPPLY ROUTE.", "GOAL: DESTROY 5 CORSAIR FIGHTERS", 5, 1, 1, 750),
        ("MISSION 5: CRUISER BLOODCLAW", "ENEMY CRUISER BREAKING SECTOR PERIMETER.", "GOAL: DESTROY CRUISER & ESCORT (4)", 4, 2, 1, 1000),
        ("MISSION 6: BATTLE OF TARTARUS", "FINAL ASSAULT FOR SOLIS SECTOR FREEDOM!", "GOAL: CRUSH ENEMY ARMADA (6 TARGETS)", 6, 2, 1, 1500),
    ],
}

for lang, mlist in MISSIONS.items():
    for idx, (t1, t2, t3, enemies, ally_type, obj_mode, reward) in enumerate(mlist, 1):
        hdr = bytearray(64)
        hdr[0:4] = b"WCMN"
        blob = bytearray()
        o1 = 64 + len(blob); blob += enc_txt(t1)
        o2 = 64 + len(blob); blob += enc_txt(t2)
        o3 = 64 + len(blob); blob += enc_txt(t3)
        struct.pack_into(">III", hdr, 4, o1, o2, o3)
        struct.pack_into(">BBBBH", hdr, 16, idx, enemies, ally_type, obj_mode, reward)
        with open(f"assets/wc_m{idx}_{lang}.bin", "wb") as f:
            f.write(hdr + blob)

print("OK: Wygenerowano 12 plikow misji Wing Commander / FreeSpace w assets/!")
