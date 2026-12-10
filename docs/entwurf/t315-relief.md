# Gemeinsam · Build 315 · Testbuild Relief im Figuren-Shader
Gemeinsam · Ludwig · 10.12., 16:50 · [APK](https://github.com/tramour-cmyk/androidapp_rpg_bornim/actions/runs/48585712090/artifacts/16425256654)

Gegengelesen: Chef 08.12., 19:25 über Sokrates („Die Prüffragen landen wie immer direkt im Testbuild … Ich lese nichts extra, also kein Entwurf zum Gegenlesen an mich“); Testfragen im Testbuild (Chef 09.12., 19:29); einen Prüfer gibt es nicht (CLAUDE.md 8).

Testbuild aus `claude/project-thread-i1x66q` (main 0138132 und Relief im Figuren-Shader; Chef 👍 10.12., 16:02 zum Bild). Ergebnis des Chefs am A56, 10.12., 19:50: 315.1 bis 315.4 ✓; das Ruckeln im Kampfort kommt nicht vom Relief (mit Relief 20 bis 21 Bilder/s, ohne 19 bis 20). Nach dem Test geändert: Relief dunkelt nur noch ab, Reliefbilder 512 statt 1024, Haar-Relief richtig herum. Neu: Haut, Stoff und Fell der gekauften Figuren zeigen Falten und Muskeln, ohne Glanz. Im Reiter „Test“ unter „Anzeigen“ gibt es den Schalter „Relief“ (an, aus) neben „Schatten“.

Ein Weg: über den letzten Build installieren; am A56 im Reiter „Test“ zuerst „Bildrate“ anschalten, dann je Zeile → „Lage herstellen“.

| # | Team | Nr. | Art | Wo und wie | Passt | Falsch |
|---|---|---|---|---|---|---|
| 315.1 | Held | 4.4 | Handy | Zeile 315.1 → „Lage herstellen“ (Dorf, 12 Uhr); zu Bram und anderen Leuten gehen, nah heranzoomen | Hemden, Hosen und Leder haben Falten und wirken plastisch, nichts glänzt, nichts flimmert | Figuren glatt wie Kunststoff, fleckig, oder es flimmert |
| 315.2 | Held | 4.4 | Handy | Wie 315.1; die Zahl „Bilder/s“ ablesen, dann im Reiter „Test“ den Schalter „Relief“ ausschalten, zurück und wieder ablesen | Die Bildrate ist mit Relief gleich oder höchstens ein, zwei Bilder niedriger | Mit Relief deutlich weniger Bilder je Sekunde oder es ruckelt |
| 315.3 | Kampf | 4.4 | Handy | Zeile 315.3 → „Lage herstellen“ (Probekampf Krogg); Krogg ansehen, Bildrate im Kampf beachten | Krogg hat Muskeln an Brust, Bauch und Beinen und wirkt bedrohlicher; der Kampf läuft flüssig | Krogg glatt wie vorher, oder der Kampf ruckelt |
| 315.4 | Kampf | 4.4 | Handy | Zeile 315.4 → „Lage herstellen“ (Probekampf Wolfsrudel, mit Kerben); einen Kampf spielen | Wölfe und Held sehen sauber aus, der Kampf läuft flüssig wie in Build 314 | Flecken, Flimmern oder Ruckeln |

## Lagen

- 315.1: ort=village:17:13:UP uhr=12:00
- 315.3: probe=KROGG
- 315.4: probe=WOLVES kerben
