# Prüfung: Helden-Parade `P1_Blocked` (Muss-Punkt 10)

**Stand:** 19.12.2026, 20:46 (Berliner Zeit) · **Rolle:** Unabhängiger Zweitprüfer (nur lesend geprüft, nichts am Code geändert)

## Urteil
**Mit Änderungen bauen:** Ursache und Folgerung stimmen, aber `biped_flicken()` sollte nicht aus `kaufratte.py` verschoben werden (Cache-Kollision `kampf`), das Heben muss explizit aus `Neu_Kampfstehen` starten, und das Bau-Log-Filter in `godot.yml` blendet `PARADE`-Zeilen aus.

---

## Antworten auf die Fragen 1 bis 8

### 1) Ursache und Folgerung (Abschnitt 4)
- **Ursache bestätigt:**
  - `tools/blender348/v3/held_kampf.py:241-253` ruft `zauber385.py` je Bewegung als eigenen Prozess auf; bei Fehler druckt es `FEHLER PARADE (ausgelassen)` und macht weiter.
  - `tools/blender348/v3/zauber385.py:37` ruft `bpy.ops.import_scene.fbx(filepath=QUELLE)` ohne Flicken auf.
  - `godot/kampf/figur.gd:6546-6566` liefert `["P1_Blocked", "P1_IdleBlock"]` und filtert fehlende Einträge heraus.
  - `tools/blender348/kaufratte.py:144-162` definiert `biped_flicken()`, genutzt über `kaufratte.py:166` / `kaufskelett.py:498`.
- **Folgerung bestätigt:**
  - `tools/blender348/v3/held_kampf.py:263-270` misst die schnellste Hand und stoppt erst, wenn sie nach ihrem Maximum unter 30 % fällt. Bei einer Quelle, die sofort mit dem Rückstoß beginnt (Auftrag Abschnitt 3d), liegt das am Ende des Rückstoßes, nicht beim Kontakt.
  - `godot/kampf/figur.gd:6663-6664` berechnet `vor_ms := lands_ms - int(k * 1000.0)` und startet die Bewegung um `k` vor dem Aufschlag. Mit `k = 0,3 s` ohne vorangestelltes Heben federt die Klinge zu früh zurück.
  - Das Skelett-Vorbild in `tools/blender348/kaufskelett.py:497, 556-568` setzt das Heben davor und definiert `kontakt = round(heben / FPS, 3)`.

### 2) „Flicken nur auf Anforderung“ und eigenes Modul
- **Opt-in per Umgebungsvariable ist richtig:** `zauber385.py` wird auch von `.github/workflows/godot.yml:389, 2145`, `held_kampf.py:152`, `schuss_kampf.py:36`, `sieger2963.py:21`, `stab_kampf.py:29`, `sturz_kampf.py:36` und `waffengang.py:54, 76, 205` aufgerufen. Die Wirkung des Flickens auf andere FBX-Dateien ist ungeprüft.
- **Import-Falle `kaufratte.py` bestätigt:** `tools/blender348/kaufratte.py:34-35` führt beim Import `os.makedirs(OUT, exist_ok=True)` aus.
- **Eigenes Modul lohnt nicht und kostet Cache:** `kaufratte.py` läuft im Schritt `Kampfort bauen` (`.github/workflows/godot.yml:488, 519`). Laut `tools/godot/kauf_cache.py:59, 213-234, 266` geht der Datei-Hash aller transitiv referenzierten Skripte in die Block-Kennung ein. Wird `biped_flicken()` aus `kaufratte.py` ausgelagert, ändert sich `kaufratte.py` und damit die Kennung von **`kampf`**.
- **Einfacherer Weg:** Die ~16 Zeilen von `biped_flicken()` direkt in `zauber385.py` hinter eine Umgebungsvariable (z. B. `BIPED_FLICK=1`) kopieren. `kaufratte.py` bleibt unangetastet, kein neues Modul, kein `sys.path`-Eingriff, Block `kampf` bleibt ein Cache-Treffer.

### 3) Heben im Blender-Bau oder in Godot?
- **Im Blender-Bau (wie geplant) ist einfacher und sicherer.**
- Die Animation `P1_Blocked` ist damit in sich konsistent, trägt ihre exakte Kontaktzeit in `kampf-bewegungen.json` und folgt demselben Prinzip wie `kaufskelett.py:492-579`.
- Eine Godot-Lösung (`P1_IdleBlock` → Timer → `P1_Blocked` mit `k = 0`) würde `_parade_spielen()` (`godot/kampf/figur.gd:6671-6682`) um einen Sonderfall mit zweistufigem Ablauf und zusätzlichen Abbruchprüfungen (Treffer, Sturz, `lunging()`) verkomplizieren.

### 4) Ausgangshaltung des Hebens
- **Nicht aus `"Stehen"`, sondern aus `"Kampfstehen"`.**
- Beleg `godot/kampf/figur.gd:1576-1580`:
  ```gdscript
  if kauf and anim and anim.has_animation("Kampfstehen") and not _stab():
      _play("Kampfstehen")
      return
  ```
  Für einen Helden mit einhändiger Waffe und ohne Schild sind `_ss()` (`figur.gd:1549-1550`) und `_stab()` (`figur.gd:4873-4875`) beide `false`, `kauf` ist `true`. (Stab ist zweihändig, `figur.gd:6554`, also `P2_`, nicht `P1_`.)
- Im Bau ist `Neu_Kampfstehen` bereits vorhanden: `tools/blender348/v3/held_kampf.py:23, 116-119` überträgt `Kampfstehen` vor der `PARADE`-Schleife (ab Zeile 243) auf `ziel`.

### 5) Überblendung 0,1 s und verkürzter Start (`vor_ms < 0`)
- **`vor_ms >= 0`:** Passend. `_parade_spielen()` (`godot/kampf/figur.gd:6677`) blendet 0,1 s nach `P1_Blocked`. Wenn `P1_Blocked` in `Kampfstehen` startet, ist der Übergang nahtlos.
- **`vor_ms < 0`:** `godot/kampf/figur.gd:6678-6679` ruft `_play(nm, 0.1)` und sofort `anim.seek(minf(-vor_ms / 1000.0, k), true)`. Die 0,1-s-Blende läuft also in das angesprungene Bild hinein; beim Kontakt (`t = k`) ist die Waffe oben.
- **Priorität beachten:** `godot/kampf/figur.gd:6663` liest zuerst `parade_gegner.json["kontakt"]` und erst als Rückfall `kampf_info["kontakt"]` (Standard `0.25`). Die Kontaktzeit für `P1_Blocked` sollte daher nur an einer Stelle (`kampf-bewegungen.json`) stehen.

### 6) Weitere Nutzer von `P1_Blocked` und Auswirkung auf Gegner
- **Keine weiteren Nutzer.** Suche über `*.gd`, `*.py`, `*.json`, `*.yml`:
  - `P1_Blocked` steht im Spielcode nur in `godot/kampf/figur.gd:6565` (Held, 1H ohne Schild).
  - `godot/regeln/parade_gegner.json` nutzt `P1_Blocked` gar nicht (`goblin/kappe`: Z. 14, `kobold/fell`: Z. 27, `bugbear/*`: Z. 38 nutzen alle `P1_IdleBlock`).
- `_paraden_laden()` (`godot/kampf/figur.gd:6630-6632`) lädt zwar alle `P1_*` in `parade_bew`, Gegner spielen aber nur Namen aus `parade_gegner.json`. Für Gegner ändert sich nichts, solange `P1_IdleBlock` in `kampf-bewegungen.glb` bleibt.

### 7) Kleinster verlässlicher Bau- und Filmweg auf diesem Rechner
- **Bau ohne vollen Lauf:** `held_kampf.py` braucht nur `SRC=<held.glb>`, `ZIEL=<ordner>`, `KAUF=<kaufpakete>` (`held_kampf.py:11, 21-22, 28, 132`). `bau_am_rechner.py` ist dafür nicht nötig. Voraussetzung sind allerdings ein entpacktes UAL Pro und `held.glb` (laut `docs/gemini/UEBERGABE-GEMINI.md:32` liegen unter `C:\Bornim\Kaufmodelle` derzeit nur Roh-Archive).
- **Film:** `godot/tests/film_parade_10.gd:4-5` dokumentiert `xvfb-run` (Linux); unter Windows läuft Godot direkt ohne `xvfb-run`.
- **Zwei Lücken im Film-Skript:** `godot/tests/film_parade_10.gd:1-77` hat keinen Schalter für Kameras „seitlich und von oben“, und Zeile 53 setzt `f.auto = true` (obwohl Kommentar Z. 2-3 „der Held greift nicht an (wartet)“ sagt). Beides vor dem Nachweis klären.

### 8) Was im Plan fehlt oder übersehen wurde
- **CI-Log filtert `PARADE` weg:** `.github/workflows/godot.yml:360` führt `grep -E "^KAMPF|^SS (GRIFF|TEMPO)|^ohne Sword" held_kampf.log` aus. Weder `PARADE KONTAKT` noch `FEHLER PARADE` erscheinen im Bau-Protokoll.
- **Cache-Block `kampf` (siehe 2):** Auslagern aus `kaufratte.py` invalidiert neben `klassen` auch `kampf`.
- **`Neu_Kampfstehen` explizit benennen (siehe 4):** Sonst verleitet das Vorbild `kaufskelett.py:511` (`stehen`) dazu, von der falschen Ruhehaltung aus zu heben.
- **`P2_Blocked` betrifft auch Gegner:** `godot/regeln/parade_gegner.json:33, 55` nutzt `P2_Blocked` aktiv für `hobgoblin_captain` und `goblin_shaman`. Falls derselbe Kontaktzeit-Fehler dort vorliegt, ist das nicht nur ein Helden-Thema.

---

## Nötige Änderungen am Plan (wichtigste zuerst)
1. **Kein Refactoring von `kaufratte.py`:** `biped_flicken()` per Umgebungsvariable direkt in `zauber385.py` ergänzen, damit der Cache-Block `kampf` nicht unnötig neu baut.
2. **Startpose festziehen:** Heben für `P1_Blocked` explizit aus `Neu_Kampfstehen` (`held_kampf.py:23, 116-119`), nicht aus `Stehen`.
3. **Bau-Protokoll öffnen:** In `.github/workflows/godot.yml:360` den `grep` um `^PARADE|^FEHLER PARADE` erweitern, sonst ist Schritt 4 im CI-Log unsichtbar.
4. **Dauer sauber ablegen:** Eigenen Datenschlüssel (z. B. `held_heben_s` statt `skelett_heben_s` in `parade_gegner.json`) nutzen; Kontaktzeit nur in `kampf-bewegungen.json` ablegen (keine Doppelung in `parade_gegner.json["kontakt"]`).
5. **Film-Nachweis schärfen:** In `film_parade_10.gd` prüfen, ob `f.auto = true` (Z. 53) den Helden doch angreifen lässt, und Kameraperspektive ergänzen, falls „seitlich und von oben“ verbindlich sind.

## Offene Entscheidungen für den Chef
1. **Auswahl in `parade_liste()` (`godot/kampf/figur.gd:6565`):** Soll `P1_IdleBlock` beim Helden nur noch als Ersatz dienen, wenn `P1_Blocked` fehlt (Empfehlung, sonst ist jede zweite Parade weiter fast starr)?
2. **Dauer des Hebens:** Gelten `0.3` s (wie beim Skelett) unter einem eigenen Schlüssel (z. B. `held_heben_s` statt `skelett_heben_s` in `godot/regeln/parade_gegner.json`)?
3. **`biped_flicken()`-Ablage:** Darf der Flicken (~16 Zeilen) per Umgebungsvariable direkt in `zauber385.py` kopiert werden, um den Cache-Block `kampf` nicht unnötig neu zu bauen?

## Nicht geprüft
- `python tools/godot/kauf_cache.py eingaben klassen|kampf` konnte lokal nicht laufen (`ModuleNotFoundError: No module named 'yaml'`). Die Cache-Aussage basiert auf dem Quellcode von `kauf_cache.py:59, 213-234, 266` und `.github/workflows/godot.yml:488, 519`.
- Kein lokaler Blender- oder Godot-Lauf durchgeführt (Auftrag: nur lesen; laut `docs/gemini/UEBERGABE-GEMINI.md:32` fehlen zudem entpackte Kaufmodelle und `held.glb` im Arbeitsbaum).
- Die Messwerte aus Abschnitt 3 (70 vs. 57 Knochen, 0,000 m Abweichung, 0,300 s) wurden aus dem Auftrag übernommen und nicht neu gemessen.
