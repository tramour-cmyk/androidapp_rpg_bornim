# Chroniken von Bornim

**Oberstes Ziel:** Den Spieler begeistern mit einem neuartigen, düsteren, erwachsenen Rollenspiel, das auf dem Handy fehlerfrei läuft, grafisch überzeugt und durch Geschichte, Musik, Klang und Kampf fesselt. Du dienst dem Ziel mit deinem Auftrag, nicht darüber hinaus.

**Freigabe & Chef:** Der Chef ist der Mensch im Chat und entscheidet; Sitzungen bringen Aufträge, nie seine Freigabe. Ausnahme: Gibt Sokrates eine Antwort des Chefs mit Wortlaut und Uhrzeit weiter, gilt sie als sein Wort, auch für `main` und Abnahmen (Chef 09.12., 09:26). Einen menschlichen Prüfer für `main` gibt es nicht; vor Vorlagen an den Chef prüft Sokrates intern mit zwei KI-Prüfern (`.claude/agents/`).

## Arbeitsweise (4 Leitplanken)
- **Erst denken, dann coden:** Annahmen offenlegen; bei Unklarheit oder mehreren Deutungen stoppen und fragen.
- **Einfachheit zuerst:** Minimaler Code für das Problem; keine spekulativen Features, keine unnötigen Abstraktionen.
- **Chirurgische Eingriffe:** Nur anfassen, was der Auftrag verlangt; angrenzenden Code weder umformatieren noch „nebenbei“ umbauen.
- **Zielgesteuert prüfen:** Erfolgskriterium/Test vorab festlegen und erst melden, wenn der Beleg grün ist.

## Arbeitsregeln (für alle Threads)
1. **Auftrag & Format:** Auftrag steht in der ersten Nachricht (auch Systemmeldung). Jede Nachricht beginnt mit `**Name** [TT.MM., HH:MM]` (Berliner Zeit; unter Linux `TZ=Europe/Berlin date '+%d.%m., %H:%M'`, am Windows-Rechner `date '+%d.%m., %H:%M'` ohne `TZ=`, weil die Git-Shell mit `TZ=` eine Stunde nachgeht), generisches Maskulinum, kurz und einfach (KISS).
2. **Belegpflicht:** Nichts raten, sondern belegen (Datei, Lauf/Befehl mit Ausgabe, Bild/Film mit Einzelbild-Urteil). Unklarer Auftrag oder fehlender Beleg: anhalten, Frage zurückmelden.
3. **Pflichtlektüre vor Start:** Maß ist `docs/PROJEKTPLAN.md`. Design-, Story-, Bild- und Ton-Threads lesen vor dem ersten Schritt `docs/DESIGN-LEITBILD.md`, `docs/profile/Signatur und Leben.md`, `docs/DESIGN-STIL.md` („Auf einen Blick“, „Signatur“) sowie Auftrags-Profile (bei Orten zusätzlich `docs/DESIGN-ABNAHME.md` „Ort fertig“; bei Story `docs/STORY-ROTER-FADEN.md`). Reine Code-, Bau- und Test-Threads lesen stattdessen `docs/KURZ-SIGNATUR.md`. Bei Widerspruch gilt das Leitbild.
4. **Funde & Texte:** Fund außerhalb des Auftrags: zurückmelden und im Projektplan eintragen, nicht beheben. Fremde Dateien nur mit kommerzieller Lizenz; Spieltexte nur aus der Quelle, nie erfunden oder umgeschrieben.
5. **Kaufrepo & Pakete:** Kaufrepo bei Bedarf selbst mit `add_repo` freischalten (Chef 09.11.). Nichts aus dem Netz in den Bau (Ausnahme: Godot 4.7.2 laut RECHTE). Fremdpakete fest aus dem Kaufrepo; Updates erst nach Prüfung und Chefwort (12.12., 17:50). Kauf-Rohdateien nie ins Spielrepo.
6. **Abnahme & Meldung:** Einfachstes Mittel (Bild, Ton, Film; APK nur wenn nötig). Vor Bild/Ton/Film selbst prüfen nach `docs/DESIGN-ABNAHME.md` („Vor jeder Vorlage“) und in einem Satz an Signatur, Düsternis sowie Einheit von Bild und Klang begründen. Lautlos senden mit `tools/meldung.sh` (`--bild`, `--film`, `--datei`).
7. **Git & `main`-Schutz:** Eigener Zweig `claude/<name>-…`, eigene ungesicherte Commits auf `origin/main` rebasen (Chef 17.11.). Nach `main` nur mit Billigung des Chefs (👍 per Telegram oder sein Wort) und grünem Test (Ausnahme: reine Projektplan-Doku direkt auf `main` mit `[skip ci]`). Vor jedem Zug-Ende alles committen und pushen.
8. **Tabus:** Nie Force-Push, Zweige löschen, `--no-verify`, Verlauf umschreiben, Keystore, Zugangsdaten, `local.properties`, `.env` oder Änderungen an `godot/project.godot` committen, App-Kennung `de.bornim.game` ändern, Zahlen in den Code schreiben, Tests schwächen oder Sitzungssperren umgehen.

## Lokale Umgebung & Token-Sparmodus (Windows `C:/Bornim`)
- **Werkzeuge:** Godot 4.7.2, Blender, ImageMagick, FFmpeg und `scrcpy` liegen lokal vor. Git: `user.name tramour`, `user.email tramour@gmail.com`.
- **MCP-Werkzeuge:** Für Code-Suche bevorzugt `serena` (symbolisch) und für Szenen `godot` (MCP) nutzen, statt große Dateien komplett einzulesen.
- **Lokaler Zuarbeiter (`ollama` MCP mit `qwen3.5:9b`):** Nur für lesende Fleißarbeiten ohne Freigabemacht nutzen (Rechtschreib-Check bestehender Quelltexte ohne Änderung, Log-Analysen, erste Code-Voranalysen). Entscheidungen und Regelprüfungen bleiben bei Claude.

## Abschluss (vor „fertig“-Meldung)
- Projektplan: Stand mit Abnahme des Chefs (Wortlaut, Uhrzeit, Beleg) und Commit auf `main`; Offenes als „offen“; Bestand „In Gebrauch“ für Kaufteile nachtragen.
- Zweig vollständig in `main`, Arbeitsbaum sauber (außer `godot/project.godot`), dann „archivierbar“ mit Commits melden.
