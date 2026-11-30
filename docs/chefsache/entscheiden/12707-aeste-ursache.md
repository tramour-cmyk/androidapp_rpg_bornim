# 1270.7 · Sollen die übrigen Stoffe fern wieder wie früher gezeichnet werden, damit die fernen Äste im Tiefwald wie alt aussehen?
Heike · 30.11., 01:46 · E Technik · aus deinem Wort 29.11., 14:37 („1270.7 A“)

[Bild von 30.11., 01:52](https://github.com/tramour-cmyk/androidapp_rpg_bornim/blob/bilder/2026-11/30-0152-1270.7-Heike.webp) (eingetragen von meldung.sh, Heike)

[Bild von 30.11., 01:47](https://github.com/tramour-cmyk/androidapp_rpg_bornim/blob/bilder/2026-11/30-0146-1270.7-Heike.webp) (eingetragen von meldung.sh, Heike)

Kurz: Helle, dicke Äste im Tiefwald kommen nicht von den Blattkarten, sondern von den übrigen fern deckenden Stoffen.
Beim Chef, weil: Aussehen

Geprüft an: Zweig `claude/technik-1270.7-texturen-laub`, Spitze `a6c60aab8`; Beleglauf und zwei Messläufe am Rechner 30.11., 01:20–01:43 (Lavapipe 540×1170, 12:00, Stufe Niedrig)

**Frage:** Du hast am 29.11. entschieden, dass die Blattkarten fern weiter ausschneiden (A). Das ist umgesetzt (Test rot `d98bcaae5`, grün `a6c60aab8`). Im Bild sind die fernen Äste im Tiefen Flüsterwald trotzdem weiter heller und dicker als im alten Stand. Zwei Messläufe zeigen: Die gepackten Texturen allein sehen aus wie alt; die übrigen Stoffe, die fern ohne Ausschneiden gezeichnet werden, machen die hellen Äste. Sollen diese übrigen Stoffe fern wieder wie früher gezeichnet werden?

**Votum:** „1270.7 A“: übrige Stoffe fern wieder wie früher; die gepackten Texturen bleiben.

**Berührt:** 1270.7 (Zweig), Sammelbuild mit Handypunkt A56; Rolle Technik.

**Begründung:** Ziel laut Auftrag: leichter am A56, ohne dass du einen Unterschied siehst. Der Unterschied kommt aus dem deckenden Zeichnen fern; der große Gewinn (Speicher) kommt aus den gepackten Texturen.

**Sachverhalt:**
- Bild `bilder/12707-tiefwald-a.webp`: oben alt gegen neu (`a6c60aab8`), ferne Äste neu hell und dick; Zeile 2 nur gepackte Texturen (wie alt), Zeile 3 nur deckend fern (helle Äste), jede Zeile links alt.
- Bild `bilder/12707-wald-a.webp`: Wald 11/19 alt gegen neu gleich, Unterschied nur ein Tier, das sich bewegt.
- Blattkarten je Gebiet (Beleglauf): Wald 2, Tiefwald 2 (Karte und deckender Zwilling); deckend ohne Ausschnitt: `39ddf9b06` je 1, neu 0. Kampfort 0 (dort setzt niemand `schnitt`).
- Texturspeicher aus den Formaten gerechnet, alt / `39ddf9b06` / neu: Wald 392 / 104 / 104 MB, Tiefwald 547 / 151 / 152 MB. Godot-Grafikspeicher (Lavapipe packt ASTC aus): Wald 529 / 469 / 470, Tiefwald 718 / 682 / 688 MB.

**Auswertung:**
- **A (Empfehlung):** übrige Stoffe fern wieder verwerfend wie früher; Bild wie alt, Speichergewinn bleibt; Gewinn an Grafikzeit durch frühe Tiefe fällt weg (misst nur das A56). Klein, ein Commit und ein Beleglauf.
- **B:** erst den Stoff suchen, der die hellen Äste macht, und nur ihn zurücknehmen; mehr Gewinn, aber eigener Auftrag mit Suche.
- **Stärkstes Gegenargument gegen A:** Der Zeichengewinn wurde nie am A56 gemessen; vielleicht wäre er groß, dann lohnt B.

**Stellungnahme Sokrates (30.11., 01:52):** stimmt, A. Stärkstes Gegenargument: der Zeichengewinn ist nur auf dem Rechner geschätzt, nie am Handy gemessen; B lohnt erst, wenn das Handy ihn zeigt. Widerspruch zu Entschiedenem: keiner (dein „1270.7 A“ vom 29.11. betraf nur die Blattkarten). Kosten: ein Commit, ein Beleglauf. Bild beschriftet nachgereicht (01:52), selbst angesehen: Zeile 2 (nur gepackte Texturen) wie alt, Zeile 3 (nur deckend fern) helle Äste; das stützt A. Empfehlung: A, Bild wie alt, Speichergewinn (Wald 392 → 104 MB) bleibt.

**Folgerungen:** Nach A: Technik nimmt Nr. 3 fern zurück, ein Beleglauf, Bild an dich, dann Sammelbuild mit Handypunkt. Nach B: neuer Auftrag Technik.

Antwort: …
