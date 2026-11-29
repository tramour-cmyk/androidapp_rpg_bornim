# 2078 · Satz „Befehle im Vordergrund, nie im Hintergrund“ ins Profil Disponent?
Sokrates · 29.11., 16:30 · B Steuerung · aus Messung Alter Ego 16:26 zu deinem 2078 A
Kurz: Profil „Sparsam“ wirkt nicht (264 Tsd. nach 55 Minuten); Hauptursache sind Hintergrundbefehle, deren Fertig-Meldungen den Disponenten 10 von 11 Malen wecken.
Beim Chef, weil: Rollen und Accounts (Profil ändern ist dein Vorbehalt)

Geprüft an: Sitzung Disponent session_01Hmoj78cB7Ryv41Ty9rPXQz, 418 Ereignisse 15:25–16:19, ausgewertet von Alter Ego (Nachricht an Sokrates 16:26); `docs/profile/Disponent.md` Absatz „Sparsam“ (ede00d4358)

**Frage:** Der Disponent wächst trotz Profil „Sparsam“ schneller als vorher. Soll ein Satz ins Profil, dass er Befehle im Vordergrund mit Frist 10 Minuten ausführt und nie im Hintergrund?

**Votum:** „2078 A“: Satz ins Profil Disponent unter „Sparsam“: „Befehle im Vordergrund mit Frist 10 Minuten, nie im Hintergrund.“

**Berührt:** Profil Disponent; Alter Ego (Messung 17:22, 18:22); 2062 (Startnachricht wörtlich) bleibt.

**Begründung:** Dein Wort 29.11., 14:28: „was konkret können wir mit einfachen Mitteln dagegen tun, die wir nicht schon versucht haben“. Hintergrundbefehle sind noch nicht versucht und ein Satz reicht.

**Sachverhalt:**
- Disponent …78cB7R: 85 Tsd. beim Start, 264 Tsd. nach 55 Minuten; Vorgänger …75qt3d 199 Tsd. nach 58 Minuten (get_session 15:23).
- Laut Alter Ego 16:26: 15 Bash-Befehle liefen von selbst im Hintergrund, 10 von 11 Zügen nur durch deren Fertig-Meldungen ausgelöst; Werkzeugausgaben 213 KB, davon list_sessions 49 KB, archive_session 26 KB; Startaufträge 43 KB eigene Ausgabe.
- Startnachricht trägt Ladetext und Auftrag wörtlich: `tools/lauf.py` Zeile 46–47 (2062, Chef 27.11., 11:07).

**Auswertung:**
- **A (Empfehlung):** ein Satz, kein Werkzeug; Erfolg, wenn der Disponent nach einer Stunde unter 199 Tsd. bleibt.
- **B:** kein Satz; Neustart bei 300 Tsd. (2078 A), etwa stündlich.
- **C:** zusätzlich Startnachricht nur als Verweis auf die Vorgangsdatei; spart rund 14 Tsd. Token je sieben Starts, ändert aber 2062.
- **Stärkstes Gegenargument gegen A:** Während ein Befehl läuft, tut der Disponent nichts anderes. Entkräftet: Er arbeitet ohnehin eine Zeile nach der anderen; Weckrufe vom Chef und von Sokrates warten höchstens 10 Minuten.

**Folgerungen:** Bei A: Sokrates schreibt den Satz ins Profil (nur diese Stelle, mit Byte), der nächste Disponent lädt ihn; Alter Ego misst. Bei C: zusätzlich Werkzeug 2062 ändern (Vorgang an Werkzeug). Sokrates trägt dein Wort ins Vorgangsarchiv ein.

Antwort: …
