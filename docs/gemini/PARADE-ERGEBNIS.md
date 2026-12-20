# Ergebnisprüfung: Helden-Parade `P1_Blocked` (Commit `4c46e08cbe`)

**Stand:** 20.12.2026, 09:33 (Berliner Zeit) · **Rolle:** Unabhängiger Zweitprüfer (nur geprüft, nichts geändert)
**Geprüft:** Zweig `claude/helden-parade-p1` (Commit `4c46e08cbe`), `C:\Bornim\probe_parade` (`alt2.log`, `neu2.log`, `kurzer_vorlauf_seite.jpg`, `ganz_oben.jpg`).

## Urteil
**Nur mit Nachbesserung gegen kleine Gegner abnehmen** – technisch ist `P1_Blocked` in Commit `4c46e08cbe` sauber gebaut (alle früheren Prüf-Punkte berücksichtigt, klar lebendiger als `P1_IdleBlock`). **Aber (Chef-Befund 20.12.):** Gegen kleine Gegner (Goblin/Kobold) pariert der Held in `kurzer_vorlauf_seite.jpg` auf Brust-/Gesichtshöhe, während der Gegner unten drunter auf Hüft-/Bauchhöhe sticht – das wirkt optisch **nicht** wie eine echte Parade.

---

## Antworten auf die Fragen 1 bis 4

### 1) Sind die Änderungen in `held_kampf.py`, `zauber385.py` und `figur.gd` richtig?
- **`tools/blender348/v3/zauber385.py` (+22 Zeilen) – Ja:**
  - `biped_flicken()` wird nur bei `BIPED_FLICKEN=1` aktiviert; alle übrigen Nutzer und `kaufratte.py` (Cache-Block `kampf`) bleiben unberührt.
- **`tools/blender348/v3/held_kampf.py` (+46/-7 Zeilen) – Ja (mit 1 Hinweis):**
  - `uebertrage(..., vor=0)` und `heben(name, n)` verschieben `P1_Blocked` um `n = 9` Bilder (`held_heben_s * fps`), blenden per `smoothstep` + `slerp` sauber aus `Neu_Kampfstehen` ins erste Bild der Quelle, aktualisieren `ERSTES[name]` und erhöhen `bericht[name]['bilder']`.
  - **Hinweis (1-Bild-Differenz zum Skelett):** `held_kampf.py:300` berechnet `round(((vor or i) + 1) / fps, 3)` → **`0,333 s`** (weil `f0 = 1` bei `0,000 s` startet, also das 10. Bild nach 9 Hebe-Bildern). `kaufskelett.py:568` schreibt `round(heben / FPS, 3)` = `0,300 s`. Rechnerisch für die Godot-`Animation`-Zeit korrekt; in `parade_gegner.json:78` ist `held_heben_s` als `0.3` und der Verweis auf `kampf-bewegungen.json` klar getrennt.
- **`godot/kampf/figur.gd:6565` – Ja:**
  - `liste = ["P1_Blocked"] if anim.has_animation("P1_Blocked") else ["P1_IdleBlock"]`
  - Der reihum-Wechsel mit dem starren `P1_IdleBlock` entfällt beim Helden; Gegner (`parade_gegner.json:14, 27, 38`) behalten `P1_IdleBlock`.
- **Begleitdateien – Ja:**
  - `.github/workflows/godot.yml:360` zeigt jetzt `PARADE`-Zeilen im Bau-Log.
  - `godot/regeln/parade_gegner.json:78-79` legt `held_heben_s: 0.3` sauber ohne Doppelung unter `kontakt` ab.

### 2) Wirkt die Parade im Film richtig, auch in `kurzer_vorlauf_seite.jpg`?
- **Ja, klar besser als vorher:**
  - `alt2.log:15, 91` spielte nur starres `P1_IdleBlock` (`Kontakt nach 2000 ms`, Einstieg bei `1.555 s`).
  - `neu2.log:15, 91, 97-112` spielt `P1_Blocked` sauber von `0.000 s` bis `0.333 s` (Kontakt) und weiter bis `0.867 s`.
- **`kurzer_vorlauf_seite.jpg` (`b00`–`b27`, Seite auf Hüfthöhe):**
  - `b00`–`b04`: Klinge oben vor dem Körper in Abwehrhaltung.
  - `b05`–`b11`: Deutlicher Rückstoß / Zurücknehmen der Klinge Richtung Brust/Gesicht.
  - `b12`–`b27`: Weiches Halten und Zurückführen.
  - Kein starrer Block mehr, keine sichtbaren Sprünge.
- **Sichtbare Restpunkte in `kurzer_vorlauf_seite.jpg` und `ganz_oben.jpg`:**
  - **Höhe (Chef-Befund 20.12., entscheidend!):** In `kurzer_vorlauf_seite.jpg` (`b00`–`b14`) sticht der kleine Gegner auf **Hüft-/Bauchhöhe** hinein, während die Klinge des Helden in `P1_Blocked` oben auf **Brust-/Gesichtshöhe** bleibt (Animation stammt aus einem Paket für menschengroße Gegner). Der Gegner schlägt also **unten drunter durch** – optisch keine Parade.
  - **Seite (`ganz_oben.jpg`, `b10`–`b12`):** Die Speerspitze des Kobolds läuft rechts/seitlich am Helden und an seiner Klinge vorbei statt sichtbar Klinge-auf-Schaft/Spitze zu treffen (bekannter Punkt aus dem Bau-Bericht).

### 3) Reicht das Verhalten bei kurzem Vorlauf (`0,177 s` / `0,098 s`)?
- **Für diesen Zweig: Ja, keine sofortige Änderung nötig.**
- Beim kurzen Vorlauf ist die Klinge in `kurzer_vorlauf_seite.jpg` beim Aufschlag oben und federt erst danach zurück.
- **Optionaler späterer Feinschliff:** Bei `0,098 s` überspringt `anim.seek(...)` (`figur.gd:6679`) den Großteil des Hebens. Falls das im normalen Spielverlauf auffällt, ist die sauberere Lösung, das Heben bis `t = kontakt` per `custom_speed` kurz zu beschleunigen statt es abzuschneiden.

### 4) `P2_Blocked`: Beginnt der Rückstoß dort auch vor dem Kontakt?
- **Nicht messbar in dieser Prüfung (offen, sauber trennen):**
  - Im Commit `4c46e08cbe` wurde `P2_Blocked` nicht geändert (`HEBEN` in `held_kampf.py:247` enthält nur `'P1_Blocked'`).
  - In `C:\Bornim\probe_parade` liegen nur `P1_`-Protokolle; in `C:\Bornim\Kaufmodelle` liegen nur gepackte Roh-Archive (keine entpackte `Blocked2HandMelee.fbx`).
- **Begründeter Verdacht (unbelegt):** Da `P2_Blocked` weiter mit der alten 30-%-Heuristik (`held_kampf.py:296-300`, `vor = 0`) gemessen wird, sollte die Quelle `Humanoid@Blocked2HandMelee.fbx` einmal kurz gemessen werden – `P2_Blocked` wird laut `godot/regeln/parade_gegner.json:33, 55` auch aktiv von `hobgoblin_captain` und `goblin_shaman` genutzt.

---

## Code-Funde & konkrete Fixes
1. **Tiefe Parade gegen kleine Gegner fehlt (Chef-Befund 20.12., hoch):**
   - **Beleg:** `godot/kampf/kampfort.gd:2451` übergibt beim Schild-Block bereits `af.niedrig()` für tiefe Gegner; `kampfort.gd:2454-2455` / `godot/kampf/figur.gd:6546, 6653` kennen bei der Waffenparade (`pariert()`) kein `niedrig`.
   - **Fix:** `pariert()` um `niedrig: bool = false` ergänzen und bei `af.niedrig()` entweder eine tiefe Variante von `P1_Blocked` (Klinge schräg nach unten vor Hüfte/Oberschenkel) abspielen oder Arm/Oberkörper um einen datengetriebenen Winkel absenken, damit die Klinge den tiefen Stich wirklich abfängt.
2. **Doppel-Patch-Wache in `tools/blender348/v3/zauber385.py` (niedrige Priorität):**
   - Im Gegensatz zu `kaufratte.py:149` fehlt in `biped_flicken()` die Wache `if getattr(H, '_bornim_biped', False): return`.
   - Aktuell unkritisch (eigener Prozess je Bewegung), aber sauberer als 1-Zeilen-Fix + `H._bornim_biped = True` am Ende.
3. **Speerwurf-Treffpunkt (`ganz_oben.jpg: b10–b12`):**
   - Als eigenen kleinen Nachfolgepunkt aufnehmen (siehe auch `KOLLISION-UND-TREFFERSTOPP.md`), nicht mehr in diesen `P1_Blocked`-Zweig pressen.

## Nicht geprüft
- `parade.mp4` selbst konnte hier nicht als Video abgespielt werden; die visuelle Prüfung basiert auf den beiden Einzelbild-Serien `kurzer_vorlauf_seite.jpg` und `ganz_oben.jpg` sowie den Protokollen `alt2.log` und `neu2.log`.
- `P2_Blocked` mangels entpackter Quelldatei (`Humanoid@Blocked2HandMelee.fbx`) nicht gemessen.
- Kerntest (laut Commit-Text `228/229`, `klang_test` auch auf `main` rot) nicht erneut ausgeführt.
