# 149 · Probebild Kamera flacher und Schulterblick · Potsdam · 16.12., 13:25

Chefidee 16.12., 12:59 („leichter Schulterblick über den Held … Kopfhöhe … ziemlich parallel zum Boden“), Chef 13:00 „149, aber jetzt.“ Nur Probebild am Rechner, am Spiel nichts geändert.

Heute (godot/skripte/kamera.gd): rechtwinklig (Z. 30 PROJECTION_ORTHOGONAL), Neigung −30° (Z. 20), Bildbreite Fern 9 m (Z. 6; „Näher“ 9 × 5,6/6,75 = 7,5 m), Nah 3,4 m (Z. 7), Fingerzoom bis 11,8 m (Z. 8). Zahlen stehen im Code, nicht in Daten.

Tafel /mnt/project-files/potsdam/kamera-tafel.jpg, Flüsterwald Kachel 9,10 am Feuer:
1. Nah heute.
2. Nah, 22° Neigung: mehr Fläche oben, die schwarz bleibt (Kartennebel), 6,5 % mehr Dreiecke.
3. Schulterblick perspektivisch (Auge 1,7 m, 60°): hinter etwa 5 m schwarz (Sichtkreis DAY_SIGHT 5,2 Kacheln, nebel.gd; Gegenprobe ohne Nebel zeigt Bäume und Himmel).
4. Wie 3 nachts: Boden weiß durch den Nachtnebel (dorfeffekte.gd, 0,9 m hohe Fläche); Gegenprobe ohne ihn dunkel.

Bildrate am Rechner (Software-Grafik, nicht wie Handy): 2,6 / 2,5 / 1,8 / 1,7 Bilder je Sekunde.
