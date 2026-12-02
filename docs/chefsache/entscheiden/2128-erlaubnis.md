# 2128 · Erlaubnisregel für das Bauwerkzeug am Rechner setzen?
Sokrates · 02.12., 07:25 · B Abläufe · zweites „steckt fest“ Katja 05:53 (2128-Ü4)
Kurz: Der Prüfautomat blockt unser eigenes Bauwerkzeug; feste Erlaubnis im Projekt
Beim Chef, weil: Rollen und Accounts (Berechtigungen)

Geprüft an: tools/godot/bau_am_rechner.py (seit 562), Rückmeldung 2128 05:53

**Frage:** Katja wollte für 2128 (Film taugt nicht als Beleg) unser Werkzeug bau_am_rechner.py starten, das die gekauften Modelle aus dem Kaufrepo lädt. Der Prüfautomat von Claude hat es zweimal abgelehnt („Undermining Oversight“, vorher „Destructive or Unwanted Actions“). Soll eine feste Erlaubnis für genau dieses Werkzeug ins Projekt?

**Votum:** „2128 A“: Erlaubnisregel `Bash(python3 tools/godot/bau_am_rechner.py:*)` in `.claude/settings.json`.

**Berührt:** 2128, alle Messungen mit Kaufmodellen

**Begründung:** Das Werkzeug ist unser eigenes und läuft in anderen Sitzungen täglich (etwa 1720, 2174); die Ablehnung ist nicht vorhersehbar.

**Sachverhalt:**
- Zweimal abgelehnt am 02.12., 05:46 und 05:53; nichts umgangen.
- Das Werkzeug baut lokal, was der Bauserver baut; Rohdateien bleiben außerhalb des Repos.

**Auswertung:**
- **A (Empfehlung):** Regel setzen, 2128 neu starten.
- **B:** keine Regel; 2128 ruht, nächster Versuch mit frischer Sitzung.
- **Stärkstes Gegenargument gegen A:** die Regel schaltet für dieses Werkzeug die Prüfung durch den Automaten ab. Entkräftet: nur ein festes, eigenes Skript, kein Freibrief.

**Folgerungen:** A: Sokrates setzt die Regel, Disponent startet 2128.

Antwort: …
