# CHANGELOG — AETHER FALCON: VANGUARD

<p align="right"><strong>Polski</strong> | <a href="CHANGELOG_EN.md">English</a> | <a href="README.md">README</a></p>

---

## [v0.4.0.5] — 2026-12-07 (Kampania 6 Sektorów, Nowe Bryły 3D, Precyzyjne Celowanie & Dokowanie)
### Dodano i poprawiono
- **Kampania 6 sektorów i ekran zwycięstwa (`game/fs2_world.i`, `game/main.s`):** oczyszczenie sektora oznacza układ znacznikiem **`OK`** w Komputerze Skoków (`[G]`), nagradza premią **`+300 CR`** oraz **`+150 CR`** za zestrzelenie, a wyzwolenie **6/6 sektorów** uruchamia finałowy ekran zwycięstwa.
- **Przebudowane modele 3D statków i Bramy Skokowej (`game/fs2_models.i`):** 40-wierzchołkowa Brama Skokowa 3D z 4 pylonami oraz wieloczęściowe, domknięte bryły 3D myśliwców (*GTF Hercules*, *SF Vane / Mara*) i okrętów (*GTC Fenris*, *TCS Aether*).
- **Precyzyjne celowanie w obrys i frakcje (`game/fs2_world.i`):** przywrócono sojuszniczą frakcję skrzydłowemu, zawężono stożek zbieżności działek do obrysu celu (`rz/16`) i zablokowano干dryf Bramy 3D oraz Stacji Coriolis.
- **Terminale Coriolis `[D]` i Bramy `[G]` (`game/af_station_nav.i`, `game/fs2_world.i`):** dodano wyciszenie kanału SFX `AUD3` podczas zakupów w hangarze oraz opóźnienie ponownego dokowania po starcie.

---

## [v0.4.0.4] — 2026-12-06 (Spójna Oprawa 3D Hali i Odpraw, Płynne Tło 360° & Balans Walki)
### Dodano i poprawiono
- **Spójna oprawa wizualna (`game/fs2_prologue.i`):** widok krążownika *TCS Aether* 3D na orbicie w Hali Eskadry oraz czarno-cyjanowe panele HUD pod oknami odpraw.
- **Płynne niebo 360° i ciągła muzyka `.MOD` (`game/fs2_world.i`, `assets/mod_*.mod`):** pełne dzielenie modulo `320 px` oraz izolacja kanałów `AUD0–AUD2` dla muzyki i `AUD3` dla SFX.

---

## [v0.4.0.2] — 2026-12-01 (Brama Skokowa 3D i Komputer Skoków [G] — 6 Układów)
### Dodano
- **Brama Skokowa 3D i Komputer Skoków (`[G]`):** pełnoekranowa konsola nawigacyjna umożliwiająca bezpośrednie skoki pomiędzy **6 układami gwiezdnymi**.
