# 1570 · Umhang des Helden: Bleibt der Umhang wie heute, statt den Stand vom 23.11. zu übernehmen?
Sokrates · 30.11., 02:45 · E Figuren · aus deinem Wort 29.11., 20:20 („zu 1570 A“), Prüfer-Ja 02:42

[Bild von 30.11., 02:45](https://github.com/tramour-cmyk/androidapp_rpg_bornim/blob/bilder/2026-11/30-0245-1570-Sokrates-2.png) (eingetragen von meldung.sh, Sokrates)

[Bild von 30.11., 02:45](https://github.com/tramour-cmyk/androidapp_rpg_bornim/blob/bilder/2026-11/30-0245-1570-Sokrates.png) (eingetragen von meldung.sh, Sokrates)

[Bild von 30.11., 02:44](https://github.com/tramour-cmyk/androidapp_rpg_bornim/blob/bilder/2026-11/30-0244-1570-Sokrates.png) (eingetragen von meldung.sh, Sokrates)

Kurz: Der Stand vom 23.11. hat laut Test weniger Durchstechen (17 statt 70 Fehlerstellen), im Bild ist der Umhang aber ein schmaler Streifen mit Hemd an den Schultern; Votum A: nicht ins Spiel, 1570 endet.
Beim Chef, weil: Aussehen

Geprüft an: https://github.com/tramour-cmyk/androidapp_rpg_bornim/tree/811edf3969/docs/chefsache/bilder (Zweig claude/dana-1570-umhang an 811edf396, zehn Bilder, je Tracht Stehen und Kampf); drei davon hier: bilder/1570-wache-stehen.webp, bilder/1570-robe-stehen.webp, bilder/1570-wache-kampf.webp

**Frage:** Am 23.11. wurde der Umhang des Helden neu gebaut: Die Kleidung darunter hängt am Umhang, damit nichts durch den Umhang sticht. Du wolltest am Bild urteilen, ob dieser Stand ins Spiel kommt. Die Bilder zeigen je Tracht (Wache, Zauberlehrling, Klosterschüler, Wald, Bauer), Mann und Frau, Stehen und Kampf, links das heutige Spiel, rechts den Stand 23.11. Bleibt der Umhang wie heute? Achtung: 👍 heißt hier „bleibt wie heute“, anders als im Auftrag angekündigt (dort 👍 = Stand 23.11. ins Spiel); so steht die Empfehlung vorn.

**Votum:** „1570 A“ (👍): nicht ins Spiel; das Spiel bleibt wie heute, 1570 endet.

**Berührt:** 1570 (Figur), 1676 (hängt an 1570), 2099 (schwarzes Haar, eigener Vorgang).

**Begründung:** Im Bild wirkt der neue Umhang bei allen Trachten wie ein schmaler Streifen am Rücken; an den Schultern sieht man helles Hemd und braune Schulterstücke, an den Rändern Zacken. Der alte Umhang ist breit und fällt wie ein Umhang. Regel aus dem Lehrenbuch (R60): Widerspricht die Messung dem Bild, gilt das Bild.

**Sachverhalt:**
- Test `umhang_1570` (Durchstechen der Kleidung durch den Umhang, 50 Fälle): heute 70 Fehlerstellen, Stand 23.11. 17 (ein Fall kann mehrere haben); `durchstich_1631` 5 Fehler (Klosterschüler, Bauer W) (1570-beleg.txt am Zweig, 30.11., 01:51–01:59).
- Bilder selbst angesehen (Sokrates 02:43): Wache, Zauberlehrling Stehen von hinten: neu schmal, Arme und Schultern frei; Wache Kampf: neu Hemd an beiden Schultern; Klosterschüler Kampf: Zacken, Ursache belegt (Schulterstück und Hemd am Rand des schmaleren Umhangs, 1570-zacken-kloster.webp am Zweig).
- Alt hat ebenfalls Fehler: Wache Frau Kampf mit dunklen Streifen im Umhang.
- Prüfer Rita 02:42: kein Code geändert, Bilder richtig beschriftet, alle fünf Trachten Mann und Frau.
- Kosten 1570: 47,60 $ von 50 $.

**Auswertung:**
- **A (Empfehlung, 👍):** nicht ins Spiel, 1570 endet; Umhang bleibt wie heute; kostet nichts mehr.
- **B (👎):** Stand 23.11. ins Spiel (nach main); weniger Durchstechen, dafür schmaler Umhang mit Hemd an den Schultern in allen Trachten; behoben werden danach nur die Zacken, nicht der schmale Schnitt.
- **C (in Worten):** weder noch: der Umhang soll breit bleiben und trotzdem nicht durchstechen; neuer Bau, eigener Deckel, Weg offen (Kosten 1570 schon 47,60 $).
- **Stärkstes Gegenargument gegen A:** Der Test zählt heute viermal so viel Durchstechen, und auch alt zeigt Fehler (dunkle Streifen). Entkräftet: Die Fehler alt sind einzelne Momente, der schmale Umhang mit Hemd an den Schultern ist in jedem Bild jeder Tracht zu sehen.

**Folgerungen:** A: 1570 wird geschlossen, Zweig bleibt liegen; 1676 prüft der Arbeitsplaner neu. B: Sokrates mischt 940f611df nach main, die neuen Zacken gehen als eigener Vorgang an Figur.

## Abgleich

- Lehren: `vorgang.py lehre suche Umhang Tracht` ohne Treffer; R60 (Bild gilt vor Messung) ist oben genannt.
- Archiv umhang tracht: 1570 A, Umhang je Tracht (23.11., 07:08, der Bau, um den es hier geht); 488, Feinarbeit einfrieren (03.11., „20 Durchläufe für einen Umhang … verschwendete Rechenleistung“, stützt A); 376.1, Tracht je Herkunft gesehen (01.11., Trachten selbst gebilligt, unberührt).

Antwort: …
