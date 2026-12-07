# Kampf · Build 307 · Version folgt · Testbuild Kerben auf der Ebene, zweiter Anlauf (2188.4 C)
E Kampf · Kampf (Handy 2188.4) · 07.12., 07:27 · [APK Build 307 (Lauf rot an bekannten Tests)](https://github.com/tramour-cmyk/androidapp_rpg_bornim/actions/runs/47764020288/artifacts/16038069466)

Rot, bekannt, nicht melden: ausholen_1000, punkte_2147, tausch_2071, dreh_1072 (zur Sichtung nach dem Umbau); kerbe_930, kerbe_arena_2152, kerbe_rechnung_930 – messen noch die alte Feldrechnung (2,32 m je Feld) und den alten Start; aufruf_399 – Blende Überfall (wie auf main); dazu die bekannten aus 305: biss_1284, wolf_mess_438, dreh_2065, drehschritt_2199, abstand_567, anmarsch_506_1

Gegengelesen: Chef 07.12. (Fragen 307.1, 307.2, 307.3, 307.4 unverändert, gegengelesen 06.12., 22:41; Testbuild 307 „Ja“ 07.12.); einen Prüfer gibt es nicht (CLAUDE.md 8).

Testbuild aus `claude/build-307` (Stand `claude/chroniken-3d-playback-ekjqb0`; Stand und offene Punkte: `docs/vorgang/2188.4.md`). Die Kerben geben die Felder, die 2D-Ebene geht sie (ein Feld 3 Schritte, 2,1 m); Start nach der Arena (6,3 m, Überfall 4 m und seitlich). Im Spiel bleiben die Kerben aus; nur die Lage „mit Kerben“ schaltet sie für den Probekampf ein.

Neu seit 306: im Kerbensystem geht jede Figur sichtbar heran (307.1: die Wiedergänger standen im Bild am Start), Haltung (Wehr) schreibt eine Zeile in den Bericht. Ein Weg: über Build 306 installieren; im Reiter „Test“ je Zeile → „Lage herstellen“, dann kämpfen und zusehen.

| # | Team | Nr. | Art | Wo und wie | Passt | Falsch |
|---|---|---|---|---|---|---|
| 307.1 | Kampf | 2188.4 | Handy | Alle Stufen. Zeile 307.1 → „Lage herstellen“ (Probekampf Wiedergänger mit Kerben); Held und Söldner warten (Haltung), drei Züge zusehen | Die Wiedergänger kommen je Zug ein Stück näher und greifen erst in Zug 3 an | Ein Wiedergänger greift schon in Zug 1 oder 2 an, oder er kommt gar nicht heran |
| 307.2 | Kampf | 2188.4 | Handy | Alle Stufen. Zeile 307.2 → „Lage herstellen“ (Probekampf Wolfsrudel mit Kerben); im ersten Zug mit dem Held auf einen Wolf tippen; danach auf den Fußring unter dem Held sehen (drei Plätze am Goldstrich) | Der Held geht mit Schritten heran und greift erst im nächsten Zug an; im Fußring ist danach keine Kerbe mehr offen | Der Held gleitet, greift schon im ersten Zug an, oder im Fußring bleibt eine Kerbe offen |
| 307.3 | Kampf | 2188.4 | Handy | Alle Stufen. Zeile 307.3 → „Lage herstellen“ (Probekampf Wolfsrudel mit Kerben); dem Held eine Kerbe für den Gegenschlag lassen (Tipp auf den Helden, Klinge), dann zusehen, wenn ein Wolf heranläuft. Regel: DESIGN-GLUT.md 7 („kommt ein Gegner nah heran …, schlägt der Held vorher“) | Der Held schlägt zu, sobald der Wolf in seine Reichweite kommt, dort, wo der Wolf dann steht | Kein Gegenschlag, oder der Held schlägt ins Leere |
| 307.4 | Kampf | 2188.4 | Handy | Alle Stufen. Zeile 307.4 → „Lage herstellen“ (Probekampf Wolfsrudel mit Kerben); einen ganzen Kampf spielen | Der Kampf fühlt sich nicht zu lang an (Start jetzt 6,3 m, gerechnet etwa 4,9 statt 4,0 Runden) | Der Kampf zieht sich, zu viel Gehen vor dem ersten Biss |

## Lagen

- 307.1: probe=WIEDERGAENGER3 kerben
- 307.2: probe=WOLVES kerben
- 307.3: probe=WOLVES kerben
- 307.4: probe=WOLVES kerben

## Ergebnis

Chef 07.12., 13:37:

- 307.1 ✓ Wenn ich richtig gezählt habe, war es im 2. Zug, s. Chat (Kampf: Überfall aus Lage 306.3 war stehen geblieben; behoben 81f0612, mit Eröffnung normal Runde 3)
- 307.2 ✓
- 307.3 ✓
- 307.4 ✓
