# Geprüfte alte Zweige

Zweck (Chef 23.12., 15:34, im Chat an Sokrates): „Dann packt er wenigstens in die Zweige irgendeine Datei rein nach dem Motto, ist schon überprüft, vom und beschlossen, nicht übernehmen. Weil das machen wir alle 2 Wochen oder alle Woche und dann stellen wir jedes Mal wieder die gleichen Dinger fest.“

Umsetzung: eine Liste hier auf `main` statt einer Datei je Zweig (es gibt über 1700 Zweige; gelöscht wird nach `CLAUDE.md` keiner).

Regel für jede Aufräumrunde:
- Zuerst diese Liste lesen. Ein Zweig, der hier steht und dessen Spitze noch dieselbe ist, wird nicht noch einmal geprüft und dem Chef nicht noch einmal vorgelegt.
- Hat sich die Spitze geändert, gilt der Eintrag nicht mehr.
- Jeder neu geprüfte Zweig bekommt hier eine Zeile: Zweig, Spitze, Datum der Prüfung, Beschluss, Wort des Chefs.

| Zweig | Spitze | letzter Commit | geprüft | Beschluss | Wort |
|---|---|---|---|---|---|
| `claude/zeno-1068-ring` | `d6c9ce258f` | 23.11. | 23.12. | nicht übernehmen | Chef 23.12.: „Ring beim Anspringen aus meiner Sicht, wenn du schon sagst, passt eigentlich nicht mehr zum heutigen Kampf, dann rauslassen.“ |
| `claude/tom-1650-stiefel` | `6ab87322b6` | 18.11. | 23.12. | nicht übernehmen | Chef 23.12.: „Hose am Stiefel ist völlig unwichtig, das können wir echt wegschmeißen.“ |
| `claude/technik-1270.6-stufe` | `fa3722f1d7` | 29.11. | 23.12. | ruht; beim Technikpaket (Grafik am A56) einmal mit ansehen, sonst nicht | Empfehlung Sokrates, kein Chefwort nötig (Einmessen ist auf `main`, der Zweig verfeinert nur) |
| `claude/tom-453-2-nachrennen` | `6a1808e1cd` | 04.11. | 23.12. | übernommen als `claude/sokrates-atmen-nachrennen` (`099f0fb968`); der alte Zweig ist damit erledigt | Chef 23.12.: „Ja, setz das mal so um mit Nummer 2.“ |
| `claude/gemini-mass-stehen` | `06b1d3f521` | 25.12. | 29.12. | nicht übernehmen: Wegsuche ist auf `main` gleich gut gelöst; Rest (`im_rand`) steht im Gesamtprojektplan | technisch, kein Chefwort nötig (gemessen, Bello) |

Die große Zählung aller Zweige (Zwickau, 22.12.) liegt außerhalb des Repos in `C:\Bornim\ergebnisse\alte-zweige\zweige.md`: Zweige ohne eigene Commits oder mit Inhalt schon auf `main` brauchen keine Prüfung.
