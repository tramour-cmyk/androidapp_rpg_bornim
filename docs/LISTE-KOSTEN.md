# Kosten je Bereich, Tag und Woche (651)

**Stand der Quelle:** `docs/KOSTEN-GEBUCHT.tsv` aus `9a3f9d96eb` (18.12.2026). Datierte Momentaufnahme: wird nicht gegen die heutige Quelle geprüft.

Erzeugt 18.12., 14:36 mit `python3 tools/kostenbericht.py` (nicht von Hand ändern; neu erzeugen). **Schätzung**, keine Rechnung: API-Preis je Sitzung (`KOSTEN-GEBUCHT.tsv`) zu gleichen Teilen auf ihre Commits verteilt; Bereich aus dem Vorgang (feste Liste `tools/bereiche.py`), Tag aus dem Commit. Weg und Grenzen im Kopf des Werkzeugs.

**Gebucht:** 24.298 $ in 2743 Sitzungen · **über Commits zugeordnet:** 23.825 $ (98 %), davon 2.347 $ an Commits ohne Vorgangsnummer (Bereich nach Rolle) · davon 19 Ford-Sitzungen ohne Commit mit Sitzungszeile, 187 $, nach Startdatum auf „Betrieb“ (685) · **ohne Commit:** 103 Sitzungen, 472 $ (keinem Bereich zuzuordnen) · **Spalte „Kosten“ der Liste:** 21.942 $ in 1382 von 2702 Zeilen. Laufende Sitzungen zählen erst, wenn Ford sie beim Neustart bucht: der laufende Tag und die laufende Woche sind zu niedrig.

## Je Bereich und Teilbereich

| Bereich | geschätzt | Anteil | laut Liste |
|---|---|---|---|
| **E Entwicklung** | **15.901 $** | **67 %** | 12.456 $ |
| E Welt (Orte, Dorf, Wald, Höhle, Innenräume, Karten) | 1.236 $ | 5 % | 669 $ |
| E Figuren (Leute, Held, Monster, Tiere, Bewegungen) | 3.451 $ | 14 % | 2.519 $ |
| E Kampf (MARS, Kampfort, Einbau der Regeln) | 6.259 $ | 26 % | 5.012 $ |
| E Klang (Musik, Geräusche) | 140 $ | 1 % | 84,13 $ |
| E Oberfläche (Menüs, Fenster, Bedienung, Schrift) | 878 $ | 4 % | 535 $ |
| E Technik (Godot, Umzug, Build, Speichern, Werkzeuge der Teams) | 3.739 $ | 16 % | 3.557 $ |
| E Kataloge (Figuren-, Gegenstandskatalog, erzeugte Seiten) | 198 $ | 1 % | 80,50 $ |
| **G Gestaltung** | **1.023 $** | **4 %** | 893 $ |
| G Story (Handlung, Spieltexte, Englisch) | 311 $ | 1 % | 281 $ |
| G Stil (Aussehen, Licht, Farbe, Design) | 404 $ | 2 % | 375 $ |
| G Balance (Werte, Geld, Handel, Spielgefühl) | 265 $ | 1 % | 236 $ |
| G Regeln (Regelwerk BRS) | 42,97 $ | 0 % | 0,00 $ |
| **Q Qualität** | **394 $** | **2 %** | 219 $ |
| Q QS (Builds, Prüflisten, Rückläufer, Tests) | 286 $ | 1 % | 114 $ |
| Q QM (Prüfläufe, Kennzahlen, Diogenes) | 107 $ | 0 % | 105 $ |
| **B Betrieb** | **5.935 $** | **25 %** | 8.266 $ |
| B Steuerung (Ford, Starts, Guthaben, Kosten) | 1.436 $ | 6 % | 2.675 $ |
| B Abläufe (Regeln, Notizen, Vorrang, Chefsache) | 2.445 $ | 10 % | 3.176 $ |
| B Werkzeuge (Haken und Skripte unter tools/) | 2.054 $ | 9 % | 2.415 $ |
| **M Markt** | **413 $** | **2 %** | 108 $ |
| M Markt (Strategie, Geschäftsmodell) | 325 $ | 1 % | 59,62 $ |
| M Veröffentlichung (Release, Store) | 88,04 $ | 0 % | 48,20 $ |
| ? unbekannt | 159 $ | 1 % | 0,00 $ |

## Je Woche (Montag bis Sonntag)

| Woche | E Entwicklung | G Gestaltung | Q Qualität | B Betrieb | M Markt | zusammen | Spiel (E, G) | Qualität (Q) | Verwaltung (B, M) |
|---|---|---|---|---|---|---|---|---|---|
| 14.12.–20.12. | 685 $ | 41,30 $ | 57,76 $ | 20,20 $ | 6,06 $ | **810 $** | 726 $ (90 %) | 57,76 $ (7 %) | 26,26 $ (3 %) |
| 07.12.–13.12. | 1.836 $ | 13,99 $ | 74,09 $ | 65,38 $ | 12,10 $ | **2.020 $** | 1.850 $ (92 %) | 74,09 $ (4 %) | 77,48 $ (4 %) |
| 30.11.–06.12. | 1.614 $ | 22,65 $ | 8,06 $ | 435 $ | 13,60 $ | **2.105 $** | 1.637 $ (78 %) | 8,06 $ (0 %) | 448 $ (21 %) |
| 23.11.–29.11. | 1.101 $ | 18,30 $ | 13,93 $ | 704 $ | 14,00 $ | **1.908 $** | 1.120 $ (59 %) | 13,93 $ (1 %) | 718 $ (38 %) |
| 16.11.–22.11. | 1.340 $ | 176 $ | 38,38 $ | 1.880 $ | 41,32 $ | **3.493 $** | 1.516 $ (43 %) | 38,38 $ (1 %) | 1.922 $ (55 %) |
| 09.11.–15.11. | 3.243 $ | 316 $ | 110 $ | 1.441 $ | 62,54 $ | **5.178 $** | 3.559 $ (69 %) | 110 $ (2 %) | 1.503 $ (29 %) |
| 02.11.–08.11. | 2.296 $ | 76,45 $ | 28,51 $ | 464 $ | 72,52 $ | **2.947 $** | 2.373 $ (81 %) | 28,51 $ (1 %) | 537 $ (18 %) |
| 26.10.–01.11. | 2.489 $ | 172 $ | 13,69 $ | 449 $ | 50,55 $ | **3.177 $** | 2.661 $ (84 %) | 13,69 $ (0 %) | 499 $ (16 %) |
| 19.10.–25.10. | 1.294 $ | 186 $ | 47,93 $ | 469 $ | 140 $ | **2.174 $** | 1.480 $ (68 %) | 47,93 $ (2 %) | 609 $ (28 %) |
| 12.10.–18.10. | 0,00 $ | 1,14 $ | 0,57 $ | 1,71 $ | 0,57 $ | **4,00 $** | 1,14 $ (29 %) | 0,57 $ (14 %) | 2,29 $ (57 %) |

## Qualitätskosten je Woche: Prüfen gegen Nacharbeit (1739)

Prüfen = Kosten im Bereich Q ohne Nacharbeit; Nacharbeit = Commits nach einem „nein“ der Rückmeldungen (`docs/vorgang/`), zu Erstfunden des Chefs und Rückläufern, „Revert“ und Testpunkte, in jedem Bereich. Querschnitt, keine vierte Summe.

| Woche | Prüfen | Nacharbeit | zusammen | Anteil Nacharbeit | Anteil an der Woche |
|---|---|---|---|---|---|
| 14.12.–20.12. | 56,55 $ | 10,02 $ | **66,57 $** | 15 % | 8 % |
| 07.12.–13.12. | 57,35 $ | 54,19 $ | **112 $** | 49 % | 6 % |
| 30.11.–06.12. | 7,55 $ | 671 $ | **678 $** | 99 % | 32 % |
| 23.11.–29.11. | 13,63 $ | 710 $ | **724 $** | 98 % | 38 % |
| 16.11.–22.11. | 32,86 $ | 239 $ | **272 $** | 88 % | 8 % |
| 09.11.–15.11. | 89,43 $ | 266 $ | **355 $** | 75 % | 7 % |
| 02.11.–08.11. | 26,22 $ | 74,47 $ | **101 $** | 74 % | 3 % |
| 26.10.–01.11. | 12,04 $ | 18,65 $ | **30,69 $** | 61 % | 1 % |
| 19.10.–25.10. | 43,29 $ | 108 $ | **151 $** | 71 % | 7 % |
| 12.10.–18.10. | 0,57 $ | 0,00 $ | **0,57 $** | 0 % | 14 % |

## Je Tag

| Tag | E Entwicklung | G Gestaltung | Q Qualität | B Betrieb | M Markt | zusammen | Spiel (E, G) | Qualität (Q) | Verwaltung (B, M) |
|---|---|---|---|---|---|---|---|---|---|
| Fr 18.12. | 38,31 $ | 0,00 $ | 0,00 $ | 0,00 $ | 0,00 $ | **38,31 $** | 38,31 $ (100 %) | 0,00 $ (0 %) | 0,00 $ (0 %) |
| Do 17.12. | 189 $ | 0,00 $ | 9,70 $ | 0,00 $ | 0,00 $ | **199 $** | 189 $ (95 %) | 9,70 $ (5 %) | 0,00 $ (0 %) |
| Mi 16.12. | 106 $ | 41,30 $ | 15,06 $ | 7,72 $ | 0,00 $ | **170 $** | 147 $ (87 %) | 15,06 $ (9 %) | 7,72 $ (5 %) |
| Di 15.12. | 196 $ | 0,00 $ | 10,72 $ | 5,82 $ | 6,06 $ | **219 $** | 196 $ (90 %) | 10,72 $ (5 %) | 11,88 $ (5 %) |
| Mo 14.12. | 155 $ | 0,00 $ | 22,28 $ | 6,66 $ | 0,00 $ | **184 $** | 155 $ (84 %) | 22,28 $ (12 %) | 6,66 $ (4 %) |
| So 13.12. | 292 $ | 0,00 $ | 10,48 $ | 0,00 $ | 0,00 $ | **303 $** | 292 $ (97 %) | 10,48 $ (3 %) | 0,00 $ (0 %) |
| Sa 12.12. | 127 $ | 0,00 $ | 0,00 $ | 0,00 $ | 0,00 $ | **127 $** | 127 $ (100 %) | 0,00 $ (0 %) | 0,00 $ (0 %) |
| Fr 11.12. | 348 $ | 0,00 $ | 0,00 $ | 0,00 $ | 0,00 $ | **348 $** | 348 $ (100 %) | 0,00 $ (0 %) | 0,00 $ (0 %) |
| Do 10.12. | 460 $ | 1,67 $ | 10,03 $ | 0,00 $ | 0,00 $ | **472 $** | 462 $ (98 %) | 10,03 $ (2 %) | 0,00 $ (0 %) |
| Mi 09.12. | 233 $ | 6,58 $ | 10,68 $ | 30,00 $ | 9,93 $ | **302 $** | 240 $ (79 %) | 10,68 $ (4 %) | 39,93 $ (13 %) |
| Di 08.12. | 200 $ | 5,73 $ | 28,50 $ | 14,17 $ | 2,17 $ | **255 $** | 205 $ (80 %) | 28,50 $ (11 %) | 16,34 $ (6 %) |
| Mo 07.12. | 176 $ | 0,00 $ | 14,40 $ | 21,21 $ | 0,00 $ | **214 $** | 176 $ (82 %) | 14,40 $ (7 %) | 21,21 $ (10 %) |
| So 06.12. | 81,45 $ | 0,00 $ | 0,00 $ | 2,43 $ | 2,43 $ | **86,30 $** | 81,45 $ (94 %) | 0,00 $ (0 %) | 4,85 $ (6 %) |
| Sa 05.12. | 101 $ | 0,00 $ | 1,19 $ | 1,43 $ | 0,00 $ | **104 $** | 101 $ (97 %) | 1,19 $ (1 %) | 1,43 $ (1 %) |
| Fr 04.12. | 82,28 $ | 0,00 $ | 1,63 $ | 16,84 $ | 4,69 $ | **105 $** | 82,28 $ (78 %) | 1,63 $ (2 %) | 21,53 $ (20 %) |
| Do 03.12. | 350 $ | 0,21 $ | 0,00 $ | 26,23 $ | 0,00 $ | **377 $** | 350 $ (93 %) | 0,00 $ (0 %) | 26,23 $ (7 %) |
| Mi 02.12. | 339 $ | 20,55 $ | 2,32 $ | 112 $ | 0,22 $ | **475 $** | 360 $ (76 %) | 2,32 $ (0 %) | 112 $ (24 %) |
| Di 01.12. | 271 $ | 0,00 $ | 1,05 $ | 66,12 $ | 6,07 $ | **347 $** | 271 $ (78 %) | 1,05 $ (0 %) | 72,19 $ (21 %) |
| Mo 30.11. | 388 $ | 1,90 $ | 1,87 $ | 210 $ | 0,19 $ | **610 $** | 390 $ (64 %) | 1,87 $ (0 %) | 210 $ (34 %) |
| So 29.11. | 226 $ | 3,38 $ | 4,10 $ | 70,78 $ | 5,03 $ | **309 $** | 229 $ (74 %) | 4,10 $ (1 %) | 75,81 $ (25 %) |
| Sa 28.11. | 43,97 $ | 0,00 $ | 0,00 $ | 8,41 $ | 0,00 $ | **52,39 $** | 43,97 $ (84 %) | 0,00 $ (0 %) | 8,41 $ (16 %) |
| Fr 27.11. | 2,37 $ | 0,00 $ | 0,00 $ | 36,13 $ | 0,00 $ | **39,84 $** | 2,37 $ (6 %) | 0,00 $ (0 %) | 36,13 $ (91 %) |
| Do 26.11. | 135 $ | 0,00 $ | 6,03 $ | 147 $ | 0,00 $ | **289 $** | 135 $ (47 %) | 6,03 $ (2 %) | 147 $ (51 %) |
| Mi 25.11. | 379 $ | 4,36 $ | 2,19 $ | 169 $ | 0,18 $ | **572 $** | 384 $ (67 %) | 2,19 $ (0 %) | 169 $ (29 %) |
| Di 24.11. | 188 $ | 2,04 $ | 1,32 $ | 78,79 $ | 5,82 $ | **290 $** | 190 $ (65 %) | 1,32 $ (0 %) | 84,61 $ (29 %) |
| Mo 23.11. | 127 $ | 8,52 $ | 0,30 $ | 195 $ | 2,97 $ | **355 $** | 135 $ (38 %) | 0,30 $ (0 %) | 198 $ (56 %) |
| So 22.11. | 75,57 $ | 38,52 $ | 4,29 $ | 673 $ | 1,66 $ | **796 $** | 114 $ (14 %) | 4,29 $ (1 %) | 675 $ (85 %) |
| Sa 21.11. | 19,11 $ | 0,00 $ | 0,47 $ | 385 $ | 5,93 $ | **413 $** | 19,11 $ (5 %) | 0,47 $ (0 %) | 391 $ (95 %) |
| Fr 20.11. | 5,40 $ | 12,48 $ | 0,79 $ | 83,75 $ | 2,74 $ | **105 $** | 17,87 $ (17 %) | 0,79 $ (1 %) | 86,49 $ (82 %) |
| Do 19.11. | 31,74 $ | 0,00 $ | 3,30 $ | 105 $ | 7,98 $ | **150 $** | 31,74 $ (21 %) | 3,30 $ (2 %) | 113 $ (76 %) |
| Mi 18.11. | 316 $ | 11,48 $ | 2,75 $ | 239 $ | 5,45 $ | **580 $** | 327 $ (56 %) | 2,75 $ (0 %) | 244 $ (42 %) |
| Di 17.11. | 458 $ | 55,44 $ | 6,69 $ | 142 $ | 7,16 $ | **674 $** | 513 $ (76 %) | 6,69 $ (1 %) | 150 $ (22 %) |
| Mo 16.11. | 434 $ | 57,79 $ | 20,07 $ | 252 $ | 10,39 $ | **774 $** | 492 $ (64 %) | 20,07 $ (3 %) | 262 $ (34 %) |
| So 15.11. | 454 $ | 36,72 $ | 22,33 $ | 186 $ | 9,64 $ | **708 $** | 491 $ (69 %) | 22,33 $ (3 %) | 195 $ (28 %) |
| Sa 14.11. | 200 $ | 23,15 $ | 3,48 $ | 61,61 $ | 1,22 $ | **289 $** | 223 $ (77 %) | 3,48 $ (1 %) | 62,83 $ (22 %) |
| Fr 13.11. | 633 $ | 72,94 $ | 29,89 $ | 497 $ | 6,00 $ | **1.241 $** | 706 $ (57 %) | 29,89 $ (2 %) | 503 $ (41 %) |
| Do 12.11. | 617 $ | 91,35 $ | 17,28 $ | 140 $ | 8,10 $ | **877 $** | 708 $ (81 %) | 17,28 $ (2 %) | 148 $ (17 %) |
| Mi 11.11. | 762 $ | 46,62 $ | 3,22 $ | 271 $ | 18,06 $ | **1.102 $** | 809 $ (73 %) | 3,22 $ (0 %) | 289 $ (26 %) |
| Di 10.11. | 368 $ | 39,82 $ | 6,61 $ | 126 $ | 9,34 $ | **550 $** | 408 $ (74 %) | 6,61 $ (1 %) | 135 $ (25 %) |
| Mo 09.11. | 208 $ | 5,41 $ | 26,81 $ | 160 $ | 10,17 $ | **411 $** | 213 $ (52 %) | 26,81 $ (7 %) | 170 $ (41 %) |
| So 08.11. | 513 $ | 13,78 $ | 6,75 $ | 105 $ | 20,61 $ | **660 $** | 527 $ (80 %) | 6,75 $ (1 %) | 126 $ (19 %) |
| Sa 07.11. | 99,00 $ | 5,66 $ | 11,65 $ | 88,48 $ | 16,24 $ | **221 $** | 105 $ (47 %) | 11,65 $ (5 %) | 105 $ (47 %) |
| Fr 06.11. | 77,97 $ | 0,00 $ | 0,00 $ | 24,94 $ | 0,00 $ | **103 $** | 77,97 $ (76 %) | 0,00 $ (0 %) | 24,94 $ (24 %) |
| Do 05.11. | 114 $ | 0,00 $ | 0,00 $ | 33,98 $ | 0,84 $ | **149 $** | 114 $ (77 %) | 0,00 $ (0 %) | 34,82 $ (23 %) |
| Mi 04.11. | 469 $ | 10,96 $ | 1,31 $ | 54,46 $ | 16,98 $ | **559 $** | 480 $ (86 %) | 1,31 $ (0 %) | 71,44 $ (13 %) |
| Di 03.11. | 524 $ | 22,16 $ | 0,00 $ | 54,61 $ | 9,65 $ | **612 $** | 546 $ (89 %) | 0,00 $ (0 %) | 64,26 $ (11 %) |
| Mo 02.11. | 499 $ | 23,88 $ | 8,80 $ | 103 $ | 8,20 $ | **643 $** | 523 $ (81 %) | 8,80 $ (1 %) | 111 $ (17 %) |
| So 01.11. | 521 $ | 60,42 $ | 5,22 $ | 121 $ | 5,32 $ | **715 $** | 581 $ (81 %) | 5,22 $ (1 %) | 127 $ (18 %) |
| Sa 31.10. | 74,71 $ | 35,55 $ | 0,00 $ | 35,17 $ | 0,46 $ | **147 $** | 110 $ (75 %) | 0,00 $ (0 %) | 35,63 $ (24 %) |
| Do 29.10. | 157 $ | 3,47 $ | 0,00 $ | 19,46 $ | 2,58 $ | **183 $** | 161 $ (88 %) | 0,00 $ (0 %) | 22,04 $ (12 %) |
| Mi 28.10. | 631 $ | 15,14 $ | 0,00 $ | 51,29 $ | 11,46 $ | **708 $** | 646 $ (91 %) | 0,00 $ (0 %) | 62,75 $ (9 %) |
| Di 27.10. | 620 $ | 29,86 $ | 0,62 $ | 156 $ | 16,32 $ | **823 $** | 650 $ (79 %) | 0,62 $ (0 %) | 172 $ (21 %) |
| Mo 26.10. | 486 $ | 27,16 $ | 7,85 $ | 65,48 $ | 14,42 $ | **601 $** | 513 $ (85 %) | 7,85 $ (1 %) | 79,90 $ (13 %) |
| So 25.10. | 495 $ | 11,81 $ | 3,56 $ | 142 $ | 63,11 $ | **716 $** | 506 $ (71 %) | 3,56 $ (0 %) | 205 $ (29 %) |
| Sa 24.10. | 113 $ | 29,88 $ | 8,66 $ | 30,38 $ | 10,12 $ | **195 $** | 143 $ (73 %) | 8,66 $ (4 %) | 40,50 $ (21 %) |
| Fr 23.10. | 135 $ | 26,91 $ | 16,51 $ | 79,00 $ | 14,53 $ | **299 $** | 162 $ (54 %) | 16,51 $ (6 %) | 93,53 $ (31 %) |
| Do 22.10. | 134 $ | 55,17 $ | 2,13 $ | 50,37 $ | 5,22 $ | **250 $** | 189 $ (76 %) | 2,13 $ (1 %) | 55,59 $ (22 %) |
| Mi 21.10. | 155 $ | 10,79 $ | 2,91 $ | 84,09 $ | 24,84 $ | **278 $** | 166 $ (60 %) | 2,91 $ (1 %) | 109 $ (39 %) |
| Di 20.10. | 139 $ | 9,50 $ | 7,97 $ | 30,99 $ | 15,19 $ | **203 $** | 148 $ (73 %) | 7,97 $ (4 %) | 46,18 $ (23 %) |
| Mo 19.10. | 123 $ | 41,61 $ | 6,19 $ | 52,27 $ | 6,79 $ | **233 $** | 165 $ (71 %) | 6,19 $ (3 %) | 59,06 $ (25 %) |
| So 18.10. | 0,00 $ | 1,14 $ | 0,57 $ | 1,71 $ | 0,57 $ | **4,00 $** | 1,14 $ (29 %) | 0,57 $ (14 %) | 2,29 $ (57 %) |

## Vorgänge ohne Betrag in der Liste, geschätzt (1068 Vorgänge, 4.223 $)

| Vorgang | Bereich | geschätzt | Titel |
|---|---|---|---|
| 4 | E Welt | 488 $ | Glühwürmchen fest, treibende Blätter |
| 2 | E Figuren | 357 $ | Waffe verstaut (auf der Karte geschultert bzw. am Rücken) |
| 3 | E Figuren | 85,51 $ | Garrick hockt, schürt, döst (3a weich) |
| 1 | E Welt | 83,71 $ | Regen, Wetterleuchten mit Donner |
| 10 | E Welt | 80,06 $ | Höhle: Flammen feiner |
| 7 | B Abläufe | 54,41 $ | Stopp-Punkt und Zusammenarbeit der Accounts |
| 9 | E Figuren | 51,87 $ | Monster auf der Karte (9i Entwürfe) |
| 1892 | B Werkzeuge | 38,16 $ | Von Sokrates (1727 Lauf 3 Disponent L1): lauf.py setzt bei START die S |
| 5 | E Welt | 31,45 $ | Dorf draußen, Dorfbewohner als Puppen |
| 14 | B Werkzeuge | 30,49 $ | Neustart-Haken (Gesprächsgröße, dazu Größenwarnung für die Vorräte) |
| 1727h | B Abläufe | 29,64 $ | Rückfrage Sokrates (1727): Umschalten ohne bestandenen Falltest, sobal |
| 557a | E Oberfläche | 25,74 $ | Rückfrage: senkrechte Lage auf Fenstern und Schirmen, mittig, oben ode |
| 341 | B Abläufe | 25,01 $ | Zielvereinbarung Perikles bis zum Marktstart: sechs messbare Ziele, ge |
| 1025 | E Kampf | 20,64 $ | Von Sokrates (Chef 12.11., 10:25–10:28, Build 278): zwei Kämpfe zuglei |
| 416.6 | E Technik | 20,60 $ | Spuren des Helden, auch bei Regen |
| 717 | E Kampf | 18,99 $ | Kampf: Gegner zeigt dem Helden nie den Rücken, außer auf der Flucht; n |
| 15 | B Abläufe | 18,67 $ | Offen-Liste entschlacken, Archiv, Themenliste (heute Vorräte, 98) |
| 453a | E Kampf | 18,09 $ | Rückfrage: Wolfsatem aus der Kampfkamera sichtbar machen, A/B/C |
| 756.1 | E Oberfläche | 17,73 $ | Zeichen für Schlecht: Chef 13.11., 13:45 „756.1 voller Punkt wie in 3, |
| 19 | E Kampf | 17,66 $ | Zeitablauf der Kampfbewegungen (19e Beispiel) |
| 493 | E Kampf | 17,43 $ | Kampforte Wald: Waldrand, Teich, Baum, Felsen, Steinkreis (Orte O9; Wo |
| 574 | E Technik | 14,76 $ | Laufprotokoll Build 257 (Handy): „Lambda capture … was freed“ dreimal, |
| 6 | E Welt | 14,52 $ | Innenräume (Schänke), Zoom (6.15) |
| 644a | E Kampf | 14,42 $ | Rückfrage: Mindeststufe zum Tragen, Stärke je Gegenstandsstufe, Abstan |
| 292.4 | G Stil | 14,33 $ | Hauptmenü B am Feuer: Feuerlicht, Animation, Klang (aus 292.3 zurückge |

Weitere 1043 unter 25 Plätzen; ganz ohne Commit und ohne Betrag: 252 Zeilen.

## Abgleich Liste gegen Schätzung (größte Abweichungen)

Liste 21.942 $, gebucht 24.298 $: die Liste bucht eine Sitzung auf die Vorgänge ihres Titels (mehrere zu gleichen Teilen), die Schätzung nach Commits; Beträge aus der Zeit vor `KOSTEN-GEBUCHT.tsv` oder doppelt gebuchte erscheinen nur in der Liste.

| Vorgang | Liste | geschätzt | Liste minus Schätzung |
|---|---|---|---|
| Betrieb | 2.420 $ | 1.119 $ | +1.301 $ |
| 1574 | 345 $ | 5,18 $ | +340 $ |
| 438a | 24,62 $ | 291 $ | −267 $ |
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

