# 1270.7 · Ferne Blattkarten weiter ausschneiden, damit der Wald gleich aussieht?
Clara · 29.11., 14:31 · E Technik · aus deinem Wort 18.11., 13:06 „1270.5 A“ (Texturen und Laub nur mit Vergleichsbild)

[Bild von 29.11., 14:31](https://github.com/tramour-cmyk/androidapp_rpg_bornim/blob/bilder/2026-11/29-1431-1270.7-Clara-2.jpg) (eingetragen von meldung.sh, Clara)

[Bild von 29.11., 14:31](https://github.com/tramour-cmyk/androidapp_rpg_bornim/blob/bilder/2026-11/29-1431-1270.7-Clara.jpg) (eingetragen von meldung.sh, Clara)

Kurz: Texturen gepackt ohne Unterschied; ferne Blattkarten deckend machen tote Äste heller, A schneidet sie weiter aus.
Beim Chef, weil: Aussehen

Geprüft an: Zweig claude/technik-1270.7-texturen-laub, Commit 39ddf9b06, Beleglauf am Rechner 29.11., 14:23

**Frage:** Der Wald soll am A56 leichter laufen, ohne dass du einen Unterschied siehst. Zwei Teile sind gebaut: Texturen gepackt (Teil 2) und Laub in der Ferne ohne Durchsicht (Teil 3). Im Tiefen Flüsterwald zeigen ferne tote Äste im neuen Stand hellere und dickere Zweige (Bild, roter Rahmen). Das kommt allein davon, dass Blattkarten in der Ferne nicht mehr ausgeschnitten werden; dann malt die Grafik auch die unsichtbaren Teile der Karte. Sollen ferne Blattkarten weiter ausgeschnitten werden?

**Votum:** „1270.7 A“: ferne Blattkarten weiter ausschneiden, nach allem Deckenden gezeichnet; alles andere bleibt wie gebaut.

**Berührt:** 1270.7 (Clara, Technik), 1484a (Welt in Zellen), nächster Sammelbuild (Handypunkt A56).

**Begründung:** Dein Maß ist „kein Unterschied im Bild“. Teil 2 hält das, Teil 3 nur ohne die Blattkarten.

**Sachverhalt:**
- Bild: ![Tiefer Flüsterwald 9/12 alt gegen neu](../bilder/12707-tiefwald-blattkarten.webp)
- Wald 11/19: kein sichtbarer Unterschied (Bildvergleich 0,14 % der Bildpunkte).
- Getrennt gemessen: Teil 2 allein gleich wie alt, Teil 3 allein zeigt die hellen Äste.
- Grafikspeicher der Landschaftsbilder (aus den Formaten gerechnet): Wald 384 → 100 MB, Tiefer Flüsterwald 566 → 147 MB. Die Bildrate misst erst das A56 (am Rechner kein Grafikchip wie dort).
- Quelle: Godot-Doku „Importing images“ (4.7, gelesen 29.11.): gepackte Texturen sparen Grafikspeicher „usually by a factor between 4 and 6“.

**Auswertung:**
- **A (Empfehlung):** Blattkarten in der Ferne behalten den Ausschnitt, werden aber nach allem Deckenden gezeichnet; Bild wie alt; kleiner Umbau in derselben Sitzung.
- **B:** so lassen; größter Gewinn, aber die hellen Äste bleiben.
- **Stärkstes Gegenargument gegen A:** gerade die Blattkarten kosten am meisten Füllrate; ohne Messung am A56 weiß keiner, wie viel A davon verschenkt.

**Folgerungen:** Bei A baut Clara den Ausschnitt zurück, neues Vergleichsbild an dich; danach Handypunkt im Sammelbuild: A56, Takt frei, Wald 9/12 und 11/19, Bildrate „Kopieren“.

Antwort: …
