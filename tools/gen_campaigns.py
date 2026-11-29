#!/usr/bin/env python3
import os, random, struct

# Kazda misja na dysku: data/m_p{role}_a{act}_{lang}.bin (256 B naglowka + teksty):
# [0..3]: "MISS" magic
# [4..7]: off_l1.l, [8..11]: off_l2.l, [12..15]: off_l3.l
# [16]: obj_type (1=KILL_PIRATES, 2=LAND_AT_SYSTEM_PAD, 3=ACTIVATE_BASES, 4=CREDITS_GOAL, 5=HERO_FINALE)
# [17]: target_sys (0..5)
# [18]: target_param (ilosc / prog / indeks ladowiska)
# [19]: start_on_planet (1=start w bazie na planecie, 0=orbita)
# [20..21]: reward_div10.w
# [22..23]: start_base_x.w, [24..25]: start_base_y.w
# [26..73]: 8 x exo_bases (x.w, y.w, flags.w) = 48 B
# [74..121]: 8 x exo_crystals (x.w, y.w, flags.w) = 48 B
# [122..169]: 8 x exo_drones (x.w, y.w, flags.w) = 48 B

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

CAMPAIGNS = {
    ("p1", "pl"): [
        ("MISJA 1: WRAK W VESPERS", "0 CR. WYSTARTUJ Z BAZY [E], WEJDŹ NA ORBITĘ [P] I ZESTRZEL 2 PIRATÓW.", " CEL: ZESTRZEL 2 PIRATÓW", 1, 2, 2, 1, 15),
        ("MISJA 2: KURier DO SOLIS", "OTWÓRZ MAPĘ GALAKTYKI [N], WYBIERZ SOLIS PRIME [1], SKOCZ [G] I WYLĄDUJ W BAZIE.", " CEL: LĄDUJ NA SOLIS PRIME", 2, 0, 1, 0, 25),
        ("MISJA 3: UKRYTE KOPUŁY", "PRZELEĆ NAD POWIERZCHNIĄ SOLIS PRIME I AKTYWUJ 2 STACJE BADAWCZE.", " CEL: AKTYWUJ 2 BAZY [P]", 3, 0, 2, 1, 40),
        ("MISJA 4: KONTRAKT PRZEMYTU", "WYJDŹ NA ORBITĘ [P], DOKUJ W PORCIE [T] I ZGROMADŹ 800 CR.", " CEL: OSIĄGNIJ 800 CR", 4, 0, 8, 1, 50),
        ("MISJA 5: LODOWY GLACIES-9", "NA MAPIE [N] WYBIERZ GLACIES-9 [4], SKOCZ [G], ZEJDŹ [P] I WYLĄDUJ W BAZIE.", " CEL: LĄDUJ NA GLACIES-9", 2, 3, 2, 0, 60),
        ("MISJA 6: ZASADZKA KORSARZY", "WYSTARTUJ Z LODOWEJ BAZY, WEJDŹ NA ORBITĘ [P] I ZNISZCZ 3 MYŚLIWCE WROGA.", " CEL: ZESTRZEL 3 PIRATÓW", 1, 3, 3, 1, 75),
        ("MISJA 7: EKSPEDYCJA TARTARUS", "WYZNACZ KURS NA TARTARUS [6] W MAPIE [N], SKOCZ [G] I WYLĄDUJ PRZY ARTEFAKCIE.", " CEL: LĄDUJ NA TARTARUS", 2, 5, 1, 0, 100),
        ("FINAŁ: BOHATER SEKTORA", "ODKRYŁEŚ SZLAK STAROŻYTNYCH BRAM! TWOJE IMIĘ ZNA CAŁY SEKTOR SOLIS!", " KONIEC KAMPANII PIONEERA", 5, 5, 0, 1, 150),
    ],
    ("p1", "en"): [
        ("MISSION 1: VESPERS WRECK", "0 CR. TAKE OFF FROM BASE [E], REACH ORBIT [P] & DESTROY 2 PIRATES.", " GOAL: DESTROY 2 PIRATES", 1, 2, 2, 1, 15),
        ("MISSION 2: COURIER TO SOLIS", "OPEN GALAXY MAP [N], SELECT SOLIS [1], JUMP [G] & LAND AT TARGET PAD.", " GOAL: LAND ON SOLIS PRIME", 2, 0, 1, 0, 25),
        ("MISSION 3: HIDDEN DOMES", "FLY ACROSS SOLIS SURFACE AND ACTIVATE 2 RESEARCH COLONIES.", " GOAL: ACTIVATE 2 BASES [P]", 3, 0, 2, 1, 40),
        ("MISSION 4: SMUGGLER RUN", "ASCEND TO ORBIT [P], DOCK AT SPACEPORT [T] & EARN 800 CREDITS.", " GOAL: REACH 800 CREDITS", 4, 0, 8, 1, 50),
        ("MISSION 5: ICE WORLD GLACIES", "SELECT GLACIES-9 [4] ON MAP [N], JUMP [G], DESCEND [P] & LAND AT BASE.", " GOAL: LAND ON GLACIES-9", 2, 3, 2, 0, 60),
        ("MISSION 6: CORSAIR AMBUSH", "LAUNCH FROM ICE PAD, REACH ORBIT [P] & DESTROY 3 PIRATE FIGHTERS.", " GOAL: DESTROY 3 PIRATES", 1, 3, 3, 1, 75),
        ("MISSION 7: TARTARUS RELIC", "PLOT COURSE TO TARTARUS [6] ON MAP [N], JUMP [G] & LAND AT RELIC PAD.", " GOAL: LAND ON TARTARUS", 2, 5, 1, 0, 100),
        ("FINALE: HERO OF VESPERS", "ANCIENT GATE NETWORK MAPPED! YOU ARE A LEGEND OF THE SOLIS SECTOR!", " PIONEER CAMPAIGN COMPLETE", 5, 5, 0, 1, 150),
    ],
    ("p2", "pl"): [
        ("MISJA 1: KADET PATROLU", "0 CR. WYSTARTUJ Z BAZY SOLIS [E], WEJDŹ NA ORBITĘ [P] I ZESTRZEL 2 PIRATÓW.", " CEL: ZESTRZEL 2 PIRATÓW", 1, 0, 2, 1, 20),
        ("MISJA 2: ODSIECZ KHARAK-IV", "OTWÓRZ MAPĘ [N], WYBIERZ KHARAK-IV [2], SKOCZ [G] I WYLĄDUJ W BAZIE.", " CEL: LĄDUJ NA KHARAK-IV", 2, 1, 1, 0, 30),
        ("MISJA 3: OBRONA KOLONII", "PATROLUJ POWIERZCHNIĘ KHARAK-IV I ZABEZPIECZ 2 KOPUŁY KOLONII.", " CEL: ZABEZPIECZ 2 BAZY [P]", 3, 1, 2, 1, 45),
        ("MISJA 4: ZBROJENIE ESKADRY", "WRÓĆ NA ORBITĘ [P], DOKUJ [T] I ZBIERZ 900 CR NA PANCERZ MK-2.", " CEL: OSIĄGNIJ 900 CR", 4, 1, 9, 1, 60),
        ("MISJA 5: POŚCIG W VESPERS", "WYZNACZ VESPERS BELT [3] NA MAPIE [N], SKOCZ [G] I WYLĄDUJ W PLACÓWCE.", " CEL: LĄDUJ W VESPERS BELT", 2, 2, 2, 0, 70),
        ("MISJA 6: BITWA O ORBITĘ", "WYSTARTUJ Z PLACÓWKI, WEJDŹ NA ORBITĘ [P] I ZNISZCZ 4 MYŚLIWCE WROGA.", " CEL: ZESTRZEL 4 PIRATÓW", 1, 2, 4, 1, 90),
        ("MISJA 7: SZTURM NA TARTARUS", "WYBIERZ TARTARUS [6] NA MAPIE [N], SKOCZ [G] I WYLĄDUJ W BAZIE SZTURMOWEJ.", " CEL: LĄDUJ NA TARTARUS", 2, 5, 1, 0, 120),
        ("FINAŁ: AS ESKADRY SOLIS", "FLOTA PIRATÓW ROZBITA! OTRZYMUJESZ AWANS NA KOMANDORA SEKTORA!", " KONIEC KAMPANII GUARDIANA", 5, 5, 0, 1, 150),
    ],
    ("p2", "en"): [
        ("MISSION 1: SOLIS CADET", "0 CR. LAUNCH FROM SOLIS PAD [E], REACH ORBIT [P] & DESTROY 2 PIRATES.", " GOAL: DESTROY 2 PIRATES", 1, 0, 2, 1, 20),
        ("MISSION 2: KHARAK-IV RELIEF", "OPEN MAP [N], SELECT KHARAK-IV [2], JUMP [G] & LAND AT COMMAND PAD.", " GOAL: LAND ON KHARAK-IV", 2, 1, 1, 0, 30),
        ("MISSION 3: COLONY DEFENSE", "PATROL KHARAK-IV SURFACE AND SECURE 2 COLONY DOMES.", " GOAL: SECURE 2 BASES [P]", 3, 1, 2, 1, 45),
        ("MISSION 4: SQUADRON REARM", "RETURN TO ORBIT [P], DOCK [T] & REACH 900 CR FOR MK-2 ARMOR.", " GOAL: REACH 900 CREDITS", 4, 1, 9, 1, 60),
        ("MISSION 5: VESPERS PURSUIT", "SELECT VESPERS BELT [3] ON MAP [N], JUMP [G] & LAND AT OUTPOST.", " GOAL: LAND IN VESPERS BELT", 2, 2, 2, 0, 70),
        ("MISSION 6: ORBITAL CLASH", "LAUNCH FROM OUTPOST, ASCEND TO ORBIT [P] & DESTROY 4 ENEMY SHIPS.", " GOAL: DESTROY 4 PIRATES", 1, 2, 4, 1, 90),
        ("MISSION 7: TARTARUS ASSAULT", "SELECT TARTARUS [6] ON MAP [N], JUMP [G] & LAND AT ASSAULT BASE.", " GOAL: LAND ON TARTARUS", 2, 5, 1, 0, 120),
        ("FINALE: ACE OF SOLIS", "PIRATE ARMADA CRUSHED! PROMOTED TO COMMANDER OF THE SOLIS SECTOR!", " GUARDIAN CAMPAIGN COMPLETE", 5, 5, 0, 1, 150),
    ],
    ("p3", "pl"): [
        ("MISJA 1: TECHNIK KHARAK-IV", "0 CR. WYSTARTUJ Z LĄDOWISKA [E] I URUCHOM 2 REAKTORY NA PLANECIE.", " CEL: AKTYWUJ 2 BAZY [P]", 3, 1, 2, 1, 20),
        ("MISJA 2: EKSPORT OGNIW", "WEJDŹ NA ORBITĘ [P], DOKUJ W PORCIE [T] I ZARÓB 500 CR NA HANDLU.", " CEL: OSIĄGNIJ 500 CR", 4, 1, 5, 1, 30),
        ("MISJA 3: WODY AETHER-OCEAN", "OTWÓRZ MAPĘ [N], WYBIERZ AETHER-OCEAN [5], SKOCZ [G] I WYLĄDUJ NA PLATFORMIE.", " CEL: LĄDUJ NA AETHER-OCEAN", 2, 4, 1, 0, 45),
        ("MISJA 4: OCHRONA KONWOJU", "WYSTARTUJ Z PLATFORMY, WEJDŹ NA ORBITĘ [P] I ZESTRZEL 2 PIRATÓW.", " CEL: ZESTRZEL 2 PIRATÓW", 1, 4, 2, 1, 60),
        ("MISJA 5: SIEĆ PRZEKAŹNIKÓW", "ZEJDŹ NA PLANETĘ [P] I ZSYNCHRONIZUJ 4 KOPUŁY ENERGETYCZNE.", " CEL: AKTYWUJ 4 BAZY [P]", 3, 4, 4, 0, 75),
        ("MISJA 6: RDZEŃ SUPERBRAMY", "WYZNACZ SOLIS PRIME [1] NA MAPIE [N], SKOCZ [G] I WYLĄDUJ W STOLICY.", " CEL: LĄDUJ NA SOLIS PRIME", 2, 0, 2, 0, 95),
        ("MISJA 7: WĘZEŁ TARTARUS", "WYBIERZ TARTARUS [6] NA MAPIE [N], SKOCZ [G] I WYLĄDUJ PRZY REAKTORZE.", " CEL: LĄDUJ NA TARTARUS", 2, 5, 1, 0, 120),
        ("FINAŁ: ARCHITEKT SEKTORA", "WSZYSTKIE KOLONIE POŁĄCZONE SIECIĄ ENERGII! JESTEŚ BOHATEREM SEKTORA!", " KONIEC KAMPANII ENGINEERA", 5, 5, 0, 1, 150),
    ],
    ("p3", "en"): [
        ("MISSION 1: KHARAK ENGINEER", "0 CR. LAUNCH FROM LANDING PAD [E] & POWER UP 2 PLANETARY REACTORS.", " GOAL: ACTIVATE 2 BASES [P]", 3, 1, 2, 1, 20),
        ("MISSION 2: CELL EXPORT", "ASCEND TO ORBIT [P], DOCK AT PORT [T] & EARN 500 CR TRADING ORE.", " GOAL: REACH 500 CREDITS", 4, 1, 5, 1, 30),
        ("MISSION 3: AETHER-OCEAN", "OPEN MAP [N], SELECT AETHER-OCEAN [5], JUMP [G] & LAND AT RIG.", " GOAL: LAND ON AETHER-OCEAN", 2, 4, 1, 0, 45),
        ("MISSION 4: CONVOY DEFENSE", "LAUNCH FROM RIG, REACH ORBIT [P] & DESTROY 2 RAIDING PIRATES.", " GOAL: DESTROY 2 PIRATES", 1, 4, 2, 1, 60),
        ("MISSION 5: RELAY NETWORK", "DESCEND TO PLANET [P] AND LINK 4 ENERGY DOMES ACROSS THE SURFACE.", " GOAL: ACTIVATE 4 BASES [P]", 3, 4, 4, 0, 75),
        ("MISSION 6: SUPERGATE CORE", "SELECT SOLIS PRIME [1] ON MAP [N], JUMP [G] & LAND AT CAPITAL PAD.", " GOAL: LAND ON SOLIS PRIME", 2, 0, 2, 0, 95),
        ("MISSION 7: TARTARUS NODE", "SELECT TARTARUS [6] ON MAP [N], JUMP [G] & LAND AT REACTOR PAD.", " GOAL: LAND ON TARTARUS", 2, 5, 1, 0, 120),
        ("FINALE: SECTOR ARCHITECT", "ALL COLONIES UNITED BY ENERGY GRID! YOU ARE A SECTOR HERO!", " ENGINEER CAMPAIGN COMPLETE", 5, 5, 0, 1, 150),
    ],
}

os.makedirs("data", exist_ok=True)
for (role, lang), chapters in CAMPAIGNS.items():
    r_idx = int(role[1:])
    for act_i, (l1, l2, l3, otype, tsys, param, start_pln, rew10) in enumerate(chapters, 1):
        rng = random.Random(r_idx * 1000 + act_i * 37)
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

        out_fn = f"data/m_p{r_idx}_a{act_i}_{lang}.bin"
        with open(out_fn, "wb") as f:
            f.write(hdr + blob)

print("OK: Wygenerowano 48 plikow misji dyskowych data/m_p{1..3}_a{1..8}_{pl,en}.bin")
