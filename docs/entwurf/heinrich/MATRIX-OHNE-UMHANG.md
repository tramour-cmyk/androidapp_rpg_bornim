# Matrix ohne Umhang (Heinrich, 15.12.)

Messlauf wie MATRIX.md, aber im Spielstand „Umhang ruht“: `passform_mess.gd -- --umhang=0 … --stuecke=hood,chain_mail,shield`, 60 Figuren, 43 Bewegungen, ein Lauf je Figur, 30 Minuten (4 parallel). Nur Messwerkzeug am Rechner, in keinem Lauf.

- Summe durch: mit Umhang 270773, ohne 127997 (−53 %). Tiefer (3 bis 10 cm): 869055 → 650619 (−25 %).
- Je Volk durch (mit → ohne): Zwerg 69248 → 42837, Halbork 47474 → 28209, Mensch 51370 → 26539, Elf 48179 → 18305, Halbling 54502 → 12107.
- Statur ohne Umhang: schlank 37194, normal 42258, kräftig 48545.
- Gruppen bei normal (Summe 42258): Kapuze gegen Kette/Oberteil/Kopf 10122; Stiefel, Füße und Hose 8602; Kettenhemd und Hose der Bauerntracht 7960; Oberteil und Kette in sich 5132; Ärmel gegen Kette 4330; Hand im Oberteil 2815; Rest 3297.

Rohausgabe:

```
Wachsoldat_DWARF_m         durch  3228  3985  4186   tiefer   4690   5236   5959
Wachsoldat_DWARF_w         durch  2540  3048  4047   tiefer   5035   4448   5359
Wachsoldat_ELF_m           durch  1705  2221  2145   tiefer   7422   5419   6658
Wachsoldat_ELF_w           durch   847   944  1015   tiefer   8006   6572   7546
Wachsoldat_HALFLING_m      durch  1140  1245  1229   tiefer   6720   7331   6617
Wachsoldat_HALFLING_w      durch   854   848   829   tiefer   8918   9520   8351
Wachsoldat_HALF_ORC_m      durch  3088  3074  2873   tiefer   6585   6554   7034
Wachsoldat_HALF_ORC_w      durch  1805  2062  2540   tiefer   5481   6024   6302
Wachsoldat_HUMAN_m         durch  2649  2711  3010   tiefer   6403   5731   5902
Wachsoldat_HUMAN_w         durch  1544  1664  2089   tiefer   6689   5936   5739
Wanderer_DWARF_m           durch  2953  3134  3698   tiefer  10211   9710   9829
Wanderer_DWARF_w           durch  3261  3851  4906   tiefer  31105  27604  23489
Wanderer_ELF_m             durch  1611  1899  1880   tiefer  12833  13439  14363
Wanderer_ELF_w             durch  1019  1443  1576   tiefer  14302  21089  26559
Wanderer_HALFLING_m        durch   984  1181  1730   tiefer   6082   8136  12439
Wanderer_HALFLING_w        durch   331   553  1183   tiefer   7511   8399   8913
Wanderer_HALF_ORC_m        durch  1920  2314  2931   tiefer   7310   7398   7114
Wanderer_HALF_ORC_w        durch  1553  1791  2258   tiefer   9907  12367  12638
Wanderer_HUMAN_m           durch  2130  2081  2175   tiefer  13616  13776  11108
Wanderer_HUMAN_w           durch  2032  2209  2245   tiefer  29344  33007  32834
SUMME {'schlank': 37194, 'schlank_t': 208170, 'normal': 42258, 'normal_t': 217696, 'kraeftig': 48545, 'kraeftig_t': 224753}
Paare: normal | kraeftig minus normal | schlank minus normal
  Teil_KETTE_0 > Peasant_Legs                  6887   +317   -334
  Kleid_CHEST > Kleid_CHEST                    2911  +1291    +66
  Leib_HAND > Kleid_CHEST                      2815  +1014  -1010
  Peasant_Arms > Teil_KETTE                    2697  +1414  -1510
  Kleid_LEGS > Ranger_Feet_Boots               2323   -533   -214
  Teil_KETTE_0 > Teil_KETTE                    2221  +1148   +496
  Teil_KETTE_1 > Teil_RANGER_HOOD              2116   -357    -63
  Kleid_CHEST_unter_CLOAK > Teil_RANGER_HOOD   2018   -320    -93
  Ranger_Feet_Boots > Ranger_Feet_Boots        1979   +105   -200
  Kleid_CHEST > Teil_RANGER_HOOD               1882   -146   -311
  Kleid_LEGS > Ranger_Feet                     1682   -323   +180
  Teil_KETTE_0 > Peasant_Arms                  1633   +551   -434
  Ranger_Feet > Ranger_Feet                    1508   +624   -472
  Teil_KETTE_0 > Teil_RANGER_HOOD              1490   -278    -52
  Kleid_CHEST > Kleid_LEGS                     1402   -147    -71
  Peasant_Legs > Teil_KETTE                    1073   +433   -367
  Regular_OnlyHead_Ork > Teil_RANGER_HOOD       820   +455   -364
  Ranger_Feet_Boots > Kleid_LEGS                726    +82    -94
  Teil_RANGER_HOOD > Teil_KETTE                 649    -20    +71
  Teil_RANGER_HOOD > Kleid_CHEST                630    -47    +93
  Regular > Teil_RANGER_HOOD                    517   +181   -185
  Ranger_Feet > Kleid_LEGS                      384   +119    -59
```
