<p align="center"><img src="docs/logo_vanguard_v3.png" alt="AETHER FALCON: VANGUARD"></p>

<p align="right"><a href="README.md">Polski</a> | <strong>English</strong> | <a href="CHANGELOG_EN.md">Changelog</a> | <a href="archive_proto/">Archive v0.3.x</a></p>

<div align="center">
  <h1>AETHER FALCON: VANGUARD — v0.4.0.5</h1>
  <p><strong>MC68040 Assembly 3D Space Combat Simulator for THEA1200 / Amiga 1200 AGA (320×256, 256 Colors)</strong></p>
</div>

---

## Downloads (`v0.4.0.5` — THEA1200)

| Build Profile (`--profile`) | Target Hardware | Release Packages |
| :--- | :--- | :--- |
| **THEA1200 English (`--profile thea1200_en`)** | **THEA1200**, **Amiberry**, **FS-UAE** — full English edition (`320×256` AGA, 256 colors, `-m68040`) | [.LHA (WHDLoad)](https://github.com/malek69/aether-falcon-vanguard/raw/main/docs/AetherFalcon_AGA_THEA1200_EN.lha) · [.ZIP (FS-UAE / WinUAE)](https://github.com/malek69/aether-falcon-vanguard/raw/main/docs/AetherFalcon_AGA_THEA1200_EN_FSUAE.zip) |
| **THEA1200 Polski (`--profile thea1200_pl`)** | **THEA1200**, **Amiberry**, **FS-UAE** — Polish edition (`320×256` AGA, 256 colors, `-m68040`) | [.LHA (WHDLoad)](https://github.com/malek69/aether-falcon-vanguard/raw/main/docs/AetherFalcon_AGA_THEA1200_PL.lha) · [.ZIP (FS-UAE / WinUAE)](https://github.com/malek69/aether-falcon-vanguard/raw/main/docs/AetherFalcon_AGA_THEA1200_PL_FSUAE.zip) |

---

## Recommended THEA1200 Menu Configuration

This project targets **THEA1200 (`MC68040 + Fast RAM + AGA`, full PAL `320×256`, 256 colors)** exclusively. For locked 50 FPS 3D space combat, configure the title settings on your **THEA1200** (or emulator) as follows:

| THEA1200 Menu Option | Recommended Value | Benefit in 3D AGA Combat |
| :--- | :--- | :--- |
| **CPU Speed / Profile** | **Maximum / Turbo (`MC68040` / Max)** | Smooth 50 FPS during multi-ship 3D dogfights and capital ship engagements |
| **Fast RAM** | **8 MB – 16 MB+** | Enables full WHDLoad **Preload** into fast memory with zero disk stutter |
| **Display Mode** | **PAL `320×256` (256 AGA Colors)** | Native resolution for the 32-bit C2P pipeline and shaded planetary horizon |

---

## What's New in `v0.4.0.5`

- **Unified 3D Intro, Squadron Hall & Briefing Style (`game/fs2_prologue.i`):** live orbiting *TCS Aether* 3D cruiser inside the Squadron Hall and high-contrast dark cyan HUD panels across all pre-mission screens.
- **Seamless 360° Skybox & Glitch-Free `.MOD` Audio (`game/fs2_world.i`, `assets/mod_*.mod`):** true `320 px` modulo sky rotation and strict channel isolation (`AUD0–AUD2` music, `AUD3` SFX).
- **Responsive 360° Turn Rate & Dogfight AI (`game/fs2_flight.i`, `game/fs2_world.i`):** 2× faster mouse turn rate (`2.5 s / 360°`), balanced enemy turn-around radius, and active Coriolis Station & Jumpgate 3D on mission start.

- **Unified `-m68040` 3D AGA Engine (`game/main.s`, `engine/aura3d_v2.i`):**
  - Full 3-act 3D cinematic intro (*Year 2384 — **TCS Aether** carrying 40,000 souls under attack by **Kaelen Vane** corsairs*).
  - Interactive **Vanguard Flight Deck** aboard *TCS Aether* and **Cdr. Elena Vance** briefings (dedicated `EN` & `PL` builds).
  - Full 16-bit **Z-Buffer (`8190`)**, *Z-near guard (`$ffff`)* clipping protection, 32-bit **68040 C2P**, ProTracker `.MOD` soundtrack, and Paula DMA sound effects.
- **Multi-Color 64×64 Windowed Hull Textures (`game/fs2_texgen.i`, `archive_proto/data/exo_textures.bin`):**
  - 4 texture banks mapped onto closed 3D ship meshes: titanium hull plating with illuminated windows (*TCS Aether*), gold solar arrays (*Vanguard Mk-II*), red thermal armor (*Vane Corsairs*), and cyan plasma rings.
- **3-System Campaign Selector on *TCS Aether* (`[3]`):**
  - **1. Solis Prime** (blue-cyan ocean world — defending *TCS Aether* in orbit),
  - **2. Kharak-IV** (amber desert world — breaking the Jump Gate blockade),
  - **3. Tartarus** (crimson volcanic system — final showdown with *Kaelen Vane's* flagship).
- **Shaded Parabolic AGA Planetary Horizon (`[P]`) & Support Ship (`[V]`):**
  - *Frontier: Elite II*-inspired curved planet horizon below the flight path reacting to ship pitch and active star system palette.
  - On-demand *TCS Support* resupply (`[V]`) restoring shields, weapon energy, and missiles to 100%.

---


## Gallery `v0.4.0.5` (Custom 3D AGA Meshes, Coriolis Station & Jumpgate)

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/v0405_shot1.png" width="420"><br><b>1. 3D Squadron Hall — <i>TCS Aether</i></b></td>
    <td align="center"><img src="docs/screenshots/v0405_shot2.png" width="420"><br><b>2. Mission Briefing &amp; HUD</b></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/v0405_shot3.png" width="420"><br><b>3. 3D Dogfight — <i>SF Vane</i> Fighter</b></td>
    <td align="center"><img src="docs/screenshots/v0405_shot4.png" width="420"><br><b>4. 3D Jumpgate &amp; Jump Computer <code>[G]</code></b></td>
  </tr>
  <tr>
    <td colspan="2" align="center"><img src="docs/screenshots/v0405_shot5.png" width="420"><br><b>5. Close-Range Combat — Sealed 3D AGA Meshes</b></td>
  </tr>
</table>

## Controls

### 1. *TCS Aether* Flight Deck & Briefings
| Key / Input | Action |
| :--- | :--- |
| **`1`** / **`LMB`** / **`Space`** / **`Enter`** | Proceed to Cdr. Elena Vance's briefing / Launch fighter |
| **`2`** | Replay the 3-act 3D cinematic intro |
| **`3`** | Switch target star system (**Solis Prime** → **Kharak-IV** → **Tartarus**) |
| **`4` / `5`** | Select pilot class (**Pioneer / Guardian / Engineer**) / Random `SEED` sector |
| **`S` / `L`** | Save campaign progress to disk / Load savegame (`assets/vanguard.sav`) |
| **`Esc`** | Exit cleanly back to AmigaOS / WHDLoad |

### 2. 3D Combat Cockpit
| Key / Input | Action |
| :--- | :--- |
| **Mouse / Arrow Keys / Joystick** | Pitch and yaw flight control |
| **`LMB`** / **`F`** / **Fire** | Fire *Pulse Mk-II* laser cannons |
| **`R`** / **RMB** | Launch guided missile |
| **`E`** | Auto-target nearest hostile fighter |
| **`T`** | Cycle through all ships on the 3D radar |
| **`D`** | Dock at Coriolis Orbital Station (service & upgrades) |
| **`G`** | Hyperspace Jump Computer — select from 6 star systems + vector cutscene |
| **`P`** | Toggle *Frontier*-style shaded AGA planetary horizon |
| **`V`** | Call *TCS Support* (restores shields, weapon energy & missiles to 100%) |
| **`+` / `-`** (Numpad) | Adjust engine throttle (`THR`) |

---

## Custom Engines (`MC68040` / AGA)

Powered by two custom pure **MC68040** assembly engines:

<table>
  <tr>
    <td align="center" width="50%"><a href="https://github.com"><img src="docs/logo_aura3d.png" width="320" alt="AURA-3D AGA Engine"></a><br><b><a href="https://github.com">AURA-3D AGA Engine</a></b> (<code>v1.16.1</code>)<br>Textured 3D meshes, 16-bit Z-Buffer (<code>8190</code>), <em>Z-near guard</em>, and 32-bit 68040 C2P.</td>
    <td align="center" width="50%"><a href="https://github.com"><img src="docs/logo_vector.png" width="320" alt="Amiga 1200 Vector Engine"></a><br><b><a href="https://github.com">Amiga 1200 Vector Engine</a></b> (<code>v1.2.0</code>)<br>N-gon vector cutscene player (<code>AFSC</code>) with letterbox framing and narrator captions.</td>
  </tr>
</table>

## Project Architecture & Building

| Directory / File | Purpose |
| :--- | :--- |
| `game/main.s` | Main 50 FPS loop, AGA/Paula hardware takeover, 3D camera, and game state machine |
| `game/fs2_prologue.i`, `fs2_story_data.i` | 3-act 3D intro, *TCS Aether* Flight Deck (3-system selector), and *Cdr. Vance* briefings |
| `game/fs2_world.i`, `fs2_flight.i` | 3D flight physics, fighter/cruiser AI, lasers/missiles, planetary arc `[P]`, and support `[V]` |
| `game/fs2_hud.i`, `fs2_texgen.i`, `fs2_models.i` | FPP 3D cockpit with radar & lead indicator, 64×64 windowed textures, and closed 3D meshes |
| `engine/aura3d_v2.i`, `c2p_chunky.i`, `gfx_engine.i` | 3D rasterizer with `8190` Z-buffer, *Z-near guard `$ffff`*, 32-bit 68040 C2P, and AGA Copper |
| `tools/build_release.py` | Builds WHDLoad `.LHA` and `_FSUAE.zip` releases (`--profile thea1200_en` / `thea1200_pl`) |
| `archive_proto/` & branch `v0.3-privateer` | Preserved archive of earlier `v0.2.x` – `v0.3.2.0` voxel terrain & trading prototypes |

### Building from Source (Linux / macOS + `vasmm68k_mot` + `lha`)
- English THEA1200 release: `python3 tools/build_release.py --profile thea1200_en`
- Polish THEA1200 release: `python3 tools/build_release.py --profile thea1200_pl`

## Gallery v0.4.0.5 (Custom 3D AGA Meshes, Coriolis Station & Jumpgate)

| 1. 3D Squadron Hall — *TCS Aether* | 2. Mission Briefing & HUD |
| :---: | :---: |
| ![3D Squadron Hall](docs/screenshots/v0405_shot1.png) | ![Mission Briefing](docs/screenshots/v0405_shot2.png) |

| 3. 3D Dogfight — *SF Vane* | 4. 3D Jumpgate & Computer `[G]` | 5. Coriolis Hangar Terminal `[D]` |
| :---: | :---: | :---: |
| ![3D Dogfight](docs/screenshots/v0405_shot3.png) | ![3D Jumpgate](docs/screenshots/v0405_shot4.png) | ![Coriolis Terminal](docs/screenshots/v0405_shot5.png) |
