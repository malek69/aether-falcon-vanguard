![AETHER FALCON: VANGUARD](docs/logo_vanguard_v3.png)

**Polski** | [English](README_EN.md) | [Changelog](CHANGELOG.md) | [Archiwum v0.1.x](docs/archive/)

# AETHER FALCON: VANGUARD — v0.3.2.0

Dedykowany silnik 3D w asemblerze **MC68040** dla konsoli **THEA1200 / Amiga 1200 AGA** (PAL 320x256, 256 kolorów). Pełną treść dokumentacji oraz odnośniki do zrzutów ekranu (`v0320_01.png` – `v0320_05.png`) można odnaleźć w plikach źródłowych projektu.

## Architektura Dwusilnikowa i Most IPC

Gra łączy w asemblerze **MC68040** dwa silniki:
- **AURA-3D AGA Engine (`malek69/aura3d-aga-engine` v1.16.0):** teren Voxel Space 3D 360°, bryły Gouraud/EnvMap, Z-Buffer oraz potok C2P.
- **Amiga 1200 Vector Engine (`malek69/amiga1200-vector-engine` v1.2.0):** rasteryzer wielokątów N-gon oraz warstwa narracyjna.
- **Most IPC (`src/engine_ipc.i`):** komunikacja w Fast RAM pozwalająca na przerywniki wektorowe bez zakłócania muzyki ProTracker `.MOD`.

## Uruchomienie (FS-UAE)

    python3 tools/build_game.py
    fs-uae --amiga_model=A1200 --cpu=68040 --fast_memory=8192 --chip_memory=2048 --jit_compiler=1 --video_standard=PAL
