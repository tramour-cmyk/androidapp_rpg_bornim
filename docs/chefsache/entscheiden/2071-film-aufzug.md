# 2071 · Kampfkamera weiter draußen: Ist dir das Bild so recht, und darf der Beleglauf starten?
Sokrates · 30.11., 02:30 · E Kampf · Laufanforderung Frieda (Kampf) 02:25, dritte Meldung ohne Abschluss (Obergrenze B)

[Film von 30.11., 02:31](https://cdn.jsdelivr.net/gh/tramour-cmyk/androidapp_rpg_bornim@film/20261130-023108-2071/2026-11/30-0231-2071-Sokrates.mp4) (eingetragen von meldung.sh, Sokrates)

[Film von 30.11., 02:30](https://cdn.jsdelivr.net/gh/tramour-cmyk/androidapp_rpg_bornim@film/20261130-023049-2071/2026-11/30-0230-2071-Sokrates.mp4) (eingetragen von meldung.sh, Sokrates)

Kurz: Die Kamera zieht nach deinem Wort 29.11., 17:53 auf das 1,65-Fache auf, jede Figur bleibt ganz im Bild, aber alle Figuren sind rund 40 % kleiner; Votum A: Bild so billigen, Beleglauf frei.
Beim Chef, weil: Aussehen; Obergrenze B

Geprüft an: https://github.com/tramour-cmyk/androidapp_rpg_bornim/blob/21e1b12c69/docs/entwurf/2071-alt-neu.mp4 (Film am Zweig claude/kampf-2071-arena an 21e1b12c6 (zeigt Code bbcafe607 = dfb4a2eda); Bild bilder/2071-alt-neu-bild190.webp (Bild 190 des Films, Spielbereich, links alt, rechts neu)

**Frage:** Du hast am 29.11., 17:53 gesagt: „Die Kamera zieht so weit auf, dass die ganze Arena im Bild ist. Ja, dann gehen wir halt ein bisschen weiter raus, damit die Wölfe besser sichtbar sind. Das Problem mit der Kamera lösen wir doch eh noch.“ Frieda hat gemessen, wie weit die Kamera dafür aufziehen muss, und es gebaut. Im Film (15 s, Wolfskampf, links alt, rechts neu) ist rechts jede Figur in jedem Bild ganz zu sehen, die Figuren sind aber deutlich kleiner. Ist dir das Bild so recht? Dann startet der eine Beleglauf mit allen Spieltests; den kann die Fachkraft ohne dein Wort nicht starten.

**Votum:** „2071 A“ (👍): Bild so gebilligt, vorläufig bis zum eigenen Kameravorhaben 1402 (Kamera); ein Beleglauf frei. Nach main fragt Sokrates danach eigens, mit dem Ergebnis des Beleglaufs.

**Berührt:** 2071 (Kampf), 2098 (Grabhund auf dem Heimweg, wartet auf 2071), 2046 und 2065 (bauen auf diesem Zweig), 709 (wartet auf 2071).

**Begründung:** Wie weit draußen die Kamera steht, ist Aussehen und gehört dir. Gemessen statt geschätzt: kleiner als das 1,53-Fache bleibt eine Figur nicht ganz im Bild.

**Sachverhalt:**
- Messung an 19 Probekämpfen mit 82 Figuren, Kaufmodelle: nötig das 1,53-Fache (Spinnenkampf, wolf1), gebaut 1,65 mit Rand; Bilder, in denen die Kamera eine Figur am Rand nachführen muss: vorher 4.192, nachher 0 von 9.500 (docs/entwurf/2071-beleg.md am Zweig, Frieda 01:52).
- Figuren im Bild rund 40 % kleiner (1/1,65; am Bild 190 nachgemessen: Ansgar etwa 180 → 110 Bildpunkte hoch).
- Prüfer Arne 02:27: Code und unveränderte Tests gesehen; Film erst Bild für Bild prüfen; Frieda hat das nachgeholt (Bild 150–230 je 5, 0–450 je 30): rechts alle fünf Figuren ganz.
- Beschriftung im Film rechts „wolf3 … linker Rand (gelb)“ gilt nur links: neu steht der Rudelplatz mittig links, nicht am Rand (Frieda 02:25).
- Spieltests gegen den letzten Gesamtlauf 603: neun besser oder gleich (darunter `dreh_2065` 2 → 1, `tausch_1041` 1 → 0); schlechter `wege_15894` 0 → 1 (Grabhund entfernt sich auf dem Heimweg vom Helden), als 2098 eigener Vorgang, weil der Auftrag den Heimweg sperrt.
- Kosten 2071: bisher 49,41 $ plus diese Fachkraft 8,35 $ (02:26) = 57,76 $; Rahmen des Arbeitsplaners nach deinem Wort 20:20: 69,41 $. Beleglauf und Abschluss etwa 2–3 $.

**Auswertung:**
- **A (Empfehlung):** Bild so, ein Beleglauf; danach Prüfer, dann nach main nur mit deinem Wort; rund 2–3 $.
- **B (👎):** so nicht: kein Beleglauf, 2071 ruht auf dem Zweig, das Spiel bleibt wie heute, bis das Kameravorhaben 1402 (Kamera) die Kamera neu löst (etwa eine Kamera, die mit dem Kampf mitgeht); kostet jetzt nichts. Eine kleinere Stufe ist kein Weg: unter dem 1,53-Fachen ist die Arena nicht mehr ganz im Bild (dein Wort 17:53).
- **Stärkstes Gegenargument gegen A:** Du sagtest „ein bisschen weiter raus“; 40 % kleiner ist mehr als ein bisschen, auf dem Handy werden Wölfe und Waffen klein. Entkräftet: Dein Wort verlangt zugleich die ganze Arena im Bild, das geht nur ab dem 1,53-Fachen; es gilt vorläufig bis 1402 (Kamera), dann wird die Kamera neu gelöst.

**Folgerungen:** A: Frieda startet den Beleglauf, Prüfer, dann kurze Frage zu main; 2098 danach. B: 2071, 2046, 2065, 2098 ruhen bis 1402 (Kamera).

## Abgleich

- Lehren: `vorgang.py lehre suche Kampfkamera` ohne Treffer; „Kamera“ nur R60 (Figur, Handfarbe), passt nicht; „Film“: R101 (Laufbremse zählt nicht gestarteten Lauf), R106 (Film Bild für Bild prüfen vor „fertig“; hier nachgeholt, Arne 02:27), R135 (458.3: „die Waffen sind wenige Pixel groß“; stützt das Gegenargument, darum ist es genannt).
- Archiv kampfkamera: 2071 B (29.11., 17:53, gilt, diese Vorlage setzt es um); 1284b D, Rattenbiss verdeckt (16.11., keine Kamerahebung, Fall für 1402 (Kamera)) und 1284a A, Biss sichtbar (16.11., Kamera frei oder wechselnd: Vorlage 1402 (Kamera)) passen zu B, nicht gegen A, weil 2071 B vorläufig bis 1402 (Kamera) gilt; 249 Teil 1 (20.10.) betrifft das alte Kampfsystem; 2071 A (12:45, Arena verkleinern) ersetzt durch 2071 B, nicht wieder angeboten.

Antwort: …
