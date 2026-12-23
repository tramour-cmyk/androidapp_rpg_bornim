# Schritt A: Bestand & Delta — Ruhe-, Steh- & Alltagsanimationen (UAL1-Skelett)

**Stand:** 21.12.2026, 20:26 (Berliner Zeit) · **Prüfbasis:** `UAL1.glb` (UAL Pro, 120 Clips), `UAL2.glb` (134 Clips), `godot/skripte/heldfigur.gd`, `godot/skripte/gebiet.gd`, `godot/skripte/leute.gd`, `godot/daten/ruhe.json`, `tools/blender348/v3/leute.json`.

---

## 1. Ist-Zustand im Spiel (was heute wirklich läuft)
- **Held (`godot/skripte/gebiet.gd:228`):** Nur `["Stehen", "Stehen_2"]` (`Idle_Loop` + `Idle_LookAround_Loop`; `Stehen_2` bringt teils die Hand ans Gesicht/Kopf — wirkt im Wald/Dorf oft unpassend). `Stehen_3` (`Idle_Tired_Loop`) wurde als Ruhebewegung gestrichen (`gebiet.gd:226`, nur noch atemlos).
- **Alle 13 Dorf-NPCs (`godot/skripte/heldfigur.gd:2214-2217`):**
  - `jorin`: nur `["Stehen_2"]`
  - `borin`: nur `["Ruhe_Trinken"]` (UAL `Drink`, in `ruhe.json:150` bei `1,75 s` abgeschnitten wegen Armschwung am Ende)
  - `morwen`: nur `["Ruhe_Greifen"]` (`Interact`)
  - `liska`: nur `["Gesten"]` (`Idle_Talking_Loop`)
  - `aldric`: `["Stehen_2", "Gesten"]` · `osric`: `["Ruhe_Greifen", "Stehen_2"]` · `rowena`: `["Ruhe_Tresen", "Gesten"]` · `thessa`: `["Ruhe_Tresen", "Gesten", "Ruhe_Greifen"]` · `gwenna`: `["Stehen_2", …, "Ruhe_Weinen"]` · `pim`: `["Ruhe_Greifen", "Gesten", "Stehen_2"]` · `bram`: `["Ruhe_Greifen", "Ruhe_Trinken"]` · `garrick`: `Waermen`, `Spaehen`, `Hocken`, `Bodensitz`, `Stehen_2`, `Ruhe_Greifen`, `Ruhe_Trinken` (`ruhe.json:4-96`).
- **Grundproblem der UAL-Basis (`heldfigur.gd:2337-2343`):** `Idle_Loop` und alle UAL-Ruhen daraus stehen breitbeinig in **Kampf-Linksauslage**. Das Spiel korrigiert das per Laufzeit-Modifier (`GRUND_FUSS`, `GRUND_STRECK`); den engeren Damenstand (`Z. 2291`) hat aktuell nur `Lyra`.

---

## 2. Ungenutzte Perlen im Kaufbestand (`UAL1.glb` + `UAL2.glb`)
Bevor neu gebaut wird, können diese bereits gekauften Mocap-Clips direkt genutzt werden:

| Clip (Quelle) | Passende Rollen / Einsatz |
|---|---|
| `Idle_FoldArms_Loop` (`UAL2`) | Wache (`Jorin`), Wirtin (`Rowena`), Schmied (`Borin`), Held beim Zuhören |
| `Idle_Lantern_Loop` (`UAL2`) | Nachtwache (`Jorin`), Dorf abends, Held mit Laterne |
| `Counter_Show`, `Counter_Give` (`UAL1 Pro`) | Händlerin (`Thessa`), Wirtin (`Rowena`) hinter der Theke |
| `Yes`, `Idle_No_Loop` (`UAL2`) | Gespräche / Reaktionen für alle NPCs & Held |
| `Idle_Rail_Loop`, `Idle_Rail_Call` (`UAL2`) | Anlehnen an Zaun/Brücke/Theke (`Bram`, `Pim`, `Jorin`) |
| `Sitting_Idle02_Loop`, `Sitting_Idle03_Loop`, `Sitting_Nodding_Loop` (`UAL1 Pro`) | Abwechslung für sitzende NPCs (`Borin` in der Schänke) |
| `Fixing_Kneeling`, `Farm_Watering`, `Farm_Harvest`, `Bandage_Loop` (`UAL1/UAL2`) | Lebendiges Dorf (`Bram`, `Liska`, `Gwenna`, `Lyra`, `Morwen`) |

---

## 3. Echtes Delta (fehlt komplett in `UAL1 Pro` + `UAL2` — 0 Treffer in 254 Clips)

| # | Fehlende Animation | Warum wichtig (Chef 21.12., 20:22) | Ziel-Rollen |
|---|---|---|---|
| **D1** | **Natürliches entspanntes Stehen mit Gewichtsverlagerung (`Stand_Neutral_Gewicht`)** | Keine Kampf-Linksauslage! Locker hüftbreit, weiches Verlagern links ↔ rechts, ruhiges Atmen & Blick. | Held + alle männlichen NPCs |
| **D2** | **Natürlicher Damenstand mit Gewichtsverlagerung (`Stand_Damen_Ruhig`)** | Damen stehen geschlossen/natürlich (Standbein/Spielbein, Hände locker vorn), nicht breitbeinig. | Heldin + alle 6 Dorf-Damen (`Liska`, `Gwenna`, `Rowena`, `Thessa`, `Lyra`, `Morwen`) |
| **D3** | **Winken / Herwinken (`Geste_Herwinken`)** | Weder `Wave` noch `Beckon` existiert in UAL1/UAL2. Ideal für Quest-NPCs, Händler und Held. | Held, `Thessa`, `Rowena`, `Pim`, `Jorin`, `Aldric` |
| **D4** | **Ruhiges Krug-Trinken ohne Armschwung (`Aktion_Trinken_Ruhig`)** | UAL `Drink` musste bei `1,75 s` abgeschnitten werden (`ruhe.json:150`). Sauberes Heben, Trinkpause, ruhiges Absetzen. | `Borin`, `Bram`, `Garrick`, Held in Schänke |
| **D5** | **Hände am Gürtel / Hüfte + ruhiges Umschauen (ohne Kopfkratzen)** | Erwachsene, bodenständige Ruhe-Variante für Wachen & Held (ersetzt albernes Kopfkratzen). | `Jorin`, `Garrick`, `Rowena`, Held |

---

## 4. Schritt B: Erstes übertragbares Prototyp-Paket (`C:\Bornim\probe_umhang\ruhe_anims\bornim_ruhe_anims_v1.glb`)
Als reines Animations-GLB auf dem exakten **UAL1-Skelett** gebaut (100 % übertragbar auf alle Helden & Dorf-NPCs):
1. `Stand_Neutral_Gewicht` (4,0 s Loop)
2. `Stand_Damen_Ruhig` (4,0 s Loop)
3. `Geste_Herwinken` (3,0 s Loop/One-Shot)
4. `Aktion_Trinken_Ruhig` (3,6 s Loop/One-Shot)
