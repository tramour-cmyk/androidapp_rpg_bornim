# 2154 Beleg: dreh_2065 GRAK und SLUGS (Ulrike, 01.12., 18:05)

Am Rechner mit Kaufmodellen (`bau_am_rechner.py --cache --laden`, Import), `dreh_2065.gd` unverändert.

## 1. Rot

| Stand | Seed 7 | Seed 9 |
|---|---|---|
| 7bd36443d (2098-heimweg) | 1 Fehler bei 177: GRAK grak +60°, Rumpf 118° neben merc (Rand 2,88 m, nach „setzt ein“) | 0 bei 175 |
| 3580295f3 (2077-kopf) | 2 bei 177: GRAK wie oben; SLUGS slug −90°, Rumpf 52° neben hero (Rand 0,61 m, nach „setzt ein“) | 0 bei 175 |
| origin/main 261d62f84 | 1 bei 177: GRAK wie oben | 0 bei 175 |

SLUGS ist an 7bd36443d auch rot, wenn die Schnecke allein läuft (`GEGNER=SLUGS` oder `GRAK,SLUGS`): 1 Fehler bei 8, Rumpf 52°.

Je Art (7bd36443d, Seed 7 / Seed 9, Fehler/Stellungen): GRAK grak 1/7, 0/8; alle 22 übrigen Probekämpfe 0
(WOLVES, RUDEL, SPIDER ×2, SCOUT, RATS, GRIMM ×2, GOBLINS, SCOUTS, SHAMANS, KOBOLDS, BOARS, CENTIPEDES, KROGG, LEECHES, SLUGS,
RATTE, SPINNE, SKELETONS, WIEDERGAENGER3, GRABHUNDE; Fledermaus nicht gemessen, Testregel).

## 2. Bisect (erster grüner b17ab9764, je Art allein, Seed 7, `--first-parent` auf der 2071-Kette bis 97572c4c3)

- GRAK: erster roter **92765c871** (Revert „Arena endet am sichtbaren Boden“, 30.11., 01:13; `kampfort.gd`, `arena.gd`).
- SLUGS: erster roter **dfb4a2eda** (AUFZUG 1,0 → 1,65, `kampfort.gd:25`).
- Beide ändern nur, wo die Figuren stehen, nicht das Drehen. Seitenast main vor dem Merge (97b3495f2) hat den Test nicht.

## 3. Ursache (Spur je Bild, Testlauf mit Ausgabe, nicht committet)

**GRAK, Frage 2 des Auftrags:** Grak steht nicht am Gegner, er ist nach „setzt ein“ noch auf dem Heimweg: vorwärts, Rumpf zum Weg
(74°), 2,5 m von (−1,82; −3,65) nach Hause (0,64; −2,94), kommt bei Bild 189 an. Am Wegende ruft `_gerade` (`figur.gd:1870–1871`)
`_turn_home`; dieser rechnet die Drehung zu merc (Ziel −44°), kürzt sie aber auf **k = 0**, weil der Rumpf schon 0,054 m im Helden
steckt (`g0` `figur.gd:2133`) und jede Lage der Drehung tiefer hineinführt (`figur.gd:2137–2139`). Grak bleibt mit dem Rumpf zum
Weg stehen. Ein Bild nach der Messung springt er an anderer Stelle in einem Bild 117° zu merc (siehe Fund).

**SLUGS:** Die Schnecke steht still, der Held tritt bis 0,62 m an sie heran. Sie dreht in Ruhe (`_face_sanft`) zu ihm, bleibt bei 52°
stehen: die weitere Drehung führte ihre Kapsel 0,053 m (halb: 0,127 m) in den Helden, jetzt Luft 0,208 m; `figur.gd:1568` verweigert.
Erst ihr eigener Anlauf dreht sie weiter.

**Gemeinsam:** Die Drehung zum Ziel unterbleibt, weil sie den Rumpf in eine andere Figur führt, hier in den Helden. GRAK liegt damit am
Wegende (2065: Zurückdrehen am Ziel), beide in der Drehung in den Nachbarn (1588). Laut Auftrag Beachte 3: Frage, nicht gebaut.

**Alle Fälle derselben Art** (Spur am Rechner, alle 23 Probekämpfe): Heimdrehungen `_turn_home` Seed 7: 1719, davon 19 gekürzt
(gob1 7, grak 3, wolf2 2, je 1 wolf3, grimm, gob3, boar, slugb, slug, hound3); Seed 9: 1954, 15 gekürzt (gob1 6, wolf1 2, gob3 2,
je 1 grak, wolf2, wolf3, boar, skel3). In Ruhe verweigert (`figur.gd:1568`, Bilder): Seed 7 boar 141; Seed 9 wolf1 429, boar 133,
grimm 12, cub2 6, wolf2 1. Der Test misst davon nur die Bilder bei seiner Messung; rot wird er, wenn eine Kürzung dort liegt.

## Fund außerhalb des Auftrags

Grak dreht nach dem Heimweg in einem Bild von 74° auf −43° (117°), Seed 7 GRAK +60°, Bild 190 → 191. Drehtempo-Regel (weich,
Chef 26.11., 16:30) dort gebrochen; Stelle nicht gesucht.
