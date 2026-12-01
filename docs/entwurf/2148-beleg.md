# 2148 Beleg: wolf3 im Unterarm des Helden (wolf_mess_438, Kaufmodelle)

Kampf, 30.11., 23:25. Am Rechner mit Kaufmodellen (`bau_am_rechner.py --cache --laden`, alle Blöcke Treffer),
`wolf_mess_438.gd` wie godot.yml (SCHAU_SCHILD/709/1321, --fixed-fps 30), Test unverändert (gleich in 21e1b12c69 und main).

## Rot und Ursache

| Stand (nur `godot/`) | Befunde |
|---|---|
| origin/main 6e90ae80e7 | 1: CLERIC/wolf3→CLERIC/hero Unterarm, ab 66,8 s (Biss), 1 Bild, 0,05 m |
| 21e1b12c69 | 0 |
| 21e1b12c69 + heldfigur.gd aus a303afdc38 | 1, dieselbe Zeile (übrige Dateien des Merges: Klang, Spur, Sprache, Kopfteile ohne Wirkung) |
| 21e1b12c69 + nur Diff b11447e6c4^..b11447e6c4 (heldfigur.gd) | 1, dieselbe Zeile |
| a303afdc38-heldfigur mit `waffen_gehen := "paket"` | 0 |

Ursache-Commit: **b11447e6c4** (1619 Gehen mit Waffe, gebilligt t301.2). Halbiert nach Dateien, dann nach Commit; Vorgänger-Stand 0.

## Was sich ändert (Messung je Bild 1990–2012, headless, ohne Bild)

Gleiche Lage in alt und neu: Held steht (−1,98; −12,79), Blick 150°, wolf3 beißt vom Platz aus 1,69 m (Biss), Held reagiert mit „Treffer“.
Der Unterarm (Kapsel 10) kommt in der Treffer-Bewegung nach vorn in den Kopf des Wolfs.

| | Treffer beginnt bei Biss-Stelle | tiefste Unterarm-Kapsel |
|---|---|---|
| alt 21e1b12c69 | Biss 1,03 s | −0,002 m (Bild 2009, Treffer 0,03) |
| neu b11447e6c4 | Biss 1,00 s | **+0,053 m** (Bild 2005, Treffer 0,03, Biss 1,07) |

Armhaltung und Stellung sind dieselben (Held „Stehen“/„Treffer“, kein Gehen im Bild); 1619 verschiebt nur den Kampfverlauf um
etwa 0,1 s (Zeilen 26,9→26,8 s, 60,3→60,2, 66,9→66,8, 82,3→82,1). Treffer setzt ein Bild früher in der Bissbewegung ein, der Kopf
des Wolfs ist dann noch vorn. Der Abstand war schon alt nur 3,2 cm unter der Grenze: Fehler im Ablauf Biss/Treffer, nicht im Gang.

## Systemfrage: andere Arten (origin/main, „A“ gegen „paket“, je beide Kämpfe)

| Gegner | Befunde A / paket | Körperzeilen A / paket |
|---|---|---|
| WOLVES | 1 / 0 | 1 / 0 |
| RUDEL | 0 / 0 | 0 / 0 |
| GRIMM | 5 / 4 | 7 / 7 |
| SPIDER | 6 / 6 | 1 / 1 |
| GOBLINS | 6 / 6 | 5 / 5 |
| BOARS | 2 / 4 | 0 / 1 |
| SKELETONS | 6 / 6 | 2 / 2 |

1619 macht keine Art im Ganzen schlechter (BOARS mit „A“ besser). Die anderen Arten haben Körperbefunde unabhängig von 1619
(etwa GRIMM wolf2→merc Schild 553 Bilder 0,18 m; SPIDER wolf1→hero Stab 16 Bilder; GOBLINS gob1→hero Bein; Skelett in Skelett):
Fund außerhalb des Auftrags, nicht behoben.

## Bild

Fehlt. Bildlauf mit Fenster (xvfb, Software-GL) am Rechner: erster Lauf über die Zeitgrenze (1500 s), zweiter mit Zeichnen nur ab
Bild 1991 lief anders als die Messung (Biss vor dem Fenster, wolf3 0,8 m weg), Bilder ohne die Stelle. Zwei Läufe verbraucht.
