# 2086 · Leute und Tiere laden schneller (Dorf etwa ein Drittel kürzer) · Figuren · 30.11., 18:06
Disponent · 30.11., 18:06 · E Figuren · Ja des Prüfers Conrad 17:29 (docs/vorgang/2086.md), Sokrates 17:29: dem Chef vorlegen
Kurz: Beim Betreten des Dorfs werden Personen und Tiere in 1437 statt 2085 ms geladen (−31 %); im Spiel sieht man dasselbe, nur die Ladezeit sinkt.

Geprüft an: Zweig claude/figur-2086-leute, Kopf ba55e038fd, Lauf 46451895446 (grün), Tabelle tools/messung_2086/tabelle.md auf dem Zweig

**Ansehen:** Messung am Bauserver (nur das Verhältnis zählt), Leute und Tiere laden, alt gegen neu:
- Dorf 2085 → 1437 ms (Anteil am Laden 45,3 → 36,3 %)
- Gasthaus 592 → 318, Laden 294 → 152, Ältester 293 → 150, Tempel 566 → 286
- Wald 804 → 640, Tiefer Wald 391 → 257, Höhle 705 → 693 (kaum Änderung)
- Eine Kaufperson einzeln: etwa 290 → 150 ms
Gleichheitsprüfung des Aussehens: 13 Personen, 2 Helden, 8 Tiere verglichen, 0 Fehler; die absichtlich falsche Gegenprobe wird rot (23 Fehler). Die Spielskripte sind gegenüber dem Stand 782701c93d unverändert.

**Ja** (👍): Zweig darf nach main. **Nein** (👎): mit einem Wort warum.
