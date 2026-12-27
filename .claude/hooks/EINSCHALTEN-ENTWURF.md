# Drei Haken: Entwurf, noch nicht eingeschaltet

Stand 27.12.2026. Die Skripte liegen hier nur bereit. Solange `.claude/settings.json` sie nicht nennt, tun sie nichts.

| Haken | Skript | Wann | Was |
|---|---|---|---|
| Uhrzeit | `uhrzeit.ps1` | jede eingehende Nachricht | gibt Claude die gemessene Uhrzeit mit, hält nie an |
| Schieben nach `main` | `vor-main-schieben.ps1` | `git push` nach `main` | sechs Prüfungen (a bis f), dazu Verbot von `--force`, `--force-with-lease`, `--no-verify` |
| Telegram | `vor-telegram.ps1` | `senden.sh`, `tools/meldung.sh` | Anfang, Länge, Anhang vorhanden, Kürzel |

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
          },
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
- `onFailure: block`: Stürzt der Haken ab oder läuft er in die Frist, wird angehalten statt durchgelassen (ab Claude Code 2.1.295). Kehrseite: Fehlt das Skript, sind alle Bash-Befehle gesperrt. Darum Skripte und Einstellung zusammen nach `main` bringen.

## Ausschalten

Die neuen Einträge aus `.claude/settings.json` nehmen.

## Belege

Schnittstelle: https://code.claude.com/docs/en/hooks (gelesen 27.12.2026): Eingabe als JSON auf stdin; Wert 2 hält an, der Text auf stderr geht an Claude; Wert 1 hält nicht an. Grenzen von Telegram: https://core.telegram.org/bots/api (Bildunterschrift 1024, Text 4096 Zeichen).

Prüfskript: `powershell -NoProfile -ExecutionPolicy Bypass -File .claude/hooks/test_haken.ps1`, letzte Zeile `HAKEN 46 gut, 0 rot`.
