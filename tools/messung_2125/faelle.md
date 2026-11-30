# 2125 Fälle: Bildskripte mit dem Helden (Stand 30.11., 15:10, Silke)

Ursache gemeinsam: Spiel ohne `starte()` → `held_werte()` baute `BrsHeld.neu()` ohne `ausstatten` (870.4, ae8d92b5f7); seit 431h
(ff327ff03a, 16.11.) zeigt ein leerer Platz den Leib mit Unterwäsche (Chef 431h A). Im Spiel setzt `starte()` immer die Startausrüstung
(neues Spiel) oder den Spielstand (Laden), darum kein Spielfehler. Behebung an der gemeinsamen Stelle `spiel.gd held_werte()` (3ec4d05db7).

Spalten: Spielstand mit Ausrüstung (vorher) · Kleidung sichtbar vorher → nachher (laut held_start_2125 und Code; Bild nur 2125 leute.png)

| Fall | Spielstand mit Ausrüstung | Kleidung vorher → nachher |
|---|---|---|
| spiel.gd --bilder (leute.png, tag, gehen, tuer, markt, kirche, fluss, nah, …) | nein | nein → ja |
| übrige Bildfunktionen in spiel.gd nach `betrete(START)` (pruefliste_bild, staub_bild, gang_film, leute_blatt, held_film, tusche_blatt, wald_bilder, hoehle_bilder …) | nein | nein → ja |
| film_staffel_4583 (Zweig claude/figur-1694-4583, Fall 2128) | nein | nein → ja, sobald der Zweig main enthält |
| spielbild_1655 (Fall 2076) | nein | nein → ja |
| bild_2089, sprache_2089, bild_1653, bild_2028, ausgang_bild_1091, baeume_831, dame_1044, grundstand_1044, film_dorf_814, film_funke_1211, film_karte_744, film_ketten_1144, film_licht_1270, film_pim_1086, film_robe_1092, film_sitzen_758, film_staub_1119, film_staub_1420, film_tritt_1040, film_wenden_10401, film_wenden_dorf_10401, garrick_film_531, rand_bild_1022, spur_film_1753, streifen_1092, teich_bild_1566, teich_ursache_1566, wiese_bild_1205, zellen_bild_1484a | nein | nein → ja |
| film_dorf_461, ausruestung_522 | ja (`BrsHeld.fuer_spiel`) | ja → ja |
| spiel.gd Z. 2526, 3368 (Proben mit `fuer_spiel`) | ja | ja → ja |
| Spielstand laden, neues Spiel (`starte`) | ja | ja → ja (unverändert) |

Nicht betroffen: Skripte, die die Figur selbst mit Ausrüstung bauen (drehteller, figurenprobe, trachtprobe, voelkerprobe, kleid_431 …).
Folge sichtbar: der Wanderer trägt in diesen Bildern jetzt auch sein Kurzschwert (Startausrüstung).
