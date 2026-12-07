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
    assert len(tris) <= 52, f"Za duzo scian w {filename}: {len(tris)}"
    with open(path, "wb") as f:
        f.write(out)
    print(f"[VEC OK] {filename}: verts={len(verts)}, faces={len(tris)}")

def make_fighter(ox=0.0, oy=0.0, oz=0.0, scale=1.0):
    v = [
        (0, 0, 68), (-11, -6, 22), (11, -6, 22), (-11, 6, 22), (11, 6, 22),
        (0, -14, 2), (-16, -7, -22), (16, -7, -22), (-16, 7, -22), (16, 7, -22),
        (-58, 2, -28), (58, 2, -28), (0, 0, -32),
    ]
    t = [
        (0,1,2),(0,4,3),(0,3,1),(0,2,4),
        (1,5,2),(1,6,5),(2,5,7),(5,6,7),
        (3,9,8),(3,4,9),(1,8,6),(1,3,8),(2,9,4),(2,7,9),
        (3,8,10),(1,6,10),(3,10,8),(1,10,3),
        (7,11,9),(2,11,7),(2,9,11),(2,4,11),
        (3,12,7),(3,8,12),(7,12,9),(8,9,12),
    ]
    return [(x*scale+ox, y*scale+oy, z*scale+oz) for x,y,z in v], t

def make_mini_craft(ox, oy, oz, s=0.45):
    v = [(0,0,50), (-14,-6,-20), (14,-6,-20), (0,8,-20), (-45,2,-30), (45,2,-30)]
    t = [(0,1,2),(0,3,1),(0,2,3),(1,2,3),(1,4,3),(0,1,4),(2,3,5),(0,5,2)]
    return [(x*s+ox, y*s+oy, z*s+oz) for x,y,z in v], t

def build_squadron_v():
    # Klucz bojowy 3 mysliwcow Vanguard w szyku V (prowadzacy + 2 skrzydlowych)
    v, t = make_fighter(0, -4, 18, 0.85)
    for sx, sy, sz in [(-56, 8, -28), (56, 8, -28)]:
        b = len(v)
        mv, mt = make_mini_craft(sx, sy, sz, 0.65)
        v += mv
        t += [(i0+b, i1+b, i2+b) for i0,i1,i2 in mt]
    return v, t

def build_vane_armada():
    # Okret flagowy SD Lucifer + 2 eskortujace mysliwce korsarzy Vane
    v = [
        (0,0,76), (-18,-10,28), (18,-10,28), (-18,10,28), (18,10,28),
        (-26,-13,-24), (26,-13,-24), (-26,13,-24), (26,13,-24),
        (0,-22,-32), (-18,-9,-64), (18,-9,-64), (-18,9,-64), (18,9,-64),
    ]
    t = [
        (0,1,2),(0,4,3),(0,3,1),(0,2,4),(1,6,2),(1,5,6),(3,8,7),(3,4,8),
        (1,7,5),(1,3,7),(2,8,4),(2,6,8),(5,9,6),(5,10,9),(3,9,11),(9,10,11),
        (7,13,12),(7,8,13),(5,12,10),(5,7,12),(3,13,8),(3,11,13),(10,13,11),(10,12,13),
    ]
    for sx, sy, sz in [(-54, -12, 10), (54, -12, 10)]:
        b = len(v)
        mv, mt = make_mini_craft(sx, sy, sz, 0.55)
        v += mv
        t += [(i0+b, i1+b, i2+b) for i0,i1,i2 in mt]
    return v, t

def build_briefing_holo(mode="assault"):
    # Mysliwiec na stole holograficznym + pierscien celowniczy wokol kadluba
    v, t = make_fighter(0, -4, 0, 0.92)
    b = len(v)
    if mode == "assault":
        # Podwojne ciezkie dziala szturmowe + znaczniki celownicze
        v += [(-38,0,46),(-34,-4,-18),(-34,4,-18), (38,0,46),(34,-4,-18),(34,4,-18)]
        t += [(b,b+2,b+1),(b,b+1,b+2),(b+3,b+4,b+5),(b+3,b+5,b+4)]
    else:
        # Generatory tarcz na koncowkach skrzydel
        v += [(-70,-6,-14),(-70,8,-14),(-64,2,-36), (70,-6,-14),(70,8,-14),(64,2,-36)]
        t += [(10,b+1,b),(10,b+2,b+1),(10,b,b+2),(b,b+1,b+2),(11,b+3,b+4),(11,b+4,b+5),(11,b+5,b+3),(b+3,b+4,b+5)]
    return v, t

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
            tris += [(a0,b2,b0),(a0,a2,b2),(a1,b3,a3),(a1,b1,b3),(a0,b1,a1),(a0,b0,b1),(a2,b3,b2),(a2,a3,b3)]
    return verts, tris

if __name__ == "__main__":
    os.makedirs(OUT_DIR, exist_ok=True)
    write_vec("vespera.vec", *build_squadron_v())
    write_vec("vespera_assault.vec", *build_briefing_holo("assault"))
    write_vec("vespera_recon.vec", *build_briefing_holo("recon"))
    write_vec("intro_act1_station.vec", *build_tunnel_segments([(3, 76, 54, -14, 9), (3, 46, 32, 36, 7)]))
    write_vec("intro_act2_cruiser.vec", *build_vane_armada())
    write_vec("jumpgate_ring.vec", *build_tunnel_segments([(3, 76, 54, -14, 9), (3, 46, 32, 36, 7)]))
    write_vec("jumpgate_entry.vec", *build_tunnel_segments([(3, 86, 60, -18, 10), (3, 52, 36, 45, 8)]))
    write_vec("jumpgate_tunnel.vec", *build_tunnel_segments([(2, 82, 60, -26, 7), (2, 56, 40, 8, 6), (2, 34, 22, 44, 5)]))
    write_vec("jumpgate_exit.vec", *build_tunnel_segments([(3, 62, 44, 10, 9), (3, 36, 24, -40, 7)]))
    write_vec("victory_flagship.vec", *build_vane_armada())
    write_vec("scene_mesh.vec", *build_briefing_holo("assault"))
