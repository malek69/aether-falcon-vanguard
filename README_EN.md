![AETHER FALCON: VANGUARD](docs/logo_vanguard_v3.png)

[Polski](README.md) | **English** | [Changelog](CHANGELOG_EN.md) | [Archive v0.1.x](docs/archive/)

# AETHER FALCON: VANGUARD — v0.3.2.0

Dedicated **MC68040** Assembly 3D Engine for **THEA1200 / Amiga 1200 AGA** (PAL 320x256, 256 Colors).

## Downloads (THEA1200)

| Edition | WHDLoad (.LHA) | Emulator (.ZIP) |
| :--- | :--- | :--- |
| **THEA1200 English** | [AetherFalcon_AGA_THEA1200_EN.lha](docs/AetherFalcon_AGA_THEA1200_EN.lha) | [AetherFalcon_AGA_THEA1200_EN_FSUAE.zip](docs/AetherFalcon_AGA_THEA1200_EN_FSUAE.zip) |
| **THEA1200 Polski** | [AetherFalcon_AGA_THEA1200_PL.lha](docs/AetherFalcon_AGA_THEA1200_PL.lha) | [AetherFalcon_AGA_THEA1200_PL_FSUAE.zip](docs/AetherFalcon_AGA_THEA1200_PL_FSUAE.zip) |

## Gallery v0.3.2.0

| 1. Solis Prime Vector Intro | 2. 3D Prologue — Coriolis Station | 3. FPP Cockpit & 3D Station |
| :---: | :---: | :---: |
| ![Intro](docs/screenshots/v0320_01.png) | ![Prologue](docs/screenshots/v0320_02.png) | ![Cockpit](docs/screenshots/v0320_03.png) |

| 4. Vector IPC Cutscene | 5. Planetary Flight — Solis Prime |
| :---: | :---: |
| ![IPC](docs/screenshots/v0320_04.png) | ![Planet](docs/screenshots/v0320_05.png) |

## Key Features
- **AGA 3D Engine (MC68040):** 360° Voxel Space terrain, 32-level multi-ramp color Gouraud/EnvMap 3D meshes, 16-bit Z-Buffer, and 32-bit C2P.
- **6 Star Systems:** Solis Prime, Kharak-IV, Vespers Belt, Glacies-9, Aether-Ocean, and Tartarus with Jump Gate (`[G]`) and seamless Planet toggle (`[P]`).
- **Spaceport (`[T]`):** 8-commodity market, Mission Board (Courier, Bounty Hunter, Smuggling*), ship upgrades (`Mk-1` -> `Mk-4`), and disk save (`data/colony.sav`).

## Controls
- **3D Flight:** `W A S D` / Arrows / Mouse / Pad, `E/Q/Z/C` (throttle), `X` (hover), `Space/Alt` (afterburner), `F/LMB` (lasers).
- **Navigation & System:** `T` (dock at station), `G` (Jump Gate), `P` (orbit/planet), `J` (logbook), `M` (AGA tint), `F5` (save), `ESC` (exit).

## Building & Running (FS-UAE)

    python3 tools/build_game.py
    fs-uae --amiga_model=A1200 --cpu=68040 --fast_memory=8192 --chip_memory=2048 --jit_compiler=1 --video_standard=PAL
