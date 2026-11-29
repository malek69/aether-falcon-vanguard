#!/usr/bin/env python3
import math, re

def parse_shuttle(path):
    txt = open(path).read()
    v_blk = txt.split("shuttle3d_verts:")[1].split("shuttle3d_norms:")[0]
    n_blk = txt.split("shuttle3d_norms:")[1].split("shuttle3d_env_mesh:")[0]
    t_blk = txt.split("shuttle3d_env_mesh:")[1]

    verts = []
    for line in v_blk.splitlines():
        m = re.search(r"dc\.w\s+(-?\d+)\s*,\s*(-?\d+)\s*,\s*(-?\d+)", line)
        if m:
            verts.append((int(m.group(1)), int(m.group(2)), int(m.group(3))))

    norms = []
    for line in n_blk.splitlines():
        m = re.search(r"dc\.w\s+(-?\d+)\s*,\s*(-?\d+)\s*,\s*(-?\d+)", line)
        if m:
            norms.append((int(m.group(1)), int(m.group(2)), int(m.group(3))))

    tris = []
    for line in t_blk.splitlines():
        m = re.search(r"dc\.w\s+(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)", line)
        if m:
            tris.append((int(m.group(1)), int(m.group(2)), int(m.group(3)), int(m.group(4))))

    max_c = max(max(abs(x), abs(y), abs(z)) for x, y, z in verts)
    scale = 26.0 / max_c
    s_verts = [(int(round(x * scale)), int(round(y * scale)), int(round(z * scale))) for x, y, z in verts]
    return s_verts, norms[:len(s_verts)], tris

def build_coriolis_station():
    segs = 16
    verts, norms, tris = [], [], []

    def add_v(x, y, z, nx, ny, nz):
        l = math.sqrt(nx*nx + ny*ny + nz*nz) or 1.0
        verts.append((int(round(x)), int(round(y)), int(round(z))))
        norms.append((int(round(nx/l*250)), int(round(ny/l*250)), int(round(nz/l*250))))
        return len(verts) - 1

    top_pole = add_v(0, -24, 0, 0, -1, 0)
    bot_pole = add_v(0,  24, 0, 0,  1, 0)

    rings = [
        (11.0, -15.0, 0.0, -0.8),
        (21.0,  -6.0, 1.0, -0.25),
        (21.0,   6.0, 1.0,  0.25),
        (11.0,  15.0, 0.0,  0.8),
    ]
    r_idx = []
    for rad, yy, nr, ny in rings:
        row = []
        for i in range(segs):
            a = 2.0 * math.pi * i / segs
            ca, sa = math.cos(a), math.sin(a)
            row.append(add_v(rad * ca, yy, rad * sa, nr * ca, ny, nr * sa))
        r_idx.append(row)

    for i in range(segs):
        ni = (i + 1) % segs
        tris.append((top_pole, r_idx[0][i], r_idx[0][ni], 1 if (i % 2 == 0) else 0))
        tris.append((r_idx[0][i], r_idx[1][i], r_idx[1][ni], 0))
        tris.append((r_idx[0][i], r_idx[1][ni], r_idx[0][ni], 0))
        tex_mid = 3 if i in (0, 8) else 2
        tris.append((r_idx[1][i], r_idx[2][i], r_idx[2][ni], tex_mid))
        tris.append((r_idx[1][i], r_idx[2][ni], r_idx[1][ni], tex_mid))
        tris.append((r_idx[2][i], r_idx[3][i], r_idx[3][ni], 0))
        tris.append((r_idx[2][i], r_idx[3][ni], r_idx[2][ni], 0))
        tris.append((bot_pole, r_idx[3][ni], r_idx[3][i], 1 if (i % 2 == 0) else 0))

    for k in range(4):
        a = k * math.pi * 0.5
        ca, sa = math.cos(a), math.sin(a)
        px, pz = -sa * 4.5, ca * 4.5
        v0 = add_v(20*ca + px, -2, 20*sa + pz, 0, -1, 0)
        v1 = add_v(20*ca - px,  2, 20*sa - pz, 0,  1, 0)
        v2 = add_v(34*ca + px, -2, 34*sa + pz, 0, -1, 0)
        v3 = add_v(34*ca - px,  2, 34*sa - pz, 0,  1, 0)
        tris.extend([(v0, v2, v3, 1), (v0, v3, v1, 1), (v0, v3, v2, 1), (v0, v1, v3, 1)])

    return verts, norms, tris

def build_torus_gate():
    maj_s, min_s = 16, 8
    R, r = 20.0, 5.5
    verts, norms, tris = [], [], []

    for i in range(maj_s):
        u = 2.0 * math.pi * i / maj_s
        cu, su = math.cos(u), math.sin(u)
        for j in range(min_s):
            v = 2.0 * math.pi * j / min_s
            cv, sv = math.cos(v), math.sin(v)
            x = (R + r * cv) * cu
            y = (R + r * cv) * su
            z = r * sv
            verts.append((int(round(x)), int(round(y)), int(round(z))))
            norms.append((int(round(cv * cu * 250)), int(round(cv * su * 250)), int(round(sv * 250))))

    for i in range(maj_s):
        ni = (i + 1) % maj_s
        tex = 3 if (i % 2 == 0) else 1
        for j in range(min_s):
            nj = (j + 1) % min_s
            a = i * min_s + j
            b = ni * min_s + j
            c = ni * min_s + nj
            d = i * min_s + nj
            tris.append((a, b, c, tex))
            tris.append((a, c, d, tex))

    return verts, norms, tris

def emit_mesh(out, name, verts, norms, tris):
    out.append(f"        even\n{name}_v:\n        dc.w {len(verts)}\n")
    for x, y, z in verts:
        out.append(f"        dc.w {x},{y},{z}\n")
    out.append(f"{name}_n:\n        dc.w {len(norms)}\n")
    for nx, ny, nz in norms:
        out.append(f"        dc.w {nx},{ny},{nz}\n")
    out.append(f"{name}_t:\n        dc.w {len(tris)}\n")
    for i0, i1, i2, t in tris:
        out.append(f"        dc.w {i0},{i1},{i2},{t}\n")

sv, sn, st = parse_shuttle("refs/aura3d/demo_v1/shuttle_mesh.i")
cv, cn, ct = build_coriolis_station()
gv, gn, gt = build_torus_gate()

lines = [
    "; ============================================================================\n",
    "; WYSOKOPOLIGONOWE MODELE 3D AGA (Fast RAM — 282v Shuttle, 146v Coriolis, 128v Torus)\n",
    "; ============================================================================\n",
    "        section fastram_data,data\n",
]
emit_mesh(lines, "exo_drone_mesh", sv, sn, st)
emit_mesh(lines, "station_mesh", cv, cn, ct)
emit_mesh(lines, "gate_mesh", gv, gn, gt)
lines.append("        section code,code\n")

open("src/highpoly_meshes.i", "w").writelines(lines)
print(f"OK: Wygenerowano src/highpoly_meshes.i (Shuttle={len(st)}t, Coriolis={len(ct)}t, TorusGate={len(gt)}t)")
