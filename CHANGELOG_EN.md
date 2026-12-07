# CHANGELOG — AETHER FALCON: VANGUARD

<p align="right"><a href="CHANGELOG.md">Polski</a> | <strong>English</strong> | <a href="README_EN.md">README</a></p>

---

## [v0.4.0.5] — 2026-12-07 (6-Sector Campaign, Upgraded 3D Meshes, On-Hull Aiming & Terminals)
### Added & Fixed
- **6-Sector Liberation Campaign & Victory Screen (`game/fs2_world.i`, `game/main.s`):** clearing a sector marks it with **`OK`** on the Jumpgate Computer (`[G]`), awards **`+300 CR`** plus **`+150 CR`** per kill, and triggers the final victory screen once **6/6 sectors** are liberated.
- **Upgraded 3D Ship & Jumpgate Meshes (`game/fs2_models.i`):** 40-vertex 3D Jumpgate with 4 emitter pylons and sealed multi-part 3D hulls for fighters (*GTF Hercules*, *SF Vane / Mara*) and capital ships (*GTC Fenris*, *TCS Aether*).
- **On-Hull Aiming & Faction Fixes (`game/fs2_world.i`):** restored allied faction to wingman ships, tightened laser convergence to target silhouette (`rz/16`), and anchored the 3D Jumpgate and Coriolis Station in orbit.
- **Coriolis `[D]` & Jumpgate `[G]` Terminals (`game/af_station_nav.i`, `game/fs2_world.i`):** silenced looping `AUD3` laser SFX inside station menus and added post-launch docking cooldown.

---

## [v0.4.0.4] — 2026-12-06 (Unified 3D Hall & Briefing Visuals, Seamless 360° Sky & Combat Balance)
### Added & Fixed
- **Unified Pre-Mission Visuals (`game/fs2_prologue.i`):** orbiting 3D *TCS Aether* cruiser in the Squadron Hall and dark HUD panels behind briefing text.
- **Seamless 360° Skybox & Audio (`game/fs2_world.i`, `assets/mod_*.mod`):** full `320 px` modulo sky wrap and isolated `.MOD` playback on `AUD0–AUD2` with `AUD3` dedicated to SFX.

---

## [v0.4.0.2] — 2026-12-01 (3D Jump Gate & Hyperspace Jump Computer [G] — 6 Star Systems)
### Added
- **3D Jump Gate & Jump Computer (`[G]`):** full-screen navigation console enabling jumps across **6 star systems**.
