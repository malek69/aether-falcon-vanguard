## [v0.4.0.1] — 2026-12-01 (THEA1200 `-m68040` Combat Engine, 3 Układy Gwiezdne & Horyzont Planety Frontier AGA)
### Dodano
- **Zunifikowany rdzeń 3D AGA `-m68040` (`game/main.s`, `game/fs2_world.i`, `engine/aura3d_v2.i`):** bezszwowe 3-aktowe intro 3D (*TCS Aether* kontra korsarze *Kaelena Vane'a*), Hala Eskadry Vanguard, odprawy *Kmd. Eleny Vance* (`PL` i `EN`) oraz walka w przestrzeni z pełnym Z-buforem (`8190`) i zabezpieczeniem *Z-near guard (`$ffff`)*.
- **3 układy gwiezdne kampanii z wyborem na pokładzie *TCS Aether* (`[3]`):** przełączanie celu operacji pomiędzy **Solis Prime**, **Kharak-IV** oraz **Tartarus** wraz z dedykowaną paletą atmosfery każdego świata.
- **Cieniowany paraboliczny horyzont planety AGA (`[P]`) i wsparcie techniczne (`[V]`):** renderowanie zakrzywionej tarczy planety w stylu *Frontier: Elite II AGA* na dole pola widzenia oraz wezwanie jednostki wsparcia *TCS Support* uzupełniającej tarcze, energię i rakiety do 100%.

### Naprawiono
- **Eliminacja zawieszeń po kliknięciu LPM i stabilizacja wejścia CIA-A / Paula DMA:** pełna obsługa kliknięć myszy oraz przycisków pada THEA1200 bez blokowania pętli ekranu i przerwań ProTracker `.MOD`.

---

