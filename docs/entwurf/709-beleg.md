# 709 Beleg: Messung an main nach der Arena, Ursachen rot (Kampf, 30.11.)

Auftrag: `docs/vorgang/709.md` (30.11., 17:48, Messteil bis 15 $, Chef 👍 17:28). Kein Spielcode. Zweig `claude/kampf-709b`.
Ida (29.11., `claude/ida-709`) maß main 76f8242ac vor 2071; ihr Stand steht unten als Vergleich, ihr alter Text liegt in Git (Commit 7d319efd6c dieses Zweigs: Abschrift von 144ab072dd).

## Quelle (Umsetzen 1)

Epic Games, „Motion Warping in Unreal Engine“, Dokumentation Unreal Engine 5.9, Seite ohne Datum, neu abgerufen 30.11.2026, 18:00
(dev.epicgames.com/documentation/en-us/unreal-engine/motion-warping-in-unreal-engine): „a feature where you can dynamically adjust a
character's root motion to align to targets“; ein benanntes Ziel (Warp Target) wird zur Laufzeit gesetzt, in einem Fenster der
Angriffsbewegung bis zum Trefferzeitpunkt wird die Wurzelbewegung (Lage und Drehung getrennt) so verzogen, dass die Figur am Ende des
Fensters an Ort und Blick des Ziels steht. Passt für die Arena an main: ja, als Grundsatz „ein Treffpunkt je Angriff, Lage und Blick
zusammen, gesetzt nach allen Platzanpassungen“; heute rechnet jeder Angriffsweg den Stand einmal und verschiebt ihn danach ohne neuen
Blick und ohne neue Prüfung (Gruppen blick, platz unten).

## Messung (Umsetzen 2) an origin/main 6facb711a9

`godot/tests/treffen_709.gd` (Stand 5857abb14b: nur Ausgabe in mm, Abstand, Gruppe; Grenzen `LUFT_M` 0,05 und `TIEF_M` −0,06 und
Fenster ±3 unverändert), Kaufmodelle am Rechner (`bau_am_rechner.py --cache --laden`, Kaufrepo 0010f9a), alle 23 Arten aus
`probe.gd` FOES × `KLASSEN=FIGHTER,CLERIC,WIZARD,ROGUE` × Seeds 7, 1, 2, `TREFF_LOG=1`: **276 Kämpfe, alle gelaufen**
(Seed 7: 92, Seed 1: 92, Seed 2: 92; Ende 49/53/49 gewonnen, 10/8/5 verloren, Rest nach 2700 Bildern offen).

**Summe nach dem Test: 1787 Treffer, 719 Luft, 35 zu tief** (Seed 7: 619/261 Befunde, Seed 1: 605/269, Seed 2: 563/224).
Ida an 76f8242ac: 1659 Treffer, 594 Luft, 25 zu tief. Die Zeilen unten sind aus den Treffer-Zeilen (mm gerundet: 718 Luft,
33 zu tief). Zwei Läufe derselben Seeds weichen um 1–3 Treffer je Seed ab (Bildfolge nicht ganz gleich).
„wolf“ im Kampf BATS ist die Fledermaus (Kennung wolf1–3 im Kampf Fledermäuse).

| Angreifer | Treffer | Luft | zu tief | größte Lücke m | Bild | Ida 76f8242ac (Treffer/Luft/tief) |
|---|---|---|---|---|---|---|
| merc | 537 | 160 | 0 | 4.29 | SKELETONS/FIGHTER S1 B717 merc→skel2 | 489/106/0 |
| hero | 311 | 114 | 3 | 3.99 | SHAMANS/ROGUE S2 B629 hero→gob1 | 331/95/1 |
| skel | 83 | 83 | 0 | 1.06 | SKELETONS/CLERIC S1 B2668 skel3→hero | 45/45/0 |
| zombie | 76 | 76 | 0 | 1.09 | WIEDERGAENGER3/CLERIC S7 B182 zombie1→hero | 37/37/0 |
| hound | 83 | 75 | 0 | 6.72 | GRABHUNDE/WIZARD S1 B275 hound3→hero | 76/72/0 |
| wolf | 248 | 70 | 9 | 5.08 | BATS/CLERIC S2 B314 wolf3→hero | 238/77/2 |
| krogg | 54 | 19 | 0 | 0.14 | KROGG/ROGUE S1 B662 krogg→merc | 53/25/0 |
| bat | 34 | 18 | 1 | 0.08 | FLEDERMAUS/CLERIC S2 B305 bat→hero | 33/0/1 |
| slugb | 18 | 18 | 0 | 0.23 | SLUGS/FIGHTER S7 B993 slugb→hero | 23/10/3 |
| spider | 18 | 18 | 0 | 5.24 | SPIDER/CLERIC S7 B1921 spider→hero | 24/24/0 |
| boar | 15 | 15 | 0 | 0.51 | BOARS/FIGHTER S7 B518 boar→hero | 14/14/0 |
| slug | 31 | 14 | 0 | 0.23 | SLUGS/FIGHTER S7 B787 slug→hero | 29/2/0 |
| grimm | 24 | 13 | 0 | 6.20 | GRIMM/CLERIC S7 B1799 grimm→merc | 24/21/0 |
| gob | 217 | 8 | 20 | 0.36 | GOBLINS/FIGHTER S7 B1334 gob3→hero | 205/50/18 |
| centipede | 5 | 5 | 0 | 0.14 | CENTIPEDES/FIGHTER S1 B312 centipede→hero | 8/8/0 |
| cub | 4 | 4 | 0 | 0.58 | RUDEL/CLERIC S7 B534 cub1→merc | 2/1/0 |
| grak | 22 | 4 | 0 | 0.38 | GRAK/FIGHTER S2 B1606 grak→merc | 21/3/0 |
| leech | 4 | 4 | 0 | 0.50 | LEECHES/FIGHTER S1 B284 leech→hero | 4/4/0 |
| rat | 3 | 0 | 0 | 0.04 | RATTE/ROGUE S1 B252 rat→hero | 3/0/0 |

### Tabelle Art × Klasse × Angreifer (Seeds 7, 1, 2 zusammen)

| Kampf | Klasse | Angreifer | Treffer | Luft | zu tief | größte Lücke m | Bild |
|---|---|---|---|---|---|---|---|
| BATS | CLERIC | hero | 1 | 1 | 0 | 1.74 | BATS/CLERIC S7 B2353 hero→wolf3 |
| BATS | CLERIC | merc | 10 | 1 | 0 | 0.09 | BATS/CLERIC S2 B170 merc→wolf2 |
| BATS | CLERIC | wolf | 26 | 11 | 0 | 5.08 | BATS/CLERIC S2 B314 wolf3→hero |
| BATS | FIGHTER | hero | 8 | 7 | 0 | 2.31 | BATS/FIGHTER S7 B2668 hero→wolf3 |
| BATS | FIGHTER | wolf | 28 | 16 | 2 | 2.79 | BATS/FIGHTER S2 B1697 wolf3→hero |
| BATS | ROGUE | hero | 5 | 2 | 0 | 2.32 | BATS/ROGUE S2 B2554 hero→wolf3 |
| BATS | ROGUE | merc | 11 | 3 | 0 | 0.15 | BATS/ROGUE S2 B2069 merc→wolf1 |
| BATS | ROGUE | wolf | 28 | 14 | 3 | 4.96 | BATS/ROGUE S2 B314 wolf3→hero |
| BATS | WIZARD | hero | 3 | 3 | 0 | 0.74 | BATS/WIZARD S7 B2419 hero→wolf2 |
| BATS | WIZARD | merc | 9 | 1 | 0 | 0.09 | BATS/WIZARD S2 B170 merc→wolf2 |
| BATS | WIZARD | wolf | 27 | 13 | 0 | 5.08 | BATS/WIZARD S2 B314 wolf3→hero |
| BOARS | CLERIC | boar | 3 | 3 | 0 | 0.13 | BOARS/CLERIC S7 B835 boar→hero |
| BOARS | CLERIC | merc | 5 | 2 | 0 | 0.17 | BOARS/CLERIC S1 B392 merc→boar |
| BOARS | FIGHTER | boar | 4 | 4 | 0 | 0.51 | BOARS/FIGHTER S7 B518 boar→hero |
| BOARS | FIGHTER | hero | 4 | 2 | 0 | 0.22 | BOARS/FIGHTER S1 B527 hero→boar |
| BOARS | ROGUE | boar | 5 | 5 | 0 | 0.14 | BOARS/ROGUE S1 B949 boar→hero |
| BOARS | ROGUE | hero | 4 | 1 | 0 | 0.06 | BOARS/ROGUE S7 B719 hero→boar |
| BOARS | ROGUE | merc | 9 | 2 | 0 | 0.10 | BOARS/ROGUE S7 B319 merc→boar |
| BOARS | WIZARD | boar | 3 | 3 | 0 | 0.13 | BOARS/WIZARD S7 B869 boar→hero |
| BOARS | WIZARD | merc | 4 | 2 | 0 | 0.18 | BOARS/WIZARD S1 B426 merc→boar |
| CENTIPEDES | CLERIC | centipede | 2 | 2 | 0 | 0.10 | CENTIPEDES/CLERIC S7 B576 centipede→hero |
| CENTIPEDES | CLERIC | hero | 3 | 1 | 0 | 0.28 | CENTIPEDES/CLERIC S1 B523 hero→centipede |
| CENTIPEDES | CLERIC | merc | 3 | 1 | 0 | 0.08 | CENTIPEDES/CLERIC S1 B404 merc→centipede |
| CENTIPEDES | FIGHTER | centipede | 1 | 1 | 0 | 0.14 | CENTIPEDES/FIGHTER S1 B312 centipede→hero |
| CENTIPEDES | FIGHTER | hero | 4 | 1 | 0 | 0.07 | CENTIPEDES/FIGHTER S2 B205 hero→centipede |
| CENTIPEDES | FIGHTER | merc | 2 | 2 | 0 | 3.96 | CENTIPEDES/FIGHTER S2 B121 merc→centipede |
| CENTIPEDES | ROGUE | centipede | 1 | 1 | 0 | 0.13 | CENTIPEDES/ROGUE S2 B449 centipede→hero |
| CENTIPEDES | ROGUE | hero | 3 | 1 | 0 | 0.09 | CENTIPEDES/ROGUE S1 B502 hero→centipede |
| CENTIPEDES | ROGUE | merc | 4 | 2 | 0 | 0.09 | CENTIPEDES/ROGUE S7 B290 merc→centipede |
| CENTIPEDES | WIZARD | centipede | 1 | 1 | 0 | 0.11 | CENTIPEDES/WIZARD S1 B240 centipede→hero |
| CENTIPEDES | WIZARD | merc | 3 | 1 | 0 | 0.09 | CENTIPEDES/WIZARD S7 B294 merc→centipede |
| FLEDERMAUS | CLERIC | bat | 9 | 9 | 0 | 0.08 | FLEDERMAUS/CLERIC S2 B305 bat→hero |
| FLEDERMAUS | CLERIC | merc | 9 | 4 | 0 | 0.14 | FLEDERMAUS/CLERIC S7 B660 merc→bat |
| FLEDERMAUS | FIGHTER | bat | 6 | 0 | 1 | -0.01 | FLEDERMAUS/FIGHTER S7 B77 bat→hero |
| FLEDERMAUS | FIGHTER | hero | 5 | 3 | 0 | 0.10 | FLEDERMAUS/FIGHTER S7 B473 hero→bat |
| FLEDERMAUS | ROGUE | bat | 10 | 0 | 0 | 0.03 | FLEDERMAUS/ROGUE S7 B77 bat→hero |
| FLEDERMAUS | ROGUE | hero | 2 | 2 | 0 | 0.07 | FLEDERMAUS/ROGUE S7 B695 hero→bat |
| FLEDERMAUS | ROGUE | merc | 10 | 3 | 0 | 0.15 | FLEDERMAUS/ROGUE S1 B1679 merc→bat |
| FLEDERMAUS | WIZARD | bat | 9 | 9 | 0 | 0.08 | FLEDERMAUS/WIZARD S2 B305 bat→hero |
| FLEDERMAUS | WIZARD | merc | 9 | 3 | 0 | 0.14 | FLEDERMAUS/WIZARD S7 B660 merc→bat |
| GOBLINS | CLERIC | gob | 13 | 0 | 0 | 0.01 | GOBLINS/CLERIC S7 B1903 gob1→hero |
| GOBLINS | CLERIC | merc | 12 | 1 | 0 | 2.78 | GOBLINS/CLERIC S1 B1780 merc→gob1 |
| GOBLINS | FIGHTER | gob | 12 | 2 | 0 | 0.36 | GOBLINS/FIGHTER S7 B1334 gob3→hero |
| GOBLINS | FIGHTER | hero | 11 | 3 | 0 | 0.27 | GOBLINS/FIGHTER S7 B917 hero→gob2 |
| GOBLINS | ROGUE | gob | 10 | 0 | 3 | -0.01 | GOBLINS/ROGUE S2 B1704 gob3→hero |
| GOBLINS | ROGUE | hero | 6 | 1 | 0 | 0.74 | GOBLINS/ROGUE S2 B601 hero→gob2 |
| GOBLINS | ROGUE | merc | 10 | 3 | 0 | 2.58 | GOBLINS/ROGUE S2 B1021 merc→gob1 |
| GOBLINS | WIZARD | gob | 15 | 0 | 1 | 0.00 | GOBLINS/WIZARD S1 B299 gob1→hero |
| GOBLINS | WIZARD | merc | 8 | 2 | 0 | 2.49 | GOBLINS/WIZARD S1 B1323 merc→gob3 |
| GRABHUNDE | CLERIC | hero | 1 | 1 | 0 | 1.61 | GRABHUNDE/CLERIC S1 B1372 hero→hound2 |
| GRABHUNDE | CLERIC | hound | 23 | 23 | 0 | 6.71 | GRABHUNDE/CLERIC S7 B311 hound3→hero |
| GRABHUNDE | CLERIC | merc | 6 | 2 | 0 | 4.14 | GRABHUNDE/CLERIC S7 B1498 merc→hound3 |
| GRABHUNDE | FIGHTER | hero | 6 | 4 | 0 | 3.85 | GRABHUNDE/FIGHTER S7 B1542 hero→hound3 |
| GRABHUNDE | FIGHTER | hound | 19 | 19 | 0 | 6.62 | GRABHUNDE/FIGHTER S7 B310 hound3→hero |
| GRABHUNDE | FIGHTER | merc | 1 | 0 | 0 | -0.04 | GRABHUNDE/FIGHTER S1 B2626 merc→hound1 |
| GRABHUNDE | ROGUE | hero | 4 | 3 | 0 | 3.38 | GRABHUNDE/ROGUE S7 B652 hero→hound3 |
| GRABHUNDE | ROGUE | hound | 21 | 13 | 0 | 6.60 | GRABHUNDE/ROGUE S7 B314 hound3→hero |
| GRABHUNDE | ROGUE | merc | 10 | 0 | 0 | 0.03 | GRABHUNDE/ROGUE S1 B1605 merc→hound2 |
| GRABHUNDE | WIZARD | hound | 20 | 20 | 0 | 6.72 | GRABHUNDE/WIZARD S1 B275 hound3→hero |
| GRABHUNDE | WIZARD | merc | 6 | 3 | 0 | 3.58 | GRABHUNDE/WIZARD S7 B1429 merc→hound3 |
| GRAK | CLERIC | gob | 4 | 0 | 0 | 0.00 | GRAK/CLERIC S7 B1044 gob1→hero |
| GRAK | CLERIC | grak | 5 | 0 | 0 | -0.00 | GRAK/CLERIC S2 B2588 grak→merc |
| GRAK | CLERIC | hero | 4 | 3 | 0 | 0.21 | GRAK/CLERIC S7 B666 hero→grak |
| GRAK | CLERIC | merc | 7 | 3 | 0 | 1.37 | GRAK/CLERIC S2 B1783 merc→gob1 |
| GRAK | FIGHTER | gob | 3 | 1 | 0 | 0.28 | GRAK/FIGHTER S7 B1972 gob1→hero |
| GRAK | FIGHTER | grak | 8 | 4 | 0 | 0.38 | GRAK/FIGHTER S2 B1606 grak→merc |
| GRAK | FIGHTER | hero | 4 | 3 | 0 | 2.91 | GRAK/FIGHTER S7 B2179 hero→grak |
| GRAK | ROGUE | gob | 3 | 0 | 0 | -0.00 | GRAK/ROGUE S2 B1492 gob1→hero |
| GRAK | ROGUE | grak | 5 | 0 | 0 | -0.02 | GRAK/ROGUE S7 B780 grak→merc |
| GRAK | ROGUE | merc | 9 | 2 | 0 | 0.44 | GRAK/ROGUE S7 B1071 merc→gob1 |
| GRAK | WIZARD | gob | 4 | 0 | 0 | 0.00 | GRAK/WIZARD S7 B1045 gob1→hero |
| GRAK | WIZARD | grak | 4 | 0 | 0 | -0.00 | GRAK/WIZARD S2 B2447 grak→merc |
| GRAK | WIZARD | hero | 4 | 2 | 0 | 0.24 | GRAK/WIZARD S7 B667 hero→grak |
| GRAK | WIZARD | merc | 8 | 3 | 0 | 1.40 | GRAK/WIZARD S2 B1641 merc→gob1 |
| GRIMM | CLERIC | grimm | 4 | 2 | 0 | 6.20 | GRIMM/CLERIC S7 B1799 grimm→merc |
| GRIMM | CLERIC | hero | 3 | 1 | 0 | 0.62 | GRIMM/CLERIC S1 B1384 hero→grimm |
| GRIMM | CLERIC | merc | 3 | 1 | 0 | 0.27 | GRIMM/CLERIC S2 B170 merc→grimm |
| GRIMM | CLERIC | wolf | 5 | 0 | 1 | -0.01 | GRIMM/CLERIC S1 B599 wolf2→merc |
| GRIMM | FIGHTER | grimm | 8 | 6 | 0 | 0.57 | GRIMM/FIGHTER S2 B1485 grimm→hero |
| GRIMM | FIGHTER | hero | 6 | 5 | 0 | 0.24 | GRIMM/FIGHTER S1 B979 hero→grimm |
| GRIMM | FIGHTER | wolf | 8 | 0 | 0 | -0.01 | GRIMM/FIGHTER S7 B1695 wolf2→hero |
| GRIMM | ROGUE | grimm | 8 | 3 | 0 | 0.56 | GRIMM/ROGUE S1 B344 grimm→merc |
| GRIMM | ROGUE | merc | 6 | 4 | 0 | 0.39 | GRIMM/ROGUE S2 B1220 merc→grimm |
| GRIMM | ROGUE | wolf | 6 | 0 | 0 | -0.01 | GRIMM/ROGUE S1 B603 wolf2→merc |
| GRIMM | WIZARD | grimm | 4 | 2 | 0 | 6.20 | GRIMM/WIZARD S7 B1799 grimm→merc |
| GRIMM | WIZARD | hero | 3 | 1 | 0 | 0.62 | GRIMM/WIZARD S1 B1384 hero→grimm |
| GRIMM | WIZARD | merc | 3 | 1 | 0 | 0.27 | GRIMM/WIZARD S2 B170 merc→grimm |
| GRIMM | WIZARD | wolf | 5 | 0 | 1 | -0.01 | GRIMM/WIZARD S1 B599 wolf2→merc |
| KOBOLDS | CLERIC | gob | 14 | 0 | 0 | -0.02 | KOBOLDS/CLERIC S7 B197 gob1→hero |
| KOBOLDS | CLERIC | merc | 11 | 5 | 0 | 2.78 | KOBOLDS/CLERIC S1 B486 merc→gob3 |
| KOBOLDS | FIGHTER | gob | 15 | 0 | 1 | -0.02 | KOBOLDS/FIGHTER S7 B196 gob1→hero |
| KOBOLDS | FIGHTER | hero | 7 | 0 | 0 | 0.03 | KOBOLDS/FIGHTER S1 B1202 hero→gob2 |
| KOBOLDS | FIGHTER | merc | 1 | 1 | 0 | 2.71 | KOBOLDS/FIGHTER S2 B2585 merc→gob2 |
| KOBOLDS | ROGUE | gob | 23 | 0 | 0 | -0.02 | KOBOLDS/ROGUE S7 B197 gob1→hero |
| KOBOLDS | ROGUE | hero | 9 | 9 | 0 | 1.90 | KOBOLDS/ROGUE S1 B1691 hero→gob2 |
| KOBOLDS | ROGUE | merc | 13 | 7 | 0 | 2.94 | KOBOLDS/ROGUE S1 B491 merc→gob3 |
| KOBOLDS | WIZARD | gob | 15 | 0 | 1 | -0.02 | KOBOLDS/WIZARD S7 B197 gob1→hero |
| KOBOLDS | WIZARD | merc | 9 | 5 | 0 | 2.83 | KOBOLDS/WIZARD S7 B2035 merc→gob3 |
| KROGG | CLERIC | hero | 3 | 0 | 1 | -0.02 | KROGG/CLERIC S7 B581 hero→krogg |
| KROGG | CLERIC | krogg | 12 | 3 | 0 | 0.10 | KROGG/CLERIC S7 B1268 krogg→merc |
| KROGG | CLERIC | merc | 12 | 0 | 0 | 0.04 | KROGG/CLERIC S2 B1568 merc→krogg |
| KROGG | FIGHTER | hero | 9 | 0 | 0 | -0.00 | KROGG/FIGHTER S7 B343 hero→krogg |
| KROGG | FIGHTER | krogg | 16 | 9 | 0 | 0.11 | KROGG/FIGHTER S2 B2276 krogg→hero |
| KROGG | ROGUE | krogg | 14 | 4 | 0 | 0.14 | KROGG/ROGUE S1 B662 krogg→merc |
| KROGG | ROGUE | merc | 8 | 0 | 0 | -0.00 | KROGG/ROGUE S1 B559 merc→krogg |
| KROGG | WIZARD | hero | 4 | 0 | 1 | 0.05 | KROGG/WIZARD S2 B1653 hero→krogg |
| KROGG | WIZARD | krogg | 12 | 3 | 0 | 0.10 | KROGG/WIZARD S7 B1268 krogg→merc |
| KROGG | WIZARD | merc | 12 | 0 | 0 | 0.04 | KROGG/WIZARD S2 B1568 merc→krogg |
| LEECHES | CLERIC | leech | 2 | 2 | 0 | 0.25 | LEECHES/CLERIC S1 B262 leech→hero |
| LEECHES | CLERIC | merc | 3 | 0 | 0 | 0.05 | LEECHES/CLERIC S7 B352 merc→leech |
| LEECHES | FIGHTER | hero | 3 | 1 | 0 | 0.11 | LEECHES/FIGHTER S1 B110 hero→leech |
| LEECHES | FIGHTER | leech | 1 | 1 | 0 | 0.50 | LEECHES/FIGHTER S1 B284 leech→hero |
| LEECHES | ROGUE | hero | 3 | 3 | 0 | 0.22 | LEECHES/ROGUE S1 B583 hero→leech |
| LEECHES | ROGUE | merc | 3 | 1 | 0 | 0.05 | LEECHES/ROGUE S1 B488 merc→leech |
| LEECHES | WIZARD | leech | 1 | 1 | 0 | 0.25 | LEECHES/WIZARD S1 B296 leech→hero |
| LEECHES | WIZARD | merc | 3 | 0 | 0 | 0.02 | LEECHES/WIZARD S1 B455 merc→leech |
| RATS | CLERIC | merc | 10 | 3 | 0 | 0.85 | RATS/CLERIC S7 B1900 merc→wolf3 |
| RATS | CLERIC | wolf | 9 | 0 | 0 | -0.01 | RATS/CLERIC S2 B1048 wolf2→merc |
| RATS | FIGHTER | hero | 8 | 0 | 0 | 0.01 | RATS/FIGHTER S7 B1869 hero→wolf3 |
| RATS | FIGHTER | wolf | 9 | 0 | 0 | -0.01 | RATS/FIGHTER S7 B800 wolf1→hero |
| RATS | ROGUE | hero | 7 | 4 | 0 | 0.55 | RATS/ROGUE S7 B1431 hero→wolf2 |
| RATS | ROGUE | merc | 8 | 1 | 0 | 0.37 | RATS/ROGUE S7 B1933 merc→wolf3 |
| RATS | ROGUE | wolf | 15 | 4 | 0 | 0.11 | RATS/ROGUE S2 B442 wolf3→hero |
| RATS | WIZARD | merc | 6 | 1 | 0 | 0.21 | RATS/WIZARD S1 B551 merc→wolf3 |
| RATS | WIZARD | wolf | 10 | 0 | 0 | -0.01 | RATS/WIZARD S7 B1784 wolf3→hero |
| RATTE | CLERIC | merc | 3 | 0 | 0 | -0.02 | RATTE/CLERIC S2 B95 merc→rat |
| RATTE | CLERIC | rat | 1 | 0 | 0 | 0.00 | RATTE/CLERIC S1 B183 rat→hero |
| RATTE | FIGHTER | hero | 3 | 0 | 0 | 0.04 | RATTE/FIGHTER S2 B156 hero→rat |
| RATTE | FIGHTER | rat | 1 | 0 | 0 | -0.01 | RATTE/FIGHTER S1 B288 rat→hero |
| RATTE | ROGUE | hero | 3 | 0 | 0 | 0.02 | RATTE/ROGUE S1 B110 hero→rat |
| RATTE | ROGUE | merc | 3 | 0 | 0 | -0.02 | RATTE/ROGUE S2 B95 merc→rat |
| RATTE | ROGUE | rat | 1 | 0 | 0 | 0.04 | RATTE/ROGUE S1 B252 rat→hero |
| RATTE | WIZARD | merc | 2 | 0 | 0 | -0.02 | RATTE/WIZARD S2 B95 merc→rat |
| RUDEL | CLERIC | cub | 1 | 1 | 0 | 0.58 | RUDEL/CLERIC S7 B534 cub1→merc |
| RUDEL | CLERIC | merc | 3 | 3 | 0 | 0.15 | RUDEL/CLERIC S7 B390 merc→wolf1 |
| RUDEL | CLERIC | wolf | 2 | 0 | 0 | -0.01 | RUDEL/CLERIC S1 B247 wolf1→hero |
| RUDEL | FIGHTER | cub | 1 | 1 | 0 | 0.52 | RUDEL/FIGHTER S7 B407 cub1→hero |
| RUDEL | FIGHTER | hero | 6 | 6 | 0 | 0.18 | RUDEL/FIGHTER S2 B691 hero→wolf1 |
| RUDEL | FIGHTER | wolf | 2 | 0 | 0 | -0.01 | RUDEL/FIGHTER S1 B270 wolf1→hero |
| RUDEL | ROGUE | cub | 1 | 1 | 0 | 0.57 | RUDEL/ROGUE S7 B535 cub1→merc |
| RUDEL | ROGUE | hero | 6 | 5 | 0 | 0.16 | RUDEL/ROGUE S1 B1106 hero→cub1 |
| RUDEL | ROGUE | merc | 4 | 3 | 0 | 0.14 | RUDEL/ROGUE S1 B907 merc→wolf1 |
| RUDEL | ROGUE | wolf | 3 | 0 | 0 | -0.01 | RUDEL/ROGUE S1 B285 wolf1→hero |
| RUDEL | WIZARD | cub | 1 | 1 | 0 | 0.58 | RUDEL/WIZARD S7 B534 cub1→merc |
| RUDEL | WIZARD | merc | 4 | 2 | 0 | 0.21 | RUDEL/WIZARD S1 B1433 merc→cub1 |
| RUDEL | WIZARD | wolf | 3 | 0 | 0 | -0.01 | RUDEL/WIZARD S1 B247 wolf1→hero |
| SCOUT | CLERIC | gob | 3 | 0 | 0 | 0.00 | SCOUT/CLERIC S1 B323 gob1→hero |
| SCOUT | CLERIC | hero | 2 | 1 | 0 | 0.44 | SCOUT/CLERIC S7 B1471 hero→gob1 |
| SCOUT | CLERIC | merc | 6 | 1 | 0 | 0.06 | SCOUT/CLERIC S7 B804 merc→gob1 |
| SCOUT | FIGHTER | gob | 4 | 4 | 0 | 0.16 | SCOUT/FIGHTER S1 B348 gob1→hero |
| SCOUT | FIGHTER | hero | 7 | 2 | 0 | 0.08 | SCOUT/FIGHTER S1 B1612 hero→scout |
| SCOUT | ROGUE | gob | 4 | 0 | 0 | 0.01 | SCOUT/ROGUE S7 B1708 gob1→hero |
| SCOUT | ROGUE | hero | 5 | 0 | 0 | -0.01 | SCOUT/ROGUE S1 B768 hero→gob1 |
| SCOUT | ROGUE | merc | 7 | 0 | 0 | 0.03 | SCOUT/ROGUE S2 B1208 merc→scout |
| SCOUT | WIZARD | gob | 5 | 0 | 0 | 0.01 | SCOUT/WIZARD S7 B1576 gob1→hero |
| SCOUT | WIZARD | hero | 1 | 1 | 0 | 0.44 | SCOUT/WIZARD S7 B1471 hero→gob1 |
| SCOUT | WIZARD | merc | 6 | 1 | 0 | 0.06 | SCOUT/WIZARD S7 B804 merc→gob1 |
| SCOUTS | CLERIC | hero | 1 | 0 | 0 | 0.00 | SCOUTS/CLERIC S2 B2212 hero→gob2 |
| SCOUTS | CLERIC | merc | 9 | 1 | 0 | 0.09 | SCOUTS/CLERIC S1 B1810 merc→gob3 |
| SCOUTS | FIGHTER | hero | 7 | 1 | 0 | 0.13 | SCOUTS/FIGHTER S7 B2147 hero→gob2 |
| SCOUTS | ROGUE | hero | 7 | 0 | 0 | -0.01 | SCOUTS/ROGUE S7 B1629 hero→gob1 |
| SCOUTS | ROGUE | merc | 10 | 2 | 0 | 0.13 | SCOUTS/ROGUE S2 B1017 merc→gob2 |
| SCOUTS | WIZARD | hero | 1 | 0 | 0 | 0.04 | SCOUTS/WIZARD S7 B2220 hero→gob2 |
| SCOUTS | WIZARD | merc | 8 | 1 | 0 | 0.15 | SCOUTS/WIZARD S2 B2356 merc→gob2 |
| SHAMANS | CLERIC | gob | 17 | 0 | 3 | -0.02 | SHAMANS/CLERIC S7 B1651 gob3→hero |
| SHAMANS | CLERIC | merc | 12 | 4 | 0 | 2.19 | SHAMANS/CLERIC S7 B1883 merc→gob1 |
| SHAMANS | FIGHTER | gob | 16 | 1 | 2 | 0.20 | SHAMANS/FIGHTER S2 B965 gob1→hero |
| SHAMANS | FIGHTER | hero | 10 | 4 | 0 | 0.78 | SHAMANS/FIGHTER S7 B933 hero→gob1 |
| SHAMANS | ROGUE | gob | 18 | 0 | 2 | -0.01 | SHAMANS/ROGUE S7 B1678 gob3→hero |
| SHAMANS | ROGUE | hero | 7 | 1 | 0 | 3.99 | SHAMANS/ROGUE S2 B629 hero→gob1 |
| SHAMANS | ROGUE | merc | 8 | 3 | 0 | 2.51 | SHAMANS/ROGUE S1 B1313 merc→gob1 |
| SHAMANS | WIZARD | gob | 19 | 0 | 7 | -0.02 | SHAMANS/WIZARD S7 B1663 gob3→hero |
| SHAMANS | WIZARD | hero | 8 | 1 | 0 | 0.42 | SHAMANS/WIZARD S2 B666 hero→gob1 |
| SHAMANS | WIZARD | merc | 9 | 2 | 0 | 2.18 | SHAMANS/WIZARD S7 B1923 merc→gob1 |
| SKELETONS | CLERIC | hero | 4 | 4 | 0 | 0.58 | SKELETONS/CLERIC S2 B2154 hero→skel2 |
| SKELETONS | CLERIC | merc | 9 | 1 | 0 | 2.33 | SKELETONS/CLERIC S2 B2418 merc→skel1 |
| SKELETONS | CLERIC | skel | 21 | 21 | 0 | 1.06 | SKELETONS/CLERIC S1 B2668 skel3→hero |
| SKELETONS | FIGHTER | hero | 9 | 1 | 0 | 0.69 | SKELETONS/FIGHTER S2 B647 hero→skel2 |
| SKELETONS | FIGHTER | merc | 8 | 7 | 0 | 4.29 | SKELETONS/FIGHTER S1 B717 merc→skel2 |
| SKELETONS | FIGHTER | skel | 19 | 19 | 0 | 0.80 | SKELETONS/FIGHTER S7 B1128 skel2→hero |
| SKELETONS | ROGUE | hero | 5 | 4 | 0 | 2.58 | SKELETONS/ROGUE S2 B2119 hero→skel2 |
| SKELETONS | ROGUE | merc | 10 | 3 | 0 | 2.65 | SKELETONS/ROGUE S1 B2639 merc→skel3 |
| SKELETONS | ROGUE | skel | 24 | 24 | 0 | 0.97 | SKELETONS/ROGUE S7 B1474 skel3→hero |
| SKELETONS | WIZARD | hero | 1 | 0 | 0 | -0.01 | SKELETONS/WIZARD S1 B2636 hero→skel1 |
| SKELETONS | WIZARD | merc | 14 | 1 | 0 | 2.46 | SKELETONS/WIZARD S2 B1392 merc→skel1 |
| SKELETONS | WIZARD | skel | 19 | 19 | 0 | 1.06 | SKELETONS/WIZARD S7 B1469 skel3→hero |
| SLUGS | CLERIC | merc | 8 | 1 | 0 | 0.08 | SLUGS/CLERIC S1 B565 merc→slug |
| SLUGS | CLERIC | slug | 7 | 0 | 0 | -0.01 | SLUGS/CLERIC S7 B1122 slug→hero |
| SLUGS | CLERIC | slugb | 6 | 6 | 0 | 0.21 | SLUGS/CLERIC S7 B1363 slugb→merc |
| SLUGS | FIGHTER | hero | 9 | 3 | 0 | 0.41 | SLUGS/FIGHTER S2 B2080 hero→slug |
| SLUGS | FIGHTER | merc | 2 | 2 | 0 | 0.34 | SLUGS/FIGHTER S7 B2453 merc→slug |
| SLUGS | FIGHTER | slug | 9 | 8 | 0 | 0.23 | SLUGS/FIGHTER S7 B787 slug→hero |
| SLUGS | FIGHTER | slugb | 5 | 5 | 0 | 0.23 | SLUGS/FIGHTER S7 B993 slugb→hero |
| SLUGS | ROGUE | hero | 2 | 1 | 0 | 0.18 | SLUGS/ROGUE S2 B315 hero→slugb |
| SLUGS | ROGUE | merc | 11 | 1 | 0 | 0.08 | SLUGS/ROGUE S1 B525 merc→slug |
| SLUGS | ROGUE | slug | 11 | 6 | 0 | 0.16 | SLUGS/ROGUE S7 B792 slug→hero |
| SLUGS | ROGUE | slugb | 7 | 7 | 0 | 0.21 | SLUGS/ROGUE S7 B992 slugb→merc |
| SLUGS | WIZARD | merc | 6 | 0 | 0 | -0.01 | SLUGS/WIZARD S7 B890 merc→slug |
| SLUGS | WIZARD | slug | 4 | 0 | 0 | -0.01 | SLUGS/WIZARD S7 B572 slug→hero |
| SPIDER | CLERIC | hero | 3 | 0 | 0 | 0.05 | SPIDER/CLERIC S2 B570 hero→spider |
| SPIDER | CLERIC | merc | 7 | 1 | 0 | 0.05 | SPIDER/CLERIC S2 B1021 merc→wolf1 |
| SPIDER | CLERIC | spider | 4 | 4 | 0 | 5.24 | SPIDER/CLERIC S7 B1921 spider→hero |
| SPIDER | CLERIC | wolf | 4 | 0 | 0 | -0.01 | SPIDER/CLERIC S7 B1715 wolf1→hero |
| SPIDER | FIGHTER | hero | 8 | 2 | 0 | 0.18 | SPIDER/FIGHTER S2 B1072 hero→wolf1 |
| SPIDER | FIGHTER | merc | 2 | 0 | 0 | -0.01 | SPIDER/FIGHTER S2 B2496 merc→spider |
| SPIDER | FIGHTER | spider | 4 | 4 | 0 | 0.80 | SPIDER/FIGHTER S7 B1976 spider→hero |
| SPIDER | FIGHTER | wolf | 4 | 0 | 0 | -0.01 | SPIDER/FIGHTER S7 B308 wolf1→hero |
| SPIDER | ROGUE | hero | 1 | 0 | 0 | 0.03 | SPIDER/ROGUE S1 B1682 hero→spider |
| SPIDER | ROGUE | merc | 5 | 1 | 0 | 2.74 | SPIDER/ROGUE S1 B1994 merc→wolf1 |
| SPIDER | ROGUE | spider | 3 | 3 | 0 | 5.11 | SPIDER/ROGUE S7 B2029 spider→hero |
| SPIDER | ROGUE | wolf | 5 | 0 | 0 | -0.01 | SPIDER/ROGUE S7 B1824 wolf1→hero |
| SPIDER | WIZARD | hero | 4 | 0 | 0 | 0.00 | SPIDER/WIZARD S2 B922 hero→wolf1 |
| SPIDER | WIZARD | merc | 5 | 0 | 0 | 0.03 | SPIDER/WIZARD S1 B569 merc→wolf1 |
| SPIDER | WIZARD | spider | 3 | 3 | 0 | 5.18 | SPIDER/WIZARD S1 B1526 spider→hero |
| SPIDER | WIZARD | wolf | 4 | 0 | 0 | -0.01 | SPIDER/WIZARD S1 B406 wolf1→hero |
| SPINNE | CLERIC | hero | 1 | 1 | 0 | 0.06 | SPINNE/CLERIC S1 B2443 hero→spider |
| SPINNE | CLERIC | merc | 7 | 3 | 0 | 0.10 | SPINNE/CLERIC S2 B496 merc→spider |
| SPINNE | CLERIC | spider | 2 | 2 | 0 | 0.26 | SPINNE/CLERIC S1 B232 spider→hero |
| SPINNE | FIGHTER | hero | 6 | 1 | 0 | 0.05 | SPINNE/FIGHTER S7 B1983 hero→spider |
| SPINNE | FIGHTER | spider | 1 | 1 | 0 | 0.56 | SPINNE/FIGHTER S1 B225 spider→hero |
| SPINNE | ROGUE | hero | 5 | 0 | 0 | 0.03 | SPINNE/ROGUE S7 B1421 hero→spider |
| SPINNE | ROGUE | merc | 8 | 2 | 0 | 0.07 | SPINNE/ROGUE S1 B1535 merc→spider |
| SPINNE | WIZARD | hero | 1 | 1 | 0 | 0.06 | SPINNE/WIZARD S2 B721 hero→spider |
| SPINNE | WIZARD | merc | 8 | 4 | 0 | 0.11 | SPINNE/WIZARD S7 B2000 merc→spider |
| SPINNE | WIZARD | spider | 1 | 1 | 0 | 0.26 | SPINNE/WIZARD S1 B232 spider→hero |
| WIEDERGAENGER3 | CLERIC | merc | 9 | 4 | 0 | 2.67 | WIEDERGAENGER3/CLERIC S2 B1930 merc→zombie1 |
| WIEDERGAENGER3 | CLERIC | zombie | 19 | 19 | 0 | 1.09 | WIEDERGAENGER3/CLERIC S7 B182 zombie1→hero |
| WIEDERGAENGER3 | FIGHTER | hero | 8 | 1 | 0 | 0.05 | WIEDERGAENGER3/FIGHTER S2 B1612 hero→zombie2 |
| WIEDERGAENGER3 | FIGHTER | zombie | 21 | 21 | 0 | 0.80 | WIEDERGAENGER3/FIGHTER S7 B1634 zombie2→hero |
| WIEDERGAENGER3 | ROGUE | hero | 8 | 2 | 1 | 0.08 | WIEDERGAENGER3/ROGUE S1 B1984 hero→zombie3 |
| WIEDERGAENGER3 | ROGUE | merc | 10 | 8 | 0 | 2.56 | WIEDERGAENGER3/ROGUE S1 B2663 merc→zombie3 |
| WIEDERGAENGER3 | ROGUE | zombie | 19 | 19 | 0 | 0.92 | WIEDERGAENGER3/ROGUE S7 B182 zombie1→hero |
| WIEDERGAENGER3 | WIZARD | merc | 12 | 3 | 0 | 2.62 | WIEDERGAENGER3/WIZARD S2 B1499 merc→zombie1 |
| WIEDERGAENGER3 | WIZARD | zombie | 17 | 17 | 0 | 1.09 | WIEDERGAENGER3/WIZARD S7 B182 zombie1→hero |
| WOLVES | CLERIC | merc | 10 | 7 | 0 | 2.60 | WOLVES/CLERIC S7 B2147 merc→wolf3 |
| WOLVES | CLERIC | wolf | 13 | 1 | 1 | 0.18 | WOLVES/CLERIC S7 B805 wolf2→merc |
| WOLVES | FIGHTER | hero | 7 | 0 | 0 | 0.03 | WOLVES/FIGHTER S1 B2326 hero→wolf3 |
| WOLVES | FIGHTER | wolf | 11 | 5 | 0 | 0.17 | WOLVES/FIGHTER S7 B691 wolf2→hero |
| WOLVES | ROGUE | hero | 8 | 3 | 0 | 0.07 | WOLVES/ROGUE S7 B1022 hero→wolf2 |
| WOLVES | ROGUE | merc | 9 | 6 | 0 | 3.09 | WOLVES/ROGUE S1 B2229 merc→wolf3 |
| WOLVES | ROGUE | wolf | 9 | 3 | 0 | 0.18 | WOLVES/ROGUE S7 B797 wolf2→merc |
| WOLVES | WIZARD | merc | 7 | 6 | 0 | 2.95 | WOLVES/WIZARD S1 B1716 merc→wolf3 |
| WOLVES | WIZARD | wolf | 12 | 3 | 1 | 0.18 | WOLVES/WIZARD S7 B805 wolf2→merc |


## Ursachen an main (Umsetzen 3), je Gruppe rot

Jeder Treffer mit Luft oder zu tief trägt im Test eine Gruppe nach dem Zustand des Angreifers beim Aufschlag (`_ursache`,
`GRUPPE=…` zählt nur diese). Verteilung der 754 Befunde (Messung oben):

| Gruppe | Befunde | Angreifer | größte Lücke | Ursache | Stelle (main 6facb711a9) |
|---|---|---|---|---|---|
| ruhe | 104 | Söldner 56, Held 17, Grabhund 21, Spinne 8, Grimmzahn 2 | 6,72 m GRABHUNDE/WIZARD S1 B275 hound3 → hero, „Stehen“ | Kein freier Platz: die Figur wartet ohne Angriff (Knurren, Stehen, Kampfhaltung), die Regeln haben den Treffer aber schon gewürfelt, er fällt trotzdem | Warten: `kampf/figur.gd:2568` (ohne_biss), `:3115` und `:3362` (ohne_hieb); Treffer fällt: `kampf/kampfort.gd:1509` (hurt, ohne Rückfrage an die Figur) |
| platz ohne Reichweite | 299 | Söldner 64, Held 50, Fledermaus 64, Grabhund 53, Wildschwein 15, Grimmzahn 11, Spinne 10, übrige 32 | 5,08 m BATS/CLERIC S2 B314 Fledermaus → hero | Es gibt keinen Platz, an dem die Waffe den Körper erreicht und der eigene Körper frei bleibt; jeder Weg fällt auf einen Rückfallplatz zurück und greift von dort an. Fledermaus: „so weit heran, wie es frei ist“, dann Biss aus 1,95 m (Ausgabe „1589.4 Ausfall wolf3 … wolf1 ende 0.26“: der Platz am Helden ist besetzt). Grabhund: an allen 7 Winkeln braucht die Schnauze 1,16–1,26 m, der eigene Körper vor Schild und Klinge 1,26–1,91 m (`SCHAU_709`: „Stand 1.82 (Schnauze 1.17, Körper 1.82)“), genommen wird der Teilplatz, Schnauze 0,41 m davor. Held/Söldner: schnelle Schwerthiebe zwischen zwei Bildern (Ida F) und Rückfall | Fledermaus `kampf/figur.gd:3143`–`3155`; Biss-Rückfall `:2494`, `:2504`–`2508` (teil) und `:2532`ff.; Plan `hieb_plan` `:4188` |
| ohnewaffe | 159 | Skelett 83, Wiedergänger 76 | 1,09 m WIEDERGAENGER3/CLERIC S7 B182 zombie1 → hero | Gegner auf zwei Beinen ohne Waffe in der Hand: `_hieb` plant nur mit Waffe (`traegt()`), sonst Stand nach festem Maß `hieb[0]`; die Hand bleibt 0,6–1,1 m vor dem Körper | `kampf/figur.gd:2779` (Plan nur mit Waffe), `:2773` (festes Maß) |
| blick | 85 | Held 47, Söldner 38 | 1,49 m GOBLINS/WIZARD S1 B1735 merc → gob3 | Ist der Schlagplatz besetzt, tritt er um 25–75° um das Ziel herum, der Blick bleibt der vorher gerechnete (`DIAG709`: „Drehung −166,7°, zum Ziel −91,7°“), die Klinge schlägt 75° neben das Ziel | `kampf/figur.gd:3344` (Blick) vor `:3365`–`3373` (Versatz), benutzt `:3438` |
| platz am Schild | 71 | Krogg 19, Säureschnecken 20, Wolf 11, Goblin 8, Fledermaus 8, übrige 5 | 0,39 m GRABHUNDE/FIGHTER S1 B772 hound1 → hero | Schild davor: der Plan findet keinen Platz am Schild vorbei und nimmt den besten Teilplatz, Waffe oder Maul enden am Schild (Wolf am Schildträger: Schnauze 0,17 m vor dem Körper, am Schild) | `kampf/figur.gd:2494`, `:2504`–`2508` (teil), `_hieb` ohne Prüfung `:2781`–`2786` |
| zu tief | 35 | Goblin 20, Fledermaus 6, Wolf 4, Held 3, übrige 2 | −0,16 m | nicht untersucht (wie Ida H) | offen |

**Rot gezeigt** (Commit 5857abb14b, Kaufmodelle, Ausgabe „TREFFEN709 … (Gruppe …)“, Exit 1 = rot):

- `GRUPPE=ruhe GEGNER=GRABHUNDE KLASSEN=FIGHTER SEED=2`: exit 1, 1 Befund (B1129 hound1 → hero 3,39 m, „Stehen“, Abstand 4,79 m).
- `GRUPPE=platz GEGNER=GRABHUNDE KLASSEN=FIGHTER SEED=2`: exit 1, 5 Befunde (B1028 hound2 → hero 0,41 m, Schild 0,09 m).
- `GRUPPE=ohnewaffe GEGNER=SKELETONS KLASSEN=CLERIC SEED=1`: exit 1, 9 Befunde (B1185 skel3 → hero 1,05 m).
- `GRUPPE=blick GEGNER=GOBLINS KLASSEN=WIZARD SEED=1`: exit 1, 1 Befund (B1735 merc → gob3 1,49 m).
- Gegenprobe (Ursache fehlt, derselbe Test grün): `GRUPPE=ruhe|blick|platz GEGNER=RATTE KLASSEN=ROGUE SEED=1` exit 0 (0/1/2 Treffer
  der Gruppe, 0 Befunde); `GRUPPE=ohnewaffe GEGNER=GOBLINS KLASSEN=WIZARD SEED=1` exit 0 (Goblins tragen Waffen, 0 Treffer der Gruppe).
- Nicht in `tools/t logik`: ohne Kaufmodelle misst `treffen_709` nichts Gültiges (Auftrag 4).

## Tafel (Umsetzen 4)

`docs/entwurf/bilder/709b-ruhe.webp`: Gruppe ruhe, GOBLINS/WIZARD Seed 1 Bild 1339, Söldner Brakka → Goblin 3, Klinge 2,51 m vor dem
Körper, er steht still, der Kampftext meldet „Brakka landet einen Treffer bei Goblin 3: 14 Schaden“; Spielkamera 1080 × 2340, gelb
Klinge, rot Körper. Die Lücke liegt in die Tiefe des Bildes und ist aus dieser Kamera kaum zu sehen (Kamera 1402).
Die übrigen Bilder (ohnewaffe, blick, platz, Schild) fehlen: `tools/probelauf.py` (1702) hält jeden Bildlauf an, weil
`godot/project.godot` nicht committet ist; die Datei ändert der Bau der Kaufmodelle selbst (Gras-Kit, wie `godot.yml:148`–`151`),
committen darf ich sie nicht. Fund außerhalb des Auftrags, nicht behoben.

## Weg mit Kosten (Umsetzen 5)

**Gemeinsame Stelle: teils.** Gemeinsam sind schon Aufschlagszeit (jeder Weg gibt Zeit bis zum Aufschlag / 0,42 zurück,
`kampf/kampfort.gd:1452`; kein Befund) und der Plan der Waffe gegen den Körper (`hieb_plan` `kampf/figur.gd:4188` mit `_hieb_bahn`
`:3944`, benutzt von Biss `:2418`, Gegnerhieb `:2781`, Heldenhieb `:4179`). Nicht gemeinsam: die Suche des Platzes um das Ziel steht
fünfmal einzeln (Biss `:2532`ff., Gegnerhieb `:2790`, Tierausfall `:3132`, Held ohne Kaufmodell `:3115`, Held `:3362`), jede schiebt
den Stand nach dem Plan ohne neuen Plan und ohne neuen Blick; und die Regeln würfeln den Treffer, bevor die Arena weiß, ob es einen
Treffpunkt gibt (`kampfort.gd:1509`).

**Vorschlag (neues System an mehreren Orten = 1236, nur vorgeschlagen):**
1. Ein Treffpunkt je Angriff in `figur.gd`: für jeden freien Platz um das Ziel (Arena-Kapseln) `hieb_plan` an diesem Platz, Blick
   aus diesem Platz, Aufschlag aus der Bahn; Ergebnis Platz + Blick + Zeit oder „keiner“. Biss, Gegnerhieb, Tierausfall und Held rufen
   nur ihn; die fünf Platzschleifen fallen weg. Deckt blick, platz, am Schild; für ohnewaffe die Hand als Waffe (`_hieb_bahn` über
   die Hand wie beim Tier den Kopf).
2. Kein Treffer ohne Treffpunkt: findet die Figur keinen, wartet sie und die Regeln würfeln diesen Angriff nicht (Sokrates 25.11.,
   16:57 „wer keinen freien Platz hat, wartet ohne Angriff“); dazu fragt die Kampfsteuerung vor dem Würfeln die Figur. Würfel,
   Trefferquote und Schaden bleiben. Berührt die Regeln (mars.gd, Zugwahl): Entscheid Sokrates/Chef vor dem Bau.
3. Schnelle Hiebe: Treffpunkt prüft die Bahn zwischen zwei Bildern, nicht nur die Bildpunkte.
4. Danach dieselbe Tabelle (Ziel 0 Luft, 0 zu tief), `wege_15894`, `dreh_1072`, `wolf_mess_438` gleich oder besser, Tafel, Film.

**Aufwand:** 2–3 Sitzungen, 45–70 $ (Schritt 1: 20–30 $, Schritt 2: 10–15 $, Schritte 3–4 mit Beleglauf und Film: 15–25 $).
**Halt-Punkt:** nach Schritt 1 an Biss und Heldenhieb dieselbe Tabelle; sinken blick, platz und am Schild nicht um mindestens die
Hälfte (heute 455 Befunde), anhalten und Frage. zu tief (35) bleibt offen bis dahin.

**Kosten dieses Messteils:** siehe Rückmeldung.
