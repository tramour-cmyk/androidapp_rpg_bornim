## Stufe 2: Baut der Bau gleichbleibend?

Jeder Schritt lief zweimal auf derselben Eingabe am Rechner (Blender 5.2.3 als Modul), Vergleich Byte für Byte (`cmp`), Protokolle in `docs/entwurf/berta/` (`stufeA.sh`, `stufeB.sh`, `hash*.txt`, `abst.py`).

| Schritt | zweimal gleich? | Befund |
|---|---|---|
| tex.py | ja | Bilder byte-gleich |
| held3.py | **nein** | UV-Kugeln (Sphere bis Sphere.010, Buckel, Schließe): gleiche Ecken, andere Flächenreihenfolge und UV je Lauf. Bekannt (Zacharias cff486b, nicht auf main; Cäsar). |
| rig.py / geruest.py | ja | auf demselben held3-Ergebnis: held.glb, held-albedo.png, teile.json, held-info.json, gelenke.json byte-gleich |
| held_klassen.py mit kauf_kleid.py (Wachtracht Mann) | **nein** | auf demselben rig-Ergebnis: `held_WACHE_M.glb` drei Läufe, drei Dateien (7 560 788, 7 558 208, 7 563 968 Byte). Nur das Netz „Kleid“ weicht ab: gleiche Zahl Ecken und Flächen, andere Reihenfolge, Abweichung höchstens eine Ecke um 0,3 mm (Schulter, Höhe 1,52 m). Körper, Stiefel, Augen, Haare gleich. Die Form ist also praktisch gleich, die Datei nicht. |
| held_voelker.py (Zwerg, Hügelvolk) | ja | auf demselben Menschenmodell byte-gleich |
| Messung in Godot (passform_mess.gd) | ja | drei Läufe, identische Zeilen |

Folgen (gefolgert): Der Heldenbau ist an zwei Stellen nicht gleichbleibend, held3 (bekannt) und der Kleiderbau (neu, klein). Solange das so ist, kippt jeder knappe Test zufällig; eine Messung „vorher/nachher“ über zwei Bauten ist nur über der Streuung des Baus belastbar. Wo im Kleiderbau die Reihenfolge entsteht, ist nicht eingegrenzt (offen, an Cäsar).

Wackeltests (nur gezählt, nicht einzeln geprüft): 594 Testskripte, davon 72 mit `create_timer`, 81 mit `get_ticks`, 5 mit Zufall ohne festen Startwert. Frisch geladene Quellen im Bau: sechs Quaternius-Pakete (cc0_laden.sh), numpy und pillow ohne feste Fassung, mesa per apt (gemeldet 12.12., Cäsar legt fest).
