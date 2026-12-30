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
| `claude/gemini-speer-zweihand-armbrust` | `3bb7a79b75` | 27.12. | 29.12. | **offen**, wird zuerst abgearbeitet | Beleg im Bestand vom 29.12. |
| `claude/gemini-zauber-vorwaermen-ladebild` | `2b48613dca` | 28.12. | 29.12. | dieser Weg verworfen (ändert `project.godot`, Test rot, Lichter fehlen); **die Arbeit bleibt offen**: Vorbereiten unter der Kampfblende, Release-Plan „Aussetzer beim ersten Zauber“ | technisch (Bello, 29.12.) |
| `claude/kassel-vorschlag-mana` | `35a6ab9e74` | 25.12. | 29.12. | **verworfen** (Chef 29.12., 👍 454514375 zu „Soll die Änderung wegbleiben?“): je 7000 Kämpfe ohne und mit Änderung, gegen Goblins schlechter, gegen Grak gleich; Nachbau `claude/bello-vorschlag-mana` `b3d08649e1` ebenso | keins nötig |
| `claude/gemini-bogen-ruhe` | `2ba46dfa1f` | 25.12. | 29.12. | **offen**, Gemini baut die Haltung auf heutigem `main` neu, Vergleichsbild an den Chef | noch keins |
| `claude/gemini-ladebild-rand` | `4b7ed0c0e4` | 27.12. | 29.12. | übernommen mit Mischung 32: ohne ihn werden Häuser und Bäume in neuen Außen-Ladebildern schwarz, im Spiel ändert er nichts | technisch, kein Chefwort nötig (Bello); neue Ladebilder nimmt der Chef einzeln ab |
| `claude/gemini-spinne-fix` | `5e9acc1513` | 27.12. | 29.12. | nicht mischen; Rest steht im Gesamtprojektplan | Beleg im Bestand vom 29.12. |
| `claude/gemini-ruhe-1` | `6701edb23f` | 27.12. | 29.12. | nicht mischen; Rest steht im Gesamtprojektplan | Beleg im Bestand vom 29.12. |
| `claude/gemini-ruhe-2` | `d8a743c83a` | 27.12. | 29.12. | nicht mischen; Rest steht im Gesamtprojektplan | Beleg im Bestand vom 29.12. |
| `claude/project-thread-laijyr` | `80d386bcf5` | 14.12. | 29.12. | nicht übernehmen | Beleg im Bestand vom 29.12. |
| `claude/stuttgart-wirkung-anzeige` | `441b23117c` | 26.12. | 29.12. | nicht übernehmen | Beleg im Bestand vom 29.12. |
| `claude/kassel-kampf-zwei-fehler` | `c8f659b307` | 27.12. | 29.12. | nicht übernehmen | Beleg im Bestand vom 29.12. |
| `claude/bello-technik-zwei` | `8d8e5bc9de` | 28.12. | 29.12. | nicht übernehmen | Beleg im Bestand vom 29.12. |
| `claude/gemini-zauber-vorwaermen` | `a757419b4d` | 28.12. | 29.12. | nicht übernehmen | Beleg im Bestand vom 29.12. |
| `claude/bello-helles-haar` | `06e808d12d` | 28.12. | 29.12. | nicht übernehmen | Beleg im Bestand vom 29.12. |
| `claude/gemini-kampf-reste36` | `3c55caede5` | 24.12. | 29.12. | überholt, Inhalt ist auf `main` | Beleg im Bestand vom 29.12. |
| `claude/gemini-stab-skelett-fix` | `013dff6f83` | 24.12. | 29.12. | überholt, Inhalt ist auf `main` | Beleg im Bestand vom 29.12. |
| `claude/mainz-kampftraenke-anzeige` | `d4e3c0abe2` | 24.12. | 29.12. | überholt, Inhalt ist auf `main` | Beleg im Bestand vom 29.12. |
| `claude/bello-sammel-23` | `4fcd01a27b` | 26.12. | 29.12. | überholt, Inhalt ist auf `main` | Beleg im Bestand vom 29.12. |
| `claude/gemini-ratten-333-1` | `e0b1a1bffb` | 26.12. | 29.12. | überholt, Inhalt ist auf `main` | Beleg im Bestand vom 29.12. |
| `claude/gemini-rapier-schwenk-333` | `189ac2e6e0` | 26.12. | 29.12. | überholt, Inhalt ist auf `main` | Beleg im Bestand vom 29.12. |
| `claude/gemini-ratten-egel-333` | `9da78af13b` | 26.12. | 29.12. | überholt, Inhalt ist auf `main` | Beleg im Bestand vom 29.12. |
| `claude/gemini-krogg-stamm-333` | `d9c3af9042` | 26.12. | 29.12. | überholt, Inhalt ist auf `main` | Beleg im Bestand vom 29.12. |
| `claude/gemini-spinne-gift-334` | `69ef1727e4` | 26.12. | 29.12. | überholt, Inhalt ist auf `main` | Beleg im Bestand vom 29.12. |
| `claude/rostock-name-bornim` | `090b1ddac9` | 28.12. | 29.12. | überholt, Inhalt ist auf `main` | Beleg im Bestand vom 29.12. |
| `claude/kassel-haltungsbogen-deckel` | `d49de503db` | 28.12. | 29.12. | überholt, Inhalt ist auf `main` | Beleg im Bestand vom 29.12. |
| `claude/fenja-1720-vordergrund` | `8cc43b3bd9` | 03.12. | 29.12. | übernommen, auf `main` mit Mischung 30 (`c3d109b14a`) | Chef 29.12., Daumen 454514378 |
| `claude/ulla-1973-waffenmodelle` | `cf9ce7d27d` | 26.11. | 29.12. | **offen**, nur Tests: `waffenmodelle_1973` kommt mit den fehlenden Waffenmodellen, vorher wäre er rot | technisch (Bello) |
| `claude/technik-1270.7-texturen-laub` | `948e5d97d0` | 30.11. | 29.12. | nicht mischen; Rest steht im Gesamtprojektplan | Beleg im Bestand vom 29.12. |
| `claude/jerry-709-1-film` | `d4a810daae` | 13.11. | 29.12. | nicht mischen; Rest steht im Gesamtprojektplan | Beleg im Bestand vom 29.12. |
| `claude/figur-2074-flanke` | `95ea7b5c18` | 30.11. | 29.12. | **überholt**: Flanke am heutigen Stand glatt, am Bild geprüft; behoben, weil Garricks Kleidung mit den neu gebauten Leuten ersetzt wurde (Chef 29.12., 19:48; am Code bestätigt: sein Modell kommt fertig aus dem Kaufrepo) | Beleg im Bestand vom 29.12. |
| `claude/jerry-1032-treffer` | `e97b7f6fe3` | 12.11. | 29.12. | **überholt**: enthält nur eine Messung; das Taumeln trat in sechs Kämpfen, drei mit Söldner, nicht mehr auf | Beleg im Bestand vom 29.12. |
| `claude/spike-1621-griff` | `560dc884bf` | 18.11. | 29.12. | nicht übernehmen | Beleg im Bestand vom 29.12. |
| `claude/jerry-1043-sprung` | `f13fab397f` | 13.11. | 29.12. | nicht übernehmen | Beleg im Bestand vom 29.12. |
| `claude/tom-861-umhang` | `69f81d519a` | 11.11. | 29.12. | nicht übernehmen | Beleg im Bestand vom 29.12. |
| `claude/figur-2121-modular` | `093416b3d0` | 30.11. | 29.12. | nicht übernehmen | Beleg im Bestand vom 29.12. |
| `claude/figur-2034-abzug` | `913deae333` | 30.11. | 29.12. | nicht übernehmen | Beleg im Bestand vom 29.12. |
| `claude/sokrates-1529-ausdauer` | `1654ca6e41` | 17.11. | 29.12. | nicht übernehmen | Beleg im Bestand vom 29.12. |
| `claude/jerry-4061-sim` | `2b32b6742d` | 08.11. | 29.12. | nicht übernehmen | Beleg im Bestand vom 29.12. |
| `claude/jerry-930-3-handgemenge` | `e387895238` | 11.11. | 29.12. | nicht übernehmen | Beleg im Bestand vom 29.12. |
| `claude/figur-2091` | `23072673a7` | 30.11. | 29.12. | überholt, Inhalt ist auf `main` | Beleg im Bestand vom 29.12. |
| `claude/berit-1708-blut` | `e7985b883a` | 26.11. | 29.12. | überholt, Inhalt ist auf `main` | Beleg im Bestand vom 29.12. |
| `claude/jerry-385-2-feuer` | `b11e60eaea` | 17.11. | 29.12. | überholt, Inhalt ist auf `main` | Beleg im Bestand vom 29.12. |
| `claude/jerry-1036-1-zustaende` | `2b757817d7` | 13.11. | 29.12. | überholt, Inhalt ist auf `main` | Beleg im Bestand vom 29.12. |
| `claude/spike-425-testmenue` | `9879679baa` | 01.11. | 29.12. | überholt, Inhalt ist auf `main` | Beleg im Bestand vom 29.12. |
| `claude/britta-1676-unterarm` | `21812d1fa5` | 30.11. | 29.12. | überholt, Inhalt ist auf `main` | Beleg im Bestand vom 29.12. |
| `claude/figur-2099-haar` | `85a416ed0d` | 30.11. | 29.12. | überholt, Inhalt ist auf `main` | Beleg im Bestand vom 29.12. |
| `claude/tuffy-453-1-held-atem` | `d88f06ab3a` | 02.11. | 29.12. | überholt, Inhalt ist auf `main` | Beleg im Bestand vom 29.12. |
| `claude/nele-2188.3-film` | `10611f555e` | 03.12. | 29.12. | überholt, Inhalt ist auf `main` | Beleg im Bestand vom 29.12. |
| `claude/technik-1484-geraete` | `6099b04dd7` | 29.11. | 29.12. | überholt, Inhalt ist auf `main` | Beleg im Bestand vom 29.12. |
| `claude/jerry-1068-ring` | `d49dbdaa53` | 13.11. | 29.12. | überholt, Inhalt ist auf `main` | Beleg im Bestand vom 29.12. |
| `claude/spike-455-1-baukasten` | `93ac50702c` | 01.11. | 29.12. | überholt, Inhalt ist auf `main` | Beleg im Bestand vom 29.12. |
| `claude/spike-458-3-waffen` | `7471eb2345` | 01.11. | 29.12. | überholt, Inhalt ist auf `main` | Beleg im Bestand vom 29.12. |
| `claude/gemini-egel-klemme-333` | `9746797875` | 26.12. | 29.12. | überholt, spätere Fassung auf `main` oder reine Liste | technisch, am Code nachgesehen (Bello) |
| `claude/gemini-332-5-querhieb` | `20d4085f8f` | 25.12. | 29.12. | überholt, spätere Fassung auf `main` oder reine Liste | technisch, am Code nachgesehen (Bello) |
| `claude/offenbach-nebel-ausweichen` | `04f7d54e54` | 25.12. | 29.12. | überholt, spätere Fassung auf `main` oder reine Liste | technisch, am Code nachgesehen (Bello) |
| `claude/bello-sammel-17` | `18ab1a4717` | 25.12. | 29.12. | überholt, spätere Fassung auf `main` oder reine Liste | technisch, am Code nachgesehen (Bello) |
| `claude/stuttgart-t335-liste` | `13f83e1c6f` | 29.12. | 29.12. | überholt, spätere Fassung auf `main` oder reine Liste | technisch, am Code nachgesehen (Bello) |
| `claude/sokrates-t332-liste` | `03969e78fb` | 23.12. | 29.12. | überholt, spätere Fassung auf `main` oder reine Liste | technisch, am Code nachgesehen (Bello) |
| `claude/bello-waffenzustand` | `33b9ec55d2` | 28.12. | 29.12. | überholt, spätere Fassung auf `main` oder reine Liste | technisch, am Code nachgesehen (Bello) |
| `claude/gemini-dreh-2065-flucht` | `e02c41e557` | 26.12. | 29.12. | **offen**: Ausnahme im Test, gelockerte Tests nur mit Chefwort | noch keins |
| `claude/stuttgart-fackel-flamme` | `66ecebfeab` | 29.12. | 29.12. | **verworfen** (29.12., Bello): neu eingebaut und gemessen, in Handygröße weder auf der Karte noch im Höhlenkampf noch im Ausrüstungsmenü ein deutlicher Unterschied | Bilder heute und neu angesehen, dem Chef gemeldet |

Die große Zählung aller Zweige (Zwickau, 22.12.) liegt außerhalb des Repos in `C:\Bornim\ergebnisse\alte-zweige\zweige.md`: Zweige ohne eigene Commits oder mit Inhalt schon auf `main` brauchen keine Prüfung.
