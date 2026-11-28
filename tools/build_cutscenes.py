import os, struct

PAL_EON_SUNSET = [
    0x00060A18, # 240: gleboki granat kosmosu
    0x00121E3E, # 241: indygo
    0x00243664, # 242: stalowy blekit
    0x00485C8C, # 243: chlodny polcien
    0x008A6478, # 244: cieply zmierzch
    0x00C87044, # 245: miedziany horyzont
    0x00EC9C50, # 246: bursztynowe swiatlo gwiazdy
    0x00FCD47C, # 247: zlote podswietlenie krawedzi (Rim Light)
    0x000E121E, # 248: ciemna sylwetka (Cien 1)
    0x001C2438, # 249: pancerz ciemny (Cien 2)
    0x00344462, # 250: pancerz sredni (Ton 3)
    0x005E769E, # 251: pancerz jasny (Ton 4)
    0x00FF3646, # 252: alarm / czerwony reflektor
    0x0026ECFF, # 253: wizjer HUD / energia nadprzestrzenna
    0x00FFD834, # 254: zloto / dopalacz
    0x00FFFFFF, # 255: biel blysku
]

def pack_scene(out_path, palette, acts):
    buf = bytearray(b"AFSC")
    buf += struct.pack(">H", len(acts))
    for col in palette:
        buf += struct.pack(">I", col)
    for dur, sky_top, sky_bot, subtitle, polys in acts:
        sub_b = subtitle.encode("ascii", "ignore")
        if len(sub_b) % 2 == 1:
            sub_b += b" "
        buf += struct.pack(">HBBH", dur, sky_top, sky_bot, len(sub_b))
        buf += sub_b
        buf += struct.pack(">H", len(polys))
        for col_idx, v_start, v_end in polys:
            assert len(v_start) == len(v_end) and 3 <= len(v_start) <= 16
            buf += struct.pack(">BB", col_idx, len(v_start))
            for x, y in v_start:
                buf += struct.pack(">hh", x, y)
            for x, y in v_end:
                buf += struct.pack(">hh", x, y)
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    with open(out_path, "wb") as f:
        f.write(buf)
    print(f"Zbudowano modul sceny: {out_path} ({len(buf)} B, {len(acts)} aktow)")

def build_intro_scene():
    # Akt 1: Orbita Solis Prime - wielka tarcza gwiazdy i Stacja Coriolis z hangarem
    act1_polys = [
        # Tarcza gwiazdy Solis na horyzoncie
        (246, [(115,155),(135,112),(185,112),(205,155)],
              [(105,150),(130,98),(190,98),(215,150)]),
        (247, [(125,155),(142,120),(178,120),(195,155)],
              [(118,150),(138,108),(182,108),(202,150)]),
        # Pas asteroid / horyzont planety na dole
        (248, [(0,168),(80,152),(175,164),(255,148),(319,165),(319,255),(0,255)],
              [(0,178),(75,162),(170,174),(250,158),(319,175),(319,255),(0,255)]),
        # Wielka Stacja Orbitalna Coriolis (osmiokat + zlota sluza hangaru)
        (250, [(185,82),(228,68),(272,82),(286,118),(272,154),(228,168),(185,154),(171,118)],
              [(165,72),(218,54),(272,72),(290,118),(272,164),(218,182),(165,164),(147,118)]),
        (249, [(195,88),(228,76),(262,88),(274,118),(262,148),(228,160),(195,148),(183,118)],
              [(178,80),(218,66),(258,80),(274,118),(258,156),(218,170),(178,156),(162,118)]),
        (254, [(216,110),(240,110),(240,126),(216,126)],
              [(204,108),(234,108),(234,128),(204,128)]),
        # Sylwetka mysliwca podchodzacego do stacji
        (251, [(38,154),(96,142),(132,152),(88,164)],
              [(58,144),(124,130),(164,142),(114,156)]),
        (253, [(74,145),(98,142),(106,147),(78,149)],
              [(98,134),(126,130),(136,136),(104,139)]),
    ]
    # Akt 2: Wylot z hangaru na dopalaczu w gleboki kosmos
    act2_polys = [
        (248, [(0,0),(319,0),(275,45),(45,45)],
              [(0,0),(319,0),(310,12),(10,12)]),
        (248, [(0,255),(319,255),(275,210),(45,210)],
              [(0,255),(319,255),(310,244),(10,244)]),
        # Smuga ognia dopalacza
        (254, [(25,152),(125,134),(120,148)],
              [(75,126),(215,92),(206,110)]),
        (255, [(55,148),(122,137),(119,145)],
              [(120,116),(212,95),(206,106)]),
        # Mysliwiec Vanguarda przyspieszajacy ku bramie
        (251, [(112,128),(198,112),(248,128),(182,148)],
              [(195,86),(282,64),(316,82),(254,108)]),
        (247, [(112,128),(198,112),(248,128),(238,131),(197,117)],
              [(195,86),(282,64),(316,82),(306,86),(280,70)]),
        (253, [(162,118),(196,113),(208,120),(168,124)],
              [(246,72),(280,65),(292,73),(252,79)]),
    ]
    acts = [
        (110, 240, 244, "SOLIS PRIME - CORIOLIS ORBITAL", act1_polys),
        (110, 240, 242, "LAUNCHING INTO FRONTIER SECTOR", act2_polys),
    ]
    pack_scene("data/scene_intro.bin", PAL_EON_SUNSET, acts)

def build_reactive_cutscenes():
    vic_polys = [
        (254, [(40,150),(155,115),(150,126)],
              [(110,110),(255,68),(248,82)]),
        (251, [(145,112),(225,94),(268,108),(205,126)],
              [(225,66),(298,48),(318,62),(268,80)]),
        (247, [(145,112),(225,94),(268,108),(258,111),(224,99)],
              [(225,66),(298,48),(318,62),(310,65),(296,53)]),
    ]
    pack_scene("data/scene_victory.bin", PAL_EON_SUNSET, [
        (140, 240, 246, "VICTORY - PIRATE FLEET DEFEATED", vic_polys),
    ])
    cri_polys = [
        (252, [(85,175),(125,115),(165,175)],
              [(70,175),(130,92),(185,175)]),
        (254, [(105,175),(128,132),(148,175)],
              [(95,175),(130,114),(165,175)]),
    ]
    pack_scene("data/scene_crisis.bin", PAL_EON_SUNSET, [
        (140, 240, 252, "RED ALERT - HEAVY HULL DAMAGE!", cri_polys),
    ])

if __name__ == "__main__":
    build_intro_scene()
    build_reactive_cutscenes()
