# 709 Beleg: Treffer am Körper, Messung aller Fälle (Ida, 29.11.)

Auftrag: `docs/vorgang/709.md` (29.11., 12:14). Messung `godot/tests/treffen_709.gd` mit Kaufmodellen (`bau_am_rechner.py --cache --laden`,
Kaufrepo 0010f9a), Grenzen unverändert (`LUFT_M` 0,05, `TIEF_M` −0,06), Seeds 7, 1, 2, `KLASSEN=FIGHTER,CLERIC,WIZARD,ROGUE`,
`GEGNER` = alle 23 Arten aus `godot/kampf/probe.gd` FOES, `TREFF_LOG=1`. Geprüfte Fälle: 23 × 4 × 3 = 276 Kämpfe (alle gelaufen).
Luft: kleinste Lücke im Fenster ±3 Bilder über 0,05 m (auch Schild statt Körper); zu tief: unter −0,06 m (ohne `SS_`-Hiebe).
Bild = Bildnummer im Messlauf (`TREFF_LOG`), Kampf Art/Klasse, Seed.

## Quelle (Umsetzen 1)

Epic Games, „Motion Warping in Unreal Engine“, Dokumentation Unreal Engine 5.9 (Seite ohne Datum, abgerufen 29.11.2026,
dev.epicgames.com/documentation/en-us/unreal-engine/motion-warping-in-unreal-engine): die Wurzelbewegung des Angreifers wird in einem
Fenster der Animation so angepasst, dass er am Ende des Fensters am Zielpunkt steht (Warp Target). Was passt: der Zielpunkt muss der
Körper des Ziels zum Aufschlag sein, geprüft nach allen Anpassungen des Platzes; heute plant jeder Angriffsweg den Stand einmal und
verschiebt ihn danach ohne neue Prüfung (Ursachen B, C, D unten).

## Stand vor der Arbeit: origin/main 76f8242ac

Summe: 1659 Treffer, 594 Luft, 25 zu tief.

| Angreifer | Treffer | Luft | zu tief | größte Lücke m | Bild |
|---|---|---|---|---|---|
| merc | 489 | 106 | 0 | 1.61 | GRABHUNDE/CLERIC S7 B1407 merc→hound3 |
| hero | 331 | 95 | 1 | 1.13 | GRIMM/WIZARD S2 B470 hero→grimm |
| wolf | 238 | 77 | 2 | 0.45 | GRIMM/FIGHTER S2 B2279 wolf1→hero |
| hound | 76 | 72 | 0 | 0.73 | GRABHUNDE/CLERIC S1 B904 hound1→merc |
| gob | 205 | 50 | 18 | 0.38 | GOBLINS/FIGHTER S1 B1305 gob3→hero |
| skel | 45 | 45 | 0 | 1.13 | SKELETONS/CLERIC S1 B2373 skel3→hero |
| zombie | 37 | 37 | 0 | 1.15 | WIEDERGAENGER3/CLERIC S2 B949 zombie1→hero |
| krogg | 53 | 25 | 0 | 0.20 | KROGG/ROGUE S2 B1812 krogg→merc |
| spider | 24 | 24 | 0 | 0.58 | SPIDER/FIGHTER S1 B1552 spider→merc |
| grimm | 24 | 21 | 0 | 0.58 | GRIMM/CLERIC S1 B1148 grimm→merc |
| boar | 14 | 14 | 0 | 0.56 | BOARS/ROGUE S1 B1223 boar→merc |
| slugb | 23 | 10 | 3 | 0.29 | SLUGS/CLERIC S2 B1678 slugb→merc |
| centipede | 8 | 8 | 0 | 0.20 | CENTIPEDES/CLERIC S1 B331 centipede→hero |
| leech | 4 | 4 | 0 | 0.49 | LEECHES/FIGHTER S1 B274 leech→hero |
| grak | 21 | 3 | 0 | 0.14 | GRAK/FIGHTER S1 B776 grak→hero |
| slug | 29 | 2 | 0 | 0.37 | SLUGS/CLERIC S2 B1964 slug→merc |
| cub | 2 | 1 | 0 | 0.50 | RUDEL/FIGHTER S7 B402 cub1→hero |
| bat | 33 | 0 | 1 | 0.04 | FLEDERMAUS/CLERIC S1 B78 bat→hero |
| rat | 3 | 0 | 0 | 0.03 | RATTE/ROGUE S1 B242 rat→hero |

### Tabelle Art × Klasse × Angreifer (Seeds 7, 1, 2 zusammen)

| Kampf | Klasse | Angreifer | Treffer | Luft | zu tief | größte Lücke m | Bild (Seed, Bild, Angreifer→Ziel) |
|---|---|---|---|---|---|---|---|
| BATS | CLERIC | hero | 1 | 0 | 0 | 0.05 | S2 B2522 hero→wolf3 |
| BATS | CLERIC | merc | 8 | 3 | 0 | 0.23 | S2 B1143 merc→wolf2 |
| BATS | CLERIC | wolf | 26 | 1 | 0 | 0.08 | S1 B533 wolf2→merc |
| BATS | FIGHTER | hero | 8 | 2 | 0 | 0.16 | S7 B1941 hero→wolf2 |
| BATS | FIGHTER | wolf | 29 | 2 | 0 | 0.09 | S2 B416 wolf2→hero |
| BATS | ROGUE | hero | 11 | 4 | 0 | 0.42 | S1 B709 hero→wolf2 |
| BATS | ROGUE | merc | 8 | 4 | 0 | 0.11 | S7 B2159 merc→wolf3 |
| BATS | ROGUE | wolf | 18 | 0 | 0 | 0.05 | S1 B284 wolf1→merc |
| BATS | WIZARD | merc | 6 | 2 | 0 | 0.15 | S2 B2058 merc→wolf2 |
| BATS | WIZARD | wolf | 27 | 1 | 1 | 0.09 | S1 B1485 wolf2→merc |
| BOARS | CLERIC | boar | 4 | 4 | 0 | 0.26 | S1 B871 boar→hero |
| BOARS | CLERIC | merc | 6 | 1 | 0 | 0.14 | S1 B380 merc→boar |
| BOARS | FIGHTER | boar | 4 | 4 | 0 | 0.50 | S2 B390 boar→hero |
| BOARS | FIGHTER | hero | 4 | 3 | 0 | 0.25 | S1 B517 hero→boar |
| BOARS | ROGUE | boar | 5 | 5 | 0 | 0.56 | S1 B1223 boar→merc |
| BOARS | ROGUE | hero | 5 | 1 | 0 | 0.10 | S2 B647 hero→boar |
| BOARS | ROGUE | merc | 9 | 2 | 0 | 0.17 | S1 B1029 merc→boar |
| BOARS | WIZARD | boar | 1 | 1 | 0 | 0.27 | S1 B257 boar→hero |
| BOARS | WIZARD | merc | 5 | 2 | 0 | 0.17 | S2 B556 merc→boar |
| CENTIPEDES | CLERIC | centipede | 2 | 2 | 0 | 0.20 | S1 B331 centipede→hero |
| CENTIPEDES | CLERIC | hero | 2 | 0 | 0 | -0.02 | S1 B157 hero→centipede |
| CENTIPEDES | CLERIC | merc | 4 | 1 | 0 | 0.09 | S1 B1701 merc→centipede |
| CENTIPEDES | FIGHTER | centipede | 1 | 1 | 0 | 0.12 | S1 B319 centipede→hero |
| CENTIPEDES | FIGHTER | hero | 4 | 1 | 0 | 0.08 | S2 B377 hero→centipede |
| CENTIPEDES | FIGHTER | merc | 2 | 1 | 0 | 0.12 | S1 B851 merc→centipede |
| CENTIPEDES | ROGUE | centipede | 2 | 2 | 0 | 0.12 | S1 B298 centipede→hero |
| CENTIPEDES | ROGUE | hero | 2 | 1 | 0 | 0.06 | S2 B284 hero→centipede |
| CENTIPEDES | ROGUE | merc | 4 | 2 | 0 | 0.14 | S7 B755 merc→centipede |
| CENTIPEDES | WIZARD | centipede | 3 | 3 | 0 | 0.17 | S1 B228 centipede→hero |
| CENTIPEDES | WIZARD | merc | 4 | 0 | 0 | 0.03 | S2 B124 merc→centipede |
| FLEDERMAUS | CLERIC | bat | 7 | 0 | 0 | 0.04 | S1 B78 bat→hero |
| FLEDERMAUS | CLERIC | merc | 6 | 1 | 0 | 0.10 | S7 B171 merc→bat |
| FLEDERMAUS | FIGHTER | bat | 6 | 0 | 0 | -0.01 | S7 B77 bat→hero |
| FLEDERMAUS | FIGHTER | hero | 5 | 2 | 0 | 0.19 | S1 B342 hero→bat |
| FLEDERMAUS | ROGUE | bat | 13 | 0 | 1 | 0.03 | S1 B192 bat→hero |
| FLEDERMAUS | ROGUE | hero | 9 | 0 | 0 | 0.05 | S1 B1296 hero→bat |
| FLEDERMAUS | ROGUE | merc | 6 | 2 | 0 | 0.20 | S7 B429 merc→bat |
| FLEDERMAUS | WIZARD | bat | 7 | 0 | 0 | 0.02 | S1 B146 bat→hero |
| FLEDERMAUS | WIZARD | merc | 3 | 2 | 0 | 0.14 | S1 B718 merc→bat |
| GOBLINS | CLERIC | gob | 16 | 4 | 0 | 0.21 | S1 B2119 gob2→merc |
| GOBLINS | CLERIC | merc | 10 | 1 | 0 | 0.85 | S7 B1883 merc→gob3 |
| GOBLINS | FIGHTER | gob | 12 | 2 | 0 | 0.38 | S1 B1305 gob3→hero |
| GOBLINS | FIGHTER | hero | 11 | 4 | 0 | 0.30 | S2 B570 hero→gob2 |
| GOBLINS | ROGUE | gob | 17 | 5 | 1 | 0.21 | S1 B2196 gob2→merc |
| GOBLINS | ROGUE | hero | 10 | 0 | 0 | 0.05 | S1 B209 hero→gob1 |
| GOBLINS | ROGUE | merc | 9 | 1 | 0 | 0.07 | S1 B1987 merc→gob1 |
| GOBLINS | WIZARD | gob | 10 | 2 | 0 | 0.16 | S1 B807 gob2→merc |
| GOBLINS | WIZARD | merc | 10 | 2 | 0 | 0.85 | S7 B1883 merc→gob3 |
| GRABHUNDE | CLERIC | hero | 1 | 1 | 0 | 0.37 | S7 B2171 hero→hound2 |
| GRABHUNDE | CLERIC | hound | 22 | 22 | 0 | 0.73 | S1 B904 hound1→merc |
| GRABHUNDE | CLERIC | merc | 7 | 2 | 0 | 1.61 | S7 B1407 merc→hound3 |
| GRABHUNDE | FIGHTER | hero | 6 | 4 | 0 | 0.77 | S1 B1196 hero→hound2 |
| GRABHUNDE | FIGHTER | hound | 16 | 16 | 0 | 0.72 | S7 B159 hound1→hero |
| GRABHUNDE | ROGUE | hero | 5 | 1 | 0 | 1.09 | S2 B2042 hero→hound2 |
| GRABHUNDE | ROGUE | hound | 17 | 13 | 0 | 0.70 | S1 B292 hound1→merc |
| GRABHUNDE | ROGUE | merc | 8 | 2 | 0 | 1.53 | S7 B1412 merc→hound3 |
| GRABHUNDE | WIZARD | hero | 2 | 1 | 1 | 0.37 | S7 B2171 hero→hound2 |
| GRABHUNDE | WIZARD | hound | 21 | 21 | 0 | 0.73 | S1 B904 hound1→merc |
| GRABHUNDE | WIZARD | merc | 4 | 2 | 0 | 1.61 | S7 B1407 merc→hound3 |
| GRAK | CLERIC | gob | 4 | 2 | 0 | 0.15 | S1 B1511 gob1→merc |
| GRAK | CLERIC | grak | 3 | 0 | 0 | -0.02 | S2 B1786 grak→merc |
| GRAK | CLERIC | hero | 4 | 2 | 0 | 0.41 | S1 B2286 hero→grak |
| GRAK | CLERIC | merc | 8 | 2 | 0 | 0.07 | S2 B151 merc→grak |
| GRAK | FIGHTER | gob | 3 | 1 | 0 | 0.20 | S7 B2395 gob1→hero |
| GRAK | FIGHTER | grak | 6 | 3 | 0 | 0.14 | S1 B776 grak→hero |
| GRAK | FIGHTER | hero | 4 | 0 | 0 | 0.05 | S2 B269 hero→grak |
| GRAK | ROGUE | gob | 4 | 2 | 0 | 0.16 | S2 B1985 gob1→merc |
| GRAK | ROGUE | grak | 8 | 0 | 0 | -0.02 | S1 B1863 grak→merc |
| GRAK | ROGUE | merc | 6 | 2 | 0 | 0.09 | S1 B1652 merc→gob1 |
| GRAK | WIZARD | gob | 4 | 2 | 0 | 0.15 | S1 B1594 gob1→merc |
| GRAK | WIZARD | grak | 4 | 0 | 0 | -0.02 | S1 B2018 grak→merc |
| GRAK | WIZARD | hero | 4 | 2 | 0 | 0.41 | S1 B2367 hero→grak |
| GRAK | WIZARD | merc | 8 | 2 | 0 | 0.07 | S2 B151 merc→grak |
| GRIMM | CLERIC | grimm | 5 | 4 | 0 | 0.58 | S1 B1148 grimm→merc |
| GRIMM | CLERIC | hero | 6 | 5 | 0 | 1.12 | S2 B471 hero→grimm |
| GRIMM | CLERIC | merc | 3 | 1 | 0 | 0.11 | S7 B1562 merc→grimm |
| GRIMM | CLERIC | wolf | 9 | 6 | 0 | 0.43 | S2 B1595 wolf1→merc |
| GRIMM | FIGHTER | grimm | 8 | 8 | 0 | 0.56 | S7 B723 grimm→hero |
| GRIMM | FIGHTER | hero | 6 | 5 | 0 | 0.66 | S7 B1409 hero→grimm |
| GRIMM | FIGHTER | wolf | 8 | 8 | 0 | 0.45 | S1 B2000 wolf1→hero |
| GRIMM | ROGUE | grimm | 6 | 5 | 0 | 0.55 | S2 B975 grimm→merc |
| GRIMM | ROGUE | merc | 5 | 3 | 0 | 1.06 | S1 B2594 merc→grimm |
| GRIMM | ROGUE | wolf | 6 | 3 | 1 | 0.41 | S7 B2390 wolf2→merc |
| GRIMM | WIZARD | grimm | 5 | 4 | 0 | 0.58 | S1 B1148 grimm→merc |
| GRIMM | WIZARD | hero | 6 | 5 | 0 | 1.13 | S2 B470 hero→grimm |
| GRIMM | WIZARD | merc | 3 | 1 | 0 | 0.11 | S7 B1563 merc→grimm |
| GRIMM | WIZARD | wolf | 9 | 6 | 0 | 0.43 | S2 B1595 wolf1→merc |
| KOBOLDS | CLERIC | gob | 11 | 0 | 1 | 0.01 | S2 B1490 gob3→hero |
| KOBOLDS | CLERIC | merc | 10 | 1 | 0 | 0.21 | S7 B643 merc→gob2 |
| KOBOLDS | FIGHTER | gob | 12 | 0 | 0 | -0.01 | S7 B2069 gob2→hero |
| KOBOLDS | FIGHTER | hero | 6 | 1 | 0 | 0.06 | S2 B1997 hero→gob3 |
| KOBOLDS | ROGUE | gob | 7 | 0 | 0 | -0.01 | S7 B1975 gob3→hero |
| KOBOLDS | ROGUE | hero | 11 | 11 | 0 | 0.41 | S2 B1099 hero→gob2 |
| KOBOLDS | ROGUE | merc | 10 | 2 | 0 | 0.23 | S1 B1587 merc→gob2 |
| KOBOLDS | WIZARD | gob | 10 | 0 | 1 | 0.01 | S2 B2059 gob3→hero |
| KOBOLDS | WIZARD | merc | 9 | 2 | 0 | 0.24 | S2 B1581 merc→gob2 |
| KROGG | CLERIC | hero | 3 | 1 | 0 | 0.07 | S7 B821 hero→krogg |
| KROGG | CLERIC | krogg | 12 | 3 | 0 | 0.14 | S1 B752 krogg→merc |
| KROGG | CLERIC | merc | 12 | 0 | 0 | 0.02 | S7 B2473 merc→krogg |
| KROGG | FIGHTER | hero | 9 | 0 | 0 | -0.01 | S1 B1449 hero→krogg |
| KROGG | FIGHTER | krogg | 15 | 15 | 0 | 0.08 | S1 B147 krogg→hero |
| KROGG | ROGUE | krogg | 14 | 4 | 0 | 0.20 | S2 B1812 krogg→merc |
| KROGG | ROGUE | merc | 8 | 0 | 0 | 0.01 | S7 B275 merc→krogg |
| KROGG | WIZARD | hero | 4 | 2 | 0 | 0.09 | S7 B2077 hero→krogg |
| KROGG | WIZARD | krogg | 12 | 3 | 0 | 0.14 | S1 B752 krogg→merc |
| KROGG | WIZARD | merc | 12 | 0 | 0 | 0.02 | S1 B1270 merc→krogg |
| LEECHES | CLERIC | leech | 1 | 1 | 0 | 0.37 | S1 B247 leech→hero |
| LEECHES | CLERIC | merc | 4 | 1 | 0 | 0.08 | S1 B438 merc→leech |
| LEECHES | FIGHTER | hero | 3 | 1 | 0 | 0.11 | S1 B110 hero→leech |
| LEECHES | FIGHTER | leech | 1 | 1 | 0 | 0.49 | S1 B274 leech→hero |
| LEECHES | ROGUE | hero | 2 | 2 | 0 | 0.45 | S2 B274 hero→leech |
| LEECHES | ROGUE | leech | 1 | 1 | 0 | 0.25 | S1 B328 leech→hero |
| LEECHES | ROGUE | merc | 4 | 2 | 0 | 0.11 | S7 B762 merc→leech |
| LEECHES | WIZARD | leech | 1 | 1 | 0 | 0.38 | S1 B279 leech→hero |
| LEECHES | WIZARD | merc | 3 | 0 | 0 | 0.04 | S7 B716 merc→leech |
| RATS | CLERIC | merc | 8 | 1 | 0 | 0.32 | S2 B958 merc→wolf3 |
| RATS | CLERIC | wolf | 9 | 1 | 0 | 0.08 | S1 B1513 wolf2→hero |
| RATS | FIGHTER | hero | 8 | 0 | 0 | 0.05 | S1 B928 hero→wolf3 |
| RATS | FIGHTER | wolf | 9 | 0 | 0 | -0.01 | S1 B361 wolf1→hero |
| RATS | ROGUE | hero | 7 | 2 | 0 | 0.41 | S7 B1976 hero→wolf1 |
| RATS | ROGUE | merc | 8 | 1 | 0 | 0.08 | S2 B952 merc→wolf2 |
| RATS | ROGUE | wolf | 4 | 2 | 0 | 0.07 | S1 B1744 wolf2→hero |
| RATS | WIZARD | merc | 9 | 0 | 0 | 0.01 | S1 B2426 merc→wolf1 |
| RATS | WIZARD | wolf | 10 | 2 | 0 | 0.08 | S1 B1513 wolf2→hero |
| RATTE | CLERIC | merc | 4 | 0 | 0 | -0.01 | S7 B594 merc→rat |
| RATTE | CLERIC | rat | 1 | 0 | 0 | -0.01 | S1 B172 rat→hero |
| RATTE | FIGHTER | hero | 3 | 0 | 0 | 0.05 | S2 B156 hero→rat |
| RATTE | FIGHTER | rat | 1 | 0 | 0 | -0.01 | S1 B278 rat→hero |
| RATTE | ROGUE | hero | 2 | 0 | 0 | 0.02 | S1 B110 hero→rat |
| RATTE | ROGUE | merc | 4 | 0 | 0 | 0.01 | S1 B389 merc→rat |
| RATTE | ROGUE | rat | 1 | 0 | 0 | 0.03 | S1 B242 rat→hero |
| RATTE | WIZARD | merc | 3 | 0 | 0 | -0.01 | S7 B594 merc→rat |
| RUDEL | CLERIC | merc | 3 | 1 | 0 | 0.06 | S2 B164 merc→wolf1 |
| RUDEL | CLERIC | wolf | 2 | 0 | 0 | -0.01 | S1 B651 wolf1→hero |
| RUDEL | FIGHTER | cub | 1 | 1 | 0 | 0.50 | S7 B402 cub1→hero |
| RUDEL | FIGHTER | hero | 5 | 1 | 0 | 0.23 | S1 B1231 hero→wolf1 |
| RUDEL | FIGHTER | wolf | 2 | 2 | 0 | 0.36 | S1 B347 wolf1→hero |
| RUDEL | ROGUE | cub | 1 | 0 | 0 | -0.03 | S7 B1012 cub1→hero |
| RUDEL | ROGUE | hero | 5 | 1 | 0 | 0.06 | S7 B1201 hero→wolf1 |
| RUDEL | ROGUE | merc | 4 | 2 | 0 | 0.26 | S1 B1354 merc→wolf1 |
| RUDEL | ROGUE | wolf | 3 | 1 | 0 | 0.40 | S1 B1151 wolf1→merc |
| RUDEL | WIZARD | merc | 3 | 2 | 0 | 0.22 | S1 B444 merc→wolf1 |
| RUDEL | WIZARD | wolf | 2 | 1 | 0 | 0.44 | S1 B241 wolf1→merc |
| SCOUT | CLERIC | merc | 5 | 0 | 0 | 0.03 | S1 B1700 merc→scout |
| SCOUT | FIGHTER | gob | 3 | 3 | 0 | 0.16 | S1 B349 gob1→hero |
| SCOUT | FIGHTER | hero | 6 | 0 | 0 | 0.02 | S7 B1005 hero→scout |
| SCOUT | ROGUE | gob | 1 | 0 | 0 | -0.06 | S7 B778 gob1→merc |
| SCOUT | ROGUE | hero | 8 | 0 | 0 | 0.01 | S1 B240 hero→gob1 |
| SCOUT | ROGUE | merc | 6 | 1 | 0 | 0.06 | S7 B1333 merc→scout |
| SCOUT | WIZARD | gob | 1 | 0 | 0 | -0.06 | S1 B337 gob1→merc |
| SCOUT | WIZARD | merc | 7 | 0 | 0 | 0.03 | S2 B1896 merc→scout |
| SCOUTS | CLERIC | merc | 9 | 1 | 0 | 0.12 | S2 B1449 merc→gob2 |
| SCOUTS | FIGHTER | hero | 7 | 2 | 0 | 0.12 | S7 B2026 hero→gob2 |
| SCOUTS | ROGUE | hero | 6 | 0 | 0 | -0.01 | S7 B948 hero→gob1 |
| SCOUTS | ROGUE | merc | 9 | 2 | 0 | 0.16 | S2 B2491 merc→gob3 |
| SCOUTS | WIZARD | merc | 8 | 0 | 0 | 0.01 | S1 B2305 merc→gob3 |
| SHAMANS | CLERIC | gob | 29 | 9 | 6 | 0.20 | S1 B1515 gob1→merc |
| SHAMANS | CLERIC | merc | 9 | 3 | 0 | 0.67 | S1 B2315 merc→gob2 |
| SHAMANS | FIGHTER | gob | 16 | 4 | 0 | 0.16 | S2 B969 gob1→hero |
| SHAMANS | FIGHTER | hero | 10 | 2 | 0 | 0.33 | S7 B2274 hero→gob2 |
| SHAMANS | ROGUE | gob | 23 | 8 | 2 | 0.22 | S1 B384 gob1→merc |
| SHAMANS | ROGUE | hero | 10 | 4 | 0 | 0.87 | S1 B1667 hero→gob2 |
| SHAMANS | ROGUE | merc | 9 | 3 | 0 | 0.66 | S2 B1164 merc→gob1 |
| SHAMANS | WIZARD | gob | 22 | 6 | 7 | 0.16 | S1 B415 gob1→merc |
| SHAMANS | WIZARD | hero | 9 | 3 | 0 | 0.63 | S1 B1751 hero→gob2 |
| SHAMANS | WIZARD | merc | 9 | 6 | 0 | 0.67 | S7 B2494 merc→gob2 |
| SKELETONS | CLERIC | hero | 7 | 1 | 0 | 0.84 | S7 B2283 hero→skel3 |
| SKELETONS | CLERIC | merc | 9 | 1 | 0 | 0.10 | S7 B2157 merc→skel3 |
| SKELETONS | CLERIC | skel | 10 | 10 | 0 | 1.13 | S1 B2373 skel3→hero |
| SKELETONS | FIGHTER | hero | 6 | 0 | 0 | -0.01 | S7 B2489 hero→skel2 |
| SKELETONS | FIGHTER | merc | 4 | 1 | 0 | 0.10 | S2 B2685 merc→skel1 |
| SKELETONS | FIGHTER | skel | 11 | 11 | 0 | 0.72 | S1 B1899 skel2→hero |
| SKELETONS | ROGUE | hero | 7 | 1 | 0 | 0.33 | S7 B2194 hero→skel3 |
| SKELETONS | ROGUE | merc | 8 | 2 | 0 | 0.87 | S2 B2086 merc→skel1 |
| SKELETONS | ROGUE | skel | 9 | 9 | 0 | 0.96 | S2 B473 skel3→hero |
| SKELETONS | WIZARD | merc | 9 | 0 | 0 | -0.01 | S2 B204 merc→skel1 |
| SKELETONS | WIZARD | skel | 15 | 15 | 0 | 1.13 | S1 B2012 skel3→hero |
| SLUGS | CLERIC | merc | 7 | 0 | 0 | -0.02 | S1 B374 merc→slug |
| SLUGS | CLERIC | slug | 8 | 1 | 0 | 0.37 | S2 B1964 slug→merc |
| SLUGS | CLERIC | slugb | 8 | 5 | 2 | 0.29 | S2 B1678 slugb→merc |
| SLUGS | FIGHTER | hero | 9 | 3 | 0 | 0.59 | S7 B651 hero→slugb |
| SLUGS | FIGHTER | merc | 1 | 1 | 0 | 0.14 | S7 B2604 merc→slug |
| SLUGS | FIGHTER | slug | 9 | 0 | 0 | -0.01 | S7 B1619 slug→hero |
| SLUGS | FIGHTER | slugb | 5 | 0 | 0 | -0.01 | S2 B1455 slugb→hero |
| SLUGS | ROGUE | hero | 5 | 1 | 0 | 0.06 | S1 B972 hero→slug |
| SLUGS | ROGUE | merc | 7 | 2 | 0 | 0.35 | S1 B1492 merc→slug |
| SLUGS | ROGUE | slug | 5 | 0 | 0 | -0.01 | S1 B564 slug→hero |
| SLUGS | ROGUE | slugb | 5 | 1 | 0 | 0.28 | S7 B1451 slugb→merc |
| SLUGS | WIZARD | merc | 7 | 0 | 0 | -0.00 | S7 B1780 merc→slugb |
| SLUGS | WIZARD | slug | 7 | 1 | 0 | 0.37 | S2 B1964 slug→merc |
| SLUGS | WIZARD | slugb | 5 | 4 | 1 | 0.29 | S2 B1678 slugb→merc |
| SPIDER | CLERIC | hero | 3 | 1 | 0 | 0.15 | S7 B1793 hero→wolf1 |
| SPIDER | CLERIC | merc | 7 | 2 | 0 | 0.17 | S2 B1023 merc→wolf1 |
| SPIDER | CLERIC | spider | 4 | 4 | 0 | 0.57 | S1 B2104 spider→merc |
| SPIDER | CLERIC | wolf | 3 | 2 | 0 | 0.27 | S7 B2469 wolf1→merc |
| SPIDER | FIGHTER | hero | 8 | 1 | 0 | 0.08 | S1 B287 hero→wolf1 |
| SPIDER | FIGHTER | spider | 5 | 5 | 0 | 0.58 | S1 B1552 spider→merc |
| SPIDER | FIGHTER | wolf | 5 | 5 | 0 | 0.30 | S1 B1808 wolf1→hero |
| SPIDER | ROGUE | hero | 4 | 2 | 0 | 0.13 | S1 B305 hero→wolf1 |
| SPIDER | ROGUE | merc | 6 | 0 | 0 | 0.03 | S2 B2595 merc→spider |
| SPIDER | ROGUE | spider | 5 | 5 | 0 | 0.57 | S7 B2385 spider→merc |
| SPIDER | ROGUE | wolf | 2 | 0 | 0 | -0.01 | S1 B2329 wolf1→hero |
| SPIDER | WIZARD | hero | 3 | 0 | 0 | 0.00 | S1 B2157 hero→spider |
| SPIDER | WIZARD | merc | 9 | 1 | 0 | 0.06 | S1 B1107 merc→spider |
| SPIDER | WIZARD | spider | 3 | 3 | 0 | 0.56 | S7 B541 spider→merc |
| SPIDER | WIZARD | wolf | 3 | 1 | 0 | 0.30 | S1 B390 wolf1→merc |
| SPINNE | CLERIC | hero | 1 | 0 | 0 | -0.04 | S1 B1428 hero→spider |
| SPINNE | CLERIC | merc | 9 | 1 | 0 | 0.11 | S7 B2219 merc→spider |
| SPINNE | CLERIC | spider | 2 | 2 | 0 | 0.54 | S2 B1160 spider→merc |
| SPINNE | FIGHTER | hero | 7 | 0 | 0 | 0.05 | S2 B559 hero→spider |
| SPINNE | FIGHTER | spider | 2 | 2 | 0 | 0.56 | S2 B1058 spider→hero |
| SPINNE | ROGUE | hero | 6 | 0 | 0 | 0.01 | S1 B535 hero→spider |
| SPINNE | ROGUE | merc | 8 | 0 | 0 | 0.03 | S7 B1878 merc→spider |
| SPINNE | ROGUE | spider | 2 | 2 | 0 | 0.54 | S2 B1248 spider→merc |
| SPINNE | WIZARD | hero | 2 | 0 | 0 | -0.04 | S1 B1485 hero→spider |
| SPINNE | WIZARD | merc | 8 | 1 | 0 | 0.08 | S1 B1605 merc→spider |
| SPINNE | WIZARD | spider | 1 | 1 | 0 | 0.54 | S2 B1159 spider→merc |
| WIEDERGAENGER3 | CLERIC | merc | 8 | 2 | 0 | 0.17 | S2 B2123 merc→zombie1 |
| WIEDERGAENGER3 | CLERIC | zombie | 7 | 7 | 0 | 1.15 | S2 B949 zombie1→hero |
| WIEDERGAENGER3 | FIGHTER | hero | 4 | 2 | 0 | 0.15 | S1 B1934 hero→zombie2 |
| WIEDERGAENGER3 | FIGHTER | zombie | 12 | 12 | 0 | 0.76 | S7 B2346 zombie2→hero |
| WIEDERGAENGER3 | ROGUE | hero | 4 | 1 | 0 | 0.19 | S2 B2563 hero→zombie2 |
| WIEDERGAENGER3 | ROGUE | merc | 8 | 1 | 0 | 0.07 | S7 B1586 merc→zombie2 |
| WIEDERGAENGER3 | ROGUE | zombie | 7 | 7 | 0 | 0.87 | S2 B413 zombie3→hero |
| WIEDERGAENGER3 | WIZARD | merc | 8 | 2 | 0 | 0.13 | S1 B1598 merc→zombie2 |
| WIEDERGAENGER3 | WIZARD | zombie | 11 | 11 | 0 | 1.08 | S1 B2433 zombie3→hero |
| WOLVES | CLERIC | merc | 8 | 5 | 0 | 1.19 | S2 B2435 merc→wolf3 |
| WOLVES | CLERIC | wolf | 12 | 6 | 0 | 0.44 | S1 B377 wolf1→merc |
| WOLVES | FIGHTER | hero | 8 | 2 | 0 | 0.18 | S1 B1099 hero→wolf2 |
| WOLVES | FIGHTER | wolf | 13 | 13 | 0 | 0.44 | S1 B688 wolf3→hero |
| WOLVES | ROGUE | hero | 7 | 3 | 0 | 0.90 | S1 B1228 hero→wolf2 |
| WOLVES | ROGUE | merc | 7 | 4 | 0 | 0.42 | S2 B1083 merc→wolf3 |
| WOLVES | ROGUE | wolf | 13 | 8 | 0 | 0.43 | S1 B436 wolf1→merc |
| WOLVES | WIZARD | merc | 10 | 5 | 0 | 0.88 | S2 B2599 merc→wolf3 |
| WOLVES | WIZARD | wolf | 14 | 6 | 0 | 0.44 | S1 B377 wolf1→merc |


## Ursachen an main (Umsetzen 3), je Gruppe rot mit Bild

Nachgestellt am Rechner mit Kaufmodellen, Seed 7, an main 76f8242ac. Schalter: `SCHAU_709=1` (Plan), `DIAG709=1` (Teile und Blick beim
Aufschlag, Blick neu in `treffen_709`), `SPUR709=1` (Lücke Bild für Bild).

| Gruppe | Angreifer (Luft an main) | rot | Ursache | Stelle |
|---|---|---|---|---|
| A | Wolf, Grimmzahn (98) am Schildträger | WOLVES/FIGHTER Bild 716 wolf2 → hero: Schnauze 0,24 m vor dem Körper, 0,10 m vor dem Schild | Nur von der Seite (−60°) erreicht die Schnauze den Körper; dieser Platz fällt durch, weil der Umriss 0,07 m Luft hat und 0,13 m verlangt sind (`BISS_UMRISS` + `ABWEHR_VOR` für die Abwehrhaltung, auch beim Treffer). Gerade und bis ±40° hält der Schild die Schnauze auf (`voll` falsch); genommen wird der beste Teilplatz | `godot/kampf/figur.gd:2851`, `:2867` (Filter), `:2895` (Teilplatz) |
| B | Spinne (Bisskette), Jungwolf (Sprung) | SPIDER/ROGUE Seed 7 Bild 2385 spider → merc 0,57 m | Der Weg „Schnauze an den Körper“ gilt nur für „Biss“; Bisskette und Sprungbiss behalten den alten Abstand aus dem Rand | `godot/kampf/figur.gd:2773` |
| C | Held, Söldner (201) | GRAK/CLERIC Bild 1387 hero → grak: Stab 0,27 m vor dem Körper; Blick 139,9°, Ziel liegt bei 64,9° | Ist der Schlagplatz besetzt, tritt der Held um bis zu 75° um das Ziel herum (717 C), der Blick bleibt aber der alte (vorher gerechnet) | `godot/kampf/figur.gd:3771` (Blick) vor `:3777` (Versatz) |
| D | Skelett (45), Wiedergänger (37) | SKELETONS/WIZARD Bild 842 skel2 → hero: Hand 0,97 m vor dem Körper | Ohne Waffe in `traegt()` gibt es keinen Plan; Stand nach festem Maß aus dem Modell (`hieb[0]`) | `godot/kampf/figur.gd:3282` |
| E | Grabhund (72) | GRABHUNDE/WIZARD Bild 508 hound2 → hero 0,60 m | Am Bissplatz (Schnauze am Körper, 1,12 m) liegt der Umriss an jedem Winkel −0,18 bis −0,75 m in anderen; kein Platz gilt, Rückfall auf den alten Abstand 1,76 m. Gegen die Regel „kein Angriff ohne Reichweite: wer keinen freien Platz hat, wartet“ (Sokrates 25.11., 16:57) | `godot/kampf/figur.gd:2867`, Rückfall `:2918` ff. |
| F | Söldner mit Schwert (schnelle Hiebe) | WOLVES/CLERIC Bild 1541 merc → wolf2: 0,11 m bei −1 Bild, 0,67 m beim Aufschlag | Plan, Platz und Blick stimmen; SS_SwordAttack3 fährt 0,4–0,6 m je Bild (30 fps), die Klinge läuft zwischen zwei Bildern am Körper vorbei, kein Bild zeigt die Berührung | `hieb_plan` `godot/kampf/figur.gd:4544` (Ziel −2 cm in nur einem Abtastpunkt) |
| G | Goblin, Krogg, Grak mit Waffe am Schildträger | GOBLINS/FIGHTER Bild 803 gob2 → hero: Waffe 0,01 m am Schild, 0,19 m vor dem Körper | Treffer landet im Schild: der Plan stellt den Stand auch dann, wenn der Schild die Waffe aufhält (kein Platz am Schild vorbei) | `godot/kampf/figur.gd:3284`–`3289` |
| H | zu tief (25, meist Goblin) | GRIMM/ROGUE Bild 2002 wolf1 → merc −0,22 m | nicht untersucht | offen |

Gruppe A gemessen mit einer Ausgabezeile vor `figur.gd:2867` (nur am Rechner, nicht im Zweig): `709 Filter wolf2 -60°: l2 1.22/0.10 w2
0.72/0.05 r2 0.07/0.13 h2 0.98 bild true voll true`; alle anderen Winkel `voll false` oder Luft unter null.

## Stand Arena: claude/moritz-1589.2 d3c8600e9 (1589.4, nicht in main)

Die Arena aus 1589.4 liegt nicht in main (71 Commits voraus, `figur.gd` 1715 Zeilen anders, `wege_15894` fehlt in main; Archiv 28.11.,
20:54 „1589.4 erst grün nach main“). Gleich gemessen (Kaufmodelle aus derselben Ablage, 276 Kämpfe, alle gelaufen):
Summe 1790 Treffer, 837 Luft, 27 zu tief; davon 223 Treffer aus über 1 m.

Befund I (nur Arena): wer keinen freien Platz nach den Kapseln findet, wartet ohne Angriff (`figur.gd:2545` `ohne_biss`, `:3339`
`ohne_hieb`, spielt Knurren oder Stehen), der Treffer der Regeln fällt trotzdem (`kampfort.gd:1497` `hurt`). Rot: WOLVES/CLERIC Seed 7
Bild 472 wolf3 → hero 6,43 m, Bewegung „Knurren“. Die Ursachen C (Blick vor dem Versatz, Arena `figur.gd:3321`), D (Skelett ohne Plan,
`:2756`) und B (`:2370`) stehen dort unverändert.

| Angreifer | Treffer | Luft | zu tief | größte Lücke m | Bild |
|---|---|---|---|---|---|
| merc | 527 | 171 | 0 | 9.59 | GRIMM/ROGUE S1 B2561 merc→grimm |
| hero | 356 | 148 | 0 | 6.61 | SPIDER/FIGHTER S2 B1627 hero→wolf1 |
| wolf | 238 | 113 | 7 | 6.98 | RATS/CLERIC S2 B376 wolf3→hero |
| hound | 89 | 88 | 0 | 6.81 | GRABHUNDE/CLERIC S1 B313 hound3→merc |
| skel | 63 | 63 | 0 | 1.10 | SKELETONS/CLERIC S2 B465 skel3→hero |
| gob | 209 | 60 | 15 | 0.37 | GOBLINS/FIGHTER S7 B1340 gob3→hero |
| zombie | 60 | 60 | 0 | 1.13 | WIEDERGAENGER3/CLERIC S2 B807 zombie1→hero |
| krogg | 54 | 24 | 0 | 0.13 | KROGG/CLERIC S2 B744 krogg→merc |
| spider | 24 | 24 | 0 | 5.53 | SPIDER/CLERIC S1 B1365 spider→merc |
| slugb | 23 | 21 | 0 | 1.82 | SLUGS/CLERIC S2 B625 slugb→hero |
| grimm | 24 | 14 | 0 | 8.59 | GRIMM/ROGUE S1 B2256 grimm→hero |
| boar | 14 | 14 | 0 | 0.59 | BOARS/ROGUE S1 B1263 boar→merc |
| slug | 30 | 14 | 0 | 0.70 | SLUGS/ROGUE S2 B1661 slug→merc |
| centipede | 8 | 8 | 0 | 0.18 | CENTIPEDES/CLERIC S1 B341 centipede→hero |
| grak | 26 | 5 | 2 | 0.15 | GRAK/ROGUE S7 B2231 grak→merc |
| leech | 4 | 4 | 0 | 0.50 | LEECHES/FIGHTER S1 B286 leech→hero |
| bat | 33 | 3 | 3 | 0.08 | FLEDERMAUS/WIZARD S1 B146 bat→hero |
| cub | 5 | 3 | 0 | 0.52 | RUDEL/FIGHTER S7 B423 cub1→hero |
| rat | 3 | 0 | 0 | 0.03 | RATTE/ROGUE S1 B252 rat→hero |

### Tabelle Arena Art × Klasse × Angreifer

| Kampf | Klasse | Angreifer | Treffer | Luft | zu tief | größte Lücke m | Bild (Seed, Bild, Angreifer→Ziel) |
|---|---|---|---|---|---|---|---|
| BATS | CLERIC | hero | 1 | 1 | 0 | 1.52 | S2 B2506 hero→wolf3 |
| BATS | CLERIC | merc | 8 | 5 | 0 | 2.30 | S7 B462 merc→wolf2 |
| BATS | CLERIC | wolf | 24 | 14 | 2 | 5.07 | S2 B314 wolf3→hero |
| BATS | FIGHTER | hero | 8 | 7 | 0 | 2.47 | S7 B978 hero→wolf2 |
| BATS | FIGHTER | wolf | 28 | 18 | 3 | 2.79 | S2 B1616 wolf3→hero |
| BATS | ROGUE | hero | 11 | 9 | 0 | 3.38 | S1 B1274 hero→wolf2 |
| BATS | ROGUE | merc | 8 | 7 | 0 | 3.12 | S1 B1533 merc→wolf2 |
| BATS | ROGUE | wolf | 18 | 10 | 0 | 4.96 | S2 B314 wolf3→hero |
| BATS | WIZARD | merc | 6 | 5 | 0 | 2.30 | S7 B462 merc→wolf2 |
| BATS | WIZARD | wolf | 26 | 17 | 2 | 5.07 | S2 B314 wolf3→hero |
| BOARS | CLERIC | boar | 4 | 4 | 0 | 0.26 | S1 B903 boar→hero |
| BOARS | CLERIC | merc | 6 | 1 | 0 | 0.14 | S1 B390 merc→boar |
| BOARS | FIGHTER | boar | 4 | 4 | 0 | 0.51 | S2 B401 boar→hero |
| BOARS | FIGHTER | hero | 4 | 2 | 0 | 0.22 | S1 B527 hero→boar |
| BOARS | ROGUE | boar | 5 | 5 | 0 | 0.59 | S1 B1263 boar→merc |
| BOARS | ROGUE | hero | 5 | 1 | 0 | 0.11 | S2 B658 hero→boar |
| BOARS | ROGUE | merc | 9 | 2 | 0 | 0.15 | S1 B1062 merc→boar |
| BOARS | WIZARD | boar | 1 | 1 | 0 | 0.22 | S1 B267 boar→hero |
| BOARS | WIZARD | merc | 5 | 2 | 0 | 0.16 | S2 B567 merc→boar |
| CENTIPEDES | CLERIC | centipede | 2 | 2 | 0 | 0.18 | S1 B341 centipede→hero |
| CENTIPEDES | CLERIC | hero | 2 | 0 | 0 | -0.02 | S1 B157 hero→centipede |
| CENTIPEDES | CLERIC | merc | 4 | 1 | 0 | 0.10 | S1 B1692 merc→centipede |
| CENTIPEDES | FIGHTER | centipede | 1 | 1 | 0 | 0.14 | S1 B312 centipede→hero |
| CENTIPEDES | FIGHTER | hero | 4 | 2 | 0 | 0.09 | S2 B381 hero→centipede |
| CENTIPEDES | FIGHTER | merc | 2 | 2 | 0 | 1.22 | S2 B195 merc→centipede |
| CENTIPEDES | ROGUE | centipede | 2 | 2 | 0 | 0.13 | S1 B308 centipede→hero |
| CENTIPEDES | ROGUE | hero | 2 | 1 | 0 | 0.06 | S2 B284 hero→centipede |
| CENTIPEDES | ROGUE | merc | 4 | 1 | 0 | 0.09 | S7 B651 merc→centipede |
| CENTIPEDES | WIZARD | centipede | 3 | 3 | 0 | 0.17 | S1 B590 centipede→merc |
| CENTIPEDES | WIZARD | merc | 4 | 1 | 0 | 0.09 | S1 B1126 merc→centipede |
| FLEDERMAUS | CLERIC | bat | 7 | 1 | 0 | 0.07 | S1 B79 bat→hero |
| FLEDERMAUS | CLERIC | merc | 6 | 2 | 0 | 0.10 | S7 B171 merc→bat |
| FLEDERMAUS | FIGHTER | bat | 6 | 0 | 0 | -0.01 | S7 B77 bat→hero |
| FLEDERMAUS | FIGHTER | hero | 5 | 2 | 0 | 0.19 | S1 B342 hero→bat |
| FLEDERMAUS | ROGUE | bat | 13 | 0 | 2 | 0.03 | S1 B192 bat→hero |
| FLEDERMAUS | ROGUE | hero | 9 | 5 | 0 | 0.22 | S2 B1607 hero→bat |
| FLEDERMAUS | ROGUE | merc | 6 | 2 | 0 | 0.20 | S7 B429 merc→bat |
| FLEDERMAUS | WIZARD | bat | 7 | 2 | 1 | 0.08 | S1 B146 bat→hero |
| FLEDERMAUS | WIZARD | merc | 3 | 2 | 0 | 0.10 | S7 B171 merc→bat |
| GOBLINS | CLERIC | gob | 16 | 5 | 1 | 0.24 | S2 B1240 gob2→merc |
| GOBLINS | CLERIC | merc | 10 | 4 | 0 | 2.67 | S1 B1288 merc→gob3 |
| GOBLINS | FIGHTER | gob | 12 | 2 | 0 | 0.37 | S7 B1340 gob3→hero |
| GOBLINS | FIGHTER | hero | 11 | 3 | 0 | 0.47 | S7 B1593 hero→gob3 |
| GOBLINS | ROGUE | gob | 17 | 4 | 1 | 0.17 | S1 B2455 gob2→merc |
| GOBLINS | ROGUE | hero | 10 | 2 | 0 | 1.75 | S2 B1742 hero→gob3 |
| GOBLINS | ROGUE | merc | 10 | 4 | 0 | 2.15 | S7 B1806 merc→gob3 |
| GOBLINS | WIZARD | gob | 10 | 2 | 1 | 0.16 | S1 B904 gob2→merc |
| GOBLINS | WIZARD | merc | 10 | 2 | 0 | 2.12 | S7 B1730 merc→gob3 |
| GRABHUNDE | CLERIC | hero | 2 | 2 | 0 | 2.63 | S7 B1593 hero→hound2 |
| GRABHUNDE | CLERIC | hound | 26 | 26 | 0 | 6.81 | S1 B313 hound3→merc |
| GRABHUNDE | CLERIC | merc | 7 | 6 | 0 | 4.13 | S7 B502 merc→hound3 |
| GRABHUNDE | FIGHTER | hero | 6 | 3 | 0 | 3.84 | S7 B1077 hero→hound3 |
| GRABHUNDE | FIGHTER | hound | 20 | 20 | 0 | 6.62 | S1 B272 hound3→hero |
| GRABHUNDE | ROGUE | hero | 5 | 3 | 0 | 3.25 | S7 B1937 hero→hound2 |
| GRABHUNDE | ROGUE | hound | 19 | 18 | 0 | 6.60 | S2 B321 hound3→hero |
| GRABHUNDE | ROGUE | merc | 8 | 4 | 0 | 4.13 | S7 B502 merc→hound3 |
| GRABHUNDE | WIZARD | hero | 2 | 2 | 0 | 2.64 | S7 B1592 hero→hound2 |
| GRABHUNDE | WIZARD | hound | 24 | 24 | 0 | 6.81 | S1 B313 hound3→merc |
| GRABHUNDE | WIZARD | merc | 5 | 4 | 0 | 4.13 | S7 B502 merc→hound3 |
| GRAK | CLERIC | gob | 4 | 3 | 0 | 0.16 | S1 B1562 gob1→merc |
| GRAK | CLERIC | grak | 5 | 0 | 2 | -0.01 | S2 B1593 grak→merc |
| GRAK | CLERIC | hero | 5 | 0 | 0 | -0.02 | S2 B2557 hero→grak |
| GRAK | CLERIC | merc | 9 | 3 | 0 | 0.15 | S7 B2585 merc→grak |
| GRAK | FIGHTER | gob | 3 | 1 | 0 | 0.27 | S7 B2022 gob1→hero |
| GRAK | FIGHTER | grak | 7 | 2 | 0 | 0.13 | S1 B883 grak→hero |
| GRAK | FIGHTER | hero | 4 | 1 | 0 | 0.11 | S7 B2271 hero→grak |
| GRAK | ROGUE | gob | 4 | 3 | 0 | 0.28 | S7 B1395 gob1→merc |
| GRAK | ROGUE | grak | 9 | 3 | 0 | 0.15 | S7 B2231 grak→merc |
| GRAK | ROGUE | merc | 7 | 2 | 0 | 0.15 | S7 B2646 merc→grak |
| GRAK | WIZARD | gob | 4 | 3 | 0 | 0.16 | S1 B1596 gob1→merc |
| GRAK | WIZARD | grak | 5 | 0 | 0 | -0.01 | S2 B1593 grak→merc |
| GRAK | WIZARD | hero | 5 | 0 | 0 | 0.01 | S7 B1806 hero→grak |
| GRAK | WIZARD | merc | 9 | 2 | 0 | 0.13 | S7 B2676 merc→grak |
| GRIMM | CLERIC | grimm | 5 | 3 | 0 | 7.50 | S7 B2284 grimm→hero |
| GRIMM | CLERIC | hero | 6 | 6 | 0 | 6.38 | S1 B2104 hero→grimm |
| GRIMM | CLERIC | merc | 3 | 2 | 0 | 0.40 | S1 B2376 merc→grimm |
| GRIMM | CLERIC | wolf | 9 | 6 | 0 | 5.52 | S2 B1505 wolf1→merc |
| GRIMM | FIGHTER | grimm | 8 | 4 | 0 | 0.56 | S2 B2412 grimm→hero |
| GRIMM | FIGHTER | hero | 6 | 6 | 0 | 0.42 | S7 B1390 hero→grimm |
| GRIMM | FIGHTER | wolf | 9 | 1 | 0 | 0.21 | S7 B1658 wolf2→hero |
| GRIMM | ROGUE | grimm | 6 | 4 | 0 | 8.59 | S1 B2256 grimm→hero |
| GRIMM | ROGUE | merc | 5 | 4 | 0 | 9.59 | S1 B2561 merc→grimm |
| GRIMM | ROGUE | wolf | 7 | 4 | 0 | 0.44 | S7 B2693 wolf1→merc |
| GRIMM | WIZARD | grimm | 5 | 3 | 0 | 7.51 | S7 B2283 grimm→hero |
| GRIMM | WIZARD | hero | 6 | 6 | 0 | 6.38 | S1 B2104 hero→grimm |
| GRIMM | WIZARD | merc | 3 | 2 | 0 | 0.40 | S1 B2376 merc→grimm |
| GRIMM | WIZARD | wolf | 9 | 6 | 0 | 5.52 | S2 B1505 wolf1→merc |
| KOBOLDS | CLERIC | gob | 11 | 0 | 1 | 0.05 | S7 B2156 gob1→hero |
| KOBOLDS | CLERIC | merc | 10 | 4 | 0 | 2.49 | S1 B2058 merc→gob3 |
| KOBOLDS | FIGHTER | gob | 13 | 0 | 0 | -0.02 | S7 B1968 gob2→hero |
| KOBOLDS | FIGHTER | hero | 6 | 1 | 0 | 0.70 | S1 B1036 hero→gob3 |
| KOBOLDS | ROGUE | gob | 7 | 0 | 0 | -0.01 | S7 B1670 gob3→hero |
| KOBOLDS | ROGUE | hero | 12 | 12 | 0 | 1.91 | S7 B957 hero→gob2 |
| KOBOLDS | ROGUE | merc | 10 | 1 | 0 | 0.22 | S7 B636 merc→gob2 |
| KOBOLDS | WIZARD | gob | 10 | 0 | 0 | -0.02 | S2 B1888 gob3→hero |
| KOBOLDS | WIZARD | merc | 9 | 4 | 0 | 2.49 | S1 B2058 merc→gob3 |
| KROGG | CLERIC | hero | 3 | 1 | 0 | 0.07 | S7 B692 hero→krogg |
| KROGG | CLERIC | krogg | 12 | 3 | 0 | 0.13 | S1 B711 krogg→merc |
| KROGG | CLERIC | merc | 12 | 0 | 0 | 0.03 | S2 B1543 merc→krogg |
| KROGG | FIGHTER | hero | 9 | 0 | 0 | -0.01 | S1 B746 hero→krogg |
| KROGG | FIGHTER | krogg | 16 | 14 | 0 | 0.08 | S1 B147 krogg→hero |
| KROGG | ROGUE | krogg | 14 | 4 | 0 | 0.12 | S1 B684 krogg→merc |
| KROGG | ROGUE | merc | 8 | 0 | 0 | -0.00 | S1 B545 merc→krogg |
| KROGG | WIZARD | hero | 4 | 1 | 0 | 0.06 | S7 B691 hero→krogg |
| KROGG | WIZARD | krogg | 12 | 3 | 0 | 0.13 | S1 B711 krogg→merc |
| KROGG | WIZARD | merc | 12 | 0 | 0 | 0.03 | S2 B1543 merc→krogg |
| LEECHES | CLERIC | leech | 1 | 1 | 0 | 0.35 | S1 B257 leech→hero |
| LEECHES | CLERIC | merc | 4 | 1 | 0 | 0.07 | S7 B728 merc→leech |
| LEECHES | FIGHTER | hero | 3 | 1 | 0 | 0.11 | S1 B110 hero→leech |
| LEECHES | FIGHTER | leech | 1 | 1 | 0 | 0.50 | S1 B286 leech→hero |
| LEECHES | ROGUE | hero | 2 | 2 | 0 | 0.18 | S1 B142 hero→leech |
| LEECHES | ROGUE | leech | 1 | 1 | 0 | 0.24 | S1 B329 leech→hero |
| LEECHES | ROGUE | merc | 4 | 2 | 0 | 0.10 | S1 B520 merc→leech |
| LEECHES | WIZARD | leech | 1 | 1 | 0 | 0.37 | S1 B290 leech→hero |
| LEECHES | WIZARD | merc | 3 | 1 | 0 | 0.07 | S7 B728 merc→leech |
| RATS | CLERIC | merc | 8 | 3 | 0 | 3.12 | S7 B507 merc→wolf2 |
| RATS | CLERIC | wolf | 9 | 1 | 0 | 6.98 | S2 B376 wolf3→hero |
| RATS | FIGHTER | hero | 8 | 1 | 0 | 0.49 | S1 B893 hero→wolf3 |
| RATS | FIGHTER | wolf | 9 | 1 | 0 | 5.60 | S7 B1225 wolf2→hero |
| RATS | ROGUE | hero | 8 | 4 | 0 | 0.32 | S7 B1349 hero→wolf3 |
| RATS | ROGUE | merc | 9 | 1 | 0 | 3.12 | S7 B507 merc→wolf2 |
| RATS | ROGUE | wolf | 5 | 2 | 0 | 0.11 | S1 B1518 wolf2→hero |
| RATS | WIZARD | merc | 9 | 2 | 0 | 3.12 | S7 B507 merc→wolf2 |
| RATS | WIZARD | wolf | 10 | 1 | 0 | 6.98 | S2 B376 wolf3→hero |
| RATTE | CLERIC | merc | 4 | 0 | 0 | 0.00 | S7 B611 merc→rat |
| RATTE | CLERIC | rat | 1 | 0 | 0 | -0.01 | S1 B183 rat→hero |
| RATTE | FIGHTER | hero | 3 | 0 | 0 | 0.05 | S2 B156 hero→rat |
| RATTE | FIGHTER | rat | 1 | 0 | 0 | -0.01 | S1 B288 rat→hero |
| RATTE | ROGUE | hero | 2 | 0 | 0 | 0.02 | S1 B110 hero→rat |
| RATTE | ROGUE | merc | 4 | 0 | 0 | 0.01 | S1 B399 merc→rat |
| RATTE | ROGUE | rat | 1 | 0 | 0 | 0.03 | S1 B252 rat→hero |
| RATTE | WIZARD | merc | 3 | 0 | 0 | 0.00 | S7 B611 merc→rat |
| RUDEL | CLERIC | cub | 1 | 1 | 0 | 0.40 | S7 B933 cub1→hero |
| RUDEL | CLERIC | merc | 4 | 2 | 0 | 0.10 | S1 B1126 merc→cub1 |
| RUDEL | CLERIC | wolf | 2 | 0 | 0 | -0.01 | S2 B483 wolf1→hero |
| RUDEL | FIGHTER | cub | 2 | 2 | 0 | 0.52 | S7 B423 cub1→hero |
| RUDEL | FIGHTER | hero | 7 | 1 | 0 | 0.17 | S1 B1261 hero→wolf1 |
| RUDEL | FIGHTER | wolf | 2 | 0 | 0 | -0.03 | S1 B333 wolf1→hero |
| RUDEL | ROGUE | cub | 2 | 0 | 0 | -0.03 | S7 B1045 cub1→hero |
| RUDEL | ROGUE | hero | 8 | 0 | 0 | 0.05 | S1 B1061 hero→wolf1 |
| RUDEL | ROGUE | merc | 6 | 2 | 0 | 0.17 | S1 B1398 merc→wolf1 |
| RUDEL | ROGUE | wolf | 3 | 1 | 0 | 0.31 | S1 B1201 wolf1→merc |
| RUDEL | WIZARD | merc | 6 | 4 | 0 | 0.26 | S7 B747 merc→cub1 |
| RUDEL | WIZARD | wolf | 2 | 1 | 0 | 0.37 | S1 B254 wolf1→merc |
| SCOUT | CLERIC | merc | 5 | 0 | 0 | 0.03 | S1 B1700 merc→scout |
| SCOUT | FIGHTER | gob | 3 | 3 | 0 | 0.16 | S1 B349 gob1→hero |
| SCOUT | FIGHTER | hero | 6 | 0 | 0 | 0.02 | S7 B1005 hero→scout |
| SCOUT | ROGUE | gob | 1 | 0 | 0 | -0.06 | S7 B778 gob1→merc |
| SCOUT | ROGUE | hero | 8 | 0 | 0 | 0.01 | S1 B240 hero→gob1 |
| SCOUT | ROGUE | merc | 6 | 1 | 0 | 0.06 | S7 B1333 merc→scout |
| SCOUT | WIZARD | gob | 1 | 0 | 0 | -0.06 | S1 B337 gob1→merc |
| SCOUT | WIZARD | merc | 7 | 0 | 0 | 0.03 | S2 B1896 merc→scout |
| SCOUTS | CLERIC | merc | 9 | 1 | 0 | 0.12 | S2 B1449 merc→gob2 |
| SCOUTS | FIGHTER | hero | 7 | 2 | 0 | 0.12 | S7 B2026 hero→gob2 |
| SCOUTS | ROGUE | hero | 6 | 0 | 0 | -0.01 | S7 B948 hero→gob1 |
| SCOUTS | ROGUE | merc | 9 | 2 | 0 | 0.16 | S2 B2491 merc→gob3 |
| SCOUTS | WIZARD | merc | 8 | 0 | 0 | 0.01 | S1 B2305 merc→gob3 |
| SHAMANS | CLERIC | gob | 29 | 14 | 4 | 0.19 | S1 B1471 gob1→merc |
| SHAMANS | CLERIC | merc | 9 | 5 | 0 | 2.95 | S2 B1033 merc→gob1 |
| SHAMANS | FIGHTER | gob | 16 | 1 | 1 | 0.22 | S2 B951 gob1→hero |
| SHAMANS | FIGHTER | hero | 10 | 5 | 0 | 0.75 | S7 B934 hero→gob1 |
| SHAMANS | ROGUE | gob | 24 | 8 | 0 | 0.22 | S1 B384 gob1→merc |
| SHAMANS | ROGUE | hero | 10 | 7 | 0 | 3.99 | S2 B629 hero→gob1 |
| SHAMANS | ROGUE | merc | 10 | 4 | 0 | 3.07 | S2 B1031 merc→gob1 |
| SHAMANS | WIZARD | gob | 24 | 11 | 6 | 0.16 | S1 B415 gob1→merc |
| SHAMANS | WIZARD | hero | 10 | 6 | 0 | 3.34 | S2 B603 hero→gob1 |
| SHAMANS | WIZARD | merc | 10 | 5 | 0 | 2.93 | S2 B1021 merc→gob1 |
| SKELETONS | CLERIC | hero | 10 | 3 | 0 | 1.02 | S2 B1843 hero→skel3 |
| SKELETONS | CLERIC | merc | 11 | 0 | 0 | 0.03 | S7 B1666 merc→skel3 |
| SKELETONS | CLERIC | skel | 12 | 12 | 0 | 1.10 | S2 B465 skel3→hero |
| SKELETONS | FIGHTER | hero | 9 | 2 | 0 | 0.69 | S2 B647 hero→skel2 |
| SKELETONS | FIGHTER | merc | 8 | 7 | 0 | 4.30 | S1 B718 merc→skel2 |
| SKELETONS | FIGHTER | skel | 19 | 19 | 0 | 0.76 | S1 B1352 skel2→hero |
| SKELETONS | ROGUE | hero | 10 | 5 | 0 | 1.91 | S1 B2403 hero→skel2 |
| SKELETONS | ROGUE | merc | 12 | 1 | 0 | 2.42 | S2 B1010 merc→skel1 |
| SKELETONS | ROGUE | skel | 14 | 14 | 0 | 0.89 | S2 B465 skel3→hero |
| SKELETONS | WIZARD | merc | 12 | 1 | 0 | 2.46 | S2 B937 merc→skel1 |
| SKELETONS | WIZARD | skel | 18 | 18 | 0 | 1.10 | S2 B465 skel3→hero |
| SLUGS | CLERIC | merc | 8 | 0 | 0 | 0.05 | S1 B2606 merc→slugb |
| SLUGS | CLERIC | slug | 8 | 2 | 0 | 0.37 | S2 B1548 slug→merc |
| SLUGS | CLERIC | slugb | 8 | 7 | 0 | 1.82 | S2 B625 slugb→hero |
| SLUGS | FIGHTER | hero | 9 | 4 | 0 | 0.41 | S2 B2209 hero→slug |
| SLUGS | FIGHTER | merc | 1 | 1 | 0 | 0.36 | S7 B2491 merc→slug |
| SLUGS | FIGHTER | slug | 9 | 8 | 0 | 0.23 | S2 B1137 slug→hero |
| SLUGS | FIGHTER | slugb | 5 | 5 | 0 | 0.23 | S2 B1340 slugb→hero |
| SLUGS | ROGUE | hero | 5 | 3 | 0 | 0.62 | S1 B1491 hero→slugb |
| SLUGS | ROGUE | merc | 8 | 0 | 0 | 0.05 | S2 B2694 merc→slugb |
| SLUGS | ROGUE | slug | 6 | 2 | 0 | 0.70 | S2 B1661 slug→merc |
| SLUGS | ROGUE | slugb | 5 | 4 | 0 | 0.98 | S2 B1377 slugb→merc |
| SLUGS | WIZARD | merc | 8 | 0 | 0 | 0.01 | S7 B1664 merc→slugb |
| SLUGS | WIZARD | slug | 7 | 2 | 0 | 0.37 | S2 B1548 slug→merc |
| SLUGS | WIZARD | slugb | 5 | 5 | 0 | 1.82 | S2 B625 slugb→hero |
| SPIDER | CLERIC | hero | 3 | 3 | 0 | 5.96 | S1 B1494 hero→spider |
| SPIDER | CLERIC | merc | 6 | 2 | 0 | 0.09 | S7 B768 merc→spider |
| SPIDER | CLERIC | spider | 4 | 4 | 0 | 5.53 | S1 B1365 spider→merc |
| SPIDER | CLERIC | wolf | 3 | 2 | 0 | 0.45 | S7 B1556 wolf1→merc |
| SPIDER | FIGHTER | hero | 9 | 2 | 0 | 6.61 | S2 B1627 hero→wolf1 |
| SPIDER | FIGHTER | spider | 5 | 5 | 0 | 4.36 | S1 B1413 spider→merc |
| SPIDER | FIGHTER | wolf | 5 | 0 | 0 | -0.01 | S1 B1768 wolf1→hero |
| SPIDER | ROGUE | hero | 4 | 3 | 0 | 0.27 | S7 B2006 hero→spider |
| SPIDER | ROGUE | merc | 6 | 2 | 0 | 0.11 | S2 B864 merc→wolf1 |
| SPIDER | ROGUE | spider | 5 | 5 | 0 | 5.08 | S2 B448 spider→hero |
| SPIDER | ROGUE | wolf | 3 | 1 | 0 | 0.41 | S7 B2701 wolf1→merc |
| SPIDER | WIZARD | hero | 3 | 0 | 0 | 0.02 | S1 B2162 hero→spider |
| SPIDER | WIZARD | merc | 9 | 2 | 0 | 0.09 | S7 B768 merc→spider |
| SPIDER | WIZARD | spider | 3 | 3 | 0 | 5.17 | S2 B517 spider→hero |
| SPIDER | WIZARD | wolf | 3 | 1 | 0 | 0.21 | S1 B397 wolf1→merc |
| SPINNE | CLERIC | hero | 1 | 0 | 0 | -0.05 | S1 B1452 hero→spider |
| SPINNE | CLERIC | merc | 9 | 3 | 0 | 0.16 | S7 B2269 merc→spider |
| SPINNE | CLERIC | spider | 2 | 2 | 0 | 0.53 | S2 B1192 spider→merc |
| SPINNE | FIGHTER | hero | 7 | 1 | 0 | 0.07 | S1 B1964 hero→spider |
| SPINNE | FIGHTER | spider | 2 | 2 | 0 | 0.50 | S1 B1128 spider→hero |
| SPINNE | ROGUE | hero | 6 | 1 | 0 | 0.30 | S1 B1616 hero→spider |
| SPINNE | ROGUE | merc | 8 | 2 | 0 | 0.07 | S1 B777 merc→spider |
| SPINNE | ROGUE | spider | 2 | 2 | 0 | 0.53 | S2 B1279 spider→merc |
| SPINNE | WIZARD | hero | 2 | 0 | 0 | -0.04 | S1 B1497 hero→spider |
| SPINNE | WIZARD | merc | 8 | 3 | 0 | 0.09 | S7 B1960 merc→spider |
| SPINNE | WIZARD | spider | 1 | 1 | 0 | 0.53 | S2 B1192 spider→merc |
| WIEDERGAENGER3 | CLERIC | merc | 11 | 4 | 0 | 2.39 | S2 B910 merc→zombie1 |
| WIEDERGAENGER3 | CLERIC | zombie | 12 | 12 | 0 | 1.13 | S2 B807 zombie1→hero |
| WIEDERGAENGER3 | FIGHTER | hero | 8 | 0 | 0 | 0.03 | S2 B2264 hero→zombie3 |
| WIEDERGAENGER3 | FIGHTER | zombie | 21 | 21 | 0 | 0.80 | S7 B1651 zombie2→hero |
| WIEDERGAENGER3 | ROGUE | hero | 5 | 2 | 0 | 0.61 | S7 B2330 hero→zombie3 |
| WIEDERGAENGER3 | ROGUE | merc | 10 | 7 | 0 | 2.40 | S2 B965 merc→zombie1 |
| WIEDERGAENGER3 | ROGUE | zombie | 12 | 12 | 0 | 0.87 | S2 B387 zombie3→hero |
| WIEDERGAENGER3 | WIZARD | merc | 11 | 2 | 0 | 2.39 | S2 B944 merc→zombie1 |
| WIEDERGAENGER3 | WIZARD | zombie | 15 | 15 | 0 | 1.08 | S2 B387 zombie3→hero |
| WOLVES | CLERIC | merc | 9 | 6 | 0 | 3.18 | S7 B1486 merc→wolf2 |
| WOLVES | CLERIC | wolf | 14 | 8 | 0 | 6.43 | S2 B418 wolf3→hero |
| WOLVES | FIGHTER | hero | 7 | 7 | 0 | 1.31 | S2 B1587 hero→wolf3 |
| WOLVES | FIGHTER | wolf | 11 | 1 | 0 | 0.31 | S1 B689 wolf3→hero |
| WOLVES | ROGUE | hero | 7 | 4 | 0 | 1.53 | S1 B1160 hero→wolf2 |
| WOLVES | ROGUE | merc | 8 | 4 | 0 | 0.61 | S7 B1480 merc→wolf2 |
| WOLVES | ROGUE | wolf | 13 | 11 | 0 | 6.30 | S7 B472 wolf3→hero |
| WOLVES | WIZARD | merc | 9 | 7 | 0 | 3.18 | S7 B1486 merc→wolf2 |
| WOLVES | WIZARD | wolf | 14 | 6 | 0 | 6.43 | S2 B418 wolf3→hero |

