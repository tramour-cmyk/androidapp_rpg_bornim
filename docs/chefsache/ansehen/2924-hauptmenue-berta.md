# 292.4 Hauptmenü: Helden lebendiger, Lautstärke erreichbar (Berta, 10.12.)

Chef 10.12., 10:22: Hauptmenü mit den vier Helden „ansprechender“, dazu die Lautstärke vom Hauptmenü aus erreichbar. 10:40: auch das Hauptmenü im Testmodus zeigen.

Bilder am Rechner in Handygröße (540 x 1170), Spielfiguren, Spielshader, Renderer mobile; Erzeuger `godot/tests/hauptmenue_varianten_berta.gd`. Nichts im Spiel geändert.

## Heute
Ein Standbild: die vier stehen im Schein, nach acht Bildern zeichnet das Bild nicht mehr (`hauptmenue_helden.gd` `_process`). Darum atmet keiner (Leben: „nie 1 s regungslos“), und das Licht hat keine sichtbare Quelle.

## Entwürfe
- **A Am Feuer** (Rückgriff auf 292.3 „B am Feuer“, zurückgestellt 22.10.): Lagerfeuer vorn in der Mitte ist die einzige warme Quelle, die vier im Halbkreis dahinter, kalter Mond von hinten; Flammen, Funken, flackerndes Licht, die Figuren atmen. Klang: Knistern unter der Titelmusik.
- **B Fackeln am Tor**: zwei Fackeln rahmen die vier, größer und über die volle Breite; die beiden Inneren stehen weiter hinten. Klang: Fackeln und Grillen.
- **C In Bornim**: das Menü liegt über der lebenden Welt, Garricks Feuer im Flüsterwald bei Nacht in der Spielsicht (diagonal), Titel und Knöpfe auf Schwarz oben und unten. Klang: Feuer, Grillen, Eule. Lädt einen Ort hinter dem Menü (Ladezeit und Bildrate am Handy erst messen).

## Lautstärke
Die Zeichen Musik und Geräusche schalten nur stumm oder an (`klang.gd` `schalte`); steht ein Regler auf 0, bleibt es still. Die Regler gibt es nur im Spielmenü.
