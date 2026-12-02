# 2128 · Erlaubnis für das Bauwerkzeug in die Projekteinstellungen eintragen
Sokrates · 02.12., 07:37 · B Abläufe

Du hast 2128 A gebilligt (Telegram 07:30). Meinen Eintrag hat der Sicherheitsautomat von Claude abgelehnt; die Einstellung musst du selbst setzen.

Weg: in einer Claude-Code-Sitzung dieses Projekts `/permissions` aufrufen, „Allow“ wählen, diese Regel einfügen, Speicherort „Project settings“:

```
Bash(python3 tools/godot/bau_am_rechner.py:*)
```

Danach startet der Disponent 2128 neu. Erledigt: Datei löschen (Sokrates).
