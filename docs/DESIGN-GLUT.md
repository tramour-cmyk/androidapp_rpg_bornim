# Kerbensystem: Kampfregeln zum Bauen (930)

**Regel: siehe** `docs/regeln/raum-flucht.md` (Raum und Flucht) und die Regelseite der Ebene `docs/regeln/2188-regelseite.md`. Wo eine Regelseite dasselbe regelt, gilt die Regelseite (Chef 13.12., 21:52 „2 ja“, `docs/LEITFADEN.md` 8).

**Gespräch Chef 01.12.:** Bewegung, 26 Funde, Abstände (entschieden 11:42) in `docs/gespraeche/2026-12-01-kampfregeln.md`.

Sokrates, 14.11., 20:12. Ein Regelwerk für Jerry, Tom, Homer und Diogenes: was gebaut wird, in welcher Reihenfolge, woran man es prüft. Der Gesprächsverlauf mit dem Chef, die Vorbilder, beide Rechnungen und alle verworfenen Wege stehen in [Aktionspunkte](DESIGN-AKTIONSPUNKTE.md); was hier steht, ersetzt die Regelseite 930 in [Kampf](DESIGN-KAMPF.md) („Entwurf zur Entscheidung: Handgemenge und Abstand“). **Stand 16.11.:** Bau Stufe 0 bis 2 entschieden (930 A, 14.11., 20:19) und gebaut (930.5, 930.6, 1266), ab Build 291, auf `main`, im Spiel ausgeschaltet (`kerbe.an` aus, nur in den Proben an; Sokrates 2166) *(ersetzt: Kerben sind im ganzen Spiel an seit Testbuild 313, abgenommen Chef 09.12., 12:14 („… Fertig;-)“, `PROJEKTPLAN.md` 2.3 „Kerben am Gerät“))*; einzeln entschieden 1260 D (Name), 1288a A (Verstreichen), 1288b A (Lesen spürbar), alles im Vorgangsarchiv. Die übrigen Zahlen und Regeln hier sind Entwurf, bis der Chef sie am Spiel beurteilt.

Vom Chef schon gesagt: Aktionspunkte ja (14.11., 00:25); Richtung „Lesen, Planen, Antworten“ gefällt (10:20); Ansage nicht immer mit Ziel, gekoppelt an Werte (11:18). **Name 1260 D** (15.11., 10:07): die Punkte heißen **Kerbe / Notch** (im Entwurf „Glut“); ungeschlagene Kerben **verstreichen** / Lapse (Homer 1265). Dateinamen (`DESIGN-GLUT.md`, `glut2.py`, Code `glut`) bleiben, bis Jerry den Code umbenennt (1266). Im Handbuch nie „Aktionspunkte“ (Chef 14.11., 22:49).

## 1. Was das System will

**Jede Runde ist ein kleines Rätsel in drei Schritten:**

1. **Lesen:** der Gegner sagt an, was er vorhat. Wie viel man davon sieht, hängt am Helden (Wahrnehmung, Spähen).
2. **Planen:** der Spieler schlägt drei Kerben: Weg, ein Tun, der Rest vertieft das Tun oder geht in eine Haltung.
3. **Antworten:** im Zug des Gegners löst die Haltung von selbst aus; dazu der Ring als Geschick der Hand.

**Warum das einen Preis gewinnen kann (der Platz in der Szene):** Clair Obscur: Expedition 33 hat 2025 gezeigt, dass Rundenkampf mit Ausweichen und Parieren im Takt die Leute fesselt; Sea of Stars hat das Brechen angesagter Zauber populär gemacht, Into the Breach und Slay the Spire das offene Rätsel durch Ansagen. Alle drei belohnen **entweder** die Hand **oder** den Kopf. Wir verbinden beides: der Kopf entscheidet vorher, wie viele Kerben im Gegnerzug warten, die Hand entscheidet im Ring, wie gut sie wirken. Und **Lesen ist eine Fähigkeit des Helden**, nicht nur des Spielers: ein Kräutersammler mit scharfen Augen sieht mehr von dem, was kommt, als ein Wachsoldat. Information als etwas, das man im Rollenspiel steigert, kenne ich aus keinem Handy-Rollenspiel. (Vorbilder aus eigener Kenntnis; Quellen zu XCOM, Jagged Alliance, Pathfinder, Descent in [Aktionspunkte](DESIGN-AKTIONSPUNKTE.md).)

**Vier Maße für jede Regel** (Chef 10:21): gut, tragfähig, ausbaufähig, in Bild und Klang umsetzbar. Dazu das Leitbild: kein Kampf langweilig, echte Wahl, Grinden darf man, muss man nie.

## 2. Begriffe (ins Glossar nach Entscheid)

| Begriff | Bedeutung |
|---|---|
| **Kerbe** / Notch | die Währung eines Zugs; drei je Zug, ganze Zahlen; jede Tat schlägt eine Kerbe (1260 D) |
| **Freier Schritt** | Schritte ohne Kerbe, nach Tempo (Chef 01.12., 11:42) |
| **Tun** | die eine Handlung je Zug (Schlag, Schuss, Wurf, Zauber, Kampfhandlung) |
| **Vertiefen** / Deepen | übrige Kerben ins Tun, macht es stärker (im Entwurf „Nachlegen“) |
| **Haltung** | übrige Kerben für den Gegnerzug: Gegenschlag, Wachschuss oder Wehr |
| **Antwort** | eine Kerbe der Haltung, die auslöst |
| **Verstreichen** / Lapse | ungeschlagene Kerben verstreichen mit dem Zug (im Entwurf „Verglimmen“; Homer 1265) |
| **Goldkerbe** / Gold Notch | einmal je Kampf eine vierte Kerbe (im Entwurf „Funke“) |
| **Lauern** | Haltung eines Gegners: wer heranrückt, läuft in seinen Schlag |
| **Ansage lesen** | wie viel der Held von der Ansage sieht (Stufe 0–3) |
| **Großer Schlag** | Gegnerhandlung für 2 Kerben, immer mit Ring |
| **Abstand** | nah, mittel, fern aus Sicht der Figur am Zug; dazu der Zustand **gebunden**; Weg in **Schritten** (`DESIGN-GEGNER.md` 1, Chef 01.12., 11:42) |
| **Taumeln** | nur nach Regel 19; anderes Taumeln trennt `LISTE-GLOSSAR.md` 5 (Sokrates 2166) |

„Rückschritt“ (Antwort nach perfektem Ring) und „Eilschritt“ (Fertigkeit) sind verworfen, um Zusammenstöße mit Ausweichen und freiem Schritt zu vermeiden.

## 3. Regeln des Helden

1. **Drei Kerben je Zug.** Nie weniger als 1: Umreißen und Netz nehmen je 1, stapeln aber nicht darunter. Betäubt: Zug fällt aus wie heute.
2. **Freier Schritt nach Tempo**, einmal je Zug: schnell 6 Schritte, normal 3, langsam 0 (Tempo aus Gewandtheit und Last, `DESIGN-BRS.md`); je Kerbe 3 weitere Schritte; ein Schritt 0,7 m (Chef 01.12., 11:42; Zahlen 2188 Regelseite, Chef 02.12., 13:14; vorher 2/1/0 und 1 Kerbe je Schritt aus der Zeit der Felder).
3. **Lösen** aus nah kostet 1 und gibt keinen neuen freien Schritt; ein noch nicht genutzter darf danach gegangen werden. Ein schneller naher Gegner setzt nach (Schlag mit Ring), außer die Haltung ist Wehr.
4. **Abstand:** nah, mittel, fern (`DESIGN-GEGNER.md` 1); ein Kampf beginnt auf Abstand, beim Überfall nah, nach Schleichen wählt der Held (930 Regel 8). Fliehen heißt, den Rand der Arena erreichen (Chef 01.12., 11:42). *Ersetzt durch R4: „Fliehen heißt, einen Ausgang zu erreichen.“ (Chef 08.12., 10:20: „R1–R5 so“; `docs/regeln/raum-flucht.md`).*
5. **Platztausch** in der eigenen Reihe kostet den freien Schritt (wie heute der Wechsel); nur mit Grund, nacheinander (Chef 01.12., 11:12, Punkt 4).
6. **Ein Tun je Zug für 1 Kerbe.** Schwere Handlungen kosten 2 (Tun mit festem Vertiefen, ohne dessen Schadensplus): Glutstrahlen, Flammenfächer, Glutkugel, Wuchtschlag, Schädelstoß, Durchschlag, Zwei auf einmal, Schildstoß.
7. **Übrige Kerben frei teilen:**
   - **Vertiefen:** je Kerbe +25 % Schaden auf das Tun dieses Zugs (930.5: 15 % zu schwach, 20 und 25 % erfüllen das Maß, 25 % am ausgeglichensten).
   - **Haltung**, eine Art je Zug, Zahl = übrige Kerben, beim Planen gewählt, löst von selbst aus:
     - **Gegenschlag** (Nahkampfwaffe): kommt ein Gegner nah heran oder schlägt ein naher Gegner zu, schlägt der Held vorher.
     - **Wachschuss** (Fernwaffe, Angriffszauber mit Mana): rückt ein Gegner einen Schritt vor, schießt der Held vorher (Chef 01.12., 11:42).
     - **Wehr:** je Kerbe ein Schlag gegen den Helden mit Ungunst (−25), bis zum eigenen nächsten Zug; gegen große Schläge läuft dazu der Ring langsamer (perfekt leichter).
   - Gegenschlag und Wachschuss: **halber Schaden, nie kritisch**, ab Geselle der Fertigkeit voll.
   - Haltung verfällt mit dem eigenen nächsten Zug.
8. **Antworten lösen keine Antworten aus.** Ein Gegenschlag, der tötet oder taumeln lässt, bricht den Angriff ab.
9. **Höchstens zwei große Schläge je Runde**, jeder mit Ring; einen dritten gibt es nicht (Chef 01.12., 11:12, Punkt 9).
10. **Kleines frei:** Waffe wechseln, einmal je Zug. Andere Pfeile oder Bolzen einlegen kostet 1 (Chef 01.01. und 02.01., 00:07). **Trank** trinken oder geben kostet 1 (ist kein Tun: Trank, Schlag und eine Haltung gehen in einem Zug).
11. **Kraft schöpfen** (einmal je Kampf) kostet 1. Einschüchtern und Hinterhalt zu Beginn kosten nichts.
12. **Goldkerbe** ab Heldenstufe 4, einmal je Kampf: entsteht durch einen perfekten Ring oder wenn das Leben unter die Hälfte fällt; gibt im nächsten Zug eine vierte Kerbe.
13. **Fliehen** kostet alle übrigen Kerben (Chef 01.12., 11:12, Punkt 10), Probe wie heute, nie vor einem Boss; ein schneller naher Gegner setzt nach *(außer er hat schon frei geschlagen; ohne freien Weg Durchbruch: `regeln/raum-flucht.md` R3, (5a) 14.12.)*.
14. **Abwehr-Taste entfällt:** alles in Wehr ist die Abwehr. **Decken** wird eine Haltung des Wächters (ab Kapitel 2).

## 4. Regeln der Gegner

15. **Gewöhnliche Gegner 2 Kerben, Bosse 3**, freier Schritt nach Tempo wie der Held. Bosse: ein Tun und eine Sonderregel; ihre dritte Kerbe zeigen sie offen als **„holt aus“**.
16. **Großer Schlag = 2 Kerben = Ring** (1048 A); kleine Schläge ohne Ring.
17. **Lauern** (übrige Kerben eines Gegners mit Speer oder Kampfgeschick): hält einen Zug; wer heranrückt, läuft in den Schlag; danach greift der Lauernde selbst an. Lauernde ducken sich nicht: **Fernkampf ist die Antwort auf Lauern.**
18. **Langsame Gegner haben ein Mittel auf Abstand** (Wiedergänger ruft Nachschub, Schnecke spuckt Säure aus fern), damit Abstand halten nie endlos geht.
19. **Brechen:** Zurückdrängen, Netz verbrennen und Taumeln lassen einen angesagten großen Schlag ins Leere gehen, ebenso eine angesagte Heilung (Grak, Schamane). **Taumeln:** ein Gegner taumelt, wenn er seit seiner Ansage ein Fünftel seines Lebens verloren hat; jeder Schaden zählt; nur bei angesagten großen Schlägen (1352a A, Chef 16.11., 10:15; Urteil im Kampf) und angesagten Heilungen (Chef 28.12., 15:43, Daumen auf „Soll man die Heilung der Gegner so verhindern können?“). Das Feld `breakable` der Ansage gibt es schon (`mars.gd` `_intent`).
20. **Täuschen:** nur drei Arten (Goblin-Späher, Grimmzahn, Grak) sagen einen großen Schlag an und führen einen kleinen; nie umgekehrt (Chef 01.12., 11:12, Punkt 8). Bei Grimmzahn und Grak ist das Täuschen ein fester Teil ihrer Reihenfolge (Sokrates 2166). Erkennbar erst mit Ansage lesen Stufe 3.
21. **Je Art eine eigene Frage** an den Spieler: Tabelle „Gegner im Glutsystem“ in [Aktionspunkte](DESIGN-AKTIONSPUNKTE.md). Kurz: Wölfe Gegenschlag, Wiedergänger Abstand und Wachschuss, Kobold nicht anrennen, Späher Weg kostet, Spinne Ring, Fledermaus Schlag und Gegenschlag (nicht reines Warten: 930.5, Kräutersammler 39 statt 98 Siege je 100), Krogg ausweichen statt abfangen, Grak Reihenfolge.
22. **Gemischte Begegnungen** (Wolf mit Späher, Kobold mit Schamane): zwei Rezepte, die sich widersprechen.

## 5. Ansage lesen (neu, Chef 11:18)

Die Ansage zeigt nicht immer alles. Vier Stufen:

| Stufe | Der Spieler sieht | Bild im Chip |
|---|---|---|
| 0 | nur, **dass** etwas kommt | `!`, kein Ziel (1288b A; Sokrates 2166) |
| 1 | die **Art** (Biss, Netz, Hieb …) | Zeichen der Art |
| 2 | Art und **Ziel** | Rand in der Farbe des Angezielten (heute so gebaut) |
| 3 | dazu die **Kerben** des Gegners und **Täuschung** | rote Kerben, durchgestrichenes Zeichen bei Täuschung |

- **Lesewert des Helden** = Wahrnehmung (Grundwert) und Spähen (Fertigkeit); `DESIGN-BRS.md` sagt schon: „Wahrnehmung verstärkt Spähen beim Entdecken“. **Gegenwert** je Art („undurchschaubar“): Tiere niedrig, Goblins mittel, Bosse hoch. Gerechnet in 930.5: **Lesewert** = Wahrnehmung + Spähen/5; **Gegenwert** Tiere 1, Säureschnecke 2, Goblins und Kobold 3, Untote 4, Krogg und Grimmzahn 6, Grak 8; **Stufe** = 2 + ⌊(Lesewert − Gegenwert)/4⌋, begrenzt auf 0 bis 3, Spähen ab Geselle +1 (Sokrates 2166).
- **Wirkung:** wer mehr sieht, spart Kerben gezielt; wer wenig sieht, legt sie als Versicherung in Wehr. Die Rechnung von Fassung 2 zeigt, dass beides trägt (keine Spielweise immer vorn).
- **Gewinn für die Herkünfte:** Jägerkind und Kräutersammler (Wahrnehmung und Spähen) lesen besser. **Aber (930.5):** im Autopiloten bringt Lesen nur 2 bis 5 Siege je 100, weil die Ansage allein zwischen Wehr und Gegenschlag entscheidet und die nah beieinander liegen. **Entschieden 1288b A (Chef 16.11., 06:56):** Stufe 0 zeigt nur `!`, auch bei großem Schlag (Größe ab Stufe 1); Gegenschlag gegen großen Schlag steht offen (Gunst 25, ein Viertel mehr Schaden), Wehr wirkt gegen kleine Schläge nur zu 60 %. Gerechnet (`glut2_lesen.py`): Lesen Stufe 3 statt 0 bringt im Mittel 10 Siege je 100 mehr (vorher 1), bis 40; Runden gleich, Siege insgesamt 1 je 100 weniger, Krogg-Maß erfüllt.
- **Wachsen:** Kräutersammler und Jägerkind beginnen mit Spähen; Geselle (ab 25) erreicht es in Kapitel 1 nie (444: höchstens 14–21 auf Stufe 6; Sokrates 2166); später Ausrüstung (Späherhaube) und Pfad (Waldläufer liest Tiere immer auf 3).
- **Stärkstes Gegenargument:** Stufe 0 fühlt sich wie Strafe an, der Spieler sieht weniger als heute. **Antwort:** Stufe 2 ist heute; der Durchschnittsheld beginnt dort gegen Tiere, nur gegen Bosse und Täuscher sieht er weniger, und genau dort ist das Nicht-Wissen Spannung.

## 6. Wachsen

| Quelle | Was sie ändert | ab |
|---|---|---|
| Fertigkeit, Anfänger | Tun, alle drei Haltungen, Antworten halb | Kapitel 1 |
| Fertigkeit, Geselle | Kampfhandlung (heute gebaut), Antworten voll | nicht in Kapitel 1 (444: höchstens 14–21 auf Stufe 6, Geselle ab 25; Sokrates 2166) |
| Fertigkeit, Meister | die leichte Handlung wird stärker | Kapitel 2, Pfad |
| Fertigkeit, Großmeister | Meisterzug einmal je Kampf für 0 | Pfad |
| Nicht-Waffen, Geselle | Ausweichen: ein freier Schritt mehr (Chef 01.12., 11:42); Schild: Schildstoß, Wehr auch für den Nachbarn; Alchemie: ein Trank je Kampf für 0; Leichte Rüstung: Lösen für 0; Schleichen: Abstand zu Beginn wählen; **Spähen: Ansage +1 Stufe** | nicht in Kapitel 1 (wie Fertigkeit, Geselle; Sokrates 2166) |
| Heldenstufe | Größenordnung (Modell D), Goldkerbe ab 4 | Kapitel 1 |
| Pfad | bricht genau eine Regel (Tabelle in [Aktionspunkte](DESIGN-AKTIONSPUNKTE.md); geändert: Berserker zweites Tun nach Treffer; Scharfschütze Vertiefen über zwei Züge nur für den Zielschuss, vor dem Bau rechnen) | Kapitel 2 |
| Ausrüstung, Tränke | Ausnahmen auf Zeit (Stiefel des Läufers, Eiltrank, Trank der Wachheit) | Kapitel 1 nur Eiltrank |
| Team | Bollwerk, Helfen, Herausziehen, Zange, Wache für den Partner, Zusammenspiel | Kapitel 2 |

**Nie mehr als drei Kerben als Grundzahl** (BRS: keine großen Zahlenaufschläge, „du wirst, was du tust“).

## 7. Bedienung (Hochformat)

1. **Ein Tipp auf den Gegner** = Weg und Tun; die übrigen Kerben gehen in die vorgeschlagene Haltung: nah Gegenschlag, fern Wachschuss, gegen einen angesagten großen Schlag **oder einen Gegner, der aus fern schießt** (Chef 01.12., 11:42), Wehr (930.5: gegen Wolf mit Späher war Gegenschlag der falsche Vorschlag, Kräutersammler 42 statt 66 Siege je 100 mit Wehr). Wer nichts plant, spielt wie heute mit einem Tipp. *Ersetzt durch (6) (Chef 13.12., 22:09 „Ja zu deiner Nummer 2 zur Vorschau bei jedem Tipp“): ein Tipp auf Gegner, Platz oder Handlung zeigt nur die Vorschau (Kosten in Kerben, Rest, Chance, Weg); ausgelöst wird mit „Bestätigen“ (der frühere Knopf „Angriff“) oder einem zweiten Tipp auf denselben Gegner oder Platz.*
2. **Zweiter Tipp** (kurz auf den Helden; lang drücken zeigt Name, Herkunft, Waffe und Wirkungen, K1-087): drei Symbole am Daumen (Gegenschlag oder Wachschuss, Wehr, Vertiefen), der Vorschlag vorgewählt; je Tipp auf ein Symbol wandert eine Kerbe dorthin.
3. **Vorschau** vor dem Bestätigen: Ziffern „1“, „2“ über den Figuren in Schlagfolge.
4. **Immer sichtbar:** großer Schlag (goldener Rahmen), „lauert“ (Speerspitze); Kerben des Gegners nur auf Stufe 3 und beim Antippen.
5. Knopfzeilen heute (`kampf_ui.gd` 951–990; *seit (6) heißt „Angriff“ im Kerbensystem „Bestätigen“*): Angriff, Können, Tasche, Wechsel bleiben; **Abwehr wird Haltung**; Flucht, Auto bleiben.
6. **Held Auto** spielt mit dem Vorschlag aus 1; Söldner Auto ebenso.

## 8. Bild und Klang

Nach 1260 D (15.11.): Kerbholz statt Feuer, damit die Punkte sich von Glutkugel, Glutstrahlen, Flammenfächer, Funkenpfeil trennen. Bestand und alte Fassung mit Glut in [Aktionspunkte](DESIGN-AKTIONSPUNKTE.md) („Bild und Klang zum Glutsystem“) und in Git (vor 15.11.). Für den Bau (1266):

- **Kerbmarken:** drei leere Plätze im Fußring (`kampfort.gd` 1337) wie am Kerbholz; jede Tat schlägt eine Kerbe: schwarzer Schnitt mit Goldrand (Tuschelinie, Gold als einziger Glanz). Vertiefen: die Kerbe wird tiefer, das Gold zieht zur Waffe. Haltung: Kerbe bleibt offen mit Zeichen (Klinge, Pfeilspitze, Schild). Antwort: der Goldrand blitzt im Augenblick des Schlags. Ungenutzt: die leeren Plätze verstreichen am Zugbeginn (vergehen still, ohne Schnitt).
- **Gegner:** Kerben rot (Stil 16), „holt aus“ als dritte Kerbe an Faust oder Waffe, Täuschung durchgestrichen.
- **Goldkerbe:** der Leuchtfunke über dem Kopf (`held.gd` 73) sinkt zum Fußring und wird die vierte, ganz goldene Kerbe.
- **Klang:** Kerbe schlagen ein trockener Schnitt in Holz; Vertiefen ein tieferer Schnitt je Kerbe; Haltung setzen neu (Klinge in Stellung, Sehne gespannt, Schild hoch, echte Aufnahmen, je drei Varianten); Antwort ein heller Schlag; Verstreichen leise; Goldkerbe ein Systemklang; **Ring daneben** bekommt einen dumpfen Treffer (heute stumm). Kein Knistern, Fauchen, Zischen.
- **Musik in zwei Ebenen** (Boss holt aus, Leben unter der Hälfte): eigener Vorgang nach Kapitel 1, nicht Bedingung.

## 9. Was Kapitel 1 braucht

**Ja:** Regeln 1–14 außer Decken; Gegner 15–21 für die Arten von Kapitel 1 (Riesenratte, Wolf, Grimmzahn, Wildschwein, Hundertfüßer, Spinne, Fledermaus, Riesenegel (Sokrates 2166), Goblin, Späher, Kobold, Schamane, Skelett, Wiedergänger, Grabhund, Schnecke, Krogg, Grak); Ansage lesen Stufe 0–3; Wachsen bis Geselle und Goldkerbe; Bedienung 1–6; Bild und Klang ohne Musikebenen; Eiltrank.

**Später:** Team (Kapitel 2, Garrick), Pfadregeln, Meister und Großmeister, Kampfort-Merkmale mit Kerben-Handlung (Baustein 3), Musik in zwei Ebenen, Pfeilarten und Munition, Feuerwand und Blitz.

## 10. Bauplan

*Stand: Kerben sind im ganzen Spiel an seit Testbuild 313, abgenommen Chef 09.12., 12:14 („… Fertig;-)“, `PROJEKTPLAN.md` 2.3 „Kerben am Gerät“); der Schalter steht an (`tools/sim444/werte.json` „kerbe“ „an“: true).*

Je Stufe ein Prüfpunkt; die nächste beginnt erst, wenn der vorige geprüft ist. Kosten nach dem, was ähnliche Vorgänge gekostet haben (709.1 Bisse 75 $, 1072 Laufwege 30 $, 930.3 Rechnung 9 $); Schätzung, keine Zusage.

| Stufe | Was | Wer | Prüfpunkt | Kosten |
|---|---|---|---|---|
| 0 | **Rechnung ergänzen** (`tools/sim444/glut2.py`): Kobold, Spinne, Fledermaus, gemischte Begegnungen, Ansage-Stufen mit Lesewert, Täuschen; Zahlen für Gegenwert und Vertiefen | Sokrates oder Jerry | keine Herkunft unter 15 Siegen je 100 gegen Krogg (Stufe gleich), keine feste Spielweise in mehr als einem Viertel der Fälle 3 Punkte vorn, Runden höchstens wie heute | 5–10 $ |
| 1 | **Regelkern** in `mars.gd` hinter einem Schalter (alter Kampf bleibt bis zur Abnahme): Kerben-Haushalt, freier Schritt, Lösen, Tun, Vertiefen, Haltung, Antworten, zwei Ringe, Goldkerbe, Fliehen; Gegner 2/3 Kerben, großer Schlag, Lauern; Werte in `werte.json` statt im Code (wie 1049) | Jerry | Kerntests je Regel (je Regelnummer oben ein Test), Rechnung im Spielcode gegen `glut2.py`: Sieg und Runden je Fall ±3 | 30–50 $ |
| 2 | **Bedienung und Kerbmarken** im Kampfort: Fußring, Daumenmenü, Vorschau, Zeichen der Haltung, Verstreichen | Jerry | Film in der Vorschau am Rechner, so gebaut, wie es ins Spiel kommt (Bekannte Fehler 3): Wachsoldat gegen zwei Wölfe, drei Runden; Rundenzeit nicht länger als heute (F9) *(Maß ersetzt: F9 ist gestrichen, `DESIGN-KAMPF.md` Z. 40; Chef 09.12., 19:22)* | 40–60 $ |
| 3 | **Ansage lesen und Gegner**: Stufen im Chip, rote Kerben, „holt aus“, „lauert“, Täuschen, Brechen; Mittel der Langsamen | Jerry, Wortlaute Homer | Bild je Stufe 0–3 an einem Gegner; Film Krogg „holt aus“ | 20–30 $ |
| 4 | **Klang und Effekte** nach 8 | Jerry | Film mit Ton, eine Runde mit jeder Antwort und einer Goldkerbe | 20–30 $ |
| 5 | **Eingebungen und Texte**: erste Haltung, erstes Lauern, erstes Täuschen, Warten gegen Fernkämpfer; Namen im Spiel | Homer, Einbau Jerry | Texte in `STORY-BRS-KAMPF.md`, Marken wie `[930.glut.haltung]` | 5–10 $ |
| 6 | **Testbuild** mit Prüfliste: Handyfragen je Gebiet (Wald Wölfe, Höhle Krogg, Graks Halle) | Jerry, Prüfliste gegengelesen Tom | Test des Chefs | Build |

**Zusammen grob 120–190 $.** Was dabei wegfällt oder sich mitändert: 709, 709.1 (Bisse) und 1072 (Plätze und Laufwege) werden auf die Abstände nah, mittel, fern (`DESIGN-GEGNER.md` 1; Chef 01.12., 11:42) gebaut, nicht vorher (Halt Chef 13.11., 23:35); 1043 Sprung, 1032 Treffer, 1068 Ring beim eigenen Schlag, 931 Wolf und 1000 Graks Ausholen hängen an Stufe 1 und 3; Simulation 444 bekommt das Kerbensystem als Kampfmodell.

## 11. Schnittstellen im Code (heute, auf `main`)

*Stand 16.11.; Zeilennummern nicht nachgeprüft.*

- Ansage: `regeln/mars.gd` 239–264 `_intent(id, de, en, kind, extra, strong, ring, breakable, effect, break_any)`; 17 Ansagen. Neu: Felder `glut` (Kerben, Name im Code bis 1266), `lauert`, `taeuscht`, Stufe je Betrachter.
- Zeichnung der Ansage: `kampf/kampf_ui.gd` 2333–2540 `_draw_intents` (Chip, Zeichen, Goldkreis für Ring, WARN-Rand); Erklärung bei langem Drücken 1206–1245, Texte `kampf/marstips.gd`.
- Ring: `kampf/kampfort.gd` 59–61 (`RING_MS` 1100, `PERFECT_MS` 90, `GOOD_MS` 260), `tap()` 1117–1121, `_answer_ring` 1124–1133; gezeichnet `kampf_ui.gd` 1462–1485. Wehr: langsamer Ring = größeres Fenster, Zahl in Stufe 0.
- Fußring: `kampfort.gd` 1337. Knopfzeilen: `kampf_ui.gd` 951–990.
- Klang: `klang/klang.gd` 419–482 `kampf(e, mars)`, Musik 490; Dateien `daten/klang/sfx`, `music`.
- Effekte: `kampf/zauber.gd` (Funken 134, Glut 300), `kampf/tafel.gd` 87, `held.gd` 73; Pakete R7 `parry_block`, `campfire` (`LISTE-EFFEKTE.md`).
- Rechnung: `tools/sim444/glut2.py`, `glut2_ergebnis.md` auf `claude/sokrates-930-glut` (`a74d7f5e3`).

## 12. Offen beim Chef

1. **Los für Stufe 0 bis 2** (Rechnung, Regelkern hinter Schalter, Film der Bedienung), danach Gespräch über den Film, bevor 3 bis 6 beginnen. *Stand: Kerben sind im ganzen Spiel an seit Testbuild 313, abgenommen Chef 09.12., 12:14 („… Fertig;-)“, `PROJEKTPLAN.md` 2.3 „Kerben am Gerät“).*
2. Zahlen sind Vorschläge (Vertiefen 25 %, halbe Antworten, höchstens zwei große Schläge je Runde; Sokrates 2166); sie kommen aus Stufe 0 und am Ende aus seinem Test.
3. Goldkerbe ab Heldenstufe 4 und nur einmal je Kampf.
4. **Aus 930.5 fürs Gespräch nach dem Film** (Prüfung Sokrates 14.11., 20:45, nachgerechnet, gleiche Zahlen): Kräutersammler gegen Skelett fällt von 76 auf 39 Siege je 100 (Dolch sticht, Skelett halbiert Stich; dazu gibt Fassung 2 den Ring nur noch auf großen Schlägen, 1048 A); Wolf mit Späher für schwache Herkünfte zu hart (Kräutersammler 42, eine Stufe darunter 4). Beides Balance, nicht Regelkern; Zahlen kommen in `werte.json`, damit sie ohne Umbau zu ändern sind.
5. **Vorschlag 1529 Ausdauer im Kampf** (Idee Chef 17.11., 08:48; nicht entschieden; beantwortet Frage (1) in [Aktionspunkte](DESIGN-AKTIONSPUNKTE.md) 599). Rechnung `tools/sim444/glut2_ausdauer.py`, Ergebnis `glut2_ausdauer_ergebnis.md` auf `claude/sokrates-1529-ausdauer` (`00158cd8f`), je Zelle 1000 Kämpfe.
   - **Weg A (Votum):** Vorrat 4 + Zähigkeit + Wille + 2 je Stufe (Frage 10 A; Stufe 1: 13–17, Stufe 6: 23–27); nur **Vertiefen** und schwere Handlungen kosten, je Kerbe 3 × (1 − Fertigkeit des Tuns/100), mindestens 0,75 (Fertigkeit 0/24/49/74/100: 3,0/2,3/1,5/0,8/0,75); Grundschlag, Weg, Haltung frei; reicht sie nicht, kein Vertiefen mehr; ein Zug ohne Tun („Atem holen“) füllt die Hälfte; jeder Kampf beginnt voll.
   - **Wirkung:** Sieg unverändert (Stufe gleich 95 je 100, eine Stufe darunter 84), Runden +0,1 bzw. +0,3; Vertiefen je Kampf 8,7 → 6,2; leer: Kräutersammler 1–3,5 Züge je Kampf, Wachsoldat 0,2–1,8 (Geübte und Zähe halten länger, wie gewollt). Dominanz: „immer vertiefen“ vorn in 11 von 96 Zellen (ohne Ausdauer 14), eine Stufe darunter 22 (ohne 26, Maß 24).
   - **Weg B verworfen:** Kraftakt (vierte Kerbe gegen Ausdauer) kürzt Kämpfe um 0,5 Runden und macht „immer voll“ vorherrschend (39 von 96).
   - **Stärkstes Gegenargument:** fast ohne Wirkung auf den Sieg, weil eine nicht vertiefte Kerbe als Haltung fast gleich viel bringt; ein neuer Balken ohne neue Wahl (Perikles X9). Auch mit Taumeln (Regel 19) lohnt Sparen nicht messbar: „Ausdauer für die Ansage zurückhalten“ liegt gleichauf mit „immer vertiefen“ (±0,2 Punkte), „nur gegen die Ansage vertiefen“ 1 Punkt dahinter. Ausdauer bringt also Gefühl und sichtbares Wachsen, keine Rechenwahl.
   - **Antwort, Votum:** Weg A als Richtung beschließen, gebaut erst nach dem Test des Kerbensystems im Build (Bauplan 10, Stufe 6; heute `kerbe.an` aus *(ersetzt: Kerben sind im ganzen Spiel an seit Testbuild 313, abgenommen Chef 09.12., 12:14 („… Fertig;-)“, `PROJEKTPLAN.md` 2.3 „Kerben am Gerät“))*): ob „immer vertiefen“ sich langweilig spielt, zeigt der Daumen des Chefs, nicht der Autopilot. Dann ein Balken, Kosten, graue Kerben, „Warten“ wird „Atem holen“, kein neuer Knopf; Kosten etwa 15–25 $.
   - **Prüfpunkte ans Team beim Bau:** (1) ein Vorrat für Karte und Kampf (heute Sekunden `ausdauer_s` gegen Punkte), Rennen vor dem Kampf zählt nicht; (2) Gegner ohne Ausdauer, ihre Kerben sind ihr Maß; (3) Warnzeile vor dem letzten Vertiefen, Wortlaut Homer.
6. **Vorschlag 1533 Gegner ohne Zahlen, Kenntnis je Art** (Idee Chef 17.11., 08:44/08:52; nicht entschieden).
   - **Sachverhalt:** alt zeigte der Gegnerkasten Stufe, Herausforderungsgrad und Lebensbalken (`BattleScreen.kt` 1656–1678, `EnemyBox`); neu nur einen Balken ohne Zahl über dem Gegner (`kampf_ui.gd` 1474), die Starttafel „Schnell“ nennt Stufen (785.10).
   - **Weg A (Votum):** keine Stufe des Gegners mehr, auch nicht auf der Starttafel; Stärke als Wort gegen den Helden (etwa schwächlich, ebenbürtig, stattlich, gefährlich; aus Stufenabstand und Merkmal 1411b), Zustand nach Lesestufe dieser Art (Abschnitt 5): 0–1 nur Wort in vier Stufen (unverletzt, angeschlagen, schwer angeschlagen, halb tot), 2 Balken in Vierteln (gegen Tiere der Durchschnitt), 3 Balken genau (heute für alle genau). Wortlaute Homer.
   - **Kenntnis je Art:** gewonnene Kämpfe gegen eine Art heben deren Lesestufe: +1 ab 3, +2 ab 8 (Rudel zählt einmal). Rechnung aus den Begegnungstabellen (`karten.json`, Wald 7, Tiefer Wald 13, Höhle 6 Streuner; `glut2_kenntnis.py` auf `claude/sokrates-1529-ausdauer`, `1654ca6e4`): ohne Wiederkehr erreichen Wolf und Goblin +1 in 8 von 10 Spielen, Kobold, Wildschwein, Späher in knapp der Hälfte, Untote kaum; +2 nur mit Wiederkehr (doppelte Kämpfe: Wolf 64 %, Goblin 60 %). Grinden darf man, muss man nie. Wirkung auf den Sieg klein: Lesestufe 3 statt 0 bringt im Mittel 10 Siege je 100 (1366), eine Stufe also etwa 3. Kein Widerspruch zu DESIGN-BRS 144 („nichts übt nebenbei“): Kenntnis ist kein Fertigkeitswert und kommt nur aus eigenem Sieg.
   - **Stärkstes Gegenargument:** der Spieler sieht weniger als heute und als alt; wer rechnen will, verliert die Zahl. **Antwort:** gegen Tiere sieht der Durchschnittsheld ab dem dritten Sieg wieder genau (Lesestufe 2 + 1), nur gegen Untote, Bosse und Täuscher bleibt er im Ungefähren, und dort ist das Nicht-Wissen die Spannung; das Bestiarium (1534) zeigt, was man weiß.
7. **Vorschlag 1534 Gegnerkunde** (Idee Chef 17.11., 08:53): Reiter „Gegner“ in der Chronik zeigt je Art die Kenntnis aus 6 (Stufe 0: nur Name und Bild; +1: Angriffe; +2: Schwäche, Stärke, Merkmale), im Kampf über langes Drücken auf den Gegner; Texte Homer aus `LISTE-BESTIARIUM.md`. Hängt an 6, Bau mit ihm.
