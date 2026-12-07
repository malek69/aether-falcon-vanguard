#!/usr/bin/env python3
import math, os, sys

def normalize(v):
    l = math.sqrt(v[0]*v[0] + v[1]*v[1] + v[2]*v[2]) or 1.0
    return (v[0]/l, v[1]/l, v[2]/l)

def convert_obj(obj_path, out_i_path, mesh_name="custom_mesh", target_radius=160.0):
    raw_v, tris = [], []
    with open(obj_path, "r", encoding="utf-8", errors="ignore") as f:
        for line in f:
            line = line.strip()
            if line.startswith("v "):
                parts = line.split()[1:4]
                raw_v.append([float(parts[0]), float(parts[1]), float(parts[2])])
            elif line.startswith("f "):
                idxs = [int(tok.split("/")[0]) - 1 for tok in line.split()[1:]]
                for k in range(1, len(idxs) - 1):
                    tris.append((idxs[0], idxs[k], idxs[k+1]))

    if not raw_v or not tris:
        raise ValueError(f"Brak geometrii w pliku: {obj_path}")

    cx = sum(v[0] for v in raw_v) / len(raw_v)
    cy = sum(v[1] for v in raw_v) / len(raw_v)
    cz = sum(v[2] for v in raw_v) / len(raw_v)
    centered = [(v[0]-cx, v[1]-cy, v[2]-cz) for v in raw_v]
    max_r = max(math.sqrt(x*x + y*y + z*z) for x, y, z in centered) or 1.0
    scale = target_radius / max_r
    verts = [(int(round(x*scale)), int(round(y*scale)), int(round(z*scale))) for x, y, z in centered]

    vn = [[0.0, 0.0, 0.0] for _ in verts]
    for i0, i1, i2 in tris:
        v0, v1, v2 = verts[i0], verts[i1], verts[i2]
        ux, uy, uz = v1[0]-v0[0], v1[1]-v0[1], v1[2]-v0[2]
        vx, vy, vz = v2[0]-v0[0], v2[1]-v0[1], v2[2]-v0[2]
        nx, ny, nz = uy*vz - uz*vy, uz*vx - ux*vz, ux*vy - uy*vx
        for idx in (i0, i1, i2):
            vn[idx][0] += nx; vn[idx][1] += ny; vn[idx][2] += nz
    vnorms = [normalize(n) for n in vn]

    lines = [
        f"; Konwersja z {os.path.basename(obj_path)} ({len(verts)} wierzcholkow, {len(tris)} trojkatow)",
        "        section fs2_meshes,data_p",
        "        even",
        f"{mesh_name}_vcount equ {len(verts)}",
        f"{mesh_name}_verts:"
    ]
    for (vx, vy, vz), (nx, ny, nz) in zip(verts, vnorms):
        lines.append(f"        dc.w    {vx},{vy},{vz},{int(nx*255)},{int(ny*255)},{int(nz*255)}")
    lines.append(f"{mesh_name}_tris:")
    lines.append(f"        dc.w    {len(tris)}")
    for i0, i1, i2 in tris:
        lines.append(f"        dc.w    {i0},{i1},{i2}")
    lines.append("        section code,code")

    os.makedirs(os.path.dirname(os.path.abspath(out_i_path)), exist_ok=True)
    with open(out_i_path, "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    print(f"[OBJ->GOURAUD OK] {out_i_path}: verts={len(verts)}, tris={len(tris)}")

if __name__ == "__main__":
    if len(sys.argv) < 3:
        print("Uzycie: python3 tools/obj_to_hp_mesh.py model.obj wyjscie.i [nazwa_siatki]")
        sys.exit(1)
    convert_obj(sys.argv[1], sys.argv[2], sys.argv[3] if len(sys.argv) > 3 else "custom_mesh")
