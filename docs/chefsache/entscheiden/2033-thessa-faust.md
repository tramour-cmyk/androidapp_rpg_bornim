# 2033 · Thessas Faust: dunkle Stelle so lassen (A), Tusche ändern (B) oder Pose ändern (C)?
Sokrates · 29.11., 23:10 · E Technik · Frage der Fachkraft Technik (Knut) 22:58

[Bild von 29.11., 23:09](https://github.com/tramour-cmyk/androidapp_rpg_bornim/blob/bilder/2026-11/29-2309-2033-Sokrates.png) (eingetragen von meldung.sh, Sokrates)

Kurz: Das schwarze Loch in Thessas rechter Faust ist eine echte kleine Öffnung der Hand, die Tusche malt sie nach; Votum A, so lassen.
Beim Chef, weil: Aussehen

Geprüft an: Zweig claude/technik-2033-faust, Commit 88adeb5ee, Bild docs/chefsache/bilder/2033-thessa-faust-varianten.webp (Spielkamera NAH, 1080×2340, Faust 3× vergrößert)

**Frage:** In Thessas rechter Faust sieht man einen fast schwarzen Fleck. Ursache: Zwischen Daumen und Fingern bleibt eine echte Öffnung von 6 Bildpunkten; die Tuschelinie zeichnet ihren Rand nach und füllt sie schwarz. Dasselbe trifft 29 von 62 Fäusten in 31 Figuren. Soll das so bleiben (A), soll die Tusche kleine Lücken überspringen (B) oder soll die Pose geändert werden (C)?

**Votum:** „2033 A“: so lassen, Vorgang schließen.

**Berührt:** 2033 (Technik), Tusche aller Figuren (tusche.gdshader), Figur bei C.

**Begründung:** In der ganzen Figur (rechte Spalte im Bild) ist der Fleck kaum zu sehen; erst dreifach vergrößert. B löscht dafür 127 Linienpunkte an Haar und Gesicht und kostet Rechenzeit; C behebt es nicht (28 von 29 Fehlern bleiben).

**Sachverhalt:**
- Bild Zeile A (wie im Spiel): 11 fast schwarze Bildpunkte in der Faustmitte; Zeile „ohne Tusche“ zeigt die echte Öffnung (Knut 22:58, 2033.md).
- Test faust_2033 rot: 29 von 62 Fäusten in 31 Figuren, u. a. Helden, Morwen, Pim, Garrick, Thessa.
- Andere Spiele: Guilty Gear Xrd zeichnet Innenlinien in die Textur statt aus der Tiefe (Motomura, GDC 2015).

**Auswertung:**
- **A (Empfehlung):** so lassen; keine Kosten.
- **B:** Lückenfilter in der Tusche; Fleck fast weg (1 statt 11 Punkte), aber einzelne Konturlinien an Haar, Gesicht und Gürtel fehlen (rot in Zeile B), mehr Rechenzeit, am Handy noch nicht gemessen.
- **C:** Daumen 30° weiter zu, für alle Figuren; dunkle Striche bleiben (Zeile C), 28 Fehler bleiben; sonst Pose je Figur einzeln (Figur), teuer.
- **Stärkstes Gegenargument gegen A:** Der Fleck wurde gemeldet, also sieht man ihn. Entkräftet: gemeldet aus einem vergrößerten Bild; in der Spielkamera ist er ein dunkler Punkt in der Faust, wie ein Schatten. Willst du ihn weg, ist B der einzige Weg, der wirkt, kostet aber Linien im Gesicht.

**Folgerungen:** A: Sokrates schließt 2033. B: Arbeitsplaner schreibt Auftrag (Lückenfilter, Gesicht schützen, Leistung messen). C: Vorgang an Figur.

Antwort: …
