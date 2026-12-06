# CHANGELOG — AETHER FALCON: VANGUARD

<p align="right"><strong>Polski</strong> | <a href="CHANGELOG_EN.md">English</a> | <a href="README.md">README</a></p>

---

## [v0.4.0.5] — 2026-12-06 (Kampania 6 Sektorów, Naprawa Celowania [T] i Frakcji, Automatyczne Dokowanie i Skoki 3D)
### Dodano i poprawiono
- **Pętla kampanii — wyzwolenie 6 układów (`game/fs2_world.i`, `game/af_station_nav.i`, `game/fs2_hud.i`):** oczyszczenie sektora ze wszystkich wrogich jednostek trwale oznacza układ znacznikiem **`OK`** w Komputerze Skoków Bramy Gwiezdnej (`[G]`), resetuje stan misji po każdym skoku, nagradza gracza premią **`+300 CR`** (oraz **`+150 CR`** za każde zestrzelenie) i prowadzi do finałowego zwycięstwa po wyzwoleniu **6/6 sektorów**.
- **Precyzyjne celowanie `[T]` i kolizje pocisków (`game/fs2_world.i`):** przywrócono sojuszniczą frakcję (`team=0`) skrzydłowemu *GTVA GTF Hercules*, wykluczono sojuszników oraz obiekty orbitalne ze skanera celownika `[T]` i kolizji laserów/rakiet gracza, dzięki czemu ogień zawsze trafia wyłącznie we wrogie jednostki (`team=1`).
- **Automatyczne otwieranie terminali po dolocie (`game/fs2_world.i`, `game/af_station_nav.i`):** bliski podlot do **Stacji Orbitalnej Coriolis 3D** lub **Bramy Skokowej 3D** automatycznie otwiera odpowiednią konsolę (działają też skróty **`[D]`** i **`[G]`** z naprowadzaniem 360°), a sama konstrukcja Bramy Skokowej jest nieruchoma w przestrzeni.
- **Terminal Portu Orbitalnego Coriolis (`game/af_station_nav.i`):** interaktywny hangar z obracającym się myśliwcem 3D, naprawą tarcz, giełdą towarów (`1T`), ulepszeniami **Działa Plazmowe Mk.II** oraz **Generator Tarcz Mk.II** i systemem kontraktów najemnika (`+450 CR`).
- **Sterowanie myszą 1:1 i celowanie (`game/fs2_flight.i`, `game/fs2_world.i`):** bezpośrednie, responsywne celowanie myszą bez pływania po zatrzymaniu dłoni, startowa prędkość przelotowa `33%` ciągu oraz zawężony stożek celownika wymagający trafienia w obrys celu.

---

## [v0.4.0.4] — 2026-12-06 (Spójna Oprawa 3D Hali i Odpraw, Płynne Tło 360° & Balans Walki)
### Dodano i poprawiono
- **Spójna oprawa wizualna (`game/fs2_prologue.i`):** zastąpienie statycznego tła Hali Eskadry żywym widokiem krążownika *TCS Aether* 3D na orbicie oraz dodanie czarnych paneli pod oknami odpraw.
- **Płynne niebo 360° i ciągła muzyka `.MOD` (`game/fs2_world.i`, `assets/mod_*.mod`):** usunięcie przeskoku obrotu nieba co 64 px (pełne modulo `320`) oraz przeniesienie wszystkich bloków muzycznych na kanały `AUD0–AUD2` (kanał `AUD3` wyłącznie dla SFX).
- **Zbalansowana walka kołowa i obiekty orbitalne (`game/fs2_flight.i`, `game/fs2_world.i`):** płynny obrót 360° w przestrzeni oraz zachowanie slotów Stacji Coriolis 3D i Bramy Skokowej 3D podczas inicjalizacji sektora.

---

## [v0.4.0.2] — 2026-12-01 (Brama Skokowa 3D z Pierścieniem Plazmowym i Komputer Skoków [G] — 6 Układów)
### Dodano
- **16-wierzchołkowa Brama Skokowa 3D (`game/fs2_models.i`, `game/fs2_world.i`):** ośmiokątna tytanowo-złota konstrukcja orbitalna z energetycznym portalem oraz tunelem skoku nadprzestrzennego.
- **Komputer Skoków (`[G]`):** pełnoekranowa konsola nawigacyjna umożliwiająca bezpośrednie skoki pomiędzy **6 układami gwiezdnymi** z odświeżaniem eskadry przeciwników w każdym sektorze.
