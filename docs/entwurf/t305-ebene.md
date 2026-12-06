# Kampf · Build 305 · Version folgt · Testbuild Ebene (2188.4: 3D spielt nur ab)
E Kampf · Kampf (Handy 2188.4, 863, 950, 2065) · 06.12., 10:12 · [APK bornim-0.348.672-build-305.apk](https://github.com/tramour-cmyk/androidapp_rpg_bornim/actions/runs/47632144167/artifacts/15983891063)
Rot, bekannt, nicht melden: biss_1284 – Lücke der Zähne knapp über der Grenze; wolf_mess_438 – 2 Befunde; dreh_2065 – Ratten nach dem Biss quer; drehschritt_2199 – Held dreht im Stand ohne Schritte; abstand_567 und anmarsch_506_1 – Startpunkt „hinten allein“ verdeckt (offen bis zum vermessenen Rand)

Gegengelesen: Chef 06.12. (Fragen im Chat vorgelegt, „Ja zu beiden“); einen Prüfer gibt es nicht (CLAUDE.md 8).

Testbuild aus `claude/chroniken-3d-playback-ekjqb0` (Stand und offene Punkte: `docs/vorgang/2188.4.md`, Stand 06.12.). Die 2D-Ebene rechnet Plätze, Wege und Angriffe, das 3D spielt nur ab (Chef 05.12.).

Ein Weg: über Build 304 installieren; im Reiter „Test“ je Zeile → „Lage herstellen“, dann auf Automatik kämpfen lassen und zusehen.

| # | Team | Nr. | Art | Wo und wie | Passt | Falsch |
|---|---|---|---|---|---|---|
| 305.1 | Kampf | 2188.4 | Handy | Alle Stufen. Zeile 305.1 → „Lage herstellen“ (Probekampf Wolfsrudel); kämpfen lassen, bis jeder Wolf zweimal gebissen hat | Wölfe laufen mit Schritten heran, beißen den, an dem sie stehen, und setzen danach zwei Schritte ab | Ein Wolf gleitet, steht in einem anderen, oder beißt ins Leere |
| 305.2 | Kampf | 2188.4 | Handy | Alle Stufen. Zeile 305.2 → „Lage herstellen“ (Probekampf Wiedergänger); fünf Züge zusehen | Jeder Wiedergänger schlurft je Zug ein Stück näher, dazwischen sind die anderen dran | Man sieht lange am Stück einem Wiedergänger beim Heranschlurfen zu, oder einer geht rückwärts weg |
| 305.3 | Kampf | 2065 | Handy | Alle Stufen. Zeile 305.3 → „Lage herstellen“ (Probekampf Ratten); nach jedem Rattenbiss die Ratte ansehen | Nach dem Biss steht die Ratte wieder mit dem Kopf zum Helden | Die Ratte steht quer oder mit dem Rücken zum Helden (bekannt rot, trotzdem ansehen: wie oft) |
| 305.4 | Kampf | 950, 1041 | Handy | Alle Stufen. Zeile 305.4 → „Lage herstellen“ (Probekampf Wolfsrudel); wenn der Held dran ist, Platztausch mit dem Söldner wählen | Held und Söldner gehen nacheinander mit Schritten an den neuen Platz | Einer gleitet, beide laufen ineinander, oder keiner bewegt sich |
| 305.5 | Kampf | 863 | Handy | Alle Stufen. Zeile 305.5 → „Lage herstellen“ (Probekampf Ratten, Zug „reihe“); zusehen, wenn die hintere Ratte angreift | Die hintere Ratte geht nach vorn zum Angriff, die vordere rückt auf ihren Platz nach hinten | Beide bleiben, wo sie standen, oder die hintere greift durch die vordere hindurch an |
| 305.6 | Kampf | 2188.4 | Handy | Alle Stufen. Zeile 305.6 → „Lage herstellen“ (Probekampf Säureschnecke); warten, bis eine zweite Schnecke gerufen wird | Die gerufene Schnecke erscheint mit dem Blick zum Kampf und läuft niemandem quer in den Weg | Sie steht quer im Weg der anderen oder in einer Figur |

## Lagen

- 305.1: probe=WOLVES
- 305.2: probe=WIEDERGAENGER3
- 305.3: probe=RATS
- 305.4: probe=WOLVES
- 305.5: probe=RATS zug=reihe
- 305.6: probe=SLUGS

## Ergebnis

Chef 06.12., 13:3x:
- 305.1 ✓
- 305.2 ✓
- 305.3 ✓
- 305.4 ✗ Kein Söldner zum Platztauschen da. Bin allein! (Fehler der Prüfliste: Lage ohne `soeldner=`; nächster Build mit `soeldner=*`)
- 305.5 ✓ siehe Chat (umzingeln den Helden, kein sinnloses Zurücklaufen)
- 305.6 ✓

Funde im Chat (Stand in `docs/vorgang/2188.4.md`): mittleres Tier (Ratten, Wölfe) dreht sich beim eigenen Zug 360°; vordere Ratte dreht vor dem Angriff um, Schritt zurück, wieder vor; geteilte Schnecke erscheint ohne sichtbaren Ursprung.
