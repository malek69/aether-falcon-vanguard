![AETHER FALCON: VANGUARD](docs/logo_vanguard_v3.png)

**Polski** | [English](README_EN.md) | [Changelog](CHANGELOG.md) | [Archiwum v0.1.x](docs/archive/)

# AETHER FALCON: VANGUARD — v0.3.2.0

Dedykowany silnik 3D w asemblerze **MC68040** dla **THEA1200 / Amiga 1200 AGA** (PAL 320x256, 256 kolorów).

## Pobieranie (THEA1200)

| Wersja | WHDLoad (.LHA) | Emulator (.ZIP) |
| :--- | :--- | :--- |
| **THEA1200 Polski** | [AetherFalcon_AGA_THEA1200_PL.lha](docs/AetherFalcon_AGA_THEA1200_PL.lha) | [AetherFalcon_AGA_THEA1200_PL_FSUAE.zip](docs/AetherFalcon_AGA_THEA1200_PL_FSUAE.zip) |
| **THEA1200 English** | [AetherFalcon_AGA_THEA1200_EN.lha](docs/AetherFalcon_AGA_THEA1200_EN.lha) | [AetherFalcon_AGA_THEA1200_EN_FSUAE.zip](docs/AetherFalcon_AGA_THEA1200_EN_FSUAE.zip) |

## Galeria v0.3.2.0

| 1. Intro wektorowe Solis Prime | 2. Prolog 3D — Stacja Coriolis | 3. Kokpit FPP i Stacja 3D |
| :---: | :---: | :---: |
| ![Intro](docs/screenshots/v0320_01.png) | ![Prolog](docs/screenshots/v0320_02.png) | ![Kokpit](docs/screenshots/v0320_03.png) |

| 4. Przerywnik wektorowy IPC | 5. Lot nad planetą Solis Prime |
| :---: | :---: |
| ![IPC](docs/screenshots/v0320_04.png) | ![Planeta](docs/screenshots/v0320_05.png) |

## Główne cechy
- **Silnik 3D AGA (MC68040):** teren Voxel Space 3D 360°, bryły Gouraud/EnvMap z 32-stopniowym kolorowym cieniowaniem, 16-bitowy Z-Buffer i 32-bitowy C2P.
- **6 układów gwiezdnych:** Solis Prime, Kharak-IV, Vespers Belt, Glacies-9, Aether-Ocean oraz Tartarus z Bramą Skokową (`[G]`) i zejściem na planetę (`[P]`).
- **Port Kosmiczny (`[T]`):** handel 8 towarami, tablica zleceń (Kurier, Łowca Nagród, Przemyt*), rozbudowa statku (`Mk-1` -> `Mk-4`) oraz zapis stanu gry (`data/colony.sav`).

## Sterowanie
- **Lot 3D:** `W A S D` / Strzałki / Mysz / Pad, `E/Q/Z/C` (ciąg), `X` (zawis), `Spacja/Alt` (dopalacz), `F/LMB` (lasery).
- **Nawigacja i system:** `T` (dokuj w stacji), `G` (Brama Skokowa), `P` (orbita/planeta), `J` (dziennik), `M` (nastrój AGA), `F5` (zapis), `ESC` (wyjście).

## Budowanie i uruchomienie (FS-UAE)

    python3 tools/build_game.py
    fs-uae --amiga_model=A1200 --cpu=68040 --fast_memory=8192 --chip_memory=2048 --jit_compiler=1 --video_standard=PAL
