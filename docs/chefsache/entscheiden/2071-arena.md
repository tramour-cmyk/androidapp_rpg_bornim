# 2071 · Kampf-Arena endet am sichtbaren Boden: Stand auf dem Zweig behalten und die fünf Rückschritte in einem neuen Vorgang beheben, bevor etwas nach main geht?
Sokrates · 29.11., 16:30 · E Kampf · aus 2071-Ü18 (zweites „steckt fest“, Zeno 16:06)
Kurz: Jede Figur bleibt jetzt im Bild, der Platztausch geht nacheinander; fünf Rückschritte kosten mehr als der Halt 45 $; Vorschlag: Stand bleibt auf dem Zweig, ein neuer Vorgang behebt die Rückschritte, nach main erst ohne Rückschritt und nach Film an dich.
Beim Chef, weil: Obergrenze A/B (Obergrenze B, zweites „steckt fest“), Geld (Halt 45 $, Deckel 50 $), Code auf main (Prüfart Film nach 1128 A)

Geprüft an: Zweig `claude/kampf-2071-arena` an 792476e9de, Beleglauf 605 (Run 46271661075, mit Kaufmodellen), Prüfer Dana 29.11., 16:06 (docs/vorgang/archiv/2071.md:41)

**Frage:** Du hast um 12:45 entschieden: Die Kampf-Arena endet am sichtbaren Boden der festen Kampfkamera, jede Figur bleibt im Bild. Das ist gebaut und geprüft. Dabei sind fünf kleine Fehler in anderen Kampfprüfungen schlechter geworden als vor der Grenze. Sie zu beheben geht nicht unter dem Halt von 45 $, und einen belegten Weg dafür gibt es nicht. Soll der erreichte Stand gelten und der Rest ein eigener Vorgang werden?

**Votum:** „2071 A“: Der Stand bleibt auf dem Zweig `claude/kampf-2071-arena`, `main` unverändert. Ein neuer Vorgang (Kampf, frische Sitzung, Deckel 50 $) behebt die fünf Rückschritte auf diesem Stand. Nach `main` erst, wenn keiner schlechter ist als `main`, und nach einem Film in Spielkamera an dich.

**Berührt:** 2071 (Arena-Grenze), 1589.4 (Arena kommt nur mit 2071 nach main, docs/VORGANGSARCHIV.md:22), 2065 (Wolf dreht am Ziel zurück, wartet auf 2071, docs/LISTE-VORGAENGE.md:19), 2046 (Test der Drehung), 2077 (Fledermaus und Spinne, wartet auf 2071, docs/LISTE-VORGAENGE.md:114); Rollen: Kampf, Prüfer.

**Begründung:** Das Ziel deines Worts ist erfüllt und vom Prüfer viermal mit „ja“ bestätigt (archiv/2071.md:41). Der einzige gemessene Weg gegen den Rest tauscht nur Fehler gegen andere (archiv/2071.md:44). Dein Wort 12:45: „Zu Vorgang 2071 Votum A.“ (docs/vorgang/2071.md:44). Das Aussehen urteilst du nur am Film; deshalb kommt nichts ohne Film nach main.

**Sachverhalt:**
- Erreicht (Lauf 605, Prüfer 16:06, archiv/2071.md:41):
  - Jede Figur bleibt im Bild (Prüfung `rand_2071`): 19 Probekämpfe, 82 Figuren, 0 außerhalb. Auf main heute 3 Figuren zeitweise außerhalb (Grimmzahn-Wolf bis 21 Pixel, Spinne 7 Pixel, Söldner 18 Pixel), vor der Grenze 6 bis 134 Pixel (docs/entwurf/2071-beleg.md am Zweig, Zeilen 104–117).
  - Held und Söldner tauschen den Platz nacheinander, nie zugleich (Prüfung `tausch_1041`): 0 Bilder zugleich, kleinster Abstand 0,60 Meter; vorher 7 Bilder zugleich (Beleg Zeilen 127–133).
  - Ein ausweichender Wolf macht seinen Satz (Prüfung `ausweichen_546`): 0 Fehler (archiv/2071.md:38).
  - Kein Test, keine Grenze, kein Startwert und kein Drehcode geändert (Prüfer, archiv/2071.md:41).
- Rest, schlechter als vor der Grenze (Zeno 16:00, archiv/2071.md:38; Prüfer archiv/2071.md:41, :47):
  - Tier beißt in die Klinge in der Hand (Prüfung `biss_2071`): 1 Fall, Grimmzahn beißt 0,085 Meter in das Langschwert des Helden, 1 Bild; vor der Grenze 0.
  - Wolf steckt im Körper oder in der Klinge, Klinge fährt ohne Treffer durch (Prüfung `wolf_mess_438`): 3 Befunde; vorher 1 (nur Bildrand). Welche Befunde es an der Spitze genau sind: nicht belegt.
  - Wege im Kampf, etwa kein Weg durch eine andere Figur, kein Querlauf (Prüfung `wege_15894`): 5 Fehler; vorher 0. Gesamtprüfung am Rechner 193 gut, 2 rot; vorher 194 gut, 1 rot.
  - Held schlägt einen Wolf, der im Bild weiter hinten steht als ein erlaubtes vorderes Ziel (Prüfung `reihe_1305`, dein Fund 15.11., 17:18): Startwert 7 2 Fehler, Startwert 9 1 Fehler; vorher 0. Ursache Startwert 7: Wolf 3 findet in der kleineren Arena keinen Rudelplatz und bleibt am Start (Beleg Zeile 165).
  - Ratte greift an, ohne zu beißen, oder beißt in die Luft (Prüfung `biss_1284`, dein Fund 15.11., 12:07): je 1 Fehler bei Startwert 7, 9 und 13; vorher nicht rot. Nicht in der Liste des Auftrags (archiv/2071.md:47).
- Ursache: Zeno legt sie in die Grenze selbst, Commit 5023eed66 (archiv/2071.md:44). Gemessen: Ohne Grenze vorn (unten im Bild, Commit 9499028a0) heilen Klingenbiss 1 → 0 und Held-Reihe Startwert 9, dafür zeigt ein Gegner beim Angriff nicht mehr mit dem Rumpf zum Ziel (Prüfung `dreh_2065` 0 → 3) und ein Wolf rückt nach einem Tod (Prüfung `stehen_973` 0 → 1); darum zurückgenommen (archiv/2071.md:35, :44).
- Nicht Teil von 2071: Wolf zeigt dem Helden den Rücken (Prüfung `dreh_1072`, rot) gehört zu 2065 und 2046 nach deinem Wort 13:40 (docs/vorgang/2071.md:7).
- Kosten: 36,77 $ gebucht (docs/vorgang/2071.md:3); mit Zenos laufender Sitzung rund 42,7 $ (archiv/2071.md:38). Halt 45 $, Deckel 50 $ (docs/vorgang/2071.md:9). Eine Messung mit Kaufmodellen etwa 10 Minuten und 0,5 $ (archiv/2071.md:44). Was das Nachbessern kosten würde: nicht belegt.
- Bild oder Film: Filme zu 2071 gibt es nur zur Drehung des Wolfs, an älterem Stand (Zweig `bilder`, 2026-11/29-1326-2071-Paula.mp4 und -Paula-2.mp4, Commits 0319dc7d01, 4ec8bf5296; Zeno 15:02, archiv/2071.md:29). Ein Film der Arena an der Spitze: nicht belegt; in docs/chefsache/bilder liegt nichts zu 2071.

**Auswertung:**
- **A (Empfehlung):** Stand bleibt auf dem Zweig, `main` unverändert (dort heute 3 Figuren außerhalb des Bilds). Neuer Vorgang behebt die fünf Rückschritte, Deckel 50 $; dann Film an dich, dein Wort bringt es nach `main`. 2065, 2046, 2077 warten so lange oder bauen auf dem Zweig.
- **B:** Stand mit den fünf Rückschritten nach einem Film an dich nach `main`; die Rückschritte kommen mit ins Spiel, bis ein neuer Vorgang sie behebt. Film kostet etwas aus dem Rest bis 50 $ (Kosten nicht belegt).
- **C:** Grenze anders, ohne Grenze vorn (unten im Bild). Gemessen tauscht das nur Fehler (Gegner nicht zum Ziel gedreht 0 → 3, Wolf rückt 0 → 1). Ob eine Figur unten im Bild dann sichtbar bleibt: nicht belegt.
- **Stärkstes Gegenargument gegen A:** Zeno fand in 2071 keinen Weg; der einzige gemessene tauscht nur Fehler gegen andere (archiv/2071.md:44), und 2065, 2077 warten länger. Entkräftet: Der neue Vorgang sucht je Rückschritt die Ursache mit frischer Sitzung und eigenem Deckel; scheitert er, kommt die Frage mit Zahlen wieder an dich, und `main` hat bis dahin keinen neuen Fehler. Deine zwei Funde (Ratte beißt nicht, 15.11., 12:07; Held schlägt die hintere Reihe, 15.11., 17:18) kommen so nicht zurück ins Spiel.

**Folgerungen:** Bei A: Sokrates legt den neuen Vorgang an (Kampf, auf `claude/kampf-2071-arena` 792476e9de), Arbeitsplaner schreibt den Auftrag mit den fünf Rückschritten, Prüfer prüft, Film an dich, dann `main`. Bei B: Kampf macht den Film an 792476e9de, nach deinem Wort bringt Sokrates 2071 nach `main`, Rest als neuer Vorgang. Bei C: Kampf baut die Grenze ohne vordere Kante, misst neu, dann wieder an dich. In jedem Fall trägt Sokrates dein Wort ins Vorgangsarchiv ein und schließt 2071-Ü18.

Antwort: …
