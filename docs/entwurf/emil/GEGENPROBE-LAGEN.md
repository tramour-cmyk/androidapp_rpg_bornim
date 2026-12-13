# Gegenprobe Lagen: Umhang an die Außenfläche der Lage darunter (Emil, 13.12., 11:05)

**Ergebnis: Die Vermutung trägt nicht.** In keiner Fassung sinkt die Summe der Durchstiche an der Zwergin kräftig, weder am alten Weg noch mit Doras Bindung. Nur wenn unter dem Umhang allein das Kettenhemd liegt und der Umhang dessen Knochengewichte übernimmt, fällt das Paar Kette gegen Umhang um rund ein Drittel; zwei Drittel bleiben.

**Zur Frage des Chefs (10:57):** Die Probe ist kein Sonderweg für das Kettenhemd. Das Werkzeug bindet den Umhang an die Fläche, die man ihm als „darunter“ gibt. Gemessen sind zwei Fälle: nur das Kettenhemd und Kettenhemd samt Ärmeln und Hose der Bauerntracht. Der Einwand trifft aber einen echten Preis des allgemeinen Wegs: Die Form des Umhangs hängt dann davon ab, was der Held darunter trägt. Bei vielen Oberteilen heißt das ein Umhang je Oberteil, Volk, Statur und Geschlecht, im Bau vorgerechnet oder beim Anlegen im Spiel gerechnet. Nach diesen Zahlen lohnt sich das nicht.

## Wie geprüft wurde

Kein Neubau. Die Probe (skripte/umhang_aussen.py) nimmt die fertigen Schrankdateien der Stände alt1 und fe1 (beide gebaut mit OPENBLAS_CORETYPE=Haswell, OPENBLAS_NUM_THREADS=1) und ersetzt nur die Datei des Umhangs; alles andere ist Byte für Byte der Ausgang. Kontrolle: Umhang nur geladen und wieder geschrieben ergibt genau die Ausgangszahlen (6638 und 7429). Figur: Zwergin kräftig, Wanderin (Kapuze, Kettenhemd, Umhang, Rückenschild), „durch“ über 43 Bewegungen.
- **Lage:** Jede Ecke des Umhangs behält ihren Abstand zur Fläche darunter (wie am Menschen in Normalstatur), für Statur und Volk neu gerechnet aus der Form des Kettenhemds.
- **Mindestabstand:** dazu wenigstens 1 cm, wo der Umhang anliegt.
- **Gewichte:** dazu übernimmt der Umhang nahe am Kettenhemd dessen Knochengewichte (geht in der Bewegung mit).
- Am alten Weg kommt nur die Statur aus dem Kettenhemd, das Volk weiter über die Knochen (anders gibt es der alte Weg nicht her).

## Zahlen

Mit Bauerntracht, wie im Spiel (Summe / Kette gegen Umhang / Hemd und Hose gegen Umhang):

| Fassung | alter Weg | Doras Bindung |
|---|---|---|
| wie heute | 6638 / 1558 / 361 | 7429 / 1666 / 501 |
| Lage | 6868 / 1542 / 609 | 8347 / 1806 / 1350 |
| Lage, Mindestabstand | 7238 / 1691 / 541 | 8162 / 1569 / 1246 |
| Lage, Gewichte | 6839 / 1348 / 671 | 8239 / 1389 / 1611 |
| Lage, Mindestabstand, Gewichte | 6939 / 1303 / 542 | 8123 / 1399 / 1535 |
| Fläche = Kettenhemd und Bauerntracht, Lage | 6785 / 1446 / 534 | nicht gebaut |
| dasselbe mit Gewichten | 6913 / 1560 / 473 | nicht gebaut |

Ohne Bauerntracht (unter dem Umhang nur das Kettenhemd; Summe / Kette gegen Umhang):

| Fassung | alter Weg | Doras Bindung |
|---|---|---|
| wie heute | 3921 / 2252 | 3694 / 2429 |
| Lage | 3882 / 2165 | 3757 / 2374 |
| Lage, Mindestabstand | 4255 / 2256 | 3589 / 2166 |
| Lage, Gewichte | 3382 / 1581 (−14 % / −30 %) | 2922 / 1553 (−21 % / −36 %) |
| Lage, Mindestabstand, Gewichte | 3661 / 1585 | 2985 / 1566 |

Lesart: Die Lage allein ändert fast nichts. Die Gewichte nehmen dem Paar Kette gegen Umhang ein Drittel, aber mit Bauerntracht stechen dafür die Ärmel durch den Umhang (Doras Bindung: 501 auf 1611). Auch mit der vollen Fläche darunter (Kettenhemd und Bauerntracht) wird die Summe am alten Weg nicht besser. Für Doras Bindung ließ sich diese Fassung so nicht bauen: Die Ärmel haben in der Datei des Menschen 5814, in der der Zwergin 6030 Ecken. Das ist eine Lücke der Probe.

## Loch-Maß (neu in passform_mess.gd, Schalter --loch=)

Es zählt Ecken der Stücke, die man ausblenden will, über denen in der Bewegung keine andere Lage liegt: Dort stünde ein Loch. Für eine Maske aus der Ruhelage trennt es Loch (die Decklage ist weg) von Durchstich (die Ecke sticht nur durch ihre Decklage; den nimmt die Maske weg).

| Bauerntracht der Zwergin kräftig | alter Weg | Doras Bindung |
|---|---|---|
| Ecken gesamt | 8910 | 9048 |
| im Stehen frei (ganze Tracht ausblenden hieße Loch) | 7005 | 6920 |
| in Ruhe gedeckt (Maske) | 1477 | 1536 |
| davon Loch im Stehen | 159 | 125 |
| Loch, Summe über 43 Bewegungen | 8231 | 7230 |
| Durchstich der Maskenecken, Summe (nimmt die Maske weg) | 4003 | 4147 |

Eine Maske aus der Ruhelage öffnet also Löcher an etwa jeder zehnten ihrer Ecken schon im Stehen. Ob man das Loch sieht, hängt davon ab, was darunter gezeichnet wird; das misst das Maß nicht.

## Bild

tafel_umhang_am_kettenhemd.jpg: Zwergin kräftig im Stehen von der Seite; oben alter Weg, unten Doras Bindung; links wie heute, rechts „Lage, Gewichte“. Rechts liegt der Umhang enger am Rücken, dafür tritt der Ärmel des Kettenhemds weiter aus dem Umhang, die vordere Kante franst aus, und unten rechts hängt ein Zipfel des Umhangs über den Stiefel. Besser sieht es nicht aus.

Geprüft an: selbst angesehen, dazu vier Bilder von hinten (nicht angehängt: rechts ragen Arm und bei Doras Bindung die Stiefel aus dem Umhang). Messbild im Prüflicht, keine Vorlage zu Signatur oder Düsternis.

## Urteil und Rat (Meinung)

Vier Wege, Kleid im Bau an etwas zu binden (Haut, Haut mit Streckung, Lage darunter, Lage darunter mit Gewichten), verteilen die Durchstiche nur um. Der Grund, den alle Messungen gemeinsam haben: Jedes Stück bewegt sich mit eigenen Gewichten an eigenen Knochen, und ein weites Stück über einem engen kann im Bau nicht für 43 Bewegungen zugleich passen. Was die Zahlen stützen:
1. Enge Lage unter enger Lage nicht zeichnen (größter Posten, 46 bis 53 %), mit dem Loch-Maß als Wächter und einer Maske, die nur nimmt, was in allen Bewegungen gedeckt bleibt.
2. Für den Umhang hilft kein Binden. Dort bleibt die Entscheidung des Chefs bei Frage C: bewegtes Tuch mit Kollision im Spiel, oder ein Umhang, der so geschnitten ist, dass er Arme und Schultern frei lässt.

## Funde (nicht untersucht, nicht behoben)

- Das Gesicht der Zwergin wirkt im Messbild männlich und kahl.
- Gelbe Flecken an beiden Schultern neben der Kapuze.
- Schrankdateien tragen tote Formschlüssel statur_schlank.001 und statur_kraeftig.001 (Reste aus der Wachtracht; das Spiel nutzt nur die ohne .001).

Quellen: docs/entwurf/emil/logs/<stand>/wanderer_DWARF_w_k.log (mit Bauerntracht), _kweg (ohne), _kloch (Loch-Maß). Stände: alt1_r/fe1_r Kontrolle, _u Lage, _um Mindestabstand, _uw Gewichte, _umw beides, _h/_hw Fläche mit Bauerntracht. Auszählung skripte/klassen.py.
