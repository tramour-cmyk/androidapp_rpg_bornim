# Muss-Prüfung Bereich B Werkzeuge und Token des Büros (30.11., 14:05)

Stand `main` f7c20d1d9b (30.11., 13:53). Grundlage: `docs/LISTE-VORGAENGE.md` (offene Zeilen „B Werkzeuge“, Kl. M), `docs/entwurf/werkzeug-sichtung-30-11.md`, `tools/vorgang.py NR`, `git log`. Maßstab (Chef 30.11., 13:59): Muss nur, was den Betrieb aufhält, echtes Geld kostet oder Spiel/Build aufhält; sonst Kür.

**Zählung (51 Zeilen):** bleibt M **26** · wird K **14** · beim Chef zum Schließen **8** (nur vermerkt) · unklar **3**.
Der Auftrag nennt 50. Die 51. Zeile ist D75. Sie hat nur 11 statt 12 Felder (Spalte Kosten fehlt) und fällt beim Zählen vermutlich heraus.

★ = Chefwort am Vorgang, schließt nur der Chef.

## Tabelle 1: Muss oder Kür

| NR | Titel kurz | heute | Vorschlag M/K | Grund |
|---|---|---|---|---|
| 2129 | Werkzeugtests auf main rot | M, startbar | M | rote Tests auf main; „grüner Test vor main“ trägt nicht |
| 2114 | Disponent ≈200–250 Tsd. Token je Stunde | M, startbar | M | Token (Tabelle 2) |
| 1961 | Ford heißt Disponent ★ | M, ruht | – (Chef schließt) | Sichtung: ERLEDIGT; sonst K (alter Rollenname) |
| 1716 | Buildzweig gehört Build-Macher ★ | M, ruht | – (Chef schließt) | Sichtung: ERLEDIGT, `buildzweig-haken.py` aktiv |
| 1965 | WEITER nie an Planer, Prüfer, Tester ★ | M, ruht | – (Chef schließt) | Sichtung: ÜBERHOLT (2058, Chef 25.11., 17:21) |
| 2005 | lauf.py startet Planer für ruhende Vorgänge ★ | M, ruht | M | unnötige Läufe (513 am 23.11. 18-mal); gleicher Fehler noch 29.11. (2088: 1709 trotz Ruhen); mit 2088 zusammenlegen |
| 1954 | Chefsache-README als Dashboard ★ | M, startbar | K | Bericht/Komfort; `ueberblick.py` steht |
| D75 | Filmsperre zählte Film-Pushes nicht | M, Dauer | unklar | D75.2 nicht geprüft, Besitzer Perikles abgeschafft; Schaden nicht belegt |
| 1739 | Werkzeuge der Bauliste (Sammelvorgang) ★ | M, startbar | – (Chef schließt) | Sichtung: ÜBERHOLT (aufgeteilt 1850–1870) |
| 1765 | Build-Werkzeug, Rest godot.yml | M, wartet | K | Kern da; Rest nur alte Zweigmuster `claude/tom-348-**` (`godot.yml`:9) |
| 1781 | Kaufrepo-Satz ★ | M, startbar | – (Chef schließt) | Sichtung: ERLEDIGT (`lauf.py`:470–479) |
| 1858 | Testbitte-Schreiber | M, startbar | K | Komfort; wird von Hand gemacht (1955-Checkliste 29.11.) |
| 1937 | Probelauf-Haken bleibt (Rest) | M, wartet | unklar | Rest `probelauf.py`:952, :891, Stichtag 06.12.; kein Schaden belegt |
| 1852 | Quelle ARBEIT-BETRIEB.md ersetzen | M, startbar | M | Token: Protokoll 32 KB von 40 KB der Datei, die jeder neue Disponent ganz liest (Tabelle 2) |
| 1856 | Ende-Haken statt weiter-haken.py | M, startbar | K | nur Votum (G:111), nie entschieden; Haken läuft |
| 1857 | zug-index.yml Auslöser ARBEIT-*.md | M, startbar | K | Index-Auslöser, Vorschlag G:502, kein Schaden belegt |
| 1863 | werkzeuge.yml: alle Tests, tools/** | M, startbar | M | 16 von 89 `tools/*_test.py` laufen nicht im CI: Rot auf main bleibt unbemerkt |
| 1864 | Build-Auftrag B<n> aus Warteschlange | M, startbar | K | Weg B<n> steht (1949); offen nur Regel „wann ein Build“ beim Chef |
| 1956 | zweite Startsperre beim zweiten Lauf | M, startbar | M | sperrt Starts; Beleg 13:24 zwei Sperren „Start Disponent“ (2f55dcf5d3, ac8987e98e; `ARBEIT-BETRIEB.md` Z. 215–216) |
| 1969 | Tagesbericht-Rollentabelle alte Rollen | M, startbar | K | Bericht, alte Rollennamen |
| 1972 | Kennzahlen je Stunde/Tag/Vorgang ★ | M, ruht | K | Bericht/Zählung (Chefwunsch ruht) |
| 1974 | kein Archiv bei wartender Freigabe | M, startbar | M | Datenverlust: Fall Dana 1570, Übergabe fehlt; `lauf.py`:973 schützt nur unter 60 Min. |
| 1975 | Verweis bl → ~/bl im Repo ★ | M, ruht | K | Ordnung, kein Schaden belegt |
| 1982 | Telegram des Chefs weckt keinen ★ | M, startbar | M | verlorene Übergabe: „1566 B“ erst auf Nachfrage gesehen (Chef 23.11., 06:47) |
| 1990 | WECKER an archivierte Sitzung | M, startbar | M | Weckrufe gehen verloren (1688-Ü5) |
| 1991 | Rufnamen doppelt an verschiedene Rollen | M, startbar | unklar | Fall nicht nachgestellt (Sichtung); ob Wecker falsch gehen, nicht belegt |
| 1994 | tagesbericht zählt Erledigte nicht | M, startbar | K | Zählung/Bericht |
| 1995 | Kür nach Abhängigen ordnen ★ | M, ruht | K | Reihenfolge der Kür, Komfort |
| 1996 | Weckruf-Sperre ★ | M, ruht | K | Ursachen sind 1990, 2102, 2119 (M); Sperre kostet zusätzlich Token |
| 2003 | PermissionDenied-Block raus ★ | M, startbar | – (Chef schließt) | Sichtung: ERLEDIGT (Bedingung geprüft, Block bleibt) |
| 2004 | meldung.sh: Lehrenzeile Wache vor Senden | M, startbar | M | laute Meldung der Wache abgewiesen (1999 e): verlorene Meldung |
| 2058 | Planer nimmt bis drei Aufträge ★ | M, startbar | M | Token und Geld: 36 Planer-Starts am 30.11. bis 14:00 (Tabelle 2) |
| 2059 | erledigte Übergaben ins Archiv ★ | M, startbar | – (Chef schließt) | Sichtung: ERLEDIGT durch 2060 |
| 2063 | --ohne Sokrates: ARCHIVIERE der Leitung | M, startbar | M | falsche Archivierung der Leitung möglich (Takte 27.11., 12:03, 13:03) |
| 2068 | Wache startet mit Opus statt Sonnet ★ | M, ruht | M | echtes Geld (teureres Modell); Betrag nicht gemessen |
| 2072 | lauf.py --start: Starttext nur in Datei | M, startbar | M | Token (Tabelle 2) |
| 2073 | herzschlag --wache Fehlalarm | M, startbar | M | zweiter Disponent gestartet: doppelte Kosten |
| 2083 | Knöpfe 👍 👎 unter Textmeldungen ★ | M, startbar | – (Chef schließt) | Sichtung: ERLEDIGT als 2084 |
| 2088 | Planer-Starts ohne Spur, Ruhen, urteil() | M, startbar | M | unnötige Läufe und falsch gelesene Chefbilligung (falsche Freigabe, 458.3-Ü4) |
| 2092 | Disponent startet keinen eigenen Nachfolger ★ | M, ruht | K | Regeltreue; Schaden nicht belegt (2092.md: „vier Selbst-Neustarts, Tiefe 5“); Chef-A, Chef entscheidet |
| 2094 | bau_am_rechner lässt project.godot geändert | M, startbar | M | Build: lokale Änderung kann mitcommittet werden und fehlt am Runner |
| 2100 | vorgang.py pruefen kennt ROUTINE_BESITZER nicht | M, ruht | K | nur falsches Rot für Wochenzählung, die wegfällt (2109) |
| 2101 | notiz.sh schluckt startwarnung --pflegen | M, startbar | M | WECKER- und Fehlschlagzeilen gehen verloren |
| 2102 | lauf.py liest Rolle aus Sitzungstitel | M, startbar | M | Wecker an falsche Rolle (Fund 30.11., 06:45) |
| 2103 | Weiter-Haken blockiert die Wache | M, startbar | M | Sitzung blockiert („stop hook problem“ 30.11., 04:39), Token der Wache |
| 2109 | Wochentermin Wochenzählung nicht anlegen ★ | M, startbar | M | unnötige Läufe: am 30.11. dreimal gestartet (Startsperren 08:00, 08:10, 08:11) |
| 2113 | Archivregel 261.5 gegen 2080 | M, startbar | M | unnötige Läufe: 30.11., 09:05 vier Figur-Sitzungen |
| 2118 | Bildproben ohne Vulkan im Ersatz-Renderer | M, startbar | M | Spiel: falsche Bildbelege am Rechner |
| 2119 | vorgang.py erkennt Prüfer am Titelwort | M, startbar | M | falsche Übergabe (Kampf-Fachkraft als Prüfer vorgeschlagen) |
| 2120 | Wiederholrot legt Dubletten an | M, startbar | M | unnötige Läufe (Fall 2115 = 2065, 1,02 $) |
| 2122 | bau_am_rechner --cache ohne Dorftiere | M, startbar | M | Spiel/Build am Rechner unvollständig (Fund Doris 2086) |

## Tabelle 2: Vorgänge, die Token des Büros senken

Ausgangslage, belegt: Disponent …3AErv lief von 11:45 bis 13:26 und kam auf 323 Tsd. (Übergabe dd9a4a493a, „Alter Ego 13:24“). Sein Vorgänger …zbiWpc kam auf 288 bzw. 311 Tsd. (25a31445ef, `docs/leitung/alter-ego.md` 11:46). Nach der Messung von Alter Ego (29.11., 21:25) bringt schon der Start 85 Tsd., dann wächst er um 182 Tsd. in 47 Min. Davon kommen 37 % aus Bash-Ergebnissen, 19 % aus list_sessions und 15 % aus den Eingaben an create_session. 2078 hat list_sessions, get/archive_session, START und Takt-Konsole gekürzt (Prüfer: 21778→2047 B, 1318→262/281 B, START 1883 B, Konsole 1852 B), aber das Wachstum blieb.
`python3 tools/lauf.py` (Takt) habe ich **nicht** laufen lassen, weil er Besetzung und Sperren pusht (Auftrag: nur lesen). Seine Konsole ist im Code auf 2048 B begrenzt (`lauf.py`:312, KONSOLE_MAX), dazu kommen 600 B Reserve (:313). Gemessen habe ich nur die lesenden Aufrufe: `--startblock` und `vorgang.py`.

| NR | Titel kurz | Kl. | Stand | geschätzte Wirkung (Beleg) |
|---|---|---|---|---|
| 2114 | Disponent-Wachstum je Schritt messen, kürzen | M | startbar | Hauptvorgang; offene Posten unten (N1–N4) gehören zur Ursache. Beleg: 121 Commits des Disponenten in 1:37 h (11:47–13:24, `git log --grep` …3AErv) |
| 2072 | `lauf.py --start`: Starttext nur in Datei | M | startbar | je Handstart und Neustart des Disponenten ≈7 KB weniger Ausgabe (`lauf.py --startblock Disponent` = 7128 B, Sokrates 6087, Alter Ego 6376, Wache 1471); der Text steht danach noch einmal als create_session-Eingabe |
| 2058 | Planer nimmt bis drei Aufträge | M | startbar | 36 Planer-Starts am 30.11. bis 14:00 (Startsperren in `git log`); je Start ≈1,9 KB create_session (START 1883 B) plus Archiv 281 B; bis zu ⅔ weniger Starts, dazu weniger Startkosten frischer Planer |
| 1983 | Prüfer nimmt bis drei Aufträge (B Abläufe) | M | startbar | gering: 1 Prüfer-Start am 30.11. |
| 1852 | Protokoll ARBEIT-BETRIEB.md ersetzen | M | startbar | ARBEIT-BETRIEB.md 40226 B, davon Protokoll 32 KB, 118 Startsperre-Zeilen. Jeder neue Disponent soll sie „vollständig lesen“ (Startauftrag ac8987e98e): grob 10–13 Tsd. Token je Neustart (geschätzt mit 3–4 B je Token, nicht gemessen) |
| 2073 | herzschlag --wache Fehlalarm | M | startbar | ein Fehlalarm = zweiter Disponent, also doppelte Token, solange beide laufen (Fund 29.11., 00:05) |
| 2068 | Wache mit Opus statt Sonnet | M | ruht | gleiche Token, höherer Preis; Betrag unklar |
| 2103 | Weiter-Haken blockiert Wache | M | startbar | zusätzliche Züge der Wache bei jedem Halt; Menge unklar |
| 2109 | Wochenzählung nicht mehr anlegen | M | startbar | 3 unnötige Starts am 30.11. (je create_session + Archiv beim Disponenten) |
| 2005, 2088 | Planer für ruhende Vorgänge | M | ruht / startbar | 513 am 23.11. 18 Starts; 1709 am 29.11. mehrfach |
| 2113 | Archivregel gegen 2080 | M | startbar | 4 Figur-Sitzungen auf einmal (30.11., 09:05), Disponent ergänzte die Liste von Hand |
| 2120 | Wiederholrot-Dubletten | M | startbar | je Dublette ein unnötiger Vorgang mit Start (2115: 1,02 $) |
| 1956 | zweite Startsperre | M | startbar | gering: ein zusätzlicher Commit und eine Protokollzeile je Fall (13:24 doppelt) |
| 2095 | Prüfer-Hinweise 2078 (Konsole 2236 B) | K | startbar | gering: ≈190 B je Takt über 2 KB; Vorschlag M nur für den Konsolenteil, der Rest ist Kosmetik |
| 2061 | Neustart-Grenzen messen | K | startbar | senkt selbst nichts (misst nur, Termin 27.12., Chef 27.11., 10:57): bleibt K |

## Neu vorzuschlagen

| | Titel | Beleg |
|---|---|---|
| N1 | Weckrufe aus der Werkstatt an den Disponenten nur im Stundentakt: Bündelzeit `BUENDEL_MIN` 15 → 60 Min. | `uebergabe.py`:580 bündelt nur 15 Min.; Profil Disponent „Sparsam“ (Chef 29.11., 14:35, 2078 A): „im Stundentakt abarbeiten“. Bis zu 4 Wecker je Stunde statt 1, jeder ein eigener Zug |
| N2 | Übergabe an den Disponenten in einem Schritt (annehmen und erledigen in einem Aufruf, ein Commit) | 11:47–13:24: 45-mal „angenommen“ und 44-mal „erledigt“ = 89 von 121 Commits des Disponenten (`git log --grep` …3AErv); je Zeile 2 Aufrufe, 2 Commits, 2 Pushes (`uebergabe.py`:694–738) |
| N3 | ARBEIT-BETRIEB.md unter 30 KB halten; neuer Disponent liest nur Kopf und seine ÜBERGABE-Zeile | 40226 B trotz Grenze 30000 (`commit-pruefung.py`:921); Protokoll 32 KB, 118 Startsperren; `aufraeumen()` behält alle Startsperren von heute (`lauf.py`:1803–1835); Kopf heißt noch „Betrieb (Ford)“ (7,8 KB) |
| N4 | `vorgang.py NR`: Ausgabe höchstens 2 KB, Rest in Datei (Ziel 2078 A (3) für vorgang.py nicht umgesetzt) | `vorgang.py 1694` = 9785 B, `1589` = 9261 B, `2071` = 3869 B, `--rolle Sokrates` = 4754 B (gemessen 30.11., 14:01) |
| N5 | `docs/leitung/alter-ego.md` kürzen (Protokoll ins Archiv); Alter Ego liest sie bei jedem Start ganz | 62647 B; Startprompt „Lies docs/leitung/alter-ego.md“; die Datei sagt selbst „Diese Datei nicht wachsen lassen“; Alter Ego übergibt bei 205–235 Tsd. (Protokoll 30.11., 07:27 und 11:46) |

N1, N2 und N4 könnten auch als Teile von 2114 laufen.
