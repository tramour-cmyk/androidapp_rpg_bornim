# Gegenprobe Lagen: Umhang an die Lage darunter gebunden (Emil, 13.12., 11:20)

**Ergebnis:** An der Zwergin kräftig entfernt der Weg das Problem nicht. Geht der Umhang in der Bewegung mit dem Kettenhemd mit, fällt das Paar Kettenhemd gegen Umhang um ein Fünftel bis ein Viertel, die Summe aller Durchstiche ändert sich mit Bauerntracht um +0,5 bis −4 % (ohne Bauerntracht fällt sie um 11 bis 22 %). Die Lage allein (ohne Mitgehen) bringt nichts. Belegt ist das an einer Figur und einer Statur; widerlegt für alle Figuren ist die Vermutung damit nicht, ein Entferner ist sie nach diesen Zahlen aber nicht.

**Zur Frage des Chefs (10:57):** Der Einwand trifft. Gemessen ist nur der Fall mit Kettenhemd. Das Werkzeug selbst ist kein Sonderweg: Es bindet den Umhang an die Fläche, die man ihm als „darunter“ gibt (gemessen: nur Kettenhemd; Kettenhemd samt Ärmeln und Hose der Bauerntracht). Der allgemeine Weg hat aber genau den Preis, den der Chef nennt: Form und Bewegung des Umhangs hängen davon ab, was der Held darunter trägt, also ein Umhang je Oberteil, Volk, Statur und Geschlecht, vorgerechnet oder beim Anlegen gerechnet. Für höchstens 4 % an der Figur, wie sie im Spiel steht, lohnt das nicht.

## Wie geprüft wurde

Kein Neubau. Die Probe (skripte/umhang_aussen.py) nimmt die fertigen Dateien der Stände alt1 (alter Weg) und fe1 (Doras Bindung), beide gebaut mit OPENBLAS_CORETYPE=Haswell und OPENBLAS_NUM_THREADS=1, und ersetzt nur die Datei des Umhangs. Kontrolle: Umhang nur geladen und wieder geschrieben ergibt genau die Ausgangszahlen (6638 und 7429). Figur: Zwergin kräftig als Wanderin (Bauerntracht, Kapuze, Kettenhemd, Umhang, Rückenschild). Zahl: Ecken, die durch ein anderes Stück stechen, Summe über 43 Bewegungen.
- **Lage:** Jede Ecke des Umhangs nahe am Kettenhemd behält ihren Abstand zu ihm (wie am Menschen in Normalstatur), neu gerechnet für Statur und Volk. Ecken ohne Lage darunter (Saum) bleiben wie heute.
- **Mindestabstand:** dazu wenigstens 1 cm, wo der Umhang anliegt.
- **Mitgehen:** dazu hängt der Umhang nahe am Kettenhemd an denselben Knochen wie dieses.
- Am alten Weg kommt nur die Statur aus dem Kettenhemd, das Volk weiter über die Knochen.

## Zahlen

Mit Bauerntracht, wie im Spiel (Summe / Kettenhemd gegen Umhang / Hemd, Hose, Schuhe gegen Umhang):

| Fassung | alter Weg | Doras Bindung |
|---|---|---|
| wie heute | 6638 / 1558 / 361 | 7429 / 1666 / 501 |
| Lage | 6613 / 1485 / 375 | 7525 / 1793 / 494 |
| Lage, Mindestabstand | 7124 / 1707 / 407 | 7379 / 1590 / 424 |
| Lage, Mitgehen | 6531 / 1247 / 439 | 7288 / 1355 / 631 |
| Lage, Mindestabstand, Mitgehen | 6673 / 1198 / 359 | 7129 / 1258 / 523 |
| Fläche = Kettenhemd und Bauerntracht, Lage | 6693 / 1427 / 507 | nicht gebaut |
| dasselbe mit Mitgehen | 6727 / 1415 / 445 | nicht gebaut |

Ohne Bauerntracht (unter dem Umhang liegt nur das Kettenhemd; Summe / Kettenhemd gegen Umhang):

| Fassung | alter Weg | Doras Bindung |
|---|---|---|
| wie heute | 3921 / 2252 | 3694 / 2429 |
| Lage | 3833 / 2114 | 3759 / 2341 |
| Lage, Mindestabstand | 4248 / 2260 | 3604 / 2163 |
| Lage, Mitgehen | 3285 / 1479 | 2901 / 1531 |
| Lage, Mindestabstand, Mitgehen | 3504 / 1451 | 2874 / 1440 |

Lesart: Mit Mitgehen fällt das Zielpaar mit Bauerntracht um 19 bis 24 %, ohne sie um 34 bis 41 %. Rund 1200 bis 1500 bleiben in jedem Fall. Ein Teil des Gewinns geht mit Bauerntracht an anderer Stelle verloren (Hemd, Hose, Schuhe gegen Umhang steigen bei Doras Bindung von 501 auf 631). Offen: Die volle Fläche darunter ist am alten Weg schlechter als das Kettenhemd allein; warum, ist nicht untersucht. Für Doras Bindung ließ sie sich so nicht bauen (die Ärmel haben in der Datei des Menschen 5814, in der der Zwergin 6030 Ecken).

**Berichtigung:** Die erste Fassung dieser Probe (Commit d09862f) ließ auch den Saum des Umhangs am Rand des Kettenhemds hängen. Er rutschte dabei bis 8,5 cm tiefer, Hose und Schuhe stachen durch (Summe bei Doras Bindung bis 8347). Ein Prüfer fand das; die Tabellen oben sind die nachgebesserte Probe. Die alten Protokolle liegen unter _u, _um, _uw, _umw, _h, _hw, die neuen tragen eine 2.

## Loch-Maß (neu in passform_mess.gd, Schalter --loch=)

Es schützt davor, dass Ausblenden die Zahl schönt. Es zählt Ecken der Stücke, die man ausblenden will, über denen in einer Bewegung keine andere Lage mehr liegt (bis 8 cm): Dort stünde ein Loch. Gemessen an der Bauerntracht der Zwergin kräftig. „Ruhelage“ ist die Bauhaltung mit abgespreizten Armen, nicht das Stehen.

| | alter Weg | Doras Bindung |
|---|---|---|
| Ecken der Bauerntracht (die Stände sind getrennte Bauten) | 8910 | 9048 |
| davon im Stehen von keiner Lage gedeckt, also sichtbar | 7005 | 6920 |
| in der Ruhelage gedeckt (Maske aus der Ruhelage) | 1477 | 1536 |
| davon im Stehen ohne Decke (Loch) | 159 | 125 |
| Löcher dieser Maske, Summe über 43 Bewegungen | 8231 | 7230 |
| Durchstiche, die diese Maske wegnimmt (gleiche Zählung) | 4003 | 4147 |
| Ecken der Maske, die in keiner Bewegung ein Loch sind | 518 | 661 |
| Anteil der Durchstiche, den diese sichere Maske noch nimmt | 37 % | 37 % |

Also: Die ganze Bauerntracht auszublenden geht nicht (gut drei Viertel sind sichtbar). Eine Maske aus der Ruhelage öffnet 1,7- bis 2,1-mal so viele Löcher, wie sie Durchstiche nimmt. Eine Maske, die nur nimmt, was in allen 43 Bewegungen gedeckt bleibt, hat 35 bis 43 % der Ecken der Ruhemaske und nimmt 37 % ihrer Durchstiche (hier je Bild gezählt, 4947 von 13510 und 5117 von 13952, nicht je Bewegung der größte Wert; geprüft sind 4 Bilder je Bewegung). Grenzen des Maßes: Es zählt Ecken, keine Fläche, und unabhängig vom Blick; ob man ein Loch sieht, hängt davon ab, was darunter gezeichnet wird. Die 4003 und 4147 zählen tiefer (bis 10 cm) als die Summe oben und sind kein Teil von ihr.

## Bild

tafel_umhang_am_kettenhemd.jpg: Zwergin kräftig in der Bewegung „Stehen“ (ein Bild daraus) von der Seite; oben alter Weg, unten Doras Bindung; links wie heute, rechts „Lage, Mitgehen“. Rechts tritt der Ärmel des Kettenhemds weiter aus dem Umhang, und die Kante des Umhangs an der Brust franst aus. Der Hemdärmel sticht unverändert durch. Besser sieht es nicht aus.

Geprüft an: selbst angesehen, dazu vier Bilder von hinten (nicht angehängt; rechts ragt der Arm weiter aus dem Umhang, der Saum ist wie heute). Messbild im Prüflicht, keine Vorlage zu Signatur oder Düsternis.

## Urteil und Rat (Meinung, wo nicht anders gesagt)

Gemessen: Vier Arten, Kleid im Bau an etwas zu binden (Haut; Haut mit Streckung; Lage darunter; Lage darunter mit Mitgehen), haben die Summe an der Zwergin kräftig, wie sie im Spiel steht, nicht um mehr als 4 % gesenkt. Vermutung zum Grund, nicht gemessen: Ein weites Stück über einem engen kann im Bau nicht für 43 Bewegungen zugleich passen, solange jedes an eigenen Knochen hängt.
1. Enge Lage unter enger Lage nicht zeichnen ist der einzige Schritt mit großem belegtem Hebel (Posten 46 bis 53 % der Summe), aber nur mit der sicheren Maske und dem Loch-Maß als Wächter. Wie viel vom Posten dann wegbleibt, ist nicht gemessen; die sichere Maske nimmt 37 % der Durchstiche der Ruhemaske, also deutlich weniger als alles.
2. Für den Umhang ist an dieser Figur nichts belegt, das ihn löst: Binden nicht, und ruhende Arme allein auch nicht (Vorlage: es bleiben 1019 und 1802). Das gehört dem Chef bei Frage C gesagt, bevor er zwischen Schlitzen und bewegtem Tuch wählt.

## Funde (nicht untersucht, nicht behoben)

- Das Gesicht der Zwergin wirkt im Messbild männlich und kahl.
- Gelbe Flecken an beiden Schultern neben der Kapuze.
- Die Dateien der Schrankteile tragen tote Formschlüssel statur_schlank.001 und statur_kraeftig.001 (das Spiel nutzt nur die ohne .001).

Geprüft von zwei unabhängigen Prüfern an der ersten Fassung (Commit d09862f) (Zahlen gegen Protokolle, Skript, Loch-Maß, Bilder; offene Frage). Ihre Befunde sind eingearbeitet. Die nachgebesserte Probe und die beiden letzten Zeilen des Loch-Maßes kamen danach und sind von einem dritten Prüfer nachgerechnet; seine Befunde sind eingearbeitet.

Quellen: docs/entwurf/emil/logs/<stand>/wanderer_DWARF_w_k.log (mit Bauerntracht), _kweg (ohne), alt1 und fe1 _kloch (Loch-Maß, Zeilen PASSLOCH und PASSLOCHMASKE). Stände: alt1_r/fe1_r Kontrolle, _u2 Lage, _um2 Mindestabstand, _uw2 Mitgehen, _umw2 beides, alt1_h2/_hw2 Fläche mit Bauerntracht. Auszählung skripte/klassen.py.
