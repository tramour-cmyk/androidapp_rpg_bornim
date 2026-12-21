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

## Nachtrag Vollsichtung Stand-Ausweichen (20.12., 17:10, `w2_stand_suche.json`)
- **Messweg:** Alle **254** Actions in `UAL1.glb` (120) und `UAL2.glb` (134) automatisiert geprüft auf: kein Loop, Dauer 0,25–2,0 s, Beginn und Ende im Stand (`pelvis.z >= 0,75 m` gegen `P1_IdleCombat` `0,873 m`), Kopf-Auslenkung `>= 0,12 m`, Becken-Endversatz `<= 0,12 m`.
- **Ergebnis:** **0 brauchbare Stand-Ausweichen** in `UAL1` / `UAL2` (die 16 Treffer sind ausschließlich Akrobatik/Angriffe wie `BackFlip`, `Kick`, `DoubleJump`, `SafetyVault`, `Sword_Dash`, `OverhandThrow`; `Pro_Dodge_Left/Right` beginnen tatsächlich schon tief in der Hocke).
- **Fazit für 3 Varianten am Ort:** Im aktuell ausgepackten Bestand (`eingang\`) gibt es außer `P2_DodgeBackwards` (Stand → Stand, 0,00 m Rückkehr, aber 1,33 s & 2H-Haltung) keine weiteren gekauften Stand-Ausweichen. Pragmatische Optionen für Claude: (1) `P2_DodgeBackwards` (beschleunigt auf ~0,55–0,65 s), (2) bestehender kurzer Eigenbau `"Ausweichen"` (0,47 s, Stand → Stand, 0,00 m Rückkehr) links + rechts gespiegelt (mit gedämpfter seitlicher Amplitude ~0,25 m statt 0,54 m), oder (3) prüfen, ob in den übrigen Kaufpaketen (`ANIMSET SWORD SHIELD` / `1HANDED` außerhalb `eingang\`) noch ein Stand-Sidestep liegt.

## Nachtrag 2: Zauberer-Ausweichen (`bewegungen_magier`, 20.12., 18:16)
- **Messweg:** `C:\Bornim\probe_kampf\w2\w2_wizard_dodge.py` → `w2_wizard_dodge_messung.json` & `w2_wizard_dodge.glb` (Blender 5.2.3, 30 fps, `biped_flicken()`/`zauber385`-Transfer auf `UAL1`). Film: `C:\Bornim\probe_kampf\w2\w2_wizard_dodge.mp4` (5,80 s, `tusche_licht.gdshader`, echte Schwert-Griffmatrix aus `kampf-bewegungen.json`, Telegram `5903`).
- **Messtabelle (`pelvis.z` Referenz `P1_IdleCombat` = `0,873 m`):**

| Bewegung | Länge | `pelvis.z` Start / Min / Ende (m) | Stand→Stand? | Becken Seite / Hinten (m) | Kopf Seite / Vorn (m) | Endversatz XY (m) | Rückkehr? |
|---|---:|---:|---|---:|---:|---:|---|
| **`Wiz_DodgeLeft`** *(in-place)* | 1,33 s (41 B.) | 0,922 / 0,772 / 0,922 | **ja** | 0,070 / 0,086 | 0,106 / 0,194 | **0,000** | **ja** |
| **`Wiz_DodgeRight`** *(in-place)* | 1,33 s (41 B.) | 0,922 / 0,756 / 0,922 | **ja** | 0,043 / 0,099 | 0,081 / 0,153 | **0,000** | **ja** |
| `Wiz_DodgeLeft_RM` | 1,33 s (41 B.) | 0,922 / 0,772 / 0,922 | ja | **1,498** / 0,105 | 1,453 / 0,114 | **1,367** | **nein** |
| `Wiz_DodgeRight_RM` | 1,33 s (41 B.) | 0,922 / 0,756 / 0,922 | ja | **1,417** / 0,007 | 1,414 / 0,233 | **1,421** | **nein** |

- **Visuelle Sichtung (`peaks_wiz/`):**
  - `Wiz_DodgeLeft` und `Wiz_DodgeRight` starten und enden sauber im **aufrechten Stand** (`0,922 m`) mit exakter Rückkehr (`0,000 m`), ducken sich aber am Ort nur leicht (15–17 cm tief, 4–7 cm seitlich), weil sie die gestrippten In-Place-Fassungen eines 1,4–1,5 m Seitensprungs (`_RM`) sind – Füße treten daher am Ort.
  - **Waffen-Hinweis:** Rechte Hand hängt tief (Zauberer-Satz); mit Langschwert zeigt die Klingenspitze fast bis zum Boden (`peaks_wiz/Wiz_DodgeLeft.png`). Für Magier (Stab / freie Hand) unkritisch; für Schwertkämpfer nur mit Arm-Anhebung oder als Basis für einen kurzen Godot-Seitenschritt (`0,25–0,35 m` Tween oder `pelvis.x`-Skalierung `0,22` aus `_RM`, beschleunigt auf ~0,55–0,65 s).

## Was nicht geprüft ist
- Nachbar-Kollision auf der Ebene (`ebene.gd`) bei enger Zweier-Aufstellung (besonders Klingenausladung bei `Pro_Dodge_Left`) sowie `Pro_Dodge_Left/Right` mit Schild.
