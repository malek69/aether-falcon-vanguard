# CHANGELOG — AETHER FALCON: VANGUARD

<p align="right"><a href="CHANGELOG.md">Polski</a> | <strong>English</strong> | <a href="README_EN.md">README</a></p>

---

## [v0.4.0.5] — 2026-12-06 (6-Sector Liberation Campaign, [T] Targeting & Faction Fix, Auto-Docking & Jumpgate 3D)
### Added & Fixed
- **6-Sector Liberation Campaign Loop (`game/fs2_world.i`, `game/af_station_nav.i`, `game/fs2_hud.i`):** clearing all hostile ships in a sector permanently marks the star system with an **`OK`** badge on the Jumpgate Computer (`[G]`), resets mission stage across hyperspace jumps, awards **`+300 CR`** (plus **`+150 CR`** per enemy kill), and triggers final victory once **6/6 sectors** are liberated.
- **Strict Enemy Targeting `[T]` & Projectile Collision (`game/fs2_world.i`):** restored allied faction (`team=0`) to wingman *GTVA GTF Hercules*, excluded friendly ships and orbital structures from `[T]` target cycling and player weapon hit detection so fire exclusively damages hostile ships (`team=1`).
- **Proximity Auto-Docking & Jumpgate Entry (`game/fs2_world.i`, `game/af_station_nav.i`):** flying close to the **3D Coriolis Orbital Station** or **3D Jumpgate** automatically opens the terminal (manual **`[D]`** / **`[G]`** keys with 360° guidance also remain active), while the Jumpgate structure stays stationary in orbit.
- **Coriolis Orbital Hangar Terminal (`game/af_station_nav.i`):** interactive 3D hangar console with shield repairs, `1T` cargo trading across systems, **Plasma Cannons Mk.II** & **Shield Generator Mk.II** upgrades, and mercenary contracts (`+450 CR`).
- **1:1 Direct Mouse Aim & Combat Tuning (`game/fs2_flight.i`, `game/fs2_world.i`):** responsive 1:1 mouse aiming without drift after stopping the mouse, `33%` initial cruise throttle, and a tightened aim cone requiring on-hull targeting.

---

## [v0.4.0.4] — 2026-12-06 (Unified 3D Hall & Briefing Visuals, Seamless 360° Sky & Combat Balance)
### Added & Fixed
- **Unified Pre-Mission Visuals (`game/fs2_prologue.i`):** replaced the static 2D hall background with a live orbiting 3D *TCS Aether* cruiser and added opaque dark HUD panels behind briefing text.
- **Seamless 360° Skybox & Audio (`game/fs2_world.i`, `assets/mod_*.mod`):** replaced bitwise sky wrap with full `320 px` modulo division and isolated `.MOD` playback on `AUD0–AUD2` so `AUD3` SFX never interrupt music.
- **Balanced Dogfight Turn Rate & Orbital Structures (`game/fs2_flight.i`, `game/fs2_world.i`):** smooth 360° space flight and preservation of Coriolis Station & Jumpgate 3D slots during sector setup.

---

## [v0.4.0.2] — 2026-12-01 (3D Jump Gate with Plasma Ring & Hyperspace Jump Computer [G] — 6 Star Systems)
### Added
- **16-Vertex 3D Jump Gate (`game/fs2_models.i`, `game/fs2_world.i`):** octagonal titanium-and-gold orbital ring with an energy portal and hyperspace jump tunnel sequence.
- **Hyperspace Jump Computer (`[G]`):** full-screen navigation console enabling direct jumps across **6 star systems** with dynamic sector encounters.
