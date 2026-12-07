#!/usr/bin/env python3
import math, os, struct

OUT_DIR = os.path.join(os.path.dirname(__file__), "..", "cutscenes_vec3d")

def compute_normal(v0, v1, v2):
    ux, uy, uz = v1[0] - v0[0], v1[1] - v0[1], v1[2] - v0[2]
    vx, vy, vz = v2[0] - v0[0], v2[1] - v0[1], v2[2] - v0[2]
    nx = uy * vz - uz * vy
    ny = uz * vx - ux * vz
    nz = ux * vy - uy * vx
    length = math.sqrt(nx * nx + ny * ny + nz * nz)
    if length < 1e-6:
        return (0, 0, 256)
    return (
        max(-32767, min(32767, int(round((nx / length) * 256.0)))),
        max(-32767, min(32767, int(round((ny / length) * 256.0)))),
        max(-32767, min(32767, int(round((nz / length) * 256.0)))),
    )

def write_vec(filename, verts, tris):
    path = os.path.join(OUT_DIR, filename)
    out = bytearray()
    out += struct.pack(">H", len(verts))
    for x, y, z in verts:
        out += struct.pack(">hhh", int(round(x)), int(round(y)), int(round(z)))
    out += struct.pack(">H", len(tris))
    for i0, i1, i2 in tris:
        nx, ny, nz = compute_normal(verts[i0], verts[i1], verts[i2])
        out += struct.pack(">HhhhHHH", 3, nx, ny, nz, i0, i1, i2)
    expected = 4 + len(verts) * 6 + len(tris) * 14
    assert len(out) == expected
    with open(path, "wb") as f:
        f.write(out)
    print(f"[VEC OK] {filename}: verts={len(verts)}, faces={len(tris)}")

def build_vespera(variant="base"):
    # Kompaktowa skala identyczna z oryginalnym vespera.vec (-75..75, -29..15, -35..90)
    verts = [
        (0, 0, 92),       # 0: dziob
        (-12, -8, 32),    # 1: lewy dziob gora
        (12, -8, 32),     # 2: prawy dziob gora
        (-12, 8, 32),     # 3: lewy dziob dol
        (12, 8, 32),      # 4: prawy dziob dol
        (0, -18, 6),      # 5: szczyt kokpitu
        (-20, -10, -24),  # 6: lewy kadlub rufa gora
        (20, -10, -24),   # 7: prawy kadlub rufa gora
        (-20, 10, -24),   # 8: lewy kadlub rufa dol
        (20, 10, -24),    # 9: prawy kadlub rufa dol
        (-74, 2, -32),    # 10: koncowka lewego skrzydla
        (74, 2, -32),     # 11: koncowka prawego skrzydla
        (-30, -24, -36),  # 12: lewy statecznik
        (30, -24, -36),   # 13: prawy statecznik
        (0, 0, -40),      # 14: rufa centralna
    ]
    tris = [
        (0, 1, 2), (0, 4, 3), (0, 3, 1), (0, 2, 4),
        (1, 5, 2), (1, 6, 5), (2, 5, 7), (5, 6, 7),
        (3, 9, 8), (3, 4, 9), (1, 8, 6), (1, 3, 8),
        (2, 9, 4), (2, 7, 9),
        (6, 8, 10), (1, 6, 10), (3, 10, 8), (1, 10, 3),
        (7, 11, 9), (2, 11, 7), (4, 9, 11), (2, 4, 11),
        (6, 12, 7), (7, 12, 13), (6, 14, 12), (7, 13, 14),
        (6, 8, 14), (7, 14, 9), (8, 9, 14),
    ]
    if variant == "assault":
        b = len(verts)
        verts += [
            (-52, 0, 38), (-48, -4, -22), (-48, 5, -22),
            (52, 0, 38),  (48, -4, -22),  (48, 5, -22),
        ]
        tris += [
            (b, b+2, b+1), (b, b+1, b+2),
            (b+3, b+4, b+5), (b+3, b+5, b+4),
        ]
    elif variant == "recon":
        b = len(verts)
        verts += [
            (-82, -6, -18), (-82, 10, -18), (-78, 2, -42),
            (82, -6, -18),  (82, 10, -18),  (78, 2, -42),
        ]
        tris += [
            (10, b+1, b), (10, b+2, b+1), (10, b, b+2), (b, b+1, b+2),
            (11, b+3, b+4), (11, b+4, b+5), (11, b+5, b+3), (b+3, b+4, b+5),
        ]
    return verts, tris

def build_cruiser():
    # Kompaktowy krazownik SD Lucifer / TCS Aether (-32..32, -24..16, -75..85)
    verts = [
        (0, 0, 86),       # 0: dziob
        (-20, -11, 34),   # 1
        (20, -11, 34),    # 2
        (-20, 12, 34),    # 3
        (20, 12, 34),     # 4
        (-30, -15, -20),  # 5
        (30, -15, -20),   # 6
        (-30, 15, -20),   # 7
        (30, 15, -20),    # 8
        (0, -26, -28),    # 9: nadbudowka mostka
        (-22, -11, -72),  # 10: rufa
        (22, -11, -72),   # 11
        (-22, 11, -72),   # 12
        (22, 11, -72),    # 13
    ]
    tris = [
        (0, 1, 2), (0, 4, 3), (0, 3, 1), (0, 2, 4),
        (1, 6, 2), (1, 5, 6), (3, 8, 7), (3, 4, 8),
        (1, 7, 5), (1, 3, 7), (2, 8, 4), (2, 6, 8),
        (5, 9, 6), (5, 10, 9), (6, 9, 11), (9, 10, 11),
        (7, 13, 12), (7, 8, 13), (5, 12, 10), (5, 7, 12),
        (6, 13, 8), (6, 11, 13), (10, 13, 11), (10, 12, 13),
    ]
    return verts, tris

def build_jumpgate(segs=12, r_out=64, r_in=44, depth=12, x_off=0.0):
    verts = []
    for i in range(segs):
        ang = (2.0 * math.pi * i) / segs
        ca, sa = math.cos(ang), math.sin(ang)
        verts.append((r_out * ca + x_off, r_out * sa, -depth))
        verts.append((r_out * ca + x_off, r_out * sa,  depth))
        verts.append((r_in  * ca + x_off, r_in  * sa, -depth))
        verts.append((r_in  * ca + x_off, r_in  * sa,  depth))
    tris = []
    for i in range(segs):
        j = (i + 1) % segs
        a0, a1, a2, a3 = i*4, i*4+1, i*4+2, i*4+3
        b0, b1, b2, b3 = j*4, j*4+1, j*4+2, j*4+3
        tris += [
            (a0, b2, b0), (a0, a2, b2),
            (a1, b3, a3), (a1, b1, b3),
            (a0, b1, a1), (a0, b0, b1),
            (a2, b3, b2), (a2, a3, b3),
        ]
    return verts, tris

def build_hyperspace_tunnel_3d():
    # 3 koncentryczne pierscienie tunelu nadprzestrzennego wycentrowane w kadrze (x_off=-48)
    rings = [
        (10, 74, 56, -42, -32),
        (10, 52, 38,   0,   6),
        (10, 32, 22,  42,  48),
    ]
    verts, tris = [], []
    for segs, ro, ri, zc, zd in rings:
        base = len(verts)
        for i in range(segs):
            ang = (2.0 * math.pi * i) / segs
            ca, sa = math.cos(ang), math.sin(ang)
            verts.append((ro * ca - 46.0, ro * sa, zc - 6))
            verts.append((ro * ca - 46.0, ro * sa, zc + 6))
            verts.append((ri * ca - 46.0, ri * sa, zc - 6))
            verts.append((ri * ca - 46.0, ri * sa, zc + 6))
        for i in range(segs):
            j = (i + 1) % segs
            a0, a1, a2, a3 = base + i*4, base + i*4+1, base + i*4+2, base + i*4+3
            b0, b1, b2, b3 = base + j*4, base + j*4+1, base + j*4+2, base + j*4+3
            tris += [
                (a0, b2, b0), (a0, a2, b2),
                (a1, b3, a3), (a1, b1, b3),
                (a0, b1, a1), (a0, b0, b1),
                (a2, b3, b2), (a2, a3, b3),
            ]
    return verts, tris

def build_tunnel_segments(rings):
    verts, tris = [], []
    for segs, ro, ri, zc, zd in rings:
        base = len(verts)
        for i in range(segs):
            ang = (2.0 * math.pi * i) / segs
            ca, sa = math.cos(ang), math.sin(ang)
            verts.append((ro * ca, ro * sa, zc - zd))
            verts.append((ro * ca, ro * sa, zc + zd))
            verts.append((ri * ca, ri * sa, zc - zd))
            verts.append((ri * ca, ri * sa, zc + zd))
        for i in range(segs):
            j = (i + 1) % segs
            a0, a1, a2, a3 = base + i*4, base + i*4+1, base + i*4+2, base + i*4+3
            b0, b1, b2, b3 = base + j*4, base + j*4+1, base + j*4+2, base + j*4+3
            tris += [
                (a0, b2, b0), (a0, a2, b2),
                (a1, b3, a3), (a1, b1, b3),
                (a0, b1, a1), (a0, b0, b1),
                (a2, b3, b2), (a2, a3, b3),
            ]
    return verts, tris

if __name__ == "__main__":
    os.makedirs(OUT_DIR, exist_ok=True)
    write_vec("vespera_assault.vec", *build_vespera("assault"))
    write_vec("vespera_recon.vec", *build_vespera("recon"))
    write_vec("intro_act1_station.vec", *build_jumpgate(segs=10, r_out=60, r_in=40, depth=12))
    write_vec("intro_act2_cruiser.vec", *build_cruiser())
    write_vec("jumpgate_ring.vec", *build_hyperspace_tunnel_3d())
    write_vec("victory_flagship.vec", *build_cruiser())
    write_vec("jumpgate_entry.vec", *build_tunnel_segments([(6, 86, 60, -18, 10), (6, 52, 36, 45, 8)]))
    write_vec("jumpgate_tunnel.vec", *build_tunnel_segments([(4, 82, 60, -26, 7), (4, 56, 40, 8, 6), (4, 34, 22, 44, 5)]))
    write_vec("jumpgate_exit.vec", *build_tunnel_segments([(6, 62, 44, 10, 9), (6, 36, 24, -40, 7)]))
    write_vec("scene_mesh.vec", *build_vespera("assault"))
