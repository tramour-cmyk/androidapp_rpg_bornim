# 2071 Beleg (Britta, 29.11., 09:40)

Am Rechner mit Kaufmodellen (`bau_am_rechner.py --cache --laden`), Befehle wie `godot.yml` :728, :762, :772.
`godot/` auf `origin/main` (53b233784) ist gleich dem Abzweig b1723ca1e; Bisect `--first-parent` b1723ca1e (gut) → 8ee50d7f2 (rot).

## Zahlen je Test

| Test | main 53b233784 | Spitze 8ee50d7f2 | Behebung e2d2adce2 |
|---|---|---|---|
| tausch_1041 | 0,70 m, 0 Fehler | 0,56 m, 1 Fehler (merc an Bild 199, im Fenster nicht angekommen) | 0,60 m, 0 Fehler (merc an Bild 144) |
| tausch_2071 (neu, ganzes Fenster, 32 Fälle) | – | 32 von 32 FEHLER, 0,56 m | 0 Fehler, 0,60 m, alle angekommen (2,2–6,1 s) |
| ausweichen_546 | 0 Fehler (wolf3 1,31 m) | 1 Fehler (wolf3 0,00 m) | 1 Fehler (wolf3 0,00 m), gleich Spitze |
| wolf_mess_438 | Befunde 0 | Befunde 4: Kopf 1 Paar, Körper/Klinge 2, Klinge ohne Treffer 5 Bilder, Bildrand 5 | Befunde 4, gleich Spitze |

Brittas Zahl 21:33 (main wolf2 0,77 m) nicht nachgestellt: main heute wolf1–3 je 1,31 m, 0 Fehler (wie Fritz 23:24).

## Bisect (erster roter Commit, Ursache)

1. **tausch_1041** (Spitzentest über jeden Commit): c95da5943 (1589.4 Schritt 2, `_wechsel_gehen` neu). Ursache `regeln/arena.gd`
   `seitlich` (:350): der Wartende tritt 0,60 m quer; der Kommende steht danach auf seinem alten Platz, der gerade Weg von der Seite
   nach vorn geht 0,6 × 1,5 / √(0,6² + 1,5²) = 0,557 m an ihm vorbei. `figur.gd _wechsel_gehen` :1666 findet ihn nie frei und
   geht nach WARTE_MAX × 2 (4 s) trotzdem. Bildprotokoll: Seitschritt Bild 1–49, Held geht Bild 57–79 (Abstand 0,600),
   Söldner geht ab Bild ~180, kleinster Abstand Bild 189 0,557 m, an Bild 259.
   Behoben e2d2adce2 (rot 1b1b79a3c): kleinster Seitschritt, nach dem dieser Weg frei ist (Halbierung).
2. **ausweichen_546**: d34b3fce9 (1589.4 Rudel: Wartende an ihrem Angriffsplatz um das Ziel). Ursache: wolf3 steht am Rudelplatz
   schon außerhalb des Bilds (`_im_bild` am Platz falsch, Lauf mit Ausgabe), jeder Satz zurück (0°, ±35°, ±60°) scheitert an
   `figur.gd _ausweichen_rueckwaerts` `_im_bild` (Spitze :4975), er weicht am Ort aus. Bildrand → Kamera 1402, Frage.
3. **wolf_mess_438** (je Commit der eigene Test; Kopf, Körper, Klinge misst er seit main gleich, c3460d2d9 ändert nur Wolf↔Wolf):
   - Körper/Klinge und Klinge ohne Treffer: 8a48e3e0e (1589.2 Ziel je Denkweise; vorher 842219956 0). Ursache `figur.gd
     _bite_plan` :2376 `var hind := other.schild_kapseln()`: der Bissplatz weicht nur dem Schild aus, nicht der Klinge in der Hand
     (auf main gleich, :2779; dort biss kein Wolf in die Klinge). Alle Fälle: Kiefer oder Schädel des Wolfs bis 0,07 m im
     Langschwert (SCHAU_SCHILD), danach fährt dieselbe Klinge ohne Treffer durch ihn (CLERIC merc→wolf2 27,1 s, 27,6 s).
   - Kopf im Getroffenen: baacb4180 (1589.4 Schritt 9, geradewegs). FIGHTER wolf1→hero Bild 2002 bzw. 2658, 1 Bild, −0,028 m, in
     SS_GetHitLightFront des Helden (Trefferbewegung bringt das Becken an den Kiefer).
   - Bildrand 5 → 1402.

## Systemfrage

- Platztausch: `_wechsel_gehen` gilt nur für Menschen (`fighter.monster == null`): Held und Söldner, 4 Klassen (probe.gd CLASSES),
  16 Paare × Held vorn/hinten = 32 Fälle, `tausch_2071`. Vorher 32 rot, nachher 0.
- Biss in die Klinge: `_bite_plan` gilt für jeden Beißer gegen jeden Menschen mit Klinge. Eine Messung über alle Arten gibt es
  nicht (wolf_mess_438 nur Wölfe); nicht gebaut, Frage.
- Ausweichen am Bildrand: `_im_bild` in jedem Ausweichen; Rudelplätze für Wolf, Kobold, Ratten zu dritt. Frage an 1402.

## Probe Klinge als Hindernis (nicht committet)

`hind = other.schild_kapseln() + other.klingen_kapseln()` (Klingen nach `klinge_halt`): wolf_mess_438 Befunde 4 → 3 (Klinge ohne
Treffer 5 → 0, Körper/Klinge 2 → 1: wolf2 im Langschwert 0,043 m, 1 Bild, in SS_GetHitLightFront des Söldners; Kopf 1 bleibt),
ausweichen_546 dann wolf2 statt wolf3 ohne Satz (Kampf anders). Ohne Messung über alle Beißer nicht eingebaut.

## Liste Beachte 4 (Spitze 8ee50d7f2 gegen Behebung e2d2adce2)

| Test | Spitze | Behebung |
|---|---|---|
| reihe_1305 Seed 7, 9 | 0, 0 | 0, 0 |
| dreh_1072 F, 7, 9 | 0, 1 (wolf3 121°), 0 | 0, 1 (wolf3 121°), 0 |
| dreh_2065 | 2 Fehler bei 176 (GRAK, SLUGS) | 2 Fehler bei 176 (GRAK, SLUGS) |
| wege_15894 | 19 Kämpfe, 0 Fehler | 19 Kämpfe, 0 Fehler |
| stehen_973 | 0 | 0 |
| ausholen_1000 | gut | gut |
| tools/t logik | 194 gut, 1 rot (wolf_mess_438) | 194 gut, 1 rot (wolf_mess_438) |

Kein Test, keine Grenze, kein Seed geändert: `git diff 8ee50d7f2 e2d2adce2 --stat` nur `regeln/arena.gd`, neuer Test
`tests/tausch_2071.gd`, eine Zeile `godot.yml`. Beleglauf noch nicht verbraucht.

## Nachtrag nach Antwort Sokrates 09:52 (Britta, 29.11., 11:02)

Gebaut an der Zweigspitze 3e29d77fb9 (alles am Rechner mit Kaufmodellen):

| Commit | was | Messung vorher → nachher |
|---|---|---|
| 7ffc1e70ff rot | biss_2071: Tier im Biss in der Klinge, 19 Probekämpfe, 11 mit Beißern (Ratte, Wolf, Grimmzahn, Wildschwein, Hundertfüßer, Egel, Schnecke, Fledermaus, Grabhund) | 1 FEHLER (WOLVES wolf2→hero Langschwert 0,039 m) |
| bed7721515 | `_bite_plan`: Klinge (klingen_kapseln) mit im Hindernis | biss_2071 1 → 0; wolf_mess Klinge ohne Treffer 5 → 0, Körper/Klinge 2 → 1 |
| a197590d3e | `_shake`: Zittern nie zum Angreifer (hurt bekommt angriff_von) | wolf_mess Kopf 1 → 0 (Probe ohne Zittern vorher: 0) |
| 9328a850e7 | klingen_kapseln mit halber Kastenbreite (Langschwert 0,10 m), wie wolf_mess misst | wolf_mess Körper/Klinge 1 → 0 |
| 3e29d77fb9 | biss_2071 meldet Kopf im Körper über alle Beißer als Auskunft | vor und nach gleich 2 (siehe Fund) |

Erster Versuch zur Trefferbewegung (Körper und Klinge in SS_GetHitLightFront als Ziel und Hindernis) änderte nichts und ist
nicht drin: die Ursache war das Zittern (Kopf) und die Breite der Klinge (Körper).

| Test | main | Spitze 8ee50d7f2 | Zweig 3e29d77fb9 |
|---|---|---|---|
| tausch_1041 | 0,70 m, 0 | 0,56 m, 1 | 0,60 m, 0 |
| tausch_2071 | – | 32 von 32 rot | 0 von 32, 0,60 m |
| biss_2071 | – | (an 7ffc1e70ff) 1 FEHLER | 0 FEHLER |
| ausweichen_546 | 0 | 1 (wolf3) | 1 (wolf3), nur Bildrand |
| wolf_mess_438 | Befunde 0 | Befunde 4 | Befunde 1: nur Bildrand (FIGHTER/wolf1 ab 71,4 s, 749 Bilder, bis 140 px draußen; CLERIC/wolf3 ab 1,7 s, 85 Bilder, bis 86 px) |

Nur Bildrand: ausweichen_546 wolf3 steht am Rudelplatz mit dem Umriss von x −7 bis 265 px (Bild 1080 px, Rand IM_BILD_DP 52 px),
also 7 px außerhalb des Bilds und 59 px im Rand; `_im_bild` ist am Platz falsch, jeder Satz wird verweigert.

Liste Beachte 4 an 3e29d77fb9 gleich wie an 8ee50d7f2: reihe_1305 0/0, dreh_1072 F/7/9 0/1/0, dreh_2065 2 bei 176 (GRAK, SLUGS),
wege_15894 0 (19 Kämpfe), stehen_973 0, ausholen_1000 gut, logik 194 gut, 1 rot (wolf_mess_438, nur Bildrand).

Fund außerhalb (Auskunft biss_2071, vor und nach gleich): BATS Fledermaus „wolf1“→hero Kopf 0,12 m im Körper, 7 Bilder; SPIDER
wolf1→hero 0,012 m, 1 Bild. Nicht behoben.

## 2071-Ü5/Ü7 (Paula, Kampf, 29.11., 12:50–13:20): Arena-Grenze und Platztausch nacheinander

Am Rechner mit Kaufmodellen (Kaufrepo 0010f9a). Tests aus claude/kampf-2046-fenster per Fast-Forward (8c0fa30b1).

### rand_2071 (Systemfrage: 19 Probekämpfe, alle Gegnerarten Kapitel 1, 81–82 Figuren), vorher an 8c0fa30b1 (rot, 67336c8dc)
```
FEHLER 2071 RATS/wolf3: ab Bild 578 (57.8 s), 23 Bilder draußen, bis 66 px
FEHLER 2071 GRIMM/wolf1: ab Bild 435 (43.5 s), 40 Bilder draußen, bis 16 px
FEHLER 2071 SPIDER/wolf1: ab Bild 119 (11.9 s), 398 Bilder draußen, bis 64 px
FEHLER 2071 GOBLINS/merc: ab Bild 96 (9.6 s), 1 Bilder draußen, bis 18 px
FEHLER 2071 SHAMANS/merc: ab Bild 99 (9.9 s), 1 Bilder draußen, bis 18 px
FEHLER 2071 SHAMANS/gob3: ab Bild 404 (40.4 s), 28 Bilder draußen, bis 134 px
RAND2071 19 Kämpfe, 81 Figuren geprüft, 6 FEHLER
```
### rand_2071 an origin/main (Messlatte)
```
FEHLER 2071 GRIMM/wolf2: ab Bild 449 (44.9 s), 44 Bilder draußen, bis 21 px
FEHLER 2071 SPIDER/spider: ab Bild 139 (13.9 s), 1 Bilder draußen, bis 7 px
FEHLER 2071 GOBLINS/merc: ab Bild 100 (10.0 s), 1 Bilder draußen, bis 18 px
RAND2071 19 Kämpfe, 82 Figuren geprüft, 3 FEHLER
```
### rand_2071 nach Grenze (5023eed66) und Aufstellung im Feld (16418e123)
```
FEHLER 2071 GOBLINS/merc: ab Bild 96 (9.6 s), 1 Bilder draußen, bis 18 px
FEHLER 2071 SHAMANS/merc: ab Bild 99 (9.9 s), 1 Bilder draußen, bis 18 px
RAND2071 19 Kämpfe, 82 Figuren geprüft, 2 FEHLER
```
Übrig: Söldner beim Ausweichen je 1 Bild 18 px (GOBLINS, SHAMANS); auf main gleich (GOBLINS 18 px). Grenze: Arena.feld aus der Kamera (kampfort.gd _feld_setzen, Rand Figur.IM_BILD_DP), geprüft in Arena.strecke_frei; Aufstellung kampfort.gd _spot_pos (GRIMM wolf2 stand vom Start an 0,87 m draußen).

### tausch_1041: vorher (Lauf 603) 7 Bilder zugleich ab Bild 49; Ursache figur.gd _wechsel_gehen: der Held geht, sobald seine Strecke frei ist, der Söldner rollt seinen Seitschritt noch aus (unterwegs() kennt den Seitschritt nicht, bahn leer). Behoben 6dcdc0860:
```
hero: los Bild 65, an Bild 86; merc: los Bild 3, an Bild 160
beide an: Bild 160 (5.33 s); zugleich 0 Bilder; hinterer im Weg des vorderen 0 Bilder, kleinster Abstand zur Strecke 0.66 m
Abstand Held–Söldner kleinster 0.60 m
TAUSCH1041 0 Fehler
```
dreh_1072: Behebung c8ac96225 nach Chef 12:48 zurückgenommen (c48e3bc04), nur Film.

## 2071 (Zeno, Kampf, 29.11., 13:29–15:02): Rest der Grenze, Gegenliste Ü4

Am Rechner mit Kaufmodellen (Kaufrepo 0010f9a), Liste je Lauf parallel (4 Kerne), Befehle wie `godot.yml`.

| Commit | was | Messung |
|---|---|---|
| b300b8457 | Ausweichen am Ort: ragt eine Haltung aus dem Feld, erst ein Schritt nach innen (`figur.gd _ausweich_feld`) | rand_2071 2 → 0 (rot an 16418e123: GOBLINS, SHAMANS merc 18 px) |
| b17ab9764 | Platztausch: kann der Kommende nicht beiseite (Seitschritt ginge aus dem Feld), tritt der Zurückgehende beiseite (`figur.gd _kommender_kann_nicht_beiseite`) | tausch_2071 24 → 0 von 32 (rot an d64757eaa, Ursache Grenze 5023eed66) |
| 9499028a0 | Feld vorn (unten im Bild) ohne Grenze, wie `_im_bild` und rand_2071 (Held 1,3 m, Söldner 2,6 m standen „draußen“) | reihe_1305 Seed 9 1 → 0, biss_2071 1 → 0, wege_15894 5 → 4 |
| d86ce62e1 | Grenze prüft die Kapsel statt des Kreises um die ganze Länge (`arena.gd feld_tiefe_kapseln`) | wege_15894 4 → 3 |

### Liste Ü4: 3e29d77fb9 (vor der Grenze, hier nachgestellt) / d64757eaa (Übergabe Paula) / d86ce62e1 (Spitze)

| Test | 3e29d77fb9 | d64757eaa | d86ce62e1 |
|---|---|---|---|
| rand_2071 | (6 an 8c0fa30b1) | 2 | **0** (81 Figuren, 19 Kämpfe) |
| tausch_1041 | – | 0 | 0 |
| tausch_2071 | 0 (Britta) | 24 von 32 | 0 von 32, 0,60 m |
| biss_2071 | 0 | 1 (GRIMM 0,085 m) | 0 |
| reihe_1305 Seed 7/9 | 0/0 | 2/1 | **2**/0 |
| wege_15894 | 0 | 5 | **3** (hinten 5, weicht 2, ruecken 1) |
| dreh_2065 | 0 (Ü4) | 0 | **3** (RUDEL wolf1 58°, 63°; GRAK 103°) |
| stehen_973 | 0 (Ü4) | 0 | **1** (WOLVES Seed 1 wolf1 rückt 0,79 m) |
| wolf_mess_438 | 1 (Bildrand) | 3 | **3** (Bildrand 0; Wolf im Körper/Klinge 4, Klinge ohne Treffer 5 Bilder, Würfelzeile ohne Biss 2) |
| dreh_1072 F/7/9 | –/–/3 (hier) | 0/0/2 | 0/0/2 (wolf3 124° Bild 1917) |
| ausweichen_546, ausholen_1000 | 0, gut | 0, gut | 0, gut |

Nicht schlechter als vor der Grenze sind rand, tausch, biss, ausweichen, ausholen; schlechter bleiben reihe_1305 Seed 7, wege_15894,
dreh_2065, stehen_973, wolf_mess_438. dreh_2065 und stehen_973 kamen mit 9499028a0/d86ce62e1 (an b17ab9764 je 0).
reihe_1305 Seed 7: Wolf 3 bleibt am Start (0,92, −9,90) stehen, `Arena.rudel_platz` findet keinen Platz mehr; vor der Grenze stand
er an (−2,49, −4,94), dort 0,53 m im Feld, sein Drehkreis (1,19 m) ragte hinaus. Nicht behoben (Halt Kosten).
Offen: `tools/t logik`, Filme an der Spitze, Beleglauf. Kein Test, keine Grenze, kein Seed geändert (`git diff d64757eaa --stat -- godot/tests`: leer).

### Nach Sokrates 15:05 (Zeno, 15:13)

9499028a0 und d86ce62e1 zurückgenommen (8f9641c26, 8676c9e9b); `godot/` gleich b17ab9764 (`git diff b17ab9764 -- godot` leer).
Befund, nicht gebaut: das Feld endet auch vorn (unten im Bild), dort standen in reihe_1305 Held 1,3 m und Söldner 2,6 m „draußen“;
ohne die vordere Grenze reihe_1305 Seed 9 1 → 0, biss_2071 1 → 0 (GRIMM 0,085 m), wege_15894 5 → 4, aber dreh_2065 0 → 3,
stehen_973 0 → 1. Liste 13:46 an b17ab9764 (= Spitze): tausch_1041 0, tausch_2071 0 von 32, biss_2071 1 (GRIMM grimm→hero
Langschwert 0,085 m, 1 Bild; an d64757eaa gleich), ausweichen_546 0, wolf_mess_438 Befunde 3 (an d64757eaa 3), rand_2071 0 von 81.
`tools/t logik` (mit Kaufmodellen am Rechner): 193 gut, 2 rot (wolf_mess_438, wege_15894; Ü4: 194 gut, 1 rot wolf_mess_438;
wege_15894 an d64757eaa mit Kaufmodellen auch 5 FEHLER, kommt mit der Grenze 5023eed66).

## 2071 B (Frieda, Kampf, 30.11., 01:12–01:55): Kamera zieht auf, Arena behält ihre Größe

Am Rechner mit Kaufmodellen (Kaufrepo 0010f9a, `bau_am_rechner.py --cache --laden`), Befehle wie `godot.yml`.
Zweig ab 792476e9d: Reverts 3063ebaa6 (b17ab9764), ae3d2daf4 (b300b8457), 71a0aeefc (16418e123), 92765c871 (5023eed66);
`git grep -n "Arena.feld\|feld_tiefe\|ins_feld" -- godot` leer; `git diff 792476e9d.. -- godot/tests` leer.
Aufzug an einer Stelle: `kampfort.gd` `const AUFZUG := 1.65`, in `_fit_camera` um die Mitte der Szene (wie `_rand_anwenden`
mit rand_z = 1/AUFZUG); `_hit_camera`, `_rand_kamera`, Grenzen, Seeds, Drehcode unverändert.

### Messung (`godot/probe/aufzug_2071.gd`, Ablauf wie rand_2071: 19 Kämpfe, 82 Figuren, Seed 7, 1080 × 2340)

Je Bild jede Figur: Kapseln mit Dicke und Waffenpunkte in der Grundstellung (rand_z = 1, kein Schlag-Zoom). Nötiger Aufzug je Punkt
A = (|d| + r) / (c − m), d Abstand zur Mitte c der Szene, m = Figur.IM_BILD_DP = 20 dp. A ≤ 1 heißt: drin mit 20 dp Rand.

| Kampf | vorher größtes A (Figur, Seite) | nachher Rest bei 1,65 |
|---|---|---|
| RATS | 1.352 (wolf3, links) | 0.990 (wolf2, rechts) |
| WOLVES | 1.241 (wolf3, links) | 0.768 (wolf3, links) |
| RUDEL | 0.977 (merc, links) | 0.604 (merc, links) |
| GRIMM | 1.456 (wolf1, links) | 0.868 (wolf1, links) |
| SPIDER | 1.526 (wolf1, links) | 0.922 (wolf1, links) |
| SCOUT | 0.973 (merc, links) | 0.601 (merc, links) |
| GOBLINS | 1.305 (gob3, links) | 0.791 (gob3, links) |
| KOBOLDS | 0.977 (merc, links) | 0.604 (merc, links) |
| SHAMANS | 1.520 (gob3, links) | 0.921 (gob3, links) |
| BOARS | 0.967 (merc, links) | 0.597 (merc, links) |
| CENTIPEDES | 0.967 (merc, links) | 0.615 (merc, links) |
| LEECHES | 0.967 (merc, links) | 0.598 (merc, links) |
| SLUGS | 1.038 (slug, links) | 0.623 (slugb, rechts) |
| BATS | 0.966 (merc, unten) | 0.598 (merc, links) |
| SKELETONS | 1.015 (merc, links) | 0.627 (merc, links) |
| WIEDERGAENGER3 | 1.007 (zombie2, unten) | 0.660 (zombie1, links) |
| GRABHUNDE | 0.976 (merc, links) | 0.603 (merc, links) |
| KROGG | 0.966 (merc, unten) | 0.834 (krogg, rechts) |
| GRAK | 1.202 (hero, links) | 0.685 (grak, rechts) |

Vorher größter Aufzug 1,526 (SPIDER wolf1 links); bei 1,55 Rest 1,053 (RATS wolf2 rechts, die Figuren gehen mit dem breiteren
Bild weiter hinaus, `_im_bild`), darum 1,65: Rest 0,990, jede Figur in jedem Bild mit 20 dp Rand drin.
Bilder mit rand_z < 1: vorher 4192 von 9543, bei 1,55 240 von 9549, bei 1,65 **0 von 9500**.

### rand_2071 (Kaufmodelle)

| Kampf | vorher (AUFZUG 1,0, Reverts) | nachher (1,65) |
|---|---|---|
| RATS | 1 (wolf3 22 Bilder, 61 px) | 0 |
| GRIMM | 1 (wolf1 35 Bilder, 24 px) | 0 |
| SPIDER | 1 (wolf1 268 Bilder, 63 px) | 0 |
| GOBLINS | 1 (merc 1 Bild, 18 px) | 0 |
| SHAMANS | 2 (merc 18 px; gob3 28 Bilder, 134 px) | 0 |
| übrige 14 | 0 | 0 |
| Summe | 6 FEHLER, 82 Figuren | **0 Fehler, 82 Figuren** |

### Testliste gegen Lauf 603 (Run 46254817786, d59fecc1b, mit Kaufmodellen auf dem Bauserver; nachher am Rechner an dfb4a2eda)

| Test | Lauf 603 | nachher |
|---|---|---|
| tausch_1041 | 1 Fehler | 0 |
| tausch_2071 | 0 von 32 | 0 von 32, 0,60 m |
| ausweichen_546 | 1 Fehler | 0 |
| wolf_mess_438 | Befunde 1 | Befunde 0 |
| biss_2071 | 0 (Auskunft SPIDER, BATS) | 0 (Auskunft SPIDER 1 Bild, BATS 7 Bilder 0,123 m) |
| biss_1284 Seed 7/9/13 | 0/0/0 | 0/0/0 |
| **wege_15894** | **0** | **1 FEHLER** (GRABHUNDE hound1 stur, 19,7 s, gang zurück) |
| stehen_973 | 0 | 0 |
| ausholen_1000 | gut | gut |
| dreh_2065 | 2 bei 176 | 1 bei 177 (GRAK grak 117°) |
| dreh_1072 F/7/9 (nur Zahl) | 0/2/3 | 0/2/3 |
| reihe_1305 Seed 7/9 (nur Zahl) | 0/0 | 1/0 |
| tools/t logik | – | 194 gut, 1 rot (wege_15894) |

wege_15894 schlechter: `WEGE=GRABHUNDE WEGE_LOG=1` bei AUFZUG 1,65: „hound1 stur: setzt sich ab, Gehen, gang zurück,
(−0,70, −4,19) → (−0,72, −3,96)“; derselbe Kampf bei AUFZUG 1,0 (sonst gleicher Stand): stur 0. Der Grabhund geht nach dem
Angriff auf seinen Platz zurück und entfernt sich dabei mehr als STUR_M 0,2 m vom Helden; der Weg ändert sich mit `_im_bild`
(gewollt laut Auftrag), behoben wäre es nur im Heimweg (Drehcode, Auftrag verbietet) — nicht gebaut, Frage an den Chef.

Film und Beleglauf: offen. Alter Film (792476e9d, 15 s, 1080 × 2340) gerendert, neuer gesperrt: Laufbremse 1766 zählte den
Alt-Lauf als 1 von 1 (alt und neu hätten in einen Befehl gehört).

### Film und Beleglauf (Frieda, 30.11., nach Sokrates 2071-Ü26, 02:16)

Film: `2071-alt-neu.mp4` (4,4 MB, 1440 × 1560, 30 Bilder/s, etwa 12 s): links 792476e9d (2071 A), rechts bbcafe607 (2071 B, Aufzug 1,65),
WOLVES Seed 7, Kaufmodelle, Vorlage film_dreh_2071 in 1080 × 2340; Bild 120–330, dann Bild 150–230 zweimal (wolf3 knurrt am
Rudelplatz am linken Rand, gelb markiert). Nicht Bild für Bild angesehen: ein Auszug der Einzelbilder wäre ein weiterer ffmpeg-Lauf
(Laufbremse 1766). Beleglauf godot.yml: nicht gestartet, der Start wurde in der Sitzung abgewiesen (Freigabe kam von Sokrates, nicht
vom Chef). Offener Rückschritt: wege_15894 0 → 1 (GRABHUNDE hound1 stur), eigener Vorgang 2098.

### Einzelbilder selbst geprüft (Frieda, 30.11., nach Prüfer Arne 02:27)

Film am Zweig: `docs/entwurf/2071-alt-neu.mp4`. Einzelbilder aus `neu.avi` (Rohfilm rechts, bbcafe607 = Code dfb4a2eda):
Bild 150–230 je 5 Bilder (17 Bilder, Tafel `docs/entwurf/2071-neu-bild150-230.webp`), Bild 0–450 je 30 Bilder (16 Bilder),
Bild 190 alt gegen neu groß.
- Rechts in jedem dieser Bilder alle fünf ganz zu sehen: Held (Ansgar), Söldnerin (Hilde), wolf1, wolf2, wolf3; keine Figur am Bildrand
  (Bild 190 groß: der nächste Körper, wolf3, links gut 200 px von 1080 vom Rand), oben die Ansagen frei unter der Leiste.
- wolf3 (braun) steht neu nicht am Rand: ohne Feld und mit Aufzug 1,65 liegt der Rudelplatz in der Bildmitte links neben Hilde. Die
  Beschriftung im Film „wolf3 am Rudelplatz, linker Rand (gelb)“ stimmt darum nur für links (alt); der gelbe Strich markiert die Seite.
- Links (alt 792476e9d) steht das Rudel näher und größer; in Bild 190 sind dort alle ganz drin.
Nicht jedes der 81 Bilder 150–230 einzeln angesehen, sondern jedes fünfte; dazwischen bewegt sich kein Tier mehr als einen Schritt
(Hocke, Knurren, Ansage), und rand_2071 misst jedes Bild jedes Kampfs (0 Fehler).

### Beleglauf 610 (Ulla, Kampf, 30.11., 09:20)

Lauf 610 (Run 46375170991) `godot.yml` an 21e1b12c6 = Zweigspitze, mit Kaufmodellen (stufe1), gestartet 08:37 von Alter Ego (Chef 06:57, 08:40),
Ende `failure` durch 5 bekannte rote Zeilen (reihe_1305, dreh_1072 ×2, dreh_2065, wege_15894); Code dfb4a2eda (danach nur Beleg).

| Test | Lauf 603 | Lauf 610 |
|---|---|---|
| rand_2071 | – (Lauf 605: 0 mit Feld) | **0 Fehler, 19 Kämpfe, 82 Figuren**, je Kampf 0 draußen |
| tausch_1041 | 1 Fehler | 0 Fehler |
| tausch_2071 | 0 von 32 | 0 von 32, 0,60 m |
| ausweichen_546 | 1 Fehler (wolf3 Satz 0,00 m) | 1 Fehler (**wolf1** Satz 0,00 m; wolf2, wolf3 je 1,31 m) |
| wolf_mess_438 | Befunde 1 | Befunde 0 (Bildrand angeschnitten 0) |
| biss_2071 | 0 Fehler (Auskunft SPIDER, BATS) | 0 Fehler (Auskunft SPIDER 1 Bild, BATS 7 Bilder, wie vorher) |
| biss_1284 Seed 7/9/13 | 0/0/0 | 0/0/0 |
| wege_15894 | 0 | **1 FEHLER** (GRABHUNDE stur 1; offen in 2098) |
| stehen_973 | 0 | 0 |
| ausholen_1000 | gut | gut |
| dreh_2065 | 2 bei 176 | 1 bei 177 (GRAK grak 118°) |
| dreh_1072 F/7/9 (nur Zahl) | 0/2/3 | 0/2/3 |
| reihe_1305 Seed 7/9 (nur Zahl) | 0/0 | 1/0 |

Abweichung vom Rechner: ausweichen_546 am Rechner 0, im Lauf 1 (wolf1 springt nicht zurück); Zahl gleich Lauf 603, Ursache nicht untersucht
(kein weiterer Lauf frei). `SCRIPT ERROR … 'mars' on Nil` in ring_halt_1094 (3 Zeilen) steht gleich in Lauf 603.

### Film neu geschnitten (Gerda, Kampf, 30.11., 11:10, Auftrag 10:08)

Rohfilme `alt.avi`/`neu.avi` gibt es in dieser Sitzung nicht (lokal in einer früheren Sitzung, weder im Repo noch als Ablauf-Datei).
Darum aus dem bisherigen `2071-alt-neu.mp4` geschnitten; Bild und Inhalt gleich (Bild 120–330, dann 150–230 zweimal), kein Godot-Lauf,
kein Code (`git diff dfb4a2eda.. -- godot`: nur `godot/probe/aufzug_2071.gd.uid`, eine Zeile, aus bbcafe607).
- Beschriftungen gegen das Bild geprüft (Bilder 0, 60, 150, 210, 230, 260, 320, 369 groß, dazu jedes 15.): wolf3 (braun, Testzeile
  „wolf3 …“, Ansage „Wolf 3 kündigt an“) steht **links (alt) oben Mitte** auf dem Pfad, **rechts (neu) in der Bildmitte links**.
  „linker Rand (gelb)“ stimmte damit auf keiner Seite: die gelben Streifen trennen nur die Hälften. Neu: gelber Rahmen um wolf3 je
  Seite (in jedem geprüften Bild liegt wolf3 im Rahmen), Text „wolf3 (gelber Rahmen): Rudelplatz, oben Mitte“ bzw. „…, Bildmitte links“;
  rechts Commit „NEU bbcafe607 = Code dfb4a2eda (2071 B, Aufzug 1,65)“; Unterzeile „(Moment dreimal)“ statt „Moment am Rand“.
  Die Beschriftung steht auf schwarzem Grund unten (deckt die letzte, schon vorher überschriebene Knopfreihe).
- Länge: das Bild war schon 12,33 s; die 15,17 s kamen vom Ton (15,166 s). Ton auf Bildlänge gekürzt.
  `ffprobe`: `video 1440×1560 duration=12.333333 nb_frames=370; audio duration=12.333000; format duration=12.333333`.
- Testzeile oben links („Durchgang 1 Bild …“, „wolf3 Rumpf … neben hero“) bleibt: sie liegt über der Gegnerleiste, Entfernen ginge nur
  mit Abdecken der Leiste oder neuem Godot-Lauf.
- Zwei ffmpeg-Läufe zum Film statt einem: der erste schnitt die rechte Beschriftung ab (Aufzug fehlte im Bild); dazu Einzelbild-Auszüge
  zur Prüfung. Offen wie vorher: `wege_15894` 0 → 1 (Vorgang 2098).
