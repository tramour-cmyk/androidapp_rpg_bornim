# 1676 Befund (Britta, 30.11., 12:37)

- Rot an main: `unterarm_1676` 20 Fehler in 20 Fällen, links 5254, rechts 2715 Ecken (`main_unterarm_1676.txt`, Commit 01d86c455).
- Ursache beidseitig: Unterarm schwingt im Gehen zurück zwischen Rumpf und Seitenbahn (Arm |x| 0,14–0,27 m, Bahn bis 0,36 m);
  deckende Umhangecken am Schlüsselbein (1,0) oder Rumpf, nicht am Oberschenkel. Gehen mit Zweihänder: vorgeschobenes Schlüsselbein wirft die Bahn unter der Schulter nach vorn.
- Bau 3f4f8ced0 (kauf_kleid.py: Seitenbahn nach hinten, unter der Schulter an spine_03): Unterarm 1 Ecke in 1/20 (Jägerkind W Gehen),
  Breite +0,6 cm höchstens, umhang_1569 0, durchstich_1631 35 Fehler (main 0, Kontrollbau ohne Änderung 0): gezogene Dreiecke,
  WACHE_M Stehen Zug 110 statt 101, neu Kleid_CLOAK#0 auf 1,2–1,3 m (Stauchung der Tiefe 1/6 im Ruhebild). Nicht für main.
- Probe zur Laufzeit: `_probe1676.gd` (VERSUCH/VERSUCH2 an unterarm_1676), `_probe1676d.gd` (an durchstich_1631, ZUGWO).
- Kein Beleglauf, kein Bild.
