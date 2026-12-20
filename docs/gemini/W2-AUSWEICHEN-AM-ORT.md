# W2: Ausweichen am Ort (Messung & UAL-Suche)

**Stand:** 20.12.2026, 16:51 (Berliner Zeit) · **Film (Top 3):** `C:\Bornim\probe_kampf\w2\w2_ausweichen_top3.mp4` (5,67 s, 30 fps, 960×540, `tusche_licht.gdshader`, seitlich auf Hüfthöhe, Klinge & Füße im Bild) · **Status:** Bereit zur Sichtung (nicht abgenommen).

## Messweg
- **Skript:** `C:\Bornim\probe_kampf\w2\w2_build_and_measure.py` (Blender 5.2.3, 30 fps) auf `UAL1.glb`.
- **Durchsuchter Bestand:** `kampf-bewegungen.glb` (`Ausweichen`, `Pro_Dodge_Left/Right`), `bewegungen_2h` (`DodgeBackwards/Forward2HandMelee` via `biped_flicken()`/`zauber385`-Transfer), sowie `UAL1.glb` (120 Actions) und `UAL2.glb` (134 Actions) nach Stichwörtern (`dodge`, `evade`, `roll`, `duck`, `crouch`, `sidestep`, `strafe`, `dash`, `hop`, `lean`).
- **Messung (`C:\Bornim\probe_kampf\w2\w2_messung.json`):** Weltkoordinaten von `pelvis` und `Head` gegen Bild 1 (X = seitlich, +Y = rückwärts); Rückkehr = `pelvis`-Abstand Ende zu Bild 1 `<= 0,05 m`.

## Messtabelle (relevante Ausweich-Kandidaten)

| Bewegung | Quelle | Länge | Becken Seite / Hinten (m) | Kopf Seite / Hinten (m) | Endversatz (m) | Rückkehr? |
|---|---|---:|---:|---:|---:|---|
| **`P2_DodgeBackwards`** | 2H-Satz | 1,33 s (41 B.) | **0,056 / 0,204** | **0,111 / 0,270** | **0,000** | **ja** |
| **`Pro_Dodge_Left`** *(ident. `UAL1_Dodge_Left`)* | UAL Pro | 1,30 s (40 B.) | 0,221 / 0,003 | 0,383 / 0,242 | 0,115 | **nein** (11,5 cm) |
| **`Pro_Dodge_Right`** *(ident. `UAL1_Dodge_Right`)* | UAL Pro | 1,30 s (40 B.) | 0,322 / 0,163 | 0,361 / 0,264 | 0,115 | **nein** (11,5 cm) |
| `P2_DodgeForward` | 2H-Satz | 1,33 s (41 B.) | 0,062 / 0,155 *(0,013 vorn)* | 0,155 / 0,181 *(0,192 vorn)* | 0,000 | ja *(bewegt sich nach vorn)* |
| `Ausweichen` *(heutiger Eigenbau)* | `kampf.py` | 0,47 s (15 B.) | **0,539** / 0,151 | **0,696** / 0,172 | 0,000 | ja |
| `UAL1_Roll` | UAL1 | 1,47 s (45 B.) | 0,021 / 0,016 *(0,317 vorn)* | 0,058 / 0,693 *(0,368 vorn)* | 0,099 | nein *(Rolle vorwärts)* |
| `UAL2_Sword_Dash` / `Shield_Dash` | UAL2 | 1,57 / 1,10 s | 0,168 / 0,070 | 0,340 / 0,252 *(0,43–0,52 vorn)* | 0,000 / 0,071 | Angriffs-Vorstoß, kein Ausweichen |

*(Weitere Treffer in UAL1/UAL2 waren reine Schleichen-/Lauf-Loops `Crouch_*_Loop`, `Jog_Fwd_Lean*`, `TreeChopping_Loop` – ungeeignet als Ausweichen.)*

## Visuelle Sichtung (Peak-Bilder in `C:\Bornim\probe_kampf\w2\peaks\`)
- **`P2_DodgeBackwards` (Bild 16):** Kompakt am Bodenkreuz, exakte Rückkehr (`0,00 m`), kein Nachbar-Risiko.
- **`Pro_Dodge_Left` (Bild 20):** Klarer tiefer Ausfallschritt (halb so weit wie der alte Eigenbau `Ausweichen`), aber Klinge ragt horizontal nach rechts hinaus + 11,5 cm Endversatz.
- **`Pro_Dodge_Right` (Bild 20):** Tiefer Ausfallschritt, Klinge tief Richtung Boden (noch frei), 11,5 cm Endversatz.

## Empfehlung
- **Top 3 am Ort:** `P2_DodgeBackwards` (klar am saubersten für den Punkt der Ebene), `Pro_Dodge_Left`, `Pro_Dodge_Right` (beide deutlich enger als der alte Eigenbau `0,54 m / 0,70 m`, erfordern aber beim Blenden zurück in `P1_IdleCombat` den 11,5-cm-Ausgleich und seitliche Luft gegen Nachbarn).

## Was nicht geprüft ist
- Nachbar-Kollision auf der Ebene (`ebene.gd`) bei enger Zweier-Aufstellung (besonders Klingenausladung bei `Pro_Dodge_Left`) sowie `Pro_Dodge_Left/Right` mit Schild.
