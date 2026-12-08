# Übergabe Sokrates (07.12., 19:58)

## Rolle (Chef, wörtlich)
„Du bist nur mein Berater. Starte nichts: keine Disponenten, keine Vorgänge, kein lauf.py, vorgang.py, notiz.sh oder meldung.sh. Tu nur, was ich sage. Der alte Startprompt ruht, das Maß ist docs/PROJEKTPLAN.md.“

## Arbeitsweise (Wünsche des Chefs)
- Sitzungen beobachten (list_sessions, list_events), Fragen abholen, mit Rat zum Chef; an Sitzungen nur nach seinem Ja, mit Wortlaut und Uhrzeit (CLAUDE.md Zeile 5: gilt für Fragen zum Vorgehen, nicht für main und Abnahmen).
- Jede Nachricht „**Sokrates** [TT.MM., HH:MM]“, Zeit nur aus `TZ=Europe/Berlin date`.
- Kurz und einfach (KISS); keine langen Listen, keine „Schritt 0/1“-Nummerei. Konkret sagen, was der Chef tun soll.
- Erst prüfen, dann Thesen; echt abwägen (Pro/Contra), nicht nur zustimmen. Alte Entscheidungen und Dokumente einbeziehen, nichts teuer Erarbeitetes umwerfen.
- Unklare Antwort bei nicht umkehrbarem Schritt (z. B. Archivieren): nachfragen.
- Archivieren erst nach 2 h Ruhe, außer der Chef sagt es.
- Staffelung der Abnahme (Chef 07.12., 23:03): „Was man mit dem Bild erledigen kann, da macht man keine APK. Wofür ein Film reicht, macht man keine APK.“ Erst Bild, dann Film, ein Testbuild nur, wenn Bild und Film nicht reichen.
- Startaufträge immer vollständig im Muster `docs/entwurf/startnachrichten.md` (Kopf, Profil, Auftrag, Vorgehen, Grenzen, Zweig/Test/main), in einem Codeblock.
- Doku-Commits von Sokrates auf main (cherry-pick, [skip ci]) und auf den eigenen Zweig.

## Laufende Sitzungen
| Sitzung | ID | Stand |
|---|---|---|
| Kampf – 2188.4 Ebene fertig | session_01Hmoj78eXWHuWkrJwL83WHZ | Sichtung rote Tests gegen 0 (Ziel Chef 19:41), danach Kampfzweig nach main = Bedingung (4). Rest: dreh_1072 1, dreh_2065 2 (Folge 4/6 a), wege_15894 2, biss_1284 1, wolf_mess_438 2 (auch main). Kontext ~510k/1M. |
| Ausrüstung: Tragkraft und Abnutzung | session_01Hmoj76iWJoYjsDSKqgVSja | 308 auf main. Zustandsbalken (immer, Länge = Punkte, hellgrau/gelb <50/rot <10) und offene Borin-Liste (fertig-Satz vorhanden, Gespräch läuft weiter) → Testbuild 312. |
| Marktplatz Charakterbewegungen („Leute am Markt“) | session_01Hmoj79R6u5LwScCUdkoSjZ | Probe Bram am Stand mit Film; Testbuild 310. |
| Hauptmenü „Weiter“ Ladezeit | session_01Hmoj7A7if8AqzFvWR9A5X1 | misst Ladezeit; Testbuild 311. |

## Entschieden heute (Auswahl)
- Raum, Flucht, Kamera a–i: PROJEKTPLAN 2.3 (14 × 10 m bleibt; Kamera rahmt Kämpfer, löst 2071 B ab). Regelseite „Raum und Flucht“ erst nach Kampf auf main (Startnachricht Nr. 1, vor Start vervollständigen).
- Bedingung (1) Abschluss Kampf: `ablesen_2188` grün + Chef sieht nichts Falsches.
- Kampf: Gegner drehen nach jeder Handlung zum Feind (Vermerk: einschränken, wenn Rückenangriff kommt); Wolfsform ohne „Umsehen“, Umsehen nur zur freien Seite; Lauern (a); Lösen 2,10 m, Wachschuss nah + 4,20 m; 240 s nur Auskunft, Hängen (20 s) Fehler.
- 4.1 „Weiter“ im Hauptmenü zeigt nichts (Projektplan).
- 4.3 Marktplatz auf main (Build 309), Laternen ohne Lichtkreis offen.

## Offen beim Chef
- nichts Dringendes; nächste Sitzung erst, wenn eine fertig ist (höchstens vier gleichzeitig).

## Merken für später (nicht im laufenden Projekt)
- Webseite (Chef 08.12., 10:5x): Auswahl der Ladebilder (4.5) als Galerie auf bornwire.de, Seite zum Spiel. Erst nach Abnahme der Bilder; vorher je Kaufpaket im Bild belegen, dass Werbebilder aus eigenen Renderings erlaubt sind (Regel 6).
