<p align="center"><img src="docs/logo_vanguard_v3.png" alt="AETHER FALCON: VANGUARD"></p>

<p align="right"><strong>Polski</strong> | <a href="README_EN.md">English</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="archive_proto/">Archiwum v0.3.x</a></p>

<div align="center">
  <h1>AETHER FALCON: VANGUARD — v0.4.0.5</h1>
  <p><strong>Kosmiczny symulator bojowy 3D w asemblerze MC68040 dla THEA1200 / Amiga 1200 AGA (320×256, 256 kolorów)</strong></p>
</div>

---

## Pobieranie (`v0.4.0.5` — THEA1200)

| Profil (`--profile`) | Platforma docelowa | Paczki do pobrania |
| :--- | :--- | :--- |
| **THEA1200 Polski (`--profile thea1200_pl`)** | Konsola **THEA1200**, **Amiberry**, **FS-UAE** — pełna polska wersja (`320×256` AGA, 256 kolorów, `-m68040`) | [.LHA (WHDLoad)](https://github.com/malek69/aether-falcon-vanguard/raw/main/docs/AetherFalcon_AGA_THEA1200_PL.lha) · [.ZIP (FS-UAE / WinUAE)](https://github.com/malek69/aether-falcon-vanguard/raw/main/docs/AetherFalcon_AGA_THEA1200_PL_FSUAE.zip) |
| **THEA1200 English (`--profile thea1200_en`)** | **THEA1200**, **Amiberry**, **FS-UAE** — English edition (`320×256` AGA, 256 colors, `-m68040`) | [.LHA (WHDLoad)](https://github.com/malek69/aether-falcon-vanguard/raw/main/docs/AetherFalcon_AGA_THEA1200_EN.lha) · [.ZIP (FS-UAE / WinUAE)](https://github.com/malek69/aether-falcon-vanguard/raw/main/docs/AetherFalcon_AGA_THEA1200_EN_FSUAE.zip) |

---

## Zalecana konfiguracja w menu THEA1200

Projekt jest rozwijany **wyłącznie pod architekturę THEA1200 (`MC68040 + Fast RAM + AGA`, pełny PAL `320×256`, 256 kolorów)**. Aby uzyskać pełną płynność 50 FPS w walkach 3D, ustaw w menu tytułu na konsoli **THEA1200** (lub w emulatorze):

| Parametr w menu THEA1200 | Zalecane ustawienie | Korzyść w grze 3D AGA |
| :--- | :--- | :--- |
| **Taktowanie procesora (CPU)** | **Maksymalne / Turbo (`MC68040` / Max)** | Płynne 50 FPS w walkach 3D z wieloma myśliwcami i okrętami liniowymi |
| **Pamięć Fast RAM** | **8 MB – 16 MB+** | Pełny **Preload** paczki WHDLoad do szybkiego RAM-u bez doczytywania |
| **Tryb obrazu** | **PAL `320×256` (256 kolorów AGA)** | Natywna rozdzielczość 32-bitowego potoku C2P i cieniowanego horyzontu planety |

---

## Co nowego w generacji `v0.4.0.5`

- **Spójna oprawa 3D prologu, Hali Eskadry i odpraw (`game/fs2_prologue.i`):** żywy widok krążownika *TCS Aether* 3D na orbicie w Hali Eskadry oraz jednolite, czarno-cyjanowe panele HUD bez przebijającego tła.
- **Bezszwowe tło 360° i ciągła muzyka `.MOD` (`game/fs2_world.i`, `assets/mod_*.mod`):** pełne dzielenie modulo `320 px` eliminujące przeskoki nieba oraz izolacja kanałów `AUD0–AUD2` dla muzyki i `AUD3` dla SFX.
- **Zbalansowane sterowanie 360° i AI walki kołowej (`game/fs2_flight.i`, `game/fs2_world.i`):** dwukrotnie szybszy zwrot myśliwca myszą (`2.5 s / 360°`), szerszy dystans nawrotu wrogich eskadr oraz pełna widoczność Stacji Coriolis 3D i Bramy Skokowej od startu misji.

- **Zunifikowany silnik 3D AGA `-m68040` (`game/main.s`, `engine/aura3d_v2.i`):**
  - 3-aktowe intro filmowe w pełnym 3D (*Rok 2384 — krążownik **TCS Aether** z 40 000 kolonistów kontra piraci **Kaelena Vane'a***).
  - Interaktywna **Hala Eskadry Vanguard** na pokładzie *TCS Aether* oraz ekran odpraw **Kmd. Eleny Vance** (osobne wersje językowe `PL` i `EN`).
  - Pełny 16-bitowy **Z-Buffer (`8190`)**, zabezpieczenie przed przycinaniem z bliska (*Z-near guard `$ffff`*), 32-bitowy konwerter **C2P 68040** oraz muzyka ProTracker `.MOD` + efekty SFX na układzie Paula.
- **Wielokolorowe tekstury 64×64 z iluminatorami (`game/fs2_texgen.i`, `archive_proto/data/exo_textures.bin`):**
  - 4 banki tekstur 64×64 nałożone na zamknięte bryły 3D statków: tytanowy pancerz z iluminatorami (*TCS Aether*), złote ogniwa solarne (*Vanguard Mk-II*), czerwone osłony termiczne (*Korsarze Vane'a*) oraz turkusowe pierścienie plazmowe.
- **3 układy gwiezdne kampanii z wyborem na pokładzie *TCS Aether* (`[3]`):**
  - **1. Solis Prime** (błękitno-turkusowa planeta oceaniczna — obrona orbity *TCS Aether*),
  - **2. Kharak-IV** (pustynno-bursztynowy świat — oblężenie Bramy Skokowej),
  - **3. Tartarus** (wulkaniczno-karmazynowy układ — starcie z okrętem flagowym *Kaelena Vane'a*).
- **Cieniowany paraboliczny horyzont planety AGA (`[P]`) i wsparcie techniczne (`[V]`):**
  - Zakrzywiona tarcza planety na dole pola widzenia w stylu *Frontier: Elite II AGA* reagująca na pochylenie dziobu i kolor wybranego układu.
  - Wezwanie jednostki wsparcia *TCS Support* (`[V]`) odnawiającej w locie tarcze, energię działek oraz zapas rakiet do 100%.

---


## Galeria `v0.4.0.5` (Autorskie Modele 3D AGA, Stacja Coriolis & Brama Skokowa)

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/v0405_shot1.png" width="420"><br><b>1. Hala Eskadry 3D — <i>TCS Aether</i></b></td>
    <td align="center"><img src="docs/screenshots/v0405_shot2.png" width="420"><br><b>2. Odprawa Misji &amp; HUD</b></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/v0405_shot3.png" width="420"><br><b>3. Walka Kołowa 3D — Myśliwiec <i>SF Vane</i></b></td>
    <td align="center"><img src="docs/screenshots/v0405_shot4.png" width="420"><br><b>4. Brama Skokowa 3D &amp; Komputer Skoków <code>[G]</code></b></td>
  </tr>
  <tr>
    <td colspan="2" align="center"><img src="docs/screenshots/v0405_shot5.png" width="420"><br><b>5. Starcie z Bliska — Domknięte Bryły 3D AGA</b></td>
  </tr>
</table>

## Sterowanie

### 1. Hala Eskadry *TCS Aether* & Odprawa
| Klawisz / Kontroler | Akcja |
| :--- | :--- |
| **`1`** / **`LPM`** / **`Spacja`** / **`Enter`** | Przejście do odprawy Kmd. Eleny Vance / Start misji |
| **`2`** | Powtórzenie 3-aktowego intra 3D |
| **`3`** | Przełączenie układu docelowego (**Solis Prime** → **Kharak-IV** → **Tartarus**) |
| **`4` / `5`** | Wybór profesji (**Pionier / Strażnik / Inżynier**) / Losowanie sektora `SEED` |
| **`S` / `L`** | Zapis stanu kampanii na dysk / Wczytanie zapisu (`assets/vanguard.sav`) |
| **`Esc`** | Wyjście z gry do systemu AmigaOS / WHDLoad |

### 2. Kokpit bojowy 3D
| Klawisz / Kontroler | Akcja |
| :--- | :--- |
| **Mysz / Klawisze kursora / Joystick** | Sterowanie lotem (pochylenie i zwrot myśliwca) |
| **`LPM`** / **`F`** / **Fire** | Ogień ciągły z działek laserowych *Pulse Mk-II* |
| **`R`** / **PPM** | Odpalenie rakiety kierowanej |
| **`E`** | Automatyczne namierzenie najbliższego wrogiego myśliwca |
| **`T`** | Ręczne przełączanie celu na radarze 3D |
| **`D`** | Dokowanie w Stacji Orbitalnej Coriolis (serwis i ulepszenia) |
| **`G`** | Komputer Skoków Nadprzestrzennych — wybór 6 układów + przerywnik wektorowy |
| **`P`** | Włączenie / wyłączenie cieniowanego horyzontu planety AGA (*Frontier style*) |
| **`V`** | Wezwanie wsparcia *TCS Support* (tarcze, energia broni i rakiety = 100%) |
| **`+` / `-`** (klawiatura numeryczna) | Regulacja przepustnicy ciągu (`THR`) |

---

## Autorskie Silniki (`MC68040` / AGA)

Gra napędzana jest dwoma autorskimi silnikami napisanymi w czystym asemblerze **MC68040**:

<table>
  <tr>
    <td align="center" width="50%"><a href="https://github.com"><img src="docs/logo_aura3d.png" width="320" alt="AURA-3D AGA Engine"></a><br><b><a href="https://github.com">AURA-3D AGA Engine</a></b> (<code>v1.16.1</code>)<br>Teksturowane bryły 3D, 16-bitowy Z-Buffer (<code>8190</code>), <em>Z-near guard</em> oraz 32-bitowy C2P 68040.</td>
    <td align="center" width="50%"><a href="https://github.com"><img src="docs/logo_vector.png" width="320" alt="Amiga 1200 Vector Engine"></a><br><b><a href="https://github.com">Amiga 1200 Vector Engine</a></b> (<code>v1.2.0</code>)<br>Odtwarzacz przerywników wektorowych N-gon <code>AFSC</code> oraz narrator kinowy z pasami <em>letterbox</em>.</td>
  </tr>
</table>

## Architektura projektu i kompilacja

| Katalog / Plik | Rola w projekcie |
| :--- | :--- |
| `game/main.s` | Główna pętla 50 FPS, inicjalizacja AGA/Paula, kamera 3D i obsługa stanów gry |
| `game/fs2_prologue.i`, `fs2_story_data.i` | 3-aktowe intro 3D, Hala Eskadry *TCS Aether* (wybór 3 układów) oraz odprawy *Kmd. Eleny Vance* |
| `game/fs2_world.i`, `fs2_flight.i` | Fizyka lotu 3D, AI myśliwców i krążowników, lasery/rakiety, łuk planety `[P]` oraz wsparcie `[V]` |
| `game/fs2_hud.i`, `fs2_texgen.i`, `fs2_models.i` | Kokpit 3D FPP z radarem i celownikiem wyprzedzenia, tekstury 64×64 z iluminatorami oraz modele 3D |
| `engine/aura3d_v2.i`, `c2p_chunky.i`, `gfx_engine.i` | Rdzeń renderowania 3D z Z-buforem `8190`, *Z-near guard `$ffff`*, 32-bitowym C2P 68040 i Copperem AGA |
| `tools/build_release.py` | Budowanie paczek `.LHA` (WHDLoad) oraz `_FSUAE.zip` (`--profile thea1200_pl` / `thea1200_en`) |
| `archive_proto/` & gałąź `v0.3-privateer` | Zachowane archiwum wcześniejszych prototypów (`v0.2.x` – `v0.3.2.0` z terenem wokselowym i handlem) |

### Budowanie ze źródeł (Linux / macOS + `vasmm68k_mot` + `lha`)
- Polska wersja THEA1200: `python3 tools/build_release.py --profile thea1200_pl`
- Angielska wersja THEA1200: `python3 tools/build_release.py --profile thea1200_en`

## Galeria v0.4.0.5 (Autorskie Modele 3D AGA, Stacja Coriolis & Brama Skokowa)

| 1. Hala Eskadry 3D — *TCS Aether* | 2. Odprawa Misji & HUD |
| :---: | :---: |
| ![Hala Eskadry 3D](docs/screenshots/v0405_shot1.png) | ![Odprawa Misji](docs/screenshots/v0405_shot2.png) |

| 3. Walka Kołowa 3D — *SF Vane* | 4. Brama Skokowa 3D & Komputer `[G]` | 5. Terminal Portu Coriolis `[D]` |
| :---: | :---: | :---: |
| ![Walka Kołowa 3D](docs/screenshots/v0405_shot3.png) | ![Brama Skokowa 3D](docs/screenshots/v0405_shot4.png) | ![Terminal Coriolis](docs/screenshots/v0405_shot5.png) |
