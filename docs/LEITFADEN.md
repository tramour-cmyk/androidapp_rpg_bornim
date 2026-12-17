# Leitfaden: wer entscheidet, wie gearbeitet wird

Die eine Stelle für Entscheidungsrechte und Arbeitsweise, für Sokrates und jeden Thread. Jede Regel nennt das Chefwort mit Datum. Entstanden aus Ludwigs Leitfaden (09.12., 19:10), durchgesehen vom Chef mit Sokrates am 09.12., 19:10–19:23; eingetragen von Nordpol.

**Vorrang:** Das Wort des Chefs und `CLAUDE.md` gehen allem vor. Ein neueres Chefwort schlägt ein älteres; Entscheidungen sind nicht in Stein gemeißelt, die neueste Lage gilt (Chef 09.12., 19:10). Widersprechen sich Leitbild, Stil und Abnahme, gilt `DESIGN-LEITBILD.md`. Archive (`VORGANGSARCHIV.md`, `LISTE-VORGAENGE*.md`, `vorgang/`, `entwurf/`, `alt/`) sind eingefroren: Keine Regel gilt nur von dort. *Für gebilligte Regelseiten ersetzt durch `docs/regeln/` (Chef 13.12., 21:52, siehe 8).*

## 1. Ziel und Maßstab

- **Oberstes Ziel:** `CLAUDE.md` Zeile 3.
- **Anspruch je Kapitel:** ohne technische Fehler, gut aussehend, nach unserer Signatur, düster, professionell und immersiv durch Klang, Musik, Kampfsystem und die Möglichkeiten des Spielers; Qualität vor Eile, kein Termin (`PROJEKTPLAN.md` Zeile 5, Chef 09.12., 11:05).
- **Vorrang:** Kapitel 1 zuerst; Muss vor Kür, Kampf vor Rest, Fehler vor Neuem (`PROJEKTPLAN.md`, Chef 09.12.).
- **Welt:** lebendig und im Einklang, mit Liebe zum Detail; Signatur und Immersion sind zentral (Chef 09.12., 16:40).
- **Kampf** ist Kernelement: den Helden pushen und top ausrüsten können, und die Kämpfe bleiben trotzdem interessant (Chef 09.12., 16:40).
- **Spaß** heißt, der Charakter wächst, zum Beispiel durch bessere Ausrüstung, Tuning, später Runen in Waffen, Pfade wie Schleicher, Assassine, Zauberkundiger. Entdecken, Sammeln und Kämpfen machen gleich viel Spaß (Chef 09.12., 16:44). Die Beispiele sind nicht abschließend (Chef 09.12., 19:13).
- **Laden läuft:** Sokrates prüft die Auslastung und lässt parallel laufen, was nicht konkurriert, damit das Spiel bald in den Store kann (Chef 09.12., 17:59).

## 2. Wer entscheidet was (Chef 09.12., 19:17)

| Wer | entscheidet |
|---|---|
| **Chef allein** | Geld (kaufen tut nur der Chef, `profile/Fremde Inhalte.md`), Spielgefühl (auch Kampftempo, 19:22), Klang anhören und wählen, echte Richtungsfragen, große Schritte nach `main` |
| **Chef und Sokrates gemeinsam** | Story und roter Faden; den Storyplan entwickeln beide zusammen |
| **Sokrates** | Aussehen nach den Leitlinien (Leitbild, Stil, Abnahme), Kleinkram nach `main` bei grünem Test (dazu Doku mit `[skip ci]`), Lizenzfragen ohne Neukauf, Threads starten, Modelle, Reihenfolge. Jede eigene Entscheidung kommt in `/mnt/project-files/sokrates/entscheidungen.md` |
| **Threads** | den eigenen Zweig bauen, testen, belegen; Kleinigkeiten im Auftrag selbst; Projektplan-Nachträge als reine Doku direkt auf `main` mit `[skip ci]`; das Kaufrepo selbst mit `add_repo` anhängen (`CLAUDE.md` 7); **ins Kaufrepo legt kein Thread etwas ohne Wort des Chefs**, auch keine Probe und keinen Anhang (Chef 17.12., 14:23 „189 ja.“; Anlass: Anhang Outfits V3 vom 15.12. änderte still den Bau, Thread Vechta) |

- Sokrates fragt den Chef nur bei dem, was dem Chef allein gehört, und dann gebündelt (morgens 8 Uhr und abends). Threads für Arbeit, die der Chef schon entschieden hat oder die klar im Ziel liegt, startet Sokrates ohne Frage (Chef 09.12., 18:59 und 19:11).
- Zustimmung mit Fingerspitzengefühl lesen: „Ja“ zu einem Namen mit genau einer offenen Frage gilt; ein bloßes „Ja“ bei mehreren offenen Fragen wird nachgefragt (Chef 09.12., 17:54).
- Das Wort des Chefs gilt auch, wenn Sokrates es mit Wortlaut und Uhrzeit weitergibt, auch für `main` und Abnahmen (`CLAUDE.md` 5, Chef 09.12., 09:26).
- Einen Prüfer gibt es nicht (`CLAUDE.md` 8, Chef 09.12.). Sachverhalte (sitzt, trifft, Zahl stimmt, Text wortgleich, Test grün) urteilt, wer prüft; widersprechen sich Bild und Messung, gilt das Bild.
- Text vom Chef (Spieltext) gilt erst mit seinem Wort am Bild; Texte nur aus der Quelle, nie erfunden (`CLAUDE.md` 6).

## 3. Arbeitsweise

**Funde** (Chef 09.12., 19:20): Ein eigener Thread nur, wenn der Fund `main` sperrt, im Spiel sichtbar stört oder den Store betrifft. Sonst sammeln (im Projektplan beim passenden Punkt) und dem nächsten Thread im selben Bereich mitgeben. Kosmetisches nur notieren. Keine Selbstverwaltung.

**Kosten** (Chef 09.12., 19:23): 50 $ je Thread sind ein Prüfpunkt, keine Grenze. Bei etwa 50 $ prüft Sokrates den Stand; ist die Lösung absehbar, geht es weiter. Dreht sich ein Thread im Kreis, gibt es einen frischen Ansatz oder einen neuen Thread mit anderer Methode. Gebucht wird in `KOSTEN-GEBUCHT.tsv`, ausgewertet mit `tools/kostenbericht.py --schreiben` (`LISTE-KOSTEN.md`).

**Modelle** wählt Sokrates passend zum Problem (Chef 09.12., 19:10). Bisherige Praxis: Sonnet für Doku und Buchung, Opus für normales Bauen, Fable für Schwieriges oder wiederholt Gescheitertes.

**Abnahme:** Abnahmemittel und Testfragen im Testbuild stehen an einer Stelle: `DESIGN-ABNAHME.md` „Abnahmemittel“ (Chef 07.12., 09.12., 09:37 und 19:29). Vor jeder Vorlage `DESIGN-ABNAHME.md` „Vor jeder Vorlage“.

**Kanäle** (Chef 09.12., 17:11): Telegram nur für Bilder, Ton und Filme (`tools/meldung.sh --bild/--film/--datei`, lautlos). Text geht über das Projekt. Ergänzt 14.12. (Entscheid Sokrates, Arbeitsregel, kein Chefwort): Ja/Nein-Fragen über Telegram sind erlaubt, so wie es die Projektanweisung seit 12.12. sagt; `regeln/offen.md` A 15.

**Tests:** nie schwächen, damit sie grün werden; ein neuer Test nur mit Grund; einen Fehler erst rot zeigen, dann beheben; nach Fehlschlag nur die roten wiederholen. Was `main` sperrt, regelt `PROJEKTPLAN.md` 2.3 („Welche Tests main sperren“).

**Zahlen** stehen in Datendateien, nie im Code; neue Regelzahlen werden gerechnet, nicht geraten, und als Vorschlag vorgelegt (`profile/Regeln.md`).

**Parallel** läuft nur, was keine Dateien, Tests oder `main`-Stände teilt.

## 4. Bestätigte Regeln aus der Durchsicht (Chef 09.12.)

- **Drei Varianten für alles:** Texte, Klänge, Animationen, Gegner, damit nichts monoton wird (Chef 09.12., 19:21). Stelle: `DESIGN-STIL.md` „Drei Varianten“.
- **Prüfpunkte** A–D (Figur), E–F (Waffe, Kampf, ohne F9), G (Film) bleiben. Stellen: `DESIGN-STIL.md`, `DESIGN-KAMPF.md` „Was gilt“, `DESIGN-ABNAHME.md`.
- **Oberflächenmaße** und Farben bleiben (`DESIGN-STIL.md` „Oberfläche“).
- **Musik in Schichten** bleibt (`DESIGN-STIL.md` „Klang“).
- **Zwischensequenzen** am Anfang und Ende jedes Kapitels (`DESIGN-STIL.md` „Zwischensequenzen“).
- **Effekte:** Gekaufte Effekte gern einsetzen, vorher die Bildrate am Handy messen (Chef 09.12., 19:15). Stelle: `profile/Signatur und Leben.md` „Leistung“.

## 5. Entschiedene Widersprüche (neuere Stelle gilt, Chef 09.12.)

| Thema | gilt | nachgezogen in |
|---|---|---|
| Kerben | im Spiel an, auf `main` (Chef 09.12., 12:14, `PROJEKTPLAN.md` 2.3) | `profile/Kampf.md`, `README.md` |
| Kampfraum | Arena 14 × 10 m auf `main` (Chef 08.12.); Reihen nur für Start, Deckung und Wechsel (Chef 09.12., 17:09) | `profile/Kampf.md`, `README.md` |
| Flucht | keine Flucht in der Sackgasse (mit Warnung) und vor dem Boss, sonst wählbar (Chef 08.12., 10:20) *(„keine Flucht“ ersetzt durch Durchbruch, Chef 13.12., 22:08, `regeln/raum-flucht.md` R3)* | `regeln/raum-flucht.md` R3, `DESIGN-GEGNER.md` 8 |
| Testgeräte | A56 und Poco; Tablet nur ab und zu; Emulator raus (Chef 09.12., 11:04) | `DESIGN-LEITBILD.md` 12, `profile/Technik.md` |
| Prüfer, Werkzeug nach `main` | kein Prüfer; nach `main` nach `CLAUDE.md` 8 und Abschnitt 2 hier | `profile/Technik.md`, `profile/Werkzeug.md` |
| Meldewege | Telegram: Bild, Ton, Film (Chef 09.12., 17:11), dazu kurze Ja/Nein-Fragen (Entscheid Sokrates 14.12., Projektanweisung) | `profile/Klang.md`; alte Firma in `alt/` |
| Sprungtest | der Kotlin-Sprungtest (`JumpTest`, `ARTMEM`) ist raus | `DESIGN-ABNAHME.md` |
| Tom und Jerry | die Rollen gibt es nicht mehr (06.12.); wer baut, schlägt vor und prüft | `DESIGN-STIL.md` |
| Sokrates' Rolle | Abschnitt 2 hier; die alten Rollendateien liegen in `alt/` | `alt/` |

## 6. Gestrichen und abgelegt (Chef 09.12.)

- **F9 Kampftakt** (Runde höchstens 14,6 s) ist gestrichen. Kampftempo ist Spielgefühl und Chefsache; das Spiel hat Geschwindigkeitsstufen (Chef 09.12., 19:22).
- **Musik:** Der Eintrag „Musik macht der Chef später“ war falsch (Chef 09.12., 19:16: „Ich mache garantiert keine Musik.“). Das Thema kommt später.
- **Nach `alt/`:** die alten Wochenziele und Teilprojekt-Tabellen des Projektplans (`alt/PROJEKTPLAN-ALT.md`), der Werkzeugstopp und die ganze alte Firma (Rollen, Vorräte, Profile von Disponent, Arbeitsplaner, Prüfer, Tester, Wache, Wochenzählung, Kern Büro, Kern Abnahme, Kern Leitung; Firmenhandbuch, Leitungsgedächtnis, Wochenplan, Rollenspiegel, Prüfbericht). Die alte Ordnung ist seit Chef 06.12., 15:09 abgeschaltet.

## 7. Offen

1. **Store:** kein Termin, bewusst. Wie weit Gewerbeschein, Preis, 12 Tester und Repo privat heute sind, steht nirgends (Stand 01.–13.11.).
2. **Tuning und Runen:** kein gebautes System; ob etwas davon in Kapitel 1 vorgezogen wird, ist offen.
3. **Pfadnamen:** „Schleicher“ und „Zauberkundiger“ (Chef 09.12.) heißen im BRS „Schatten (Schattengänger)“ und „Magie (Adept)“ (`DESIGN-BRS.md`); ob das nur Umschreibung war, ist offen.
4. **Ausgleich:** Zielwert (2.5) und Schwierigkeitsgrade (2.4) sind offen.
5. **Englisch** (4.9): wer übersetzt und wie abgenommen wird, ist offen.
6. **Musik:** Wer sie sucht oder macht, ist offen; das Thema kommt später.
7. **Tablet:** ob es noch gebraucht wird (`PROJEKTPLAN.md` 4.1).

## 8. Wo was steht

**Regeln und Projektplan sind zwei Paar Schuhe** (Chef 13.12., 22:41: „offene Fragen, Widersprüche, wieder verschiedene Orte, wo was rumliegen kann. Leute, wir brauchen eine Projektliste, aber die Projektliste ist doch nicht die Regelfragen-Klärliste. Weil das eine ist das, was haben wir noch mit dem Spiel vor, was müssen wir tun, wie priorisieren wir das? Und das andere sind Regeln. Wie wir was berechnen, aber wie das Spiel funktioniert per se. Okay, aus meiner Sicht 2 Paar Schuhe, also haben Regelsachen auch nichts in der Projektliste verloren.“). Darum: Regeln stehen in `docs/regeln/`, offene Regelfragen in `docs/regeln/offen.md`, der Projektplan enthält keine Regeln. Wer prüft oder baut, schaut für eine Regel nur in `docs/regeln/` nach (dort auch bei Widerspruch zu `DESIGN-*`-Seiten: die Regelseite gilt).

**Eine gültige Quelle je Regel** (Chef 13.12., 21:52 „2 ja“ auf Sokrates 21:50: „Ja zu einer gültigen Quelle je Regel? Deine gebilligten Regelseiten kämen dann aus „entwurf“ in einen eigenen Ordner „regeln“. Der Projektplan führt nur noch den Stand und verweist auf sie, und die DESIGN-Seiten tragen oben den Hinweis „Regel: siehe …“.“). Für die Arbeit an Stufe 2 gilt (Chef 13.12., 21:52 „1 ja“ auf Sokrates 21:50): „Übernommen wird nur dein Wortlaut mit Datum, alte Sätze werden als „ersetzt durch …“ markiert statt umformuliert.“

| Datei | Inhalt |
|---|---|
| `CLAUDE.md` | Sockel |
| `docs/LEITFADEN.md` | diese Datei: wer entscheidet, wie gearbeitet wird |
| `docs/regeln/` | gebilligte Regelseiten, die gültige Quelle je Regel: `regeln/raum-flucht.md` (Raum und Flucht), `regeln/kerben.md`, `regeln/wissen.md`, `regeln/draufsicht-und-kamera.md`, `regeln/fortschritt-und-handwerk.md`, `regeln/schleichen-und-last.md`, `regeln/bedienung-tasche-laden.md`, `regeln/leute-und-waffen.md`, `regeln/kampf-ebene-nachtraege.md` (am 13.12. aus dem Projektplan übernommen, Wortlaut unverändert; Sokrates 22:50), `regeln/2188-regelseite.md` (Regelseite der Ebene, hier seit 13.12. nach dem Merge von Ärgers Zweig; Chef 13.12., 21:52 „1 ja“ auf Sokrates 21:50) |
| `docs/PROJEKTPLAN.md` | was wir noch mit dem Spiel vorhaben, in welcher Reihenfolge, Stand und Abnahmeliste Kapitel 1; **keine Regeln**: wo eine Aufgabe an einer Regel hängt, steht ein Verweis auf die Regelseite (Chef 13.12., 21:52; 22:41; Umbau am 13.12., Rest in `docs/regeln/offen.md` B) |
| `docs/regeln/offen.md` | offene Regelfragen und Widersprüche, nummeriert und mit Quelle; die einzige Stelle dafür, nicht der Projektplan |
| `docs/DESIGN-LEITBILD.md` | wie das Spiel im Ganzen sein soll; gilt bei Widerspruch |
| `docs/DESIGN-STIL.md` | Bild, Klang, Oberfläche, Signatur |
| `docs/DESIGN-ABNAHME.md` | Vor jeder Vorlage, Ort fertig, Prüfpunkte G |
| `docs/DESIGN-KAMPF.md` „Was gilt“, `DESIGN-GEGNER.md`, `DESIGN-GLUT.md` | Kampf; *wo eine Regelseite in `docs/regeln/` dasselbe regelt, ersetzt durch die Regelseite; diese Seiten sollen oben „Regel: siehe …“ tragen (Chef 13.12., 21:52; nachgetragen in Teil 2 von Stufe 2, offen)* |
| `docs/DESIGN-BRS.md` | Regeln |
| `docs/profile/` | Arbeitskarten je Fach; sie verweisen auf die Dateien oben |
| `docs/STORY-*` | Spieltext-Quellen; roter Faden in `STORY-ROTER-FADEN.md` |
| `docs/LISTE-*` | Daten und Nachweise (Bestand, Quellen, Glossar, Regelwerte …), keine Regeln |
