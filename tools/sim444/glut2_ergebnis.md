# Glut-Rechner Stufe 0 (930.5): Ergebnis

Tuffy, 14.11. `python3 tools/sim444/glut2.py --kaempfe 400` (unten „Unterstufe 0“) und `--unterstufe 1` (Held eine Stufe unter dem Gegner); Zufall fest (1411). Neu gegen Fassung 2 (Sokrates, `a74d7f5e3`): Kobold, Riesenspinne, Riesenfledermaus, gemischte Begegnungen (Wolf+Goblin-Späher, Kobold+Goblin-Schamane), Ansage mit Lesestufe, Täuschen, Krogg-Prankenhieb; Einzelheiten im Kopf von `glut2.py`. Spalten der Haupttabellen: heute / S (Schlag+Haltung nach Ansage, Vorschlag der Bedienung) / W (Warten) / nur Wehr / Nachlegen 15, 20, 25 %.

## 2157: Nachzug der geltenden Regeln (Oda, 01.12., 07:47; Messung Rita, 01.12., 09:25)

**Regelabgleich** (DESIGN-GLUT.md 3–4, DESIGN-GEGNER.md 6 gegen glut2.py an afcd905337): hat 1, 2, 4, 7, 9, 12, 14–17, 20; teilweise 3 (Lösen nur von Langsamen, Nachsetzen nie), 8 (Abbruch nur bei Tod); fehlt im Vorschlag ohne Wirkung 5, 6 (schwere Tun), 10, 11, 13; fehlt auch im Spiel 18 (DESIGN-GEGNER.md 9 Abgleich), 19 Zurückdrängen (in den 12 Fällen ohne Wirkung, Beleg unten); fehlt und nachgezogen: (a) Flucht DESIGN-GEGNER.md 6 (8c5ef9878f), (b) Taumeln 19 (f36e8f9fa4), (c) Merkmale DESIGN-BRS.md 7 (a5f132df6e, Nachtrag 6b33feb493), (d) Regel 8 Abbruch (526d0cfed4), (e) Netz verbrennen 19 (3da85555c9, Nachtrag eea0f46a24); (f) Grimmzahns Rudel flieht vor Feuer DESIGN-GEGNER.md 6 Z. 68 (03097c4980, nach nein Rudi 10:16, Entscheid Sokrates 10:19).

**Rot:** kerbe_rechnung_930.gd gegen glut2.py an afcd905337 (glut2 3000, Spiel N=1000): 41 von 96 Zeilen, 54 von 192 Halbzellen FALSCH (Halbzellen hier und unten: Summe „KERBE930 … Abweichungen“ des Tests, ungerundet; Prüfer Patrick 10:52). Nach (a): 48 Zeilen, 57 Halbzellen (Rudel S jetzt in der Grenze, Rudel N 6 von 8 außerhalb; neu außerhalb vor allem Kobold+Goblin-Schamane). Nach (b): 53 Zeilen, 73 Halbzellen; nach (c): 46 Zeilen, 66 Halbzellen (Wortlaut Taumeln, Frage 1). Nach (d) 526d0cfed4: 46 Zeilen; nach (e) 3da85555c9: 46 Zeilen; nach eea0f46a24 (Stand Wortlaut, gleich e1468222d3 ohne Option): 46 Zeilen; nach (f) 03097c4980 (Fenja 10:33): 46 Zeilen, 66 Halbzellen (aus den gerundeten Zeilen der Ausgabe, Sieg über 3 Punkte / Runden über 0,3: 57, S 26, N 31), Ausgabe `bilder/2026-12/01-1033-2157-kerbe930.txt` (Zauberlehrling–Grimmzahn S Spiel 82 gegen Rechnung 90, vorher 88; Leibwache flieht dort nach Ansage, im Spiel sofort, mars.gd _gegenwirkung); e1468222d3 mit `--taumeln-klein`: 35 Zeilen (Rita 09:25, gleicher Befehl, (c) und (d) mit der Korrektur aus 6b33feb493). **Ziel ±3 nicht erreicht** (Endstand 03097c4980: 46 von 96 Zeilen außerhalb, Befund). Entscheid Sokrates 09:30 (6e5700d544): Wortlaut gilt (Fragen 1, 6), glut2.py bleibt so, `--taumeln-klein` nur Vergleich; Abweichungen des Spiels in 2165; ±3 verfehlt ist Befund.

**Rest außerhalb, Halbzellen S/N** (Sieg über 3 Punkte / Runden über 0,3, aus den Zeilen gezählt, Rundung 0,1): rot 14 / 34; Wortlaut 32 / 29 (Sieg bis 21 Punkte, Krogg: Spiel 73 gegen Rechnung 88 beim Zauberlehrling); klein 7 / 25 (Sieg höchstens 6). Mit der Lesart des Spiels (Frage 1) stimmt der Sieg fast überall; übrig sind Runden: Rudel N alle 8 (Spiel 0,4–1,4 Runden länger, Kräutersammler 6,7 gegen 5,3), Kobold+Goblin-Schamane S 5 (Spiel 0,3–0,6 länger; an afcd905337 in der Grenze, neu seit (a) „allein übrig“), Grimmzahn S 5 und Krogg S 5 (Spiel 0,3–0,5 kürzer), Wolf+Goblin-Späher 5, Riesenspinne 3 (Zauberlehrling S: Spiel 4,6, Rechnung 4,99 an c37c9febc5 und 03097c4980, mit `--taumeln-klein` 5,00; vorher hier falsch „Wortlaut 5,3“), Grak 2, Goblin-Späher 1, Skelett 1. Ursache je Fall nicht gesucht (Deckel; kein Abschreiben aus dem Spielcode); Kandidaten als Fragen 6 und 7.

**Netz verbrennen und Taumeln (Sokrates 07:41), Riesenspinne, je Kampf S:** Netz angesagt / verbrannt / getaumelt: Zauberlehrling Wortlaut 1,75 / 0,99 / 0,12, klein 1,33 / 0,62 / 0,18; Jägerkind 1,14 / 0 / 2,39, klein 0,33 / 0 / 1,18; alle übrigen Herkünfte 0 / 0 / 0,6–1,0. Netz verbrennen wirkt also beim Zauberlehrling (Funkenpfeil), ein Netz je Kampf; an afcd905337 gab es die Regel nicht (0).

**Zurückdrängen (Regel 19) in den 12 Fällen ohne Wirkung** (Entscheid Sokrates 10:19 (2)): zurück drängen Schildstoß, Wuchtschlag, Auf Abstand und Flammenfächer (DESIGN-KAMPF.md 336–340), alle erst ab Geselle 25 (DESIGN-KAMPF.md 336 und 396; werte.json 213 Flammenfächer, 225 Wuchtschlag, 226 Auf Abstand „ab“: 25; Schildstoß hat in werte.json keinen Eintrag mit „ab“, nur Liste „schwer“ Z. 28, Beleg nur DESIGN-KAMPF.md 396). Höchste Fertigkeit in allen 96 Zellen am Stand 03097c4980: 21 (Wachsoldat, Schild, Grak Stufe 6); Zauber der Helden nur Bannschild, Funkenpfeil, Wundsegen (aus `--json`). Keine Handlung drängt zurück, daher kein Bau.

**Fragen (Spiel weicht vom Wortlaut ab oder Wortlaut offen):**
1. Taumeln, DESIGN-GLUT.md 68 „ins Leere“: glut2.py rechnet den gebrochenen Schlag ohne Treffer (Kerben geschlagen). Das Spiel (kerbe.gd gegner_zug) macht daraus einen kleinen Schlag, ein gebrochenes Netz wird Annähern und Biss. Jägerkind, 2000 Kämpfe: Krogg Wortlaut 93 Siege, Lesart Spiel 84, Spiel 83, ohne Taumeln 87; Spinne 5,45 / 5,01 / 4,7 Runden. Im Spiel senkt Taumeln die Siege. Option `--taumeln-klein` rechnet die Lesart des Spiels.
2. Flucht, DESIGN-GEGNER.md 69 „Steht der Fliehende nah, setzt der Held nach“: Wirkung offen, im Spiel nicht gebaut; glut2.py lässt es aus.
3. Grimmzahns Leibwache ist nicht angreifbar (werte.json „rudel“ 870.5); Wortlaut „Hälfte besiegt“ kann sie nie erfüllen; glut2.py lässt sie wie bisher mit ihm fliehen (Spiel ebenso, mars.gd _pack_flees).
4. Regel 8 nennt nur den Gegenschlag; das Spiel bricht auch nach einem Wachschuss ab, der taumeln lässt (kerbe.gd _gegner_stueck). glut2.py folgt dem Wortlaut.
5. „Allein übrig“ (Goblin, Kobold): gilt auch für den, der allein begann? glut2.py wie das Spiel: ja.
6. Flucht „allein übrig“ und Rudelflucht, DESIGN-GEGNER.md 69 „ist nach seinem nächsten Zug fort“: in der Rechnung ist der Fliehende fort, sobald der Held einmal gezogen hat; das Spiel wartet, bis jeder, der bei der Ansage stand, gezogen hat (mars.gd _flucht_bereit), und lässt Rudelgenossen gemeinsam gehen (_fort). Ob das die längeren Runden bei Rudel N und Kobold+Goblin-Schamane erklärt, ist nicht gemessen; Wortlaut sagt nichts über die Gruppe.
7. Runden bei Krogg und Grimmzahn S (Spiel kürzer): Ursache offen, bestand an afcd905337 schon (Grimmzahn 6 von 8, Krogg S Runden).
8. (bei 2165, Entscheid Sokrates 10:55) Feuer vertreibt Wölfe (f): Wortlaut DESIGN-GEGNER.md 68 nur „bei Grimmzahn“; das Spiel vertreibt jedes Wolfsrudel und den einzelnen Wolf, sobald sein Leitwolf unter der Hälfte ist (mars.gd _gegenwirkung, „870c 3 A“; STORY-BRS-KAMPF.md 49 „sobald ihr Leitwolf halb tot ist“), und sofort statt nach Ansage. glut2.py folgt dem Wortlaut (nur Grimmzahn, Ablauf Z. 69). Im Spiel wirkt das zusätzlich beim Zauberlehrling (Funkenpfeil) gegen Rudel und Wolf+Goblin-Späher.

**Stufe 0** (`glut2.py --kaempfe 300`, alt = afcd905337, neu = e1468222d3 Wortlaut, klein = neu mit `--taumeln-klein`, f = 03097c4980):

| Ziel | alt | neu | klein | f |
|---|---|---|---|---|
| keine Herkunft unter 15 gegen Krogg | ja (kleinste 63) | ja (61) | ja (62) | ja (61) |
| keine feste Spielweise in mehr als 24 von 96 Zellen 3 Punkte vorn | 15 %: nein (S 30); 20 %: ja (S 22); 25 %: ja (S 12) | 15 %: ja (S 20); 20 %: ja; 25 %: ja (N 15) | 15 %: nein (S 25); 20 %: ja; 25 %: ja (N 19) | 15 %: ja (S 23); 20 %: ja; 25 %: ja (N 18) |
| Runden höchstens wie heute | nein, 1 Zelle (Klosterschüler/Späher 4,12 statt 3,97) | nein, 3 Zellen (Rudel: Jägerkind 4,74 statt 3,82, Zauberlehrling 4,92 statt 3,88, Wanderer 4,06 statt 3,77) | nein, 4 Zellen (Rudel: Jägerkind 4,72 statt 3,80, Zauberlehrling 4,96 statt 3,87, Schmiedelehrling 4,26 statt 4,13 neu dabei, Wanderer 4,04 statt 3,71) | nein, 4 Zellen (Rudel: Jägerkind 4,76 statt 3,84, Zauberlehrling 4,88 statt 3,85, Schmiedelehrling 4,23 statt 4,12, Wanderer 4,01 statt 3,76) |

Befund: die Rudelflucht macht Rudelkämpfe fast eine Runde länger als heute; Vertiefen hat das Spiel mit 25 % (werte.json).

**Messen:** je Commit `git show <c>:tools/sim444/glut2.py > tools/sim444/_g.py` (bei a5f132df6e, 526d0cfed4, 3da85555c9 die zwei Zeilen aus 6b33feb493), `python3 tools/sim444/_g.py --kaempfe 3000 --json /tmp/k.json [--taumeln-klein]`, dann im Ordner godot je Gegner `KERBE=/tmp/k.json N=1000 NUR=<Gegner> ~/godot/godot --headless -s res://tests/kerbe_rechnung_930.gd` (NUR: Rudel, Kobold, Wiedergänger, Goblin-Späher, Skelett, Riesenfledermaus, Riesenspinne, Krogg, Grimmzahn, Grak), Zeilen mit FALSCH zählen.

## Prüfpunkt (DESIGN-GLUT.md 10, Stufe 0)

| Maß | Unterstufe 0 | Unterstufe 1 | Urteil |
|---|---|---|---|
| keine Herkunft unter 15 Siegen je 100 gegen Krogg (S) | kleinste 60 (Kräutersammler) | kleinste 18 (Kräutersammler) | erfüllt |
| keine feste Spielweise (S, N, W) in mehr als einem Viertel (24 von 96) der Zellen 3 Punkte vorn | Nachlegen 20 %: S 21, N 3; 25 %: S 15, N 5; 15 %: S 29 | 20 %: S 21, N 9; 25 %: S 11, N 19; 15 %: S 29 | erfüllt mit 20 und 25 %, nicht mit 15 % |
| Runden bis Sieg höchstens wie heute (S) | 1 Zelle länger: Klosterschüler gegen Späher 4,13 statt 4,03 | 3 Zellen: Klosterschüler gegen Späher 5,16 statt 4,91, gegen Fledermaus 9,21 statt 9,05; Jägerkind gegen Spinne 6,30 statt 6,19 | knapp nicht erfüllt (je 2000 Kämpfe nachgemessen) |

## Zahlen (Vorschlag)

- **Nachlegen 25 % je Glut** (Entwurf 20 %): beide erfüllen das Maß; mit 25 % liegt keine Spielweise in mehr als 20 % der Zellen vorn (20 %: 22 %). Gegenargument: unter der Stufe (Unterstufe 1) führt Nachlegen mit 25 % schon in 19 Zellen, bei 30 % kippt es vermutlich über ein Viertel (nicht gerechnet).
- **Gegenwert:** Tiere 1, Säureschnecke 2, Goblins und Kobold 3, Untote 4, Krogg und Grimmzahn 6, Grak 8. **Lesewert** = Wahrnehmung + Spähen/5; **Stufe** = 2 + ⌊(Lesewert − Gegenwert)/4⌋, Spähen ab Geselle +1, Bosse mindestens 1. Ergibt den Vorschlag aus DESIGN-GLUT.md 5: ohne Spähen gegen Tiere 2 (Zauberlehrling, Klosterschüler, Schmiedelehrling gegen Untote 1), gegen Bosse 1; Jägerkind und Kräutersammler gegen Tiere und Goblins 3, gegen Bosse 2; Herumtreiber gegen Grak 1.

## Befunde

1. **Lesen wirkt kaum.** Stufe 0 gegen 3 erzwungen (3000 Kämpfe, Held eine Stufe unter dem Gegner): gegen Täuscher-Bosse 2–4 Siege je 100 mehr (Kräutersammler gegen Grimmzahn 22 → 26, Grak 40 → 43), gegen Krogg Stufe 0 gegen 1 bis 5 (Kräutersammler 12 → 17), gegen den Späher nichts. Grund: allein entscheidet die Ansage nur zwischen Wehr und Gegenschlag, und die liegen nah beieinander (nur Wehr gegen S meist innerhalb 3 Punkte); Stufe 2 (Ziel) wirkt allein gar nicht. Soll Lesen eine Fähigkeit sein, die man spürt (DESIGN-GLUT.md 1), braucht die falsche Haltung einen größeren Preis oder die Ansage mehr Inhalt (Rechnung dazu nicht gemacht).
2. **Fledermaus widerspricht der Tabelle.** „Haltung statt Zuschlagen“ (DESIGN-AKTIONSPUNKTE.md, Gegner im Glutsystem): reines Warten verliert gegen sie am stärksten (Unterstufe 1: Kräutersammler 4, Zauberlehrling 6 Siege je 100; S 74 und 75), weil Antworten halb wirken und sie nur einmal je Zug herankommt. Mit Ungunst auf eigene Schläge bleibt S trotzdem vorn.
3. **Wolf+Späher ist zu hart für schwache Herkünfte**, Stufe 2: Kräutersammler 42 (Unterstufe 1: 4), Herumtreiber 83 (43). Dort schlagen nur Wehr und Nachlegen 25 % den Vorschlag S deutlich (Kräutersammler 66 und 65 gegen 42): der vorgeschlagene Gegenschlag gegen den Wolf hilft nicht, solange der Späher schießt; die gemischte Begegnung stellt also eine eigene Frage, aber der Vorschlag der Bedienung (DESIGN-GLUT.md 7.1) antwortet dort falsch. Werte (zwei volle Gegner) sind Balance, beim Chef.
4. **Kobold und Kobold+Schamane** bleiben auf Stufe 1 und 3 für alle bei 96–100 Siegen; die Frage „nicht anrennen“ zeigt sich in Siegen nicht, erst bei mehreren Kobolden oder höherer Stufe (nicht gerechnet).
5. **Runden:** gegen den Späher (bleibt weit, geht zurück) braucht S bis 0,25 Runden mehr als heute; heute kennt kein Zurückweichen. Ob das gegen das Maß zählt, entscheidet der Prüfer.
6. Behoben in der Rechnung: Warten wartete gegen den Späher endlos (Fassung 2: 0 Siege); jetzt wartet es nur auf Gegner, die herankommen.

## Ausgabe Unterstufe 0

Unterstufe 0, je Zelle 400 Kämpfe, Täuschen 30 %.

## Lesestufe je Gegner (Formel)

| Herkunft | Rudel 1 | Kobold 1 | Zombie 2 | Goblin-Späher 2 | Skelett 2 | Wolf+Goblin-Späher 2 | Riesenfledermaus 3 | Kobold+Goblin-Schamane 3 | Riesenspinne 4 | Krogg 4 | Grimmzahn 5 | Grak 6 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Wachsoldat | 2 | 2 | 2 | 2 | 2 | 2/2 | 2 | 2/2 | 2 | 1 | 1 | 1 |
| Jägerkind | 3 | 3 | 3 | 3 | 3 | 3/3 | 3 | 3/3 | 3 | 2 | 2 | 2 |
| Zauberlehrling | 2 | 2 | 1 | 2 | 1 | 2/2 | 2 | 2/2 | 2 | 1 | 1 | 1 |
| Klosterschüler | 2 | 2 | 1 | 2 | 1 | 2/2 | 2 | 2/2 | 2 | 1 | 1 | 1 |
| Kräutersammler | 3 | 3 | 3 | 3 | 3 | 3/3 | 3 | 3/3 | 3 | 2 | 2 | 2 |
| Schmiedelehrling | 2 | 2 | 1 | 2 | 1 | 2/2 | 2 | 2/2 | 2 | 1 | 1 | 1 |
| Herumtreiber | 3 | 3 | 2 | 3 | 2 | 3/3 | 3 | 3/3 | 3 | 2 | 2 | 1 |
| Wanderer | 2 | 2 | 2 | 2 | 2 | 2/2 | 2 | 2/2 | 2 | 1 | 1 | 1 |

Spalten: heute / S / W / Wehr / N15 / N20 / N25

## Sieg %

| Herkunft | Rudel 1 | Kobold 1 | Zombie 2 | Goblin-Späher 2 | Skelett 2 | Wolf+Goblin-Späher 2 | Riesenfledermaus 3 | Kobold+Goblin-Schamane 3 | Riesenspinne 4 | Krogg 4 | Grimmzahn 5 | Grak 6 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Wachsoldat | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | –/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | –/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 |
| Jägerkind | 99/98/95/97/96/97/98 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/98/93/98/92/95/95 | –/90/76/94/85/86/84 | 100/100/94/98/98/98/98 | –/100/100/100/100/100/100 | 100/100/99/100/100/100/100 | 92/92/86/91/88/93/92 | 90/94/92/96/88/92/92 | 100/99/97/98/94/96/98 |
| Zauberlehrling | 100/100/99/100/98/100/99 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | –/90/95/96/92/93/96 | 100/97/52/91/88/92/91 | –/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 86/80/78/84/83/88/86 | 96/95/94/96/90/90/92 | 98/92/92/96/90/92/93 |
| Klosterschüler | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | –/100/100/100/100/100/99 | 100/100/100/100/100/100/100 | –/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 |
| Kräutersammler | 80/76/62/77/66/66/72 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/99/98/100/99/99/100 | 76/39/29/61/32/47/57 | –/42/26/66/34/51/65 | 100/98/39/89/83/84/84 | –/99/96/100/100/99/99 | 93/87/80/83/78/83/86 | 62/60/50/53/52/61/74 | 60/69/54/72/50/56/62 | 87/80/72/87/69/77/79 |
| Schmiedelehrling | 98/99/97/96/96/96/98 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | –/88/74/90/79/78/78 | 100/99/37/94/89/88/90 | –/100/100/100/100/100/100 | 100/99/98/96/96/94/96 | 92/92/82/86/84/89/92 | 89/94/90/92/80/82/89 | 99/97/90/98/88/92/92 |
| Herumtreiber | 98/97/91/95/94/96/95 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 97/91/84/90/81/90/89 | –/83/69/88/74/81/80 | 100/100/76/97/96/95/96 | –/100/100/100/99/100/100 | 99/96/98/96/92/96/96 | 87/89/74/86/84/82/89 | 85/92/86/92/78/79/86 | 98/94/92/96/87/93/92 |
| Wanderer | 98/98/98/97/97/94/98 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | –/92/80/94/80/76/86 | 100/98/55/96/87/89/90 | –/100/100/100/100/100/100 | 100/99/98/98/94/96/98 | 94/93/88/92/87/92/93 | 90/98/93/98/87/91/92 | 100/98/97/99/94/97/96 |

## Runden bis Sieg

| Herkunft | Rudel 1 | Kobold 1 | Zombie 2 | Goblin-Späher 2 | Skelett 2 | Wolf+Goblin-Späher 2 | Riesenfledermaus 3 | Kobold+Goblin-Schamane 3 | Riesenspinne 4 | Krogg 4 | Grimmzahn 5 | Grak 6 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Wachsoldat | 4.2/2.9/3.7/4.2/3.0/3.0/3.0 | 3.3/2.6/4.3/3.3/2.8/2.7/2.8 | 5.1/3.7/3.7/5.1/3.8/3.9/3.7 | 3.0/2.9/3.0/3.0/2.8/2.8/2.6 | 4.8/3.6/4.2/4.8/4.0/3.6/3.2 | –/6.0/6.6/6.5/5.8/5.7/5.6 | 5.9/5.6/11.8/9.0/7.2/6.8/6.2 | –/6.3/7.8/7.0/5.5/4.9/4.8 | 5.9/4.9/6.3/6.1/4.6/4.5/4.2 | 8.3/5.7/6.6/7.2/5.6/5.1/4.6 | 8.5/6.5/7.2/7.9/6.4/5.9/5.5 | 8.6/7.3/7.8/8.4/6.5/6.4/5.8 |
| Jägerkind | 3.7/3.2/4.0/3.9/2.7/2.6/2.6 | 3.0/2.7/4.6/3.0/2.6/2.5/2.5 | 4.8/3.4/4.0/4.7/3.8/3.7/3.5 | 2.7/2.7/2.7/2.7/2.6/2.6/2.3 | 8.7/8.2/9.1/8.5/6.4/6.1/5.5 | –/5.4/6.0/5.7/4.9/4.9/4.6 | 3.9/3.4/7.0/5.7/3.9/3.9/4.0 | –/4.7/4.9/5.0/4.5/4.1/3.6 | 5.5/5.5/7.0/5.4/4.2/4.1/3.8 | 7.3/6.2/7.0/6.5/4.9/4.5/4.2 | 7.5/6.8/7.5/7.0/5.3/4.9/4.5 | 7.7/7.4/8.3/7.7/5.8/5.5/5.0 |
| Zauberlehrling | 3.8/3.5/3.4/3.9/2.9/2.8/2.6 | 4.3/4.0/4.9/4.2/3.7/3.8/3.7 | 4.7/3.4/3.4/4.7/3.8/3.7/3.7 | 4.0/4.0/3.9/4.0/3.8/3.8/3.6 | 5.7/5.3/5.5/5.6/4.5/4.2/4.0 | –/6.2/6.2/6.8/5.3/5.3/4.8 | 6.9/6.6/11.0/10.0/7.3/7.1/6.6 | –/10.9/11.0/11.2/9.1/8.7/8.1 | 5.4/5.3/6.4/5.3/4.1/4.0/3.9 | 8.7/7.6/8.1/7.8/6.0/5.8/5.0 | 10.3/8.4/8.3/8.7/6.7/6.3/5.9 | 9.8/9.1/9.2/9.6/7.2/6.8/6.3 |
| Klosterschüler | 5.3/4.3/5.2/5.6/4.7/4.1/3.7 | 4.5/3.0/5.0/4.3/3.1/2.9/2.9 | 6.0/4.4/4.4/6.1/4.8/4.4/4.2 | 4.0/4.1/4.3/4.0/3.1/3.0/3.1 | 4.4/3.1/3.7/4.3/3.2/3.1/3.1 | –/9.4/10.3/10.1/7.9/7.6/7.7 | 7.4/7.3/15.0/13.2/9.7/9.1/8.7 | –/7.6/9.6/8.2/7.0/6.3/6.1 | 8.1/6.8/7.9/8.7/6.4/5.8/5.5 | 12.0/8.4/9.4/10.7/8.0/7.4/7.1 | 12.9/9.3/10.2/11.1/9.9/8.9/8.2 | 11.5/9.8/10.7/11.2/9.4/8.6/7.8 |
| Kräutersammler | 5.5/4.3/4.9/5.7/3.9/4.0/3.7 | 5.2/3.8/5.6/5.1/4.2/3.9/3.3 | 7.0/5.1/4.9/6.9/5.6/5.3/4.9 | 4.4/4.3/4.3/4.4/3.5/3.2/3.0 | 14.0/10.0/10.7/13.4/9.1/8.5/8.3 | –/7.7/8.1/8.3/6.0/5.6/5.2 | 5.6/5.2/9.6/8.5/6.1/5.9/5.7 | –/6.8/8.4/7.9/5.8/5.9/5.7 | 8.2/6.4/7.9/8.2/5.6/5.5/5.1 | 10.7/7.8/8.2/9.7/6.7/6.3/5.9 | 10.3/8.6/9.1/10.5/7.1/6.6/6.1 | 11.5/9.6/10.3/11.5/7.8/7.2/6.9 |
| Schmiedelehrling | 4.1/3.0/3.6/4.1/2.8/2.7/2.8 | 3.2/2.5/4.3/3.3/2.7/2.8/2.7 | 5.1/3.7/3.7/5.2/3.9/4.0/3.7 | 2.9/3.1/3.0/2.9/2.8/2.8/2.8 | 3.2/2.6/3.2/3.1/2.8/2.8/2.7 | –/5.7/6.1/6.1/5.2/5.2/5.1 | 5.7/5.4/10.2/8.8/6.2/6.0/6.0 | –/6.2/7.9/6.9/5.5/5.1/4.7 | 6.1/4.6/6.0/6.0/4.4/4.2/4.0 | 8.1/5.7/6.1/7.0/5.3/4.7/4.5 | 8.1/6.3/6.8/7.6/5.5/5.2/4.7 | 8.4/7.1/7.7/8.4/6.3/6.0/5.3 |
| Herumtreiber | 4.4/3.1/3.7/4.1/2.9/2.8/2.8 | 3.8/2.8/4.5/3.8/2.7/2.7/2.8 | 5.3/3.9/3.9/5.2/4.1/3.9/4.0 | 3.3/3.2/3.2/3.2/2.8/2.7/2.8 | 10.0/7.7/8.2/10.1/7.1/6.8/6.6 | –/6.0/6.5/6.6/5.2/5.1/5.1 | 4.3/4.1/8.0/6.7/4.8/4.5/4.2 | –/5.3/6.9/5.6/5.4/5.1/4.5 | 6.5/5.2/6.5/6.3/4.4/4.4/4.2 | 8.5/6.0/6.5/7.3/5.4/5.2/4.9 | 8.6/6.6/7.4/7.9/5.8/5.5/5.1 | 9.2/7.6/8.2/9.3/6.5/6.1/6.0 |
| Wanderer | 3.6/2.8/3.4/3.7/2.8/2.8/2.7 | 2.8/2.4/4.0/2.8/2.7/2.9/2.6 | 4.6/3.4/3.4/4.6/3.9/3.8/3.2 | 2.9/2.8/2.8/2.8/2.9/2.7/2.6 | 4.2/3.3/4.0/4.2/3.6/3.2/3.0 | –/5.6/5.8/5.8/5.3/5.1/5.0 | 5.6/5.1/9.8/8.1/6.1/6.0/5.7 | –/5.6/7.4/6.5/5.2/4.8/4.6 | 5.8/4.6/6.1/5.6/4.3/4.1/3.7 | 7.5/5.2/5.7/6.5/4.9/4.5/4.3 | 7.5/5.9/6.3/7.4/5.2/4.8/4.8 | 8.0/6.6/7.1/8.2/5.9/5.5/5.0 |

## Dominanz: beste feste Politik je Zelle (S, N, W), mehr als 3 Punkte vorn; Ziel: keine in mehr als einem Viertel

- Nachlegen 15 %: {'S': 29, 'N': 0, 'W': 0, '=': 67} von 96 Zellen → NICHT erfüllt
- Nachlegen 20 %: {'S': 21, 'N': 3, 'W': 0, '=': 72} von 96 Zellen → erfüllt
- Nachlegen 25 %: {'S': 15, 'N': 5, 'W': 0, '=': 76} von 96 Zellen → erfüllt

## Prüfpunkt DESIGN-GLUT.md 10, Stufe 0

1. Krogg (Stufe gleich, S): kleinste 60 (Kräutersammler) → erfüllt
3. Runden (S gegen heute, auffällige Zellen mit 2000 Kämpfen nachgemessen): 1 Zellen länger: Klosterschüler/Goblin-Späher 4.13 statt 4.03

## Wirkung der Lesestufe (S, Sieg % / Leben am Ende %, Stufe 0/1/2/3 erzwungen, auch bei Bossen)

## Lesestufe

| Herkunft | Goblin-Späher 2 | Wolf+Goblin-Späher 2 | Riesenspinne 4 | Krogg 4 | Grimmzahn 5 | Grak 6 |
|---|---|---|---|---|---|---|
| Wachsoldat | 100·99 / 100·99 / 100·99 / 100·99 | 100·92 / 100·92 / 100·92 / 100·93 | 100·86 / 100·86 / 100·86 / 100·86 | 100·77 / 100·77 / 100·78 / 100·79 | 100·85 / 100·85 / 100·85 / 100·87 | 100·83 / 100·84 / 100·83 / 100·84 |
| Jägerkind | 100·86 / 100·86 / 100·87 / 100·86 | 89·46 / 88·51 / 88·50 / 90·49 | 100·85 / 100·84 / 100·86 / 100·85 | 90·48 / 90·48 / 92·45 / 92·50 | 97·54 / 95·57 / 95·56 / 96·56 | 98·62 / 98·63 / 99·62 / 99·61 |
| Zauberlehrling | 100·81 / 100·81 / 100·81 / 100·82 | 94·48 / 91·51 / 90·49 / 93·50 | 100·88 / 100·87 / 100·88 / 100·87 | 81·42 / 82·41 / 83·42 / 83·42 | 96·58 / 92·58 / 94·57 / 96·60 | 96·55 / 94·54 / 94·57 / 96·57 |
| Klosterschüler | 100·77 / 100·77 / 100·75 / 100·75 | 100·67 / 100·68 / 100·67 / 100·67 | 100·66 / 100·65 / 100·65 / 100·65 | 100·62 / 100·63 / 100·63 / 100·63 | 100·63 / 100·63 / 100·63 / 100·64 | 100·62 / 100·63 / 100·63 / 100·63 |
| Kräutersammler | 99·65 / 99·65 / 99·67 / 99·64 | 43·31 / 51·31 / 42·27 / 40·30 | 83·40 / 82·40 / 88·38 / 82·42 | 52·29 / 59·32 / 58·31 / 60·32 | 67·32 / 67·32 / 65·31 / 73·35 | 79·39 / 82·37 / 79·36 / 88·41 |
| Schmiedelehrling | 100·83 / 100·83 / 100·82 / 100·82 | 89·49 / 87·48 / 88·47 / 91·45 | 99·62 / 98·64 / 99·62 / 99·60 | 87·41 / 92·45 / 89·42 / 90·45 | 92·51 / 92·50 / 96·49 / 97·50 | 97·54 / 97·53 / 99·54 / 97·55 |
| Herumtreiber | 100·81 / 100·80 / 100·80 / 100·79 | 82·42 / 87·45 / 82·45 / 85·43 | 98·58 / 98·59 / 99·60 / 98·57 | 79·41 / 88·41 / 86·41 / 88·43 | 91·47 / 90·46 / 89·47 / 94·46 | 96·51 / 95·52 / 97·51 / 96·51 |
| Wanderer | 100·85 / 100·84 / 100·83 / 100·84 | 92·51 / 90·50 / 91·50 / 92·51 | 100·68 / 100·65 / 100·68 / 99·68 | 90·49 / 92·52 / 94·51 / 90·47 | 94·56 / 97·55 / 95·57 / 98·57 | 98·61 / 98·60 / 98·59 / 99·61 |

## S: je Kampf Gegenschlag · Wachschuss · Wehr · verfallen · Funke · getäuscht / Züge

## Zähler

| Herkunft | Rudel 1 | Kobold 1 | Zombie 2 | Goblin-Späher 2 | Skelett 2 | Wolf+Goblin-Späher 2 | Riesenfledermaus 3 | Kobold+Goblin-Schamane 3 | Riesenspinne 4 | Krogg 4 | Grimmzahn 5 | Grak 6 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Wachsoldat | 3.3·0.0·0.6·0.2·0.0·0.0/2.9 | 1.6·0.0·0.1·1.6·0.0·0.0/2.6 | 2.5·0.0·0.4·2.7·0.0·0.0/3.7 | 0.0·0.0·0.9·2.0·0.0·0.6/2.9 | 2.4·0.0·0.6·2.6·0.0·0.0/3.6 | 0.9·0.0·3.8·4.3·0.0·1.4/6.0 | 5.0·0.0·0.0·4.6·0.0·0.0/5.6 | 1.3·0.0·0.3·8.9·0.0·0.0/6.3 | 2.6·0.0·1.6·4.1·0.3·0.0/4.9 | 3.6·0.0·1.1·4.9·0.5·0.0/5.7 | 5.2·0.0·4.9·0.7·0.4·1.7/6.5 | 3.2·0.0·3.2·6.7·0.5·1.9/7.3 |
| Jägerkind | 0.0·1.6·2.4·0.5·0.0·0.0/3.3 | 0.0·0.5·0.3·2.7·0.0·0.0/2.7 | 0.0·2.2·0.5·1.0·0.0·0.0/3.4 | 0.0·0.0·0.6·2.8·0.0·0.5/2.7 | 0.0·0.9·6.4·7.2·0.0·0.0/8.2 | 0.0·0.5·3.1·5.3·0.0·1.3/5.4 | 0.0·2.8·0.0·2.4·0.0·0.0/3.4 | 0.0·0.6·1.7·5.3·0.0·0.0/4.7 | 0.0·0.0·4.5·4.3·0.5·0.0/5.5 | 0.0·0.5·3.5·6.7·0.8·0.0/6.1 | 0.0·1.0·9.5·1.4·0.7·1.8/6.9 | 0.0·0.5·5.9·7.0·0.7·1.9/7.4 |
| Zauberlehrling | 0.0·1.7·2.7·0.6·0.0·0.0/3.5 | 0.0·0.8·1.2·4.0·0.0·0.0/4.0 | 0.0·2.2·0.4·1.0·0.0·0.0/3.4 | 0.0·0.0·1.4·4.6·0.0·1.0/4.0 | 0.0·0.8·3.5·4.3·0.0·0.0/5.3 | 0.0·0.5·4.0·6.1·0.0·1.6/6.3 | 1.6·4.6·0.0·5.7·0.0·0.0/6.7 | 0.0·0.5·1.9·17.3·0.0·0.0/10.9 | 0.0·0.0·4.3·4.1·0.5·0.0/5.3 | 0.2·0.7·4.3·8.3·0.9·0.0/7.4 | 0.7·1.0·11.6·1.6·0.8·2.4/8.6 | 0.6·0.5·7.4·9.1·0.7·2.5/9.4 |
| Klosterschüler | 5.7·0.0·1.0·0.3·0.0·0.0/4.3 | 2.0·0.0·0.2·2.0·0.0·0.0/3.0 | 3.0·0.0·0.7·3.4·0.0·0.0/4.4 | 0.0·0.0·1.5·3.8·0.0·0.9/4.1 | 1.9·0.0·0.4·2.1·0.0·0.0/3.1 | 1.6·0.0·6.0·8.1·0.0·2.5/9.3 | 6.8·0.0·0.0·6.3·0.0·0.0/7.3 | 1.5·0.0·0.6·11.2·0.0·0.0/7.6 | 4.2·0.0·2.0·6.5·0.8·0.0/6.8 | 5.7·0.0·1.7·8.1·0.9·0.0/8.4 | 8.2·0.0·7.1·1.0·0.9·2.6/9.3 | 4.5·0.0·4.5·9.6·0.9·2.6/9.8 |
| Kräutersammler | 5.8·0.0·1.1·0.3·0.0·0.0/4.3 | 2.8·0.0·0.3·2.8·0.0·0.0/3.8 | 3.5·0.0·0.8·4.1·0.0·0.0/5.1 | 0.0·0.0·1.3·4.4·0.0·1.0/4.4 | 7.3·0.0·1.6·8.2·0.0·0.0/9.2 | 1.7·0.0·4.4·4.8·0.0·1.9/6.7 | 4.6·0.0·0.0·4.2·0.0·0.0/5.2 | 1.7·0.0·0.9·9.2·0.0·0.0/6.8 | 4.0·0.0·1.8·6.2·0.8·0.0/6.5 | 4.9·0.0·1.7·7.0·1.0·0.0/7.3 | 7.6·0.0·6.7·0.9·1.0·2.3/8.4 | 4.5·0.0·4.3·9.4·0.9·2.6/9.5 |
| Schmiedelehrling | 3.5·0.0·0.7·0.1·0.0·0.0/3.0 | 1.6·0.0·0.1·1.6·0.0·0.0/2.5 | 2.5·0.0·0.5·2.7·0.0·0.0/3.7 | 0.0·0.0·1.0·2.3·0.0·0.7/3.1 | 1.5·0.0·0.3·1.6·0.0·0.0/2.6 | 0.9·0.0·3.7·4.0·0.0·1.5/5.7 | 4.8·0.0·0.0·4.5·0.0·0.0/5.5 | 1.3·0.0·0.4·8.8·0.0·0.0/6.2 | 2.4·0.0·1.5·4.0·0.5·0.0/4.6 | 3.6·0.0·1.1·5.1·0.8·0.0/5.6 | 5.2·0.0·4.8·0.7·0.7·1.7/6.3 | 3.2·0.0·3.2·6.7·0.7·1.9/7.2 |
| Herumtreiber | 3.8·0.0·0.7·0.1·0.0·0.0/3.2 | 1.8·0.0·0.2·1.8·0.0·0.0/2.8 | 2.6·0.0·0.6·2.9·0.0·0.0/3.9 | 0.0·0.0·0.9·3.5·0.0·0.6/3.2 | 5.8·0.0·1.2·6.7·0.0·0.0/7.7 | 1.2·0.0·3.5·5.3·0.0·1.5/5.9 | 3.5·0.0·0.0·3.1·0.0·0.0/4.1 | 1.3·0.0·0.5·6.7·0.0·0.0/5.3 | 2.9·0.0·1.6·4.6·0.6·0.0/5.2 | 3.9·0.0·1.2·5.5·0.8·0.0/5.9 | 5.7·0.0·5.1·0.7·0.8·1.7/6.7 | 3.5·0.0·3.4·7.3·0.8·2.1/7.7 |
| Wanderer | 3.1·0.0·0.6·0.2·0.0·0.0/2.8 | 1.5·0.0·0.1·1.4·0.0·0.0/2.4 | 2.2·0.0·0.5·2.4·0.0·0.0/3.4 | 0.0·0.0·0.8·1.7·0.0·0.5/2.8 | 2.2·0.0·0.5·2.3·0.0·0.0/3.3 | 0.8·0.0·3.7·3.8·0.0·1.4/5.6 | 4.6·0.0·0.0·4.1·0.0·0.0/5.1 | 1.2·0.0·0.2·7.7·0.0·0.0/5.6 | 2.3·0.0·1.5·3.9·0.4·0.0/4.6 | 3.2·0.0·1.1·4.6·0.8·0.0/5.2 | 4.7·0.0·4.5·0.7·0.7·1.7/5.9 | 2.8·0.0·3.0·6.1·0.6·1.7/6.6 |


## Ausgabe Unterstufe 1

Unterstufe 1, je Zelle 400 Kämpfe, Täuschen 30 %.

## Lesestufe je Gegner (Formel)

| Herkunft | Rudel 1 | Kobold 1 | Zombie 2 | Goblin-Späher 2 | Skelett 2 | Wolf+Goblin-Späher 2 | Riesenfledermaus 3 | Kobold+Goblin-Schamane 3 | Riesenspinne 4 | Krogg 4 | Grimmzahn 5 | Grak 6 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Wachsoldat | 2 | 2 | 2 | 2 | 2 | 2/2 | 2 | 2/2 | 2 | 1 | 1 | 1 |
| Jägerkind | 3 | 3 | 3 | 3 | 3 | 3/3 | 3 | 3/3 | 3 | 2 | 2 | 2 |
| Zauberlehrling | 2 | 2 | 1 | 2 | 1 | 2/2 | 2 | 2/2 | 2 | 1 | 1 | 1 |
| Klosterschüler | 2 | 2 | 1 | 2 | 1 | 2/2 | 2 | 2/2 | 2 | 1 | 1 | 1 |
| Kräutersammler | 3 | 3 | 3 | 3 | 3 | 3/3 | 3 | 3/3 | 3 | 2 | 2 | 2 |
| Schmiedelehrling | 2 | 2 | 1 | 2 | 1 | 2/2 | 2 | 2/2 | 2 | 1 | 1 | 1 |
| Herumtreiber | 3 | 3 | 2 | 3 | 2 | 3/3 | 3 | 3/3 | 3 | 2 | 2 | 1 |
| Wanderer | 2 | 2 | 2 | 2 | 2 | 2/2 | 2 | 2/2 | 2 | 1 | 1 | 1 |

Spalten: heute / S / W / Wehr / N15 / N20 / N25

## Sieg %

| Herkunft | Rudel 1 | Kobold 1 | Zombie 2 | Goblin-Späher 2 | Skelett 2 | Wolf+Goblin-Späher 2 | Riesenfledermaus 3 | Kobold+Goblin-Schamane 3 | Riesenspinne 4 | Krogg 4 | Grimmzahn 5 | Grak 6 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Wachsoldat | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | –/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | –/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/99/98/100/97/98/100 | 100/100/100/100/99/99/100 | 100/100/100/100/99/100/100 |
| Jägerkind | 100/98/93/98/98/98/98 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 83/69/55/67/53/63/71 | –/58/37/64/62/59/60 | 100/98/59/94/90/91/94 | –/98/100/100/99/99/100 | 94/96/86/98/94/94/97 | 67/64/50/62/62/60/68 | 67/82/75/82/62/66/80 | 94/92/84/91/77/83/86 |
| Zauberlehrling | 100/100/99/100/98/99/99 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/100/98/100/99/99/99 | 100/98/98/98/98/98/97 | –/66/66/82/66/72/73 | 100/75/6/66/64/72/73 | –/86/90/100/95/97/98 | 100/99/98/100/97/99/100 | 54/54/42/52/44/52/57 | 68/71/76/74/59/70/73 | 88/75/77/80/68/78/85 |
| Klosterschüler | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | –/96/95/97/92/92/92 | 100/100/100/100/100/100/100 | –/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 98/99/100/99/96/97/99 | 100/100/100/100/99/100/100 |
| Kräutersammler | 86/78/62/76/70/70/72 | 100/100/100/100/100/100/100 | 100/100/100/100/99/100/100 | 99/83/84/94/88/90/90 | 12/2/1/8/4/4/8 | –/4/2/12/5/2/8 | 97/74/4/62/55/57/57 | –/82/68/90/90/93/92 | 57/34/31/50/31/44/49 | 21/18/10/21/16/22/26 | 16/24/16/33/16/24/26 | 55/45/29/58/29/43/48 |
| Schmiedelehrling | 99/100/97/97/96/96/96 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/98/99/100/99/99/99 | 100/100/100/100/98/99/99 | –/53/37/62/59/55/56 | 99/81/3/60/52/67/74 | –/95/92/99/97/96/99 | 91/90/80/84/75/80/85 | 61/66/48/56/56/58/59 | 64/66/60/71/49/56/64 | 89/82/76/88/70/77/81 |
| Herumtreiber | 96/96/94/95/93/94/95 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/98/99/99/99/99/99 | 67/37/29/53/34/41/52 | –/43/23/54/46/47/48 | 100/95/38/86/74/80/87 | –/98/94/100/96/98/98 | 88/76/76/82/69/76/78 | 54/54/45/53/38/50/58 | 55/62/56/69/45/58/61 | 83/83/68/83/62/68/80 |
| Wanderer | 99/98/98/98/97/96/96 | 100/100/100/100/100/100/100 | 100/100/100/100/100/100/100 | 100/100/100/100/99/99/100 | 100/99/98/98/95/96/98 | –/68/39/75/52/50/58 | 100/86/9/76/64/72/74 | –/96/94/100/98/99/98 | 93/88/88/90/81/85/86 | 70/65/56/61/56/67/75 | 69/78/67/81/62/68/79 | 92/85/81/90/75/82/86 |

## Runden bis Sieg

| Herkunft | Rudel 1 | Kobold 1 | Zombie 2 | Goblin-Späher 2 | Skelett 2 | Wolf+Goblin-Späher 2 | Riesenfledermaus 3 | Kobold+Goblin-Schamane 3 | Riesenspinne 4 | Krogg 4 | Grimmzahn 5 | Grak 6 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Wachsoldat | 4.2/2.9/3.7/4.2/3.0/3.0/3.0 | 3.3/2.6/4.3/3.3/2.8/2.7/2.8 | 5.4/4.2/4.1/5.4/4.2/4.2/4.0 | 3.4/3.6/3.4/3.4/2.9/2.8/2.9 | 5.5/4.2/4.8/5.7/4.3/4.1/3.9 | –/6.8/7.4/7.6/5.8/5.8/5.7 | 6.9/6.4/14.1/10.9/8.7/7.9/7.3 | –/6.8/8.6/7.2/6.0/5.9/5.3 | 6.9/5.6/6.9/7.1/5.3/4.7/4.5 | 9.4/6.7/7.3/8.5/6.3/6.0/5.6 | 10.1/7.6/8.2/9.0/6.9/6.7/6.2 | 9.8/8.4/8.9/9.8/7.4/6.6/6.6 |
| Jägerkind | 3.8/3.2/3.9/3.8/2.7/2.5/2.7 | 3.0/2.7/4.6/2.9/2.6/2.5/2.5 | 5.2/3.9/4.5/5.0/4.5/4.2/3.9 | 3.2/3.2/3.2/3.3/2.7/2.6/2.6 | 9.8/9.5/10.1/9.7/7.0/6.5/6.1 | –/5.8/6.4/6.6/4.7/4.7/4.7 | 4.1/3.8/7.3/5.8/4.4/4.1/3.8 | –/5.1/5.1/5.2/5.2/5.0/4.4 | 6.0/6.2/7.7/6.3/4.8/4.5/4.2 | 8.0/7.0/7.7/7.2/5.2/5.0/4.7 | 7.8/7.4/8.0/7.7/5.4/5.1/4.8 | 8.7/8.6/9.0/8.6/6.0/5.6/5.5 |
| Zauberlehrling | 3.9/3.4/3.4/3.9/2.7/2.9/2.8 | 4.3/4.0/4.9/4.2/3.7/3.8/3.8 | 5.0/3.7/3.6/5.0/4.2/4.0/3.9 | 4.5/4.5/4.5/4.5/3.9/3.9/3.9 | 6.6/5.9/5.9/6.6/5.0/4.7/4.3 | –/6.5/6.5/7.0/5.3/5.2/5.2 | 7.8/6.7/11.4/10.2/6.8/6.7/6.7 | –/12.2/12.0/12.6/10.3/9.5/9.2 | 5.6/5.6/6.8/5.5/4.6/4.4/4.1 | 9.4/8.2/8.9/8.5/6.4/5.9/5.8 | 10.1/9.3/9.2/9.5/6.7/6.6/6.2 | 10.8/10.2/10.1/10.6/7.2/6.8/6.7 |
| Klosterschüler | 5.6/4.4/5.1/5.6/4.5/4.0/3.8 | 4.4/3.1/4.8/4.4/3.1/3.0/2.9 | 7.0/5.2/5.2/7.3/5.9/5.5/4.8 | 4.9/5.2/5.3/5.0/4.1/3.6/3.5 | 5.0/3.7/4.4/4.9/3.8/3.6/3.3 | –/11.7/13.0/12.3/10.6/9.5/8.8 | 9.1/9.4/18.2/16.6/12.2/11.4/10.5 | –/9.8/12.2/10.3/8.5/8.1/7.5 | 10.4/8.6/10.3/10.8/8.6/7.8/7.2 | 14.9/10.8/11.7/13.5/10.5/9.8/8.9 | 16.9/12.1/13.0/14.6/12.2/11.3/10.7 | 14.4/12.7/13.2/14.2/11.9/11.3/9.8 |
| Kräutersammler | 5.9/4.1/4.7/5.8/4.0/3.9/3.9 | 5.1/3.8/5.5/5.0/4.2/3.8/3.4 | 8.5/6.1/6.1/8.5/6.7/6.1/5.9 | 5.5/4.9/5.0/5.1/4.3/3.9/3.7 | 16.0/11.7/12.8/15.8/10.1/9.8/8.8 | –/8.6/9.1/9.9/7.1/6.5/5.7 | 6.4/5.5/10.1/8.5/5.8/5.8/5.6 | –/7.5/9.1/9.0/6.0/5.9/5.7 | 9.3/7.2/8.5/9.3/6.0/5.8/5.3 | 12.0/9.1/8.7/11.0/7.3/7.0/6.3 | 11.3/9.4/9.5/11.0/7.1/6.9/6.3 | 12.4/10.4/11.6/12.9/8.2/7.7/7.1 |
| Schmiedelehrling | 4.2/2.8/3.6/4.0/2.8/2.8/2.8 | 3.1/2.6/4.2/3.2/2.7/2.8/2.8 | 5.3/4.0/4.0/5.5/4.3/4.1/4.0 | 3.4/3.6/3.4/3.6/2.9/2.9/2.9 | 3.9/2.9/3.5/3.9/2.8/2.9/2.9 | –/6.1/6.6/6.9/4.9/4.8/4.8 | 6.6/5.8/11.5/8.9/6.3/5.8/5.4 | –/6.8/8.3/7.3/5.9/5.7/5.3 | 6.6/5.2/6.8/6.6/4.6/4.4/4.2 | 8.7/6.3/6.6/7.6/5.5/5.4/5.1 | 8.4/6.8/7.3/8.3/5.6/5.3/5.0 | 9.5/7.9/8.3/9.5/6.3/6.1/5.7 |
| Herumtreiber | 4.2/3.1/3.9/4.2/3.1/2.8/2.7 | 3.7/2.7/4.5/3.8/2.7/2.8/2.8 | 6.0/4.4/4.5/6.1/4.9/4.4/4.0 | 4.0/3.9/4.0/4.0/3.0/2.8/2.7 | 11.7/8.5/9.4/11.2/7.7/7.5/6.7 | –/6.6/7.1/7.5/5.0/4.9/4.8 | 4.7/4.4/8.3/7.0/5.3/4.7/4.3 | –/5.7/7.2/6.2/5.5/5.5/5.2 | 7.2/5.7/6.9/7.1/5.2/4.6/4.4 | 9.4/6.8/7.1/8.4/5.9/5.7/5.3 | 8.8/7.2/7.8/9.0/6.0/5.7/5.5 | 10.1/8.4/9.1/9.9/6.8/6.3/6.1 |
| Wanderer | 3.7/3.0/3.5/3.7/2.8/2.8/2.7 | 2.8/2.4/4.0/2.9/2.8/2.7/2.5 | 5.2/3.8/3.9/5.3/4.0/4.1/4.0 | 3.3/3.1/3.0/3.1/2.9/2.8/2.9 | 5.0/3.7/4.4/4.9/4.0/3.6/3.4 | –/5.6/6.1/6.4/5.0/5.0/4.9 | 6.1/5.5/10.3/8.3/6.0/5.6/5.7 | –/6.5/8.0/7.1/5.6/5.2/5.0 | 6.2/4.9/6.3/6.1/4.4/4.3/4.2 | 8.0/5.7/6.0/7.2/5.3/5.1/4.6 | 7.9/6.5/7.0/7.8/5.7/5.0/4.8 | 8.8/7.2/7.9/8.9/6.0/5.8/5.5 |

## Dominanz: beste feste Politik je Zelle (S, N, W), mehr als 3 Punkte vorn; Ziel: keine in mehr als einem Viertel

- Nachlegen 15 %: {'S': 29, 'N': 8, 'W': 1, '=': 58} von 96 Zellen → NICHT erfüllt
- Nachlegen 20 %: {'S': 21, 'N': 9, 'W': 1, '=': 65} von 96 Zellen → erfüllt
- Nachlegen 25 %: {'S': 11, 'N': 19, 'W': 1, '=': 65} von 96 Zellen → erfüllt

## Prüfpunkt DESIGN-GLUT.md 10, Stufe 0

1. Krogg (Stufe gleich, S): kleinste 18 (Kräutersammler) → erfüllt
3. Runden (S gegen heute, auffällige Zellen mit 2000 Kämpfen nachgemessen): 3 Zellen länger: Jägerkind/Riesenspinne 6.30 statt 6.19; Klosterschüler/Goblin-Späher 5.16 statt 4.91; Klosterschüler/Riesenfledermaus 9.21 statt 9.05

## Wirkung der Lesestufe (S, Sieg % / Leben am Ende %, Stufe 0/1/2/3 erzwungen, auch bei Bossen)

## Lesestufe

| Herkunft | Goblin-Späher 2 | Wolf+Goblin-Späher 2 | Riesenspinne 4 | Krogg 4 | Grimmzahn 5 | Grak 6 |
|---|---|---|---|---|---|---|
| Wachsoldat | 100·95 / 100·95 / 100·95 / 100·95 | 100·78 / 100·78 / 100·79 / 100·80 | 100·74 / 100·73 / 100·74 / 100·73 | 98·60 / 99·61 / 99·60 / 99·63 | 100·72 / 100·71 / 100·72 / 100·76 | 100·72 / 100·72 / 100·70 / 100·72 |
| Jägerkind | 100·76 / 100·76 / 99·76 / 99·78 | 52·35 / 53·37 / 52·36 / 55·35 | 96·76 / 96·76 / 98·77 / 96·75 | 65·37 / 69·37 / 62·37 / 66·36 | 80·40 / 79·39 / 79·44 / 78·45 | 91·50 / 93·49 / 92·49 / 92·47 |
| Zauberlehrling | 100·70 / 100·68 / 99·69 / 99·67 | 67·37 / 62·37 / 62·38 / 66·38 | 99·82 / 98·83 / 99·82 / 98·83 | 49·35 / 52·35 / 53·33 / 52·35 | 70·44 / 72·45 / 72·44 / 71·44 | 73·45 / 80·46 / 76·45 / 78·45 |
| Klosterschüler | 100·71 / 100·72 / 100·72 / 100·72 | 94·71 / 94·71 / 96·70 / 96·71 | 100·66 / 100·65 / 100·65 / 100·67 | 100·66 / 100·66 / 100·65 / 100·65 | 99·62 / 100·61 / 100·61 / 100·63 | 100·62 / 100·62 / 100·63 / 100·63 |
| Kräutersammler | 83·48 / 85·49 / 84·50 / 87·48 | 6·21 / 6·21 / 6·21 / 8·19 | 38·31 / 40·31 / 39·27 / 42·28 | 14·28 / 20·29 / 15·26 / 20·24 | 26·24 / 19·22 / 18·24 / 29·28 | 44·28 / 43·29 / 44·28 / 46·28 |
| Schmiedelehrling | 99·71 / 98·73 / 98·74 / 99·69 | 55·36 / 55·35 / 54·34 / 57·36 | 84·46 / 85·46 / 89·45 / 85·46 | 53·33 / 56·34 / 60·35 / 63·33 | 69·37 / 76·37 / 70·35 / 76·36 | 81·39 / 84·42 / 83·41 / 86·44 |
| Herumtreiber | 98·64 / 96·63 / 97·63 / 96·64 | 39·32 / 39·35 / 39·31 / 44·30 | 82·42 / 80·40 / 84·41 / 80·40 | 48·29 / 47·31 / 53·32 / 50·32 | 65·34 / 62·32 / 62·33 / 71·35 | 78·37 / 79·39 / 76·41 / 81·40 |
| Wanderer | 99·75 / 100·75 / 100·77 / 99·75 | 60·37 / 68·39 / 66·40 / 70·38 | 90·52 / 92·51 / 89·53 / 94·52 | 64·36 / 72·38 / 71·38 / 65·38 | 78·44 / 79·42 / 78·40 / 84·43 | 89·46 / 88·46 / 88·47 / 91·49 |

## S: je Kampf Gegenschlag · Wachschuss · Wehr · verfallen · Funke · getäuscht / Züge

## Zähler

| Herkunft | Rudel 1 | Kobold 1 | Zombie 2 | Goblin-Späher 2 | Skelett 2 | Wolf+Goblin-Späher 2 | Riesenfledermaus 3 | Kobold+Goblin-Schamane 3 | Riesenspinne 4 | Krogg 4 | Grimmzahn 5 | Grak 6 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Wachsoldat | 3.3·0.0·0.6·0.2·0.0·0.0/2.9 | 1.6·0.0·0.1·1.6·0.0·0.0/2.6 | 2.9·0.0·0.6·3.2·0.0·0.0/4.2 | 0.0·0.0·1.2·2.9·0.0·0.8/3.6 | 2.8·0.0·0.6·3.2·0.0·0.0/4.2 | 1.1·0.0·4.3·5.1·0.0·1.7/6.8 | 5.8·0.0·0.0·5.4·0.0·0.0/6.4 | 1.4·0.0·0.5·9.8·0.0·0.0/6.8 | 3.1·0.0·1.8·4.6·0.0·0.0/5.6 | 4.4·0.0·1.4·5.5·0.0·0.0/6.7 | 6.6·0.0·5.7·0.7·0.5·2.0/7.6 | 3.8·0.0·3.7·7.8·0.5·2.2/8.4 |
| Jägerkind | 0.0·1.6·2.3·0.5·0.0·0.0/3.2 | 0.0·0.5·0.3·2.7·0.0·0.0/2.7 | 0.0·2.5·0.6·1.0·0.0·0.0/3.9 | 0.0·0.0·0.9·3.6·0.0·0.6/3.2 | 0.0·0.8·7.6·8.1·0.0·0.0/9.1 | 0.0·0.5·3.2·4.7·0.0·1.4/5.2 | 0.0·3.2·0.0·2.8·0.0·0.0/3.8 | 0.0·0.5·1.8·5.9·0.0·0.0/5.1 | 0.0·0.0·5.2·4.5·0.0·0.0/6.2 | 0.0·0.6·3.9·6.3·0.0·0.0/6.5 | 0.0·1.0·10.7·1.5·0.9·1.9/7.4 | 0.0·0.5·7.3·8.4·0.8·2.4/8.7 |
| Zauberlehrling | 0.0·1.7·2.6·0.6·0.0·0.0/3.4 | 0.0·0.8·1.2·4.0·0.0·0.0/4.0 | 0.0·2.4·0.5·1.0·0.0·0.0/3.7 | 0.0·0.0·1.5·5.4·0.0·1.0/4.5 | 0.0·0.8·4.1·4.9·0.0·0.0/5.9 | 0.0·0.4·4.1·5.8·0.0·1.7/6.1 | 2.0·4.8·0.0·6.2·0.0·0.0/7.2 | 0.0·0.5·2.2·19.8·0.0·0.0/12.3 | 0.0·0.0·4.6·4.0·0.0·0.0/5.6 | 0.2·0.6·4.3·7.1·0.0·0.0/7.1 | 1.2·1.0·13.1·1.8·0.9·2.6/9.5 | 1.0·0.5·8.4·10.5·0.9·2.9/10.6 |
| Klosterschüler | 5.8·0.0·1.0·0.3·0.0·0.0/4.4 | 2.1·0.0·0.2·2.1·0.0·0.0/3.1 | 3.6·0.0·0.9·4.2·0.0·0.0/5.2 | 0.0·0.0·1.9·5.4·0.0·1.2/5.2 | 2.5·0.0·0.5·2.7·0.0·0.0/3.7 | 2.2·0.0·7.9·9.8·0.0·3.1/11.4 | 8.9·0.0·0.0·8.4·0.0·0.0/9.4 | 1.8·0.0·0.9·14.9·0.0·0.0/9.8 | 5.8·0.0·2.2·7.6·0.0·0.0/8.6 | 7.4·0.0·2.4·9.6·0.0·0.0/10.8 | 10.6·0.0·9.8·1.4·1.0·3.5/12.1 | 6.0·0.0·5.9·12.6·1.0·3.6/12.7 |
| Kräutersammler | 5.6·0.0·0.9·0.2·0.0·0.0/4.2 | 2.7·0.0·0.4·2.8·0.0·0.0/3.8 | 4.5·0.0·1.0·5.1·0.0·0.0/6.1 | 0.0·0.0·1.7·5.5·0.0·1.3/5.1 | 6.1·0.0·1.4·6.5·0.0·0.0/7.5 | 1.7·0.0·4.0·2.2·0.0·1.3/4.7 | 5.2·0.0·0.0·4.7·0.0·0.0/5.7 | 2.2·0.0·1.4·9.9·0.0·0.0/7.7 | 4.4·0.0·1.8·5.5·0.0·0.0/6.5 | 4.5·0.0·1.6·5.2·0.0·0.0/6.5 | 7.3·0.0·6.4·1.0·1.0·2.3/7.8 | 4.7·0.0·4.6·9.6·1.0·2.6/9.7 |
| Schmiedelehrling | 3.3·0.0·0.5·0.1·0.0·0.0/2.8 | 1.6·0.0·0.1·1.6·0.0·0.0/2.6 | 2.8·0.0·0.5·3.0·0.0·0.0/4.0 | 0.0·0.0·1.2·3.0·0.0·0.8/3.6 | 1.7·0.0·0.4·1.9·0.0·0.0/2.9 | 1.1·0.0·3.9·3.5·0.0·1.4/5.4 | 5.5·0.0·0.0·5.0·0.0·0.0/6.0 | 1.4·0.0·0.6·9.8·0.0·0.0/6.9 | 2.9·0.0·1.7·4.3·0.0·0.0/5.3 | 3.9·0.0·1.2·4.6·0.0·0.0/5.8 | 6.0·0.0·5.1·0.8·0.9·1.8/6.7 | 3.6·0.0·3.6·7.7·0.9·2.2/7.9 |
| Herumtreiber | 3.7·0.0·0.7·0.2·0.0·0.0/3.1 | 1.7·0.0·0.2·1.7·0.0·0.0/2.7 | 3.1·0.0·0.6·3.4·0.0·0.0/4.4 | 0.0·0.0·1.2·4.6·0.0·0.9/3.9 | 6.0·0.0·1.2·6.5·0.0·0.0/7.5 | 1.4·0.0·3.7·4.6·0.0·1.5/5.6 | 3.9·0.0·0.0·3.5·0.0·0.0/4.5 | 1.5·0.0·0.6·7.4·0.0·0.0/5.7 | 3.5·0.0·1.7·4.8·0.0·0.0/5.8 | 4.1·0.0·1.4·4.8·0.0·0.0/6.0 | 6.3·0.0·5.7·0.8·0.9·2.0/7.1 | 3.8·0.0·3.8·8.1·0.9·2.3/8.3 |
| Wanderer | 3.5·0.0·0.6·0.1·0.0·0.0/3.0 | 1.5·0.0·0.1·1.4·0.0·0.0/2.4 | 2.6·0.0·0.5·2.8·0.0·0.0/3.8 | 0.0·0.0·1.0·2.3·0.0·0.7/3.1 | 2.5·0.0·0.6·2.7·0.0·0.0/3.7 | 0.9·0.0·3.7·3.4·0.0·1.3/5.3 | 5.1·0.0·0.0·4.6·0.0·0.0/5.6 | 1.3·0.0·0.3·9.4·0.0·0.0/6.5 | 2.8·0.0·1.6·4.0·0.0·0.0/5.0 | 3.6·0.0·1.2·4.2·0.0·0.0/5.4 | 5.4·0.0·5.1·0.7·0.8·1.8/6.4 | 3.3·0.0·3.2·6.9·0.8·2.0/7.2 |

