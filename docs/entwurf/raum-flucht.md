# Raum und Flucht: Regelseite (Entwurf)

Stand 08.12., 10:10, Sitzung „Raum und Flucht“. **Gebilligt (Chef 08.12., 10:20):** „Regelseite gut. 1: A, dazu: mehr Weg zurück gegen Kerben (je Kerbe 3 Schritte) wie überall, sonst kann ein schwer Gerüsteter nicht zurückweichen. 2: A. 3: ja, eigener Punkt nach Schritt 2. 4: ja zu beidem; Einkreisen sperrt die Flucht erst, wenn die Warnung sichtbar ist (Schritt 3/4). 5: ja. R1–R5 so, R3 ändert das Profil Kampf („Flucht steht immer zur Wahl“ fällt), mit meinem Wort. Schritt 2 bauen, Abnahme am Film. […] bau und teste mit Kerben an, den Schalter selbst legst du nicht um, das entscheide ich gesondert.“ Auftrag: `docs/PROJEKTPLAN.md` 83, Block „Raum, Flucht, Kamera“ (Chef 07.12.), Reihe (e) Schritt 1. Nur Doku; die Rechnung ist `tools/sim444/raum_flucht.py` (Formen und Prüfungen wie `godot/regeln/ebene.gd`: `kapsel_bei` 119, `im_rand` 163, `stellung_frei` 177, `schritt` 299, `flucht` 511; Zahlen aus `tools/sim444/werte.json`, Stand db3e212 vom 08.12.).

## 1. Rechnung in der Arena 14 × 10 m

**Grundlagen**
- Arena 14 × 10 m, Ursprung Mitte, Gruppe in −x, Gegner in +x: `werte.json` 353 `rand_m` [14, 10]; `ebene.gd` 46–50 baut daraus das Rechteck. Bleibt (DESIGN-GEGNER 166, Chef 06.12.).
- Startpunkte: `werte.json` 374 `start_je_platz`. Der Held steht immer vorn (`kampf/aufruf.gd` 216), der Söldner hinten, wenn er Fernkämpfer, Magier oder Heiler ist, sonst vorn neben dem Held (`aufruf.gd` 233–236).
- Schritt 0,7 m (`werte.json` 328). Weg je Zug: ohne Kerben schnell 9, normal 6, langsam 3 Schritte (`werte.json` 355); mit Kerben frei 6/3/0 plus 3 je Kerbe außer einer (`werte.json` 330, 332; `arena.gd` 154–159). Kerben sind im Spiel aus (`werte.json` 14 `"an": false`).
- Wer gerade zurückweicht, behält den Blick zum Gegner; die Kapsel bleibt dann vorn (Vorderkante `vorn`). Wer flieht, dreht sich zum Rand (`ebene.gd` 521); darum braucht der Kämpfer zur Flucht einen Schritt mehr Platz als rückwärts.

**Befehl:** `python3 tools/sim444/raum_flucht.py` (Ausgabe gekürzt, „Versatz“ = Luftlinie vom Start):

| Aufstellung | Figur | Rand hinten | rückwärts gerade | gerade oder schräg ±35° | Winkel bis ±80° | Flucht bis fort |
|---|---|---|---|---|---|---|
| A Held allein, Kämpfer | Held (−3,20, 0,35) | 3,80 m | 4 Schritte, 2,80 m | 5, 3,40 m | 5, 3,37 m | 5 Schritte, 3,50 m |
| A Held allein, Jägerkind | Held | 3,80 m | 5, 3,50 m | 5, 3,50 m | 5, 3,50 m | 5, 3,50 m |
| B Söldner hinten (Heiler), Kämpfer | Held | 3,80 m | **1, 0,70 m** | **1, 0,70 m** | 7, Versatz 4,02 m | 6, 4,20 m |
| B dito | Söldner (−5,10, 0,35) | 1,90 m | 2, 1,40 m | 2, 1,40 m | 4, 2,14 m | 3, 2,10 m |
| B Söldner hinten, Jägerkind | Held | 3,80 m | **1, 0,70 m** | 2, 1,34 m | 6, 3,83 m | 6, 4,20 m |
| C Söldner vorn (Kämpfer), Kämpfer | Held (−3,20, −0,90) | 3,80 m | 4, 2,80 m | 5, 3,40 m | 5, 3,37 m | 5, 3,50 m |
| C dito | Söldner (−3,20, 0,90) | 3,80 m | 4, 2,80 m | 5, 3,40 m | 5, 3,37 m | 5, 3,50 m |

**Je Eröffnung** (Ausgabe Teil 2): Die Gruppe steht bei jeder Eröffnung gleich (`arena.gd` 61–73 verschiebt nur Gegner); der Platz hinter ihr ist also überall derselbe (Tabelle oben).

| Eröffnung | Gegner vorn x | Punktabstand zum Held allein | was hinten anders ist |
|---|---|---|---|
| normal | 3,65 / 3,10 / 3,10 | 6,30–6,85 m | nichts |
| Überfall (Gegner zuerst, Merkmal Überfall) | 1,35 / 0,80 / 0,80 (`ueberfall_vor_m` 2,3) | 4,00–4,55 m | hintere Gegnerreihe seitlich bei (−1,0 \| ∓4,2), also neben der Gruppe; der Weg nach hinten bleibt frei |
| wir überraschen (Held zuerst) | wie normal (`arena.gd` 61–73 kennt keinen eigenen Fall) | 6,30–6,85 m | nichts; Vorteil ist der erste Zug (DESIGN-GEGNER 167) |

**Weg zum nächsten Rand:** immer der hintere Rand (x = −7): 3,80 m vom vorderen Platz, 1,90 m vom hinteren. Die Seitenränder liegen 4,65 m und mehr entfernt.

**Züge:** Der ganze Platz hinter dem Held (höchstens 5 Schritte, 3,5 m) ist mit einem Zug verbraucht: ohne Kerben geht der normale Held 6 Schritte, mit Kerben frei 3 plus 3 je Kerbe. Flucht vom Start: 5 bis 6 Schritte, also in einem Zug erreichbar (normal ohne Kerben 6).

**Was es bringt** (Gegnerweg je Zug ohne Kerben, Ausgabe Teil 3): 3,5 m zurück kosten den Langsamen (2,1 m je Zug) 1,7 Züge, den Normalen (4,2 m) 0,8 Züge, den Schnellen (6,3 m) 0,6 Züge. Gegen Wölfe kauft Zurückweichen also keinen ganzen Zug; gegen Wiedergänger und Säureschnecke höchstens zwei, dann steht der Held am Rand. Der Rand begrenzt das endlose Abstandhalten, das AKTIONSPUNKTE 389 mit „weit ist die letzte Stufe“ lösen wollte.

**Tempo** (Maß: Runde Wolfsrudel höchstens 14,6 s, Held je Handlung höchstens 2,4 s; DESIGN-KAMPF 38, F9): Rückwärts geht der Held mit 1,31 m/s (UAL2 Walk_Bwd mit Wurzelweg, `skripte/heldfigur.gd` 1835) bis 1,5 m/s (heutiges Zurück mit Schild, `kampf/figur.gd` 4311–4316).

| Weg rückwärts | Zeit |
|---|---|
| 3 Schritte, 2,1 m (freier Weg normal) | 1,4–1,6 s |
| 4 Schritte, 2,8 m | 1,9–2,1 s |
| 5 Schritte, 3,5 m (ganzer Platz) | 2,3–2,7 s |
| 6 Schritte, 4,2 m (ganzer Zug ohne Kerben) | 2,8–3,2 s |

Folge: Zurückweichen über 3 Schritte plus Schuss passt nicht in 2,4 s. Gegen Wölfe (Maß F9) lohnt Zurückweichen kaum (oben), der Takt der Wolfsrunde bleibt also meist unberührt; die Zeit fällt gegen Langsame an, wo es kein Sollbild gibt. Flucht vorwärts: 3,5 m gehend 1,6 s, rennend 0,8 s (`heldfigur.gd` 71–72).

## 2. Regeln (gebilligt Chef 08.12., 10:20)

**R1 Zurückweichen ist freies Gehen nach hinten.** Der Held (und jeder Gefährte) geht im eigenen Zug Schritt für Schritt rückwärts, Blick zum nächsten Feind, gerade oder schräg; jeder Schritt in der Ebene geprüft (Formen, Rand, später Hindernisse), unterbrechbar wie jeder Weg (Wachschuss). Danach darf er im selben Zug handeln (DESIGN-KAMPF 336, Chef 12:28). Aus nah gilt zuerst Lösen (GLUT Regel 3: kostet 1 Kerbe, ein schneller naher Gegner setzt nach); die Schritte kommen aus dem Weg des Zugs. Das Bild spielt nur ab (Rückwärts aus UAL2, schon gebaut in 1589.3: `held_klassen.py` 1522 `RICHTUNGEN`, Lizenz CC0, `LISTE-BESTAND.md` 41, 61).
- Ersetzt: „weit ist die letzte Stufe, wer weiter zurück will, flieht“ (AKTIONSPUNKTE 389, 410); „ein Schritt zurück kostet einen Punkt wie jedes Feld“ im Punktemodell (DESIGN-KAMPF 336); `loesen_schritte` 1 (`werte.json` 377–378, Vorschlag 2188.2, im Code ungenutzt). Lösen bleibt Kosten ohne eigenen Weg, wie GLUT Regel 3 schon sagt.

**R2 Der Rand ist eine Wand.** Zurückweichen endet am Rand; hinaus geht es nur fliehend.
- Ersetzt: „es gibt keine Wand, an der das Zurückweichen endet“ (DESIGN-KAMPF 315, 323; Chef 12:23 aus der Zeit vor der Arena). Die Arena 14 × 10 m (Chef 06.12.) hat es schon so gesetzt; hier nur nachgetragen.

**R3 Sackgasse: keine Flucht.** Eine Figur steht in der Sackgasse, wenn es von ihrem Punkt keinen freien Weg zu einem Ausgang gibt (durch Feinde kein Weg, Verbündete umgehbar, Hindernisse mit „sperrt Weg“; Regelseite 2188 Abschnitt 5). Dort kann sie nicht fliehen. Wer einen Weg plant, der in einer Sackgasse endet, sieht vor dem Bestätigen die Warnung „Sackgasse“ (Wortlaut Story; kein Platzhalter).
- Ersetzt: „die Flucht steht immer zur Wahl“ (DESIGN-KAMPF 363) und im Profil Kampf „Flucht steht immer zur Wahl“ (`docs/profile/Kampf.md`, „Wahl“; Quelle `docs/entwurf/1727-muster/profil-kampf.md`). „Nie vor einem Boss“ bleibt (`mars.gd` 1734).
- In der leeren Arena ist jeder Randpunkt Ausgang: Sackgasse gibt es dort nur durch Einkreisen. Echte Sackgassen kommen erst mit Ausgängen und Hindernissen als Daten (Schritt 3); die Warnung gehört zum Planen mit Draufsicht (Schritt 4).

**R4 Rand als Vieleck mit Lücken als Ausgänge.** Je Kampfort ein Vieleck innerhalb 14 × 10 m (Teichufer, Fels, Hecke); Teile des Randes sind als Ausgang markiert. Fliehen heißt, einen Ausgang zu erreichen. Ohne vermessenen Rand gilt das Rechteck 14 × 10, ganz Ausgang (heute).
- Ersetzt: „Fliehen heißt, den Rand der Arena erreichen“ (GLUT Regel 4, Z. 46) und „Fort heißt: am Rand der Arena“ (DESIGN-GEGNER 6, Z. 88); `ebene.gd` 511–536 nimmt heute den nächsten Randpunkt.

**R5 Hindernisse in der Fläche.** Formen mit sperrt Weg, sperrt Schuss, gibt Deckung, Höhe (DESIGN-GEGNER 11a Gerüst 3; Regelseite 2188 Abschnitt 1). Sie sperren Zurückweichen und Flucht wie Feinde. Keine neue Regel, die Liste ist heute leer (`ebene.gd` 33); Daten in Schritt 3, Deckung in Schritt 5.
- Ersetzt: nichts.

**Befund (kein Bau):** Der Held flieht heute ohne Weg: nur die Probe Gewandtheit gegen den schnellsten Gegner, dann ist der Kampf aus (`mars.gd` 1741–1752). Die Ebene kennt seinen Fluchtweg nicht. Frage 3.

## 3. Fragen an den Chef (beantwortet 10:20, Wortlaut oben)

1. **Wie weit weicht der Held zurück, solange es keine Draufsicht gibt (bis Schritt 4)?** A: ein Tipp „Zurückweichen“ geht den freien Weg (normal 3 Schritte, 2,1 m; schnell 6; langsam 0), danach ein Tun im selben Zug. B: ganzer Weg des Zugs (6/9/3 ohne Kerben), dann ist der Zug vorbei. **Rat A.** Spieler: ein Tipp, dann schießen oder zaubern, wie Chef 12:28. Taktik: Abstand kostet Weg, Rüstung (langsam) macht das Zurückweichen unmöglich, eine echte Wahl. Aufwand: gleich. Tempo: 1,4–1,6 s rückwärts, das Tun danach geht über die 2,4 s (F9), gegen Wölfe aber selten gewählt.
2. **Der Söldner steht genau hinter dem Held** (y 0,35 beide, 1,9 m; `werte.json` 374). Gerade zurück geht nur 1 Schritt. A: der Held weicht um ihn herum (Winkel bis ±80° wie beim Ausweichen, `ebene.gd` 13), Rechnung 6–7 Schritte. B: der hintere Startpunkt rückt seitlich (Zahl in `werte.json`). **Rat A.** Keine neue Regel (Regelseite 2188 Abschnitt 5: Herumgehen erlaubt), kein neuer Startplatz, den Tests wie `arena_15892` und `abstand_567` erst wieder lernen müssten. Aufwand klein.
3. **Flucht des Helden mit Weg?** Heute nur die Probe (Befund oben). Vorschlag: wie bei Gegnern auf kürzestem freiem Weg zum Ausgang, ohne Schrittgrenze (Regelseite 2188 Abschnitt 5); Probe wie heute vorher; misslingt sie, bleibt er stehen, der Zug ist weg. **Rat ja, aber als eigener Punkt nach Schritt 2**, nicht in Schritt 2. Spieler: er sieht den Held wirklich gehen. Taktik: erst so wirkt die Sackgasse. Aufwand: mittel (Bild spielt den Weg, Kampfende danach).
4. **Sackgasse:** Gilt Einkreisen durch Feinde als Sackgasse (dann keine Flucht, heute geht sie)? Und kommt Prüfung samt Warnung erst mit Schritt 3 und 4, nicht in Schritt 2? **Rat ja zu beidem.** Durch Feinde kein Weg ist schon Regel; ein Eingekreister, der doch entkommt, widerspricht dem Bild. Vor Schritt 3 gibt es keine Ausgänge, die Warnung bräuchte die Draufsicht.
5. **Ausgänge für alle:** Fliehen auch Gegner nur durch die Lücken? **Rat ja.** Eine Regel für beide Seiten, lesbar. Ein Fliehender braucht dann länger, bleibt aber bei „nach seinem nächsten Zug fort“ (DESIGN-GEGNER 6), weil der Fluchtweg keine Schrittgrenze hat; das Nachsetzen des Helden wird dadurch etwas leichter.

## 5. Schritt 3 (gebaut, Zweig claude/project-thread-wx290g, Stand 13.12.)

Auftrag Sokrates 13.12., 14:40 (Chef 13.12., 11:06 und 11:51). Rechnung und Daten, dazu zwei Kulissenteile ins Feld (siehe Kulisse); selbst bewegen, verstecken, planen und bestätigen kann der Spieler damit noch nicht: Draufsicht, Geisterfigur, Bestätigen, Sackgassen-Warnung (Schritt 4), Deckung (5), Kamera (6) sind nicht gebaut.

- **Daten** `godot/regeln/kampforte.json`: je „ort:platz“ `rand` (Vieleck in Metern, in 14 × 10), `ausgaenge` (Nummern der Randkanten, die offen sind), `hindernisse` (Name, Kreis `p`/`r` oder `vieleck`, `weg`, `schuss`, `deckung`, `hoehe`). Die Datei wird **erzeugt, nicht von Hand geschrieben**: Kulisse bauen, `godot/tests/kampfort_vermessen.gd` misst jeden Ort von oben, `tools/sim444/kampfort_daten.py` leitet daraus Rand, Ausgänge und Hindernisse ab und legt sie zur Kontrolle über die Messung (Zeile „Widerspruch“ je Ort). Was sich nicht messen lässt, steht mit Grund in `tools/sim444/kampfort_hand.json` (Höhle: Ausgang ist der Weg, den die Gruppe kam).
- **Wegsuche** `godot/regeln/weg.gd`: gerade Linie, sonst kürzester Weg um Ecken der Hindernisse und Figuren (Sichtgraph, A*). Wände sind die Randkanten ohne Ausgang.
- **Ebene** `ebene.gd`: `ort_setzen`, `weg_zum`, `weg_hinaus`, `sackgasse` (für die Warnung in Schritt 4), `freier_platz`, `aufstellen_am_ort`. Heranrücken geht um Hindernisse herum; Flucht läuft zum nächsten erreichbaren Ausgang; wer keinen Weg hinaus hat, bleibt (Regel „durch Feinde kein Weg“, Abschnitt 2). Ohne Ortsdaten (Tests, leere Arena) rechnet die Ebene wie vorher.
- **Bild spielt ab:** `kampfort.gd` `flucht_pfad`, `figur.gd` `flee_off`: der Fliehende läuft den Weg der Ebene.
- **Kulisse:** Am Ort Felsen steht der große Block im Feld (der Stamm am Ort Baum blieb am alten Platz: im Feld lag er im Probefilm schwarz im Bild, Fund) (`tools/blender348/kampfort_wald.py`; Sokrates 13.12., 14:42 zu Chef 11:51 „Hindernisse … verstecken“). Vorher stand außer Teich und Rahmen-Eiche nichts im Feld.
- **Wort des Chefs zum Felsblock** (13.12., 16:01, über Sokrates): „der muss ja nicht mannshoch sein, weil trotzdem kann ich ja nicht gebissen werden, wenn der halb hoch ist … Also insofern ist das doch schon mal ein Anfang. … wäre halt jetzt wenig Schutz von Flieger zum Beispiel. Das wäre auch taktisch so eine Überlegung.“ Stand dazu: jedes Hindernis trägt `hoehe` in den Daten; über den Block hinweg gibt es keinen Bissplatz (er läge im Hindernis), ein Läufer muss außen herum. Chef 16:07: „falls wir das Element des Versteckens hätten oder Anschleichens, okay, dafür reicht der Fels natürlich nicht, aber um sich dahinter zu positionieren, ja, kann ich mit dem Bogen drüber schießen zum Beispiel. Und der Wolf kann mich theoretisch nicht direkt angreifen.“ Darum je Hindernis die Felder `weg`, `schuss`, `deckung`, `versteck`, `hoehe`; in Schritt 3 wirkt nur `weg` (Schalter `regeln.schuss_deckung` in `kampforte.json` steht auf false). **Offen für Schritt 5:** welche Bewegungsart ein Hindernis sperrt (Flieger über niedrige Hindernisse); ein Merkmal „fliegt“ gibt es in den Regeln noch nicht (nur im Bild, `figur.gd` 2508).
- **Nach den Prüfern (13.12.):** Flucht plant abwechselnd schmal und für den Umkreis der Form und geht notfalls mit dem alten Blick los (lange Gegner); wer flieht, darf sich vom Feind entfernen, auch Untote und Krogg (vorher galten sie ohne Schritt als geflohen); Heranrücken hat denselben Ausweg; die Ansage der Flucht bleibt in der Sackgasse auch im Zug ohne Kerben. Rest: in 1210 Zufallslagen blieben 7 lange Figuren in Höhlenecken stecken, obwohl `sackgasse()` (rechnet mit einem Kreis) frei meldet.
- **Test** `godot/tests/weg_raum.gd` (logik.txt, godot.yml), Gegenprobe `WEG_GEGENPROBE=1`. Film zur Vorlage: `godot/tests/film_weg_raum.gd`.
- **Offen (Fragen an den Chef, Funde):** Gegner in der Sackgasse bleibt und kämpft weiter, ohne eigenen Text. Im Höhlen-Lager führt der einzige Ausgang an der Gruppe vorbei (Halle ist nach der Messung an allen vier Seiten offen, Teich an drei, Eingang und Gang haben zusätzlich den Mund in der Rückwand). Im Wald ist fast der ganze Rand Ausgang, eine Sackgasse entsteht dort nur durch Einkreisen. Sackgasse sperrt die Flucht der Gegner schon jetzt, ohne Warnung (Chef 08.12., 10:20: „Einkreisen sperrt die Flucht erst, wenn die Warnung sichtbar ist“ – galt dem Helden; für Gegner Frage an den Chef). Im Gang heißen drei schmale, hohe Hindernisse „ding“ (Stoff nicht erkannt). Flucht des Helden läuft weiter nur als Probe ohne Weg (Frage 3, eigener Punkt). Testmodus „flucht“ setzt die Flucht ohne Ebene. Höhle Gang und Lager sind messbar rundum zu, Ausgang darum von Hand.

## 4. Schritt 2 (gebaut, Zweig claude/raum-flucht-nq3b7m)

- Ebene: `ebene.gd` `zurueckweichen` (je Schritt weg vom nächsten Feind, Blick zu ihm, Winkel bis ±80° um Verbündete, Rand als Wand) und `zurueck` für den Kampf.
- Regel: `kerbe.gd` Plan „zurueck“ (Felder): erst freie Felder, dann je Feld eine Kerbe, je Feld `kerbe_weg_schritte` (3) Schritte; aus nah zuerst Lösen (Regel 3); danach das Tun. Ein Feld kostet nur, wenn ein Schritt davon ging. Keine neue Zahl.
- Bedienung: Daumenmenü viertes Zeichen „zurück“, je Tipp ein Feld mehr bis zum Rest nach dem Tun, dann 0 (`kampf/kerbbild.gd`). Nur mit Kerben an (`werte.json` `kerbe.an` bleibt false, Chef entscheidet gesondert).
- Bild spielt ab: Schritt „zurueck“ rückwärts mit dem Blick der Ebene, beim Held UAL2 Rueckwaerts gerade oder schräg (`HeldFigur.gang_wahl`, 1589.3), ohne die Bewegung wie bisher (`kampf/figur.gd` `_ebene_weg`).
- Test `godot/tests/zurueck_raum.gd` (logik.txt, godot.yml).

Alt (Plan vor dem Wort):

- Ebene zuerst: `ebene.gd` `zurueckweichen(f, schritte)` nach R1 (Weite nach Frage 1, Umgehen nach Frage 2); `mars.gd` neue Handlung des Helden „zurück“; Zahlen nur in `werte.json`.
- Roter Test zuerst (neuer Test `zurueck_*.gd`): Held weicht zurück, Weg wie Regel, Blick zum Gegner, nie über den Rand, nie in den Söldner; Gegenprobe Regel gebrochen → rot.
- Bild spielt ab: Rückwärts aus UAL2 (Kaufrepo mit `add_repo` für den Bau mit Kaufmodellen; Lizenz CC0 belegt `LISTE-BESTAND.md` 41).
- `rand_m` bleibt [14, 10]. Abnahme am Film.
