#!/usr/bin/env python3
import os, struct

# Rekord rozdzialu w pliku story_pX_lang.bin (16 bajtow na akt x 8 aktow = 128 B + teksty):
# [off_l1.l, off_l2.l, off_l3.l, obj_type.b, target_param.b, reward_div10.w]
# obj_type: 1=KILL_PIRATES, 2=JUMP_SYSTEM(param=0..5), 3=PLANET_BASE(param=count), 4=CREDITS_GOAL(param=cr/100), 5=HERO_FINALE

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
        ("AKT 1: WRAK W PASIE VESPERS", "0 CR. ZESTRZEL 2 PIRATÓW, BY ZDOBYĆ PALIWO.", " ODBIÓR  CEL: ZESTRZEL 2 PIRATÓW", 1, 2, 15),
        ("AKT 2: SYGNAŁ Z SOLIS PRIME", "SKOCZ BRAMĄ [G] DO UKŁADU SOLIS PRIME.", " ODBIÓR  CEL: SKOK DO SOLIS PRIME", 2, 0, 25),
        ("AKT 3: UKRYTE KOPUŁY", "ZEJDŹ NA PLANETĘ [P] I ZBADAJ 2 BAZY.", " ODBIÓR  CEL: AKTYWUJ 2 BAZY [P]", 3, 2, 40),
        ("AKT 4: KONTRAKT PRZEMYTNICZY", "DOKUJ [T] I ZGROMADŹ 800 CR NA SKANER.", " ODBIÓR  CEL: OSIĄGNIJ 800 CR", 4, 8, 50),
        ("AKT 5: KORYTARZ GLACIES-9", "SKOCZ BRAMĄ [G] DO LODOWEGO GLACIES-9.", " ODBIÓR  CEL: SKOK DO GLACIES-9", 2, 3, 60),
        ("AKT 6: ZASADZKA KORSARZY", "OCZYŚĆ ORBITĘ Z 3 MYŚLIWCÓW PIRATÓW.", " ODBIÓR  CEL: ZESTRZEL 3 PIRATÓW", 1, 3, 75),
        ("AKT 7: KOORDYNATY TARTARUSA", "SKOCZ DO UKŁADU TARTARUS PO ARTEFAKT.", " ODBIÓR  CEL: SKOK DO TARTARUS", 2, 5, 100),
        ("FINAŁ: BOHATER PASA VESPERS", "ODKRYŁEŚ SZLAK BRAM! JESTEŚ LEGENDĄ!", " KONIEC KAMPANII PIONEERA", 5, 0, 150),
    ],
    ("p1", "en"): [
        ("ACT 1: VESPERS BELT WRECK", "0 CR. SHOOT DOWN 2 PIRATES FOR SALVAGE.", " ACK  GOAL: DESTROY 2 PIRATES", 1, 2, 15),
        ("ACT 2: SIGNAL FROM SOLIS", "USE JUMP GATE [G] TO REACH SOLIS PRIME.", " ACK  GOAL: JUMP TO SOLIS PRIME", 2, 0, 25),
        ("ACT 3: HIDDEN DOMES", "ENTER PLANET [P] AND SCAN 2 COLONIES.", " ACK  GOAL: ACTIVATE 2 BASES [P]", 3, 2, 40),
        ("ACT 4: SMUGGLER RUN", "DOCK [T] AND EARN 800 CR FOR SCANNER.", " ACK  GOAL: REACH 800 CREDITS", 4, 8, 50),
        ("ACT 5: GLACIES-9 CORRIDOR", "JUMP VIA GATE [G] TO ICE WORLD GLACIES-9.", " ACK  GOAL: JUMP TO GLACIES-9", 2, 3, 60),
        ("ACT 6: CORSAIR AMBUSH", "CLEAR ORBIT OF 3 PIRATE INTERCEPTORS.", " ACK  GOAL: DESTROY 3 PIRATES", 1, 3, 75),
        ("ACT 7: TARTARUS RELIC", "JUMP TO TARTARUS SYSTEM FOR THE RELIC.", " ACK  GOAL: JUMP TO TARTARUS", 2, 5, 100),
        ("FINALE: HERO OF VESPERS", "ANCIENT GATE NETWORK MAPPED! LEGEND!", " PIONEER CAMPAIGN COMPLETE", 5, 0, 150),
    ],
    ("p2", "pl"): [
        ("AKT 1: KADET PATROLU SOLIS", "0 CR. ZESTRZEL 2 ZWIADOWCÓW PIRATÓW.", " ODBIÓR  CEL: ZESTRZEL 2 PIRATÓW", 1, 2, 20),
        ("AKT 2: ALARM NA KHARAK-IV", "SKOCZ BRAMĄ [G] NA ODSIECZ KHARAK-IV.", " ODBIÓR  CEL: SKOK DO KHARAK-IV", 2, 1, 30),
        ("AKT 3: OBRONA KOLONII", "ZEJDŹ NA PLANETĘ [P] I ZABEZPIECZ 2 BAZY.", " ODBIÓR  CEL: ZABEZPIECZ 2 BAZY [P]", 3, 2, 45),
        ("AKT 4: ZBROJENIE ESKADRY", "DOKUJ [T] I ZBIERZ 900 CR NA PANCERZ MK-2.", " ODBIÓR  CEL: OSIĄGNIJ 900 CR", 4, 9, 60),
        ("AKT 5: POŚCIG W PASIE VESPERS", "SKOCZ DO VESPERS BELT ZA FLOTĄ PIRATÓW.", " ODBIÓR  CEL: SKOK DO VESPERS BELT", 2, 2, 70),
        ("AKT 6: BITWA O ORBITĘ", "ZNISZCZ 4 CIĘŻKIE MYŚLIWCE WROGA.", " ODBIÓR  CEL: ZESTRZEL 4 PIRATÓW", 1, 4, 90),
        ("AKT 7: SZTURM NA TARTARUS", "SKOCZ DO TARTARUS I ROZBIJ BAZĘ PIRATÓW.", " ODBIÓR  CEL: SKOK DO TARTARUS", 2, 5, 120),
        ("FINAŁ: AS ESKADRY SOLIS", "SEKTOR BEZPIECZNY! AWANS NA KOMANDORA!", " KONIEC KAMPANII GUARDIANA", 5, 0, 150),
    ],
    ("p2", "en"): [
        ("ACT 1: SOLIS PATROL CADET", "0 CR. INTERCEPT 2 PIRATE SCOUTS.", " ACK  GOAL: DESTROY 2 PIRATES", 1, 2, 20),
        ("ACT 2: KHARAK-IV DISTRESS", "USE JUMP GATE [G] TO RELIEVE KHARAK-IV.", " ACK  GOAL: JUMP TO KHARAK-IV", 2, 1, 30),
        ("ACT 3: COLONY DEFENSE", "DESCEND TO PLANET [P] & SECURE 2 BASES.", " ACK  GOAL: SECURE 2 BASES [P]", 3, 2, 45),
        ("ACT 4: SQUADRON REARM", "DOCK [T] AND REACH 900 CR FOR MK-2 HULL.", " ACK  GOAL: REACH 900 CREDITS", 4, 9, 60),
        ("ACT 5: VESPERS PURSUIT", "JUMP TO VESPERS BELT AFTER PIRATE WING.", " ACK  GOAL: JUMP TO VESPERS BELT", 2, 2, 70),
        ("ACT 6: ORBITAL CLASH", "DESTROY 4 ENEMY INTERCEPTORS.", " ACK  GOAL: DESTROY 4 PIRATES", 1, 4, 90),
        ("ACT 7: TARTARUS ASSAULT", "JUMP TO TARTARUS TO CRUSH PIRATE BASE.", " ACK  GOAL: JUMP TO TARTARUS", 2, 5, 120),
        ("FINALE: ACE OF SOLIS", "SECTOR LIBERATED! COMMANDER RANK EARNED!", " GUARDIAN CAMPAIGN COMPLETE", 5, 0, 150),
    ],
    ("p3", "pl"): [
        ("AKT 1: TECHNIK KHARAK-IV", "0 CR. ZEJŚCIE NA PLANETĘ [P] — 2 REAKTORY.", " ODBIÓR  CEL: AKTYWUJ 2 BAZY [P]", 3, 2, 20),
        ("AKT 2: EKSPORT OGNIW", "DOKUJ [T] I ZARÓB 500 CR NA HANDLU RUDĄ.", " ODBIÓR  CEL: OSIĄGNIJ 500 CR", 4, 5, 30),
        ("AKT 3: WODY AETHER-OCEAN", "SKOCZ BRAMĄ [G] DO UKŁADU AETHER-OCEAN.", " ODBIÓR  CEL: SKOK DO AETHER-OCEAN", 2, 4, 45),
        ("AKT 4: OCHRONA KONWOJU", "ZESTRZEL 2 PIRATÓW ATAKUJĄCYCH STACJĘ.", " ODBIÓR  CEL: ZESTRZEL 2 PIRATÓW", 1, 2, 60),
        ("AKT 5: SIEĆ PRZEKAŹNIKÓW", "AKTYWUJ 4 KOPUŁY KOLONII NA PLANECIE [P].", " ODBIÓR  CEL: AKTYWUJ 4 BAZY [P]", 3, 4, 75),
        ("AKT 6: BUDOWA SUPERBRAMY", "SKOCZ DO SOLIS PRIME Z RDZENIEM AETHERU.", " ODBIÓR  CEL: SKOK DO SOLIS PRIME", 2, 0, 95),
        ("AKT 7: STABILIZACJA TARTARUS", "SKOCZ DO TARTARUS I URUCHOM OSTATNI WĘZEŁ.", " ODBIÓR  CEL: SKOK DO TARTARUS", 2, 5, 120),
        ("FINAŁ: ARCHITEKT SEKTORA", "KOLONIE POŁĄCZONE! JESTEŚ BOHATEREM!", " KONIEC KAMPANII ENGINEERA", 5, 0, 150),
    ],
    ("p3", "en"): [
        ("ACT 1: KHARAK-IV ENGINEER", "0 CR. DESCEND TO PLANET [P] — 2 REACTORS.", " ACK  GOAL: ACTIVATE 2 BASES [P]", 3, 2, 20),
        ("ACT 2: CELL EXPORT", "DOCK [T] AND EARN 500 CR TRADING ORE.", " ACK  GOAL: REACH 500 CREDITS", 4, 5, 30),
        ("ACT 3: AETHER-OCEAN", "USE JUMP GATE [G] TO REACH AETHER-OCEAN.", " ACK  GOAL: JUMP TO AETHER-OCEAN", 2, 4, 45),
        ("ACT 4: CONVOY DEFENSE", "SHOOT DOWN 2 PIRATES RAIDING STATION.", " ACK  GOAL: DESTROY 2 PIRATES", 1, 2, 60),
        ("ACT 5: RELAY NETWORK", "ACTIVATE 4 COLONY DOMES ON PLANET [P].", " ACK  GOAL: ACTIVATE 4 BASES [P]", 3, 4, 75),
        ("ACT 6: SUPERGATE CORE", "JUMP TO SOLIS PRIME WITH AETHER CORE.", " ACK  GOAL: JUMP TO SOLIS PRIME", 2, 0, 95),
        ("ACT 7: TARTARUS NODE", "JUMP TO TARTARUS TO LINK FINAL GATE.", " ACK  GOAL: JUMP TO TARTARUS", 2, 5, 120),
        ("FINALE: SECTOR ARCHITECT", "COLONIES UNITED! YOU ARE A SECTOR HERO!", " ENGINEER CAMPAIGN COMPLETE", 5, 0, 150),
    ],
}

os.makedirs("data", exist_ok=True)
for (role, lang), chapters in CAMPAIGNS.items():
    header = bytearray(8 * 16)
    blob = bytearray()
    for idx, (l1, l2, l3, otype, param, rew10) in enumerate(chapters):
        off1 = 128 + len(blob)
        blob += enc_txt(l1)
        off2 = 128 + len(blob)
        blob += enc_txt(l2)
        off3 = 128 + len(blob)
        blob += enc_txt(l3)
        struct.pack_into(">IIIBBH", header, idx * 16, off1, off2, off3, otype, param, rew10)
    out_path = f"data/story_{role}_{lang}.bin"
    with open(out_path, "wb") as f:
        f.write(header + blob)
    print(f"OK: {out_path} ({len(header) + len(blob)} B, 8 aktow)")
