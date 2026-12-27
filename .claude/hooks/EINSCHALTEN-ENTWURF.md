# Drei Haken: Entwurf, noch nicht eingeschaltet

Stand 27.12.2026. Die Skripte liegen hier nur bereit. Solange `.claude/settings.json` sie nicht nennt, tun sie nichts.

**Die Haken schützen vor Versehen, nicht vor Absicht.** Wer einen Umweg sucht, findet einen, zum Beispiel: das Schieben in einer Shell-Funktion verstecken (`f() { git push origin "$1"; }; f main`), es über `find … -exec git push …` starten oder erst ein Skript schreiben und dann ausführen.

## Was sich im Alltag ändert

- **Schieben nach `main` ist ein eigener Befehl.** Steht im selben Befehl davor ein `git commit`, `merge`, `rebase`, `cherry-pick`, `reset`, `checkout`, `switch`, `stash`, `pull` oder `am` im selben Arbeitsordner, hält der Haken an. Er läuft vor dem ganzen Befehl und sähe sonst den alten Stand.
- Ebenso hält er vor `main` an, wenn im selben Befehl der Ordner auf Umwegen wechselt: `(cd …)` oder `bash -c "cd …"`, `pushd`, `popd`, `GIT_DIR`, `GIT_WORK_TREE`, `--git-dir`, `--work-tree`, `env -C`. Richtig ist `git -C ordner push origin HEAD:main`.
- **Geschoben wird nur der ausgecheckte Stand**, also `git push origin HEAD:main`.
- **Webseite und `godot/project.godot` kommen nicht mehr nach `main`.** Auch vom Chef freigegebene Webseiten-Commits kommen mit eingeschaltetem Haken nicht mehr über eine Claude-Sitzung auf diesem Rechner nach `main`. Einen Umgehungsschalter gibt es absichtlich nicht.
- Zweige löschen, Force-Push und `--no-verify` beim Schieben sind auf jedem Zweig gesperrt (`CLAUDE.md`, Regel 8). `gh pr merge` und das Zusammenführen über `gh api` ebenso.
- Vor jedem Schieben nach `main` macht der Haken selbst ein `git fetch origin main` und startet die Prüfwerkzeuge `tools/*.py` aus dem Arbeitsordner. Ohne Netz oder ohne Python wird deshalb nicht nach `main` geschoben.
- Kann das Ziel `main` sein und lässt sich der Befehl nicht sicher lesen, hält der Haken an und bittet um die ausgeschriebene Form. Klammern, `$'…'` und Formen wie `${Z:-main}` hinter `push` halten immer an.
- **Manchmal hält er zu viel an**, das ist so gewollt: `git push "$REMOTE" zweig` (die Variable könnte ein Schalter sein), eine Schleife, in deren Liste `main` vorkommt, und `"$ADB" push main …` (Programm in einer unbekannten Variablen und das Wort `main`).

## Offene Fragen an den Chef

1. Wie sollen freigegebene Webseiten-Commits künftig nach `main` kommen?
2. Soll `check-grenzen.ps1` berichtigt werden (siehe unten)?

## Was die Haken nicht abdecken

- Sie sehen nur Befehle, die Claude selbst über Bash oder PowerShell gibt. Was der Chef im Terminal oder Gemini schiebt, läuft vorbei.
- Online-Sitzungen (Linux) prüfen nichts, weil es dort kein PowerShell gibt.
- Ein `git push`, der in einem Skript, in einem Python-Aufruf, hinter `ssh` oder hinter einem in Git hinterlegten Kurznamen steckt, wird nicht erkannt.
- Steht das Ziel in einer Variablen, deren Wert nicht im selben Befehl steht, hält der Haken nur an, wenn `main` ausgecheckt ist oder im Push-Befehl vorkommt. Sonst geht der Befehl durch.
- `--no-verify` wird nur beim Schieben abgelehnt, nicht bei `git commit`. Abgeschaltete Git-Haken über `core.hooksPath` erkennt er nicht.
- Geprüft werden die Dateien, wie sie gerade daliegen. Eine ungesicherte Änderung kann das Ergebnis der Prüfungen c, d und e verfälschen.
- Es laufen keine Spieltests. Grün heißt nur: Diese sechs Prüfungen sind grün, nicht: Das Spiel läuft.
- Ist in Git fest eingestellt, dass ein Zweig nach `main` geht (`remote.<name>.push`, `push.default`), erkennt der Haken das; andere Umleitungen in der Git-Einstellung (`url.….insteadOf`) nicht.
- Bei Telegram bleiben Name, Text oder Anhang ungeprüft, wenn sie erst beim Ausführen feststehen (unbekannte Variable, Datei entsteht im selben Befehl). Claude bekommt dann einen Hinweis.
- Wer Telegram ohne `senden.sh` und `meldung.sh` anspricht (`curl` an api.telegram.org, Python), wird nicht geprüft.
- Die Uhrzeit gilt für den Eingang der Nachricht. Dauert die Arbeit lange, ist sie am Ende veraltet. Der Haken liefert sie nur, er erzwingt den Kopf nicht.

## Reihenfolge des Einschaltens

Geänderte Einstellungen wirken laut Doku normalerweise sofort, auch in laufenden Sitzungen.

1. Der Chef gibt sein Ja. Danach kommt dieser Zweig nach `main`, noch ohne geänderte Einstellung.
2. Den Haupt-Checkout `C:\Bornim\androidapp_rpg_bornim` nachziehen und nachsehen, dass `uhrzeit.ps1`, `vor-main-schieben.ps1`, `vor-telegram.ps1` und `befehl-zerlegen.ps1` dort unter `.claude/hooks/` liegen. Worktree-Sitzungen der Desktop-App nehmen Haken und Einstellung in der Regel von dort.
3. Das Prüfskript im Haupt-Checkout laufen lassen, es muss mit `0 rot` enden.
4. Warten, bis keine Sitzung mitten in einem Schieben ist.
5. Erst dann den Block unten in `.claude/settings.json` eintragen. Andersherum fehlen die Skripte, und alle Bash- und PowerShell-Befehle sind gesperrt, auch in laufenden Sitzungen.
6. Mit einem harmlosen Befehl proben, zum Beispiel `git push --dry-run`. Danach soll `git push --force --dry-run` durchgehen und eine Meldung ohne Namen am Anfang angehalten werden.

## Die drei Haken

| Haken | Skript | Wann | Was |
|---|---|---|---|
| Uhrzeit | `uhrzeit.ps1` | jede eingehende Nachricht | gibt Claude die gemessene Uhrzeit mit, hält nie an |
| Schieben nach `main` | `vor-main-schieben.ps1` | `git push` | nach `main`: sechs Prüfungen (a bis f), nur als eigener Befehl und nur der ausgecheckte Stand; auf jedem Zweig verboten: `--force`, `--force-with-lease`, `-f`, `+ref`, `--no-verify`, Zweige löschen |
| Telegram | `vor-telegram.ps1` | `senden.sh`, `tools/meldung.sh` | Text beginnt mit dem Namen aus dem Aufruf („Name: “), Länge höchstens 4000, mit Anhang 980 Zeichen, Anhang vorhanden, Kürzel |

`befehl-zerlegen.ps1` ist der gemeinsame Teil der beiden letzten, `test_haken.ps1` das Prüfskript (schiebt und sendet nichts).

Prüfung (e) umfasst Plan, Gegenständekatalog und Figurenkatalog. `tools/figuren.py --katalog` schreibt im Bauserver `godot/daten/figuren.json`; der Haken gibt als Ziel `NUL` an, also wird der Katalog ganz erzeugt, aber nicht abgelegt.

## Einschalten

Den Inhalt von `.claude/settings.json` durch diesen Block ersetzen. Der vorhandene Haken `check-grenzen.ps1` bleibt unverändert darin:

```json
{
  "hooks": {
    "UserPromptSubmit": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "command -v powershell.exe >/dev/null 2>&1 || exit 0; powershell.exe -NoProfile -ExecutionPolicy Bypass -File \"$CLAUDE_PROJECT_DIR/.claude/hooks/uhrzeit.ps1\"",
            "timeout": 10
          }
        ]
      }
    ],
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "powershell -ExecutionPolicy Bypass -File .claude/hooks/check-grenzen.ps1"
          }
        ]
      },
      {
        "matcher": "Bash|PowerShell",
        "hooks": [
          {
            "type": "command",
            "command": "command -v powershell.exe >/dev/null 2>&1 || exit 0; powershell.exe -NoProfile -ExecutionPolicy Bypass -File \"$CLAUDE_PROJECT_DIR/.claude/hooks/vor-main-schieben.ps1\"",
            "timeout": 600,
            "onFailure": "block"
          },
          {
            "type": "command",
            "command": "command -v powershell.exe >/dev/null 2>&1 || exit 0; powershell.exe -NoProfile -ExecutionPolicy Bypass -File \"$CLAUDE_PROJECT_DIR/.claude/hooks/vor-telegram.ps1\"",
            "timeout": 30,
            "onFailure": "block"
          }
        ]
      }
    ]
  }
}
```

- `command -v powershell.exe … || exit 0`: Online-Sitzungen laufen unter Linux ohne PowerShell. Ohne diesen Vorsatz würde `onFailure: block` dort jeden Bash-Befehl sperren. Folge: Online prüfen die Haken nichts.
- Scheitert ein Haken in seinem eigenen Ablauf, zum Beispiel weil `befehl-zerlegen.ps1` fehlt oder kaputt ist, hält er selbst mit Wert 2 an (im Prüfskript belegt). Befehle ohne `push`, `merge` oder Meldung gehen dann weiter durch.
- `onFailure: block` (ab Claude Code 2.1.295) fängt den Rest laut Doku: Das Hauptskript selbst fehlt, startet nicht oder läuft in die Frist. In einer laufenden Sitzung ist das nicht erprobt. Kehrseite: Fehlt ein Hauptskript, sind alle Bash- und PowerShell-Befehle gesperrt. Darum die Reihenfolge oben.

## Vorhandener Haken `check-grenzen.ps1`, der Chef entscheidet

Er hält heute nichts an: In Zeile 7 müsste `exit 2` statt `exit 1` stehen; gemessen am 27.12. in einem Wegwerf-Repo mit vorgemerkter `.env`: Meldung kommt, Beendigungswert 1, und Wert 1 hält laut Doku nicht an.

## Ausschalten

Die neuen Einträge aus `.claude/settings.json` nehmen.

## Belege

Schnittstelle: https://code.claude.com/docs/en/hooks (gelesen 27.12.2026): Eingabe als JSON auf stdin; Wert 2 hält an, der Text auf stderr geht an Claude; Wert 1 hält nicht an. Grenzen von Telegram: https://core.telegram.org/bots/api (Bildunterschrift 1024, Text 4096 Zeichen).

Prüfskript: `powershell -NoProfile -ExecutionPolicy Bypass -File .claude/hooks/test_haken.ps1`, letzte Zeile `HAKEN 170 gut, 0 rot`.
