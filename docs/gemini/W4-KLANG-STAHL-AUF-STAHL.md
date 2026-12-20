# W4: Klang Stahl auf Stahl & Schildblock (Kandidatenliste, kein Download)

**Stand:** 20.12.2026, 16:58 (Berliner Zeit) · **Status:** Kandidatenliste bereit für Chef-Auswahl (**nichts heruntergeladen**).
**Regel:** Nur CC0 1.0 (gemeinfrei, kommerzielle Nutzung ohne Namensnennung, vgl. `tools/klang/QUELLEN.md` und `CLAUDE.md`).

---

## 1. Waffenparade (Stahl auf Stahl – 3 Kandidaten + 1 Reserve)

Zuerst geprüft in `tools/klang/QUELLEN.md` (bereits lizenzgeprüft): `rubberduck` *100 CC0 metal and wood SFX* (`metal_hit_*`, `blade_01–03`) und `Kenney` *Impact Sounds* (`impactMetal_*`) liefern trockene Metall-Grundschläge, aber keinen langen, schneidenden Klingen-auf-Klingen-Nachhall. Dafür 3 gezielte echte CC0-Schwertparade-Kandidaten von Freesound:

| Nr. | Titel | Urheber | Lizenz | Link | Länge |
|---|---|---|---|---|---|
| **P1** | *Swords Clash - High Quality #1* | Christopherderp | CC0 1.0 *(auf Freesound vor Download gegenprüfen)* | https://freesound.org/s/365511/ | vor Download nicht ausgelesen |
| **P2** | *Metal_Sword_Parry_Impact_Hit_4* | chungkury | CC0 1.0 *(vor Download gegenprüfen)* | https://freesound.org/s/759473/ | vor Download nicht ausgelesen |
| **P3** | *Sword_Clash (38).wav* | JohnBuhr | CC0 1.0 *(vor Download gegenprüfen)* | https://freesound.org/s/325492/ | vor Download nicht ausgelesen |
| *(Reserve)* | *Sword Clash* | loudernoises | CC0 1.0 *(vor Download gegenprüfen)* | https://freesound.org/s/336423/ | vor Download nicht ausgelesen |

---

## 2. Schildblock (Holz/Eisen – Bestand + 3 Quellen aus `tools/klang/QUELLEN.md`)

**Bestand im Repo (bereits vorhanden & gemessen via Python `wave`):**
- `godot/daten/klang/sfx/block_1.wav` (**0,50 s**), `block_2.wav` (**0,50 s**), `block_3.wav` (**0,45 s**) – inkl. Raumhall-Fassungen (`cave`, `hall`, `room`, `tavern`). Sie werden heute bei regulären Schildblocks nur noch nicht abgespielt (`klang.gd:569-570` spielt `miss`).

Falls zusätzlich oder als Schicht/Ersatz für Holz- vs. Metallschild neue Varianten gebaut werden sollen – 3 bereits in `tools/klang/QUELLEN.md` lizenzgeprüfte CC0-Pakete:

| Nr. | Titel / Aufnahmen | Urheber | Lizenz | Link | Länge |
|---|---|---|---|---|---|
| **S1** | *100 CC0 metal and wood SFX* (`wood_hit_01..09` + `metal_hit_02`) | rubberduck | CC0 1.0 *(geprüft in `QUELLEN.md:14, 18`)* | https://opengameart.org/content/100-cc0-metal-and-wood-sfx | Einzel-Hits im Paket (Rohpaket nicht heruntergeladen) |
| **S2** | *Impact Sounds* (`impactWood_heavy_000..004`, `impactMetal_heavy_000..004`) | Kenney | CC0 1.0 *(geprüft in `QUELLEN.md:9, 19`)* | https://kenney.nl/assets/impact-sounds | Einzel-Hits im Paket (Rohpaket nicht heruntergeladen) |
| **S3** | *75 CC0 breaking, falling, hit sfx* (`bfh1_wood_*`, `bfh1_metal_*`) | rubberduck | CC0 1.0 *(geprüft in `QUELLEN.md:23`)* | https://opengameart.org/content/75-cc0-breaking-falling-hit-sfx | Einzel-Hits im Paket (Rohpaket nicht heruntergeladen) |

## Was nicht geprüft ist
- Hörprobe und exakte Sekundenlänge der Freesound-Kandidaten P1–P3 (da ausdrücklich nichts heruntergeladen wurde). Erst nach Chef-Go laden, auf Lizenz-Stand prüfen, schneiden und mit `tools/klang/raum.py` die 4 Raumfassungen bauen.
