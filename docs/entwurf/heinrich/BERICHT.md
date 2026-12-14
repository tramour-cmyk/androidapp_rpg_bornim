# Bericht Heinrich: Kauftracht geht mit der Haut (14.12., Fassung 2 nach zwei Prüfern)

Auftrag `AUFTRAG.md` (Fassung 2). Zweig `claude/project-thread-mr422v`. Nichts am Bau geändert.

**In Klartext:** Ich habe geprüft, ob Hemd und Hose der Bauerntracht durch das Kettenhemd stechen, weil sie eigene Bewegungsregeln aus dem Kauf tragen. Das ist es nicht: Mit den Regeln der Haut ändert sich an der Zwergin fast nichts. Offen bleibt die zweite Hälfte der Vermutung: Das Kettenhemd selbst kommt an der Zwergin auf einem anderen Weg an den Körper als die Tracht. Gelöst ist damit nichts.

## Messung (Zwergin Wanderin kräftig, Kapuze, Kettenhemd, Umhang, Rückenschild; 43 Bewegungen; „durch“ = Ecken, die durch ein anderes Stück stechen)
| Stand | durch | tiefer | Ärmel durch Kette | Kette durch Hose |
|---|---|---|---|---|
| Ausgang main (c0f03d3) | 6645 | 26455 | 1102 | 820 |
| Probe: Ecken bis 2 cm über der Haut mit Hautgewichten, weich bis 6 cm | 6495 | 26104 | 1128 | 837 |
| Probe: alle Ecken mit Hautgewichten | 6496 | 26101 | 1128 | 837 |

Der Ausgang trifft Emils Zahl (6638) bis auf 7. Die Probe (`haut_gewichte.py`) tauscht nur die Knochengewichte der vier Netze der Bauerntracht in der fertigen Datei, alles andere bleibt Byte für Byte. Ein Prüfer hat Zahlen, Skript und geladene Datei nachgerechnet: kein Fehler, der „fast keine Änderung“ vortäuscht.

**Was das belegt und was nicht:** Widerlegt ist nur „die eigenen Kaufgewichte von Bauernhemd und -hose verursachen die Durchstiche“, an einer Figur, in einem Lauf. Nicht geprüft ist das Kettenhemd: An der Zwergin ist es ein Schrankteil, gebaut auf den Menschen mit dessen Gewichten und im Spiel je Knochen auf den Zwerg umgerechnet (`heldfigur.gd` teil_an). Die Tracht wird dagegen im Bau umgeformt. Kette und Tracht laufen also weiter nach zwei Regeln (Bertas Ursache 1).

## Vergleich Menschenfrau gegen Zwergin (beide kräftig, gleiche Stücke, je ein Lauf; verschiedene Körper, nur grob vergleichbar)
| Paar | Mensch | Zwergin |
|---|---|---|
| Summe durch | 4505 | 6645 |
| Summe tiefer | 34652 | 26455 |
| Ärmel durch Kette | 195 | 1102 |
| Kette durch Ärmel | 389 | 792 |
| Kette durch Kette | 353 | 794 |
| Hose durch Kette | 163 | 309 |
| Kette durch Hose | 728 | 820 |
| Kette durch Umhang | 1306 | 1130 |
Der Arm trägt etwa die Hälfte des Mehrfehlers der Zwergin bei „durch“ (rund 1300 bis 1400 von brutto 2700). Die andere Hälfte: Kette durch Kette (+441), Paare mit der Kapuze (zusammen rund +430), Hose (+220). Am Menschen höher: Umhang durch Kapuze, Kette durch Umhang und die ganze Spalte „tiefer“. Kette gegen Umhang ist also kein Zwergenproblem.

## Bild
`arm-mensch-zwergin.jpg` (Telegram 14.12., 13:35): Arm im Gehen, Spielbild nah, links Menschenfrau, rechts Zwergin. Selbst gesehen: Bei beiden sticht der helle Hemdärmel am Oberarm durch den roten Ärmel; an der Zwergin dazu Splitter des Kettenhemds am Ellbogen. Funde im Bild, nicht untersucht: Die Zwergin trägt einen Schnurrbart; das Schwert geht im Gehen durch den Oberschenkel.

## Offene Wege (keiner ist „der eine“)
- Ein Weg für Tracht und Schrankteil am Volk (Bertas Ursache 1): ungeprüft. Doras Bindung tat das und senkte die Summen deutlich (Zwerg Wache 16911 → 11533), scheiterte aber an der Statur und an der Zwergin als Wanderin.
- Ausblenden verdeckter Flächen mit sicherer Maske (Chef 12.12. „einfach auszublenden, was drunter liegt“; Berta Z. 218 nennt im selben Absatz, wofür es nicht reicht): Wirkung auf die Summe nicht gemessen. Schätzung eines Prüfers aus Emils Zahlen (Vermutung): an der Zwergin etwa ein Siebtel, am Menschen wenig.
- Frage C Umhang (Schlitze oder bewegtes Tuch), Frage D Zwergschnitte, Frage E Schildlage: ungemessen.
- Gemessen und ohne Wirkung: Abstand Umhang zur Kette (Emil), Tiefe im Zeichnen (Commit 3700d9fb0, 02.11.), Kaufgewichte der Bauerntracht (dieser Lauf).

## Abweichungen vom Auftrag
Gemessen ist nur die Zwergin kräftig (dazu die Menschenfrau kräftig als Vergleich), nicht die sechs Figuren. Rennen ist nicht getrennt ausgewiesen, das Loch-Maß lief nicht. Ein Bild vorher/nachher der Probe gibt es nicht; das Bild oben zeigt den Ausgang. Grund: Nach −2 % habe ich angehalten.

## Im Zweig
`godot/tests/passform_mess.gd`, `passform_bild.gd` (von Emils Zweig a9cc2a7, unverändert), zwei Messschalter in `heldfigur.gd` (`probe_schildpose`, `probe_formen`, Vorgabe wie bisher), `docs/entwurf/heinrich/`. Kein Kaufteil eingebaut.

Geprüft an: Protokolle und Bild selbst gesehen. Fassung 1 von zwei Prüfern geprüft (Zahlen und Skript; offene Frage), ihre Befunde sind eingearbeitet; Fassung 2 ist danach nicht noch einmal geprüft.
