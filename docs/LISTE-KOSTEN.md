# Kosten je Bereich, Tag und Woche (651)

Erzeugt 09.12., 15:46 mit `python3 tools/kostenbericht.py` (nicht von Hand ändern; neu erzeugen). **Schätzung**, keine Rechnung: API-Preis je Sitzung (`KOSTEN-GEBUCHT.tsv`) zu gleichen Teilen auf ihre Commits verteilt; Bereich aus dem Vorgang (feste Liste `tools/bereiche.py`), Tag aus dem Commit. Weg und Grenzen im Kopf des Werkzeugs.

**Gebucht:** 21.938 $ in 2637 Sitzungen · **über Commits zugeordnet:** 21.279 $ (97 %), davon 1.385 $ an Commits ohne Vorgangsnummer (Bereich nach Rolle) · davon 0 Ford-Sitzungen ohne Commit mit Sitzungszeile, 0,00 $, nach Startdatum auf „Betrieb“ (685) · **ohne Commit:** 122 Sitzungen, 660 $ (keinem Bereich zuzuordnen) · **Spalte „Kosten“ der Liste:** 21.942 $ in 1382 von 2702 Zeilen. Laufende Sitzungen zählen erst, wenn Ford sie beim Neustart bucht: der laufende Tag und die laufende Woche sind zu niedrig.

## Je Bereich und Teilbereich

| Bereich | geschätzt | Anteil | laut Liste |
|---|---|---|---|
| **E Entwicklung** | **13.698 $** | **64 %** | 12.456 $ |
| E Welt (Orte, Dorf, Wald, Höhle, Innenräume, Karten) | 969 $ | 5 % | 669 $ |
| E Figuren (Leute, Held, Monster, Tiere, Bewegungen) | 2.790 $ | 13 % | 2.519 $ |
| E Kampf (MARS, Kampfort, Einbau der Regeln) | 5.248 $ | 25 % | 5.012 $ |
| E Klang (Musik, Geräusche) | 112 $ | 1 % | 84,13 $ |
| E Oberfläche (Menüs, Fenster, Bedienung, Schrift) | 838 $ | 4 % | 535 $ |
| E Technik (Godot, Umzug, Build, Speichern, Werkzeuge der Teams) | 3.671 $ | 17 % | 3.557 $ |
| E Kataloge (Figuren-, Gegenstandskatalog, erzeugte Seiten) | 68,70 $ | 0 % | 80,50 $ |
| **G Gestaltung** | **969 $** | **5 %** | 893 $ |
| G Story (Handlung, Spieltexte, Englisch) | 310 $ | 1 % | 281 $ |
| G Stil (Aussehen, Licht, Farbe, Design) | 397 $ | 2 % | 375 $ |
| G Balance (Werte, Geld, Handel, Spielgefühl) | 262 $ | 1 % | 236 $ |
| G Regeln (Regelwerk BRS) | 0,00 $ | 0 % | 0,00 $ |
| **Q Qualität** | **266 $** | **1 %** | 219 $ |
| Q QS (Builds, Prüflisten, Rückläufer, Tests) | 158 $ | 1 % | 114 $ |
| Q QM (Prüfläufe, Kennzahlen, Diogenes) | 107 $ | 1 % | 105 $ |
| **B Betrieb** | **5.550 $** | **26 %** | 8.266 $ |
| B Steuerung (Ford, Starts, Guthaben, Kosten) | 1.187 $ | 6 % | 2.675 $ |
| B Abläufe (Regeln, Notizen, Vorrang, Chefsache) | 2.320 $ | 11 % | 3.176 $ |
| B Werkzeuge (Haken und Skripte unter tools/) | 2.044 $ | 10 % | 2.415 $ |
| **M Markt** | **397 $** | **2 %** | 108 $ |
| M Markt (Strategie, Geschäftsmodell) | 319 $ | 1 % | 59,62 $ |
| M Veröffentlichung (Release, Store) | 78,11 $ | 0 % | 48,20 $ |
| ? unbekannt | 398 $ | 2 % | 0,00 $ |

## Je Woche (Montag bis Sonntag)

| Woche | E Entwicklung | G Gestaltung | Q Qualität | B Betrieb | M Markt | zusammen | Spiel (E, G) | Qualität (Q) | Verwaltung (B, M) |
|---|---|---|---|---|---|---|---|---|---|
| 07.12.–13.12. | 327 $ | 1,93 $ | 18,85 $ | 6,17 $ | 2,17 $ | **467 $** | 329 $ (71 %) | 18,85 $ (4 %) | 8,34 $ (2 %) |
| 30.11.–06.12. | 1.614 $ | 22,65 $ | 0,86 $ | 383 $ | 13,60 $ | **2.119 $** | 1.637 $ (77 %) | 0,86 $ (0 %) | 397 $ (19 %) |
| 23.11.–29.11. | 1.101 $ | 18,30 $ | 9,04 $ | 663 $ | 14,00 $ | **1.908 $** | 1.120 $ (59 %) | 9,04 $ (0 %) | 677 $ (35 %) |
| 16.11.–22.11. | 1.338 $ | 176 $ | 37,57 $ | 1.862 $ | 41,32 $ | **3.493 $** | 1.514 $ (43 %) | 37,57 $ (1 %) | 1.903 $ (54 %) |
| 09.11.–15.11. | 3.243 $ | 316 $ | 109 $ | 1.362 $ | 62,54 $ | **5.100 $** | 3.559 $ (70 %) | 109 $ (2 %) | 1.424 $ (28 %) |
| 02.11.–08.11. | 2.295 $ | 76,45 $ | 28,51 $ | 458 $ | 72,52 $ | **2.940 $** | 2.372 $ (81 %) | 28,51 $ (1 %) | 530 $ (18 %) |
| 26.10.–01.11. | 2.489 $ | 172 $ | 13,69 $ | 412 $ | 50,55 $ | **3.141 $** | 2.661 $ (85 %) | 13,69 $ (0 %) | 463 $ (15 %) |
| 19.10.–25.10. | 1.290 $ | 186 $ | 47,93 $ | 403 $ | 140 $ | **2.107 $** | 1.476 $ (70 %) | 47,93 $ (2 %) | 543 $ (26 %) |
| 12.10.–18.10. | 0,00 $ | 1,14 $ | 0,57 $ | 1,71 $ | 0,57 $ | **4,00 $** | 1,14 $ (29 %) | 0,57 $ (14 %) | 2,29 $ (57 %) |

## Qualitätskosten je Woche: Prüfen gegen Nacharbeit (1739)

Prüfen = Kosten im Bereich Q ohne Nacharbeit; Nacharbeit = Commits nach einem „nein“ der Rückmeldungen (`docs/vorgang/`), zu Erstfunden des Chefs und Rückläufern, „Revert“ und Testpunkte, in jedem Bereich. Querschnitt, keine vierte Summe.

| Woche | Prüfen | Nacharbeit | zusammen | Anteil Nacharbeit | Anteil an der Woche |
|---|---|---|---|---|---|
| 07.12.–13.12. | 0,00 $ | 46,21 $ | **46,21 $** | 100 % | 10 % |
| 30.11.–06.12. | 0,35 $ | 671 $ | **671 $** | 100 % | 32 % |
| 23.11.–29.11. | 9,04 $ | 710 $ | **719 $** | 99 % | 38 % |
| 16.11.–22.11. | 32,06 $ | 239 $ | **271 $** | 88 % | 8 % |
| 09.11.–15.11. | 89,43 $ | 266 $ | **355 $** | 75 % | 7 % |
| 02.11.–08.11. | 26,22 $ | 74,47 $ | **101 $** | 74 % | 3 % |
| 26.10.–01.11. | 12,04 $ | 18,65 $ | **30,69 $** | 61 % | 1 % |
| 19.10.–25.10. | 43,29 $ | 108 $ | **151 $** | 71 % | 7 % |
| 12.10.–18.10. | 0,57 $ | 0,00 $ | **0,57 $** | 0 % | 14 % |

## Je Tag

| Tag | E Entwicklung | G Gestaltung | Q Qualität | B Betrieb | M Markt | zusammen | Spiel (E, G) | Qualität (Q) | Verwaltung (B, M) |
|---|---|---|---|---|---|---|---|---|---|
| Mi 09.12. | 51,40 $ | 0,00 $ | 0,00 $ | 0,00 $ | 0,00 $ | **85,14 $** | 51,40 $ (60 %) | 0,00 $ (0 %) | 0,00 $ (0 %) |
| Di 08.12. | 137 $ | 1,93 $ | 3,56 $ | 3,86 $ | 2,17 $ | **183 $** | 139 $ (76 %) | 3,56 $ (2 %) | 6,03 $ (3 %) |
| Mo 07.12. | 139 $ | 0,00 $ | 15,29 $ | 2,31 $ | 0,00 $ | **199 $** | 139 $ (70 %) | 15,29 $ (8 %) | 2,31 $ (1 %) |
| So 06.12. | 94,36 $ | 0,00 $ | 0,00 $ | 0,00 $ | 2,43 $ | **100 $** | 94,36 $ (94 %) | 0,00 $ (0 %) | 2,43 $ (2 %) |
| Sa 05.12. | 97,01 $ | 0,00 $ | 0,00 $ | 1,43 $ | 0,00 $ | **104 $** | 97,01 $ (93 %) | 0,00 $ (0 %) | 1,43 $ (1 %) |
| Fr 04.12. | 76,55 $ | 0,00 $ | 0,20 $ | 14,98 $ | 4,69 $ | **105 $** | 76,55 $ (73 %) | 0,20 $ (0 %) | 19,67 $ (19 %) |
| Do 03.12. | 350 $ | 0,21 $ | 0,00 $ | 19,92 $ | 0,00 $ | **377 $** | 350 $ (93 %) | 0,00 $ (0 %) | 19,92 $ (5 %) |
| Mi 02.12. | 338 $ | 20,55 $ | 0,51 $ | 104 $ | 0,22 $ | **475 $** | 359 $ (75 %) | 0,51 $ (0 %) | 104 $ (22 %) |
| Di 01.12. | 271 $ | 0,00 $ | 0,16 $ | 61,56 $ | 6,07 $ | **347 $** | 271 $ (78 %) | 0,16 $ (0 %) | 67,62 $ (20 %) |
| Mo 30.11. | 387 $ | 1,90 $ | 0,00 $ | 182 $ | 0,19 $ | **610 $** | 389 $ (64 %) | 0,00 $ (0 %) | 182 $ (30 %) |
| So 29.11. | 226 $ | 3,38 $ | 4,10 $ | 70,61 $ | 5,03 $ | **309 $** | 229 $ (74 %) | 4,10 $ (1 %) | 75,63 $ (24 %) |
| Sa 28.11. | 43,97 $ | 0,00 $ | 0,00 $ | 8,41 $ | 0,00 $ | **52,39 $** | 43,97 $ (84 %) | 0,00 $ (0 %) | 8,41 $ (16 %) |
| Fr 27.11. | 2,37 $ | 0,00 $ | 0,00 $ | 34,53 $ | 0,00 $ | **39,84 $** | 2,37 $ (6 %) | 0,00 $ (0 %) | 34,53 $ (87 %) |
| Do 26.11. | 135 $ | 0,00 $ | 1,44 $ | 141 $ | 0,00 $ | **289 $** | 135 $ (47 %) | 1,44 $ (0 %) | 141 $ (49 %) |
| Mi 25.11. | 379 $ | 4,36 $ | 2,19 $ | 153 $ | 0,18 $ | **572 $** | 384 $ (67 %) | 2,19 $ (0 %) | 153 $ (27 %) |
| Di 24.11. | 188 $ | 2,04 $ | 1,32 $ | 72,86 $ | 5,82 $ | **290 $** | 190 $ (65 %) | 1,32 $ (0 %) | 78,68 $ (27 %) |
| Mo 23.11. | 127 $ | 8,52 $ | 0,00 $ | 183 $ | 2,97 $ | **355 $** | 135 $ (38 %) | 0,00 $ (0 %) | 186 $ (52 %) |
| So 22.11. | 75,57 $ | 38,52 $ | 4,29 $ | 668 $ | 1,66 $ | **796 $** | 114 $ (14 %) | 4,29 $ (1 %) | 669 $ (84 %) |
| Sa 21.11. | 19,11 $ | 0,00 $ | 0,47 $ | 385 $ | 5,93 $ | **413 $** | 19,11 $ (5 %) | 0,47 $ (0 %) | 391 $ (95 %) |
| Fr 20.11. | 5,40 $ | 12,48 $ | 0,79 $ | 83,75 $ | 2,74 $ | **105 $** | 17,87 $ (17 %) | 0,79 $ (1 %) | 86,49 $ (82 %) |
| Do 19.11. | 31,74 $ | 0,00 $ | 3,30 $ | 105 $ | 7,98 $ | **150 $** | 31,74 $ (21 %) | 3,30 $ (2 %) | 113 $ (76 %) |
| Mi 18.11. | 315 $ | 11,48 $ | 2,75 $ | 233 $ | 5,45 $ | **580 $** | 327 $ (56 %) | 2,75 $ (0 %) | 238 $ (41 %) |
| Di 17.11. | 457 $ | 55,44 $ | 5,88 $ | 135 $ | 7,16 $ | **674 $** | 513 $ (76 %) | 5,88 $ (1 %) | 142 $ (21 %) |
| Mo 16.11. | 434 $ | 57,79 $ | 20,07 $ | 252 $ | 10,39 $ | **774 $** | 492 $ (64 %) | 20,07 $ (3 %) | 262 $ (34 %) |
| So 15.11. | 454 $ | 36,72 $ | 22,33 $ | 186 $ | 9,64 $ | **708 $** | 491 $ (69 %) | 22,33 $ (3 %) | 195 $ (28 %) |
| Sa 14.11. | 200 $ | 23,15 $ | 3,48 $ | 61,61 $ | 1,22 $ | **289 $** | 223 $ (77 %) | 3,48 $ (1 %) | 62,83 $ (22 %) |
| Fr 13.11. | 633 $ | 72,94 $ | 28,94 $ | 497 $ | 6,00 $ | **1.241 $** | 706 $ (57 %) | 28,94 $ (2 %) | 503 $ (41 %) |
| Do 12.11. | 617 $ | 91,35 $ | 17,28 $ | 135 $ | 8,10 $ | **873 $** | 708 $ (81 %) | 17,28 $ (2 %) | 143 $ (16 %) |
| Mi 11.11. | 762 $ | 46,62 $ | 3,22 $ | 209 $ | 18,06 $ | **1.040 $** | 809 $ (78 %) | 3,22 $ (0 %) | 227 $ (22 %) |
| Di 10.11. | 368 $ | 39,82 $ | 6,61 $ | 114 $ | 9,34 $ | **539 $** | 408 $ (76 %) | 6,61 $ (1 %) | 124 $ (23 %) |
| Mo 09.11. | 208 $ | 5,41 $ | 26,81 $ | 160 $ | 10,17 $ | **411 $** | 213 $ (52 %) | 26,81 $ (7 %) | 170 $ (41 %) |
| So 08.11. | 513 $ | 13,78 $ | 6,75 $ | 98,00 $ | 20,61 $ | **653 $** | 527 $ (81 %) | 6,75 $ (1 %) | 119 $ (18 %) |
| Sa 07.11. | 99,00 $ | 5,66 $ | 11,65 $ | 88,48 $ | 16,24 $ | **221 $** | 105 $ (47 %) | 11,65 $ (5 %) | 105 $ (47 %) |
| Fr 06.11. | 77,97 $ | 0,00 $ | 0,00 $ | 24,94 $ | 0,00 $ | **103 $** | 77,97 $ (76 %) | 0,00 $ (0 %) | 24,94 $ (24 %) |
| Do 05.11. | 114 $ | 0,00 $ | 0,00 $ | 33,98 $ | 0,84 $ | **149 $** | 114 $ (77 %) | 0,00 $ (0 %) | 34,82 $ (23 %) |
| Mi 04.11. | 469 $ | 10,96 $ | 1,31 $ | 54,46 $ | 16,98 $ | **559 $** | 480 $ (86 %) | 1,31 $ (0 %) | 71,44 $ (13 %) |
| Di 03.11. | 523 $ | 22,16 $ | 0,00 $ | 54,61 $ | 9,65 $ | **612 $** | 545 $ (89 %) | 0,00 $ (0 %) | 64,26 $ (11 %) |
| Mo 02.11. | 499 $ | 23,88 $ | 8,80 $ | 103 $ | 8,20 $ | **643 $** | 523 $ (81 %) | 8,80 $ (1 %) | 111 $ (17 %) |
| So 01.11. | 521 $ | 60,42 $ | 5,22 $ | 110 $ | 5,32 $ | **704 $** | 581 $ (83 %) | 5,22 $ (1 %) | 115 $ (16 %) |
| Sa 31.10. | 74,71 $ | 35,55 $ | 0,00 $ | 35,17 $ | 0,46 $ | **147 $** | 110 $ (75 %) | 0,00 $ (0 %) | 35,63 $ (24 %) |
| Do 29.10. | 157 $ | 3,47 $ | 0,00 $ | 19,46 $ | 2,58 $ | **183 $** | 161 $ (88 %) | 0,00 $ (0 %) | 22,04 $ (12 %) |
| Mi 28.10. | 631 $ | 15,14 $ | 0,00 $ | 51,29 $ | 11,46 $ | **708 $** | 646 $ (91 %) | 0,00 $ (0 %) | 62,75 $ (9 %) |
| Di 27.10. | 620 $ | 29,86 $ | 0,62 $ | 140 $ | 16,32 $ | **807 $** | 650 $ (81 %) | 0,62 $ (0 %) | 156 $ (19 %) |
| Mo 26.10. | 486 $ | 27,16 $ | 7,85 $ | 57,27 $ | 14,42 $ | **592 $** | 513 $ (87 %) | 7,85 $ (1 %) | 71,69 $ (12 %) |
| So 25.10. | 495 $ | 11,81 $ | 3,56 $ | 131 $ | 63,11 $ | **705 $** | 506 $ (72 %) | 3,56 $ (1 %) | 194 $ (28 %) |
| Sa 24.10. | 113 $ | 29,88 $ | 8,66 $ | 30,38 $ | 10,12 $ | **195 $** | 143 $ (73 %) | 8,66 $ (4 %) | 40,50 $ (21 %) |
| Fr 23.10. | 131 $ | 26,91 $ | 16,51 $ | 53,03 $ | 14,53 $ | **273 $** | 158 $ (58 %) | 16,51 $ (6 %) | 67,56 $ (25 %) |
| Do 22.10. | 134 $ | 55,17 $ | 2,13 $ | 46,92 $ | 5,22 $ | **247 $** | 189 $ (77 %) | 2,13 $ (1 %) | 52,14 $ (21 %) |
| Mi 21.10. | 155 $ | 10,79 $ | 2,91 $ | 84,09 $ | 24,84 $ | **278 $** | 166 $ (60 %) | 2,91 $ (1 %) | 109 $ (39 %) |
| Di 20.10. | 139 $ | 9,50 $ | 7,97 $ | 26,05 $ | 15,19 $ | **198 $** | 148 $ (75 %) | 7,97 $ (4 %) | 41,24 $ (21 %) |
| Mo 19.10. | 123 $ | 41,61 $ | 6,19 $ | 31,06 $ | 6,79 $ | **212 $** | 165 $ (78 %) | 6,19 $ (3 %) | 37,85 $ (18 %) |
| So 18.10. | 0,00 $ | 1,14 $ | 0,57 $ | 1,71 $ | 0,57 $ | **4,00 $** | 1,14 $ (29 %) | 0,57 $ (14 %) | 2,29 $ (57 %) |

## Vorgänge ohne Betrag in der Liste, geschätzt (1059 Vorgänge, 3.286 $)

| Vorgang | Bereich | geschätzt | Titel |
|---|---|---|---|
| 4 | E Welt | 260 $ | Glühwürmchen fest, treibende Blätter |
| 2 | E Figuren | 82,43 $ | Waffe verstaut (auf der Karte geschultert bzw. am Rücken) |
| 1 | E Welt | 48,85 $ | Regen, Wetterleuchten mit Donner |
| 3 | E Figuren | 40,81 $ | Garrick hockt, schürt, döst (3a weich) |
| 1892 | B Werkzeuge | 38,16 $ | Von Sokrates (1727 Lauf 3 Disponent L1): lauf.py setzt bei START die S |
| 1727h | B Abläufe | 29,64 $ | Rückfrage Sokrates (1727): Umschalten ohne bestandenen Falltest, sobal |
| 557a | E Oberfläche | 25,74 $ | Rückfrage: senkrechte Lage auf Fenstern und Schirmen, mittig, oben ode |
| 341 | B Abläufe | 25,01 $ | Zielvereinbarung Perikles bis zum Marktstart: sechs messbare Ziele, ge |
| 1025 | E Kampf | 20,64 $ | Von Sokrates (Chef 12.11., 10:25–10:28, Build 278): zwei Kämpfe zuglei |
| 416.6 | E Technik | 20,60 $ | Spuren des Helden, auch bei Regen |
| 717 | E Kampf | 18,99 $ | Kampf: Gegner zeigt dem Helden nie den Rücken, außer auf der Flucht; n |
| 15 | B Abläufe | 18,67 $ | Offen-Liste entschlacken, Archiv, Themenliste (heute Vorräte, 98) |
| 453a | E Kampf | 18,09 $ | Rückfrage: Wolfsatem aus der Kampfkamera sichtbar machen, A/B/C |
| 5 | E Welt | 17,81 $ | Dorf draußen, Dorfbewohner als Puppen |
| 756.1 | E Oberfläche | 17,73 $ | Zeichen für Schlecht: Chef 13.11., 13:45 „756.1 voller Punkt wie in 3, |
| 19 | E Kampf | 17,66 $ | Zeitablauf der Kampfbewegungen (19e Beispiel) |
| 493 | E Kampf | 17,43 $ | Kampforte Wald: Waldrand, Teich, Baum, Felsen, Steinkreis (Orte O9; Wo |
| 14 | B Werkzeuge | 15,48 $ | Neustart-Haken (Gesprächsgröße, dazu Größenwarnung für die Vorräte) |
| 574 | E Technik | 14,76 $ | Laufprotokoll Build 257 (Handy): „Lambda capture … was freed“ dreimal, |
| 644a | E Kampf | 14,42 $ | Rückfrage: Mindeststufe zum Tragen, Stärke je Gegenstandsstufe, Abstan |
| 277 | B Abläufe | 14,31 $ | Bilder der Chefsache gehen beim Push von selbst nach Telegram (Chef 21 |
| 296.3 | E Kampf | 13,90 $ | MARS-Schmuck: Todesschrei, Flucht/Zerfall, Zustände gezeichnet, Sieger |
| 24 | E Oberfläche | 13,61 $ | Animationen fehlen nach Start/Kartenwechsel; Zwischenbildschirm für Or |
| 1146 | B Abläufe | 13,60 $ | Von Jerry (1025): probelauf.py zählt auch ein Testprogramm ohne Bildbe |
| 560 | E Figuren | 12,95 $ | Monster auf der Karte drehen sich zum Helden, wenn sie ihn wahrnehmen, |

Weitere 1034 unter 25 Plätzen; ganz ohne Commit und ohne Betrag: 261 Zeilen.

## Abgleich Liste gegen Schätzung (größte Abweichungen)

Liste 21.942 $, gebucht 21.938 $: die Liste bucht eine Sitzung auf die Vorgänge ihres Titels (mehrere zu gleichen Teilen), die Schätzung nach Commits; Beträge aus der Zeit vor `KOSTEN-GEBUCHT.tsv` oder doppelt gebuchte erscheinen nur in der Liste.

| Vorgang | Liste | geschätzt | Liste minus Schätzung |
|---|---|---|---|
| Betrieb | 2.420 $ | 932 $ | +1.488 $ |
| 1574 | 345 $ | 5,18 $ | +340 $ |
| 1727 | 608 $ | 351 $ | +257 $ |
| 1961 | 185 $ | 9,63 $ | +175 $ |
| 1988 | 154 $ | 9,50 $ | +145 $ |
| 1019 | 114 $ | 7,26 $ | +107 $ |
| 284 | 146 $ | 42,66 $ | +103 $ |
| 383 | 99,45 $ | 12,03 $ | +87,42 $ |
| D29.3 | 85,12 $ | 0,57 $ | +84,55 $ |
| 1997 | 165 $ | 82,21 $ | +82,79 $ |
| 1642 | 8,04 $ | 88,73 $ | −80,69 $ |
| 620 | 79,98 $ | 6,73 $ | +73,25 $ |
| 1694 | 147 $ | 220 $ | −72,83 $ |
| 452 | 73,54 $ | 2,66 $ | +70,88 $ |
| 682 | 79,30 $ | 10,79 $ | +68,51 $ |

