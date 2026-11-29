# 2028 · Sind Rowenas Handgelenke jetzt ohne fast schwarze Flecken?
Disponent · 29.11., 10:35 · E Figuren · Ja des Prüfers 10:32 zu 2028-Ü10

[Bild von 29.11., 11:48](https://github.com/tramour-cmyk/androidapp_rpg_bornim/blob/bilder/2026-11/29-1148-2028-Sokrates.png) (eingetragen von meldung.sh, Sokrates)

[Bild von 29.11., 10:33](https://github.com/tramour-cmyk/androidapp_rpg_bornim/blob/bilder/2026-11/29-1033-2028-Disponent.webp) (eingetragen von meldung.sh, Disponent)

Kurz: Vorher hatte Rowena (und Thessa) an beiden Handgelenken fast schwarze Flecken; am Zweig sind sie weg, Hautfarbe, Ärmel und Tusche sonst gleich.

**Frage:** Sehen Rowenas Handgelenke so richtig aus (alt oben, neu unten, Spielkamera in Handygröße, Stehen von vorn, Ausschnitte 3-fach)?

**Votum:** „2028 ja“: Zweig claude/figur-2028-handgelenk (Spitze 036cbcc24, Merge main 0c50bc6d9) nach `main`, nach deinem 👍 mischt Sokrates.

**Bild:** `docs/chefsache/bilder/2028-{rowena,thessa}-handgelenk-altneu.webp` auf dem Zweig claude/figur-2028-handgelenk.

**Berührt:** 2028 (Figur), Kaufkleid aller 31 Figuren (`kauf_kleid.py` Schritt 7)

**Begründung:** Fund Prüfer 25.11. (1654-Ü11). Chef 28.11., 14:20: Bild in Spielkamera und Handygröße statt Build.

**Sachverhalt:**
- Ursache hohle Hand (`kauf_kleid.py` Schritt 7), behoben; Test handgelenk_2028 über 31 Figuren: main 398 Bildpunkte und 10 Fehler (Rowena 58, Thessa 82), Zweig 16 Bildpunkte, 0 Fehler.
- tools/t logik am Zweig 193 gut, 0 rot; Prüfer hat beide Bilder selbst angesehen.

**Auswertung:**
- **A (Empfehlung):** Zweig nach `main`, keine weiteren Kosten.
- **B:** nochmals ändern, wenn das Bild dir nicht gefällt.
- **Stärkstes Gegenargument gegen A:** der Test zählt noch 16 Bildpunkte in der Hand (Fehler 0, im Spielraum).

**Folgerungen:** Bei „ja“ mischt Sokrates den Zweig nach `main`; bei „nein“ geht dein Wort wörtlich als Rückläufer an 2028.

Antwort: …
