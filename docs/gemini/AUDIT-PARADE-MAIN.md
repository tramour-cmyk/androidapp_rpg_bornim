# Unabhängige Prüfung: Helden-Parade auf `main` (`1044cbb982`)

**Stand:** 20.12.2026, 11:09 (Berliner Zeit) · **Geprüfter Bereich:** `9a3f9d96eb..1044cbb982` (4 Commits: `4c46e08cbe`, `d3188d862d`, `40bd3bdf90`, `1044cbb982`; 7 Dateien, +169 / -14 Zeilen).
**Urteil:** **Sauber und tragfähig** – keine Blocker, aber 3 kleine Hinweise/Fixes für später.

---

## 1. Was sauber gelöst ist
- **Regelwerte in Daten statt im Code:** `held_heben_s` und alle Maße für `P1_BlockedTief` liegen sauber in `godot/regeln/parade_gegner.json:78-81` (nicht hart in `figur.gd` oder `held_kampf.py`).
- **Isolierter FBX-Patch:** `biped_flicken()` in `tools/blender348/v3/zauber385.py:23-42` läuft nur bei `BIPED_FLICKEN=1` – andere Bewegungen bleiben unverändert.
- **CI-Log & Rückwärtskompatibilität:** `.github/workflows/godot.yml:360` protokolliert `PARADE`; `pariert()` hält `hoehe := INF` als Standardparameter und `P1_IdleBlock` als Ersatz (`figur.gd:6568, 6668`).

## 2. Kleine Funde (jeweils mit konkretem Fix)
1. **`figur.gd:4740` (`schlag_name` nur in `_ebene_angriff()`):**
   - **Befund:** Ohne Ebene bleibt `schlag_name = ""` (`figur.gd:4004`), `schlag_hoehe()` liefert `INF` → gegen tiefe Gegner wird dort immer hoch pariert. *(Kein Blocker, Hauptweg läuft über die Ebene.)*
   - **Fix:** Falls Nicht-Ebenen-Kämpfe noch relevant sind, `schlag_name` beim Abspielen des Monster-Hiebs ebenfalls setzen.
2. **`figur.gd:6670` (exakter Array-Vergleich):**
   - **Befund:** `if liste == ["P1_Blocked"]` bricht still, sobald künftig eine zweite hohe 1H-Parade ergänzt wird.
   - **Fix:** `if "P1_Blocked" in liste` verwenden.
3. **`godot/regeln/parade_gegner.json:80-81` (Lücke `0,9 m` – `1,1 m`):**
   - **Befund:** Laut eigenem Kommentar reicht die hohe Klinge bis `1,1 m` herab, `held_tief.unter_m` steht aber auf `0.9` (Goblin liegt bei `1,02 m`, also knapp unter der hohen Klinge, wählt aber noch hoch).
   - **Fix:** Falls im Film ein Goblin-Hieb knapp unter der Klinge durchgeht, `unter_m` in `parade_gegner.json` auf `1.05`–`1.10` anheben (reine Datenänderung).

## 3. Weiterhin offen (wie im Projektplan vermerkt)
- **Abprall / Kontaktpunkt** (`AUSTAUSCH-CLAUDE-GEMINI.md:0b/0c`) – in Arbeit bei Claude.
- **Roter Klangtest auf `main`** – als bekannter Bestand vor dem Merge beobachtet, sollte als eigener Fehler nachgehalten werden.
- **Goblin-Kumpel im Schwungbogen** – eigener späterer Punkt nach dem Abprall.
