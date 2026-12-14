# Ausgangsmessung über alle Figuren (Heinrich, 14.12., main c0f03d3 plus Messwerkzeug)

5 Völker, Mann und Frau, 3 Staturen, Wanderer (Bauerntracht) und Wachsoldat (Wachtracht), je mit Kapuze, Kettenhemd, Umhang, Rückenschild; 43 Bewegungen; ein Lauf je Figur (Streuung nicht gemessen). „durch“ = Ecken, die 0,5 bis 3 cm durch ein anderes Stück stechen, „tiefer“ 3 bis 10 cm. Aufruf: `passform_mess.gd -- --volk=… --g=… --herkunft=… --statur=schlank,normal,kraeftig --stuecke=hood,chain_mail,cloak,shield`, Auswertung `matrix.py logs/matrix`.

## Ergebnis
1. **Statur:** Summe durch über alle 20 Figuren: schlank 82660, normal 90268, kräftig 97845. Kräftig liegt 8 % über normal, schlank 8 % darunter. Wäre kräftig so gut wie normal, fiele die Gesamtsumme (270773) um 3 %; wären alle Staturen so gut wie schlank, um 8 %. Mehr kann ein Schnitt je Statur nicht holen. Bei „tiefer“ ist kräftig sogar am besten (282308 gegen 292433 normal). Die Statur ist ein kleiner Teil des Fehlers.
2. **Umhang:** An 62 % aller Durchstiche ist der Umhang beteiligt (167248 von 270773), die Kapuze ohne Umhang an 5 %, der Rest (Hemd, Hose, Kette, Stiefel, Haut) an 33 %. Größtes Paar in Normalstatur: Oberteil durch Umhang (Wachtracht 24271, Kettenhemd als Schrankteil 16699 + 3043, zusammen 49 % von 90268).
3. **Wo die Statur kostet** (kräftig minus normal, Summe aller Figuren): Ärmel durch Kette +1290, Oberteil durch sich selbst +1326 und +1096, Umhang durch Kapuze +1328 und +1154, Hand durch Oberteil +1019. Kette durch Umhang wird bei kräftig besser (−2028).

## Tabelle
```
Wachsoldat_DWARF_m         durch  6295  6372  6519   tiefer   8966   8509   8752
Wachsoldat_DWARF_w         durch  4847  6026  6834   tiefer   9490   9235   9205
Wachsoldat_ELF_m           durch  3854  4064  5385   tiefer  11821   8042   8722
Wachsoldat_ELF_w           durch  3772  3954  3926   tiefer  13055  10817  10934
Wachsoldat_HALFLING_m      durch  4989  4684  4308   tiefer  10659  10299   8419
Wachsoldat_HALFLING_w      durch  4818  5210  4811   tiefer  11944  12567  11479
Wachsoldat_HALF_ORC_m      durch  4082  4491  4885   tiefer  11206  10849  11096
Wachsoldat_HALF_ORC_w      durch  3692  3996  4388   tiefer  11610  11349  10532
Wachsoldat_HUMAN_m         durch  3758  4355  5826   tiefer  10900   9626   8596
Wachsoldat_HUMAN_w         durch  3405  4087  4485   tiefer  10096   9431   8597
Wanderer_DWARF_m           durch  4668  4735  5759   tiefer  13984  12369  12419
Wanderer_DWARF_w           durch  4829  5719  6645   tiefer  34341  31307  26455
Wanderer_ELF_m             durch  4448  4300  3799   tiefer  17559  17433  17575
Wanderer_ELF_w             durch  3315  4031  3331   tiefer  19152  26001  29920
Wanderer_HALFLING_m        durch  4637  4572  4631   tiefer  11030  11984  13941
Wanderer_HALFLING_w        durch  3729  3956  4157   tiefer  11212  11090  11220
Wanderer_HALF_ORC_m        durch  3020  3536  4655   tiefer  11318  11201   9982
Wanderer_HALF_ORC_w        durch  3071  3638  4020   tiefer  14210  16769  15570
Wanderer_HUMAN_m           durch  3371  3682  4976   tiefer  18668  17483  14242
Wanderer_HUMAN_w           durch  4060  4860  4505   tiefer  33093  36072  34652
SUMME {'schlank': 82660, 'schlank_t': 294314, 'normal': 90268, 'normal_t': 292433, 'kraeftig': 97845, 'kraeftig_t': 282308}
Paare: normal | kraeftig minus normal | schlank minus normal
  Kleid_CHEST > Kleid_CLOAK                   24271    +84  -1405
  Teil_KETTE_0 > Teil_UMHANG                  16699  -2028  -1452
  Teil_KETTE_0 > Peasant_Legs                  6384   +329   -509
  Teil_KETTE_1 > Teil_UMHANG                   3043    +23   -187
  Leib_HAND > Kleid_CHEST                      2816  +1019  -1015
  Peasant_Arms > Teil_KETTE                    2458  +1290  -1399
  Kleid_LEGS > Ranger_Feet_Boots               2323   -526   -204
  Kleid_CLOAK > Teil_RANGER_HOOD               2124  +1154   -368
  Kleid_CHEST > Kleid_CHEST                    2067  +1326   +390
  Teil_KETTE_0 > Teil_KETTE                    2037  +1096   +391
  Ranger_Feet_Boots > Ranger_Feet_Boots        1887   +151   -161
  Kleid_LEGS > Ranger_Feet                     1692   -311   +164
  Teil_KETTE_0 > Peasant_Arms                  1646   +503   -325
  Teil_UMHANG > Teil_RANGER_HOOD               1483  +1328   +166
  Ranger_Feet > Ranger_Feet                    1468   +621   -463
  Kleid_CHEST > Kleid_LEGS                     1127    -97    -22
  Peasant_Legs > Teil_KETTE                     997   +510   -379
  Kleid_CHEST > Teil_RANGER_HOOD                971    +88    -94
  Peasant_Legs > Teil_UMHANG                    971   -145    +88
  Teil_RANGER_HOOD > Kleid_CLOAK                845    +79   -347
  Peasant_Feet > Teil_UMHANG                    801   -147    -13
  Teil_RANGER_HOOD > Teil_UMHANG                795   +148   -293
```
Spalten durch und tiefer: schlank, normal, kräftig. Paare: Summe normal, Zuwachs kräftig, Zuwachs schlank.

Geprüft an: Protokolle selbst ausgewertet. Nicht gegengeprüft.

## Nachtrag: dieselbe Messung mit ruhenden Armen (`--armruhe=1`, Protokolle `logs/armruhe`)
| | Summe durch | davon Umhang beteiligt | Rest |
|---|---|---|---|
| alle Bewegungen wie im Spiel | 270773 | 167248 | 103525 |
| Arme bleiben in Ruhe | 182726 | 85335 | 97391 |
Mit ruhenden Armen fällt die Summe um 33 %, der Anteil mit Umhang um 49 %; der Rest bleibt fast gleich. Je Volk fällt der Umhang-Anteil um: Mensch 44 %, Elf 54 %, Zwerg 46 %, Hügelvolk 59 %, Orkstämmiger 36 %. Lesart: Rund die Hälfte des Umhangfehlers ist der schwingende Arm, die andere Hälfte bleibt auch ohne Armbewegung (Rumpf, Beine, Kapuze). Ein Lauf je Figur, nicht gegengeprüft.
