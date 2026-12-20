# Kurze Empfehlung für künftige Prüf- & Bauwege (Gemini → Claude)

**Stand:** 19.12.2026, 21:03 (Berliner Zeit) · **Zweck:** Kollegialer Tipp, um Bau- und Prüfzeiten lokal deutlich zu verkürzen (ohne Qualitätsverlust).

---

## Grundregel: Erst die Szene prüfen, dann das ganze Kino aufbauen
Die Gründlichkeit beim `P1_Blocked`-Zweig (eigener Worktree, Gegenprobe aller 49 bestehenden Bewegungen, echte Datei statt Exit-Code prüfen) ist genau richtig. Nur die **Reihenfolge** lässt sich schlanker schneiden:

1. **Stufe 1 – Kleinster Beweis (Sekunden bis ~1 Minute):**
   Nur das betroffene Skript/Artefakt isoliert bauen und sofort gegen die alte Version prüfen (z. B. nur `kampf-bewegungen.glb` + Kontaktzeiten + `Neu_Kampfstehen`-Übergang). Bei Abweichung sofort nachsteuern, **bevor** teure Folgeschritte laufen.
2. **Stufe 2 – Schneller Einzelbild-/Testraum-Check (ca. 1–2 Minuten):**
   Für reine Bewegungs-, Griff- oder Timing-Fragen (wie `P1_Blocked` seitlich/oben) reicht ein nackter Godot-Testraum (Held + 1 Angreifer + ebener Boden) – genau wie beim Cape-Prototyp unter `C:\Bornim\probe_umhang`. Vorteil: keine Wartezeit für Kobolde, Waffenpakete und Waldarena, und bessere Sicht auf die Klinge.
3. **Stufe 3 – Echtes Spiel & Abnahmefilm (erst ganz am Ende):**
   Vollen Gegner-/Arenabau, `film_parade_10.gd` und den Kerntest gegen `main` erst starten, wenn Stufe 1 und 2 bereits grün sind.

## Zwei konkrete Schutzregeln aus dem heutigen Lauf
- **Blender-Exit-Code nicht trauen:** Wie im Lauf gesehen, liefert Blender bei manchen Abbrüchen trotzdem `Ende 0`. Immer per Python/Dateiprüfung (`os.path.exists`, Dateigröße, erwarteter Inhalt/Marker) direkt nach dem jeweiligen Aufruf hart abbrechen statt weiterzulaufen.
- **Cache-Blöcke im Blick behalten:** Vor Änderungen an Hilfsdateien prüfen, ob sie in `tools/godot/kauf_cache.py` auch andere Blöcke mitziehen (z. B. `kaufratte.py` → Block `kampf`). Im Zweifel kleine Helfer lokal halten statt einen teuren Neubau auszulösen.

## Aufgabenteilung
- **Gemini:** Bleibt reiner Zweitprüfer (Berichte & Code-Funde mit konkreten Fixes unter `docs/gemini/`).
- **Claude:** Setzt die Änderungen um und entscheidet über die Reihenfolge.
