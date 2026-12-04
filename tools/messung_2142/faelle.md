# 2142 Leuchtquellen am Helden (leute.png, Zustand wie bilder())

Test `tools/messung_2142/schein_2142.gd` (Messung, nicht im Logiksatz; Aufruf im Kopf), am Rechner mit Kaufmodellen (`bau_am_rechner.py --cache`), 04.12., 07:43:
Held auf 16/17, Blick UP, `fackel_neu(true, false)`, Grundkamera 45°/-30°, nachts (1) und Tag (0) gleich. Lage: Abstand zum nächsten
Schulterknochen, Tiefe zur Brust (1,3 m) Richtung Kamera.

| Nr. | Knoten | Art, Farbe | Lage | im Spiel nachts draußen genauso |
|---|---|---|---|---|
| 1 | Fackel/Glut (Pechkopf) | Kugel, unshaded, (0.85, 0.32, 0.08) | 0,36 m an upperarm_l, 0,31 m hinter dem Körper, verdeckt | ja, mit Fackel in der Nebenhand |
| 2–6 | Fackel/Flamme, 5 Kegel | flamme.gdshader, aussen (1.0, 0.3, 0.04) bzw. (1.0, 0.7, 0.25) | 0,24–0,35 m an upperarm_l, 0,23–0,31 m hinter dem Körper, verdeckt | ja, mit Fackel |
| 7 | Fackel/Flamme/Schein | QuadMesh 0,7 x 0,7 m, flamme.gdshader glanz 1, aussen (1.0, 0.3, 0.04) | 0,32 m an upperarm_l, 0,30 m hinter dem Körper; ragt über den Umriss: **der rote Schein** (Test rot: Schein ohne sichtbaren Träger) | ja, mit Fackel und Blick vom Betrachter weg |
| 8 | Fackel/Licht | OmniLight3D (1.0, 0.72, 0.38), 8 m | 0,50 m an upperarm_l, 0,44 m hinter dem Körper | ja, mit Fackel |
| 9 | Leuchtfunke | – | in bilder() nicht gesetzt, kein Knoten | – |
| 10 | Ortslichter (Laternen, Feuer) | OmniLight3D | keines im Umkreis 1 m; nächstes 4,85 m (7 im Gebiet) | – |
| 11 | Marken der Bildskripte | – | kein weiteres leuchtendes Teil am Helden; Rahmen in 2125 erst im Blatt | – |

Ursache: `bilder()` (spiel.gd) setzt `held.fackel_neu(true, false)` (8b1c02297a, 28.10., „Probeläufe weiter mit Fackel“), obwohl der
Wanderer keine Fackel in der Nebenhand trägt; die Fackel steckt in der linken Faust vor dem Körper, von hinten verdeckt; sichtbar bleibt
der Schein (5a4c87f164, 25.10.). Im Spiel sieht ein Held mit Fackel, der vom Betrachter weggeht, genauso aus: gewolltes Spielelement,
nichts geändert (Frage an den Chef, Bild `docs/chefsache/bilder/2142-schulter-schein.webp`).
