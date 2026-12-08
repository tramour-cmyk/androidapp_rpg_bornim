# Projektplan Chroniken von Bornim

Oben die Meilensteine des ganzen Projekts mit offenen Vorgängen, darunter der nächste Meilenstein im Einzelnen (Abnahmeliste Kapitel 1), dann das Wochenziel. Zahlen montags mit dem Wochenziel neu (Perikles, `python3 tools/projektplan.py`; 1233, Chef 13.11., 21:34: „Der Projektplan ist der Projektplan … da müssten ganz theoretisch auch Kapitel 2 bis 7 schon drinstehen“).

**Oberste Direktive (Chef 31.10., Archiv 418):** Kapitel 1 in der Godot-Fassung mit dem Bornimer Rollenspielsystem (BRS, 451) fertigstellen: ohne technische Fehler, gut aussehend, nach unserer Signatur, düster, professionell und immersiv durch Klang, Musik, Kampfsystem und die Möglichkeiten des Spielers. Qualität vor Quantität und vor Eile; es gibt keinen Termin. Fertig ist, was die Abnahmeliste erfüllt. Geht jeder Kür und jedem Neuen vor.

**Stufen statt eines Meilensteins** (447, Chef 01.11.: „447 ja, mit K2b, aber nummeriere das Ganze doch neu und vernünftig durch“): sechs Stufen ohne Datum, jede ein spielbarer Build mit einer Prüfung. **„Kapitel 1 fertig“** = Stufen 1–4 abgehakt; **„marktreif“** (338) = Stufe 5; Stufe 6 nach dem Marktstart. Punkte heißen „Stufe.Punkt“ (z. B. „3.2“), der Buchstabe danach ist der Bereich (T Technik, A Aussehen, K Klang, M Kampf, G Regelwerk BRS, W Möglichkeiten des Spielers, S Store). Ein Punkt wird erst abgehakt, wenn er ganz fertig ist, nicht „gut genug für die Stufe“. Was unter die Abnahmeliste fällt, ist Muss; Kapitel 2, Berufungen, Gruppenkämpfe, Dungeons, Bergbau erst danach. Abhaken darf nur, wer in der Zeile als Prüfer steht; „Chef“ heißt: erst nach seinem Wort. **Stand je Punkt** (448): ohne Marke offen; am Zeilenende „· Stand: in Arbeit“ oder „· Stand: gebaut“ (setzt Perikles nach den Vorräten); abgehakt = abgenommen; der Tagesbericht zählt je Stufe (`tools/tagesbericht.py`). Liest Ford beim Start (Wochenziel); sonst nur bei Anlass.

## Meilensteine des Projekts (1233)

| Nr. | Meilenstein | fertig, wenn | offene Vorgänge (Muss) | Stand 13.11. | vorher zu entscheiden |
|---|---|---|---|---|---|
| 1 | **Kapitel 1 fertig** | Stufen 1–4 der Abnahmeliste abgehakt, du sagst „gut“ (4.10) | 230 (93) | Stufe 1: 2 von 4; Stufen 2–4: 0 von 35 abgehakt; Wochenziel „Kampf passt“ | Reihenfolge der Teilprojekte unten |
| 2 | **Marktstart** | Stufe 5: Kapitel 1 öffentlich im Play Store | 15 (0) | Gewerbeschein, privates Repo, 12 Tester offen (142, 109); Godot-Release erst mit 622 | Preis, Zeitpunkt des geschlossenen Tests |
| 3 | **SRD im Code abgelöst** | Stufe 6: Lizenzhinweis entfällt, `regelcheck` ohne Treffer | in 870.13, 4.8 | Wächter 870.11 greift | – |
| 4 | **Kapitel 2 · Das Graumoor** | durchspielbar wie Kapitel 1 | 3 (Texte 1235, Garrick 168.1, Zustände 956), alle nach dem Meilenstein | Storyplan und Texte als Entwurf (`kapitel2/STORY-PLAN-K2.md`) | Plot mit Homer abstimmen; Umfang; Gespräch vor dem Bau (1236) |
| 5–8 | **Kapitel 3 bis 7** | je Kapitel durchspielbar | keine | kein Plan; roter Faden (Grauer Prophet, Tag der Asche) ist offen (`STORY-PLAN.md` „Überblick“) | Handlung je Kapitel (du, Homer); vorher nichts zu bauen |

Zugeordnet ohne Raten: Marktstart = Bereich M Veröffentlichung und M Markt und „nach dem Meilenstein“; alles andere Offene gehört zu Kapitel 1 (Oberste Direktive). Kapitel 2 bis 7 bekommen Vorgänge erst, wenn ihre Handlung steht.

### Teilprojekte bis „Kapitel 1 fertig“ (Reihenfolge aus 1061, Perikles 12.11., nach Chef 17:42; du legst die Priorität fest)

1. **Umzug BRS fertig** (Stufe 2.3): 882.1, 882.2, 870.10, 870.13 · Stand: alle vier erledigt (16.11.); Abnahme Umzug 870.20 offen.
2. **Kampf passt** (Stufe 2.3, 2.4; Wochenziel): 709, 1072, 1068, 1222, 1223, 1224, 931, 760 · Stand 07.12.: 1072 und 1223 erledigt; der Kampf läuft über 2188.4, siehe 2.3 (Abschluss „Kampf auf der Ebene fertig“); dazu alle offenen im Bereich E Kampf (Tafel unten).
3. **Körper je Volk im Helden** (Stufe 4.4): 431 · Stand: wartet auf 1, Aufwand legt Tom dir vor dem Bau vor.
4. **Kapitel 1 durchspielbar** (Stufe 2.13–2.15): 494, 507, 496 · Stand: Höhle 492, Nebel 505, Untote 506, Zufallsspieler 495 erledigt; übrige Gegner, Kampforte Höhle und Durchspiel-Build ruhen (Kampf zuerst).
5. **Was der Spieler tun kann nach BRS** (Stufe 2.6–2.9): 515, 568 · Stand: ruhen; Lehrmeister, Handlung je Herkunft, Schleichen, Rast ohne eigenen Vorgang.
6. **Welt lebendig wie alt** (Stufe 2.11): 614, 637, 638, 639, 640, 665, 509, 598, 517, 936, 937, 938 · Stand: alle ruhen (Kampf zuerst).
7. **Ausgleich gemessen** (Stufe 2.5): 38 · Stand: Kapitelsimulation 1050 erledigt, Zielwert mit dir (38) ruht.
8. **Aussehen fertig** (Stufe 4.3–4.5): 348.13, 302.1, 372 · Stand: ruhen; Ruhebewegungen 397 erledigt (Rest 1167, 1044).

Zahlen je Teilprojekt (nur die genannten Vorgänge) und je Bereich: `python3 tools/projektplan.py`. Stand 16.11., 09:07:

| Teilprojekt | genannte Vorgänge offen | davon Muss | gebaut oder zu testen | ruht |
|---|---|---|---|---|
| 1 Umzug BRS fertig | 0 | 0 | 0 | 0 |
| 2 Kampf passt | 7 | 6 | 0 | 0 |
| 3 Körper je Volk im Helden | 1 | 1 | 0 | 0 |
| 4 Kapitel 1 durchspielbar | 3 | 0 | 0 | 1 |
| 5 Was der Spieler tun kann nach BRS | 2 | 0 | 0 | 2 |
| 6 Welt lebendig wie alt | 3 | 0 | 0 | 1 |
| 7 Ausgleich gemessen | 0 | 0 | 0 | 0 |
| 8 Aussehen fertig | 1 | 0 | 0 | 1 |

**Befund:** 1 ist fertig, 2 und 3 sind Muss und laufen; 4 bis 8 sind Kür („Kampf zuerst“, 338.1), obwohl sie Teil der Abnahmeliste sind. Nach „Kampf passt“ brauchen sie deine Reihenfolge.

| Teilprojekt (Bereich) | offen | Muss | startbar oder in Arbeit | gebaut oder zu testen | ruht | Schätzung |
|---|---|---|---|---|---|---|
| E Kampf | 74 | 30 | 44 | 9 | 10 | ~330 $ |
| B Abläufe | 36 | 22 | 8 | 19 | 5 | ~40 $ |
| E Technik | 20 | 9 | 8 | 8 | 4 | ~110 $ |
| B Werkzeuge | 15 | 9 | 3 | 7 | 5 | ~10 $ |
| E Figuren | 16 | 6 | 0 | 1 | 9 | ~120 $ |
| E Oberfläche | 16 | 5 | 3 | 8 | 3 | ~20 $ |
| Q QM | 4 | 3 | 4 | 0 | 0 | ~20 $ |
| E Welt | 22 | 2 | 9 | 2 | 9 | ~60 $ |
| Q QS | 6 | 2 | 1 | 2 | 3 | – |
| G Stil | 6 | 2 | 2 | 1 | 3 | ~10 $ |
| G Balance | 6 | 2 | 2 | 1 | 3 | ~10 $ |
| B Steuerung | 3 | 1 | 2 | 0 | 1 | ~10 $ |
| G Story | 4 | 0 | 1 | 0 | 1 | ~10 $ |
| E Klang | 2 | 0 | 2 | 0 | 0 | ~10 $ |

Schätzung = offene, nicht ruhende, nicht gebaute Vorgänge × Median der Kosten erledigter Vorgänge desselben Bereichs; grob, nur als Größenordnung. „ruht“ zählt auch Idee und Dauer. **Stärkstes Gegenargument gegen diese Tafel:** Bereich ist nicht Teilprojekt; ein Vorgang „E Kampf“ kann zu 2 oder 4 gehören. **Antwort:** die Teilprojekte nennen ihre Vorgänge selbst, die Bereichstafel zeigt nur, wo die Masse liegt; eine Zuordnung aller 335 Vorgänge wäre Raten.

## Abnahmeliste Kapitel 1 (418, abgenommen vom Chef 01.11., 09:43; in Stufen seit 447, 01.11.; 418 Umfang A gilt nicht mehr)

**Geltende Abnahmeliste** (Chef 04.12., 10:50; Abgleich Sokrates 04.12.): dieser Abschnitt mit der Tabelle „Orte und Welt“ darunter. Abgehakt wird nur, was der Chef bestätigt. „Vorgänge:“ nennt die offenen Vorgänge zum Punkt. Später (Chef 04.12., 10:50): Vorgänge mit Stand „nach Meilenstein, später“ in `LISTE-VORGAENGE.md`; reine Verwaltung dort „ruht, abgelegt“; 1404 Zwei Waffen gestrichen.

**Wie du die Verweise findest** (484): „E 7“ = Entscheidung 7 in der Liste [Entscheidungen zum BRS](DESIGN-BRS-ENTSCHEIDUNGEN.md); „NW 5“ = Abschnitt 5 im [Regelwerk des Bornimer Rollenspielsystems](DESIGN-BRS.md) (E 84); eine Zahl ohne Buchstaben ist ein Vorgang. Gilt nur, was entschieden ist; neue Entscheidungen gehen hier ein. Alle Zahlen sind Startwerte; abhakbar mit Zahlen erst nach der Rechensimulation (444). Termine gibt es keine; Wochenziele nennen Reihenfolge und Schätzung, keine Tage je Punkt. Alte Kurzzeichen (T1 … S1, bis 01.11.): Git, Stand vor „Perikles: 447.1“.

**Stufe 1 · Kern spielbar** (Prüfung: Rechensimulation 444 abgenommen; der Chef spielt Dorf und Wald an)
- [x] **1.1** G · Ohne Klassen (E 1): Erschaffung mit sechs Grundwerten ab 1, 21 Punkte, jeder Wert 3 bis 8 (E 77); fünf Völker mit Bonus, Malus und Merkmal, Volk hebt bis 9, nie unter 3 (E 70, 72, 78); Herkunft freiwillig oder Wanderer, Startfertigkeiten bei 10 (E 68, 69; NW 2). Ins Spiel erst mit 2.3; bis dahin im Testmenü zu sehen (470a: „C“, aber der Rechenkern des Kampfs ist mit 3–4 Sitzungen über 2 geschätzt, darum gilt B). · Stand: abgenommen (720, Chef 09.11., 14:49)
- [ ] **1.2** G · Fertigkeiten steigen durch Tun, Wert 0–100 in vier Rängen, am Rangende Halt mit kleinem Puffer bis zur Prüfung (E 67, E 44); Kapitel 1 bis Geselle (49) mit Bewährungsproben zum Gesellen (Takt, NW 5); Prüfregel und die 37 (E 59); Hinweis beim Aufstieg, Heldenblatt zeigt nur Getanes (NW 3). (471 in t274 bestanden; Bewährungsproben und Lehrmeister mit 2.6, 3.1) · Teilhaken: [x] Steigen durch Tun, Hinweis beim Aufstieg, Heldenblatt nur Getanes (1375, Chef 16.11., 18:32); [ ] Bewährungsproben, Lehrmeister · Stand: gebaut · Vorgänge: 508, 447.4.1
- [x] **1.3** G · Heldenstufe aus Erfahrung (E 16), höchstens 40 % aus Fertigkeitsaufstiegen (E 17); Kapitelgrenze weich bis zwei Stufen darüber (E 18, E 35); Erfahrungstopf je Gebiet, Wiederkehrer geben kaum Erfahrung, aber Beute (E 19, E 21). · Stand: abgenommen (Chef 04.12.)
- [x] **1.4** M · Neue Monsterwerte für Kapitel 1 nach dem BRS auf Rechenmodell D (E 73–75, NW 7). · Stand: abgenommen (720, Chef 09.11., 14:49)

**Stufe 2 · Kapitel 1 durchspielbar** (Prüfung: Zufallsspieler spielt Kapitel 1 durch; Kollision 0; Kapitelsimulation: jede Herkunft schafft die Bosse; der Chef spielt einmal grob durch)
- [ ] **2.1** T · Kollision und Sprungtest 0 in jedem Ort; kein Schweben nach Start und Kartenwechsel (24); Tippen trifft, was gezeichnet ist. · Vorgänge: 691
- [ ] **2.2** T · Kerntests der Regeln des BRS als GDScript-Tests grün; Zufallsspieler spielt Kapitel 1 im neuen Spiel durch (26). · Stand: in Arbeit · Vorgänge: 496, 1738, 26.1, 186.3 · **Grün auf main (Lauf 47492602091, 05.12.):** Typenprüfung
- [ ] **2.3** M · MARS rund auf den Regeln des BRS (`DESIGN-BRS.md` 7, Rechenmodell D; nur MARS, `klassisch.gd` entfällt, 870a 2 ersetzt 212 A): kein W20, Trefferchance und Proben als Prozent (870a 5), jeder Angriff sichtbar (249), Ansage harter Schläge, Pechsträhne als Prozent; Zahlen 444. Umzug BRS (870): neues Spiel bis zur Höhle nur mit BRS in Build 291 bestanden (870.20). Haken, wenn der Wächter (`regelcheck.py`) im Godot-Spiel keinen alten Namen mehr findet (16.11.: 30) und der Hinweis „SRD 5.1“ heraus ist (870, Schritt 9). · Stand: in Arbeit · **Fertig genug** (Chef 04.12., 10:50): am Handy in normaler Geschwindigkeit erkennbar, wer wen trifft; was darüber hinausgeht, ist später (Vorgänge „nach Meilenstein, über 2.3 hinaus“). · Vorgänge: 2188, 2188.2–2188.6, 709, 709.1, 1627, 2091, 2181, 2077, 506.2, 1032, 2174, 494 · **Rot auf main (Lauf 47492602091, 05.12.; grün geworden: dreh_1072, drehschritt_2199, schild_406):** biss_1284, biss_2071, wolf_mess_438, wege_15894; alle in der 3D-Planung von `figur.gd`, warten auf 2188.4 (Ebene zuerst, Schritt 4), dann neu messen; Befunde und Versuche in `docs/vorgang/2188.4.md`. schild_406 schwankt bei gleichem Code: eigener Vorgang. **2188.2 Ebene rechnet allein: abgenommen (Chef 05.12., 15:53, auf main)**: Ebene vom Zweig nadine (02.12.) auf den Stand von main geholt, Absetzen 2 Schritte (Chef 05.12., 13:59), Tafel `docs/chefsache/bilder/2026-12/05-2188.2-ebene-tafel.webp` (Chef: „sieht sehr vernünftig aus“); `ebene_2188` 13 gut, 500 Kämpfe 0 Verstöße, Gegenprobe rot; macht keinen Test neu rot (Lauf 47508115111). Nächster Schritt 2188.4 (3D spielt die Ebene ab) mit den vier roten Tests oben; Drehen nutzt die fertige Arbeit aus 2199 (Drehen_L/R, Wende vor der Handlung), nichts Neues bauen.
  - **Abschluss „Kampf auf der Ebene fertig“** (Chef 06.12.; Ebene, Arena und Kerben als ein Komplex, Stand in `docs/vorgang/2188.4.md`): erreicht, wenn (1) jede Figur im Bild genau den Weg der Ebene geht: Test `ablesen_2188` im vollen Lauf grün (0 Verstöße) und im letzten Testbuild fällt dem Chef nichts Falsches auf (Gleiten, Vorlaufen, sinnloses Drehen); keine eigene Abnahme (Chef 07.12., 16:36); (2) Arena 14 × 10 m, Startabstand nach Eröffnung und Schussweiten nach Art gebaut und an Bild und Film abgenommen (`DESIGN-GEGNER.md` 11a); (3) Kerben laufen auf der Ebene, Staffel nachgerechnet, am Testbuild abgenommen; (4) Tests gesichtet, überholte mit Wort des Chefs gestrichen, voller Lauf grün, auf `main`. Danach eigene Punkte: Fähigkeiten (Schleichen, Wachsam), enge Orte, Hindernisse in der Fläche; **Schuss für Held und Söldner** (Chef 06.12., 19:28: eigener Punkt nach dem Umbau auf die Arena mit Schussweiten nach Art; gekauft und nicht eingebaut: Bow & Arrow von Protofactor, vorgemerkt wegen der abgenommenen Schildhaltung aus demselben Satz, sonst UAL2; bisher schießt sichtbar nur der Goblin-Späher). **Stand 08.12.:** (2) Arena, (3) Kerben und (4) Sichtung erledigt, auf `main` c7fa0a9 (Chef 08.12., 09:3x; rote Tests laut Liste bekannt rot, Chef 08.12.); (1) offen, nur noch der Blick des Chefs im Testbuild 313 (`ablesen_2188` grün, Lauf 47997282611). Haken setzt der Chef nach 313.
  - **Raum, Flucht, Kamera** (Chef 07.12., 15:0x, Vorlage Sokrates 14:57 „a bis i so“; nach dem Abschluss oben): (a) „Flucht steht immer zur Wahl“ (DESIGN-KAMPF 363) fällt: wer sich in eine Sackgasse stellt, kann nicht fliehen; Warnung „Sackgasse“ vor dem Bestätigen. (b) „weit ist die letzte Stufe“ (DESIGN-AKTIONSPUNKTE 389, 410) fällt: Zurückweichen ist freies Gehen nach hinten. (c) Kampfort mit natürlichem Rand als Vieleck (Teichufer, Fels, Hecke), Lücken als Ausgänge, innerhalb 14 × 10 m. (d) Draufsicht als 2D-Schicht zum Planen; freie Kamera 1402 bleibt nach dem Meilenstein. (g) Arena bleibt 14 × 10 m (DESIGN-GEGNER 11a, Chef 06.12.); am Handy-Standbild wird nur die Kamera entschieden. (h) Kamera rahmt Held, Gefährten und die wichtigen Gegner, zoomt beim Schlag, ferner Schütze mit Pfeil am Bildrand; die ganze Fläche zeigt die Draufsicht; löst 2071 B ab; Prüfstein Standbild in Handygröße, beide Kameras nebeneinander. (i) Kampf: erst Sichtung und Merge, dann Erklärtexte und Vorzeichen beim Lösen; freies Gehen geht in Schritt 4 auf. Reihe (e): 0 Tests sichten, Kampfzweig nach `main` (erledigt, c7fa0a9, Chef 08.12.); 1 Regelseite „Raum und Flucht“ mit Rechnung (Platz hinter dem Held, Weglängen, Tempo 14,6 s); 2 Zurückweichen mit Rückwärtsgang aus UAL2, `rand_m` bleibt [14, 10]; 3 Hindernisse und Ausgänge als Daten, Wegsuche; 4 freies Gehen mit Draufsicht, Geisterfigur, Kosten, Sackgassen-Warnung; 5 Deckung und Schussbahn mit „Schuss für Held und Söldner“ und „Kulisse spielt mit“; 6 Kamera 1402. (f) Schritt 0 Kampf; Schritt 1 Kampf oder eigene Sitzung (Chef entscheidet).
  - [x] **Zeitgrenzen leiste_751 und sim444_870** (Chef 08.12.; kleiner eigener Punkt): erledigt (Chef 08.12., 15:04 über Sokrates), leiste_751 600 → 1200 s (41b5819857), sim444_870 900 → 1500 s (976bacbdc7); Lauf 48093370829 beide grün, sim444_870 nach 1108 s; auf `main` 4b2fe8999b (Chef 08.12., 17:5x im Chat: „Nach main ohne zweiten Lauf“; Lauf 48093370829).
  - **Drehen in Ruhe nur in der Ebene** (aufgegangen in „Bild rechnet nichts mehr selbst“, unten; kleiner eigener Punkt; `docs/vorgang/2188.4.md` Sichtung 07.12./08.12.): das Bild dreht Gegner in Ruhe selbst, die Ebene rechnet mit dem alten Blick; dreh_2065, biss_1284 und drehschritt_2199 (0,43° vor der Abwehr, knappe Ansage bis 557°/s) bekannt rot; dazu `_nachbar_stoesst` als Notlösung des Bilds in die Ebene. Eigener Auftrag erst nach den Kerben, mit Ursache des Wolfs im Schild (wolf_mess_438) (Chef 08.12., 16:24, „alles nach Rat“; Versuche der Sitzung Kampf grün machten dreh_2065 schlechter, 5 → 10–12 Fehler, Zweig `claude/kampf-gruen-dreh-versuch`).
  - **Eingebung zum Wechsel mit Kerben** (Chef 08.12., 16:24: „nicht jetzt“): Die Kerben kennen kein Anspringen und keine Flanke, daher kommt keine Eingebung zum Wechsel (`eingebung_1296`, Test angepasst). Offen.
  - **Kampf lesbar ((i) Erklärtexte und Vorzeichen beim Lösen; Zweig `claude/kampf-lesbar-k7`, Stand 3f83fd1)**: Bau B (Chef 08.12., 15:04 über Sokrates: „Jo, mach das so bitte.“): beim Planen Zeilen im Kampfbericht (Kosten des Plans, Warnung `[1353.tip.loesen]`, wenn ein schneller naher Gegner beim Lösen nachsetzt), Namen am Daumen, langer Druck auf Zeichen und Kerben mit `[1267.tip.*]`; Erklärung im ersten Kampf als Fenster oben (E2, Chef 08.12., 16:24 über Sokrates: „alles nach Rat“). Texte abgenommen (Chef 08.12., 17:17: „Blatt abgenommen, alle Texte so.“; Blatt `docs/chefsache/bilder/2026-12/08-kampf-lesbar-texte-alt-neu.webp` auf dem Zweig), freigeschaltet und am Bild belegt (`08-kampf-lesbar-frei.webp`); Test `kampf_lesbar` grün, Gegenprobe rot. Offen: Abnahme des Baus am Bild; nach `main` erst nach Raum und Flucht (baut auf deren Zweig 0e781c1). **Funde (nicht behoben):** (1) Handbuch `[1267.handbuch.kampf]` „Gekämpft wird in zwei Reihen, vorn und hinten“ passt nicht sicher zur Arena (Chef 08.12., 17:17: als Fund eintragen); (2) „Flucht“ hat keine Bestätigung, also keine Warnung, obwohl ein schneller naher Gegner nachsetzt (GLUT Regel 13); (3) Tipps `[1267.tip.angriff]` und `[1267.tip.wechsel]` sprechen von Reihen und Platztausch für den freien Schritt, nicht eingebaut, gegen die Arena ungeprüft; (4) der Weg heran zum Gegner über den freien Schritt hinaus steht weder in den Kerben am Fuß noch in der Zeile; (5) das Handbuch mit Kerben (`[1267.handbuch.*]`) ist nicht im Spiel, `texte.json` „anleitung“ hat noch `[870.15]`.
  - [x] **testmodus_399** (Chef 08.12., 09:3x; kleiner eigener Punkt): im Probekampf „Held“ traf der Tipp auf „Grak“ den Ortsknopf Grak statt des Gegners. Test drückt jetzt den Gegnerknopf (0a9a218ab5, Chef 08.12., 15:04 über Sokrates); auf `main` 4b2fe8999b (Chef 08.12., 17:5x im Chat: „Nach main ohne zweiten Lauf“; Lauf 48093370829). Nicht im vollen Lauf.
  - [ ] **wege_15894** (Sitzung Kampf grün): 1526 endet mit eigenem Angriff ohne Weg oder Tausch nach vorn (b50351c0af, Ü45 aus 456284740e); Absetzen nach eigenem Angriff zählt nicht als Weichen (567ec1adb3); beides Chef 08.12., 15:04 über Sokrates; auf `main` 4b2fe8999b (Chef 08.12., 17:5x im Chat: „Nach main ohne zweiten Lauf“; Lauf 48093370829). Offen: RATS weicht 1 von 19 Kämpfen im vollen Lauf 48093370829, nur unter Last, lokal 0 (auch dreimal parallel); gehört zu „Bild rechnet nichts mehr selbst“. **Fund:** Commit 456284740e (Ü45) fehlte auf main. Inhalt mit b50351c0af nachgeholt. Ungeprüft (Sokrates 08.12., 18:1x): ob weitere Commits der Zweige `claude/{britta,dana,erna,ruth,zora}-2188.4-*` auf main fehlen; teils bewusst „Versuch, nicht nach main“. Prüfen in „Tests sichten“.
  - [ ] **Bild rechnet nichts mehr selbst** (Chef 08.12., im Chat; ersetzt „Drehen in Ruhe nur in der Ebene“; eigener Auftrag nach den Kerben): bekannt rot, Messwerte der Sitzung Kampf grün an main mit Kaufmodellen: (a) biss_1284 (Seed 7/9/13: 0/3/1 Fehler): das Bild setzt einen eigenen Vorstoß von 0,40–0,83 m über den Punkt der Ebene hinaus (`figur.gd` `_vorstoss` ab 4229); ein Nachbar kürzt ihn 0,83 → 0,13 m, die Zähne bleiben 0,39 m vor dem Schild; beim Fehlschlag Stand 1,01 statt 1,11 m, Zähne −0,14 m im Körper. (b) dreh_2065: main 5 Fehler bei 142 Stellungen; Versuch Drehen in der Ebene 12/154 und 10/158 (Zweig `claude/kampf-gruen-dreh-versuch`, 9471a65af2, d4ace26cce). (c) drehschritt_2199: Held 0,43° bei SS_BlockMedium1 (`figur.gd` `abwehr` ab 5860, um 5888). (d) wolf_mess_438: 2 Befunde allein (Schild 11, Klinge 2), 4 unter Last; Wolf 0,17 m im Schild, Ursache offen; der Schild steckt schon in der Kapsel (held:FIGHTER:longsword r 0,45, vorn 0,68). (e) `_nachbar_stoesst` (`figur.gd` 3872) als Notlösung des Bilds in die Ebene. (f) wege_15894 RATS weicht unter Last (oben).
- [ ] **2.4** M · Kampf nie langweilig, echte Wahl (`DESIGN-LEITBILD.md`); Schwierigkeitsgrade (39). · Vorgänge: 39 (Schwierigkeitsgrad fehlt im Spiel), 1589, 1589.5, 2096, 649.4
- [ ] **2.5** M · Ausgleich gemessen, nicht geschätzt: Simulation „Zeit bis Stufe“ und Kapitelsimulation auf den Regeln des BRS (444); jede Herkunft und der Wanderer schaffen die Bosse in vergleichbarem Maß; Zielwert mit dem Chef festlegen (38). · Vorgänge: 1486, 1487
  - **Kerben gegen glut2: Spiel oder Rechnung?** (offen, Chef 08.12., 18:16) Messung `godot/tests/kerbe_rechnung_930.gd` mit 500 Kämpfen je Zelle auf `claude/kerben-an-1796726482` (cab4362), 60 Zeilen, 64 Zellen über der Grenze: Runden im Spiel 0,3 bis 2 länger (Grenze 0,3); Sieg Kräutersammler gegen Skelett S 54 % (Rechnung 35), N 68 (54), gegen Krogg S 74 (60), N 68 (85), gegen Wolf+Späher N 49 (63); Zauberlehrling gegen Wolf+Späher S 92 (96), N 90 (96). Zahlen nicht geändert. Die Messung läuft getrennt, nicht im vollen Lauf; `brs_kampf_478` meldet mit Kerben den Vergleich mit dem alten Kampf (`sim.py`) nur.
- [ ] **2.6** G · Lehrmeister spricht an, sobald zwei Kernfertigkeiten eines Pfads Geselle sind; Anwärter möglich (E 63, E 79; Takt NW 5); Bewährungsprobe zum Gesellen siehe 3.1. · Dazu (NW 5, Chef 04.12., 10:50): höchstens ein Pfad je Held; Einladung, sobald zwei Kernfertigkeiten des Pfads Geselle sind (Tabelle NW 5); Wechsel beim Lehrmeister mit Rückfrage, als Anwärter ohne Verlust; auch Meisterschaften haben Lehrmeister. · Vorgänge: 508, 447.4.1
- [ ] **2.7** G · Jede Herkunft hat in Kapitel 1 eine Handlung (Chef 01.11., 09:43): Wachsoldat, Jägerkind, Zauberlehrling, Klosterschüler, Herumtreiber im Kampf und mit Schleichen und Spähen; Kräutersammler: Kräuter sammeln und ein Rezept Heiltrank; Schmiedelehrling: Reparieren bei Borin. · Vorgänge: 1628, 954a.9
- [ ] **2.8** G · Schleichen mit Schleichtaste und Hinterhalt, Bosse wachsamer (E 55, E 47); Spähen durch Verweilen findet Fallen, Kräuter, Truhen, Wahrnehmung verstärkt (E 57, E 83), dann entschärfen; Truhen mit Dietrich, Truhen in Häusern der Leute zu (E 55, E 46); schwere Rüstung sperrt Schleichen, Metall sperrt Evokation, Illusion, Beschwörung (E 33, E 80); kein Stehlen, kein Barde (E 30, E 31). · Teilhaken: [ ] Metall sperrt Evokation, Illusion, Beschwörung: nicht abgenommen (Chef 04.12.) · Vorgänge: 954a.5, 954a.6, 954a.7, 515, 688
- [x] **2.9** G · Kurze Erholung 2 h, Langes Ausruhen 9 h (E 26); Tragkraft mit Nimmersatt-Beutel, darüber langsamer (E 41). · Dazu (NW 10, Chef 04.12., 10:50): Kraft bestimmt die Tragkraft; wer mehr trägt, wird langsamer, aufnehmen kann er trotzdem. · Teilhaken: [x] Kurze Erholung, Langes Ausruhen (Chef 04.12.); [x] Tragkraft (Testbuild 312, Chef 08.12., 07:06: „312.1 ✓ – 312.6 ✓“; auf main `f2177fd821`) · Stand: abgehakt (Chef 08.12., 11:4x: „Projekt 2.9 abhaken“) · Vorgänge: keine
- [ ] **2.10** G · **Bauweise** (Chef 01.11., 09:43): Leute, Orte und Gegenstände haben beim Bau Datenfelder für Ruf, Rezept und Zustand (in Stufe 3 gefüllt); jede Zahl steht in einer Datendatei, nicht im Code (422, 444). · Vorgänge: keine
- [ ] **2.11** W · Jeder Ort, jede Hauptquest und Nebenquest, jedes Gespräch, Laden, Anschlagbrett, Tagesablauf, Hilfe aus dem alten Spiel geht in Godot mindestens so (`LISTE-ABGLEICH-ALT.md`, 348.9, 620.2), außer was das BRS ersetzt. · Stand: in Arbeit · Vorgänge: 785.9, 785.13, 785.14, 785.16, 785.18, 1280, 1281, 59e, 41.2
- [ ] **2.12** W · Spielerfreundlich (`DESIGN-LEITBILD.md` 3): auf „Normal“ ohne Grinden schaffbar. · Vorgänge: keine
- [x] **2.13** M · **Alle Gegner von Kapitel 1 im Spiel** (Chef 05.11., 08:2x; 579): jeder Gegner der alten Fassung (`Story.kt` Flüsterwald, Tiefer Wald, Blutzahnhöhle, Tag und Nacht) mit Modell auf der Karte und im Kampf, eigener Kennung (577), Klang und Kampfblende. Haken = vom Chef im Build gesehen. Stand 05.11., 08:2x: · Vorgänge: 494, 510, 1752
  - [x] Wolf (gekauft) · [x] Riesenratte (gekauft) · [x] Goblin · [x] Kobold · [x] Goblin-Schamane · [x] Goblin-Bogenschütze (alle im Build 257)
  - [x] Riesenfledermaus: Haken (Chef 04.12.)
  - [x] Wildschwein · [x] Riesenhundertfüßer · [x] Riesenspinne · [x] Riesenegel (für Stirge) · [x] Säureschnecke (für Ockergallerte): Haken 720 (Chef 09.11., 14:49, im Probekampf gesehen); auf der Karte nachts und in der Höhle noch nicht prüfbar (539, 492)
  - [x] Skelett · [x] Zombie · [x] Ghul (506, t275): Haken 1375 (Chef 16.11., 18:32)
  - [x] **Bosse:** [x] Grimmzahn auf dem Kaufwolf mit Narben (533): Haken (Chef 05.12., APK aus Lauf 47500329218: „passt perfekt“); gebaut, im Build seit spätestens 04.12. (Lauf 47328516511: Kaufwolf Janpec, 5.612 Dreiecke, rot glühende Augen; Narben über Schnauze und Flanken seit Commit c236a712, eingerissenes Ohr entfällt, kein Text nennt es) · [x] Krogg (bugbear) · [x] Grak (hobgoblin_captain) (492, t282): Haken 1375 (Chef 16.11., 18:32)
- [x] **2.14** W · **Alle Orte von Kapitel 1 begehbar** (Chef 05.11., 08:2x). Haken = im Build begehbar wie alt, vom Chef gesehen; „Ort fertig“ (4.3) kommt danach. Stand: abgenommen (Höhle t282, Chef 13.11., 14:51):
  - [x] Bornim (Dorf) · [x] Flüsterwald · [x] Tiefer Flüsterwald (491, „passt fürs Erste“; Schild am Eingang und Morwens Hütte offen)
  - [x] Zum Schlafenden Greif (Schänke) · [x] Thessas Kramladen · [x] Haus des Ältesten · [x] Tempel des Morgenlichts: Haken 720 (Chef 09.11., 14:49)
  - [x] **Blutzahnhöhle:** in Build 282 in Fassung B mit Nebel (492, 505); Test t282 Höhle bestanden, 282.19–.21 (Chef 13.11., 14:51, Archiv); auf `main` mit PR #201
- [x] **2.15** W · **Hauptquest von Kapitel 1 einmal durchgespielt**, Station für Station (Testmenü „Stationen“, 555; Chef 05.11., 08:2x). Haken = der Chef hat die Station im Build gespielt. Stand 05.11.:
  - [x] 1 Garrick (Schlagbaum, t257 251.7) · [x] 2 Morwen (t257 251.2) · [x] 3 Grimmzahn (Kampf, t257 252.7; Blende, Tod offen)
  - [x] 4 Höhle · [x] 5 Krogg · [x] 6 Grak · [x] 7 Lyra (492, t282): Haken 1375 (Chef 16.11., 18:32)
  - [x] 8 Kapitelende (Aldric, Amulett, Brief): Haken (Chef 04.12.)
- [x] **2.16** A · **Alle Leute von Kapitel 1 mit eigenem Gesicht** (475; Chef 05.11., 08:2x). Haken = Gesicht vom Chef abgenommen, keine zwei gleich, Gesicht frei. Stand 05.11.: keiner abgenommen (Lauf 1 nein, 04.11., 20:47) · Vorgänge: keine (Lyra)
  - [x] Aldric · [x] Borin · [x] Bram · [x] Garrick · [x] Gwenna · [x] Jorin · [x] Liska · [x] Morwen · [x] Osric · [x] Pim · [x] Rowena · [x] Thessa (475, t275): Haken 1375 (Chef 16.11., 18:32) · [x] Lyra: Haken (Chef 04.12.)
- [ ] **2.17** M · **Alle Zauber und Fähigkeiten bis Stufe 6 im Kampf zu sehen** (Chef 05.11., 08:2x). Haken = im Kampf gewirkt und vom Chef gesehen. Seit dem Umzug BRS (870a 3 A, Chef 10.11., 15:08) hängen Kampfhandlungen an Fertigkeiten statt an Klassen; Extra-Angriff, Doppelzug, Zweiwaffenkampf entfallen. Vollständige Liste und Zahlen: Jerry mit 444 (870.5), Namen Homer (870.14); bis dahin: · Vorgänge: 385.2, 1036.1, 999.2
  - Für alle: [x] Kraft schöpfen (einmal je Kampf)
  - Ab Geselle je Fertigkeit: [x] Einhänder: Finte · [x] Dolche: Stich aus dem Hinterhalt · [x] Zweihänder: Wuchtschlag · [x] Schild: Vorform von Decken · [x] Bogen: Vorform von Zielschuss (Kampfhandlungen: Haken, Chef 04.12.)
  - Zauber nach Schule (`DESIGN-BRS.md` 12): [ ] Kleinzauber · [x] Funkenpfeil · [x] Arkanpfeil · [x] Flammenfächer · [x] Arkanhaut · [x] Glutkugel · [x] Gleißstrahl · [x] Wundsegen · [x] Beistand · [x] Bannschild (vorhandene Zauber: Haken, Chef 04.12.; Kleinzauber nicht in `werte.json`)
  - Effekte dazu nach dem Kauf (415d.1, Film 572)

**Stufe 3 · Alle Systeme angelegt** (447 „mit K2b“, Chef 01.11.: „alle Elemente grundsätzlich drin … die Anlagen sollen schon erkennbar sein“; je System ein kleiner, ganzer Kreislauf mit spürbarer Wirkung, kein leerer Knopf. Prüfung: je Punkt ein Spieltest „merkt man, was das kann?“; 444 rechnet Gold, Reparatur und Tränke mit)
- [ ] **3.1** G · Pfad und Lehrmeister: Einladung, Anwärter, Hinweise und Aufgaben des Lehrmeisters, Bewährungsprobe zum Gesellen je Pfad, den Kapitel 1 trägt (Jorin Wächter, Osric Heiler und Paladin, Garrick Waldläufer und Scharfschütze, Thessa Schatzjäger, Morwen Magier und Kriegsmagier; NW 5, E 79, Archiv 447.4a); Zwischenprüfung ab Kapitel 2 (447.5). · Vorgänge: 508, 447.4.1
- [ ] **3.2** G · Meisterschaften: Einladung zu dreien (Alchemist Morwen, Schneider Garrick, Feldkoch Rowena; 975a); Schmied und Runenmeister laden ab Kapitel 2 ein, Schmieden und Runenkunde üben und benutzen geht in Kapitel 1 (Archiv 447.4a); Alchemie (Kräuter → Heiltrank) und Schmieden (Reparatur, Dietrich) ganz, Schneidern, Runen, Kochen je ein Rezept (NW 6; Texte der Einladungen Homer). · Dazu (NW 10, Chef 04.12., 10:50): Held stellt selbst her (braut, brät; 966); ein Rezeptbuch für alle Handwerke, Rezeptliste mit drei Zuständen (herstellbar, eine Zutat fehlt, gesperrt); Rezepte bei Lehrmeistern, Handwerkern, in Büchern, als Belohnung, beim Händler; NPC-Handwerker stellen gegen Gebühr her. · Vorgänge: 447.4.1, 966.2, 976
- [ ] **3.3** G · Ruf bei den Leuten im Dorf; Wirkung sichtbar: Preis bei Borin und Händler, eine Auskunft mehr (NW 9; Ruf-Gespräche Homer). · Dazu (NW 9, Chef 04.12., 10:50): Ruf je Person steigt durch Aufgaben für sie; guter Ruf bringt günstigere Preise, mehr Auskünfte, Sonderwaren; Ortsruf aus dem Ruf der Leute (wichtige zählen mehr) wirkt auf Wachen und Stimmung; Ruf sinkt nur bei klaren, angekündigten Anlässen (abgebrochene Aufgabe, Verrat); Liste „Bekannte Personen“ mit Rufstufe und Vorteilen. · Vorgänge: 447.4.1
- [ ] **3.4** G · Herstellen und Sammeln: Kräuter, Fisch, Jagd mit Zerlegen; Rezepte am Lagerfeuer und an Werkorten im Dorf; kein Bergbau (Chef 01.11., 11:55: „Erze brauchen wir doch noch gar nicht“), Erz für Schmieden und Runen nur kaufen oder finden (NW 10). · Dazu (NW 10, Chef 04.12., 10:50): Verband aus Kräutern und Leinen (1157); Fundorte wachsen nach; Jagd zerlegt nach dem Sieg (ohne Jagd weniger, nie nichts); Fang nach Rang, Angel und Gebiet; Kette Tier → Kochen, Schneidern (Fell zu Leder), Alchemie, Händler; einfache Rezepte am Lagerfeuer, höhere an Schmiede, Werkbank, Alchemietisch, Gerberei. · Teilhaken: [x] Kräuter pflücken (Chef 04.12.) · Vorgänge: 568, 954a.11, 1157, 966.2, 976, 688
- [ ] **3.5** G · Abnutzung und Reparatur: Zustand, Borin repariert, „Alles reparieren“ (NW 11). · Dazu (NW 11, Chef 04.12., 10:50): vier Zustände Makellos, Benutzt, Beschädigt, Defekt; Leistung sinkt mit dem Zustand, Defektes wirkt nicht, verschwindet nicht; das Spiel warnt rechtzeitig; gegen viel schwächere Gegner kaum Abnutzung, bessere Güte nutzt sich langsamer ab; Handwerker repariert gegen Gold nur bis zu seiner Stufe, mit gutem Ruf günstiger; selbst reparieren nach Rang mit Material und Werkort; Notreparatur unterwegs mit Reparaturset (nur teilweise); Spuren an Trachten folgen dem Zustand. · Borin (Chef 06.12.): repariert anfangs am Tisch im Gasthaus, nur im Dialog; Reparaturset bei Thessa zu kaufen. · Später, eigener Punkt (Chef 06.12., 22:41): Borin bekommt eine eigene Schmiede. · Stand: Zustand, Abnutzung am Kampfende, Borin repariert am Tisch, „Alles reparieren“, Reparaturset bei Thessa abgenommen (Testbuild 312, Chef 08.12., 07:06: „312.1 ✓ – 312.6 ✓“; auf main `f2177fd821`) · Rest offen (Funde der Sitzung Ausrüstung, Chef 08.12., 07:16 „Ja“): Leistung sinkt mit dem Zustand (nicht gebaut, Auftrag „jetzt nicht“); Spuren an Trachten folgen dem Zustand (heute fest „Benutzt“). · Vorgänge: 954a.9
- [ ] **3.6** G · Tiere beruhigen an Wölfen und Wildschwein; Tierbegleiter erst mit dem Pfad Waldläufer (NW 8). · Vorgänge: 954a.10
- [ ] **3.7** G · Profil: Taten und Chronik (Entwurf C, Entscheidung 76). · Vorgänge: keine
- [ ] **3.8** G · Gegenstandskatalog: jeder Gegenstand mit Platz, Stufe, Preis, Modell und Bezugsweg in `tools/gegenstaende/gegenstaende.json`, das Spiel liest nur ihn; Übersicht `LISTE-GEGENSTAENDE.md` erzeugt (458). · Vorgänge: 458.3, 644, 644.2, 644.4, 649.3, 2200

**Stufe 4 · Kapitel 1 fertig** (Prüfung: der Chef spielt ganz durch und sagt „gut“)
- [ ] **4.1** T · Kein Absturz, kein Hängenbleiben, kein Ruckeln auf den Testgeräten des Chefs (Handy und Tablet, 267); Spielstände halten über Updates. · Vorgänge: 30, 1270, 1270.6, 1270.7, 1270.8, 1484
  - **„Weiter“ im Hauptmenü zeigt nichts** (Chef 07.12., 17:43, Fund am Testbuild: nach dem Tippen passiert lange nichts, man weiß nicht, ob es geklappt hat, und tippt hektisch nach; „essentiell“): (1) messen, warum das Laden so lange dauert, und wo möglich schneller machen; (2) sofort beim Tippen: „Weiter“ leuchtet golden, die übrigen Knöpfe sind gesperrt, Überblendung in Schwarz mit Ortsname und glimmender Glut bis der Ort steht. Danach bei 4.5: Ladebild im Stil (schwarz-gold, Tusche) mit Bild des Ortes; je Ort ein selbst gerendertes Standbild wie bei den Zwischensequenzen (Chef 07.12., 20:39: „Wir machen einfach ein Bild grundsätzlich.“). Idee für später: das Bild entsteht beim Laden, als würde es gemalt (Chef 20:39: „halten wir mal einfach als Idee nach“; braucht Aufbau in Teilschritten, weil Godot beim Ortsaufbau kein Bild zeichnet). Vorrat statt eines Bilds: je Ort (Dorf, Wald, tiefer Wald, Höhle, Schenke) mehrere Ansichten wie die Bilder des Intros, auch Nahaufnahmen (etwa Schilf am See); zufällig, nie zweimal hintereinander dasselbe; erst je Ort ein Bild zur Abnahme, dann mehr (Chef 20:41–20:44: „Repertoire an einigen Bildern“, „es gibt unendlich viele Möglichkeiten“). Gestaltung: Bild nicht zwingend formatfüllend, auch kleiner unter dem Text; zwei bis drei Entwürfe im Hochformat zur Wahl, erst dann die Bilder (Chef 20:43, 20:44). Abnahme: Chef am Testbuild.
    - **Stand (07.12., 22:0x):** (2) gebaut und vom Chef am Film abgenommen (07.12.: „Da reicht doch, einen Film anzugucken. Ist doch alles gut.“), auf main (`be047e2`); Film `docs/entwurf/4.1-weiter/film_weiter.mp4`. Messung im Exportbuild am Rechner: Dorf Ortsaufbau 3,4–3,9 s (Netze glTF 1,1 s, Leute und Tiere 0,9–1,1 s, Stoffe 0,6–0,7 s, Held 0,3–0,7 s). Offen: (1) schneller laden (a Netze vorladen, b Figuren-glTF wiederverwenden, berührt `leute.gd`, c Shader) erst nach der Zeile „Weiter (…)“ unter „Gerät“ vom A56.
- [ ] **4.2** T · Jeder Fehler aus den Tests des Chefs behoben (Prüfer: Chef). · Stand: in Arbeit · Vorgänge: 2142
- [ ] **4.3** A · Jeder Ort „Ort fertig“ nach `DESIGN-ABNAHME.md`, sinngemäß in Godot: Dorf, Räume, Flüsterwald, Tiefer Flüsterwald, Blutzahnhöhle. · Vorgänge: 507 (Kampforte Höhle; heute Kampf in der Höhle auf der Waldlichtung), 623.9, 689, 816, 1165, 1563, 1630, 1720, 1745, 1979
  - **Marktplatz überarbeiten** (Chef 06.12., 22:43): stört: geklonte Marktstände, Uniformität, langweiliges Erscheinungsbild. Aufpäppeln mit Objekten und Gegenständen aus den gekauften Packs (Lizenz für kommerzielle Nutzung, Kaufrepo); dazu die Leute mit Tätigkeit aus `LISTE-IDEEN.md` (Händler am Stand, Junge mit Reifen, zwei Frauen am Brunnen). Abnahme: Chef an Bild oder Film.
    - **Stand (07.12., 17:41):** Platz (drei eigene Stände aus dem Fantasy Props MegaKit, CC0, und eigenen Teilen) und je Stand drei Sätze vom Chef abgenommen (07.12., 12:2x); Testbuild 309 alle sechs Zeilen ✓ (Chef 07.12., 17:41), auf main. Übergabe und offene Punkte: `docs/entwurf/4.3-markt/OFFEN.md`. Offen: Leute mit Tätigkeit (neue Sitzung). Bestand „In Gebrauch“ eingetragen.
    - **Leute am Markt: erledigt** (Chef am Film abgenommen: Bram 07.12. „Ja.“, Pim und Brunnen 08.12. „Beide Filme sind gut“, Gwennas Stand 08.12. „Perfekt, so wollen wir das.“; auf main `b81d817`): Bram am Obststand je Tag an einem von drei Plätzen (8–13 Uhr), Pim läuft mit Eisenreifen und Stock (Eigenbau, `reifen.gd`) eine Runde auf dem Pflaster (7–12 Uhr), Liska und Gwenna im Gespräch am Brunnen (16–18 Uhr); je Bewegung Klang (Freesound CC0, `tools/klang/QUELLEN.md`). Daten `karten.json` „taetigkeiten“, Bewegungen UAL1 Pro und UAL2 (Bestand „In Gebrauch“). Kein Testbuild (Staffelung, Chef 07.12., 23:03).
    - **Offen (1) Pim: Schlagbaum oder Markt** (Widerspruch zur Quelle, Entscheidung beim Chef): laut Geschichte zieht es Pim an den Schlagbaum (`docs/STORY-CHRONIK-TEXTE-K1.md:66` „Gwenna sagt, Pim schleiche sich zu oft an den Schlagbaum“; `godot/skripte/geschichte.gd:230` „Pim trottet heim, mit einem letzten Blick zum Schlagbaum“, `:260`), der Tagesablauf (`karten.json` „tagesablauf“.pim) stellt ihn tagsüber auf den Markt (schon vor 4.3 Kachel 15/14, jetzt die Runde mit dem Reifen).
      - `pim_verband_842` bekannt rot seit „Leute am Markt“ (`b81d817`): Pim steht 7–12 Uhr auf der Reifen-Runde (17,14) statt am Schlagbaum (15,14), den die Geschichte braucht (Test Z. 58/111, „mit einem letzten Blick zum Schlagbaum“).
      - Entscheid Chef 08.12., 10:06 (über Sokrates), Option A: Pim bleibt bis zum Heimschicken am Schlagbaum; den Reifen hat er erst danach (bei der Hütte oder auf dem Platz). Geschichte und Test bleiben; bauen macht eine spätere Sitzung.
    - **Offen (2) Nebel:** bei Nebel ist der untere Bildteil schwarz (Spielkamera am Markt; Beleg Filme der Leute am Markt, 07./08.12.). Ursache nicht untersucht.
    - **Laternen nachts ohne Lichtkreis** (Chef 07.12., 11:3x: „nachhalten … genauer anschauen“): am Markt leuchten die Laternen um 23 Uhr nur im Glas, kein Lichtkreis auf dem Boden; schon vor 4.3 so, Ursache offen (Spiel oder Bildskript `markt_bilder_43.gd`). Beleg: `docs/entwurf/4.3-markt/platz_nacht_hoch.jpg`, `vorher_hoch.png`.
  - **Blutzahnhöhle ausbauen** (Chef 08.12., 11:25, über Sokrates; Fund am Ladebild 4.1/4.5): wirkt steril, Boden flach und wie poliert, Wände aus groben Blöcken, wenig darin (Chef: „sehr steril … Boden sehr flach und poliert“). Dazu schwarzes Kreuz im Boden um die Feuerstelle (Kachel 16/15), auf Augenhöhe sichtbar. Bilder `docs/entwurf/4.5-ladebild/schenke_hoehle_neu.jpg`, `ort_hoehle_feuer.jpg` (Zweig claude/ladebilder-ortsblende-v5e3yo). Eigene Sitzung; das Ladebild wird danach neu gerendert (`tools/ladebild/ansichten.json`).
- [ ] **4.4** A · Jede Figur, jedes Haus, jedes Ding im Bestand `LISTE-ABGLEICH-ALT.md` 6 auf „abgenommen“ (Prüfer: Chef; Diogenes misst nebenher, 373). · Stand: in Arbeit · Vorgänge: 417.1, 455.1, 558.1, 861, 1297, 1535, 1621, 1649, 1665, 1676, 1694, 1735, 1973, 2045, 2074, 2091, 2099, 2126, 2131, 2136, 2176, 2182, 1158, 1336 · **Offen (04.12.):** Kutte des Klosterschülers (2045) von main zurückgenommen (7f19ffcf67): mit Umhang stechen zu viele Ecken durch die Kleidung (durchstich_1631, 39 statt höchstens 24); dazu held_klassen_376 und kleid_stufe2_431 noch auf die Kutte anzupassen
- [ ] **4.4.1** A · **Vorrang** (Chef 04.12.): Jede Figur hält ihre Waffe sichtbar richtig in der Hand. · Stand: in Arbeit · Vorgänge: 1694, 2182
  - **Erledigt, auf main:** (1) Einhandwaffen in der festen Faust: Dolch, Kurzschwert, Krummsäbel, Langschwert, Handbeil, Zauberstab; Held unterwegs (Stehen, Gehen) und im Kampf (Stehen, Hieb); Chef 04.12. („es sieht jetzt mal nach einem Griff aus“, Blatt gebilligt), Commit `b90f274585`, Bauserver grün (Lauf 47435193268). (2) Söldner mit Einhandwaffe: derselbe Code wie beim Held, kein eigener Commit; Chef 05.12. („Mach das so“) zum Blatt. (3) Stab (quarterstaff) in eigener fester Faust, unterwegs und im Kampf; Chef 05.12. („Das sieht sehr gut aus“), Commit `c6a8ab022b`, Bauserver grün (Lauf 47496792541). (4) Bogen und Schild links (06.12.): Kurzbogen und Langbogen in der linken Faust, Schild und Rundschild im Kampf am Griff (Stange, ohne Armschlaufe), Unterarm am Brett, Satz Sword & Shield; Held und Söldner; Rückenschild nur am Brett gemessen (schild_406 „Rand hinten“); Chef 06.12. (Bögen, Schildhaltung „Einschaltung passt“, Rundschild, Rückenschild nach Bild; „4.4.1 darf nach main“); voller Lauf 47687010802 rot nur außerhalb (biss_1284, biss_2071, wolf_mess_438, wege_15894, dazu Wackler dreh_1072 und punkte_2147; Notiz an Kampf).
  - **Offen:** Stab und Zweihänder mit zweiter Hand (Chef 05.12., 21:5x: „Ja!“, Stab bleibt im Kampf einhändig, zählt nach den Regeln als vielseitig): brauchen Zweihand-Bewegungen im Kampf (Kaufpaket `ANIMSET.2.HANDED.MELEE.WEAPON`; das Zauberer-Paket hat keinen Stabschlag; mit den Einhandbewegungen reicht der linke Arm nicht an den Schaft, zwei Anläufe am Zweig `ccr-6c939cc3-i6dzj2`) und Modelle (Großschwert, Großaxt, Zweihandhammer, Hellebarde auf main ohne Modell; im Medieval Weapon Pack liegen Großaxt, Hellebarde, Kriegshammer, ein Großschwert fehlt). Code für die zweite Hand in der festen Faust liegt am Zweig, nicht auf main; über der Schulter getragen (Speer, Großaxt unterwegs); linke Waffenhand allgemein (feste Faust nur rechts); Leute im Dorf und Gegner mit Waffen (Goblins u. a., nicht geprüft); Streitkolben, Streitaxt, Morgenstern, Kriegshammer auf main ohne Modell (kommen mit der Staffel, 458.3); im Kampf sieht die Kamera den Hieb von hinten, die Hand ist dort verdeckt. **Turmschild ohne Modell** (Fund 06.12., 19:10, Sitzung 4.4.1 Bogen und Schild): im Ausrüstungsreiter anlegbar, erscheint im Spiel nicht; entweder bis zum Modell aus der Ausrüstung nehmen oder Modell beschaffen (Chef entscheidet).
  - **Rot durch den Stab** (05.12.): erledigt, Chef 05.12., 18:27 („Perfekt, macht das.“), Commit `6b723e1`, voller Lauf 47538632481 am Zweig: stab_menue_1516 und handgelenk_2028 grün, kein Test neu rot. Ursache war die Messung, nicht Faust oder `faust_stab.json`: stab_menue_1516 las die Hand im Kampf ohne die Schicht der festen Faust (R235), handgelenk_2028 zählte den Stab nicht als Verdeckung. drehschritt_2199 ist nicht durch den Stab rot (mit c6a8ab022b grün in Lauf 47500329218, rot ab 823dc2a Ebene); übernommen von 2188.4. Lehre R238.
  - **Lehren:** Lehrenbuch `LISTE-LEHREN.md`, Fall 1694, R230–R237 (feste Faust aus Blender statt gerechneter Finger, Kaufpakete ohne Griffhand, Daumenregel des Chefs, je Griffdicke eine Faust, Stab im Kampf, Prüfbild nach allen Schichten, Gehen im Test, ein Blatt je Schritt).
- [ ] **4.5** A · Signatur nach `DESIGN-STIL.md`: schwarz-gold, Tusche, düster und lesbar; Hauptmenü, Erschaffung, Menüs, Vorspann und Zwischenbilder im selben Look (Prüfer: Chef). · Vorgänge: 292.4, 348.13, 1519
  - **Ladebild je Ort nach „Weiter“ (4.1/4.5): eingebaut**, Chef 08.12., 17:3x im Chat: „Ja“ (zum Bild `docs/entwurf/4.5-ladebild/` und der Ladezeit, nach main). Gestaltung D, Satz oben 2a (Chef 16:24 über Sokrates); Vorrat je Ort Tag/Nacht nach Auswahl Chef 15:04 (`godot/daten/ladebild.json`), Ansichten `tools/ladebild/ansichten.json`, Probe `godot/tests/ladebild_probe.gd`. Ladezeit Dorf am Rechner je 5 Läufe: Schwarz vorher 643–661 ms, nachher 587–689 ms; Ortsaufbau vorher 2,5–2,8 s, nachher 2,5–3,2 s (Rauschen; das Bild wird beim Hauptmenü im Hintergrund gelesen), `godot/tests/ladebild_messung.gd`. Offen: Abnahme am Testbuild (Handy). Offen nach Rat: Waldteiche, wenn die Bäume auf Augenhöhe nicht mehr schwarz sind; Fotos auch für Webseite und Store (5.1). **Fund** (nicht behoben): nach „Weiter“ steht das Schwarz bei Spielstand in Schenke, Wald oder Höhle erst nach etwa 1,5 s, im Dorf nach 0,65 s, auch ohne Ladebild (Messung am Rechner, `ladebild_messung.gd --karte=inn --x=4 --y=6`); Ursache nicht gesucht.
  - **Offen: Ladebild der Blutzahnhöhle** (Chef 08.12., 16:24, über Sokrates): vorerst kein Ladebild; dort bleiben Schwarz, Glut und Ortsname. Nach dem Ausbau der Höhle (4.3) wird ihr Bild neu gerendert (`tools/ladebild/ansichten.json`, Ansichten `hoehle_feuer`, `hoehle_teich`).
- [ ] **4.6** K · Musik je Ort, Tageszeit und Kampf; Umgebung aus echten Aufnahmen je Ort. · Vorgänge: 598 · Bestand 08.12. (Klang): Stücke je Ort (Dorf 3, Wald 5, Höhle 7, Kampf 6, Boss 4, dazu Grund 10, Spur 3, Titel, Sieg, Ende je 1), keine Musik je Tageszeit.
- [ ] **4.7** K · Schritte je Untergrund (74), Raumklang in Innenräumen und Höhle (119), Stimmen der Gegner (18); bisher „wenn Zeit ist“, jetzt Muss, weil die Direktive Klang nennt (Prüfer: Chef). · Vorgänge: keine · Teilhaken: [x] Schritte je Untergrund (74): Waldboden, hohes Gras, Geröll/Knochen, Teppich (Chef 08.12., Film Wald: „Fulm mit Geräuschen passt.“); [x] Raumklang (119), auch für Schritte (Chef 08.12.: „gerade Schritte erzeugen doch auch ein Echo“), dazu Keuchen höchstens drei Atemzüge (Chef 08.12., Filme Höhle und Schenke: „Passt, danke sehr.“; Abnahmen im Chat der Sitzung Klang nach den Meldungen 09:55 und 11:12); auf `main` 1dc2e0e; [ ] Stimmen der Gegner (18) offen (Sitzung Kampf) · offen: Bildrate nur am Rechner gemessen (vorher 3,1–3,2, nachher 3,1–4,5 Bilder je s), Messung am Handy mit Testbuild 313
- [ ] **4.8** G · Namen nach dem Glossar, keine SRD-Begriffe im Spiel (E 24, E 25, E 27; NW 12; `regelcheck` zählt die Reste, 446). Wächter 870.11 greift, Aufräumen 870.13 nach dem Kotlin-Ausstieg. · Stand: in Arbeit
- [ ] **4.9** W · Englisch durchgehend (Homer, Tom). · Vorgänge: keine
- [ ] **4.10** W · **Durchgespielt:** der Chef spielt Kapitel 1 einmal ganz durch und sagt „gut“ (Prüfer: Chef).

**Stufe 5 · marktreif** (338; Prüfung: Kapitel 1 öffentlich im Play Store)
- [ ] **5.1** S · Store-Seite, Texte und Bilder (Homer, Sokrates); Impressum (Datenschutzseite online, 252); Gewerbeschein und Preis (142, 45); Repo privat (109); 12 Tester, geschlossener Test 14 Tage, Prüfung durch Google. Vorlauf (142, 109, 142.3) läuft schon jetzt daneben, weil er lange dauert. · Stand: in Arbeit · Vorgänge: 45, 109, 142, 142.3, 142.4, 622, 780 · **Bilder (Chef 08.12., 11:1x):** eine Auswahl der Ladebilder aus 4.5 nach deren Abnahme auch auf die Webseite (bornwire.de, Seite zum Spiel) und in den Store; vorher je Kaufpaket im Bild belegen, dass Werbebilder aus eigenen Renderings erlaubt sind (Regel 6).

**Stufe 6 · SRD im Code abgelöst** (nach dem Marktstart; der Spieler sieht es nicht)
- [ ] **6.1** G · Auch im Code keine SRD-Werte mehr, der Lizenzhinweis „SRD 5.1 · CC BY 4.0“ entfällt; `regelcheck` ohne Treffer (446).

## Orte und Welt je Zeile (479, Chef 02.11., 20:14: „479 (1) ja. (2) A.“; ersetzen 2.11 und 4.3)

Quelle: der alte Kotlin-Code (`core`, `app`), abgeglichen mit `LISTE-ABGLEICH-ALT.md` und dem Stand in `godot/` auf `main` (Arbeitszweige nicht mitgezählt). Je Zeile zwei Häkchen: **begehbar** (Stufe 2: geht im Spiel wie alt) und **fertig** (Stufe 4: „Ort fertig“ oder „gut“ von dir). Stand Godot: **da** = vorhanden, **teils** = nur ein Teil, **fehlt**.

**Orte** (acht Karten im alten Spiel; die Blutzahnhöhle hat eine Ebene)

| Nr. | Ort | Godot heute (04.12.) | begehbar (Haken: Chef 04.12.) | fertig |
|---|---|---|---|---|
| O1 | Dorf Bornim (5 Leute, Hühner, Hund, Vögel, Schmetterlinge) | teils: 5 Leute, Hühner, Ziege, Kaninchen, Schmetterlinge; Vögel nur als Klang, Hund fehlt; abgenommen ohne Hund (Chef 04.12.) | [ ] | [ ] |
| O2 | Gasthaus „Zum Schlafenden Greif“ (Rowena, Borin, Katze) | teils: Rowena, Borin; Katze fehlt; abgenommen ohne Katze (Chef 04.12.) | [ ] | [ ] |
| O3 | Thessas Kramladen | da | [x] | [ ] |
| O4 | Haus des Ältesten (Aldric) | da | [x] | [ ] |
| O5 | Tempel des Morgenlichts (Osric, Lyra nach der Rettung) | da (Lyra nach der Rettung) | [x] | [ ] |
| O6 | **Flüsterwald** (Garrick, 11 Gegnerarten, Teiche, Frösche, Libellen) | da, begehbar (2.14); Frösche, Libellen fehlen (509); abgenommen ohne Frösche, Libellen (Chef 04.12.) | [ ] | [ ] |
| O7 | **Tiefer Flüsterwald** mit Morwens Hütte, Endgegner Grimmzahn | da, begehbar (2.14): Morwens Hütte, Grimmzahn | [x] | [ ] |
| O8 | **Blutzahnhöhle** (Lyra gefangen, Endgegner Krogg und Grak, 10 Gegnerarten; Krogg erst abnehmen, wenn Morwens Rauch aus O7 im Spiel zu bekommen ist, 427.1) | da, begehbar (2.14): Krogg, Grak, Lyra | [x] | [ ] |
| O9 | Kampforte Wald (Lichtung, Waldrand, Teich, Baum, Felsen, Steinkreis) | da: Lichtung, Waldrand, Teich, Baum, Felsen, Steinkreis | [x] | [ ] |
| O10 | Kampforte Höhle (Eingang, Gang, Halle, Teich, Lager) | da (507, auf main 04.12., 247adc3) | [x] | [ ] |

**Welt** (gilt an jedem Ort)

| Nr. | Merkmal | Godot heute (04.12.) | begehbar | fertig |
|---|---|---|---|---|
| W1 | Tageszeit, Tag und Nacht | da | [x] | [ ] |
| W2 | Schatten nach Sonnenstand (morgens, mittags, abends) | da | [x] | [ ] |
| W3 | Wetter: Regen, ferne Blitze und Donner, Regen als Klang | fehlt (1210) | [ ] | [ ] |
| W4 | Spuren: Fußspuren nach Regen, Blut, Staub beim Rennen (auch im Regen) | teils: Staub auf Erdwegen; Fußspuren, Blut fehlen (416.6); Vorhandenes abgenommen (Chef 04.12.) | [ ] | [ ] |
| W5 | Tagesablauf der Leute, Stammplätze | teils: Tagesablauf da, Stammplätze unklar; Vorhandenes abgenommen (Chef 04.12.) | [ ] | [ ] |
| W6 | Leute machen auf sich aufmerksam (Zeichen, Geste: Hand heben, winken, nicken, Krug heben) | teils: Zeichen „!“ und Ruf; Geste fehlt (134); Vorhandenes abgenommen (Chef 04.12.) | [ ] | [ ] |
| W7 | Leute schauen den Helden an, wenn er nah ist, nach 10 s nicht mehr | da (10 s) | [x] | [ ] |
| W8 | Ruhebewegungen aller Figuren (Leute, Monster, Tiere) und Atmen im Stand | da: Leute, Dorftiere, Monster auf der Karte | [x] | [ ] |
| W9 | Garrick am Feuer (nickt ein, fährt auf, wenn der Held kommt) | teils: Garrick am Feuer schaut, trinkt; Einnicken fehlt (531a); Vorhandenes abgenommen (Chef 04.12.) | [ ] | [ ] |
| W10 | Rudel und Leibwache folgen dem Anführer auf der Karte | fehlt: Rudel erst im Kampf | [ ] | [ ] |
| W11 | Jedes Tier und Lebewesen mit eigenem Laut (Vögel, Grillen, Eule, ferner Wolf; Monster schnüffeln, knurren) | teils: Vögel, Grillen, Eule, Wolf, Hühner, Ziege, Knurren; Frösche, Katze, Hund fehlen; Vorhandenes abgenommen (Chef 04.12.) | [ ] | [ ] |
| W12 | Umgebungsklang je Ort (Fluss, Teich, Tropfen, Feuer, Raumklang) | teils: Teich fehlt (598); Vorhandenes abgenommen (Chef 04.12.) | [ ] | [ ] |
| W13 | Musik je Ort und Tageszeit | teils: Musik je Ort; je Tageszeit fehlt; Vorhandenes abgenommen (Chef 04.12.) | [ ] | [ ] |
| W14 | Schritte je Untergrund, Keuchen | da | [x] | [ ] |
| W15 | Licht: Fackel, Sichtweite des Helden | da (344) | [x] | [ ] |
| W16 | Ortslicht: Laternen, Fenster, Kerzen, Pilze, Kristalle, Mond | da: Laternen, Fenster, Kerzen, Pilze, Kristalle, Mond | [x] | [ ] |
| W17 | Feuerschein auf Figuren | da | [x] | [ ] |
| W18 | Wasser lebt (Glitzern, Regenringe, Lichtspiegel) | teils: Glitzern, Spiegel; Regenringe fehlen; Vorhandenes abgenommen (Chef 04.12.) | [ ] | [ ] |
| W19 | Kartenrand: Wald läuft ins Dunkel | da | [x] | [ ] |
| W20 | Rauch aus Kaminen | da (aus Effektpaket im Build) | [x] | [ ] |
| W21 | Kleinleben Dorf: Katze, Hund, Vögel fliegen vor dem Helden auf | fehlt: Katze, Hund, auffliegende Vögel (Hühner flattern auf) | [ ] | [ ] |
| W22 | Kleinleben Wald: Frosch, Libelle, Schmetterling, Glühwürmchen | teils: Schmetterling, Glühwürmchen; Frosch, Libelle fehlen (509); Vorhandenes abgenommen (Chef 04.12.) | [ ] | [ ] |
| W23 | Leute auf eigenem Modell statt eines gemeinsamen Kopfs (475) | da | [x] | [ ] |
| W24 | Nebel des Krieges in der Wildnis wie alt: schwarz, was nie gesehen wurde, gedämpft, was gerade nicht in Sicht ist (`Fog.kt`; 502, Chef 03.11., 07:30) | da | [x] | [ ] |
| W25 | Sichtfeld des Helden: Bäume, Felsen, Wände sperren die Sicht; Form vor dem Bau als Vorlage an dich (alt Kegel 160° plus kleiner Kreis; 502) | da (rundum statt Kegel, 505 C) | [x] | [ ] |

„da“ heißt nur: im Code gefunden, nicht von dir abgenommen (Abgleich 04.12. auf main 153df16f6b, nur Code gelesen, kein Build). Geprüft nur Kopf und einzelne Stellen der Godot-Dateien; ob jedes Merkmal dem alten Stand voll entspricht, sagt erst dein Häkchen.

## Wochenziel 16.–22.11.: Kampf passt, mit festen Plätzen (Perikles, gesetzt 16.11., 00:0x; ersetzt das vom 09.11.)

**Du kämpfst im Sammelbuild mit 1072 gegen Wölfe, Ratten und Grimmzahn und sagst „Kampf passt“: jede Figur hat ihren Platz und ihre Bahn, Nahkampf trifft nur, wen er treffen darf, der Wolf duckt sich, springt und beißt sichtbar, und was der Bericht sagt, sieht man.** Das Ziel vom 09.11. ist nicht erreicht (dein „Kampf passt“ fehlt; 1072 stand auf deinen Halt 13.11., 23:35, dann nach 930.6, 14.11., 20:31). Es gilt weiter „Kampf zuerst, nichts Neues“; Muss sind die Zeilen unten, deine „jetzt“, „bitte machen“, Kampffunde und Abstürze, dazu alle offenen Muss im Bereich E Kampf (Tafel oben). Kür baut diese Woche keiner. Termine gibt es keine, die Reihenfolge gilt; Fertiges wird binnen 6 h vorgelegt (1312).

| Reihenfolge | Vorgang | Wer | fertig, wenn |
|---|---|---|---|
| 1 | dein Test t290; danach Sammelbuild mit allem Fertigen (ohne Build heute: Tom 4, Jerry 5, Spike 3) | du; wer zuerst 4 hat, bittet (317) | `vorgang.py build`; nichts Gebautes liegt länger als 6 h ohne Vorlage |
| 2 | **1072 Plätze und Bahnen** auf den Abständen des Glutsystems (Schritt 2 frei, 1349), danach 1068 Ring bei großen Schlägen, 1224 Berührung sperrend | Jerry | dein Probekampf: kein Wolf läuft außen herum, Tausch auf Bahnen |
| 3 | Kampffunde: 1305 hintere Reihe, 1291 Nebenhand, 1275 Kerben wie `DESIGN-GLUT.md`, 1323 Kampfmeldungen, 1292 Klosterschüler, 1333 Schildstoß, 1340 Sterben Skelett; 1284a entscheidest du | Jerry | wie in der Zeile |
| 4 | 760 Blut am Helden, dann 1043 Ausweichen im Sprung, 1032 Angriff mit Bewegung, 931 Ducken | Jerry | ein Film je Punkt, dein 👍 |
| 5 | 1288 Kerben (Verstreichen, Mitnehmen); 709 und 709.1 nach dem Gesamtbild | Sokrates, dann Jerry | Vorlage bei dir; 709 wieder startbar |
| 6 | Tom: 1341, 1044 (Bildlauf steht, Ablehnung der Rechteprüfung), dann 431 Körper je Volk (Teilprojekt 3); bietet Jerry Übernahme aus 3 an (Jerry 29 Muss, Tom 17) | Tom | wie in der Zeile |
| 7 | Spike: 1300 atem rot, 1303 Stufen im Dunkel, dann 698 Grafikstufen | Spike | Kerntest stabil grün; Höhle ohne Flecken |
| 8 | Tuffy: Jerrys Kampffunde aus 3 neben Jerrys Arbeit (1364, 1371; Chef 16.11., 07:02); jede Entwicklerrolle ohne eigenes Muss nimmt Muss aus ihrem Fach (Übernahme 1364) | Tuffy, Tom, Spike | keine Entwicklerrolle leer, solange Jerry startbares Muss hat |

**Stärkstes Gegenargument:** zweite Woche dasselbe Ziel, während Teilprojekte 4–8 der Abnahmeliste ganz ruhen; „Kapitel 1 durchspielbar“ rückt nicht vor. **Entkräftet:** „Kampf zuerst“ ist dein Wort und nicht zurückgenommen; die Gegner und Kampforte der Höhle (494, 507) hängen an Plätzen und Bahnen aus 1072 und würden sonst doppelt gebaut; Tom und Spike arbeiten daneben an 431 und Technik. Sobald du „Kampf passt“ sagst, lege ich dir die Reihenfolge von 4–8 vor.

**Nachtrag 16.11., 09:0x (Perikles):** Zeile 8 nach 1364/1371; Themenblock „Alles an einer Stelle“ (1382) unter Kapitel 1, Bau erst nach Bauplan Sokrates und Gespräch (1236), diese Woche kein Bau.

**Mit diesem Wochenziel entschieden (Perikles):** M? → K: 1174 Körperregler (hängt an 431), 1211 Leuchtfunke (Prüfauftrag ohne „jetzt“), 999.2 Armbrust (ruht, Kauf), 906 (überholt laut Sokrates 1186). Reifes aus `LISTE-IDEEN.md` holt diese Woche keiner („Borin trinkt am Tisch“, Homer 1264, bleibt dort bis nach „Kampf passt“).

## Wochenziel 09.–15.11.: Der Kampf funktioniert (Perikles, gesetzt 09.11., 10:1x; neu geordnet 12.11., 16:5x nach 1052; ersetzt durch das vom 16.11. oben; nicht erreicht)

**Du kämpfst im nächsten gemeinsamen Build (281) gegen Wölfe, Ratten und Grimmzahn und sagst „Kampf passt“: der Held sieht ordentlich aus, jeder Angriff trifft den Gegner sichtbar, der Kampf zeigt, was geschieht (Ring lesbar, Ausweichen, Angriff mit Bewegung, Zustände an den Figuren, Bericht in Farbe), die Gegner laufen frei statt auf Schienen, drehen mit Schritten und zeigen dir nicht den Rücken, der Kampf ist flott.** Der Umhang gehört nicht mehr dazu: gestoppt, Vorlage für irgendwann (861, Chef 12.11., 07:10). Grundlage: „Kampf zuerst, nichts Neues“ (Chef 08.11., 21:36, Archiv). Muss sind nur die Zeilen unten, deine „jetzt“, deine „bitte machen“ und Abstürze. Was ohne Kampfbezug neu gebaut würde, ruht mit dem Stand „ruht, Kampf zuerst (338.1)“; gestrichen wird nichts. Kür baut diese Woche keiner. Termine gibt es keine, die Reihenfolge gilt. Der alte Stand (Build 271, Schritte 1–8 vom 09.11.): Git, Stand vor „Perikles: 1052“.

| Reihenfolge | Vorgang | Wer | fertig, wenn |
|---|---|---|---|
| 1 | Build 280 auf `main`: 1029 schalter_1024 grün, PR #199 zusammenführen (deine Freigabe 15:55) | Jerry | PR #199 gemischt; an 280 hängen alle neuen Zweige beider Teams |
| 2 | **Sammelbuild 281** gleich danach (1055): alle fertigen Zweige beider Teams (45 Punkte warten: Tom 14, Jerry 31); Prüfliste als Kampfweg, Kampf zuerst, jede Zeile ohne Vorwissen prüfbar, gegengelesen vor dem Baustart (1020.1) | Jerry stellt zusammen; du testest | dein Test von t281, danach `vorgang.py build 281`; senkt die Sperre 620.1 B (Stand 13.11.: Jerry 34 → 20, Tom 23 → 20; mit 282 Jerry 17, Tom 6) |
| 3 | **Der Kampf zeigt, was geschieht** (ein Paket, am Kotlin-Bild gemessen): 1039 Ring lesbar, 1043 Ausweichen sichtbar, 1025 und 1032 Angriff mit Bewegung, 1036 Zustände an Figuren, 1031 Bericht in Farbe; was davon gebaut ist, fährt in 281 | Jerry | dein Probekampf in 281: jede Handlung ist zu sehen |
| 4 | Drehen mit Schritten: 1040 Grimmzahn, 1040.1 Leute (Wiederholfund t268) | Jerry, Tom | keine Figur dreht sich mehr wie eine Puppe auf der Stelle |
| 5 | danach Jerry: 1041 Platztausch im selben Takt, 1034 ein Probekampf für alles; Ring öfter (1048, Vorlage bei dir) wird erst nach 1039 gebaut | Jerry | wie in der Zeile |
| 6 | Tom: übrige Funde aus t280 (1022 Kartenrand, 984.1), dann 1044 Standpose der Frauen (dein „bitte machen“ 16:08); Tom hat Luft und bietet Jerry Übernahme an (`ROLLE-ENTWICKLUNG.md`, Stau 114 Muss bei Jerry) | Tom | wie in der Zeile |

**Stärkstes Gegenargument zur neuen Ordnung:** Ein Sammelbuild mit 45 Punkten ist schwer zu testen, und die Funde aus t280 kämen mit einem kleineren Build schneller. **Entkräftet:** beide Teams stehen unter Sperre, bis getestet ist; ein Build löst beide, die Prüfliste stellt den Kampf nach oben, du kannst nach dem Kampfteil abbrechen und den Rest später prüfen.

**Große Punkte danach** (1061): stehen seit 1233 oben als „Teilprojekte bis Kapitel 1 fertig“, mit Zahlen. Aus 1061 bleibt: 431 vor jedem weiteren Figurenfeinschliff (372, 397, 513, 1044 ausgenommen), weil Kleidung und Rüstung sonst zweimal angepasst werden; „Kapitel 1 durchspielbar“ läuft neben 3 (Spike und Jerry), sobald der Kampf passt.

**Stärkstes Gegenargument (1061):** 431 vor dem Durchspielen schiebt Höhle und Nebel weiter, Ziel seit 03.11. **Entkräftet:** 431 ist Figurenarbeit bei Tom, Höhle und Nebel laufen bei Spike und Jerry daneben; der Held ist, womit sich der Spieler identifiziert (Chef 17:38), und jeder Figurenfeinschliff vor 431 wäre doppelte Arbeit.

**Mit diesem Wochenziel entschieden (Perikles):** M? der Prüferbefunde 725–742 → K, meine ruhen; 515 Truhen und 568 Ernten → M (Abnahme 2.8, 3.4), ruhen bis „Kampf passt“; Reifes aus `LISTE-IDEEN.md` holt diese Woche keiner (nichts Neues); „Verwerfen?“ als eine Chefsache (743).

## Wochenziel 03.–08.11.: Kapitel 1 durchspielbar (Perikles, gesetzt 03.11., 07:1x nach 488; ersetzt durch das Wochenziel 09.–15.11. oben; nicht erreicht, 496 nicht gebaut)

**Du spielst Kapitel 1 einmal von Anfang bis Ende am Handy: vom Dorf durch den Flüsterwald und den Tiefen Flüsterwald bis in die Blutzahnhöhle und zurück zu Aldric.** Grundlage 488 (Chef 03.11., 06:44, „488 ja“): Feinarbeit am Aussehen ist eingefroren; Vorrang hat, was zum Durchspielen fehlt. Die Geschichte von Kapitel 1 (alle Gespräche und Quests bis „chapter1_done“) ist in Godot schon gebaut (390, `geschichte.gd`), ebenso Kämpfe gegen Wölfe, Grimmzahn, Grak und Goblins im Kampfort zum Ausprobieren (`kampf/probe.gd`); Ratten, Fledermäuse und Spinne stehen dort nur als Wolfsfigur. Es fehlen die Orte außerhalb des Dorfs und ein Teil der Gegner. Muss sind die Zeilen unten und was du ausdrücklich „jetzt“ sagst; alles andere ist Kür oder wartet „nach dem Durchspielen“ (Liste unten). Bis Sa 07.11., 20:00 arbeiten nur Tom, Jerry und Spike (468a).

| Reihenfolge | Vorgang | Wer | fertig, wenn | Schätzung |
|---|---|---|---|---|
| 1 | Build 204 testen (t204); 489 Musik- und Effektschalter im Hauptmenü, 406.2 Angriff gehen und Parade (deine „jetzt“) | du; Jerry | wie in der Zeile des Vorrats | – |
| 2 | **Wald:** 490 Flüsterwald, 505 Nebel des Krieges, 491 Tiefer Flüsterwald mit Morwens Hütte und Grimmzahn (479 A), 493 Kampforte Wald, 506 Untote (Skelett, Zombie, Ghul) | Spike (Team Tom) | Held geht vom Dorf in den Wald und weiter, trifft Garrick und Morwen, Gegner stehen auf der Karte und starten den Kampf, Kräuter, Teiche, Kartenrand; geht wie alt (`Story.kt:524`, `:619`) | etwa 18 S: Wald 4, Tiefer Wald 3, Kampforte 3, Untote 8 (348.14, dort mit Bilderrunden) |
| 3 | **Gegner:** 494 Wildschwein, Riesenspinne, Hundertfüßer, Stirge, Ockergallerte, Krogg, Ratten und Fledermäuse mit eigener Figur (348.12 Goblin gehört dazu); 507 Kampforte Höhle | Jerry | jeder Gegner aus dem alten Spiel kämpft an seinem Ort; Modelle in der Reihenfolge, in der du ihnen begegnest, je Gegner höchstens ein Lauf, Feinarbeit danach | etwa 18,5 S: Gegner 15,5, Kampforte Höhle 3 (348.14 vom 26.10., mit Bilderrunden) |
| 4 | **Höhle und Prüfung:** 492 Blutzahnhöhle mit Grundriss, Krogg, Grak, Lyra, Tor und Schlüssel; 495 Zufallsspieler spielt Kapitel 1 in Godot durch (Abnahme 2.2) | Tom (nach den Befunden aus Build 204) | Höhle geht wie alt (`Story.kt:731`); ein Programm spielt Kapitel 1 bis „chapter1_done“ durch und meldet, wo es hängenbleibt, bevor du spielst | Höhle etwa 8 S, Zufallsspieler schätzt die erste Sitzung |
| 5 | 496 Durchspiel-Build aus 2–4 und 478 (dein „jetzt“ 07.11.) | Jerry stellt zusammen | du spielst Kapitel 1 ganz durch; deine Befunde sind Muss, Aussehen nach Gewicht | – |
| vor 5 (478 jetzt, 07.11.) | 478 Rechenkern des Kampfs auf BRS, dann 2.3 mit Tom (470 Erschaffung, 471 Fertigkeiten, 472, 473 ins Spiel) | Jerry, Tom | wie Abnahme 2.3 | 3–4 Sitzungen (478) |

**Kampf im Durchspiel-Build nach dem BRS** (478, Chef 07.11., 16:3x: „Wir packen das BRS auf jeden Fall jetzt auch mit dazu“; ersetzt die Abwägung darunter): 478 und danach 2.3 kommen vor 496, parallel zu 492 und 505. *Bisher (03.11.):* er rechnet noch nach dem alten Regelwerk; das BRS kommt mit 2.3 gleich danach. **Stärkstes Gegenargument:** Was du beim ersten Durchspielen über Kämpfe sagst, gilt nur bedingt, weil 2.3 die Zahlen ändert; die Oberste Direktive verlangt das BRS. **Entkräftet:** Orte, Wege, Geschichte und Gegner hängen nicht an den Regeln; du sagtest „dass irgendwann das Spiel an sich fertig wird und ich durchspielen kann“, und mit 2.3 vorab kämen 3–4 Sitzungen vor dein erstes Durchspielen; Stufe 4 verlangt ohnehin ein zweites Durchspielen (4.10).

**Antworten an die Teams (Perikles, 488):** 471 Fertigkeiten ins Spiel mit 2.3 (Votum Tom A); 458.3, 455.2, 348.13 (Tom), 461.1, 460 (Jerry) nach dem Durchspielen; 348.12 Goblin geht in 494 auf; 417, 463, 406 (passt) in den nächsten gemeinsamen Build.

### Nach dem Durchspielen (488)

Eingefroren am 03.11.; gestrichen wird nichts. Nach deinem ersten Durchspiel ordnet Perikles diese Liste nach dem Gewicht deiner Befunde. Einzelheiten in der Zeile des Vorgangs.

**Erstes Wochenziel danach: Referenzszene** (620.4, Chef 07.11., 21:29: „620.4 A“; Archiv): Hauptmenü → Erschaffung → Vorspann → Dorf bei Tag (Marktplatz, Schänke innen, Schlagbaum mit Jorin und Garrick) → Flüsterwald → erster Wolfskampf bis zum Sieg, ganz fertig als Maß für alle weiteren Orte; fertig, wenn du sie durchspielst und „gut“ sagst. Tom (Dorf, Leute) und Jerry (Wolfskampf, Klang) schätzen sie, sobald 496 steht.

- 463.1 Umhang und Robe: Ärmel, Stiefel, Kettenhemd, Haut, Boden (Tom)
- 417 Tragart: Rumpf dreht beim Rennen, Füße rutschen, Schild steht ab, Kornfeld, Stabgang (Tom, Archiv 417)
- 438a Hinfallen und Aufstehen: Klinge quer im Kleid, Hand ruckt (Jerry)
- 431f Haut der Orkfrau, 431 Völker als Modelle, 475 Leute auf eigenem Körper (Tom)
- 455.1, 455.2 Roben, Netzliste und Größenfilm; 458.3 Netze des Gegenstandskatalogs; 476 Symbole der Ausrüstung (Tom)
- 348.13, 348.13b Tusche nach Lichtrichtung und Fackel; 302.1–302.3 Tusche an Figuren, Karte, Vorspann (Tom)
- 461.1 Grundstand Kampfort, 460 Kamerafahrten (Jerry, Tom)
- 372 Feinschliff Held; 387 gekaufte Tiere (Tom, Jerry)

## Wochenziel 02.–08.11. (Perikles, gesetzt 02.11., 11:2x; ersetzt durch das Wochenziel 03.–08.11. oben, 488)

**Stufe 1 „Kern spielbar“ ist gebaut und liegt dir als Build vor: Erschaffung, Fertigkeiten durch Tun, Heldenstufe und Monsterwerte nach dem BRS, gerechnet mit den Zahlen der Simulation 444.** Termine gibt es keine; die Reihenfolge gilt. Muss (M) sind die Vorgänge unten und jeder Rückläufer aus deinem Urteil (höchstens zwei Läufe je Urteil, 389, 407); alles andere ist Kür, auch Filme ohne dein Urteil dazwischen.

| Reihenfolge | Vorgang | Wer | fertig, wenn | Schätzung |
|---|---|---|---|---|
| 1 | von dir genannt (468): 463 Umhang und Robe geschlossen, 348.12k Grak, 427 Bestiarium, 467 Ausdauer nach BRS | Tom, Jerry, Sokrates | wie in der Zeile des Vorrats | – |
| 2 | 470 Bau BRS 1.1 Erschaffung | Tom | Erschaffung nach 1.1 im Testmenü, Zahlen aus der Datendatei; ins Spiel mit 2.3 (470a B) | 2 Sitzungen (447.2) |
| 3 | 471 Bau BRS 1.2 Fertigkeiten durch Tun | Tom, Kampfteil mit Jerry | Fertigkeiten steigen im Spiel nach 1.2 | erste Sitzung schätzt |
| 4 | 472 Bau BRS 1.3 Heldenstufe | Jerry | Heldenstufe im Spiel nach 1.3 | erste Sitzung schätzt |
| 5 | 473 Bau BRS 1.4 Monsterwerte | Jerry | Werte der Monster von Kapitel 1 als Daten und Regeln (`brs.gd`); der Kampf rechnet damit ab 2.3 (470a B) | 1 Sitzung, 1 Runde (447.3) |
| 6 | gemeinsame Builds aus den wartenden Änderungen, dann Stufe 1 als Build | Jerry stellt zusammen | höchstens 6 Änderungen je Build (317); du spielst Dorf und Wald an | – |
| 7 | 469 Ring ohne Klassen (aus deinem Urteil 406.1) | Jerry | wie in der Zeile des Vorrats | – |

**Stärkstes Gegenargument:** Figuren und Bewegungen, die du gerade beurteilst, rücken nach hinten. **Entkräftet:** sie bleiben Muss als Rückläufer deines Urteils, nur ohne Läufe auf Vorrat; ohne Stufe 1 lässt sich keine spätere Stufe abnehmen.

## Ausführlicher Stand (Zeile 10 des [Tagesberichts](ARBEIT-TAGESBERICHT.md); Perikles montags neu; ersetzt seit 448 den täglichen Stand zum Marktstart und das Dashboard)

**Stand 03.11., 07:1x** (Wochenzählung von Diogenes 02.11.; Zahlen je Tag im [Tagesbericht](ARBEIT-TAGESBERICHT.md))

| Stufe | Stand | was als Nächstes |
|---|---|---|
| 1 Kern spielbar | 2 von 4 abgenommen: 1.1 Erschaffung, 1.4 Monsterwerte (720, 09.11.). 1.3 Heldenstufe (472) noch nicht getestet (Aufstieg mit dem BRS); 1.2 Fertigkeiten (471) als Regeln nur auf einem Zweig, nicht im Spiel; Spike macht sie fertig (471 A), sichtbar mit 762. Simulation 444 gerechnet, nicht von dir abgenommen. | dein Test von 1.3; 762 |
| 2 Kapitel 1 durchspielbar | 0 von 12. Dorf, Räume und Wolfskampf spielbar (Build 146). Geschichte und Gespräche von Kapitel 1 gebaut (390). Flüsterwald, Tiefer Flüsterwald, Blutzahnhöhle und ein Teil der Gegner fehlen in Godot. Kampf rechnet noch nach dem alten System (2.3). | Wochenziel 03.11.: 490–496, dann 478 und 2.3 |
| 3 Alle Systeme angelegt | 0 von 8. Gegenstandskatalog angelegt (458). | nach Stufe 2 |
| 4 Kapitel 1 fertig | 0 von 10. Feinarbeit am Aussehen eingefroren (488); 463 Umhang, 417 Tragart, 406 Schild am 03.11. mit „passt“ eingefroren, Mängel auf der Liste „Nach dem Durchspielen“. | nach deinem ersten Durchspiel |
| 5 marktreif | Gewerbeschein offen (du, Vorgang 142 beim Chef) | – |
| 6 SRD im Code abgelöst | nach dem Marktstart | – |

**Woche 25.10.–01.11. (Diogenes):** Wochenziel nicht erreicht; Anteil Muss an den Kosten 95 %; Anteil Tom, Jerry, Homer 75 %; Kosten etwa 3978 $ Rechenwert in 424 Sitzungen. **Diese Woche:** Wochenguthaben 36 % am Montagmorgen (Ziel etwa 11 % je Tag, 468).

<details><summary>Alter Stand vom 01.11. (Blöcke T–S, Risiken, Reihenfolge); gilt nicht mehr, steht hier nur bis zum nächsten Montag</summary>


**Stand 01.11., 00:15: gelb. Seit 31.10. gilt deine neue oberste Direktive: kein Termin, fertig ist, was die Abnahmeliste oben erfüllt.** Die Liste liegt dir zur Abnahme vor (Chefsache 418); bis zu deinem Wort ampeln wir nach ihrem Entwurf, Block für Block. Das spielbare Godot-Spiel (Dorf und Waldkampf, 399) hast du am 31.10. gegen 20:40 mit Build 143 getestet; von deinen neun Befunden (416) ist einer abgenommen, vier sind gebaut, einer in Arbeit, drei offen (einer davon Kür). 15 neue Änderungen (Tom 7, Jerry 8) warten auf den nächsten gemeinsamen Build; höchstens 6 je Build (317), also mindestens drei Builds. Dazu 5 Punkte aus Build 143, die du noch abnimmst (Spielfassung, Innenräume, Klang, Dorf, Kampfort). Das alte Regelwerk ruht auf dein Wort („keine Energie mehr in das alte SRD-System“, 424); Spielsystem 2.0 ist als Nachschlagewerk beschrieben (Entscheidungen bis 75, Sokrates gleicht ab, 422; Diogenes liest quer, 441), gebaut wird es erst nach deinen Antworten zu den offenen Entwürfen (413a) und zum Umfang für Kapitel 1 (418). Kein Block ist rot; die meisten warten auf diese beiden Antworten.

**Heute für dich:** steht immer aktuell in der [Chefsache-Übersicht](chefsache/README.md) (Entscheiden, Billigen, Ansehen, Testen, Tun); ein Werkzeug schreibt sie bei jedem Push, keiner von Hand (275).

**0. Meilenstein Umzug** (jetzt Teil von Block W): die Umzugsliste (seit 10.11. Bestand in `LISTE-ABGLEICH-ALT.md` 6) hinkt der Spielfassung nach und wird Mo 02.11. mit Wochenziel 2 neu gezählt; ihre Zeilen zum alten Regelwerk ruhen (424).

**1. Stand je Block der Abnahmeliste** (Ampel; Termine gibt es keine, Reihenfolge und Schätzung kommen mit Wochenziel 2 am Mo 02.11.)

| Block | Ampel | warum (Vorgänge) |
|---|---|---|
| T Ohne technische Fehler | gelb | Build 143 lief bei deinem Test. Gebaut: Tasten in der Erschaffung (416.1), Platzwechsel mit Dorfbewohnern (416.2), Kampflog schließt (416.5), Aktionsknopf am Tresen (416.7); offen: Rennen „wie Hochsprung“ (416.4), Leute drehen sich zum Helden (416.8), Fußspuren (416.6, Kür). Menü System abgenommen, Testmenü bekommt Icons (425). Tests und Zufallsspieler (ein Programm, das Kapitel 1 selbst durchspielt) auf den Regeln 2.0 gibt es erst, wenn 2.0 gebaut wird. Tablet (267) bei deinem nächsten Tablettest. |
| A Aussehen und Signatur | gelb | Bei dir zum Ansehen, jeweils nur „passt“ oder was anders sein soll: Held im Kampfort wie im Dorf (Film 403; Bewegung „gut“, 23:31), Waffen in der Hand beim Gehen (Probe Stab, Axt, Bogen, 417); zu entscheiden: Aussehen der Völker (430). Innenräume wie alt (399.5) sind in Build 143. Feinschliff der Tuschelinien ruht, bis das Spiel steht (348.13b). |
| K Klang und Musik | gelb | Tierlaute (401), Blende und Herzschlag vor dem Kampf (402) sind gebaut und kommen mit dem nächsten Build. Musik je Ort und Tageszeit, Schritte je Untergrund, Raumklang: noch nicht begonnen. |
| M Kampfsystem | gelb | Die Kampfbewegungen des Helden gefallen dir (403); offen aus deinem Film: Wölfe gleiten (438), Neuformation vor dem Tod (439), Wolf stirbt ohne Animation (440), alle bei Jerry. Kampf auf den Regeln 2.0 (Stufen statt W20) beginnt nach 413a. |
| G Spielsystem 2.0 | gelb | Nachschlagewerk gilt (Entscheidungen bis 84, 01.11.); Umfang für Kapitel 1 entschieden: nur der Kern, dazu leere Datenfelder für spätere Wellen und je Herkunft eine Handlung (418, 01.11., 09:43). Rechensimulation läuft (444). Gebaut ist davon noch nichts; der Bau wird mit Wochenziel 2 am Mo 02.11. auf Tom und Jerry verteilt. |
| W Möglichkeiten des Spielers | gelb | Spielbar: Hauptmenü, Erschaffung, Spielstände, Dorf mit Schenke, Laden, Ältestem und Tempel, Anschlagbrett, Rast, Waldkampf gegen das Wolfsrudel; Laden „Verkaufen“ wird nachgebessert (416.9, Spike, der Zusatzentwickler bei Tom). Englisch durchgehend: offen. |
| S Store | gelb | Konto und App angelegt, Datenschutzseite online (252). Der Weg zum Store: Gewerbeschein, dann das Repo auf privat stellen (109), dann der Aufruf für die 12 Tester (vorbereitet, 142.3), dann 14 Tage geschlossener Test. Bei dir: Gewerbe-Neuanmeldung korrigieren und absenden (Zu tun 142). |
**2. Ausgaben**
- **Echtes Geld:** das Max-Abo in der größeren Stufe (seit 25.10.); Nutzungsguthaben 0 $, nichts nachgekauft.
- **Wochenguthaben Max:** seit Samstagabend 31.10. eine neue Woche; dein letztes Bild der Nutzung ist vom 27.10. Wie viel der neuen Woche verbraucht ist, zeigt nur ein neues Bild von dir. Es gilt deine Entscheidung vom 22.10. (287): nicht sparen, nichts nachkaufen; ab 80 % startet Ford nur Muss.
- **Wofür (gebucht seit dem letzten Stand 29.10., 01:05, nur beendete Sitzungen):** 263 $ in 20 Sitzungen. Davon auf Vorgänge gebucht 238 $, nach ihrem Besitzer: Tom 80 $, Jerry 60 $, Homer 3 $, Perikles 80 $ (davon 56 $ aus Sokrates' Chefrunde, die auf 433 und 437 gebucht ist), Diogenes 12 $, Rest 4 $. Anteil Spiel so gerechnet etwa 60 % (Ziel ab 02.11.: 70 %). Die genaue Zählung nach Rollen macht Diogenes montags.

**3. Risiken und Gegenmittel**

| Risiko | Folge | Gegenmittel (wer) |
|---|---|---|
| Bau wartet auf dich | ohne deine Antworten zu 418 (Abnahmeliste, Umfang von 2.0) und 413a (offene Entwürfe) beginnt kein Bau der neuen Regeln, Blöcke M und G stehen still; ohne 430 (Aussehen der Völker) wartet Toms Modellarbeit (431); 442 (welches Modell in welcher Sitzung) ist ebenfalls offen | 418, 413a, 430, 442 beantworten (du); bis dahin Befunde aus Build 143 und dem Film 403 (Tom, Jerry) |
| Ford-Kette am Ende | Ford, der die Teams startet, startet sich selbst neu; nach 8 Neustarts muss ihn jemand von Hand starten; jetzt 6 | Ford einmal von Hand starten, erste Nachricht „Ford“ (du, Chefsache 110) |
| Builds stauen sich | 15 neue Änderungen, höchstens 6 je Build (317): mindestens drei Builds, jeder mit deinem Test | Jerry stellt morgens ab 7 Uhr den gemeinsamen Build zusammen (Ford startet ihn); du testest in der Reihenfolge der Testbitten |
| Plan ohne Schätzung | Termine gibt es nicht mehr; ohne Schätzung siehst du nicht, wie weit Kapitel 1 ist | Mo 02.11. Wochenziel 2: Reihenfolge und Schätzung je Block (Tom, Jerry, Perikles) |
| Gewerbeschein kommt spät | die frühere Anmeldung kam nie an; ohne Schein kein Preis, kein Zahlungsprofil, kein privates Repo, kein Tester-Aufruf | Neuanmeldung (Formular GewA 1) korrigieren und absenden, nach drei Werktagen nachfragen (du, Zu tun 142); den Rest so vorbereiten, dass nur noch die Angaben fehlen (Sokrates) |
| Anschrift vor dem Zahlungsprofil | Google zeigt die Anschrift öffentlich | Wohn- oder Geschäftsanschrift (Büroservice) vor dem Zahlungsprofil entscheiden (du, Sokrates) |
| Guthaben knapp | in der letzten Woche Stillstand ab Donnerstagnacht bis Samstagabend | ab 80 % nur Muss (287); ein Bild der Nutzung von dir zeigt den Stand |
| „Gut“ hat kein Ende | ohne Termin fehlt die natürliche Grenze; seit dem Umzug 4 bis 13 Bilderrunden je Figur oder Karte | nur du urteilst, nach genau einer Fehlerprüfung, höchstens ein Blatt je Modell und Runde (373); Feinschliff kommt ans Ende |
| 12 Tester fehlen | Pflichttest kann nicht beginnen; der Aufruf geht erst nach Gewerbeschein und privatem Repo raus | Aufruf ist vorbereitet, Organisationskonto geprüft (142.3, Sokrates); hängt an deiner Neuanmeldung |

Dazu, ohne Vorgang (Perikles vergibt Nummern mit Wochenziel 2): Englisch durchgehend (Homer, Tom); Spielstände über Updates (Tom); Store-Texte und Bilder (Homer, Sokrates).

**Reihenfolge** (ohne Datum; Google: neues privates Konto braucht 14 Tage geschlossenen Test mit 12 Testern, dann Prüfung, etwa eine Woche):

| Schritt | was |
|---|---|
| erledigt | Konto angelegt (142) ✓ 23.10.; spielbare Godot-Fassung mit Dorf und Waldkampf (399) ✓, Build 143 getestet 31.10. |
| 1 | Abnahmeliste und Umfang von 2.0 (418), offene Entwürfe (413a), Völker (430): du; Gewerbe-Neuanmeldung (142): du; danach Wochenziel 2 mit Schätzung (Perikles) |
| 2 | Regeln 2.0 bauen, Blöcke T, A, K, M, G, W im neuen Spiel abhaken |
| 3 | Fehler und Glätten; Englisch, Geräte, Spielstände; Store-Seite, Impressum; Tester bereit; du spielst Kapitel 1 ganz durch |
| 4 | Chef: „gut“; geschlossener Test 14 Tage (falls nicht schon mit der alten App gelaufen), Antrag, Prüfung durch Google, Marktstart |

</details>

## Meilenstein Umzug: „Kapitel 1 auf Godot mindestens so gut wie alt“ (348.9, Chef 25.10., 12:24; seit 418 Teil von Block W der Abnahmeliste)

**Erreicht, wenn** jeder Punkt der Checkliste „abgenommen“ ist, die Kerntests aus `core` als GDScript-Tests grün sind und der Zufallsspieler Kapitel 1 im neuen Spiel durchspielt; danach ersetzt das neue Spiel nach dem Test des Chefs das alte auf `main`. **Checkliste** = Bestand 348.8 samt Schirmen und Systemen in `LISTE-ABGLEICH-ALT.md` 6 (Stand-Wörter dort: –, Entwurf, gebaut, gemessen, abgenommen). Reihenfolge: zuerst das Licht (3486-sonne), dann je Bauart ein Grundmodell (Mensch, Vierbeiner, Vogel, Insekt, Spinne), daraus alle Figuren; Häuser und Dinge parallel; sonst so, wie Kapitel 1 gespielt wird. Jedes Vergleichsblatt misst Diogenes nebenher, als Hinweis an den Chef, kein Tor (373, `ROLLE-PRUEFUNG.md`).

**Stand 01.11.:** neu gezählt Mo 02.11. (oben „0. Meilenstein Umzug“). Die 15 Punkte der Gegenprobe 398 stehen als Zeilen in `LISTE-ABGLEICH-ALT.md` 6.3 und zählen über 4.4 (dazu 2.1 Sprungtest, 4.1 Absturz, 4.6/4.7 Klang, W7 Anschauen, O9 Kampforte); abgeschlossen 09.11.

**Tagesziele und Termine je Block** (338, 348.14, bis 29.10.) in Git, Stand vor „Perikles: 418“; entfallen mit den Stufen ohne Datum (447), Vorrang regelt das Wochenziel.

## Wochenziel 26.10.–01.11. (Perikles, gesetzt 25.10., 02:10; Umzug Woche 1 beginnt schon 25.10.; Wochenziel 18.–24.10. in Git)

**Umzug Woche 1 steht: das Dorf Bornim läuft in Godot am Handy, ein Kampf gegen das Wolfsrudel mit den echten Regeln auch, und die Bestandsliste nennt alles, was umziehen muss; danach neue Schätzung des ganzen Umzugs.** Plan und Regeln: `LISTE-UMZUG-348.md`. Muss (M) sind nur diese Vorgänge; das alte Spiel ruht ganz (348), alles andere ist diese Woche Kür oder ruht (126). **Geprüft Mo 26.10., 07:10 (Perikles):** Inhalt bleibt; Muss-Anteil seit Samstagnacht 89 % der gebuchten Kosten (Ziel 70 %); Entwicklung 71 % (nach Vorgängen; Anteil Spiel nach Rollen zählt Diogenes am 02.11.). Geändert: die Schätzung ist jetzt Vorgang 348.14 und steht in beiden Team-Vorräten vor jeder weiteren Bilderrunde, weil ohne sie weder Wochenziel 2 noch Termine je Block gehen.

| Vorgang | Wer | fertig, wenn |
|---|---|---|
| 348.6 Grundgerüst und Dorf | Tom | APK am Handy; Vergleichsbild Dorf alt/neu an den Chef (Diogenes misst nebenher, 373) |
| 348.7 Modellregel und Wolfskampf | Jerry | Modellregel in `LISTE-UMZUG-348.md` ✓ 25.10.; APK am Handy, Vergleichsbild Kampf alt/neu an den Chef |
| 348.8 Bestandsliste | Tom, Jerry | Liste in `LISTE-UMZUG-348.md` (seit 10.11. `alt/`) vollständig, jede Zeile mit Quelle im Code ✓ 25.10. |
| 348.9 Modelle jetzt | Tom, Jerry, Homer, Diogenes | Grundmodelle je Bauart als Entwurf beim Chef; Homers Stimmung je Ort gebilligt; Diogenes misst jedes Vergleichsblatt (Meilenstein Umzug oben) |
| 348.14 neue Schätzung | Tom, Jerry, dann Perikles | je Punkt der Checkliste im eigenen Bereich: Sitzungen und erwartete Bilderrunden bis „gebaut“, in `LISTE-UMZUG-348.md` (seit 10.11. `alt/`); ✓ 26.10. (Tom 79 S, Jerry 95 S); Termine je Block oben, Wochenziel 2 unten |
| 142 Store-Vorbereitung | Chef, Sokrates | Ausweis- und Telefonprüfung; vom Ruhen ausgenommen |

**Oberste Direktive:** seit 31.10. die neue (oben, 418); was im alten Spiel geht, muss im neuen mindestens so gehen (Block W), außer was Spielsystem 2.0 ersetzt. Neue Fehler des Chefs kommen als Muss dazu.

**Guthaben:** Max seit 25.10. in der größeren Stufe, Woche ab 0 % (25.10., 11:05). Es gilt 287 (Chef 22.10.): nicht sparen; ab 80 % Woche `lauf.py --nur-muss` (Ford), ab 95 % keine neuen Starts außer Rückläufer des Chefs, ab 100 % Stillstand bis Sa 31.10., 20:00; nichts nachkaufen.

## Wochenziel 2: 02.–08.11. (Perikles, vorab gesetzt 26.10., 17:15 nach der Schätzung 348.14; Montag 02.11. mit der Wochenzählung geprüft)

**Ersetzt durch das Wochenziel 02.–08.11. oben (02.11., 11:2x).**

**Umzug fertig zum Durchspielen: jeder Punkt der Checkliste ist bis Mo 02.11. „gebaut“ (hält nur, wenn du etwa 28 Blätter am Tag ansiehst, 373) und bis Di 03.11. von Diogenes gemessen (Hinweis, keine Bedingung für deine Abnahme); die Kerntests laufen als GDScript-Tests grün, der Zufallsspieler spielt Kapitel 1 im neuen Spiel durch; dann spielst du Kapitel 1 in Godot einmal ganz durch, und deine Fehler sind Muss.** Abnahme der Punkte nach deinem Wort, Feinschliff danach. Das Guthaben ab Sa 31.10., 20:00 reicht beim jetzigen Takt bis etwa Mi 04.11.; was dann offen ist, geht nach dem Stillstand ab Sa 07.11., 20:00 weiter. Messen, GDScript-Tests und Zufallsspieler sind nicht geschätzt. Stärkstes Gegenargument: wird es der späte Termin (seit 338a „B“ Di 03.11., früh; dann hält das Wochenziel nicht), bleibt für deine Fehler aus dem Durchspielen kaum Guthaben in dieser Woche.

Die alte Pflichtliste „Block (a) Kapitel 1 rund“ (altes Spiel) ist seit 418 in der Abnahmeliste oben aufgegangen; Wortlaut in Git, Stand vor „Perikles: 418“.
