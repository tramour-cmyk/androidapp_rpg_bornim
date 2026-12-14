# Raum und Flucht: Regelseite

**Ort:** verschoben aus `docs/entwurf/` nach `docs/regeln/` am 13.12. (Yvonne), Inhalt unverändert bis auf „(Entwurf)“ in der Überschrift. Grund: eine gültige Quelle je Regel, gebilligte Regelseiten in einem eigenen Ordner „regeln“ (Chef 13.12., 21:52 „2 ja“ auf Sokrates 21:50; siehe `docs/LEITFADEN.md` 8).

**Stand geprüft 13.12., 21:05 (Wilhelm, gegen `main` ad6f899; Auftrag Chef 13.12., 21:01 „die Regelseite … grundsätzlich mal durch, um zu schauen, ob das aktuell ist“):** Die Regeln R1–R5 und der Wortlaut des Chefs sind unverändert. Geändert: Kerben sind **an** (`werte.json` „kerbe“ „an“: true), nicht aus (Abschnitt 1 und 4); Schritt 2 und Schritt 3 stehen als „auf `main`“ statt „Zweig“; veraltete Zeilennummern durch Namen von Schlüsseln und Funktionen ersetzt; Rechnung mit heutigem `werte.json` nachgerechnet (Ausgabe gleich) und auf die leere Arena eingegrenzt; Weg je Zug mit Kerben ergänzt; Offenes aus Schritt 3 mit den Antworten des Chefs vom 13.12. (16:37, 16:39) nachgetragen; Abschnitte 4 und 5 in Reihenfolge; neu Abschnitt 6 mit Funden, wo Code oder andere Seiten von den Regeln abweichen.

Stand 08.12., 10:10, Sitzung „Raum und Flucht“. **Gebilligt (Chef 08.12., 10:20):** „Regelseite gut. 1: A, dazu: mehr Weg zurück gegen Kerben (je Kerbe 3 Schritte) wie überall, sonst kann ein schwer Gerüsteter nicht zurückweichen. 2: A. 3: ja, eigener Punkt nach Schritt 2. 4: ja zu beidem; Einkreisen sperrt die Flucht erst, wenn die Warnung sichtbar ist (Schritt 3/4). 5: ja. R1–R5 so, R3 ändert das Profil Kampf („Flucht steht immer zur Wahl“ fällt), mit meinem Wort. Schritt 2 bauen, Abnahme am Film. […] bau und teste mit Kerben an, den Schalter selbst legst du nicht um, das entscheide ich gesondert.“ Auftrag: `docs/PROJEKTPLAN.md` 83, Block „Raum, Flucht, Kamera“ (Chef 07.12.), Reihe (e) Schritt 1. Nur Doku; die Rechnung ist `tools/sim444/raum_flucht.py` (Formen und Prüfungen wie `godot/regeln/ebene.gd`: `kapsel_bei` 119, `im_rand` 163, `stellung_frei` 177, `schritt` 299, `flucht` 511; Zahlen aus `tools/sim444/werte.json`, Stand db3e212 vom 08.12.).

## 1. Rechnung in der Arena 14 × 10 m

**Grundlagen**
- Arena 14 × 10 m, Ursprung Mitte, Gruppe in −x, Gegner in +x: `werte.json` `rand_m` [14, 10]; `ebene.gd` `ort_setzen` baut daraus das Rechteck, an vermessenen Kampforten das Vieleck aus `kampforte.json` (R4, Schritt 3). Bleibt (DESIGN-GEGNER 166, Chef 06.12.).
- Startpunkte: `werte.json` `start_je_platz` (`arena.gd` `start_punkt`). Der Held steht immer vorn (`kampf/aufruf.gd` 223), der Söldner hinten, wenn er Fernkämpfer, Magier oder Heiler ist, sonst vorn neben dem Held (`aufruf.gd` 242–244).
- Schritt 0,7 m (`werte.json` `schritt_m`). Weg je Zug: ohne Kerben schnell 9, normal 6, langsam 3 Schritte (`weg_ohne_kerben_schritte`); mit Kerben frei 6/3/0 plus 3 je Kerbe außer einer (`weg_je_zug_schritte`, `kerbe_weg_schritte`; `arena.gd` `weg_schritte`). Kerben sind im Spiel **an** (`werte.json` „kerbe“ „an“: true): im ganzen Spiel seit Testbuild 313 („Die Kerben sind im ganzen Spiel an“, `docs/entwurf/t313-kerben.md`), abgenommen Chef 09.12., 12:14 („Fertig;-)“, PROJEKTPLAN 2.3 „Kerben am Gerät“), auf `main` mit dem Kerben-Zweig `claude/kerben-an-1796726482`. Den Wortlaut, mit dem der Chef den Schalter freigab, habe ich nicht gefunden (Commit cba1b3d „Kerben an (Chef 08.12.)“, zitiert in `docs/entwurf/kerben-regeln.md` Regel 60). Bis dahin (Stand dieser Seite 08.12., 10:10) war er aus.
- Wer gerade zurückweicht, behält den Blick zum Gegner; die Kapsel bleibt dann vorn (Vorderkante `vorn`). Wer flieht, dreht sich zum Rand (`ebene.gd` `flucht`; am vermessenen Ort zum Ausgang, `_flucht_ausgang`); darum braucht der Kämpfer zur Flucht einen Schritt mehr Platz als rückwärts.

**Befehl:** `python3 tools/sim444/raum_flucht.py` (Ausgabe gekürzt, „Versatz“ = Luftlinie vom Start; am 13.12. mit heutigem `werte.json` nachgerechnet, Ausgabe gleich). Die Rechnung gilt für die leere Arena (Rechteck, keine Hindernisse); an vermessenen Kampforten (Schritt 3) bestimmen Rand, Ausgänge und Hindernisse den Platz, dafür gibt es keine Rechnung:

| Aufstellung | Figur | Rand hinten | rückwärts gerade | gerade oder schräg ±35° | Winkel bis ±80° | Flucht bis fort |
|---|---|---|---|---|---|---|
| A Held allein, Kämpfer | Held (−3,20, 0,35) | 3,80 m | 4 Schritte, 2,80 m | 5, 3,40 m | 5, 3,37 m | 5 Schritte, 3,50 m |
| A Held allein, Jägerkind | Held | 3,80 m | 5, 3,50 m | 5, 3,50 m | 5, 3,50 m | 5, 3,50 m |
| B Söldner hinten (Heiler), Kämpfer | Held | 3,80 m | **1, 0,70 m** | **1, 0,70 m** | 7, Versatz 4,02 m | 6, 4,20 m |
| B dito | Söldner (−5,10, 0,35) | 1,90 m | 2, 1,40 m | 2, 1,40 m | 4, 2,14 m | 3, 2,10 m |
| B Söldner hinten, Jägerkind | Held | 3,80 m | **1, 0,70 m** | 2, 1,34 m | 6, 3,83 m | 6, 4,20 m |
| C Söldner vorn (Kämpfer), Kämpfer | Held (−3,20, −0,90) | 3,80 m | 4, 2,80 m | 5, 3,40 m | 5, 3,37 m | 5, 3,50 m |
| C dito | Söldner (−3,20, 0,90) | 3,80 m | 4, 2,80 m | 5, 3,40 m | 5, 3,37 m | 5, 3,50 m |

**Je Eröffnung** (Ausgabe Teil 2): Die Gruppe steht bei jeder Eröffnung gleich (`arena.gd` `start_punkt` verschiebt nur Gegner); der Platz hinter ihr ist also überall derselbe (Tabelle oben).

| Eröffnung | Gegner vorn x | Punktabstand zum Held allein | was hinten anders ist |
|---|---|---|---|
| normal | 3,65 / 3,10 / 3,10 | 6,30–6,85 m | nichts |
| Überfall (Gegner zuerst, Merkmal Überfall) | 1,35 / 0,80 / 0,80 (`ueberfall_vor_m` 2,3) | 4,00–4,55 m | hintere Gegnerreihe seitlich bei (−1,0 \| ∓4,2), also neben der Gruppe; der Weg nach hinten bleibt frei |
| wir überraschen (Held zuerst) | wie normal (`arena.gd` `start_punkt` kennt keinen eigenen Fall) | 6,30–6,85 m | nichts; Vorteil ist der erste Zug (DESIGN-GEGNER 167) |

**Weg zum nächsten Rand:** immer der hintere Rand (x = −7): 3,80 m vom vorderen Platz, 1,90 m vom hinteren. Die Seitenränder liegen 4,65 m und mehr entfernt. An vermessenen Kampforten ist das Ziel der nächste erreichbare Ausgang (Schritt 3).

**Züge:** Der ganze Platz hinter dem Held (höchstens 5 Schritte, 3,5 m) ist mit einem Zug verbraucht: ohne Kerben geht der normale Held 6 Schritte, mit Kerben frei 3 plus 3 je Kerbe. Flucht vom Start: 5 bis 6 Schritte, also in einem Zug erreichbar (normal ohne Kerben 6). Mit Kerben (heute an) geht der Held mit 3 Kerben schnell 12, normal 9, langsam 6 Schritte, der Gegner mit 2 Kerben so weit wie ohne Kerben (Ausgabe Teil 3).

**Was es bringt** (Gegnerweg je Zug ohne Kerben, Ausgabe Teil 3): 3,5 m zurück kosten den Langsamen (2,1 m je Zug) 1,7 Züge, den Normalen (4,2 m) 0,8 Züge, den Schnellen (6,3 m) 0,6 Züge. Gegen Wölfe kauft Zurückweichen also keinen ganzen Zug; gegen Wiedergänger und Säureschnecke höchstens zwei, dann steht der Held am Rand. Der Rand begrenzt das endlose Abstandhalten, das AKTIONSPUNKTE 389 mit „weit ist die letzte Stufe“ lösen wollte.

**Tempo** (Maß: Runde Wolfsrudel höchstens 14,6 s, Held je Handlung höchstens 2,4 s; DESIGN-KAMPF 38, F9) *(Maß ersetzt: F9 ist gestrichen, `DESIGN-KAMPF.md` Z. 40; Chef 09.12., 19:22: „Kampftempo ist Spielgefühl, darüber entscheidet der Chef“)*: Rückwärts geht der Held mit 1,31 m/s (UAL2 Walk_Bwd mit Wurzelweg) bis 1,5 m/s (Zurück mit Schild); beide Werte Stand 08.12. (damals `skripte/heldfigur.gd` 1835, `kampf/figur.gd` 4311–4316), am 13.12. nicht nachgemessen.

| Weg rückwärts | Zeit |
|---|---|
| 3 Schritte, 2,1 m (freier Weg normal) | 1,4–1,6 s |
| 4 Schritte, 2,8 m | 1,9–2,1 s |
| 5 Schritte, 3,5 m (ganzer Platz) | 2,3–2,7 s |
| 6 Schritte, 4,2 m (ganzer Zug ohne Kerben) | 2,8–3,2 s |

Folge: Zurückweichen über 3 Schritte plus Schuss passt nicht in 2,4 s. Gegen Wölfe (Maß F9 *ersetzt: gestrichen, Chef 09.12., 19:22, siehe Tempo oben*) lohnt Zurückweichen kaum (oben), der Takt der Wolfsrunde bleibt also meist unberührt; die Zeit fällt gegen Langsame an, wo es kein Sollbild gibt. Flucht vorwärts: 3,5 m gehend 1,6 s, rennend 0,8 s (`werte.json` `gang_je_art` Held 2,13 / 4,27 m/s).

## 2. Regeln (gebilligt Chef 08.12., 10:20)

**R1 Zurückweichen ist freies Gehen nach hinten.** Der Held (und jeder Gefährte) geht im eigenen Zug Schritt für Schritt rückwärts, Blick zum nächsten Feind, gerade oder schräg; jeder Schritt in der Ebene geprüft (Formen, Rand, später Hindernisse), unterbrechbar wie jeder Weg (Wachschuss; *bestätigt, der Wachschuss beim Zurückweichen gilt und ist zu bauen: Chef 14.12., 07:21 (Berliner Zeit, über Sokrates; Fragen 1 und 2 vom 07:02): „Flucht und Bewegung Nummer 1, Wachschuss ja. Nummer 2, Gegner zurechtdrücken. Das 2b, ja, passt dann auch.“*). Danach darf er im selben Zug handeln (DESIGN-KAMPF 336, Chef 12:28). Aus nah gilt zuerst Lösen (GLUT Regel 3: kostet 1 Kerbe, ein schneller naher Gegner setzt nach); die Schritte kommen aus dem Weg des Zugs. Das Bild spielt nur ab (Rückwärts aus UAL2, schon gebaut in 1589.3: `held_klassen.py` 1522 `RICHTUNGEN`, Lizenz CC0, `LISTE-BESTAND.md` 41, 61).
- Ersetzt: „weit ist die letzte Stufe, wer weiter zurück will, flieht“ (AKTIONSPUNKTE 389, 410); „ein Schritt zurück kostet einen Punkt wie jedes Feld“ im Punktemodell (DESIGN-KAMPF 336); `loesen_schritte` 1 (`werte.json` 377–378, Vorschlag 2188.2, im Code ungenutzt). Lösen bleibt Kosten ohne eigenen Weg, wie GLUT Regel 3 schon sagt.

**R2 Der Rand ist eine Wand.** Zurückweichen endet am Rand; hinaus geht es nur fliehend.
- Ersetzt: „es gibt keine Wand, an der das Zurückweichen endet“ (DESIGN-KAMPF 315, 323; Chef 12:23 aus der Zeit vor der Arena). Die Arena 14 × 10 m (Chef 06.12.) hat es schon so gesetzt; hier nur nachgetragen.

**R3 Sackgasse: keine Flucht.** *(Überschrift ersetzt durch Durchbruch, Chef 13.12., 22:08, siehe unten)* Eine Figur steht in der Sackgasse, wenn es von ihrem Punkt keinen freien Weg zu einem Ausgang gibt (durch Feinde kein Weg, Verbündete umgehbar, Hindernisse mit „sperrt Weg“; Regelseite 2188 Abschnitt 5). Dort kann sie nicht fliehen. *(Ersetzt durch Durchbruch, Chef 13.12., 22:05: „Wir haben doch gesagt, man kann auch durchbrechen. Das hat man doch auch schon nach dem Motto, einer will zum Ausgang und da steht einer blockiert den Ausgang und dann kann man sich da sozusagen durchpushen oder wie auch immer und kriegt vielleicht einen mitgewischt, wenn man das macht. Der Gegner kriegt einen Freischlag oder irgendwas in die Richtung. Das wäre doch bei Sackgasse respektive umzingelt sein genau das Gleiche. Es muss so eine Art Durchbruchmöglichkeit geben, mit einer gewissen Wahrscheinlichkeit wird berechnet, groß, klein, keine Ahnung, irgendwelche Grundwerte oder Fähigkeiten und natürlich mit dem Nachteil, dass du halt angegriffen wirst umsonst.“; Chef 13.12., 22:08: „Ja zu Durchbruch statt Sperre als 5a direkt nach 6.“ Gebaut wird der Durchbruch mit (5a), nach (6).)* Wer einen Weg plant, der in einer Sackgasse endet, sieht vor dem Bestätigen die Warnung „Sackgasse“ (Wortlaut Story; kein Platzhalter).
- Ersetzt: „die Flucht steht immer zur Wahl“ (DESIGN-KAMPF 363) und im Profil Kampf „Flucht steht immer zur Wahl“ (`docs/profile/Kampf.md`, „Wahl“; Quelle `docs/entwurf/1727-muster/profil-kampf.md`). „Nie vor einem Boss“ bleibt (`mars.gd` `can_flee`).
- In der leeren Arena ist jeder Randpunkt Ausgang: Sackgasse gibt es dort nur durch Einkreisen. Echte Sackgassen kommen erst mit Ausgängen und Hindernissen als Daten (Schritt 3); die Warnung gehört zum Planen mit Draufsicht (Schritt 4).

**R4 Rand als Vieleck mit Lücken als Ausgänge.** Je Kampfort ein Vieleck innerhalb 14 × 10 m (Teichufer, Fels, Hecke); Teile des Randes sind als Ausgang markiert. Fliehen heißt, einen Ausgang zu erreichen. Ohne vermessenen Rand gilt das Rechteck 14 × 10, ganz Ausgang (heute).
- Ersetzt: „Fliehen heißt, den Rand der Arena erreichen“ (GLUT Regel 4, Z. 46) und „Fort heißt: am Rand der Arena“ (DESIGN-GEGNER 6, Z. 88); `ebene.gd` `flucht` nahm am 08.12. den nächsten Randpunkt; seit Schritt 3 geht die Flucht am vermessenen Ort zum Ausgang (`_flucht_ausgang`), ohne Ortsdaten weiter zum Rand.

**R5 Hindernisse in der Fläche.** Formen mit sperrt Weg, sperrt Schuss, gibt Deckung, Höhe (DESIGN-GEGNER 11a Gerüst 3; Regelseite 2188 Abschnitt 1). Sie sperren Zurückweichen und Flucht wie Feinde. Keine neue Regel; die Liste war am 08.12. leer, seit Schritt 3 kommt sie aus `kampforte.json` (`ebene.gd` `ort_setzen`, `sperren`, `frei_fuer`); Deckung in Schritt 5.
- Ersetzt: nichts.

**Befund (kein Bau):** Der Held flieht heute ohne Weg: nur die Probe Gewandtheit gegen den schnellsten Gegner, dann ist der Kampf aus (`mars.gd` `_flee`; Stand 13.12. unverändert). Die Ebene kennt seinen Fluchtweg nicht. Frage 3.

## 3. Fragen an den Chef (beantwortet 10:20, Wortlaut oben)

1. **Wie weit weicht der Held zurück, solange es keine Draufsicht gibt (bis Schritt 4)?** A: ein Tipp „Zurückweichen“ geht den freien Weg (normal 3 Schritte, 2,1 m; schnell 6; langsam 0), danach ein Tun im selben Zug. B: ganzer Weg des Zugs (6/9/3 ohne Kerben), dann ist der Zug vorbei. **Rat A.** Spieler: ein Tipp, dann schießen oder zaubern, wie Chef 12:28. Taktik: Abstand kostet Weg, Rüstung (langsam) macht das Zurückweichen unmöglich, eine echte Wahl. Aufwand: gleich. Tempo: 1,4–1,6 s rückwärts, das Tun danach geht über die 2,4 s (F9 *ersetzt: gestrichen, Chef 09.12., 19:22, siehe Tempo*), gegen Wölfe aber selten gewählt.
2. **Der Söldner steht genau hinter dem Held** (y 0,35 beide, 1,9 m; `werte.json` 374). Gerade zurück geht nur 1 Schritt. A: der Held weicht um ihn herum (Winkel bis ±80° wie beim Ausweichen, `ebene.gd` 13), Rechnung 6–7 Schritte. B: der hintere Startpunkt rückt seitlich (Zahl in `werte.json`). **Rat A.** Keine neue Regel (Regelseite 2188 Abschnitt 5: Herumgehen erlaubt), kein neuer Startplatz, den Tests wie `arena_15892` und `abstand_567` erst wieder lernen müssten. Aufwand klein.
3. **Flucht des Helden mit Weg?** Heute nur die Probe (Befund oben). Vorschlag: wie bei Gegnern auf kürzestem freiem Weg zum Ausgang, ohne Schrittgrenze (Regelseite 2188 Abschnitt 5); Probe wie heute vorher; misslingt sie, bleibt er stehen, der Zug ist weg. **Rat ja, aber als eigener Punkt nach Schritt 2**, nicht in Schritt 2. Spieler: er sieht den Held wirklich gehen. Taktik: erst so wirkt die Sackgasse. Aufwand: mittel (Bild spielt den Weg, Kampfende danach).
4. **Sackgasse:** Gilt Einkreisen durch Feinde als Sackgasse (dann keine Flucht, heute geht sie)? Und kommt Prüfung samt Warnung erst mit Schritt 3 und 4, nicht in Schritt 2? **Rat ja zu beidem.** Durch Feinde kein Weg ist schon Regel; ein Eingekreister, der doch entkommt, widerspricht dem Bild. Vor Schritt 3 gibt es keine Ausgänge, die Warnung bräuchte die Draufsicht.
5. **Ausgänge für alle:** Fliehen auch Gegner nur durch die Lücken? **Rat ja.** Eine Regel für beide Seiten, lesbar. Ein Fliehender braucht dann länger, bleibt aber bei „nach seinem nächsten Zug fort“ (DESIGN-GEGNER 6), weil der Fluchtweg keine Schrittgrenze hat; das Nachsetzen des Helden wird dadurch etwas leichter.

## 4. Schritt 2 (auf `main` c40a490c8f, im Testbuild 313 abgenommen, Chef 09.12., 12:14; Zweig claude/raum-flucht-nq3b7m)

- Ebene: `ebene.gd` `zurueckweichen` (je Schritt weg vom nächsten Feind, Blick zu ihm, Winkel bis ±80° um Verbündete (`AUSWEICH_GRAD`), Rand als Wand, Hindernisse sperren seit Schritt 3 wie Figuren) und `zurueck` für den Kampf.
- Regel: `kerbe.gd` Plan „zurueck“ (Felder, `_zurueckweichen`): erst freie Felder, dann je Feld eine Kerbe, je Feld `kerbe_weg_schritte` (3) Schritte; aus nah zuerst Lösen (Regel 3); danach das Tun. Ein Feld kostet nur, wenn ein Schritt davon ging. Keine neue Zahl.
- Bedienung: Daumenmenü viertes Zeichen „zurück“, je Tipp ein Feld mehr bis zum Rest nach dem Tun, dann 0 (`kampf/kerbbild.gd`). Nur mit Kerben an; die sind im ganzen Spiel an (`werte.json` „kerbe“ „an“: true, Abschnitt 1).
- Bild spielt ab: Schritt „zurueck“ rückwärts mit dem Blick der Ebene, beim Held UAL2 Rueckwaerts gerade oder schräg (`HeldFigur.gang_wahl`, 1589.3), ohne die Bewegung wie bisher (`kampf/figur.gd` `_ebene_weg`).
- Test `godot/tests/zurueck_raum.gd` (logik.txt, godot.yml).

Alt (Plan vor dem Wort):

- Ebene zuerst: `ebene.gd` `zurueckweichen(f, schritte)` nach R1 (Weite nach Frage 1, Umgehen nach Frage 2); `mars.gd` neue Handlung des Helden „zurück“; Zahlen nur in `werte.json`.
- Roter Test zuerst (neuer Test `zurueck_*.gd`): Held weicht zurück, Weg wie Regel, Blick zum Gegner, nie über den Rand, nie in den Söldner; Gegenprobe Regel gebrochen → rot.
- Bild spielt ab: Rückwärts aus UAL2 (Kaufrepo mit `add_repo` für den Bau mit Kaufmodellen; Lizenz CC0 belegt `LISTE-BESTAND.md` 41).
- `rand_m` bleibt [14, 10]. Abnahme am Film.

## 5. Schritt 3 (auf `main` seit 13.12., 17:26 mit 1116ffd9; Abnahme Chef 13.12., 16:37 über Sokrates; Zweig claude/project-thread-wx290g)

Auftrag Sokrates 13.12., 14:40 (Chef 13.12., 11:06 und 11:51). Rechnung und Daten, dazu zwei Kulissenteile ins Feld (siehe Kulisse); selbst bewegen, verstecken, planen und bestätigen kann der Spieler damit noch nicht: Draufsicht, Geisterfigur, Bestätigen, Sackgassen-Warnung (Schritt 4), Deckung (5), Kamera (6) sind nicht gebaut. *Nachtrag 14.12. (Bruno): Draufsicht, Geisterfigur, Vorschau bei jedem Tipp, Bestätigen und die Warnung „nur per Durchbruch“ sind mit (6) gebaut (Projektplan 2.3 (6)); Abnahme des Chefs im Testbuild offen.*

- **Daten** `godot/regeln/kampforte.json`: je „ort:platz“ `rand` (Vieleck in Metern, in 14 × 10), `ausgaenge` (Nummern der Randkanten, die offen sind), `hindernisse` (Name, Kreis `p`/`r` oder `vieleck`, `weg`, `schuss`, `deckung`, `hoehe`). Die Datei wird **erzeugt, nicht von Hand geschrieben**: Kulisse bauen, `godot/tests/kampfort_vermessen.gd` misst jeden Ort von oben, `tools/sim444/kampfort_daten.py` leitet daraus Rand, Ausgänge und Hindernisse ab und legt sie zur Kontrolle über die Messung (Zeile „Widerspruch“ je Ort). Was sich nicht messen lässt, steht mit Grund in `tools/sim444/kampfort_hand.json` (Höhle: Ausgang ist der Weg, den die Gruppe kam).
- **Wegsuche** `godot/regeln/weg.gd`: gerade Linie, sonst kürzester Weg um Ecken der Hindernisse und Figuren (Sichtgraph, A*). Wände sind die Randkanten ohne Ausgang.
- **Ebene** `ebene.gd`: `ort_setzen`, `weg_zum`, `weg_hinaus`, `sackgasse` (für die Warnung in Schritt 4), `freier_platz`, `aufstellen_am_ort`. Heranrücken geht um Hindernisse herum; Flucht läuft zum nächsten erreichbaren Ausgang; wer keinen Weg hinaus hat, bleibt (Regel „durch Feinde kein Weg“, Abschnitt 2). Ohne Ortsdaten (Tests, leere Arena) rechnet die Ebene wie vorher.
- **Bild spielt ab:** `kampfort.gd` `flucht_pfad`, `figur.gd` `flee_off`: der Fliehende läuft den Weg der Ebene.
- **Kulisse:** Am Ort Felsen steht der große Block im Feld (der Stamm am Ort Baum blieb am alten Platz: im Feld lag er im Probefilm schwarz im Bild, Fund) (`tools/blender348/kampfort_wald.py`; Sokrates 13.12., 14:42 zu Chef 11:51 „Hindernisse … verstecken“). Vorher stand außer Teich und Rahmen-Eiche nichts im Feld.
- **Wort des Chefs zum Felsblock** (13.12., 16:01, über Sokrates): „der muss ja nicht mannshoch sein, weil trotzdem kann ich ja nicht gebissen werden, wenn der halb hoch ist … Also insofern ist das doch schon mal ein Anfang. … wäre halt jetzt wenig Schutz von Flieger zum Beispiel. Das wäre auch taktisch so eine Überlegung.“ Stand dazu: jedes Hindernis trägt `hoehe` in den Daten; über den Block hinweg gibt es keinen Bissplatz (er läge im Hindernis), ein Läufer muss außen herum. Chef 16:07: „falls wir das Element des Versteckens hätten oder Anschleichens, okay, dafür reicht der Fels natürlich nicht, aber um sich dahinter zu positionieren, ja, kann ich mit dem Bogen drüber schießen zum Beispiel. Und der Wolf kann mich theoretisch nicht direkt angreifen.“ Darum je Hindernis die Felder `weg`, `schuss`, `deckung`, `versteck`, `hoehe`; in Schritt 3 wirkt nur `weg` (Schalter `regeln.schuss_deckung` in `kampforte.json` steht auf false). **Offen für Schritt 5:** welche Bewegungsart ein Hindernis sperrt (Flieger über niedrige Hindernisse); ein Merkmal „fliegt“ gibt es in den Regeln noch nicht (nur im Bild, `figur.gd` 2508).
- **Nach den Prüfern (13.12.):** Flucht plant abwechselnd schmal und für den Umkreis der Form und geht notfalls mit dem alten Blick los (lange Gegner); wer flieht, darf sich vom Feind entfernen, auch Untote und Krogg (vorher galten sie ohne Schritt als geflohen); Heranrücken hat denselben Ausweg; die Ansage der Flucht bleibt in der Sackgasse auch im Zug ohne Kerben. Rest: in 1210 Zufallslagen blieben 7 lange Figuren in Höhlenecken stecken, obwohl `sackgasse()` (rechnet mit einem Kreis) frei meldet.
- **Test** `godot/tests/weg_raum.gd` (logik.txt, godot.yml), Gegenprobe `WEG_GEGENPROBE=1`. Film zur Vorlage: `godot/tests/film_weg_raum.gd`.
- **Beantwortet (Chef 13.12., 16:37 über Sokrates, zur Vorlage 16:27):** „Jahr, 2 Jahre, 3 verstehe ich nicht. Das wird mir im echten Leben auch keiner erzählen, oder? Wenn der Gegner keine Chance hat.“ (Spracherkennung „Jahr“ = Ja): 1 Ja zu `main`; 2 ein Gegner darf am Helden vorbei fliehen, wenn das der einzige Ausgang ist (Höhlen-Lager); 3 keine Zeile im Kampfbericht, wenn ein Gegner keinen Weg hinaus hat (so gebaut). Chef 16:39: „das gilt für beide Seiten. Auch wenn der Held direkt vorbeiflieht an den Monstern, dann kriegen die auch noch einen Freischlag.“ → PROJEKTPLAN 2.3 Punkt (5a) Freischlag beim Vorbeifliehen, offen.
- **Entschieden (*Durchbruch auch für Gegner: Chef 14.12., 07:24 (über Sokrates, neu gestellte Frage 3 vom 07:29: „Gilt der Durchbruch mit Freischlag auch für eingekreiste Gegner, also dieselbe Regel wie für den Helden?“): „Durchbruch mit Freischlag gilt auch für Gegner. Ja, richtig. Eine Regel für alle.“* Die alte Frage nach der Warnung für Gegner entfällt, seit die Sackgasse nicht mehr sperrt, Chef 13.12., 22:08):** Sackgasse sperrt die Flucht der Gegner schon jetzt, ohne Warnung (Chef 08.12., 10:20: „Einkreisen sperrt die Flucht erst, wenn die Warnung sichtbar ist“ – galt dem Helden; für Gegner nicht ausdrücklich gefragt). Im Wald ist fast der ganze Rand Ausgang, eine Sackgasse entsteht dort nur durch Einkreisen. Halle ist nach der Messung an allen vier Seiten offen, Teich an drei, Eingang und Gang haben zusätzlich den Mund in der Rückwand; Höhle Gang und Lager sind messbar rundum zu, Ausgang darum von Hand. Im Gang heißen drei schmale, hohe Hindernisse „ding“ (Stoff nicht erkannt). Flucht des Helden läuft weiter nur als Probe ohne Weg (`mars.gd` `_flee`; Frage 3, eigener Punkt; Voraussetzung für (5a)). Testmodus „flucht“ (`mars.gd` 2295) setzt die Flucht ohne Ebene.

## 6. Abgleich mit `main` 13.12. (Funde, nicht entschieden)

Code oder andere Seiten weichen von den gebilligten Regeln ab; der Chef entscheidet, hier ist nichts geändert.

1. **R1 „unterbrechbar wie jeder Weg (Wachschuss)“ wirkt im Spiel nicht.** `ebene.gd` `bei_schritt` setzt das Spiel nirgends (nur Tests: `weg_raum.gd`, `ebene_2188.gd`), und `kerbe.gd` `_zurueckweichen` prüft keinen Wachschuss (Wachschuss nur gegen „jeden, der aus fern vorrückt“, `kerbe.gd` 537). Zurückweichen läuft also heute ununterbrochen.
2. **R3 für den Helden noch ohne Wirkung:** er flieht nur per Probe, ohne Weg (`mars.gd` `_flee`); die Sackgasse sperrt ihn darum nie. Das passt zur Antwort 4 („erst, wenn die Warnung sichtbar ist“), Warnung und Weg fehlen bis Schritt 4 und Frage 3.
3. **Andere Seiten nennen noch die ersetzten Sätze:** `DESIGN-KAMPF.md` 363 „die Flucht steht immer zur Wahl“ (R3); `DESIGN-GEGNER.md` 18 „Fliehen heißt, den Rand der Arena erreichen“ und 88 „Fort heißt: am Rand der Arena“, `DESIGN-GLUT.md` 46 „Fliehen heißt, den Rand …“ (R4). `docs/profile/Kampf.md` ist berichtigt.
4. **`werte.json`:** der Kommentar „kerbe“ „_quelle“ sagt noch „(false: alter Kampf bis zur Abnahme)“, obwohl „an“ true ist; `loesen_schritte` 1 steht weiter in den Daten und ist ungenutzt (R1: ersetzt).
5. **`mars.gd` 1215** beruft sich für den Autopiloten auf diese Seite („R1 (Chef 08.12., 16:24 …): mit Kerben sperrt eine angesagte starke Absicht nicht“); diese Regel steht hier nicht.
