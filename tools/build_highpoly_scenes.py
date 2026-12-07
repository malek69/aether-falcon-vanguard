#!/usr/bin/env python3
import math, os

def normalize(v):
    l = math.sqrt(v[0]*v[0] + v[1]*v[1] + v[2]*v[2]) or 1.0
    return (v[0]/l, v[1]/l, v[2]/l)

def compute_vertex_normals(verts, tris):
    vn = [[0.0, 0.0, 0.0] for _ in verts]
    for i0, i1, i2 in tris:
        v0, v1, v2 = verts[i0], verts[i1], verts[i2]
        ux, uy, uz = v1[0]-v0[0], v1[1]-v0[1], v1[2]-v0[2]
        vx, vy, vz = v2[0]-v0[0], v2[1]-v0[1], v2[2]-v0[2]
        nx, ny, nz = uy*vz - uz*vy, uz*vx - ux*vz, ux*vy - uy*vx
        for idx in (i0, i1, i2):
            vn[idx][0] += nx
            vn[idx][1] += ny
            vn[idx][2] += nz
    return [normalize(n) for n in vn]

def build_coriolis_hp():
    verts, tris = [], []
    segs = 16
    # Zewnetrzny pierscien (R=155, r=32)
    for i in range(segs):
        a = (2 * math.pi * i) / segs
        ca, sa = math.cos(a), math.sin(a)
        verts.append((int(165*ca), int(165*sa), -26))
        verts.append((int(165*ca), int(165*sa),  26))
        verts.append((int(115*ca), int(115*sa), -38))
        verts.append((int(115*ca), int(115*sa),  38))
    # Rdzen centralny i iglice dokujace
    c_base = len(verts)
    for i in range(segs):
        a = (2 * math.pi * i) / segs
        ca, sa = math.cos(a), math.sin(a)
        verts.append((int(48*ca), int(48*sa), -55))
        verts.append((int(48*ca), int(48*sa),  55))
    verts += [(0, 0, -110), (0, 0, 110)]
    z_neg, z_pos = len(verts) - 2, len(verts) - 1

    for i in range(segs):
        j = (i + 1) % segs
        a0, a1, a2, a3 = i*4, i*4+1, i*4+2, i*4+3
        b0, b1, b2, b3 = j*4, j*4+1, j*4+2, j*4+3
        tris += [
            (a0, b0, b1), (a0, b1, a1), # zewnetrzna opaska
            (a2, a0, b0), (a2, b0, b2), # tylny skos
            (a1, a3, b3), (a1, b3, b1), # przedni skos
            (a3, a2, b2), (a3, b2, b3), # wewnetrzny tunel
        ]
        ca0, ca1 = c_base + i*2, c_base + i*2 + 1
        cb0, cb1 = c_base + j*2, c_base + j*2 + 1
        tris += [
            (ca0, cb0, cb1), (ca0, cb1, ca1),
            (z_neg, cb0, ca0), (z_pos, ca1, cb1)
        ]
    return verts, tris

def build_falcon_hp():
    # Wielosegmentowy oplywowy mysliwiec z owiewka kabiny, skrzydlami delta i dyszami
    rings = [
        ( 185,   0,   0,  4,  3), # 0: dziob
        ( 125,  18,  10, 14,  8), # 1: przedni kadlub
        (  55,  32,  16, 26, 14), # 2: kabina przod
        ( -15,  38,  20, 32, 18), # 3: kabina srodek
        ( -85,  28,  18, 36, 18), # 4: tyl kadluba
        (-135,  16,  14, 28, 14), # 5: sekcja dysz
    ]
    verts, tris = [], []
    for z, y_top, y_bot, rx, ry in rings:
        for k in range(8):
            a = (2 * math.pi * k) / 8.0
            vx = int(rx * math.cos(a))
            vy = int((y_top if math.sin(a) >= 0 else y_bot) * math.sin(a))
            verts.append((vx, vy, z))
    for r in range(len(rings) - 1):
        for k in range(8):
            nk = (k + 1) % 8
            a0, a1 = r*8 + k, r*8 + nk
            b0, b1 = (r+1)*8 + k, (r+1)*8 + nk
            tris += [(a0, b0, b1), (a0, b1, a1)]
    # Zamkniecie dziobu i rufy
    verts += [(0, 0, 202), (0, 2, -145)]
    nose, tail = len(verts) - 2, len(verts) - 1
    for k in range(8):
        nk = (k + 1) % 8
        tris += [(nose, nk, k), (tail, 5*8 + k, 5*8 + nk)]
    # Skrzydla delta (lewe i prawe) + stateczniki pionowe
    w_base = len(verts)
    verts += [
        ( 26,  4,  35), ( 145, -4, -75), ( 135, -8, -118), ( 28,  6, -110), # prawe skrzydlo gora
        ( 26, -4,  35), ( 145, -9, -75), ( 135,-13, -118), ( 28, -4, -110), # prawe skrzydlo dol
        (-26,  4,  35), (-145, -4, -75), (-135, -8, -118), (-28,  6, -110), # lewe skrzydlo gora
        (-26, -4,  35), (-145, -9, -75), (-135,-13, -118), (-28, -4, -110), # lewe skrzydlo dol
        ( 22, 18, -40), (  42, 62,-115), (  42, 62, -132), ( 22, 16, -125), # prawy statecznik
        (-22, 18, -40), ( -42, 62,-115), ( -42, 62, -132), (-22, 16, -125), # lewy statecznik
    ]
    for blk in range(6):
        b = w_base + blk * 4
        tris += [(b, b+1, b+2), (b, b+2, b+3), (b, b+2, b+1), (b, b+3, b+2)]
    return verts, tris

def build_lucifer_hp():
    # Potezny pancernik SD Lucifer (wielosegmentowy kadlub, mostek, 4 gondole)
    rings = [
        ( 230,  10,  10, 12, 10),
        ( 150,  34,  28, 42, 26),
        (  55,  52,  42, 68, 36),
        ( -65,  58,  46, 76, 40),
        (-165,  44,  36, 62, 32),
        (-225,  26,  22, 44, 22),
    ]
    verts, tris = [], []
    for z, yt, yb, rx, ry in rings:
        for k in range(8):
            a = (2 * math.pi * k) / 8.0
            vx = int(rx * math.cos(a))
            vy = int((yt if math.sin(a) >= 0 else yb) * math.sin(a))
            verts.append((vx, vy, z))
    for r in range(len(rings) - 1):
        for k in range(8):
            nk = (k + 1) % 8
            a0, a1 = r*8 + k, r*8 + nk
            b0, b1 = (r+1)*8 + k, (r+1)*8 + nk
            tris += [(a0, b0, b1), (a0, b1, a1)]
    verts += [(0, 0, 255), (0, 0, -238)]
    nose, tail = len(verts) - 2, len(verts) - 1
    for k in range(8):
        nk = (k + 1) % 8
        tris += [(nose, nk, k), (tail, 5*8 + k, 5*8 + nk)]
    # Nadbudowka mostka i boczne ostrza pancerne
    b = len(verts)
    verts += [
        (-24, 48, -30), (24, 48, -30), (28, 86, -95), (-28, 86, -95),
        (-24, 48,-155), (24, 48,-155), (26, 82,-145), (-26, 82,-145),
        ( 65,  8,  70), (165,-14, -90), (150,-18,-195), ( 60,  6,-180),
        (-65,  8,  70), (-165,-14,-90), (-150,-18,-195), (-60,  6,-180),
    ]
    tris += [
        (b,b+1,b+2),(b,b+2,b+3),(b+3,b+2,b+6),(b+3,b+6,b+7),(b+4,b+7,b+6),(b+4,b+6,b+5),
        (b+8,b+9,b+10),(b+8,b+10,b+11),(b+8,b+10,b+9),(b+8,b+11,b+10),
        (b+12,b+13,b+14),(b+12,b+14,b+15),(b+12,b+14,b+13),(b+12,b+15,b+14),
    ]
    return verts, tris

def export_hp_mesh(name, verts, tris):
    vnorms = compute_vertex_normals(verts, tris)
    out = [f"{name}_vcount equ {len(verts)}", f"{name}_verts:"]
    for (vx, vy, vz), (nx, ny, nz) in zip(verts, vnorms):
        # 6 slow na wierzcholek (12B): vx, vy, vz, nx_q8, ny_q8, nz_q8
        out.append(f"        dc.w    {vx},{vy},{vz},{int(nx*255)},{int(ny*255)},{int(nz*255)}")
    out.append(f"{name}_tris:")
    out.append(f"        dc.w    {len(tris)}")
    for i0, i1, i2 in tris:
        out.append(f"        dc.w    {i0},{i1},{i2}")
    return "\n".join(out)

if __name__ == "__main__":
    os.makedirs("data", exist_ok=True)
    parts = [
        "; WYSOKOPOLIGONOWE SIATKI 3D Z NORMALNYMI WIERZCHOLKOW (GOURAUD SHADING)",
        "        section fs2_meshes,data_p",
        "        even",
        export_hp_mesh("hp_coriolis", *build_coriolis_hp()),
        export_hp_mesh("hp_falcon", *build_falcon_hp()),
        export_hp_mesh("hp_lucifer", *build_lucifer_hp()),
        "        section code,code",
    ]
    with open("data/hp_meshes.i", "w", encoding="utf-8") as f:
        f.write("\n".join(parts) + "\n")
    print("[HP MESHES OK] data/hp_meshes.i wygenerowany")
