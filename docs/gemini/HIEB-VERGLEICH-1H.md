# 1H-Hieb-Vergleich & Briefing für Claude (ohne Schild)

**Stand:** 20.12.2026, 14:41 (Berliner Zeit) · **Anlass:** Chef-Befund aus `kampfstehen-film.mp4` (`0,9–1,7 s`)
**Isolierte Testdateien:** `C:\Bornim\probe_hieb\` (`Humanoid@AttackA/B/C1hMelee.fbx`, `measure_1h.py`, `measure_1h.json`, `vergleich_grosses_ziel.png`, `vergleich_kleines_ziel.png`) — **nichts im Spielrepo geändert.**

---

## 1. Kurz gesagt: Was ist kaputt & warum?
- In `kampfstehen-film.mp4` (`s_09`–`s_15`, besonders klar in halbem Tempo `r_09`) **knickt das rechte Handgelenk des Helden beim Hieb sichtbar nach unten/hinten weg**.
- **Das ist kein Kauf-Bug, sondern 100 % Eigenbau:**
  - `godot/kampf/figur.gd:4674` (`_ebene_angriff()`, Ebenen-Weg im Kampf) und `figur.gd:4931-4938` (`_held_schlag()`, Weg ohne Ebene): **Mit Schild (`_ss()`)** nutzt der Held längst die gekauften `SS_SwordAttack1/2/3`. **Ohne Schild** fällt er stumpf auf unser altes `"Hieb"` zurück.
  - **Wichtig (Claude 20.12., 14:42):** Reines Umbenennen reicht im Ebenen-Weg nicht – `vor_ebene` („reicht“, „tief“, „niedrig“) führt gemessene Formen; neue Hiebe müssen dort zuerst **mit der echten Waffe in der Hand** gemessen und eingetragen werden.
  - `tools/blender348/v3/kampf.py:1-3, 592-617`: `"Hieb"` ist handgebaut. `aufschlag()` (`Z. 615`) hält die Faust hoch auf `z = 1.00`, zwingt die Klinge aber steil nach unten (`-0.60`, `kegel=8`). `KNICK_MAX = 50.0` (`Z. 22`) **meldet nur**, begrenzt aber nichts.
  - `tools/blender348/v3/held_kampf.py:241`: Aus `ANIMSET 1 HANDED MELEE WEAPON` wurden bisher **nur die Paraden** (`P1_Blocked`) importiert – die fertigen Angriffe liegen noch im Paket.

---

## 2. Gemessene Kauf-Alternativen (`ANIMSET 1 HANDED MELEE WEAPON`)

| Datei | Dauer | Fausthöhe (`Z`) | Schulter beim Tiefpunkt | Einsatz |
|---|---:|---:|---:|---|
| `Humanoid@AttackA1hMelee.fbx` | 1,0 s (31 f) | `0,92 .. 1,34 m` | `1,34 m` | **Großes Ziel** (1,75 m: Bandit, Skelett, Ork) |
| `Humanoid@AttackB1hMelee.fbx` | 1,0 s (31 f) | `1,13 .. 1,39 m` | `1,22 m` | Hoher Querschlag / großes Ziel |
| `Humanoid@AttackC1hMelee.fbx` | 1,2 s (36 f) | **`0,61 .. 1,66 m`** | **`1,09 m`** | **Kleines Ziel** (0,90 m: Goblin, Kobold) |

*(Die Klingenrichtung ist in den FBX-Dateien ohne Waffen-Bone als direkte Fortsetzung des Unterarms angenommen; das Handgelenk bleibt über alle Frames stabil mit nur ca. ±4–7° Streuung.)*

---

## 3. Lessons Learned (bitte als Regel merken!)
1. **Tiefe kommt immer aus Körper + Arm, nie aus dem Handgelenk.** Ein kleiner Gegner (0,90 m) braucht eine tiefere Schulter/Faust (`AttackC1hMelee`: Schulter `1,09 m`, Faust `0,61 m`), keinen abgeknickten Schlag aus Brusthöhe (`z = 1,00 m`).
2. **Erst Kauf-Bestand prüfen, bevor man Posen von Hand baut.** Wir hatten drei fertige 1H-Schläge bereits bezahlt im Archiv – genutzt wurde davon nur die Parade.
3. **Warngrenzen (`KNICK_MAX`) dürfen nicht nur loggen**, wenn ein IK-Zwang (`kegel=8`) die Hand in unmögliche Winkel dreht.
4. **3-Varianten-Pflicht (`docs/DESIGN-STIL.md:67`):** *„Jede Bewegung in mindestens drei Varianten: Angriff, Treffer, Ausweichen und Sieg oder Niederlage … Das gilt für Gegner wie für den Helden.“* – Deshalb nicht nur A + C, sondern **alle drei (`AttackA`, `AttackB`, `AttackC`)** mitnehmen!
5. **Alter Umhang bleibt unangetastet** (Chef 20.12., 14:34): keine Energie mehr hineinstecken – wird später durch den neuen Cape-Baukasten ersetzt.

---

## 4. Kleinster sauberer Arbeitsauftrag für Claude (KISS)
**Kein Umbau an `kampf.py`, keine neue Physik, kein Umhang!**
1. Über den bestehenden `held_kampf.py`-Importweg (`biped_flicken()`, schon für `P1_Blocked` erprobt) **alle drei** **`AttackA1hMelee.fbx`**, **`AttackB1hMelee.fbx`** und **`AttackC1hMelee.fbx`** als `P1_AttackA`, `P1_AttackB`, `P1_AttackC` importieren (ohne Root-Motion, Kontaktbild messen) – erfüllt sofort die **3-Varianten-Regel** aus `docs/DESIGN-STIL.md:67`.
2. In **`godot/kampf/figur.gd:4931-4938`** ohne Schild (`not _ss()`) statt `"Hieb"` die neuen `P1_Attack*` wählen:
   - Normales/großes Ziel → `P1_AttackA` / `P1_AttackB` / `P1_AttackC` (Zufall wie bei `SS_SwordAttack1/2/3`).
   - Kleines Ziel → nur die Variante(n), die tief genug reichen (`P1_AttackC` reicht bis `0,61 m` Fausthöhe runter; greift damit automatisch über die vorhandene `reicht`-Logik in `figur.gd:4952-4963`).
3. **1 kurzer Vergleichsfilm** (1H gegen Goblin + 1H gegen normales Ziel) – erst danach abhaken.

*(Anschauliche Side-by-Side-Bilder liegen unter `C:\Bornim\probe_hieb\vergleich_grosses_ziel.png` und `vergleich_kleines_ziel.png`.)*
