# 4.3 Marktplatz: offene Punkte

Aktive Liste des Auftrags 4.3 (Chef 07.12., 11:3x: „Bitte das mit der Nachtbeleuchtung der Lampen nachhalten … auf eine aktive Liste“).

| Nr. | Punkt | Beleg | Stand |
|---|---|---|---|
| 1 | Nachtbeleuchtung: Die vier Laternen am Markt (Kacheln 12/11, 23/11, 12/17, 23/17) leuchten um 23 Uhr im Glas, werfen aber keinen Lichtkreis auf den Boden. Schon vor 4.3 so. Ursache offen: Spiel oder Bildskript (`godot/tests/markt_bilder_43.gd` setzt `licht.stelle` direkt). Nicht Teil von 4.3; genauer anschauen. **Fund Ladebilder (08.12., Chef 10:49 „eintragen, nicht beheben“):** am Rechner (Vulkan, mobile, Grafik Hoch) gibt ein OmniLight3D mit `shadow_enabled` und Würfelschatten (Standard) gar kein Licht ab, ohne Schatten oder mit `SHADOW_DUAL_PARABOLOID` leuchtet es (Beleg `godot/tests/ladebild_probe.gd`, Zweig claude/ladebilder-ortsblende-v5e3yo). Die Laternen in `gebiet.gd` baue_lampen haben keinen Schatten; ob `Grafik.setze` (innen_schatten) ihn einschaltet, ist ungeprüft, ebenso das Handy. | `vorher_hoch.png`, `platz_nacht_hoch.jpg` | offen, Chef schaut nochmal |
| 2 | Wollknäuel (Tuchstand) und Pilze (Kräuterstand) in der Spielansicht klein; größer machen? | `platz_staende_nah.jpg`, `kraeuter_buendel.jpg` | erledigt: größer (Chef 07.12., 12:2x); Pilze vor dem Karren, weil die Bündel das Bord verdecken |
| 3 | Abnahme Platz und Sätze (je Stand drei) mit Bild, danach Sätze in `docs/STORY-VARIANTEN-K1.md` und Wechsel je Stand in `geschichte.gd` | – | erledigt: abgenommen (Chef 07.12., 12:2x); Marken `[504.markt.obst]`, `.tuch`, `.kraeuter`, Test `markt_saetze_43` |
| 4 | Leute mit Tätigkeit: Händler am Stand, Junge mit Reifen, zwei Frauen am Brunnen im Gespräch | `docs/LISTE-IDEEN.md` | erledigt, Chef am Film 08.12., main `b81d817` |

## Übergabe (07.12., 14:5x, Sitzung „Marktplatz überarbeiten“)

**Gebaut** (Zweig `claude/marktplatz-43`, nicht auf main): drei Stände statt geklonter, je eigene Richtung und Ware, aus dem Fantasy Props MegaKit (Quaternius, CC0) und eigenen Teilen (Rüben, Lauch, Ballen, Knäuel, Kräuterbündel, Pilze, Giebeldach).
- Aufbau als Daten: `tools/blender348/v3/markt.json` (Teile je Stand); Code `dorf.py` (`markt_stand`, `eigen_teil`, `setze_teil`).
- Kacheln: `godot/daten/karten.json` Dorf, Zeilen 12 und 16, dazu `staende` (Kacheln je Stand).
- Sätze: `geschichte.gd` `MARKT` (Wortlaut 1), weitere in `STORY-VARIANTEN-K1.md`, daraus `varianten.gd` (`python3 tools/varianten504.py docs`); Wechsel in `spiel.gd` (`variiere`, drei Einträge in `TEXT_MARKE`).
- Tests: `markt_saetze_43` neu (Logiksatz, godot.yml); `bank_1674` Start auf (12, 15) verlegt, grün.

**Bilder bauen** (im Repo-Ordner): Dorf mit `OUT=<ordner> KARTEN=$PWD/godot/daten/karten.json bl/bin/python -I tools/blender348/v3/dorf.py`, dann `dorf.glb` → `godot/daten/dorf.bin`, `dorf-info.json`, `boden-maske.png` → `.bild`, `boden-rand.png` → `.bild`. Bilder mit Vulkan (Paket `mesa-vulkan-drivers`): `xvfb-run -a -s "-screen 0 540x1170x24" ~/godot/godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 540x1170 -s res://tests/markt_bilder_43.gd -- --markt=<ordner> --grafik=hoch|mittel|niedrig` (im Ordner godot; vorher `tools/godot/bau_am_rechner.py --cache --laden`; die Änderung an `project.godot` danach mit `git checkout` verwerfen).

**Messung** (Rechner ohne Grafikkarte, nur Vergleich; Bilder/s Tag/Nacht am Markt): vorher Hoch 3,1/2,4, Mittel 4,7/3,4, Niedrig 5,8/4,4; jetzt 3,9/3,1, 5,2/4,5, 6,4/5,8. Dreiecke Hoch 1 063 505 → 1 100 180, Zeichenaufrufe 187 → 188.

**Noch zu tun:** Punkt 4 (Leute, Texte nur aus der Quelle); Testbuild 309 (Prüfliste `docs/entwurf/t309-marktplatz.md` nach Muster `t305-ebene.md`, Zweig `claude/build-309`); nach dem Wort des Chefs und grünem Test nach main; dann `LISTE-BESTAND` „In Gebrauch“ für die Teile aus dem MegaKit. Das gekaufte Medieval Market Asset Pack ist geprüft (Extended Use), aber nicht benutzt.
