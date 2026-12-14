# Bericht Heinrich: Kauftracht geht mit der Haut (14.12., 13:40)

Auftrag `AUFTRAG.md` (Fassung 2, vier Prüfer). Zweig `claude/project-thread-mr422v`. Nichts am Bau geändert.

**In Klartext:** Die Vermutung „Hemd und Hose stechen durch das Kettenhemd, weil sie sich nach anderen Regeln bewegen“ ist widerlegt. Stellt man die Bauerntracht auf die Bewegung der Haut um, ändert sich fast nichts. Kein Bild, weil man keinen Unterschied sieht.

## Messung (Zwergin Wanderin kräftig, Kapuze, Kettenhemd, Umhang, Rückenschild; 43 Bewegungen; „durch“ = Ecken, die durch ein anderes Stück stechen)
| Stand | durch | tiefer | Ärmel durch Kette | Kette durch Hose |
|---|---|---|---|---|
| Ausgang main (c0f03d3) | 6645 | 26455 | 1102 | 820 |
| Probe: anliegende Ecken (bis 2 cm, weich bis 6 cm) mit Hautgewichten | 6495 | 26104 | 1128 | 837 |
| Probe: alle Ecken mit Hautgewichten | 6496 | 26101 | 1128 | 837 |

Der Ausgang trifft Emils Zahl (6638) bis auf 7. Die Probe ändert nur die Knochengewichte der vier Netze der Bauerntracht in der fertigen Datei, alles andere bleibt Byte für Byte (`haut_gewichte.py`). Summe −2 %, die großen Paare bleiben. Prüfer 4 hat unabhängig gemessen, dass die Ärmel der Bauerntracht schon heute fast die Gewichte der Haut tragen (Abweichung 0,02).

## Neuer Befund (gemessen, ein Lauf je Figur)
Menschenfrau gegen Zwergin, beide kräftig, gleiche Stücke:
| Paar | Mensch | Zwergin |
|---|---|---|
| Summe durch | 4505 | 6645 |
| Ärmel durch Kette | 195 | 1102 |
| Kette durch Ärmel | 389 | 792 |
| Kette durch Hose | 728 | 820 |
| Kette durch Umhang | 1306 | 1130 |
Der Mehrfehler der Zwergin sitzt am Arm (rund 1300 von 2140). Kette gegen Hose und Kette gegen Umhang sind am Menschen genauso hoch. Vermutung (nicht geprüft): Am Arm laufen die zwei Volkswege auseinander, die Tracht wird im Bau umgeformt, das Kettenhemd als Schrankteil im Spiel je Knochen (Bertas Befund 1).

## Was damit feststeht
Bewegung angleichen (dieser Lauf), Kleid an die Haut binden (Dora, Emil), Abstand halten (Emil), Tiefe im Zeichnen (02.11.) entfernen die Durchstiche nicht. Unversucht mit Wirkung auf die Summe ist nur das Ausblenden verdeckter Flächen mit sicherer Maske (Emil), das der Chef am 12.12. selbst nannte („einfach auszublenden, was drunter liegt“, Berta-Bericht Z. 218).

## Im Zweig
`godot/tests/passform_mess.gd`, `passform_bild.gd` (von Emils Zweig a9cc2a7, unverändert), zwei Messschalter in `heldfigur.gd` (`probe_schildpose`, `probe_formen`, Vorgabe wie bisher), `docs/entwurf/heinrich/` (Auftrag, `haut_gewichte.py`, `paare.py`, Protokolle). Kein Kaufteil eingebaut.

Geprüft an: Protokolle selbst gelesen. Dieser Bericht ist nicht gegengeprüft.
