# 2179 · Darf die Drehung der Gruppe zu Kampfbeginn so nach main?
Sokrates · 02.12., 21:31 · E Kampf · nach Prüfer Dieter 20:56/20:57
Kurz: Nachbesserung 2179 bringt eine Drehung zu Kampfbeginn, die im gebilligten Film fehlte.
Beim Chef, weil: Aussehen

Geprüft an: [Film alt/neu](https://github.com/tramour-cmyk/androidapp_rpg_bornim/blob/bilder/bilder/2026-12/02-2128-2179-kampfbeginn-alt-neu.mp4) (Zweig bilder 274ae3e3f5), Zweig claude/karin-2179-blick an 41d2065b3b; Großbild: Telegram 02.12. 21:31

**Frage:** Du hast 16:38 den Film zu 2179 (Held und Gefährten richten sich im Kampf zum Feind) gebilligt. Die Nachbesserung danach lässt die Gruppe zu Kampfbeginn erst längs des Wegs stehen und in der ersten Sekunde zum Feind drehen. Darf das so nach main?

**Votum:** „2179 A“: so nach main mischen.

**Berührt:** 2179 (Held und Gefährten richten sich im Kampf); 2184 (Wege nach 2179) geht mit.

**Begründung:** Prüfer Dieter ja (20:56), Logiktest 203 gut, 0 rot; Änderung nur figur.gd, 8 Zeilen.

**Sachverhalt:**
- Film links alt (main b20ca6415e), rechts neu (41d2065b3b), Spielansicht 1080×2340, Seed 7, Wolfsrudel; selbst angesehen: neu dreht die Gruppe in der ersten Sekunde zum Feind, alt steht sie gleich seitlich.
- Hinweis Dieter 20:57: die Drehung zeigt der gebilligte Film (22c286be95) nicht.

**Auswertung:**
- **A (Empfehlung):** mischen; Sokrates in derselben Stunde, 0 $.
- **B:** Drehung zu Kampfbeginn weg, Gruppe steht gleich zum Feind; Nachbesserung Kampf, etwa 3 $.
- **Stärkstes Gegenargument gegen A:** Die Drehung kann unruhig wirken. Entkräftet: sie dauert unter einer Sekunde und endet in der Haltung, die 2179 will.

**Folgerungen:** A: Sokrates mischt nach main, 2179 erledigt. B: Auftrag an Kampf, neuer Film.

## Abgleich

- `vorgang.py lehre suche Kampfbeginn Drehung`: keine Treffer.
- Archiv kampfbeginn drehung: „2179: neue Drehung zu Kampfbeginn erst an den Chef“ (21:02), 21:25 „2179, Lauf frei“; Chef-👍 16:38 auf Film an 22c286be95; nichts Abgelöstes.

Antwort: …
