# Eine Regel: Verdecktes wird nicht gezeichnet (Heinrich, 15.12.)

Chef 12.12.: „einfach auszublenden, was drunter liegt“; 15.12., 14:57 zu Frage 70: „70 A“ (diese eine Regel bauen, Film zeigen, Schluss).

- Bau: `godot/skripte/verdeckt.gd`, Aufruf in `heldfigur.gd` baue (nur der Held), Werte `godot/daten/held.json` „verdeckt“ (an, weit 0,08 m, rand 0,05 m). Je Ecke ein Strahl entlang der Normale; trifft er die Innenseite eines anderen Netzes und liegt der Treffer nicht näher als „rand“ am offenen Saum dieses Netzes, wird die Ecke nicht gezeichnet. Keine Tabelle, keine Namen. Ergebnis je Kombination im Speicher und unter user://verdeckt gemerkt.
- Rechenzeit am Rechner beim ersten Mal je Kombination 0,8 bis 1,4 s, danach 25 bis 100 ms. Am Handy nicht gemessen.
- Messung (passform_mess.gd `--regel=1 --umhang=0`, Statur normal, 43 Bewegungen), durch / tiefer vorher und nachher: Zwergin Wanderin 3851 / 27604 → 2709 / 15317; Menschenfrau Wanderin 2209 / 33007 → 1666 / 17518; Zwerg Wachsoldat 3985 / 5236 → 3909 / 5133. Nicht gezeichnete Ecken 1570, 1731, 1339.
- Löcher: Das Maß des Werkzeugs meldet je Bild bis 235 Ecken ohne Lage darüber, in jeder Bewegung etwa gleich viele, auch beim Nicken. Vermutung: Es zählt Ecken, über denen zuerst ein anderes Stück desselben Netzes liegt. In den angesehenen Einzelbildern (Gehen, Rennen, drei Figuren) kein Loch gefunden.
- Im Bild: Der Unterschied ist in der Nahaufnahme gering. Die sichtbaren Stiche (Ärmel am Rand des Kettenhemds, Saum in der Hose) liegen am Saum, wo die Regel absichtlich alles stehen lässt.
- Kerntest 228 gut, 0 rot, 1 bekannter Melder; typen.py 0 Fehler. schild_406 und durchstich_1631 mit der Regel nicht gelaufen. Nicht auf main.

Stand 15.12., 16:40: Die Regel ist nicht übernommen (Rat Heinrich, Sokrates einverstanden) und vom Zweig genommen, damit nur die Achselnaht nach main geht. Der Code steht in Commit b6781369 (skripte/verdeckt.gd, Aufruf in heldfigur.gd baue, Block „verdeckt“ in held.json, --regel=1 in passform_mess.gd).
