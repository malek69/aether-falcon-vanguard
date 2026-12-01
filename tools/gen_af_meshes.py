#!/usr/bin/env python3
import math, os

def build_lofted_ship(name, rings, wings=None, nacelles=None):
    """Buduje w pelni zamknieta, wodoszczelna bryle 3D z ciaglym mapowaniem UV (64x64)."""
    verts = []
    faces = []
    ring_indices = []
    n_sides = len(rings[0][1])

    for z_val, pts, u_coord, tex_slot, shade in rings:
        idx_list = []
        for x_val, y_val in pts:
            idx_list.append(len(verts))
            verts.append((int(round(x_val)), int(round(y_val)), int(round(z_val))))
        ring_indices.append((idx_list, u_coord, tex_slot, shade))

    # Zamknij dziob (pierwszy pierscien)
    first_idx, u0, t0, s0 = ring_indices[0]
    nose_z = verts[first_idx[0]][2] + 35
    nose_idx = len(verts)
    verts.append((0, 0, int(round(nose_z))))
    for j in range(n_sides):
        jn = (j + 1) % n_sides
        v0 = int((j / n_sides) * 56) + 4
        v1 = int(((j + 1) / n_sides) * 56) + 4
        faces.append((nose_idx, first_idx[jn], first_idx[j], (32, 32), (u0, v1), (u0, v0), t0, s0))

    # Segmenty kadluba pomiedzy pierscieniami
    for r in range(len(ring_indices) - 1):
        idx_a, ua, ta, sa = ring_indices[r]
        idx_b, ub, tb, sb = ring_indices[r + 1]
        for j in range(n_sides):
            jn = (j + 1) % n_sides
            va = int((j / n_sides) * 56) + 4
            vb = int(((j + 1) / n_sides) * 56) + 4
            faces.append((idx_a[j], idx_a[jn], idx_b[jn], (ua, va), (ua, vb), (ub, vb), ta, sa))
            faces.append((idx_a[j], idx_b[jn], idx_b[j], (ua, va), (ub, vb), (ub, va), tb, sb))

    # Zamknij rufe (ostatni pierscien)
    last_idx, ul, tl, sl = ring_indices[-1]
    tail_z = verts[last_idx[0]][2] - 25
    tail_idx = len(verts)
    verts.append((0, 0, int(round(tail_z))))
    for j in range(n_sides):
        jn = (j + 1) % n_sides
        v0 = int((j / n_sides) * 56) + 4
        v1 = int(((j + 1) / n_sides) * 56) + 4
        faces.append((tail_idx, last_idx[j], last_idx[jn], (32, 32), (ul, v0), (ul, v1), 3, 15))

    # Opcjonalne skrzydla dwustronne
    if wings:
        for w_pts, tex_slot, shade in wings:
            base = len(verts)
            for wx, wy, wz in w_pts:
                verts.append((int(round(wx)), int(round(wy)), int(round(wz))))
            # Gorna i dolna powierzchnia skrzydla (4 wierzcholki -> 2 trojkaty x 2 strony)
            faces.append((base+0, base+1, base+2, (8,8), (56,8), (56,56), tex_slot, shade))
            faces.append((base+0, base+2, base+3, (8,8), (56,56), (8,56), tex_slot, shade))
            faces.append((base+0, base+2, base+1, (8,8), (56,56), (56,8), tex_slot, max(9, shade-2)))
            faces.append((base+0, base+3, base+2, (8,8), (8,56), (56,56), tex_slot, max(9, shade-2)))

    # Opcjonalne gondole / pylony
    if nacelles:
        for nx, ny, nz, rx, ry, lz, tex_slot, shade in nacelles:
            b = len(verts)
            # 8 wierzcholkow prostopadloscianu gondoli
            for dz in (lz, -lz):
                for dx, dy in ((rx, ry), (-rx, ry), (-rx, -ry), (rx, -ry)):
                    verts.append((int(round(nx+dx)), int(round(ny+dy)), int(round(nz+dz))))
            quads = [
                (0,1,2,3, 3, 15), (4,7,6,5, 3, 15),
                (0,4,5,1, tex_slot, shade), (1,5,6,2, tex_slot, shade),
                (2,6,7,3, tex_slot, max(9, shade-1)), (3,7,4,0, tex_slot, shade)
            ]
            for q0,q1,q2,q3,ts,sh in quads:
                faces.append((b+q0, b+q1, b+q2, (8,8), (56,8), (56,56), ts, sh))
                faces.append((b+q0, b+q2, b+q3, (8,8), (56,56), (8,56), ts, sh))

    out = [f"{name}_vert_count equ {len(verts)}", f"{name}_verts:"]
    for vx, vy, vz in verts:
        out.append(f"        dc.w    {vx},{vy},{vz}")
    out.append(f"\n{name}_mesh:")
    out.append(f"        dc.w    {len(faces)}")
    for f0, f1, f2, uv0, uv1, uv2, ts, sh in faces:
        p0 = (uv0[0] << 8) | uv0[1]
        p1 = (uv1[0] << 8) | uv1[1]
        p2 = (uv2[0] << 8) | uv2[1]
        out.append(f"        dc.w    {f0},{f1},{f2},${p0:04x},${p1:04x},${p2:04x},{ts},{sh}")
    return "\n".join(out) + "\n"

def octagon(rx, ry, y_off=0):
    pts = []
    for i in range(8):
        a = (2.0 * math.pi * i) / 8.0 + math.pi / 8.0
        pts.append((math.cos(a) * rx, math.sin(a) * ry + y_off))
    return pts

# 1. VANGUARD FALCON MK-II (fs2_hercules) — smukly mysliwiec ze zlotymi ogniwami i skosnymi skrzydlami
herc_rings = [
    ( 150, octagon(14, 10, -2),   8, 0, 14),
    (  85, octagon(28, 22,  4),  22, 0, 15),   # kopula kokpitu
    (  10, octagon(38, 24,  0),  38, 1, 15),   # zlote panele srodokretu
    ( -75, octagon(44, 22, -2),  52, 0, 14),
    (-135, octagon(32, 16,  0),  60, 3, 15),   # dysza plazmowa
]
herc_wings = [
    ([( 30, -4,  25), ( 175, -16, -45), ( 165, -12, -105), ( 35, -4, -95)], 1, 15),
    ([(-30, -4,  25), (-175, -16, -45), (-165, -12, -105), (-35, -4, -95)], 1, 15),
    ([( 18, 12, -55), (  48,  52, -110), (  42,  48, -135), ( 16, 10, -125)], 0, 14),
    ([(-18, 12, -55), ( -48,  52, -110), ( -42,  48, -135), (-16, 10, -125)], 0, 14),
]
herc_nacelles = [
    ( 65, -8, -30, 12, 12, 65, 3, 15),
    (-65, -8, -30, 12, 12, 65, 3, 15),
]

# 2. KORSARZ VANE STINGER (fs2_mara) — agresywny mysliwiec piratow (czerwony pancerz + plazma)
mara_rings = [
    ( 165, octagon(12,  8, -4),   8, 2, 14),
    (  75, octagon(26, 20,  2),  24, 2, 15),
    ( -10, octagon(36, 18,  0),  40, 2, 14),
    ( -95, octagon(28, 14,  0),  54, 3, 15),
]
mara_wings = [
    ([( 26,  0, -20), ( 185,  22,  55), ( 175,  18,   5), ( 28,  0, -85)], 2, 15),
    ([(-26,  0, -20), (-185,  22,  55), (-175,  18,   5), (-28,  0, -85)], 2, 15),
    ([( 22, -8, -40), (  95, -42, -95), (  85, -38,-120), ( 20, -6,-100)], 1, 14),
    ([(-22, -8, -40), ( -95, -42, -95), ( -85, -38,-120), (-20, -6,-100)], 1, 14),
]
mara_nacelles = [
    ( 48, 10, -25, 10, 10, 55, 3, 15),
    (-48, 10, -25, 10, 10, 55, 3, 15),
]

# 3. KRAZOWNIK KOLONIALNY TCS AETHER (fs2_fenris) — potezny okret z iluminatorami i zlotymi panelami
fen_rings = [
    ( 340, octagon( 32, 26,  0),   6, 0, 14),
    ( 240, octagon( 68, 52,  6),  18, 0, 15),
    ( 110, octagon( 88, 66,  0),  30, 1, 15),
    ( -40, octagon(112, 84,  0),  44, 0, 15),  # sekcja mieszkalna 40 000 kolonistow
    (-190, octagon( 94, 70,  0),  54, 1, 14),
    (-310, octagon( 66, 48,  0),  60, 3, 15),
]
fen_wings = [
    ([( 80, 0, 160), ( 230,  25,  40), ( 220,  20, -140), ( 85, 0, -180)], 1, 15),
    ([(-80, 0, 160), (-230,  25,  40), (-220,  20, -140), (-85, 0, -180)], 1, 15),
]
fen_nacelles = [
    ( 110, -45, -160, 26, 26, 130, 3, 15),
    (-110, -45, -160, 26, 26, 130, 3, 15),
    (   0,  82,  140, 28, 22,  95, 0, 15),  # mostek dowodzenia TCS Aether
]

# 4. PANCERNIK FLAGOWY KAELENA VANE (fs2_capital) — ciezki okret szturmowy
cap_rings = [
    ( 420, octagon( 38, 24, -8),   6, 2, 14),
    ( 280, octagon( 85, 56,  0),  18, 2, 15),
    ( 100, octagon(125, 78,  4),  32, 2, 15),
    ( -90, octagon(140, 86,  0),  46, 1, 14),
    (-260, octagon(110, 68,  0),  56, 2, 15),
    (-390, octagon( 78, 48,  0),  62, 3, 15),
]
cap_wings = [
    ([( 110, -10, 220), ( 310, -35,  60), ( 290, -25, -210), ( 115, -10, -240)], 2, 15),
    ([(-110, -10, 220), (-310, -35,  60), (-290, -25, -210), (-115, -10, -240)], 2, 15),
]
cap_nacelles = [
    ( 145, 45, -180, 34, 30, 165, 3, 15),
    (-145, 45, -180, 34, 30, 165, 3, 15),
    (   0, 96,   60, 36, 28, 120, 1, 15),
]

# Zachowaj definicje Stacji Coriolis i Bramy Skokowej z konca obecnego fs2_models.i
old_txt = open("game/fs2_models.i").read()
idx_cor = old_txt.find("; ============================================================================\n; STACJA ORBITALNA CORIOLIS")
extra_structures = old_txt[idx_cor:] if idx_cor != -1 else ""

header = """; ============================================================================
; AUTORSKIE TEKSTUROWANE MODELE 3D STATKOW AETHER FALCON: VANGUARD
; W pelni zamkniete, wodoszczelne bryly z ciaglym mapowaniem UV 64x64
; ============================================================================
        section fs2_meshes,data_p
        even
"""

full_asm = (
    header
    + build_lofted_ship("fs2_hercules", herc_rings, herc_wings, herc_nacelles) + "\n"
    + build_lofted_ship("fs2_mara", mara_rings, mara_wings, mara_nacelles) + "\n"
    + build_lofted_ship("fs2_fenris", fen_rings, fen_wings, fen_nacelles) + "\n"
    + build_lofted_ship("fs2_capital", cap_rings, cap_wings, cap_nacelles) + "\n"
    + extra_structures
)

open("game/fs2_models.i", "w").write(full_asm)
print("OK: Wygenerowano 4 nowe autorskie modele 3D Aether Falcon (Vanguard Mk-II, Vane Stinger, TCS Aether, Leviathan)!")
