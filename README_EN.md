<p align="right"><a href="README.md">Polski</a> | <strong>English</strong> | <a href="CHANGELOG_EN.md">Changelog</a> | <a href="docs/archive/">Archive v0.1.x</a></p>

![AETHER FALCON: VANGUARD](docs/logo_vanguard_v3.png)

# AETHER FALCON: VANGUARD / EXOPLANET FRONTIER — v0.3.2.0

**Dedicated MC68040 Assembly 3D Engine for THEA1200 (320×256 AGA / 256 Colors)**

> **Project Reboot Note (`v0.1.x` → `v0.2.0.5`):** The previous `v0.1.x` build (based on a rigid 68020 demo setup) hit an architectural ceiling. We started fresh from the ground up targeting **THEA1200 (MC68040 + Fast RAM + AGA)** with a clean, modular engine. Legacy files and screenshots were moved to `docs/archive/`.

## Downloads (`v0.3.2.0` — THEA1200)

### Current Release: v0.3.2.0 (THEA1200 / Amiga 1200 AGA)
- **3 distinct classes & gameplay loops:** Pioneer (8 Aether crystal geological surveys), Guardian (8 patrol drone combat interceptions), Engineer (physical landing pad docking & voxel relay tower construction across 8 colony bases).
- **Flight & HUD upgrades:** 4-step throttle (`E/Q/Z/C`), zero-thrust hover (`X`), separate afterburner (`Space / LAlt`), `THR` HUD gauge, and sci-fi arrow mouse cursor in the title menu.
- **360° Open-World Navigation:** top `N/W/S/E` compass bar, live `S:XXX/YYY` sector coordinates, 360° rotating radar with class-target pointer, and full terrain Logbook overlay (`J`).

| Profile (`--profile`) | Target Hardware | Download Packages |
|---|---|---|
| **THEA1200 English (`--profile thea1200_en`)** | **THEA1200**, **Amiberry**, **FS-UAE** — English edition (`320×256` AGA, 256 colors, `-m68040`) | [.LHA (WHDLoad)](docs/AetherFalcon_AGA_THEA1200_EN.lha) · [.ZIP (FS-UAE / WinUAE)](docs/AetherFalcon_AGA_THEA1200_EN_FSUAE.zip) |
| **THEA1200 Polski (`--profile thea1200_pl`)** | **THEA1200**, **Amiberry**, **FS-UAE** — Polish edition with custom Polish AGA font (`320×256`, `-m68040`) | [.LHA (WHDLoad)](docs/AetherFalcon_AGA_THEA1200_PL.lha) · [.ZIP (FS-UAE / WinUAE)](docs/AetherFalcon_AGA_THEA1200_PL_FSUAE.zip) |


## Target Platform & Other Hardware Configurations

The current `v0.2.x` generation is developed **exclusively for the THEA1200 architecture (`MC68040 + Fast RAM + AGA`, full PAL `320×256`, 256 colors)**.

- **Why exclusively this architecture:** the engine combines full-screen **360° Voxel Space 3D terrain**, **Gouraud-shaded 3D meshes**, a 16-bit **Z-Buffer**, a cinematic narrative layer (`letterbox`, portraits, 24-bit AGA palette fader), and a 32-bit **68040 C2P** pipeline. Dropping stock `68EC020` compatibility removes resolution and visual bottlenecks.
- **Compatible setups beyond THEA1200:**
  - **Real Amiga 1200 / Amiga 4000 (AGA)** equipped with an **`MC68040` or `MC68060` accelerator** and **Fast RAM** (via the WHDLoad `.LHA` package).
  - **Amiberry**, **FS-UAE**, and **WinUAE** configured as `A1200 + 68040 + Fast RAM + AGA` (ready-to-boot `_FSUAE.zip` package).
- **Unsupported platforms:** stock Amiga 1200 (`68EC020` without Fast RAM), Amiga 500/600 (`OCS/ECS`), and the cut-down `320×128` mode from `v0.1.x` are discontinued (archived builds remain in `docs/archive/`).

## Gallery `v0.3.2.0` (3D FPP Cockpit, 6 Star Systems & Spaceport)

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/v0320_01.png" width="420" alt="1. Vector Intro — Solis Prime"><br><b>1. Vector Intro — Solis Prime</b></td>
    <td align="center"><img src="docs/screenshots/v0320_02.png" width="420" alt="2. 3D Prologue — Coriolis Station"><br><b>2. 3D Prologue — Coriolis Station</b></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/v0320_03.png" width="420" alt="3. FPP Cockpit, Jump Gate & 3D Radar"><br><b>3. FPP Cockpit, Jump Gate & 3D Radar</b></td>
    <td align="center"><img src="docs/screenshots/v0320_04.png" width="420" alt="4. Pirate Combat & Station Docking"><br><b>4. Pirate Combat & Station Docking</b></td>
    <td align="center"><img src="docs/screenshots/v0320_01.png" width="420" alt="1. Vector Intro — Solis Prime"><br><b>1. Vector Intro — Solis Prime</b></td>
    <td align="center"><img src="docs/screenshots/v0320_02.png" width="420" alt="2. 3D Prologue — Coriolis Station"><br><b>2. 3D Prologue — Coriolis Station</b></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/v0320_03.png" width="420" alt="3. FPP Cockpit, Jump Gate & 3D Radar"><br><b>3. FPP Cockpit, Jump Gate & 3D Radar</b></td>
    <td align="center"><img src="docs/screenshots/v0320_05.png" width="420" alt="5. Planetary Surface Flight — Solis Prime ([P])<br><b>5. Planetary Surface Flight — Solis Prime ([P])</b></td>
  </tr>
</table>

## What is New in `v0.3.2.0` (*Elite / Frontier / Privateer*)
- **3D FPP Cockpit & HUD (`src/exo_ship_hud.i`):** angled canopy struts with rivets, milled MFD borders, combat crosshair with lock-on & **Hit-Marker**, twin laser beams, `SHD / WPN / THR / CRG / FUEL` gauges, and a **central 3D elliptical radar with altitude stems**.
- **6 Star Systems & Hyperspace Jumps (`src/space_station_port.i`, `src/terrain_3d.i`):** *Solis Prime*, *Kharak-IV*, *Vespers Belt*, *Glacies-9*, *Aether-Ocean*, and *Tartarus* with custom 24-bit AGA tinting, rotating **3D Coriolis Station**, open-ring **3D Jump Gate** (`[G]`), and seamless planetary descent (`[P]`).
- **Spaceport Market, Smuggling & Mission Board (`[T]` near station):** **8 commodities** with dynamic system pricing, **Courier / Bounty Hunter / Smuggling*** contracts (with customs scans evaded via `Space` afterburner), **Shipyard** (`Mk-1` → `Mk-4`), and **Service**.

## Engine Capabilities (`v0.3.2.0`)

- **360° Voxel Space 3D Terrain (`src/terrain_3d.i`):** incremental `MC68040` raymarching (zero `muls.w` in the inner ray loop), `vx_row_lut` row LUT, dynamic horizon pitch (`cam_pitch`), 320-column depth buffer (`vx_ybuf`), animated water reflections, distance fog (`Z-Fog`), and biosphere palette shift.
- **Gouraud 3D Meshes, Shadows & Particles (`src/vec3d_engine.i`, `refs/aura3d/engine/aura3d_v2.i`):** 3D polygon rendering with `movem.l` Z-buffer clear, terrain-projected shadows underneath 3D objects, 360° sun with atmospheric corona, 360° clouds, 32-slot 3D particle system, and Bresenham 2D lines.
- **Cinematic & Narrative Engine (`src/cinematic_fx.i`):** smooth letterbox bars (open/retract), dialogue box with typewriter effect and animated portrait, plus smooth camera choreographer.
- **THEA1200 Hardware & 32-Bit AGA Pipeline (`src/thea1200_hw.i`, `src/c2p_chunky.i`, `src/exo_save_load.i`, `src/exo_sound.i`):** 32-bit `68040` Chunky-to-Planar (`320×256 AGA`), 24-bit 8-bank AGA palette fader & mood lighting, hot-swap peripherals (`Keyboard / Mouse $DFF00A / Gamepad $DFF016`), persistent disk save/load (`data/colony.sav`), and Paula `.MOD` + DMA SFX.

## Engine Modules (`MC68040` / `AGA`)

All engine modules are compiled with **0 errors and 0 warnings** (`vasmm68k_mot -m68040`) and synced across `src/` and `refs/aura3d/engine/`:

| Module | Source Files | Responsibility |
|---|---|---|
| **Voxel Space 3D Terrain** | `src/terrain_3d.i`, `data/exo_voxel.bin` | 360° terrain projection (`320×256 AGA`), water reflections, `Z-Fog`, and `vx_ybuf` depth buffer. |
| **3D Gouraud & FX Rasterizer** | `src/vec3d_engine.i`, `refs/aura3d/engine/aura3d_v2.i` | 3D ship, drones & colony domes with Gouraud shading, `zbuf_3d`, ground shadows, sun corona, clouds, and 3D particles. |
| **Cinematic & Dialogue Engine** | `src/cinematic_fx.i` | Cinema letterbox bars, animated portrait renderer, typewriter dialogue panel, and camera interpolation. |
| **Flight Controller & Peripherals** | `src/flight_ctrl.i`, `src/thea1200_hw.i`, `input_ctrl.i` | 360° flight with wing bank, horizon pitch, ground collision floor, 24-bit AGA fader/tint, and mouse/gamepad/keyboard input. |
| **AGA C2P, Disk Save & Audio** | `src/c2p_chunky.i`, `gfx_engine.i`, `exo_save_load.i`, `exo_sound.i` | AmigaOS takeover, 32-bit 68040 C2P (`8 bitplanes`), `data/colony.sav` persistence, `.MOD` playback, and Paula SFX. |

## Build Tools (`tools/`) & Controls

- **Build Command:** `python3 tools/gen_open_world.py --seed 8842 & tools/build_game.py --profile thea1200_pl / thea1200_en` compiles the main executable and WHDLoad slave, generating `.lha` and `.zip` packages.
- **Start Menu:** `1` (**PIONEER**), `2` (**GUARDIAN**), `3` (**ENGINEER**) or left-click with the mouse; `4` — Load saved colony (`data/colony.sav`).
- **360° Flight & Dialogues:** **Mouse** / **Arrow Keys** / **Joystick** (360° turn, wing bank & altitude), **Space / Fire** (beam / boost), **`1`–`3` / LMB** (dialogue choices), **`E`** (AGA 24-bit mood lighting test), **`S`** (save game), **`ESC`** (quit to OS).
