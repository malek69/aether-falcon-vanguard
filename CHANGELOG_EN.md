## [v0.4.0.1] — 2026-12-01 (THEA1200 `-m68040` Combat Engine, 3 Star Systems & Frontier-Style AGA Planetary Horizon)
### Added
- **Unified `-m68040` 3D AGA Core (`game/main.s`, `game/fs2_world.i`, `engine/aura3d_v2.i`):** seamless 3-act 3D intro (*TCS Aether* vs *Kaelen Vane* corsairs), Vanguard Flight Deck, *Cdr. Elena Vance* briefings (`PL` & `EN`), and 50 FPS space dogfights with full Z-buffering (`8190`) and *Z-near guard (`$ffff`)*.
- **3-System Campaign Selector (`[3]` on Flight Deck):** switch active theater between **Solis Prime**, **Kharak-IV**, and **Tartarus** with distinct planetary color ramps.
- **Shaded Parabolic AGA Planetary Horizon (`[P]`) & Support Ship (`[V]`):** *Frontier: Elite II*-inspired curved planet horizon below the flight path plus on-demand *TCS Support* resupply (restores shields, weapon energy, and missiles to 100%).

### Fixed
- **Zero LMB Click Freeze & CIA-A / Paula DMA Stability:** reliable mouse click handling and THEA1200 gamepad input without stalling the display loop or `.MOD` playback.

---

