# W4: Klang Stahl auf Stahl & Schildblock (Kandidatenliste, berichtigt, kein Download)

**Stand:** 20.12.2026, 17:11 (Berliner Zeit) · **Status:** Berichtigt nach Gegenprüfung 0d (**nichts heruntergeladen**).
**Hinweis zur Berichtigung:** Die 4 ursprünglich aus einer Websuche übernommenen Freesound-IDs (`365511`, `759473`, `325492`, `336423`) waren fehlerhaft (falsche Aufnahmen/Lizenzen) und wurden vollständig durch die direkt auf Freesound geprüften CC0-Aufnahmen (Prüfung Claude 20.12., 17:06) ersetzt.

---

## 1. Waffenparade (Stahl auf Stahl – 3 geprüfte CC0-Kandidaten)

| Nr. | Titel | Urheber | Lizenz | Link | Länge |
|---|---|---|---|---|---:|
| **P1** | *Swords Clash - High Quality #3* | Christopherderp | CC0 1.0 | https://freesound.org/people/Christopherderp/sounds/364531/ | **2,09 s** |
| **P2** | *Metal_Sword_Parry_Impact_Hit_4* | chungkury | CC0 1.0 | https://freesound.org/people/chungkury/sounds/760636/ | **1,84 s** |
| **P3** | *Swords Clash and Slide 1* | Christopherderp | CC0 1.0 | https://freesound.org/people/Christopherderp/sounds/342392/ | **2,15 s** |

---

## 2. Schildblock (Holz/Eisen – Bestand + 3 Quellen aus `tools/klang/QUELLEN.md`)

**Bestand im Repo (bereits vorhanden & gemessen via Python `wave`):**
- `godot/daten/klang/sfx/block_1.wav` (**0,50 s**), `block_2.wav` (**0,50 s**), `block_3.wav` (**0,45 s**) – inkl. 4 Raumhall-Fassungen (`cave`, `hall`, `room`, `tavern`).
- **Wichtiger Hinweis (0d):** `block` spielt heute bereits beim Druck auf den Ring (`kampfort.gd:2070`), vor dem Aufprall; beim Aufprall spielt `klang.gd:570` `miss`. Beim Einbau beides zusammen regeln, sonst klingt es doppelt.

Falls zusätzlich neue Varianten für Holz- vs. Metallschild gebaut werden sollen – 3 bereits in `tools/klang/QUELLEN.md` lizenzgeprüfte CC0-Pakete:

| Nr. | Titel / Aufnahmen | Urheber | Lizenz | Link | Länge |
|---|---|---|---|---|---|
| **S1** | *100 CC0 metal and wood SFX* (`wood_hit_01..09`, `metal_hit_02`) | rubberduck | CC0 1.0 (`QUELLEN.md:14, 18`) | https://opengameart.org/content/100-cc0-metal-and-wood-sfx | Einzel-Hits im Paket (nicht heruntergeladen) |
| **S2** | *Impact Sounds* (`impactWood_heavy_000..004`, `impactMetal_heavy_000..004`) | Kenney | CC0 1.0 (`QUELLEN.md:9, 19`) | https://kenney.nl/assets/impact-sounds | Einzel-Hits im Paket (nicht heruntergeladen) |
| **S3** | *75 CC0 breaking, falling, hit sfx* (`bfh1_wood_*`, `bfh1_metal_*`) | rubberduck | CC0 1.0 (`QUELLEN.md:23`) | https://opengameart.org/content/75-cc0-breaking-falling-hit-sfx | Einzel-Hits im Paket (nicht heruntergeladen) |

## Was nicht geprüft ist
- Hörprobe der 3 Freesound-Kandidaten P1–P3 (da ausdrücklich nichts heruntergeladen wurde). Erst nach Chef-Go laden, auf den Aufprall zuschneiden und mit `tools/klang/raum.py` die 4 Raumfassungen erzeugen.
