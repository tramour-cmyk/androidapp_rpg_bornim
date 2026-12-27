# Drei Haken: Entwurf, noch nicht eingeschaltet

Stand 27.12.2026. Die Skripte liegen hier nur bereit. Solange `.claude/settings.json` sie nicht nennt, tun sie nichts.

## Was die Haken nicht abdecken

- Sie sehen nur Befehle, die Claude selbst über Bash oder PowerShell gibt. Was der Chef im Terminal oder Gemini schiebt, läuft vorbei.
- Online-Sitzungen (Linux) prüfen nichts, weil es dort kein PowerShell gibt.
- Ein `git push`, der in einem Skript oder hinter einem Git-Kurznamen steckt, wird nicht erkannt. Steht das Ziel in einer Variablen, bemerkt der Haken das bei PowerShell nur, wenn das Wort `main` im Befehl vorkommt, bei Bash gar nicht.
- `--no-verify` wird nur beim Schieben abgelehnt, nicht bei `git commit`.
- Geprüft werden die Dateien, wie sie gerade daliegen. Eine ungesicherte Änderung kann das Ergebnis der Prüfungen c, d und e verfälschen.
- Es laufen keine Spieltests. Grün heißt nur: diese sechs Prüfungen sind grün, nicht: das Spiel läuft.
- Bei Telegram bleiben Name, Text oder Anhang ungeprüft, wenn sie in einer Variablen stehen. Claude bekommt dann einen Hinweis.
- Die Uhrzeit gilt für den Eingang der Nachricht. Dauert die Arbeit lange, ist sie am Ende veraltet. Der Haken liefert sie nur, er erzwingt den Kopf nicht.

## Reihenfolge des Einschaltens

1. Der Chef gibt sein Ja. Danach kommt dieser Zweig nach `main`, noch ohne geänderte Einstellung.
2. Den Haupt-Checkout `C:\Bornim\androidapp_rpg_bornim` nachziehen und nachsehen, dass die vier Skripte dort unter `.claude/hooks/` liegen. Worktree-Sitzungen der Desktop-App nehmen Haken und Einstellung in der Regel von dort.
3. Das Prüfskript im Haupt-Checkout laufen lassen, es muss mit `0 rot` enden.
4. Erst dann den Block unten in `.claude/settings.json` eintragen. Andersherum fehlen die Skripte, und alle Bash- und PowerShell-Befehle sind gesperrt.
5. In einer neuen Sitzung mit einem harmlosen Befehl proben.

## Die drei Haken

| Haken | Skript | Wann | Was |
|---|---|---|---|
| Uhrzeit | `uhrzeit.ps1` | jede eingehende Nachricht | gibt Claude die gemessene Uhrzeit mit, hält nie an |
| Schieben nach `main` | `vor-main-schieben.ps1` | `git push` | nach `main`: sechs Prüfungen (a bis f), nur als eigener Befehl und nur der ausgecheckte Stand; auf jedem Zweig verboten: `--force`, `--force-with-lease`, `-f`, `+ref`, `--no-verify` |
| Telegram | `vor-telegram.ps1` | `senden.sh`, `tools/meldung.sh` | Text beginnt mit dem Namen aus dem Aufruf („Name: “), Länge höchstens 4000, mit Anhang 980 Zeichen, Anhang vorhanden, Kürzel |

`befehl-zerlegen.ps1` ist der gemeinsame Teil, `test_haken.ps1` das Prüfskript (schiebt und sendet nichts).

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
- `onFailure: block`: Stürzt der Haken ab oder läuft er in die Frist, wird angehalten statt durchgelassen (ab Claude Code 2.1.295). Kehrseite: Fehlt das Skript, sind alle Bash- und PowerShell-Befehle gesperrt. Darum die Reihenfolge oben.

## Vorhandener Haken `check-grenzen.ps1`, der Chef entscheidet

Er hält heute nichts an: In Zeile 7 müsste `exit 2` statt `exit 1` stehen; gemessen am 27.12. in einem Wegwerf-Repo mit vorgemerkter `.env`: Meldung kommt, Beendigungswert 1, und Wert 1 hält laut Doku nicht an.

## Ausschalten

Die neuen Einträge aus `.claude/settings.json` nehmen.

## Belege

Schnittstelle: https://code.claude.com/docs/en/hooks (gelesen 27.12.2026): Eingabe als JSON auf stdin; Wert 2 hält an, der Text auf stderr geht an Claude; Wert 1 hält nicht an. Grenzen von Telegram: https://core.telegram.org/bots/api (Bildunterschrift 1024, Text 4096 Zeichen).

Prüfskript: `powershell -NoProfile -ExecutionPolicy Bypass -File .claude/hooks/test_haken.ps1`, letzte Zeile `HAKEN 75 gut, 0 rot`.
