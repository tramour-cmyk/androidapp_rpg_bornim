# Gemeinsam · Build 314 · 0.348.763 · Testbuild Nachtstücke, Morwen, Kampf in der Ebene, Last, Zwerg, Höhle laden
Gemeinsam · Anton · 10.12., 09:00 · [APK](https://github.com/tramour-cmyk/androidapp_rpg_bornim/actions/runs/48500800430/artifacts/16379039965)


Rot, bekannt, nicht melden (Lauf 48500800430): abstand_536, aufruf_399, blick_2179, wolf_mess_438, blende_2085, typen kerbbild.gd 74/65; kein Start- oder Absturztest rot.
Gegengelesen: Chef 08.12., 19:25 über Sokrates („Die Prüffragen landen wie immer direkt im Testbuild … Ich lese nichts extra, also kein Entwurf zum Gegenlesen an mich“); Testfragen im Testbuild (Chef 09.12., 19:29); einen Prüfer gibt es nicht (CLAUDE.md 8).

Testbuild aus `claude/project-thread-ql6vn4` (main 3d87ad56 und Samuels Zweig „Höhle schneller laden“ 67a43f3, noch nicht auf main). Neu seit 313: Nachtnebel, Irrlichter, Funken und Dreibein im Wald; Morwens weiße Scheibe behoben; Kampf: die Figuren schauen, wohin die Regeln sagen; Laufen unter Last Fassung B; Zwerg und Hügelvolk unterwegs ein Fünftel langsamer; Höhle lädt mit Vorlader und repariert die Pipeline-Ablage.

Ein Weg: über Build 313 installieren; mittags am A56 im Reiter „Test“ je Zeile → „Lage herstellen“ (314.1 bis 314.6); abends am Pico 314.7. Grafik: „Menü → System → Grafik“ auf Mittel oder Hoch für 314.1 bis 314.3 (Niedrig zeigt keine Effekte).

| # | Team | Nr. | Art | Wo und wie | Passt | Falsch |
|---|---|---|---|---|---|---|
| 314.1 | Ort | 4.3 | Handy | Grafik Mittel oder Hoch. Zeile 314.1 → „Lage herstellen“ (Garrick, 23 Uhr); zum Lagerfeuer und auf die Lichtungen gehen | Über Lichtungen und Wasser liegt dünner, kalter Nebel, unter den Bäumen keiner; am Feuer steigen Funken, daneben ein Dreibein mit Kessel; flüssig | Kein Nebel, Nebel als harte Fläche oder unter den Bäumen, Funken fehlen, es ruckelt |
| 314.2 | Ort | 4.3 | Handy | Grafik Mittel oder Hoch. Zeile 314.2 → „Lage herstellen“ (Tiefer Flüsterwald am Moor, 23 Uhr); nach rechts zum Moor schauen und hingehen | Über dem Moor schweben kalte Irrlichter (blau, grünlich, türkis), sie leuchten nicht auf die Umgebung; unheimlich, nicht niedlich | Keine Irrlichter, warme oder bunte Lichter, sie erhellen den Boden |
| 314.3 | Ort | 4.3 | Handy | Grafik Hoch. Zeile 314.3 → „Lage herstellen“ (Morwens Feuer, 23 Uhr); eine halbe Minute stehen, dann um das Feuer gehen | Kein weißes Blinken, keine weiße Scheibe, auch nicht oben links | Eine weiße Scheibe oder ein Blitz erscheint |
| 314.4 | Kampf | 2.3 | Handy | Zeile 314.4 → „Lage herstellen“ (Probekampf Wolfsrudel, mit Kerben); einen ganzen Kampf spielen und auf die Blicke achten | Jeder schaut zu dem Gegner, mit dem er kämpft; nach einem Fall dreht sich der Held mit Schritten zum nächsten; Wölfe drehen nicht sinnlos | Eine Figur schaut ins Leere, dreht sich auf der Stelle ohne Schritte oder zappelt hin und her |
| 314.5 | Ort | 4.4 | Handy | Zeile 314.5 → „Lage herstellen“ (Garrick, Tag, volle Vorräte: Last 94 von 40); in der Tasche Last prüfen, dann weit gehen und rennen, Ton an | Last rot; der Held geht zügig, vorgebeugt, keucht hörbar mit Pausen, rennen sieht nicht nach Zeitlupe aus und er hängt nicht in der Luft | Zeitlupe, Schweben, kein Keuchen oder Keuchen ohne Pause |
| 314.6 | Held | 4.4 | Handy | Hauptmenü → „Neues Spiel“ auf einem freien Platz, Volk Zwerg; im Dorf gehen und rennen | Kleine, ruhige Schritte, etwas langsamer als ein Mensch, nicht staksig oder trippelnd | Staksig, trippelt, oder so schnell wie ein Mensch |
| 314.7 | Ort | 4.1 | Handy | Am Pico. Zeile 314.7 → „Lage herstellen“ (Höhle), Menü → Speichern; App ganz schließen; „Weiter“; App ganz schließen; noch einmal „Weiter“; Menü → System → „Gerät zeigen …“ → „Kopieren“ und den Text an den Chef | Der Text hat die Zeilen „Weiter (cave)“ und „Pipeline-Ablage“; erstes Bild deutlich unter 6087 ms (Pico, 09.12.) | Eine der Zeilen fehlt, oder das erste Bild braucht wieder 6 s oder mehr |

## Lagen

- 314.1: station=Garrick uhr=23:00 ruhig
- 314.2: ort=deep_forest:31:30:RIGHT uhr=23:00 ruhig
- 314.3: ort=deep_forest:21:31:UP uhr=23:00 ruhig
- 314.4: probe=WOLVES kerben
- 314.5: station=Garrick uhr=12:00 vorraete ruhig
- 314.7: ort=cave:2:11:RIGHT

## Ergebnis
- 314.1 ✓
- 314.2 ✓
- 314.3 ✓
- 314.4 ✓
- 314.5 ✓
- 314.6 ✓ („elegant ist anders, aber passt“)
- 314.7 ✓ (Pico 0.348.763: Weiter (cave) erstes Bild nach 2777 ms statt 6087 ms, Ortsaufbau 2070 ms, Pipeline-Ablage gültig, 30 Bilder/s, keine Fehler; Chef 10.12., 20:05)

Chef 10.12., 11:38 im Chat (A56).
